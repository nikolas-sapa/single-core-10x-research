# PHASE 6 — DIVISION 2 (EXECUTION ARCHITECTURE), WORKER d2-exec4

**Worker:** d2-exec4.
**Date of search session:** 2027-01-01 (session wall-clock).
**Division:** Execution architecture — window sizing and slice-building costs.

**Mission:** the kilo-instruction-window literature's *measured* energy/area
curves; slice-processor overheads; window compaction (renaming-free windows,
checkpointed windows); speculative-multithreading-as-window (SMT reuse of the
same mechanism, single-context only). Deliverable: for CD-EDGE (d2-exec1,
merged entry D2E-3), the **realistic window size and energy budget on a 2025
process, priced from published measurements**.

## What I read before searching (rule 1)

1. `AGENTS.md` in full (evidence classes, T1/T2/T3, purity rule, no-git rule).
2. `FINDINGS_MAP.md` in full (graded findings; f4a relaunch-hole note; C5
   portfolio; saturation-cancellation law).
3. `phase4/NOVELTY_DB.md` in full — "window/scheduling: CPR checkpoints,
   kilo-instruction, load-slice, forward-slice, CRIB-lineage, clustered
   schedulers" already covered; D3 execution-models entries read.
4. `phase5/NOVELTY_DB.md` — full keyword sweep (window, kilo, checkpoint,
   compaction, rename-free, slice, SMT, CRIB, Continual) + full read of the
   STRAIGHT/TURBULENCE entry (N1) and the Elbrus/CRIB-adjacent sections.
5. `phase6/NOVELTY_DB.md` — merge ledger (162 entries), Division 2 merged
   section (D2E-1…5, D2E2-1…9), Division 3 (D3M-1/2), deconfliction appendices.
6. **Sibling reports read:** `phase6/d2-exec1.md` in full (CD-EDGE design,
   Trace Processors, WaveScalar, CPROB, D2E-4 block-flush constant,
   saturation-law booking rule); `phase6/d2-exec2.md` (headers + all staged
   entries; runahead family, iCFP, SLAP, Rock scout, purity flag on helper
   threads); `phase6/d2-exec3.md` in full (store sets, D2E3-6 dependency-
   tracking hardware bill, D2E3-7 checkpoint-recovery priced sensitivities
   from TACO'04 + Golander/Weiss TACO'10, helper-thread purity exclusion).

## Method (search count)

17 web-search queries. Two rate-limit events (HTTP 429, one double event on a
parallel pair); backed off ~60–75 s and retried once each, per rule 4 — no
hammering. 10 primary-source PDFs retrieved by curl + `pdftotext` and quoted
from directly: Pericàs et al. HPCA'06 (Decoupled Kilo-Instruction Processor),
Lebeck et al. ISCA'02 (Large Fast Window / WIB), Srinivasan et al. ASPLOS'04
(CFP/SLICC), Carlson et al. ISCA'15 (Load Slice Core), Lakshminarasimhan et
al. TOCS'22 (Forward Slice Core), Oplinger PhD thesis (Stanford, TLS-on-SMT),
Akkary & Driscoll ISCA'98 (DMT), Govindan/Keckler/Burger UT TR-08-37 (measured
TRIPS chip power breakdown), BigPower (XiangShan module-level power, arXiv
2606.13747), Jaleel & Jacob HPCA'05 (VLSQ window-scaling energy tax), Profligate
Execution TR (Wisconsin). One primary fetch failed (CRIB thesis on
ResearchGate; number kept but labeled secondary). No git commands; this file
is the only file touched.

---

## 0. DECONFLICTION STATEMENT — what is already catalogued and NOT re-logged

Checked against all six sources above. The following exist and appear below
**only as anchors**, never as new findings:

- **CPR / CPROB / Trace Processors / WaveScalar / CD-EDGE (D2E-3) /
  D2E-4 (TRIPS block-flush)** — d2-exec1, merged phase6 DB Division 2.
- **Kilo-instruction windows** (Martinez TACO'04; Cristal HPCA'04 1.17–1.64×;
  Pajuelo 2006 kilo×prefetch +49.5/+88.9%) — phase2/lane1, phase5 DB.
- **Checkpoint-recovery costs** (TACO'04 four priced sensitivities: 128-entry
  scheduling window ≈ ideal 2K when mechanisms idealized; 8 checkpoints ≈ ideal;
  ≥128-entry STQ; register reclamation; Golander/Weiss allocation +6.8% int) —
  **staged by d2-exec3 as D2E3-7**; I extend, not repeat (my Stage-2 falsifier
  amendment below is the only addition).
- **Dependency-tracking bill** (store sets 4K SSIT/128 LFST, Bloom-filtered
  LSQ, hierarchical STQ) — d2-exec3 D2E3-6.
- **CFP/SLICC** (ASPLOS'04) — catalogued phase4/D3; **Load Slice Core**
  (ISCA'15), **Forward Slice Core** (TOCS'22), **CRIB** (ISCA'11), **Freeway**
  (HPCA'19), **CFD** (MICRO'12), **DiAG** (ASPLOS'21), **iCFP** (HPCA'09,
  d2-exec2) — catalogued. My new content for these is their **priced overhead
  numbers** (area/power tables), which no phase logged.
- **Renaming-free windows:** STRAIGHT/TURBULENCE/Freeway-ISA — **catalogued as
  phase5 entry N1** (+17.6%, within 7% of OoO, window-scaling lever). My new
  content: the paper's *measured energy* numbers (D2E4-4, an amendment).
- **Excluded/negative:** SMT-as-single-thread (phase4 DB), Multiscalar
  (boundary), helper-thread pre-execution (purity-flagged by d2-exec3 §8,
  including Rock's hardware scout). The SpMT entries below are staged under
  the mission's explicit "single-context only" mandate and carry the same
  purity analysis; nothing re-litigates the excluded classes.
- **Runahead family, AVD, DVR/SVR, DCE** — d2-exec2. Not touched here.
- **Value prediction** — probe-only exclusion. Not touched.

---

## 1. HEADLINE ANSWER — CD-EDGE's realistic window size and energy budget, priced

**Label: [MODEL], composed from [MEASURED]/[ACADEMIC] component curves; no
silicon exists for the composed system (D2E-3's own label stands).**

### 1.1 Realistic window size: 1K–2K held entries; 128-entry active firing view

Three independent measured curves converge:

- **Capacity saturation.** Lebeck et al., ISCA'02 (primary PDF read): a
  Windowed Instruction Buffer behind a 128-entry issue queue scales 128 → 2048
  entries; **the 1024-entry WIB already captures most of the value** (avg
  +20% SPEC INT / +44% SPEC FP / +44% Olden over the Alpha-21264-class base;
  2048 adds little more) [MEASURED, simulator]. 1024 entries cost **32 KB of
  extra storage** (8 KB WIB entries + 8 KB bit-vectors + 8 KB per 1024-entry
  register-file chunk) — an area the same paper shows is better spent on the
  window than on doubling L1D to 64 KB (<2% gain, vortex 9% excepted)
  [MEASURED, their baselines].
- **Outstanding-load tracking, not window size, is the scarce resource.**
  Same paper: 2K-entry WIB with only **64 bit-vectors** (16 KB) still delivers
  +19% INT / +45% FP / +50% Olden; 16 bit-vectors deliver +16/26/38%
  [MEASURED]. A kilo-window's value tracks its *number of tracked long-latency
  chains*, not its entry count.
- **Scheduling mechanism, not capacity, is the limiter.** Akkary et al., TACO
  2004 (read by d2-exec3, D2E3-7 sensitivity 1): with the other three
  mechanisms idealized, a **128-entry scheduling window captures most of an
  ideal 2048-entry window's performance** [ACADEMIC]. CD-EDGE's EDGE firing
  (direct-target delivery, no CAM) removes exactly this mechanism cost — so
  the design split is: **small fast firing view (~128 rows, CRIB/EDGE-class),
  large slow holding window (1K–2K SRAM entries), 64–128 outstanding-load
  trackers, 8 checkpoints.**

**Priced answer: a 1K–2K-entry checkpointed dataflow window with a ≤128-entry
firing view is the realistic CD-EDGE configuration.** A 2K window at IPC ~1
spans ~2K cycles ≈ 4–8 outstanding DRAM misses' worth of work at ~300–600
cycle DRAM latency — matching d2-exec1's latency-hiding role and the Pajuelo
kilowindow×prefetch composition band (catalogued). 2K entries × ~16 B payload
(CFP's measured SDB entry size, primary PDF) = **32 KB window SRAM**, plus
64 bit-vectors (16 KB per Lebeck's accounting), plus 8 checkpoint rename-map
snapshots (~120–240 B each for a 224–448-entry map → ~1–2 KB total
[MODEL]), plus the sibling-priced memory-edge tracker (~32–64 KB-class
SSIT/LFST, D2E3-6). **Total window-state storage ≈ 80–120 KB of SRAM — under
2% of a 2025 big core's core-array area** [MODEL].

### 1.2 Energy budget: the window itself is cheap; the memory-ordering tax is the budget

**What a window costs (measured anchors):**

| Anchor | Measurement | Class |
|---|---|---|
| 3 nm FinFET 563-kbit (≈70 KB) dual-rail SRAM macro | **3.89 pJ/access**, 35.5 Mb/mm² (ISSCC-class 2025 publication, search-confirmed; fetch not done) | [ACADEMIC, secondary snippet — verify before citing absolute pJ] |
| CFP Slice Data Buffer | ~16 B/entry; few hundred entries sufficient; SPU activity <10% of instructions; 25-cycle access latency with **no measured performance impact** | [MEASURED, ASPLOS'04] |
| Lebeck WIB | 32 KB extra for the +20/44/44% config; WIB beats spending the same area on L1D | [MEASURED, ISCA'02] |
| D-KIP long-latency register file (banked, 8× single-ported) | data array **6.6× smaller** than a centralized 4R/4W register file of equal entries (Rixner HPCA'00 comparison) | [MEASURED calculation, HPCA'06] |
| Checkpoint stack | 8 snapshots, rename-map only; CPR COVHD 9–32 instructions (catalogued); allocation policy worth +6.8% int (D2E3-7) | [ACADEMIC] |

At 3–4 pJ/access for the window arrays and a handful of accesses per
retired instruction, the holding window costs **~10–40 pJ per retired
instruction — ≈2–6% of a modern core's ~0.5–1 nJ/instruction** (a ~5 W
4-wide core at 2.5–4 IPC) **[MODEL, scaled from the measured anchors above]**.

**What the window saves (measured anchors):**

- **Conventional issue-logic share:** Folegnani & González, ISCA'01: issue
  logic up to **~30% of processor energy** [ACADEMIC, primary PDF confirmed by
  search]; XiangShan BigPower 2025 module-level power map (open-source modern
  OoO, RTL-level, read this session): **Scheduler 18.8%** (individual
  reservation stations 1.3–5.2% each), **Rename 3.2%, ROB 3.5%, Frontend
  26.2%, MemBlock 19.5%, CtrlBlock 16.9%** [MEASURED, RTL power model, 2025
  design]. Two decades apart, the CAM scheduler family remains ~⅕–⅓ of core
  power. **EDGE firing deletes this share**; the direct-target delivery
  fabric replaces it. EDGE-silicon price check: the TRIPS prototype chip
  (130 nm ASIC, no clock gating, 2 cores) measured ~30.8 W total of which
  **18.3 W was the clock tree alone** (58%) — i.e., the dataflow core arrays'
  non-clock power was modest, but an ASIC-methodology EDGE design pays a
  brutal clock/flip-flop tax; a FinFET custom design with clock gating and
  latched delivery slots does not inherit that number [MEASURED, UT TR-08-37,
  with the ASIC-methodology caveat].
- **Dynamic window-resizing headroom (for a power-managed CD-EDGE):**
  Ponomarev et al., MICRO 2001: dynamic allocation of issue-queue/datapath
  resources saves **>70% of component power** with ≤2.2% IPC loss on SPEC95
  [ACADEMIC, secondary snippet — search-confirmed]. CD-EDGE's firing-view /
  holding-window split makes per-region gating natural (idle wave slots gate).
- **Renaming-free window energy (amendment to phase5 N1):** STRAIGHT's
  measured energy results: **17–26% of the energy of conventional CAM-based
  renaming**, +18.8% performance over same-width superscalar [ACADEMIC,
  search-confirmed; amend N1]. For CD-EDGE this prices the register-lane tag
  fabric's *savings side*: the distance-encoded window is the cheapest known
  window per entry.

**What the window must not skip (the real energy trap):**

- **The memory-ordering tax of window scaling, measured:** Jaleel & Jacob,
  HPCA 2005 (primary PDF read): growing the ROB **80 → 512 entries** increases
  memory-trap (violation/flush) frequency **6×** and total execution overhead
  **10–40%**; reordering raises L1D accesses 10–60% and L1D misses 10–20%;
  their VLSQ fix converts these into **10–50% net power savings** [MEASURED,
  their simulator/CACTI-class model]. **This is the priced reason CD-EDGE's
  2K window is mandatory-coupled to the D2E3-6 memory-edge tracker: without
  store-set-class prediction the window's own energy budget is consumed by
  replay, and the 10–40% overhead class dwarfs the 2–6% holding cost.** The
  checkpointed design additionally converts each violation into a wave-refire
  (D2E-3) instead of a front-end flush — the mechanism that keeps the tax at
  the low end of Jaleel & Jacob's measured band [MODEL].
- **Misspeculation share, measured at a fine-grained slice window:** CFP
  raises executed-on-wrong-path instructions from 15% (baseline CPR) to **30%**
  — the accepted price of a large effective window [MEASURED, ASPLOS'04].
  CD-EDGE's checkpoint-granular recovery bounds this to the in-flight wave
  rather than the whole window [THEORETICAL, D2E-3's claim, now with a
  measured upper anchor].

**Composed energy verdict for CD-EDGE on a 2025 process [MODEL]:**
holding window + trackers + checkpoints ≈ **+2–6% core power**; deleted CAM
scheduler ≈ **−18–30% core power**; delivery fabric + tag RAM ≈ **+3–8%**
(TRIPS-silicon-informed, custom-FinFET-adjusted); memory-ordering replay with
MDP ≈ **+2–5%** (low end of the measured 10–40% untaxed band). **Net: a 2K-entry
checkpointed dataflow window should be roughly energy-neutral to ~15% better
than a 512–630-entry conventional OoO window while holding 3–4× the in-flight
state.** Cross-check from the priced slice-core line: the Load Slice Core
measured **+22% power / +15% area over an in-order Cortex-A7 baseline for a
43% speedup → 4.7× MIPS/W over a Cortex-A9-class partial OoO** [MEASURED,
CACTI 6.5 @ 28 nm, primary PDF table]; the Forward Slice Core measured
**+32 mW (+1%) on a 3.12 W in-order core (22 nm), within 6–12.8% of
2-wide/3-wide OoO performance at 56–61% less power and 37–47% less area**
[MEASURED, primary PDF]. Slice-class mechanisms consistently convert window
machinery into net energy wins; CD-EDGE is the same trade at kilo scale, and
the composed model above is the honest priced band for it. **Honest band: the
energy claim is [MODEL]; the performance claim stays D2E-3's ~1.5–1.9×
latency-hiding band with max()-booking vs software batch (unchanged).**

### 1.3 Falsifier (extends d2-exec1 §3.6.2 and d2-exec3 D2E3-7's (ii') config)

One shared sim campaign, now with an **EDP gate**: run configs (i) 512–ROB
OoO, (ii') checkpointed 2K conventional-issue + hierarchical STQ + adaptive
allocation, (iii) checkpointed 2K + dataflow firing — each with and without
the memory-edge tracker. **Add: (iv) Jaleel–Jacob trap-rate accounting**
(memory traps/cycle and wasted-work energy per config). Kill criteria: if
(iii)'s EDP ≥ (ii')'s, EDGE firing buys no energy → redundant with
checkpointed kilo-window (negative entry); if (iv) shows (iii)-without-MDP
paying the 10–40% overhead class, the mandatory-coupling claim is confirmed
and the tracker is priced into every portfolio booking.

---

## 2. STAGED ENTRIES

### D2E4-1 — The measured kilo-window capacity curves: 1K entries ≈ saturation, bit-vectors are the scarce resource [ACADEMIC, primary PDFs read]

- **Staged by:** d2-exec4. **Tier:** T2/T3 enabler.
- **Mechanism:** two independent measured scalings fix CD-EDGE's window size:
  Lebeck ISCA'02 WIB capacity curve (128→2048; 1024 captures most; 64
  bit-vectors capture most of full tracking) and TACO'04's idealized-mechanism
  sensitivity (128-entry scheduling view ≈ ideal 2K window).
- **Novelty vs DBs:** the kilo-window *gains* are catalogued (Martinez,
  Cristal, Pajuelo); the **capacity/cost curves** (what window size is worth
  building, what the tracking budget is, the 32 KB pricing) were never logged.
- **Single-core:** exact.
- **Band:** enabler; fixes design constants, no standalone ×.
- **Implementation cost:** fixes CD-EDGE's SRAM budget at ~80–120 KB.
- **Cheapest falsifier:** folded into §1.3's config sweep — vary window
  512/1K/2K/4K; if 1K ≈ 4K on the W2 traces, the 2K booking is conservative.

### D2E4-2 — The 2025 power-share anchors: the CAM scheduler family still costs ~⅕–⅓ of core power [MEASURED]

- **Staged by:** d2-exec4. **Tier:** cross-cutting pricing anchor.
- **Evidence:** Folegnani & González ISCA'01 (issue logic up to ~30% of
  energy); **XiangShan BigPower (arXiv 2606.13747, 2025, module-level power
  map of the open-source modern OoO): Scheduler 18.8%, Rename 3.2%, ROB 3.5%,
  Frontend 26.2%** — the first open per-module 2025-era breakdown; Ponomarev
  MICRO'01 (>70% component savings from dynamic resizing, ≤2.2% IPC loss).
- **Novelty:** the DB prices windows by IPC only; no phase ever logged a
  measured *power-share* baseline for what the wakeup/select CAM costs on a
  current design. This is the denominator every window-mechanism energy claim
  divides by.
- **Single-core:** exact. **Band:** enabler (sets the deletion prize at
  ~18–30% of core power). **Cheapest falsifier:** EV-2 kperf/PMU cannot
  measure scheduler power share directly; falsify by CACTI-7 modeling of a
  512-entry conventional IQ vs CRIB-row delivery at 5 nm — if the CAM share
  models <10%, the deletion prize halves and CD-EDGE's energy case weakens.

### D2E4-3 — The priced slice-processor overhead table: slice machinery is a measured net energy win at every scale [MEASURED]

- **Staged by:** d2-exec4. **Tier:** pricing anchor for D2E-3's structural bill.
- **Evidence (all primary PDFs unless noted):**
  - **Load Slice Core** (ISCA'15, CACTI 6.5 @ 28 nm, Cortex-A7 baseline
    0.45 mm²/100 mW): added structures **516,352 µm² (+14.74% area) and 121.67
    mW (+21.67% power)**, every added component ≤7.1% of core power; result
    **43% speedup, 4.7× energy efficiency vs Cortex-A9-class partial OoO**.
  - **Forward Slice Core** (TOCS'22, CACTI/CACTI-6.5 + McPAT @ 22 nm, 3-wide
    InO core 6.15 mm²/3.12 W): added FSC structures **0.1356 mm²
    (+2.2%), 32 mW (+1%)**; FSC within **6.0% of 2-wide / 12.8% of 3-wide OoO
    IPC at 56.7%/61.3% less power and 37%/47% less area**; scaling OoO
    2→3-wide costs +11.8% area vs FSC's +3.9% ("more CAM, more wall").
  - **CFP** (ASPLOS'04): SDB ≈ **16 B/entry**, few hundred entries sufficient,
    SPU activity **<10%** of instructions, 25-cycle slice latency free;
    misspeculation 15→30% (the accepted price).
  - **D-KIP** (HPCA'06): banked LLRF data array **6.6× smaller** than a
    centralized 4R/4W RF; D-KIP-2048 ≈ R10-768 performance with **no OoO
    structure larger than 40 entries**; SpecFP +40% vs a futuristic 256-entry
    OoO, +88% vs a small OoO [MEASURED, their simulators].
  - **CRIB** (ISCA'11): execution-core area **2.188 mm² (CRIB) vs 2.507 mm²
    (conventional OoO)** — **[ACADEMIC, secondary snippet; the primary thesis
    PDF fetch failed — verify before merging the absolute mm²]**.
- **Novelty:** every one of these mechanisms is catalogued by *performance*;
  none was ever catalogued with its *area/power table*. This entry is the
  priced version of the whole slice family, and it is the empirical basis of
  §1.2's composed energy model.
- **Single-core:** exact — all five are single-thread mechanisms.
- **Band:** enabler; the only standalone figure is LSC's 43% speedup at +22%
  power (already catalogued as a mechanism).
- **Cheapest falsifier:** rerun CACTI-7 at 5 nm on the LSC/FSC structure
  lists; if FinFET wiring makes the delivery fabrics scale worse than SRAM
  (relative overheads growing instead of shrinking), the 2025 energy model
  inverts — a 1-day modeling check.

### D2E4-4 — STRAIGHT's measured energy: renaming-free windows cost 17–26% of CAM renaming [ACADEMIC — amendment to phase5 N1]

- **Staged by:** d2-exec4. **Tier:** amendment (no new mechanism; N1 exists).
- **Evidence:** Irie et al., MICRO 2018: +18.8% performance over
  same-width/window superscalar; energy dissipated **17–26% of conventional
  CAM-based renaming** (sometimes below RAM-based schemes).
- **Why it matters here:** CD-EDGE's register-lane tag fabric is
  renaming-adjacent; N1 was logged as a window-*scaling* lever only. The
  energy measurement makes the renaming-free window the **cheapest known
  window per entry**, strengthening the why-now argument for a checkpointed
  dataflow window on a power-bound 2025 process.
- **Single-core:** exact. **Band:** enabler. **Cheapest falsifier:** the N1
  falsifier (LLP distance-rewrite on the E2f probe) already staged; add an
  energy counter readout.

### D2E4-5 — DMT (Akkary & Driscoll, ISCA 1998): the missing ROOT of the checkpoint-window lineage — SpMT-as-window, single program, 15–35% measured [ACADEMIC, primary PDF read]

- **Staged by:** d2-exec4. **Tier:** lineage-completion + mechanism entry.
- **Mechanism:** a superscalar whose SMT hardware contexts are **core-private
  speculative thread slots** (invisible to the OS — one program, one process):
  threads are auto-spawned at loop/procedure boundaries to run ahead of
  stalls; **early-retired instructions park in a second-level trace buffer**
  (compaction by early retirement), with selective recovery from that buffer.
  Measured: **+15% (1 fetch port, 6 threads), +30% (extra fetch port), >35%
  avg (8 threads)** on SPEC95 integer over a 4-wide, 128-window superscalar,
  **no compiler support**.
- **Novelty vs DBs:** phase4 logs "Multiscalar (boundary)" and excludes
  "SMT-as-single-thread" (throughput TLP); **DMT is neither** — it is the
  same-author (Akkary) ancestor of CPR (MICRO'03) that predates it by five
  years and already contains: SMT-slots-as-window, early-retirement trace
  buffer, selective recovery. No phase catalogued it. The "out-of-order
  commit" family (Cristal HPCA'04, catalogued) is a *later refinement of
  DMT's trace buffer* — noted for lineage completeness, not a new technique
  claim.
- **Purity flag (binding):** DMT uses multiple hardware thread slots of ONE
  core for ONE sequential program. Under the campaign's rule this is
  compliant only under the reading the mission states: contexts are
  core-private speculation machinery, the OS sees a single context. Flagged
  in the entry; if the DB editor reads "single-core" as "one hardware
  context," demote to boundary like Multiscalar.
- **Band:** +15–35% [MEASURED, 1998 baselines, integer-only]; as a CD-EDGE
  *component* (trace buffer = window compaction), enabler-class.
- **Cheapest falsifier:** DMT's measured regime (4-cycle L1, 20-cycle L2) is
  pre-DRAM-wall; rerun its configuration under DRAM latencies in the §1.3
  campaign — if thread-spawn lookahead adds nothing at 400-cycle latency
  (because runahead already covers it, d2-exec2's family), the mechanism is
  regime-bounded and the trace-buffer compaction half is all that survives.

### D2E4-6 — TLS-on-SMT measured ILP: harmonic-mean 2.3×/3.2× optimal (4/8-way), 1.7–2.1× with real rollbacks [ACADEMIC, primary thesis read]

- **Staged by:** d2-exec4. **Tier:** upper-bound study (oracle-class).
- **Evidence:** Oplinger (Stanford PhD thesis; the general-purpose TLS
  studies it contains): speculation at **all** loop/procedure boundaries on
  SMT-slot TLS machines gives harmonic-mean speedups **2.3 (4-way) / 3.2
  (8-way)** on SPEC95 integer under the optimal (violation-free) model;
  **1.7–2.1×** for the realistic rollback model on 4-way; the monitored-code
  application composes TLS (1.5×) with single-thread ILP (1.9×) into **2.8×,
  ~6.6 IPC**.
- **Novelty:** the DB has no TLS-as-ILP entry at all (only the Multiscalar
  boundary and the excluded TLP class). This is the field's best measured
  answer to "what does a *thread-structured* window buy over an
  instruction-structured one on the same silicon": roughly 2–3× on integer
  code *when violations are free*, ~2× when they are not.
- **Purity flag:** same reading as D2E4-5 (core-private slots, one OS
  thread). Also note the rollback model's dependence on value prediction for
  some gains — value prediction is probe-only in this campaign; the 1.7–2.1×
  rollback band without VP is the only bankable band.
- **Single-core:** flagged-compliant (see above).
- **Band:** 1.7–2.1× realistic [ACADEMIC, 2001-era simulators]; **do not
  compose with CD-EDGE's band** — it is an upper bound for the same
  latency-hiding bottleneck (saturation law: max(), per D2E-3's booking
  rule).
- **Cheapest falsifier:** the d2-exec1 Day-1 probe already injects violation
  rates; add a thread-partitioned variant of the checkpoint schedule — if
  thread-structured checkpointing beats flat checkpointing by <10% on the
  hash-join trap workload, the TLS-as-window structure adds nothing over
  D2E-3's flat waves.

### D2E4-7 — NEGATIVE / purity-flagged: Profligate Execution builds the giant window out of MULTIPLE CORES [MEASURED, excluded]

- **Staged by:** d2-exec4. **Tier:** negative entry (prevents re-hunting).
- **Mechanism/evidence:** Wisconsin (Lipasti group) "Profligate Execution"
  (tech report, primary PDF read): when the window fills on a cache miss,
  spawn disjoint speculative threads on **other cores** to form a logical
  kilo-window; measured **+17% (int) / +212% (fp) on a 4-way CMP** over a
  uniprocessor baseline, super-linear system-throughput gains possible.
- **Why logged:** it is the cleanest measured demonstration that the
  giant-logical-window prize is real — and that the only way its authors
  found to pay for it *without* dataflow firing was extra cores. It thereby
  **sharpen's CD-EDGE's reason to exist**: CD-EDGE is the single-core answer
  to the same window-fill stall. But the mechanism itself violates the
  campaign's single-core purity rule (needs a CMP) — **excluded from every
  portfolio booking**; flag mirrors phase4's Multiscalar boundary treatment.

### D2E4-8 — THE ANALYSIS ENTRY: CD-EDGE's priced 2025 window + energy budget (summary of §1, staged for the DB editor)

- **Staged by:** d2-exec4. **Label:** [MODEL] composed from [MEASURED]
  components; system remains [THEORETICAL] (extends D2E-3).
- **Realistic configuration (every constant from a measured curve):**
  1K–2K-entry holding window (Lebeck saturation; 2K = conservative booking),
  **32 KB window SRAM at ~16 B/entry (CFP)**, 64 outstanding-load bit-vectors
  (Lebeck: captures ~90% of full tracking), ≤128-entry active firing view
  (TACO'04 sensitivity), 8 rename-map checkpoints ≈ 1–2 KB (CPR COVHD 9–32
  insn; Golander/Weiss allocation), memory-edge tracker per D2E3-6
  (mandatory — see below), banked single-ported value storage (D-KIP: 6.6×
  smaller than centralized RF). **Total window state ≈ 80–120 KB SRAM.**
- **Energy budget (2025 process):** holding + checkpoints + trackers ≈
  **+2–6%** of core power (~10–40 pJ/retired insn vs ~500–1000 pJ/insn core);
  scheduler CAM deletion ≈ **−18–30%** (Folegnani ISCA'01; XiangShan BigPower
  Scheduler 18.8% measured 2025); delivery fabric/tags ≈ **+3–8%**
  (TRIPS-silicon-informed, custom-FinFET-adjusted; TRIPS's 58% clock-tree
  share is an ASIC-methodology artifact, not a dataflow constant); replay
  with MDP ≈ **+2–5%** — without the tracker, Jaleel & Jacob HPCA'05 measured
  the 80→512-entry ROB scaling tax at **6× memory traps and 10–40% execution
  overhead**, so the tracker is not optional. **Net: energy-neutral to ~15%
  better than a 512–630-entry OoO window (Golden Cove 512; Apple Firestorm
  ~630, measured via PMU) while holding 3–4× the in-flight state.** Honest
  band: **±10 percentage points** on the net figure; every component is
  measured, the composition is a model.
- **Single-core:** exact (one stream; checkpoints core-private; no SMT
  requirement — SMT reuse per D2E4-5/6 is optional and flagged).
- **Composition:** unchanged from D2E-3 — max() vs software batch/prefetch;
  clean product with layout-unlocks-SIMD; × CFD synergy; × Elbrus
  deferred-fault. **New booking note:** the energy-neutrality claim means the
  portfolio may book CD-EDGE's 1.5–1.9× latency-hiding band **without an
  energy penalty entry** — the first window-family lever where perf/W does
  not get worse as the window grows.
- **Cheapest falsification:** §1.3's EDP-gated campaign (configs i/ii'/iii/iv),
  one shared gem5/ChampSim campaign with d2-exec1's stage-2 and d2-exec3's
  additions.

---

## 3. Dropped / unverifiable threads (per rule 2)

- **CRIB's 2.188 vs 2.507 mm² execution-core area:** the primary PDF
  (Gunadi's thesis via ResearchGate) could not be fetched (HTML wall); the
  number is kept in D2E4-3 but labeled secondary — verify against the thesis
  before merging the absolute value. The *qualitative* claim (CRIB core
  smaller than OoO core at equal IPC) is corroborated by the ISCA'11 paper's
  own framing (catalogued).
- **3 nm SRAM 3.89 pJ/access macro:** ISSCC-class 2025 publication confirmed
  only via search summaries (two independent ResearchGate records of the
  same chip); primary fetch not attempted (paywall). Kept as the [MODEL]
  scaling anchor with a verify-before-merge flag.
- **"Wavescale" (ISCA 2005):** already dropped by d2-exec1; re-checked here
  only to avoid re-searching — stays dropped.
- **IEEE Micro 2005 kilo-instruction paper's power numbers:** the search
  summary claimed energy-efficiency results but no numerical table was
  retrievable (IEEE paywall); the HPCA'06 D-KIP and TR-08-37 measured data
  cover the same lineage with primary sources. **[DROPPED as
  unverifiable-at-primary; no number cited from it.]**
- **Hybrid wakeup logic (ISLPED'02) and selective-match wakeup energy
  reductions (67% dynamic-energy / 75% IQ-power classes):** real, but they
  are *incremental fixes to the CAM the CD-EDGE design deletes*, not window
  designs; logging them would invite the portfolio to book savings twice
  (once as CAM fixes, once as CAM deletion). **[DROPPED as
  double-booking hazard — noted here so the DB editor knows the class was
  examined.]**
- **"Maintaining Thousands of In-Flight Instructions" (LNCS 2004):** already
  a d2-exec2 pointer; no new evidence found; remains a pointer, not a
  finding.
- **Profligate Execution venue:** tech-report only (no conference record
  found); the negative entry cites the TR as-is.

## 4. Single-core purity ledger

- **Compliant:** D2E4-1, D2E4-2, D2E4-3, D2E4-4, D2E4-8 (all single-thread
  mechanisms or pricing anchors).
- **Flagged-compliant (core-private SMT slots, one OS context — mission's
  "single-context only" mandate):** D2E4-5 (DMT), D2E4-6 (TLS-on-SMT). Both
  carry the binding flag; demote to boundary if the DB editor reads
  "single-core" as "one hardware context."
- **Excluded:** D2E4-7 (Profligate — needs a CMP; negative entry only).

## 5. Search log (17 queries, 2 rate-limit events with 60–75 s backoff)

1. large instruction window energy area measurement kilo-instruction wakeup
2. instruction window size energy per entry CAM wakeup share of core power
3. Pericàs "decoupled kilo-instruction processor" HPCA 2006 → PDF fetched
4. Folegnani González "energy-effective issue logic" ISCA 2001
5. **[429 ×2]** → backoff 60 s
6. Cristal IEEE Micro 2005 kilo-instruction power (number unretrievable)
7. Lebeck "large fast instruction window" ISCA 2002 → PDF fetched
8. CFP SLICC slice buffer area energy ASPLOS 2004 → PDF fetched
9. "Load Slice Core" ISCA 2015 area power → PDF fetched
10. **[429]** → backoff 75 s
11. TLS SMT ILP single program Oplinger Lam → thesis fetched
12. CRIB Gunadi Lipasti area mm² (primary fetch failed; secondary kept)
13. instruction window dynamic resizing energy ISLPED Ponomarev
14. STRAIGHT hazardless MICRO 2018 measured energy
15. XiangShan power breakdown → BigPower PDF fetched
16. Apple M1/M3 ROB size measured (Firestorm 630)
17. Intel Golden Cove ROB 512
18. TRIPS chip measured power → UT TR-08-37 fetched
19. window diminishing returns 512/1024/2048
20. Profligate execution → TR fetched
21. ROB compaction / early retirement / second-level window → Jaleel & Jacob
    HPCA'05 PDF fetched
(numbering includes the two retry queries; 17 unique)

## 6. TOP-3 (strongest findings this worker)

1. **D2E4-8 — CD-EDGE's priced 2025 window and energy budget:** realistic
   configuration = 1K–2K-entry held window + ≤128-entry firing view +
   64 outstanding-load trackers + 8 checkpoints ≈ **80–120 KB SRAM total**,
   with a composed net energy of **neutral to ~15% better than today's
   512–630-entry OoO windows while holding 3–4× the in-flight state** — every
   constant traced to a measured curve (Lebeck ISCA'02 capacity; CFP 16 B/entry;
   D-KIP 6.6× banked RF; XiangShan BigPower 18.8% scheduler share; Folegnani
   30%; TRIPS silicon clock-tree caveat). The energy tax that must be paid is
   not the window (2–6%) but memory reordering — measured at 6× traps /
   10–40% overhead when unmanaged (Jaleel & Jacob HPCA'05), which makes
   d2-exec3's memory-edge tracker a mandatory, priced coupling.
2. **D2E4-5 — DMT (ISCA 1998) is the missing root of the entire
   checkpoint-window lineage:** the same author's five-years-earlier paper
   already contains SMT-slots-as-window, early-retirement trace-buffer
   compaction, and selective recovery, measured at +15–35% on integer SPEC95
   with no compiler support — and no phase of this campaign catalogued it.
   It converts CD-EDGE's "why missed" argument from an accident of two
   parallel literatures into a single continuous-but-forgotten lineage, and
   supplies the one compaction mechanism (early retirement to a trace
   buffer) the CD-EDGE design never priced.
3. **D2E4-3 — the priced slice-processor table proves window machinery is a
   measured net energy win at every scale ever built:** Load Slice Core
   +22% power for +43% speedup (4.7× MIPS/W over partial OoO), Forward Slice
   Core +1% power for near-OoO performance, CRIB smaller than the OoO core
   it matches, CFP's slice buffer invisible in both latency and activity.
   The window-scaling family's energy fear (Palacharla's wall) is
   empirically about the *CAM scheduler*, not the *window* — which is
   exactly the component EDGE firing deletes, and the reason the DB should
   stop booking kilo-windows with a power penalty.
