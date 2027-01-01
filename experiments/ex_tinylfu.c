// e_tinylfu.c — P7-X-TINYLFU: falsifier for P7-alg2 entry OA-5 (TinyLFU-class
// cache admission, MODEL band 1.5-5x on working-set-boundary KV streams).
//
// Shape (fixed in phase7/raw/e_tinylfu_prereg.md BEFORE any measurement):
//   KV cache (small, CLOCK eviction) in front of a COMPLETE backing KV store
//   (open-addressing linear-probe, the C4 fair-baseline form, 64 MB = DRAM
//   regime). Every accessed key EXISTS in the backing store, so lookup
//   semantics are exact and arm-invariant; arms differ ONLY in hit rate, and
//   the sink (sum of returned values) is gated against an independent oracle
//   on every rep. Workload: 70% Zipf(s=1.0) over H=2^15 hot ranks + 30%
//   one-shot noise (uniform over the universe, each ~once). Cache entries
//   C in {2^13, 2^15, 2^17} = {0.25x, 1x, 4x} hot set (below / AT / above
//   the working-set boundary).
//
// Arms (axis = ADMISSION ONLY; eviction = CLOCK in every arm):
//   A  admit_all      every miss admitted (no-admission baseline)
//   B1 tinylfu_access TinyLFU Count-Min admission, sketch updated on EVERY
//                     access (paper/Caffeine read-path convention; hit path
//                     pays ~4 counter increments)
//   B2 tinylfu_admit  TinyLFU Count-Min admission, sketch updated at
//                     ADMISSION time only (write-path convention; hit path
//                     free, resident counts decay between misses)
//   C  cf_doorkeeper  Cuckoo-filter doorkeeper: admit iff key already seen
//                     at a prior miss; else record fingerprint and reject
//                     (hit path free; 2x4 buckets, 8-bit fingerprints,
//                     NB=2^19 buckets, kick<=500, overwrite fallback)
// TinyLFU sketch: d=4 rows x W=max(1024, C/8) saturating u8 counters;
// admit iff est(candidate) > est(CLOCK victim); all counters halved every
// 4W admission attempts. Admission logic runs ONLY on misses.
//
// Verification standard (c1/c2/c4 discipline, fail-closed):
//   - build: sentinel-safety (no key transforms to slot-0 encoding) and FULL
//     backing-store verification (every universe key probed once through the
//     independent path must return KVAL(k)) BEFORE any timing;
//   - oracle sink S* = sum_i KVAL(probe[i]) from the probe stream alone;
//     every arm, every rep: sink == S*, hits+misses == NPROBE, backing
//     misses == 0; any violation exits 2 (build gates exit 3);
//   - pre-timing verification pass over all arms x regimes.
//
// Protocol: one thread; launched under `taskpolicy -c utility` (D8/EV-1
// clamp; no in-process QOS override so the clamp is not fought). CPU time
// (getrusage) is the PRIMARY metric, wall + loadavg recorded per rep; quiet
// threshold loadavg < 12. Two phases per regime: COLD (PRIMARY) = 256 MB
// scrub before every timed rep (c4 convention; backing misses pay true
// post-scrub latency); WARM (secondary) = no scrub, back-to-back timed reps.
// Logical cache/sketch/filter state persists across all reps and phases;
// there is NO untimed settle pass (it pre-warmed the exact backing lines the
// timed pass re-walks -- confound removed per prereg Amendment 3). Arm order
// rotated per rep (stride coprime with 4). Raw CSV per session; paired
// per-rep log-ratio geomeans analyzed offline.
// No Sattolo traversal claim: probe order is Fisher-Yates placement, no
// permutation cycle is walked (c4/e_imv2 convention note).
//
// Build: cc -O2 -arch arm64 -o ex_tinylfu ex_tinylfu.c
// Run:   taskpolicy -c utility ./ex_tinylfu <seed> <reps> <tag> <csv-path>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <time.h>
#include <sys/resource.h>

typedef unsigned int u32;
typedef unsigned long long u64;
typedef unsigned char u8;

// ---- design constants (prereg, fixed) -------------------------------------
static unsigned U_BITS = 22;          // universe keys = 2^22, all in backing
static unsigned H_BITS = 15;          // Zipf hot set = 2^15 ranks
static unsigned NPROBE_BITS = 22;     // 2^22 accesses per rep
static double ZIPF_S = 1.0;
static double NOISE_FRAC = 0.30;
static unsigned CREG[3] = { 1u << 13, 1u << 15, 1u << 17 }; // cache entries
static unsigned NBBITS = 19;          // cuckoo filter: 2^19 buckets x 4 slots
#define SCRUB_BYTES (256u << 20)

static u64 NPROBE;
static u32 UNIV, HOT;
#define KVAL(x)    ((x) ^ 0x9E3779B9u)
#define UNKVAL(x)  ((x) ^ 0x9E3779B9u)
#define NARM 4
static const char *ARM_NAMES[NARM] = { "A_admit_all", "B1_tinylfu_access",
                                       "B2_tinylfu_admit", "C_cf_doorkeeper" };

static u64 rs = 88172645463325252ULL;
static inline u64 xs(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }

static double wall(void) { struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts); return ts.tv_sec * 1e9 + ts.tv_nsec; }
static double cpu_ms(void) {
    struct rusage ru; getrusage(RUSAGE_SELF, &ru);
    return (ru.ru_utime.tv_sec + ru.ru_stime.tv_sec) * 1e3
         + (ru.ru_utime.tv_usec + ru.ru_stime.tv_usec) / 1e3;
}
static double load1(void) { double a[3]; if (getloadavg(a, 3) < 1) return -1.0; return a[0]; }

// ---- backing store: OA linear probe, 2^23 slots, LF ~0.5, DRAM regime -----
static unsigned BBITS = 23, BMASK;
static u32 *bkk, *bkv;
static u64 backing_misses;

static inline u32 bk_hash(u32 tk) { return (u32)((u64)tk * 0x9E3779B97F4A7C15ULL >> (64 - BBITS)); }

static void backing_build(void) {
    BMASK = (1u << BBITS) - 1u;
    bkk = malloc(4u * (BMASK + 1)); bkv = malloc(4u * (BMASK + 1));
    memset(bkk, 0, 4u * (BMASK + 1));
    for (u32 k = 1; k < UNIV; k++) {              // every universe key present
        u32 tk = KVAL(k), j = bk_hash(tk);
        while (bkk[j]) j = (j + 1) & BMASK;
        bkk[j] = tk; bkv[j] = tk;                 // value == transformed key (verifiable)
    }
}

static inline u32 backing_lookup(u32 tk) {
    u32 j = bk_hash(tk);
    for (u64 guard = 0; ; guard++) {
        if (guard > (u64)BMASK + 1) { fprintf(stderr, "WATCHDOG: backing_lookup runaway\n"); exit(4); }
        u32 s = bkk[j];
        if (s == tk) return bkv[j];
        if (s == 0) { backing_misses++; return 0; }
        j = (j + 1) & BMASK;
    }
}

// ---- cache: OA slots (2C) + CLOCK eviction + admission plugins ------------
typedef struct {
    u32 *ck, *cv; u8 *cref;
    unsigned slots, mask, cbits, cap, occ, hand;
    u8 *sk;                       // TinyLFU sketch: 4 rows x W counters
    unsigned W, wbits, wmask, since_reset;
    u8 *cf;                       // cuckoo filter: NB buckets x 4 slots
} cache_t;

static inline u32 chash(u32 tk, unsigned cbits) { return (u32)((u64)tk * 0xD6E8FEB86659FD93ULL >> (64 - cbits)); }

static void cache_alloc(cache_t *c, unsigned cap_max) {
    unsigned slots_max = 2 * cap_max, cbits_max = 0;
    while ((1u << cbits_max) < slots_max) cbits_max++;
    c->slots = 1u << cbits_max;                    // max allocation
    c->ck = malloc(4u * c->slots); c->cv = malloc(4u * c->slots); c->cref = malloc(c->slots);
    unsigned Wmax = cap_max / 8; if (Wmax < 1024) Wmax = 1024;
    c->wbits = 0; while ((1u << c->wbits) < Wmax) c->wbits++;
    c->W = 1u << c->wbits; c->wmask = c->W - 1;
    c->sk = malloc(4u * c->W);
    c->cf = calloc(4u << NBBITS, 1);
}
static void cache_init(cache_t *c, unsigned cap) {
    unsigned cbits = 0; while ((1u << cbits) < 2 * cap) cbits++;
    c->cbits = cbits; c->slots = 1u << cbits; c->mask = c->slots - 1;
    memset(c->ck, 0, 4u * c->slots); memset(c->cref, 0, c->slots);
    memset(c->sk, 0, 4u * c->W); memset(c->cf, 0, 4u << NBBITS);
    c->cap = cap; c->occ = 0; c->hand = 0; c->since_reset = 0;
}

static inline int cache_probe(const cache_t *c, u32 tk) {
    unsigned j = chash(tk, c->cbits);
    for (u64 guard = 0; ; guard++) {
        if (guard > (u64)c->mask + 1) { fprintf(stderr, "WATCHDOG: cache_probe runaway tk=%u\n", tk); exit(4); }
        u32 s = c->ck[j];
        if (s == tk) return (int)j;
        if (s == 0) return -1;
        j = (j + 1) & c->mask;
    }
}

static unsigned clock_victim(cache_t *c) {   // clears ref bits up to victim
    u64 guard = 0;
    while (1) {
        if (++guard > 4ULL * c->slots) { fprintf(stderr, "WATCHDOG: clock_victim runaway\n"); exit(4); }
        unsigned j = c->hand;
        if (c->ck[j] == 0) { c->hand = (j + 1) & c->mask; continue; }
        if (c->cref[j]) { c->cref[j] = 0; c->hand = (j + 1) & c->mask; }
        else return j;
    }
}

static void cache_place(cache_t *c, u32 tk, u32 v) {   // fill phase
    unsigned j = chash(tk, c->cbits);
    for (u64 guard = 0; ; guard++) {
        if (guard > (u64)c->mask + 1) { fprintf(stderr, "WATCHDOG: cache_place runaway\n"); exit(4); }
        if (!c->ck[j]) break;
        j = (j + 1) & c->mask;
    }
    c->ck[j] = tk; c->cv[j] = v; c->cref[j] = 1; c->occ++;
}
static void cache_evict_place(cache_t *c, u32 tk, u32 v) {
    unsigned vj = clock_victim(c);
    c->ck[vj] = tk; c->cv[vj] = v; c->cref[vj] = 1;
    c->hand = (vj + 1) & c->mask;
}

// ---- TinyLFU sketch (arms B1/B2) -------------------------------------------
static const u32 SKM[4] = { 0x9E3779B1u, 0x85EBCA6Bu, 0xC2B2AE3Du, 0x27D4EB2Fu };

static inline unsigned sk_idx(u32 k, int row, const cache_t *c) {
    return (u32)(((u64)k * SKM[row]) >> (32 - c->wbits)) & c->wmask;
}
static inline void sk_touch(cache_t *c, u32 k) {
    for (int r = 0; r < 4; r++) { u8 *p = &c->sk[(r << c->wbits) + sk_idx(k, r, c)]; if (*p < 255) (*p)++; }
}
static inline unsigned sk_est(const cache_t *c, u32 k) {
    unsigned m = 255;
    for (int r = 0; r < 4; r++) { unsigned v = c->sk[(r << c->wbits) + sk_idx(k, r, c)]; if (v < m) m = v; }
    return m;
}

// ---- cuckoo filter (arm C) --------------------------------------------------
static inline u8 cf_fp(u32 k) { u32 f = (u32)((u64)k * 0xC2B2AE3D27D4EB4FULL >> 56); return (u8)(f ? f : 1); }
static inline unsigned cf_b1(u32 k) { return (u32)((u64)k * 0x9E3779B97F4A7C15ULL >> (64 - NBBITS)); }
static inline unsigned cf_alt(unsigned b, u8 f) {
    return (b ^ (u32)(((u64)f * 0x9E3779B1u) >> (32 - NBBITS))) & ((1u << NBBITS) - 1u);
}

static inline int cf_contains(const u8 *cf, u32 k) {
    u8 f = cf_fp(k);
    unsigned b = cf_b1(k), b2 = cf_alt(b, f);
    const u8 *s1 = cf + 4 * b, *s2 = cf + 4 * b2;
    for (int i = 0; i < 4; i++) if (s1[i] == f) return 1;
    for (int i = 0; i < 4; i++) if (s2[i] == f) return 1;
    return 0;
}
static void cf_insert(u8 *cf, u32 k) {
    u8 f = cf_fp(k);
    unsigned b = cf_b1(k);
    for (int t = 0; t < 500; t++) {
        u8 *base = cf + 4 * b;
        for (int i = 0; i < 4; i++) if (base[i] == 0) { base[i] = f; return; }
        int s = (int)(xs() & 3);
        u8 of = base[s]; base[s] = f; f = of;
        b = cf_alt(b, f);
    }
    fprintf(stderr, "WATCHDOG: cf_insert exhausted kicks (filter over-full)\n"); exit(4);
}

// ---- arm bodies (identical except the admission decision on miss) ----------
typedef struct { u64 sink; u64 hits, misses; } runstats_t;

// mode: 0 = batch (independent probes, C4-faithful); 1 = serial (synchronous
// request-response shape: the next probe index depends on the previous
// lookup's value through a volatile-zero mask -- logically a no-op on the
// stream, physically forces the miss to resolve before the next probe is
// fetched; prereg Amendment 4).
static runstats_t run_arm(cache_t *c, int arm, const u32 *probes, int serial) {
    runstats_t st = { 0, 0, 0 };
    volatile u32 zmask = 0;
    u32 acc = 0;
    for (u64 i = 0; i < NPROBE; i++) {
        u32 k = serial ? probes[i + (acc & zmask)] : probes[i];
        u32 tk = KVAL(k);
        int j = cache_probe(c, tk);
        if (j >= 0) {                                  // cache HIT (hot path)
            c->cref[j] = 1;
            st.sink += c->cv[j]; st.hits++;
            if (arm == 1) sk_touch(c, k);              // B1 per-access recording
            continue;
        }
        st.misses++;                                   // cache MISS
        u32 v = backing_lookup(tk);                    // DRAM-class dependent probe
        st.sink += v;
        if (arm == 0) {                                // A: admit everything
            if (c->occ < c->cap) cache_place(c, tk, v);
            else cache_evict_place(c, tk, v);
        } else if (arm <= 2) {                         // B1/B2: TinyLFU CM admission
            sk_touch(c, k);                            // B1: every access; B2: admission time
            if (++c->since_reset >= 4u * c->W) {
                c->since_reset = 0;
                for (unsigned q = 0; q < 4u * c->W; q++) c->sk[q] >>= 1;
            }
            if (c->occ < c->cap) {                     // fill phase: admission moot
                cache_place(c, tk, v);
            } else {
                unsigned cand = sk_est(c, k);
                unsigned vj = clock_victim(c);         // peek: clears ref bits (declared)
                unsigned vest = sk_est(c, UNKVAL(c->ck[vj]));
                if (cand > vest) {
                    c->ck[vj] = tk; c->cv[vj] = v; c->cref[vj] = 1;
                    c->hand = (vj + 1) & c->mask;
                }
                // else: rejected, cache untouched, hand stays at vj (declared)
            }
        } else {                                       // C: cuckoo doorkeeper
            if (cf_contains(c->cf, k)) {
                if (c->occ < c->cap) cache_place(c, tk, v);
                else cache_evict_place(c, tk, v);
            } else cf_insert(c->cf, k);                // record, reject
        }
        acc = (u32)st.sink;
    }
    return st;
}

// ---- workload ---------------------------------------------------------------
static u32 *probes;
static u64 oracle_sink;

static void build_workload(u64 seed) {
    rs = seed ? seed : 88172645463325252ULL;
    UNIV = 1u << U_BITS; HOT = 1u << H_BITS; NPROBE = 1ULL << NPROBE_BITS;
    // hot keys: FY SELECTION shuffle over the universe (c4 pattern; placement, not a chase)
    u32 *perm = malloc(4u * UNIV);
    for (u32 i = 0; i < UNIV; i++) perm[i] = i + 1;          // keys 1..UNIV-1
    for (u32 i = 0; i < HOT; i++) {
        u32 j = i + (u32)(xs() % (UNIV - i));
        u32 t = perm[i]; perm[i] = perm[j]; perm[j] = t;
    }
    u32 *hotkey = malloc(4u * HOT);
    for (u32 i = 0; i < HOT; i++) hotkey[i] = perm[i];
    free(perm);
    // exact Zipf CDF over ranks 0..HOT-1
    double *cdf = malloc(8u * HOT);
    double acc = 0;
    for (u32 r = 0; r < HOT; r++) { acc += pow((double)r + 1.0, -ZIPF_S); cdf[r] = acc; }
    for (u32 r = 0; r < HOT; r++) cdf[r] /= acc;
    probes = malloc(4u * NPROBE);
    oracle_sink = 0;
    double inv = 1.0 / 9007199254740992.0;
    for (u64 i = 0; i < NPROBE; i++) {
        u32 k;
        if ((xs() >> 11) * inv < NOISE_FRAC) {
            k = 1 + (u32)(xs() % (UNIV - 1));                // one-shot noise
        } else {
            double u = (double)((xs() >> 11) | 1) * inv;     // in (0,1)
            u32 lo = 0, hi = HOT - 1;                        // first r with cdf[r] >= u
            while (lo < hi) { u32 mid = (lo + hi) >> 1; if (cdf[mid] < u) lo = mid + 1; else hi = mid; }
            k = hotkey[lo];
        }
        probes[i] = k;
        oracle_sink += KVAL(k);
    }
    free(cdf); free(hotkey);
}

// ---- harness -----------------------------------------------------------------
static u64 *scrub_arr;
static void scrub_cache(void) {
    u64 s = 0;
    for (unsigned i = 0; i < SCRUB_BYTES / 8; i += 8) s += scrub_arr[i];
    volatile u64 keep = s; (void)keep;
}

int main(int argc, char **argv) {
    u64 seed = (argc > 1) ? strtoull(argv[1], NULL, 0) : 0x5EED1ULL;
    int reps = (argc > 2) ? atoi(argv[2]) : 9;
    const char *tag = (argc > 3) ? argv[3] : "s1";
    const char *csv = (argc > 4) ? argv[4] : "e_tinylfu_raw.csv";
    if (argc > 5) NPROBE_BITS = (unsigned)atoi(argv[5]);  // SMOKE TESTS ONLY (official runs keep prereg default 22)

    FILE *out = fopen(csv, "w");
    if (!out) { fprintf(stderr, "cannot open %s\n", csv); return 1; }

    build_workload(seed);
    backing_build();

    // build gate 1: sentinel safety (KVAL(k) != 0 for all k in [1,UNIV) is
    // structural for UNIV <= 2^22, but the gate is checked, not assumed)
    for (u32 k = 1; k < UNIV; k++) if (KVAL(k) == 0) { fprintf(stderr, "BUILD ABORT: KVAL collision at k=%u\n", k); return 3; }
    // build gate 2: FULL backing verification through the independent probe path
    for (u32 k = 1; k < UNIV; k++)
        if (backing_lookup(KVAL(k)) != KVAL(k)) { fprintf(stderr, "BUILD ABORT: backing verify fail k=%u\n", k); return 3; }
    if (backing_misses) { fprintf(stderr, "BUILD ABORT: backing verify saw %llu phantom misses\n", backing_misses); return 3; }
    fprintf(stderr, "build OK: universe %u keys verified in backing store, oracle sink %llu\n", UNIV - 1, oracle_sink);
    fprintf(stderr, "config: NPROBE=%llu  Zipf(s=%.1f,H=%u) %.0f%% + one-shot %.0f%%  backing %.0f MB  regimes C=%u,%u,%u\n",
            NPROBE, ZIPF_S, HOT, 100.0 * (1.0 - NOISE_FRAC), 100.0 * NOISE_FRAC,
            8.0 * (BMASK + 1) / 1048576.0, CREG[0], CREG[1], CREG[2]);
    fprintf(stderr, "csv: %s\n", csv);

    scrub_arr = malloc(SCRUB_BYTES);
    memset(scrub_arr, 1, SCRUB_BYTES);

    cache_t ca[NARM];
    for (int a = 0; a < NARM; a++) cache_alloc(&ca[a], CREG[2]);

    fprintf(out, "# e_tinylfu P7-X-TINYLFU: tag=%s seed=%llu reps=%d; CPU time PRIMARY\n", tag, (unsigned long long)seed, reps);
    fprintf(out, "tag,seed,C,mode,arm,phase,rep,cpu_ms,wall_ms,cache_hits,cache_misses,load1\n");

    for (int g = 0; g < 3; g++) {
        unsigned cap = CREG[g];
        for (int a = 0; a < NARM; a++) cache_init(&ca[a], cap);

        // pre-timing verification pass: every arm x mode once, gated (fail-closed)
        for (int md = 0; md < 2; md++)
        for (int a = 0; a < NARM; a++) {
            fprintf(stderr, "regime C=%u: verify mode=%s arm %s ...\n", cap, md ? "serial" : "batch", ARM_NAMES[a]); fflush(stderr);
            backing_misses = 0;
            runstats_t st = run_arm(&ca[a], a, probes, md);
            if (st.sink != oracle_sink || st.hits + st.misses != NPROBE || backing_misses) {
                fprintf(stderr, "VERIFY FAIL regime %d mode %d arm %s: sink %llu vs %llu, hits %llu + misses %llu, bmiss %llu\n",
                        g, md, ARM_NAMES[a], st.sink, oracle_sink, st.hits, st.misses, backing_misses);
                return 2;
            }
        }
        fprintf(stderr, "regime C=%u: verification pass OK (all %d arms x 2 modes == oracle)\n", cap, NARM);

        for (int r = 0; r < reps; r++) {
            for (int md = 0; md < 2; md++)
            for (int phase = 0; phase < 2; phase++) {         // 0=warm (secondary), 1=cold (PRIMARY)
                for (int v = 0; v < NARM; v++) {              // rotated order (D8)
                    int a = (v + r) % NARM;
                    if (phase == 1) scrub_cache();
                    backing_misses = 0;
                    double c0 = cpu_ms(), w0 = wall();
                    runstats_t st = run_arm(&ca[a], a, probes, md);
                    double w1 = wall(), c1 = cpu_ms();
                    if (st.sink != oracle_sink || st.hits + st.misses != NPROBE || backing_misses) {
                        fprintf(stderr, "SINK DRIFT regime %d arm %s rep %d (fail-closed)\n", g, ARM_NAMES[a], r);
                        return 2;
                    }
                    fprintf(out, "%s,%llu,%u,%s,%s,%s,%d,%.3f,%.3f,%llu,%llu,%.2f\n",
                            tag, (unsigned long long)seed, cap, md ? "serial" : "batch", ARM_NAMES[a],
                            phase == 1 ? "cold" : "warm", r,
                            c1 - c0, (w1 - w0) / 1e6, st.hits, st.misses, load1());
                }
                fflush(out);
            }
        }
    }
    fclose(out);
    fprintf(stderr, "done\n");
    return 0;
}
