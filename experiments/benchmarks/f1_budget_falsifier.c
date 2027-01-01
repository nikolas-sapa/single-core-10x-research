/* f1_budget_falsifier.c — P7-X-F1: RUN harness for falsifier F1
 * (pre-registered in phase7/reports/P7-C-R2.md §5; staged source
 * experiments/benchmarks/c_r2_budget_falsifier.c, compile-checked, never run).
 *
 * Amendments A1-A11 of phase7/raw/p7xf1_prereg.md — ALL logged BEFORE the
 * first booked rep (see that file for rationale):
 *   A1  unified same-body flag-toggled arms (X-GALLOP G5 codegen rule);
 *   A2  ABBA-interleaved blocks: 7 blocks x [fwd 0,1,2,3 ; rev 3,2,1,0];
 *   A3  l1 mode: self-warm-then-time (X-ORDER Amendment 1);
 *   A4  dram mode: 256 MB scrub before EVERY timed execution (per-arm);
 *   A5  K=3 layout-stratified binaries (built by f1_run.sh);
 *   A6  load gate <12 handled by the runner; wall+CPU recorded per rep;
 *   A7  paired log-t analysis only (in the report);
 *   A8  fail-closed sink gate on every timed rep of every arm;
 *   A9  three kernel FORMS in one program: uni (primary, staged semantics),
 *       spec (secondary codegen control = staged specialized loops verbatim),
 *       wide (DIAG regime probe, W=8 rows, same account ratios 2.0/1.5/4.0);
 *   A10 F1a prediction uses per-arm L1 floors (parameter-free);
 *   A11 vacuous-pass honesty rule (applied in the report).
 *
 * Arms (per-row byte accounts, measured from the layout):
 *   uni/spec: E64 12 B, E16 6 B, L64 8 B, L16 2 B   (account ratios 2.0/1.5/4.0)
 *   wide:     E64 96 B, E16 48 B, L64 64 B, L16 16 B (same ratios)
 * Kernel semantics per form:
 *   uni/spec: filtered aggregate over one column, mix(v)=v*2654435761u,
 *             selectivity 25% ((i&3)==0), dense u16 domain (exact in both
 *             representations); sink = exact u64 sum of mix(v) over matches
 *             + match count.
 *   wide:     rows of W=8 elements, (r&3)==0 filter; row XOR; sink = exact
 *             u64 sum of mix(xor) over selected rows + row count; E arms
 *             materialize the raw 8 elements per selected row and recompute
 *             the identical sink in phase 2.
 * No git commands used. One thread. No sleeps anywhere.
 *
 * Build: cc -O2 -arch arm64 -o f1_vX f1_budget_falsifier.c
 * Run:   taskpolicy -c utility ./f1_vX dram <session> <variant> <form> > out.csv
 *        taskpolicy -c utility ./f1_vX l1   <session> <variant> <form> > out.csv
 * Exit codes: 0 ok, 1 sink fail, 2 usage/alloc fail.
 */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

#define SEED 88172645463325252ULL
#define NDRAM (1u << 25)   /* 2^25 elements; u64 column = 256 MB (DRAM regime) */
#define NL1   (1u << 14)   /* 2^14 elements; u64 column = 128 KB (L1 control)  */
#define BLOCKS 7
#define W 8                /* wide form: elements per row */
#define SCRUB_BYTES (256u << 20)

static uint64_t s = SEED;
static inline uint64_t xs64(void) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return s; }
static inline uint64_t mix(uint64_t v) { return v * 2654435761ULL; }

/* ---------- A1: volatile arm selectors — the only arm difference (uni/wide) */
static volatile int g_width;  /* 2 or 8 */
static volatile int g_late;   /* 1 = late materialization, 0 = early */

/* ---------- uni form: THE one body (A1), staged semantics ---------- */
static uint64_t k_uni(const uint8_t *col, size_t n, uint64_t *T, uint64_t *hits) {
    const int w = g_width, late = g_late;   /* volatile read once into locals */
    uint64_t acc = 0; size_t m = 0;
    for (size_t i = 0; i < n; i++) {
        if ((i & 3u) == 0) {
            uint64_t x;
            if (w == 2) x = (uint64_t)*(const uint16_t *)(col + (size_t)i * 2u);
            else        x = *(const uint64_t *)(col + (size_t)i * 8u);
            uint64_t y = mix(x);
            m++;                          /* match count in BOTH paths */
            if (late) acc += y;
            else      T[m-1] = y;
        }
    }
    if (!late) { for (size_t i = 0; i < m; i++) acc += T[i]; }
    *hits = (uint64_t)m;
    return acc;
}

/* ---------- wide form (A9 DIAG): W=8-element rows, same account ratios ---- */
static uint64_t k_wide(const uint8_t *col, size_t nrows, uint64_t *T, uint64_t *hits) {
    const int w = g_width, late = g_late;
    const size_t esz = (w == 2) ? 2u : 8u;
    uint64_t acc = 0; size_t m = 0;
    for (size_t r = 0; r < nrows; r++) {
        if ((r & 3u) == 0) {
            const uint8_t *p = col + r * (W * esz);
            uint64_t x0, x1, x2, x3, x4, x5, x6, x7;
            if (w == 2) {
                const uint16_t *q = (const uint16_t *)p;
                x0=q[0]; x1=q[1]; x2=q[2]; x3=q[3]; x4=q[4]; x5=q[5]; x6=q[6]; x7=q[7];
            } else {
                const uint64_t *q = (const uint64_t *)p;
                x0=q[0]; x1=q[1]; x2=q[2]; x3=q[3]; x4=q[4]; x5=q[5]; x6=q[6]; x7=q[7];
            }
            uint64_t y = mix(x0 ^ x1 ^ x2 ^ x3 ^ x4 ^ x5 ^ x6 ^ x7);
            m++;
            if (late) acc += y;
            else {    /* early: materialize the RAW row, recompute sink later */
                uint64_t *t = T + m*8 - 8;
                t[0]=x0; t[1]=x1; t[2]=x2; t[3]=x3; t[4]=x4; t[5]=x5; t[6]=x6; t[7]=x7;
            }
        }
    }
    if (!late) {
        for (size_t i = 0; i < m; i++) {
            const uint64_t *t = T + i*8;
            acc += mix(t[0] ^ t[1] ^ t[2] ^ t[3] ^ t[4] ^ t[5] ^ t[6] ^ t[7]);
        }
    }
    *hits = (uint64_t)m;
    return acc;
}

/* ---------- spec form (A9 SECONDARY): staged specialized loops, verbatim --- */
static uint64_t run_E64(const uint64_t *v, uint64_t *T, size_t n, uint64_t *hits) {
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
static uint64_t run_L64(const uint64_t *v, size_t n, uint64_t *hits) {
    uint64_t acc = 0, h = 0;
    for (size_t i = 0; i < n; i++) if ((i & 3u) == 0) { acc += mix(v[i]); h++; }
    *hits = h; return acc;
}
static uint64_t run_L16(const uint16_t *v, size_t n, uint64_t *hits) {
    uint64_t acc = 0, h = 0;
    for (size_t i = 0; i < n; i++) if ((i & 3u) == 0) { acc += mix((uint64_t)v[i]); h++; }
    *hits = h; return acc;
}

/* ---------- protocol scaffolding ------------------------------------------ */
static uint64_t scrub[SCRUB_BYTES / 8];
static void cold(void) { for (size_t i = 0; i < SCRUB_BYTES/8; i++) scrub[i] = xs64(); }

static double now_cpu(void)  { struct timespec t; clock_gettime(CLOCK_PROCESS_CPUTIME_ID, &t); return (double)t.tv_sec + 1e-9*t.tv_nsec; }
static double now_wall(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return (double)t.tv_sec + 1e-9*t.tv_nsec; }
static double load1(void) { double a[3]; if (getloadavg(a,3) < 1) return -1; return a[0]; }

static const char *ARM_NAMES[4] = {"E64", "E16", "L64", "L16"};
static void set_arm(int a) {   /* 0 E64, 1 E16, 2 L64, 3 L16 */
    switch (a) {
        case 0: g_width = 8; g_late = 0; break;
        case 1: g_width = 2; g_late = 0; break;
        case 2: g_width = 8; g_late = 1; break;
        default:g_width = 2; g_late = 1; break;
    }
}

typedef uint64_t (*kfn)(const uint8_t *, size_t, uint64_t *, uint64_t *);

int main(int argc, char **argv) {
    if (argc < 5) { fprintf(stderr, "usage: %s dram|l1 <session> <variant> <uni|spec|wide>\n", argv[0]); return 2; }
    int l1   = strcmp(argv[1], "l1") == 0;
    const char *session = argv[2], *variant = argv[3], *form = argv[4];
    size_t n = l1 ? NL1 : NDRAM;
    size_t nrows = n / W;

    /* v16 buffer allocated at the u64 size so the not-taken u64 load path can
     * never walk past the allocation, whatever the compiler does (A1 note). */
    uint8_t  *v64 = malloc(n * 8);
    uint8_t  *v16 = malloc(n * 8);
    uint64_t *T   = malloc(n * 8);
    if (!v64 || !v16 || !T) { fprintf(stderr, "alloc fail\n"); return 2; }
    for (size_t i = 0; i < n; i++) {
        uint64_t x = xs64() & 0xFFFF;          /* dense domain [0,2^16): exact in u16 */
        *(uint64_t *)(v64 + i*8) = x;
        *(uint16_t *)(v16 + i*2) = (uint16_t)x;   /* upper bytes never read */
    }

    /* Reference sinks from an untimed E64 pass; every timed rep must match. */
    uint64_t hits0 = 0, S0 = 0;
    if (strcmp(form, "uni") == 0) {
        set_arm(0); S0 = k_uni(v64, n, T, &hits0);
    } else if (strcmp(form, "wide") == 0) {
        set_arm(0); S0 = k_wide(v64, nrows, T, &hits0);
    } else {
        S0 = run_E64((const uint64_t *)v64, T, n, &hits0);
    }
    if (hits0 != (strcmp(form, "wide") == 0 ? nrows/4 : n/4)) {
        fprintf(stderr, "HIT GATE FAIL %llu\n", (unsigned long long)hits0); return 1;
    }
    fprintf(stderr, "REF sum=%llu hits=%llu mode=%s variant=%s form=%s\n",
            (unsigned long long)S0, (unsigned long long)hits0,
            l1 ? "l1" : "dram", variant, form);

    /* One untimed, sink-checked pass of every arm (warm-up floor + gate). */
    for (int a = 0; a < 4; a++) {
        uint64_t h = 0, sum;
        if (strcmp(form, "uni") == 0) {
            set_arm(a);
            sum = k_uni(a & 1 ? v16 : v64, n, T, &h);
        } else if (strcmp(form, "wide") == 0) {
            set_arm(a);
            sum = k_wide(a & 1 ? v16 : v64, nrows, T, &h);
        } else {
            switch (a) {
                case 0: sum = run_E64((const uint64_t *)v64, T, n, &h); break;
                case 1: sum = run_E16((const uint16_t *)v16, T, n, &h); break;
                case 2: sum = run_L64((const uint64_t *)v64,    n, &h); break;
                default:sum = run_L16((const uint16_t *)v16,    n, &h); break;
            }
        }
        if (sum != S0 || h != hits0) { fprintf(stderr, "SINK FAIL warmup arm=%d\n", a); return 1; }
    }
    if (!l1) cold();

    printf("session,variant,mode,form,block,pos,arm,cpu_ms,wall_ms,loadavg1\n");
    for (int b = 0; b < BLOCKS; b++) {
        static const int fwd[4] = {0,1,2,3};
        static const int rev[4] = {3,2,1,0};
        for (int half = 0; half < 2; half++) {
            const int *ord = half ? rev : fwd;      /* A2: fwd then rev */
            for (int k = 0; k < 4; k++) {
                int a = ord[k];
                uint64_t h = 0, sum;
                if (strcmp(form, "uni") == 0) set_arm(a);
                if (strcmp(form, "wide") == 0) set_arm(a);
                if (l1) {
                    /* A3: self-warm-then-time — predecessor-free warm state. */
                    if (strcmp(form, "uni") == 0)      sum = k_uni (a & 1 ? v16 : v64, n, T, &h);
                    else if (strcmp(form, "wide") == 0) sum = k_wide(a & 1 ? v16 : v64, nrows, T, &h);
                    else switch (a) {
                        case 0: sum = run_E64((const uint64_t *)v64, T, n, &h); break;
                        case 1: sum = run_E16((const uint16_t *)v16, T, n, &h); break;
                        case 2: sum = run_L64((const uint64_t *)v64,    n, &h); break;
                        default:sum = run_L16((const uint16_t *)v16,    n, &h); break;
                    }
                    if (sum != S0 || h != hits0) { fprintf(stderr, "SINK FAIL selfwarm arm=%d block=%d\n", a, b); return 1; }
                } else {
                    cold();                          /* A4: per-exec scrub  */
                }
                double c0 = now_cpu(), w0 = now_wall();
                if (strcmp(form, "uni") == 0)      sum = k_uni (a & 1 ? v16 : v64, n, T, &h);
                else if (strcmp(form, "wide") == 0) sum = k_wide(a & 1 ? v16 : v64, nrows, T, &h);
                else switch (a) {
                    case 0: sum = run_E64((const uint64_t *)v64, T, n, &h); break;
                    case 1: sum = run_E16((const uint16_t *)v16, T, n, &h); break;
                    case 2: sum = run_L64((const uint64_t *)v64,    n, &h); break;
                    default:sum = run_L16((const uint16_t *)v16,    n, &h); break;
                }
                double c1 = now_cpu(), w1 = now_wall();
                if (sum != S0 || h != hits0) {
                    fprintf(stderr, "SINK FAIL arm=%d block=%d half=%d sum=%llu hits=%llu\n",
                            a, b, half, (unsigned long long)sum, (unsigned long long)h);
                    return 1;
                }
                printf("%s,%s,%s,%s,%d,%d,%s,%.4f,%.4f,%.2f\n",
                       session, variant, l1 ? "l1" : "dram", form, b, half,
                       ARM_NAMES[a], (c1-c0)*1e3, (w1-w0)*1e3, load1());
                fflush(stdout);
            }
        }
    }
    return 0;
}
