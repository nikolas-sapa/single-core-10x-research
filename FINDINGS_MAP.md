# FINDINGS MAP — Everything the Campaign Found So Far

*One-page index of all five phases: what's done, what's strong, what's weak,
what didn't run, what's left. Dated; git history is the provenance.*

---

## 1. What has been done (all phases)

| Phase | What happened | Key artifacts |
|---|---|---|
| 1 | Baseline + models + 105-technique compendium + 3 proposals + roadmap | `final_assessment.md`, `optimization_techniques/`, `modeling/`, `architecture/proposals/` |
| 2 | 5-agent adversarial campaign; refuted Phase 1's central question (DiAG); fixed a real bug in our own benchmark | `phase2/SYNTHESIS.md`, `phase2/lane3_compiler_mapping.md`, corrected `experiments/results/E2_software_ceiling.md` |
| 3 | 5-agent evidence campaign: struck the 12.8× compressed-execution pillar, corrected AMU's regime, measured layout/batch on real workloads | `phase3/SYNTHESIS.md`, `phase3/lane_*.md`, E2d/E2f + raw data |
| 4 | 8-division breakthrough hunt: ~20 new techniques, interaction graph, 3 measured composition laws, ρ-cycle trap discovered | `phase4/SYNTHESIS.md`, `phase4/NOVELTY_DB.md`, `interaction_graph.json`, `exp_d7/` |
| 5 | 64-worker swarm (10/64 completed — API spending limit killed the rest, resets 2027-01-01); wave-1 novelty DB (2,422 lines); measured X1/X2 | `phase5/AGENT_LEDGER.md`, `phase5/NOVELTY_DB.md`, `phase5/EXPERIMENTS.md` |

## 2. The findings, graded

### STRONG (measured on our silicon, sink-verified, or multi-source-cited)

- **X2: representation switch on BFS ≈ 5,300×** (edge-list → CSR, same traversal) — largest single-mechanism result; grounds the whole algorithm-first thesis. [MEASURED]
- **Layout-unlocks-SIMD, superadditive:** SIMD 1.02× on chained vs 1.48× on contiguous; combined 5.46× (interaction 1.45×). [MEASURED, replicated 4.11–4.2× by two independent runs]
- **Saturation-cancellation law:** ≤1 latency-hider per bottleneck (batch×prefetch ≤1.0×; batch×SIMD-after-layout 0.96×); batch×compression neutral (1.007). [MEASURED, two kernels]
- **Batch decoupling scales with latency:** 11.6×/13.8×/18.2× (1/4/16 MB tables); **14.8× at true DRAM (~110 ns/hop)**. [MEASURED]
- **Serial pointer chasing is compiler-immune:** 1.08× (corrected; resolvable band 1.0–1.25×). [MEASURED]
- **Frequency wall is thermal+PDN:** 9.2 GHz under liquid helium on consumer silicon; perf/W knee ~4.5–5 GHz. [PROVEN event + MODEL]
- **The ~2× conventional ceiling:** suite-dependent (≤2.1× SPEC int; ~2.8× Geekbench). [MEASURED, third-party records]
- **12.8× compressed-execution was a GPU composite** — honest single-core compression ≈2× (1.5–3×; 10 of 38 real BI queries *slow down*). [AUDITED]
- **AMU's 2.42× cannot transfer to DRAM latency** (µs-regime measurement); honest core-side W2 hardware ceiling ~1.3–1.6×. [AUDITED]
- **DiAG (ASPLOS 2021): dataflow with mapping solved in hardware ≈1.18×** on general code → the frontier is graph-ILP/algorithms, not mapping machinery. [ACADEMIC, baseline audited fair]
- **Elbrus E2K deferred-fault speculation ships today** (in-order wide core + speculation bits + commit-time fault resolution) — the ISA affordance our compiler track needs. [PROVEN-shipped]
- **ρ-cycle benchmark trap:** random-mapping pointer chases self-cache after ~√N hops; published latency numbers can be wrong by ~50×. [MEASURED, methodological]
- **Retro-audit applied to OUR OWN benchmarks (Phase 5B):** Fisher–Yates permutations carry the trap (~32–50% revisits); after the Sattolo fix the layout result *strengthens* to ~5.2× and batch recovery to ~13.7× — our chain latencies were under-stated, now corrected at the source. [MEASURED, `phase5/audit_rho.md`]

### WEAK (single-source, regime-limited, or author-reported only)

- ODeSSy 1.44–4.01× (Nov 2026, author-reported; our falsifier not yet run).
- SuperCoder 1.46× vs gcc -O3 at 95% correctness (COLM'26; single paper).
- UJOpt wins (ICS'25; five benchmarks; not our kernels).
- Ordered-shred speculation / Monsoon-ETS-as-window: mechanism-credible, *never built or priced*.
- Incremental-computation ≥4×: real but only on update-heavy phases; ≈1.0× on batch suites.
- GraphBLAS 16–783×: embeds baseline-engine inefficiency; F3 (vs hand-tuned CSR) not yet run.
- Learned-lookup footprint channel (83×): implies cache wins, not directly measured end-to-end.
- PreFix heap layout 21.7% avg (Google, CGO'25): measured by Google on their workloads.
- BatchedDependentLoad pass: designed, not built; components individually evidenced.
- Phase 4's "T2 ~5–7×" and "T3 ~3.5–4.5×" portfolios: composition-law-compliant *estimates*, only partially measured.
- W3's "5× vs 10×" question: inconclusive (harness resolution; PMU counters not yet applied).

### PENDING / NOT YET RUN

- **E3.0/E3.1** (dataflow-coverage census + graph-ILP ceiling): LLVM 23.1.8 + MLIR installed; Polygeist build + census next.
- **External retro-audit of cited published latencies** (7-cpu, IMPICA, AMU baselines) — our own benchmarks are done (Sattolo-corrected).
- **EV-2** (kperf PMU cycle accounting): settles mechanisms by measurement.
- **X3** (paired-Welch statistics over all raw data): retires medians-only.
- **F3** (GraphBLAS vs hand-tuned CSR): decides the representation-switch class.
- **E2f-falsifier** (ODeSSy/UJOpt on our kernels): 1-day tests.
- **Swarm recovery status:** wave-1 recoveries 2/6 done (f1a-r2, f3a-r2); wave-2 1/16 done (r4 stats audit); everything else FAILED on the Vibe plan monthly limit (resets 2027-01-01; pay-as-you-go lifts it). Ledger and assignments ready for relaunch.
- **E9'** (speculative dependent-load issue / Ravenel HPCA'25 + speculative VA→PA): the serial-chain hardware endgame.
- **Retro-audit** of cited latency measurements against the ρ-cycle trap.

## 3. Workers that did NOT finish (relaunch queue — 54 of 64)

**API spending limit (resets 2027-01-01) blocked: 6 wave-1 + all of waves 2–4.**

Wave 1 failures (6): `f1a` (front-end/beyond-TAGE), `f3a` (translation/memory),
`f4a` (dataflow window management), `f9a` (chem/robotics cross-domain),
`f10a` (1995–2010 dissertations), `s1` (USPTO patents 1990–2010).

Wave 2 (16, never launched): 12 "b" specialists (F1–F12) + 4 red-team workers
(composition laws attack; PreFix/learned-lookup attack; ρ-cycle retro-audit;
EV-1 statistics run).

Wave 3 (16, never launched): 12 "c" specialists + 4 composition researchers
(3-way combos on new workloads; algorithm×compiler; memory×ISA; dynamic
dispatch-on-phase).

Wave 4 (16, never launched): 12 "d" specialists + portfolio assembly (C5/C6) +
2 closing red-team workers.

**Relaunch instructions:** each worker's assignment is already written in
`phase5/AGENT_LEDGER.md` (Wave 2–4 tables); point agents at `AGENTS.md` +
their ledger row; statuses update on completion only.

## 4. What I think is left (the honest map to >10×)

1. **Prove the composed portfolio.** The measured classes (layout+SIMD 5.46×;
   compression ~2× where representation-native; SWAR parsing 1.5–2×; heap
   layout ~1.2×; ODeSSy-class 1.5–4× if it survives falsification) must be
   composed into ONE real program under the three laws — the 10× claim lives or
   dies there. This is C5's unlaunched assignment; I can do it solo next cycle.
2. **Settle the mechanisms** (EV-2 PMU accounting): W3 inconclusiveness and the
   batch-bandwidth question are one kperf session away.
3. **E3.0 census**: what fraction of real program time is DFG-mappable — now
   unblocked (MLIR installed).
4. **F3 + the ρ-cycle retro-audit**: honesty infrastructure for the claims we cite.
5. **The serial-chain endgame** (E9' with the three new levers) — the only place
   hardware still has unique value.
6. **The T3 pipeline** (SCRIBE + PreFix + DBT-as-optimizer): legacy binaries
   toward ~3.5–4.5×, potentially higher if ODeSSy-class passes survive.
