// e_imv.c (Phase 6, runner e-imv): FALSIFIER for ranked open item 3 —
// the IMV composition claim (d7-data3 phase6, entry D3-3; Fang, Zheng, Weng,
// "Interleaved Multi-Vectorizing", PVLDB 13(1) 2020) versus the campaign's
// measured Law-2 saturation result (batch+prefetch composed to 0.96-0.97x).
//
// IMV claims SIMD probing and software prefetch COMPOSE (their interleaving of
// prefetch issue with SIMD probe lanes beats prefetch-then-probe).  Law-2
// (measured, phase4 D7 exp1) says two latency-hiders attacking the same
// miss-latency bottleneck compose as max(), not product: adding prefetch on
// top of SIMD should give <= ~1.0x, not the >1.05x composition IMV implies.
//
// DESIGN (2x2 with a distance sweep, one layout throughout):
//   All arms use the SAME SoA table (u32 keys array + u32 values array,
//   2^22 slots = 32 MB total) so that the ONLY deltas are:
//     A    scalar linear probe          (prefetch off)
//     B    NEON group-of-4 probe        (prefetch off)      [SIMD effect]
//     C_d  B + software prefetch at distance d, d in {4,8,16,32}
//                                                    [prefetch on top of SIMD]
//     D_d  A + the same prefetch at distance d              [prefetch-only
//                                                           control on scalar]
//   Composition question:  C_d / B  > 1.05  (composition, IMV wins)
//                     or            <= 1.0  (Law-2 saturation)?
//   Control:              D_d / A   (does prefetch help scalar at all?)
//   Interaction coeff:    (C_d/B) / (D_d/A)   [1 = perfectly generic hider;
//                           <1 = SIMD already absorbed the latency]
//   Prefetch = one __builtin_prefetch(&skey[hash(probes[i+d])]) issued d
//   probes ahead of use in the same loop (classic Chen/Ailamaki software
//   pipelining; the interleave-vs-two-phase distinction IMV targets is inside
//   arm C's loop by construction).  d is in probes; one prefetch covers the
//   64 B line holding the first probed slot (16 u32 keys).
//
// Verification (c1/c2 discipline): order-independent sink (value-sum ^
// hits<<32) identical across all 10 configs on identical data; program exits 1
// on any mismatch; hits gate == NPROBE/4 guards a can't-fail equality check.
// Warm = back-to-back reps (data resident); cold = 256 MB scrub before every
// timed rep.  Variant order rotated per rep (D8 drift rule).
//
// Sattoro/rho note: no random-permutation chase anywhere — open-addressing
// linear probe; keys/probes from the campaign xorshift (seed 88172645463325252),
// same generator discipline as c1/c2.  Insertion build (untimed) is shared by
// all arms.
//
// Single-core purity: one thread; run under `taskpolicy -c utility` (D8/EV-1
// clamp; macOS has no hard pinning — named confound, phase4 d8).
//
// Build: cc -O2 -arch arm64 -o e_imv e_imv.c
// Run:   ./e_imv [reps]  > raw.csv 2> sinks.txt

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#if defined(__ARM_NEON) || defined(__aarch64__)
#include <arm_neon.h>
#define HAVE_NEON 1
#endif

static unsigned long long rs = 88172645463325252ULL;
static unsigned long long xs(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }
static double now(void) { struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts); return ts.tv_sec * 1e9 + ts.tv_nsec; }

// 32 MB SoA table: 2^22 key slots (16 MB) + 2^22 value slots (16 MB).
// LF 0.5 (2^21 keys), 2^21 probes, 25% exact hits — c1/c2 workload family.
#define KBITS  22
#define NSLOT  (1u << KBITS)
#define SMASK  (NSLOT - 1u)
#define NKEYS  (1u << 21)
#define NPROBE (1u << 21)
#define KEMPTY 0u
#define KVAL(x) ((x) ^ 0x9E3779B9u)

// +4 pad slots so the 4-wide NEON load at any masked j stays in bounds.
static unsigned *skey;   // NSLOT+4
static unsigned *sval;   // NSLOT+4
static unsigned *probes;
static unsigned *inskeys;

static unsigned kvhash(unsigned k) { return (k * 2654435761u) >> (32 - KBITS); }

static void build(void) {
    skey = malloc(4u * (NSLOT + 4));
    sval = malloc(4u * (NSLOT + 4));
    probes = malloc(4u * NPROBE);
    inskeys = malloc(4u * NKEYS);
    for (unsigned i = 0; i < NSLOT + 4; i++) skey[i] = KEMPTY;
    for (unsigned i = 0; i < NKEYS; i++) {
        unsigned k = (unsigned)xs();
        if (k == KEMPTY) k = 1;
        unsigned j = kvhash(k);
        while (skey[j] != KEMPTY) j = (j + 1) & SMASK;
        skey[j] = k;
        sval[j] = KVAL(k);
    }
    for (unsigned i = 0, n = 0; i < NSLOT && n < NKEYS; i++)
        if (skey[i] != KEMPTY) inskeys[n++] = skey[i];
    for (unsigned i = 0; i < NPROBE; i++)
        probes[i] = (i % 4 == 0) ? inskeys[xs() & (NKEYS - 1)]   // 25% hits
                                 : ((unsigned)xs() | 1u);        // misses != any key pattern (KEMPTY=0 avoided; keys odd-biased stream)
}

// ---------------- Arm A: scalar linear probe, no prefetch ----------------
static unsigned long long arm_scalar(unsigned *hits, unsigned dpf) {
    (void)dpf;
    unsigned long long s = 0;
    for (unsigned i = 0; i < NPROBE; i++) {
        unsigned k = probes[i], j = kvhash(k);
        while (1) {
            unsigned kk = skey[j];
            if (kk == k) { s += sval[j]; (*hits)++; break; }
            if (kk == KEMPTY) break;
            j = (j + 1) & SMASK;
        }
    }
    return s;
}

// ---------------- Arm B: NEON group-of-4 probe, no prefetch ----------------
// Vector compare of 4 consecutive key slots; advance 4 slots while the whole
// group is non-match/non-empty; scalar resolve of the terminal group.
// Same probe order and same result as the scalar arm.
static unsigned kv_resolve(unsigned k, unsigned j, unsigned *hits) {
    while (1) {
        unsigned kk = skey[j];
        if (kk == k) { (*hits)++; return sval[j]; }
        if (kk == KEMPTY) return 0;
        j = (j + 1) & SMASK;
    }
}

static unsigned long long arm_simd(unsigned *hits, unsigned dpf) {
    (void)dpf;
    unsigned long long s = 0;
#ifdef HAVE_NEON
    for (unsigned i = 0; i < NPROBE; i++) {
        unsigned k = probes[i], j = kvhash(k);
        while (1) {
            uint32x4_t ks = vld1q_u32(&skey[j]);
            uint32x4_t m = vorrq_u32(vceqq_u32(ks, vdupq_n_u32(k)),
                                 vceqq_u32(ks, vdupq_n_u32(KEMPTY)));
            if (vmaxvq_u32(m)) break;
            j = (j + 4) & SMASK;
        }
        s += kv_resolve(k, j, hits);
    }
#else
    for (unsigned i = 0; i < NPROBE; i++) s += kv_resolve(probes[i], kvhash(probes[i]), hits);
#endif
    return s;
}

// ---------------- Arms C (simd) and D (scalar) at prefetch distance dpf ---
// Steady-state software pipelining: before probing probe i, issue one
// prefetch for the first cache line of probe i+dpf.  dpf==0 reduces to the
// no-prefetch arms above (kept as separate arms for a byte-identical hot
// loop), so C_d vs B and D_d vs A isolate exactly the prefetch effect.
static unsigned long long arm_simd_pf(unsigned *hits, unsigned dpf) {
    unsigned long long s = 0;
#ifdef HAVE_NEON
    for (unsigned i = 0; i < NPROBE; i++) {
        if (dpf && i + dpf < NPROBE)
            __builtin_prefetch(&skey[kvhash(probes[i + dpf])], 0, 1);
        unsigned k = probes[i], j = kvhash(k);
        while (1) {
            uint32x4_t ks = vld1q_u32(&skey[j]);
            uint32x4_t m = vorrq_u32(vceqq_u32(ks, vdupq_n_u32(k)),
                                 vceqq_u32(ks, vdupq_n_u32(KEMPTY)));
            if (vmaxvq_u32(m)) break;
            j = (j + 4) & SMASK;
        }
        s += kv_resolve(k, j, hits);
    }
#else
    (void)dpf;
    for (unsigned i = 0; i < NPROBE; i++) s += kv_resolve(probes[i], kvhash(probes[i]), hits);
#endif
    return s;
}

static unsigned long long arm_scalar_pf(unsigned *hits, unsigned dpf) {
    unsigned long long s = 0;
    for (unsigned i = 0; i < NPROBE; i++) {
        if (dpf && i + dpf < NPROBE)
            __builtin_prefetch(&skey[kvhash(probes[i + dpf])], 0, 1);
        unsigned k = probes[i], j = kvhash(k);
        while (1) {
            unsigned kk = skey[j];
            if (kk == k) { s += sval[j]; (*hits)++; break; }
            if (kk == KEMPTY) break;
            j = (j + 1) & SMASK;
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

typedef unsigned long long (*pfn)(unsigned *, unsigned);

#define NCFG 10
int main(int argc, char **argv) {
    int reps = (argc > 1) ? atoi(argv[1]) : 9;
    scrub = malloc(SCRUB_BYTES);
    memset(scrub, 1, SCRUB_BYTES);
    build();

    // config table: (name, fn, dpf)
    struct { const char *name; pfn fn; unsigned d; int cls; } cfg[NCFG] = {
        { "A_scalar",            arm_scalar,     0, 0 },
        { "B_simd",              arm_simd,       0, 1 },
        { "C_simd_pf_d4",  arm_simd_pf,  4, 1 },
        { "C_simd_pf_d8",  arm_simd_pf,  8, 1 },
        { "C_simd_pf_d16", arm_simd_pf, 16, 1 },
        { "C_simd_pf_d32", arm_simd_pf, 32, 1 },
        { "D_scalar_pf_d4",  arm_scalar_pf,  4, 2 },
        { "D_scalar_pf_d8",  arm_scalar_pf,  8, 2 },
        { "D_scalar_pf_d16", arm_scalar_pf, 16, 2 },
        { "D_scalar_pf_d32", arm_scalar_pf, 32, 2 },
    };
    // arm B belongs to class B_simd for ratio bookkeeping
    const char *clsfix[NCFG] = { "A", "B", "C", "C", "C", "C", "D", "D", "D", "D" };

    // ---- sink verification: all 10 configs, identical data -> identical sink
    unsigned long long sinks[NCFG]; unsigned hv[NCFG];
    for (int c = 0; c < NCFG; c++) { hv[c] = 0; sinks[c] = cfg[c].fn(&hv[c], cfg[c].d); }
    for (int c = 1; c < NCFG; c++) {
        if (sinks[c] != sinks[0] || hv[c] != hv[0]) {
            fprintf(stderr, "SINK MISMATCH cfg %d (%s): sink %llu vs %llu, hits %u vs %u\n",
                    c, cfg[c].name, sinks[c], sinks[0], hv[c], hv[0]);
            return 1;
        }
    }
    // Hits gate. Misses are random 32-bit values (c1 construction), so a miss
    // probe occasionally lands on an inserted key: expected accidental hits =
    // (3/4)*NPROBE * NKEYS/2^32 ~= 768. All arms share the identical probe
    // stream and table, so the cross-arm sink equality above is the real
    // correctness check; this band gate only guards against a degenerate
    // table (all-miss or all-hit), not exact 25%.
    if (hv[0] < NPROBE / 4 - 5000 || hv[0] > NPROBE / 4 + 5000) {
        fprintf(stderr, "DEGENERATE WORKLOAD: hits %u != %u\n", hv[0], NPROBE / 4);
        return 1;
    }
    fprintf(stderr, "SINKS OK sink=%llu hits=%u/%u (all %d configs identical)\n",
            sinks[0], hv[0], NPROBE, NCFG);

    // warm-up (untimed)
    for (int c = 0; c < NCFG; c++) { unsigned h = 0; cfg[c].fn(&h, cfg[c].d); }

    printf("cls,name,cache,rep,ms\n");
    for (int r = 0; r < reps; r++) {
        for (int v = 0; v < NCFG; v++) {                    // warm pass, rotated order
            int c = (v + r) % NCFG;                         // D8 drift rule
            double t0 = now(); unsigned h = 0;
            unsigned long long s = cfg[c].fn(&h, cfg[c].d);
            double t1 = now();
            if (s != sinks[c] || h != hv[0]) {              // every timed rep re-verified
                fprintf(stderr, "SINK DRIFT rep %d cfg %s\n", r, cfg[c].name);
                return 1;
            }
            printf("%s,%s,warm,%d,%.3f\n", clsfix[c], cfg[c].name, r, (t1 - t0) / 1e6);
        }
        for (int v = 0; v < NCFG; v++) {                    // cold pass, scrubbed
            int c = (v + r) % NCFG;
            scrub_cache();
            double t0 = now(); unsigned h = 0;
            unsigned long long s = cfg[c].fn(&h, cfg[c].d);
            double t1 = now();
            if (s != sinks[c] || h != hv[0]) {
                fprintf(stderr, "SINK DRIFT cold rep %d cfg %s\n", r, cfg[c].name);
                return 1;
            }
            printf("%s,%s,cold,%d,%.3f\n", clsfix[c], cfg[c].name, r, (t1 - t0) / 1e6);
        }
        fflush(stdout);
    }
    return 0;
}
