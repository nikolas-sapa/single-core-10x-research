// C2 (Phase 6): algorithm x portfolio composition on a KV point lookup.
//
// Question: does the perfect-hash probe-DELETION mechanism (d7-data3 D3-7;
// DuckDB PhysicalPerfectHashAggregate class: key-min as direct array index)
// compose with the measured layout+SIMD+batch portfolio (c1 arms A-D, c5),
// or is it bottleneck-redundant with batch under phase4 Law 2 (same-bottleneck
// techniques take max(), never product)?
//
// Workload: open-addressing linear-probe u32->u32 point lookup, KEYS drawn
// from a KNOWN DENSE DOMAIN [0, 2^22) (the mechanism's stated precondition;
// d7-data3 D3-7 falsifier shape). 2^21 distinct keys, LF 0.5, 2^21 probes,
// exact 25% hits (misses also in-domain). The hash baseline sees the SAME
// keys, probes, hits — it is not handicapped; the priced mechanism is exactly
// the "domain known dense" workload predicate.
//
// Arms (one program, one data build, identical logical work per arm):
//   A : hash table AoS scalar                    (c1 baseline, anchor)
//   B : hash table SoA scalar                    (layout step)
//   C : B + NEON SIMD vector compare             (layout-unlocks-SIMD step)
//   D : C + batch-32 staging + prefetch          (latency-hider class; Law-2 max check)
//   E : PERFECT hash direct index, scalar        (probe deletion — the new algorithm)
//   F : E + batch-32 prefetch staging            (redundancy test: does latency
//                                                 hiding still pay after deletion?)
//
// Law-3 class claim under test: probe deletion removes WORK (hash compute +
// probe loop + collision branches), not latency — predicted multiplicative
// with the portfolio, unlike batch/prefetch (latency-hiders, Law-2 capped).
//
// Verification: order-independent sink (value sum ^ hitcount<<32) identical
// across all 6 arms on every rep, program exits 1 on drift; hits gate
// (== NPROBE/4) guards a can't-fail equality check. Warm = data resident;
// cold = 256 MB scrub before every timed rep. Variant order rotated per rep
// (D8 drift rule). Perfect-table build is untimed (same convention as the
// CSR build in c1); build cost recorded once on stderr for provenance.
//
// Single-core purity: one thread; run under `taskpolicy -c utility` (D8/EV-1
// clamp; macOS has no hard pinning — named confound). No random-permutation
// chase: rho-cycle/Sattolo issue does not apply (keys from campaign xorshift,
// seed 88172645463325252; dense-domain selection via deterministic partial
// Fisher-Yates over the domain index — a selection shuffle, not a chase).
//
// Build: cc -O2 -arch arm64 -o c2_comp c2_comp.c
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

#define KV_BITS 22
#define KVSLOT (1u << KV_BITS)
#define KVMASK (KVSLOT - 1u)
#define NKEYS (1u << 21)
#define NPROBE (1u << 21)
#define KEMPTY 0u
#define KVAL(x) ((x) ^ 0x9E3779B9u)
#define SENT 0xFFFFFFFFu          // KVAL(k) can never equal SENT for k < 2^22 (k would be 0x61C88647)

typedef struct { unsigned k, v; } Ent8;
static Ent8 *taos;                 // arm A
static unsigned *skey, *sval;      // arms B/C/D
static unsigned *ph;               // arms E/F: perfect table, size KVSLOT, ph[k]=v
static unsigned *probes, *inskeys;
static unsigned char *dommark;     // domain membership during probe generation

static unsigned kvhash(unsigned k) { return (k * 2654435761u) >> (32 - KV_BITS); }

static void kv_build(void) {
    // Dense-domain key selection (the mechanism's precondition, priced honestly):
    // inserted keys = NKEYS distinct values in [0, KVSLOT) via deterministic
    // partial Fisher-Yates over the domain index (a selection shuffle, not a
    // chase). ALL arms (hash and perfect) insert and probe the SAME keys.
    dommark = calloc(KVSLOT, 1);
    probes = malloc(4u * NPROBE);
    inskeys = malloc(4u * NKEYS);
    unsigned *dom = malloc(4u * KVSLOT);
    for (unsigned i = 0; i < KVSLOT; i++) dom[i] = i;
    for (unsigned i = 0; i < NKEYS; i++) {              // partial FY: pick NKEYS of KVSLOT
        unsigned j = i + (unsigned)(xs() % (KVSLOT - i));
        unsigned t = dom[i]; dom[i] = dom[j]; dom[j] = t;
    }
    for (unsigned i = 0; i < NKEYS; i++) {
        inskeys[i] = dom[i];                            // dense-domain inserted key
        dommark[dom[i]] = 1;
    }
    // identical insertion sequence builds both hash layouts (same slot order)
    taos = malloc(sizeof(Ent8) * KVSLOT);
    skey = malloc(4u * KVSLOT);
    sval = malloc(4u * KVSLOT);
    for (unsigned i = 0; i < KVSLOT; i++) { taos[i].k = KEMPTY; skey[i] = KEMPTY; }
    for (unsigned i = 0; i < NKEYS; i++) {
        unsigned k = inskeys[i], v = KVAL(k);
        unsigned j = kvhash(k);
        while (taos[j].k != KEMPTY) j = (j + 1) & KVMASK;
        taos[j].k = k; taos[j].v = v;
        skey[j] = k; sval[j] = v;
    }
    for (unsigned i = 0; i < NPROBE; i++) {
        if (i % 4 == 0) probes[i] = inskeys[xs() & (NKEYS - 1)];
        else { unsigned k; do { k = xs() & (KVSLOT - 1); } while (dommark[k]); probes[i] = k; }
    }
    free(dom);
}

static void ph_build(void) {   // probe deletion structure (untimed, like CSR build)
    ph = malloc(4u * KVSLOT);
    memset(ph, 0xFF, 4u * KVSLOT);                       // all SENT
    for (unsigned i = 0; i < NKEYS; i++) ph[inskeys[i]] = KVAL(inskeys[i]);
}

// A: hash AoS scalar (c1 baseline)
static unsigned long long kv_a(unsigned *hits) {
    unsigned long long s = 0;
    for (unsigned i = 0; i < NPROBE; i++) {
        unsigned k = probes[i], j = kvhash(k);
        while (1) {
            unsigned kk = taos[j].k;
            if (kk == k) { s += taos[j].v; (*hits)++; break; }
            if (kk == KEMPTY) break;
            j = (j + 1) & KVMASK;
        }
    }
    return s;
}

// B: hash SoA scalar
static unsigned long long kv_b(unsigned *hits) {
    unsigned long long s = 0;
    for (unsigned i = 0; i < NPROBE; i++) {
        unsigned k = probes[i], j = kvhash(k);
        while (1) {
            unsigned kk = skey[j];
            if (kk == k) { s += sval[j]; (*hits)++; break; }
            if (kk == KEMPTY) break;
            j = (j + 1) & KVMASK;
        }
    }
    return s;
}

static unsigned kv_resolve_soa(unsigned k, unsigned j, unsigned *hit) {
    unsigned s = 0;
    while (1) {
        unsigned kk = skey[j];
        if (kk == k) { s += sval[j]; (*hit)++; return s; }
        if (kk == KEMPTY) return s;
        j = (j + 1) & KVMASK;
    }
}

// C: SoA + NEON (c1 arm C: vector compare, scalar resolve)
static unsigned long long kv_c(unsigned *hits) {
    unsigned long long s = 0;
    for (unsigned i = 0; i < NPROBE; i++) {
        unsigned k = probes[i], j = kvhash(k);
#ifdef HAVE_NEON
        while (1) {
            uint32x4_t ks = vld1q_u32(&skey[j]);
            uint32x4_t m = vorrq_u32(vceqq_u32(ks, vdupq_n_u32(k)),
                                     vceqq_u32(ks, vdupq_n_u32(KEMPTY)));
            if (vmaxvq_u32(m)) break;
            j = (j + 4) & KVMASK;
        }
#endif
        s += kv_resolve_soa(k, j, hits);
    }
    return s;
}

// D: C + batch-32 + prefetch (c1 arm D)
static unsigned long long kv_d(unsigned *hits) {
    unsigned long long s = 0;
    const unsigned K = 32;
    for (unsigned i = 0; i < NPROBE; i += K) {
        unsigned idx[32];
        for (unsigned j = 0; j < K && i + j < NPROBE; j++) {
            idx[j] = kvhash(probes[i + j]);
            __builtin_prefetch(&skey[idx[j]], 0, 1);
        }
        for (unsigned j = 0; j < K && i + j < NPROBE; j++) {
            unsigned k = probes[i + j], jj = idx[j];
#ifdef HAVE_NEON
            while (1) {
                uint32x4_t ks = vld1q_u32(&skey[jj]);
                uint32x4_t m = vorrq_u32(vceqq_u32(ks, vdupq_n_u32(k)),
                                         vceqq_u32(ks, vdupq_n_u32(KEMPTY)));
                if (vmaxvq_u32(m)) break;
                jj = (jj + 4) & KVMASK;
            }
#endif
            s += kv_resolve_soa(k, jj, hits);
        }
    }
    return s;
}

// E: PERFECT hash direct index, scalar — probe DELETED: no hash, no probe
// loop, no collision branch. ph[k] = value or SENT (in-domain misses).
static unsigned long long kv_e(unsigned *hits) {
    unsigned long long s = 0;
    for (unsigned i = 0; i < NPROBE; i++) {
        unsigned v = ph[probes[i]];
        if (v != SENT) { s += v; (*hits)++; }
    }
    return s;
}

// F: E + batch-32 prefetch staging — redundancy test: with the probe deleted
// there is no dependent chain left; does latency hiding still pay at all?
static unsigned long long kv_f(unsigned *hits) {
    unsigned long long s = 0;
    const unsigned K = 32;
    for (unsigned i = 0; i < NPROBE; i += K) {
        for (unsigned j = 0; j < K && i + j < NPROBE; j++)
            __builtin_prefetch(&ph[probes[i + j]], 0, 1);
        for (unsigned j = 0; j < K && i + j < NPROBE; j++) {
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

typedef unsigned long long (*kv_fn)(unsigned *);
#define NARM 6

int main(int argc, char **argv) {
    int reps = (argc > 1) ? atoi(argv[1]) : 7;
    scrub = malloc(SCRUB_BYTES);
    memset(scrub, 1, SCRUB_BYTES);

    kv_build();
    double pb0 = now(); ph_build(); double pb1 = now();
    fprintf(stderr, "perfect-table build: %.1f ms (untimed in reps)\n", (pb1 - pb0) / 1e6);

    kv_fn kvf[NARM] = { kv_a, kv_b, kv_c, kv_d, kv_e, kv_f };
    const char *kvn[NARM] = { "A_hash_aos_scalar", "B_hash_soa_scalar", "C_hash_soa_simd",
                              "D_hash_soa_simd_batch32_pf", "E_perfect_direct_scalar",
                              "F_perfect_direct_batch32_pf" };

    // sink verification: all arms, identical data -> identical sinks
    unsigned long long kvs[NARM]; unsigned hv[NARM];
    for (int v = 0; v < NARM; v++) { hv[v] = 0; kvs[v] = kvf[v](&hv[v]); }
    for (int v = 1; v < NARM; v++) {
        if (kvs[v] != kvs[0] || hv[v] != hv[0]) {
            fprintf(stderr, "SINK MISMATCH arm %d (%s): sum %llu vs %llu, hits %u vs %u\n",
                    v, kvn[v], kvs[v], kvs[0], hv[v], hv[0]);
            return 1;
        }
    }
    if (hv[0] != NPROBE / 4) {
        fprintf(stderr, "DEGENERATE WORKLOAD: hits %u != %u\n", hv[0], NPROBE / 4);
        return 1;
    }
    fprintf(stderr, "SINKS OK sum=%llu hits=%u/%u (all %d arms identical)\n",
            kvs[0], hv[0], NPROBE, NARM);

    // warm-up (untimed)
    { unsigned h; for (int v = 0; v < NARM; v++) { h = 0; kvf[v](&h); } }

    printf("arm,cache,rep,ms\n");
    for (int r = 0; r < reps; r++) {
        for (int v = 0; v < NARM; v++) {
            int a = (v + r) % NARM;                       // rotate order per rep (D8 drift rule)
            double t0 = now(); unsigned h = 0; unsigned long long s = kvf[a](&h); double t1 = now();
            (void)s;
            printf("%s,warm,%d,%.3f\n", kvn[a], r, (t1 - t0) / 1e6);
        }
        for (int v = 0; v < NARM; v++) {
            int a = (v + r) % NARM;
            scrub_cache();
            double t0 = now(); unsigned h = 0; unsigned long long s = kvf[a](&h); double t1 = now();
            (void)s;
            printf("%s,cold,%d,%.3f\n", kvn[a], r, (t1 - t0) / 1e6);
        }
        fflush(stdout);
    }
    return 0;
}
