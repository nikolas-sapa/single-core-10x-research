// E2d: prefetch + batch hybrids, BFS/frontier, working-set residency.
// Single thread, Apple M3. Three sub-experiments:
//
// S1. Working-set sweep on the dependent chase: table of 1MB/4MB/16MB
//     (L2-resident / L3-ish / DRAM-resident on M3) x naive vs batch-16.
// S2. Hash join, prefetch-assisted: naive vs batch16 vs batch16+prefetch
//     (prefetch the bucket-head cache line while staging K keys).
// S3. Level-synchronous BFS on a random CSR graph: naive frontier expansion
//     vs prefetch-assisted (neighbor addresses are known from row_ptr WITHOUT
//     a dependent dereference - the classic prefetchable case).
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

static unsigned long long rs = 88172645463325252ULL;
static unsigned long long xs(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }
static double now(void) { struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts); return ts.tv_sec*1e9 + ts.tv_nsec; }

static int *perm;

static long long chase_dep(int start, int hops) {
    long long acc = 0; int p = start;
    for (int i = 0; i < hops; i++) { p = perm[p]; acc += p; }
    return acc;
}
static long long chase_batch16(const int *starts, int hops) {
    long long acc = 0; int cur[16], nxt[16];
    for (int i = 0; i < 16; i++) cur[i] = starts[i];
    int outer = hops / 16;
    for (int i = 0; i < outer; i++) {
        for (int j = 0; j < 16; j++) nxt[j] = perm[cur[j]];
        for (int j = 0; j < 16; j++) { cur[j] = nxt[j]; acc += cur[j]; }
    }
    return acc;
}

// ---------------- hash join (from E2c) ----------------
#define NBUCK (1 << 18)
#define POOL  (1 << 21)
#define NPROBES (1 << 20)
static int head[NBUCK], nxt[POOL], used = 0;
static unsigned key[POOL], val[POOL];
static void ins(unsigned k, unsigned v) {
    unsigned b = (k*2654435761u) & (NBUCK-1);
    key[used]=k; val[used]=v; nxt[used]=head[b]; head[b]=used; used++;
}
static unsigned probe_naive(unsigned k) {
    unsigned s = 0;
    for (int e = head[(k*2654435761u)&(NBUCK-1)]; e != -1; e = nxt[e])
        if (key[e]==k) s += val[e];
    return s;
}
static unsigned long long hj_batch(const unsigned *probes, int prefetch, int K) {
    unsigned long long acc = 0;
    int b = NPROBES / K;
    for (int i = 0; i < b; i++) {
        int ents[32]; unsigned sums[32];
        for (int j = 0; j < K; j++) {
            unsigned k = probes[i*K+j];
            if (prefetch) __builtin_prefetch(&head[(k*2654435761u)&(NBUCK-1)]);
            ents[j] = -1; sums[j] = 0;
        }
        for (int j = 0; j < K; j++)
            ents[j] = head[(probes[i*K+j]*2654435761u)&(NBUCK-1)];
        int live = K;
        while (live) {
            live = 0;
            for (int j = 0; j < K; j++) {
                int e = ents[j];
                if (e != -1) {
                    if (key[e]==probes[i*K+j]) sums[j] += val[e];
                    ents[j] = nxt[e];
                    if (ents[j] != -1) live++;
                }
            }
        }
        for (int j = 0; j < K; j++) acc += sums[j];
    }
    return acc;
}

// ---------------- BFS on random CSR ----------------
#define NV (1 << 18)   // 256K vertices
#define DEG 4          // avg degree -> ~1M edges
static int row[NV+1], col[NV*DEG];
static void build_graph(void) {
    for (int i = 0; i < NV; i++)
        for (int d = 0; d < DEG; d++)
            col[i*DEG+d] = (int)(xs() & (NV-1));
    for (int i = 0; i <= NV; i++) row[i] = i*DEG;
}
static long long bfs_naive(int src, int *dist) {
    long long acc = 0;
    for (int i = 0; i < NV; i++) dist[i] = -1;
    int *cur = malloc(NV*sizeof *cur), *nxtq = malloc(NV*sizeof *nxtq);
    int cn = 0, nn = 0, level = 0;
    cur[cn++] = src; dist[src] = 0;
    while (cn) {
        nn = 0; level++;
        for (int i = 0; i < cn; i++) {
            int v = cur[i];
            int s = row[v], e = row[v+1];
            for (int j = s; j < e; j++) {
                int u = col[j];
                if (dist[u] == -1) { dist[u] = level; nxtq[nn++] = u; acc += u; }
            }
        }
        int *t = cur; cur = nxtq; nxtq = t; cn = nn;
    }
    free(cur); free(nxtq);
    return acc;
}
static long long bfs_prefetch(int src, int *dist) {
    long long acc = 0;
    for (int i = 0; i < NV; i++) dist[i] = -1;
    int *cur = malloc(NV*sizeof *cur), *nxtq = malloc(NV*sizeof *nxtq);
    int cn = 0, nn = 0, level = 0;
    cur[cn++] = src; dist[src] = 0;
    while (cn) {
        nn = 0; level++;
        // prefetch neighbor lines one frontier-slot ahead
        for (int i = 0; i < cn; i++) {
            int s = row[cur[i]];
            if (i + 4 < cn) __builtin_prefetch(&col[row[cur[i+4]]]);
            for (int j = s; j < row[cur[i]+1]; j++) {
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
    int *starts = malloc(64 * sizeof *starts);
    volatile long long sink = 0;
    double t0, t1;

    // S1: working-set sweep. table sizes: 256K/1M/4M entries (1/4/16 MB)
    int sizes[3] = {1 << 18, 1 << 20, 1 << 22};
    printf("S1 variant,table_mb,ms_per_2^20hops\n");
    for (int s = 0; s < 3; s++) {
        int n = sizes[s];
        perm = malloc(n * sizeof *perm);
        for (int i = 0; i < n; i++) perm[i] = i;
        for (int i = n-1; i > 0; i--) { int j = (int)(xs() % (unsigned)(i+1)); int t = perm[i]; perm[i]=perm[j]; perm[j]=t; }
        for (int i = 0; i < 64; i++) starts[i] = (int)(xs() & (n-1));
        int hops = 1 << 20;
        t0 = now(); sink += chase_dep(starts[0], hops); t1 = now();
        printf("dep,%d,%.2f\n", (n*4)>>20, (t1-t0)/1e6);
        t0 = now(); sink += chase_batch16(starts, hops); t1 = now();
        printf("batch16,%d,%.2f\n", (n*4)>>20, (t1-t0)/1e6);
        free(perm);
    }

    // S2: hash join
    for (int i = 0; i < NBUCK; i++) head[i] = -1;
    for (int i = 0; i < POOL; i++) ins((unsigned)xs(), 1);
    unsigned *probes = malloc(NPROBES * sizeof *probes);
    for (int i = 0; i < NPROBES; i++) probes[i] = (i%4==0) ? key[xs()&(POOL-1)] : (unsigned)xs();
    unsigned s1 = 0, s2 = 0, s3 = 0;
    printf("S2 variant,ms\n");
    t0 = now(); for (int i = 0; i < NPROBES; i++) s1 += probe_naive(probes[i]); t1 = now();
    printf("naive,%.1f\n", (t1-t0)/1e6);
    t0 = now(); s2 = hj_batch(probes, 0, 16); t1 = now();
    printf("batch16,%.1f\n", (t1-t0)/1e6);
    t0 = now(); s3 = hj_batch(probes, 1, 16); t1 = now();
    printf("batch16+pf,%.1f\n", (t1-t0)/1e6);
    fprintf(stderr, "sinks %u %u %u\n", s1, s2, s3);

    // S3: BFS
    build_graph();
    int *dist = malloc(NV * sizeof *dist);
    printf("S3 variant,ms\n");
    for (int r = 0; r < 3; r++) {
        t0 = now(); sink += bfs_naive(0, dist); t1 = now();
        printf("bfs_naive,%.1f\n", (t1-t0)/1e6);
        t0 = now(); sink += bfs_prefetch(0, dist); t1 = now();
        printf("bfs_pf,%.1f\n", (t1-t0)/1e6);
    }
    fprintf(stderr, "sink2 %lld\n", sink);
    return 0;
}
