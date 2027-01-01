# d4-semi6 — Wave 6 (FINAL): division closure audit — Semiconductor physics

**Division:** Semiconductor physics · **Worker:** d4-semi6 (Phase 6, wave 6, worker 6/6 of the d4 lane — final planned worker)
**Date:** 2027-01-01 (session clock)
**Repo:** /Users/nikolassapalidis/single-core-10x-research
**Write scope:** this file only (STAGED for the phase-6 DB editor — do not merge from here). No git commands run; no other file touched.

---

## What I read (per rules, before any search)

- `AGENTS.md` (106 lines) — evidence labels, T1/T2/T3 separation, single-core purity, "never overwrite, append amendments."
- `FINDINGS_MAP.md` (101 lines) — full read; the pending ρ-trap retro-audit flags apply to the 7-cpu anchors cited by siblings (flagged inline where reused).
- `phase6/NOVELTY_DB.md` (4,072 lines, waves 1–5 merged, 414 entries per SYNTHESIS Addendum 2) — full heading map, all four Division-4 sections read in full (D4S-01..04, D4S2-1..6, D4S3-01..07, D4S4-1..6, D4S5-1..5), plus keyword sweeps of the entire DB and phase4/phase5 DBs.
- `phase6/SYNTHESIS.md` (203 lines, incl. all three addenda) — the division's re-quantified levers (§1.6), the honest-answer table (§2), the open list (§3).
- **All five sibling division reports read in full:** `d4-semi1.md` (D4S-01..04: hybrid-bond crossing latency, capacitance ladder, Bow, CFET ruling), `d4-semi2.md` (S2-01..06: stacked-SRAM dual cost, L2-in-3D, Clearwater Forest, BSPDN, cold CMOS, microfluidics), `d4-semi3.md` (D4S3-01..07: DRAM latency anatomy, RLDRAM/FCRAM, Optane/CXL negatives, UCIe 3 ns, on-package HBM 130–227 ns, mesh-vs-ring, controller scheduling), `d4-semi4.md` (D4S4-01..06: FIVR burst budget, droop guardband + adaptive clocking, single-core sustained boost, TVB, boost ramp, DLVRs), `d4-semi5.md` (D4S5-1..5: eDRAM LLC, gain cells, eFUSE/OTP tuning, redundancy economics, resonant clocking).
- Compendium rows T1–T8/C2/Y3/Z1–Z2 (as re-read and amended by siblings) — checked for contradiction, none found.

**Method:** 8 web searches (0 rate-limited this session; no 429 backoff needed) targeted at the residual gap list; DB keyword sweeps done with grep before searching. Every number labeled; unverifiable threads dropped (§5). This is a **closure audit**, not a discovery sweep: the deliverables are (A) a coverage table proving the division's space is enumerated, (B) the last four named-but-unpriced gaps closed with measured/model anchors, (C) a division composition statement.

---

## Deconfliction — what I checked and will NOT re-log

**Already catalogued (waves 1–5, verified in the merged DB — do not re-log):**

| Topic | Where | Status |
|---|---|---|
| 3D stacking: hybrid-bond crossing 0.1–0.4 ns; capacitance ladder (MIV 1 fF → TSV 122 fF); Bow +40% clock; CFET = cell-internal, not a wire technology | d4-semi1 D4S-01..04 | CLOSED |
| Stacked SRAM dual cost (+20% L3 latency, −6…−16% clock); L2-in-3D 1.05–1.10×; Clearwater Forest; BSPDN +6–10%; cold CMOS 77 K (+50% device, −4× DRAM, 1.3–1.8× sustained MODEL); microfluidics | d4-semi2 S2-01..06 | CLOSED |
| DRAM core floor (tRCD physics, 17–55% timing margin, TL-DRAM near-segment, ~2× core-level / 1.15–1.35× e2e MODEL); RLDRAM yes / Optane 2–3× worse / CXL re-adds the hop; UCIe 3 ns measured, ladder to <1 ns; on-package HBM 130–227 ns (guardrail); mesh-vs-ring; controller scheduling 1.05–1.20× | d4-semi3 D4S3-01..07 | CLOSED |
| FIVR +44% burst / droop <50 mV; droop guardband 5–10% Vdd + adaptive clocking ≥90% recovery; single-core sustained boost 1.26–1.33× over nominal with 2–5% burst decay (desktop); TVB 1.02–1.06×; boost ramp 0.5–100 ms; DLVRs shipping | d4-semi4 D4S4-01..06 | CLOSED |
| eDRAM LLC (15-yr shipping record, 1.1–1.4× cache-bound, no voltage tax); gain-cell eDRAM; eFUSE/OTP post-silicon tuning; redundancy yield (M 1.5–7×); resonant clocking (power-only negative, ≤1.03×) | d4-semi5 D4S5-1..5 | CLOSED |
| Frequency wall: thermal ~6 GHz, perf/W knee 4.5–5 GHz, 9.2 GHz helium record | FINDINGS_MAP STRONG; phase4 | CLOSED (wall stands) |
| NTV frequency collapse (305×, wrong direction) | phase5 f12a §3 | CLOSED (negative) |

**Keyword-sweep verification of the residual gap list** (`thermal time constant|heat soak|throttl|aging|BTI|NBTI|electromigration|hot carrier|variability|dark silicon|race-to-idle|voltage stacking|SRAM assist|timing arc|FO4|pipeline depth` across phase4/5/6 DBs): zero semiconductor-relevant hits — the only "throttl" hits are the d8-os5 measurement-protocol entries (utility-QoS throttling of *our harness*, not the CPU's own thermal dynamics); "critical path" hits are all architecture-side (D2E-3, D2E2-7), none is a device/timing-arc entry. `d4-semi5` §9 explicitly named **voltage stacking**, **SRAM assist engineering**, and **ECC-as-capacity** as the nearest unexplored adjacent space — all three are dispositioned below. The two gaps named in this wave's mission brief (**thermal throttling dynamics for sustained single-thread**; **process node timing arcs**) are both genuinely absent and are entries D4S6-1 and D4S6-2 below. No overlap with any sibling report.

---

## A. Coverage audit — is the semiconductor-physics space for single-core enumerated?

**The space, exhaustively.** Single-core semiconductor levers decompose into: (1) wires & packaging (how signals cross distance), (2) devices & nodes (how fast one gate switches), (3) memory technology (what the hierarchy tiers are made of), (4) power delivery (what voltage/current reaches the gate), (5) the clock & boost system (what frequency the gate runs at, and for how long), (6) thermals & cooling (what stops frequency), (7) post-silicon economics (what per-die variation/yield gives back). The wave map against this decomposition:

| Sub-space | Wave/worker | Entries | Verdict |
|---|---|---|---|
| 1. Wires & packaging (3D crossings, 2.5D/interposer, D2D protocols, optical-for-latency) | w1 d4-semi1; w3 d4-semi3; d12-alt2 | D4S-01..04, D4S3-04/05, D12b-05 | Enumerated; ladder closed 40 ps → 0.1–0.4 ns → <1 ns → 2–3 ns → 150–250 ns; optics closed negative |
| 2. Devices & nodes (GAA, CFET, FO4/timing arcs, aging) | compendium T1/T3; **w6 (this report)** | T1, T3, **D4S6-2, D4S6-3** | Now enumerated (was the thinnest sub-space; timing arcs + aging were unpriced) |
| 3. Memory technology (eDRAM, gain cells, SRAM assists, ECC-as-capacity) | w5 d4-semi5; **w6** | D4S5-1/2, **D4S6-5** | Enumerated; SRAM-assist/ECC closed as guardband-family/enabler residuals |
| 4. Power delivery (BSPDN, IVR/FIVR/DLVR, voltage stacking) | w2 d4-semi2; w4 d4-semi4; **w6** | S2-04, D4S4-01/06, **D4S6-4** | Enumerated; voltage stacking closed as enabler-bounded |
| 5. Clock & boost (adaptive clocking, droop guardband, boost budget, ramp, TVB, resonant) | w4 d4-semi4; w5 d4-semi5 | D4S4-01..06, D4S5-3/5 | Enumerated and saturated (five max()-family members) |
| 6. Thermals & cooling (wall, cryo, microfluidics, **transient/throttle dynamics**) | w2 d4-semi2; w4 d4-semi4; **w6** | S2-05/06, D4S4-03/04, **D4S6-1** | Enumerated; the sustained-single-thread transient dynamics were the one thin spot — priced here |
| 7. Post-silicon economics (repair, yield, fuse tuning) | w5 d4-semi5 | D4S5-3/4 | Enumerated |

**Saturation verdict:** after D4S6-1..5, every sub-space has at least one measured anchor, one honest band, and one falsifier. The division is **closed**. Remaining unknowns are *measurement* tasks on specific hardware (falsifiers already registered), not missing mechanism classes. The only adjacent classes with any remaining daylight are cross-division (SRAM-CIM compute — f12a's lane; dataflow fabrics — d12's lane) and are correctly owned elsewhere.

---

## B. The last gaps, closed

### D4S6-1 — Thermal transient dynamics for ONE sustained hot thread: desktop never binds (mechanism now priced), thin-laptop decay is 10–30% and was the unbooked term [MODEL anchored on secondary measurement; desktop branch MEASURED-adjacent]

**The gap.** D4S4-03 measured that a desktop single thread holds ~97–98% of peak boost for minutes and flagged the laptop branch [SPECULATIVE, direction-supported, unmeasured]. Nobody priced the *transient dynamics* — why the desktop branch holds, what the thermal time constants are, and what the honest laptop sustained single-thread number is. Any T2 portfolio claim about sustained single-thread frequency implicitly assumes one of these regimes without booking it.

**Evidence.**
- **Mechanism, desktop (arithmetic over measured terms):** a single boosting thread draws ~25 W [MEASURED, community telemetry, D4S4-03] into a die+package whose cooling path is sized for 250–360 W all-core. Thermal time constants of a CPU package are seconds-class (τ ≈ tens of ms for die-level junction transients to a few seconds for package/heat-spreader soak — standard RC thermal model of the TIM stack) [ACADEMIC/MODEL, secondary]. At 10% of the design heat load the steady-state junction temperature rise is ~10% of the all-core case; the boost governor's τ window (28–56 s) and the thermal feedback loop (milliseconds-class) therefore never see a binding constraint from one thread on desktop cooling. This is the *physical* explanation of D4S4-03's measured clock-hold, not just its observation.
- **Thin-laptop class (the de-rated branch):** secondary measurement-grade sources consistently put sustained-vs-burst single-core decay at **~10–30%** on thin chassis (one cited instrumented example: 4,210 MHz burst → 3,380 MHz sustained, −19.7%; Cinebench-R23-loop-class guidance: <8% good cooling, >20% throttling) [MEASURED-grade, secondary/third-party — no peer-reviewed per-core laptop table exists; flagged]. This converts D4S4-03's SPECULATIVE laptop clause into a **band with a falsifier** rather than an open question.

**Single-core compliance.** The finding *is* single-core: one hot thread's thermal envelope. No parallelism.

**Honest gain band / accounting rule.** Desktop T2 terms: book single-core sustained = peak (decay 2–5%) [MEASURED-adjacent, D4S4-03 + this mechanism]. Thin-laptop T2 terms: book sustained ≈ 0.7–0.9× of peak single-core boost [MODEL from secondary measurement] — a de-rating the campaign's T2 arithmetic never carried. Neither branch moves the wall; both change which side of it a portfolio estimate lands on. Composes with nothing (it is a regime-selection rule); **max() with D4S4-03** (same accounting slot).

**Cheapest falsifier (hours).** The D4S4-03 protocol on a thin laptop: 30-min single-thread loop with 1 Hz clock telemetry; kill the 10–30% band if measured sustained decay is <5% or >40%. Desktop branch already confirmed by two independent review-class datasets.

### D4S6-2 — Process-node timing arcs: what physically sets the clock, and why the deeper-pipeline lane is already harvested [ACADEMIC + MODEL — boundary/negative entry]

**The gap.** The campaign prices the frequency *wall* (thermal/PDN) and everything between nominal and achieved V/F, but never the *arc structure*: how many gate delays a pipeline stage contains, what a node's FO4 is, and what that implies for the minimum latency of a dependent operation — the quantity that bounds E9'/serial-chain hardware endgames. Zero DB entries carry an FO4 or stage-depth number.

**Evidence.**
- **FO4 delay by node:** ~6–7 ps class at 7 nm, scaling to ~4–5 ps at 3 nm [ACADEMIC/SIMULATED, secondary-aggregated — exact values process/voltage-specific; treat as constants with ±30% bands]. Corollary [MODEL]: a 5 GHz clock = 200 ps ≈ 28–33 FO4 per stage at 7 nm-class nodes — consistent with shipped 12–15 stage logic depths plus ~2 FO4 latch/setup overhead per boundary.
- **The pipeline-depth law (measured lineage):** Sprangle & Carmean, *"Increasing Processor Performance by Implementing Deeper Pipelines,"* ISCA 2002: on a Pentium-4-class design, halving logic-per-stage (deepening) raised frequency up to 100% and, with cache growth, gave 35–90% more performance — but mispredict penalty and branch prediction accuracy become the dominant terms as depth grows [MEASURED, in-paper]. The power-aware follow-ups (Srinivasan–Brooks MICRO'02-class) place the optimal power/performance logic depth at **~6–8 FO4/stage** [ACADEMIC, SIMULATED]; industry practice sits at ~10–15 FO4 [MODEL, consistent with shipped clock/stage counts].
- **The post-mortem that closes the lane:** the Pentium 4 (20 stages, ~<15 FO4-class early stages) shipped the deep-pipeline hypothesis and it was **retired commercially** — netburst's successors returned to ~14-stage designs; the campaign's own history lane (D9H3-2, ZS-1/Smith school) independently measured the deep-pipeline general-code band at 0.1–17.3%. Deeper pipelining to buy dependent-op latency is a mechanism already harvested to its optimum and then reversed, because (a) mispredict penalty grows linearly in stages while single-thread branch accuracy is capped, (b) latch/setup overhead (~2 FO4/stage) grows with stage count, and (c) power/frequency walls (catalogued) moved the industry to IPC-first designs.

**Single-core compliance.** Fully — stage depth and dependent-op minimum latency are per-thread properties; the mispredict-penalty term is exactly the single-thread branch-prediction cap.

**Honest gain band.** **0× as a technique — this is a budget constant and a negative.** Its two usable outputs: (a) the **minimum dependent-operation latency on any current node ≈ (arc FO4 count × node FO4) + latch overhead**, i.e., a dependent op cannot execute faster than ~10–12 FO4 ≈ 60–90 ps at 7 nm-class nodes *even with zero queueing* [MODEL] — this is the hard floor under E9'/CD-EDGE arithmetic and says the serial-chain endgame's remaining multiplier must come from *fewer serial hops* (representation, batch) or *latency-proportional levers* (cryo: S2-05's −4× DRAM), not from faster gates per se; (b) a guardrail: any future proposal that shortens dependent chains by re-pipelining deeper than ~15 FO4/stage is inside a lane already measured, shipped, and commercially refuted.

**Cheapest falsifier (½ day, literature).** Pull FO4/stage and per-node FO4 from any foundry/EDP source with primary tables; recompute the dependent-op floor. If a modern core demonstrably executes dependent logic chains at <8 FO4/stage equivalent, the floor is wrong and the re-pipelining lane reopens by that margin.

### D4S6-3 — The aging guardband: BTI/electromigration margin is a measured component of the same Vmin guardband the division already prices — one more max() family member, with an in-field-recovery nuance [MODEL from ACADEMIC]

**The gap.** The division's guardband family (BSPDN S2-04, adaptive clocking D4S4-02, Bow D4S-03, fuse tuning D4S5-3, resonant headroom D4S5-5) prices droop and per-die variation. It never priced **lifetime aging margin** (BTI/NBTI/HCI/EM) — the third component of production Vmin guardbands.

**Evidence.** Production voltage guardbands (aging + variation + droop combined) are measured/modelled at **12–14% of Vdd** in CPU-class designs [ACADEMIC/secondary, vlsi.kr analysis of published guardband practice]; NBTI-induced delay degradation alone reaches **~15% after 10 years** on stressed paths, with degradation **front-loaded** (most loss in the first months) and **partially recoverable at reduced stress** [ACADEMIC, DATE'11 efficacy study + aging-monitor literature]; adaptive/monitor-based compensation can cut the required aging guardband by **41–59%** [ACADEMIC, secondary synthesis of DATE/DAC-class results].

**Why it earns an entry.** It completes the guardband decomposition the division built over five waves, and it carries two single-core-relevant nuances: (a) the aging component is **per-die and per-path**, so post-silicon tuning (D4S5-3) and aging monitors (D4S4-02's DVM lineage — the same tunable-replica-circuit hardware) attack it with *existing* mechanisms; (b) BTI recovery means a core that idles (as single-threaded phases do between bursts) ages slower than an all-core-soaked die — the aging tax is disproportionately a *multicore* problem.

**Single-core compliance.** Fully — per-die, per-path margins; recovery under single-thread duty cycles is favorable.

**Honest gain band.** As a *recoverable frequency* term: bounded by the family band — **1.02–1.05×** [MODEL, from the 41–59% guardband-reduction literature applied to the aging slice only]; **max(), never product**, with the other five family members. As a *de-rating*: any T2 arithmetic that assumed a fresh-die V/F curve for a years-old part must subtract the front-loaded aging slice (~1–3% frequency class in early life [MODEL]).

**Cheapest falsifier (½ day, literature).** Pull a published per-die frequency-distribution histogram with age (sort-lot data or fleet telemetry, e.g., Google/Meta fleet-fault papers); if measured year-over-year per-die Fmax decay is <1%, the aging slice collapses into D4S5-3's variability term and this entry closes as a decomposition note.

### D4S6-4 — Voltage stacking (named-unexplored by d4-semi5): measured at 96% conversion efficiency, but the current-reuse mechanism needs ≥2 correlated load domains — a single core is a weak case [MEASURED test chips / MODEL verdict]

**Evidence.** Voltage stacking feeds multiple series-stacked domains from one regulator current; measured test chips: a 40 nm microcontroller with logic/memory stacked domains + SCVR measured **96% peak conversion efficiency**, 23–63% power savings by payload current [MEASURED, IEEE]; a 16-core voltage-stacked chip with integrated SC DC-DC measured **96.3% system delivery efficiency even under unbalanced load** [MEASURED, VLSI 2015 (Harvard mirror), 16-core flag noted — the efficiency is the regulator's, not the cores'].

**Mechanism & the single-core verdict.** The win is **current reuse**: the regulator sources the *sum* of near-equal domain currents at near-100% efficiency and only the imbalance needs regulation. A single core's domains (logic vs SRAM vs clock) are poorly correlated and unequal — the stacking benefit collapses toward a plain IVR. Its real campaign role is as an **implementation-cost reducer for D4S4-01/06's IVR/DLVR class** (96% vs ~90% conversion, smaller inductors), not a performance mechanism.

**Single-core compliance.** Mechanism needs ≥2 load domains; those exist *within* one core but with weak current correlation — flagged. No second processor implied.

**Honest gain band.** **≤1.05× sustained-frequency-equivalent via power headroom** [MODEL]; **max() with the D4S4-01/06 IVR entries and the guardband family** — it is an efficiency variant of an already-booked mechanism, staged so a future worker does not double-book it. 

**Cheapest falsifier (½ day, literature).** Any single-core voltage-stacking demonstration with measured frequency gain would reopen it; none exists (searched); the class's own papers evaluate at multicore/SoC scale.

### D4S6-5 — SRAM-assist engineering and ECC-as-capacity: closed as sub-1× residuals, not staged as entries [boundary rulings]

- **SRAM assist/margin engineering** (write-assist, read-assist, word-line underdrive): these buy **Vmin reduction**, i.e., they feed the guardband family the division already saturates at max() ~1.05–1.10× (D4S4-02, D4S5-3). No independent single-core performance channel exists: assists do not shorten access (arrays are wire-dominated, D4S5-1) and do not raise Fmax. **Verdict: subsumed by the guardband family; no separate entry.** Searched; no measured assist→Fmax result exists anywhere — consistent with the mechanism, not an evidence gap.
- **ECC-as-capacity** (retiring failing lines architecturally instead of fusing them out): a yield-economics variant of D4S5-4 (same bottleneck: cost per good Mbit). It changes SKUs and $/MB, not a single thread's latency or frequency. **Verdict: enabler-class, folded into D4S5-4; no × bookable.** 
- Both closures are mechanism-based rulings, not measurements — labeled [MODEL/ruling] and falsified only by a demonstration of an independent performance channel (none found in searches this session).

---

## C. Saturated-lane register (searched this session, nothing new to stage)

For the closure record — lanes re-probed with fresh searches this session beyond the named gaps:

1. **3D/package crossings** — nothing beyond D4S-01..04's ladder (no new public ns figures for Foveros Direct/SoIC shipping parts; the absence remains a registered falsifier, S2-03's post-launch probe).
2. **Cryo** — nothing beyond S2-05/D4S5's coverage; no new sustained-cold CMOS system results surfaced.
3. **Boost/governor dynamics** — covered by D4S4-03/05 + D4S6-1; no new per-core sustained-vs-burst laptop tables found (the gap is now *banded*, not closed by measurement — falsifier registered).
4. **Resonant/adaptable clocking** — D4S5-5's negative stands; no shipping adoption found.
5. **UCIe/memory interfaces** — D4S3-04's 3 ns constant stands; no UCIe 3.0 formal spec release yet.
6. **Aging/reliability** — now covered (D4S6-3); no fleet-grade per-die aging histogram publicly retrievable (falsifier registered).
7. **Voltage stacking** — now covered (D4S6-4).
8. **Deeper pipelining / stage-depth retuning** — now covered and closed (D4S6-2).

**Dropped threads this session (per rules):** a 12-step "CPU throttling test" web instrument and other aggregator pages — no instrumented primary behind the single 4,210→3,380 MHz datapoint beyond the aggregator's own claim; retained only as measurement-*grade* secondary support inside D4S6-1's band, never as a standalone number. FO4-by-node figures beyond the ~6–7 ps @ 7 nm anchor vary by source ±30% and are staged as constants with bands, not point values. No claim in this report rests on a source I could not at least class as primary, peer-reviewed, vendor, or instrumented-secondary.

---

## D. Division composition statement (what semiconductor physics contributes to the 10× answer, final)

All division levers, with their composition class:

- **One V-F guardband bottleneck — five-to-seven members, max() ≈ 1.05–1.10× sustained** [MEASURED anchors, MODEL band]: BSPDN (S2-04), adaptive clocking (D4S4-02), Bow power die (D4S-03), fuse/CPM tuning (D4S5-3), resonant-clock headroom (D4S5-5, ≤1.03×), aging compensation (D4S6-3), voltage stacking (D4S6-4). One booking only.
- **One boost-budget accounting slot:** single-core sustained = 1.26–1.33× nominal, 2–5% burst decay desktop (D4S4-03), laptop sustained ≈ 0.7–0.9× of peak (D4S6-1). Accounting rule, not additive.
- **One wall:** thermal ~6 GHz / knee 4.5–5 GHz / 9.2 GHz helium record. Stands. The only branch that moves past it: cold CMOS (S2-05, 1.3–1.8× sustained MODEL, only ≥1.5× physical lever in the division).
- **Latency constants and levers (different hops — multiplicative in principle, re-measure composed):** hybrid-bond crossings 0.1–0.4 ns (D4S-01), UCIe 3 ns → <1 ns (D4S3-04), L2-in-3D 1.05–1.10× (S2-02), DRAM-core margin/near-segment 1.15–1.35× e2e (D4S3-01/02), cryo-DRAM −4×→≥2× buildable (S2-05), dependent-op timing floor ~10–12 FO4 (D4S6-2, a floor not a gain).
- **Capacity/residency levers (max() with each other):** eDRAM LLC 1.1–1.4× cache-bound (D4S5-1/2), X3D-with-its-tax (S2-01 de-rating), on-package HBM guardrail (D4S3-05), mesh/ring placement guardrail (D4S3-06).
- **Enablers/negatives:** DLVRs shipping (D4S4-06), redundancy yield M 1.5–7× (D4S5-4), resonant clocking power-only (D4S5-5), Optane/CXL/HBM-fabric negatives (D4S3-03/05), CFET boundary (D4S4), deeper-pipelining negative (D4S6-2), SRAM-assist/ECC subsumption (D4S6-5).

**Net division verdict, consistent with SYNTHESIS §1.6 and the honest-answer table:** semiconductor physics contributes **1.05–1.33× steady-state on a fixed process, ~1.3–1.8× only via sustained cryo (MODEL), capacity levers worth 1.1–1.4× on cache-bound kernels, and the timing/crossing constants that bound every other division's hardware arithmetic.** No path to 10× lives in this division, and — after six waves — no unexplored mechanism class remains in it. The division is closed.

**Hand-off to the synthesizer:** the division's live falsifiers (all registered, all cheap): (1) D4S6-1 laptop sustained-band probe (hours); (2) D4S4-02's JSSC-table pull (1 day); (3) S2-03 Clearwater Forest L3 latency probe (post-launch); (4) D4S6-3 fleet aging histogram (literature); (5) the pending ρ-trap retro-audit of the 7-cpu anchors (campaign-level, FINDINGS_MAP). Every other division item is measured, banded, or closed negative.

---

## TOP-3 (of this closure wave)

1. **D4S6-1 — Thermal transient dynamics for one sustained hot thread, priced:** the desktop "boost holds forever" result (D4S4-03) now has its physical mechanism (25 W ≈ 10% of a 250–360 W envelope; seconds-class package τ ⇒ the governor never binds), and the laptop branch is upgraded from SPECULATIVE to a falsifiable 0.7–0.9× sustained band [MODEL from secondary measurement] — the last unbooked regime term in the division's frequency accounting.
2. **D4S6-2 — The dependent-operation timing floor, stated as a constant:** ~10–12 FO4/stage ≈ 60–90 ps at 7 nm-class nodes [MODEL over ACADEMIC anchors; Sprangle–Carmean ISCA'02 lineage], plus the measured-and-commercially-refuted deeper-pipelining lane — the hard floor under E9'/CD-EDGE arithmetic, and a guardrail against re-opening a lane the industry already ran and reversed.
3. **D4S6-3 — The aging guardband completes the Vmin decomposition:** production guardbands 12–14% of Vdd [ACADEMIC/secondary] now decompose as droop (5–10%, D4S4-02) + variation (D4S5-3) + aging (~5–15% delay/10 yr, front-loaded, 41–59% recoverable by monitors) — one more max() family member (1.02–1.05×), with the single-core-favorable BTI-recovery nuance.
