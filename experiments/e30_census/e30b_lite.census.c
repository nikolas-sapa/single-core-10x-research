// E3.0-lite: static ILP census of three kernel regimes via llvm-mca.
// Each kernel is the hot loop alone; llvm-mca measures the dependency-graph
// IPC under an L1-hit assumption (static model — labeled SIMULATED).
#include <stdint.h>
#include <stddef.h>

// K1: serial dependent-load chain (pointer chase) — the latency-bound regime
uint32_t k1_chase(const uint32_t *restrict p, size_t n, uint32_t x) {
    for (size_t i = 0; i < n; i++) x = p[x];
    return x;
}

// K2: batch-32 independent chases — the software-pipelined regime
void k2_batch(const uint32_t *restrict p, size_t n, uint32_t *restrict xs, size_t b) {
    for (size_t i = 0; i + 32 <= b; i += 32)
        for (size_t r = 0; r < n; r++)
            for (size_t j = 0; j < 32; j++)
                xs[i + j] = p[xs[i + j]];
}

// K3: SIMD-able reduction over contiguous data — the dataflow-rich regime
uint32_t k3_sum(const uint32_t *restrict a, size_t n) {
    uint32_t s = 0;
    for (size_t i = 0; i < n; i++) s += a[i] & 0xff;
    return s;
}

// K4: hash-probe inner loop (linear probe, the hash-join regime)
uint32_t k4_probe(const uint32_t *restrict keys, size_t mask, uint32_t k) {
    uint32_t h = k * 2654435761u;
    while (keys[h & mask] != k) h++;
    return h & mask;
}
// E3.0b: driver for the e30_lite kernel set (experiments/e30_lite/kernels.c).
// Runs ONE kernel selected by argv[1], long enough to sample with
// /usr/bin/sample.  Kernel ground truth (from phase6/e30_census.md):
//   k1_chase -> AFFINE_CARRIED (serial dependent-load chain)
//   k2_batch -> AFFINE_CARRIED (batch loop nest, carried inner)
//   k3_sum   -> AFFINE_DFG (SIMD-able reduction, no carried dep beyond reduction)
//   k4_probe -> WHILE (data-dependent exit, hash probe)
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>

uint32_t k1_chase(const uint32_t *p, size_t n, uint32_t x);
void k2_batch(const uint32_t *p, size_t n, uint32_t *xs, size_t b);
uint32_t k3_sum(const uint32_t *a, size_t n);
uint32_t k4_probe(const uint32_t *keys, size_t mask, uint32_t k);

/* xorshift RNG (same as repo benchmarks) */
static unsigned long long rs = 88172645463325252ULL;
static unsigned xs32(void) {
    rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17;
    return (unsigned)(rs >> 32);
}

int main(int argc, char **argv) {
    if (argc < 2) { fprintf(stderr, "usage: %s k1|k2|k3|k4 [reps]\n", argv[0]); return 1; }
    int reps = (argc > 2) ? atoi(argv[2]) : 300;
    const size_t TN = 1u << 20;              /* chase table */
    uint32_t *tbl = malloc(TN * sizeof *tbl);
    for (size_t i = 0; i < TN; i++) tbl[i] = (uint32_t)i;
    for (size_t i = TN - 1; i > 0; i--) {    /* random permutation */
        size_t j = xs32() % (i + 1);
        uint32_t t = tbl[i]; tbl[i] = tbl[j]; tbl[j] = t;
    }
    const size_t AN = 1u << 22;              /* dense array */
    uint32_t *arr = malloc(AN * sizeof *arr);
    for (size_t i = 0; i < AN; i++) arr[i] = xs32();

    uint32_t *xs_ = malloc(64 * sizeof *xs_);
    for (int i = 0; i < 64; i++) xs_[i] = tbl[xs32() & (TN - 1)];

    volatile uint32_t sink = 0;
    if (!strcmp(argv[1], "k1")) {
        for (int r = 0; r < reps; r++) sink += k1_chase(tbl, TN, xs32() & (TN - 1));
    } else if (!strcmp(argv[1], "k2")) {
        for (int r = 0; r < reps; r++) k2_batch(tbl, TN, xs_, 32);
    } else if (!strcmp(argv[1], "k3")) {
        for (int r = 0; r < reps; r++) sink += k3_sum(arr, AN);
    } else if (!strcmp(argv[1], "k4")) {
        /* probe for keys that ARE in the table (hit-dominated, realistic LF 0.5) */
        for (int r = 0; r < reps; r++) sink += k4_probe(tbl, TN - 1, tbl[xs32() & (TN - 1)]);
    } else { fprintf(stderr, "unknown kernel\n"); return 1; }
    printf("sink=%u\n", sink);
    return 0;
}
