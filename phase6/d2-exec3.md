# PHASE 6 — DIVISION 2 (EXECUTION ARCHITECTURE), WORKER d2-exec3

**Worker:** d2-exec3.
**Date of search session:** 2027-01-01 (session wall-clock).
**Division:** Execution architecture — memory-dependence prediction & speculation,
slice-execution latency tolerance, CRIB follow-ups, and the dependency-tracking +
checkpoint-recovery hardware bill for the CD-EDGE proposal (D2E-3, d2-exec1).

**Mission:** (1) the memory-dependence-prediction literature in depth (store sets
and successors), (2) measured gains of speculative memory disambiguation,
(3) latency tolerance via slice execution, (4) the CRIB follow-up literature,
(5) what dependency-tracking hardware CD-EDGE (phase6/d2-exec1.md, entry D2E-3)
would actually need, and (6) what the checkpoint-recovery literature says about
its cost. All judged for ONE core, no algorithm change.

## What I read before searching (rule 1)

1. `AGENTS.md` (evidence classes, T1/T2/T3, purity rule, no-git rule).
2. `FINDINGS_MAP.md` in full (graded findings; f4a relaunch-hole note).
3. `phase4/NOVELTY_DB.md` in full (87 lines; the "memory rename/disambiguation"
   generic listing under Window/scheduling — the only prior-art hook this
   division's topic has anywhere in the repo).
4. `phase5/NOVELTY_DB.md` — targeted greps + reads: checkpoint, CRIB, window,
   runahead, slice, wakeup, scheduler, speculation, store/dependence terms.
5. `phase6/NOVELTY_DB.md` — Division 2 section in full (merged D2E-1…D2E-5),
   Division 3 (D3M-1 Constable/Apple-LVP), merge ledger, deconfliction status.
6. **Sibling reports read in full:** `phase6/d2-exec1.md` (CD-EDGE design, Trace
   Processors, WaveScalar, CPROB, saturation-law booking rule) and
   `phase6/d2-exec2.md` (AVD, runahead variant family, DVR/SVR, DCE, iCFP,
   speculative scheduling, SLAP/LAP, Rock scout, WDDD'07 baseline fragility).
7. Primary PDFs fetched and text-searched this session: Chrysos & Emer ISCA'98
   (store sets), Sethumadhavan et al. MICRO'03 (scalable disambiguation),
   Akkary/Rajwar/Srinivasan TACO'04 (resource-efficient checkpoint architecture).
8. Repo-wide greps for store-set/MDP terms across `optimization_techniques/`,
   `literature_review/`, `phase2/`, `phase3/`, `architecture/`, `modeling/`:
   **zero hits** — the entire MDP lineage is uncatalogued.

## Method (search count)

17 web-search queries (1 rate-limit event — two parallel queries returned HTTP
429; backed off 45 s and retried one, per rule 4), plus 2 Semantic Scholar API
citation-graph pulls (CRIB's citing papers, twice, with abstract fields), plus
3 primary-PDF downloads via curl + `pdftotext` for quoted numbers, plus 2 API
single-paper lookups. All quoted numbers below come from the primary PDFs or
the cited venue records; where only a search summary carried a number and no
primary source was confirmed, the item is labeled POINTER/UNVERIFIED and never
staged as a finding.

## 0. DECONFLICTION STATEMENT — what is catalogued and NOT re-logged

Checked against all sources above. The following exist in the repo and appear
below only as anchors, never as new findings:

- **CPR checkpoints / CPROB / Trace Processors / WaveScalar / CD-EDGE** —
  d2-exec1 (merged as D2E-1…D2E-5 in `phase6/NOVELTY_DB.md`).
- **Runahead + variants, AVD, DVR/SVR, front-end DCE, iCFP, speculative
  scheduling, SLAP/LAP, Rock scout, WDDD'07 baseline warning** — d2-exec2
  (staged; pending merge).
- **CFP/SLICC, Load Slice Core, Forward Slice Core, CRIB (original), Freeway,
  CFD, DiAG, kilo-instruction windows, Pajuelo kilo×prefetch, memory rename
  (generic), critical-path scheduling, speculative VA→PA, Ravenel HPCA'25** —
  phase4 DB, phase2 lanes, phase4/D3.
- **Value prediction — excluded/negative class** (probe-only, phase4 DB): the
  MDP entries below are carefully bounded against it — store-set-class
  prediction is *violation-history* prediction (PC-indexed order metadata),
  not value prediction; Tyson & Austin's load-value combination is flagged,
  not logged, for exactly this reason.
- **SMT-as-single-thread — excluded class** (phase4 DB): the helper-thread /
  pre-execution lineage (Dundas & Mudge; ASPLOS'02 compiler pre-execution) is
  purity-flagged accordingly (§8), not logged as a lever.

The uncatalogued space this report fills: the **entire memory-dependence-
prediction and speculation literature** (the phase-4 header's two words
"memory rename/disambiguation" contain no entry, no citation, no number),
the **CRIB follow-up record**, and the **checkpoint-allocation/release cost
literature** beyond the COVHD table d2-exec1 already staged.

---

## 1. STAGED ENTRY D2E3-1 — Store sets: the catalogued phrase with no catalogued paper [ACADEMIC]

- **Source:** Chrysos & Emer, "Memory Dependence Prediction using Store Sets",
  ISCA 1998. Primary PDF retrieved and read this session.
- **Mechanism:** two small tables — a 4K-entry Store Set ID Table (SSIT,
  store-PC → store-set ID) and a 128-entry Last Fetch Table (LFST, per-SSID
  last-store PC) — plus a per-load store-set accumulator. A load's accumulated
  SSID+last-store form a pair; the load waits only on that store (if in
  flight). Violations add the offending store to the load's set. Cyclic
  clearing every ~1M cycles bounds staleness.
- **Measured (primary PDF):** near-optimal vs a perfect-predictor bound on
  SPEC95 with a 128-entry IQ / 8-issue model; average **34% better, up to 100%
  better, than the IBM-patent store-barrier cache** at practical sizes; the
  known failure mode is set aliasing on multi-consumer loads (applu −14%);
  naive speculation causes 0–7% of dynamic loads to violate.
- **Novelty vs DBs:** the repo contains the *phrase* "memory
  rename/disambiguation" (phase4 header) and zero store-set content anywhere
  (greps returned no hits in any phase). Not value prediction — it predicts
  *which stores a load must wait for* (order metadata), so it does not touch
  the excluded class.
- **Single-core applicability:** exact — per-PC tables, one core, one stream.
- **Honest gain band:** the paper's own headline is *near-optimality*, not a
  standalone speedup; the disambiguation *opportunity* (perfect vs
  no-speculation) in their config is benchmark-dependent and largest for
  pointer/alias-heavy code. For the campaign: this is an **enabler entry** —
  it is the cost basis for CD-EDGE's memory-edge tracking (§6) and the honest
  bound on how much speculative-window performance exists *beyond* what an
  Apple/Intel-class core already harvests (see D2E3-7). Standalone band:
  ~1.0–1.1× on modern cores (mostly already harvested), larger only on
  in-order/large-window retrospects.
- **Implementation cost:** ~4K×(SSID+flags) + 128×PC ≈ 32–64 KB-class; already
  standard in every aggressive OoO design.
- **Cheapest falsification:** none needed for the citation itself; the
  falsifiable form is D2E3-5 (what is *left* of the MDP opportunity on
  shipping silicon).

## 2. STAGED ENTRY D2E3-2 — The store-set successor lineage: color sets / speculation levels, and the patent pole nobody logged [ACADEMIC]

- **Sources:** Önder & Gupta, "Cost Effective Memory Dependence Prediction
  using Speculation Levels and Color Sets", HPCA 2002 (confirmed, IEEE Xplore
  1106021); the **patent pole** identified from the ISCA'98 related-work
  section: Steely et al. (DEC) patent on tag-ordered load speculation around
  stores, and Hesson et al. (IBM) patent on the store-barrier cache — the
  pre-paper industrial prior art the campaign's patent hunt (s1, failed) never
  reached.
- **Mechanism (color sets):** instead of store-set IDs, classify each
  load/store at runtime into a *speculation level* ("color"); dependence is
  enforced by ordering instructions sharing a color, which shrinks state and
  serializes the conflict check.
- **Measured (confirmed via venue records):** at **small table sizes**,
  up to **21% (FP) / 18% (int) better than store sets** (harmonic means,
  SPEC95). The important structural point for this campaign: *the MDP
  tradeoff axis is table size vs violation cost*, and the winner flips at
  small state — relevant to any low-cost dataflow-window core.
- **Novelty vs DBs:** uncatalogued (zero repo hits); complements d2-exec2's
  SLAP entry (address prediction) — color sets/MDP predict *order*, LAP
  predicts *address*.
- **Evidence class:** [ACADEMIC] (their simulation; venue-confirmed numbers
  from the publication record, not from a fetched PDF — treat the 21/18% as
  author-reported).
- **Single-core applicability:** exact.
- **Honest gain band:** 1.0–1.1× standalone; its role is the low-state point
  on the MDP design curve for CD-EDGE-class windows.
- **Implementation cost:** small (sub-1K-entry class at the interesting
  operating point).
- **Cheapest falsification:** reuse the D2E3-5 harness; compare store-set vs
  color-set at fixed ≤1K-entry budget on our pointer kernels; kill if the two
  curves are within 3% at equal state.

## 3. STAGED ENTRY D2E3-3 — Scalable disambiguation structures: Bloom-filtered LSQ is the answer to "can a 4K window afford sequential semantics" [ACADEMIC]

- **Source:** Sethumadhavan, Desikan, Burger, Moore, Keckler, "Scalable
  Hardware Memory Disambiguation for High ILP Processors", MICRO 2003 (IEEE
  Micro 2004 version). Primary PDF retrieved and read.
- **Mechanism:** replace associative LSQ scaling with hash/Bloom-filter
  structures — **search filtering** (Bloom filter decides whether the LSQ
  search happens at all) and **state filtering** (address predictors + Bloom
  filters buffer only predicted-dependent instructions, allowing the load
  queue to be eliminated for small windows).
- **Measured (primary PDF):** search filtering **avoids up to 98% of
  associative LSQ searches**; state filtering eliminates the load queue
  "with only minor performance reduction for small instruction window
  machines"; Itanium-2's ALAT (32-entry fully associative) cited as the
  shipped near-analog.
- **Novelty vs DBs:** uncatalogued. It is the *third* leg CD-EDGE's complexity
  argument rests on (CPR deletes ROB cost; EDGE firing deletes wakeup CAM;
  this deletes the LSQ CAM) — d2-exec1's §3.1 never priced the LSQ side.
- **Evidence class:** [ACADEMIC] (simulation; power/latency modeling).
- **Single-core applicability:** exact — core-private structures.
- **Honest gain band:** not a multiplier; a **complexity/energy enabler** that
  removes the third timing-critical CAM from the CD-EDGE cost model. Its
  absence was an unpriced hole in D2E-3's feasibility case; its presence
  strengthens the case.
- **Implementation cost:** Bloom filters are among the cheapest structures in
  the pipeline (kilobits, no CAM).
- **Cheapest falsification:** in the d2-exec1 §3.6 gem5 stage, configure the
  2K-window checkpointed dataflow core *with* Bloom-filtered disambiguation;
  if LSQ access latency no longer appears in the critical path report, the
  third CAM is retired and the frequency argument holds.

## 4. STAGED ENTRY D2E3-4 — CRIB follow-ups: one paper, then the field left (and where it went) [ACADEMIC, field-level null]

- **Sources:** Semantic Scholar citation graph for CRIB (ISCA 2011,
  DOI:10.1145/2000064.2000068) — complete citing list pulled this session:
  DiAG (ASPLOS 2021), MESA (ISCA 2023), plus small derivatives: "Analyzing
  the Soft Error Resilience of the CRIB Microarchitecture" (2012, workshop
  grade), "Timing Speculation in Multi-Cycle Data Paths" (IEEE CAL 2017),
  "Aggressive Slack Recycling via Transparent Pipelines" (ISLPED 2018,
  Lipasti group).
- **Finding:** **no performance-scaling successor to CRIB was ever published
  by its own group or anyone else.** The lineage split into (a) reliability
  (CRIB's in-place latched execution is soft-error-friendly), (b) timing
  speculation (transparent-latch slack recycling — a different lever), and
  (c) offload (DiAG/MESA reuse the row/loc structure as a spatial offload
  path). The consolidated-rename/issue/bypass core never got a second
  performance paper, a production evaluation, or a cancellation note — it is
  field-level abandonment like CPR's (d2-exec1's CPROB observation), and it
  strengthens the same why-missed argument for CD-EDGE.
- **Novelty vs DBs:** the repo logs CRIB only as the original ISCA'11 entry;
  the follow-up record (and its null) is uncatalogued.
- **Evidence class:** [ACADEMIC] for the derivative papers; the *absence*
  claim is [ACADEMIC, systematic — full citation graph examined].
- **Single-core applicability:** exact (CRIB is a single-core mechanism).
- **Honest gain band:** none (null/absence entry).
- **Cheapest falsification:** none needed; DB editor should append one line to
  the CRIB entry: "no follow-up performance literature exists as of 2027;
  derivatives are reliability/slack/offload only."

## 5. STAGED ENTRY D2E3-5 — Speculative memory disambiguation on shipping cores: the opportunity is already partially harvested, and the *rest* is what CD-EDGE can claim [VENDOR/MEASURED + MODEL]

- **Sources:** Intel Core microarchitecture white paper ("Inside Intel Core
  Microarchitecture and Smart Memory Access", 2006) — speculative
  disambiguation ("memory disambiguation") shipped in Conroe-class cores,
  mechanism vendor-documented, **gain never isolated publicly** (white paper
  credits the whole Smart Memory Access package, not the disambiguator);
  Itanium-2's 32-entry ALAT (per Sethumadhavan MICRO'03 §2); Apple's Load
  Address Predictor (d2-exec2 D2E2-8, S&P 2025 — order-side sibling already
  staged there; this entry is the *store-order* side).
- **Mechanism/finding:** every shipping aggressive core since ~2006 implements
  some form of load-before-store speculation with violation replay; therefore
  **the classical MDP gain (store sets vs conservative scheduling) is NOT
  claimable headroom on a modern reference core.** What *is* claimable:
  (a) the disambiguation headroom that opens only at window sizes (≥2K) where
  shipped predictors were not sized to operate (Chrysos & Emer's own evaluation
  context — large windows); (b) violation *recovery* granularity — shipped
  cores replay conservatively (segment/squash), the literature's
  selective-recovery results (TACO'04, below) show most of the penalty is
  recoverable; (c) in-order cores (T3, DBT, dataflow windows) where MDP
  hardware is simply absent today.
- **Novelty vs DBs:** uncatalogued as a *bounding claim*. This is the
  honesty-counterpart to d2-exec2's SLAP entry: it caps every
  "add memory-dependence speculation" line in the portfolio at what a
  Conroe/M3-class machine has not already taken.
- **Evidence class:** [VENDOR, mechanism] + [MEASURED for shipped existence];
  the residual-headroom split is [MODEL].
- **Single-core applicability:** exact.
- **Honest gain band:** on the repo's M3 reference: **~1.0× for classical MDP
  (already shipped)**; the claimable forms are the window-scaling and
  recovery-granularity variants, booked inside CD-EDGE's band (§6), not as a
  separate multiplier.
- **Implementation cost:** n/a (bounding/rule entry).
- **Cheapest falsification:** the d2-exec2 §8 microbenchmark generalizes:
  delta-predictable vs delta-random chases measure the LAP side; the
  order-side analogue is a store-after-load microbenchmark with
  falsely-conflicting vs truly-conflicting dependence, run at high load
  (fills the store queue) — a measurable replay-latency gap evidences what
  the shipped predictor still pays. One day, kperf counters.

## 6. THE ANALYSIS ENTRY D2E3-6 — CD-EDGE's dependency-tracking hardware bill, from the literature [THEORETICAL, component-priced]

**What CD-EDGE (d2-exec1 D2E-3) actually needs to track dependencies, entry by
entry, with the literature that prices each:**

| # | Needed structure | Why CD-EDGE cannot avoid it | Prior art that prices it | Cost signal |
|---|---|---|---|---|
| 1 | Register-lane tag fabric + direct-target delivery | The dynamic DFG construction (DiAG/CRIB-class) IS this structure; it replaces wakeup CAM, not the dependence store | CRIB ISCA'11 (rows/locs, combinational); DiAG ASPLOS'21 | CRIB demonstrated OoO-class IPC with no CAM scheduler; the structure is the design's premise, already in D2E-3 |
| 2 | **Memory-edge tracker: store-set-class SSIT/LFST sized to the window** | Loads inside a dataflow window still carry memory edges; without MDP the window either stalls (no speculation) or violates (naive) — Chrysos & Emer showed both extremes are severe in exactly the large-window regime CD-EDGE targets | Chrysos & Emer ISCA'98; Önder & Gupta HPCA'02 for the small-state variant | 4K SSIT + 128 LFST ≈ 32–64 KB-class; near-optimal in their 128-IQ/large-window eval; color sets match it at ≤1K entries |
| 3 | Store-to-load forwarding path decoupled from the (deleted) ROB ordering | A checkpointed window retires region-granularly; stores must forward to dependent loads across regions | CPR's **hierarchical store queue** (TACO'04 §4.2: first-level small STQ for fast forwarding + second-level for capacity); TACO'04: ≥128-entry store queue needed for near-ideal 2K-window performance | Priced in TACO'04; the hierarchical design exists and is measured |
| 4 | **LSQ search-cost relief** | The one CAM d2-exec1's design never priced: disambiguation searches scale with window; at 2K entries a monolithic LSQ CAM is a frequency wall of its own | Sethumadhavan MICRO'03 (Bloom search filtering: up to 98% of searches avoided; state filtering can eliminate the LQ) | Kilobit-class filters; removes the third CAM |
| 5 | Checkpoint allocator + rename-map snapshots | Recovery unit of the design (≤8 live checkpoints, COVHD 9–32 insn) | CPR MICRO'03 (measured COVHD tables); **Golander & Weiss, "Checkpoint Allocation and Release", TACO 2010** (adaptive allocation keyed to LLC misses + rollback history: +6.8% int / +2.2% fp, no branch-confidence estimator needed; out-of-order checkpoint release evaluated) | The allocation *policy* is the open knob, and 2010's answer is adaptive-by-event, not branch-confidence-gated |
| 6 | **Violation-recovery coupling: MDP state must survive checkpoint restore** | SSIT/LFST are PC-indexed *history*, not ROB-indexed state — they are checkpoint-safe by construction [THEORETICAL, this report's design observation]: after a rollback, the violation history remains valid, so CD-EDGE does not pay re-learning; but the *load-wait* metadata in-flight at the fault must be re-derived with the re-fired wave | Chrysos & Emer (cyclic clearing bounds staleness; table state is algorithmic, not pipeline state) | No new hardware; a design invariant to be asserted in simulation |
| 7 | Predicate/control bypass (CFD pipe, already in D2E-3) | Branch resolution must not wait on the dataflow window | CFD MICRO'12 (+43%, catalogued) | Catalogued |

**The one genuine design gap this literature exposes in D2E-3:** CD-EDGE's
recovery is *wave-granular*, but a store that has committed its address
reservation (not its value) between two checkpoints creates a **memory-edge
consistency problem** the checkpoint-recovery literature only solved at
block granularity (TRIPS per-block LSQ) — CPR's hierarchical store queue
solves *forwarding*, not *checkpointed store ordering*. The honest statement:
the bill above is complete except for this edge, which needs the E2f-probe
falsifier (d2-exec1 §3.6.1) extended with store-replay between checkpoints.

## 7. STAGED ENTRY D2E3-7 — What the checkpoint-recovery literature says CD-EDGE's recovery costs: four priced sensitivities + one allocation policy [ACADEMIC, component-priced]

- **Sources:** Akkary, Rajwar, Srinivasan, "An Analysis of a Resource Efficient
  Checkpoint Architecture", ACM TACO 2004/05 (primary PDF retrieved and read);
  Golander & Weiss, "Checkpoint Allocation and Release", TACO 2010 (venue
  record); CPR MICRO'03 (catalogued; COVHD 9–32 already in D2E-3).
- **The four priced sensitivities (TACO'04, 2048-entry window, idealized
  ablations, SPEC):**
  1. **The scheduling window itself is NOT the limiter:** a 128-entry
     scheduling window captures most of the performance of an ideal
     2048-entry one *when the other three mechanisms are idealized* — the
     constraint is scheduling *mechanism*, not scheduling *capacity*. This is
     the measured foundation of CD-EDGE's claim that EDGE firing (mechanism)
     is the point, not window size.
  2. **Misprediction recovery is the most sensitive mechanism:** all practical
     schemes showed significant loss vs ideal recovery; CPR's selective
     checkpointing lands **within 7% of ideal**; **8 checkpoints suffice for
     most of the performance of an ideal 2048-entry window**.
  3. **Store queue ≥128 entries** is required for near-ideal large-window
     performance; forwarding latency is the cycle-time constraint; the
     hierarchical store queue keeps forwarding off the critical path.
  4. **Register reclamation** (aggressive, lifetime-shortening) is the fourth
     priced mechanism; naive reclamation extends physical-register lifetime
     past the allocating instruction and inflates both size and
     misprediction penalty.
- **Golander & Weiss (TACO'10):** checkpoint *allocation policy* itself is
  worth **+6.8% (int) / +2.2% (fp)** over prior policies at equal resources —
  adaptive allocation keyed to L2 misses and rollback history, outperforming
  branch-confidence-gated allocation, with out-of-order checkpoint release.
  Directly transferable to CD-EDGE: allocate checkpoints on long-latency
  *loads* (region heads before predicted misses), release out of order —
  which is exactly the "region completes independently" property D2E-3 needs.
- **What this means for CD-EDGE's cost (the honest read):** the recovery
  machinery CD-EDGE needs is not exotic — it is the most-benchmarked part of
  the checkpoint literature, with published numbers for every piece (8
  checkpoints, ≤9–32-insn COVHD, 7%-from-ideal recovery, hierarchical STQ,
  adaptive allocation +6.8%). The literature also supplies the warning:
  TACO'04's own ablation shows each mechanism idealization was worth tens of
  percent on a 2K window — **a checkpointed 2K-window core that ships a
  *conventional* recovery or store queue captures only a fraction of the
  window's value.** This sharpens d2-exec1's stage-2 falsifier: the (ii)
  config (checkpoint-commit, conventional issue) must ALSO ship the
  hierarchical STQ and adaptive allocation, or the comparison overstates
  (iii)'s advantage.
- **Novelty vs DBs:** TACO'04 and TACO'10 uncatalogued (only CPR/CPROB COVHD
  numbers were logged, by d2-exec1).
- **Evidence class:** [ACADEMIC], simulation, their baselines; the
  cross-application to CD-EDGE is [MODEL].
- **Single-core applicability:** exact.
- **Honest gain band:** enabler-class; the +6.8% allocation number is the
  only standalone figure and only applies to a checkpointed core (T3/T2-endgame
  hardware).
- **Implementation cost:** the bill in D2E3-6; snapshots are rename-map only,
  ~KBs each × 8.
- **Cheapest falsification:** fold into d2-exec1's §3.6.2 (one shared sim
  campaign); add config (ii') = (ii) + hierarchical STQ + adaptive allocation,
  and require (iii) to beat (ii') — not (ii) — for the EDGE-firing claim to
  stand.

## 8. Purity-flagged pointer (NOT staged as a finding) — the helper-thread
pre-execution lineage

Dundas & Mudge (pre-execution via helper threads) and the ASPLOS'02
compiler-algorithms-for-pre-execution work populate the slice-execution
latency-tolerance literature, but their mechanism class is SMT-slot helper
threads — which the repo excludes ("SMT-as-single-thread" negative entry) and
which violates single-core purity as the campaign defines it. The
single-context descendants of the same idea (CFP slice buffers, iCFP rally,
Load/Forward Slice cores, DVR's in-core runahead stream) are all catalogued or
staged by earlier workers. Logged here only so the division's record shows the
lineage was examined and correctly excluded. Purity flag: the *hardware scout*
(Rock, d2-exec2) is the same family executed on spare thread slots of one
core — same exclusion logic, same flag.

## 9. Dropped / unverifiable threads (per rule 2)

- **"Arvi"/"Yrizen" as Intel's MDP predictor names:** surfaced repeatedly in
  informal literature claims about Intel's Pentium-4-era memory-disambiguation
  predictors, but targeted patent and paper searches this session found no
  primary source carrying either name; the closest confirmed primary sources
  are the Yoaz et al. ISCA'99 load-scheduling paper and Intel patents
  US7062638B2 (silent-store bypass prediction), US8549263B2 (counter-based
  disambiguation). **[DROPPED as names; the patents themselves are logged as
  prior-art anchors in D2E3-2.]**
- **"Synonym predictor" as a named MDP predictor:** appears in secondary
  summaries (Wikipedia-class) of memory-dependence prediction but no primary
  paper was confirmable this session. **[DROPPED — do not cite as a paper.]**
- **Moudgill/Sergent/Sohi "store violation prediction" (ISCA 1998):** I
  attempted independent confirmation; searches kept conflating it with
  Chrysos & Emer, and the fetched ISCA'98 PDF's related-work section cites
  Moshovos and the DEC/IBM patents but I could not retrieve the Moudgill
  paper itself within budget. **[POINTER ONLY — verify before citing; the
  pair-of-fully-associative-structures mechanism is described in the ISCA'98
  related-work text as independent work.]**
- **CRIB soft-error paper (2012):** exists in the citation graph but no
  retrievable abstract/venue; workshop-grade. Recorded in D2E3-4 as part of
  the citation-graph record, not as a standalone entry.
- **MESA (ISCA 2023):** CRIB-citing, but it is a spatial-accelerator offload
  system (transparent offloading to reconfigurable accelerators) — out of
  single-core scope. **[DROPPED as out-of-domain.]**

## 10. TOP-3 (strongest findings this worker)

1. **D2E3-6/7 — CD-EDGE's hardware bill is now complete and priced, and the
   checkpoint-recovery literature is on the design's side:** every dependency-
   tracking structure CD-EDGE needs has a measured antecedent — store sets
   (4K SSIT/128 LFST, near-optimal at large windows), Bloom-filtered LSQ
   (98% of searches avoided), CPR's hierarchical store queue (≥128-entry
   requirement priced), 8 checkpoints / ≤9–32-insn COVHD / 7%-from-ideal
   recovery, and adaptive checkpoint allocation worth +6.8% with out-of-order
   release (Golander & Weiss TACO'10). TACO'04's ablation adds the campaign-
   relevant inversion: the *scheduling window is not the limiter* — the
   recovery/forwarding/reclamation mechanisms are — which is measured support
   for CD-EDGE's mechanism-first argument, and a sharpened falsifier
   requirement (config (ii') with the hierarchical STQ, not plain (ii)).
   The one open design edge: checkpointed store *ordering* between checkpoints
   (forwarding ≠ ordering), routed to the existing E2f probe.
2. **D2E3-5 — the MDP harvest is already in shipping silicon, so the portfolio
   must not book it twice:** speculative memory disambiguation has shipped
   since Conroe (mechanism vendor-documented, gain never isolated) and Apple's
   LAP covers the address side (d2-exec2). Classical store-set gains are
   ~1.0× on the M3 reference; only the window-scaling and recovery-granularity
   residuals remain claimable, and they belong inside CD-EDGE's 1.5–1.9×
   band, not next to it.
3. **D2E3-4 — CRIB is a one-paper line: no performance successor was ever
   published** (full citation graph examined: reliability, slack recycling,
   and offload derivatives only). Combined with d2-exec1's CPROB finding, the
   two parent mechanisms of CD-EDGE both died of field-level abandonment, not
   demonstrated failure — and neither was ever retried with the other's
   mechanism. This converts CD-EDGE from "unbuilt variant" to "the surviving
   question of two abandoned lines", and it is citable as such in the
   synthesis.

*Staged only — nothing merged into any NOVELTY_DB; no git operations
performed; this is the only file touched.*
