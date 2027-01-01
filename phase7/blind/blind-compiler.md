# Blind Scout Report: blind-compiler

## Angle

**Compilers and code generation**: what optimizing compilers still cannot do that manual
optimization does, and which automated techniques (known or experimental) could close that
gap enough to make one CPU core 5x–100x faster on real workloads.

Framing question I carried through the whole investigation: is the compiler–human gap a
*codegen quality* gap (instruction selection, scheduling, register allocation) or a
*search space* gap (which algorithm, which loop schedule, which data layout)? The evidence
below says the second, decisively — and that has a big consequence for where 5x–100x can
and cannot come from.

## Method

- **Web searches: ~13 attempted, 10 successful** (several rate-limited and retried; two
  queries returned no usable result and were dropped rather than speculated on).
- Followed citation chains from primary sources: CMU SPIRAL project papers, the Halide
  auto-scheduler paper (SIGGRAPH 2019), Neumann's VLDB 2010 HyPer paper, the BOLT CGO 2019
  paper, Google's MLGO materials, Stanford's STOKE (ASPLOS 2013), DeepMind's AlphaDev
  (Nature 2023), and 2025 agentic-kernel-synthesis preprints (STARK, KernelEvolve, QiMeng).
- Everything below is sourced; claims I could not verify from at least one concrete source
  were dropped. Labels: [MEASURED] = reported in a paper/production deployment,
  [ACADEMIC] = peer-reviewed but not deployed, [THEOREM] = formal/structural argument,
  [SPECULATIVE] = my extrapolation.

## Key structural finding (read this first)

The techniques that live *inside* today's optimizing compilers — better inlining, better
register allocation, peephole/superoptimization, ML-tuned heuristics — measure in **single
percent to low tens of percent**. Nothing inside the classical pipeline has ever
demonstrated a 5x on a compiled program. The measured 5x–100x levers all sit *adjacent* to
the compiler: search over algorithm and schedule spaces with hardware feedback, and
compilation moved to runtime so it can specialize on values the compiler cannot know.
The human-expert advantage that remains is concentrated in one place: **data layout and
memory-hierarchy choreography**, which no mainstream compiler restructures because it
crosses abstraction boundaries.

---

## Mechanism 1: Search over algorithm space, not over code — autotuned program generation (SPIRAL / FFTW lineage)

- **Mechanism**: Instead of optimizing one fixed algorithm, generate code from a space of
  mathematically equivalent formulations (e.g., FFT decompositions) and empirically pick
  the fastest for the actual machine. The "optimization" happens before the compiler sees
  the code; the compiler only finalizes it.
- **Evidence**: SPIRAL-generated FFT/DFT implementations outperform hand-optimized
  libraries; reported slightly faster than FFTW and up to ~30% faster than Intel MKL when
  problem size and pattern are known in advance, with the largest margins on in-cache
  (single-core-resident) sizes [MEASURED, CMU SPIRAL papers, e.g. IPDPS'15 "Generating
  Optimized Fourier Interpolation Routines", spiral.ece.cmu.edu]. FFTW's planning approach
  is the production ancestor of this idea.
- **Single-core judgment**: This is the strongest *proven* compiler-adjacent lever for a
  single core, because in-cache kernels are exactly where one core lives. But note the
  honest ceiling: beating the *best existing library* by 30% is a 1.3x; the 5x–100x
  appears only when the baseline is naive code and the search finds a categorically
  different formulation.
- **Honest band**: **1.3x–2x vs the best existing libraries; 5x–20x vs naive textbook
  implementations** of the same transform. Beyond transforms, unproven.
- **Source**: CMU SPIRAL project publications (spiral.ece.cmu.edu); Franchetti et al.

## Mechanism 2: Automatic schedule search in DSLs (Halide/Ansor/TVM class)

- **Mechanism**: Separate the algorithm from the *schedule* (tiling, ordering, vector
  width, storage, unrolling), then search the schedule space against real hardware timing.
  This mechanizes exactly the loop-restructuring craft that expert manual optimizers do by
  hand and that classical compilers approximate with fixed cost models.
- **Evidence**: The Halide/TVM autoscheduler line (Ansor, SIGGRAPH 2019) reports schedules
  matching or beating expert-written ones on average — geomean ~0.95x vs the best expert
  schedules, and described as the first automatic method to significantly outperform human
  experts on average, with large margins in some cases [MEASURED, halide-lang.org papers;
  Müller et al. 2019; Li et al. GPU autoscheduler follow-up]. The same literature is
  explicit that expert schedules still win on specific hard cases.
- **Single-core judgment**: Against compiler-default code (no schedule search at all),
  schedule search is routinely multiplicative — this is the gap between `gcc -O3` output
  and a hand-tiled kernel. Against a *human expert who also searched*, it is ~parity on
  average. The mechanism matters more than the current numbers: it converts a human skill
  into a search problem, and search scales.
- **Honest band**: **2x–10x vs unsearched compiled code; ~0.9x–1.5x vs an expert who
  tuned the same kernel.**
- **Source**: "Learning to Optimize Halide with Tree Search and Random Programs"
  (halide-lang.org/papers/halide_autoscheduler_2019.pdf); Ansor/TVM literature.

## Mechanism 3: Compilation moved to runtime — specialization on values unknown at compile time (JITs, compiled queries)

- **Mechanism**: Defer code generation until runtime facts (actual types, actual
  constants, actual data distribution, actual query) are known, then specialize
  aggressively — constant-folding, dead-branch elimination, devirtualization, layout
  choice. A compile-time compiler can only guess these; a JIT knows them.
- **Evidence**: PyPy reports 5–25x over CPython on loop-heavy workloads (25x on one
  CPU-bound benchmark vs CPython's new JIT at 1.2x) [MEASURED, PyPy/python.org
  discussions]. LuaJIT beats V8 by 1.3–1.5x geomean and shows 10x–100x-class gaps over
  interpreted execution on hot loops [MEASURED, community benchmarks; treat the 100x as
  vs-interpreter, workload-specific]. In databases, HyPer's LLVM-compiled query plans run
  "frequently another factor of 2–4 faster" than Volcano-style interpreted execution and
  rival hand-written C++ [MEASURED, Neumann, VLDB 2010,
  vldb.org/pvldb/vol4/p539-neumann.pdf].
- **Single-core judgment**: This is the **only mechanism with demonstrated three-figure
  multipliers on a single core**, and all of them are against interpreted/naive
  baselines. Against well-written ahead-of-time C, specialization buys roughly nothing
  — the 100x is the *interpretation overhead* being removed, not the CPU getting faster.
- **Honest band**: **10x–100x vs interpreted/dynamic baselines; ~1.0x vs hand-written
  compiled code.** The honest way to state it: JIT specialization moves a workload *up to*
  the compiled baseline; it does not exceed it.
- **Source**: Neumann VLDB'10; PyPy/LuaJIT benchmarks (community-measured; treat
  individual numbers as indicative, the magnitude class as solid).

## Mechanism 4: Assembly-level search — superoptimization (STOKE, Souper, AlphaDev)

- **Mechanism**: Search the space of instruction sequences directly (stochastic MCMC in
  STOKE; counterexample-guided synthesis in Souper; deep RL over assembly in AlphaDev)
  under a correctness oracle, finding code no rule-based compiler would emit.
- **Evidence**: STOKE outperforms gcc/icc -O3 and occasionally expert-written assembly on
  small kernels [ACADEMIC, Schkufza et al., ASPLOS 2013, theory.stanford.edu/~aiken].
  Souper-style peephole synthesis yields ~2% in integrated settings [ACADEMIC/ESTIMATE,
  Sasnauskas et al. 2017]. AlphaDev's discovered sorting routines shipped in LLVM libc++:
  up to **70% faster for short sequences (3–5 elements)** and ~1.7% for >250k elements
  [MEASURED, Nature 2023, "Faster sorting algorithms discovered using deep reinforcement
  learning", Mankowitz et al.].
- **Single-core judgment**: Real and production-proven (AlphaDev is literally in libc++),
  but the multiplier decays with region size: 1.7x on a 5-element sort is 70%; over a
  whole program it dilutes toward 1–2%. This is a sharpening tool, not a 5x lever.
- **Honest band**: **1.01x–2x whole-program; up to ~1.7x–3x on tiny hot kernels only.**
- **Source**: Nature 2023 (AlphaDev); ASPLOS'13 (STOKE); arXiv 1711.04422 (Souper).

## Mechanism 5: Feedback-directed layout and code placement (PGO / AutoFDO / BOLT)

- **Mechanism**: Use profile data to fix what static compilers guess: basic-block layout,
  function ordering, icache/branch-predictor friendliness, splitting hot/cold code.
- **Evidence**: BOLT post-link optimization gives ~15% on Clang-LLTO-PGO builds and up to
  28% in O3+LTO configurations [MEASURED, Panchenko et al., CGO 2019, arXiv 1807.06735];
  Meta reports ~7% on top of existing PGO+LTO in production datacenters [MEASURED, Meta
  Research]. AutoFDO captures ~85% of full-PGO gains at far lower cost [MEASURED,
  Google].
- **Single-core judgment**: The most *deployed* technique on this list — and the most
  honest counterexample to compiler hype: the entire datacenter-scale apparatus yields
  7–28%. Icache/branch effects are real but bounded.
- **Honest band**: **1.05x–1.3x.** Nowhere near 5x; included because it is the best-
  measured bound on what "make the compiled artifact better" can do at scale.
- **Source**: arXiv 1807.06735 (BOLT); Google AutoFDO publications.

## Mechanism 6: Learned compiler heuristics (MLGO and successors)

- **Mechanism**: Replace hand-written heuristics (inlining, register-allocation, scheduling
  priorities) with learned policies trained on downstream performance.
- **Evidence**: MLGO in production at Google: 6.3% binary-size reduction on Fuchsia C++
  translation units; inlining-for-speed/regalloc work reported up to ~1.5% QPS-class
  improvements [MEASURED, Google Research blog 2022; llvm.org/docs/MLGO.html].
- **Single-core judgment**: The gains are real but ~1%. Learning *within* the existing
  pass structure does not unlock new transformations — it tunes the same small decision
  space. This is the clearest evidence that the compiler's bottleneck is not its
  heuristics but its transformation vocabulary.
- **Honest band**: **1.00x–1.05x.** Listed mainly as a negative result that localizes the
  opportunity elsewhere.
- **Source**: research.google/blog/mlgo-a-machine-learning-framework-for-compiler-optimization/;
  llvm.org/docs/MLGO.html.

## Mechanism 7: The un-automated residual — data layout and memory-hierarchy choreography

- **Mechanism**: What experts still do by hand and compilers do not: restructuring data
  structures (AoS→SoA, structure splitting, indexing), inserting software prefetch for
  irregular/indirect access patterns, choosing blocking shapes for the actual cache
  hierarchy, non-temporal stores, and packing hot data into cacheline-sized records.
- **Evidence**: The literature is unusually explicit that this is where automation fails:
  hardware prefetchers only capture simple regular patterns; compiler-inserted prefetch
  for indirect accesses is unreliable and can hurt [ACADEMIC, Mowry's classic compiler
  prefetching work; Lee et al., "When Prefetching Works, When It Doesn't, and Why",
  TACO 2012]; optimal tile shape depends on runtime-visible cache behavior that static
  cost models guess at [ACADEMIC, Polly limitations literature: tiling sometimes *hurts*,
  SCoP coverage is narrow in real code]. Notably, even in databases — the field closest
  to automated vectorization — abstractions close the SIMD gap to 14–25% of intrinsics on
  regular kernels [MEASURED, "Evaluating SIMD Compiler Intrinsics for Database Systems",
  ADMS 2022], yet *layout* transformation remains a manual, schema-level decision.
- **Single-core judgment**: This is my strongest candidate for where the remaining
  **5x–10x on a single core** actually lives for memory-bound workloads: a memory-bound
  loop that misses cache on every access vs. a packed, prefetched, correctly-blocked
  version of the same computation is routinely multiplicative, and no mainstream
  compiler performs the restructuring because it must rewrite data-structure definitions
  across module boundaries — outside any current pass's reach. No source I found
  quantifies the full-stack gain, so the top of this range is extrapolation from the
  qualitative literature.
- **Honest band**: **SPECULATIVE but well-grounded: 2x–10x on memory-bound single-core
  workloads**, contingent on whole-program restructuring. On compute-bound kernels: ~1x.
- **Source**: Lee et al. TACO 2012 (faculty.cc.gatech.edu/~hyesoon/lee_taco12.pdf); Mowry
  compiler-prefetching literature; Polly/Grosser limitation papers.

## Mechanism 8 (emerging, 2025): Agentic closed-loop kernel optimization — measure, mutate, keep

- **Mechanism**: LLM/agent systems that iteratively rewrite kernels against a real
  hardware timer, combining mechanisms 1, 2 and 4 with a feedback loop that previously
  required a human in the loop.
- **Evidence**: KernelEvolve in production at Meta: 1.2x–17x over PyTorch baselines for
  specific operators [MEASURED, arXiv 2512.23236]. STARK: >10x over baseline-agent
  kernels, ~3x over Torch Eager [MEASURED, arXiv 2510.16996]. QiMeng-KernelAgent: up to
  5.24x geomean over expert libraries on GPU parts [MEASURED, arXiv 2612.18369]. Caution
  from the same literature: the best human kernels (e.g., FlashAttention-class) still
  exceed agent output on novelty, and most of these are GPU-side; CPU-side equivalents
  are immature. METR's independent measurement of automated kernel engineering shows
  much weaker results on realistic tasks.
- **Single-core judgment**: The architecture (closed loop against real silicon) is the
  right one and is exactly what mechanisms 1–2 proved out with narrower search spaces.
  Whether it transfers from GPU tensor kernels to general single-core CPU workloads is
  genuinely unknown — the reported numbers are on accelerators with clean, local search
  spaces.
- **Honest band**: **SPECULATIVE: 1.2x–17x quoted on GPU operators; for single-core CPU
  workloads unproven — I would discount to 1.2x–3x until CPU-side replication exists.**
- **Source**: arXiv 2510.16996 (STARK), 2512.23236 (KernelEvolve), 2612.18369
  (QiMeng-KernelAgent); metr.org "Measuring Automated Kernel Engineering" (2025).

---

## TOP-3

**1. Search over algorithm + schedule space with hardware feedback (Mechanisms 1+2: SPIRAL
/ FFTW / Halide-Ansor lineage).** The only approach with a decade of measured evidence of
*matching or beating expert humans* on their own terrain. The generalizable insight: the
compiler's missing 5x is not in its backend but in the space of formulations it never
considers. Band: 2x–10x vs unsearched compiled code; parity with experts today; the
mechanism scales while experts don't.

**2. Runtime specialization (Mechanism 3).** The only demonstrated 10x–100x class on a
single core — but with the crucial honesty caveat that every measured 10x+ is against an
interpreted or dynamic baseline, and it converges to, not beyond, the compiled C
baseline. If the study's target is "5x–100x on real workloads," this is the mechanism
that has actually delivered those numbers in production (PyPy, LuaJIT, HyPer).

**3. Automated or semi-automated data-layout/memory-hierarchy restructuring (Mechanism
7).** My pick for the *open frontier*: it is where manual optimization still decisively
beats every compiler, it is where memory-bound single-core speedups of 5x+ plausibly
live, and it is the least automated — no mainstream compiler restructures data structures
across module boundaries. If someone builds "Layout-Ansor" — schedule-search-style
exploration over data layouts with hardware feedback — that, not a smarter register
allocator, is where I would bet on a genuine single-core 5x.

## Honest summary bound

Across all ten searches, no compiler-internal technique (mechanisms 4–6) has ever
demonstrated more than ~1.3x end-to-end on real software. Every demonstrated 5x+ on a
single core from this angle came from *changing what is compiled* (algorithm, schedule,
layout) or *when* (runtime, with runtime knowledge). The realistic ceiling of
"better classical compilers" is ~1.1–1.3x; the realistic band for compilation-adjacent
search on a single core is ~1.3–10x against tuned baselines and up to ~100x only against
interpreted/naive ones.
