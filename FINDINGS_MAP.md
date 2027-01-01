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
| 6 | 89-worker + 4-editor swarm (6 waves, 100% completion); 414-entry DB; 10 measured experiments incl. the decisive compositions; dataflow closed on 3 axes (E3.0/E3.0b/payoff); Law-2 exception E1; L7 regime law; all 12 divisions CLOSED with coverage audits; hypergraph v2 + executable composition model | `phase6/SYNTHESIS.md` (5 addenda), `phase6/NOVELTY_DB.md`, `phase6/hypergraph/`, `phase5/SEARCH_LOG.md`, `phase5/FAILED_APPROACHES.md` |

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
- **C5 composed portfolio (Phase 6), RED-TEAM AMENDED (rt-c5):** the 14.78× median (95% CI 8.0–15.5×) is real arithmetic vs the chained-strawman baseline (S0), but rt-c5 added a sink-verified **open-addressing baseline arm that is 8.00× faster than the strawman** — the honest composed gain from a reasonable baseline is **~1.5–2.7× warm / ~3.3–5.9× DRAM-regime**, with the CSR conversion cost (59.8 ms) not amortizing at 1M-probe episodes in the DRAM regime. All three composition laws still hold in every session (max()-not-product confirmed); the "prefetch was negative" mechanism story is unsupported (prefetch targeted already-resident lines). The 10× claim survives only vs the strawman — the T2 representation+SIMD+batch portfolio must find its multiplier in the ALGORITHM lane, not the layout lane, to clear 10× from fair baselines. [MEASURED — `phase6/c5-comp.md`, `phase6/rt-c5.md`, `phase5/raw/c5_portfolio_*.csv`]
- **C4 decisive composition (Phase 6): work-deletion transfers to hash-join (5.42× [5.16–5.70] marginal, stronger than the 4.27× transferred) but the composed total is 2.4–4.9× — the portfolio arm is NEGATIVE vs the fair OA baseline (0.38–0.80×) on this shape; 10× NOT crossed on this class.** [MEASURED — `phase6/c4-comp.md`]
- **L7 regime law (Phase 6): probe workloads are miss-throughput-bound, not latency-bound** (OA 9.2 ns/probe at ~1.25 overlapped accesses); the 175–228 ns/hop DRAM regime exists only for true dependent chases. "DRAM-resident" ≠ "latency-bound" — separate axes. [MEASURED — `phase6/c4-comp.md`]
- **Law-2 exception E1 (Phase 6, qualified):** successor-prefetch × batch composes on dependent-address streams (k ≥ 4, non-monotone peak k=16, schedule-keyed; e-champ's +35%/monotone envelope corrected). [MEASURED — `phase6/e-law2x.md`]
- **F3 GraphBLAS vs tuned CSR (Phase 6): GraphBLAS C-API 4.34× SLOWER (3.5–5.0×, 6 runs)** on single-thread BFS, sink-verified identical results (9 levels, 131035/131072 both sides). Representation wins come from the CSR conversion, not a sparse-linear-algebra runtime. [MEASURED, T1 — `phase5/raw/f3_c_graphblas_runs.csv`]

### WEAK (single-source, regime-limited, or author-reported only)

- ODeSSy 1.44–4.01× (Nov 2026, author-reported; our falsifier not yet run).
- SuperCoder 1.46× vs gcc -O3 at 95% correctness (COLM'26; single paper).
- UJOpt wins (ICS'25; five benchmarks; not our kernels).
- Ordered-shred speculation / Monsoon-ETS-as-window: mechanism-credible, *never built or priced*.
- Incremental-computation ≥4×: real but only on update-heavy phases; ≈1.0× on batch suites.
- GraphBLAS 16–783×: embeds baseline-engine inefficiency; **F3 now run — GraphBLAS 4.34× SLOWER than tuned CSR (see STRONG)**; DB-scale claims stand untested.
- Learned-lookup footprint channel (83×): implies cache wins, not directly measured end-to-end.
- PreFix heap layout 21.7% avg (Google, CGO'25): measured by Google on their workloads.
- BatchedDependentLoad pass: designed, not built; components individually evidenced.
- Phase 4's "T2 ~5–7×" and "T3 ~3.5–4.5×" portfolios: composition-law-compliant *estimates*, only partially measured.
- W3's "5× vs 10×" question: inconclusive (harness resolution; PMU counters not yet applied).

### PENDING / NOT YET RUN

- **E3.0 census DONE (Phase 6, from-source Polygeist):** PolyBench 30 kernels / 181 loops — **86% fully DFG-extractable, 0% loop-carried**; pointer/irregular code inverts (few loops, all the time). **Extraction is NOT the bottleneck; graph-ILP is** — consistent with DiAG 1.18× / CG-OoO 0.93×. The dataflow-mapping question is closed. [MEASURED, structure — `phase6/e30_census.md`]
- **C2 (Phase 6): perfect-hash probe deletion adds a distinct 4.58× marginal ON TOP of the full portfolio** (Law-3 work-deletion, not latency-hiding); batch is subsumed after it (0.98×). On this KV workload the layout/SIMD/batch portfolio itself measured ≈0.9–1.1× — the algorithm carried everything. [MEASURED, T1 — `phase6/c2-comp.md`]
- **C3 (Phase 6) new composition law: batch-k multiplies the residency requirement of a locality layout ~k×** — hugepage-class layout × batch-32 composes at only ~1.2× (16.8× of serial leverage absorbed by MLP); 2 MB × batch-32 cannot compose in any L2 of this class. [MEASURED, T1 — `phase6/c3-comp.md`]
- **External retro-audit of cited published latencies** (7-cpu, IMPICA, AMU baselines) — our own benchmarks are done (Sattolo-corrected).
- **EV-2** (kperf PMU cycle accounting): **BLOCKED on this machine** — no kperf CLI, no Xcode/xctrace, no passwordless sudo (evidence in `phase5/EXPERIMENTS.md`). Unlock: full Xcode, a sudo session, or a Linux rerun with perf. All speedup claims rest on wall-clock + sink verification meanwhile.
- **X3** (paired-Welch statistics over all raw data): r4's audit covers Phase-3 data; live re-runs (taskpolicy-pinned, n≥5) still pending for the W2-band claims.
- **F3** (GraphBLAS vs hand-tuned CSR): **DONE (Phase 6)** — GraphBLAS 4.34× slower; verdict recorded.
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

## 4. What is left (post-saturation state, Phase 6 close)

**All 12 divisions CLOSED at mechanism-class granularity (wave-6 coverage audits). Discovery is saturated; what remains is an execution queue of designed falsifiers and unmeasured compositions:**

1. **Prove the composed portfolio.** **DONE (Phase 6, C5): 14.78× median / CI 8.0–15.5× on the chained-kernel T1** under the three laws — the 10× claim now has one measured existence proof on one kernel. Remaining: DRAM-resident re-measure (the CI's low-end caveat), and the same ladder on KV/BFS (C1, running).
2. **Settle the mechanisms** (EV-2 PMU accounting): W3 inconclusiveness and the
   batch-bandwidth question are one kperf session away.
3. **E3.0 census**: what fraction of real program time is DFG-mappable — now
   unblocked (MLIR installed).
4. **F3 + the ρ-cycle retro-audit**: honesty infrastructure for the claims we cite.
5. **The serial-chain endgame** (E9' with the three new levers) — the only place
   hardware still has unique value.
6. **The T3 pipeline** (SCRIBE + PreFix + DBT-as-optimizer): legacy binaries
   toward ~3.5–4.5×, potentially higher if ODeSSy-class passes survive.

---

# PHASE 7 APPENDIX (dated, additive — sections above are Phase-6 state and superseded where noted)

**Date:** 2027-01-01. **What changed:** 143+ launches / 126+ committed completions
(12 blind scouts, 4 external red-team, 60 frontier specialists across waves 2–7,
5 engineering experiments + 4 expansion experiments, 8 composition/audit
researchers, SZ23 forensic audit). Canonical counts: `phase7/AGENT_LEDGER.md`.
Independent audit (`phase7/reports/P7-C-R4.md`): saturation **STRONG per-lane,
WEAK algorithms/numerical, UNSUPPORTED globally**; ~80 undiscovered classes
(40–150). Standing queue: `phase7/QUEUE.md`. Phase-6 closures that were
**revised** this phase (all in phase6/SYNTHESIS.md addenda 5–8 and the
repricing register in P7-C-R8): C5 14.78→8.62× same-day best; e-champ stats
invalid; IMV refutation invalid at design point (replicates: 1.27–1.28×);
dataflow closure WEAKENED to open-narrowed (Szafarczyk 3.7× has no CPU
baseline — P7-SZ23); T2 composed 5–7×→2.3–3.3×; TinyLFU 1.5–5×→1.0–1.4×;
galloping falsified as stated; radix in-band conditional 2.5–3×/0.40×.

## New lever classes (none previously in this map)

1. **Regime-router (measured):** 3-predicate lookup table (footprint /
   dependency-depth / domain) closes 79–99% of the gap to the best static
   arm at 3–14 µs overhead — `phase7/reports/P7-C-R6.md`.
2. **Byte-account composition law [MODEL, calibrated on MEASURED]:** T2
   analytics levers share one DRAM-bytes budget; compose by byte-account
   sum, never product — composed T2 band 2.3–3.3× — `P7-C-R2.md`.
3. **Register-capacity booking law:** batching depth K_max ≈ 12–13
   (AArch64) / 5–6 (x86-64), min(registers, latency-bandwidth, residency)
   — `P7-ua6.md`; likely mechanism for e-law2x's k=16 peak (G19).
4. **Automated batch transform (measured):** the E-BDL LLVM pass recovers
   ~100% of the manual gap on clean recurrences (1.90×) and auto-batches
   dependent gathers; branchy kernels need guard synthesis (X-BDL-GEN;
   plan in P7-C-R3).
5. **Sampling with disclosed error (SE-3):** the only measured ≥10×
   general single-core band above ~10⁷ rows (126× at 5%/95%), 0× below.
6. **QMC scrambled nets:** 10–100× fewer samples at equal accuracy under
   TC conditions — `P7-G3.md`.
7. **Dynamic graph algorithms (measured):** 4–23× update-heavy / 0.8–1×
   batch — `P7-G21.md`; upgrades the WEAK line above.
8. **Worklist order policy:** order-is-work; opposite orders for opposite
   kernels — `P7-G29.md`.
9. **Software Carry-Save:** the only measured exact-semantics
   unconventional-representation win (1.5–3×, beats hand-written GMP) —
   `P7-G18.md`.
10. **Deletion-LAST ordering law:** locality levers measured dead three
    times after work-deletion fires — `P7-C-R1.md`/`P7-C-R8.md`.

## Measurement-protocol standing upgrades (adopt from P7-G26)

ABBA-interleaved pairing (SE ÷1.9 median on our own 34 comparisons); MDE
gate (n=7 certifies only ≥18%); paired log-t over percentile bootstrap at
n<16; layout-stratified binaries (median-of-variants) after X-GALLOP's
±2.5× codegen-swing control catch; SPRT standing (E-CH2 constants); timer-
coalescing gates on macOS (P7-os6).

## What remains open (points at QUEUE.md, not restated)

Tier-1 falsifiers (F1, S1, S2, F-E, X5, G3-f, SE-3f), E-BDL2 engine build,
gem5 stage-2, ρ-cycle retro-audit, ~80-class cluster probes, and the
always-open rule: wave 10+ topics regenerate from QUEUE.md after each wave.
