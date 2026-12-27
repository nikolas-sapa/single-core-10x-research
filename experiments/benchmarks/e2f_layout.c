// E2f: independent reproduction of the red team's 5.4x claim.
// Same hash-join probe workload as E2c (identical keys, hits, and work),
// three table layouts, single thread, Apple M3:
//   L0 chain  : classic pointer-chained buckets (E2c baseline)
//   L1 batch  : L0 + batch-16 issue/use staging (E2c's best)
//   L2 csr    : CSR-style CONTIGUOUS buckets (entries of each bucket adjacent,
//               scan-and-match) + batch-16 staging over buckets
// Red team's claim (phase3/lane_redteam.md): layout alone ~3.7x, engineered
// total ~5.4x. This run independently checks it.
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

#define NBUCK (1 << 18)
#define POOL  (1 << 21)
#define NPROBES (1 << 20)

static unsigned long long rs = 88172645463325252ULL;
static unsigned long long xs(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }
static double now(void) { struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts); return ts.tv_sec*1e9 + ts.tv_nsec; }

static int head[NBUCK], nxt[POOL], used = 0;
static unsigned key0[POOL], val0[POOL];

// CSR layout
static int row[NBUCK + 1];
static unsigned ckey[POOL], cval[POOL];

static unsigned *probes;

static unsigned probe_chain(unsigned k) {
    unsigned s = 0;
    for (int e = head[(k*2654435761u)&(NBUCK-1)]; e != -1; e = nxt[e])
        if (key0[e]==k) s += val0[e];
    return s;
}

static unsigned long long probe_chain_batch(const unsigned *p, int K) {
    unsigned long long acc = 0;
    int b = NPROBES / K;
    for (int i = 0; i < b; i++) {
        int ents[32]; unsigned sums[32];
        for (int j = 0; j < K; j++) {
            sums[j] = 0;  // FIX (Phase 3 audit): uninitialized in first run; sink check caught it
            ents[j] = head[(p[i*K+j]*2654435761u)&(NBUCK-1)];
        }
        int live = K;
        while (live) {
            live = 0;
            for (int j = 0; j < K; j++) {
                int e = ents[j];
                if (e != -1) {
                    if (key0[e]==p[i*K+j]) sums[j] += val0[e];
                    ents[j] = nxt[e];
                    if (ents[j] != -1) live++;
                }
            }
        }
        for (int j = 0; j < K; j++) acc += sums[j];
    }
    return acc;
}

static unsigned long long probe_csr_batch(const unsigned *p, int K) {
    unsigned long long acc = 0;
    int b = NPROBES / K;
    for (int i = 0; i < b; i++) {
        int lo[32], hi[32]; unsigned sums[32];
        // issue: all K bucket ranges at once (no dependent load - just hash)
        for (int j = 0; j < K; j++) {
            unsigned bk = (p[i*K+j]*2654435761u)&(NBUCK-1);
            lo[j] = row[bk]; hi[j] = row[bk+1]; sums[j] = 0;
        }
        // use: contiguous scan-and-match (sequential loads)
        for (int j = 0; j < K; j++)
            for (int e = lo[j]; e < hi[j]; e++)
                if (ckey[e]==p[i*K+j]) sums[j] += cval[e];
        for (int j = 0; j < K; j++) acc += sums[j];
    }
    return acc;
}

int main(void) {
    for (int i = 0; i < NBUCK; i++) head[i] = -1;
    for (int i = 0; i < POOL; i++) ins_unused_label:;
    // (build below)
    used = 0;
    for (int i = 0; i < POOL; i++) {
        unsigned k = (unsigned)xs();
        unsigned b = (k*2654435761u)&(NBUCK-1);
        key0[used]=k; val0[used]=1; nxt[used]=head[b]; head[b]=used; used++;
    }
    // build CSR: bucketize by counting sort on bucket id
    for (int i = 0; i <= NBUCK; i++) row[i] = 0;
    for (int i = 0; i < POOL; i++) {
        unsigned b = (key0[i]*2654435761u)&(NBUCK-1);
        row[b+1]++;
    }
    for (int i = 0; i < NBUCK; i++) row[i+1] += row[i];
    int *cursor = malloc(NBUCK * sizeof *cursor);
    for (int i = 0; i < NBUCK; i++) cursor[i] = row[i];
    for (int i = 0; i < POOL; i++) {
        unsigned b = (key0[i]*2654435761u)&(NBUCK-1);
        int pos = cursor[b]++;
        ckey[pos] = key0[i]; cval[pos] = val0[i];
    }
    probes = malloc(NPROBES * sizeof *probes);
    for (int i = 0; i < NPROBES; i++)
        probes[i] = (i%4==0) ? key0[xs()&(POOL-1)] : (unsigned)xs();

    volatile unsigned long long sink = 0;
    double t0, t1;
    unsigned long long a1 = 0, a2 = 0, a3 = 0;

    printf("layout,ms\n");
    t0 = now(); for (int i = 0; i < NPROBES; i++) a1 += probe_chain(probes[i]); t1 = now();
    printf("chain,%.1f\n", (t1-t0)/1e6);
    t0 = now(); a2 = probe_chain_batch(probes, 16); t1 = now();
    printf("chain_batch16,%.1f\n", (t1-t0)/1e6);
    t0 = now(); a3 = probe_csr_batch(probes, 16); t1 = now();
    printf("csr_batch16,%.1f\n", (t1-t0)/1e6);
    fprintf(stderr, "sinks %llu %llu %llu\n", a1, a2, a3);
    (void)sink;
    return 0;
}
