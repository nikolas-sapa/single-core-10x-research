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
#include <time.h>

#if defined(__ARM_NEON) || defined(__aarch64__)
#include <arm_neon.h>
#define HAVE_NEON 1
#endif

static unsigned long long rs = 88172645463325252ULL;
static unsigned long long xs(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }
static double now(void) { struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts); return ts.tv_sec * 1e9 + ts.tv_nsec; }

// ---------------- KV store: open addressing, linear probe ----------------
#define KV_BITS 22
#define KVSLOT (1u << KV_BITS)
#define KVMASK (KVSLOT - 1u)
#define NKEYS (1u << 21)
#define NPROBE (1u << 21)
#define KEMPTY 0u
#define KVAL(x) ((x) ^ 0x9E3779B9u)

static unsigned *aos_k, *aos_v;        // AoS storage as parallel backing (struct below)
typedef struct { unsigned k, v; } Ent8;   // 8-byte packed entry (AoS)
static Ent8 *taos;                     // arm A/A2 table
static unsigned *skey, *sval;          // SoA tables (arm B/C/D)
static unsigned *probes;
static unsigned *inskeys;              // actually inserted keys (exact 25% hit pool)

static unsigned kvhash(unsigned k) { return (k * 2654435761u) >> (32 - KV_BITS); }

static void kv_build(void) {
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
static unsigned long long kv_a(unsigned hits) {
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
static unsigned long long kv_b(unsigned hits) {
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
static unsigned long long kv_a2(unsigned hits) {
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
static unsigned kv_resolve_soa(unsigned k, unsigned j, unsigned *hit) {
    unsigned s = 0;
    while (1) {
        unsigned kk = skey[j];
        if (kk == k) { s += sval[j]; (*hit)++; return s; }
        if (kk == KEMPTY) return s;
        j = (j + 1) & KVMASK;
    }
}
static unsigned long long kv_c(unsigned hits) {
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
static unsigned long long kv_d(unsigned hits) {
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

// ---------------- BFS: linked adjacency (AoS) vs CSR ----------------
#define NV (1u << 20)
#define DEG 4u
#define NE (NV * DEG)

typedef struct { int dst, nxt; } EdgeL;          // linked edge node (AoS)
static int *lhead; static EdgeL *ledges;         // arms A/A2
static int *row, *col;                           // CSR (arms B/C/D)
static int bfs_src;                              // a source with outgoing edges

static void bfs_build(void) {
    int *srctmp = malloc(4u * NE);
    ledges = malloc(sizeof(EdgeL) * NE);
    lhead = malloc(4u * NV);
    row = malloc(4u * (NV + 1));
    col = malloc(4u * NE);
    for (unsigned v = 0; v < NV; v++) lhead[v] = -1;
    int ec = 0;
    for (unsigned e = 0; e < NE; e++) {
        int a = (int)(xs() & (NV - 1)), b = (int)(xs() & (NV - 1));
        ledges[ec].dst = b; ledges[ec].nxt = lhead[a]; lhead[a] = ec;  // prepend
        srctmp[ec] = a; col[ec] = b; ec++;
    }
    // CSR: counting sort by source (same multiset of edges)
    for (unsigned v = 0; v <= NV; v++) row[v] = 0;
    for (unsigned e = 0; e < NE; e++) row[srctmp[e] + 1]++;
    for (unsigned v = 0; v < NV; v++) row[v + 1] += row[v];
    int *cur = malloc(4u * NV);
    for (unsigned v = 0; v < NV; v++) cur[v] = row[v];
    for (unsigned e = 0; e < NE; e++) col[cur[srctmp[e]]++] = ledges[e].dst;
    free(srctmp); free(cur);
    bfs_src = -1;
    for (unsigned v = 0; v < NV && bfs_src < 0; v++) if (lhead[v] != -1) bfs_src = (int)v;
}

static int *dist, *fcur, *fnxt;

// A: linked adjacency, scalar
static unsigned long long bfs_a(unsigned long long *reached, int *levels) {
    unsigned long long acc = 0; int cn = 0, nn = 0, level = 0; long long cnt = 0;
    fcur[cn++] = bfs_src; dist[bfs_src] = 0;
    while (cn) {
        nn = 0; level++;
        for (int i = 0; i < cn; i++) {
            int v = fcur[i];
            for (int e = lhead[v]; e != -1; e = ledges[e].nxt) {
                int u = ledges[e].dst;
                if (dist[u] == -1) { dist[u] = level; fnxt[nn++] = u; cnt++; acc += (unsigned)u * 2654435761u + (unsigned)level; }
            }
        }
        int *t = fcur; fcur = fnxt; fnxt = t; cn = nn;
    }
    *reached = acc ? *reached : 0; (void)reached; *levels = level; *reached = (unsigned long long)cnt;
    return acc;
}

// A2: linked adjacency, 4 front vertices lockstep, vectorized unvisited-test
// (same misses, one vector compare per step — D7's B-variant analogue)
static unsigned long long bfs_a2(unsigned long long *reached, int *levels) {
    unsigned long long acc = 0; int cn = 0, nn = 0, level = 0; long long cnt = 0;
    fcur[cn++] = bfs_src; dist[bfs_src] = 0;
    while (cn) {
        nn = 0; level++;
        int i = 0;
        for (; i + 4 <= cn; i += 4) {
            int e0 = lhead[fcur[i]], e1 = lhead[fcur[i+1]], e2 = lhead[fcur[i+2]], e3 = lhead[fcur[i+3]];
            int live[4] = { e0, e1, e2, e3 };
            int any = e0 != -1 || e1 != -1 || e2 != -1 || e3 != -1;
            while (any) {
                int d0 = (live[0] != -1) ? ledges[live[0]].dst : -1;
                int d1 = (live[1] != -1) ? ledges[live[1]].dst : -1;
                int d2 = (live[2] != -1) ? ledges[live[2]].dst : -1;
                int d3 = (live[3] != -1) ? ledges[live[3]].dst : -1;
                int db[4] = { d0, d1, d2, d3 };
                int dd[4] = { -1, -1, -1, -1 };
                for (int j = 0; j < 4; j++) if (db[j] != -1) dd[j] = dist[db[j]];
#ifdef HAVE_NEON
                int32x4_t dv = vld1q_s32(dd);
                uint32x4_t m = vceqq_s32(dv, vdupq_n_s32(-1));   // unvisited mask
                if (vmaxvq_u32(vreinterpretq_u32_s32(m))) {
                    for (int j = 0; j < 4; j++) {
                        int u = db[j];
                        if (u != -1 && dist[u] == -1) {
                            dist[u] = level; fnxt[nn++] = u; cnt++;
                            acc += (unsigned)u * 2654435761u + (unsigned)level;
                        }
                    }
                }
#else
                for (int j = 0; j < 4; j++) {
                    int u = db[j];
                    if (u != -1 && dist[u] == -1) { dist[u] = level; fnxt[nn++] = u; acc += (unsigned)u * 2654435761u + (unsigned)level; }
                }
#endif
                int n0 = (live[0] != -1) ? ledges[live[0]].nxt : -1;
                int n1 = (live[1] != -1) ? ledges[live[1]].nxt : -1;
                int n2 = (live[2] != -1) ? ledges[live[2]].nxt : -1;
                int n3 = (live[3] != -1) ? ledges[live[3]].nxt : -1;
                live[0] = n0; live[1] = n1; live[2] = n2; live[3] = n3;
                any = live[0] != -1 || live[1] != -1 || live[2] != -1 || live[3] != -1;
            }
        }
        for (; i < cn; i++) {
            int v = fcur[i];
            for (int e = lhead[v]; e != -1; e = ledges[e].nxt) {
                int u = ledges[e].dst;
                if (dist[u] == -1) { dist[u] = level; fnxt[nn++] = u; cnt++; acc += (unsigned)u * 2654435761u + (unsigned)level; }
            }
        }
        int *t = fcur; fcur = fnxt; fnxt = t; cn = nn;
    }
    (void)reached; *levels = level; *reached = (unsigned long long)cnt;
    return acc;
}

// B: CSR, scalar
static unsigned long long bfs_b(unsigned long long *reached, int *levels) {
    unsigned long long acc = 0; int cn = 0, nn = 0, level = 0; long long cnt = 0;
    fcur[cn++] = bfs_src; dist[bfs_src] = 0;
    while (cn) {
        nn = 0; level++;
        for (int i = 0; i < cn; i++) {
            int v = fcur[i];
            for (int e = row[v]; e < row[v + 1]; e++) {
                int u = col[e];
                if (dist[u] == -1) { dist[u] = level; fnxt[nn++] = u; cnt++; acc += (unsigned)u * 2654435761u + (unsigned)level; }
            }
        }
        int *t = fcur; fcur = fnxt; fnxt = t; cn = nn;
    }
    (void)reached; *levels = level; *reached = (unsigned long long)cnt;
    return acc;
}

// C: CSR + NEON: 4 consecutive col entries per vector load (layout pays),
// dist gather stays scalar (no NEON gather on this ISA — recorded).
static unsigned long long bfs_c(unsigned long long *reached, int *levels) {
    unsigned long long acc = 0; int cn = 0, nn = 0, level = 0; long long cnt = 0;
    fcur[cn++] = bfs_src; dist[bfs_src] = 0;
    while (cn) {
        nn = 0; level++;
        for (int i = 0; i < cn; i++) {
            int v = fcur[i];
            int st = row[v], en = row[v + 1], e = st;
#ifdef HAVE_NEON
            for (; e + 4 <= en; e += 4) {
                uint32x4_t cv = vld1q_u32((const unsigned *)&col[e]);
                unsigned cb[4];
                vst1q_u32(cb, cv);
                int dd[4];
                for (int j = 0; j < 4; j++) dd[j] = dist[cb[j]];
                int32x4_t dv = vld1q_s32(dd);
                uint32x4_t m = vceqq_s32(dv, vdupq_n_s32(-1));
                if (vmaxvq_u32(m)) {
                    for (int j = 0; j < 4; j++) {
                        int u = (int)cb[j];
                        if (dist[u] == -1) { dist[u] = level; fnxt[nn++] = u; cnt++; acc += (unsigned)u * 2654435761u + (unsigned)level; }
                    }
                }
            }
#endif
            for (; e < en; e++) {
                int u = col[e];
                if (dist[u] == -1) { dist[u] = level; fnxt[nn++] = u; cnt++; acc += (unsigned)u * 2654435761u + (unsigned)level; }
            }
        }
        int *t = fcur; fcur = fnxt; fnxt = t; cn = nn;
    }
    (void)reached; *levels = level; *reached = (unsigned long long)cnt;
    return acc;
}

// D: C + batch-32 + prefetch: stage row[]/col first lines for 32 front
// vertices, then expand (e2d S3 prefetch pattern, batched).
static unsigned long long bfs_d(unsigned long long *reached, int *levels) {
    unsigned long long acc = 0; int cn = 0, nn = 0, level = 0; long long cnt = 0;
    fcur[cn++] = bfs_src; dist[bfs_src] = 0;
    const int K = 32;
    while (cn) {
        nn = 0; level++;
        for (int i = 0; i < cn; i += K) {
            int lim = (i + K < cn) ? i + K : cn;
            for (int j = i; j < lim; j++)                 // issue: stage ranges
                __builtin_prefetch(&col[row[fcur[j]]], 0, 1);
            for (int j = i; j < lim; j++) {               // use: expand
                int v = fcur[j];
                int st = row[v], en = row[v + 1], e = st;
#ifdef HAVE_NEON
                for (; e + 4 <= en; e += 4) {
                    uint32x4_t cv = vld1q_u32((const unsigned *)&col[e]);
                    unsigned cb[4];
                    vst1q_u32(cb, cv);
                    for (int q = 0; q < 4; q++) {
                        int u = (int)cb[q];
                        if (dist[u] == -1) { dist[u] = level; fnxt[nn++] = u; cnt++; acc += (unsigned)u * 2654435761u + (unsigned)level; }
                    }
                }
#endif
                for (; e < en; e++) {
                    int u = col[e];
                    if (dist[u] == -1) { dist[u] = level; fnxt[nn++] = u; cnt++; acc += (unsigned)u * 2654435761u + (unsigned)level; }
                }
            }
        }
        int *t = fcur; fcur = fnxt; fnxt = t; cn = nn;
    }
    (void)reached; *levels = level; *reached = (unsigned long long)cnt;
    return acc;
}

// ---------------- harness ----------------
#define SCRUB_BYTES (256u << 20)
static unsigned long long *scrub;

static void scrub_cache(void) {
    unsigned long long s = 0;
    for (unsigned i = 0; i < SCRUB_BYTES / 8; i += 8) s += scrub[i];
    volatile unsigned long long keep = s; (void)keep;
}

typedef unsigned long long (*kv_fn)(unsigned);
typedef unsigned long long (*bfs_fn)(unsigned long long *, int *);

int main(int argc, char **argv) {
    int reps = (argc > 1) ? atoi(argv[1]) : 5;
    scrub = malloc(SCRUB_BYTES);
    memset(scrub, 1, SCRUB_BYTES);

    kv_build();
    bfs_build();
    dist = malloc(4u * NV); fcur = malloc(4u * NV); fnxt = malloc(4u * NV);

    kv_fn kvf[5] = { kv_a, kv_a2, kv_b, kv_c, kv_d };
    bfs_fn bfsf[5] = { bfs_a, bfs_a2, bfs_b, bfs_c, bfs_d };
    const char *kvn[5] = { "A_aos_scalar", "A2_aos_simd", "B_soa_scalar", "C_soa_simd", "D_soa_simd_batch32_pf" };
    const char *bfsn[5] = { "A_linked_scalar", "A2_linked_simd", "B_csr_scalar", "C_csr_simd", "D_csr_simd_batch32_pf" };

    // sink verification: all arms, identical data -> identical sinks.
    // dist[] MUST be re-initialized to -1 before EVERY bfs arm here: a stale
    // dist makes every arm trivially visit nothing and "agree" on 0/0/1 —
    // an equality check that cannot fail is not a check (caught in sanity run).
    unsigned long long kvs[5], bfss[5]; int lv[5]; unsigned long long rch[5];
    unsigned hits0 = 0;
    for (unsigned w = 0; w < NV; w++) dist[w] = -1;
    for (int v = 0; v < 5; v++) {
        kvs[v] = kvf[v](hits0); hits0 = 0;
        for (unsigned w = 0; w < NV; w++) dist[w] = -1;
        lv[v] = 0; rch[v] = 0;
        bfss[v] = bfsf[v](&rch[v], &lv[v]);
    }
    for (int v = 1; v < 5; v++) {
        if (kvs[v] != kvs[0] || bfss[v] != bfss[0] || lv[v] != lv[0] || rch[v] != rch[0]) {
            fprintf(stderr, "SINK MISMATCH arm %d: kv %llu vs %llu, bfs %llu vs %llu, levels %d vs %d, reached %llu vs %llu\n",
                    v, kvs[v], kvs[0], bfss[v], bfss[0], lv[v], lv[0], rch[v], rch[0]);
            return 1;
        }
    }
    if (rch[0] < NV / 2) {
        fprintf(stderr, "DEGENERATE TRAVERSAL: reached %llu of %u vertices — fix workload\n", rch[0], NV);
        return 1;
    }
    fprintf(stderr, "SINKS OK kv=%llu bfs=%llu levels=%d reached=%llu/%u\n", kvs[0], bfss[0], lv[0], rch[0], NV);

    // warm-up (untimed): pages, branch predictors, dist[] hot path decisions
    for (int v = 0; v < 5; v++) { hits0 = 0; kvf[v](hits0); }

    int order[5] = { 0, 1, 2, 3, 4 };
    printf("workload,arm,cache,run,ms\n");
    for (int r = 0; r < reps; r++) {
        int o0 = order[0]; // rotate variant order per rep (D8 drift rule)
        for (int v = 0; v < 5; v++) order[v] = (v + r) % 5; (void)o0;
        for (int v = 0; v < 5; v++) {
            int a = order[v];
            double t0 = now(); unsigned long long s = kvf[a](0); double t1 = now();
            (void)s;
            printf("kv,%s,warm,%d,%.3f\n", kvn[a], r, (t1 - t0) / 1e6);
        }
        for (int v = 0; v < 5; v++) {
            int a = order[v];
            scrub_cache();
            double t0 = now(); unsigned long long s = kvf[a](0); double t1 = now();
            (void)s;
            printf("kv,%s,cold,%d,%.3f\n", kvn[a], r, (t1 - t0) / 1e6);
        }
        // BFS: dist re-init outside timing; scrub after init for cold
        for (int v = 0; v < 5; v++) {
            int a = order[v];
            for (unsigned w = 0; w < NV; w++) dist[w] = -1;
            double t0 = now(); unsigned long long s = bfsf[a](&rch[0], &lv[0]); double t1 = now();
            (void)s;
            printf("bfs,%s,warm,%d,%.3f\n", bfsn[a], r, (t1 - t0) / 1e6);
        }
        for (int v = 0; v < 5; v++) {
            int a = order[v];
            for (unsigned w = 0; w < NV; w++) dist[w] = -1;
            scrub_cache();
            double t0 = now(); unsigned long long s = bfsf[a](&rch[0], &lv[0]); double t1 = now();
            (void)s;
            printf("bfs,%s,cold,%d,%.3f\n", bfsn[a], r, (t1 - t0) / 1e6);
        }
        fflush(stdout);
    }
    return 0;
}
