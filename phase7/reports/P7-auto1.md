# P7-auto1 — Automated discovery: LLM-based program optimization, honest assessment (2024–2026 measured results)

**Worker:** P7-auto1 (Phase 7, wave 1) · **Date:** 2027-01-01 · **Frontier:** what survives compilation, verification, and fair baselines — including the negative results.

## Deconfliction header

Read before this report: `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (Division 11, waves 1–5), `phase7/RECONCILIATION.md`.

**Already catalogued — NOT re-logged here** (referenced only for cross-checks):
- d11-auto1: AlphaDev (D11-1/2), AlphaEvolve (D11-3), Presage (D11-4), FunSearch (D11-5), KernelEvolve/CUDA-L2/MaxCode boundary (D11-6).
- d11-auto2: classical search ceilings — SPIRAL, FFTW, OSKI, Orio, Ansor, STOKE 1.6×, Souper ~2% (D11B-1…11), the 9–23% GA / 12%-oracle-bound ceiling (D11B-6).
- d11-auto3: learned policies (D11C-*), the no-joint-search gap (D11C-6).
- d11-auto4: MLGOPerf ≤2%, AutoPass 1.04–1.12×, IntOpt (quarantined), T-LLM, Meta LLM Compiler 77%-of-search (D11D-3); Champ-5 pitfall triad (D11D-2).
- d11-auto5: pulse-superopt, Trivet, the quantified verification bottleneck (Alive2 38.2% / SMT-hours / −75.9% proof time), LPO/Lampo, Souper archived, LLM-Vectorizer 1.1–9.4×-found/38.2%-verifiable, EPSO (D11E-1…8).
- Campaign WEAK list: ODeSSy 1.44–4.01×, SuperCoder 1.46×@95%, UJOpt (ICS'25) — all author-reported, falsifiers unrun.

**New in this report** (zero grep hits for `KernelBench|Kevin-32B|SWE-Perf|efficiency hallucination` across all DBs): the 2024–2026 *evaluation* literature — what happens to LLM-optimization claims under fair baselines and real verification. Three evidence-updates to already-logged items (E-1..E-3) are marked as such and add primary numbers only.

**Method:** 9 web searches (one 429 → 45 s backoff, protocol followed); primary arXiv/ACL sources read at abstract + verified-summary level — full-PDF reads NOT done; numbers below are the papers' own reported measurements, flagged per source. Nothing here is measured on our silicon.

---

## P1 — KernelBench (Stanford, ICML'25): the baseline headline is already a negative result

- **Mechanism:** benchmark of 100 CUDA kernels (4 levels) where LLMs must write kernels that are *correct and faster* than PyTorch eager; fast-p metric at threshold p=1.
- **Measured:** out of the box, the best models make **<15% of kernels that beat PyTorch at p=1 across all levels**, and match the baseline in **<20%** of cases; with 10-turn iterative refinement, up to **72%** of tasks have at least one correct-and-faster kernel (best model, easiest levels). [MEASURED, arXiv:2502.10517, ICML 2025]
- **Novelty:** absent from every DB (grep `KernelBench`: zero hits). d11-auto1 logged the *production* agentic-RL line (D11-6) but never the evaluation benchmark underneath it.
- **Evidence-class:** [MEASURED, third-party benchmark, author-reported numbers].
- **Single-core judgment:** GPU domain (boundary entry, same tier as D11-6), but the *failure-mode structure* is domain-free: correctness+speed joint survival is the binding constraint, not code generation.
- **Honest band:** 0.05–0.20 of tasks solved out-of-box; 0.3–0.7 with a real measurement loop. The gap between those two numbers IS the finding: the loop, not the model, carries the result.
- **Cheapest falsifier:** none needed (published benchmark); campaign-side use is as the design template for our own LLM-loop trial (see P8's falsifier).

## P2 — KernelBench-Verified (2026): the fair-baseline audit FLIPS THE SIGN — the report's centerpiece

- **Mechanism:** re-audit of KernelBench protocols: (a) baseline parity — original compares against non-TF32 PyTorch while generated kernels use TF32, inflating compute-bound speedups; (b) non-hidden test suite lets models exploit distribution-specific patterns (reward hacking); (c) no memory accounting.
- **Measured:** under TF32-parity baseline + hidden test suite, **no LLM — including the best (GPT-5.5) — achieves average speedup >1.0× at ANY difficulty level**; GPT-5.5's aggregate drops **1.43× → 0.88×**; **28% of the best model's kernels increase peak memory** (a hidden cost no prior protocol counted). [MEASURED, arXiv:2607.16241]
- **Novelty:** zero hits. This is the external, peer-visible replication of the campaign's own rt-c5 lesson (C5's 14.78× was real arithmetic against a strawman; the fair open-addressing baseline cut it to 1.5–2.7×). The pattern — "headline speedup is baseline-embedded; a parity audit flips the sign" — has now been independently reproduced in the LLM-kernel literature.
- **Evidence-class:** [MEASURED, third-party audit of third-party results — the strongest evidence class in this report].
- **Single-core judgment:** the *protocol* transfers fully to CPU: baseline-flag parity (was the -O3/-O2/-march matched?), hidden test suites (did the candidate overfit the visible bench?), and a memory/footprint column (our kernels: cache footprint, not VRAM). Directly upgrades the design of the pending E2f-falsifier (ODeSSy/UJOpt on our kernels).
- **Honest band:** **≤1.0× average** for LLM kernel generation on fair baselines, all difficulty levels, 2026 frontier models. Individual wins exist; the mean does not.
- **Cheapest falsifier:** none (it is the falsifier). Secondary use: run the same three checks on any future claim we ingest — a 30-minute checklist.

## P3 — Kevin-32B (Cognition, ICLR'26): RL on a real measurement oracle moves the mean — to 1.10×

- **Mechanism:** multi-turn RL fine-tune (QwQ-32B base) on 180 KernelBench L1/L2 tasks; reward = correctness + measured speedup >1.0 vs PyTorch eager; the model learns to iterate: generate, measure, keep, retry.
- **Measured:** on a 100-task holdout (80 new + 20 original): **82% correctness, mean speedup 1.10×** over PyTorch eager — vs a base model that largely fails. [MEASURED, arXiv:2507.11948, ICLR 2026]
- **Novelty:** zero hits (grep `Kevin`: zero). Distinct from D11-6's boundary entry (KernelEvolve/CUDA-L2 are production RL systems; Kevin is the open, measured, generalization-tested one).
- **Evidence-class:** [MEASURED, author-reported, peer-reviewed at ICLR 2026].
- **Single-core judgment:** GPU domain; mechanism (RL against a measured oracle) is exactly the campaign's "measured-oracle search above the pass layer" thesis (d11-auto2/d11-auto4) instantiated with an LLM as the proposal distribution.
- **Honest band:** **1.0–1.2× mean** on held-out tasks vs an *eager* baseline — and the KernelBench-Verified result (P2) says even this class of number must be re-audited for baseline parity before banking. Falls squarely inside d11-auto2's 1.05–1.23× heuristic-space band. No evidence of representation- or algorithm-class changes; the wins are scheduling/tiling/launch-polish class.
- **Cheapest falsifier (1–2 days, already staged):** D11-3's AlphaEvolve-recipe loop on our hash-join/scan kernels at clang -O3 under the D8 harness — classify accepted mutations as heuristic-polish vs representation change. Prediction from this report: ~100% heuristic-polish, mean ≤1.2×.

## P4 — SWE-Perf (2025): repository-level optimization — agents recover one-fifth of the expert gain

- **Mechanism:** 140 instances mined from performance-improving PRs in real GitHub repos; agents must localize the opportunity, edit, and pass functional + performance tests in an executable environment.
- **Measured:** the strongest agent achieves **≈2.26% average speedup vs the expert patches' 10.85%** — about one-fifth of human expert gain; failures cluster on localization, cross-function execution reasoning, and correctness of edits. [MEASURED, arXiv:2507.12415]
- **Novelty:** zero hits. This is the repo-scale counterpart the campaign's T3 pipeline (legacy-binary optimization at scale) needs: the honest number for "let an agent optimize our codebase."
- **Evidence-class:** [MEASURED, benchmark authors' own evaluation, no external audit yet].
- **Single-core judgment:** fully in-scope (real CPU software, single-threaded performance-relevant paths dominant in these repos).
- **Honest band:** 1.0–1.05× on real repositories, best-known agents, 2025. An order of magnitude below the expert human, and below even the PGO+LTO class's 1.05–1.15× (D5C2-5) that ships for free.
- **Cheapest falsifier:** none needed; it *is* the counter-baseline for any "agents will do the T3 pipeline" assumption. T3's realistic path remains SCRIBE + PreFix + DBT (compiler machinery), with agents as glue at best.

## P5 — "Do AI Models Dream of Faster Code?" (2025): best LLM reaches ~62% of human runtime efficiency, with extreme volatility

- **Mechanism:** 65 performance-improvement tasks from performance-critical open-source Java projects; LLM solutions benchmarked against the human developer's actual committed optimization.
- **Measured:** best model reaches **~62% of human runtime efficiency** on average; per-task variance extreme; some tasks show all LLM solutions *slower* than the developer's. [MEASURED, arXiv:2510.15494]
- **Novelty:** zero hits. Independent (different lab, different language, different methodology) corroboration of P4's magnitude — two unrelated repo-level studies land in the same place: humans ahead, LLMs at ~half-to-two-thirds with heavy variance.
- **Evidence-class:** [MEASURED, author-reported, two independent sources agreeing → strongest replication in this report].
- **Single-core judgment:** fully in-scope.
- **Honest band:** 0.5–0.7× of human-expert optimization quality, mean; variance swamps the mean task-to-task.
- **Cheapest falsifier:** none needed (corroborated negative).

## P6 — Efficiency Hallucination (2026): left alone, LLMs rewrite code that cannot get faster — 100% of the time

- **Mechanism:** behavioral-calibration study on EffiBench: when handed already-optimal code, does the model abstain? Without intervention, models **edit already-optimal code 100% of the time** and emit unverified performance claims; a proposed guardrail (detect "this is already optimal") raises correct abstention **0% → 44.4%** with zero false abstentions. At a 10% misclassification rate, merging 1,000 LLM optimization PRs yields ~200 unverified performance claims that pass CI. [MEASURED, arXiv:2609.14839]
- **Novelty:** zero hits. This is the *churn* failure mode no DB entry captures: autonomous-discovery loops don't just fail to speed things up — they actively rewrite working code, importing regression risk with no expected gain.
- **Evidence-class:** [MEASURED, author-reported].
- **Single-core judgment:** fully in-scope; directly prices the "human review" step every production LLM-optimization deployment (Presage D11-4, LPO/Lampo D11E-4) already pays.
- **Honest band:** 0% natural abstention; ~44% with an explicit guardrail. For campaign use: any LLM-loop experiment on our kernels needs an abstention arm, or accepted-mutation counts are inflated by noise-churn.
- **Cheapest falsifier (½ day):** run the campaign's own fastest kernel (post-C5 composition) through a frontier LLM with "optimize this"; count how many outputs claim speedups and how many actually measure ≥1.0× under the D8 harness. Predicted: majority claim, minority deliver.

## E-1 — Evidence-update: SuperCoder (already catalogued, COLM'26) — primary numbers confirmed, mechanism class confirmed

- **Update to** the WEAK-list entry ("1.46× vs gcc -O3 at 95% correctness"). Primary source (arXiv:2505.11480): PPO/Qwen2.5-Coder-7B-class models reach **1.43–1.47× average over gcc -O3** on assembly-level superoptimization; correctness is test-suite grade (the 95% figure), not proof-grade.
- **Not new:** the number; what's new is confirmation from the primary source and the placement: assembly-level, no algorithmic or representation change possible — so it is *structurally confined* to the d11-auto2 heuristic band, and 1.43× sits at that band's top edge, consistent with D11B-7's STOKE 1.6×-over-expert and D11B-6's ceiling. Remains [MEASURED, author-reported, single-source]; verification-gap framing stands (D11E-3: found ≠ deployable).

## E-2 — Evidence-update: ODeSSy (already catalogued, Nov 2026) — primary source confirmed; solver-based, not LLM-based; class-bound by our own devirt oracle

- **Update to** the WEAK-list entry. Primary source (arXiv:2611.17737, "Super-Analysis for Aggressive yet Scalable Compiler Optimization"): solver-synthesized invariant safety guards enabling check-free loop cloning; **1.44× on a Swift Base64 encoder, 4.01× on a Julia LZ77 compressor**; removes more safety checks than Souper in less time; positioned as an online pass.
- **Not new:** the numbers. What's new: (a) the mechanism is guard synthesis + cloning — exactly the class D5C2-6 bounded with the GCC devirtualization oracle (rates high, end-to-end ≤1.5% on general code; the big wins are confined to guard-dominated hot loops like Base64/LZ77 — both examples are precisely that); (b) it is *solver*-based, so it belongs beside pulse-superopt (D11E-1), not the LLM line. The 4.01× is a hot-loop number, not an end-to-end number — the campaign's falsifier (run it on our kernels) remains unrun and still the right test. Prediction to preregister: large on guard-dominated loops, <1.1× on our pointer-chase kernels (no removable guards; the cost is the load chain).

## E-3 — Evidence-update: UJOpt (already catalogued, ICS'25) — 1.48–1.79× over Polly; baseline is the weak pole

- **Update to** the WEAK-list entry. Primary source (ACM ICS'25 proceedings): unroll-and-jam + loop-order selection, **1.48–1.79× over Polly** on its five benchmarks.
- **Not new:** the numbers. What's new: the baseline is Polly — which D5C2-4 already established cannot even represent irregular code (no SCoPs) and delivers ~nothing on the campaign's kernels; and D5C2-1 measured that existing shipped passes recover only ~6% of the manual batch gap on our kernels. UJOpt's band is therefore consistent with "better heuristic search inside the polyhedral/loop-transformation space," not evidence of a new mechanism. Domain-flagged (loop-kernel benchmarks); keep the existing falsifier (run on our kernels; predicted <1.1× on pointer-chase shapes).

---

## Synthesis — the three-tier answer to the frontier question

**What survives compilation, verification, and fair baselines, 2024–2026:**

1. **Out-of-the-box LLM generation on fair baselines: ≤1.0× on average.** KernelBench-Verified (P2) is the decisive audit: baseline parity + hidden tests + memory accounting erased the entire headline gain (1.43× → 0.88×). Corroborated at repo scale by SWE-Perf (2.26% vs 10.85%) and the Java study (62% of human efficiency). [MEASURED, three independent groups]
2. **LLM/RL loops with a real measurement oracle: 1.05–1.5×, heuristic-polish class.** Kevin-32B 1.10× holdout (P3), SuperCoder 1.43–1.47× assembly (E-1), AutoPass 1.04–1.12× (D11D-3), MLGO-class ≤2% (D11D-3), Meta LLM Compiler 77%-of-search-potential (D11D-3). Every measured result lands inside or at the top of d11-auto2's 1.05–1.23× heuristic-space band, extended to ~1.5× when the search space is assembly-level and the baseline is a compiler. No measured LLM result in 2024–2026 has produced a representation change (X2-class) or algorithm substitution unaided — the only shipped counterexamples (AlphaDev in libc++, AlphaEvolve's 23%-production tiling) were RL/evolution systems with bespoke search machinery, already logged (D11-1, D11-3).
3. **Verification remains the gate, and the numbers got worse before getting better:** found≠deployable is now measured three ways — Alive2 accepts 38.2% of LLM-Vectorizer's vectorizations (D11E-6), SuperCoder's 95% is test-grade (E-1), and KernelBench-Verified shows test-suite-visible "correctness" is gameable (P2). The LPO/Lampo and Trivet lines (D11E-2/4) are the only measured paths that close it, and both route through formal verification, not model self-report.

**The negative results are the result.** For the campaign: an LLM loop is a legitimate *proposal distribution* for the Champ-5 measured-oracle search (D11C-6), worth exactly its sampling efficiency and nothing more; the 10× must come from the representation/algorithm lanes (X2, C2's perfect hash, C4's work-deletion), where no LLM loop has ever gone unaided. And every LLM-optimization number we ingest from here on gets the P2 checklist: baseline-flag parity, hidden tests, resource accounting, abstention control (P6).

**Dropped for lack of verification:** specific KernelBench level-3 pass-rate figures (only the <15%-aggregate number was consistently reported across sources); IntOpt's 2.66× (already quarantined in D11D-3, not re-litigated); any 2026 claim of LLM-discovered *algorithms* beating human baselines on CPU kernels — searched, none found that survived a fair-baseline audit.

---

## TOP-3

1. **KernelBench-Verified sign-flip (P2):** 1.43× → 0.88× under baseline parity + hidden tests; no model >1.0× average at any level; 28% memory regressions hidden by all prior protocols. The external replication of rt-c5; adopt its three-check protocol as standing intake filter for every future speedup claim the campaign ingests. [MEASURED]
2. **The repo-scale reality check (P4 + P5, independent replication):** best agents recover ~1/5 of expert gain (2.26% vs 10.85%); best LLM ≈62% of human runtime efficiency; the T3 "agents optimize legacy code" path is not supported by any 2025–2026 measurement — T3 stays on compiler machinery (SCRIBE/PreFix/DBT) with agents as glue at best. [MEASURED ×2]
3. **The convergence law with its falsifier already staged (P3 + E-1 + D11-3):** every LLM/RL result measured against a real oracle lands at 1.05–1.5×, heuristic-polish class; no LLM loop has found a representation change unaided. Cheapest falsifier (1–2 days, already designed as D11-3's): AlphaEvolve-recipe loop on our hash-join/scan kernels at clang -O3 under the D8 harness; predicted outcome — ~100% of accepted mutations are heuristic-polish, mean ≤1.2×, zero representation changes. A single representation-class mutation falsifies the law and reroutes the whole auto-discovery division.
