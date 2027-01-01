/*
 * e_radix.cpp — E-RADIX (Phase 7): falsifier for the radix-sort claim of
 * P7-alg1 LB-2 ("radix/integer sorting walks around the comparison wall;
 * honest band 2-5x on fixed-width-key workloads vs a FAIR baseline").
 *
 * DESIGN POINT (fixed before measurement, phase7/raw/e_radix_prereg.md):
 *   - uint64 keys, the campaign sort anchor width. N = 1e7 primary (80 MB,
 *     DRAM regime), 1e6 secondary (8 MB, L2-boundary).
 *   - Distributions: RANDOM (uniform u64), SKEW-DUP (90% from a 2^12-value
 *     pool + 10% uniform), RANGE32 (uniform [0,2^32), top 4 bytes constant,
 *     adversarial for MSD) — all declared in the prereg.
 *   - Arms (separate noinline functions, same input, same contract = sorted
 *     ascending in the ORIGINAL buffer):
 *       STD   std::sort (libc++), the fair baseline (NOT qsort)
 *       LSD8  LSD radix, 8 passes x 8-bit digits, 256 u32 counters
 *       LSD16 LSD radix, 4 passes x 16-bit digits, 65536 u32 counters
 *             (256 KB of counters, larger than L1 — declared in prereg)
 *       MSD   MSB radix, in-place American-flag-style byte permute, empty-
 *             bucket and all-in-one-bucket skipping, counting pass at every
 *             level down to the last byte (no comparison sort at the bottom)
 *       HYB   the hybrid: same MSD for large subarrays, insertion sort for
 *             subarrays of size <= HYB_C (compile-time, tuned once on a
 *             separate tuning seed before session A, frozen)
 *   - FAIRNESS RULE (prereg): LSD arms' final copy-back (if the last pass
 *     leaves data in the temp buffer) is INSIDE the timed region; every arm
 *     must deliver sorted data in the original buffer.
 *   - Temp memory: LSD8/LSD16 use 1xN extra keys + counters; MSD/HYB are
 *     in-place (O(depth) stacks only). Reported in the results.
 *   - Preprocessing: none for any arm (unsigned keys; declared 0 in prereg).
 *
 * SINK GATE (fail-closed): verify mode compares every arm's FULL output
 * element-wise against the std::sort oracle on an identical copy, plus
 * monotonicity and a (sum, xor, first, last) tuple. Run mode takes the
 * expected tuple as argv and checks it after EVERY timed rep; any mismatch
 * prints sink_fail and exits 2 (timing discarded downstream).
 *
 * TIMING: primary CPU time (CLOCK_PROCESS_CPUTIME_ID) ns/key; wall
 * (CLOCK_MONOTONIC) secondary. 256 MB scrub before EVERY timed rep. Fresh
 * input copy per rep via memcpy OUTSIDE the timed region. Per-rep circular
 * rotation of arm order (stride 2, coprime with 5 arms). Loadavg printed at
 * start (quiet-machine threshold < 12, c2 convention).
 *
 * Single core: one thread, no atomics. Run under `taskpolicy -c utility`
 * (D8/EV-1 clamp; macOS has no hard pinning). No git commands.
 *
 * Usage:
 *   e_radix verify <dist> <N> <seed>
 *   e_radix run <dist> <N> <seed> <warm_reps> <timed_reps> <sum> <xor> <first> <last>
 *   e_radix tune <seed>              (HYB cutoff sweep, N=1e6, RANDOM)
 * Output CSV (run): r,<rep>,<dist>,<N>,<arm>,<ns_per_key_cpu>,<ns_per_key_wall>
 * Exit codes: 0 ok, 1 verify fail, 2 sink mismatch, 3 bad args.
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <time.h>
#include <algorithm>

typedef uint64_t u64;
typedef uint32_t u32;

#ifndef HYB_C
#define HYB_C 64
#endif

#define SCRUB_SZ (256u << 20)

static double cpu_ns(void) {
    struct timespec ts;
    clock_gettime(CLOCK_PROCESS_CPUTIME_ID, &ts);
    return ts.tv_sec * 1e9 + ts.tv_nsec;
}
static double wall_ns(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec * 1e9 + ts.tv_nsec;
}

/* ---- splitmix64 (campaign generator family, same as e_imv2) ---- */
static u64 sm_state;
static u64 sm64(void) {
    u64 z = (sm_state += 0x9E3779B97F4A7C15ULL);
    z = (z ^ (z >> 30)) * 0xBF58476D1CE4E5B9ULL;
    z = (z ^ (z >> 27)) * 0x94D049BB133111EBULL;
    return z ^ (z >> 31);
}

/* ---- data generation (distributions fixed in the prereg) ---- */
#define POOL 4096
static void gen_master(u64 *a, size_t n, int dist, u64 seed) {
    sm_state = seed ^ 0x9E3779B97F4A7C15ULL;
    if (dist == 0) {                      /* RANDOM: uniform u64 */
        for (size_t i = 0; i < n; i++) a[i] = sm64();
    } else if (dist == 1) {               /* SKEW-DUP: 90% from 2^12 pool */
        static u64 pool[POOL];
        for (int i = 0; i < POOL; i++) pool[i] = sm64();
        for (size_t i = 0; i < n; i++) {
            u64 r = sm64();
            a[i] = ((r % 10) < 9) ? pool[(size_t)((r >> 8) & (POOL - 1))]
                                  : sm64();
        }
    } else {                              /* RANGE32: uniform [0, 2^32) */
        for (size_t i = 0; i < n; i++) a[i] = sm64() & 0xFFFFFFFFULL;
    }
}

/* ---- scratch ---- */
static u64 *g_tmp = 0;      /* LSD temp buffer, N keys */
static char *g_scrub = 0;   /* 256 MB cold buffer */

static void scrub_caches(void) {
    memset(g_scrub, 0x5A, SCRUB_SZ);
    *(volatile char *)(g_scrub + (SCRUB_SZ - 1)) = 0;
}

/* ---- checksum (order-independent sink) ---- */
static void checksum(const u64 *a, size_t n, u64 *sum, u64 *xr,
                     u64 *first, u64 *last) {
    u64 s = 0, x = 0;
    for (size_t i = 0; i < n; i++) { s += a[i]; x ^= a[i]; }
    *sum = s; *xr = x; *first = a[0]; *last = a[n - 1];
}
static int sorted_nondec(const u64 *a, size_t n) {
    for (size_t i = 1; i < n; i++) if (a[i - 1] > a[i]) return 0;
    return 1;
}

/* ---- ARM: STD — std::sort, the fair baseline ---- */
__attribute__((noinline)) static void sort_std(u64 *a, size_t n) {
    std::sort(a, a + n);
}

/* ---- ARM: LSD8 — LSD radix, 8 x 8-bit passes ---- */
__attribute__((noinline)) static void sort_lsd8(u64 *a, size_t n) {
    u64 *src = a, *dst = g_tmp;
    for (int shift = 0; shift < 64; shift += 8) {
        u32 cnt[257];
        memset(cnt, 0, sizeof cnt);
        for (size_t i = 0; i < n; i++) cnt[((src[i] >> shift) & 0xFF) + 1]++;
        /* counts live at cnt[d+1]; build starts so cnt[d] = start of bucket d */
        u32 s = 0;
        for (int b = 0; b < 256; b++) { u32 c = cnt[b + 1]; cnt[b] = s; s += c; }
        for (size_t i = 0; i < n; i++)
            dst[cnt[(src[i] >> shift) & 0xFF]++] = src[i];
        u64 *t = src; src = dst; dst = t;
    }
    if (src != a) memcpy(a, src, n * sizeof(u64));  /* timed (fairness rule) */
}

/* ---- ARM: LSD16 — LSD radix, 4 x 16-bit passes, 64K counters ---- */
static u32 g_cnt64k[65536];
__attribute__((noinline)) static void sort_lsd16(u64 *a, size_t n) {
    static u32 pos[65536];
    u64 *src = a, *dst = g_tmp;
    for (int shift = 0; shift < 64; shift += 16) {
        memset(g_cnt64k, 0, sizeof g_cnt64k);
        for (size_t i = 0; i < n; i++) g_cnt64k[(src[i] >> shift) & 0xFFFF]++;
        u32 s = 0;
        for (u32 b = 0; b < 65536; b++) { pos[b] = s; s += g_cnt64k[b]; }
        for (size_t i = 0; i < n; i++)
            dst[pos[(src[i] >> shift) & 0xFFFF]++] = src[i];
        u64 *t = src; src = dst; dst = t;
    }
    if (src != a) memcpy(a, src, n * sizeof(u64));
}

/* ---- insertion sort (HYB small-case) ---- */
static void insertion_sort(u64 *a, size_t n) {
    for (size_t i = 1; i < n; i++) {
        u64 v = a[i]; size_t j = i;
        while (j > 0 && a[j - 1] > v) { a[j] = a[j - 1]; j--; }
        a[j] = v;
    }
}

/* ---- ARM: MSD / HYB — one macro body, differing ONLY in the cutoff ----
 * In-place American-flag-style byte permute (cycle chasing, no per-element
 * aux array), skip-empty-bucket and all-in-one-bucket handling, recursive
 * on byte 7 .. byte 0. No comparison sort at the bottom (MSD); HYB switches
 * to insertion sort for subarrays of size <= HYB_C. */
#define MSD_BODY(FN, USE_CUTOFF)                                              \
__attribute__((noinline)) static void FN(u64 *a, size_t n, int shift) {       \
    while (n > 1) {                                                           \
        if (shift < 0) return; /* remaining keys identical */                 \
        if (USE_CUTOFF && n <= (size_t)HYB_C) { insertion_sort(a, n); return; }\
        u32 cnt[257];                                                          \
        memset(cnt, 0, sizeof cnt);                                            \
        for (size_t i = 0; i < n; i++) cnt[((a[i] >> shift) & 0xFF) + 1]++;    \
        int nb = 0;                                                            \
        for (int b = 0; b < 256; b++) if (cnt[b + 1]) { nb++; if (nb > 1) break; } \
        if (nb <= 1) { shift -= 8; continue; } /* all share byte: descend */   \
        u32 start[256], p[256], s = 0;                                         \
        for (int b = 0; b < 256; b++) { start[b] = s; p[b] = s; s += cnt[b + 1]; } \
        for (int b = 0; b < 256; b++) {                                        \
            u32 endb = start[b] + cnt[b + 1];                                  \
            while (p[b] < endb) {                                              \
                u64 x = a[p[b]];                                               \
                u32 d = (u32)((x >> shift) & 0xFF);                            \
                while (d != (u32)b) {                                          \
                    u64 y = a[p[d]];                                           \
                    a[p[d]++] = x;                                             \
                    x = y;                                                     \
                    d = (u32)((x >> shift) & 0xFF);                            \
                }                                                              \
                a[p[b]++] = x;                                                 \
            }                                                                  \
        }                                                                      \
        size_t off = 0;                                                        \
        for (int b = 0; b < 256; b++) {                                        \
            size_t c = cnt[b + 1];                                             \
            if (c > 1) FN(a + off, c, shift - 8);                              \
            off += c;                                                          \
        }                                                                      \
        return;                                                                \
    }                                                                          \
}
MSD_BODY(msd_sort, 0)
MSD_BODY(hyb_sort, 1)

/* uniform 2-arg wrappers for the arms table */
__attribute__((noinline)) static void sort_msd(u64 *a, size_t n)  { msd_sort(a, n, 56); }
__attribute__((noinline)) static void sort_hyb(u64 *a, size_t n)  { hyb_sort(a, n, 56); }

/* ---- arms table ---- */
typedef void (*sort_fn)(u64 *, size_t);
static const char *ARM_NAMES[5] = { "STD", "LSD8", "LSD16", "MSD", "HYB" };
static sort_fn ARM_FN[5] = { sort_std, sort_lsd8, sort_lsd16, sort_msd, sort_hyb };
static const size_t ARM_TEMP[5] = { 0, 1, 1, 0, 0 }; /* x N*8 bytes extra */

int main(int argc, char **argv) {
    if (argc < 2) { fprintf(stderr, "bad args\n"); return 3; }
    double la[3]; int have_la = getloadavg(la, 3) > 0;
    fprintf(stderr, "# loadavg %.2f %.2f %.2f\n", la[0], la[1], la[2]);
    (void)have_la;

    if (!strcmp(argv[1], "tune")) {
        if (argc != 3) return 3;
        u64 seed = strtoull(argv[2], 0, 0);
        size_t n = 1000000;
        g_tmp = (u64 *)malloc(n * sizeof(u64));
        g_scrub = (char *)malloc(SCRUB_SZ);
        u64 *master = (u64 *)malloc(n * sizeof(u64));
        u64 *work = (u64 *)malloc(n * sizeof(u64));
        gen_master(master, n, 0, seed);
        u64 sum, xr, f, l;
        checksum(master, n, &sum, &xr, &f, &l); (void)f; (void)l;
        /* expected after sort: run oracle once */
        memcpy(work, master, n * 8); sort_std(work, n);
        checksum(work, n, &sum, &xr, &f, &l);
        printf("# tune HYB_C sweep, N=1e6, RANDOM, seed=%llu, expect sum=%llu xor=%llu\n",
               (unsigned long long)seed, (unsigned long long)sum, (unsigned long long)xr);
        /* NOTE: HYB_C is compile-time; this binary reports its own. Sweep is
           done by building one binary per C from the driver script. */
        for (int rep = 0; rep < 5; rep++) {
            scrub_caches();
            memcpy(work, master, n * 8);
            double t0 = cpu_ns();
            hyb_sort(work, n, 56);
            double t1 = cpu_ns();            u64 s2, x2, f2, l2; checksum(work, n, &s2, &x2, &f2, &l2);
            if (s2 != sum || x2 != xr) { fprintf(stderr, "sink_fail\n"); return 2; }
            printf("tune,HYB_C=%d,%d,%.2f\n", HYB_C, rep, (t1 - t0) / n);
        }
        return 0;
    }

    if (!strcmp(argv[1], "verify")) {
        if (argc != 5) return 3;
        int dist = atoi(argv[2]);
        size_t n = strtoull(argv[3], 0, 0);
        u64 seed = strtoull(argv[4], 0, 0);
        g_tmp = (u64 *)malloc(n * sizeof(u64));
        u64 *master = (u64 *)malloc(n * sizeof(u64));
        u64 *work = (u64 *)malloc(n * sizeof(u64));
        u64 *oracle = (u64 *)malloc(n * sizeof(u64));
        gen_master(master, n, dist, seed);
        memcpy(oracle, master, n * 8);
        sort_std(oracle, n);                 /* trusted oracle: libc++ std::sort */
        if (!sorted_nondec(oracle, n)) { fprintf(stderr, "oracle_not_sorted\n"); return 1; }
        u64 sum, xr, f, l; checksum(oracle, n, &sum, &xr, &f, &l);
        int fail = 0;
        for (int a = 0; a < 5; a++) {
            memcpy(work, master, n * 8);
            ARM_FN[a](work, n);
            int ok = sorted_nondec(work, n) && !memcmp(work, oracle, n * 8);
            printf("VERIFY,%s,%d,%llu,%s\n", ARM_NAMES[a], dist,
                   (unsigned long long)n, ok ? "OK" : "FAIL");
            if (!ok) fail = 1;
        }
        printf("EXPECT,%d,%llu,%llu,%llu,%llu,%llu\n", dist,
               (unsigned long long)n, (unsigned long long)sum,
               (unsigned long long)xr, (unsigned long long)f, (unsigned long long)l);
        return fail ? 1 : 0;
    }

    if (!strcmp(argv[1], "run")) {
        if (argc != 11) return 3;
        int dist = atoi(argv[2]);
        size_t n = strtoull(argv[3], 0, 0);
        u64 seed = strtoull(argv[4], 0, 0);
        int nwarm = atoi(argv[5]), nrep = atoi(argv[6]);
        u64 esum = strtoull(argv[7], 0, 0), exr = strtoull(argv[8], 0, 0);
        u64 ef = strtoull(argv[9], 0, 0), el = strtoull(argv[10], 0, 0);
        g_tmp = (u64 *)malloc(n * sizeof(u64));
        g_scrub = (char *)malloc(SCRUB_SZ);
        u64 *master = (u64 *)malloc(n * sizeof(u64));
        u64 *work = (u64 *)malloc(n * sizeof(u64));
        gen_master(master, n, dist, seed);
        printf("# e_radix run dist=%d N=%llu seed=%llu warm=%d reps=%d HYB_C=%d\n",
               dist, (unsigned long long)n, (unsigned long long)seed, nwarm, nrep, HYB_C);
        printf("# arms rotation: start=(rep*2)%%5, stride 2 coprime with 5\n");
        /* warm (untimed) */
        for (int r = 0; r < nwarm; r++)
            for (int j = 0; j < 5; j++) {
                int a = (r * 2 + j) % 5;
                memcpy(work, master, n * 8);
                ARM_FN[a](work, n);
            }
        /* timed */
        for (int r = 0; r < nrep; r++) {
            for (int j = 0; j < 5; j++) {
                int a = (r * 2 + j) % 5;
                scrub_caches();
                memcpy(work, master, n * 8);
                double t0 = cpu_ns(), w0 = wall_ns();
                ARM_FN[a](work, n);
                double t1 = cpu_ns(), w1 = wall_ns();
                u64 s, x, f, l; checksum(work, n, &s, &x, &f, &l);
                if (s != esum || x != exr || f != ef || l != el) {
                    fprintf(stderr, "sink_fail rep=%d arm=%s\n", r, ARM_NAMES[a]);
                    return 2;
                }
                printf("r,%d,%d,%llu,%s,%.4f,%.4f\n", r, dist,
                       (unsigned long long)n, ARM_NAMES[a],
                       (t1 - t0) / n, (w1 - w0) / n);
            }
        }
        return 0;
    }

    fprintf(stderr, "bad mode\n");
    return 3;
}
