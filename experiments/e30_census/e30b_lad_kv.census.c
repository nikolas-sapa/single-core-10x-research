// C1 (Phase 6): 4-arm ladder on NEW workloads — extends Phase 4's measured
// composition laws (phase4/SYNTHESIS.md, D7 exp1) beyond the hash-join kernel.
//
// Workloads (both sized for the DRAM regime, ~30 MB working sets):
//   KV  : open-addressing linear-probe u32->u32 point-lookup table, 2^22 slots,
//         2^21 keys (LF 0.5), 2^21 probes, 25% hits. DISTINCT from the phase-4
//         chained hash join: this is the production hash-table shape (F14/Swiss
//         class), where layout = AoS packed entries vs SoA split arrays.
//   BFS : level-synchronous BFS on a random directed graph, 2^20 vertices,
//         avg degree 4 (2^22 edges). Layout = linked per-vertex adjacency
//         (AoS, pointer-chased edge lists) vs CSR.
//
// Arms (per workload):
//   A  : baseline AoS, scalar
//   A2 : A + explicit SIMD (NEON)   -- ISOLATION CONTROL (D7's A4 analogue):
//        measures SIMD marginal on the *non-layouted* baseline, needed for the
//        layout-unlocks-SIMD interaction coefficient (C/B)/(A2/A).
//   B  : layout only (SoA for KV / CSR for BFS), scalar
//   C  : B + explicit SIMD (NEON)
//   D  : C + batch-32 issue/use staging + software prefetch
//
// All variants do identical logical work on identical data; sinks
// (order-independent sums + hit/visit counts) must match exactly every run.
// Cache: WARM = back-to-back reps, data resident. COLD = 256 MB scrub buffer
// touched before every timed rep (evicts L1/L2/SLC). Dist[] init is outside
// the timed region; the scrub runs after init so BFS cold includes dist
// first-touch. Variant order is rotated per rep (D8 scheduler-drift rule).
//
// Single-core purity: one thread, run under `taskpolicy -c utility`
// (D8/EV-1 clamp; macOS has no hard pinning — named confound, phase4/d8).
// Sattolo note: no random permutation chase here (open addressing + BFS
// traversal), so the rho-cycle trap does not apply; probe keys and graph
// edges come from the campaign xorshift (fixed seed 88172645463325252).
//
// Build: cc -O2 -arch arm64 -o c1_ladder c1_ladder.c
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

unsigned long long rs = 88172645463325252ULL;
unsigned long long xs(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }

// ---------------- KV store: open addressing, linear probe ----------------
#define KV_BITS 22
#define KVSLOT (1u << KV_BITS)
#define KVMASK (KVSLOT - 1u)
#define NKEYS (1u << 21)
#define NPROBE (1u << 21)
#define KEMPTY 0u
#define KVAL(x) ((x) ^ 0x9E3779B9u)

unsigned *aos_k, *aos_v;        // AoS storage as parallel backing (struct below)
typedef struct { unsigned k, v; } Ent8;   // 8-byte packed entry (AoS)
static Ent8 *taos;                     // arm A/A2 table
unsigned *skey, *sval;          // SoA tables (arm B/C/D)
unsigned *probes;
unsigned *inskeys;              // actually inserted keys (exact 25% hit pool)

unsigned kvhash(unsigned k) { return (k * 2654435761u) >> (32 - KV_BITS); }

void kv_build(void) {
    taos = malloc(sizeof(Ent8) * KVSLOT);
    skey = malloc(4u * KVSLOT);
    sval = malloc(4u * KVSLOT);
    for (unsigned i = 0; i < KVSLOT; i++) { taos[i].k = KEMPTY; skey[i] = KEMPTY; }
    // identical insertion sequence builds both layouts (same slot order)
    for (unsigned i = 0; i < NKEYS; i++) {
        unsigned k = (unsigned)xs(); if (k == KEMPTY) k = 1;
        unsigned v = KVAL(k);
        unsigned j = kvhash(k);
        while (taos[j].k != KEMPTY) j = (j + 1) & KVMASK;
        taos[j].k = k; taos[j].v = v;
        skey[j] = k; sval[j] = v;
    }
    probes = malloc(4u * NPROBE);
    inskeys = malloc(4u * NKEYS);
    for (unsigned i = 0, n = 0; i < KVSLOT && n < NKEYS; i++)
        if (skey[i] != KEMPTY) inskeys[n++] = skey[i];
    for (unsigned i = 0; i < NPROBE; i++)
        probes[i] = (i % 4 == 0) ? inskeys[xs() & (NKEYS - 1)] : ((unsigned)xs() | 1u);
}

// A: AoS scalar
unsigned long long kv_a(unsigned hits) {
    unsigned long long s = 0;
    for (unsigned i = 0; i < NPROBE; i++) {
        unsigned k = probes[i], j = kvhash(k);
        while (1) {
            unsigned kk = taos[j].k;
            if (kk == k) { s += taos[j].v; hits++; break; }
            if (kk == KEMPTY) break;
            j = (j + 1) & KVMASK;
        }
    }
    return s ^ ((unsigned long long)hits << 32);
}

// B: SoA scalar
unsigned long long kv_b(unsigned hits) {
    unsigned long long s = 0;
    for (unsigned i = 0; i < NPROBE; i++) {
        unsigned k = probes[i], j = kvhash(k);
        while (1) {
            unsigned kk = skey[j];
            if (kk == k) { s += sval[j]; hits++; break; }
            if (kk == KEMPTY) break;
            j = (j + 1) & KVMASK;
        }
    }
    return s ^ ((unsigned long long)hits << 32);
}

// A2: AoS + NEON (isolation control): D7's B-variant analogue — 4 probes'
// linear-probe chains walked in LOCKSTEP, 4 scalar gathers of packed keys,
// one vector compare per step. Same misses as the scalar arm; compare only.
unsigned long long kv_a2(unsigned hits) {
    unsigned long long s = 0;
    for (unsigned i = 0; i + 4 <= NPROBE; i += 4) {
        unsigned j[4], done[4] = { 0, 0, 0, 0 };
        for (int q = 0; q < 4; q++) j[q] = kvhash(probes[i + q]);
#ifdef HAVE_NEON
        uint32x4_t kq = vld1q_u32(&probes[i]);
        int any = 1;
        while (any) {
            any = 0;
            unsigned kb[4], mh[4], me[4];
            for (int q = 0; q < 4; q++) kb[q] = done[q] ? KEMPTY : taos[j[q]].k;
            uint32x4_t kvv = vld1q_u32(kb);
            vst1q_u32(mh, vceqq_u32(kvv, kq));                    // lane match
            vst1q_u32(me, vceqq_u32(kvv, vdupq_n_u32(KEMPTY)));   // lane empty
            for (int q = 0; q < 4; q++) {
                if (done[q]) continue;
                if (mh[q]) { s += taos[j[q]].v; hits++; done[q] = 1; }
                else if (me[q]) done[q] = 1;
                else { j[q] = (j[q] + 1) & KVMASK; any = 1; }
            }
        }
#else
        for (int q = 0; q < 4; q++) {
            unsigned k = probes[i + q], jj = j[q];
            while (1) {
                unsigned kk = taos[jj].k;
                if (kk == k) { s += taos[jj].v; hits++; break; }
                if (kk == KEMPTY) break;
                jj = (jj + 1) & KVMASK;
            }
        }
#endif
    }
    return s ^ ((unsigned long long)hits << 32);
}

// C: SoA + NEON: vector compare of 4 consecutive slot keys per step, then a
// scalar resolve of the matched block (same scan order as the scalar arm).
unsigned kv_resolve_soa(unsigned k, unsigned j, unsigned *hit) {
    unsigned s = 0;
    while (1) {
        unsigned kk = skey[j];
        if (kk == k) { s += sval[j]; (*hit)++; return s; }
        if (kk == KEMPTY) return s;
        j = (j + 1) & KVMASK;
    }
}
unsigned long long kv_c(unsigned hits) {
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
        // slots [jstart..j-1] are proven non-match/non-empty by the vector scan;
        // resolve from j (match or empty is inside [j..j+3]) — same result
        // as the scalar arm's first-match scan from jstart.
        s += kv_resolve_soa(k, j, &hits);
    }
    return s ^ ((unsigned long long)hits << 32);
}

// D: C + batch-32 + prefetch. Stage: hash all 32, prefetch first key lines.
// Use: run the arm-C probe per key (first line already in flight).
unsigned long long kv_d(unsigned hits) {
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
            s += kv_resolve_soa(k, jj, &hits);
        }
    }
    return s ^ ((unsigned long long)hits << 32);
}
