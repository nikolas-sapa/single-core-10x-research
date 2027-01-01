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
