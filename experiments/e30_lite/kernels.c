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
