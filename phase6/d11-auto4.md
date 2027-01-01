# d11-auto4 — Costing the Champ-5 build (autotuning infrastructure that exists today), the three measurement pitfalls, and the post-2024 learned-compiler-heuristics extension

**Division:** Automated discovery (Phase 6, Division 11)
**Worker:** d11-auto4 (worker 4/6)
**Date:** 2027-01-01
**Repo rule compliance:** no git commands; this file only; all entries STAGED for the phase-6 DB editor; no other file touched.

**Mission:** (a) cost the Champ-5 spec (d11-auto3 §7) against autotuning infrastructure that exists today — OpenTuner, ytopt, ml-suite — and produce an engineering-day estimate for a 50-cell lattice runner on the campaign harnesses; (b) identify the 3 measurement pitfalls (QoS drift, cache-wash between arms, sink elision) with mitigations; (c) extend f11a with learned compiler-heuristic literature 2024–2026 not yet catalogued (MLGOPerf successors, LLM-guided pass ordering), **post-2024 primary sources only**.

**Inputs read (deconfliction sources):**
- `AGENTS.md` (full) — evidence rules, labels, single-core purity
- `FINDINGS_MAP.md` (full)
- `phase4/NOVELTY_DB.md` (full, 87 lines)
- `phase5/NOVELTY_DB.md` — the complete f11a lane-A section (lines ~1660–1960, the section this worker extends) plus grep sweeps for every candidate name below; targeted reads of the measurement-hygiene sections referenced by phase6 entries
- `phase6/NOVELTY_DB.md` — header + NOVELTY LEDGER (lines 1–60), Division 11 wave-1/wave-2 merged sections (D11-1..7, D11B-1..11), the wave-2 merge report, Appendix A (extensions table) and Appendix B (dropped threads), and the C1/C5 measured-harness descriptions (lines ~968–990)
- Sibling collision check: **all three Division-11 siblings read in full** — `d11-auto1.md` (AlphaDev program, two-regime law), `d11-auto2.md` (SPIRAL/FFTW/OSKI/Orio/Ansor, heuristic-space ceiling, D11B-11 patent note), `d11-auto3.md` (Peled/PPF/IPCP/DTAP/Prodigy, D11C-6 negative answer, **the Champ-5 spec itself, §7**). Campaign measurement artifacts: `phase5/x3_pinned_rerun.md` (full), `phase5/r4_redteam.md` (grep), `phase6/c1-comp.md` and `phase6/c5-comp.md` (grep for sink/taskpolicy protocol).

**Method:** 8 successful web searches + 2 rate-limited 429s (paced with a multi-minute backoff doing local deconfliction reads; no hammering) + 8 direct primary-source fetches (arXiv abstract pages ×6 with full-abstract extraction, PyPI JSON for OpenTuner/ytopt packaging status, GitHub API for the OpenTuner repo's activity status). Every staged × number below was verified on its primary arXiv/ACM/publisher page this session, or carries an explicit caveat.

---

## 0. Deconfliction — what I checked and what is catalogued and NOT re-logged

**Verified absent from every catalogue (grep across phase4 + phase5 + phase6 DBs + all Division-11 sibling reports; zero hits for each):**
`ytopt`, `ml-suite`, `MLGOPerf`, `AutoPass`, `IntOpt`, `T-LLM`, `LLM Compiler`, `MLOS`, `PyATF`, `GPTune`, `Cummins`. OpenTuner appears **only as a name-drop** inside f11a's Compiler-R1 entry ("matches OpenTuner/GA/CompTuner quality") and d11-auto2's OSKI entry ("OpenTuner-style search") — never as a priced entry.

**Checked and excluded from staging (already catalogued — do not merge twice):**
- **The Champ-5 spec itself** (d11-auto3 §7): 4-axis lattice (algorithm × layout × SIMD × prefetch), UCB1 champion/challenger, EV-1 judge, kill criteria. My mission is to *cost* it, not re-spec it — Part A prices it and honestly revises d11-auto3's "~2 days implementation" estimate upward.
- **f11a's learned-heuristic catalogue** (the lane I extend): MLGO production bound (+1.5% QPS, NEGATIVE), RL pass ordering (IRCompass 1.09×, MA-HRL, MileStone, AutoPhase), learned cost models (Ithemal/Granite/GranLte, MLIR ICLR'23), agentic autotuning (ComPilot PACT'25, Compiler-R1 NeurIPS'25, WarmTuner 1.732×, HHOTuner, o4-llvm), LLM superoptimization (SuperCoder 1.46×/95%). None re-logged; my extension below adds only systems with **no entry and post-2024 primary sources** (one pre-2024 anchor, MLGOPerf, is logged explicitly as the missing family root with a flag — f11a covered MLGO-for-size but never the performance-objective inliner that all successors cite).
- **Classical empirical-search lineage** (d11-auto2 D11B-1..11: SPIRAL, FFTW, OSKI, Orio, Ansor/Chameleon, the 1.05–1.23× heuristic-space ceiling, STOKE/Souper, stochastic RA, ILP scheduling, the autotuning-patent prior-art note): my Part A *uses* their measured constants (50-iteration convergence, surrogate-vs-oracle rule) but stages no new mechanism.
- **Measurement hygiene already in the DBs:** phase4-D8 scheduler confound (QoS placement unpinned; EV-1 paired A/B + Welch mandated), Kalibera–Jones CIs, the ρ-cycle trap (D7), sink-verification discipline (C1/C5/c5-comp, sink 262628), `taskpolicy -c utility` named confound (c1-comp). My Part A §3 does not re-log these — it **assembles the three Champ-5-specific failure modes** into one priced methodology entry and adds the uncatalogued half (cache-wash between arms, sink elision) plus the external methodology anchors.
- **d11-auto3's dropped "Vulcan"** — precedent followed in my "ml-suite" resolution below (D11D-3).

---

# PART A — Costing Champ-5: infrastructure survey, engineering-days, pitfalls

## A1. The infrastructure that exists today (survey)

**A1.1 — OpenTuner (Ansel, Kamil, Kaeli, Asanović, PACT 2014) [MEASURED, in-paper; primary PDF + PyPI/GitHub verified this session].**
- **Mechanism:** domain-specific autotuning as a framework: the user supplies a configuration representation and a measurement script; OpenTuner supplies an **ensemble of disparate search techniques** (simulated annealing, PSO, differential evolution, multi-armed bandit allocation over the ensemble itself, local search) with techniques dynamically receiving more test budget when they perform well.
- **Evidence:** 7 distinct projects, 16 benchmarks, speedups **up to 2.8× over prior autotuning approaches** with minimal programmer effort (in-paper; the 2.8× is vs *other automatic search*, not vs hand-tuned code — do not read it as a technique gain).
- **Status today:** PyPI `opentuner 0.8.8`, GitHub repo active (pushed within days of this session, 448 stars, not archived) — installable and runnable on macOS/Python 3 with modest friction.
- **Fit to Champ-5:** correct *shape* (techniques + measured objective, no learned model in the judge — consistent with d11-auto2's Layer-2 rule), but Champ-5's pruned space is ~50 cells with ~30 s evaluation cost each; OpenTuner's ensemble machinery amortizes on spaces of 10³–10⁶ configurations (its own GA/PSO population methods assume cheap evaluations and large populations). At 50 cells its overhead buys nothing over a ~100-line UCB1.
- **Verdict:** viable fallback, not the recommendation. Costing below assumes hand-rolled UCB1 with OpenTuner as the +0.5-day option if the space grows past ~200 cells.

**A1.2 — ytopt (Yadav, Larsen, Worst, Fischer et al., ANL; arXiv:2205.09431 2022; CUG 2023 / Concurrency & Computation 2025 as Wu et al., arXiv:2303.16245) [MEASURED, in-paper].**
- **Mechanism:** Bayesian-optimization autotuner: JSON config-space declarations, surrogates = Random Forests (best in their ablations) / Gaussian Process / Extra Trees / GBRT, sequential model-based optimization with batch evaluation. Applied to PolyBench with LLVM Clang/Polly pragma spaces (arXiv:2104.13242) and to energy/EDP objectives at large scale.
- **Evidence:** their own papers; notably *autotuning PolyBench loop-optimization pragmas via BO* is structurally the nearest published neighbor to Champ-5's LLVM-relevant axis — but at pragma/flag granularity, never at representation/algorithm granularity (consistent with d11-auto3's D11C-6 negative answer).
- **Status today:** PyPI `ytopt 0.0.1` — packaging is immature; the framework is HPC-workflow-oriented (balsam/mpi-style launchers) and its evaluation model assumes multi-hour surrogate-driven sweeps, not a 50-cell paired protocol.
- **Verdict:** wrong-sized tool for Champ-5 as specified; right-sized only if the lattice later scales to thousands of cells where BO's sample efficiency pays. Not costed into the critical path.

**A1.3 — "ml-suite" [RESOLUTION — the assignment name does not resolve to an autotuner; boundary note, follows d11-auto3's "Vulcan" precedent].**
- Two searches + one direct repo check: the only project of this name is **Xilinx `ml-suite`** (github.com/Xilinx/ml-suite) — a 2018–2020 FPGA ML *deployment* framework, **now deprecated** (README directs to Vitis AI). It contains no autotuning search, no measured-oracle loop, and no compiler-heuristic machinery. No autotuning system named ml-suite exists on PyPI, GitHub search, or the 2024–26 autotuning survey literature (the "Tuning the Tuner" arXiv:2509.26300 survey and the SIGMOD 2025 autotuning-systems tutorial inventory OpenTuner/ytopt/GPTune/ATF/MLOS — ml-suite is absent from all).
- **Honest statement for the DB:** treat "ml-suite" as a garbled or aspirational name in the assignment (like "Vulcan"→PPF in d11-auto3, "TRAPT"→TRIPS in d9-hist1). If it was meant to denote Xilinx ml-suite, it is out of domain; the actual usable adjacent infrastructure is **Microsoft MLOS** (closed-loop autotuning harness, microsoft/MLOS — benchmarking + optimization loop, useful pattern for the runner design) and **ATF/PyATF** (embedded autotuning DSL, similar size class). Neither changes the costing: all are general wrappers around the same measured-oracle loop Champ-5 hand-rolls in ~100 lines.
- **Do not cite "ml-suite" as autotuning infrastructure in any campaign document.**

## A2. Engineering-days estimate — 50-cell lattice runner on the campaign harnesses

**Grounding (what already exists, from the campaign's own files):**
- Kernel variants: the E2f/E2b/e2d harnesses and the C1/C5 ladders already contain the majority of Champ-5's axis levels in `experiments/benchmarks/` — AoS/CSR forms, NEON/SIMD arms, batch-16/32 forms, prefetch arms (c5-comp's ladder: chain → +CSR 9.27× → +NEON 1.50× → +batch16 1.06× → prefetch negative). The new cell-generation work is the *combinatorial* wiring of these existing arms into one parameterized source, not new kernels.
- Measurement protocol: EV-1 paired A/B + Welch is specified (phase4-D8) and executed in `phase5/raw/x3_chase_variants_pinned.csv` (7 reps, pinned) and c1/c5 (7 reps/arm, order-rotated, taskpolicy-clamped).
- Sink machinery: C5's fail-closed sink accumulator (262628, exits 1 on drift) is the template.
- Search constant: d11-auto2's PACT'00 evidence (near-best within ~50 measured iterations) is what makes a 50-cell budget defensible.

**Bottom-up costing (d11-auto3's "2 days implementation + 1 day runtime" revised honestly):**

| # | Work item | Days | Notes |
|---|---|---|---|
| 1 | Cell generator: one parameterized C source for each kernel family with compile-time axis selection (A: algorithm ≤3, B: layout ≤4, C: SIMD ≤3, D: prefetch/batch ≤3), wired to emit the ~50 pruned cells | 1.5–2.0 | Largest item even with C1/C5 arms to copy: the arms exist as separate programs; merging into one source with a shared sink and per-cell isolation is real work. Cross-family reuse (hash-join → BFS → chase control) is where d11-auto3's estimate breaks |
| 2 | Runner: Python driver — per-cell build, `taskpolicy -c utility` execution, order-rotated paired reps (n≥5, 7 preferred), CSV output in `phase5/raw/` schema | 0.5–1.0 | Schema and protocol exist (x3/c1/c5); it is glue |
| 3 | Pitfall hardening per §A3 (QoS pinning, cache-wash discipline, sink gate with per-build disassembly check) | 0.5–1.0 | Cheap if designed in from item 1; expensive to retrofit |
| 4 | Search policy: UCB1 champion/challenger in ~100 lines; kill criteria + taxonomy-split logging (polish / representation / new-interaction per d11-auto3 §7) | 0.5 | OpenTuner wiring instead: +0.5 day, recommended only if the space exceeds ~200 cells |
| 5 | Statistics: Welch CI + Kalibera–Jones reporting per D8; taxonomy table emission | 0.5 | Script exists in spirit (phase5 r4 audit lineage) |
| 6 | Validation protocol runtime + analysis: cold-start run, C5-seeded run, serial-chase negative control, one extra kernel (BFS) | ~1.0 (mostly machine time; 50 cells × ~30 s ≈ 25 min/search round; 3 rounds + reps) | The 30 s/cell figure: build ~5 s + 7 reps × ~2 arms interleaved × 0.1–1 s per rep at campaign kernel sizes |
| | **Total** | **≈ 5–6 engineering days (band 4–8)** | d11-auto3's §7 "2 days implementation" was the optimistic floor without pitfall hardening and cross-kernel reuse; +2–4 days if run on all three kernels (hash-join, BFS, chase control) sequentially with full taxonomies |

**Cost verdict for the synthesizer:** Champ-5 is a **~1-week, zero-dependency** experiment (Python stdlib + clang + the existing harness). No external framework reduces this materially: OpenTuner saves the 0.5 day of hand-rolled bandit only at scales Champ-5 doesn't reach; ytopt/ml-suite save nothing and add workflow debt. The rate-limiting items are (1) the cell generator and (2) measurement hygiene — which is exactly why the three pitfalls below are priced as their own work item.

## A3. The three measurement pitfalls, with mitigations

**P1 — QoS drift [MEASURED, this campaign].**
- **Mechanism:** on Apple Silicon, thread QoS class controls efficiency-vs-performance core placement and frequency/boost eligibility. An autotuning runner that launches arms sequentially across hours inherits drift from QoS placement, thermal state, and boost decay — the *ranking* between cells can invert without any code change. This is the campaign's own measured failure: the same 4 MiB chase harness recorded **13.8× (batch) unpinned vs 10.59 ± 0.30 pinned** — a ~30% shift on identical code (`phase5/x3_pinned_rerun.md`, finding 2) — and phase4-D8 measured IQR 54% on unpinned latency-bound kernels. A 50-cell search that spans 25+ minutes is exactly the exposure window where a champion flips on scheduler weather rather than on the axis being tuned.
- **Mitigation (costed into item 3):** every rep of every arm under `taskpolicy -c utility` (QoS+affinity clamp, as c1/c5 already run); arms **order-rotated and interleaved**, never block-scheduled; paired A/B against the champion *within the same minute* rather than comparing to a stored number; Welch on the paired deltas; record session thermal state and refuse to extend a session that crosses a wall-clock budget mid-search. External anchor for the general class (environment changes silently corrupting comparisons): Mytkowicz, Diwan, Hauswirth, Sweeney, *Producing Wrong Data Without Doing Anything Obviously Wrong!*, PLDI 2009 [ACADEMIC].

**P2 — Cache-wash between arms [MEASURED mechanism, campaign; discipline ACADEMIC].**
- **Mechanism:** back-to-back arm execution shares LLC state. The previous arm's arena either *pre-warms* the next arm's working set (deflating its miss count and its apparent latency-hiding gain) or *evicts* it (inflating cold-start cost). Champ-5 is maximally exposed because its axis levels change the working set *shape* (AoS vs CSR vs batched scratch arenas change bytes touched per element), so residency state and arm identity are correlated by construction. Two campaign-measured mechanisms compound it: (a) the residency regime flip — the same kernel is L2-resident at 4 MiB (10.6×/batch) vs DRAM-resident at 16 MiB+ (14.8×/batch, pending re-measurement) — meaning the *winner between two cells can depend on wash state alone*; (b) the ρ-cycle trap (phase4-D7): random-mapping chase inputs self-cache after ~√N hops, so a "washed" cache actually *looks* faster on a ρ-tapped input as it re-enters the self-cache phase.
- **Mitigation:** per-rep regeneration of inputs with the **Sattolo single-cycle permutation** (already campaign standard); a *deliberate, timed warmup* that touches exactly the declared working set before the timed region (never rely on the previous arm for warmth); arms interleaved round-robin per rep rather than per block; an explicit **residency assertion** — the runner must log working-set bytes vs the machine's cache levels and refuse a comparison between cells on different sides of an L2 boundary unless the axis intends it (this one check alone prevents the x3-style 30% regime artifact from entering search statistics); EV-2 PMU cross-check of LLC misses for the final two champions when kperf is unblocked. External anchor for the warmup/flush discipline: Georges, Buytaert, Eeckhout, *Statistically Rigorous Java Performance Evaluation*, OOPSLA 2007 [ACADEMIC] — the canonical treatment of warmup, garbage, and iteration-ordering effects in measured-oracle loops.

**P3 — Sink elision [MEASURED provenance, campaign].**
- **Mechanism:** if the compiler cannot observe that a variant's output is consumed, dead-store elimination (DSE) removes the accumulator or output stores — the "optimized" variant is timed on *elided work*, and the runner reports a phantom speedup. Champ-5's generated variants are the worst case: batching and SIMD rewrites create exactly the scratch-buffer, write-once, never-read-again shapes DSE is built to eat, and the *more aggressive the variant*, the more elidable its bookkeeping. The campaign has already been bitten at the sink gate twice during C1 bring-up (both real bugs, fail-closed caught — c1-comp/c5-comp provenance), by humans; an autonomous 50-cell loop multiplies the opportunities for a variant to *legitimately compute less* in a way that silently changes semantics between arms (e.g., a batched form that drops the visit counter — C1's actual bug — would also *win* the timing comparison).
- **Mitigation:** one sink accumulator (FNV-1a/XOR fold over all result bytes) per rep, stored to a `volatile` sink global **and** folded into the process exit code; **byte-identity comparison across every arm of every rep with fail-closed exit** (the C5 discipline: sink 262628 identical in every stage/rep); a one-time per-cell build check that greps the disassembly for the accumulator instruction inside the hot loop (catches elision at compile time, ~5 lines of script); oracle comparison against the original kernel's output for each new *algorithm-axis* cell (A-axis moves change the algorithm, so sink identity alone is insufficient there — the differential-testing rule from d11-auto3 §7 applies). External anchor: DSE is textbook compiler behavior [ACADEMIC]; the campaign's own two fail-closed catches are the [MEASURED] proof the gate is necessary, not decorative.

---

# PART B — f11a extension: learned compiler-heuristic literature, post-2024 primary sources only

**Scope discipline:** every entry below is (a) absent from every catalogue (grep-verified, §0), (b) anchored on a primary source I fetched this session, and (c) post-2024 — with one flagged exception: MLGOPerf itself, which is the family root named in this worker's assignment, pre-2024, and logged as a *missing anchor* (not a literature extension) because f11a's MLGO entry cites the size-objective branch while the entire successor literature cites the performance-objective branch that was never catalogued.

## B1. MLGOPerf — the missing performance-objective anchor [ACADEMIC, authors-measured]

**[MEASURED, in-paper]** *MLGOPerf: An ML Guided Inliner to Optimize Performance* (Ashouri et al.; arXiv:2207.08389, 2022; IEEE WIP publication, doc 9933151).
- **Mechanism:** first end-to-end framework using LLVM's ML-Inliner with **runtime performance** as the objective (MLGO's production hook optimizes size); a predictive model estimates the post-inlining speedup of a function under analysis, enabling a fast-training scheme for the primary model.
- **Numbers:** up to **1.8% (SPEC CPU2006)** and **2.2% (Cbench)** over LLVM `-O3` [ACADEMIC, authors-measured].
- **Novelty vs DBs:** zero hits anywhere. Its significance for the campaign is *confirmatory*: the performance-objective learned inliner lands in the **same ≤2% band** as MLGO-for-size (+1.5%), stochastic RA (≤5% runtime), and Souper (~2%) — the heuristic-space polish band d11-auto2 fixed at 1.05–1.23×, here expressed as the inlining-decision instance. Staged as an anchor, not a technique.
- **Single-core compliance:** full (codegen-level, sequential).
- **Cheapest falsifier:** inherits f11a's one-line MLGO falsifier; nothing new to run.
- **Role:** every 2025–26 successor (B2–B6) cites this paper; logging it prevents a future worker from staging it as a discovery.

## B2. AutoPass — training-free LLM agents with compiler-internal evidence [ACADEMIC, authors-measured]

**[MEASURED, in-paper]** *AutoPass: Evidence-Guided LLM Agents for Compiler Performance Tuning* (Zepeng Li et al.; arXiv:2606.20373, submitted 18 Jun 2026; primary abstract read this session).
- **Mechanism:** multi-agent framework that **opens the compiler to the LLM** — the agent queries compiler-internal optimization states and analyzes the IR to orchestrate compiler options, instead of treating the compiler as a black box like prior autotuning; measured runtime feedback diagnoses regressions and guides latency-improving edits. **Inference-only, training-free** — no offline training or task-specific fine-tuning.
- **Numbers (primary abstract, verified):** geometric-mean speedups of **1.043× over LLVM -O3 on x86-64** and **1.117× on ARM64** (server-grade x86-64 and embedded ARM64 evaluated); claims to outperform expert-tuned heuristics **and classical autotuning methods** (the OpenTuner-class baseline) at these budgets.
- **Novelty vs DBs:** absent (grep zero). Extends f11a's agentic cluster (ComPilot/Compiler-R1/WarmTuner) with the first *compiler-introspective* agent: the agent reads IR and internal pass state rather than guessing flags — and it explicitly targets the **noisy-runtime-measurement problem** my Part A §A3 prices, i.e., the literature has independently converged on Champ-5's pitfall class.
- **Single-core compliance:** full (runtime objective, sequential code).
- **Honest band:** ≤1.05–1.12× over -O3 [ACADEMIC] — squarely inside d11-auto2's heuristic-space band (1.05–1.23×), *confirming* the two-layer law from a 2026 vantage point. Not a 10× mechanism; its campaign value is the evidence-guided-agent *pattern* for D-axis (prefetch/batch) search where placement, not magnitude, is the unknown.
- **Cheapest falsification experiment (1 day):** reproduce the agent loop on the campaign's W2 kernel over the D-axis-only space (f11a's falsifier slot); kill if the agent's placements ≤ manual batch-16 under the D8 harness.
- **Implementation cost:** moderate (needs an LLM with compiler-tool access; the harness is the Champ-5 runner itself).

## B3. IntOpt — intent-driven IR optimization [ACADEMIC, baseline-flagged hard]

**[MEASURED, in-paper; headline numbers carry a baseline-embedded risk]** *Beyond Pass-by-Pass Optimization: Intent-Driven IR Optimization with Large Language Models* (arXiv:2602.18511, submitted 19 Feb 2026; primary abstract read this session).
- **Mechanism:** names and attacks the **pass-coordination problem** — locally beneficial transformations block later profitable ones because passes optimize blindly. IntOpt separates *optimization intent* (a holistic strategy) from *low-level transformation*: intent formulation → refinement → realization, all LLM-driven.
- **Numbers (primary abstract, verified):** **90.5% verified correctness** and **2.660× average speedup** on a 200-program test set, "surpassing modern compiler with the -O3 option on 37 benchmarks with speedups of up to **272.60×**."
- **Novelty vs DBs:** absent (grep zero). Conceptually it is the *intent-layer twin* of d11-auto3's D11C-6: it concedes that pass-by-pass structure (the heuristic layer) cannot coordinate global moves, and inserts a search layer above the passes — the same conclusion the campaign reached from composition-law first principles.
- **Baseline flags (mandatory before any use):** the 2.66× average and 272× outlier are uninterpretable without knowing the reference implementation — a "200-program test set" with 90.5% correctness and 272×-over-O3 outliers is the signature of catastrophic-original baselines and/or partially-failing (but "verified-correct") transformations on degenerate inputs. **The 272× must never enter campaign math.** Honest vs-O3 band, pending a reproduction: **≤1.1–1.3× on well-formed kernels** [MODEL, from the confirmed band of every sibling system].
- **Single-core compliance:** claimed full (IR-level optimization).
- **Cheapest falsification experiment (1 day):** run IntOpt's released artifacts (the abstract announces a released prototype) on 3 campaign kernels under the D8 harness; kill if geomean <5% over -O3 with 100% sink-identical outputs — which the band above predicts.

## B4. T-LLM Compiler — verification-first LLM transformation loop [ACADEMIC, minor]

**[MEASURED, in-paper]** *T-LLM Compiler: Trusted LLM-based Code Optimization and Verification Framework* (arXiv:2608.14953, submitted 15 Aug 2026; primary abstract read this session).
- **Mechanism:** LLM-proposed high-level transformations passed through **traditional compilers and verification tools** in an iterative corrective loop — verification as a first-class gate, not a post-hoc test.
- **Numbers (primary abstract, verified):** optimization accuracy up to **83.3%** on PolyBench/C; speedup up to **16.1%** (per-benchmark), **26.7% average "wrt standard baselines"** — the average number's baseline is ambiguous in the abstract ("standard baselines" ≠ necessarily -O3); per-benchmark 16.1% is the only number quotable without a reproduction. Staged with that flag.
- **Novelty vs DBs:** absent (grep zero). Its distinct contribution is the *verification-loop architecture* — the campaign's filter-then-verify pattern applied to LLM transformations, directly reusable in Champ-5's correctness gate.
- **Single-core compliance:** full (PolyBench/C, sequential).
- **Honest band:** ≤1.1–1.2× where the transformation verifies [ACADEMIC]; polish-class.
- **Cheapest falsification experiment:** subsumed by B3's (same evaluation style, weaker claims).

## B5. Meta LLM Compiler — foundation models reach 77% of autotuning-search potential, without search [ACADEMIC]

**[MEASURED, in-paper]** *Meta Large Language Model Compiler: Foundation Models of Compiler Optimization* (Cummins et al., Meta/Cambridge; arXiv:2407.02524, June 2024; published as *LLM Compiler: Foundation Language Models for Compiler Optimization*, ACM **CC 2025**, doi 10.1145/3708493.3712691; primary pages verified this session).
- **Mechanism:** foundation models of LLVM IR (Code Llama-fork, 7B/13B, trained on 573 B tokens of IR-assembly) that emit optimization *traces* (pass lists + flag settings) directly — **77% of the optimizing potential of a full autotuning search for code-size reduction, with zero search iterations**.
- **Novelty vs DBs:** absent (grep zero). This is the sharpest published quantification of the *surrogate-vs-oracle* trade: the learned model recovers most of what measured search finds at a fraction of the cost — d11-auto2's "surrogate-ranks, measurement-decides" architecture (D11B-5) with the surrogate promoted to first citizen.
- **Single-core compliance:** full mechanically (LLVM optimization, sequential code) — but the objective is **code size, not runtime**: no runtime number is claimed. Band: **not quotable in single-core performance math**; log as an *amortization* datapoint (the cheap-first-filter arm of a surrogate/oracle pipeline).
- **Cheapest falsification experiment (1–2 days):** use the released LLM Compiler models to propose pass lists for 3 campaign kernels, then measure top-K under the D8 harness; compare final quality and total measurement count vs pure UCB1. If the model's proposals never reduce the number of *measured* cells to reach the same optimum, the foundation-model surrogate adds nothing at Champ-5's scale (predicted: at 50 cells, nothing — at 5,000 cells, plausibly 2–4× measurement savings [MODEL]).

## B6. MLIR ML-guided inlining (RL+IL on the MLGO framework) — the successor the CIR path makes reachable [ACADEMIC, no × staged]

**[ACADEMIC, no runtime × claimed]** *Inlining MLIR with Machine Learning Guided Optimization* (arXiv:2612.27620, submitted 16 Dec 2026; primary abstract read this session).
- **Mechanism:** RL + imitation learning inlining policies learned directly on **MLIR** (the LLVM dialect, generated via ClangIR), inside an extension of the MLGO framework — the first MLGO-lineage work above the LLVM-IR layer, motivated by the observation that manual heuristics "may not generalize effectively across structurally unique codes."
- **Novelty vs DBs:** absent (grep zero); completes f11a's MLGO entry with its post-2024 research front. **No end-to-end runtime number is claimed in the abstract** — staged with no ×, as an infrastructure datapoint: MLGO-class hooks now exist in the IR dialect the campaign's E3.0 MLIR census (dataflow-coverage work) already targets, so the same policy hooks Champ-5 would use are becoming standard tooling.
- **Single-core compliance:** full by construction.
- **Cheapest falsification experiment:** none staged — the entry's role is catalogue completion + an E3.0 cross-link.

**Boundary note (purity-flagged out, one line):** **CATWILD** (Google, arXiv:2612.31406, Dec 2026): compiler autotuning for TPU fleets at datacenter scale — GPU/TPU by construction, single-core purity fails; recorded so no future worker stages it. **"The New Compiler Stack" survey** (arXiv:2601.02045) — survey-grade corroboration that the B2–B6 cluster is the field's active front; not an entry. **ACPO** (arXiv:2312.09982) — cites MLGOPerf, integrates ML into LLVM passes, but its primary arXiv date is Dec 2023, **pre-2024**, excluded from this extension by the mission's own rule (noted so the DB editor doesn't count the exclusion as an omission).

---

## Integrity log — dropped / unverifiable threads

- **"ml-suite" as autotuning infrastructure** — does not resolve to any autotuning system; only the deprecated Xilinx FPGA deployment repo exists. Resolved as a boundary note (D11D-3), **do not cite**. Precedent: d11-auto3's "Vulcan" drop.
- **IntOpt's 272.60× / 2.66× average** — numbers verified as *quoted*, baseline uninterpretable from the abstract; staged with hard baseline flags, never for campaign math. Not dropped (the mechanism — intent-over-passes — is sound and matches the campaign's own conclusion), but the × values are quarantined.
- **T-LLM Compiler's "26.7% average"** — "standard baselines" ambiguous; only the 16.1% per-benchmark figure is quotable; the average is flagged.
- **OpenTuner "up to 2.8×"** — verified in-paper; explicitly a gain *over prior automatic search techniques*, not over hand-tuned code — the report carries that framing to prevent a classic baseline-embedded quote.
- **MLGOPerf venue precision** — the full version is arXiv:2207.08389; the IEEE record found is a WIP publication (doc 9933151). Staged as arXiv-primary with the WIP note; no venue claim beyond that.
- **ytopt's own × numbers** — its papers report energy/EDP and HPC-scale objectives at scales and baselines the campaign cannot audit in budget; staged with mechanism + architecture only, **no × banked** (same treatment d11-auto2 gave ATLAS).

---

## Staged NOVELTY_DB entries (do not merge from here)

| # | Entry | Tier | Label | One-line |
|---|---|---|---|---|
| D11D-1 | OpenTuner (PACT 2014): technique-ensemble autotuning framework, up to 2.8× over prior *automatic* search; PyPI 0.8.8, repo alive | infrastructure | MEASURED (in-paper) | the DB's name-drop finally priced; right tool only above ~200 cells — Champ-5 hand-rolls UCB1 |
| D11D-2 | ytopt (ANL; arXiv:2205.09431; CUG'23/CCPE'25): BO + RF surrogates over JSON config spaces; PolyBench/Polly pragma tuning | infrastructure | MEASURED (in-paper, no × banked) | HPC-scale BO tuner; nearest published neighbor at pragma granularity; wrong-sized for 50 cells |
| D11D-3 | "ml-suite" resolution: deprecated Xilinx FPGA deployment repo, not an autotuner; adjacent real tools = MLOS, ATF/PyATF | boundary | SPEC (resolution) | assignment name does not resolve — do not cite as autotuning infrastructure |
| D11D-4 | MLGOPerf (arXiv:2207.08389, 2022): ML-Inliner optimizing *performance*, up to 1.8%/2.2% over -O3 — the missing family root | anchor | ACADEMIC | performance-objective learned inlining lands in the same ≤2% polish band; confirms the two-layer law |
| D11D-5 | AutoPass (arXiv:2606.20373, Jun 2026): training-free LLM agent with compiler-internal evidence; 1.043× x86 / 1.117× ARM64 geomean over -O3 | T2 | ACADEMIC | first compiler-introspective agent; independently converged on the noisy-measurement pitfall class; D-axis search pattern |
| D11D-6 | IntOpt (arXiv:2602.18511, Feb 2026): intent-driven IR optimization above the pass layer; 90.5% verified correctness, 2.66× avg (272× outlier baseline-embedded — quarantined) | T2 | ACADEMIC, baseline-flagged | the intent-layer twin of D11C-6: concedes pass-by-pass structure cannot coordinate global moves |
| D11D-7 | T-LLM Compiler (arXiv:2608.14953, Aug 2026): LLM transforms + traditional compiler + verification loop; 16.1% per-benchmark (26.7% avg baseline-ambiguous) | minor | ACADEMIC | verification-first loop architecture; the campaign's filter-then-verify pattern applied to LLM transformations |
| D11D-8 | Meta LLM Compiler (arXiv:2407.02524 / CC 2025): IR foundation models reach 77% of autotuning-search potential (code size) with zero search | T2 | ACADEMIC | sharpest surrogate-vs-oracle quantification; code-size objective — amortization datapoint, not a runtime technique |
| D11D-9 | MLIR ML-guided inlining via MLGO+RL/IL (arXiv:2612.27620, Dec 2026): MLGO-class policy hooks now exist at the MLIR dialect layer | T2 | ACADEMIC (no ×) | catalogue completion; cross-link to E3.0's MLIR census tooling |
| D11D-10 | The Champ-5 measurement-pitfall triad: QoS drift (campaign-measured 30% shift), cache-wash between arms (residency-regime + ρ-trap compounding), sink elision (DSE eats exactly the batched/SIMD shapes) — with mitigations | methodology | MEASURED (campaign) + ACADEMIC anchors | the priced entry: any automated measured-oracle runner must implement all three gates before its numbers mean anything |

---

## Lane verdict for the synthesizer

1. **Champ-5 is cheaply buildable and nothing in the literature does it.** The infrastructure survey confirms d11-auto3's negative answer from the tooling side: OpenTuner (2014, alive), ytopt (ANL BO), MLOS/ATF are all *generic measured-oracle wrappers*; every 2024–26 system that touches compilation searches pragma/flag/schedule spaces at heuristic-layer granularity. No tool searches the campaign's 4-axis lattice with composition-law-aware interpretation. Cost: **~5–6 engineering days (band 4–8), zero external dependencies** — d11-auto3's 2-day estimate revised honestly upward for pitfall hardening and cross-kernel reuse.
2. **The three pitfalls are the real engineering content**, and two of them are already campaign-measured failure modes (QoS: 13.8×→10.6×; sink: two fail-closed catches). The cache-wash pitfall is the newest: arm identity and cache-residency state are *correlated by construction* in a lattice whose axes change working-set shape — without the residency assertion, the runner can report regime artifacts as discoveries.
3. **The post-2024 learned-compiler literature is unanimous and closing, not opening:** MLGOPerf (≤2.2%), AutoPass (1.04–1.12×), T-LLM (≤16.1% per-benchmark), IntOpt (quarantined baselines) all land inside or below d11-auto2's 1.05–1.23× heuristic-space band — a sixth, seventh, eighth, ninth independent confirmation. The one structurally new idea (IntOpt's intent layer above passes; LLM Compiler's 77%-of-search surrogate) points exactly where the campaign already is: above the pass layer, with measured runtime as the only judge.

---

## Top-3 strongest findings

1. **The Champ-5 costing with the pitfall triad (Part A):** a 50-cell lattice runner is a ~5–6-day, zero-dependency build on harness pieces the campaign already owns (C1/C5 arms, EV-1 protocol, sink gate), gated by three named measurement pitfalls — two already measured in-house (30% QoS shift, two sink fail-closed catches) and one (cache-wash/residency correlation) new here — each with a concrete, costed mitigation. No existing autotuning infrastructure substitutes for the runner: OpenTuner/ytopt/MLOS are generic wrappers at the wrong scale, and "ml-suite" does not resolve to an autotuner at all.
2. **AutoPass (arXiv:2606.20373, 2026) — the compiler-introspective agent (1.043×/1.117× geomean over -O3, training-free):** the first published agent that reads IR and compiler-internal state to orchestrate optimization with measured-runtime feedback; the uncatalogued bridge between f11a's black-box agentic cluster and Champ-5's D-axis search problem, and independent evidence that the field itself now treats noisy runtime measurement as the binding constraint.
3. **The post-2024 learned-heuristic literature confirms the two-layer law four more times** (MLGOPerf ≤2.2% — the family root the DB was missing; AutoPass 1.04–1.12×; T-LLM ≤16.1% per-benchmark; IntOpt's quarantined-then-bounded band): every performance-objective learned-compiler system lands inside d11-auto2's 1.05–1.23× heuristic-space ceiling, while the two structurally new ideas (IntOpt's intent layer, LLM Compiler's 77%-of-search surrogate) both concede that only measured-oracle search above the pass layer can exceed it — the campaign's Champ-5 thesis, independently converged on by 2024–26 primary sources.
