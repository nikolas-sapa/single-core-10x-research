// e_s2.c — P7-X-S2: change-propagation (self-adjusting computation) falsifier.
// Incremental BFS distance maintenance on a 10M-edge directed CSR graph
// (NV=2e6, mean out-degree 5), single source, hop distances.
//
// Arms (one unified binary, shared body, flag-toggled update strategy —
// P7-G26-6 layout-stratification control; fair baseline = campaign CSR BFS):
//   A  full campaign-style CSR BFS recompute per epoch (level queue, swap)
//   B  hand-rolled change propagation over dist/parent/parent-slot maps
//        deletion: parent-edge break -> FIFO label-correcting increase repair
//                  (recompute from in-CSR, parent-tree children cascade)
//        insertion: monotone FIFO decrease relaxation
//   Exact-output gates: (1) cross-arm sink equality per ABBA block (driver
//   enforced); (2) --mode verify replays the identical seeded stream and
//   compares the FULL dist map against a from-scratch oracle BFS after EVERY
//   epoch; any mismatch -> diag + exit 1 (fail closed).
//
// Protocol: taskpolicy -c utility (driver); CPU time primary
// (CLOCK_PROCESS_CPUTIME_ID); self-warm: one full untimed pass immediately
// before the timed pass (X-ORDER Amendment-1, predecessor-free warm state).
//
// usage: e_s2 --arm A|B --ratio 0..4 --rep R --session S --blockpos P
//             [--mode time|verify] [--epochs N]
//   ratio idx: 0=1e-2 (1e5 edits/epoch) 1=1e-3 (1e4) 2=1e-4 (1e3)
//              3=1e-5 (1e2) 4=1e-6 (10)

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <time.h>
#include <limits.h>

#ifndef NV
#define NV 2000000
#endif
#ifndef DEG
#define DEG 5
#endif
#define NE (NV * DEG)            /* directed edges (1e7 at campaign scale) */
#define POOL0 (NE / 25)          /* pre-deleted edge pool (insertion supply) */
#ifndef EPOCHS
#define EPOCHS 40
#endif
#define SRC 0
#define FQCAP NV                 /* FIFO ring: membership unique per stamp */

static int *orow, *ocol;         /* out-CSR; out-slot of edge e == e */
static int *irow, *icol;         /* in-CSR */
static int *ieid;                /* in-slot -> edge id (== out-slot) */
static int *esrc, *eisl;         /* edge id -> src vertex, original in-slot */
static int *enext, *ehead;       /* overflow in-adjacency for dst-changed edges */
static unsigned char *echg;      /* edge id -> dst changed since build (original in-slot retired) */
static unsigned char *oalive, *ialive, *ealive;
static int *dist, *par, *psl;    /* maintained map (canonical: -1 unreached) */
static int *dist2;               /* oracle map (verify mode) */
static int *q1, *q2;             /* BFS level queues / oracle frontiers */
static int *fq;                  /* repair FIFO ring */
static int *fq_stamp; static int fq_sq = 0;
static int fq_head, fq_tail, fq_cnt;
static int *pool; static int pool_n; static int pool_cap;
/* snapshots of the initial state for warm/restore */
static unsigned char *oalive0, *ialive0, *ealive0;
static int *dist0, *par0, *ps0, *pool0, *ocol0, *icol0, *ehead0;
static unsigned char *echg0;
static int *enext0;
static unsigned long long sink;
static long long reached_final;
static const int RATIO_EDITS[5] = {NE / 100, NE / 1000, NE / 10000, NE / 100000, NE / 1000000};
static int g_ep = 0;
static int g_dec = 0; /* edit regime: 0 = mixed ins+del, 1 = insertions only */

static unsigned long long rs;
static inline unsigned long long rng(void) {
    rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17;
    return rs * 2685821657736338717ULL;
}
static double now_ns(int cpu) {
    struct timespec ts;
    clock_gettime(cpu ? CLOCK_PROCESS_CPUTIME_ID : CLOCK_MONOTONIC, &ts);
    return (double)ts.tv_sec * 1e9 + (double)ts.tv_nsec;
}
static void die(const char *m) { fprintf(stderr, "FATAL: %s\n", m); exit(2); }
static void xmalloc_check(void *p, const char *what) {
    if (!p) { fprintf(stderr, "FATAL: malloc %s\n", what); exit(2); }
}

/* ---------------- build + initial state ---------------- */

static void build_graph(unsigned long long seed) {
    int *cnt = malloc((size_t)(NV + 1) * sizeof *cnt);
    int *cur = malloc((size_t)(NV + 1) * sizeof *cur);
    xmalloc_check(cnt, "cnt"); xmalloc_check(cur, "cur");
    /* edges: src = e/DEG (regular out-degree), dst random. Out-CSR is then
       trivially orow[v]=DEG*v with out-slot == edge id. In-CSR by count sort. */
    for (int e = 0; e < NE; e++) esrc[e] = e / DEG;
    rs = seed;
    for (int e = 0; e < NE; e++) ocol[e] = (int)(rng() % NV);
    memset(cnt, 0, (size_t)(NV + 1) * sizeof *cnt);
    for (int e = 0; e < NE; e++) cnt[ocol[e]]++;
    int acc = 0;
    for (int v = 0; v < NV; v++) { cur[v] = acc; acc += cnt[v]; irow[v] = acc - cnt[v]; }
    irow[NV] = acc; cur[NV] = acc;
    if (acc != NE) die("in-CSR count mismatch");
    for (int e = 0; e < NE; e++) {
        const int d = ocol[e];
        const int i = cur[d]++;
        icol[i] = esrc[e]; ieid[i] = e; eisl[e] = i;
    }
    for (int v = 0; v < NV; v++) orow[v] = DEG * v;
    orow[NV] = NE;
    memset(ealive, 1, NE); memset(oalive, 1, NE); memset(ialive, 1, NE);
    memset(echg, 0, NE);
    for (int v = 0; v < NV; v++) ehead[v] = -1;
    free(cnt); free(cur);
}

static void predelete_pool(void) {
    pool_n = 0;
    for (int i = 0; i < POOL0; i++) {
        int e = (int)((long long)i * (NE / POOL0)); /* uniform src spread */
        ealive[e] = 0; oalive[e] = 0; ialive[eisl[e]] = 0;
        pool[pool_n++] = e;
    }
}

/* initial full BFS with parent recording (canonical dist, -1 unreached) */
__attribute__((noinline))
static void bfs_full_par(int *d, int *pr, int *ps, int *qa, int *qb) {
    memset(d, 0xFF, (size_t)NV * sizeof *d);
    int cn = 1, nn = 0, level = 0;
    d[SRC] = 0; pr[SRC] = -1; ps[SRC] = -1; qa[0] = SRC;
    while (cn) {
        nn = 0; level++;
        for (int i = 0; i < cn; i++) {
            const int v = qa[i];
            const int r1 = orow[v + 1];
            for (int j = orow[v]; j < r1; j++) {
                if (!oalive[j]) continue;
                const int u = ocol[j];
                if (d[u] < 0) { d[u] = level; pr[u] = v; ps[u] = j; qb[nn++] = u; }
            }
        }
        int *t = qa; qa = qb; qb = t; cn = nn;
    }
}

/* from-scratch oracle (independently structured: frontier copy, no swap) */
__attribute__((noinline))
static void bfs_oracle(int *d, int *f1, int *f2) {
    memset(d, 0xFF, (size_t)NV * sizeof *d);
    int n1 = 1, level = 0;
    d[SRC] = 0; f1[0] = SRC;
    while (n1 > 0) {
        int n2 = 0; level++;
        for (int k = 0; k < n1; k++) {
            const int v = f1[k];
            const int r1 = orow[v + 1];
            for (int j = orow[v]; j < r1; j++) {
                if (oalive[j]) {
                    const int u = ocol[j];
                    if (d[u] == -1) { d[u] = level; f2[n2++] = u; }
                }
            }
        }
        for (int k = 0; k < n2; k++) f1[k] = f2[k];
        n1 = n2;
    }
}

/* ---------------- change propagation (arm B) ---------------- */

static inline void fq_push(int v) {
    if (fq_stamp[v] == fq_sq) return;
    if (fq_cnt >= FQCAP) die("FIFO overflow");
    fq_stamp[v] = fq_sq;
    fq[fq_tail] = v; fq_tail++; fq_cnt++;
    if (fq_tail == FQCAP) fq_tail = 0;
}
static inline int fq_pop(void) {
    int v = fq[fq_head]; fq_head++; fq_cnt--;
    if (fq_head == FQCAP) fq_head = 0;
    fq_stamp[v] = 0;
    return v;
}

/* deletion of edge (u -> v), out-slot osl (flags already cleared) */
static void del_repair(int u, int osl) {
    const int v = ocol[osl];
    if (!(par[v] == u && psl[v] == osl)) return;  /* not a tree edge: dist unchanged */
    fq_sq++; fq_head = fq_tail = fq_cnt = 0;
    fq_push(v);
    while (fq_cnt) {
        const int x = fq_pop();
        int best = INT_MAX, bw = -1, bsl = -1;
        for (int i = irow[x]; i < irow[x + 1]; i++) {
            if (!ialive[i]) continue;
            const int w = icol[i];
            if (w == x) continue;   /* self-loop can never be a parent candidate */
            if (dist[w] >= 0) {
                const int nd = dist[w] + 1;
                if (nd < best) { best = nd; bw = w; bsl = ieid[i]; }
            }
        }
        for (int e2 = ehead[x]; e2 >= 0; e2 = enext[e2]) {   /* dst-changed in-edges */
            const int w = esrc[e2];
            if (w == x) continue;
            if (dist[w] >= 0) {
                const int nd = dist[w] + 1;
                if (nd < best) { best = nd; bw = w; bsl = e2; }
            }
        }
        if (best < dist[x]) die("increase-phase monotonicity violated"); /* fail closed */
        if (best == INT_MAX) {
            if (dist[x] >= 0) {
                dist[x] = -1; par[x] = -1; psl[x] = -1;
                for (int j = orow[x]; j < orow[x + 1]; j++) {
                    if (oalive[j] && par[ocol[j]] == x) fq_push(ocol[j]);
                }
            }
        } else if (best > dist[x]) {
            dist[x] = best; par[x] = bw; psl[x] = bsl;
            for (int j = orow[x]; j < orow[x + 1]; j++) {
                if (oalive[j] && par[ocol[j]] == x) fq_push(ocol[j]);
            }
        } else if (bw != par[x]) {
            par[x] = bw; psl[x] = bsl;   /* same-level reattachment */
        }
    }
}

/* insertion of edge (u -> v), out-slot osl (flags already set, cols written) */
static void ins_cascade(int u, int osl, int v) {
    if (dist[u] < 0) return;
    const int nd = dist[u] + 1;
    if (dist[v] >= 0 && nd >= dist[v]) return;
    dist[v] = nd; par[v] = u; psl[v] = osl;
    fq_sq++; fq_head = fq_tail = fq_cnt = 0;
    fq_push(v);
    while (fq_cnt) {
        const int x = fq_pop();
        const int dx1 = dist[x] + 1;
        for (int j = orow[x]; j < orow[x + 1]; j++) {
            if (!oalive[j]) continue;
            const int y = ocol[j];
            if (dist[y] < 0 || dx1 < dist[y]) {
                dist[y] = dx1; par[y] = x; psl[y] = j; fq_push(y);
            }
        }
    }
}

/* ---------------- overflow in-adjacency (dst-changed edges) ---------------- */

static inline void ov_link(int e, int v) {
    enext[e] = ehead[v]; ehead[v] = e;
}
static void ov_unlink(int e, int v) {
    int *p = &ehead[v];
    while (*p != e) { if (*p < 0) die("ov_unlink: edge not in dst list"); p = &enext[*p]; }
    *p = enext[e];
}

/* ---------------- shared edit stream ---------------- */

static void apply_edits(int arm, int edits) {
    for (int k = 0; k < edits; k++) {
        if (pool_n >= pool_cap) die("pool overflow");
        if (g_dec ? (pool_n > 0) : (pool_n > 0 && (rng() & 1))) {   /* insertion */
            const int idx = (int)(rng() % (unsigned)pool_n);
            const int e = pool[idx];
            pool[idx] = pool[--pool_n];
            const int u = esrc[e];
            const int v = (int)(rng() % NV);
            if (getenv("E_S2_TRACE") && g_ep == atoi(getenv("E_S2_TRACE")))
                fprintf(stderr, "TRACE ins k=%d e=%d u=%d v=%d du=%d dv=%d\n", k, e, u, v, dist[u], dist[v]);
            { static int we = -1; if (we == -1) { const char *w = getenv("E_S2_EDGE"); if (w) we = atoi(w); else we = -2; }
              if (e == we) fprintf(stderr, "EDGE ins ep=%d k=%d e=%d newv=%d pooln=%d\n", g_ep, k, e, v, pool_n); }
            if (!echg[e]) echg[e] = 1;             /* retire original in-slot (first revival) */
            ocol[e] = v;                           /* new dst; in-adjacency via overflow list */
            ov_link(e, v);
            oalive[e] = 1; ealive[e] = 1;          /* ialive[eisl[e]] stays 0 (retired slot) */
            if (arm == 'B') ins_cascade(u, e, v);
        } else {                                    /* deletion */
            int e;
            do { e = (int)(rng() % NE); } while (!ealive[e]);
            ealive[e] = 0; oalive[e] = 0;
            if (echg[e]) ov_unlink(e, ocol[e]); else ialive[eisl[e]] = 0;
            pool[pool_n++] = e;
            if (getenv("E_S2_TRACE") && g_ep == atoi(getenv("E_S2_TRACE")))
                fprintf(stderr, "TRACE del k=%d e=%d u=%d v=%d du=%d dv=%d parv=%d pslv=%d\n",
                        k, e, esrc[e], ocol[e], dist[esrc[e]], dist[ocol[e]], par[ocol[e]], psl[ocol[e]]);
            { static int we = -1; if (we == -1) { const char *w = getenv("E_S2_EDGE"); if (w) we = atoi(w); else we = -2; }
              if (e == we) fprintf(stderr, "EDGE del ep=%d k=%d e=%d v=%d pooln=%d\n", g_ep, k, e, ocol[e], pool_n); }
            if (arm == 'B') del_repair(esrc[e], e);
        }
    }
}

static inline void sink_fold(const int *d) {
    unsigned long long s = 0; long long cnt = 0;
    for (int i = 0; i < NV; i++) {
        const int dv = d[i];
        if (dv >= 0) { s += (unsigned)(dv + 1); cnt++; }
    }
    sink = sink * 1000003ULL + s + (unsigned long long)cnt * 0x9E3779B97F4A7C15ULL;
    reached_final = cnt;
    if (getenv("E_S2_DBG")) fprintf(stderr, "DBG ep=%d s=%llu cnt=%lld\n", g_ep, s, cnt);
}

static void snapshot_save(void) {
    memcpy(oalive0, oalive, NE); memcpy(ialive0, ialive, NE); memcpy(ealive0, ealive, NE);
    memcpy(ocol0, ocol, (size_t)NE * sizeof *ocol); memcpy(icol0, icol, (size_t)NE * sizeof *icol);
    memcpy(echg0, echg, NE); memcpy(enext0, enext, (size_t)NE * sizeof *enext);
    memcpy(ehead0, ehead, (size_t)NV * sizeof *ehead);
    memcpy(dist0, dist, (size_t)NV * sizeof *dist);
    memcpy(par0, par, (size_t)NV * sizeof *par);
    memcpy(ps0, psl, (size_t)NV * sizeof *psl);
    memcpy(pool0, pool, (size_t)POOL0 * sizeof *pool);
}
static void snapshot_restore(void) {
    memcpy(oalive, oalive0, NE); memcpy(ialive, ialive0, NE); memcpy(ealive, ealive0, NE);
    memcpy(ocol, ocol0, (size_t)NE * sizeof *ocol); memcpy(icol, icol0, (size_t)NE * sizeof *icol);
    memcpy(echg, echg0, NE); memcpy(enext, enext0, (size_t)NE * sizeof *enext);
    memcpy(ehead, ehead0, (size_t)NV * sizeof *ehead);
    memcpy(dist, dist0, (size_t)NV * sizeof *dist);
    memcpy(par, par0, (size_t)NV * sizeof *par);
    memcpy(psl, ps0, (size_t)NV * sizeof *psl);
    memcpy(pool, pool0, (size_t)POOL0 * sizeof *pool);
    pool_n = POOL0;
    sink = 0; fq_sq = 0; memset(fq_stamp, 0, (size_t)NV * sizeof *fq_stamp);
}

/* ---------------- passes ---------------- */

static void run_pass(int arm, int edits, int epochs) {
    g_ep = 0;
    for (int ep = 0; ep < epochs; ep++) {
        apply_edits(arm, edits);
        if (arm == 'A') {
            /* full CSR BFS recompute (campaign baseline shape, dist only) */
            memset(dist, 0xFF, (size_t)NV * sizeof *dist);
            int cn = 1, nn = 0, level = 0;
            dist[SRC] = 0; q1[0] = SRC;
            while (cn) {
                nn = 0; level++;
                for (int i = 0; i < cn; i++) {
                    const int v = q1[i];
                    const int r1 = orow[v + 1];
                    for (int j = orow[v]; j < r1; j++) {
                        if (!oalive[j]) continue;
                        const int u = ocol[j];
                        if (dist[u] < 0) { dist[u] = level; q2[nn++] = u; }
                    }
                }
                int *t = q1; q1 = q2; q2 = t; cn = nn;
            }
        }
        sink_fold(dist); g_ep++;
    }
}

static void verify_pass(int arm, int edits, int epochs, int rep, int ridx) {
    /* gate the initial state too */
    bfs_oracle(dist2, q1, q2);
    if (memcmp(dist, dist2, (size_t)NV * sizeof *dist) != 0) {
        for (int i = 0, n = 0; i < NV && n < 8; i++)
            if (dist[i] != dist2[i]) { fprintf(stderr, "MISMATCH init v=%d got=%d want=%d\n", i, dist[i], dist2[i]); n++; }
        fprintf(stderr, "FAIL: initial state oracle mismatch arm=%c ratio=%d rep=%d\n", arm, ridx, rep);
        exit(1);
    }
    fprintf(stderr, "verify ok ep=-1 arm=%c ratio=%d rep=%d\n", arm, ridx, rep);
    g_ep = 0;
    for (int ep = 0; ep < epochs; ep++) {
        apply_edits(arm, edits);
        if (arm == 'A') { /* same recompute as run_pass */
            memset(dist, 0xFF, (size_t)NV * sizeof *dist);
            int cn = 1, nn = 0, level = 0;
            dist[SRC] = 0; q1[0] = SRC;
            while (cn) {
                nn = 0; level++;
                for (int i = 0; i < cn; i++) {
                    const int v = q1[i];
                    const int r1 = orow[v + 1];
                    for (int j = orow[v]; j < r1; j++) {
                        if (!oalive[j]) continue;
                        const int u = ocol[j];
                        if (dist[u] < 0) { dist[u] = level; q2[nn++] = u; }
                    }
                }
                int *t = q1; q1 = q2; q2 = t; cn = nn;
            }
        }
        bfs_oracle(dist2, q1, q2);
        if (memcmp(dist, dist2, (size_t)NV * sizeof *dist) != 0) {
            int n = 0;
            for (int i = 0; i < NV && n < 8; i++)
                if (dist[i] != dist2[i]) { fprintf(stderr, "MISMATCH ep=%d v=%d got=%d want=%d\n", ep, i, dist[i], dist2[i]); n++; }
            fprintf(stderr, "FAIL: epoch %d oracle mismatch arm=%c ratio=%d rep=%d\n", ep, arm, ridx, rep);
            exit(1);
        }
        sink_fold(dist); g_ep++;
        fprintf(stderr, "verify ok ep=%d arm=%c ratio=%d rep=%d\n", ep, arm, ridx, rep);
    }
}

/* ---------------- main ---------------- */

int main(int argc, char **argv) {
    int arm = 'A', ridx = 2, rep = 0, session = 0, blockpos = 0, epochs = EPOCHS, warm = 1;
    const char *mode = "time";
    unsigned long long seedbase = 0x525032D5E10C0FFULL;
    for (int i = 1; i < argc; i++) {
        if (!strcmp(argv[i], "--arm")) arm = argv[++i][0];
        else if (!strcmp(argv[i], "--ratio")) ridx = atoi(argv[++i]);
        else if (!strcmp(argv[i], "--rep")) rep = atoi(argv[++i]);
        else if (!strcmp(argv[i], "--session")) session = atoi(argv[++i]);
        else if (!strcmp(argv[i], "--blockpos")) blockpos = atoi(argv[++i]);
        else if (!strcmp(argv[i], "--mode")) mode = argv[++i];
        else if (!strcmp(argv[i], "--epochs")) epochs = atoi(argv[++i]);
        else if (!strcmp(argv[i], "--edits")) g_dec = !strcmp(argv[++i], "dec");
        else if (!strcmp(argv[i], "--warm")) warm = atoi(argv[++i]);
        else { fprintf(stderr, "bad arg %s\n", argv[i]); return 2; }
    }
    if (ridx < 0 || ridx > 4) die("ratio idx 0..4");
    const int edits = RATIO_EDITS[ridx];
    const unsigned long long seed = seedbase
        ^ (0x9E3779B97F4A7C15ULL * (unsigned long long)(rep + 1))
        ^ (0xBF58476D1CE4E5B9ULL * (unsigned long long)(ridx + 1));

    orow = malloc((size_t)(NV + 1) * sizeof *orow);
    ocol = malloc((size_t)NE * sizeof *ocol);
    irow = malloc((size_t)(NV + 1) * sizeof *irow);
    icol = malloc((size_t)NE * sizeof *icol);
    ieid = malloc((size_t)NE * sizeof *ieid);
    esrc = malloc((size_t)NE * sizeof *esrc);
    eisl = malloc((size_t)NE * sizeof *eisl);
    enext = malloc((size_t)NE * sizeof *enext);
    ehead = malloc((size_t)NV * sizeof *ehead);
    echg = malloc(NE);
    oalive = malloc(NE); ialive = malloc(NE); ealive = malloc(NE);
    dist = malloc((size_t)NV * sizeof *dist); par = malloc((size_t)NV * sizeof *par);
    psl = malloc((size_t)NV * sizeof *psl); dist2 = malloc((size_t)NV * sizeof *dist2);
    q1 = malloc((size_t)NV * sizeof *q1); q2 = malloc((size_t)NV * sizeof *q2);
    fq = malloc((size_t)FQCAP * sizeof *fq);
    fq_stamp = calloc(NV, sizeof *fq_stamp);
    pool_cap = POOL0 + edits * epochs + 64;   /* deletions can outpace insertions */
    pool = malloc((size_t)pool_cap * sizeof *pool);
    oalive0 = malloc(NE); ialive0 = malloc(NE); ealive0 = malloc(NE);
    ocol0 = malloc((size_t)NE * sizeof *ocol0); icol0 = malloc((size_t)NE * sizeof *icol0);
    echg0 = malloc(NE); enext0 = malloc((size_t)NE * sizeof *enext0);
    ehead0 = malloc((size_t)NV * sizeof *ehead0);
    dist0 = malloc((size_t)NV * sizeof *dist0); par0 = malloc((size_t)NV * sizeof *par0);
    ps0 = malloc((size_t)NV * sizeof *ps0); pool0 = malloc((size_t)POOL0 * sizeof *pool0);
    if (!orow || !ocol || !irow || !icol || !ieid || !esrc || !eisl || !oalive ||
        !ialive || !ealive || !dist || !par || !psl || !dist2 || !q1 || !q2 ||
        !enext || !ehead || !echg || !echg0 || !enext0 || !ehead0 ||
        !fq || !fq_stamp || !pool || !oalive0 || !ialive0 || !ealive0 || !dist0 ||
        !par0 || !ps0 || !pool0 || !ocol0 || !icol0) die("alloc");

    build_graph(seed);
    predelete_pool();
    bfs_full_par(dist, par, psl, q1, q2);      /* initial maintained state */
    snapshot_save();

    if (!strcmp(mode, "verify")) {
        rs = seed ^ 0xA5A5A5A5A5A5A5A5ULL;   /* identical stream to timed pass */
        verify_pass(arm, edits, epochs, rep, ridx);
        printf("e_s2,%d,verify,%c,%d,%d,%d,%d,0,0,%llu,%lld,%d\n",
               session, arm, ridx, edits, rep, blockpos,
               (unsigned long long)sink, reached_final, epochs);
        return 0;
    }

    /* self-warm: one full untimed pass immediately before the timed pass */
    if (warm) {
        rs = seed ^ 0xA5A5A5A5A5A5A5A5ULL;   /* warm uses same schedule, own stream */
        run_pass(arm, edits, epochs);
        snapshot_restore();
    }

    rs = seed ^ 0xA5A5A5A5A5A5A5A5ULL;   /* identical stream as warm */
    const double w0 = now_ns(0);
    const double t0 = now_ns(1);
    run_pass(arm, edits, epochs);
    const double t1 = now_ns(1);
    const double w1 = now_ns(0);
    const unsigned long long cpu_ns = (unsigned long long)(t1 - t0);
    const unsigned long long wall_ns = (unsigned long long)(w1 - w0);
    volatile unsigned long long keep = sink; (void)keep;
    printf("e_s2,%d,time,%c,%d,%d,%d,%d,%llu,%llu,%llu,%lld,%d\n",
           session, arm, ridx, edits, rep, blockpos,
           cpu_ns, wall_ns, (unsigned long long)sink, reached_final, epochs);
    fprintf(stderr, "arm=%c ratio=%d rep=%d cpu_ms=%.2f\n",
            arm, ridx, rep, (double)cpu_ns / 1e6);
    return 0;
}
