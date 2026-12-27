// X2: representation switch on BFS — edge-list adjacency (bad layout:
// per-vertex neighbor scan over the whole edge array) vs CSR (contiguous).
// Same graph, same traversal, sink-verified. Tests whether the Phase 3/4
// layout law transfers beyond hash joins.
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

#define NV (1 << 16)
#define DEG 4
#define NE (NV * DEG)

static unsigned long long rs = 88172645463325252ULL;
static unsigned long long xs(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }
static double now(void) { struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts); return ts.tv_sec*1e9+ts.tv_nsec; }

static int src[NE], dst[NE];      // edge list (unsorted, "bad representation")
static int row[NV+1], col[NE];    // CSR ("good representation")
static unsigned keyv[NE];         // edge keys (deterministic relation to graph)

static int ecnt = 0;
static void add_edge(int a, int b) {
    src[ecnt] = a; dst[ecnt] = b;
    keyv[ecnt] = (unsigned)a * 31u + (unsigned)b;
    ecnt++;
}

static long long bfs_edgelist(int s, int *dist) {
    long long acc = 0;
    for (int i = 0; i < NV; i++) dist[i] = -1;
    int *cur = malloc(NV*sizeof *cur), *nxtq = malloc(NV*sizeof *nxtq);
    int cn = 0, nn = 0, level = 0;
    cur[cn++] = s; dist[s] = 0;
    while (cn) {
        nn = 0; level++;
        for (int i = 0; i < cn; i++) {
            int v = cur[i];
            for (int e = 0; e < ecnt; e++)       // scan ALL edges per vertex
                if (src[e] == v) {
                    int u = dst[e];
                    if (dist[u] == -1) { dist[u] = level; nxtq[nn++] = u; acc += u; }
                }
        }
        int *t = cur; cur = nxtq; nxtq = t; cn = nn;
    }
    free(cur); free(nxtq);
    return acc;
}

static long long bfs_csr(int s, int *dist) {
    long long acc = 0;
    for (int i = 0; i < NV; i++) dist[i] = -1;
    int *cur = malloc(NV*sizeof *cur), *nxtq = malloc(NV*sizeof *nxtq);
    int cn = 0, nn = 0, level = 0;
    cur[cn++] = s; dist[s] = 0;
    while (cn) {
        nn = 0; level++;
        for (int i = 0; i < cn; i++) {
            int v = cur[i];
            for (int j = row[v]; j < row[v+1]; j++) {
                int u = col[j];
                if (dist[u] == -1) { dist[u] = level; nxtq[nn++] = u; acc += u; }
            }
        }
        int *t = cur; cur = nxtq; nxtq = t; cn = nn;
    }
    free(cur); free(nxtq);
    return acc;
}

int main(void) {
    for (int i = 0; i < NV; i++)
        for (int d = 0; d < DEG; d++)
            add_edge(i, (int)(xs() & (NV-1)));
    for (int i = 0; i <= NV; i++) row[i] = 0;
    for (int e = 0; e < ecnt; e++) row[src[e]+1]++;
    for (int i = 0; i < NV; i++) row[i+1] += row[i];
    int *cur2 = malloc(NV * sizeof *cur2);
    for (int i = 0; i < NV; i++) cur2[i] = row[i];
    for (int e = 0; e < ecnt; e++) col[cur2[src[e]]++] = dst[e];

    int *dist = malloc(NV * sizeof *dist);
    volatile long long sink = 0;
    double t0, t1;
    printf("repr,ms\n");
    for (int r = 0; r < 3; r++) {
        t0 = now(); sink += bfs_edgelist(0, dist); t1 = now();
        printf("edgelist,%.1f\n", (t1-t0)/1e6);
        t0 = now(); sink += bfs_csr(0, dist); t1 = now();
        printf("csr,%.1f\n", (t1-t0)/1e6);
    }
    fprintf(stderr, "sink %lld\n", sink);
    return 0;
}
