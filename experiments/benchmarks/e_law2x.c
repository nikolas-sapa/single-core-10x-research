/*
 * e_law2x.c — INDEPENDENT re-test of the e-champ candidate Law-2 exception
 *             ("successor-prefetch composes with batching monotonically in k").
 *             Phase 6, runner e-law2x.  Written from scratch for this run:
 *             no code shared with e_champ.c — different RNG, different
 *             permutation build, different kernel structure, different
 *             timing call (CPU-time primary per x3_pinned_rerun.md
 *             protocol-risk addendum rule 3).
 *
 * PATTERN (frozen to the campaign's DRAM-regime chase, chase_variants_dram
 * lineage): N = 2^24 int32 nodes = 64 MiB table (M3 L2 = 16 MiB, so the
 * working set is DRAM-resident), HOPS = 2^21 dependent loads per timed rep,
 * Sattolo permutation (strict j < i swap rule => provably single cycle;
 * single-cycle property is VERIFIED at runtime, not assumed — the rho-cycle
 * self-cache trap of phase4 SYNTHESIS section 3 must not apply).
 *
 * ARMS (the experiment): batch width k in {1,4,8,16,32}, prefetch arm OFF/ON.
 *
 * PREFETCH-DISTANCE SEMANTICS — documented BEFORE any measurement (per
 * d3-mem4 K3, as in e-champ): this kernel is a DEPENDENT traversal.  The
 * address of hop t+1 on a chain exists only after hop t's load returns, so
 * the structural lookahead cap is ONE hop.  Arm ON therefore emits the
 * MAXIMAL legal lookahead exactly once per issue: immediately after the
 * staged load `s = perm[cur]` returns, issue __builtin_prefetch(&perm[s],
 * read, all-levels).  There is no larger distance to test (a nominal
 * distance d>1 would prefetch addresses not yet computed); the arm axis is
 * the equivalence class {off, maximal-successor}, matching e-champ's
 * documented maximal-successor class.  Any speedup is attributable to the
 * prefetch instruction itself, not to distance tuning.
 *
 * SINK GATE (fail-closed, d11-auto4 P3): the sink is the sum of every
 * visited node index across all chains.  Integer addition is
 * order-independent, so BOTH arms at every k must equal the chain-by-chain
 * dependent oracle's sink exactly — an elided or mis-prefetched load that
 * changed the traversal would break the equality.  verify mode checks
 * single-cycle + oracle equality for every (k, arm) and prints the
 * permutation checksum; run mode takes the expected sink as argv and
 * exits 2 (timing discarded) on any rep mismatch.
 *
 * TIMING (x3 protocol addendum): primary metric is CPU time
 * (CLOCK_PROCESS_CPUTIME_ID) per hop; wall time (CLOCK_MONOTONIC) is also
 * printed per rep so the loadavg-correction question can be answered
 * offline.  The driver records loadavg per process.  2 untimed warm reps
 * before timing (fault + steady-state discipline, P2).
 *
 * Single-core: one thread, no atomics, no OpenMP, no intrinsics beyond the
 * one __builtin_prefetch per issue in arm ON.
 *
 * Usage:
 *   e_law2x verify
 *   e_law2x run <k> <off|on> <reps> <expected_sink>
 * Output: '#'-prefixed header lines, then one CSV line per timed rep:
 *   rep,<idx>,<ns_per_hop_CPU>,<ns_per_hop_wall>,<sink>
 * then "sink_ok <nreps>" or, on mismatch, "sink_fail" and exit code 2.
 * Exit codes: 0 ok, 1 verify fail, 2 sink mismatch, 3 bad args.
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define N    (1 << 24)   /* 16,777,216 nodes = 64 MiB i32 — DRAM regime on M3 */
#define HOPS (1 << 21)   /* dependent loads per timed rep, same basis as x3/e-champ */
#define MAXK 32

static const int KS_GRID[] = { 1, 4, 8, 16, 32 };
#define N_KS ((int)(sizeof(KS_GRID) / sizeof(KS_GRID[0])))

/* splitmix64 — deliberately a different generator family and seed from
 * e_champ's xorshift64*, so this run walks a DIFFERENT (but statistically
 * equivalent, single-cycle) permutation. */
static unsigned long long sm_state = 0x9E3779B97F4A7C15ULL;
static unsigned long long sm64(void) {
    unsigned long long z = (sm_state += 0x9E3779B97F4A7C15ULL);
    z = (z ^ (z >> 30)) * 0xBF58476D1CE4E5B9ULL;
    z = (z ^ (z >> 27)) * 0x94D049BB133111EBULL;
    return z ^ (z >> 31);
}

static int *perm = 0;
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

static void build_table(unsigned long long *checksum_out) {
    perm = (int *)aligned_alloc(64, (size_t)N * sizeof(int));
    if (!perm) { fprintf(stderr, "FATAL: alloc\n"); exit(1); }
    for (int i = 0; i < N; i++) perm[i] = i;
    /* Sattolo: for i from N-1 down to 1, swap perm[i] with perm[j], j < i strictly. */
    for (int i = N - 1; i > 0; i--) {
        int j = (int)(sm64() % (unsigned long long)i);
        int tmp = perm[i]; perm[i] = perm[j]; perm[j] = tmp;
    }
    unsigned long long sum = 0;
    for (int i = 0; i < N; i++) sum += (unsigned)perm[i];
    for (int i = 0; i < MAXK; i++) start[i] = (int)(sm64() & (unsigned)(N - 1));
    *checksum_out = sum;
}

/* Oracle: chain-by-chain dependent walk (the latency-bound reference). */
static unsigned long long oracle_walk(int k, int hpc) {
    unsigned long long acc = 0;
    for (int c = 0; c < k; c++) {
        int p = start[c];
        for (int h = 0; h < hpc; h++) { p = perm[p]; acc += (unsigned)p; }
    }
    return acc;
}

/* Batch kernel, issue-then-use, arm = 0 (no prefetch) | 1 (maximal successor
 * prefetch).  Structure is intentionally e_law2x's own: single staging pass
 * with local pointer copies, count-down outer loop; NOT a copy of e_champ's
 * two-array nxt/cur formulation.  Total hops per call = k*hpc = HOPS. */
static unsigned long long batch_kernel(int k, int arm, int hpc) {
    int cur[MAXK];
    unsigned long long acc = 0;
    for (int j = 0; j < k; j++) cur[j] = start[j];
    const int *restrict t = perm;
    if (arm == 0) {
        for (int h = hpc; h > 0; h--) {
            for (int j = 0; j < k; j++) {
                int s = t[cur[j]];          /* issue all k dependent loads */
                cur[j] = s;                 /* then use them               */
                acc += (unsigned)s;
            }
        }
    } else {
        for (int h = hpc; h > 0; h--) {
            for (int j = 0; j < k; j++) {
                int s = t[cur[j]];          /* issue dependent load        */
                __builtin_prefetch(t + s, 0, 3);  /* maximal successor lookahead */
                cur[j] = s;                 /* use                          */
                acc += (unsigned)s;
            }
        }
    }
    return acc;
}

static int grid_has(const int *g, int n, int v) {
    for (int i = 0; i < n; i++) if (g[i] == v) return 1;
    return 0;
}

/* ---- DIAGNOSTIC kernels (added AFTER the pre-registered sweep was run and
 * logged; they exist to decompose the pre-registered result, not to replace
 * it; they are held to the same oracle sink gate) ----
 *
 * D1/D2: two-loop issue-then-use (e-champ's kernel CLASS, e_law2x's own
 * code): stage all k loads into nxt[], then use them.  This is the class
 * e-champ's +35% claim was measured on; running it here separates
 * "prefetch composes with batch" (class-matched replication) from
 * "prefetch repairs the fused loop's schedule" (an e_law2x-only effect).
 *
 * D3: fused kernel forced 1-wide (#pragma clang loop unroll_count(1)), arm
 * OFF only — attributes the fused-OFF baseline slowness between the
 * 2-unroll pairing and the fused form itself. */

__attribute__((noinline))
static unsigned long long two_loop_off(int k, int hpc) {
    int cur[MAXK], nxt[MAXK];
    unsigned long long acc = 0;
    for (int j = 0; j < k; j++) cur[j] = start[j];
    const int *restrict t = perm;
    for (int h = hpc; h > 0; h--) {
        for (int j = 0; j < k; j++) nxt[j] = t[cur[j]];
        for (int j = 0; j < k; j++) { cur[j] = nxt[j]; acc += (unsigned)cur[j]; }
    }
    return acc;
}

__attribute__((noinline))
static unsigned long long two_loop_on(int k, int hpc) {
    int cur[MAXK], nxt[MAXK];
    unsigned long long acc = 0;
    for (int j = 0; j < k; j++) cur[j] = start[j];
    const int *restrict t = perm;
    for (int h = hpc; h > 0; h--) {
        for (int j = 0; j < k; j++) {
            int s = t[cur[j]];
            nxt[j] = s;
            __builtin_prefetch(t + s, 0, 3);   /* maximal successor lookahead */
        }
        for (int j = 0; j < k; j++) { cur[j] = nxt[j]; acc += (unsigned)cur[j]; }
    }
    return acc;
}

__attribute__((noinline))
static unsigned long long fused_1w_off(int k, int hpc) {
    int cur[MAXK];
    unsigned long long acc = 0;
    for (int j = 0; j < k; j++) cur[j] = start[j];
    const int *restrict t = perm;
    for (int h = hpc; h > 0; h--) {
        #pragma clang loop unroll_count(1)
        for (int j = 0; j < k; j++) {
            int s = t[cur[j]];
            cur[j] = s;
            acc += (unsigned)s;
        }
    }
    return acc;
}

int main(int argc, char **argv) {
    unsigned long long checksum = 0;
    build_table(&checksum);

    if (argc < 2) {
        fprintf(stderr, "usage: e_law2x verify | run <k> <off|on> <reps> <expected_sink>\n");
        return 3;
    }

    if (strcmp(argv[1], "verify") == 0) {
        int fails = 0;
        printf("# e_law2x verify N=%d HOPS=%d checksum=%llu\n", N, HOPS, checksum);
        /* 1. Sattolo single-cycle property: walk from 0 must return in exactly N steps. */
        int p = 0; long long steps = 0;
        do { p = perm[p]; steps++; } while (p != 0 && steps <= (long long)N);
        int cyc_ok = (steps == (long long)N);
        printf("cycle_steps=%lld expected=%d %s\n", steps, (int)N, cyc_ok ? "PASS" : "FAIL");
        if (!cyc_ok) fails++;
        /* 2. Oracle cross-check, every k in the grid, BOTH arms. */
        for (int ik = 0; ik < N_KS; ik++) {
            int k = KS_GRID[ik];
            int hpc = HOPS / k;
            unsigned long long ref = oracle_walk(k, hpc);
            printf("oracle k=%d hops_total=%d sink=%llu\n", k, HOPS, ref);
            for (int arm = 0; arm <= 1; arm++) {
                unsigned long long s = batch_kernel(k, arm, hpc);
                printf("check k=%d arm=%s sink=%llu %s\n", k, arm ? "on" : "off", s,
                       (s == ref) ? "OK" : "MISMATCH");
                if (s != ref) fails++;
            }
            unsigned long long s2 = two_loop_off(k, hpc);
            unsigned long long s3 = two_loop_on(k, hpc);
            unsigned long long s4 = fused_1w_off(k, hpc);
            printf("check k=%d arm=t-off  sink=%llu %s\n", k, s2, (s2 == ref) ? "OK" : "MISMATCH");
            printf("check k=%d arm=t-on   sink=%llu %s\n", k, s3, (s3 == ref) ? "OK" : "MISMATCH");
            printf("check k=%d arm=f1-off sink=%llu %s\n", k, s4, (s4 == ref) ? "OK" : "MISMATCH");
            if (s2 != ref || s3 != ref || s4 != ref) fails++;
        }
        printf("%s\n", fails == 0 ? "VERIFY PASS" : "VERIFY FAIL");
        return fails == 0 ? 0 : 1;
    }

    if (strcmp(argv[1], "run") == 0) {
        if (argc != 6) { fprintf(stderr, "run needs: k off|on reps expected_sink\n"); return 3; }
        int k = atoi(argv[2]);
        int arm;   /* 0 off, 1 on (fused); 2 t-off, 3 t-on (two-loop diag); 4 f1-off (1-wide diag) */
        if      (strcmp(argv[3], "off")    == 0) arm = 0;
        else if (strcmp(argv[3], "on")     == 0) arm = 1;
        else if (strcmp(argv[3], "t-off")  == 0) arm = 2;
        else if (strcmp(argv[3], "t-on")   == 0) arm = 3;
        else if (strcmp(argv[3], "f1-off") == 0) arm = 4;
        else arm = -1;
        int reps = atoi(argv[4]);
        unsigned long long expect = strtoull(argv[5], 0, 10);
        if (!grid_has(KS_GRID, N_KS, k) || arm < 0 || reps < 1) {
            fprintf(stderr, "bad args k=%d arm=%s reps=%d\n", k, argv[3], reps);
            return 3;
        }
        int hpc = HOPS / k;
        printf("# e_law2x run k=%d arm=%s reps=%d warm=2 hops_total=%d checksum=%llu expected_sink=%llu\n",
               k, argv[3], reps, HOPS, checksum, expect);
        int bad = 0;
        for (int r = 0; r < reps + 2; r++) {
            unsigned long long sink;
            double c0, w0, w1, c1;
            int timed = (r >= 2);
            if (timed) { c0 = cpu_ns(); w0 = wall_ns(); }
            switch (arm) {
                case 0: sink = batch_kernel(k, 0, hpc); break;
                case 1: sink = batch_kernel(k, 1, hpc); break;
                case 2: sink = two_loop_off(k, hpc);    break;
                case 3: sink = two_loop_on(k, hpc);     break;
                case 4: sink = fused_1w_off(k, hpc);    break;
                default: return 3;
            }
            if (!timed) continue;   /* warm reps, untimed */
            w1 = wall_ns(); c1 = cpu_ns();
            double ns_cpu = (c1 - c0) / (double)HOPS;
            double ns_wall = (w1 - w0) / (double)HOPS;
            printf("rep,%d,%.3f,%.3f,%llu\n", r - 2, ns_cpu, ns_wall, sink);
            if (sink != expect) {
                bad = 1;
                fprintf(stderr, "SINK MISMATCH rep=%d got=%llu want=%llu\n", r - 2, sink, expect);
            }
        }
        if (bad) { printf("sink_fail\n"); return 2; }
        printf("sink_ok %d\n", reps);
        return 0;
    }

    fprintf(stderr, "unknown mode '%s'\n", argv[1]);
    return 3;
}
