/* e_s1.c — P7-X-S1: dynamic-graph repair falsifier (P7-C-R7 §G3 as amended by
 * P7-G21's measured anchors). Batch-size sweep of repair-vs-rebuild economics
 * on a 10M-edge directed CSR graph (NV=2e6, mean out-degree 5), single source,
 * unit hop distances. Sibling of e_s2.c (shared harness per C-R7): identical
 * graph build, edit stream, oracle, and gate machinery.
 *
 * Arms (ONE unified binary, shared body, flag-toggled update strategy —
 * P7-G26-6 layout-stratification control):
 *   A  rebuild-once: apply the whole batch un-repaired, then ONE full
 *      campaign-style CSR BFS re-run per epoch (the task's fair baseline:
 *      per-epoch consumption, NOT naive per-edge recompute).
 *   B  hybrid-threshold dynamic repair: per-edit incremental repair (S2
 *      change-propagation machinery: parent-edge break -> FIFO label-
 *      correcting increase repair; insertions -> monotone decrease cascade),
 *      with the threshold rule: if batch > k*, rebuild instead (the driver
 *      sweeps b; k* is located by the measured crossover, never assumed).
 *   C  Even-Shiloach-class repair (named-class arm): decremental direction =
 *      classic ES level-decay wavefront (per-level buckets: invalidated
 *      vertices reattach via an alive in-neighbor at level-1 or invalidate
 *      their tree-children one level down; each vertex reprocessed once per
 *      level increase); incremental direction = the same monotone decrease
 *      cascade as B. Same threshold rule as B. Reported, never decides A-vs-B.
 *
 * Exact-output gates (fail-closed):
 *   --mode verify replays the identical seeded stream and after EVERY epoch
 *   (plus the initial state) compares the FULL dist map against a from-scratch
 *   oracle BFS (independently structured). Mismatch -> diag + exit 1.
 *   Timed passes print a final-pass dist sink; the driver asserts cross-arm
 *   sink equality per block and verify-sink == block-sink.
 *
 * Protocol: taskpolicy -c utility (driver); CPU time primary
 * (CLOCK_PROCESS_CPUTIME_ID); self-warm (X-ORDER Amendment-1); inner repeats
 * R (driver table, preregistered) keep small-b passes far above clock noise;
 * the reported per-pass cost is total/R.
 *
 * usage: e_s1 --arm A|B|C --batch B --rep R --session S --blockpos P
 *             [--mode time|verify] [--epochs N] [--reps R]
 * CSV:   e_s1,session,mode,arm,batch,rep,blockpos,reps,cpu_ns,wall_ns,sink,
 *        reached,epochs,load1
 */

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
#define EPOCHS 20
#endif
#define SRC 0
#define FQCAP NV                 /* FIFO ring: membership unique per stamp */

static int *orow, *ocol;         /* out-CSR; out-slot of edge e == e */
static int *irow, *icol;         /* in-CSR */
static int *ieid;                /* in-slot -> edge id (== out-slot) */
static int *esrc, *eisl;         /* edge id -> src vertex, original in-slot */
static int *enext, *ehead;       /* overflow in-adjacency for dst-changed edges */
static unsigned char *echg;      /* edge id -> dst changed since build */
static unsigned char *oalive, *ialive, *ealive;
static int *dist, *par, *psl;    /* maintained map (canonical: -1 unreached) */
static int *dist2;               /* oracle map (verify mode) */
static int *q1, *q2;             /* BFS level queues / oracle frontiers */
static int *fq;                  /* repair FIFO ring */
static int *fq_stamp; static int fq_sq = 0;
static int fq_head, fq_tail, fq_cnt;
static int *pool; static int pool_n; static int pool_cap;
static int maxlev = 1;           /* max BFS level of the initial state */
static int *bk_next;             /* ES bucket linked lists (NV scratch) */
static int *bk_head, *bk_tail;   /* bucket head/tail per level (growable) */
static int bk_cap = 0;
/* snapshots of the initial state for warm/restore */
static unsigned char *oalive0, *ialive0, *ealive0;
static int *dist0, *par0, *ps0, *pool0, *ocol0, *icol0, *ehead0;
static unsigned char *echg0;
static int *enext0;
static unsigned long long sink;
static int g_ep = 0;
static int *chk_stamp;           /* overflow-list integrity check scratch */
static long long chk_walkid = 0;

/* debug integrity check: (1) BFS tree invariants for every reached vertex;
 * (2) overflow lists: each alive echg edge listed exactly once at ocol[e],
 *     no duplicates, no stale entries; (3) every listed edge alive. */
static void check_integrity(const char *where) {
    for (int v = 0; v < NV; v++) {
        if (dist[v] > 0) {
            const int e = psl[v];
            if (e < 0 || e >= NE) { fprintf(stderr, "CHK ep=%d %s:  v=%d psl out of range %d\n", g_ep, where, v, e); exit(3); }
            if (!oalive[e]) { fprintf(stderr, "CHK ep=%d %s:  v=%d parent edge %d DEAD (par=%d dist=%d)\n", g_ep, where, v, e, par[v], dist[v]); exit(3); }
            if (ocol[e] != v) { fprintf(stderr, "CHK ep=%d %s:  v=%d parent edge %d dst=%d\n", g_ep, where, v, e, ocol[e]); exit(3); }
            if (esrc[e] != par[v]) { fprintf(stderr, "CHK ep=%d %s:  v=%d par=%d but edge src=%d\n", g_ep, where, v, par[v], esrc[e]); exit(3); }
            if (dist[par[v]] != dist[v] - 1) { fprintf(stderr, "CHK ep=%d %s:  v=%d dist=%d par=%d dist=%d\n", g_ep, where, v, dist[v], par[v], dist[par[v]]); exit(3); }
        }
    }
    const long long w1 = ++chk_walkid;
    for (int v = 0; v < NV; v++) {
        for (int e2 = ehead[v]; e2 >= 0; e2 = enext[e2]) {
            if (chk_stamp[e2] == w1) { fprintf(stderr, "CHK ep=%d %s:  edge %d DUPLICATED in overflow list of v=%d\n", g_ep, where, e2, v); exit(3); }
            chk_stamp[e2] = w1;
            if (ocol[e2] != v) { fprintf(stderr, "CHK ep=%d %s:  edge %d listed at v=%d but ocol=%d\n", g_ep, where, e2, v, ocol[e2]); exit(3); }
            if (!ealive[e2]) { fprintf(stderr, "CHK ep=%d %s:  DEAD edge %d still listed at v=%d\n", g_ep, where, e2, v); exit(3); }
        }
    }
    for (int e2 = 0; e2 < NE; e2++) {
        if (ealive[e2] && echg[e2] && chk_stamp[e2] != w1) {
            fprintf(stderr, "CHK ep=%d %s:  alive echg edge %d (dst=%d) MISSING from its dst overflow list\n", g_ep, where, e2, ocol[e2]);
            exit(3);
        }
    }
}
static long long reached_final;
static int g_breach = 0;
static int chk_on = 0;         /* arm C: repair-work cap breached this epoch */
static long long g_es_work = 0;
static long long g_es_calls = 0, g_es_work_total = 0, g_es_maxwork = 0, g_es_breaches = 0;
#define CAP_C ((long long)NE / 10)   /* SI/SES-style per-repair work cap (Amendment 0) */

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

static int g_wedge = -1, g_wvert = -1;   /* trace watches (env) */
static void edge_ev(const char *kind, int e, int u, int v) {
    if (e == g_wedge)
        fprintf(stderr, "EV %s ep=%d e=%d u=%d v=%d dist_u=%d dist_v=%d par_v=%d psl_v=%d\n",
                kind, g_ep, e, u, v, dist[u], dist[v], par[v], psl[v]);
}
static void vert_ev(const char *kind, int x, int a, int b) {
    if (x == g_wvert)
        fprintf(stderr, "VX %s ep=%d x=%d dist=%d par=%d psl=%d (new %d,%d)\n", kind, g_ep, x, dist[x], par[x], psl[x], a, b);
}

/* ---------------- build + initial state (S2-identical) ---------------- */

static void build_graph(unsigned long long seed) {
    int *cnt = malloc((size_t)(NV + 1) * sizeof *cnt);
    int *cur = malloc((size_t)(NV + 1) * sizeof *cur);
    xmalloc_check(cnt, "cnt"); xmalloc_check(cur, "cur");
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
    for (int v = 0; v < NV; v++) if (d[v] > maxlev) maxlev = d[v];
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

/* ---------------- arm B: change propagation (S2 machinery) ---------------- */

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
                vert_ev("unset", x, -1, -1);
                dist[x] = -1; par[x] = -1; psl[x] = -1;
                for (int j = orow[x]; j < orow[x + 1]; j++) {
                    if (oalive[j] && par[ocol[j]] == x) fq_push(ocol[j]);
                }
            }
        } else if (best > dist[x]) {
            vert_ev("inc", x, bw, bsl);
            dist[x] = best; par[x] = bw; psl[x] = bsl;
            for (int j = orow[x]; j < orow[x + 1]; j++) {
                if (oalive[j] && par[ocol[j]] == x) fq_push(ocol[j]);
            }
        } else if (bw != par[x] || bsl != psl[x]) {
            /* same-level reattachment: must also fire when the VERTEX matches but
             * the SLOT differs — else psl[x] can keep pointing at the edge that
             * was just deleted (parallel-edge case: found bug via CHK gate). */
            vert_ev("swap", x, bw, bsl);
            par[x] = bw; psl[x] = bsl;
        }
    }
}

/* insertion of edge (u -> v), out-slot osl (flags already set, cols written)
 * shared by arms B and C (ES incremental = decrease relaxation at unit weights) */
static void ins_cascade(int u, int osl, int v) {
    if (dist[u] < 0) return;
    const int nd = dist[u] + 1;
    if (dist[v] >= 0 && nd >= dist[v]) return;
    vert_ev("dec", v, u, osl);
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

/* ---------------- arm C: Even-Shiloach level-decay wavefront ---------------- */

static inline void bk_push(int v, int L) {
    if (L >= bk_cap) {                       /* distances can grow past build max */
        int nc = bk_cap ? bk_cap * 2 : 64;
        while (nc <= L) nc *= 2;
        bk_head = realloc(bk_head, (size_t)nc * sizeof *bk_head);
        bk_tail = realloc(bk_tail, (size_t)nc * sizeof *bk_tail);
        if (!bk_head || !bk_tail) die("bk realloc");
        for (int i = bk_cap; i < nc; i++) { bk_head[i] = -1; bk_tail[i] = -1; }
        bk_cap = nc;
    }
    if (L >= NV) die("ES level overflow");   /* fail closed */
    bk_next[v] = -1;
    if (bk_head[L] < 0) bk_head[L] = v;
    else bk_next[bk_tail[L]] = v;
    bk_tail[L] = v;
}
static inline int bk_pop(int L) {
    const int v = bk_head[L];
    bk_head[L] = bk_next[v];
    return v;
}

/* deletion of edge (u -> v), out-slot osl (flags already cleared).
 * Classic decremental Even-Shiloach: break the tree edge; the child enters a
 * per-level bucket at its OLD level (tentatively invalidated, dist=-1);
 * buckets are processed in increasing level order; a dequeued vertex x
 * (candidate level L) reattaches if some alive in-neighbor sits at L-1, else
 * its candidate rises by one (re-enqueued at L+1) AND its tree-children are
 * invalidated and pushed at L+1 (they re-examine at their old level). A vertex
 * whose ancestor reconnects at a higher level is therefore re-enqueued there —
 * the ES once-per-level-increase work shape; termination is bounded by one
 * dequeue per (vertex, candidate level). */
static void es_del(int u, int osl) {
    const int v = ocol[osl];
    if (!(par[v] == u && psl[v] == osl)) return;  /* not a tree edge: dist unchanged */
    const int L0 = dist[v];
    if (L0 < 0) return;
    dist[v] = -1; par[v] = -1; psl[v] = -1;
    const int trace = getenv("E_S1_ES") ? atoi(getenv("E_S1_ES")) : 0;
    g_es_calls++; g_es_work = 0;
    bk_push(v, L0);
    int hi = L0;
    for (int L = L0; L <= hi; L++) {
        while (bk_head[L] >= 0) {
            const int x = bk_pop(L);
            if (++g_es_work > CAP_C) { g_breach = 1; goto aborted; }  /* Amendment 0 cap */
            int done = 0;
            if (L >= 1) {
                for (int i = irow[x]; i < irow[x + 1] && !done; i++) {
                    if (!ialive[i]) continue;
                    if (++g_es_work > CAP_C) { g_breach = 1; goto aborted; }
                    const int w = icol[i];
                    if (dist[w] == L - 1) {
                        vert_ev("esreattach", x, w, ieid[i]);
                        dist[x] = L; par[x] = w; psl[x] = ieid[i]; done = 1;
                    }
                }
                for (int e2 = ehead[x]; e2 >= 0 && !done; e2 = enext[e2]) {
                    if (++g_es_work > CAP_C) { g_breach = 1; goto aborted; }
                    const int w = esrc[e2];
                    if (dist[w] == L - 1) {
                        vert_ev("esreattach", x, w, e2);
                        dist[x] = L; par[x] = w; psl[x] = e2; done = 1;
                    }
                }
            }
            if (trace && L > maxlev + 1) fprintf(stderr, "ES tr ep=%d x=%d L=%d done=%d maxlev=%d hi=%d\n", g_ep, x, L, done, maxlev, hi);
            if (done) continue;
            if (L + 1 >= NV) die("ES level overflow");   /* fail closed */
            bk_push(x, L + 1);
            if (L + 1 > hi) hi = L + 1;
            for (int j = orow[x]; j < orow[x + 1]; j++) {
                if (!oalive[j]) continue;
                const int y = ocol[j];
                if (par[y] == x) {
                    vert_ev("esunset", y, -1, -1);
                    dist[y] = -1; par[y] = -1; psl[y] = -1;
                    bk_push(y, L + 1);
                    if (L + 1 > hi) hi = L + 1;
                }
            }
        }
    }
    g_es_work_total += g_es_work; if (g_es_work > g_es_maxwork) g_es_maxwork = g_es_work;
    return;
aborted:
    g_es_work_total += g_es_work; if (g_es_work > g_es_maxwork) g_es_maxwork = g_es_work;
    /* leave invalidated region as-is; caller rebuilds at epoch end (Amendment 0) */
    for (int i = 0; i < bk_cap; i++) bk_head[i] = -1;
    g_es_breaches++;
    if (trace) fprintf(stderr, "ES breach ep=%d work=%lld\n", g_ep, g_es_work);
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

/* ---------------- shared edit stream (S2-identical) ---------------- */

static void apply_edits(int arm, int edits) {
    for (int k = 0; k < edits; k++) {
        if (pool_n >= pool_cap) die("pool overflow");
        if (pool_n > 0 && (rng() & 1)) {            /* insertion (50/50 mixed) */
            const int idx = (int)(rng() % (unsigned)pool_n);
            const int e = pool[idx];
            pool[idx] = pool[--pool_n];
            const int u = esrc[e];
            const int v = (int)(rng() % NV);
            if (!echg[e]) echg[e] = 1;             /* retire original in-slot */
            ocol[e] = v;                           /* new dst; in-adj via overflow */
            ov_link(e, v);
            oalive[e] = 1; ealive[e] = 1;          /* ialive[eisl[e]] stays 0 */
            edge_ev("ins", e, u, v);
            if (!g_breach && (arm == 'B' || arm == 'C')) ins_cascade(u, e, v);
        } else {                                    /* deletion */
            int e;
            do { e = (int)(rng() % NE); } while (!ealive[e]);
            ealive[e] = 0; oalive[e] = 0;
            if (echg[e]) ov_unlink(e, ocol[e]); else ialive[eisl[e]] = 0;
            pool[pool_n++] = e;
            edge_ev("del", e, esrc[e], ocol[e]);
            if (!g_breach && arm == 'B') del_repair(esrc[e], e);
            else if (!g_breach && arm == 'C') es_del(esrc[e], e);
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
}

/* arm A's per-epoch full rebuild (campaign BFS shape, dist only) */
static void bfs_epoch(void) {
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

/* one pass = EPOCHS epochs of the same seeded stream for every arm */
static void run_pass(int arm, int edits, int epochs) {
    sink = 0; g_ep = 0;
    for (int ep = 0; ep < epochs; ep++) {
        g_breach = 0;
        apply_edits(arm, edits);
        if (arm == 'A') bfs_epoch();
        else if (g_breach) bfs_full_par(dist, par, psl, q1, q2);   /* breach -> parent-restoring rebuild (Amendment 0) */
        if (chk_on) check_integrity("run");
        sink_fold(dist); g_ep++;
    }
}

static void verify_pass(int arm, int edits, int epochs, int rep, int batch) {
    /* gate the initial state too */
    bfs_oracle(dist2, q1, q2);
    if (memcmp(dist, dist2, (size_t)NV * sizeof *dist) != 0) {
        for (int i = 0, n = 0; i < NV && n < 8; i++)
            if (dist[i] != dist2[i]) { fprintf(stderr, "MISMATCH init v=%d got=%d want=%d\n", i, dist[i], dist2[i]); n++; }
        fprintf(stderr, "FAIL: initial state oracle mismatch arm=%c batch=%d rep=%d\n", arm, batch, rep);
        exit(1);
    }
    fprintf(stderr, "verify ok ep=-1 arm=%c batch=%d rep=%d\n", arm, batch, rep);
    sink = 0; g_ep = 0;
    for (int ep = 0; ep < epochs; ep++) {
        g_breach = 0;
        apply_edits(arm, edits);
        if (arm == 'A') bfs_epoch();
        else if (g_breach) bfs_full_par(dist, par, psl, q1, q2);
        bfs_oracle(dist2, q1, q2);
        if (memcmp(dist, dist2, (size_t)NV * sizeof *dist) != 0) {
            int n = 0;
            for (int i = 0; i < NV && n < 8; i++)
                if (dist[i] != dist2[i]) { fprintf(stderr, "MISMATCH ep=%d v=%d got=%d want=%d\n", ep, i, dist[i], dist2[i]); n++; }
            fprintf(stderr, "FAIL: epoch %d oracle mismatch arm=%c batch=%d rep=%d\n", ep, arm, batch, rep);
            exit(1);
        }
        sink_fold(dist); g_ep++;
        fprintf(stderr, "verify ok ep=%d arm=%c batch=%d rep=%d\n", ep, arm, batch, rep);
    }
}

/* ---------------- main ---------------- */

int main(int argc, char **argv) {
    chk_on = getenv("E_S1_CHK") ? 1 : 0;
    if (getenv("E_S1_EDGE")) g_wedge = atoi(getenv("E_S1_EDGE"));
    if (getenv("E_S1_VERT")) g_wvert = atoi(getenv("E_S1_VERT"));
    int arm = 'A', batch = 1000, rep = 0, session = 0, blockpos = 0, epochs = EPOCHS, warm = 1, innreps = 1;
    const char *mode = "time";
    unsigned long long seedbase = 0x525031D5E10C0FFULL;   /* S1 stream base */
    for (int i = 1; i < argc; i++) {
        if (!strcmp(argv[i], "--arm")) arm = argv[++i][0];
        else if (!strcmp(argv[i], "--batch")) batch = atoi(argv[++i]);
        else if (!strcmp(argv[i], "--rep")) rep = atoi(argv[++i]);
        else if (!strcmp(argv[i], "--session")) session = atoi(argv[++i]);
        else if (!strcmp(argv[i], "--blockpos")) blockpos = atoi(argv[++i]);
        else if (!strcmp(argv[i], "--mode")) mode = argv[++i];
        else if (!strcmp(argv[i], "--epochs")) epochs = atoi(argv[++i]);
        else if (!strcmp(argv[i], "--reps")) innreps = atoi(argv[++i]);
        else if (!strcmp(argv[i], "--warm")) warm = atoi(argv[++i]);
        else { fprintf(stderr, "bad arg %s\n", argv[i]); return 2; }
    }
    if (arm != 'A' && arm != 'B' && arm != 'C') die("arm A|B|C");
    if (batch < 1 || batch > 2000000) die("batch 1..2000000");
    if (innreps < 1) innreps = 1;
    const int edits = batch;
    const unsigned long long seed = seedbase
        ^ (0x9E3779B97F4A7C15ULL * (unsigned long long)(rep + 1))
        ^ (0xBF58476D1CE4E5B9ULL * (unsigned long long)(batch * 2654435761u));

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
    bk_next = malloc((size_t)NV * sizeof *bk_next);
    chk_stamp = calloc(NE, sizeof *chk_stamp);
    pool_cap = POOL0 + (long long)edits * epochs + 64;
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
        !fq || !fq_stamp || !bk_next || !chk_stamp || !pool || !oalive0 || !ialive0 || !ealive0 ||
        !dist0 || !par0 || !ps0 || !pool0 || !ocol0 || !icol0) die("alloc");

    build_graph(seed);
    predelete_pool();
    bfs_full_par(dist, par, psl, q1, q2);      /* initial maintained state */
    bk_head = malloc(((size_t)maxlev + 3) * sizeof *bk_head);
    bk_tail = malloc(((size_t)maxlev + 3) * sizeof *bk_tail);
    if (!bk_head || !bk_tail) die("alloc buckets");
    bk_cap = maxlev + 3;
    for (int i = 0; i < bk_cap; i++) { bk_head[i] = -1; bk_tail[i] = -1; }
    snapshot_save();

    if (!strcmp(mode, "verify")) {
        rs = seed ^ 0xA5A5A5A5A5A5A5A5ULL;   /* identical stream to timed pass */
        verify_pass(arm, edits, epochs, rep, batch);
        printf("e_s1,%d,verify,%c,%d,%d,%d,%d,0,0,%llu,%lld,%d,%s\n",
               session, arm, batch, rep, blockpos, innreps,
               (unsigned long long)sink, reached_final, epochs, getenv("P7_LOAD1") ? getenv("P7_LOAD1") : "NA");
        return 0;
    }

    /* self-warm: one full untimed pass immediately before the timed passes */
    if (warm) {
        rs = seed ^ 0xA5A5A5A5A5A5A5A5ULL;
        run_pass(arm, edits, epochs);
        snapshot_restore();
    }

    rs = seed ^ 0xA5A5A5A5A5A5A5A5ULL;   /* identical stream as warm, each repeat */
    const double w0 = now_ns(0);
    const double t0 = now_ns(1);
    {   /* window rule (prereg Amendment 2): whole passes only, real timed work;
           repeat until >= 300 ms CPU (min 1 pass); per-pass cost = total/passes.
           rs is re-seeded at the top of EVERY pass so all passes (and the verify
           pass) replay the identical stream — this also fixes the per-pass sink
           equality gate (passes are no longer stream-continuations). */
        const double target_ns = getenv("P7_S1_TARGET_NS") ? atof(getenv("P7_S1_TARGET_NS")) : 3.0e8;
        double el = 0;
        int passes = 0;
        do {
            rs = seed ^ 0xA5A5A5A5A5A5A5A5ULL;
            run_pass(arm, edits, epochs);
            passes++;
            el = now_ns(1) - t0;
            if (el < target_ns) snapshot_restore();
        } while (el < target_ns && passes < 1000000);
        innreps = passes;
    }
    const double t1 = now_ns(1);
    const double w1 = now_ns(0);
    const unsigned long long cpu_ns = (unsigned long long)(t1 - t0);
    const unsigned long long wall_ns = (unsigned long long)(w1 - w0);
    volatile unsigned long long keep = sink; (void)keep;
    if (getenv("E_S1_STATS")) fprintf(stderr, "STATS arm=%c es_calls=%lld work_total=%lld maxwork=%lld breaches=%lld\n", arm, g_es_calls, g_es_work_total, g_es_maxwork, g_es_breaches);
    printf("e_s1,%d,time,%c,%d,%d,%d,%d,%llu,%llu,%llu,%lld,%d,%s\n",
           session, arm, batch, rep, blockpos, innreps,
           cpu_ns, wall_ns, (unsigned long long)sink, reached_final, epochs,
           getenv("P7_LOAD1") ? getenv("P7_LOAD1") : "NA");
    fprintf(stderr, "arm=%c batch=%d rep=%d cpu_ms=%.2f reps=%d\n",
            arm, batch, rep, (double)cpu_ns / 1e6, innreps);
    return 0;
}
