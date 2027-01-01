# P7-auto2 — Superoptimization & equality-saturation toolchains 2026: production state, search cost, and the falsifier design

**Worker:** P7-auto2 (Phase 7, wave 2, frontier: automated discovery, worker 2 of 6)
**Date:** 2027-01-01
**Assigned question:** Souper/STOKE lineages, egg/egglog instruction selection, e-graph superoptimizers, autotuning frameworks — measured gains on real kernels, cost of search, cheapest falsifier on our own benchmark kernels.

**Method:** 11 web searches (3 HTTP-429 rate-limit events, backoffs per protocol); 4 primary sources read directly (cfallin.org aegraph retrospective — full text; WarmTuner arXiv HTML — full text incl. budget tables; Foresight CC'26 PDF — downloaded, results sections read; EggMind arXiv HTML — evaluation sections). Nothing measured on our silicon; every number below is source-tagged and none invented.

---

## Deconfliction header (read first)

**Already covered at mechanism level — NOT re-researched** (referenced only for cross-checks):
- Classical superopt ceilings: SPIRAL/FFTW/OSKI/Orio/Ansor, STOKE 1.6×-vs-expert (D11B-7), Souper ~2%, the 1.05–1.23× heuristic-space cap with the 12% oracle bound (D11B-6), the 1.5–4× representation-space band (D11B-1..5).
- Wave-5 line: pulse-superopt, Trivet, Alive2 38.2% verification gap, LPO/Lampo, EPSO, Chompy, EquiForge (D11E-1..8), SmoothE + e-boost + eggcc statewalk (extraction NP-hardness), Souper-archived event.
- P7-auto1 (same frontier, worker 1): the 2024–26 LLM line — KernelBench-Verified sign-flip, Kevin-32B 1.10×, SWE-Perf, efficiency hallucination; evidence-updates on SuperCoder/ODeSSy/UJOpt.
- **P7-comp2 (compilers frontier, discovered mid-research):** already logged **Cranelift aegraph** (P7C2-2), **DialEgg + Foresight/LIAR** (P7C2-3), polyhedral successors (P7C2-4). My planned entries on those two topics were dropped as duplicates; what survives is the quantitative detail comp2's primary read did not extract, logged below as evidence-updates.
- f11a (phase 5): SuperCoder, ComPilot, Compiler-R1, **WarmTuner (1.732×, logged)**, HHOTuner, o4-llvm, MLGO-class.

**Genuinely uncovered subtopics found by grep** (all zero hits across phase4/5/6 DBs and phase7 reports): Cranelift's own 2026 quantitative self-audit numbers; WarmTuner's budget anatomy and its GroupTuner statistical tie; KernelShift; "Tuning the Tuner"; EggMind; Optimism-in-EqSat; the Souper archive date. These are the report's entries. Everything else in my assignment is either covered (I say so) or dropped (§Dropped).

**Lineage census 2026 (boundary note, no × banked):** google/souper archived read-only **2025-10-30** (GitHub repo status, verified via search synthesis; the campaign's D11E "Souper archived" event now has its date). STOKE itself is dormant (no release activity found in 2025–26 searches); the maintained successors are the targeted verified superoptimizer (pulse-superopt, D11E-1) and solver-based passes (ODeSSy, P7-auto1 E-2). "Serval" as a STOKE descendant: searched, no verifiable connection found — **dropped as unverifiable**, not logged.

---

## E-1 — Evidence-update (amends P7C2-2): Cranelift's 2026 self-audit puts the e-graph superposition itself at ~0.1%, and prices the machinery

**Source:** cfallin.org, "The acyclic e-graph: Cranelift's mid-end optimizer," 2026-04-09 — full primary text read (P7-comp2 cited the same blog for the production-existence point; the numbers below are the quantitative core that entry did not carry). [MEASURED, first-party engineering blog, Sightglass suite]

- **End-to-end codegen:** the aegraph pipeline yields **~2% execution-time speedup over the classical pipeline with the *same* rewrite rules** — and re-running the classical pipeline 2–3× does not close the gap. Cost: **~7–8% more compile time** than the classical pipeline (grew from parity in 2023 as rules were added).
- **The e-graph part per se:** isolating the multi-value representation (true e-classes + cost-based extraction) against an "eager pick" variant nets **~0.1% execution time at ~0.005% compile time** — the author's own words: "more-or-less in the noise," and "aegraphs (per se) don't seem to matter." Average e-class size after rewriting: **1.13 e-nodes**; across ~4 million value nodes, eager (non-saturating) rewriting missed a better choice **2 times** — both in spidermonkey.wasm, both traced to one cost-increasing rule.
- **Cost of the machinery:** raw egg-crate roundtripping with **zero rewrites applied** cost **23% of compile time** (down from >2× initial, after heavy data-structure work) against a mid-end that itself is ~10% of compile time. This is why Cranelift abandoned batched-rebuilding eqsat for acyclic, eager, per-node rewrites.
- **Mechanism reading for the campaign:** in a production workload (pre-optimized Wasm, "cleanup-shaped" rules, no associativity/commutativity explosion), the superposition that defines eqsat almost never has more than one live option. What pays is the unified fixpoint *architecture* (fine-grained pass interleaving), not the e-graph. This **sharpens** P7C2-2's "≈1.0× runtime" to: 2% exists, and it is attributable to the sea-of-nodes fixpoint, not to equality classes.
- **Single-core:** fully. **Honest band:** 1.00–1.02× over same-rules classical; e-class machinery 1.000–1.001×.
- **Falsifier (1 day, already staged by P7C2-2; refined):** Cranelift retains the in-tree classical path — build one campaign kernel class through both, sink-verified; prediction ±2%, with the specific prediction that *no* difference survives on pointer-chase code.

## E-2 — Evidence-update (amends f11a §1.3): WarmTuner's budget anatomy — the RL apparatus is statistically indistinguishable from plain GroupTuner, and the 1.732× is a 5,000-second number

**Source:** WarmTuner, arXiv:2607.25831, full HTML read including budget tables. [MEASURED, author-reported, single-source, 5 repeats per configuration]

- Setup: **GCC 15.2.0, 126 optimization flags**, 20 cBench (train) + 30 PolyBench (test) programs. Time budgets per program: **1,250 / 2,500 / 5,000 seconds** — i.e., the headline costs **~83 minutes of compile-run measurement per program** at the top budget.
- Budget ladder: **1.616× / 1.661× / 1.732×** average over `-O3` at the three budgets; per-program range at 5,000 s: **1.133×–4.159×** (max = jacobi-1d, a stencil — the mean is tail-inflated).
- **The de-rating the DB lacks:** the strongest baseline, **GroupTuner** (2025 localized-mutation heuristic, no RL, no pretraining), reaches **1.669×** at the same 5,000-s budget; the paired t-test gives **p = 0.174** — the entire offline-pretraining + GRPO apparatus adds a statistically insignificant **+3.8% relative** over tuned local search. WarmTuner beats RIO/SRTuner/PDCAT significantly (p ≤ 0.029), but those are weaker heuristics.
- **Domain amendment to D11B-6:** the 1.05–1.23× heuristic-space cap was measured on pass-sequence/unroll-heuristic spaces on general code. Flag-space search over a generic `-O3` baseline on memory-bound loop kernels reaches **~1.7×** — the cap's *domain* does not extend to this setting (the driver flags are the loop/vectorization family: enabling `-ftree-loop-vectorize` averages 1.030× vs 0.727× when disabled). Do not read this as 1.7× headroom on fair stacks: `-O3`-without-`-march`/PGO is exactly the weak-baseline shape the campaign's rt-c5/P2 discipline forbids banking.
- **Single-core:** yes (single-thread runtime objective). **Honest band:** 1.4–1.7× over bare `-O3` on PolyBench-class loop kernels at 21–83 min/program; overlapping the campaign's layout/vectorize lever space → **max()-not-product** with any T2 portfolio arm.
- **Falsifier (1–2 days, preregistered):** GroupTuner-style local mutation over ~100 clang `-O3`-layer flags on our three kernels (chained-table probe k=16, KV hash, BFS-CSR) at `-O3 -march=native` parity both arms, D8 harness n≥5 paired Welch, 1,250-s budget. Predictions: probe_chain-class ≤1.15×; affine/stencil ≤1.5×; >1.3× on the pointer-chase kernel upgrades D11B-6.

## N-1 — KernelShift: coding agents + target-hardware measurement on 99 real CPU kernels — the fair-baseline anchor the agent class lacked

**Source:** KernelShift, arXiv:2611.29590 (Nov 2026), abstract fetched from arXiv directly. [MEASURED, author-reported, benchmark paper]. Grep-verified zero hits in all DBs and reports.

- **Mechanism:** agent-assisted, human-verified pipeline turns real repos (ncnn, llama.cpp, Arm SIMD Loops, KleidiAI) into 99 CPU-kernel optimization environments; agents optimize with measured feedback from the target hardware across extension generations (NEON → SVE → SVE2 → SME2).
- **Measured:** agents beat the **auto-vectorized compiler everywhere (2.4–19.8×)** and exceed **ncnn's NEON kernels up to 2.74×**; end-to-end LLM inference: **1.3–1.6× prefill over llama.cpp's fast path**. The fair-baseline cell: agents **fall behind Arm's hand-tuned KleidiAI kernels at 0.70×** — and fail outright on unfamiliar programming models (SME2 matrix tiles).
- **Novelty:** first measured CPU-native (not CUDA) instance of the agent+oracle class in the DB; it brackets the class exactly as P7-auto1's P2/P3 did on GPU: large vs compiler baselines, **sub-1× vs expert**. The 2.4–19.8× headline is the same weak-baseline artifact rt-c5 measured here (auto-vectorization is not an expert baseline).
- **Single-core:** kernels are SIMD-extension code (single-core with SIMD lanes — in-scope per campaign convention; per-kernel threading not stated in abstract — flagged).
- **Honest band:** 1.0–2.7× vs library baselines where the compiler missed extension structure; **≤1.0× vs hand-tuned expert code**; 0× transfer to unfamiliar ISA models. For the campaign: automated discovery pays exactly where the autovectorizer fails on extension-specific SIMD structure — the Minotaur/LLM-Vectorizer niche (D11E-8) — and nowhere else measured.
- **Cheapest falsifier (2–3 days):** KernelShift-style loop on one campaign kernel: frontier LLM + D8 measurement feedback vs (a) clang `-O3 -march=native` and (b) our hand-written SIMD arm; abstention arm included per P6. Prediction: ≥1× vs (a), ≤1× vs (b), majority claim/deliver gap.

## N-2 — "Tuning the Tuner" (eScience'25): autotuner hyperparameters are worth more than framework choice, and replay simulation cuts search cost ~100×

**Source:** Willemsen et al., arXiv:2509.26300, IEEE eScience 2025, abstract fetched from arXiv. [ACADEMIC, peer-reviewed venue, author-reported]. Grep-verified zero hits.

- **Mechanism:** rigorous hyperparameter optimization *of autotuning algorithms themselves*, evaluated over recorded search spaces; plus a simulation mode that replays recorded tuning data.
- **Measured:** limited hyperparameter tuning improves auto-tuner performance **+94.8% on average**; meta-strategies push it to **+204.7%**; the simulation mode lowers hyperparameter-tuning cost by **two orders of magnitude (~130×)**.
- **Why it matters to the campaign:** every "framework X beats framework Y" comparison in the autotuning literature (including inside WarmTuner's RQ1) is run at default hyperparameters — N-2 shows that comparison is largely noise until hyperparameters are tuned. Any campaign autotuning falsifier (E-2's, f11a's ComPilot-style loops) must budget a hyperparameter pass or its negative results are confounded.
- **Single-core:** yes (the tuning workload is sequential measurement). **Band:** 0× direct mechanism; it is a search-cost multiplier (≈100× cheaper tuner evaluation) and a validity requirement on all tuner comparisons.
- **Cheapest falsifier (½ day):** take our F-A tuning run; replay-mode sweep of tuner hyperparameters (mutation rate, population, patience); if the best config found shifts by >10% runtime, the hyperparameter layer is first-class, confirming N-2 on our workloads.

## N-3 — EggMind: the search-control layer is where eqsat's cost lives — reusable LLM-synthesized strategies cut search runtime 43.5× and memory 90.9%, on proxy costs

**Source:** EggMind, "Taming Equality Saturation by Synthesizing Reusable Strategies," arXiv:2604.17364 (Apr 2026), abstract + evaluation sections read from HTML. [ACADEMIC, preprint, author-reported]. Grep-verified zero hits.

- **Mechanism:** offline agentic synthesis of *reusable* eqsat strategies (EqSatL: phase structure, rewrite grouping, simplification placement) instead of per-program online control; proof-derived structural feedback guides the synthesis; strategies replayed on unseen programs **without LLM calls**.
- **Measured (proxy metrics, not kernel runtimes):** vs unguided eqsat: **−54.5% expression cost, 43.5× optimization-runtime speedup, −90.9% peak memory** (averages across vectorization/XLA/logic-synthesis domains); vs an **expert-designed strategy: 5.4× faster optimization at equal-or-better cost**. Domains: vectorization (primary, end-to-end), tensor-graph (XLA), logic synthesis (EqMap). Infrastructure facts that quantify search cost: each eqsat evaluation capped at **600 s and 25 GB RSS**; the paper documents e-graph blowup "consuming gigabytes of memory" as the failure mode that motivates all of it; per-eval engine is egglog's greedy extractor.
- **Relation to covered work:** Isaria (Thomas & Bornholt 2024, expert schedules) appears here as the expert baseline — it was name-dropped in Foresight (P7C2-3) but never logged as an entry; EggMind's 5.4×-over-expert-strategy is the first number against it. The unguided-eqsat 43.5× confirms, from the strategy side, the blowup wall Cranelift hit from the engineering side (E-1's 23%-for-zero-rewrites): **saturation search without control is the cost center; controlled, eager, domain-bounded search is what ships.**
- **Novelty:** the whole reusable-strategy line (EqSatL, EggMind) is absent from the DB; complements EPSO/LPO (per-run pass/rewrite ordering, D11E-4/5) with the offline-reuse variant.
- **Single-core:** yes for the CPU-side search (their harness: Xeon Gold, CPU-only eqsat). **Band:** 0× direct on kernel runtime (no generated-code end-to-end numbers banked here — figures were images, not extracted; disclosed); its value is making a 600-s/25-GB-class search affordable per kernel.
- **Cheapest falsifier (1 day):** saturate one campaign kernel's IR in egglog with the D5C2-2 sketch rules, unguided vs a hand-written two-phase strategy (simplify-then-explore); measure e-graph size peak and wall time. Prediction: ≥10× search-time ratio, confirming that strategy, not ruleset, governs cost.

## N-4 — Optimism in Equality Saturation (POPL 2026): sound optimistic e-class analysis for cyclic programs — the loop-analysis frontier eqsat needed, with a proven unsoundness trap

**Source:** Arbore et al., arXiv:2511.20782, POPL 2026 (DOI 10.1145/3808302), abstract fetched from arXiv. [ACADEMIC, peer-reviewed, theory + prototype]. Grep-verified zero hits.

- **Mechanism:** existing e-class analyses are pessimistic and lose precision on **cyclic programs (SSA, loops)** — the exact shape of campaign kernels; the paper proves a **naive optimistic variant is unsound** (an e-graph subtlety), then gives a unified abstract-interpretation algorithm for sound optimistic analysis during saturation.
- **Measured:** precision improvements over both pure abstract interpretation and pessimistic e-class analysis on example programs, at comparable performance. **No end-to-end kernel numbers** — explicitly not banked.
- **Why it's here:** P7C2-3 established eqsat-on-loops gives ~1.0–1.2× directly; E-1 established production eqsat never lets e-classes grow; the *reason* both are true is that loop-sensitive analysis inside an e-graph has been either unsound-when-optimistic or imprecise-when-pessimistic. N-4 is the first sound fix — the enabling condition, not a measured gain. It belongs in the DB as the mechanism-class frontier for any future eqsat pass over our loops (BatchedDependentLoad's analysis layer included).
- **Single-core:** fully. **Band:** 0× banked; enabler. **Cheapest falsifier (½ day):** prototype-level only; a campaign falsifier is premature until the tool is released beyond prototype — recorded as a watch item, not a queue item.

---

## Synthesis — the toolchain table, honestly priced (2026 state)

| Toolchain (representative) | Measured gain on real kernels | Cost of search | Evidence |
|---|---|---|---|
| Souper (LLVM peephole) | ~2% suite-wide | SMT-hours-class per candidate pool | D11B/D11E; **repo archived 2025-10-30** |
| STOKE (MCMC) | ~1.6× vs expert on one dependency-chain kernel | SMT ≈ hours per loop-free kernel | D11B-7, D11E-3 |
| pulse-superopt (targeted, verified) | hot-predicate/bitwise kernels beyond -O3 | targeted; self-reported | D11E-1 |
| Eqsat ISel/mid-end, production (Cranelift) | ~2% exec vs same-rules classical; **e-class superposition ≈0.1%** | +7–8% compile; 23% overhead for zero-rewrite egg roundtrip | E-1 (primary read) |
| Eqsat on loops (DialEgg/Foresight) | 1.0–1.2× direct; payoff only via discovered library/representation switch | blowup-prone; strategies/expert schedules required | P7C2-3 |
| Eqsat search control (EggMind) | proxy costs −54.5%; **no kernel runtime banked** | 43.5× search speedup vs unguided; 600 s/25 GB eval regime | N-3 |
| Flag autotuning (GroupTuner/WarmTuner) | ~1.67×/1.73× over bare `-O3` on PolyBench; **RL delta over GroupTuner n.s. (p=0.174)** | 21–83 min/program; hyperparameters worth +94.8% (N-2) | E-2, f11a |
| RL-tuned autotuning (Compiler-R1) | matches OpenTuner/GA at 26 s vs 200 s | 8× tuning-cost collapse | f11a §1.3 |
| Agents + measurement on CPU kernels (KernelShift) | 2.4–19.8× vs autovec; ≤2.74× vs ncnn; **0.70× vs KleidiAI expert** | per-kernel agent sessions on target hardware | N-1 |
| Agents at repo scale | 2.26% vs expert 10.85%; ~62% of human efficiency | — | P7-auto1 P4/P5 |

**Composition honesty:** nothing in this table multiplies with anything else in it. Flag-tuning overlaps the campaign's layout/vectorize levers (max()-not-product); eqsat's wins route through representation switches already owned by X2/C2; agent wins vs compiler baselines are baseline-embedded. The whole automated-discovery toolchain, fairly baselined, lands at **1.0–1.7× over tuned compiler output on favorable kernel shapes, ≤1.0× against expert hand-tuning**, with search costs from ~26 s to hours per program — consistent with D11B-6's cap, D11E's wave-5 verdict, and rt-c5.

## The cheap falsifier on our own benchmark kernels (the assigned deliverable, consolidated)

- **F-A — flag autotuning (1–2 days, E-2):** GroupTuner-class local mutation, ~100 clang flags, 3 kernels (probe_chain k=16, KV hash, BFS-CSR), `-O3 -march=native` parity both arms, D8 harness, n≥5 paired Welch, 1,250-s budget, preregistered bands (probe ≤1.15×; stencil ≤1.5×). Add N-2's half-day hyperparameter sweep so a negative is not confounded.
- **F-B — Souper-class superopt (1 day):** forked Souper on the hot inner loops; sink-verified; preregistered ≤2% suite-wide (matches its own reported number; a >5% geomean refutes D11B/D11E's ceiling).
- **F-C — agent-with-oracle (2–3 days, N-1):** frontier LLM + D8 feedback on one kernel; arms vs `-O3 -march=native` and vs our hand-SIMD arm; abstention arm (P6); classify accepted mutations heuristic-polish vs representation (P7-auto1's staged D11-3 falsifier, now with a CPU-native precedent).
- **F-D — eqsat strategy cost (1 day, N-3):** egglog saturation unguided vs two-phase hand strategy on one kernel IR; measures the search-cost law, not runtime.
- All four run on the campaign Mac with wall-clock + sink verification (no EV-2 dependency). Total: ~1 week for the entire falsification battery.

## Dropped claims (disclosed, not banked)

1. "Serval" as STOKE lineage — no verifiable primary connecting it in 2025–26 searches; dropped.
2. DialEgg's 1.14–1.20× exact band — paywalled; already flagged unverified-exact by P7C2-3; not re-banked.
3. EggMind's end-to-end vectorization runtime figures — figures are images; only proxy costs (expression cost, search time, RSS) banked, disclosed above.
4. KernelShift per-kernel speedup table beyond the abstract's aggregates — not fetched; band stated at aggregate level only.
5. Any multiplication across the table's rows — forbidden; not performed.

---

## TOP-3 findings for the 10×-single-core question

1. **KernelShift's 0.70×-vs-expert cell is the fair-baseline anchor the automated-discovery class was missing** (N-1): on 99 real CPU kernels with target-hardware measurement, agents beat compilers 2.4–19.8× (baseline-embedded), beat ncnn ≤2.74×, and lose to hand-tuned KleidiAI at 0.70× — with zero transfer to unfamiliar ISA models. Combined with P7-auto1's GPU-side sign-flip (P2), the measured law is now CPU+GPU: **automated discovery is bracketed between "compiler-missed SIMD structure" and "expert code," and never crosses the second line.** The 10× must come from representation/algorithm search (X2/C2/C4), where the falsifier queue above costs ~1 week to run.
2. **The search-cost decomposition of autotuning is now fully priced** (E-2 + N-2 + f11a): flag-space search genuinely reaches ~1.7× over bare `-O3` on loop kernels — amending D11B-6's 1.05–1.23× cap *in domain* — but the entire RL/pretraining apparatus buys a statistically insignificant +3.8% over plain GroupTuner at an 83-min-per-program budget, and tuner hyperparameters (+94.8%) matter more than framework choice. Practical consequence for the campaign: a GroupTuner-class loop over our own composition space is the cheapest measured-oracle searcher (Compiler-R1's 26 s/program recipe as the warm-started variant), and every future tuner claim we ingest must state its budget, baseline flags, and hyperparameter provenance.
3. **The production e-graph audit settles what equality saturation is for** (E-1 + P7C2-2 + N-4): in the one shipped eqsat mid-end, the superposition machinery itself is worth ~0.1% (average e-class 1.13 e-nodes; 2 eager misses in 4M nodes) while the fixpoint architecture buys the ~2%; on loops, eqsat's demonstrated role is *detecting* representation/library switches that other lanes then cash. Eqsat = verification-and-detection substrate (D5C2-2's certificate pattern), with N-4's sound optimistic analysis as the watch-item that could eventually make eqsat loops precise enough to matter on our kernel shapes. Falsifier F-D (1 day) prices the search side on our own IR.
