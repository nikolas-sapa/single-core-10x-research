# E3.0b — TIME-WEIGHTED dataflow-coverage census [MEASURED]

**Date:** 2027-01-01. **Runner:** e-e30b (Phase 6). Extends
`phase6/e30_census.md` (loop-COUNT census) with sampled time weights.
**Toolchain:** Polygeist `cgeist` (pinned build, p5build/psrc-build) for loop
classes; macOS `/usr/bin/sample` (1 ms interval, leaf-frame "top of stack"
attribution, no root) for time. **Raw:** `experiments/e30_census/e30b_*.txt/json/mlir`;
**join script:** `experiments/e30_census/e30b_join.py`.

## Question

The count census found **85.6% of PolyBench loops AFFINE_DFG-extractable**.
Counting loops is not counting time: what fraction of real single-core TIME
on runnable programs sits in extractable loops vs serial/gather/probe loops?
Does time-weighting invert the 86% headline?

## Method

1. **Programs** (self-contained, single-core, known loops — repo's own):
   - **e30b_lite** — `experiments/e30_lite/kernels.c` + new driver
     (`e30b_driver.c`): k1 serial chase, k2 batch-32 chase, k3 dense
     masked-sum reduction, k4 hash probe. Sampled as 4 separate single-kernel
     runs (4 s each, ~2.2–3.4k samples per run).
   - **e30b_chase64** — `benchmarks/chase_variants.c` with `HOPS` 2^20→2^26
     (only change) so the run outlives the sample window, `-fno-inline` so
     chase variants stay distinct symbols. 6 s window of ~8 s run.
   - **c1_ladder** — `benchmarks/c1_ladder.c` (KV linear-probe store + BFS,
     5-arm ladder), sampled 6 s of a reps=20 (~26 s) run; arms run warm+cold
     in sequence, sample is a cross-section.
2. **Loop classes** per hot function: cgeist raise (`--raise-scf-to-affine`)
   + `wd_census.py` per-function census, exactly the E3.0 tooling.
3. **Join:** leaf-frame sample counts per function → that function's
   dominant-time loop class.

### Two extractability levels (the refinement E3.0b adds)

- **L0 (census criterion):** `affine.for`, no `iter_args`.
- **L1 (refined):** L0 **and** every load address affine in the induction
  variables. Sampling surfaced a blind spot in L0: **k2_batch and
  chase_batch's issue loop raise to `affine.for` with no `iter_args` but
  contain `affine.load → index_cast → memref.load` — an indirect,
  data-dependent address (plus a store→load carried across iterations).
  Serial-by-memory, invisible to the iter_args test.**
- **RELAXED:** credits scalar reductions (k3_sum, c1_ladder scrub) whose load
  streams are extractable but whose accumulator is a carried chain
  (reassociation-free DFG would need a reduction tree — SIMD compilers do
  exactly this, hence "relaxed").

## Results

Per-program time-weighted extractable fraction (leaf-frame samples):

| program (run) | samples | hot functions (samples) | L0 % | L1 % | RELAXED % |
|---|---|---|---|---|---|
| e30b_lite k1 (serial chase) | 2179 | k1_chase (2179) | 0 | 0 | 0 |
| e30b_lite k2 (batch-32 chase) | 3446 | k2_batch (3446) | **100** | **0** | **100** |
| e30b_lite k3 (dense sum) | 2921 | k3_sum (2921) | 0 | 0 | 100 |
| e30b_lite k4 (hash probe) | 2670 | k4_probe (2670) | 0 | 0 | 0 |
| e30b_chase64 (chase variants) | 5067 | chase_kchains 4074, chase_batch 591(+395 via memmove), chase_dep 7 | 7.8 | 0 | 7.8 |
| c1_ladder (KV+BFS ladder) | 5075 | bfs_a/a2 1976, kv_* 1973, bfs_b/c/d 905, main 221 | 0 | 0 | 4.4 |

**Combined, 21,358 samples: L0 = 17.98%, L1 = 0.0%, RELAXED = 32.7%.**

Class mix of all sampled time (L0 view → L1 view):

| class | L0 share | L1 share |
|---|---|---|
| AFFINE_DFG (extractable) | 17.98% | **0.0%** |
| AFFINE_GATHER (indirect address, no iter_args) | — | 17.98% |
| AFFINE_CARRIED (iter_args) | 46.79% | 46.79% |
| SCF_FOR_CARRIED (dynamic bounds + carried state) | 4.24% | 4.24% |
| WHILE (data-dependent exit) | 30.99% | 30.99% |
| (RELAXED: reductions, overlap of carried) | — | 14.71% |

### Count vs time, per program

| program | DFG share by LOOP COUNT | DFG share by TIME (L0) |
|---|---|---|
| e30b_lite kernels (k1–k4) | 3/6 = 50% (matches e30_census.md) | 25% of runs (1 of 4 kernels); L1: 0% |
| e30b_chase64 kernel fns | 3/8 = 37.5% | 7.8%; L1: 0% |
| c1_ladder hot fns | 1/38 ≈ 2.6% | 0% |
| PolyBench (count census only) | **85.6%** | not measured (no runnable profile; E3.0 limitation) |

## Does time-weighting invert the 86% headline?

**Yes — decisively.** The 85.6% is a property of loop *counts* in a dense
numeric corpus. On every runnable program we could profile locally, time in
L0-extractable loops is 0–25% (combined 18.0%), and under the refined L1
criterion — which the k2_batch/chase_batch evidence shows is the *correct*
criterion even statically — it is **0%**. The time lives in serial carried
chains (47%), data-dependent-exit probes (31%), and indirect-address gather
loops (18%) — few loops each, all of the time. This confirms and sharpens
E3.0's interpretation #1: pointer/irregular code inverts the census; the
serial residue is few loops but all the time.

Two additional findings the profile forced:

1. **The iter_args criterion overstates extractability even in affine
   shells.** k2_batch — E2b's best latency-hiding variant — classifies
   AFFINE_DFG but is a gather with store→load carry; its 100% L0 vs 0% L1
   split is the cleanest single demonstration. Any E3.1 ILP analysis must
   use L1 (affine-access check), not L0.
2. **Compiler-vectorized gathers masquerade as library time.** chase_batch's
   issue loop is emitted as `_platform_memmove` (395 samples); call-graph
   attribution recovers it. Naive leaf-only joins would misclassify ~8% of
   that program's time as "non-program".

## Honest limits (load-bearing)

- **Sampling resolution:** 1 ms interval, 4–6 s windows, 2.2k–5.1k leaf
  samples per program; sub-threshold entries (sample tool collapses <5) are
  <0.5% per run. Windows are cross-sections of longer runs (c1_ladder: 6 s
  of ~26 s); per-function attribution is unaffected, absolute arm shares are
  not full-run totals.
- **Mapping precision is function-level, not loop-level.** A function mixing
  classes attributes all its samples to its dominant-time loop (recorded in
  the join table; the one material case, chase_batch's issue/use split
  395/591, was recovered from the call graph's child frames).
- **c1_ladder census used the NEON-free #else paths** (cgeist cannot raise
  `arm_neon.h`); the SIMD arms' hot loops are the same probe/chase shapes
  vectorized (kv_a2, bfs_a2 verified by source inspection). Vector compare
  does not change the loop class of a data-dependent-exit probe.
- **cgeist fragility (reproduced):** full-file raises of chase_variants and
  c1_ladder crash (SIGSEGV/SIGTRAP in MLIRASTConsumer, same issue as E3.0's
  polybench.h note). Worked around by raising de-static'd function groups —
  cgeist silently emits an EMPTY module for unreferenced `static` functions;
  every classification above is from a successful raise, cross-checked
  against source.
- **Program selection is repo-local and pointer-heavy by construction** (this
  is a single-core latency/pointer research repo). The dense counterexample
  (k3) is present and behaves as predicted: its time is reduction-carried,
  SIMD-recoverable. A PolyBench-profiled time census remains open (would need
  the corpus built and run on this host; queued).
- **Extractable ≠ faster:** unchanged from E3.0. Even where L1 graphs exist,
  DiAG/CG-OoO bound the payoff near ~1.0–1.5×.

## Verdict

E3.0b [MEASURED, time]: **time-weighting inverts the 86% headline — on
runnable programs, pure DFG-extractable time is ~0% (L1) to 18% (L0), while
serial carried/gather/probe loops own 82–100% of samples.** The extraction
machinery's *coverage* is not the constraint (dense graphs exist and are
extracted); the constraint is that real single-core time is not in dense
graphs. This closes the E3.0 limitation flagged as "no profile weighting"
and independently re-confirms: the 10× path is algorithms × representation
(measured 9.27×/10.6×), not on-core dataflow extraction.
