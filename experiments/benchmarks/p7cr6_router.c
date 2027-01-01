// P7-C-R6 — THE THREE-PREDICATE REGIME-ROUTER GRID FALSIFIER.
//
// Implements and measures P7-auto6 §A7's selector S1: a lookup table over
// (footprint F, dependency-depth D, regime R) that routes each input to a
// law-legal arm bundle (BASE / L / LS / LSB / LSP / LSBP / DEL) across four
// workload families (hash-join probe, KV point lookup, BFS, scan), on a 22-cell
// grid. Compares the router against (a) a static default arm (LS everywhere),
// (b) the best single static arm per workload (SBS-global), and (c) the
// per-cell oracle (best arm). Prices the router's own feature extraction.
//
// EVERYTHING here is fixed by phase7/raw/p7cr6_prereg.md (written first,
// incl. dated amendments A1-A4): arms, grid, router table, thresholds,
// kill conditions. The router table encodes PUBLISHED PRIOR measurements
// (C1/C2/C4/C5 + P7-auto6 A6); this run is its falsification test.
//
// Predecessors reused verbatim in structure and discipline:
//   c5_portfolio.c  (hj chain/CSR/SIMD/batch16/prefetch16 arms, sink discipline)
//   c1_ladder.c     (kv aos/soa/simd/batch32+pf arms; bfs linked/CSR arms)
//   c4_comp.c       (perfect-hash deletion arm, dense-domain construction,
//                    transformed-key sentinel safety, CPU-time protocol)
//
// Verification standard (fail-closed, c1/c2/c4/c5 discipline): per cell, all
// arms produce an identical order-independent sink (value-sum ^ hits<<32, or
// acc/reached/levels for BFS, or sum for scan) on the warm-up pass AND every
// timed rep; program exits 1 on any drift. Hits gate where preregistered.
//
// Single-core purity: one thread, no OpenMP, no atomics. QoS clamped to
// USER_INTERACTIVE (EV-1) + run under `taskpolicy -c utility` (d8-os5).
// No random-permutation chase anywhere (Sattolo/rho note as c2/c4/c5: dense-
// domain selection is a partial Fisher-Yates SELECTION shuffle, not a chase).
//
// Build: cc -O2 -funroll-loops -arch arm64 -o p7cr6_router p7cr6_router.c
// Run:   taskpolicy -c utility ./p7cr6_router > phase7/raw/p7cr6_runs.csv 2> phase7/raw/p7cr6_sinks.txt
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <sys/resource.h>
#include <sys/sysctl.h>

#if defined(__ARM_NEON) || defined(__aarch64__)
#include <arm_neon.h>
#define HAVE_NEON 1
#endif

#ifdef __APPLE__
#include <pthread.h>
#endif

// ---------------------------------------------------------------- protocol --
static unsigned long long rs = 88172645463325252ULL; /* SATTOLO-lineage seed */
static unsigned long long xs(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }
static double wall_ns(void) { struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts); return ts.tv_sec * 1e9 + ts.tv_nsec; }
static double cpu_ms(void) {             /* PRIMARY metric (d8-os5) */
    struct rusage ru; getrusage(RUSAGE_SELF, &ru);
    return (ru.ru_utime.tv_sec + ru.ru_stime.tv_sec) * 1e3
         + (ru.ru_utime.tv_usec + ru.ru_stime.tv_usec) / 1e3;
}
static double load1(void) { double a[3]; if (getloadavg(a, 3) < 1) return -1.0; return a[0]; }
static double l2_bytes(void) {
    uint64_t v = 0; size_t sz = sizeof v;
    if (sysctlbyname("hw.perflevel0.l2cachesize", &v, &sz, NULL, 0) != 0 || v == 0) v = 16777216ULL;
    return (double)v;
}
#define KVAL(x)   ((x) ^ 0x9E3779B9u)
#define SENT      0xFFFFFFFFu              /* KVAL(k)==SENT impossible for k<2^31 (c4 gate) */
#define REPS      5
#define SAMPLE_N  1024                     /* f2/f3 sample size (prereg) */
#define DEEP_HOPS 2.0                       /* f2 threshold (prereg) */
#define DENSE_MAX_KEY (1u << 24)            /* f3 threshold (prereg) */

// ---------------------------------------------------------------- workloads --
enum { W_HJ = 0, W_KV, W_BFS, W_SCAN, NWORK };
static const char *wnames[NWORK] = { "hj", "kv", "bfs", "scan" };

// bundle classes (prereg §2); per-workload concrete arms below
enum { B_BASE = 0, B_L, B_LS, B_LSB, B_LSP, B_LSBP, B_DEL, NBUNDLE };
static const char *bnames[NBUNDLE] = { "BASE", "L", "LS", "LSB", "LSP", "LSBP", "DEL" };

// arms per workload: bitmap of which bundles exist (prereg §2 table)
static const int bundle_exists[NWORK][NBUNDLE] = {
    /* hj  */ { 1, 1, 1, 1, 1, 0, 1 },
    /* kv  */ { 1, 1, 1, 0, 0, 1, 1 },
    /* bfs */ { 1, 1, 1, 0, 0, 1, 0 },
    /* scan*/ { 1, 1, 1, 0, 0, 0, 0 },
};
static int arm_index[NWORK][NBUNDLE];       /* bundle -> arm slot (or -1) */
static int narms[NWORK];

// -------------------------------------------------------------- HJ (c5/c4) --
#define HJ_S_POOL 18                         /* POOL = 2^18 (prereg A3) */
#define HJ_L_POOL 23                         /* POOL = 2^23 */
static unsigned hj_pool, hj_nbuck, hj_dom, hj_nprobe;
static int hj_dense;                         /* R axis (grid label) */
static int *hj_head;                         /* BASE chain */
static unsigned *hj_key0, *hj_val0; static int *hj_nxt;
static int *hj_row;                          /* L/LS/LSB/LSP CSR */
static unsigned *hj_ckey, *hj_cval;
static unsigned *hj_ph;                      /* DEL (dense cells only) */
static unsigned *hj_probes, *hj_inskeys;
static unsigned char *hj_dommark;
static inline unsigned hj_bucket(unsigned k) { return (k * 2654435761u) & (hj_nbuck - 1); }
#define HJ_DOMMASK (hj_dom - 1u)

static unsigned long long hj_chain(unsigned *H) {
    unsigned long long s = 0; unsigned h = 0;
    for (unsigned i = 0; i < hj_nprobe; i++) {
        unsigned k = hj_probes[i]; int e;
        for (e = hj_head[hj_bucket(k)]; e != -1; e = hj_nxt[e])
            if (hj_key0[e] == k) { s += hj_val0[e]; h++; break; }
    }
    *H = h; return s;
}
static unsigned long long hj_csr(unsigned *H) {
    unsigned long long s = 0; unsigned h = 0;
    for (unsigned i = 0; i < hj_nprobe; i++) {
        unsigned k = hj_probes[i], b = hj_bucket(k);
        for (int e = hj_row[b]; e < hj_row[b + 1]; e++)
            if (hj_ckey[e] == k) { s += hj_cval[e]; h++; }
    }
    *H = h; return s;
}
static inline unsigned hj_simd_bucket(unsigned k, int lo, int hi) {
#ifdef HAVE_NEON
    uint32x4_t vk = vdupq_n_u32(k); uint32x4_t vs = vdupq_n_u32(0);
    int e = lo;
    for (; e + 4 <= hi; e += 4) {
        uint32x4_t kk = vld1q_u32(&hj_ckey[e]);
        uint32x4_t mm = vceqq_u32(kk, vk);
        vs = vaddq_u32(vs, vandq_u32(vld1q_u32(&hj_cval[e]), mm)); /* ADD-acc: duplicates kept */
    }
    unsigned t[4]; vst1q_u32(t, vs);
    unsigned s = t[0] + t[1] + t[2] + t[3];
    for (; e < hi; e++) if (hj_ckey[e] == k) { s += hj_cval[e]; }
    return s;
#else
    unsigned s = 0;
    for (int e = lo; e < hi; e++) if (hj_ckey[e] == k) s += hj_cval[e];
    return s;
#endif
}
static unsigned long long hj_csr_simd(unsigned *H) {
    unsigned long long s = 0; unsigned h = 0;
    for (unsigned i = 0; i < hj_nprobe; i++) {
        unsigned k = hj_probes[i], b = hj_bucket(k);
        unsigned sb = hj_simd_bucket(k, hj_row[b], hj_row[b + 1]);
        if (sb) h++;                       /* distinct keys: nonzero <=> exactly one match (c4) */
        s += sb;
    }
    *H = h; return s;
}
#define HJ_K 16
static unsigned long long hj_csr_batch16(unsigned *H) {
    unsigned long long s = 0; unsigned h = 0;
    for (unsigned i = 0; i < hj_nprobe; i += HJ_K) {
        int lo[HJ_K], hi[HJ_K];
        for (int j = 0; j < HJ_K; j++) { unsigned b = hj_bucket(hj_probes[i + j]); lo[j] = hj_row[b]; hi[j] = hj_row[b + 1]; }
        for (int j = 0; j < HJ_K; j++) {
            unsigned sb = hj_simd_bucket(hj_probes[i + j], lo[j], hi[j]);
            if (sb) h++; s += sb;
        }
    }
    *H = h; return s;
}
#define HJ_PD 16
static unsigned long long hj_csr_pref16(unsigned *H) {
    unsigned long long s = 0; unsigned h = 0;
    for (int i = -HJ_PD; i < (int)hj_nprobe; i++) {
        if (i + HJ_PD < (int)hj_nprobe) {
            unsigned bf = hj_bucket(hj_probes[i + HJ_PD]);
            __builtin_prefetch(&hj_row[bf], 0, 1);
            __builtin_prefetch(&hj_ckey[hj_row[bf]], 0, 1);
        }
        if (i >= 0) {
            unsigned k = hj_probes[i], b = hj_bucket(k);
            unsigned sb = hj_simd_bucket(k, hj_row[b], hj_row[b + 1]);
            if (sb) h++; s += sb;
        }
    }
    *H = h; return s;
}
static unsigned long long hj_ph_arm(unsigned *H) {
    unsigned long long s = 0; unsigned h = 0;
    for (unsigned i = 0; i < hj_nprobe; i++) {
        unsigned v = hj_ph[hj_probes[i]];
        if (v != SENT) { s += v; h++; }
    }
    *H = h; return s;
}

static void hj_build(unsigned pool_bits, unsigned deep, unsigned dense) {
    hj_pool = 1u << pool_bits;
    hj_nbuck = deep ? (hj_pool >> 3) : hj_pool;   /* chain ~8 vs ~1 (prereg) */
    hj_dom = hj_pool << 1;                        /* dense domain = 2x pool (c4) */
    hj_dense = (int)dense;
    hj_inskeys = malloc(4u * hj_pool);
    hj_probes  = malloc(4u * hj_nprobe);
    hj_head = malloc(sizeof(int) * hj_nbuck);
    hj_key0 = malloc(4u * hj_pool); hj_val0 = malloc(4u * hj_pool); hj_nxt = malloc(4u * hj_pool);
    hj_row = malloc((hj_nbuck + 1) * sizeof(int));
    hj_ckey = malloc(4u * hj_pool); hj_cval = malloc(4u * hj_pool);
    hj_dommark = calloc(hj_dom, 1);
    unsigned *dom = malloc(4u * hj_dom);
    for (unsigned i = 0; i < hj_dom; i++) dom[i] = i;
    for (unsigned i = 0; i < hj_pool; i++) {       /* partial FY selection shuffle */
        unsigned j = i + (unsigned)(xs() % (hj_dom - i));
        unsigned t = dom[i]; dom[i] = dom[j]; dom[j] = t;
    }
    for (unsigned i = 0; i < hj_pool; i++) { hj_inskeys[i] = dom[i]; hj_dommark[dom[i]] = 1; }
    free(dom);
    for (unsigned i = 0; i < hj_pool; i++)         /* c4 sentinel-safety gate */
        if (KVAL(hj_inskeys[i]) == 0u || KVAL(hj_inskeys[i]) == SENT) {
            fprintf(stderr, "BUILD ABORT hj: key %u collides with encoding\n", hj_inskeys[i]); exit(3);
        }
    for (unsigned b = 0; b < hj_nbuck; b++) hj_head[b] = -1;
    for (unsigned i = 0; i <= hj_nbuck; i++) hj_row[i] = 0;
    for (unsigned i = 0; i < hj_pool; i++) {
        unsigned k = hj_inskeys[i], b = hj_bucket(k);
        hj_key0[i] = k; hj_val0[i] = KVAL(k); hj_nxt[i] = hj_head[b]; hj_head[b] = (int)i;
        hj_row[b + 1]++;
    }
    for (unsigned b = 0; b < hj_nbuck; b++) hj_row[b + 1] += hj_row[b];
    int *cur = malloc((hj_nbuck) * sizeof(int));
    for (unsigned b = 0; b < hj_nbuck; b++) cur[b] = hj_row[b];
    for (unsigned i = 0; i < hj_pool; i++) {
        unsigned b = hj_bucket(hj_inskeys[i]);
        int pos = cur[b]++; hj_ckey[pos] = hj_inskeys[i]; hj_cval[pos] = KVAL(hj_inskeys[i]);
    }
    free(cur);
    for (unsigned long long i = 0; i < hj_nprobe; i++) {   /* exact 25% hits */
        if (i % 4 == 0) hj_probes[i] = hj_inskeys[xs() & (hj_pool - 1)];
        else if (hj_dense) { unsigned k; do { k = xs() & HJ_DOMMASK; } while (hj_dommark[k]); hj_probes[i] = k; }
        else hj_probes[i] = (unsigned)xs();        /* sparse: full-range; false-hit rate ~pool/2^32 ≈ 0 */
    }
}

static void hj_build_ph(void) {
    hj_ph = malloc(4u * hj_dom);
    memset(hj_ph, 0xFF, 4u * hj_dom);
    for (unsigned i = 0; i < hj_pool; i++) hj_ph[hj_inskeys[i]] = KVAL(hj_inskeys[i]);
}

static void hj_free(void) {
    free(hj_head); free(hj_key0); free(hj_val0); free(hj_nxt); free(hj_row);
    free(hj_ckey); free(hj_cval); if (hj_ph) free(hj_ph); free(hj_probes);
    free(hj_inskeys); free(hj_dommark); hj_ph = NULL;
}

// f2 for hj: mean CSR bucket scan length over 1024 sampled probes (the actual
// dependent-scan depth the arms pay)
static double hj_feat_depth(void) {
    unsigned long long hops = 0;
    for (int s = 0; s < SAMPLE_N; s++) {
        unsigned k = hj_probes[xs() & (hj_nprobe - 1)], b = hj_bucket(k);
        hops += (unsigned long long)(hj_row[b + 1] - hj_row[b]);
    }
    return (double)hops / SAMPLE_N;
}
// f3 for hj/kv: 1024-probe max-key range test (prereg threshold 2^24)
static int feat_dense_from_probes(const unsigned *p, unsigned n) {
    unsigned mx = 0;
    for (int s = 0; s < SAMPLE_N; s++) { unsigned k = p[xs() & (n - 1)]; if (k > mx) mx = k; }
    return mx < DENSE_MAX_KEY;
}

// -------------------------------------------------------------- KV (c1/c2) --
#define KV_S_NKEYS 17                        /* nkeys = 2^17 (prereg A1/A3) */
#define KV_L_NKEYS 20
static unsigned kv_nkeys, kv_slots, kv_slots_bits, kv_nprobe, kv_dom;
static int kv_dense;
typedef struct { unsigned k, v; } Ent8;
static Ent8 *kv_taos;                        /* BASE aos */
static unsigned *kv_skey, *kv_sval;          /* L/LS/LSBP soa (transformed keys) */
static unsigned *kv_ph;                      /* DEL (dense only) */
static unsigned *kv_probes, *kv_inskeys;
static unsigned char *kv_dommark;
#define KV_KEMPTY 0u                          /* slots hold TRANSFORMED keys; 0 unreachable (c4) */
static inline unsigned kv_hash(unsigned kk) { return (kk * 2654435761u) >> (32 - kv_slots_bits); }
#define KV_DOMMASK (kv_dom - 1u)

static void kv_build(unsigned nkeys_bits, unsigned deep, unsigned dense) {
    kv_nkeys = 1u << nkeys_bits;
    kv_slots_bits = nkeys_bits + (deep ? 1 : 2);      /* LF 0.5 deep / 0.25 shallow (prereg A1) */
    kv_slots = 1u << kv_slots_bits;
    kv_dom = kv_nkeys * 2u;                           /* dense domain 2x keys (c2) */
    kv_nprobe = nkeys_bits >= 20 ? (1u << 20) : (1u << 18);
    kv_dense = (int)dense;
    kv_taos = malloc(sizeof(Ent8) * kv_slots);
    kv_skey = malloc(4u * kv_slots); kv_sval = malloc(4u * kv_slots);
    kv_inskeys = malloc(4u * kv_nkeys);
    kv_probes = malloc(4u * kv_nprobe);
    kv_dommark = calloc(kv_dom, 1);
    for (unsigned i = 0; i < kv_slots; i++) { kv_taos[i].k = KV_KEMPTY; kv_skey[i] = KV_KEMPTY; }
    unsigned n = 0;
    if (dense) {
        unsigned *dom = malloc(4u * kv_dom);
        for (unsigned i = 0; i < kv_dom; i++) dom[i] = i;
        for (unsigned i = 0; i < kv_nkeys; i++) {     /* partial FY selection shuffle */
            unsigned j = i + (unsigned)(xs() % (kv_dom - i));
            unsigned t = dom[i]; dom[i] = dom[j]; dom[j] = t;
        }
        for (unsigned i = 0; i < kv_nkeys; i++) { kv_inskeys[i] = dom[i]; kv_dommark[dom[i]] = 1; }
        free(dom);
        n = kv_nkeys;
        for (unsigned i = 0; i < kv_nkeys; i++) {     /* fill both layouts identically */
            unsigned k = kv_inskeys[i], kk = KVAL(k), j = kv_hash(kk);
            while (kv_taos[j].k != KV_KEMPTY) j = (j + 1) & (kv_slots - 1);
            kv_taos[j].k = kk; kv_taos[j].v = kk; kv_skey[j] = kk; kv_sval[j] = kk;
        }
    } else {
        /* sparse: unique random u32 keys, deduped by the OA table itself; the
           dedup pass IS the insertion (both layouts written together) */
        while (n < kv_nkeys) {
            unsigned k = (unsigned)xs(), kk = KVAL(k);
            if (kk == KV_KEMPTY || kk == SENT) continue;
            unsigned j = kv_hash(kk), guard = 0;
            while (kv_skey[j] != KV_KEMPTY) {
                if (kv_skey[j] == kk) break;          /* duplicate: skip */
                j = (j + 1) & (kv_slots - 1);
                if (++guard > kv_slots) { fprintf(stderr, "BUILD ABORT kv: table full\n"); exit(3); }
            }
            if (kv_skey[j] == KV_KEMPTY) { kv_skey[j] = kk; kv_sval[j] = kk; kv_taos[j].k = kk; kv_taos[j].v = kk; kv_inskeys[n++] = k; }
        }
    }
    for (unsigned i = 0; i < kv_nkeys; i++)           /* sentinel-safety gate (c4) */
        if (KVAL(kv_inskeys[i]) == 0u || KVAL(kv_inskeys[i]) == SENT) { fprintf(stderr, "BUILD ABORT kv encoding\n"); exit(3); }
    for (unsigned long long i = 0; i < kv_nprobe; i++) {
        if (i % 4 == 0) kv_probes[i] = kv_inskeys[xs() & (kv_nkeys - 1)];
        else if (kv_dense) { unsigned k; do { k = xs() & KV_DOMMASK; } while (kv_dommark[k]); kv_probes[i] = k; }
        else kv_probes[i] = (unsigned)xs();
    }
}
static void kv_build_ph(void) {
    kv_ph = malloc(4u * kv_dom);
    memset(kv_ph, 0xFF, 4u * kv_dom);
    for (unsigned i = 0; i < kv_nkeys; i++) kv_ph[kv_inskeys[i]] = KVAL(kv_inskeys[i]);
}
static void kv_free(void) {
    free(kv_taos); free(kv_skey); free(kv_sval); if (kv_ph) free(kv_ph);
    free(kv_probes); free(kv_inskeys); free(kv_dommark); kv_ph = NULL;
}
static unsigned long long kv_aos(unsigned *H) {
    unsigned long long s = 0; unsigned h = 0;
    for (unsigned i = 0; i < kv_nprobe; i++) {
        unsigned kk = KVAL(kv_probes[i]), j = kv_hash(kk);
        while (1) {
            unsigned sk = kv_taos[j].k;
            if (sk == kk) { s += kv_taos[j].v; h++; break; }
            if (sk == KV_KEMPTY) break;
            j = (j + 1) & (kv_slots - 1);
        }
    }
    *H = h; return s;
}
static unsigned long long kv_soa(unsigned *H) {
    unsigned long long s = 0; unsigned h = 0;
    for (unsigned i = 0; i < kv_nprobe; i++) {
        unsigned kk = KVAL(kv_probes[i]), j = kv_hash(kk);
        while (1) {
            unsigned sk = kv_skey[j];
            if (sk == kk) { s += kv_sval[j]; h++; break; }
            if (sk == KV_KEMPTY) break;
            j = (j + 1) & (kv_slots - 1);
        }
    }
    *H = h; return s;
}
static unsigned kv_resolve_soa(unsigned kk, unsigned j, unsigned *h) {
    unsigned s = 0;
    while (1) {
        unsigned sk = kv_skey[j];
        if (sk == kk) { s += kv_sval[j]; (*h)++; return s; }
        if (sk == KV_KEMPTY) return s;
        j = (j + 1) & (kv_slots - 1);
    }
}
static unsigned long long kv_soa_simd(unsigned *H) {
    unsigned long long s = 0; unsigned h = 0;
    for (unsigned i = 0; i < kv_nprobe; i++) {
        unsigned kk = KVAL(kv_probes[i]), j = kv_hash(kk);
        /* ASan fix (bring-up): the 4-wide window must never read past the last
           real slot; a probe chain reaching the tail resolves scalarly with
           wrap, exactly like the scalar arm (kv_soa). */
        while (j + 4 <= kv_slots) {
#ifdef HAVE_NEON
            uint32x4_t ks = vld1q_u32(&kv_skey[j]);
            uint32x4_t m = vorrq_u32(vceqq_u32(ks, vdupq_n_u32(kk)),
                                     vceqq_u32(ks, vdupq_n_u32(KV_KEMPTY)));
            if (!vmaxvq_u32(m)) { j += 4; continue; }
#endif
            break;
        }
        s += kv_resolve_soa(kk, j, &h);
    }
    *H = h; return s;
}
static unsigned long long kv_soa_batch32_pf(unsigned *H) {
    unsigned long long s = 0; unsigned h = 0;
    const unsigned K = 32;
    for (unsigned i = 0; i < kv_nprobe; i += K) {
        unsigned idx[K];
        for (unsigned j = 0; j < K && i + j < kv_nprobe; j++) {
            idx[j] = kv_hash(KVAL(kv_probes[i + j]));
            __builtin_prefetch(&kv_skey[idx[j]], 0, 1);
        }
        for (unsigned j = 0; j < K && i + j < kv_nprobe; j++) {
            unsigned kk = KVAL(kv_probes[i + j]), jj = idx[j];
            /* ASan fix: same tail-safety as kv_soa_simd */
            while (jj + 4 <= kv_slots) {
#ifdef HAVE_NEON
                uint32x4_t ks = vld1q_u32(&kv_skey[jj]);
                uint32x4_t m = vorrq_u32(vceqq_u32(ks, vdupq_n_u32(kk)),
                                         vceqq_u32(ks, vdupq_n_u32(KV_KEMPTY)));
                if (!vmaxvq_u32(m)) { jj += 4; continue; }
#endif
                break;
            }
            s += kv_resolve_soa(kk, jj, &h);
        }
    }
    *H = h; return s;
}
static unsigned long long kv_ph_arm(unsigned *H) {
    unsigned long long s = 0; unsigned h = 0;
    for (unsigned i = 0; i < kv_nprobe; i++) {
        unsigned v = kv_ph[kv_probes[i]];
        if (v != SENT) { s += v; h++; }
    }
    *H = h; return s;
}
static double kv_feat_depth(void) {
    unsigned long long hops = 0;
    for (int s = 0; s < SAMPLE_N; s++) {
        unsigned kk = KVAL(kv_probes[xs() & (kv_nprobe - 1)]), j = kv_hash(kk), d = 0;
        while (1) {
            unsigned sk = kv_skey[j]; d++;
            if (sk == kk || sk == KV_KEMPTY) break;
            j = (j + 1) & (kv_slots - 1);
        }
        hops += d;
    }
    return (double)hops / SAMPLE_N;
}

// ------------------------------------------------------------- BFS (c1) -----
#define BFS_S_NV 17
#define BFS_L_NV 20
static unsigned bfs_nv, bfs_deg, bfs_ne; static int bfs_src; /* int: -1 sentinel must be signed (bring-up bug: unsigned made the search loop dead) */
static int *bfs_lhead; typedef struct { int dst, nxt; } EdgeL; static EdgeL *bfs_ledges;
static int *bfs_row, *bfs_col, *bfs_dist, *bfs_fcur, *bfs_fnxt;

static void bfs_build(unsigned nv_bits, unsigned deg) {
    bfs_nv = 1u << nv_bits; bfs_deg = deg; bfs_ne = bfs_nv * bfs_deg;
    bfs_ledges = malloc(sizeof(EdgeL) * bfs_ne);
    bfs_lhead = malloc(4u * bfs_nv);
    bfs_row = malloc(4u * (bfs_nv + 1));
    bfs_col = malloc(4u * bfs_ne);
    for (unsigned v = 0; v < bfs_nv; v++) bfs_lhead[v] = -1;
    int *srctmp = malloc(4u * bfs_ne); int ec = 0;
    for (unsigned e = 0; e < bfs_ne; e++) {
        int a = (int)(xs() & (bfs_nv - 1)), b = (int)(xs() & (bfs_nv - 1));
        bfs_ledges[ec].dst = b; bfs_ledges[ec].nxt = bfs_lhead[a]; bfs_lhead[a] = ec;
        srctmp[ec] = a; bfs_col[ec] = b; ec++;
    }
    for (unsigned v = 0; v <= bfs_nv; v++) bfs_row[v] = 0;
    for (unsigned e = 0; e < bfs_ne; e++) bfs_row[srctmp[e] + 1]++;
    for (unsigned v = 0; v < bfs_nv; v++) bfs_row[v + 1] += bfs_row[v];
    int *cur = malloc(4u * bfs_nv);
    for (unsigned v = 0; v < bfs_nv; v++) cur[v] = bfs_row[v];
    for (unsigned e = 0; e < bfs_ne; e++) bfs_col[cur[srctmp[e]]++] = bfs_ledges[e].dst;
    free(srctmp); free(cur);
    bfs_dist = malloc(4u * bfs_nv); bfs_fcur = malloc(4u * bfs_nv); bfs_fnxt = malloc(4u * bfs_nv);
    bfs_src = -1;
    for (unsigned v = 0; v < bfs_nv; v++)
        if (bfs_lhead[v] != -1) { bfs_src = (int)v; break; }   /* first vertex with outgoing edges */
    fprintf(stderr, "[bfs_build] nv=%u deg=%u ne=%u src=%d\n", bfs_nv, bfs_deg, bfs_ne, bfs_src);
}
static void bfs_free(void) {
    free(bfs_ledges); free(bfs_lhead); free(bfs_row); free(bfs_col);
    free(bfs_dist); free(bfs_fcur); free(bfs_fnxt);
}
static void bfs_reset(void) { for (unsigned w = 0; w < bfs_nv; w++) bfs_dist[w] = -1; }

static unsigned long long bfs_linked(int *levels, unsigned long long *reached) {
    unsigned long long acc = 0; int cn = 0, nn = 0, level = 0; long long cnt = 0;
    bfs_fcur[cn++] = bfs_src; bfs_dist[bfs_src] = 0;
    while (cn) {
        nn = 0; level++;
        for (int i = 0; i < cn; i++) {
            int v = bfs_fcur[i];
            for (int e = bfs_lhead[v]; e != -1; e = bfs_ledges[e].nxt) {
                int u = bfs_ledges[e].dst;
                if (bfs_dist[u] == -1) { bfs_dist[u] = level; bfs_fnxt[nn++] = u; cnt++;
                    acc += (unsigned)u * 2654435761u + (unsigned)level; }
            }
        }
        int *t = bfs_fcur; bfs_fcur = bfs_fnxt; bfs_fnxt = t; cn = nn;
    }
    *levels = level; *reached = (unsigned long long)cnt; return acc;
}
static unsigned long long bfs_csr(int *levels, unsigned long long *reached) {
    unsigned long long acc = 0; int cn = 0, nn = 0, level = 0; long long cnt = 0;
    bfs_fcur[cn++] = bfs_src; bfs_dist[bfs_src] = 0;
    while (cn) {
        nn = 0; level++;
        for (int i = 0; i < cn; i++) {
            int v = bfs_fcur[i];
            for (int e = bfs_row[v]; e < bfs_row[v + 1]; e++) {
                int u = bfs_col[e];
                if (bfs_dist[u] == -1) { bfs_dist[u] = level; bfs_fnxt[nn++] = u; cnt++;
                    acc += (unsigned)u * 2654435761u + (unsigned)level; }
            }
        }
        int *t = bfs_fcur; bfs_fcur = bfs_fnxt; bfs_fnxt = t; cn = nn;
    }
    *levels = level; *reached = (unsigned long long)cnt; return acc;
}
static unsigned long long bfs_csr_simd(int *levels, unsigned long long *reached) {
    unsigned long long acc = 0; int cn = 0, nn = 0, level = 0; long long cnt = 0;
    bfs_fcur[cn++] = bfs_src; bfs_dist[bfs_src] = 0;
    while (cn) {
        nn = 0; level++;
        for (int i = 0; i < cn; i++) {
            int v = bfs_fcur[i];
            int st = bfs_row[v], en = bfs_row[v + 1], e = st;
#ifdef HAVE_NEON
            for (; e + 4 <= en; e += 4) {
                uint32x4_t cv = vld1q_u32((const unsigned *)&bfs_col[e]);
                unsigned cb[4]; vst1q_u32(cb, cv);
                int dd[4];
                for (int j = 0; j < 4; j++) dd[j] = bfs_dist[(int)cb[j]];
                int32x4_t dv = vld1q_s32(dd);
                uint32x4_t m = vceqq_s32(dv, vdupq_n_s32(-1));
                if (vmaxvq_u32(m)) {
                    for (int j = 0; j < 4; j++) {
                        int u = (int)cb[j];
                        if (bfs_dist[u] == -1) { bfs_dist[u] = level; bfs_fnxt[nn++] = u; cnt++;
                            acc += (unsigned)u * 2654435761u + (unsigned)level; }
                    }
                }
            }
#endif
            for (; e < en; e++) {
                int u = bfs_col[e];
                if (bfs_dist[u] == -1) { bfs_dist[u] = level; bfs_fnxt[nn++] = u; cnt++;
                    acc += (unsigned)u * 2654435761u + (unsigned)level; }
            }
        }
        int *t = bfs_fcur; bfs_fcur = bfs_fnxt; bfs_fnxt = t; cn = nn;
    }
    *levels = level; *reached = (unsigned long long)cnt; return acc;
}
static unsigned long long bfs_csr_b32pf(int *levels, unsigned long long *reached) {
    unsigned long long acc = 0; int cn = 0, nn = 0, level = 0; long long cnt = 0;
    bfs_fcur[cn++] = bfs_src; bfs_dist[bfs_src] = 0;
    const int K = 32;
    while (cn) {
        nn = 0; level++;
        for (int i = 0; i < cn; i += K) {
            int lim = (i + K < cn) ? i + K : cn;
            for (int j = i; j < lim; j++) __builtin_prefetch(&bfs_col[bfs_row[bfs_fcur[j]]], 0, 1);
            for (int j = i; j < lim; j++) {
                int v = bfs_fcur[j];
                int st = bfs_row[v], en = bfs_row[v + 1], e = st;
#ifdef HAVE_NEON
                for (; e + 4 <= en; e += 4) {
                    uint32x4_t cv = vld1q_u32((const unsigned *)&bfs_col[e]);
                    unsigned cb[4]; vst1q_u32(cb, cv);
                    for (int q = 0; q < 4; q++) {
                        int u = (int)cb[q];
                        if (bfs_dist[u] == -1) { bfs_dist[u] = level; bfs_fnxt[nn++] = u; cnt++;
                            acc += (unsigned)u * 2654435761u + (unsigned)level; }
                    }
                }
#endif
                for (; e < en; e++) {
                    int u = bfs_col[e];
                    if (bfs_dist[u] == -1) { bfs_dist[u] = level; bfs_fnxt[nn++] = u; cnt++;
                        acc += (unsigned)u * 2654435761u + (unsigned)level; }
                }
            }
        }
        int *t = bfs_fcur; bfs_fcur = bfs_fnxt; bfs_fnxt = t; cn = nn;
    }
    *levels = level; *reached = (unsigned long long)cnt; return acc;
}

// ------------------------------------------------------------- SCAN ---------
#define SCAN_S_N 18                          /* n = 2^18 records of 16 B (prereg A3) */
#define SCAN_L_N 22
typedef struct { unsigned f0, f1, f2, f3; } Rec;
static unsigned scan_n;
static Rec *scan_aos;
static unsigned *scan_f0, *scan_f1;
static unsigned long long scan_aos_arm(void) {
    unsigned long long s = 0;
    for (unsigned i = 0; i < scan_n; i++)
        if ((scan_aos[i].f0 & 3u) == 0) s += scan_aos[i].f1;
    return s;
}
static unsigned long long scan_soa_arm(void) {
    unsigned long long s = 0;
    for (unsigned i = 0; i < scan_n; i++)
        if ((scan_f0[i] & 3u) == 0) s += scan_f1[i];
    return s;
}
static unsigned long long scan_soa_simd_arm(void) {
    unsigned long long s = 0;
    unsigned i = 0;
#ifdef HAVE_NEON
    uint32x4_t v3 = vdupq_n_u32(3);
    for (; i + 4 <= scan_n; i += 4) {
        uint32x4_t f0 = vld1q_u32(&scan_f0[i]);
        uint32x4_t m = vceqq_u32(vandq_u32(f0, v3), vdupq_n_u32(0));
        uint32x4_t f1 = vld1q_u32(&scan_f1[i]);
        s += vaddlvq_u32(vandq_u32(f1, m));
    }
#endif
    for (; i < scan_n; i++) if ((scan_f0[i] & 3u) == 0) s += scan_f1[i];
    return s;
}
static void scan_build(unsigned n_bits) {
    scan_n = 1u << n_bits;
    scan_aos = malloc(sizeof(Rec) * scan_n);
    scan_f0 = malloc(4u * scan_n); scan_f1 = malloc(4u * scan_n);
    for (unsigned i = 0; i < scan_n; i++) {
        unsigned a = (unsigned)xs(), b = (unsigned)xs();
        scan_aos[i].f0 = a; scan_aos[i].f1 = b; scan_aos[i].f2 = 0; scan_aos[i].f3 = 0;
        scan_f0[i] = a; scan_f1[i] = b;
    }
}
static void scan_free(void) { free(scan_aos); free(scan_f0); free(scan_f1); }

// --------------------------------------------------------------- router -----
// f1: bytes touched during the timed probe phase, max over arms (prereg A3).
static double ws_bytes(int w) {
    switch (w) {
    case W_HJ: { double chain = 12.0*hj_pool + 4.0*hj_nbuck + 4.0*hj_nprobe;
                 double csr  = 8.0*hj_pool + 4.0*(hj_nbuck+1) + 4.0*hj_nprobe;
                 double ph   = 4.0*(double)hj_dom + 4.0*hj_nprobe;
                 double m = chain > csr ? chain : csr; return m > ph ? m : ph; }
    case W_KV: { double aos = 8.0*kv_slots + 4.0*kv_nprobe;
                 double soa = 8.0*kv_slots + 4.0*kv_nprobe;
                 double ph  = 4.0*(double)kv_dom + 4.0*kv_nprobe;
                 double m = aos > soa ? aos : soa; return m > ph ? m : ph; }
    case W_BFS:{ double linked = 8.0*bfs_ne + 4.0*bfs_nv + 12.0*bfs_nv;
                 double csr    = 8.0*bfs_ne + 12.0*bfs_nv;
                 double m = linked > csr ? linked : csr; return m; }
    case W_SCAN:{ double aos = 16.0*scan_n; double soa = 8.0*scan_n;
                  return aos > soa ? aos : soa; }
    }
    return 0;
}
// Router table v1 (prereg §5, fixed BEFORE this run) — inputs are the MEASURED
// features (f2 sampled hops, f3 sampled range test), not the grid labels.
static int route(int w, int f1_dram, double f2_hops, int f3_dense) {
    if (w == W_HJ || w == W_KV) {
        if (f3_dense && bundle_exists[w][B_DEL]) return B_DEL;   /* C2/C4: deletion overrides */
    }
    if (!f1_dram) {                                   /* F = S (fits L2) */
        if (w == W_HJ) return (f2_hops > DEEP_HOPS) ? B_LSB : B_LS;
        return B_LS;                                  /* kv, bfs, scan */
    }
    /* F = L (DRAM) */
    if (w == W_SCAN) return B_LS;                    /* streaming; hiders predicted ~1.0 (prereg §5) */
    if (w == W_HJ) return (f2_hops > DEEP_HOPS) ? B_LSB : B_LSP;  /* the table's gamble */
    return B_LSBP;                                    /* kv, bfs */
}
// feature extraction timing: f2+f3 (hj/kv) measured over ITERS iterations
#define FEAT_ITERS 200

// --------------------------------------------------------------- harness ----
typedef unsigned long long (*bfs_fn)(int *, unsigned long long *);
typedef unsigned long long (*scan_fn)(void);

static int cmpd(const void *a, const void *b) {
    double x = *(const double *)a, y = *(const double *)b;
    return (x > y) - (x < y);
}
static double median(const double *v, int n) {
    double *c = malloc(sizeof(double) * n);
    memcpy(c, v, sizeof(double) * n); qsort(c, n, sizeof *c, cmpd);
    double m = c[n/2]; free(c); return m;
}

typedef struct { double v[REPS]; } Reps;

// per-workload arm dispatch: bundle -> runnable
static unsigned long long hj_run(int arm, unsigned *hits) {
    unsigned long long s = 0; unsigned h = 0;
    switch (arm) {
    case B_BASE: s = hj_chain(&h); break;
    case B_L:    s = hj_csr(&h); break;
    case B_LS:   s = hj_csr_simd(&h); break;
    case B_LSB:  s = hj_csr_batch16(&h); break;
    case B_LSP:  s = hj_csr_pref16(&h); break;
    case B_DEL:  s = hj_ph_arm(&h); break;
    default: fprintf(stderr, "ROUTER ABORT: hj arm %d N/A\n", arm); exit(4);
    }
    *hits = h; return s;
}
static unsigned long long kv_run(int arm, unsigned *hits) {
    unsigned long long s = 0; unsigned h = 0;
    switch (arm) {
    case B_BASE: s = kv_aos(&h); break;
    case B_L:    s = kv_soa(&h); break;
    case B_LS:   s = kv_soa_simd(&h); break;
    case B_LSBP: s = kv_soa_batch32_pf(&h); break;
    case B_DEL:  s = kv_ph_arm(&h); break;
    default: fprintf(stderr, "ROUTER ABORT: kv arm %d N/A\n", arm); exit(4);
    }
    *hits = h; return s;
}

int main(void) {
#ifdef __APPLE__
    pthread_set_qos_class_self_np(QOS_CLASS_USER_INTERACTIVE, 0);
#endif
    double L2 = l2_bytes();
    fprintf(stderr, "P7-C-R6 regime-router falsifier | L2 = %.0f bytes | REPS=%d\n", L2, REPS);

    FILE *fr = fopen("../../phase7/raw/p7cr6_runs.csv", "w");
    FILE *ff = fopen("../../phase7/raw/p7cr6_features.csv", "w");
    FILE *fs = stderr;
    if (!fr || !ff) { fprintf(stderr, "cannot open output CSVs\n"); return 2; }
    fprintf(fr, "workload,F,D,R,arm,rep,cpu_ms,wall_ms,load1\n");
    fprintf(ff, "workload,F,D,R,f1_bytes,f1_dram,f2_hops,f2_deep,f3_dense,routed_bundle,routed_arm,feature_us,cell_medians_us\n");

    int cell_id = 0;
    for (int w = 0; w < NWORK; w++) {
        int d_vals[2], r_vals[2], nd = 2, nr = 2;
        if (w == W_BFS) { nr = 1; r_vals[0] = -1; }              /* R = NA */
        if (w == W_SCAN) { nd = 1; d_vals[0] = 0; nr = 1; r_vals[0] = -1; }
        {
            for (int F = 0; F < 2; F++) {
                for (int di = 0; di < nd; di++) {
                    if (w != W_SCAN) { d_vals[0] = 0; d_vals[1] = 1; }
                    int D = d_vals[di];
                    for (int ri = 0; ri < nr; ri++) {
                        if (w != W_BFS && w != W_SCAN) { r_vals[0] = 0; r_vals[1] = 1; }
                        int R = r_vals[ri];
                        cell_id++;
                        // ---- build ----
                        if (w == W_HJ) {
                            hj_nprobe = F ? (1u << 20) : (1u << 18);
                            hj_build(F ? HJ_L_POOL : HJ_S_POOL, D, R);
                            if (R) hj_build_ph();
                        } else if (w == W_KV) {
                            kv_build(F ? KV_L_NKEYS : KV_S_NKEYS, D, R);
                            if (R) kv_build_ph();
                        } else if (w == W_BFS) {
                            bfs_build(F ? BFS_L_NV : BFS_S_NV, D ? 8u : 2u);
                            bfs_reset();
                        } else {
                            scan_build(F ? SCAN_L_N : SCAN_S_N);
                        }
                        // ---- arm table for this cell ----
                        for (int b = 0; b < NBUNDLE; b++)
                            arm_index[w][b] = bundle_exists[w][b] ? -1 : -2;
                        bfs_fn bfsf[NBUNDLE]; scan_fn scanf_[NBUNDLE];
                        int na = 0;
                        for (int b = 0; b < NBUNDLE; b++) {
                            if (!bundle_exists[w][b]) continue;
                            if (b == B_DEL && (w == W_HJ || w == W_KV) && !R) continue; /* DEL impossible in sparse cells */
                            arm_index[w][b] = na++;
                            if (w == W_BFS) {
                                bfsf[b] = (b==B_BASE)?bfs_linked:(b==B_L)?bfs_csr:(b==B_LS)?bfs_csr_simd:bfs_csr_b32pf;
                            } else {
                                scanf_[b] = (b==B_BASE)?scan_aos_arm:(b==B_L)?scan_soa_arm:scan_soa_simd_arm;
                            }
                        }
                        // ---- features (MEASURED, priced) ----
                        double f1b = ws_bytes(w);
                        int f1_dram = f1b > L2;
                        double f2_hops = 0.0; int f3_dense = 0;
                        double feat_ns;
                        if (w == W_HJ || w == W_KV) {
                            f2_hops = (w == W_HJ) ? hj_feat_depth() : kv_feat_depth();
                            f3_dense = feat_dense_from_probes(w == W_HJ ? hj_probes : kv_probes,
                                                              w == W_HJ ? hj_nprobe : kv_nprobe);
                            /* price f2+f3: median over 200 iterations */
                            double samples[200];
                            for (int it = 0; it < 200; it++) {
                                double t0 = wall_ns();
                                if (w == W_HJ) { (void)hj_feat_depth(); feat_dense_from_probes(hj_probes, hj_nprobe); }
                                else { (void)kv_feat_depth(); feat_dense_from_probes(kv_probes, kv_nprobe); }
                                samples[it] = wall_ns() - t0;
                            }
                            feat_ns = median(samples, 200);
                        } else {
                            feat_ns = 0.0;    /* bfs: static degree feature; scan: static */
                        }
                        int bundle = route(w, f1_dram, f2_hops, f3_dense);
                        int rarm = arm_index[w][bundle];
                        if (rarm < 0) { fprintf(stderr, "ROUTER ABORT: routed %s to N/A arm (cell %d)\n", bnames[bundle], cell_id); return 5; }
                        // ---- sink verification across arms (warm-up pass) ----
                        unsigned long long s0 = 0; int lv0 = 0; unsigned long long rch0 = 0;
                        unsigned hits0 = 0;
                        for (int b = 0; b < NBUNDLE; b++) {
                            int ai = arm_index[w][b];
                            if (ai < 0) continue;
                            if (w == W_HJ) { unsigned h; s0 = hj_run(b, &h); hits0 = h; }
                            else if (w == W_KV) { unsigned h; s0 = kv_run(b, &h); hits0 = h; }
                            else if (w == W_BFS) { bfs_reset(); s0 = bfsf[b](&lv0, &rch0); }
                            else s0 = scanf_[b]();
                        }
                        // hits gate (dense only; sparse misses are ~exact by construction)
                        if ((w == W_HJ || w == W_KV) && R) {
                            unsigned expect = (unsigned)((w == W_HJ ? hj_nprobe : kv_nprobe) / 4);
                            if (hits0 != expect) {
                                fprintf(stderr, "HITS GATE FAIL cell %d: %u vs %u\n", cell_id, hits0, expect); return 6;
                            }
                        }
                        if (w == W_BFS && rch0 < bfs_nv / 2) {
                            fprintf(stderr, "DEGENERATE TRAVERSAL cell %d: %llu/%u\n", cell_id, rch0, bfs_nv); return 6;
                        }
                        fprintf(fs, "cell %d (%s F=%d D=%d R=%d): sinks OK (%s=%llu, hits=%u, lv=%d, reached=%llu), features: bytes=%.1fMB dram=%d hops=%.2f dense=%d -> %s\n",
                                cell_id, wnames[w], F, D, R, wnames[w], s0, hits0, lv0, rch0,
                                f1b/1048576.0, f1_dram, f2_hops, f3_dense, bnames[bundle]);
                        // ---- timed reps: 1 warm-up + REPS recorded, arms interleaved, rotated ----
                        Reps *rp = malloc(sizeof(Reps) * NBUNDLE);
                        for (int b = 0; b < NBUNDLE; b++) for (int r = 0; r < REPS; r++) rp[b].v[r] = -1.0;
                        for (int r = 0; r <= REPS; r++) {
                            int ord[NBUNDLE]; int no = 0;
                            for (int t = 0; t < NBUNDLE; t++) {  /* rotated order per rep (D8 rule) */
                                int k = (t + r) % NBUNDLE;
                                if (arm_index[w][k] >= 0) ord[no++] = k;
                            }
                            for (int ai = 0; ai < no; ai++) {
                                int b = ord[ai];
                                double l1 = load1();
                                double c0 = cpu_ms(), w0 = wall_ns();
                                unsigned long long s; int lv = 0; unsigned long long rch = 0; unsigned h = 0;
                                if (w == W_HJ) s = hj_run(b, &h);
                                else if (w == W_KV) s = kv_run(b, &h);
                                else if (w == W_BFS) { bfs_reset(); s = bfsf[b](&lv, &rch); }
                                else s = scanf_[b]();
                                double c1 = cpu_ms(), w1 = wall_ns();
                                // per-rep drift guard (sinks + hits/visits)
                                if (w == W_BFS) { if (lv != lv0 || rch != rch0 || s != s0) { fprintf(stderr, "SINK DRIFT cell %d arm %d rep %d\n", cell_id, b, r); return 1; } }
                                else if (w == W_HJ || w == W_KV) { if (s != s0 || h != hits0) { fprintf(stderr, "SINK DRIFT cell %d arm %d rep %d (sum %llu vs %llu, hits %u vs %u)\n", cell_id, b, r, s, s0, h, hits0); return 1; } }
                                else if (s != s0) { fprintf(stderr, "SINK DRIFT cell %d arm %d rep %d\n", cell_id, b, r); return 1; }
                                if (r > 0) {
                                    rp[b].v[r-1] = c1 - c0;   /* CPU time primary */
                                    fprintf(fr, "%s,%s,%d,%d,%s,%d,%.4f,%.4f,%.2f\n",
                                            wnames[w], F ? "L" : "S", D, R, bnames[b], r-1, c1-c0, (w1-w0)/1e6, l1);
                                }
                            }
                            fflush(fr);
                        }
                        // ---- log features + per-cell medians ----
                        fprintf(ff, "%s,%s,%d,%d,%.0f,%d,%.3f,%d,%d,%s,%s,%.3f,\"",
                                wnames[w], F ? "L" : "S", D, R, f1b, f1_dram, f2_hops,
                                f2_hops > DEEP_HOPS, f3_dense, bnames[bundle], bnames[bundle], feat_ns/1000.0);
                        for (int b = 0; b < NBUNDLE; b++) {
                            if (arm_index[w][b] < 0) continue;
                            fprintf(ff, "%s:%.1f%s", bnames[b], median(rp[b].v, REPS)*1000.0, b < B_DEL ? "," : "");
                        }
                        fprintf(ff, "\"\n");
                        fflush(ff);
                        free(rp);
                        // ---- teardown ----
                        if (w == W_HJ) hj_free();
                        else if (w == W_KV) kv_free();
                        else if (w == W_BFS) bfs_free();
                        else scan_free();
                    }
                }
            }
        }
    }
    fprintf(fs, "DONE %d cells\n", cell_id);    fclose(fr); fclose(ff);
    return 0;
}
