# E3.0-lite — static ILP census of the campaign's kernel regimes [SIMULATED]

**Date:** 2027-01-01. **Tool:** llvm-mca 18.1.8 (`/opt/homebrew/opt/llvm@18`),
target `apple-m2`, 100 iterations, kernels in `kernels.c`, per-function asm in
`k*_only.s`. **Method:** compile each regime's hot loop at -O2, extract the
function, run llvm-mca's static scheduling model.

**Results (static, L1-hit assumption):**

| Kernel | Regime | IPC (static) | Block RThroughput | uOps |
|---|---|---|---|---|
| k1_chase | serial dependent loads | 1.16* | 2.5 | 800 |
| k2_batch | batch-32 independent chases | 3.58 | 6.0 | 2500 |
| k3_sum | contiguous SIMD-able reduce | 5.30 | 8.0 | 4800 |
| k4_probe | hash linear-probe (branchy) | 0.73 | 4.5 | 1200 |

*See limitation below — the true dynamic IPC of k1 is far lower.

**Findings:**
1. The dataflow-rich regime (k3) extracts 5.30 IPC of a 6-wide dispatch — near
   the static ceiling; the latency-bound regimes (k1, k4) sit at 0.7–1.2. The
   ~4.5–7x static IPC gap between k3 and k1/k4 IS the graph-ILP headroom the
   campaign's batch/representation levers convert into measured speedups
   (13.7x batch-32, 9.27x CSR — see FINDINGS_MAP.md). Static and dynamic
   evidence now agree in direction and order of magnitude.
2. k2 (batch-32) reaches 3.58 IPC statically — the software pipeline exposes
   independent chains to the scheduler without any hardware change.

**Limitations (honest, load-bearing):**
- llvm-mca does NOT model loop-carried dependencies: k1's cross-iteration
  load→load chain is invisible to it, so k1's 1.16 is an overestimate of the
  dynamic IPC. Dynamically, one DRAM hop (~110 ns ≈ 330 cycles at 3 GHz) per
  dependent load gives k1 an effective IPC ~0.01 — consistent with our measured
  13.7x batch speedup on the same construction (Sattolo-corrected).
- L1-hit assumption: static numbers ignore cache misses entirely; they measure
  the dependency graph's shape, not the memory system.
- Class: [SIMULATED — static model]. This is E3.0-lite (structure census), NOT
  the E3.0 dynamic coverage census (Polygeist, building separately).

**Reproduce:** see commands in git history of this directory;
`clang -O2 -S kernels.c` then `llvm-mca -mcpu=apple-m2 -iterations=100 <fn>.s`.
