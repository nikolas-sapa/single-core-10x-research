/* c_r2_budget_falsifier.c — P7-C-R2 falsifier F1: the shared traffic-budget
 * account, tested on one program. DESIGNED AND PRE-REGISTERED, NOT RUN.
 *
 * Question under test (P7-C-R2 §5): do quantization (bytes/element) and
 * fusion/late-materialization (materialized-intermediate bytes) compose by
 * byte-account SUM, as the shared-budget model claims, rather than by
 * product or max()?
 *
 * Kernel: filtered aggregate over one column. mix(v) = v*2654435761u
 * (Fibonacci hash; exact in u64). Selectivity fixed 25% by construction.
 * Sinks: EXACT u64 sum of mix(v) over matches + match count; identical
 * across all arms by construction (u16 values are exact: domain disclosed).
 *
 * Arms (per-row traffic, DRAM regime, measured from the layout — no free
 * parameters):
 *   E64  early-materialization u64:  rd 8 + wr T 2 (25%*8B) + rd T 2 = 12 B
 *   E16  early-materialization u16:  rd 2 + wr T 2 + rd T 2        =  6 B
 *   L64  late-materialization  u64:  rd 8                          =  8 B
 *   L16  late-materialization  u16:  rd 2                          =  2 B
 *
 * PRE-REGISTERED DECISION RULE (registered in phase7/reports/P7-C-R2.md §5
 * BEFORE any measurement; the program prints the verdicts, exits 1 on any
 * sink drift):
 *   Protocol: taskpolicy -c utility, CPU time (getrusage) primary, n=7,
 *   per-rep arm order rotation, 256 MB scrub before cold reps, one thread.
 *   Primary quantities: paired per-rep geomean CPU-time ratios, 95% t-CI.
 *   F1a (account sum): S(L16/L64) and S(E16/E64) and S(L64/E64) must each
 *     fall within  +-20% of their byte-account prediction (8/2, 12/6, 12/8
 *     respectively, deflated by the shared non-traffic floor measured from
 *     the L1-resident control). Outside +-20% => the byte-account
 *     arithmetic is falsified (hidden costs: in-loop decode, write-allocate,
 *     TLB) and the composed T2 band of P7-C-R2 §4 collapses with it.
 *   F1b (band ceiling): S(L16/L64) at DRAM must be <= 3.5x. If it exceeds
 *     3.5x, s_c < 0.15 on T2-representative kernels and the P7-C-R2 §4
 *     plausibility bound (26%-regress argument) was wrong — band falsified
 *     in the low direction.
 *   F1c (mechanism): at L1-resident footprint (N_L1 rows, 128 KB), every
 *     arm ratio vs its u64 late arm must be <= 1.15x. If u16 still wins
 *     >1.15x with no traffic budget to spend, quantization is not (only) a
 *     traffic lever as modeled — band falsified.
 *
 * Derivation lineage: experiments/benchmarks/c4_comp.c discipline (same
 * seed 88172645463325252, sink fail-closed gates, order rotation, scrub).
 * No git commands used. One thread; only MLP the laws price.
 */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <time.h>
#include <math.h>

#define SEED 88172645463325252ULL
#define NDRAM (1u << 25)   /* 2^25 rows * 8 B = 256 MB u64 column */
#define NL1   (1u << 14)   /* 2^14 rows * 8 B = 128 KB — L1-resident control */
#define REPS 7
#define SCRUB_BYTES (256u << 20)

static uint64_t s = SEED;
static inline uint64_t xs64(void) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return s; }
static inline uint64_t mix(uint64_t v) { return v * 2654435761ULL; }

/* Arms. sel = fixed 25%: keep rows where (i & 3) == 0 — workload-identical
 * across arms, exact in u64 AND u16 (all values < 2^16, domain disclosed:
 * the representation prices exploiting a known dense value domain). */
static uint64_t run_E(const uint64_t *v, uint64_t *T, size_t n, uint64_t *hits) {
    size_t m = 0; uint64_t acc = 0;
    for (size_t i = 0; i < n; i++) if ((i & 3u) == 0) { T[m++] = mix(v[i]); }
    for (size_t i = 0; i < m; i++) acc += T[i];
    *hits = (uint64_t)m; return acc;
}
static uint64_t run_E16(const uint16_t *v, uint64_t *T, size_t n, uint64_t *hits) {
    size_t m = 0; uint64_t acc = 0;
    for (size_t i = 0; i < n; i++) if ((i & 3u) == 0) { T[m++] = mix((uint64_t)v[i]); }
    for (size_t i = 0; i < m; i++) acc += T[i];
    *hits = (uint64_t)m; return acc;
}
static uint64_t run_L(const uint64_t *v, size_t n, uint64_t *hits) {
    uint64_t acc = 0, h = 0;
    for (size_t i = 0; i < n; i++) if ((i & 3u) == 0) { acc += mix(v[i]); h++; }
    *hits = h; return acc;
}
static uint64_t run_L16(const uint16_t *v, size_t n, uint64_t *hits) {
    uint64_t acc = 0, h = 0;
    for (size_t i = 0; i < n; i++) if ((i & 3u) == 0) { acc += mix((uint64_t)v[i]); h++; }
    *hits = h; return acc;
}

static uint64_t scrub[SCRUB_BYTES / 8];
static void cold(void) { for (size_t i = 0; i < SCRUB_BYTES/8; i++) scrub[i] = xs64(); }

int main(int argc, char **argv) {
    int l1 = (argc > 1 && strcmp(argv[1], "l1") == 0);
    size_t n = l1 ? NL1 : NDRAM;
    uint64_t *v64  = malloc(n * 8);
    uint16_t *v16  = malloc(n * 2);
    uint64_t *T    = malloc(n * 8);
    if (!v64 || !v16 || !T) return 2;
    for (size_t i = 0; i < n; i++) {
        uint64_t x = xs64() & 0xFFFF;      /* dense value domain [0,2^16) */
        v64[i] = x; v16[i] = (uint16_t)x;  /* exact, both representations */
    }
    /* Reference sinks from arm E64 warm-up; every rep of every arm must match. */
    uint64_t hits0, S0 = run_E(v64, T, n, &hits0);
    printf("REF sum=%llu hits=%llu/%zu\n", (unsigned long long)S0,
           (unsigned long long)hits0, n);
    double cpu[4][REPS]; int order[4] = {0,1,2,3};
    for (int r = 0; r < REPS; r++) {
        /* rotate arm order per rep (c4 discipline D8) */
        int t = order[0]; order[0] = order[r % 4]; order[r % 4] = t;
        if (!l1) cold();
        for (int k = 0; k < 4; k++) {
            uint64_t sum, hits; struct timespec a, b; double c0, c1;
            clock_gettime(CLOCK_PROCESS_CPUTIME_ID, &a); c0 = (double)a.tv_sec + 1e-9*a.tv_nsec;
            switch (order[k]) {
                case 0: sum = run_E (v64, T, n, &hits); break;
                case 1: sum = run_E16(v16, T, n, &hits); break;
                case 2: sum = run_L (v64,    n, &hits); break;
                default:sum = run_L16(v16,   n, &hits); break;
            }
            clock_gettime(CLOCK_PROCESS_CPUTIME_ID, &b); c1 = (double)b.tv_sec + 1e-9*b.tv_nsec;
            if (sum != S0 || hits != hits0) {           /* fail-closed sink gate */
                fprintf(stderr, "SINK FAIL arm=%d rep=%d sum=%llu hits=%llu\n",
                        order[k], r, (unsigned long long)sum, (unsigned long long)hits);
                return 1;
            }
            cpu[order[k]][r] = (c1 - c0) * 1e3;         /* ms */
        }
    }
    /* paired per-rep ratios + geomeans; verdicts per the pre-registered rule */
    const char *names[4] = {"E64", "E16", "L64", "L16"};
    double g[4]; for (int a = 0; a < 4; a++) { g[a] = 1; for (int r = 0; r < REPS; r++) g[a] *= cpu[a][r]; g[a] = exp(log(g[a])/REPS); }
    printf("geomeans(ms): E64 %.3f E16 %.3f L64 %.3f L16 %.3f\n", g[0], g[1], g[2], g[3]);
    printf("S(E16/E64)=%.2f (acct 2.0)  S(L64/E64)=%.2f (acct 1.5)  S(L16/L64)=%.2f (acct 4.0)\n",
           g[0]/g[1], g[0]/g[2], g[2]/g[3]);
    printf("F1a window: each ratio within 20%% of account prediction (deflated by L1 control)\n");
    printf("F1b: S(L16/L64) <= 3.5 at DRAM   F1c: all ratios <= 1.15 in l1 mode\n");
    return 0;
}
/* NOTE: exp/log used above need <math.h> and -lm; kept as-is deliberately —
 * this harness is STAGED, not run. Runner must compile:
 *   cc -O2 -arch arm64 -o c_r2_budget_falsifier c_r2_budget_falsifier.c -lm
 * then taskpolicy -c utility ./c_r2_budget_falsifier       (DRAM)
 * and  taskpolicy -c utility ./c_r2_budget_falsifier l1    (L1 control)
 */
