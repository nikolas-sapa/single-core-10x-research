# Compiler and Software Optimization

Question (brief §4E): how much performance can software extract from *unchanged*
hardware — and how much more from hardware designed to be compilable-to?

## 1. Established, measured gains (same hardware)

| Technique | Measured gain class | Evidence |
|---|---|---|
| PGO (profile-guided optimization) | 3–15% typical | LLVM/GCC docs; PostgreSQL/Chromium build reports [PROVEN] |
| LTO (link-time optimization) | 2–10% | same [PROVEN] |
| Devirtualization + inlining | 5–25% on OO/hot-call code | Chromium/LLVM engineering reports [PROVEN] |
| Auto-vectorization (hot numeric loops) | 2–8× on the loop, small on suite | LLVM vectorizer; polyhedral Polly [PROVEN for loops] |
| `-O3 -march=native` vs `-O0` | 2–5× (mostly loop opts + vectorization) | trivially reproducible; our harness does this |
| Manual vectorization/intrinsics | 4–16× on numeric kernels | everywhere (BLAS vs naive) [PROVEN] |
| Software prefetching | 1.2–3× on W2-class kernels | e.g., BFS/SpMV literature; our algorithms.md |
| Struct-of-Arrays + layout | 1.3–3× memory-bound kernels | Data-centric design literature [PROVEN] |
| Binary translation/JIT re-specialization | 10–30% steady-state recovery, plus long-tail wins | Dynamo (HPL 2000), Rosetta 2 [PROVEN mechanism] |
| PGO + LTO + BOLT (layout) | 5–20% on large binaries | Meta BOLT (CGO 2019) [PROVEN] |

**Aggregate honest estimate for "compile everything perfectly" on unchanged
hardware: ~1.3–1.6× geometric mean over mixed workloads** [MODEL + published deltas].
The big multipliers live in specific loops, and Amdahl caps the aggregate.

## 2. The compounding insight: compiler-visible hardware

Hardware techniques that *require* compiler partnership have historically paid the
most (and been tried least):

| HW feature | Needs compiler to pay off | Status |
|---|---|---|
| VLIW bundles | fully | Itanium failure (mispredicted dynamic behavior) |
| CGRA/spatial mapping | fully | active in ML accelerators (TVM, MLIR) |
| Software-managed scratchpads | fully | standard in DSP/GPU, absent in CPU |
| Async loads/futures | partially (can be library-led) | novel (see instruction_set.md §4) |
| Decoupled access/execute | partially | academic (decoupled access-execute, Smith 1982+) |
| Vector length agnosticism | mostly transparent | SVE/RVV shipped [PROVEN] |

**Lesson applied in our proposals:** every hardware proposal here ships with the
compiler pass that unlocks it — this is the single highest-leverage *process* lesson
from the literature (EDGE failed on toolchain, not silicon).

## 3. JIT and runtime specialization

- Dynamic languages: tracing/JIT (PyPy, V8, LuaJIT) routinely deliver 5–50× over
  naive interpreters [PROVEN], and 1–3× over ahead-of-time C on some workloads
  (specialization beats generality when types are stable).
- Reinforcement for our thesis: *specialization* (knowing the workload) is the most
  reliable source of order-of-magnitude single-core gains. Hardware equivalent:
  configurable/fused execution + on-core CGRA.

## 4. Polyhedral and loop transformation

- Loop tiling/blocked GEMM: naive vs blocked = order-of-magnitude on cache-bound
  sizes [PROVEN, classic].
- Polly/Pluto-class automatic transformation: 1.2–4× on stencil/affine kernels
  (published Polly results); brittle coverage outside affine code.

## 5. Where compiler work fails (honest limits)

- Pointer aliasing in C/C++ blocks transformation (restrict/IVDEP helps when legal).
- Data-dependent control flow: cannot vectorize or pipeline; only branch prediction
  (hardware) or algorithmic restructuring (software) addresses it.
- Speculative optimization past aliasing/exceptions changes semantics; guarded
  speculation (like Halide's bounds inference or Java's deopt) works but costs.

## 6. Our experimental plan (experiments/benchmarks/)

1. Baseline corpus: W1/W2/W3 kernels compiled -O0/-O2/-O3+PGO+LTO+march=native on
   one machine, pinned frequency, single-thread. Measure with perf counters.
2. Vectorization delta: same kernels with intrinsics/SIMD library versions.
3. Layout delta: AoS→SoA variants for W2/W3 kernels.
4. Prefetch delta: manual prefetch variants for pointer-chase kernels.
5. All results recorded in experiments/results/ with machine config; nothing reported
   before running.

Expected outcome (hypothesis, to be verified): software-only stack reaches ~1.5–2×
aggregate over -O0 baseline and ~1.2–1.4× over -O2 baseline on mixed workloads —
necessary, nowhere near sufficient for 10× alone.
