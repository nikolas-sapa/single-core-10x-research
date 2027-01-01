// F3: GraphBLAS C-API BFS vs hand-tuned CSR BFS — same graph, single thread.
// GraphBLAS 10.5.3 (via the python wheel's dylib + v10.5.3 header).
// Build: cc -O2 f3_c_graphblas.c -I/tmp -o f3_c_graphblas \
//   /Users/nikolassapalidis/Library/Python/3.15/lib/python/site-packages/suitesparse_graphblas/.dylibs/libgraphblas.10.5.3.dylib
// Thread clamp: GB_NTHREADS=1 env (SuiteSparse) + GrB_set if available.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <GraphBLAS.h>

#define NV (1 << 17)
#define DEG 8
#define SEED 12345

static unsigned long long rs = 88172645463325252ULL;
static unsigned long long xs(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }
static double now(void) { struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts); return ts.tv_sec*1e9+ts.tv_nsec; }

// ---- graph (same construction as f3_graphblas_vs_csr.py: numpy rng differs;
// we use our own xorshift — both sides of THIS comparison use the same graph) ----
static unsigned *E_src, *E_dst;
static unsigned nE;
static void build_graph(void) {
    nE = (unsigned)NV * DEG;
    E_src = malloc(nE * sizeof *E_src);
    E_dst = malloc(nE * sizeof *E_dst);
    for (unsigned i = 0; i < NV; i++)
        for (int d = 0; d < DEG; d++) {
            unsigned e = i * DEG + d;
            E_src[e] = i; E_dst[e] = (unsigned)(xs() & (NV - 1));
        }
}

// ---- hand-tuned CSR BFS (x2 kernel, sized up) ----
static unsigned row[NV + 1], col[NV * DEG];
static void build_csr(void) {
    unsigned *cnt = calloc(NV + 1, sizeof *cnt);
    for (unsigned e = 0; e < nE; e++) cnt[E_src[e] + 1]++;
    for (unsigned i = 0; i < NV; i++) row[i + 1] = row[i] + cnt[i + 1];  // FIX: prefix-sum off-by-one (audit)
    unsigned *cur = malloc(NV * sizeof *cur);
    memcpy(cur, row, NV * sizeof *cur);
    for (unsigned e = 0; e < nE; e++) col[cur[E_src[e]]++] = E_dst[e];
    free(cnt); free(cur);
}
static double bfs_csr(void) {
    unsigned *dist = malloc(NV * sizeof *dist);
    unsigned *qa = malloc(NV * sizeof *qa), *qb = malloc(NV * sizeof *qb);
    for (int i = 0; i < NV; i++) dist[i] = 0xffffffffu;
    unsigned cn = 1; qa[0] = 0; dist[0] = 0;
    double t0 = now();
    unsigned levels = 0;
    while (cn) {
        unsigned nn = 0; levels++;
        for (unsigned i = 0; i < cn; i++) {
            unsigned v = qa[i];
            for (unsigned j = row[v]; j < row[v + 1]; j++) {
                unsigned u = col[j];
                if (dist[u] == 0xffffffffu) { dist[u] = levels; qb[nn++] = u; }
            }
        }
        unsigned *t = qa; qa = qb; qb = t; cn = nn;
    }
    double t1 = now();
    free(dist); free(qa); free(qb);
    fprintf(stderr, "csr levels=%u\n", levels);
    return t1 - t0;
}

// ---- GraphBLAS BFS (level wavefront) ----
static double bfs_gb(void) {
    GrB_Matrix A;
    GrB_Matrix_new(&A, GrB_BOOL, NV, NV);
    // build from edges; duplicates -> use dup with logical or via build's dup op
    static unsigned long long *I64, *J64;
    I64 = malloc(nE * sizeof *I64); J64 = malloc(nE * sizeof *J64);
    for (unsigned e = 0; e < nE; e++) { I64[e] = E_src[e]; J64[e] = E_dst[e]; }
    GrB_Matrix_build_BOOL(A, I64, J64, I64 /*dummy nonzero vals*/, nE, GrB_LOR);
    GrB_Matrix ansT;
    GrB_Matrix_new(&ansT, GrB_BOOL, NV, NV);
    GrB_transpose(ansT, NULL, NULL, A, NULL);   // A^T for pull on column? use vxm with A^T
    GrB_Matrix_free(&A);
    A = ansT;

    GrB_Vector wave, visited;
    GrB_Vector_new(&wave, GrB_BOOL, NV);
    GrB_Vector_new(&visited, GrB_BOOL, NV);
    bool t = true;
    GrB_Vector_setElement_BOOL(wave, t, 0);
    GrB_Vector_setElement_BOOL(visited, t, 0);
    GrB_Semiring lor_land;
    GrB_Semiring_new(&lor_land, GrB_LOR_MONOID_BOOL, GrB_LAND);

    double t0 = now();
    unsigned levels = 0, n = 1;
    while (n) {
        levels++;
        // unmasked expand, then filter visited in C via extractTuples
        // (correct and simple; per-level O(frontier) work, fine for F3)
        GrB_vxm(wave, NULL, NULL, lor_land, wave, A, GrB_NULL);
        GrB_Vector_nvals(&n, wave);
        if (!n) break;
        GrB_Index *idx = malloc(n * sizeof *idx);
        bool *vals = malloc(n);
        GrB_Vector_extractTuples_BOOL(idx, vals, &n, wave);
        unsigned keep = 0;
        for (unsigned i = 0; i < n; i++) {
            bool v;
            unsigned vi = (unsigned)idx[i];
            GrB_Info info = GrB_Vector_extractElement_BOOL(&v, visited, vi);
            bool visited_now = (info == GrB_SUCCESS) && v;
            if (!visited_now) {
                vals[keep] = true;
                idx[keep] = idx[i];
                keep++;
            }
        }
        GrB_Vector_clear(wave);
        if (keep) {
            GrB_Vector_build_BOOL(wave, idx, vals, keep, GrB_LOR);
            // visited |= wave
            GrB_Vector_assign_BOOL(visited, wave, NULL, &t, GrB_ALL, 0, GrB_NULL);
        }
        n = keep;
        free(idx); free(vals);
    }
    double t1 = now();
    GrB_Vector_free(&wave); GrB_Vector_free(&visited);
    GrB_Matrix_free(&A); GrB_Semiring_free(&lor_land);
    fprintf(stderr, "gb levels=%u\n", levels);
    return t1 - t0;
}

int main(int argc, char **argv) {
    GrB_init(GrB_NONBLOCKING);
    unsigned nth = 1;
    GrB_Global_set_INT32(GrB_GLOBAL, (int)nth, GxB_NTHREADS);  // single-thread clamp
    build_graph();
    build_csr();

    double tc = 0, tg = 0;
    for (int r = 0; r < 5; r++) tc += bfs_csr() / 5.0;
    int run_gb = (argc > 1 && argv[1][0] == 'g');
    if (run_gb) for (int r = 0; r < 5; r++) tg += bfs_gb() / 5.0;
    printf("csr_bfs,%.2f ms\n", tc / 1e6);
    if (run_gb) printf("graphblas_bfs,%.2f ms\nratio_gb_slower,%.2f\n", tg / 1e6, tg / tc);
    GrB_finalize();
    return 0;
}
