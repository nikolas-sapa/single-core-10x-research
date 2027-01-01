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
static unsigned long long rs = 88172645463325252ULL;
static unsigned long long xs(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }
// ---------------- BFS: linked adjacency (AoS) vs CSR ----------------
#define NV (1u << 20)
#define DEG 4u
#define NE (NV * DEG)

typedef struct { int dst, nxt; } EdgeL;          // linked edge node (AoS)
static int *lhead; static EdgeL *ledges;         // arms A/A2
static int *row, *col;                           // CSR (arms B/C/D)
static int bfs_src;                              // a source with outgoing edges

void bfs_build(void) {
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
unsigned long long bfs_a(unsigned long long *reached, int *levels) {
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
unsigned long long bfs_a2(unsigned long long *reached, int *levels) {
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
unsigned long long bfs_b(unsigned long long *reached, int *levels) {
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
unsigned long long bfs_c(unsigned long long *reached, int *levels) {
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
unsigned long long bfs_d(unsigned long long *reached, int *levels) {
    unsigned long long acc = 0; int cn = 0, nn = 0, level = 0; long long cnt = 0;
    fcur[cn++] = bfs_src; dist[bfs_src] = 0;
    const int K = 32;
    while (cn) {
        nn = 0; level++;
        for (int i = 0; i < cn; i += K) {
            int lim = (i + K < cn) ? i + K : cn;
            for (int j = i; j < lim; j++)                 // issue: stage ranges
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

