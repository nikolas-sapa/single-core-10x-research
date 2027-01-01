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

#define N (1 << 20)
#define HOPS (1 << 26)

static unsigned long long rs = 88172645463325252ULL;
static unsigned long long xs(void) {
    rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs;
}


static int *perm;
long long chase_dep(int start) {
    long long acc = 0; int p = start;
    for (int i = 0; i < HOPS; i++) { p = perm[p]; acc += p; }
    return acc;
}
long long chase_kchains(const int *starts, int k) {
    long long acc = 0;
    int cur[64];
    for (int i = 0; i < k; i++) cur[i] = starts[i];
    for (int i = 0; i < HOPS; i++)
        for (int j = 0; j < k; j++) { cur[j] = perm[cur[j]]; acc += cur[j]; }
    return acc;
}
long long chase_batch(const int *starts, int k) {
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
