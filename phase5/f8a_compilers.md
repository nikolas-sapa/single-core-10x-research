# Phase 5 — F8 Compilers, Specialist A: Synthesis & Algorithm Substitution

Worker: W1-F8a | Date: 2026-12-27 | Searches: 13 (rate-limit pause mid-sweep)
Inputs read: `phase4/SYNTHESIS.md`, `phase4/NOVELTY_DB.md` (phase5/NOVELTY_DB.md did not
exist at start — entries staged here, §5). Overlap check: grepped
`optimization_techniques/technique_compendium.md`, `compiler.md`, `software.md` — the only
superoptimization line is SW9 ("Souper/STOKE, 5–30% fragments, ACADEMIC"); nothing on
ODeSSy, Hydra, Minotaur, UJOpt, SCRIBE, verified-opt, or eqsat-runtime. No duplicates logged.

**Mission framing:** the Phase 4 verdict was "the BatchedDependentLoad pass is the
highest-leverage compiler contribution; everything in it exists in literature, nobody
composed them." This sweep answers: has *anyone* composed them since — and what else
in the synthesis/algorithm-substitution space did all prior phases miss?

---

## T1/T2/T3 key at a glance

| Thread | Tier | Verdict |
|---|---|---|
| ODeSSy super-analysis (online SMT-proven check removal + guard synthesis) | T2 primary, T3 source-only | **NEW — strongest find** |
| UJOpt: automatic unroll-and-jam for non-vectorizable dependent loops | T2 primary | **NEW — direct successor to the E2f manual transform** |
| Proof-guided optimization (Lean-verified machine code) | T2/T3 | NEW |
| Semantic binary patching via decompile→recompile (SCRIBE) | T3 primary | NEW |
| Souper lineage: Hydra, Minotaur, Iago, SuperCoder | T2 fragments | NEW (mostly incremental; Minotaur ties to D7 law) |
| Equality saturation post-Tensat, 2023–26 runtime | T1/T2 conditional | NEW (question answered; modest) |
| Data-structure auto-selection (profile-guided replacement) | T2/T3 | THIN — logged as negative-leaning |

---

## 1. ODeSSy / "super-analysis" — the missing middle between -O3 and superoptimization [MEASURED]

**What:** Amirali E1380 (first author, GitHub `AmiraliE1380/ODeSSy`), *"Super-Analysis for
Aggressive yet Scalable Compiler Optimization"*, arXiv:2611.17737, Nov 2026. An **online LLVM
pass** that sits between conventional optimization and Souper/STOKE-class
superoptimization: instead of *synthesizing* replacement code, it uses **on-demand SMT
proofs at bounded latency** to (a) prove sanitizer traps and native safety checks
redundant given the program's own guards/contracts/invariants and delete them, and
(b) **guard synthesis** — synthesize cheap invariant checks so a *check-free fast loop
can be cloned* for inputs satisfying the guard (loop versioning by proof, not by profile).

**Numbers (author-reported, not yet campaign-verified):** 3.78× on a Julia GEMM,
4.01× on a Julia LZ77 compressor, 1.44× on a Swift Base64 encoder vs the compiler
baseline; removes more safety checks than Souper in substantially less time —
Souper's fatal compile-time cost is what killed its placement in SW9 (5–30%, ACADEMIC).

**Why missed:** every prior phase catalogued superoptimization as *compile-time,
fragment-scoped, 5–30%* (SW9) and never revisited it; the novelty DB has the
BatchedDependentLoad pass but nothing on **safety-check elimination as a single-core
speedup class**. For pointer-chasing/branchy kernels, bounds/sanitizer/null checks
are exactly the serial-chain overhead the residual wall analysis says is left — this
is a *new serial-chain lever in software*, the same family as the three Phase 4 levers.

**Single-core compliance:** perfect — pure scalar ILP and branch elimination on one
core, no parallelism claimed.

**Cheap falsifier (~1 day):** run the ODeSSy pass on the campaign's W2 hash-join and
e2f probe kernels; measure sink-verified A/B per the EV-1 harness. Prediction: ≥1.2×
on the branchy segments; a null result on our kernels bounds the class honestly.

**Composition note (D7 interaction):** check removal is a *branch/serial* lever, so
it composes multiplicatively with the batch (latency) lever — but it may *raise*
the value of the BatchedDependentLoad pass by unguarding the loads it wants to
reorder. Re-measure after each composition step per the saturation law.

## 2. UJOpt — the automatic successor to the manual E2f transform [MEASURED]

**What:** Thazhuthaveetil & Govindarajan (IISc HPCRL), *"UJOpt: Heuristic Approach for
Applying Unroll-and-Jam Optimization and Loop Order Selection"*, ICS'25 (39th ACM
ICS, DOI 10.1145/3721145.3725778). Automatically decides **when and how to apply
unroll-and-jam + loop-order selection**, specifically targeting innermost loops
that *cannot be vectorized due to dependencies* — i.e., pointer chasing and
dependent-load loops. Evaluated on five such benchmarks; outperforms competing
methods on all five (exact ratios behind the ACM paywall; the public PDF is at
hpcrl.github.io/ICS2025-webpage/program/Proceedings_ICS25/ics25-38.pdf).

**Why missed:** Phase 4's D4 entry cites Pai MICRO'99 unroll-and-jam as a
*component* of the never-built BatchedDependentLoad pass and concludes "nobody
ever composed them." UJOpt **is** a 2025 automatic composition for the
unroll-and-jam half — it changes the "nobody ever" premise and de-risks the
pass: a 2025 peer-reviewed heuristic already fires the transform on the exact
loop shape the campaign's 4.11–4.8× measured transform targets. The BatchedDependentLoad
pass is still open (UJOpt does not batch *dependent indirect loads across
iterations* the way E2f does — it jams unrelated iterations for MLP), but the
"falsifier" is now mostly done by someone else.

**Single-core compliance:** yes — MLP for one core, no threads.

**Cheap falsifier (~1 day):** build UJOpt's heuristic (paper gives the
conditions) into the e2f probe and compare against the manual transform's
4.11×; the delta prices what remains un-automated.

**Adjacent find (one notch weaker):** `llvm-indirect-prefetch` (Saif Raza J.,
GitHub, pass under development) inserts prefetches for indirect accesses
(`table[indices[i]]`) in innermost loops. Per the D7 saturation law
(batch×prefetch ≤1.0×), this is the *cheaper but weaker sibling* of the
batched-load pass — it hides latency without delivering the full MLP window.
Log as: the prefetch flavor of the same target already exists as a tool; use it
as the baseline the batched pass must beat, and as a free partial falsifier.

## 3. Proof-guided optimization: Lean-verified machine-code rewriting [MEASURED]

**What — three independent 2025–26 proof-guided lines:**
- **verified-opt** (ANRGUSC, GitHub `ANRGUSC/verified-opt`): searches for faster
  RV32IM machine code, retaining **only candidates whose exact assembled bytes
  are proven correct in Lean 4** (machine-checked refinement proofs). ACADemIC.
- **Tacit Research** (2026, blog/engineering practice, AI-agent-driven): proof-guided
  rewrites of compiler-optimized machine code, Lean proves assembled-binary
  equivalence; **avg 1.33× across tested programs, including beating hand-written
  cryptographic code** [MEASURED, self-reported, no peer review — treat as signal
  not evidence].
- **kim-em blog, 2026-12-22, "Optimizing C libraries using Lean"**: proved
  specifications + aggressive AI optimization produced a Lean-based DEFLATE
  library **faster than the Rust reference** [ACADEMIC, anecdote-grade].
- Supporting (compile-time, not runtime): Fiat Cryptography's verified
  rewriting engine (arXiv:2205.00862 / J. Automated Reasoning 2024) — 10–1000×
  proof-pipeline speedups; relevant only as proof that verified-rewrite
  engineering at scale is tractable.

**Why missed:** the novelty DB has dual-ISA translation, proof-carrying ideas
implicitly in CompCert-class work, but never *proof-guided optimization as a
speedup search filter* — i.e., use the proof checker as the *correctness
oracle that lets search be aggressive* (the STOKE idea, minus STOKE's
test-suite trust, plus deployability). This matters for the campaign because
it is the safety mechanism that would let an auto-batching pass reorder
*possibly-aliasing* dependent loads: the pass emits, Lean/proof layer disposes.

**Single-core compliance:** yes; targets scalar machine code on one core.

**Cheap falsifier (~1 day):** hand-proof one BatchedDependentLoad-transformed
kernel in Lean/Coq at the LLVM-IR level (memory-model axiomatization of the
E2f probe's address-independence invariant); if the proof is ≥100 lines and
mechanizes in a day, the "proof-guided batching" pipeline is real engineering,
not vapor.

## 4. Semantic binary patching: SCRIBE closes the T3 bridge [ACADEMIC → falsifiable]

**What:** *"SCRIBE: Practical Static Binary Patching via Binary-Aware
Recompilation of Decompiled Code"*, arXiv:2605.02121 (2026). Lifts a stripped
binary to decompiled code, repairs the decompiler's semantic gaps using
data from the original binary, **recompiles at full optimization, and patches
the result back** — practical enough for real binaries. Companion infrastructure:
incremental CFG patching (ASPLOS'21, Meng et al.) keeps rewrite overhead tractable.

**Why missed:** the T3 story (Phase 4 §D4) has BOLT/PreFix (layout-level) and
Dynamo-class DBT-as-optimizer (interpreter-level, 10–25%), but the *middle*
— semantic recompilation that lets you apply **source-level passes** (O3 +
batched dependent loads + ODeSSy) to a legacy binary — was absent. SCRIBE +
PreFix is a pipeline where every stage is now open/published. This directly
attacks the T3 ceiling that Phase 4 revised to ~3.5–4.5×: the compiler
portfolio (currently T2-only) becomes partially available to T3.

**Single-core compliance:** yes; it is an enabling stage, not a speedup itself.

**Cheap falsifier (~2 days):** take the campaign's reference binary, run
SCRIBE-class decompile→recompile with `-O3` and the manual E2f batching on the
hottest kernel, A/B on the same machine. Success criterion: sink-identical
output and ≥1.3× on the targeted kernel. Risk (honest): decompiler semantic
repair on our binaries may fail; that failure itself calibrates the T3 gap.

## 5. Souper lineage 2024–26: Hydra, Minotaur, Iago, SuperCoder [MEASURED, mostly incremental]

- **Hydra** (Regehr group, OOPSLA'24, `users.cs.utah.edu/~regehr/generalization-oopsla24.pdf`):
  generalizes Souper-discovered peephole optimizations via program synthesis;
  generalized rules fire far more often than the raw mined ones. *Fleet effect*:
  one expensive offline synthesis run amortizes across all programs — the
  first credible deployment story for Souper-class tech.
- **Minotaur** (Regehr group, OOPSLA'24, `minotaur-oopsla24.pdf`): **SIMD-targeted
  synthesizing superoptimizer** for LLVM; up to **1.64× on libYUV** [MEASURED,
  author-reported]. Direct tie to D7's layout-unlocks-SIMD law: Minotaur
  synthesizes SIMD *where the vectorization is legal and profitable*, the
  piece auto-vectorizers leave dead. Prediction to test: Minotaur on the
  layout-transformed (contiguous) W2 kernel should find wins the baseline
  build cannot — a second, independent falsifier of the 1.45× interaction
  coefficient.
- **Iago** (Mukherjee, LLVM Developers' Meeting Oct 2025, slides on llvm.org):
  AI-driven superoptimizer positioned as a drop-in Souper replacement. [ACADEMIC,
  talk-grade; no paper numbers found — verify before banking.]
- **SuperCoder** (arXiv:2505.11480, May 2025): LLM+RL assembly superoptimization
  targeting *end-to-end runtime* over compiler-optimized code. [ACADEMIC,
  author-reported; RL-superoptimization correctness story is test-suite-grade —
  the value-prediction trap the compendium already excluded applies here too.]

**Why missed:** SW9 froze Souper/STOKE at "5–30% fragments, ACADEMIC" and
nobody revisited. The genuinely new fact is **Hydra's amortization model**
(offline synthesis → online firing), which changes the economics that made
SW9 marginal, and **Minotaur's SIMD focus**, which is the compiler-side twin
of the campaign's measured layout→SIMD law.

## 6. Equality saturation after Tensat: runtime successes 2023–26 exist, in ML compilers [MEASURED, conditional]

Answers the assignment's explicit question: yes, there are runtime successes
beyond Tensat, but they are **ML/tensor-compiler** successes, not general-purpose:

- **"Mind the Abstraction Gap: Bringing Equality Saturation to Real-World ML
  Compilers"** (PACMPL, 2025, DOI 10.1145/3763062): integrates eqsat into
  production-style ML compilers *without replacing them* (the Tensat mistake),
  preserving operator-level optimizations. [MEASURED per paper; tournament
  numbers in paper.]
- **eqsat MLIR dialect** (arXiv:2505.09363, 2025): e-graphs as a native,
  non-destructive MLIR dialect — eqsat becomes a *persistent* abstraction
  across the whole pipeline rather than a one-off pass (see also "E-Graphs as
  a Persistent Compiler Abstraction", arXiv:2602.16707, 2026).
- **DialEgg** (CGO'25, DOI 10.1145/3696443.3708957): dialect-agnostic MLIR
  optimizer on egglog; runtime improvements shown across dialects.
- **SEER** (CC'24, DOI 10.1145/3620665.3640392): e-graph superoptimization
  explorer for HLS built on MLIR.
- **eqsat + MCTS for tensor graphs** (DOI 10.1145/3656019.3689611): +11%
  ResNeXt-50, +8.5% NASNet-A over strong baselines; separate report of 2.34×
  with saturation capped at 5 iterations.

**Why missed:** the DB logs "e-graphs (compile-time)" only. The 2023–26 delta
is that eqsat moved *inside* the host compiler as a dialect/persistent
abstraction with bounded iteration counts — the overhead objection that
justified the compile-time-only classification is now dated.

**Single-core compliance:** conditional — the measured wins are tensor
kernels; on CPU targets these are single-core kernel speedups, on GPU targets
out of scope. For the campaign: relevant as the **extraction/cost-model layer
for a BatchedDependentLoad search space** (enumerate batched/unrolled variants
as an e-graph, extract under the saturation law's cost model) rather than as
an independent speedup.

**Cheap falsifier (~1 day):** encode the 3–4 E2f batching variants as egglog
rewrites over the e2f probe IR and check the extractor picks the measured-best
variant. If egglog's extraction beats the hand choice, the pass's search
problem is solved with existing tools.

## 7. Data-structure auto-selection: thin, memory-side only [THIN — logged as negative-leaning]

Makor, Leopoldseder et al. (Oracle Labs / Johannes Kepler U.), *"Automated
Profile-Guided Replacement of Data Structures to Reduce Memory Allocation"*,
The Art, Science and Engineering of Programming 2025 / arXiv:2502.20536:
fully-automated profile→replace pipeline for Java collections; up to 26.65%
allocation reduction in peaks, but ~1.6–2.9% average memory — **no speed
story**. The 2024 "MEMORY" compiler-modeling line (GraalVM-adjacent) is the
same family. No successor to Skopje-class *synthesis-based* auto-selection
with runtime wins surfaced 2023–26. **Verdict:** the algorithm-substitution
via data-structure auto-selection thread remains open, and the one live
instance delivers memory, not cycles. Do not spend campaign budget here;
the Phase 4 D5 entry (error-bounded learned lookup) already covers the
profitable corner of this space.

---

## 8. Dropped / unverifiable threads

- **"Iago" runtime numbers** — talk slides only; kept in §5 as a pointer, no numbers banked.
- **Bandit-style binary superoptimizers** — searched; found only unrelated
  BanditRepair (Java runtime patches, arXiv:1603.07631). The remembered
  x86-64 binary-level supervised superoptimizer could not be verified this
  session; dropped per rules.
- **RISC-V "29.57× patching speedup" (AIPR, Applied Sciences 2026)** — that is
  patching-*tooling* throughput, not application speedup; misleading hit, dropped.
- **ODeSSy/SCRIBE/verified-opt numbers** are author-reported; none re-measured
  by this campaign — all carry the standard caveat until EV-1.

## 9. Staged novelty entries (for phase5/NOVELTY_DB.md merge — not committed by this worker)

### F8a (compiler synthesis & algorithm substitution)
- **ODeSSy / super-analysis** (arXiv:2611.17737, 2026): online bounded-SMT LLVM pass; proof-deletes redundant safety checks + synthesizes guards to clone check-free fast loops; author-reported 1.44–4.01× on real apps; new *software* serial-chain lever; falsify on W2/e2f kernels in 1 day.
- **UJOpt** (ICS'25, Thazhuthaveetil & Govindarajan): automatic unroll-and-jam + loop-order selection for dependency-blocked innermost loops; wins on all 5 pointer-chasing-class benchmarks; supersedes Phase 4's "nobody composed them" premise for the unroll-and-jam component; batched-dependent-load pass still open.
- **Proof-guided optimization**: verified-opt (Lean 4 refinement proofs gate RV32IM speedup search); Tacit 1.33× avg incl. crypto [self-reported]; kim-em Lean DEFLATE > Rust [blog]; role in campaign = correctness oracle enabling aggressive load reordering (proof-guided batching).
- **SCRIBE** (arXiv:2605.02121, 2026): decompile→repair→recompile→patch for stripped binaries; with PreFix forms a full T3 pipeline exposing source-level passes (batching, ODeSSy) to legacy binaries; falsifier 2 days.
- **Hydra** (OOPSLA'24): offline-mined Souper results generalized by synthesis, fire fleet-wide — the amortization model that revives SW9.
- **Minotaur** (OOPSLA'24): SIMD synthesizing superoptimizer, ≤1.64× libYUV; compiler-side twin of the measured layout→SIMD law; predicted to find nothing on chained layout (testable prediction of D7).
- **eqsat-in-host-compiler, 2023–26**: eqsat MLIR dialect (arXiv:2505.09363), DialEgg (CGO'25), Mind-the-Abstraction-Gap (PACMPL'25), SEER (CC'24) — runtime successes real but ML-compiler-scoped; reclassify "e-graphs (compile-time)" → "eqsat as persistent in-compiler abstraction; extraction layer for batching search spaces".
- **Negative/thin**: profile-guided data-structure replacement (Programming'25, arXiv:2502.20536) = memory-only, ~2-3% avg; no runtime-successor to Skopje-class synthesis selection; do not re-litigate.
- **llvm-indirect-prefetch** (GitHub, in-progress): tool-level prefetch flavor of the dependent-load target; saturation law predicts ≤1.0× vs batching — use as baseline, not as the pass.

## 10. Top-3 (mandated)

1. **ODeSSy super-analysis** — a new optimization paradigm (proof-gated check
   removal + guard-synthesized loop cloning) that is *online*, measured at
   1.4–4× on real programs, and squarely a single-core serial-chain lever;
   composes with, and de-risks, the BatchedDependentLoad plan. One-day
   falsifier on the campaign's own kernels.
2. **UJOpt (ICS'25)** — the field has already automated the unroll-and-jam
   half of the campaign's flagship manual transform on exactly the
   dependency-blocked loop shape it targets; re-baseline the
   "nobody-ever-composed" claim and steal UJOpt's applicability heuristic
   for the real pass.
3. **SCRIBE + PreFix as the T3 pipeline** — semantic decompile→recompile
   patching finally gives legacy binaries access to the source-level
   compiler portfolio; the revised T3 ceiling (~3.5–4.5×) is now reachable
   by *measured-stage* components end to end.
