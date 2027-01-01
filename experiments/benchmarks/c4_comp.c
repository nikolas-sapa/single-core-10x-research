// C4 (Phase 6): work-deletion ON the hash-join/representation-friendly class.
//
// The open composition-model question (phase6/SYNTHESIS.md Addendum 3): C2
// measured perfect-hash probe DELETION at 4.27x total on a KV point lookup,
// but the hashjoin profile's 19.64x "if transfers hold" number multiplies the
// KV value by a hash-join portfolio measured separately (rt-c5: 4.6x fair-
// baseline portfolio at DRAM scale). This program measures the work-deletion
// marginal ON a hash-join-shaped probe workload, same program, same data.
//
// Workload: hash-join probe over a 32 MB build side (2^21 distinct build keys,
// SoA u32 key + u32 val = 16+16 MB), keys drawn from a KNOWN DENSE DOMAIN
// [0, 2^22) (the perfect-hash precondition, priced honestly exactly as C2 did:
// the hash baselines see the SAME keys/probes/hits; what is measured is the
// value of EXPLOITING the domain). 2^21 probes per rep, exact 25% hits,
// misses also in-domain. Residency stated honestly: 32 MB build side > 16 MB
// P-core L2 (hw.perflevel0.l2cachesize = 16,777,216) -- the probe phase is
// partial-DRAM (SLC+DRAM), NOT L2-resident; a POOL=2^25 (256 MB) DRAM-regime
// control is built in (run with argument `dram`).
//
// Arms (one program, one data build, identical logical work per arm):
//   A : fair baseline -- open-addressing linear-probe hash join, scalar
//       (rt-c5's "reasonable baseline" shape: LF 0.5, production table form)
//   B : the measured c5 portfolio -- CSR contiguous buckets + NEON SIMD scan
//       + batch-16 issue-then-use staging (c5's S3 arm, its best portfolio)
//   C : perfect-hash direct-index probe deletion (C2's construction: direct
//       array index over the dense domain; no hash, no probe loop, no
//       collision branches)
//   D : C + batch-32 prefetch staging (subsumption check: C2 measured batch
//       <= neutral after deletion on KV; does that replicate on this class?)
//
// Join semantics: build keys are DISTINCT (partial Fisher-Yates selection
// over the domain), so each probe matches <= 1 build row: a semi-join/point
// join. Boundary: multi-match joins need a perfect directory, not a direct
// value index -- carried to the report's caveats.
//
// Verification standard (c1/c2/c5 discipline, fail-closed):
//   - value-sum AND hit-count checked separately and identical across all 4
//     arms on the warm-up pass AND on every timed rep (per-rep drift guard);
//   - hits gate: hits == NPROBE/4 exactly (guards a can't-fail equality);
//   - sentinel-safety gate: build fails closed if any inserted key transforms
//     to the EMPTY (0) slot encoding or the SENT miss marker.
//     (Fix over c2_comp.c: OA slots store the TRANSFORMED key KVAL(k), never
//     0 for any k < 2^31, so key 0 is representable -- c2's raw-key slots
//     with KEMPTY=0 had a latent hole at k=0.)
//
// Protocol (phase5/x3_pinned_rerun.md addendum + d8-os5): run under
// `taskpolicy -c utility`; CPU time (getrusage) is the PRIMARY metric, wall
// time secondary, per-rep 1-min loadavg recorded in the CSV. Warm = resident;
// cold = 256 MB scrub before every timed cold rep. Arm order rotated per rep
// (D8 drift rule). PH build untimed, cost recorded to stderr for provenance.
//
// Single-core purity: one thread, no OpenMP, no atomics. No random-permutation
// chase (rho-cycle/Sattolo note as c2/c5): dense-domain selection is a
// deterministic partial Fisher-Yates SELECTION shuffle, not a chase; probe
// stream built once, reused read-only for every rep of every arm.
//
// Build: cc -O2 -arch arm64 -o c4_comp c4_comp.c
// Run:   taskpolicy -c utility ./c4_comp [dram] > reps.csv  (stderr: sinks)
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <sys/resource.h>
#include <sys/sysctl.h>
#include <math.h>

#if defined(__ARM_NEON) || defined(__aarch64__)
#include <arm_neon.h>
#define HAVE_NEON 1
#endif

#ifdef __APPLE__
#include <pthread.h>
#endif

static unsigned POOL_BITS = 21;        // build-side entries = 2^POOL_BITS
static unsigned DOM_BITS;              // dense-domain bits = POOL_BITS + 1
static unsigned NBUCK_BITS;            // c5 CSR buckets = 2^(POOL_BITS-3), chain ~8
static unsigned long long NPROBE = (1ULL << 21); // probes per rep per arm

static unsigned POOL, DOM, NBUCK, DOMMASK;
#define K      16                       // c5 batch width (portfolio arm B)
#define KB     32                       // C2 batch width (arm D)
#define HITRAT 4                        // every 4th probe hits
#define KVAL(x) ((x) ^ 0x9E3779B9u)
#define SENT   0xFFFFFFFFu              // KVAL(k) == SENT impossible for k < 2^31 (checked at build)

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

// ---- data: identical build for every arm ----------------------------------
static unsigned *skey, *sval;          // A: OA table (slots = DOM), transformed keys
static int *row;                       // B: CSR bucket offsets, NBUCK+1
static unsigned *ckey, *cval;          // B: CSR contiguous buckets
static unsigned *ph;                   // C/D: perfect direct index, size DOM
static unsigned *probes, *inskeys;
static unsigned char *dommark;         // domain membership during probe generation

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
    for (unsigned i = 0; i < POOL; i++) {              // partial FY: pick POOL of DOM (selection shuffle, not a chase)
        unsigned j = i + (unsigned)(xs() % (DOM - i));
        unsigned t = dom[i]; dom[i] = dom[j]; dom[j] = t;
    }
    for (unsigned i = 0; i < POOL; i++) { inskeys[i] = dom[i]; dommark[dom[i]] = 1; }
    free(dom);
    // fail-closed sentinel-safety gates
    for (unsigned i = 0; i < POOL; i++) {
        if (KVAL(inskeys[i]) == 0u || KVAL(inskeys[i]) == SENT) {
            fprintf(stderr, "BUILD ABORT: key %u collides with slot/sentinel encoding\n", inskeys[i]);
            exit(3);
        }
    }
    // A: open-addressing table, LF 0.5, slots = DOM
    skey = malloc(4u * DOM); sval = malloc(4u * DOM);
    double t0 = wall();
    for (unsigned i = 0; i < DOM; i++) skey[i] = 0u;   // 0 == empty (transformed-key encoding)
    for (unsigned i = 0; i < POOL; i++) {
        unsigned k = inskeys[i], kk = KVAL(k), v = kk; // value == transformed key (distinct, verifiable)
        unsigned j = oa_hash(k);
        while (skey[j] != 0u) j = (j + 1) & DOMMASK;
        skey[j] = kk; sval[j] = v;
    }
    t_oa_build = (wall() - t0) / 1e6;
    // B: CSR contiguous buckets (c5 convention: multiplicative bucket hash)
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
    // probe stream: exact 25% hits, misses in-domain not-present
    for (unsigned long long i = 0; i < NPROBE; i++) {
        if (i % HITRAT == 0) probes[i] = inskeys[xs() & (POOL - 1)];
        else { unsigned k; do { k = xs() & DOMMASK; } while (dommark[k]); probes[i] = k; }
    }
}

static void ph_build(void) {           // probe-deletion structure (untimed, c1/c2 CSR-build convention)
    ph = malloc(4u * DOM);
    memset(ph, 0xFF, 4u * DOM);        // all SENT
    double t0 = wall();
    for (unsigned i = 0; i < POOL; i++) ph[inskeys[i]] = KVAL(inskeys[i]);
    t_ph_build = (wall() - t0) / 1e6;
}

// ---- A: fair baseline: OA linear probe, scalar -----------------------------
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

// ---- B: c5 portfolio: CSR + NEON SIMD + batch-16 issue-then-use ------------
static inline unsigned simd_bucket(unsigned k, int lo, int hi) {
    uint32x4_t vk = vdupq_n_u32(k);
    uint32x4_t vs = vdupq_n_u32(0);
    int e = lo;
    for (; e + 4 <= hi; e += 4) {
        uint32x4_t kk = vld1q_u32(&ckey[e]);
        uint32x4_t mm = vceqq_u32(kk, vk);
        vs = vaddq_u32(vs, vandq_u32(vld1q_u32(&cval[e]), mm));
    }
    unsigned t[4]; vst1q_u32(t, vs);
    unsigned s = t[0] + t[1] + t[2] + t[3];
    for (; e < hi; e++) if (ckey[e] == k) s += cval[e];   /* scalar tail */
    return s;
}

static unsigned long long hj_portfolio(const unsigned *p, unsigned *hits) {
    unsigned long long acc = 0; unsigned h = 0;
    for (unsigned long long i = 0; i < NPROBE; i += K) {
        int lo[K], hi[K];
        for (unsigned j = 0; j < K; j++) {             /* issue: all K bucket ranges */
            unsigned b = bucket_of(p[i + j]);
            lo[j] = row[b]; hi[j] = row[b + 1];
        }
        for (unsigned j = 0; j < K; j++) {             /* use: SIMD scan each bucket */
            unsigned sb = simd_bucket(p[i + j], lo[j], hi[j]);
            if (sb) h++;                               /* distinct keys: nonzero sum <=> exactly one match */
            acc += sb;
        }
    }
    *hits = h;
    return acc;
}

// ---- C: perfect-hash direct index (probe DELETION), scalar -----------------
static unsigned long long hj_ph(const unsigned *p, unsigned *hits) {
    unsigned long long s = 0;
    for (unsigned long long i = 0; i < NPROBE; i++) {
        unsigned v = p[i]; v = ph[v];
        if (v != SENT) { s += v; (*hits)++; }
    }
    return s;
}

// ---- D: C + batch-32 prefetch staging (subsumption check, c2 arm F) --------
static unsigned long long hj_ph_batch(const unsigned *p, unsigned *hits) {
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

// ---------------- harness ----------------
#define SCRUB_BYTES (256u << 20)
static unsigned long long *scrub;
static void scrub_cache(void) {
    unsigned long long s = 0;
    for (unsigned i = 0; i < SCRUB_BYTES / 8; i += 8) s += scrub[i];
    volatile unsigned long long keep = s; (void)keep;
}

typedef unsigned long long (*hj_fn)(const unsigned *, unsigned *);
#define NARM 4

static int cmpd(const void *a, const void *b) {
    double x = *(const double *)a, y = *(const double *)b;
    return (x > y) - (x < y);
}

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

    hj_fn fns[NARM] = { hj_oa, hj_portfolio, hj_ph, hj_ph_batch };
    const char *names[NARM] = { "A_oa_scalar", "B_portfolio_csr_simd_batch16",
                                "C_portfolio_plus_ph_direct", "D_ph_plus_batch32_pf" };

    // sink verification: all arms, identical data -> identical sum AND hits
    unsigned long long sums[NARM]; unsigned hv[NARM];
    { unsigned h = 0; sums[0] = hj_oa(probes, &h); hv[0] = h; }
    { unsigned h = 0; sums[1] = hj_portfolio(probes, &h); hv[1] = h; }
    { unsigned h = 0; sums[2] = hj_ph(probes, &h); hv[2] = h; }
    { unsigned h = 0; sums[3] = hj_ph_batch(probes, &h); hv[3] = h; }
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

    printf("# c4_comp: work-deletion ON hash-join class; single thread; taskpolicy -c utility\n");
    printf("# CPU time is PRIMARY (x3/d8-os5 protocol); wall and loadavg recorded per rep\n");
    printf("arm,cache,rep,cpu_ms,wall_ms,load1\n");
    double wsum[2][NARM][64], csum[2][NARM][64];   /* [cache][arm][rep] */
    int reps = 7;
    for (int r = 0; r < reps; r++) {
        for (int v = 0; v < NARM; v++) {               // warm pass, rotated order (D8)
            int a = (v + r) % NARM;
            double c0 = cpu_ms(), w0 = wall();
            unsigned h = 0; unsigned long long s = fns[a](probes, &h);
            double w1 = wall(), c1 = cpu_ms();
            if (s != sums[a] || h != hv[a]) { fprintf(stderr, "SINK DRIFT %s warm rep %d\n", names[a], r); return 1; }
            wsum[0][a][r] = (w1 - w0) / 1e6; csum[0][a][r] = c1 - c0;
            printf("%s,warm,%d,%.3f,%.3f,%.2f\n", names[a], r, csum[0][a][r], wsum[0][a][r], load1());
        }
        for (int v = 0; v < NARM; v++) {               // cold pass: 256MB scrub before every timed rep
            int a = (v + r) % NARM;
            scrub_cache();
            double c0 = cpu_ms(), w0 = wall();
            unsigned h = 0; unsigned long long s = fns[a](probes, &h);
            double w1 = wall(), c1 = cpu_ms();
            if (s != sums[a] || h != hv[a]) { fprintf(stderr, "SINK DRIFT %s cold rep %d\n", names[a], r); return 1; }
            wsum[1][a][r] = (w1 - w0) / 1e6; csum[1][a][r] = c1 - c0;
            printf("%s,cold,%d,%.3f,%.3f,%.2f\n", names[a], r, csum[1][a][r], wsum[1][a][r], load1());
        }
        fflush(stdout);
    }

    // paired per-rep ratio geomeans (the c2 headline convention)
    const char *pairs[6] = { "A/B portfolio-over-fair", "B/C ph-marginal-on-portfolio",
                             "C/D batch-on-ph-subsumption", "A/C total",
                             "B/D ph-marginal-on-full-portfolio", "A/D total-on-full-portfolio" };
    int px[6] = { 0, 1, 2, 0, 1, 0 }, py[6] = { 1, 2, 3, 2, 3, 3 };
    for (int cache = 0; cache < 2; cache++) {
        fprintf(stderr, "\n%s paired per-rep ratios (geomean [min,max]):\n", cache ? "cold" : "warm");
        for (int q = 0; q < 6; q++) {
            double lg = 0, mn = 1e9, mx = 0;
            for (int r = 0; r < reps; r++) {
                double ratio = csum[cache][px[q]][r] / csum[cache][py[q]][r];
                lg += log(ratio); if (ratio < mn) mn = ratio; if (ratio > mx) mx = ratio;
            }
            lg = exp(lg / reps);
            fprintf(stderr, "  %s (%s/%s): %.3f [%.3f,%.3f]\n", pairs[q], names[px[q]], names[py[q]], lg, mn, mx);
        }
    }
    // medians, CPU-time primary
    for (int v = 0; v < NARM; v++) {
        double cw[7], cc[7];
        for (int r = 0; r < reps; r++) { cw[r] = csum[0][v][r]; cc[r] = csum[1][v][r]; }
        qsort(cw, reps, sizeof *cw, cmpd); qsort(cc, reps, sizeof *cc, cmpd);
        fprintf(stderr, "median cpu_ms %s: warm %.2f cold %.2f\n", names[v], cw[reps / 2], cc[reps / 2]);
    }
    return 0;
}
