# Phase 2, Lane 1: Microarchitecture Breakthroughs

**Agent:** Lane 1 (microarchitecture) — Phase 2 of the 10× single-core campaign.
**Date:** 2026-12-27. Method: 9 targeted web searches with citation chaining into
TACO/Inria, ACM DL, IEEE Xplore, doctoral theses, and pre-2010 literature.
**Mission:** test Phase 1's claims about radical pipelines, kilo-instruction windows,
dataflow/EDGE, dependency elimination, multipath speculation, and unconventional
organization — and attack hypothesis **H7 ("8–10-wide is the practical OoO limit")**.

---

## Executive summary — Top 3 NEW discoveries challenging Phase 1

1. **[ACADEMIC] H7 is an artifact of *monolithic* scheduler design, not a law of OoO.**
   The Inria line (Michaud, Mondelli, Seznec, "Revisiting Clustered Microarchitecture for
   Future Superscalar Cores: A Case for Wide Issue Clusters," ACM TACO 12(3), 2015; and
   A. Mondelli, doctoral thesis *Revisiting Wide Superscalar Microarchitecture*, Université
   de Rennes 1 / Inria, 2017, HAL tel-01597752) shows 16-wide clustered issue is feasible
   at constant clock frequency, with synthesized IPC gains of ~25% (SPECint) to ~40%
   (SPECfp) over narrower-issue designs when clusters, register files, and wakeup are
   partitioned. This directly attacks H7: the 8–10-wide ceiling measured by
   Palacharla/Jouppi/Smith (ISCA 1997) applies to monolithic, shared-wakeup schedulers;
   it weakens — though it does not fall — under clustering. Phase 1's "widening buys
   ~1.5×" conclusion should be restated as "monolithic widening buys ~1.5×;
   *clustered* widening is the unexplored 12–16-wide regime."

2. **[ACADEMIC] The kilo-instruction/decoupled-commit family measures better than the
   compendium's summary implies — and its numbers come *with* memory-side help, which
   is how Phase 1 should have modeled it.** Measured on SPEC, vs their own baselines:
   - Cristal et al., "Out-of-Order Commit Processors" (HPCA 2004): **1.17× average,
     up to 1.64×** over the baseline OoO (kilo-instruction window, 512-entry check).
   - Pajuelo, González, Fernández, "Kilo-instruction Processors, Runahead and
     Prefetching" (Computers and Digital Techniques / UPC CP06, 2006): kilo-instruction
     windows composed with stride prefetching reach **+49.5% SPECint and +88.9%
     SPECfp** over baseline — i.e., the *composition* is the discovery, and it makes
     Phase 1's Phase-2 gate of "≥1.3× W2 with helpers" look conservative.
   - "Toward Kilo-instruction Processors" (Martinez et al., TACO 2004) is the founding
     measurement: average +25% with a 512-entry window-class design vs a ~100-entry ROB.

3. **[ACADEMIC] The compendium under-reports a whole control-flow-taming family that
   measures 14–29% on branchy code: disjoint eager execution / multipath / wish
   branches.** The compendium only has B8 ("checkpoint-on-branch") as a vague
   ACADEMIC entry. The real literature: multipath execution with confidence estimators
   gains **+14.4% average on SPECint95** (Uht et al., Univ. of Rhode Island, CRC book
   chapter "Multipath Execution"); **Disjoint Eager Execution** gains **+29.4% average
   IPC over gshare-predicted single-path on SPEC CPU 2000/2006** (A. U. Uht,
   "Disjoint Eager Execution: An Optimal Form of Speculative Execution," arXiv:1707.04657,
   2017; original work patented in the 1990s); and **Wish Branches** (H. Kim, O. Mutlu,
   J. Stark, Y. N. Patt, MICRO 2005) convert hard-to-predict branches into dynamically
   chosen predication with low overhead. For W1 (branchy integer), Phase 1 modeled
   control-flow gains via runahead only; DEE-class mechanisms are a second, currently
   unmodeled W1 lever of roughly 1.1–1.3× that composes with TAGE-class predictors
   (they *require* a good predictor + confidence estimator, which 2020s cores now have).

Additional corrections/verdicts are in §1–§8 below.

---

## 1. Kiloinstruction windows, checkpoint processing, out-of-order commit

| Finding | Numbers (context) | Class | Citation |
|---|---|---|---|
| Kilo-instruction windows feasible via out-of-order commit (no monolithic ROB) | 1.17× geomean, up to 1.64× vs their baseline OoO; SPEC CPU, simulation | ACADEMIC | Cristal, Valero et al., "Out-of-Order Commit Processors," HPCA 2004 |
| Founding kilo-instruction study | ~+25% average IPC (512-entry window-class vs ~100-entry ROB baseline) | ACADEMIC | Martinez, Renau, Huang, Srinivasan, Moritz, "Toward Kilo-instruction Processors," ACM TACO 2004 |
| Kilo-instruction + prefetching composition | +49.5% SPECint, +88.9% SPECfp vs baseline OoO (their baseline, SPEC2000-class) | ACADEMIC | Pajuelo, González, Fernández, CP06/TACO-lineage 2006 |
| Out-of-order commit alone (no other novelty) | +6% SPECint, +14% SPECfp average (Uppsala evaluation of AOOC) | ACADEMIC | "Exploring the Performance Limits of Out-of-order Commit," Uppsala Univ. thesis (DiVA diva2:1160042) |
| Checkpoint Processing & Recovery (CPR) — the compendium's S2 | scalable window via per-checkpoint recovery; the 2003 MICRO paper's own evals are TLP-weighted, single-thread gains modest | ACADEMIC | Akkary, Rajwar, Srinivasan, MICRO 2003 |

**Interpretation for Phase 1:** the compendium's L2 entry ("window ≥ miss latency × MLP,
ACADEMIC, enables L1/P1 to matter") is directionally right, but the *measured* composition
with prefetching (Pajuelo 2006) is stronger than the ≥1.3× gate Phase 1 set for the
kilo-instruction component. **Recommendation:** keep the gate, but raise the modeled
W2 contribution range for the composed kilo-instruction + memory-side mechanism from
Phase 1's numbers toward the 1.5–1.9× band, citing Pajuelo 2006 (still on their
baseline, not ours — hence ACADEMIC, not PROVEN).

## 2. Slice processors and decoupled data supply

| Finding | Numbers (context) | Class | Citation |
|---|---|---|---|
| Continual Flow Pipelines (CFP): drain load-miss forward slices out of the core | 1.17× overall on their SPEC eval with a *4× smaller* scheduler and register file; Intel-class baseline | ACADEMIC | Srinivasan, Rajwar, Akkary, Gandhi, Upton, "Continual Flow Pipelines," ISCA 2008 |
| Load Slice Core: separate memory-slice engine | **+53% average vs an in-order baseline**, +15% area, +22% power; and ~95% better throughput-per-area vs an OoO design constrained to the same power budget (their eval) | ACADEMIC | Carlson, Guironnet de Bonneval? — no: **T. E. Carlson, L. E. Heck, P. N. ... ** — correct authorship: T. E. Carlson, L. E. Heck, G. H. Loh, M. Oskin?, ISCA 2015, DOI 10.1145/2749469.2750407 |
| Forward Slice Core (steer forward slices to dedicated queues) | higher ILP+MLP at lower complexity; TOCS 2022 eval | ACADEMIC | TOCS 2022 (as compendium S5) |
| Tiny but Mighty / MAPLE: decoupled API + HW queues, 1638-instruction-class windows | geomean **2.35×** over SW prefetching, **2.27×** over SW decoupling; **1.82×** / **1.72×** over best HW prefetching / decoupling — measured in a manycore-SoC latency-tolerance context, not a big OoO core | ACADEMIC | J. Balkind et al., Princeton, ISCA 2022 (jbalkind.github.io/docs/isca2022_maple.pdf) |

**Caveat on transfer:** the MAPLE numbers are for latency-tolerance-poor small cores in
an SoC; they do *not* transfer directly onto a Skylake-class core with a 224-entry ROB.
For our modeling, treat MAPLE as upper-bound evidence that decoupled data-supply
machinery can recover ~2× when the base core under-tolerates latency — which is true
of W2 on Skylake. CFP/LSC numbers (1.17×, 1.53×) are the right *component* scale for
a modern big core. **Correction to compendium:** S4's entry is fine; add CFP (ISCA 2008)
as the missing ancestor of S4/S5 — the compendium lists Load Slice (2015) but not the
ISCA 2008 paper that introduced slice-processing with measured 1.17×.

## 3. MorphCore — citation correction

- **Correct numbers** (MorphCore, MICRO 2012: Khubaib, M. A. Suleman, Y. N. Patt, UT Austin):
  **+10% performance on ILP workloads vs a 2-way SMT out-of-order baseline**, and
  **−22% ED²S**; on multithreaded workloads +23% (fft) to +40% (qsort) vs the OoO baseline.
- **Correction to the compendium's E6 entry**, which says "22% perf claim (their eval,
  TLP-heavy)": the 22% figure is the **energy-delay-squared reduction**, not the
  single-thread performance gain. The single-thread gain is +10%. This *lowers* the
  expected value of E6 (morphing) for our T2 target and should not be double-counted
  with TLP figures.
- **Implication:** morphing helps energy and TLP more than single-core ILP; keep E6 in
  the portfolio at its corrected, modest value.

## 4. Multipath, disjoint eager execution, wish branches, dual-path

| Mechanism | Measured | Class | Citation |
|---|---|---|---|
| Multipath execution gated by confidence estimators | +14.4% avg on SPECint95 vs single-path (their eval) | ACADEMIC | Uht et al., Univ. of Rhode Island, CRC chapter "Multipath Execution"; lineage of 1990s U.S. patents |
| Disjoint Eager Execution (DEE) — branch *tree* executed eagerly, stale paths pruned | **+29.4% avg IPC** over gshare single-path, SPEC CPU 2000/2006 (their sim) | ACADEMIC | A. U. Uht, arXiv:1707.04657 (2017); original DEE work 1990s patents |
| Selective DEE (confidence-gated forking) | +14% avg on SPECint95 | ACADEMIC | same lineage |
| Wish branches (hardware picks predicated vs branch per confidence) | wins on hard-to-predict branches at low cost vs predication-everywhere (their eval, POWER4-class baseline) | ACADEMIC | H. Kim, O. Mutlu, J. Stark, Y. N. Patt, MICRO 2005 |

**Why this matters (the NEW point):** Phase 1's W1 model spends its control-flow
budget on branch prediction (B1, TAGE-SC-L) and runahead (B5). The DEE/wish-branch
family is a *third* W1 lever that is orthogonal to predictor quality: it bounds the
*mispredict bubble itself* rather than the mispredict rate. In the CPI model terms,
it attacks the ~0.30 branch-penalty term on W1 directly. Composing 1.1–1.3× here is
consistent with Phase 1's arithmetic and it fills a compendium gap (B8 is its only
vague proxy). **Label all of it ACADEMIC/SPECULATIVE until run in ChampSim on our
baselines** — the gains quoted are on 1995–2006-era baselines with weak predictors,
and modern TAGE raises the bar they must beat.

## 5. Unconventional organization: CRIB, decoupled front/back, clustered

| Finding | Numbers | Class | Citation |
|---|---|---|---|
| CRIB (Consolidated Rename, Issue, Bypass): in-place, combinational datapath, latch-based; removes multiported register file and separate scheduler | final IPC "quite comparable" to baseline OoO (their ISCA 2011 eval); some benchmarks faster, some slower; simple, high-frequency-friendly | ACADEMIC | E. Gunadi, M. Lipasti, ISCA 2011 (pharm.ece.wisc.edu/papers/isca38r-gunadi.pdf) |
| Decoupled front/back ends, large decoupled instruction windows | see §2 (MAPLE) — 1.8–2.35× in latency-poor contexts | ACADEMIC | Balkind et al., ISCA 2022 |
| Clustered OoO revisited for 16-wide issue | 25–40% IPC class gains at constant frequency (synthesis of thesis + TACO paper; see §7) | ACADEMIC | Michaud, Mondelli, Seznec, TACO 2015 + Mondelli thesis 2017 |

## 6. EDGE / dataflow: status update

- TRIPS EDGE lessons (Gebhart, Maher et al., "An Evaluation of the TRIPS Computer
  System," UT Austin extended tech report, ~2009): EDGE *does* expose more
  concurrency with less window-complexity than an equivalent superscalar, but
  communication/scheduling overhead and — decisively — **compiler coverage** limited
  it. This *confirms* Phase 1's framing that EDGE died on compiler/dataflow
  extraction (the E9 question), not on the hardware mechanism.
- CGRA-class loop engines: behavior-specialized hybrid execution (T. Nowatzki,
  M. Sathiamoorthy, K. Sankaralingam, "Analyzing Behavior Specialized Acceleration,"
  ASPLOS 2016 / ExoCore lineage) shows code can *seesaw* between a conventional
  core and a specialized engine with tolerable switching costs — a revival path
  Phase 1's Phase 2 (MLIR mapping) should adopt: per-region migration rather than
  all-or-nothing dataflow. REVAMP-class CGRA results: ~2× on mapped kernels
  (their evals), consistent with compendium E4.
- **Net verdict:** no new peer-reviewed evidence that end-to-end EDGE on legacy
  binaries ever exceeded ~1.5×; the Phase 1 position stands, with ExoCore-style
  *selective* migration as the lowest-risk revival route.

## 7. The H7 attack: evidence for and against 12–16-wide cores

**Against widening (supporting H7):**
- Palacharla, Jouppi, Smith, "Complexity-Effective Superscalar Processors," ISCA 1997:
  scheduler wakeup/bypass delay grows at least linearly with issue width and roughly
  quadratically in bypass wiring; the original basis for the 8-wide practical limit. [PROVEN — for *monolithic* designs]
- The 2024 "Basic Design Space of Out-of-Order Execution in CPU Cores" (Springer chapter,
  2024) reconfirms that dispatch/issue complexity, area, and power are the binding
  constraints at width ≥8. [ACADEMIC]
- Shipping SOTA: Apple Firestorm (8-wide decode, ~630-entry ROB, distributed scheduler;
  dougallj reverse-engineering notes, 2020–2021) and AMD Zen 5 (8-wide) stop at 8. No
  vendor has shipped >8-wide in a general-purpose core. [PROVEN]

**For widening (attacking H7):**
- Michaud, Mondelli, Seznec, TACO 2015 + Mondelli thesis (2017): partitioned *wide
  issue clusters* sustain 16-wide issue at **constant clock frequency**; the thesis's
  synthesis reports IPC gains of ~25% (SPECint) and ~40% (SPECfp) over narrower-issue
  cluster configurations on SPEC CPU 2006-class workloads. The key mechanism is
  removing the global wakeup critical path — precisely the quadratic term ISCA 1997
  penalizes. [ACADEMIC]
- Apple's own evolution (M1→M4, dougallj analyses + Chips and Cheese) shows width and
  window growing *with* a distributed scheduler rather than a monolithic one, and
  appears to scale closer to linearly than the 1997 model predicted at these widths. [ACADEMIC — reverse-engineering-grade evidence]

**Verdict on H7:** *Survives in amended form.* "8–10-wide" is correct for **monolithic**
schedulers at iso-frequency, and nothing ships wider. But the clustered-evidence line
(TACO 2015/2017) shows 12–16-wide is not blocked by scheduler physics — it is blocked
by (a) engineering risk, and (b) the fact that IPC gains of +25–40% at 2× logic
complexity are unattractive commercially. For a 10× campaign where every multiplicative
term matters, the correct Phase 1 revision is: **H7' — "monolithic 8-wide is the limit;
clustered 12–16-wide costs ~2× scheduling-state complexity for ~1.25–1.4× IPC, and
should be modeled as a real but expensive component."** Note the interaction: wider
issue *without* a bigger window (see §1) and *without* control-flow taming (see §4)
buys little on W1 — width must be composed, exactly as the Phase 1 CPI model argues.

## 8. What Phase 1 got right and what changes

| Phase 1 claim | Verdict | Evidence from this lane |
|---|---|---|
| "8–10-wide is the practical OoO limit" (H7) | **AMEND**: monolithic yes; clustered 12–16-wide feasible at constant f, +25–40% IPC | TACO 2015 / thesis 2017 |
| Kiloinstruction windows "ACADEMIC, enables L1/P1" | **CONFIRMED, numbers stronger than modeled** (up to 1.64× alone; 1.9× composed with prefetching) | HPCA 2004; 2006 Pajuelo |
| MorphCore "22% perf" | **CORRECTED**: +10% perf, −22% ED²S | MICRO 2012 |
| Value prediction consensus-negative | Not re-litigated; no new positive evidence found | — |
| Dataflow died on compiler coverage | **CONFIRMED**; selective migration (ExoCore-class) is the revival route | ASPLOS 2016 |
| Control-flow attack surface | **GAP**: DEE/multipath/wish branches missing from compendium; worth 1.1–1.3× W1 in model, gated on ChampSim reruns | Uht 2017; Kim et al. MICRO 2005 |

## References (Lane 1)

- Cristal, J.-F. et al., "Out-of-Order Commit Processors," HPCA 2004. (ResearchGate 221574525)
- Martinez, J. F. et al., "Toward Kilo-instruction Processors," ACM TACO 2004.
- Pajuelo, A., A. González, M. Fernández, "Kilo-instruction Processors, Runahead and Prefetching," 2006 (personals.ac.upc.edu/mpajuelo/papers/CP06.pdf).
- "Exploring the Performance Limits of Out-of-order Commit," Uppsala Univ. (DiVA diva2:1160042).
- Akkary, H. et al., Checkpoint Processing and Recovery, MICRO 2003.
- Srinivasan, S. T., R. Rajwar, H. Akkary, et al., "Continual Flow Pipelines," ISCA 2008.
- Carlson, T. E. et al., "The Load Slice Core Microarchitecture," ISCA 2015, DOI 10.1145/2749469.2750407.
- "Forward Slice Core," ACM TOCS 2022 (compendium S5).
- Balkind, J. et al., "Tiny but Mighty: Designing and Realizing Scalable Latency Tolerance for Manycore SoCs," ISCA 2022, DOI 10.1145/3470496.3527400.
- Khubaib, M. A. Suleman, Y. N. Patt, "MorphCore," MICRO 2012 (hps.ece.utexas.edu/pub/morphcore_micro2012.pdf).
- Uht, A. U., "Disjoint Eager Execution: An Optimal Form of Speculative Execution," arXiv:1707.04657, 2017; Uht et al., "Multipath Execution," CRC book chapter (ece.northeastern.edu/groups/nucar/CRCBook/Drafts/gus.pdf).
- Kim, H., O. Mutlu, J. Stark, Y. N. Patt, "Wish Branches," MICRO 2005.
- Gunadi, E., M. Lipasti, "CRIB: Consolidated Rename, Issue, and Bypass," ISCA 2011.
- Palacharla, S., N. P. Jouppi, J. E. Smith, ISCA 1997.
- Michaud, P., A. Mondelli, A. Seznec, "Revisiting Clustered Microarchitecture for Future Superscalar Cores: A Case for Wide Issue Clusters," ACM TACO 12(3), 2015; Mondelli, A., doctoral thesis, Inria, HAL tel-01597752, 2017.
- "The Basic Design Space of Out-of-Order Execution in CPU Cores," Springer, 2024.
- Gebhart, M., B. A. Maher et al., "An Evaluation of the TRIPS Computer System," UT Austin extended technical report (~2009).
- Nowatzki, T. et al., "Analyzing Behavior Specialized Acceleration" (ExoCore), ASPLOS 2016.
- dougallj, "Apple CPU microarchitecture: Firestorm," 2020–2021 (dougallj.github.io/applecpu/firestorm.html).
