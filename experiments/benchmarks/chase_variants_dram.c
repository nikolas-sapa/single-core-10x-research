// E2b: can software recover pointer-chase latency without changing hardware?
// Variants of a 2^20-hop random-permutation chase, single thread, Apple M3:
//   v0 dependent   : classic serial chase (1 load in flight)
//   v1 k-chain     : interleave k independent chases (latency hiding via MLP)
//   v2 batch-k     : collect k next-pointers, then hop all k (futures-like:
//                    issue-then-use decoupling, software AMU analogue)
// Interpretation guide: if v1/v2 approach k x, latency (not bandwidth) was the
// binding constraint and a futures ISA / hardware traversal has real headroom.
// If v1/v2 saturate early (bandwidth), the chain is bandwidth-bound at that k.
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

#define N (1 << 24)
#define HOPS (1 << 21)

static unsigned long long rs = 88172645463325252ULL;
static unsigned long long xs(void) {
    rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs;
}

static double now(void) {
    struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec * 1e9 + ts.tv_nsec;
}

static int *perm;

static long long chase_dep(int start) {
    long long acc = 0; int p = start;
    for (int i = 0; i < HOPS; i++) { p = perm[p]; acc += p; }
    return acc;
}

// k independent cursors round-robin; chains kept independent by k distinct starts
static long long chase_kchains(const int *starts, int k) {
    long long acc = 0;
    int cur[64];
    for (int i = 0; i < k; i++) cur[i] = starts[i];
    for (int i = 0; i < HOPS; i++)
        for (int j = 0; j < k; j++) { cur[j] = perm[cur[j]]; acc += cur[j]; }
    return acc;
}

// software futures: stage k loads, then use them (compilers may fuse; check asm)
static long long chase_batch(const int *starts, int k) {
    long long acc = 0;
    int cur[64], nxt[64];
    for (int i = 0; i < k; i++) cur[i] = starts[i];
    int hops = HOPS / k;
    for (int i = 0; i < hops; i++) {
        for (int j = 0; j < k; j++) nxt[j] = perm[cur[j]];   // issue all
        for (int j = 0; j < k; j++) { cur[j] = nxt[j]; acc += cur[j]; } // use all
    }
    return acc;
}

int main(void) {
    perm = malloc(N * sizeof *perm);
    int starts[64];
    for (int i = 0; i < N; i++) perm[i] = i;
    for (int i = N - 1; i > 0; i--) {
        int j = (int)(xs() % (unsigned)i); /* SATTOLO fix */
        int t = perm[i]; perm[i] = perm[j]; perm[j] = t;
    }
    for (int i = 0; i < 64; i++) starts[i] = (int)(xs() & (N - 1));

    volatile long long sink = 0;
    double t0, t1;
    int ks[] = {1, 4, 8, 16, 32};

    printf("variant,k,ms_per_Mhop\n");
    t0 = now(); sink += chase_dep(starts[0]); t1 = now();
    printf("dependent,1,%.2f\n", (t1 - t0) / 1e6);

    for (int r = 0; r < 5; r++) {
        int k = ks[r];
        t0 = now(); sink += chase_kchains(starts, k); t1 = now();
        printf("kchains,%d,%.2f\n", k, (t1 - t0) / 1e6);
        t0 = now(); sink += chase_batch(starts, k); t1 = now();
        printf("batch,%d,%.2f\n", k, (t1 - t0) / 1e6);
    }
    fprintf(stderr, "sink=%lld\n", sink);
    return 0;
}
