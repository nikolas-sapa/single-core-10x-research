# F11A — Auto-Discovery: ML-Guided Optimization 2023–26 (Specialist A)

Lane: learned cost models for scheduling/selection, neural superoptimization,
bandit autotuning, compiler-as-agent systems, predicted-ILP models.
Mandate: discoveries MISSED by phases 2–4; production vs papers separated;
real wins only. Method: 10 web searches (2 rate-limit failures), bidirectional
citation checks on the four strongest hits, 2 unverifiable threads dropped.

## 0. Catalogue check (what was already covered — not re-logged)

Phase 2–4 already catalogued: PGO/LTO/BOLT/Propeller-class, AutoFDO (10.5%),
superoptimization (classical/STOKE-frame), e-graphs, auto-vectorization,
polyhedral/Polly, learned *indexes* (PGM/ALEX, error-bounded lookup), JIT
specialization. **Nothing in the DB covers ML-guided compiler heuristics
(MLGO), neural/LLM superoptimizers, bandit/RL autotuning, compiler-as-agent
systems, or learned throughput/ILP cost models.** All entries below are new.

**Headline verdict for the campaign:** ML-guided optimization in 2023–26 is a
**polish layer (~1–9% over tuned baselines) in production and in most papers** —
it is NOT a 10× mechanism. Its two genuinely valuable roles for this campaign
are: (a) **automated search over the composition space** the campaign currently
walks by hand (ComPilot/WarmTuner-class), and (b) **learned cost models as cheap
surrogates for kperf/PMU measurement** inside the BatchedDependentLoad pass and
EV-2 accounting (GranLte-class). One outlier class — LLM assembly
superoptimization — reports ~1.46× end-to-end vs gcc -O3 and is falsifiable in a
day on campaign kernels.

---

## 1. T1-relevant discoveries (specific workload, hot loops)

### 1.1 LLM assembly superoptimization crossed the end-to-end-runtime line
**SuperCoder** (arXiv:2505.11480, COLM 2026; authors-measured):
- Fine-tuned Qwen2.5-Coder-7B + RL: **95.0% correctness, 1.46× avg speedup
  over gcc -O3** on assembly programs (end-to-end runtime, not instruction
  count) [ACADEMIC, authors-measured].
- Zero-shot frontier baseline: Claude-opus-4 reaches **1.43× at only 51.5%
  correctness** — the raw capability is already there without training.
- Baseline: starts FROM gcc -O3 output and improves it — the same "post--O3"
  positioning as BOLT, but at instruction-selection/dependency level.

- **Mechanism:** LLM proposes rewrite of an optimized basic block/loop;
  input–output test cases gate correctness; RL reward = measured speedup ×
  correctness. This is exactly STOKE's search problem with a learned proposal
  distribution replacing MCMC.
- **Why missed:** phase 2–4 catalogued superoptimization in its pre-2023 frame
  (STOKE = too slow, toy workloads, exponential search). The LLM lineage
  collapsed search cost so hard that per-loop optimization inside a build is
  now plausible; nobody re-checked the assumption.
- **Strongest evidence:** 1.46×/95% averaged across a benchmark suite vs a
  tuned compiler — not a cherry-picked demo. Corroborated by independent
  zero-shot frontier-model results (1.43×) — the effect doesn't depend on the
  authors' model.
- **Single-core compliance:** perfect — it optimizes scalar sequential
  assembly; no parallelism involved.
- **Cheap falsifier (1 day):** take the campaign's e2f / hash-join inner loops
  at clang -O3, run a frontier model with SuperCoder's harness recipe
  (test-case gating + D8 paired A/B/Welch measurement), measure. If geomean
  gain < 5% on these kernels, the class is dead for T1 and stays logged as
  negative.
- **Caveat:** 95% ≠ 100% correctness — needs a verification wrapper (differential
  testing vs -O3 output) before it can enter a portfolio; that cost is exactly
  what the "verify" half of filter-then-verify handles.
- **Dropped thread:** "Vine"/eBPF LLM superoptimizer lineage — couldn't verify
  primary numbers within search budget; left out per drop-unverifiable rule.

### 1.2 Compiler-LLM agent schedule search (the automated composition searcher)
**ComPilot / "Agentic Auto-Scheduling"** (PACT 2025, arXiv:2511.00592,
peer-reviewed): LLM agent proposes loop-schedule transformations (tiling,
interchange, unroll, vectorization pragmas), compiler executes and feeds
measured results back, agent iterates.
- **2.66× geomean single-run / 3.54× best-of-5 vs original code; 2.94× vs
  Pluto polyhedral** on PolyBench [ACADEMIC, authors-measured]; some kernels
  >100× on catastrophic original schedules.
- Corroborated by **o4-llvm** (github.com/Marckheil/o4-llvm): an LLM agent
  tuning LLVM pass pipelines with measurement discipline explicitly "strict
  enough to tell real wins from noise" reports **1.24× / 1.17× on PolyBench on
  Apple M2** [ACADEMIC/indie, small-scale]. Same measurement philosophy as the
  campaign's D8 harness.

- **Mechanism:** treats optimization choice selection as a closed-loop search
  with real measurements as the oracle — i.e., automation of exactly the
  "compose under the three composition laws and re-measure after every step"
  procedure Phase 4 §4 mandates.
- **Why missed:** D4's compiler lane was LLVM-pass-ordering centric;
  loop-schedule agents live in the HPC/PACT literature and never entered the
  campaign's citation graph.
- **Strongest evidence:** peer-reviewed PACT 2025 venue + independent small
  replication (o4-llvm) + wins over a strong non-LLM baseline (Pluto), not
  just vs unoptimized code.
- **Single-core compliance:** good — loop schedules, no parallel execution
  claimed; measurement targets single-core speedup.
- **Caveats:** (a) headline 2.66× is vs ORIGINAL code, not vs -O3 — the vs
  -O3-relevant number is the Pluto comparison; (b) PolyBench is
  memory-bound-loop territory where the campaign's ρ-cycle self-cache trap
  applies — retro-audit needed before trusting absolute ratios; (c) wins may
  overlap the campaign's layout/batch levers → saturation law caps composition.
- **Cheap falsifier (1 day):** hand-run a ComPilot-style feedback loop on the
  W2 hash-join; key question is whether agent-discovered schedules compose
  additively with measured layout (predict: no, per the saturation law — which
  would itself be a valuable confirmation).

### 1.3 Offline-to-online warm-started autotuning collapses tuning time
**Compiler-R1** (NeurIPS 2025): agentic RL compiler autotuning — matches
OpenTuner/GA/CompTuner quality at **26 s vs 200 s per program** (~8× less
tuning compute). **WarmTuner** (arXiv:2607.25831): offline-to-online RL gives
program-specific warm starts; **1.732× avg over GCC -O3** (PolyBench,
authors-measured) [ACADEMIC]. HHOTuner (ICPP 2025): metaheuristic tuner, 1.85×
faster tuning than OpenTuner [ACADEMIC].
- **Mechanism:** transfer of tuning experience across programs makes
  per-program, per-build autotuning cheap enough to run inside a normal build —
  the OpenTuner-era objection ("200 s per program") is obsolete.
- **Why missed:** autotuning entered the pre-2023 catalogue as OpenTuner-class
  (2014) and was archived; the 2025 offline-to-online warm-start shift and the
  8× tuning-cost collapse were never re-examined.
- **Strongest evidence:** NeurIPS 2025 peer review for Compiler-R1; WarmTuner's
  1.73× is authors-measured vs a tuned baseline and needs independent
  replication (largest unreplicated number in this report).
- **Single-core compliance:** yes; tuning objective is single-thread runtime.
- **Campaign use (higher value than its raw ×):** bandit/RL tuning is the
  natural engine for the campaign's OWN composition search (layout × batch ×
  SIMD × prefetch × heap-layout configs) — replaces hand-derived max() rules
  with measured search that automatically enforces the saturation law.
- **Cheap falsifier (½ day):** run Compiler-R1's recipe (or plain UCB1 bandit)
  over the campaign's 5-lever config space on W2; verify it finds the 5.46×
  measured composition without human guidance.
- **T1/T2 note:** WarmTuner's 1.73× belongs to T1-class loop kernels; expect
  heavy overlap with layout/batch levers (saturation law).

---

## 2. T2-relevant discoveries (representative suite)

### 2.1 MLGO: the production ceiling of learned compiler heuristics is ~1.5%
**MLGO** (Google, shipped in LLVM mainline; hooks for inlining + register
allocation since ~LLVM 16/17; RFC 2024–25 adds IR2Vec embeddings to the MLGO
inliner):
- Inlining-for-size: **6.3% size reduction on Fuchsia C++ TUs; up to ~7% vs
  -Oz** [PRODUCTION, MEASURED].
- RL register allocation: **up to +1.5% QPS on large-scale datacenter
  workloads, sustained over months** [PRODUCTION, MEASURED].
- IR2Vec-enhanced inliner: further ~3.8–4.2% size [ACADEMIC, pre-production].

- **Mechanism:** "policy proposes, verifier enforces" — learned model decides
  spill/inline choices, classical allocator/verifier guarantees correctness.
- **Why missed:** the campaign priced the PGO line as a ceiling (AutoFDO 10.5%)
  but never examined the ML-heuristic layer above it; MLGO is the only
  ML-for-codegen system shipped in a mainstream compiler and its runtime number
  is the honest production bound.
- **Single-core compliance:** yes — codegen-level, sequential code.
- **Assessment (logged as a NEGATIVE datapoint):** the entire
  ML-guided-heuristic production effort delivers ~1.5% QPS / ~7% size. Learned
  *heuristics* are polish, not mechanisms. For T2's remaining 1.4–2× gap this
  contributes ≈ nothing; it does confirm that no free ~10% is lying around in
  LLVM's heuristic choices. Do not spend campaign time here beyond the
  one-line falsifier: build with MLGO regalloc model on a kernel and measure
  (expect ≈1.0–1.02×).

### 2.2 RL pass ordering: a real but ~9% class
Cluster: **AutoPhase** (up to 35% on subsets), **MA-HRL** (+8.7% avg over clang
-O3, 41.2% dynamic-instruction reduction vs -O0), **IRCompass** (arXiv:2612.32574,
**1.091×/1.085× geomean over -O3** on x86-64/ARM64 across 70 programs),
**MileStone** (arXiv:2605.23435, up to 1.51× on selected kernels) [ACADEMIC,
authors-measured, mixed rigor].
- **Mechanism:** search/tune the pass-sequence space per program family;
  hierarchical agents + IR reanalysis (IRCompass).
- **Why missed:** same as MLGO — the "compiler heuristic" layer was assumed
  exhausted; 2024–26 work shows a consistent ~9% geomean is extractable from
  pass-ordering alone.
- **Assessment:** consistent ~1.09× geomean, but several papers lack D8-grade
  statistics (medians, no paired testing — the exact failure mode D8 bans).
  Sub-1.3× claims need paired A/B + Welch before belief. Not a 10× lever; log
  as a T2 polish component with a mandatory re-measurement gate.
- **Cheap falsifier (1 day):** reproduce IRCompass's best sequence on 3
  campaign kernels under the D8 harness.

### 2.3 Learned IR-level throughput cost models (predicted-ILP surrogates)
**Ithemal → Granite → GranLte** lineage; plus **ML-driven hardware cost model
for MLIR** (ICLR 2023, arXiv:2302.11405) [ACADEMIC]:
- GNN predicts basic-block **throughput from LLVM IR without lowering to
  x86**; Ithemal already achieved <½ the error of llvm-mca; GranLte lifts the
  idea to IR level (portable across ISAs); the MLIR variant predicts
  latency/utilization/register pressure from dataflow graphs.
- **Mechanism:** learned surrogate replaces analytical/PMU measurement for
  "is this basic block latency-bound or throughput-bound" queries inside a
  compiler pass.
- **Why missed:** phase 3's cost tables were about incremental-computation
  bookkeeping, not learned performance models; the campaign's EV-2 plan assumes
  measurement (kperf) is the only ground truth — a validated surrogate would
  make the BatchedDependentLoad pass's cost model cheap and automatable.
- **Strongest evidence:** Ithemal's llvm-mca comparison is well-replicated;
  GranLte is newer/less replicated [ACADEMIC + SIMULATED territory].
- **Single-core compliance:** yes — these models predict single-core
  sequential throughput by construction.
- **Campaign use:** candidate cost model for the BatchedDependentLoad pass —
  decide where to batch dependent loads using predicted-MLP instead of
  per-block PMU runs.
- **Cheap falsifier (1–2 days):** run pretrained Granite/GranLte on the
  campaign's kernels; compare predicted vs kperf-measured throughput on the
  same blocks. If Spearman ρ > 0.8 vs measured, adopt as the pass's cost
  oracle; else log negative.

---

## 3. T3-relevant discoveries (legacy binaries)

### 3.1 LLM superoptimizer as post-link optimizer on disassembly [SPECULATIVE]
SuperCoder operates on assembly text; a legacy binary's hot loops can be
disassembled, optimized by the same recipe, patched back. This is the only
2023–26 ML technique plausibly applicable to T3 without source.
- **Why speculative:** correctness (95% test-passing), relocation/re-entry
  hazards, no published binary-level pipeline; nobody has measured it.
- **Cheap falsifier (1 day):** pick one stripped legacy binary's hottest inner
  loop (e.g., the campaign's T3 exemplars), run the SuperCoder recipe on its
  disassembly, patch, A/B under D8. Even one clean win re-rates the T3 ceiling
  (~3.5–4.5×) upward at the margin.
- **Alternative T3 note:** MLGO/RL pass-ordering require recompilation →
  NOT T3-eligible; this is the only lane-A entry that is.

### 3.2 Rejected for T3
Bandit autotuning (needs rebuild), ComPilot (source-level loop transforms),
MLGO (needs recompile with LLVM hooks). No change to Phase 4's T3 ceiling from
lane A beyond 3.1.

---

## 4. Dropped / out-of-scope threads (integrity log)

- **Supersonic (ML instruction selection, attributed to ETH Zurich)** — could
  not verify existence/venue/numbers in 2 searches; dropped as unverifiable.
- **"Up to 3× over -O3" RL pass-ordering claims** (IJAM 2025, low-venue,
  methodology unclear) — dropped as unverifiable/low-credibility.
- **NVIDIA AVO20 / cuDNN-beating agents, >100× outlier schedules** — GPU or
  broken-baseline artifacts; outside single-core scope.
- **AutoPhase's "35%"** — subset cherry-pick vs -O3 on unnormalized harness;
  kept only as cluster context in 2.2, not as a claim.
- **Vine/eBPF LLM superoptimization follow-ups** — search budget exhausted
  before primary verification; noted in 1.1 as dropped.

## 5. Staged novelty entries (for NOVELTY_DB merge — NOT edited into DB)

1. **LLM-assembly-superoptimization class** (SuperCoder, COLM'26): 1.46×/95%
   vs gcc -O3 end-to-end; STOKE search with learned proposals. T1. Status:
   ACADEMIC/authors-measured; falsifier = campaign-kernel rerun, 1 day.
2. **Compiler-LLM agent schedule search** (ComPilot, PACT'25; o4-llvm): closed
   loop over schedule/pass space with real measurement as oracle; 2.94× vs
   Pluto; automates Phase 4's composition-search mandate. T1/T2. Falsifier: W2
   rerun + saturation-law composition test, 1 day.
3. **Warm-started agentic autotuning** (Compiler-R1 NeurIPS'25, WarmTuner,
   HHOTuner ICPP'25): 8× tuning-time collapse makes per-build autotuning
   viable; 1.73× over GCC -O3 (unreplicated). T1/T2; also engine for the
   campaign's own config search. Falsifier: bandit over 5-lever space, ½ day.
4. **MLGO production bound** (NEGATIVE datapoint): learned heuristics ceiling
   = +1.5% QPS / 6–7% size in LLVM mainline production. Closes the
   "free heuristic gains" question for T2.
5. **RL pass-ordering class** (IRCompass, MA-HRL, MileStone): ~1.09× geomean
   over -O3, recompile-only, statistics below D8 bar in most papers. T2 polish.
6. **Learned IR throughput cost models** (Ithemal/Granite/GranLte; MLIR cost
   model ICLR'23): GNN basic-block throughput prediction without lowering;
   candidate cost oracle for BatchedDependentLoad + EV-2 surrogate. T1/T2
   tooling. Falsifier: ρ vs kperf, 1–2 days.
7. **Post-link LLM superoptimization on disassembly** [SPECULATIVE]: T3-only
   lane-A lever; falsifier = one patched hot loop, 1 day.

---

## Top-3 for the synthesizer

1. **ComPilot (PACT'25) + o4-llvm: the automated composition searcher.** The
   campaign's #2 ranked next step (BatchedDependentLoad) and its composition
   mandate (§4: "compose measured techniques under the three laws with
   re-measurement after every step") now have a published, peer-reviewed
   automation pattern with 2.94×-vs-Pluto evidence — and its wins must be
   tested against the saturation law, which predicts overlap with layout/batch.
   Highest leverage because it attacks the campaign's own process cost.
2. **SuperCoder-class LLM superoptimization (1.46×/95% vs gcc -O3):** the first
   end-to-end-runtime neural-superoptimization result over a tuned compiler;
   1-day falsifier on campaign kernels decides whether the "superoptimization
   = toy" catalogued assumption stays dead or gets reversed.
3. **GranLte-class learned throughput cost models as the BatchedDependentLoad
   pass's oracle** — a validated IR-level surrogate (Ithemal precedent: <½
   llvm-mca error) makes the campaign's highest-value compiler contribution
   automatable without per-block PMU measurement; 1–2 day falsifier via
   Spearman ρ against kperf.

And one negative to carry into T2 math: **MLGO's +1.5% production QPS** is the
measured ceiling of learned compiler heuristics — the ML layer buys polish, not
mechanisms; the lane's value is automation and surrogates.
