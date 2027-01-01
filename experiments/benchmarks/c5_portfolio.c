// C5 — COMPOSED PORTFOLIO (Phase 6). One runnable program that stacks the
// non-overlapping measured winners under the three Phase-4 composition laws
// (phase4/SYNTHESIS.md), measured incrementally on the SAME data in ONE binary:
//
//   S0 chain            : baseline pointer-chained hash-join probe (e2f_layout L0)
//   S1 +csr             : representation change -> CSR contiguous buckets, scalar
//                         scan-and-match            [LAW 3: separate multiplier]
//   S2 +simd            : S1 + explicit NEON SIMD over the contiguous bucket
//                         [LAW 1: layout unlocks SIMD — impossible on S0]
//   S3 +batch16         : S2 + 16-probe issue-then-use staging  [LAW 2 class A]
//   S4 +prefetch        : S2 + software prefetch, distance D    [LAW 2 class B]
//   S5 +batch+prefetch  : S2 + both latency-hiders — saturation-cancellation
//                         check: LAW 2 predicts composed gain = max(S3,S4),
//                         NOT S3*S4 (batch and prefetch are the SAME bottleneck
//                         class: dependent-load latency hiding).
//
// Base: experiments/benchmarks/ Sattolo-fixed harnesses (grep SATTOLO): same
// xorshift seed 88172645463325252, same build (identical keys/probes/work),
// same sink-verify discipline as bench.c / e2f_layout.c / hashjoin_variants.c.
// NOTE on the rho-cycle audit (phase5): this workload contains no random-
// mapping pointer chase (bucket chains are <=~2 hops); the Sattolo discipline
// is inherited via the shared xorshift/seed and the fixed-probe-stream design
// (stream built once, then reused read-only for every rep of every stage).
//
// Single-core purity: one thread, no OpenMP, no atomics; QoS clamped to
// USER_INTERACTIVE (EV-1) to avoid E-core scheduling; the macOS E/P-core
// no-pinning confound remains named (phase4/SYNTHESIS §3).
//
// Build: cc -O2 -funroll-loops -o c5_portfolio c5_portfolio.c
// Run:   ./c5_portfolio > reps.csv   (stderr carries sink checks)
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <arm_neon.h>
#ifdef __APPLE__
#include <pthread.h>
#endif

#define NBUCK   (1 << 18)      // 256K buckets, avg chain 8
#define POOL    (1 << 21)      // 2M entries (16 MB keys + 16 MB vals > L2)
#define NPROBES (1 << 20)      // 1M probes per rep per stage
#define REPS    7
#define K       16             // batch width (E2c/E2f best)
#define PD      16             // prefetch distance (probes)
#define HITRAT  4              // every HITRAT-th probe hits a stored key

static unsigned long long rs = 88172645463325252ULL; /* SATTOLO-lineage seed */
static unsigned long long xs(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }
static double now(void) { struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts); return ts.tv_sec * 1e9 + ts.tv_nsec; }
static inline unsigned bucket_of(unsigned k) { return (k * 2654435761u) & (NBUCK - 1); }

// ---- data: identical build for every stage -------------------------------
static int head[NBUCK], nxt[POOL], used = 0;      // S0 chained layout
static unsigned key0[POOL], val0[POOL];
static int row[NBUCK + 1];                        // S1+ CSR layout
static unsigned ckey[POOL], cval[POOL];
static unsigned probes[NPROBES];

static void build_data(void) {
    for (int i = 0; i < NBUCK; i++) head[i] = -1;
    used = 0;
    for (int i = 0; i < POOL; i++) {
        unsigned k = (unsigned)xs();
        unsigned b = bucket_of(k);
        key0[used] = k; val0[used] = 1; nxt[used] = head[b]; head[b] = used; used++;
    }
    for (int i = 0; i <= NBUCK; i++) row[i] = 0;
    for (int i = 0; i < POOL; i++) row[bucket_of(key0[i]) + 1]++;
    for (int i = 0; i < NBUCK; i++) row[i + 1] += row[i];
    int *cur = malloc(NBUCK * sizeof *cur);
    for (int i = 0; i < NBUCK; i++) cur[i] = row[i];
    for (int i = 0; i < POOL; i++) {
        unsigned b = bucket_of(key0[i]);
        int pos = cur[b]++;
        ckey[pos] = key0[i]; cval[pos] = val0[i];
    }
    free(cur);
    for (int i = 0; i < NPROBES; i++)
        probes[i] = (i % HITRAT == 0) ? key0[xs() & (POOL - 1)] : (unsigned)xs();
}

// ---- S0: chained baseline ------------------------------------------------
static unsigned long long probe_chain(const unsigned *p) {
    unsigned long long acc = 0;
    for (int i = 0; i < NPROBES; i++) {
        unsigned k = p[i], s = 0;
        for (int e = head[bucket_of(k)]; e != -1; e = nxt[e])
            if (key0[e] == k) s += val0[e];
        acc += s;
    }
    return acc;
}

// ---- S1: CSR contiguous buckets, scalar scan-and-match -------------------
static unsigned long long probe_csr(const unsigned *p) {
    unsigned long long acc = 0;
    for (int i = 0; i < NPROBES; i++) {
        unsigned k = p[i];
        unsigned s = 0;
        for (int e = row[bucket_of(k)]; e < row[bucket_of(k) + 1]; e++)
            if (ckey[e] == k) s += cval[e];
        acc += s;
    }
    return acc;
}

// ---- NEON 4-wide scan of one bucket (shared by S2..S5) --------------------
static inline unsigned simd_bucket(unsigned k, int lo, int hi) {
    uint32x4_t vk = vdupq_n_u32(k);
    uint32x4_t vs = vdupq_n_u32(0);
    int e = lo;
    for (; e + 4 <= hi; e += 4) {
        uint32x4_t kk = vld1q_u32(&ckey[e]);
        uint32x4_t mm = vceqq_u32(kk, vk);
        vs = vaddq_u32(vs, vandq_u32(vld1q_u32(&cval[e]), mm)); /* ADD-acc: duplicate keys kept */
    }
    unsigned t[4]; vst1q_u32(t, vs);
    unsigned s = t[0] + t[1] + t[2] + t[3];
    for (; e < hi; e++) if (ckey[e] == k) s += cval[e];   /* scalar tail */
    return s;
}

// ---- S2: CSR + explicit SIMD ---------------------------------------------
static unsigned long long probe_csr_simd(const unsigned *p) {
    unsigned long long acc = 0;
    for (int i = 0; i < NPROBES; i++) {
        unsigned k = p[i];
        unsigned b = bucket_of(k);
        acc += simd_bucket(k, row[b], row[b + 1]);
    }
    return acc;
}

// ---- S3: S2 + batch-16 issue-then-use -------------------------------------
static unsigned long long probe_csr_simd_batch(const unsigned *p) {
    unsigned long long acc = 0;
    for (int i = 0; i < NPROBES; i += K) {
        int lo[K], hi[K];
        for (int j = 0; j < K; j++) {          /* issue: all K bucket ranges */
            unsigned b = bucket_of(p[i + j]);
            lo[j] = row[b]; hi[j] = row[b + 1];
        }
        for (int j = 0; j < K; j++)            /* use: SIMD scan each bucket */
            acc += simd_bucket(p[i + j], lo[j], hi[j]);
    }
    return acc;
}

// ---- S4: S2 + software prefetch (distance PD) ----------------------------
static unsigned long long probe_csr_simd_prefetch(const unsigned *p) {
    unsigned long long acc = 0;
    for (int i = -PD; i < NPROBES; i++) {
        if (i + PD < NPROBES) {
            unsigned bf = bucket_of(p[i + PD]);
            __builtin_prefetch(&row[bf], 0, 1);
            __builtin_prefetch(&row[bf + 1], 0, 1);
        }
        if (i >= 0) {
            unsigned k = p[i];
            unsigned b = bucket_of(k);
            acc += simd_bucket(k, row[b], row[b + 1]);
        }
    }
    return acc;
}

// ---- S5: S2 + batch-16 AND prefetch (saturation-cancellation check) ------
static unsigned long long probe_csr_simd_batch_prefetch(const unsigned *p) {
    unsigned long long acc = 0;
    for (int i = -PD; i < NPROBES; i += K) {
        for (int j = 0; j < K; j++)
            if (i + PD + j < NPROBES) {
                unsigned bf = bucket_of(p[i + PD + j]);
                __builtin_prefetch(&row[bf], 0, 1);
                __builtin_prefetch(&row[bf + 1], 0, 1);
            }
        if (i < 0) continue;
        int lo[K], hi[K];
        for (int j = 0; j < K; j++) {
            unsigned b = bucket_of(p[i + j]);
            lo[j] = row[b]; hi[j] = row[b + 1];
        }
        for (int j = 0; j < K; j++)
            acc += simd_bucket(p[i + j], lo[j], hi[j]);
    }
    return acc;
}

static int cmpd(const void *a, const void *b) {
    double x = *(const double *)a, y = *(const double *)b;
    return (x > y) - (x < y);
}

int main(void) {
#ifdef __APPLE__
    pthread_set_qos_class_self_np(QOS_CLASS_USER_INTERACTIVE, 0); /* EV-1 clamp */
#endif
    build_data();

    const char *names[6] = { "S0_chain", "S1_csr", "S2_csr_simd",
                             "S3_csr_simd_batch16", "S4_csr_simd_prefetch",
                             "S5_csr_simd_batch16_prefetch" };
    unsigned long long (*fns[6])(const unsigned *) = {
        probe_chain, probe_csr, probe_csr_simd,
        probe_csr_simd_batch, probe_csr_simd_prefetch,
        probe_csr_simd_batch_prefetch };

    double times[6][REPS];
    unsigned long long sinks[6];

    /* warm-up rep (not recorded): fault everything in, verify sinks once */
    for (int s = 0; s < 6; s++) sinks[s] = fns[s](probes);
    for (int s = 1; s < 6; s++)
        if (sinks[s] != sinks[0]) {
            fprintf(stderr, "SINK MISMATCH %s: %llu vs %llu\n", names[s], sinks[s], sinks[0]);
            return 1;
        }
    fprintf(stderr, "sink check: all 6 stages identical = %llu\n", sinks[0]);

    printf("# C5 composed portfolio — hash-join probe, single thread, Apple M3, cc -O2\n");
    printf("# 6 stages x 7 recorded reps (1 warm-up), identical keys/probes/work, sink-verified\n");
    printf("stage,rep,ms\n");
    for (int r = 0; r < REPS; r++)
        for (int s = 0; s < 6; s++) {           /* interleave stages per rep */
            double t0 = now();
            unsigned long long a = fns[s](probes);
            double t1 = now();
            if (a != sinks[s]) { fprintf(stderr, "SINK DRIFT %s rep %d\n", names[s], r); return 1; }
            times[s][r] = (t1 - t0) / 1e6;
            printf("%s,%d,%.3f\n", names[s], r, times[s][r]);
        }

    /* medians (D8 standard: report the median, keep raw for Welch A/B) */
    double med[6];
    for (int s = 0; s < 6; s++) {
        double c[REPS]; memcpy(c, times[s], sizeof c);
        qsort(c, REPS, sizeof *c, cmpd);
        med[s] = c[REPS / 2];
    }
    fprintf(stderr, "medians(ms): S0 %.2f | S1 %.2f (x%.2f) | S2 %.2f (x%.2f cum) | "
            "S3 %.2f | S4 %.2f | S5 %.2f\n",
            med[0], med[1], med[0] / med[1], med[2], med[0] / med[2],
            med[3], med[4], med[5]);
    fprintf(stderr, "law2 max-composed (S0/best of S3,S4) = %.2fx ; illegal product S3/S2 x S4/S2 = %.2fx ; "
            "saturation check S5 vs best(S3,S4): %.2f\n",
            med[0] / (med[3] < med[4] ? med[3] : med[4]),
            (med[3] / med[2]) * (med[4] / med[2]), med[5] / (med[3] < med[4] ? med[3] : med[4]));
    return 0;
}
