// e_bdlgen_bfs.c — E-BDL generalization falsifier, BFS frontier-expansion arm.
// Phase 7. The REAL e2d_sweeps S3 workload: level-synchronous BFS on a random
// CSR graph (NV=2^18, DEG=4, identical construction). The BDL pass targets
// load-fed ADDRESS RECURRENCES (x = A[x]); BFS has no such chain — the
// neighbor address col[j] comes from the induction variable — and the inner
// loop stores (dist[u], nxtq[nn]). Pre-registered prediction: the pass
// rejects every BFS loop; the honest adaptation is a batch-gather.
//
// Arms (one binary, arm selected by argv[1]):
//   naive    : e2d_sweeps frontier expansion as shipped
//   pf       : e2d_sweeps prefetch variant (the existing lever, reference)
//   batch8/16: process K frontier vertices per group, staging the K row[]
//              boundary loads first (closest legal BDL-style manual form;
//              frontier order preserved -> bit-identical output)
//   gather8/16: two-pass batch-gather: pass 1 gathers dist[col[q]] across the
//              group's edges (exposes memory-level parallelism on the random
//              loads), pass 2 re-checks dist[u] and applies updates in the
//              exact naive order (re-check preserves exact semantics against
//              intra-batch duplicates).
//
// Protocol: EV-1 QoS clamp; CPU time primary; one timed rep per process;
// sink printed to stderr (identical across arms required).
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <pthread.h>

#define NV  (1 << 18)   // 256K vertices
#define DEG 4           // avg degree -> 1M edges

static int row[NV + 1], col[NV * DEG];
static unsigned long long rs = 88172645463325252ULL; // campaign xorshift seed
static unsigned long long xs(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }
static double now(void) {
    struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec * 1e9 + ts.tv_nsec;
}
static double cpu_now(void) {
    struct timespec ts; clock_gettime(CLOCK_PROCESS_CPUTIME_ID, &ts);
    return ts.tv_sec * 1e9 + ts.tv_nsec;
}

static void build_graph(void) {
    for (int i = 0; i < NV; i++)
        for (int d = 0; d < DEG; d++)
            col[i * DEG + d] = (int)(xs() & (NV - 1));
    for (int i = 0; i <= NV; i++) row[i] = i * DEG;
}

// ---- naive (e2d_sweeps bfs_naive as shipped) -------------------------------
__attribute__((noinline)) static long long bfs_naive(int src, int *dist) {
    long long acc = 0;
    for (int i = 0; i < NV; i++) dist[i] = -1;
    int *cur = malloc(NV * sizeof *cur), *nxtq = malloc(NV * sizeof *nxtq);
    int cn = 0, nn = 0, level = 0;
    cur[cn++] = src; dist[src] = 0;
    while (cn) {
        nn = 0; level++;
        for (int i = 0; i < cn; i++) {
            int v = cur[i];
            int s = row[v], e = row[v + 1];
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

// ---- prefetch (e2d_sweeps bfs_prefetch as shipped) --------------------------
__attribute__((noinline)) static long long bfs_pf(int src, int *dist) {
    long long acc = 0;
    for (int i = 0; i < NV; i++) dist[i] = -1;
    int *cur = malloc(NV * sizeof *cur), *nxtq = malloc(NV * sizeof *nxtq);
    int cn = 0, nn = 0, level = 0;
    cur[cn++] = src; dist[src] = 0;
    while (cn) {
        nn = 0; level++;
        for (int i = 0; i < cn; i++) {
            int s = row[cur[i]];
            if (i + 4 < cn) __builtin_prefetch(&col[row[cur[i + 4]]]);
            for (int j = s; j < row[cur[i] + 1]; j++) {
                int u = col[j];
                if (dist[u] == -1) { dist[u] = level; nxtq[nn++] = u; acc += u; }
            }
        }
        int *t = cur; cur = nxtq; nxtq = t; cn = nn;
    }
    free(cur); free(nxtq);
    return acc;
}

// ---- batch: stage K vertices' row[] boundary loads, then process in order ---
// Frontier order is IDENTICAL to naive (group = consecutive cur[] slice,
// vertices processed in order, neighbors appended in order), so dist[], the
// frontier contents, and acc are bit-identical to naive.
__attribute__((noinline)) static long long bfs_batch(int src, int *dist, int K) {
    long long acc = 0;
    for (int i = 0; i < NV; i++) dist[i] = -1;
    int *cur = malloc(NV * sizeof *cur), *nxtq = malloc(NV * sizeof *nxtq);
    int cn = 0, nn = 0, level = 0;
    cur[cn++] = src; dist[src] = 0;
    while (cn) {
        nn = 0; level++;
        int g = 0;
        for (; g + K <= cn; g += K) {
            int v[16], s[16], e2[16];
            for (int j = 0; j < K; j++) {          // stage: K independent row loads
                v[j] = cur[g + j];
                s[j] = row[v[j]]; e2[j] = row[v[j] + 1];
            }
            for (int j = 0; j < K; j++)            // process in naive order
                for (int q = s[j]; q < e2[j]; q++) {
                    int u = col[q];
                    if (dist[u] == -1) { dist[u] = level; nxtq[nn++] = u; acc += u; }
                }
        }
        for (; g < cn; g++) {                      // scalar tail
            int v = cur[g];
            int s = row[v], e2 = row[v + 1];
            for (int j = s; j < e2; j++) {
                int u = col[j];
                if (dist[u] == -1) { dist[u] = level; nxtq[nn++] = u; acc += u; }
            }
        }
        int *t = cur; cur = nxtq; nxtq = t; cn = nn;
    }
    free(cur); free(nxtq);
    return acc;
}

// ---- gather: two-pass batch-gather of the random dist[] loads ---------------
// Pass 1 touches dist[col[q]] for every edge in the group (gather: K x deg
// random loads in flight); pass 2 re-checks dist[u] and applies updates in
// the exact naive order. Re-check => exact naive semantics regardless of
// intra-batch duplicates.
__attribute__((noinline)) static long long bfs_gather(int src, int *dist, int K) {
    long long acc = 0;
    for (int i = 0; i < NV; i++) dist[i] = -1;
    int *cur = malloc(NV * sizeof *cur), *nxtq = malloc(NV * sizeof *nxtq);
    int cn = 0, nn = 0, level = 0;
    cur[cn++] = src; dist[src] = 0;
    while (cn) {
        nn = 0; level++;
        int g = 0;
        for (; g + K <= cn; g += K) {
            for (int j = 0; j < K; j++) {          // pass 1: gather (touch lines)
                int v = cur[g + j];
                int s = row[v], e2 = row[v + 1];
                for (int q = s; q < e2; q++)
                    (void)dist[col[q]];
            }
            for (int j = 0; j < K; j++) {          // pass 2: apply, naive order
                int v = cur[g + j];
                int s = row[v], e2 = row[v + 1];
                for (int q = s; q < e2; q++) {
                    int u = col[q];
                    if (dist[u] == -1) { dist[u] = level; nxtq[nn++] = u; acc += u; }
                }
            }
        }
        for (; g < cn; g++) {                      // scalar tail
            int v = cur[g];
            int s = row[v], e2 = row[v + 1];
            for (int j = s; j < e2; j++) {
                int u = col[j];
                if (dist[u] == -1) { dist[u] = level; nxtq[nn++] = u; acc += u; }
            }
        }
        int *t = cur; cur = nxtq; nxtq = t; cn = nn;
    }
    free(cur); free(nxtq);
    return acc;
}

int main(int argc, char **argv) {
    if (argc < 3) { fprintf(stderr, "usage: %s arm rep\n", argv[0]); return 2; }
    const char *arm = argv[1];
    int rep = atoi(argv[2]);

    pthread_set_qos_class_self_np(QOS_CLASS_USER_INTERACTIVE, 0); /* EV-1 */

    build_graph();                                  // untimed
    int *dist = malloc(NV * sizeof *dist);

    double c0 = cpu_now(), t0 = now();
    long long acc = 0;
    if      (!strcmp(arm, "naive"))    acc = bfs_naive(0, dist);
    else if (!strcmp(arm, "pf"))       acc = bfs_pf(0, dist);
    else if (!strcmp(arm, "batch8"))   acc = bfs_batch(0, dist, 8);
    else if (!strcmp(arm, "batch16"))  acc = bfs_batch(0, dist, 16);
    else if (!strcmp(arm, "gather8"))  acc = bfs_gather(0, dist, 8);
    else if (!strcmp(arm, "gather16")) acc = bfs_gather(0, dist, 16);
    else { fprintf(stderr, "bad arm %s\n", arm); return 2; }
    double c1 = cpu_now(), t1 = now();

    long long chk = 0;                              // deterministic across arms
    for (int i = 0; i < NV; i++) chk += dist[i] + 1;
    fprintf(stderr, "sink=%lld\n", acc + chk);
    printf("%s,%d,%.3f,%.3f\n", arm, rep, (c1 - c0) / 1e6, (t1 - t0) / 1e6);
    return 0;
}
