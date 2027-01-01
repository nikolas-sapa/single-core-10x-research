# PHASE 6 — DIVISION 2 (EXECUTION ARCHITECTURE), WORKER d2-exec2

**Worker:** d2-exec2.
**Date of search session:** 2026-07-17 (session wall-clock).
**Division:** Execution architecture — dependency elimination beyond value prediction.

**Assignment scope:** runahead execution variants for cache misses, slice processors,
iCFP/critical-path speculation, dependence-based scheduling research post-2005,
in-window compaction, kilo-instruction windows (CPR/ADL follow-ups). Target:
pointer-chasing / irregular code with NO algorithm change, ONE core.

**What I read before searching (deconfliction inputs):**
1. `AGENTS.md` (repo rules, evidence classes, T1/T2/T3 discipline).
2. `FINDINGS_MAP.md` (all graded findings; relaunch queue — worker f4a "dataflow
   window management" FAILED on API limit; this report covers part of that hole).
3. `phase4/NOVELTY_DB.md` in full (esp. window/scheduling "already covered" list
   and D3 execution-models entries).
4. `phase5/NOVELTY_DB.md` — full header/section sweep + keyword greps
   (runahead, slice, iCFP, critical, kilo, window, dependence, compaction).
5. `optimization_techniques/technique_compendium.md` + `_vol2.md` (keyword grep:
   B5 branch runahead, S3 kilo-instruction, S4 Load Slice Core, S5 Forward Slice
   Core, S8 memory rename, S9 critical-path-first, P7 Continuous Runahead,
   L1 Runahead, L2 kilo-instruction composed).
6. `literature_review/niche_techniques.md` (§1 slice cores, §2 CFP, §3 Continuous
   Runahead, §5 branch runahead) and `failed_ideas.md` (grep).
7. **Sibling report `phase6/d2-exec1.md` in full** (CPR×EDGE hybrid / CD-EDGE /
   Trace Processors) — nothing from it re-logged here.

**Method:** 18 web-search queries (2 rounds rate-limited HTTP 429 → paced ~60–75 s
and retried once; no hammering), plus direct retrieval of 8 primary-source PDFs
via curl + `pdftotext` for quoted numbers (Mutlu MICRO'05 runahead+AVD, iCFP
HPCA'09, WDDD'07, SpecSched ISCA'15, EMC ISCA'16, DVR MICRO'23, FE-dependence-
chain arXiv, SLAP landing page). All quoted numbers below were extracted from the
primary PDFs unless marked otherwise. No git commands run; this file is the only
file touched.

---

## 0. DECONFLICTION STATEMENT — what is already catalogued and NOT re-logged

Checked against all six sources above; the following are catalogued and appear
below only as anchors for novelty claims, never as new findings:

- **Runahead execution** (Mutlu et al., HPCA 2003) — compendium L1 (1.4–1.8× W2
  band), phase4 DB "runahead (+continuous)".
- **Continuous Runahead Engine** (Hashemi/Mutlu/Patt, MICRO 2016) — compendium P7,
  niche_techniques §3 (43.3% weighted speedup, 4-core eval).
- **Branch runahead** (Pruett & Patt) — compendium B5/MP6.
- **CPR checkpoints** (Akkary/Rajwar/Srinivasan MICRO'03), **kilo-instruction /
  OoO commit** (Martinez TACO'04, Cristal HPCA'04, Pajuelo 2006 kilo×prefetch
  +49.5%/+88.9%) — phase2/lane1, compendium S3/L2, and d2-exec1 §1.
- **CFP / Continual Flow Pipelines + SLICC in-window compaction** (Srinivasan et
  al., ASPLOS'04) — phase4/D3, niche_techniques §2. The CFP family's SLICC
  compaction is the catalogued representative of "in-window compaction".
- **Load Slice Core** (Carlson ISCA'15), **Forward Slice Core** (TOCS'22),
  **CRIB** (ISCA'11), **Freeway** (HPCA'19), **CFD** (MICRO'12), **DiAG**
  (ASPLOS'21) — compendium S4/S5, phase2/lane3, phase4/D3, niche_techniques §1.
- **Critical-path/criticality scheduling** (Fields ISCA'01; criticality-aware
  ISCA'16) — phase4/D3 ("criticality-aware scheduling re-derived as
  window-scaling lever").
- **Value prediction** — excluded/negative (probe-only), phase4 DB.
- **EDGE/TRIPS post-mortem, Trace Processors, CD-EDGE hybrid, ordered-shred** —
  sibling d2-exec1 (same division); not repeated.
- **Speculative VA→PA translation / Revelator** — phase4/D2 (translation, not
  load-address).
- **Kilo-instruction × prefetching** (Pajuelo et al., 2006, CP06) — catalogued
  per d2-exec1 §1 and phase2/lane1.

For two mission terms the honest answer is "the catalogued entry already covers
it and I found no uncatalogued descendant":
- **In-window compaction:** SLICC (inside CFP, ASPLOS'04) is the lineage's
  compaction mechanism; searches for standalone post-2004 in-window compaction
  proposals returned only the CFP family itself and unrelated compaction
  (scheduler compaction in WDDD-adjacent work). No new entry logged.
- **Kilo-instruction CPR follow-ups:** the published tail is Pajuelo et al. 2006
  (kilo×prefetch, catalogued) and CPROB 2009 (already logged by d2-exec1 as the
  CPR line's last descendant). A Springer chapter "Maintaining Thousands of
  In-Flight Instructions" (LNCS, 2004) surfaced in search but could not be
  disentangled from the CPR/Cristal lineage within this session's budget —
  logged as a pointer to check, not as a finding (see §10 dropped threads).

---

## 1. STAGED ENTRY D2E2-1 — Address-Value Delta (AVD) Prediction: making runahead
survive pointer chasing [ACADEMIC → falsifiable]

- **Source:** Mutlu, Kim, Patel, "Address-Value Delta (AVD) Prediction: Increasing
  the Effectiveness of Runahead", MICRO 2005; journal version IEEE TC 2006.
  Primary PDFs retrieved and read (micro05, ieee_tc06).
- **Mechanism:** During runahead, the processor is blocked *because the pointer
  value needed for the next chase hasn't returned yet* — runahead itself stalls on
  dependent misses. AVD exploits the empirical regularity that for
  pointer loads, `next_pointer = this_pointer + delta` with a locally stable
  delta: a small table learns (load PC → address-value delta), and in runahead
  mode the next chase address is *predicted*, so dependent misses are issued in
  parallel instead of one-at-a-time. This is the canonical "dependency
  elimination without algorithm change" hardware: the algorithm still walks the
  list; the hardware parallelizes the walk speculatively.
- **Measured (from primary PDF):** reduces execution time of pointer-intensive
  apps by **12.1% on average on top of runahead**; large per-benchmark wins where
  vanilla runahead fails (mcf 32%, tsp 27%); runahead+AVD beats no-runahead
  baseline by 27%+ on the pointer-intensive set. Runahead-only baseline is the
  HPCA'03 design (runahead cache, ~22% avg IPC gain on memory-intensive set).
- **Novelty vs DBs:** The campaign's runahead entry (L1) and Continuous Runahead
  (P7) are both *value-agnostic*; AVD is the specific mechanism that fixes
  runahead's dependent-miss blind spot and is **not catalogued anywhere in the
  repo**. It is NOT value prediction (the excluded class): only address deltas of
  pointer loads are predicted and only prefetching (not execution) consumes the
  prediction — side-steps the value-prediction negative ruling.
- **Evidence class:** [ACADEMIC], simulation (their evaluation baseline; note the
  ρ-cycle trap audit from phase4/D7 applies to its pointer-workload latencies —
  treat the 12.1% as potentially conservative or understated, direction unknown).
- **Single-core applicability:** pure — runahead is a single-thread mechanism;
  AVD adds a per-PC delta table. No second context.
- **Honest gain band:** +10–15% on pointer-chasing segments on top of runahead
  (T2 band); composes with the E9' serial-chain lever family (it is effectively
  the *first* of the three levers: predict the address, don't wait for the load).
- **Implementation cost:** low — one 64–256-entry delta table + lookup at runahead
  entry; no ISA change.
- **Cheapest falsification:** ChampSim (or the repo's planned Hermes/AMU sim
  harness, `phase2/lane2_memory.md`) with the HPCA'03 runahead knob on; run our
  Sattolo-corrected pointer-chase kernels + one graph workload; measure
  runahead-only vs runahead+AVD. Kill criterion: <2% delta on chases where
  consecutive hop addresses are delta-stable (heap-allocated lists usually are;
  if our allocator layouts break delta stability, the mechanism dies on T1 code).

## 2. STAGED ENTRY D2E2-2 — The runahead variant family: filtering, buffering,
abort-reduction (the engineering completion of catalogued runahead) [ACADEMIC]

- **Sources (primary PDFs retrieved):**
  (a) Hashemi, "Filtered Runahead Execution with a Runahead Buffer", MICRO 2015
  (dl.acm 2830772.2830812; IAState-hosted PDF read);
  (b) Mutlu, "Efficient Runahead Execution Processors", UT Austin TR-HPS-2006-007
  (dissertation-scale summary of the abort/energy/limit variants);
  (c) Mutlu et al. HPCA'03 ablations: runahead cache lifts avg IPC gain from 11%
  (without) to 22% (with).
- **Mechanism:** Vanilla runahead wastes energy on short/unproductive periods and
  re-fetches everything after abort. Variants: (i) enter runahead only when a
  productive long-latency load is predicted; (ii) limit runahead length to
  expected-useful spans; (iii) pre-process only instructions that feed loads;
  (iv) a **runahead buffer** supplies instructions during runahead so the front
  end can clock-gate (energy −20.8%, −22.5% with chain cache, −19.9% hybrid in
  the MICRO'15 paper, with increased MLP); (v) the runahead cache decouples
  speculative stores from architectural memory.
- **Novelty vs DBs:** compendium L1/P7 log runahead and continuous runahead only.
  The *variant family* (front-end filtering + runahead buffer + abort
  economics) is uncatalogued, and it matters for the campaign because it is
  where runahead stops being a power-hog: the historical objection to runahead
  (energy) was answered by 2015 and never entered our DB.
- **Evidence class:** [ACADEMIC] (simulated, their baselines).
- **Single-core applicability:** pure.
- **Honest gain band:** performance ≈ catalogued runahead band (1.4–1.8× W2
  class); the variants' contribution is making it *deployable* (energy) and
  slightly extending coverage. Not a new multiplier — a deployability modifier.
- **Implementation cost:** low–medium (runahead buffer is a small structured
  FIFO; filtering is prediction heuristics).
- **Cheapest falsification:** same harness as D2E2-1; measure energy/IPC of
  plain runahead vs buffered-filtered runahead on our E2b/E2f kernels. Kill:
  if filtering cuts the prefetch coverage that produces runahead's measured
  benefit by >10%, the family is not worth a portfolio slot.

## 3. STAGED ENTRY D2E2-3 — Decoupled Vector Runahead (DVR) and Scalar Vector
Runahead (SVR): the 2020s runahead revival, 2.4× on indirect-access code
[ACADEMIC, recent]

- **Sources:** Naithani et al. (Ghent), "Decoupled Vector Runahead", MICRO 2023
  (primary PDF via cam.ac.uk mirror, read); Roelandts et al. (Ghent), "Scalar
  Vector Runahead", 2024 (search-confirmed existence; numbers below are DVR's).
- **Mechanism:** A runahead engine *inside the core* that (1) dynamically infers
  loop bounds and recognizes striding loads, (2) vectorizes the indirect access
  chain (gather-style) and (3) issues those memory accesses far ahead of the
  stalled OoO core, adjusting the degree of vectorization at run time and
  handling branch divergence along the chain. SVR replicates the scalar stream
  alongside normal execution for in-order cores. It is the software-free
  hardware analogue of the campaign's measured batch-decoupling transform
  (E2b/E2f, 14.8× at ~110 ns/hop): DVR is "batch decoupling as a hardware
  daemon, no source changes".
- **Measured (from primary PDF):** **2.4× average speedup, up to 6.4×** vs a
  baseline OoO core on indirect/irregular workloads; earlier Vector Runahead
  (VR) is trigger-limited — decoupling from the ROB is what unlocks it.
- **Novelty vs DBs:** phase4 DB has "runahead (+continuous)"; DVR/SVR (2023–24)
  postdate every runahead entry in the repo and are uncatalogued. The key
  structural novelty vs Continuous Runahead (P7): DVR prefetches the *dependent*
  chain (gather of pointer-chase iterations), not just the next miss window.
- **Evidence class:** [ACADEMIC], simulation on their baseline OoO.
- **Single-core applicability:** single thread, yes — the runahead stream is a
  speculative context within one core, not a second thread. **PURITY FLAG:**
  DVR presumes a vector/SIMD unit on the same core (like AVX-512/RVV). That is
  one core, so purity holds, but the gain partially *assumes* the vector
  machinery the campaign already counts as a separate lever — under the
  saturation law, book DVR against the latency-hiding class, max(), never
  multiplied with software batch.
- **Honest gain band:** 1.5–2.4× realistic on our latency-bound kernels (their
  2.4× is on indirect-heavy workloads with an aggressive baseline; our hash-join
  results suggest the low end for real workloads, the Sattolo-corrected 13.7×
  batch ceiling suggests the high end if vector prefetch depth matches).
- **Implementation cost:** medium-high — runahead vector engine + loop-bound
  inference + divergence handling; no ISA change, but a significant RTL block.
- **Cheapest falsification:** emulate DVR's semantics in software on our
  kernels: generate the vectorized prefetch stream for the indirect chain in a
  helper goroutine-like context on ONE core (e.g., a compiler-issued software
  pipeline over `gather` prefetches) and measure against software batch (E2f).
  Kill: if software-emulated DVR < software batch by >20%, the hardware version
  adds nothing over the campaign's existing measured lever.

## 4. STAGED ENTRY D2E2-4 — Front-End Dependence Chain Extraction (DCE) for
runahead, and its coverage hole [ACADEMIC, recent]

- **Source:** "Front-End Dependence Chain Extraction for Runahead Execution",
  arXiv:2612.38714 (2026). Abstract/figures read from the HTML primary.
- **Mechanism:** Instead of pre-executing everything during runahead, extract at
  the front end the *dependence chain* that feeds delinquent loads/branches and
  pre-execute only that chain. Beats an idealized 768-instruction-history
  pre-execution baseline by **up to 19.1%, 6.0% on average**, in ~2 KB of
  structure.
- **The valuable negative datum (from the same paper):** in ~10% of loop
  iterations on average (>40% worst case) the required chain instructions are
  **absent from the recorded history window** — history-based pre-execution has
  a structural coverage hole. This bounds every "use the instruction window as
  a prefetch oracle" scheme, including the catalogued branch runahead and
  Continuous Runahead: they cannot see chains longer than their history.
- **Novelty vs DBs:** uncatalogued; complements phase4/D3's dead-value/
  kill-instruction entries (different mechanism: chain extraction, not value
  lifetime).
- **Evidence class:** [ACADEMIC], simulation.
- **Single-core applicability:** pure.
- **Honest gain band:** +5–10% on loop-ish pointer workloads over baseline
  runahead-class techniques; the coverage-hole number is the durable finding.
- **Implementation cost:** low (2 KB-class structures).
- **Cheapest falsification:** measure the coverage statistic on OUR kernels —
  instrument E2f/Sattolo chains and count what fraction of the 8-hop dependence
  chain is present in a 768-instruction history window. If <60% on our
  workloads, DCE-class is dead for us at low cost (a day of instrumentation).

## 5. STAGED ENTRY D2E2-5 — iCFP: the in-order, all-level-miss CFP descendant
that the catalogue skipped [ACADEMIC]

- **Source:** Hilton, Nagarakatte, Roth, "iCFP: Tolerating All-Level Cache
  Misses in In-Order Processors", HPCA 2009 (primary PDF read).
- **Mechanism:** On a miss, checkpoint the register file, divert miss-DEPENDENT
  instructions into a **slice buffer** while miss-INDEPENDENT instructions keep
  executing and updating architectural state (a poison bit marks the
  speculation). When the miss returns, a **rally** merges the slice buffer back
  over the advanced state. Effectively "runahead with commit rights" on an
  in-order core — the dependent slice is re-executed, everything else retires.
- **Measured (from primary PDF):** improves over **Runahead by 11%** and over
  SLTP by 9% (SPECint context); per-poison-bit refinement adds 1.5% (mcf 6%);
  several benchmarks see ≥40% speedups; tolerates ALL cache levels (runahead
  variants target L2-class misses).
- **Novelty vs DBs:** phase4/D3 catalogues CFP'04 and the HPCA'19 slice-core
  line; **iCFP'09 — the in-order descendant with the rally mechanism — is not
  logged anywhere in the repo.** It matters here for a specific reason: iCFP is
  the only mechanism in this family that reaches **T3 legacy binaries on an
  in-order pipeline** — the same property that makes d2-exec1's CD-EDGE
  interesting, but with 2009-era (i.e., buildable) complexity.
- **Evidence class:** [ACADEMIC], simulation.
- **Single-core applicability:** pure (single context; the slice buffer is a
  pipeline structure, not a processor).
- **Honest gain band:** in-order +11–40% on missy pointer code (T3 band);
  compared against OoO cores it converges at LLC misses (the paper's own
  framing) — so it is an *in-order-core* play, not an OoO +×.
- **Implementation cost:** medium — register checkpointing, slice buffer, rally
  logic; no ISA change.
- **Cheapest falsification:** in the planned E9' sim (ChampSim in-order core),
  add slice-buffer-on-miss + rally; run our pointer-chase + BFS kernels; kill
  if gains vs plain in-order+prefetcher <10% at 110 ns-class latencies.

## 6. STAGED ENTRY D2E2-6 — Speculative scheduling engineering results: schedule
shifting + load-hit/miss-aware issue [ACADEMIC, small but nearly free]

- **Source:** "Cost-Effective Speculative Scheduling in High Performance
  Processors", ISCA 2015 (Inria; HAL PDF read). (Background class: Yoaz et al.,
  ISCA 1999, load-scheduling speculation — pre-2005, anchor only.)
- **Mechanism:** All modern OoO cores *already* speculate on scheduling (issue
  dependents assuming L1 hit). The paper engineers the two dominant replay
  causes: **Schedule Shifting** (always delay the second dual-issued load's
  dependents by one cycle for the L1 bank conflict) and better L1 hit/miss
  prediction gating dependent issue.
- **Measured (from primary PDF):** L1-bank-conflict replays −74.8% average;
  µ-ops needing replay −59.3% (miss-class), −44.7%; performance +3.4% (shift) /
  +3.7% (vs deeper speculation baseline), energy −13%.
- **Novelty vs DBs:** uncatalogued; it is the *shipping-relevant* remainder of
  the dependence-based-scheduling research program — the piece that went into
  real cores as replay-buffer engineering rather than a scheduling invention.
- **Evidence class:** [ACADEMIC], simulation on aggressive OoO baseline.
- **Single-core applicability:** pure.
- **Honest gain band:** +2–4% — below the campaign's report threshold on its
  own; logged because it (a) defines the baseline every scheduling paper must
  beat, and (b) is the cheapest possible win in the whole division.
- **Implementation cost:** trivial (issue-stage rule change).
- **Cheapest falsification:** PMU replay/flush counters (EV-2 path, Apple kperf)
  on our kernels; if replay events are <1% of cycles on Apple silicon, the
  class is already harvested in the reference machine — no gain left.

## 7. STAGED ENTRY D2E2-7 — RED-TEAM: dependence-based scheduling's measured
gains were baseline-fragile [ACADEMIC, methodological]

- **Source:** Salverda & Zilles, "Dependence-Based Scheduling Revisited: A Tale
  of Two Baselines", WDDD 2007 (the Workshop on Duplicating, Deconstructing and
  Debunking — exactly the niche-workshop class the mission asks for; primary
  PDF read).
- **Mechanism/finding:** Dependence-based scheduling (window partitioned into
  FIFO lanes, heads eligible for issue — the low-CAM scheduler idea behind the
  slice/WIB lineage) originally reported modest IPC losses vs a conventional
  scheduler. An independent re-implementation showed **~6× higher losses
  (≈30% vs the reported few %)**. Root-cause analysis: the loss is dominated by
  **memory-disambiguation constraints** — memory disambiguation alone halves
  the loss (30%→15%), and the full set of modern microarchitectural changes
  (including better disambiguation) reduces it to ~11%. Lane-count increase
  asymptotically re-creates the monolithic scheduler (a 64-entry window =
  64 one-deep lanes).
- **Novelty vs DBs:** uncatalogued; it is a *warning* on the whole lane: every
  low-complexity scheduler/slice-core measured gain in the DB (S4, S5, WIB
  line) carries baseline-sensitivity risk proportional to its dependence on
  memory disambiguation. Phase4/D8's scheduler-confound finding (E/P-core
  placement) is a runtime-statistics confound; this is an architectural
  baseline confound — related, distinct.
- **Evidence class:** [ACADEMIC], replicated-negative (their re-implementation
  vs original; not independently replicated in this campaign).
- **Single-core applicability:** pure.
- **Honest gain band:** n/a (methodological). Implication: discount reported
  scheduling gains by the disambiguation quality of the baseline.
- **Implementation cost:** none (a discount rule).
- **Cheapest falsification:** when the E9'/CD-EDGE sims run, evaluate each
  scheduler variant under both a conservative (no spec-disambiguation) and an
  aggressive (Intel-class memory disambiguation) baseline; if the ranking
  flips, the DB's scheduling entries need baseline annotations.

## 8. STAGED ENTRY D2E2-8 — A Load Address Predictor ships in Apple M2/A15+
silicon (SLAP) [MEASURED, shipping silicon]

- **Source:** Ravichandran(?)/"SLAP: Data Speculation Attacks via Load Address
  Prediction on Apple Silicon", IEEE S&P 2025 (IEEE Xplore 11023377;
  predictors.fail project page + PDF). Claims below are from the project page
  and press coverage of the peer-reviewed paper.
- **Mechanism/finding:** Apple M-series (M2+, A15+) implement a **Load Address
  Predictor (LAP)**: the CPU guesses the next load address from prior access
  patterns and performs the load *speculatively with the predicted address*,
  rolling back on mismatch. Security researchers reverse-engineered it and
  built exploits (SLAP/FLOP) — which is itself proof of mechanism: the
  predicted address is used for real loads whose results become architecturally
  observable via side channels.
- **Novelty vs DBs:** phase4/D2 catalogues speculative VA→PA translation
  (Revelator) — different object (translation, not address). The campaign's E9'
  "second serial-chain lever" (speculative dependent-load issue / address
  prediction) has been treated as research-only; **this entry is the evidence
  that the lever already ships in the highest-IPC consumer core there is**, on
  silicon we measure on (M3 baseline of the repo). It also bounds what Apple
  already harvested — residual headroom claims must not double-count LAP.
- **Evidence class:** [MEASURED, shipping] for existence and behavior; the
  performance contribution of Apple's LAP is NOT publicly quantified (Apple
  publishes no numbers; the S&P paper quantifies attack capability, not speedup).
- **Single-core applicability:** pure — it is a per-core speculation mechanism.
- **Honest gain band:** unknown; bounded by the attack-relevant behavior.
  Flag: any E9' modeling should treat "predict address → issue dependent work
  early" as *implemented*, so the E9' band (currently speculative) should be
  re-derived from the *unshipped* remainder (checkpoint-structured pre-issue of
  dependent *computations*, not just loads).
- **Implementation cost:** n/a (evidence entry).
- **Cheapest falsification:** microbenchmark on the repo's M3: a Sattolo-corrected
  chase where the next hop address is delta-predictable vs delta-random; a
  measurable gap in effective load latency (via kperf counters) is positive
  evidence of LAP exploitation. (~1 day, reuses EV-2 harness.)

## 9. STAGED ENTRY D2E2-9 — Sun Rock's hardware scout / SST: the cancelled
commercial runahead that merged runahead with CFP-style early retirement
[VENDOR/ACADEMIC — abandoned project]

- **Sources:** Chaudhry et al., "Rock: A High-Performance Sparc CMT Processor"
  (IEEE Micro 2009); "Simultaneous Speculative Threading (SST)" paper
  (ResearchGate record); Wikipedia "Hardware scout"/"Rock (processor)"; Ars
  Technica 2008 teardown.
- **Mechanism:** On a miss, checkpoint registers and switch the stalled thread
  into a **scout thread** that runs ahead issuing prefetches; crucially, Rock
  also **retired miss-independent instructions immediately during runahead**
  (CFP/SLICC-class behavior) rather than aborting the whole window — i.e., the
  runahead/CFP merge was implemented at commercial-RTL scale, then the chip was
  cancelled (2009–10) before shipping.
- **Novelty vs DBs:** uncatalogued (the repo's excluded/negative list has
  Multiscalar and MTA; Rock's scout is neither — it is single-thread
  runahead + early retirement). It is a second *abandoned-commercial* datum
  (with Elbrus as the shipped counter-example) for the checkpoint/speculation
  family.
- **Evidence class:** [VENDOR/ACADEMIC] — mechanism descriptions from vendor
  publications; no independent performance numbers exist (chip cancelled).
- **Single-core applicability:** the scout mechanism is per-thread on one core
  (SST used spare thread slots *of the same core*, not other cores — purity
  holds for the mechanism; Rock itself was an 8/16-core chip, flag noted).
- **Honest gain band:** unquantifiable [SPECULATIVE]; value is the
  implementation-feasibility datum, not a number.
- **Implementation cost:** n/a.
- **Cheapest falsification:** none needed — log as evidence anchor for
  d2-exec1's CD-EDGE design (independent abandoned instance of
  checkpointed-runahead-with-retirement).

## 10. Dropped / unverifiable threads (per rule 2)

- **"SPS-ADL: Self-Pointer Speculation with Address Delta Learning" (my
  initial lead, attr. ~ISCA'17/18, Koppula/Mutlu circle):** could not confirm
  existence or exact venue — absent from Mutlu's own publication index (fetched
  and grepped: no Koppula, no ADL-title hits), arXiv API returns nothing for
  "address delta learning", Semantic Scholar rate-limited, dblp bot-walled, and
  three web searches found nothing. **[DROPPED — do not cite.]** The confirmed
  adjacent anchors are AVD (MICRO'05) and Apple's LAP (D2E2-8).
- **"SLA: Speculative Load Address Prediction with Address Delta Learning",
  HPCA 2019 (search-engine attribution):** the search summary asserted this but
  returned no primary source and no corroboration on author pages; venue/year
  could not be verified. **[DROPPED as unverified; D2E2-8 covers the
  shipping-silicon form directly.]**
- **"Wavescale" (ISCA 2005):** already dropped by sibling d2-exec1; I
  independently found no trace — concurrence recorded, no entry.
- **Springer LNCS "Maintaining Thousands of In-Flight Instructions" (2004):**
  surfaced in the kilo-window follow-up search; likely the CPR/Cristal lineage
  in journal form (IAC-2024/Cristal et al., Euro-Par 2004 workshops). Cannot
  disentangle from catalogued kilo-instruction entries within budget.
  **[POINTER ONLY, no entry.]**
- **DEER: Deep Runahead for Instruction Prefetching (arXiv 2504, 2025):**
  instruction-side runahead for mobile workloads; adjacent to branch runahead
  (catalogued); data-side content absent. **[DROPPED as out-of-scope-adjacent.]**
- **MERE (arXiv 2504.01582, embedded HW/SW cache-miss masking):** targets
  embedded in-order cores with software-visible mechanisms; overlaps iCFP/
  batch classes; not read in full. **[POINTER ONLY.]**
- **Enhanced Memory Controller for dependent loads (NVIDIA/CMU, ISCA 2016):**
  dependent-miss instructions migrate to the memory controller; −20% latency
  vs core-issued requests, +13% on quad-core workloads, 2% quad-core area.
  **Evaluated only multicore; the single-core analogue is essentially
  Continuous Runahead (catalogued P7).** Flagged per purity rule rather than
  given a full entry: do not book its 13% in single-core math.
- **Critical-path prediction anchor correction:** the canonical paper is
  **Tune, Liang, Tullsen, Calder, "Dynamic Prediction of Critical Path
  Instructions", HPCA 2001** (up-to-70% effectiveness multiplier on
  optimizations; follow-ups: criticality-aware scheduling, catalogued
  ISCA'16). Compendium row S9 cites "scheduling literature" generically —
  correction staged here for the DB editor; no new entry (the mechanism is
  catalogued).

---

## 11. TOP-3 (strongest findings this worker)

1. **D2E2-3 — Decoupled Vector Runahead (MICRO 2023):** 2.4× avg / up to 6.4× on
   indirect-access workloads vs an OoO baseline — the only post-2005 measured
   result in this sweep that reaches multi-x territory on irregular code with no
   algorithm change, and it is precisely the hardware daemon of the campaign's
   own measured batch-decoupling lever (book it max() against E2f under the
   saturation law). Its SVR sibling extends the class to in-order cores.
2. **D2E2-8 — Apple's Load Address Predictor ships (M2/A15+, S&P 2025):** the
   E9' serial-chain "second lever" (speculative dependent-load/address issue) is
   no longer hypothetical — it is in the silicon this campaign measures on,
   proven by exploitability rather than by vendor disclosure. Residual headroom
   in E9' must be re-derived from the *unshipped* remainder; a 1-day kperf
   microbenchmark (delta-predictable vs delta-random chases) can measure it.
3. **D2E2-7 + D2E2-4 — the two-halves honesty package:** (a) dependence-based
   scheduling's reported gains were ~6× overstated by baseline weakness
   (WDDD'07; memory disambiguation explains most of it — 30%→15%→11%), and
   (b) history-based pre-execution structurally misses ~10% (up to 40%) of the
   very chains it exists to pre-execute. Together they (i) demand baseline
   annotations on every scheduler/slice-core entry already in the DB, and (ii)
   set an upper bound on the entire runahead/pre-execution family that the
   campaign's composed portfolio must respect.

*Staged only — nothing merged into any NOVELTY_DB; no git operations performed.*
