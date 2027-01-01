/*
 * e_ev2s.c — EV-2 software substitute: the delay-injection slack probe.
 *             Phase 7, runner E-EV2S.  Written from scratch for this run:
 *             no code shared with e_champ.c or e_law2x.c (different RNG
 *             family — PCG-XSH-RR 64→32, neither e-champ's xorshift64* nor
 *             e-law2x's splitmix64 — hence an independent Sattolo
 *             permutation; different pad machinery; different driver).
 *
 * MISSION (phase6/d11-auto6.md D11F-3, phase6/e-law2x.md §3–§4): PMU
 * counters are environment-blocked on this Mac (phase5/EXPERIMENTS.md
 * EV-2), so decide the E1 mechanism question — does the maximal-successor
 * prefetch compose with batch-32 by LOOKAHEAD/MSHR-HORIZON EXTENSION (M-H)
 * or by FILL HEAD-START / SCHEDULE-HEAL (M-S) — by PERTURBATION:
 * inject controlled serialized latency into the address stream and measure
 * the response curves of the prefetched vs bare batch arms.
 * Signatures were pre-registered in phase7/reports/E-EV2S_preregistration.md
 * BEFORE this harness was compiled or run.
 *
 * PATTERN (frozen to e-law2x's class-matched two-loop kernel, the
 * well-scheduled class per e-law2x §3): N = 2^24 int32 nodes = 64 MiB table
 * (M3 L2 = 16 MiB ⇒ DRAM regime), HOPS = 2^21 dependent loads per timed rep,
 * Sattolo permutation (strict j < i ⇒ provably single cycle; verified at
 * runtime), batch k ∈ {32 primary, 16 DIAG}, arms {off, on}.
 *
 * PREFETCH SEMANTICS (documented BEFORE measurement, as in e-law2x): the
 * traversal is DEPENDENT — hop t+1's address exists only after hop t's load
 * returns, so the structural lookahead cap is one hop.  Arm ON emits the
 * MAXIMAL legal lookahead: immediately after the staged load s = perm[cur]
 * returns, __builtin_prefetch(perm + s, read, all-levels).  Arm axis is the
 * equivalence class {off, maximal-successor}.
 *
 * INJECTION (the probe; position documented before measurement): after the
 * staged load's value s arrives and BEFORE the chain's next real load, both
 * arms execute a chain of P data-dependent loads through a small L1-resident
 * pad table (PADN = 4096 int32 = 16 KiB), seeded from s:
 *     pv = padtab[s & PADMASK];  then (P-1) more:  pv = padtab[pv & PADMASK];
 * each hop's pad chain is re-seeded from that hop's s, so the pads CANNOT
 * execute before the real load they follow (they are downstream of it in the
 * dependency graph) and CANNOT be hoisted across hops.  Pad results fold into
 * a PER-CHAIN accumulator (never into the traversal pointer), verified by the
 * oracle.  L1-resident pads add serialized load-use latency WITHOUT
 * consuming MSHR entries.  Ordering per visit:
 *     OFF:  s = perm[cur]  ->  pads(P)              ->  (next round) perm[s]
 *     ON :  s = perm[cur]  ->  prefetch(perm+s)     ->  pads(P)
 *           (prefetch at the earliest legal point; pads then extend the
 *            fill window between prefetch issue and demand load)
 * Injection levels P ∈ {0, 2, 4, 8, 16}; P=0 reduces to e-law2x's two-loop
 * class schedule (anchor against its measured 4.15 / 3.50 ns/hop at k=32).
 *
 * SINK GATE (fail-closed, d11-auto4 P3): two integer sums — the real
 * traversal sink (Σ visited node indices) and the pad sink (Σ of every
 * chain's final pad value per hop).  Both are order-independent, so BOTH
 * arms at every (k, P) must equal the chain-by-chain dependent oracle
 * exactly; a changed traversal or elided pad breaks equality.  verify mode:
 * single-cycle check + oracle equality for every cell.  run mode: expected
 * sinks passed per process; every timed rep checked; mismatch exits 2.
 *
 * TIMING (x3_pinned_rerun.md addendum): primary metric is CPU time
 * (CLOCK_PROCESS_CPUTIME_ID) per REAL hop (pad time included in the
 * measurement, real-hop basis kept identical to e-law2x so P=0 anchors
 * directly); wall time logged per rep; driver records loadavg per launch.
 * 2 untimed warm reps before timing (P2).
 *
 * CALIBRATION modes (define the injected-latency axis before the main run):
 *   cal  <p> — single-chain serial pad-only chase: ns per pad hop = t_pad
 *              (the serialized L1 load-use latency of one pad hop).
 *   calb <p> — batch-32 interleaved pad-only chase: the shared issue/
 *              throughput cost of pads in batch context (the arm-independent
 *              round-lengthening component registered as a caveat).
 * DIAGNOSTIC modes (single sweep, never merged into the primary verdict):
 *   drampad arm — one DRAM-class pad load per visit (second 64 MiB table);
 *                 occupies MSHRs; tests the envelope-pressure interaction.
 *
 * Single-core: one thread, no atomics, no OpenMP; the only non-standard
 * construct is the one __builtin_prefetch per visit in arm ON.
 *
 * Usage:
 *   e_ev2s verify
 *   e_ev2s run <k> <off|on> <P> <reps> <expected_sink> <expected_padsink>
 *   e_ev2s cal <P> <reps>
 *   e_ev2s calb <P> <reps>
 *   e_ev2s drampad <k> <off|on> <reps> <expected_sink> <expected_padsink>
 * Output: '#'-prefixed header lines, then one CSV line per timed rep:
 *   rep,<idx>,<ns_per_real_hop_CPU>,<ns_per_real_hop_wall>,<sink>,<padsink>
 * then "sink_ok <nreps>" or "sink_fail" and exit code 2 on mismatch.
 * Exit codes: 0 ok, 1 verify fail, 2 sink mismatch, 3 bad args.
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define N      (1 << 24)   /* 16,777,216 nodes = 64 MiB i32 — DRAM regime on M3 */
#define HOPS   (1 << 21)   /* real dependent loads per timed rep, e-law2x basis */
#define MAXK   32
#define PADN   4096        /* pad table entries: 16 KiB — L1-resident */
#define PADMASK (PADN - 1)
#define PADTOT (1 << 21)   /* pad-only hops per calibration rep */

static const int KS_GRID[]   = { 32, 16 };      /* 32 = primary, 16 = DIAG */
static const int P_GRID[]    = { 0, 2, 4, 8, 16 };
#define N_KS ((int)(sizeof(KS_GRID) / sizeof(KS_GRID[0])))
#define N_PS ((int)(sizeof(P_GRID)  / sizeof(P_GRID[0])))

/* PCG-XSH-RR 64→32 — a third generator family for this campaign lane. */
static unsigned long long pcg_state = 0x853C49E6748FEA9BULL;
static unsigned int pcg32(void) {
    unsigned long long x = pcg_state;
    const unsigned long long M = 6364136223846793005ULL;
    pcg_state = x * M + 1442695040888963407ULL;
    unsigned int xorshifted = (unsigned int)(((x >> 18) ^ x) >> 27);
    unsigned int rot = (unsigned int)(x >> 59);
    return (xorshifted >> rot) | (xorshifted << ((-rot) & 31));
}

static int *perm = 0;          /* the traversal table (64 MiB, DRAM regime) */
static int *padtab = 0;        /* 16 KiB L1-resident latency injector       */
static int *dramtab = 0;       /* 64 MiB DRAM-class pad table (DIAG only)   */
static int start[MAXK];

static double cpu_ns(void) {
    struct timespec ts;
    clock_gettime(CLOCK_PROCESS_CPUTIME_ID, &ts);
    return (double)ts.tv_sec * 1e9 + (double)ts.tv_nsec;
}
static double wall_ns(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (double)ts.tv_sec * 1e9 + (double)ts.tv_nsec;
}

static unsigned long long rs32(void) { return (unsigned long long)pcg32(); }

static void build_tables(void) {
    perm = (int *)aligned_alloc(64, (size_t)N * sizeof(int));
    padtab = (int *)aligned_alloc(64, (size_t)PADN * sizeof(int));
    if (!perm || !padtab) { fprintf(stderr, "FATAL: alloc\n"); exit(1); }
    for (int i = 0; i < N; i++) perm[i] = i;
    /* Sattolo: for i from N-1 down to 1, swap perm[i] with perm[j], j < i strictly. */
    for (int i = N - 1; i > 0; i--) {
        int j = (int)(rs32() % (unsigned long long)i);
        int tmp = perm[i]; perm[i] = perm[j]; perm[j] = tmp;
    }
    /* Pad table: arbitrary values masked to PADN at use; no monotone structure. */
    for (int i = 0; i < PADN; i++) padtab[i] = (int)rs32();
    for (int i = 0; i < MAXK; i++) start[i] = (int)(rs32() & (unsigned)(N - 1));
}

static void build_dramtab(void) {
    dramtab = (int *)aligned_alloc(64, (size_t)N * sizeof(int));
    if (!dramtab) { fprintf(stderr, "FATAL: alloc dramtab\n"); exit(1); }
    for (int i = 0; i < N; i++) dramtab[i] = (int)rs32();
}

/* Advance one visit's pad chain from seed s, P steps, return final value. */
static inline int pad_chain(int s, int P) {
    int pv = padtab[(unsigned)s & PADMASK];
    for (int i = 1; i < P; i++) pv = padtab[pv & PADMASK];
    return pv;
}

/* Oracle: chain-by-chain dependent walk (latency-bound reference), pad-aware.
 * Pad accumulation mirrors the kernels exactly: per-chain int (mod 2^32)
 * accumulator, added into the 64-bit pad sink once per chain. */
static void oracle_walk(int k, int hpc, int P,
                        unsigned long long *sink, unsigned long long *padsink) {
    unsigned long long acc = 0, pacc = 0;
    for (int c = 0; c < k; c++) {
        int p = start[c], pa = 0;
        for (int h = 0; h < hpc; h++) {
            p = perm[p];
            acc += (unsigned)p;
            if (P > 0) pa += pad_chain(p, P);
        }
        pacc += (unsigned)pa;
    }
    *sink = acc; *padsink = pacc;
}

/* ---- PRIMARY KERNELS: two-loop issue-then-use class (e-law2x's matched
 * class), with the pad chain placed post-arrival, pre-dependence.  P is a
 * runtime argument; P == 0 must compile to e-law2x's t-off / t-on schedule. */

__attribute__((noinline))
static void probe_off(int k, int hpc, int P,
                      unsigned long long *sink, unsigned long long *padsink) {
    int cur[MAXK], nxt[MAXK], padacc[MAXK];
    unsigned long long acc = 0, pacc = 0;
    for (int j = 0; j < k; j++) { cur[j] = start[j]; padacc[j] = 0; }
    const int *restrict t = perm;
    const int *restrict pt = padtab;
    (void)pt;
    for (int h = hpc; h > 0; h--) {
        for (int j = 0; j < k; j++) {
            int s = t[cur[j]];               /* staged dependent load */
            if (P > 0) {                     /* injection: post-arrival, pre-dependence */
                int pv = pt[(unsigned)s & PADMASK];
                for (int i = 1; i < P; i++) pv = pt[pv & PADMASK];
                padacc[j] += pv;
            }
            nxt[j] = s;                      /* use */
        }
        for (int j = 0; j < k; j++) { cur[j] = nxt[j]; acc += (unsigned)cur[j]; }
    }
    for (int j = 0; j < k; j++) pacc += (unsigned)padacc[j];
    *sink = acc; *padsink = pacc;
}

__attribute__((noinline))
static void probe_on(int k, int hpc, int P,
                     unsigned long long *sink, unsigned long long *padsink) {
    int cur[MAXK], nxt[MAXK], padacc[MAXK];
    unsigned long long acc = 0, pacc = 0;
    for (int j = 0; j < k; j++) { cur[j] = start[j]; padacc[j] = 0; }
    const int *restrict t = perm;
    const int *restrict pt = padtab;
    (void)pt;
    for (int h = hpc; h > 0; h--) {
        for (int j = 0; j < k; j++) {
            int s = t[cur[j]];               /* staged dependent load */
            __builtin_prefetch(t + s, 0, 3); /* maximal successor lookahead, earliest legal point */
            if (P > 0) {                     /* injection: after the prefetch, same place as OFF's pads */
                int pv = pt[(unsigned)s & PADMASK];
                for (int i = 1; i < P; i++) pv = pt[pv & PADMASK];
                padacc[j] += pv;
            }
            nxt[j] = s;                      /* use */
        }
        for (int j = 0; j < k; j++) { cur[j] = nxt[j]; acc += (unsigned)cur[j]; }
    }
    for (int j = 0; j < k; j++) pacc += (unsigned)padacc[j];
    *sink = acc; *padsink = pacc;
}

/* ---- DIAG kernel: DRAM-class single pad load per visit (occupies MSHRs). */
__attribute__((noinline))
static void probe_dram(int k, int hpc, int on,
                       unsigned long long *sink, unsigned long long *padsink) {
    int cur[MAXK], nxt[MAXK], padacc[MAXK];
    unsigned long long acc = 0, pacc = 0;
    for (int j = 0; j < k; j++) { cur[j] = start[j]; padacc[j] = 0; }
    const int *restrict t = perm;
    const int *restrict dt = dramtab;
    for (int h = hpc; h > 0; h--) {
        for (int j = 0; j < k; j++) {
            int s = t[cur[j]];
            if (on) __builtin_prefetch(t + s, 0, 3);
            padacc[j] += dt[(unsigned)s & (N - 1)];   /* 1 DRAM-class pad load */
            nxt[j] = s;
        }
        for (int j = 0; j < k; j++) { cur[j] = nxt[j]; acc += (unsigned)cur[j]; }
    }
    for (int j = 0; j < k; j++) pacc += (unsigned)padacc[j];
    *sink = acc; *padsink = pacc;
}

/* ---- CALIBRATION kernels: pad-only dependent chases (no real loads). */
__attribute__((noinline))
static unsigned long long cal_serial(int P, int total) {
    /* one serial pad chain: measures t_pad, the serialized latency per pad hop */
    unsigned long long acc = 0;
    int pv = padtab[0];
    for (int h = 0; h < total; h += P) {
        for (int i = 0; i < P; i++) pv = padtab[pv & PADMASK];
        acc += (unsigned)pv;
    }
    return acc;
}

__attribute__((noinline))
static unsigned long long cal_batch(int k, int rounds, int P) {
    /* batch-32 interleaved pad-only chase: the shared round-lengthening cost */
    int pv[MAXK];
    unsigned long long acc = 0;
    for (int j = 0; j < k; j++) pv[j] = padtab[j & PADMASK];
    for (int r = rounds; r > 0; r--) {
        for (int j = 0; j < k; j++) {
            int q = pv[j];
            for (int i = 0; i < P; i++) q = padtab[q & PADMASK];
            pv[j] = q;
            acc += (unsigned)q;
        }
    }
    return acc;
}

static int grid_has(const int *g, int n, int v) {
    for (int i = 0; i < n; i++) if (g[i] == v) return 1;
    return 0;
}
static int pgrid_has(int v) { return grid_has(P_GRID, N_PS, v); }

int main(int argc, char **argv) {
    build_tables();

    if (argc < 2) {
        fprintf(stderr, "usage: e_ev2s verify | run <k> <off|on> <P> <reps> <sink> <padsink> | "
                        "cal <P> <reps> | calb <P> <k> <rounds> <reps> | "
                        "drampad <k> <off|on> <reps> <sink> <padsink>\n");
        return 3;
    }

    if (strcmp(argv[1], "verify") == 0) {
        int fails = 0;
        printf("# e_ev2s verify N=%d HOPS=%d PADN=%d\n", N, HOPS, PADN);
        /* 1. Sattolo single-cycle property: walk from 0 must return in exactly N steps. */
        int p = 0; long long steps = 0;
        do { p = perm[p]; steps++; } while (p != 0 && steps <= (long long)N);
        int cyc_ok = (steps == (long long)N);
        printf("cycle_steps=%lld expected=%d %s\n", steps, (int)N, cyc_ok ? "PASS" : "FAIL");
        if (!cyc_ok) fails++;
        /* 2. Oracle cross-check, every (k, P, arm) in the grid. */
        for (int ik = 0; ik < N_KS; ik++) {
            int k = KS_GRID[ik];
            int hpc = HOPS / k;
            for (int ip = 0; ip < N_PS; ip++) {
                int P = P_GRID[ip];
                unsigned long long ref_s, ref_p, s, ps;
                oracle_walk(k, hpc, P, &ref_s, &ref_p);
                printf("oracle k=%d P=%d hops_total=%d sink=%llu padsink=%llu\n",
                       k, P, HOPS, ref_s, ref_p);
                probe_off(k, hpc, P, &s, &ps);
                printf("check k=%d P=%d arm=off sink=%llu padsink=%llu %s\n", k, P, s, ps,
                       (s == ref_s && ps == ref_p) ? "OK" : "MISMATCH");
                if (s != ref_s || ps != ref_p) fails++;
                probe_on(k, hpc, P, &s, &ps);
                printf("check k=%d P=%d arm=on sink=%llu padsink=%llu %s\n", k, P, s, ps,
                       (s == ref_s && ps == ref_p) ? "OK" : "MISMATCH");
                if (s != ref_s || ps != ref_p) fails++;
            }
        }
        /* 3. DRAM-pad DIAG oracle (build the table only now). */
        build_dramtab();
        for (int ik = 0; ik < N_KS; ik++) {
            int k = KS_GRID[ik];
            int hpc = HOPS / k;
            unsigned long long ref_s, ref_p, s, ps;
            /* oracle for the dram-pad variant: pad value = dramtab[s & (N-1)] */
            {
                unsigned long long acc = 0, pacc = 0;
                for (int c = 0; c < k; c++) {
                    int q = start[c], pa = 0;
                    for (int h = 0; h < hpc; h++) {
                        q = perm[q]; acc += (unsigned)q;
                        pa += dramtab[(unsigned)q & (unsigned)(N - 1)];
                    }
                    pacc += (unsigned)pa;
                }
                ref_s = acc; ref_p = pacc;
            }
            printf("oracle k=%d arm=dram hops_total=%d sink=%llu padsink=%llu\n",
                   k, HOPS, ref_s, ref_p);
            for (int arm = 0; arm <= 1; arm++) {
                probe_dram(k, hpc, arm, &s, &ps);
                printf("check k=%d arm=dram-%s sink=%llu padsink=%llu %s\n", k,
                       arm ? "on" : "off", s, ps,
                       (s == ref_s && ps == ref_p) ? "OK" : "MISMATCH");
                if (s != ref_s || ps != ref_p) fails++;
            }
        }
        printf("%s\n", fails == 0 ? "VERIFY PASS" : "VERIFY FAIL");
        return fails == 0 ? 0 : 1;
    }

    if (strcmp(argv[1], "run") == 0) {
        if (argc != 8) { fprintf(stderr, "run needs: k off|on P reps sink padsink\n"); return 3; }
        int k = atoi(argv[2]);
        int arm = strcmp(argv[3], "off") == 0 ? 0 : (strcmp(argv[3], "on") == 0 ? 1 : -1);
        int P = atoi(argv[4]);
        int reps = atoi(argv[5]);
        unsigned long long expect = strtoull(argv[6], 0, 10);
        unsigned long long expect_pad = strtoull(argv[7], 0, 10);
        if (!grid_has(KS_GRID, N_KS, k) || arm < 0 || !pgrid_has(P) || reps < 1) {
            fprintf(stderr, "bad args k=%d arm=%s P=%d reps=%d\n", k, argv[3], P, reps);
            return 3;
        }
        int hpc = HOPS / k;
        printf("# e_ev2s run k=%d arm=%s P=%d reps=%d warm=2 hops_total=%d expected_sink=%llu expected_padsink=%llu\n",
               k, argv[3], P, reps, HOPS, expect, expect_pad);
        int bad = 0;
        for (int r = 0; r < reps + 2; r++) {
            unsigned long long sink, padsink;
            double c0, w0, w1, c1;
            int timed = (r >= 2);
            if (timed) { c0 = cpu_ns(); w0 = wall_ns(); }
            if (arm == 0) probe_off(k, hpc, P, &sink, &padsink);
            else          probe_on(k, hpc, P, &sink, &padsink);
            if (!timed) continue;
            w1 = wall_ns(); c1 = cpu_ns();
            double ns_cpu = (c1 - c0) / (double)HOPS;
            double ns_wall = (w1 - w0) / (double)HOPS;
            printf("rep,%d,%.3f,%.3f,%llu,%llu\n", r - 2, ns_cpu, ns_wall, sink, padsink);
            if (sink != expect || padsink != expect_pad) {
                bad = 1;
                fprintf(stderr, "SINK MISMATCH rep=%d got=%llu/%llu want=%llu/%llu\n",
                        r - 2, sink, padsink, expect, expect_pad);
            }
        }
        if (bad) { printf("sink_fail\n"); return 2; }
        printf("sink_ok %d\n", reps);
        return 0;
    }

    if (strcmp(argv[1], "cal") == 0) {
        if (argc != 4) { fprintf(stderr, "cal needs: P reps\n"); return 3; }
        int P = atoi(argv[2]); int reps = atoi(argv[3]);
        if (!pgrid_has(P) || reps < 1) { fprintf(stderr, "bad args\n"); return 3; }
        printf("# e_ev2s cal P=%d reps=%d warm=2 pad_hops_total=%d\n", P, reps, PADTOT);
        for (int r = 0; r < reps + 2; r++) {
            double c0, w0, w1, c1;
            int timed = (r >= 2);
            if (timed) { c0 = cpu_ns(); w0 = wall_ns(); }
            unsigned long long sink = cal_serial(P, PADTOT);
            if (!timed) continue;
            w1 = wall_ns(); c1 = cpu_ns();
            double ns_pad_cpu = (c1 - c0) / (double)PADTOT;   /* t_pad: ns per serialized pad hop */
            double ns_pad_wall = (w1 - w0) / (double)PADTOT;
            printf("rep,%d,%.4f,%.4f,%llu\n", r - 2, ns_pad_cpu, ns_pad_wall, sink);
        }
        printf("cal_ok %d\n", reps);
        return 0;
    }

    if (strcmp(argv[1], "calb") == 0) {
        if (argc != 6) { fprintf(stderr, "calb needs: P k rounds reps\n"); return 3; }
        int P = atoi(argv[2]); int k = atoi(argv[3]);
        int rounds = atoi(argv[4]); int reps = atoi(argv[5]);
        if (!pgrid_has(P) || k < 1 || k > MAXK || rounds < 1 || reps < 1) {
            fprintf(stderr, "bad args\n"); return 3;
        }
        printf("# e_ev2s calb P=%d k=%d rounds=%d reps=%d warm=2 pad_hops_total=%d\n",
               P, k, rounds, reps, k * rounds);
        for (int r = 0; r < reps + 2; r++) {
            double c0, w0, w1, c1;
            int timed = (r >= 2);
            if (timed) { c0 = cpu_ns(); w0 = wall_ns(); }
            unsigned long long sink = cal_batch(k, rounds, P);
            if (!timed) continue;
            w1 = wall_ns(); c1 = cpu_ns();
            /* ns per (k*P)-pad round-trip, reported per pad hop for comparability */
            double ns_pad_cpu = (c1 - c0) / ((double)k * (double)rounds * (double)P);
            double ns_pad_wall = (w1 - w0) / ((double)k * (double)rounds * (double)P);
            printf("rep,%d,%.4f,%.4f,%llu\n", r - 2, ns_pad_cpu, ns_pad_wall, sink);
        }
        printf("cal_ok %d\n", reps);
        return 0;
    }

    if (strcmp(argv[1], "drampad") == 0) {
        if (argc != 7) { fprintf(stderr, "drampad needs: k off|on reps sink padsink\n"); return 3; }
        build_dramtab();
        int k = atoi(argv[2]);
        int arm = strcmp(argv[3], "off") == 0 ? 0 : (strcmp(argv[3], "on") == 0 ? 1 : -1);
        int reps = atoi(argv[4]);
        unsigned long long expect = strtoull(argv[5], 0, 10);
        unsigned long long expect_pad = strtoull(argv[6], 0, 10);
        if (!grid_has(KS_GRID, N_KS, k) || arm < 0 || reps < 1) {
            fprintf(stderr, "bad args\n"); return 3;
        }
        int hpc = HOPS / k;
        printf("# e_ev2s drampad k=%d arm=%s reps=%d warm=2 hops_total=%d expected_sink=%llu expected_padsink=%llu\n",
               k, argv[3], reps, HOPS, expect, expect_pad);
        int bad = 0;
        for (int r = 0; r < reps + 2; r++) {
            unsigned long long sink, padsink;
            double c0, w0, w1, c1;
            int timed = (r >= 2);
            if (timed) { c0 = cpu_ns(); w0 = wall_ns(); }
            probe_dram(k, hpc, arm, &sink, &padsink);
            if (!timed) continue;
            w1 = wall_ns(); c1 = cpu_ns();
            double ns_cpu = (c1 - c0) / (double)HOPS;
            double ns_wall = (w1 - w0) / (double)HOPS;
            printf("rep,%d,%.3f,%.3f,%llu,%llu\n", r - 2, ns_cpu, ns_wall, sink, padsink);
            if (sink != expect || padsink != expect_pad) {
                bad = 1;
                fprintf(stderr, "SINK MISMATCH rep=%d\n", r - 2);
            }
        }
        if (bad) { printf("sink_fail\n"); return 2; }
        printf("sink_ok %d\n", reps);
        return 0;
    }

    fprintf(stderr, "unknown mode '%s'\n", argv[1]);
    return 3;
}
