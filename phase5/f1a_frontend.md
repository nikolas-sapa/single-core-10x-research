# F1a — CPU Front-End: Branch-Predictor Design Space Beyond TAGE (Recovery Attempt 2)

**Worker:** W1-F1a (Phase 5, Wave 1) — recovery of attempt 1 (failed: API spending limit).
**Date:** Phase 5 session (Dec 2026 per ledger timestamps).
**Inputs read:** `phase4/SYNTHESIS.md`, `phase4/NOVELTY_DB.md`, `phase5/NOVELTY_DB.md` (merged
wave-1 DB, confirmed contains **zero** F1/front-end sections — f1a/f3a/f4a/f9a/f10a/s1 all
failed on the API limit), `phase5/AGENT_LEDGER.md`, plus a grep sweep of all other wave-1
reports (`f2a…f12a`, `s2…s4`) for branch/TAGE/BTB/fetch/LSD terms.
**Method:** 12 web searches, citations chased both directions where the thread was live.
Novelty entries are **staged here, not merged** into any DB. No git. Output file only.

---

## 0. Deconfliction — what is already catalogued (checked, NOT re-logged)

From `phase4/NOVELTY_DB.md` "Already covered": µop cache, LSD, wide/dual-cluster decode,
fusion, trace cache; **TAGE-SC-L, perceptrons, LLBP, multipath/dual-path/wish branches,
branch runahead, dis/eager execution (Uht), predication**; Control-Flow Decoupling
(MICRO'12); from Phase 5 corpus: Elbrus "prepare-to-branch" split-branch ops (s3, staging
in the encoding section, adjacent not identical); check-removal as a branch/serial lever
(f8a); predication/branchless idioms on the software side are covered under SWAR/check
removal. The **entire 2019–2025 post-CBP per-branch-customization wave, the shipped-design
literature (Apple/IBM), mispredict-recovery-latency work, and the 2024–25 fetch-prefetch
papers are uncatalogued.** This lane was genuinely unscouted.

One honest finding up front: the assignment's "TARS" does not resolve to a catalogued
named design in any search — the resolvable lineage behind that name is **Tarsa et al.'s
offline-trained CNN predictor** (see D1), which seeded BranchNet and the H2P-branch
research program. The name "TARS" as a standalone predictor produced no hits in CBP2025
or anywhere else; dropped as unverifiable rather than invented into existence.

---

## 1. The measured landscape: where does the residual MPKI actually live?

**[MEASURED, academic]** Jiménez et al., *Branch Prediction Is Not A Solved Problem:
Measurements, Opportunities, and Future Directions* (arXiv:1906.08170; extended in IEEE
CAL/TACO): even a large, well-tuned TAGE-SC-L leaves a **residual ~3–5 MPKI on SPECint**,
concentrated in a tiny population of **hard-to-predict (H2P) branches** — data-dependent
branches whose outcomes correlate with *load values* or *deep, noisy* global history, not
with any branch/path history the hardware tracks. The CBP2025 field confirms the frame:
winning-class predictors at the full 192 KiB budget land at **3.40–3.47 MPKI** (Bullseye
3.4045; PIP 3.47) — i.e., **an entire competition generation moved the number by <0.1 MPKI**.

**Campaign-relevant consequence (this is the strategic sentence):** the residual MPKI is
not a *history-tracking* problem, so no amount of more-TAGE closes it. Every mechanism that
does move it changes *what information the predictor reads* (load values, program idioms,
offline training) or *removes the branch itself*. That boundary defines everything below.

---

## 2. Discoveries

### D1 — F1-01: The per-branch customization wave (offline-trained, per-branch predictors bolted onto TAGE-SC-L)

**[ACADEMIC, with published numbers]**

- **Tarsa et al.**, *Improving Branch Prediction By Modeling Global History with
  Convolutional Neural Networks* (arXiv:1906.09889): CNNs trained **offline** can predict
  many branches TAGE cannot — the outcome correlates with patterns in global history (and,
  implicitly, in the data feeding those branches) that a geometric-history table cannot
  isolate. Storage/latency of a full CNN was the blocker.
- **BranchNet** (Zangeneh, Pruett, … Jiménez, MICRO 2019): the practical instantiation —
  offline training selects *only the H2P branches*, compiles a small per-branch inference
  engine on-chip; **up to 15.7% MPKI reduction vs a large TAGE-SC baseline** with modest
  storage. This is *per-branch predictor customization* exactly as the brief asked.
- **Bullseye** (Behrendt, CBP2025, arXiv:2506.06773): 28 KB of per-branch perceptrons
  overlaying 159 KB TAGE-SC-L (192 KB budget), with a **confidence-based arbiter** that
  lets the neural override win only on branches where it consistently helps, plus update
  filtering that protects the main tables from training noise. Whole-trace MPKI
  3.4045 vs 3.4277 — small on average, but the average is not the point: the design is a
  template for **selection between predictors at per-branch granularity with an online
  arbiter**, and it beat the bigger standalone TAGE-SC-L at equal budget.
- **PIP — An Ensemble of Programming-Idiom Predictors** (Univ. of Cambridge, CBP2025):
  instead of neural nets, a set of **small "idiom trackers"** that each recognize one
  *programming pattern* (loop idioms, data-structure idioms) and predict those branches
  directly, falling back to a tuned TAGE-SC-L + Multiperspective Perceptron base.
  3.47 MPKI at 192 KiB. The idiom set is effectively **hand-curated per-branch
  customization** — the compiler's knowledge of code patterns made predictive.

- **Mechanism (shared):** the H2P tail is heterogeneous; each hard branch has its own
  private correlation (data value, idiom, deep history). One uniform predictor structure
  cannot serve all of them. Per-branch specialization (whatever the feature extractor)
  plus an arbiter is the only class that has measurably dented the tail.
- **Why missed:** Phase 4 catalogued "perceptrons" as a *class* and TAGE-SC-L as the
  endpoint; the search that produced those entries predates the post-CBP-5 wave, and
  "per-branch customization" lives in scattered CBP workshop PDFs, not surveyable venues.
- **Strongest evidence:** MICRO 2019 (BranchNet, peer-reviewed, 15.7% MPKI); CBP2025
  workshop papers with open code (Bullseye, PIP — Cambridge repository).
- **Single-core compliance:** perfect — prediction is inherently single-thread; no core
  count, no ISA.
- **Cheap falsifier:** hardware lane, so falsify at the *software translation* instead
  (below). Direct falsifier if a gem5/CBP-NG rig exists: run Bullseye's open code
  (github.com/AmpereComputing/cbp-ng simulator) on the campaign's own branch traces; kill
  if the H2P-branch MPKI cut <5% after ρ-cycle-safe trace generation.
- **T-classes:** **T1** (as hardware design guidance); the software shadow below is T2.

**Software translation (the campaign-relevant reduction, [SPECULATIVE] until measured):**
if hard branches are data-dependent, the software equivalents are (a) **eliminate the
branch** — if-conversion/branchless idioms are catalogued, so only the *new* part counts:
profile the H2P branches of the actual workload (BranchNet's own methodology, in software:
find the ~50 branches causing the residual MPKI) and hand-restructure exactly those —
data-versioning, sort-by-branch-hint, predication on ISAs that have it; (b) **JIT-side
pre-resolution** (D3 below). The 1-day falsifier: PMU-branch-miss profile of the W2/T2
kernels on Apple silicon (kperf, EV-2), list the top-10 mispredicting branches, restructure
them, paired A/B. Kill if <2% E2E.

### D2 — F1-02: What actually shipped in Apple/IBM — and what it proves

**[MEASURED, shipping silicon + reverse engineering + industrial paper]**

- **Apple M1/M2** (reverse engineering: arXiv:2502.10719, *Reverse Engineering the Apple
  M1 Conditional Branch Predictor*; M2 BTB organization, *Electronics* 14:4686, 2025):
  the conditional predictor is **TAGE-like with a very large history register** and is
  resistant to out-of-place mistraining; **mispredict penalty ≈ 13 cycles** (vs 15–20
  Intel, 11–18 Zen 4); the M1's **loop predictor reaches ~0% misprediction on
  steady loops**. Apple's front end thus answers the brief's question: what shipped is
  *TAGE + a dedicated loop predictor + a penalty-engineered front end*, not a
  predictor-selection novelty.
- **IBM z15/z16** (*The IBM z15 High Frequency Mainframe Branch Predictor*, industrial
  product paper, IEEE 9138999, 2020): a **TAGE predictor plus a local-history-based
  Statistical Corrector (LSC)** — i.e., **dynamic selection between TAGE's global-history
  prediction and a local-history corrector**, implemented under brutal frequency
  constraints (single-port memories, ≤2 accesses per prediction). IBM's published finding:
  the local-history SC alone gave gains comparable to or better than loop predictors and
  global-history correctors. This is the shipping embodiment of "per-branch dynamic
  predictor selection."
- **Why missed:** shipped-design evidence lives in industrial-product papers and
  reverse-engineering venues, which the campaign's academic-survey sweep never crossed
  into. The campaign priced the front end from the CBP lineage only.
- **Strongest evidence:** the two sources above; both measured on/by real silicon.
- **Single-core compliance:** perfect.
- **Cheap falsifier:** none needed for the historical claim; the *usable* consequence is
  the penalty number: **on 2020s shipping silicon the mispredict penalty is 10–20 cycles,
  so 1 MPKI ≈ 1–2% of cycles for a 4–5 IPC core.** That conversion constant
  (verify on the M-series rig with kperf BR_MISP_RETIRED + cycle counts, one hour) is
  what prices every branch-side lever in the portfolio and was never committed to the DB.
- **T-classes:** measurement-constant applies to **T1/T2/T3**.

### D3 — F1-03: Software-to-hardware branch pre-resolution in loops

**[ACADEMIC, arXiv:2305.08317, Goudarzi, Azimi et al., *By-Software Branch Prediction in
Loops*]** — the mechanism the brief's "loop predictors fused with LSD" points at, but from
the software side: **software passes branch outcomes to the front end ahead of fetch** —
a runtime/JIT/DBT computes the iteration pattern of a loop's branches and feeds them
forward, so the front end fetches the correct path without consulting (or being wrong in)
the conditional predictor. Measured in their evaluation on loop-heavy code with
hardware-loop-class accuracy but beyond what a hardware loop predictor covers (multiple
basic blocks, irregular trip counts).

- **Mechanism:** a loop predictor/LSD only covers *single straight-line loops that fit the
  buffer*; software pre-resolution covers the loop body the LSD misses (calls inside
  loops, multi-block bodies, data-dependent trip counts predicted by the runtime).
- **Why missed:** the campaign has no JIT/DBT-as-frontend entry; DBT appears in the DB
  only as a T3 optimizer (D4), never as a *branch-hint channel*. The mechanism requires
  believing the software can see branch outcomes before the hardware — true in any
  managed runtime, DBT, or instrumented run, false only for cold native code.
- **Strongest evidence:** the paper's measurements [ACADEMIC; simulation/prototype grade
  — flag: no shipping implementation found; treat as an open engineering opportunity,
  which for this campaign is the *point*].
- **Single-core compliance:** perfect — it is a software front-end hint on one core; the
  single-core-est branch lever found in this sweep.
- **Cheap falsifier:** ≤1 day: in the campaign's E2f probe harness (or any JIT), emit
  loop trip-count/outcome hints for the top loop nests of the W2 kernel and measure
  front-end stall cycles via kperf; kill if the hardware loop predictor on M-series
  already achieves ~0% (per D2 it does for tight loops — so the win exists only on
  irregular/multi-block loops; measure exactly those).
- **T-classes:** **T2** (managed-runtime/JIT segments), **T3** (DBT wrapper can emit hints
  for legacy binaries — composes with the catalogued DBT-as-optimizer entry as a *new,
  disjoint* service: branch outcomes, not code layout).

### D4 — F1-04: Instruction delivery: the 2024–25 fetch-prefetch generation

**[MEASURED, academic]**

- **UDP — Utility-Driven Fetch-Directed Instruction Prefetching** (Oh, Xu, Khan, Kasikci,
  Litz, ISCA 2024): scores candidate prefetches by utility inside a deep fetch-target
  queue; **+3.6% average, up to +16.1% IPC on data-center workloads**; kills useless
  prefetches that plague classical FDIP.
- **BTIP — Branch-Triggered Instruction Prefetcher** (Electronics 13:4323, 2024): triggers
  I-fetch prefetch at branch resolution; **+5.1% over FDIP** by fixing FDIP's late-prefetch
  timeliness hole after mispredicts.
- **Exposing Shadow Branches** (arXiv:2408.12592): attacks **wrong-path pollution** —
  instructions fetched down mispredicted paths evicting useful I-cache/L1D state;
  eliminates >99% of wrong-path fetch pollution for **+1.8% average** and, importantly,
  shows wrong-path fetches limit how deeply a decoupled front end can run ahead.
- **AmpereOne** (Hot Chips 2024, shipping): zero-bubble 256-entry L1 BTB, 10-cycle
  mispredict recovery — industry converging on *penalty compression* rather than
  accuracy (same conclusion as D2).
- **Why missed:** FDIP itself is 1999-vintage and the compendium's front-end entries
  (µop cache, trace cache) predate the FDIP-utility generation entirely; instruction
  prefetching as a lane was never opened (memory prefetching was, extensively — Bingo/
  Pythia/MLOP catalogued).
- **Strongest evidence:** ISCA 2024 and MDPI 2024 papers above [MEASURED, simulators].
- **Single-core compliance:** perfect — front-end-only structures.
- **Cheap falsifier:** hardware lane; the software proxy for T3 is **code layout**
  (catalogued PGO/BOLT — do not double-count). Stage as design-space evidence only.
- **T-classes:** **T3-leaning** — legacy binaries have the largest, most fragmented code
  footprints, where I-fetch misses and wrong-path pollution are worst; T1/T2 compute
  kernels with hot tight loops are LSD/i-cache-resident and gain ~0.

### D5 — F1-05: LVCP — load-value-correlated branch prediction (data-flow channel)

**[ACADEMIC, CBP2025, Man & Rottenberg et al., NCSU, *LVCP: A Load Value Correlated
Predictor for TAGE-SC-L*]**: an 18.7 KB predictor that correlates branch outcomes with
**recently loaded data values** alongside a 173 KB TAGE-SC-L, targeting precisely the
data-dependent H2P residual of §1.

- **Mechanism:** for branches like `if (x == 0)` after a load, the *value* of x, not any
  branch history, determines the outcome; LVCP hashes load-value bits into a predictor
  indexed by the branch. This is **not** load value *prediction* (catalogued negative:
  value prediction is probe-only) — it never speculates on a value; it conditions a
  branch prediction on an already-loaded value. The negative entry does not cover it, but
  the boundary must be flagged to avoid a false merge.
- **Why missed:** the DB's value-prediction negative entry plausibly caused the whole
  data-flow-correlation family to be skipped ("value-based prediction" reads as the same
  thing); it is a different mechanism with a different risk profile.
- **Strongest evidence:** CBP2025 workshop paper with exact budgets [ACADEMIC].
- **Single-core compliance:** perfect.
- **Cheap falsifier:** same CBP-NG rig as D1; additionally the software shadow is strong:
  if branch outcomes correlate with load values, then **software can compute the branch
  earlier** (hoist the load, precompute the compare — standard if the dependency chain
  allows) — fold that into D1's software falsifier.
- **T-classes:** **T1/T2** (hardware guidance); software shadow in T2.

### D6 — F1-06: Mispredict-recovery checkpointing (the penalty half of the residual)

**[ACADEMIC/INDUSTRIAL, patents 2024]** AMD JP7513527B2 (2024): *accidental branch
prediction storage* — predictions are stored opportunistically so the predictor restarts
immediately after a mispredict instead of re-walking history; Futurewei WO2024031108A3
(2024): checkpoint-state restoration tuned to shrink the redirect window. Together with
D2's shipping penalty numbers (Apple 13, Zen 4 13 common-case, AmpereOne 10), this shows
the **recovery path, not just prediction accuracy, is now an active design axis**.

- **Why missed:** the compendium prices "mispredict penalty" as a constant; nobody priced
  its reducibility. For the campaign's arithmetic (D2's conversion constant) the penalty
  is *given hardware* — but for the T3 DBT wrapper and any future ISA/firmware work, the
  recovery path is a serial-chain lever (restart latency is on every mispredict).
- **Single-core compliance:** perfect.
- **Cheap falsifier:** none software-side; log as design-space evidence.
- **T-classes:** design-space entry, **T3** via DBT-wrapper relevance only.

---

## 3. Deliverable: what could actually cut the residual 3–10 MPKI on hard branches

Ranked by campaign relevance (single-core, software-first):

1. **Measure first (1 day, do this regardless):** the D2 conversion constant — top-10
   H2P branches and their MPKI contribution on the campaign's own kernels via kperf.
   Everything else is priced against this. If the campaign's T1/T2 kernels (hash join,
   traversals, enumeration) have <0.5 MPKI total, the entire lane is dead for the
   portfolio and this report's value is the *negative* result.
2. **Software H2P surgery (D1's software shadow, T2):** for the ~dozen branches that own
   the residual, eliminate or pre-resolve them in source/JIT: data-versioning,
   predication, hoisted compares (LVCP's insight applied by the compiler).
   Expected: up to BranchNet-class 15.7% of *branch MPKI*, i.e., at 3 MPKI × 13-cycle
   penalty on a 4-wide core ≈ **~3–5% E2E ceiling** on branch-heavy segments; ~0 on
   clean numeric kernels. Honest.
3. **JIT/DBT loop pre-resolution (D3, T2/T3):** the only *new* mechanism found that
   software controls; wins only on multi-block/irregular loops the hardware loop
   predictor misses (M-series already ~0% on tight loops).
4. **What NOT to spend on:** more-TAGE research, tournament predictors, larger BTBs —
   a competition generation moved full-budget MPKI by <0.1 (§1); this is a saturated
   axis [MEASURED across CBP2025 field]. Under the saturation-cancellation law, any
   branch-MPKI technique also competes with itself: accuracy and penalty reduction hit
   the *same* stall bottleneck — use max(), not product.

**Composition-law notes:** branch-MPKI cuts are a *front-end stall* bottleneck, disjoint
from the campaign's measured layout/SIMD/batch bottlenecks → legal multiplicative terms
into the T2 portfolio arithmetic, bounded by item 2's ~3–5% ceiling. Wrong-path pollution
(D4) interacts with *memory* prefetching (the shadow-branches paper shows pollution
evicts prefetched data) — flag as a cross-bottleneck interaction the red team should
check before composing I-fetch work with data prefetch.

## 4. Dropped threads (per rules)

- **"TARS" as a named predictor** — no verifiable design found under that name; the real
  lineage is Tarsa's CNN (logged in D1). Dropped as a name.
- **CBP-NG / Ampere next-gen championship** — infrastructure, not a technique.
- **COLT / fusion-based hybrid predictors (PACT 2002)** — pre-TAGE era, superseded by the
  per-branch arbiter designs in D1; no modern numbers. Dropped.
- **Loop-prediction patents (US20240394064A1 multi-block loop count in BTB)** — patent
  describes shipping-class mechanism; no measured ratio available. Dropped per the
  unverifiable rule, noted here for the patent scout (s1's failed lane).
- **Gantep/VT-LSD NUS paper (chen2024gantepvtlsd)** — surfaced in search only; abstract
  insufficient to characterize before this report's deadline. Re-check later.

## 5. Search log (12 queries)

1. TARS dynamic branch predictor selection Tarsa → BranchNet/Bullseye lineage
2. CBP-5 2023-24 winner, residual MPKI, H2P → CBP2025 program, LVCP
3. zero-bubble fetch front end 2024-25 → AmpereOne, Shadow Branches, BTIP
4. fetch-directed instruction prefetching 2023-25 → UDP ISCA'24, FDIP lineage
5. TARS/Tarsa + IBM z series → IBM z15 predictor paper, Tarsa CNN confirmed
6. Apple M1/M2 branch predictor + LSD reverse engineering → arXiv:2502.10719, Electronics M2 BTB
7. LVCP CBP 2025 details → 18.7KB budget, NCSU
8. checkpointed predictors / mispredict recovery 2024 → AMD JP7513527B2, Futurewei WO2024031108A3
9. IBM z15 predictor design details → TAGE + local-history SC (LSC), single-port constraints
10. "TARS" in CBP2025 → not found (dropped); surfaced PIP and CBP-NG
11. Bullseye measured results → 3.4045 vs 3.4277 MPKI @192KB
12. PIP idiom predictors results → 3.47 MPKI, idiom trackers + fallback

## 6. Staged NOVELTY_DB entries (do not merge from here)

| # | Entry | Tier | Label | One-line |
|---|---|---|---|---|
| F1-01 | Per-branch customized prediction overlay (Tarsa CNN → BranchNet MICRO'19 → Bullseye/PIP CBP2025) | T1/T2 | ACADEMIC | 15.7% MPKI cut on H2P branches via per-branch offline-trained predictors + confidence arbiter; whole-trace gains small — the tail is heterogeneous, uniform predictors are done |
| F1-02 | Shipped-design evidence + 13-cycle conversion constant (Apple M1 TAGE-like + loop predictor ~0% on loops; IBM z15 TAGE + local-history SC) | T1/T2/T3 | MEASURED (silicon) | 1 MPKI ≈ 1–2% cycles on shipping cores; predictor-selection shipped at IBM as LSC; accuracy axis is saturated, penalty+per-branch axes are not |
| F1-03 | Software-to-hardware branch pre-resolution in loops (arXiv:2305.08317) | T2/T3 | ACADEMIC (prototype) | software feeds loop-branch outcomes ahead of fetch; the single-core-est branch lever; wins only where hardware loop predictor misses |
| F1-04 | 2024–25 fetch-prefetch generation (UDP ISCA'24 +3.6%/16.1%; BTIP +5.1% over FDIP; Shadow Branches >99% wrong-path pollution removal) | T3-leaning | ACADEMIC | I-fetch lane never opened in the compendium; biggest for large-code legacy binaries; interacts with data prefetch via pollution |
| F1-05 | LVCP load-value-correlated prediction (CBP2025) | T1/T2 | ACADEMIC | conditions branch prediction on loaded values — not value prediction; the data-flow channel the value-prediction negative entry does NOT cover |
| F1-06 | Mispredict-recovery checkpointing (AMD JP7513527B2, Futurewei WO2024031108A3) | T3 (design-space) | INDUSTRIAL | recovery-path latency is an active design axis; serial-chain framing for the DBT wrapper |

## 7. Top-3

1. **Measure the campaign's own H2P tail first (F1-02 constant + F1-01 method):** 1 day of
   kperf profiling prices the entire lane; if the T2 kernels carry ~0 branch MPKI the lane
   closes honestly, and if they carry 3+, a ~3–5% E2E software ceiling opens via H2P
   surgery on ~a dozen branches.
2. **The per-branch overlay class (F1-01) is the only mechanism that has measurably moved
   the residual** — and its software shadow (eliminate/pre-resolve the specific branches)
   is the campaign's actionable version; a full CBP generation proves more-TAGE is
   exhausted (<0.1 MPKI at 192 KiB).
3. **Software loop pre-resolution (F1-03)** — the only new single-core software mechanism
   in the sweep: JIT/DBT feeds loop branch outcomes ahead of fetch, covering exactly the
   loops the hardware loop predictor misses; 1-day falsifier on the existing harness.
