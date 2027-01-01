// C3 (Phase 6): memory x ISA composition — does TLB-reach (hugepage surrogate)
// compose with batch-32 on the chase harness (chase_variants.c pattern)?
//
// macOS honesty note: Darwin exposes NO userspace explicit-hugepage API
// (no MAP_HUGETLB, no MAP_2MB, no MADV_HUGEPAGE in the SDK's sys/mman.h;
// MAP_JIT is W^X code-page, irrelevant to data pages). Superpages are
// implicit and unverifiable from userspace. So the Linux {4K,2M} protocol
// cannot run here; instead we measure the composability of batch-32 with
// PERMUTATION LAYOUT (hop-distance distribution) as a TLB-reach proxy:
//
//   rand    : global Sattolo single cycle — hop lands on a uniformly random
//             16K page of the 2 GiB table (max TLB/STLB pressure).
//   blk32m  : single cycle made of spliced 32 MiB block cycles (2048 pages
//             per block; STLB-covered regime; exceeds 16 MB L2 so data
//             still misses — isolates the page-diversity term).
//   blk2m   : single cycle made of spliced 2 MiB block cycles (128 pages
//             per block) — the exact TLB reach a 2 MB hugepage would give;
//             ALSO L2-resident, so it upper-bounds (cache+TLB confound).
//
// All three layouts live in the SAME 2 GiB physical allocation, so memory
// placement/row-locality is held constant (d3-mem3's confound removed).
// Every layout is verified to be a single cycle by a full N-step walk
// before any timing (also serves as first-touch + warmup).
//
// Output: CSV on stdout: pass,rep,layout,variant,hops,ms,ns_per_hop,sink
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <sys/mman.h>
#include <unistd.h>

#define N_LOG 27
#define N (1u << N_LOG)          // 2^26 entries = 256 MiB of int32
#define HOPS (1 << 21)           // hops per timed measurement
#define PAGE_BYTES 16384         // hw.pagesize on this M3

static unsigned long long rs = 88172645463325252ULL;
static unsigned long long xs(void) {
    rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs;
}

static double now(void) {
    struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec * 1e9 + ts.tv_nsec;
}
// CPU time: immune to scheduler steal under co-tenant load (loadavg ~80 today)
static double now_cpu(void) {
    struct timespec ts; clock_gettime(CLOCK_PROCESS_CPUTIME_ID, &ts);
    return ts.tv_sec * 1e9 + ts.tv_nsec;
}

static int *perm;                // the ONE 512 MiB... 256 MiB working array
#define RNG_SEED 88172645463325252ULL

static void init_sequential(int *a) {
    for (unsigned i = 0; i < N; i++) a[i] = (int)i;
}

// Sattolo on perm[lo..hi): single cycle covering exactly [lo,hi).
static void sattolo_range(int *a, unsigned lo, unsigned hi) {
    for (unsigned i = hi - 1; i > lo; i--) {
        unsigned j = lo + (unsigned)(xs() % (i - lo));
        int t = a[i]; a[i] = a[j]; a[j] = t;
    }
}

// Walk W-1 steps from s; return predecessor node (perm[ret] == s).
static unsigned predecessor(const int *a, unsigned s, unsigned w) {
    unsigned x = s;
    for (unsigned i = 0; i < w - 1; i++) x = (unsigned)a[x];
    return x;
}

// Splice all block cycles into one global cycle. Invariant: after step b,
// blocks 0..b form ONE cycle, and (e -> perm[e]) is a designated edge of it.
// Splicing block b+1 (own untouched Sattolo cycle, s = its start, y = its
// in-block predecessor) breaks e->t and reroutes e->s ... y->t. Each block's
// internal cycle is only read before it is touched, so predecessors are
// always computed on pristine sub-cycles. Verified by the full walk after.
static void splice_all(int *a, unsigned w, unsigned nb) {
    unsigned e = 0;
    for (unsigned b = 1; b < nb; b++) {
        unsigned s = b * w;
        unsigned t = (unsigned)a[e];
        unsigned y = predecessor(a, s, w);   // w-1 steps inside pristine block b
        a[e] = (int)s;
        a[y] = (int)t;
        e = y;
    }
}

// Full single-cycle verification walk: from 0, must return to 0 after
// exactly N steps. O(N) — also first-touches every page.
static int verify_single_cycle(const int *a) {
    unsigned p = 0; unsigned long long steps = 0;
    do { p = (unsigned)a[p]; steps++; } while (p != 0 && steps <= N);
    return (p == 0 && steps == N);
}

static long long chase_dep(int start, unsigned hops) {
    long long acc = 0; unsigned p = (unsigned)start;
    for (unsigned i = 0; i < hops; i++) { p = (unsigned)perm[p]; acc += (int)p; }
    return acc;
}

// software futures: stage k loads, then use them (issue-then-use)
static long long chase_batch(const int *starts, int k, unsigned total_hops) {
    long long acc = 0;
    unsigned cur[64]; unsigned nxt[64];
    for (int i = 0; i < k; i++) cur[i] = (unsigned)starts[i];
    unsigned per = total_hops / (unsigned)k;
    for (unsigned i = 0; i < per; i++) {
        for (int j = 0; j < k; j++) nxt[j] = (unsigned)perm[cur[j]];  // issue all
        for (int j = 0; j < k; j++) { cur[j] = nxt[j]; acc += (int)cur[j]; } // use all
    }
    return acc;
}

int main(void) {
    if (sizeof(int) != 4) { fprintf(stderr, "need 4B int\n"); return 1; }
    perm = mmap(NULL, (size_t)N * 4, PROT_READ | PROT_WRITE,
                MAP_ANON | MAP_PRIVATE, -1, 0);
    if (perm == MAP_FAILED) { perror("mmap"); return 1; }

    int starts[64];
    rs = RNG_SEED;
    for (int i = 0; i < 64; i++) starts[i] = (int)(xs() & (N - 1));

    struct { const char *name; unsigned block; } layouts[3] = {
        { "rand",   0 },              // 0 = global Sattolo
        { "blk32m", 32u << 20 >> 2 }, // 32 MiB / 4 B entries per block
        { "blk2m",  2u  << 20 >> 2 }, // 2 MiB / 4 B entries per block
    };
    int ks[3] = { 1, 16, 32 };

    printf("pass,rep,layout,variant,hops,wall_ms,wall_ns_per_hop,cpu_ms,cpu_ns_per_hop,sink\n");

    // sinks[pass][L][ki] for cross-pass determinism check
    long long sinks[4][3][3]; int have[4][3][3] = {{{0}}};

    for (int pass = 0; pass < 4; pass++) {
        for (int L = 0; L < 3; L++) {
            // deterministic rebuild: reset seed so pass 2 rebuilds the exact
            // same permutations (cross-pass sink equality = build check)
            rs = RNG_SEED;
            for (int i = 0; i < 64; i++) xs(); // burn same starts rng
            init_sequential(perm);
            if (layouts[L].block == 0) {
                sattolo_range(perm, 0, N);
            } else {
                unsigned w = layouts[L].block, nb = N / w;
                for (unsigned b = 0; b < nb; b++)
                    sattolo_range(perm, b * w, (b + 1) * w);
                splice_all(perm, w, nb);
            }
            if (!verify_single_cycle(perm)) {
                fprintf(stderr, "FATAL: %s not single cycle (pass %d)\n",
                        layouts[L].name, pass + 1);
                return 2;
            }
            for (int ki = 0; ki < 3; ki++) {
                int k = ks[ki];
                for (int rep = 0; rep < 7; rep++) {
                    long long acc;
                    double w0 = now(), c0 = now_cpu();
                    if (k == 1) acc = chase_dep(starts[0], HOPS);
                    else        acc = chase_batch(starts, k, HOPS);
                    double w1 = now(), c1 = now_cpu();
                    double wms = (w1 - w0) / 1e6, cms = (c1 - c0) / 1e6;
                    printf("%d,%d,%s,%s%d,%u,%.3f,%.3f,%.3f,%.3f,%lld\n",
                           pass + 1, rep + 1, layouts[L].name,
                           (k == 1 ? "serial" : "batch"), k,
                           HOPS, wms, wms * 1e6 / HOPS,
                           cms, cms * 1e6 / HOPS, acc);
                    fflush(stdout);
                    if (have[pass][L][ki]) {
                        if (acc != sinks[pass][L][ki]) {
                            fprintf(stderr, "FATAL: sink mismatch %s %s%d pass %d rep %d\n",
                                    layouts[L].name, (k==1?"serial":"batch"), k,
                                    pass + 1, rep + 1);
                            return 3;
                        }
                    } else { sinks[pass][L][ki] = acc; have[pass][L][ki] = 1; }
                }
                // cross-pass sink check (deterministic rebuild)
                for (int p2 = 0; p2 < pass; p2++) {
                    if (sinks[p2][L][ki] != sinks[pass][L][ki]) {
                        fprintf(stderr, "FATAL: cross-pass sink mismatch %s %s%d\n",
                                layouts[L].name, (k==1?"serial":"batch"), k);
                        return 4;
                    }
                }
            }
        }
    }
    fprintf(stderr, "OK: 4 passes x 7 reps, all layouts single-cycle, all sinks stable\n");
    return 0;
}
