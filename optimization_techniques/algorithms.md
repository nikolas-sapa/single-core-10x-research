# Algorithmic and Mathematical Improvement

**This is the highest-leverage domain in the study** — the only one where 10×, 100×,
and 1000× gains are routinely demonstrated *on unchanged hardware*, and the only lever
that works for legacy workloads when the software may change. But it is
workload-specific: it improves T1 always, T2 often, T3 never (by definition).

## 1. Taxonomy of algorithmic speedups, with canonical evidence

| Class | Mechanism | Canonical example | Gain | Class |
|---|---|---|---|---|
| Complexity reduction | better asymptotics | FFT vs DFT (Cooley–Tukey 1965); fast sorting; Skiplist/B-tree vs linear scan | n/log²n-level, unbounded | PROVEN |
| Reformulation | different math, same answer | Strassen (1969) O(n^2.807); sparse direct solvers; FFT-based convolution | 2–10× practical on large n | PROVEN |
| Precision reduction | fewer bits, same accuracy budget | FP32/FP16/BF16 vs FP64 where permissible; INT8 inference | 2–4× (bandwidth+throughput) | PROVEN |
| Approximate computing | bounded error tolerated | SNAP/scaled ints, sampling, sketching (HyperLogLog) | 2–100× domain-dependent | PROVEN where error tolerated |
| Caching/memoization | don't recompute | DP vs recursion; transposition tables (chess: ~10× Elo-equivalent speed) | workload-specific | PROVEN |
| Early exit / incremental | compute less of the answer | early termination search, convergence thresholds | unbounded | PROVEN |
| Probabilistic data structures | less memory traffic | Bloom filters, count-min sketches | 2–10× memory-bound phases | PROVEN |
| Lazy/streaming | avoid materialization | external streaming vs batch | memory-system dependent | PROVEN |
| Better constant factors | blocking, unrolling, layout | blocked GEMM vs naive: 10–30× at cache-bound sizes | PROVEN |

## 2. The quantitative role in a 10× portfolio

From `modeling/scripts/cpi_model.py`: the "algo" factor enters multiplicatively with
hardware gains, because it reduces *instructions executed* (useful-work denominator),
not cycles per instruction. Composition rule:

    speedup_total = algo_gain × hardware_gain    (independent bottlenecks)

- **T1 (specific workload):** algo gains of 3–30× are common → 10× reachable with
  *zero* hardware change in many cases. (Evidence: the canonical examples above.)
- **T2 (suite):** requires algo gains *across the suite*; realistically 1.5–3×
  aggregate with real engineering investment.
- **T3 (legacy binary):** unavailable by definition. This is the crux of the final
  assessment: for T3, only hardware/software-transparent techniques remain, and the
  best validated combination reaches ~2–2.4× (see models_notes.md).

## 3. Numerical methods worth systematic investment

- Mixed-precision iterative refinement (FP64 accuracy at FP32/FP16 speed): up to
  4–8× on linear algebra with provable error bounds [ACADEMIC → PROVEN in libraries
  like MAGMA].
- Sparse formats matched to sparsity structure (CSR/BCSR/SELL-C-σ): 2–10× on SpMV.
- Preconditioning: solver iteration count reductions of 2–10×.
- FFT-based replacement of convolution/correlation: 10–100× at size.

## 4. Approximate computing — where it is legitimate

- domains with statistical outputs (ML inference, media, search ranking, analytics):
  [PROVEN] production use (INT8 inference everywhere).
- domains with exactness requirements (crypto, compilation, databases): reject.

## 5. Avoiding computation entirely

- The cheapest instruction is the one not executed: dead-code elimination, constant
  folding across the program (LTO), precomputation at build time, lookup tables.
- In interpreted/managed systems, inline caching and shape specialization (V8 class
  engines) — evidence that *runtime* algorithm selection is a first-class technique.

## 6. Relationship to the single-core constraint

Algorithmic gains are orthogonal to core count — they multiply whatever the hardware
does. In portfolio terms they are the highest-confidence factor and the one that
makes the 10× objective *credible* for T1/T2 while making T3 the honest hard case.

## References
Cooley–Tukey (1965); Strassen (1969); Amdahl (1967); Williams et al. Roofline CACM
2009 (quantifies when algorithmic intensity beats hardware); mixed-precision
iterative refinement (e.g., Abdelfattah et al., IPDPS 2016-class literature);
HyperLogLog (Flajolet et al. 2007); production INT8 inference (public, ubiquitous).
