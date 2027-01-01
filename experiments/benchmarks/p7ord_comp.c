// P7-X-ORDER (Phase 7 experiment-engineer lane): the pipeline-order sensitivity
// falsifier for C-R1's fixed composition order (layout -> SIMD -> batch ->
// work-deletion LAST) on the C4 hash-join class.
//
// Question: does the ORDER in which the four levers {L layout, S SIMD,
// B batch, D work-deletion} are composed change the final composed program's
// end-to-end time? C-R1 fixed the order per HE13 (composition is not
// associative) but measured only one order. The 24-order space collapses
// (prereg algebra, phase7/raw/p7ord_prereg.md) to TWO distinct final programs:
//   (i)  scalar PH direct index        -- final of every D-last order (O1-O4)
//   (ii) PH + best-faith batch-after-D -- final of every D-not-last order (O5, O6)
// This harness measures all 10 ladder states needed for the 6 preregistered
// orders' marginals AND their finals, plus the HE13 marginal lattice
// (same lever, different prior sets).
//
// Arms (one program, one data build, identical logical work per arm; c4 lineage):
//   A  : fair OA linear-probe baseline, scalar (c4 arm A, unchanged)
//   L  : CSR contiguous buckets, scalar scan (L alone)
//   S  : 4-wide NEON slot-compare linear probe on flat OA (S alone)
//   B  : batch-16 issue-use on flat OA, staged + prefetch first slot (B alone)
//   LS : CSR buckets + NEON simd_bucket, no staging (L then S)
//   LB : CSR buckets + batch-16 staging, scalar scan (L then B)
//   P  : c4 arm B -- CSR + SIMD + batch-16 issue-use (the {LSB} family state)
//   PH : scalar PH direct index (c4 arm C; FINAL of O1-O4)
//   PB : PH + batch-32 prefetch staging (c4 arm D; batch-after-D form i)
//   PN : PH + batch-16 issue-use staging, NO explicit prefetch (form ii)
//
// Order->arm mapping (preregistered):
//   O1 = A->L->LS->P->PH   O2 = A->L->LB->P->PH
//   O3 = A->S->LS->P->PH   O4 = A->B->LB->P->PH
//   O5 = A->PH->(L,S no-op/extinguished)->best(PB,PN)
//   O6 = A->L->LS->PH->best(PB,PN)
//
// Verification standard (fail-closed, c4 discipline): value-sum AND hit-count
// identical across all 10 arms on the warm-up pass AND on every timed rep
// (per-rep drift guard); hits == NPROBE/4 exactly; sentinel-safety build gates.
//
// Protocol (c4/x3/d8-os5/C-R1): taskpolicy -c utility; CPU time (getrusage)
// PRIMARY; wall + 1-min loadavg per rep; warm = resident; cold = 256 MB scrub
// before every timed cold rep; arm order rotated per rep; n = 7 reps; the
// binary is invoked twice per regime (two sessions), once per CSV.
//
// Single-core purity: one thread, no OpenMP, no atomics.
//
// Build: cc -O2 -arch arm64 -o p7ord_comp p7ord_comp.c
// Run:   taskpolicy -c utility ./p7ord_comp [dram] > runs.csv  (stderr: sinks)
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <sys/resource.h>
#include <math.h>

#if defined(__ARM_NEON) || defined(__aarch64__)
#include <arm_neon.h>
#define HAVE_NEON 1
#endif

#ifdef __ARM_FEATURE_SVE
#warning "SVE defined: prereg S-after-D expressibility check must be revisited"
#endif

#ifdef __APPLE__
#include <pthread.h>
#endif

static unsigned POOL_BITS = 21;        // build-side entries = 2^POOL_BITS
static unsigned DOM_BITS;              // dense-domain bits = POOL_BITS + 1
static unsigned NBUCK_BITS;            // CSR buckets = 2^(POOL_BITS-3)
static unsigned long long NPROBE = (1ULL << 21);

static unsigned POOL, DOM, NBUCK, DOMMASK;
#define K      16                       // batch width (c5/c4 convention)
#define KB     32                       // c4 arm-D batch width (prefetch form)
#define HITRAT 4
#define KVAL(x) ((x) ^ 0x9E3779B9u)
#define SENT   0xFFFFFFFFu

static unsigned long long rs = 88172645463325252ULL; /* SATTOLO-lineage seed */
static unsigned long long xs(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }

static double wall(void) { struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts); return ts.tv_sec * 1e9 + ts.tv_nsec; }
static double cpu_ms(void) {           // PRIMARY metric (d8-os5 rule)
    struct rusage ru; getrusage(RUSAGE_SELF, &ru);
    return (ru.ru_utime.tv_sec + ru.ru_stime.tv_sec) * 1e3
         + (ru.ru_utime.tv_usec + ru.ru_stime.tv_usec) / 1e3;
}
static double load1(void) { double a[3]; if (getloadavg(a, 3) < 1) return -1.0; return a[0]; }

static inline unsigned oa_hash(unsigned k) { return (KVAL(k) * 2654435761u) >> (32 - DOM_BITS); }
static inline unsigned bucket_of(unsigned k) { return (k * 2654435761u) & (NBUCK - 1); }

// ---- data: identical build for every arm (c4, unchanged) -------------------
static unsigned *skey, *sval;          // A/S/B: flat OA table (slots = DOM + PAD)
static int *row;                       // L/LS/LB/P: CSR bucket offsets
static unsigned *ckey, *cval;          // L/LS/LB/P: CSR contiguous buckets
static unsigned *ph;                   // PH/PB/PN: perfect direct index
static unsigned *probes, *inskeys;
static unsigned char *dommark;
#define PAD 8                          // S-arm 4-wide windows may read past slot DOM-1

static double t_oa_build, t_csr_build, t_ph_build;

static void build_data(void) {
    DOM = 1u << DOM_BITS; DOMMASK = DOM - 1u;
    POOL = 1u << POOL_BITS;
    NBUCK = 1u << NBUCK_BITS;
    inskeys = malloc(4u * POOL);
    probes  = malloc(4u * NPROBE);
    dommark = calloc(DOM, 1);
    unsigned *dom = malloc(4u * DOM);
    for (unsigned i = 0; i < DOM; i++) dom[i] = i;
    for (unsigned i = 0; i < POOL; i++) {              // partial FY selection shuffle (c4)
        unsigned j = i + (unsigned)(xs() % (DOM - i));
        unsigned t = dom[i]; dom[i] = dom[j]; dom[j] = t;
    }
    for (unsigned i = 0; i < POOL; i++) { inskeys[i] = dom[i]; dommark[dom[i]] = 1; }
    free(dom);
    for (unsigned i = 0; i < POOL; i++) {
        if (KVAL(inskeys[i]) == 0u || KVAL(inskeys[i]) == SENT) {
            fprintf(stderr, "BUILD ABORT: key %u collides with slot/sentinel encoding\n", inskeys[i]);
            exit(3);
        }
    }
    // A: open-addressing table, LF 0.5, slots = DOM (+PAD for S-arm windows)
    skey = malloc(4u * (DOM + PAD)); sval = malloc(4u * (DOM + PAD));
    double t0 = wall();
    for (unsigned i = 0; i < DOM; i++) skey[i] = 0u;
    for (unsigned i = 0; i < POOL; i++) {
        unsigned k = inskeys[i], kk = KVAL(k), v = kk;
        unsigned j = oa_hash(k);
        while (skey[j] != 0u) j = (j + 1) & DOMMASK;
        skey[j] = kk; sval[j] = v;
    }
    t_oa_build = (wall() - t0) / 1e6;
    // PAD mirror: window starting at DOM-1..DOM-3 reads the wrapped slots 0..3
    for (unsigned i = 0; i < PAD; i++) { skey[DOM + i] = skey[i]; sval[DOM + i] = sval[i]; }
    // L: CSR contiguous buckets (c4/c5 convention: multiplicative bucket hash)
    row = malloc((NBUCK + 1) * sizeof *row);
    ckey = malloc(4u * POOL); cval = malloc(4u * POOL);
    t0 = wall();
    for (unsigned i = 0; i <= NBUCK; i++) row[i] = 0;
    for (unsigned i = 0; i < POOL; i++) row[bucket_of(inskeys[i]) + 1]++;
    for (unsigned i = 0; i < NBUCK; i++) row[i + 1] += row[i];
    int *cur = malloc(NBUCK * sizeof *cur);
    for (unsigned i = 0; i < NBUCK; i++) cur[i] = row[i];
    for (unsigned i = 0; i < POOL; i++) {
        unsigned b = bucket_of(inskeys[i]);
        int pos = cur[b]++;
        ckey[pos] = inskeys[i]; cval[pos] = KVAL(inskeys[i]);
    }
    free(cur);
    t_csr_build = (wall() - t0) / 1e6;
    // probe stream: exact 25% hits, misses in-domain not-present (c4)
    for (unsigned long long i = 0; i < NPROBE; i++) {
        if (i % HITRAT == 0) probes[i] = inskeys[xs() & (POOL - 1)];
        else { unsigned k; do { k = xs() & DOMMASK; } while (dommark[k]); probes[i] = k; }
    }
}

static void ph_build(void) {           // probe-deletion structure (untimed, c4)
    ph = malloc(4u * DOM);
    memset(ph, 0xFF, 4u * DOM);
    double t0 = wall();
    for (unsigned i = 0; i < POOL; i++) ph[inskeys[i]] = KVAL(inskeys[i]);
    t_ph_build = (wall() - t0) / 1e6;
}

// ---- A: fair baseline: OA linear probe, scalar (c4 arm A, unchanged) --------
static unsigned long long hj_oa(const unsigned *p, unsigned *hits) {
    unsigned long long s = 0;
    for (unsigned long long i = 0; i < NPROBE; i++) {
        unsigned k = p[i], kk = KVAL(k), j = oa_hash(k);
        while (1) {
            unsigned sk = skey[j];
            if (sk == kk) { s += sval[j]; (*hits)++; break; }
            if (sk == 0u) break;
            j = (j + 1) & DOMMASK;
        }
    }
    return s;
}

// ---- L: layout alone: CSR buckets, scalar scan ------------------------------
static unsigned long long hj_csr_scalar(const unsigned *p, unsigned *hits) {
    unsigned long long s = 0; unsigned h = 0;
    for (unsigned long long i = 0; i < NPROBE; i++) {
        unsigned k = p[i];
        unsigned b = bucket_of(k);
        int lo = row[b], hi = row[b + 1];
        for (int e = lo; e < hi; e++)
            if (ckey[e] == k) { s += cval[e]; h++; break; }
    }
    *hits = h;
    return s;
}

// ---- S: SIMD alone: 4-wide slot-compare linear probe on flat OA -------------
static unsigned long long hj_oa_vec4(const unsigned *p, unsigned *hits) {
    unsigned long long s = 0; unsigned h = 0;
    for (unsigned long long i = 0; i < NPROBE; i++) {
        unsigned k = p[i], kk = KVAL(k), j = oa_hash(k);
        while (1) {
            uint32x4_t kk4 = vdupq_n_u32(kk);
            uint32x4_t sk4 = vld1q_u32(&skey[j]);
            uint32x4_t eq4 = vceqq_u32(sk4, kk4);
            uint32_t eqt[4]; vst1q_u32(eqt, eq4);
            if (eqt[0] | eqt[1] | eqt[2] | eqt[3]) {
                for (int l = 0; l < 4; l++)
                    if (eqt[l]) { s += sval[j + l]; h++; break; }
                break;
            }
            uint32x4_t z4 = vceqq_u32(sk4, vdupq_n_u32(0u));
            uint32_t zt[4]; vst1q_u32(zt, z4);
            if (zt[0] | zt[1] | zt[2] | zt[3]) break;   // empty in window: miss
            j = (j + 4) & DOMMASK;
        }
    }
    *hits = h;
    return s;
}

// ---- B: batch alone: batch-16 issue-use on flat OA --------------------------
static unsigned long long hj_oa_batch16(const unsigned *p, unsigned *hits) {
    unsigned long long s = 0; unsigned h = 0;
    unsigned pos[K];
    for (unsigned long long i = 0; i < NPROBE; i += K) {
        for (unsigned j = 0; j < K && i + j < NPROBE; j++) {  /* issue */
            pos[j] = oa_hash(p[i + j]);
            __builtin_prefetch(&skey[pos[j]], 0, 1);
        }
        for (unsigned j = 0; j < K && i + j < NPROBE; j++) {  /* use */
            unsigned k = p[i + j], kk = KVAL(k), u = pos[j];
            while (1) {
                unsigned sk = skey[u];
                if (sk == kk) { s += sval[u]; h++; break; }
                if (sk == 0u) break;
                u = (u + 1) & DOMMASK;
            }
        }
    }
    *hits = h;
    return s;
}

// ---- LS: layout then SIMD: CSR + simd_bucket, no staging --------------------
static inline unsigned simd_bucket(unsigned k, int lo, int hi) {  // c4 arm B, unchanged
    uint32x4_t vk = vdupq_n_u32(k);
    uint32x4_t vs = vdupq_n_u32(0);
    int e = lo;
    for (; e + 4 <= hi; e += 4) {
        uint32x4_t kk = vld1q_u32(&ckey[e]);
        uint32x4_t mm = vceqq_u32(kk, vk);
        vs = vaddq_u32(vs, vandq_u32(vld1q_u32(&cval[e]), mm));
    }
    unsigned t[4]; vst1q_u32(t, vs);
    unsigned r = t[0] + t[1] + t[2] + t[3];
    for (; e < hi; e++) if (ckey[e] == k) r += cval[e];   /* scalar tail */
    return r;
}

static unsigned long long hj_csr_simd(const unsigned *p, unsigned *hits) {
    unsigned long long acc = 0; unsigned h = 0;
    for (unsigned long long i = 0; i < NPROBE; i++) {
        unsigned k = p[i], b = bucket_of(k);
        unsigned sb = simd_bucket(k, row[b], row[b + 1]);
        if (sb) h++;
        acc += sb;
    }
    *hits = h;
    return acc;
}

// ---- LB: layout then batch: CSR + batch-16 staging, scalar scan -------------
static unsigned long long hj_csr_batch16(const unsigned *p, unsigned *hits) {
    unsigned long long acc = 0; unsigned h = 0;
    int lo[K], hi[K];
    for (unsigned long long i = 0; i < NPROBE; i += K) {
        for (unsigned j = 0; j < K && i + j < NPROBE; j++) {  /* issue */
            unsigned b = bucket_of(p[i + j]);
            lo[j] = row[b]; hi[j] = row[b + 1];
            __builtin_prefetch(&ckey[lo[j]], 0, 1);
        }
        for (unsigned j = 0; j < K && i + j < NPROBE; j++) {  /* use: scalar scan */
            unsigned k = p[i + j], sb = 0;
            for (int e = lo[j]; e < hi[j]; e++)
                if (ckey[e] == k) { sb = cval[e]; break; }
            if (sb) h++;
            acc += sb;
        }
    }
    *hits = h;
    return acc;
}

// ---- P: c4 arm B: CSR + SIMD + batch-16 issue-use (the {LSB} family) --------
static unsigned long long hj_portfolio(const unsigned *p, unsigned *hits) {  // c4, unchanged
    unsigned long long acc = 0; unsigned h = 0;
    for (unsigned long long i = 0; i < NPROBE; i += K) {
        int lo[K], hi[K];
        for (unsigned j = 0; j < K && i + j < NPROBE; j++) {
            unsigned b = bucket_of(p[i + j]);
            lo[j] = row[b]; hi[j] = row[b + 1];
        }
        for (unsigned j = 0; j < K && i + j < NPROBE; j++) {
            unsigned sb = simd_bucket(p[i + j], lo[j], hi[j]);
            if (sb) h++;
            acc += sb;
        }
    }
    *hits = h;
    return acc;
}

// ---- PH: work-deletion: scalar PH direct index (c4 arm C; O1-O4 FINAL) ------
static unsigned long long hj_ph(const unsigned *p, unsigned *hits) {  // c4, unchanged
    unsigned long long s = 0;
    for (unsigned long long i = 0; i < NPROBE; i++) {
        unsigned v = p[i]; v = ph[v];
        if (v != SENT) { s += v; (*hits)++; }
    }
    return s;
}

// ---- PB: PH + batch-32 prefetch staging (c4 arm D; batch-after-D form i) ----
static unsigned long long hj_ph_batch(const unsigned *p, unsigned *hits) {  // c4, unchanged
    unsigned long long s = 0;
    for (unsigned long long i = 0; i < NPROBE; i += KB) {
        for (unsigned j = 0; j < KB && i + j < NPROBE; j++)
            __builtin_prefetch(&ph[probes[i + j]], 0, 1);
        for (unsigned j = 0; j < KB && i + j < NPROBE; j++) {
            unsigned v = ph[probes[i + j]];
            if (v != SENT) { s += v; (*hits)++; }
        }
    }
    return s;
}

// ---- PN: PH + batch-16 issue-use, NO explicit prefetch (form ii) ------------
static unsigned long long hj_ph_batch16_nopf(const unsigned *p, unsigned *hits) {
    unsigned long long s = 0;
    unsigned st[K];
    for (unsigned long long i = 0; i < NPROBE; i += K) {
        for (unsigned j = 0; j < K && i + j < NPROBE; j++) st[j] = p[i + j];  /* issue: stage keys */
        for (unsigned j = 0; j < K && i + j < NPROBE; j++) {                  /* use */
            unsigned v = ph[st[j]];
            if (v != SENT) { s += v; (*hits)++; }
        }
    }
    return s;
}

// ---------------- harness ----------------
#define SCRUB_BYTES (256u << 20)
static unsigned long long *scrub;
static void scrub_cache(void) {
    unsigned long long s = 0;
    for (unsigned i = 0; i < SCRUB_BYTES / 8; i += 8) s += scrub[i];
    volatile unsigned long long keep = s; (void)keep;
}

typedef unsigned long long (*hj_fn)(const unsigned *, unsigned *);
#define NARM 10

int main(int argc, char **argv) {
#ifdef __APPLE__
    pthread_set_qos_class_self_np(QOS_CLASS_USER_INTERACTIVE, 0); /* EV-1 clamp */
#endif
    int dram = (argc > 1 && strcmp(argv[1], "dram") == 0);
    if (dram) { POOL_BITS = 25; NPROBE = (1ULL << 20); }
    DOM_BITS = POOL_BITS + 1;
    NBUCK_BITS = POOL_BITS - 3;

    scrub = malloc(SCRUB_BYTES);
    memset(scrub, 1, SCRUB_BYTES);

    build_data();
    ph_build();
    fprintf(stderr, "build costs ms (untimed in reps): OA %.1f | CSR %.1f | PH %.1f\n",
            t_oa_build, t_csr_build, t_ph_build);
    fprintf(stderr, "config: build side %u keys (%.0f MB SoA), domain 2^%u (PH table %.0f MB), "
            "probes %llu, %s\n", POOL, 8.0 * POOL / 1048576.0, DOM_BITS,
            4.0 * DOM / 1048576.0, NPROBE, dram ? "DRAM control (256MB-class)" : "primary (32MB build side)");

    hj_fn fns[NARM] = { hj_oa, hj_csr_scalar, hj_oa_vec4, hj_oa_batch16,
                        hj_csr_simd, hj_csr_batch16, hj_portfolio,
                        hj_ph, hj_ph_batch, hj_ph_batch16_nopf };
    const char *names[NARM] = { "A_oa_scalar", "L_csr_scalar", "S_oa_vec4", "B_oa_batch16",
                                "LS_csr_simd", "LB_csr_batch16", "P_portfolio_csr_simd_batch16",
                                "PH_ph_direct", "PB_ph_batch32pf", "PN_ph_batch16nopf" };

    // sink verification: all arms, identical data -> identical sum AND hits
    unsigned long long sums[NARM]; unsigned hv[NARM];
    for (int v = 0; v < NARM; v++) { unsigned h = 0; sums[v] = fns[v](probes, &h); hv[v] = h; }
    for (int v = 1; v < NARM; v++) {
        if (sums[v] != sums[0] || hv[v] != hv[0]) {
            fprintf(stderr, "SINK MISMATCH arm %d (%s): sum %llu vs %llu, hits %u vs %u\n",
                    v, names[v], sums[v], sums[0], hv[v], hv[0]);
            return 1;
        }
    }
    if (hv[0] != NPROBE / 4) {
        fprintf(stderr, "DEGENERATE WORKLOAD: hits %u != %llu\n", hv[0], NPROBE / 4);
        return 1;
    }
    fprintf(stderr, "SINKS OK sum=%llu hits=%u/%llu (all %d arms identical)\n",
            sums[0], hv[0], NPROBE, NARM);

    // warm-up (untimed)
    { unsigned h; for (int v = 0; v < NARM; v++) { h = 0; fns[v](probes, &h); } }

    printf("# p7ord_comp: pipeline-order falsifier for C-R1; single thread; taskpolicy -c utility\n");
    printf("# CPU time PRIMARY; wall and loadavg recorded per rep\n");
    printf("arm,cache,rep,cpu_ms,wall_ms,load1\n");
    int reps = 7;
    for (int r = 0; r < reps; r++) {
        // AMENDMENT 1 (prereg): warm pass = SELF-WARM-THEN-TIME. The untimed
        // run of the SAME arm immediately before its timed run makes the timed
        // warm state predecessor-independent (arm 9 no longer inherits arm 8's
        // warmed ph lines; uniform across all 10 arms).
        for (int v = 0; v < NARM; v++) {               // warm pass, rotated order (D8)
            int a = (v + r) % NARM;
            { unsigned h = 0; fns[a](probes, &h); }    // untimed self-warm (same arm)
            double c0 = cpu_ms(), w0 = wall();
            unsigned h = 0; unsigned long long s = fns[a](probes, &h);
            double w1 = wall(), c1 = cpu_ms();
            if (s != sums[a] || h != hv[a]) { fprintf(stderr, "SINK DRIFT %s warm rep %d\n", names[a], r); return 1; }
            printf("%s,warm,%d,%.3f,%.3f,%.2f\n", names[a], r, c1 - c0, (w1 - w0) / 1e6, load1());
        }
        for (int v = 0; v < NARM; v++) {               // cold pass: 256MB scrub before every timed rep
            int a = (v + r) % NARM;
            scrub_cache();
            double c0 = cpu_ms(), w0 = wall();
            unsigned h = 0; unsigned long long s = fns[a](probes, &h);
            double w1 = wall(), c1 = cpu_ms();
            if (s != sums[a] || h != hv[a]) { fprintf(stderr, "SINK DRIFT %s cold rep %d\n", names[a], r); return 1; }
            printf("%s,cold,%d,%.3f,%.3f,%.2f\n", names[a], r, c1 - c0, (w1 - w0) / 1e6, load1());
        }
        fflush(stdout);
    }
    return 0;
}
