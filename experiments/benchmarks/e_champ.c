/*
 * e_champ.c — Champ-5 prototype harness: the combination-space CELL lattice
 *             (batch width k x prefetch distance d) on the Sattolo chase,
 *             DRAM regime.  Phase 6, ranked open item 6 ("e-champ").
 *
 * Pattern lineage (layout axis FROZEN, per mission): the DRAM-resident
 * pattern of experiments/benchmarks/chase_variants_dram.c (N = 2^24 i32 =
 * 64 MiB, Sattolo single-cycle permutation, issue-then-use batch).  This
 * harness varies only the CELL = (k, d):
 *
 *       k in {1, 2, 4, 8, 16, 32}   batch width (issue-then-use decoupling)
 *       d in {0, 4, 8, 16, 32, 64}  nominal prefetch distance; 0 = off
 *
 * Prefetch-distance semantics (honest, per d3-mem4 §2 K3): a Sattolo chase
 * is a dependent traversal — the address of hop t+1 is known only when hop
 * t's load returns, so the structural lookahead cap is ONE hop.  d = 0
 * issues no prefetches; any d > 0 issues the maximal legal lookahead: in
 * the issue phase, immediately after nxt = perm[cur] returns, prefetch the
 * successor line &perm[nxt] (read, all levels — DuckDB PR #27782 hint
 * form).  All nominal d > 0 levels therefore select the same maximal
 * instruction class: the d axis is the equivalence class {off, one-ahead}.
 * The bandit must discover that flatness by measurement — that is part of
 * the experiment (d3-mem4 kill criterion (a); Champ-5 §7 saturation bet).
 *
 * Sink discipline (fail-closed, d11-auto4 P3):
 *   - Sink = sum of every visited node index over all chains. Integer sum
 *     is order-independent, so the batch (issue/use) form must equal the
 *     chain-by-chain dependent oracle exactly.
 *   - verify mode: checks the Sattolo single-cycle property, cross-checks
 *     the batch kernel against the oracle for every k in the grid at d=0
 *     and d=64, prints the permutation checksum.
 *   - run mode: every timed rep must match the expected sink passed by the
 *     driver (cached from a verify run); on mismatch the harness exits 2
 *     and the driver must discard the cell measurement (fail-closed).
 *
 * Single-core: one thread, no atomics, no OpenMP. Timing: CLOCK_MONOTONIC.
 *
 * Usage:
 *   e_champ verify
 *   e_champ run <k> <d> <reps> <expected_sink>
 * Output: '#' comment lines, then one CSV line per timed rep:
 *   rep,<idx>,<ns_per_hop>,<ms_per_Mhop>,<sink>
 * then "sink_ok <nreps>".
 * Exit codes: 0 ok, 1 verify fail, 2 sink mismatch, 3 bad args.
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define N       (1 << 24)  /* 16,777,216 nodes = 64 MiB i32 — DRAM regime on M3 (L2 = 16 MiB) */
#define HOPS    (1 << 21)  /* total hops per timed rep (matches chase_variants_dram.c) */
#define MAXK    64

static const int KS_GRID[] = { 1, 2, 4, 8, 16, 32 };
static const int DS_GRID[] = { 0, 4, 8, 16, 32, 64 };
#define N_KS (int)(sizeof(KS_GRID) / sizeof(KS_GRID[0]))
#define N_DS (int)(sizeof(DS_GRID) / sizeof(DS_GRID[0]))

/* Deterministic inputs: fixed seed => identical permutation every launch,
 * so sinks are comparable across processes and cells. */
static unsigned long long rs = 88172645463325252ULL;
static unsigned long long xs(void) {
    rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs;
}

static int *perm = 0;
static int  starts[MAXK];

static double now_ns(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (double)ts.tv_sec * 1e9 + (double)ts.tv_nsec;
}

static void build_perm(unsigned long long *checksum_out) {
    unsigned long long sum = 0;
    perm = (int *)malloc((size_t)N * sizeof(int));
    if (!perm) { fprintf(stderr, "FATAL: malloc\n"); exit(1); }
    for (int i = 0; i < N; i++) perm[i] = i;
    for (int i = N - 1; i > 0; i--) {
        int j = (int)(xs() % (unsigned)i);  /* Sattolo: j < i strictly => single cycle */
        int t = perm[i]; perm[i] = perm[j]; perm[j] = t;
    }
    for (int i = 0; i < N; i++) sum += (unsigned)perm[i];  /* provenance checksum */
    for (int i = 0; i < MAXK; i++) starts[i] = (int)(xs() & (unsigned)(N - 1));
    *checksum_out = sum;
}

/* ---- kernels ------------------------------------------------------------- */

/* Oracle: dependent chase (chase_variants lineage), chain-by-chain. */
static unsigned long long chase_ref(int k, int hpc) {
    unsigned long long acc = 0;
    for (int c = 0; c < k; c++) {
        int p = starts[c];
        for (int i = 0; i < hpc; i++) { p = perm[p]; acc += (unsigned)p; }
    }
    return acc;
}

/* CELL kernel: batch (issue-then-use) over k chains, hpc hops per chain.
 *   d == 0 : no prefetch instructions.
 *   d  > 0 : maximal legal dependent lookahead — one successor-line prefetch
 *            issued in the issue phase as soon as nxt is known.
 * Total hops per call = k * hpc = HOPS (same metric basis for every k). */
static unsigned long long chase_cell(int k, int d, int hpc) {
    int cur[MAXK], nxt[MAXK];
    unsigned long long acc = 0;
    for (int j = 0; j < k; j++) cur[j] = starts[j];
    if (d == 0) {
        for (int i = 0; i < hpc; i++) {
            for (int j = 0; j < k; j++) {
                nxt[j] = perm[cur[j]];            /* issue all k loads */
            }
            for (int j = 0; j < k; j++) {
                cur[j] = nxt[j];                  /* use all k */
                acc += (unsigned)cur[j];
            }
        }
    } else {
        for (int i = 0; i < hpc; i++) {
            for (int j = 0; j < k; j++) {
                nxt[j] = perm[cur[j]];
                __builtin_prefetch(&perm[nxt[j]], 0, 3);  /* one-hop lookahead (max legal) */
            }
            for (int j = 0; j < k; j++) {
                cur[j] = nxt[j];
                acc += (unsigned)cur[j];
            }
        }
    }
    return acc;
}

static int grid_has(const int *g, int n, int v) {
    for (int i = 0; i < n; i++) if (g[i] == v) return 1;
    return 0;
}

int main(int argc, char **argv) {
    unsigned long long checksum = 0;
    build_perm(&checksum);

    if (argc < 2) {
        fprintf(stderr, "usage: e_champ verify | run <k> <d> <reps> <expected_sink>\n");
        return 3;
    }

    if (strcmp(argv[1], "verify") == 0) {
        int fails = 0;
        printf("# e_champ verify N=%d HOPS=%d perm_checksum=%llu\n", N, HOPS, checksum);
        /* 1. Sattolo single-cycle property: walking from 0 must take exactly N steps. */
        int p = 0;
        long long steps = 0;
        do { p = perm[p]; steps++; } while (p != 0 && steps <= (long long)N);
        int cyc_ok = (steps == (long long)N);
        printf("cycle steps=%lld expected=%d %s\n", steps, (int)N, cyc_ok ? "PASS" : "FAIL");
        if (!cyc_ok) fails++;
        /* 2. Oracle cross-check: batch kernel vs dependent chain-by-chain,
         *    for every k in the grid, at d=0 (off) and d=64 (max lookahead). */
        for (int ik = 0; ik < N_KS; ik++) {
            int k = KS_GRID[ik];
            int hpc = HOPS / k;
            unsigned long long ref = chase_ref(k, hpc);
            printf("ref_sink k=%d hops_total=%d sink=%llu\n", k, HOPS, ref);
            int ds0 = 0, ds1 = DS_GRID[N_DS - 1];
            unsigned long long s0 = chase_cell(k, ds0, hpc);
            unsigned long long s1 = chase_cell(k, ds1, hpc);
            printf("batch_check k=%d d=%d sink=%llu %s\n", k, ds0, s0, (s0 == ref) ? "OK" : "MISMATCH");
            printf("batch_check k=%d d=%d sink=%llu %s\n", k, ds1, s1, (s1 == ref) ? "OK" : "MISMATCH");
            if (s0 != ref || s1 != ref) fails++;
        }
        printf("%s\n", (fails == 0) ? "VERIFY PASS" : "VERIFY FAIL");
        return fails == 0 ? 0 : 1;
    }

    if (strcmp(argv[1], "run") == 0) {
        if (argc != 6) { fprintf(stderr, "run needs: k d reps expected_sink\n"); return 3; }
        int k = atoi(argv[2]);
        int d = atoi(argv[3]);
        int reps = atoi(argv[4]);
        unsigned long long expect = strtoull(argv[5], 0, 10);
        if (!grid_has(KS_GRID, N_KS, k) || !grid_has(DS_GRID, N_DS, d) || reps < 1) {
            fprintf(stderr, "bad cell k=%d d=%d reps=%d\n", k, d, reps);
            return 3;
        }
        int hpc = HOPS / k;
        printf("# e_champ run k=%d d=%d reps=%d warm=2 hops_total=%d perm_checksum=%llu expected_sink=%llu\n",
               k, d, reps, HOPS, checksum, expect);
        for (int w = 0; w < 2; w++) (void)chase_cell(k, d, hpc);  /* warm: faults + steady state (P2) */
        int bad = 0;
        for (int r = 0; r < reps; r++) {
            unsigned long long sink;
            double t0 = now_ns();
            sink = chase_cell(k, d, hpc);
            double t1 = now_ns();
            double ns_hop = (t1 - t0) / (double)HOPS;
            double ms_per_Mhop = ns_hop * 1.048576e-3;  /* per 2^20 hops; x3-CSV-compatible */
            printf("rep,%d,%.2f,%.4f,%llu\n", r, ns_hop, ms_per_Mhop, sink);
            if (sink != expect) {
                bad = 1;
                fprintf(stderr, "SINK MISMATCH rep=%d got=%llu want=%llu\n", r, sink, expect);
            }
        }
        if (bad) { printf("sink_fail\n"); return 2; }
        printf("sink_ok %d\n", reps);
        return 0;
    }

    fprintf(stderr, "unknown mode '%s'\n", argv[1]);
    return 3;
}
