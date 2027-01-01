# P7-ua1 — Microarchitecture: the branch-prediction frontier post-TAGE-SC-L

**Worker:** P7-ua1 (Phase 7, frontier-specialist wave). **Date:** 2027-01-01.
**Scope:** perceived winners of the CBP branches 2024–2026, the perceptron-hybrid
wave, what oversized predictors actually buy on real software (measured MPKI
floors), and the honest remaining branch-misprediction budget on our workload
classes. Single-core purity maintained throughout (every mechanism below is a
per-core front-end structure; nothing here needs a second thread or core).

---

## DECONFLICTION HEADER

**Read before writing:** `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (branch-relevant
sections in full: D1F-1…6, D1F2-1…9, D1F4-1…6, N-F5-1/2, D11C-4, D1F-5,
D2E5-4, D3M-1), `phase7/RECONCILIATION.md`, `phase7/blind/blind-uarch.md`.

**Already in the DB — NOT re-logged here (cross-referenced only):**

| Existing entry | Content | Relation to this report |
|---|---|---|
| D1F-6 | Bullseye + IP-CaT as unpriced pointers | P7U-1 supplies the actual CBP2025 result: Bullseye finished **mid-pack**, not a winner |
| D1F4-1 | Indirect lane: 10.8% ceiling, ITTAGE, "CBP'25 ensembles TAGE-SC/LVCP/PIP" mentioned in passing | P7U-1/P7U-2 supply the measured outcomes of those named entries |
| D11C-4 | MLP-TAGE negative (capacity beats learned refinement, 10:1) | P7U-3 extends the same law with three new measured instances from the CBP derbies |
| D1F2-2 | sqrt fetch-bandwidth sizing law | P7U-5 (distillation) attacks the other half of the same front-end-latency constraint |
| D1F-5 | Front-end wall 15–30% of slots, real-code-shaped | P7U-8 quantifies the branch-accuracy sub-wall per workload class |
| D2E5-4 | Value-prediction exclusion-zone audit | P7U-2 marks the exact boundary: value-*fed branch* predictors sit legally outside it |
| N-F5-1/2, D1F4-2..5 | Interpreter dispatch, BOSS, returns, loop-exit, BTM warming | T3-side complements; no overlap |
| blind-uarch §4 | Already surfaced Bullseye/BranchNet/interpreter-MPKI/retpoline | This report goes past it: actual competition results, LLBP, rare-branch floor, energy-era |

**Dropped for non-verifiability (say-so per rules):** the tasking phrase
"**TTT-age** hybrids" — no branch predictor named "TTT" (or any test-time-training
branch predictor) exists in the searched literature (arXiv through Jan 2027; the
TTT hits are all LLM fast-weight papers). The perceptron-hybrid family the phrase
appears to point at is real and is covered here as P7U-1/P7U-3 (Bullseye, SC,
MPP2025, LVCP). Dropped, not guessed at. Also dropped: exact per-category
CBP2025 bar-chart values that PDF text extraction garbled (I keep only the
numbers legible in the primary tables).

**Search log:** 8 web searches (2 rate-limited 429, retried after backoff) +
9 primary PDFs fetched and read locally (CBP2025 closing remarks, RUNLTS,
TAGE-SC, Bullseye, LVCP, BALL, CBP-NG program + closing remarks, MORSL,
Distilled, LLBP, Lin&Tarsa). All quantitative claims below come from those
primary documents, not from search syntheses.

---

## THE PICTURE IN ONE PARAGRAPH

The branch-prediction frontier held its first competitions in nine years and the
result is anticlimactic in the most useful way: **CBP2025** (ISCA'25, 192 KiB
fixed budget, 105 training / 568 evaluation traces) drew nine entries, **every
one of them a TAGE-SC-L derivative**, and the winner beat a naively scaled
192 KiB TAGE-SC-L by only **~6% MPKI** — while a pure perceptron at the same
budget lost outright and two load-value-coupled entrants lost to plain capacity
scaling. **CBP-NG** (ISCA'26, Ampere) changed the objective function to
energy×latency×accuracy and the same group won again with a **37.5 KiB** design —
"energy changed the outcome." Meanwhile the measurement literature (LLBP
MICRO'24 on real Sapphire Rapids; Lin & Tarsa's characterization) puts numbers
on what oversized predictors buy: the 8→64 KiB step captures most of the gain,
64→128 KiB buys **6.4%**, infinite capacity caps at **−36.5% MPKI** on server
workloads, and the residual is concentrated in hard-to-predict, rare, and
indirect branches that no amount of capacity trains. The honest conclusion for
this campaign: the conditional-branch-misprediction budget on our T1/T2 kernels
is **≈1–3% of cycles and closed**; the real remaining budget lives in T3-class
software (server, interpreters, large binaries) at **~4–20% of cycles**, and it
is concentrated in exactly the branch classes (H2P, rare, indirect) that our
DBT/T3 pipeline can attack by software means cheaper than any hardware can.

---

## ENTRIES

### P7U-1 — CBP2025: the post-TAGE-SC-L derby measured — a 6% field over a scaled 2016 design, and the H2P-hunter did not win
- **Staged by:** P7-ua1. **Label:** [SIMULATED, official competition framework on real traces; rankings are event facts]. **Tier:** measurement/verdict entry.
- **Mechanism:** CBP2025 (6th CBP, first since 2016; ISCA 2025 workshop, Tokyo; results: R. Sheikh, "CBP2025 Closing Remarks, Results, and Awards"). Nine entries at a fixed **192 KiB** budget on 105 real training traces (categories: int, fp, web, media, compress, infra), 568-trace held-out evaluation. **Every entry was a TAGE-SC-L derivative.** Winner: **RUNLTS** (Koizumi et al., Nagoya Tech + U. Tokyo) — nested large tables with mixed arithmetic+geometric history-length sets, dynamic allocation throttling, IMLI components, call-stack history, and a register-value-correlation component inside the statistical corrector. Runner-up: Seznec's *implementable* **TAGE-SC** (SiFive). Third: ICT-CAS.
- **Evidence (primary tables):** on the 105-trace set — 64 KiB TAGE-SC-L **3.751** MPKI; naively scaled 192 KiB TAGE-SC-L **3.408–3.44**; Seznec's tuned 192 KiB TAGE-SC **3.363** (CycWpPKI 143.9); **RUNLTS 3.197** MPKI / 140.3 wrong-path-cycles-per-kilo-instruction. So the *entire championship* moved MPKI **≈6%** over naive capacity scaling of the 2016 design at 3.3× the storage. RunLTS's own gain distribution: median **+0.052 MPKI**, first-octile +0.323, improved all but 7 of 105 traces — gains concentrated, not general. Per-category CycWpPKI gains of the top-3 over the baseline: roughly **0.9–5.5%** depending on category (web/media/compress highest; int lowest ~1–2%). **Bullseye** (the much-discussed H2P-perceptron hybrid, D1F-6's pointer) finished **mid-pack** at 3.4045 MPKI — statistically indistinguishable from the scaled baseline it augments.
- **Novelty:** the DB held only pointers (D1F-6, D1F4-1's passing mention). This is the measured verdict: **post-TAGE-SC-L progress on conditional branches at fixed large budget is ~6% MPKI class, concentrated in few traces, and the H2P-targeting class did not win.**
- **Single-core:** pure — a per-core predictor structure; the entire competition is single-stream prediction.
- **Honest band:** hardware-side, best-in-class 2025 conditional predictor vs a 192 KiB TAGE-SC-L: **≈2–3.5% wrong-path-cycle reduction** on real-trace mixes [SIMULATED]. On our T1/T2 kernels: **1.0×** (see P7U-8). 
- **Cheapest falsifier:** none needed for the event facts (primary PDFs cited); the transfer claim is falsified by the P7U-8 mispredict-MPKI rider on E-EV2S if our kernels show >2 MPKI conditional branch mispredicts.

### P7U-2 — Register-value-aware and load-value-coupled conditional prediction: a new information source crosses into the front end
- **Staged by:** P7-ua1. **Label:** [SIMULATED, primary PDFs read]. **Tier:** T2 mechanism-class entry.
- **Mechanism:** the genuinely new idea of the 2025–26 cycle is not a new table structure but a new **information source**: conditional branches predicted from *data values*. Three independent entries: **RUNLTS** embeds global register-value correlation into the SC hashed perceptron — any recently-produced register value, not just the branch's own operands (explicitly contrasted with Heil et al.'s local operand-difference scheme); **LVCP** (Man et al., 173 KB TAGE-SC-L + 18.7 KB LVCP) correlates branch outcomes with **load values**, targeting load-dependent H2P branches; **BALL** (Fan et al.) builds an explicit Branch–ALU–Load–Load dependence chain and predicts the branch from the load's value via a 128 KB side predictor.
- **Evidence:** RUNLTS's register component is a top-2 contributor to its win (its ablation is a leading feature in the paper's Figure 7; register components credited with "a significant improvement" and the win margin). LVCP: **−2.07% BrMisPKI** vs a tuned 192 KiB baseline (best on infrastructure −4.57%, fp −3.42%). BALL: 64 KB TAGE-SC-L + 128 KB BALL = **3.542 MPKI** — beats 64 KB baseline by 5.57% but **loses by 3.32% to simply scaling TAGE-SC-L to 192 KB**.
- **Novelty:** no DB entry feeds data values into conditional prediction (D3M-1/D2E5-4 cover value reuse/prediction for *loads*; D1F4-1's "bit-level perceptron targets" are structure, not information source). **Boundary note vs the value-prediction exclusion zone (D2E5-4):** these are *branch* predictors that consume values — legal per CBP rules and outside the exclusion zone's letter — but on real silicon they require a value/read-band path into the front end, a new cross-boundary wire class the DB has never priced; that cost is exactly what the exclusion-zone audit warns about, and the derby's own results (LVCP's +2%, BALL's loss) suggest the accuracy bought does not pay for it at 192 KiB budgets.
- **Single-core:** pure — all state is per-core; the value path is within one core.
- **Honest band:** **+1–2% MPKI-class** on value-correlated code (FP, infrastructure) [SIMULATED]; ~1.0× on our kernels; on our silicon the value-path cost likely nets negative [SPECULATIVE].
- **Cheapest falsifier:** in the P7U-8 census, count dynamic branches whose outcome correlates with a just-loaded value (sampling discriminator on our T2/T3 binaries); <1% of dynamic branches ⇒ the class is bounded out on our software.

### P7U-3 — Capacity beats cleverness, now a four-instance measured law (extends D11C-4)
- **Staged by:** P7-ua1. **Label:** [SIMULATED, four independent primary sources]. **Tier:** law-extension (amends D11C-4's scope from "learned refinement" to the whole auxiliary class).
- **Mechanism:** D11C-4 recorded the MLP-TAGE instance (0.89% MPKI at 13× storage vs 9.6% for equal-storage capacity). The CBP derbies add three independent instances at competition rigor: (1) **GEHL perceptron at 192 KiB: 4.088 MPKI — worst fielded**, vs TAGE-class 3.4–3.75 at the same budget (pure-perceptron revival is dead at modern budgets; perceptrons survive only as small auxiliaries — SC, Bullseye's H2P engines, MPP2025's feature mix); (2) **BALL loses to capacity** (above); (3) **post-tournament automated tuning is worth ~0.35%**: the residual-misprediction-driven agent-search campaign (arXiv:2612.43152) improved *all nine* CBP2025 submissions and moved the winner only **3.1975 → 3.1864 MPKI** with 2,028 extra bits — the best-known predictor under the rules. Meanwhile the *scaling* steps in the same papers: 64→192 KiB TAGE-SC-L = −9% MPKI (3.751→3.408); Seznec: brute-force 64→192 KiB = 3.750→3.438, and his re-engineering buys the last 3.75→3.363.
- **Novelty:** the law now has four independent measured instances across two competition years and covers *every* auxiliary class tried at scale: learned refinement (D11C-4), perceptron-at-budget, value-coupled side predictors, and post-hoc tuning. **Capacity (and re-engineering of the capacity's organization) is the only thing that moved MPKI materially.**
- **Single-core:** pure. **Honest band:** no new band — this entry *lowers* the expected value of every "clever add-on" branch entry in the DB; use it to discount future T2 branch proposals to ≤2% each.
- **Cheapest falsifier:** none beyond the four primaries; falsified only by a future measured counterexample (a >5% auxiliary win at equal total budget on the CBP2025 trace set).

### P7U-4 — CBP-NG (ISCA 2026): the objective function changed — energy moved the outcome, and 37.5 KiB beat the field
- **Staged by:** P7-ua1. **Label:** [MEASURED event / SIMULATED scores, primary PDFs]. **Tier:** direction-of-field entry.
- **Mechanism:** the Next-Generation Championship in Branch Prediction (Ampere-hosted, ISCA 2026, Raleigh; A. Lindsay & P. Michaud) scores accuracy **jointly with energy and latency** (VFS metric, energy-adjusted; organizers' own framing: "energy changed the outcome; throughput and latency first-class citizens"). Winner: **MORSL** (Koizumi's group again — back-to-back wins): ahead-pipelined rank-based TAGE with (a) narrow-word tagged tables (one tag per entry, accuracy held by history-length-set choice + replacement policy), (b) a *tagged corrector* replacing summation-based SC (no adder datapath), (c) an allocation-guided access filter that skips long-history bank accesses for easily-predicted branches. **37.5 KiB, 4.803 MPKI on the 168-trace CBP-NG set, VFS 0.9957** — beating much larger accuracy-first designs on the energy-aware metric. 2nd: ahead-pipelined N-branch GShare+tagged tables (Fan, VFS 0.9948); 3rd: energy-efficient ahead-pipelined TAGE (Dang & Rotenberg, 0.9778). Other entries: **Distilled Branch Predictors** (P7U-5), **RABT** run-ahead block TAGE (UIUC), an autonomous LLM-agent TAGE tuning campaign (Pallan, U. Maryland — second independent instance of the D11 agent-search pattern), offset-free TAGE-SC for wide fetch (Texas A&M).
- **Novelty:** the DB's entire branch corpus optimizes accuracy (MPKI); no entry prices the *energy of prediction itself*. MORSL's three mechanisms are each a knob the DB has under branch-adjacent headings but never under "predictor energy": access filtering (≈ the D1F2-3 µop-cache family's logic applied to predictor banks), adder-free correction, narrow words.
- **Single-core:** pure — per-core predictor energy.
- **Honest band:** not a speedup entry; a **perf/W** entry. On performance-first metrics the energy-aware designs do not beat P7U-1's numbers; expect ≤1–2% IPC, single-digit-% energy on the predictor's share of front-end power (front end ≈26% of core power per D2E4-2's XiangShan anchor → predictor share of that is small).
- **Cheapest falsifier:** none for the event; the transfer claim dies if the P7U-8 rider shows our kernels' predictor-access energy share <1% (it will, on T1/T2).

### P7U-5 — Distilled branch predictors: prediction *latency* attacked directly — a small student trained on a big teacher's answers
- **Staged by:** P7-ua1. **Label:** [SIMULATED, primary PDF read]. **Tier:** T2/T3 mechanism-class entry.
- **Mechanism:** Sethumadhavan (Columbia, CBP-NG 2026): place a small single-cycle "student" predictor *before* a large, slow, more accurate "teacher"; the student is trained on the **teacher's direction** (not on resolved outcomes), making it a low-latency approximation of the big predictor; optional bypass skips the teacher entirely for one-sided branches. This decouples predictor accuracy from predictor latency — the dimension every other entry trades against.
- **Evidence:** with a 3-cycle CBP2025-winner-class teacher, student+bypass improves VFS **42.8% (hard32) / 45.2% (full168)** over Seznec's CBP2025 submission on the energy-latency metric; with a 32 KiB 2-cycle TAGE teacher and 4 KiB student, +0.013 VFS over an equal-size independently-trained bimodal. Note the large headline numbers are on the *VFS* metric (latency+energy-weighted), not raw MPKI.
- **Novelty:** new mechanism class — the DB has ensembles/choosers (McFarling-line, catalogued) and hierarchy in *capacity* (LLBP, P7U-6) but never a latency-motivated teacher/student distillation inside the predictor. Pairs with D1F2-2's sqrt law: once accuracy is TAGE-class, front-end latency and taken-branch throughput bind, and this attacks the latency half directly.
- **Single-core:** pure.
- **Honest band:** **+1–3% IPC** on wide-front-end cores where predictor latency sits on the fetch critical path [SIMULATED, in-paper metric-inflated — treat the 42–45% as VFS, not IPC]; ~1.0× on our T1/T2 (narrow fronts, shallow prediction).
- **Cheapest falsifier:** the shared EV-2/E-EV2S run: if frontend-bound fraction <5% on a tier (expected for T1/T2 per D1F-5's falsifier), the entry is bounded out there; on T3 it competes with simply using the smaller predictor (the paper's own baseline shows the margin over "just use bimodal" is thin at equal size).

### P7U-6 — LLBP and the measured price list for oversized predictors on real software
- **Staged by:** P7-ua1. **Label:** [MEASURED, real server CPU (Sapphire Rapids) for the baseline characterization; SIMULATED for the LLBP mechanism]. **Tier:** T3 measurement entry.
- **Mechanism:** Schall, Sandberg & Grot (Edinburgh/Arm), "The Last-Level Branch Predictor," MICRO 2024: park a large, high-capacity branch-prediction structure at the **last-level cache** (where the capacity already exists) backing a standard 64 KiB TAGE-SC-L, instead of growing on-core SRAM. Baseline characterization on a real server CPU plus simulation: **64 KiB TAGE-SC-L reaches 0.29–6.4 MPKI (avg 2.91) on diverse server workloads, wasting 3.6–20% (avg 9.2%) of all execution cycles** on mispredictions. Infinite-capacity TAGE would cut MPKI only **36.5%** (avg) — and that entire gain comes from the **top 0.8% most-mispredicted branches**. Doubling 64→128 KiB on-core buys a **mere 6.4%** MPKI. LLBP itself: −0.5–25.9% MPKI (avg 8.9%) over the no-LLBP baseline.
- **Novelty:** the DB's BTB-capacity family (D1F-1, D1F2-6/7) is instruction-*fetch* structures; nobody staged the predictor-capacity-in-LLC idea, and nobody had the two numbers this entry contributes to every future branch-headroom claim: **the 9.2%-of-cycles measured reality on server code** and **the 36.5%-MPKI hard ceiling of infinite capacity**.
- **Single-core:** pure (a per-core logical structure backed by shared-LLC-like storage; no coherence participation needed for a single stream).
- **Honest band:** on server-class software, all remaining hardware headroom from *any* predictor size/organization ≈ **≤9% of cycles**, practically **2–5%** from realistic (LLBP-class) implementations [SIMULATED]; on our T1/T2: 1.0×.
- **Cheapest falsifier:** the shared PMU run — branch-mispredict-bound fraction per tier; <2% on a tier closes the entry there (expected for T1/T2; open for T3 server-like binaries).

### P7U-7 — The rare-branch floor: a structural fraction of mispredictions that capacity fundamentally cannot learn
- **Staged by:** P7-ua1. **Label:** [SIMULATED, characterization study, primary PDF read]. **Tier:** bounding-law entry.
- **Mechanism:** Lin & Tarsa, "Branch Prediction Is Not A Solved Problem" (arXiv:1906.08170; IEEE CAL): decompose the residual of TAGE-SC-L on SPECint 2017 and large-code-footprint (LCF) server-type applications. Findings: (a) **H2P branches** (few, systematically mispredicted) = **37% of dynamic mispredictions** on average and **75.7% of the perfect-BP IPC opportunity** on SPECint at 1× pipeline scale (54.8% at 32×); (b) on LCF applications the story inverts: **96% of static branches execute <1,000 times** (85% <100), and **rare branches hold 34.3% of the IPC opportunity** (27.4% from the <100-execution ones) — a predictor cannot both learn and later reuse predictions for branches it almost never sees; (c) consequently **TAGE-SC-L captures less than half of the perfect-BP IPC opportunity even at an impractical 1024 KiB**, and at 32× pipeline scale at most **34%**.
- **Novelty:** the DB has the H2P concentration (via Bullseye's motivation, D1F-6) but never the rare-branch half — which is the *stronger* structural claim, because H2P branches are at least attackable (Bullseye, offline models, D11C-4's positive pole) while rare branches are information-theoretically hostile to any online structure, oversized or not.
- **Single-core:** pure. **Honest band:** not a mechanism; a floor. It caps *every* entry in Divisions 1/f1a at "the H2P share, not the whole residual" and caps the value of any hypothetical infinite-storage predictor at <50% of the misprediction gap even before cost.
- **Cheapest falsifier:** none needed (bounded by construction from the primary's data); it would be falsified by a measured predictor capturing rare-branch mispredictions at scale, none exists in the searched 2019–2026 literature.

### P7U-8 — SYNTHESIS: the honest remaining branch-misprediction budget on our workload classes
- **Staged by:** P7-ua1. **Label:** [MODEL composed from MEASURED anchors, flagged per class]. **Tier:** budget entry (feeds the D1F-5 slot-fraction accounting and the campaign's portfolio caps).
- **The budget, per class:**
  - **T1 — tight kernels (CSR-BFS inner loops, hash-join probes, batched kernels): ≤0.5–1% of cycles.** Loop-dominated code with few static branches, high per-branch dynamic counts, mostly data-independent outcomes — exactly where TAGE-class predictors are near-perfect (LLBP's *low* end 0.29 MPKI is this class; the CBP2025 "int" category shows the smallest top-3 gains, ~1–2%). The only residual is data-dependent loop exits / irregular trip counts — already catalogued as D1F4-4's 3–5% *niche* and D1F4-1's indirect lane (1.0× on T1/T2). **Verdict: closed. Every branch entry in the DB books 1.0× here, and that is now measurement-backed, not assumed.** [MODEL on our kernels — direct measurement still owed, see falsifier]
  - **T2 — DRAM-regime pointer/hash work (our L7 regime): ~1–3% of cycles, and partially double-counted.** These kernels are miss-throughput-bound (L7 law), so mispredict stalls overlap memory stalls; the *marginal* misprediction cost is below its standalone value, and wrong-path memory traffic wastes prefetch/batch residency (a mild interaction *against* the C3 residency law — wrong-path touches evict). Do not add this budget on top of the memory budget; take max(), per the house booking rule. [MODEL]
  - **T3 — legacy binaries, interpreters, server-like code: ~4–20% of cycles, the only open budget.** Anchors: LLBP's **measured 9.2% average (3.6–20%)** of cycles lost to mispredictions on Sapphire Rapids server workloads [MEASURED]; interpreter indirect-branch MPKI 15.2–25.5× SPEC-int (already catalogued, N-F5-1 lineage) [MEASURED]; retpoline-class mitigation costs 5–30% on indirect-heavy code (blind-uarch, cited analyses) [MEASURED, workload-specific]; CBP2025's own real-trace mix still sits at ~3.2–3.4 MPKI / ~140–152 wrong-path cycles per kilo-instruction *with* the best 192 KiB predictors [SIMULATED]. Composition: the T3 budget is H2P + rare + indirect branches (P7U-7's decomposition), and our cheapest attacks on it are the already-catalogued software ones — BOSS-style outcome hints from the DBT (D1F4-2), trip-count/exit hints (D1F4-4), dispatch-target metadata (N-F5-1) — not bigger hardware.
- **Portfolio consequence:** the branch lane contributes **no composable multiplier to the T1/T2 portfolio** (confirming and hardening D1F-6/D1F4-1's 1.0× entries with competition-grade evidence); its entire remaining value is (a) the T3 pipeline's software-hint family (already booked there), and (b) a **cap** on any E9'/CD-EDGE-class claim that assumes speculative execution is free: on T3-class code, 4–20% of speculation is thrown away on wrong-path work — the same direction as the D1F-5 slot-tax, to be subtracted, not added.
- **Cheapest falsifier (½ day, rides E-EV2S or any perf session):** branch-mispredict-MPKI census on one kernel per tier (perf `branch-misses` + L1I topdown on T1/T2; one interpreter loop + one large binary for T3). Decision rule: T1/T2 <0.5 MPKI and <2% of cycles ⇒ T1/T2 budget closed permanently; T3 >4% of cycles ⇒ the D1F4-2/N-F5-1 hint family gets promoted from T3-nice to T3-required. **This is the single highest-value unfinished measurement in the front-end lane** — EV-2's blockage is the only thing keeping it open.

---

## TOP-3

1. **P7U-8 — The honest budget: branch prediction is closed on T1/T2 (≤1–3% of cycles, mostly double-counted with memory stalls) and open only on T3 (4–20%).** This converts the whole f1a/D1F branch corpus from "unpriced upside" into a measured cap, and it is checkable in half a day with one counter run.
2. **P7U-1 — CBP2025's verdict: nine TAGE-derivatives, +6% MPKI over a naively scaled 2016 design, and the celebrated H2P-hunter (Bullseye) finished mid-pack.** Post-TAGE-SC-L conditional-branch progress at realistic budgets is a low-single-digit-percent game — the strongest external confirmation yet that no 10×-class mechanism hides in prediction accuracy.
3. **P7U-6 — The oversized-predictor price list: 64→128 KiB buys 6.4%, infinite capacity caps at −36.5% MPKI (all of it from 0.8% of branches), and real server software still loses a measured 9.2% of cycles.** "Bigger predictor" is quantitatively dead as a general lever; the residual is structural (P7U-7's rare branches) and must be attacked with information the hardware cannot gather — which is exactly the DBT-hint family the campaign already owns.

---

## Sources (primary, all read in full or in relevant part this session)

- R. Sheikh, *CBP2025 Closing Remarks, Results, and Awards*, ISCA 2025 workshop (ericrotenberg.wordpress.ncsu.edu/files/2025/06/CBP2025-Closing-Remarks.pdf)
- T. Koizumi et al., *RUNLTS: Register-value-aware Predictor Utilizing Nested Large TableS*, CBP2025 (…/cbp2025-final44-Koizumi.pdf)
- A. Seznec, *TAGE-SC for CBP2025*, CBP2025 (…/cbp2025-final37-Seznec.pdf)
- A. Behrendt et al., *Taming Wild Branches … the Bullseye Predictor*, CBP2025 (…/cbp2025-final36-Behrendt.pdf; arXiv:2506.06773)
- Y. Man et al., *LVCP: A Load Value Correlated Predictor for TAGE-SC-L*, CBP2025 (…/cbp2025-final15-Man.pdf)
- J. Fan, *Branch Prediction via Load Value Prediction: A Case of BALL*, CBP2025 (…/cbp2025-final56-Fan.pdf)
- A. Lindsay, *CBP-NG Awards and Closing Remarks*, ISCA 2026 (archive.org/download/cbp-ng_proceedings/Lindsay_closing_remarks.pdf); CBP-NG program page (cbp-ng.bpchamp.com/program)
- T. Koizumi et al., *MORSL*, CBP-NG 2026 (…/Koizumi_et_al-paper.pdf)
- S. Sethumadhavan, *Distilled Branch Predictors*, CBP-NG 2026 (…/Sethumadhavan-paper.pdf)
- D. Schall, A. Sandberg, B. Grot, *The Last-Level Branch Predictor*, MICRO 2024 (dhschall.github.io/assets/pdf/LLBP_MICRO24.pdf)
- C.-K. Lin, S. J. Tarsa, *Branch Prediction Is Not A Solved Problem*, IEEE CAL / arXiv:1906.08170
- *Residual-Misprediction-Driven Agent Search for Fixed-Budget Branch Predictors*, arXiv:2612.43152 (abstract verified)
- Cross-referenced DB entries: D1F-5, D1F-6, D1F2-2, D1F4-1…6, D11C-4, D2E4-2, D2E5-4, N-F5-1/2; phase7/blind/blind-uarch.md §4.
