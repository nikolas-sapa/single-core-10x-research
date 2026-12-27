// E2c: does the E2b "issue-then-use" recovery transfer to a REAL algorithm?
// Workload: hash-join probe. Build a chained hash table (random keys, short
// bucket chains), then probe 2^20 keys two ways:
//   naive : probe keys strictly one at a time (dependent chain per key)
//   batch : probe K keys at once with issue-then-use staging (E2b pattern)
// Same total work (2^20 probes). Single thread, Apple M3.
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <string.h>

#define NPROBES (1 << 20)
#define NBUCK (1 << 18)          // 256K buckets -> avg chain ~4
#define POOL  (1 << 21)          // 2M entries

static unsigned long long rs = 88172645463325252ULL;
static unsigned long long xs(void) {
    rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs;
}

static double now(void) {
    struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec * 1e9 + ts.tv_nsec;
}

// chained hash table in flat arrays
static int head[NBUCK];          // entry index or -1
static int nxt[POOL];            // chain link
static unsigned key[POOL];       // stored key
static unsigned val[POOL];       // payload
static int used = 0;

static void insert_key(unsigned k, unsigned v) {
    unsigned b = (k * 2654435761u) & (NBUCK - 1);
    key[used] = k; val[used] = v; nxt[used] = head[b]; head[b] = used;
    used++;
}

// returns payload sum for one probe key (walks the bucket chain)
static unsigned probe_one(unsigned k) {
    unsigned b = (k * 2654435761u) & (NBUCK - 1);
    unsigned s = 0;
    for (int e = head[b]; e != -1; e = nxt[e])
        if (key[e] == k) { s += val[e]; }
    return s;
}

int main(void) {
    for (int i = 0; i < NBUCK; i++) head[i] = -1;
    // populate: 2M random (key,value); ~25% of probes will hit
    for (int i = 0; i < POOL; i++) insert_key((unsigned)xs(), 1);
    unsigned *probes = malloc(NPROBES * sizeof *probes);
    for (int i = 0; i < NPROBES; i++)
        probes[i] = (i % 4 == 0) ? key[xs() & (POOL - 1)] : (unsigned)xs();

    volatile unsigned sink = 0;
    double t0, t1;
    const int K = 16;

    // ---- naive: one probe at a time
    unsigned s1 = 0;
    t0 = now();
    for (int i = 0; i < NPROBES; i++) s1 += probe_one(probes[i]);
    t1 = now();
    printf("naive, %.1f ms total\n", (t1 - t0) / 1e6);

    // ---- batched: K probes staged issue-then-use
    unsigned s2 = 0;
    unsigned b = (unsigned)(NPROBES / K);
    t0 = now();
    for (unsigned i = 0; i < b; i++) {
        unsigned sums[K]; int ents[K];
        // issue: for each of K probes, find bucket head + start chains
        for (int j = 0; j < K; j++) {
            unsigned k = probes[i * K + j];
            ents[j] = head[(k * 2654435761u) & (NBUCK - 1)];
            sums[j] = 0;
        }
        // use: walk all K chains interleaved (issue next link, then use)
        int live = K;
        while (live) {
            live = 0;
            for (int j = 0; j < K; j++) {
                int e = ents[j];
                if (e != -1) {
                    unsigned k2 = key[e];
                    sums[j] += (k2 == probes[i * K + j]) ? val[e] : 0;
                    ents[j] = nxt[e];
                    if (ents[j] != -1) live++;
                }
            }
        }
        for (int j = 0; j < K; j++) s2 += sums[j];
    }
    t1 = now();
    printf("batch%d, %.1f ms total\n", K, (t1 - t0) / 1e6);
    fprintf(stderr, "sink %u %u\n", s1, s2);
    return 0;
}
