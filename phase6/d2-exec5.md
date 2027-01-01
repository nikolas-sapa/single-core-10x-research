# PHASE 6 — DIVISION 2 (EXECUTION ARCHITECTURE), WORKER d2-exec5 — WAVE 5

**Worker:** d2-exec5.
**Date of search session:** 2027-01-01 (session wall-clock).
**Division:** Execution architecture — wave 5: the execution-model space beyond
OoO/dataflow/VLIW that waves 1–4 did not cover.

**Mission:** (1) transport-triggered architectures (historically assigned to d12) —
deconflict, do not re-log; (2) wave-pipelining as a CPU (not DSP) mechanism; (3)
self-timed/asynchronous CPU measured results (the AMULET line and successors); (4)
value-prediction EXCLUSION-zone audit — is there a post-2015 mechanism that achieves
value-prediction-like gains without value prediction? If saturated, say so.

## What I read before searching (rule 1)

1. `AGENTS.md` (evidence classes, T1/T2/T3 discipline, purity rule, no-git rule).
2. `FINDINGS_MAP.md` in full (graded findings, relaunch queue, C5 amendment).
3. `phase5/NOVELTY_DB.md` — keyword sweep (transport-triggered, TTC, MOVE, wave
   pipelining, AMULET, asynchronous, self-timed, clockless, value prediction):
   **zero hits for transport-triggered, wave-pipelining, AMULET; value-prediction
   hits read at line 1560 (boundary note).**
4. `phase6/NOVELTY_DB.md` — targeted sections read in full: D3M-1 (Constable
   stable-load reuse + Apple LVP evidence-update, lines 581–596), D3M2-3 boundary
   note (lines 1424–1426), D9H2-6 (superspeculation exclusion-reconfirmation,
   lines 1822–1830), D9H3-4 (counterflow pipeline — the catalogued asynchronous
   pipeline entry, lines 2397–2401), D9H3-5 (silent-store bypass), d9-hist3 lane
   context (line 2388: "AMULET … catalogued"), D2E2-8 merge (line 1383), evidence
   ledger rows 2836/2868, Division 2 merged section, d10-xdom1 drop record
   (asynchronous variational integrators — out of domain).
5. `phase4/NOVELTY_DB.md` — header exclusions list (value prediction probe-only;
   TTA standalone; Multiscalar boundary) + `phase4/d1_forgotten_architectures.md`
   (M-Machine sentinel loads as Ravenel-cousin) + `phase4/d2_memory_frontier.md`
   (E9'/Ravenel framing) + `phase4/d7_interaction_graph.md` (H3 Ravenel ×3).
6. `phase2/lane4_novel_architectures.md` §1 (TTA/TCE — the catalogued TTA
   negative verdict + dual-ISA hybrid sketch) and §6 (asynchronous logic — the
   catalogued AMULET/energy-parity entry with its 1.1–1.3× perf/W [SPECULATIVE]
   model); `phase2/lane5_semiconductor.md` AMULET3i measured row (221 mW @ 85 DMIPS).
7. **Sibling reports read in full:** `phase6/d2-exec1.md` (CD-EDGE, Trace
   Processors, WaveScalar, CPROB, saturation booking rule), `phase6/d2-exec2.md`
   (AVD, runahead family, DVR/SVR, DCE, iCFP, speculative scheduling, SLAP/LAP,
   Rock scout, WDDD'07 baseline warning), `phase6/d2-exec3.md` (store sets, MDP
   lineage, CRIB follow-up null, CD-EDGE hardware bill, checkpoint-recovery
   pricing, MDP-harvest-in-silicon bounding claim), `phase6/d2-exec4.md` (priced
   window/energy budget, DMT root, slice-family power tables, TLS upper bounds,
   Profligate negative). Nothing from any sibling re-logged below.
8. `phase6/probe_report.md` (SLAP/FLOP, Revelator 15.3%, LAP/LVP silicon status).
9. Repo-wide greps: `surfing|Greenstreet|GA144|GreenArrays|Silistix|SpiNNaker|
   DCAP|Kohlhardt|PA-7200|Model 91` → **zero hits anywhere in the repo**; the
   wave-pipelining and async-successor material below is genuinely uncatalogued.

## Method (search count)

14 unique web-search queries (12 returned content; 2 hit HTTP 429 — one single,
one double on a parallel pair — backed off 45–60 s and retried, per rule 4; no
hammering). Plus 5 primary-source fetches via curl + pdftotext: Burleson et al.
"Wave-pipelining: A Tutorial and Research Survey" (IEEE TVLSI 6(3), 1998 —
full text read, key sections quoted), Edwards/Furber/Garside "The Story of the
Amulet" (async.org.uk festschrift — full text read), Winters & Greenstreet
"Surfing" (MICRO 2003 — full text read, key numbers extracted), Dougall
Johnson's Firestorm microarchitecture document (HTML, grepped), and one FAILED
fetch (Arvind & Mullins PACT'99 PDF — server returns an HTML error page; the
DCAP entry is accordingly labeled search-confirmed only, no numbers quoted).
No git commands; this file is the only file touched.

---

## 0. DECONFLICTION STATEMENT — what is catalogued and NOT re-logged

- **Transport-triggered (TTA/TCE):** catalogued as a *negative* result in
  `phase2/lane4_novel_architectures.md` §1 (VTT analytical comparison: TTAs
  deliver less performance than operation-triggered ISAs at equal resources;
  IACR eprint 2020/746: wins only on hand-specialized kernels) and in the
  phase-4 header exclusions ("TTA standalone"). The 2022–24 Tampere dual-ISA
  TTA+RISC-V microcode hybrid was already noted there as a loop-engine option.
  **I do not re-log it**; the only amendment is the primary-source concretization
  in §1 below.
- **Asynchronous logic — the catalogued core:** `phase2/lane4` §6 (AMULET1/2e/3
  energy parity, Achronix pivot, Nowick & Singh 2015 survey, the 1.1–1.3×
  perf/W [SPECULATIVE] model) and `phase2/lane5` (AMULET3i 221 mW @ 85 DMIPS
  measured row). **What is NOT catalogued:** the measured per-chip performance
  record and every successor (SPA, Silistix, SpiNNaker's async NoCs, modern
  async RISC-V silicon, FLEET's 2026 revival) — staged in §3.
- **Counterflow Pipeline Processor** (the other asynchronous pipeline):
  catalogued this phase by d9-hist3 (D9H3-4, band 0.8–1.3× [MODEL], expected
  null). Not re-logged; my async entries are chosen to not overlap it.
- **Value-prediction exclusion:** phase-4 header (probe-only negative);
  D9H2-6 (superspeculation reconfirmation with the 9-IPC-claimed/4–6-shipped
  gap); D3M-1 (Constable reuse + the Apple LVP evidence-update); D3M2-3
  (prefetch-side boundary note); D2E2-8 (Apple LAP, shipped); D9H3-5
  (silent-store bypass, patent record); Ravenel HPCA'25 E9' (phase4/d2, d7);
  M-Machine sentinel loads (phase4/d1, flagged as Ravenel's cheaper cousin).
  **The audit below (§4) extends these with the post-2015 measured VP record
  and one new shipping-silicon datum; it does not re-litigate the exclusion.**
- **Runahead/prefetch-adjacent dependency elimination** (AVD, DVR/SVR, DCE,
  iCFP, CFP/SLICC, kilo-windows, CD-EDGE) — siblings d2-exec1/2/3/4. Anchors
  only, never re-claimed.

---

## 1. TOPIC 1 — TRANSPORT-TRIGGERED: verdict catalogued-negative; field's own
migration confirms it [no new entry — amendment only]

**Checked:** phase2/lane4 §1, phase-4 exclusions, both NOVELTY_DBs (zero hits),
all four d12-alt siblings (zero TTA content — the "moved to d12 historically"
transfer never actually landed; the phase-2 entry is the only record).

**Post-catalogue state (search-confirmed):** the 2022–24 Tampere dual-ISA
RISC-V-mode TTA work noted in lane4 now has an IEEE journal primary source —
"Energy-Efficient Exposed Datapath Architecture With a RISC-V Instruction Set
Mode" (IEEE, 2023/24; OpenASIP LLVM backend, RISC-V instructions translated to
TTA micro-operations) — and OpenASIP's own 2024–25 roadmap has repositioned the
TTA template from standalone CPU to **RISC-V-attachable accelerator**
(CV-X-IF/RoCC coprocessor generation, automated design-space exploration).
[ACADEMIC, search-confirmed — no primary PDF fetched.]

**Reading for the DB:** the field itself has ratified phase-2's verdict — TTA is
no longer even proposed as a standalone general-purpose ISA by its own
custodians; it survives only as an accelerator/loop-engine template. The lane4
hybrid sketch (OoO shell emitting move-blocks for hot loops) remains the only
live form, and it is subsumed by the campaign's Radical proposal
(on-core dataflow engine). **No staged entry; DB editor should append one line
to the TTA record: "2023–25: custodians (OpenASIP/Tampere) repositioned TTA as a
RISC-V-attached accelerator template — standalone-TTA negative verdict
unchanged."**

---

## 2. TOPIC 2 — WAVE-PIPELINING AS A CPU MECHANISM [NEW — two staged entries]

Zero hits in every phase's catalogue (grep-verified). The mechanism class the
mission names exists, has real CPU ancestors, and was never logged.

### D2E5-1 — Wave-pipelining: latch-free pipelining has three CPU-shipping
ancestors and was never applied to a whole pipeline [ACADEMIC + MEASURED
sub-unit; field-level abandonment]

- **Source:** W. P. Burleson, M. Ciesielski, F. Klass, W. Liu, "Wave-Pipelining:
  A Tutorial and Research Survey," IEEE Trans. VLSI Systems 6(3), 1998. Primary
  PDF retrieved and read this session (Princeton course mirror).
- **Mechanism:** Cotten's 1969 "maximum-rate pipelining": pipeline a logic block
  *without intermediate latches* — the clock rate is set by the **difference**
  between longest and shortest path delays, not the longest path alone; several
  computation "waves" coexist in one combinational block, each gate acting as a
  virtual storage element. Benefit: throughput multiplier (2–3.7 waves measured
  in real designs) at **constant latency** and **no latch/clock-tree overhead**
  on the pipelined unit; cost: two-sided timing constraints (min-delay hazard +
  max-delay setup) requiring delay balancing, buffer insertion, and tight
  variation control.
- **The CPU instances (why this is a CPU mechanism, not DSP trivia):**
  1. **IBM System/360 Model 91 floating-point execution unit** (Anderson, Earle,
     Goldschmidt, Powers, IBM J. R&D 1967 — the survey's own ref [1]): the famous
     multi-wave fixed-point adder ran several concurrent additions through one
     combinational network — the earliest CPU wave-pipelined unit, in the
     highest-IPC machine of 1967. [MEASURED, shipped silicon]
  2. **HP "Snake" workstation (PA-RISC PA-7200):** the secondary **cache RAM
     access path was wave-pipelined** (Kohlhardt, Hot Chips; survey ref [25])
     — the one instance of wave-pipelining in a *shipped general-purpose CPU's*
     memory path. [MEASURED, shipped silicon]
  3. **Nowka & Flynn, Stanford:** a wave-pipelined CMOS **vector unit** (vector
     register file + adder + multiplier, 1 µm, ~300 MHz simulated), with adaptive
     supply to counter process variation. [SIMULATED/silicon-design]
  4. Industry migrated the idea wholesale into **wave-pipelined S/DRAM and
     SRAM** (NEC 220 MHz BiCMOS 16 Mb, Hitachi 300 MHz 4 Mb at 3–4 waves,
     Hyundai 8-bank SDRAM) — the mechanism's survivors are the memory interfaces
     every modern core talks through. [MEASURED, shipped]
- **Why it died as a CPU mechanism (the survey's own open-problems list, plus
  the field's trajectory):** two-sided timing constraints get *harder* as
  variation grows — exactly the trend every subsequent process generation made
  worse; the survey already flags low-power incompatibility and parameter
  variation as the killers. Latches got cheaper relative to the CAD effort.
  No general-purpose CPU since the PA-7200's cache path has used it.
- **Novelty vs DBs:** zero hits repo-wide. The campaign's frequency-wall finding
  ("thermal+PDN, 9.2 GHz helium, perf/W knee 4.5–5 GHz") must be stated against
  this class honestly: wave-pipelining does **not** reduce dynamic power (the
  survey: "not a low-power technique") and therefore does **not** attack the
  campaign's thermal wall. Its lever is *latency of deep combinational units at
  constant frequency* — it would shorten an L1-access path or bypass network
  without adding stages.
- **Single-core applicability:** exact — it is a within-unit circuit technique;
  no second context anywhere.
- **Honest gain band:** sub-unit throughput 2–3.7× on adders/multipliers/RAMs
  at constant latency [MEASURED, 1990s silicon]; whole-CPU effect ≈ **1.0–1.1×
  frequency-or-latency** on the specific deep paths it can replace [MODEL,
  bounded by the sub-unit share of the critical loop]. Not a 10× lever; the
  honest classification is **missed-mechanism, low-yield** — logged so the
  execution-model map is complete and no later worker re-derives it as a
  frequency candidate.
- **Implementation cost:** high (delay balancing, variation control, test
  difficulty) against a ~1.05× band — negative EDP at 2025 variation levels
  [MODEL].
- **Cheapest falsifier:** none buildable cheaply; the checkable claim is
  historical — confirm the PA-7200 cache-path instance from the Kohlhardt Hot
  Chips record (½ hour). If it is *not* confirmable, the "CPU-shipping" claim
  drops to the Model 91 FPU only and the entry stands unchanged in substance.

### D2E5-2 — Surfing pipelines: the self-timed repair of wave-pipelining's fatal
flaw — negative latency overhead, demonstrated, never applied to a CPU
[ACADEMIC, Spice-simulated; the wave-5 cross-pollination finding]

- **Source:** B. D. Winters & M. R. Greenstreet (UBC), "Surfing: A Robust Form
  of Wave Pipelining Using Self-Timed Circuit Techniques," MICRO 2003. Primary
  PDF retrieved and read this session. Companion: "A Negative-Overhead,
  Self-Timed Pipeline" (ASYNC 2002, same group).
- **Mechanism:** the union of this report's two mission topics. A **timing
  pulse travels with the data**, and the logic elements are modified (a variant
  of self-resetting domino) to run *faster when the pulse is present*. This
  creates "event attractors": data events are actively pulled into bounded
  temporal proximity to the pulse, so timing dispersion **does not accumulate**
  over an arbitrarily long pipeline — the exact property conventional
  wave-pipelining lacked, and the reason it died (§2/D2E5-1). Consequences
  measured in the paper: the pipeline's latency is **less than the purely
  combinational implementation's** ("negative overhead" — extracted-layout
  Spice shows ~3% latency reduction), an extracted-layout proof-of-concept ring
  issues at **2.3 GHz typical / 2.9 GHz fast-fast corner**, and arbitrarily many
  waves coexist without interference. No two-sided clock constraint at all —
  the handshake discipline replaces the clock, which is what makes the
  variation problem tractable.
- **Measured (primary PDF):** Spice on extracted layout (proof-of-concept ring
  chip): average interstage delay 56.7 ps at the fast/fast corner, effective
  issue >2.9 GHz; forward latency under two inverter delays; robustness shown
  against parameter variation and supply noise. **No CPU pipeline was ever
  built with it; the paper's own application sketch ("surfing could decrease
  the latency of floating point units in a typical microprocessor") was never
  taken up** — searches found no CPU follow-up. [SIMULATED/Spice — label
  honestly: this is circuit simulation, not silicon measurement.]
- **Novelty vs DBs:** zero hits repo-wide (grep-verified, including the async
  and dataflow families). It is also the missing bridge between the catalogued
  D9H3-4 counterflow entry (asynchronous *pipeline topology*) and D2E5-1
  (wave-pipelined *timing discipline*): surfing is the one published design
  that combines both.
- **Single-core applicability:** exact — a within-unit mechanism.
- **Honest gain band:** sub-unit latency −3% to some latency reduction on deep
  combinational paths, with latch overhead deleted [SIMULATED, 2003 process];
  whole-CPU [MODEL] ≈ 1.0–1.1×, same class as D2E5-1. **Flag: the 2.9 GHz
  number is a Spice corner, not a shipped rate — do not quote it as silicon.**
- **Implementation cost:** very high at 2025 variation levels (custom
  delay-modulated gate family, no CAD support); the mechanism is a candidate
  for a future *variant-tolerant* process era, not for this campaign's
  portfolio.
- **Cheapest falsifier:** none meaningful below full custom-circuit work; the
  cheap checkable claim is the citation-graph null — pull Surfing's citing
  papers (Semantic Scholar, one API call) and verify no CPU application
  appeared 2003–2026. If one exists, re-stage as its member.

---

## 3. TOPIC 3 — SELF-TIMED/ASYNCHRONOUS CPU MEASURED RESULTS: the AMULET line
and every successor [extends the catalogued entry with the measured record;
one new successor entry + one revival pointer]

### D2E5-3 — The measured AMULET performance record: each chip's honest ratio to
its synchronous contemporary, and why the line died at parity [MEASURED, primary
narrative source]

- **Source:** D. Edwards, S. Furber, J. Garside et al., "The Story of the
  Amulet: A Brief History of Asynchronous Events in Manchester" (async.org.uk,
  festschrift for A. Yakovlev; primary PDF retrieved and read). Corroborates
  and extends `phase2/lane5`'s AMULET3i power row and `phase2/lane4` §6.
- **The measured record, chip by chip (from the primary narrative, written by
  the team that built them):**
  - **AMULET1 (1993, 1 µm, hand-built):** functional, ran standard ARM code,
    supply-voltage-scalable speed, CPI figure ~0 in its parlance — **and ran at
    about HALF the speed of a contemporary ARM7**, with comparable energy.
  - **AMULET2e (1996):** four-phase signalling, on-chip async cache; easier to
    use, faster — **but the synchronous ARMs got faster too: still ~half
    their speed.** Discovered EMI advantage (lack of temporal coherence
    reduces electromagnetic emissions).
  - **AMULET3 (2000, in the Hagenuk DECT radio):** branch prediction + out-of-
    order, parallel execution added; **"effectively the same speed as an ARM9
    manufactured on the same process"**; energy about even; EMI startlingly
    low. This is the parity chip — matching `phase2/lane5`'s 221 mW @ 85 DMIPS
    AMULET3i row [MEASURED].
  - **AMULET4 (superscalar async): never happened** — the team's own stated
    reason: the synchronous world adopted clock gating, erasing the energy
    case, and "the potential advantages of future asynchronous processors were
    unlikely to be great enough to cause a major switch." The line
    self-terminated at ~2000–2004.
- **Successors (each new to the catalogue; repo-wide grep zero hits):**
  - **SPA (Southampton/Manchester, Balsa-synthesised, smartcard):** design
    effort 25% of the hand-built Amulets; Balsa speed improved more than an
    order of magnitude — **"performance could not match that achieved by a
    conventional synchronous implementation"** (slowest in class); value
    migrated to **security: up to 80% better resistance to non-invasive
    side-channel attacks** at a cost in performance, area, and power.
    [MEASURED, ScienceDirect/Microprocessors & Microsystems 2003+]
  - **Silistix (spin-out of the AMULET group):** shipped asynchronous
    interconnect (CHAIN tools); its surviving commercial deployment is the
    **asynchronous System-NoC inside SpiNNaker** (1 GB/s-class 3-of-6 RTZ
    channels) — i.e., **the async idea's one commercial survivor is
    interconnect, not CPU cores.** [PROVEN, shipped; primary festschrift]
  - **Modern async RISC-V silicon (2024):** "Better-Than-Worst-Case: A Frequency
    Adaptation Asynchronous RISC-V Core With Vector Extension" (IEEE, TSMC
    65 nm): **30% less power than its synchronous counterpart in the computing
    array, 1.539 vs 1.37 TOPS/W, post-layout simulation +10% speed** (227.3 →
    250 MHz). [MEASURED power / SIMULATED speed — search-confirmed; no primary
    PDF fetched. The +10% is post-layout simulation, do not quote as measured.]
    Note the regime: a 65 nm accelerator, two orders of magnitude off the
    campaign's frequency frontier — consistent with async helping most exactly
    where synchronous margin-worst-casing dominates.
  - **FLEET (U. Washington, Oskin):** the long-dormant clockless
    manycore-programmable-matter project is **active again (2026–27): a modern
    FGMT core built and integrated into a manycore fabric, publications
    forthcoming.** [VENDOR/ACADEMIC status — no numbers exist yet.] Pointer
    only; manycore framing carries a purity flag for any future use.
- **Verdict (the saturation statement this topic earns):** on the **IPC axis
  the asynchronous lane is saturated at ≈1.0×** — three fabricated generations
  moved from 0.5× to exactly 1.0× vs same-process synchronous ARM, and the
  builders themselves cancelled the next generation because the energy case
  evaporated once clock gating landed. On the **perf/W axis** the measured
  record (energy parity at idle-inclusive bursts, −30% array power in the 2024
  datum, clock-tree elimination) is consistent with the catalogued 1.1–1.3×
  bursty-phase perf/W model [lane4 §6, SPECULATIVE→now better-supported]. On
  the **10× question**: nothing here moves single-core performance; the lane's
  only campaign role is the perf/W budget entry it already has.
- **Single-core applicability:** exact for the CPU mechanism itself (same ISA,
  one stream); FLEET is manycore-framed — flagged.
- **Cheapest falsifier:** none needed beyond the record above; the falsifiable
  claim ("no async general-purpose CPU has beaten its synchronous
  contemporary on IPC since 2000") is confirmed by the 2024/2026 state of the
  art and the 2015 Nowick & Singh survey already catalogued.

---

## 4. TOPIC 4 — VALUE-PREDICTION EXCLUSION-ZONE AUDIT [the wave-5 audit]

**Question:** is there a post-2015 mechanism that achieves value-prediction-like
gains WITHOUT value prediction? Audit inputs: phase-4 exclusion (probe-only),
D9H2-6 (superspeculation: 9 IPC claimed in 1997, 4–6 shipped ever), D3M-1
(Constable; Apple LVP evidence-update), D3M2-3 (boundary note), D2E2-8 (LAP),
D9H3-5 (silent-store), Ravenel E9' (+38.4% in-order anchor), M-Machine sentinel
loads.

### D2E5-4 — THE AUDIT VERDICT: the zone is CLOSED from inside, POROUS at the
boundary, and every porous mechanism is already in the DB [AUDIT — new
consolidating entry]

**(a) Inside the zone: post-2015 value prediction itself measures at
single-digit percent — the exclusion is confirmed by the class's own
renaissance record, not just by the 1997–2019 history.**

- "Optimizing value prediction for ILP processors: A design space exploration
  approach" (GLSVLSI'24 / Integration journal 2025): high-performance value
  predictors' cost has led to **decreasing expected IPC speedup**; the field's
  own framing is that VP's cost/benefit worsened, not improved.
  [ACADEMIC, search-confirmed]
- "Optimizing the Execution Core for Value Prediction in Superscalar
  Processors" (IEEE, 2025): **4.0% average IPC** across selected SPEC CPU2006
  — a 2025 best-case tuning result. [ACADEMIC, search-confirmed]
- "Revisiting Automatic Pipelining: Gate-level Forwarding and Speculation"
  (2024): VP-class speculation in gate-level datapath pipelining gives
  **4.5–23% depending on machine model** — and this paper is not a CPU core
  paper at all (RTL datapath generation). [ACADEMIC, search-confirmed;
  out-of-domain pointer only]
- **Reading:** a quarter century after Lipasti's 9-IPC superspeculation claim
  (D9H2-6), the VP class's own 2024–25 best results are 4–23% with 1990s-class
  predictors rebuilt at higher cost. The exclusion stands with a *new,
  post-2015 measured* justification: **the zone contains no big number to
  reach for.** A future worker who re-opens "predict the values" now has the
  2024–25 record, not just the 1997 record, to be pointed at.

**(b) At the boundary: shipping silicon has quietly adopted the class.**

- The DB's D3M-1 evidence-update already records that **Apple ships a load
  value predictor (LVP, M3/A17 Pro+, SLAP/FLOP, USENIX Security 2025)** —
  i.e., the phase-4 premise "industry never adopted value prediction" is
  **falsified post-2015** on the highest-IPC consumer core. The audit
  consequence the DB has not yet drawn: the phase-4 exclusion was correct as a
  *portfolio* rule (don't propose VP mechanisms), but the reference machine's
  own silicon now includes one, so **any E9'-class residual-headroom estimate
  on the M3 must treat value/address prediction as already partially
  harvested** — the same bounding move d2-exec3 made for memory-dependence
  prediction (D2E3-5) applies to the value side. [AUDIT rule, extends D3M-1.]

**(c) The non-VP mechanisms that achieve VP-like gains — complete list, all
already in the DB:**

| Mechanism | Class | Where catalogued | Post-2015 measured gain |
|---|---|---|---|
| Address prediction (LAP) | predicts *address*, not value | D2E2-8 | ships (M2/A15+); magnitude unquantified |
| Stable-load reuse (Constable) | predicts *redundancy* (architectural, no speculation) | D3M-1 | 5.1% avg / 8.8% SMT |
| Silent-store bypass | predicts *redundancy* | D9H3-5 | 1–5% [MODEL] |
| AVD / DVR / DCE runahead chains | predicts *address deltas*, consumes only for prefetch | D2E2-1/3/4 | DVR 2.4× avg (the big one) |
| Speculative dependent-load issue (Ravenel) | predicts *readiness*, replay on miss | phase4 E9' | +38.4% in-order anchor |
| Speculative VA→PA (Revelator) | predicts *translation* | phase4/D2 + probe_report | 15.3% |
| Sentinel loads (M-Machine salvage) | predicts *"no data yet"* | phase4/d1 | never isolated |

- **Every one predicts order, address, redundancy, translation, or readiness —
  never the value consumed by the datapath.** That boundary note (D3M2-3's,
  binding) is what keeps the class outside the exclusion. The audit finds the
  boundary class **complete for its members but under-priced for its ceiling**:
  the largest member (DVR, 2.4×) is a *staged sibling entry*, not yet merged,
  and it — not VP — is what the post-2015 record offers in place of value
  prediction.

**(d) The saturation verdict the mission asks for:** **Yes — saturated.** No
post-2015 mechanism, VP or non-VP, achieves more than ~2.4× on serial-chain
code without an algorithm change (DVR class); VP's own renaissance measures
4–23%; and the mechanisms that do deliver VP-like gains (address/redundancy/
readiness prediction) are all catalogued. The only post-2015 route to more
remains the campaign's standing answer: change the representation/algorithms
(C2's 4.58×, X2's 5,300× classes). **DB-editor action items from this audit:**
(i) append the 2024–25 VP measured record to D9H2-6 as a second
reconfirmation; (ii) append to D3M-1 the rule that M3-baseline residual
headroom nets out shipped LVP; (iii) ensure DVR (D2E2-3) merges before the
portfolio math, since it is now the exclusion zone's biggest legitimate
neighbor.

### D2E5-5 — Firestorm/Avalanche fast load→load forwarding: the serial-chain
hop is already 3 cycles in the reference silicon [MEASURED, third-party
microbenchmarks — new datum]

- **Source:** Dougall Johnson, Apple Firestorm microarchitecture document
  (dougallj.github.io/applecpu/firestorm.html; fetched and read this session).
- **Mechanism/finding:** "Loads may be passed to the base address of other
  loads with **3c latency** (which is nice for linked lists), but chaining with
  ALU operations gives a latency of 4c" — i.e., the reference machine (M1-
  class Firestorm, same family as the campaign's M3) implements a
  **special-cased fast forwarding path for load→dependent-load-base**, exactly
  the pointer-chase hop, one cycle faster than the general ALU-chained case.
  This is a *shipping mechanism*, reverse-engineered from microbenchmarks,
  whose performance contribution is not publicly quantified.
- **Novelty vs DBs:** zero repo hits. It is a shipping-silicon sibling of
  D2E2-8's LAP: Apple has special-cased the serial-chain hop in the forwarding
  network itself, independent of address prediction. **Consequence identical in
  kind to (b) above:** every pointer-chase latency number in the campaign's
  models must use the 3c hop, not the 4c generic-load latency, when modeling
  the M3 reference — otherwise E9'/CD-EDGE bands are computed against a
  strawman silicon the reference machine does not match.
- **Evidence class:** [MEASURED] third-party microbenchmarks (curated assembly
  latency measurement; no vendor confirmation).
- **Single-core applicability:** exact.
- **Honest gain band:** none standalone (evidence entry); its role is a
  **baseline-honesty cap** on E9' and CD-EDGE, of the same type as D3M-1's
  duplicate-load cap.
- **Cheapest falsification:** 1 day on the M3 with the EV-2 harness: a
  Sattolo-corrected pointer-chase microbenchmark whose hops are pure
  load→load vs hops separated by one ALU op; a measured 3c-vs-4c effective
  hop-latency difference confirms the path exists in the campaign's own
  silicon and prices the residual E9' headroom against it.

---

## 5. SATURATION STATEMENT (rule 9 — explicit, as the mission requires)

The wave-5 execution-model space is **saturated in three of four quadrants**:

1. **Transport-triggered:** catalogued negative; the field's own custodians
   have repositioned TTA as an accelerator template (§1). Closed.
2. **Self-timed/asynchronous CPU:** measured record shows the line converged
   to exactly 1.0× IPC vs same-process synchronous silicon and was cancelled
   by its own builders (§3). Closed on IPC; residual value (perf/W bursty,
   EMI, side-channel resistance, interconnect) is already catalogued or
   explicitly non-performance.
3. **Value-prediction exclusion zone:** closed from inside (2024–25 VP record:
   4–23%) and its porous boundary (address/redundancy/readiness prediction)
   is fully catalogued (§4). Closed.
4. **Wave-pipelining as a CPU mechanism:** the one genuinely uncatalogued
   quadrant — but the measured record caps it at sub-unit throughput wins
   (2–3.7× on adders/multipliers/RAMs at constant latency) and whole-CPU
   ~1.0–1.1× [MODEL], with a variation-sensitivity death certificate and a
   robust self-timed repair (surfing, D2E5-2) that was demonstrated and never
   applied. **Logged for completeness; not a portfolio lever.**

The closest unexplored adjacent space, if the editor wants a wave-6 follow-up:
the **circuit-level timing-discipline family** (surfing/GasP class) as a
*future-process* hedge — interesting only if a variant-tolerant process era
arrives; and the **FLEET revival** (D2E5-3 pointer) — watch for publications,
with the manycore purity flag attached.

---

## 6. Dropped / unverifiable threads (rule 2)

- **"DEP fusion" as a named Apple mechanism:** searched; the term did not
  appear in the primary Firestorm documentation. The real, verified content
  (fast load→load-base forwarding, 3c) is staged as D2E5-5 under the name the
  source itself supports. **[NAME DROPPED — do not cite "DEP fusion."]**
- **Arvind & Mullins DCAP / HADES (Edinburgh async superscalar, PACT'99+):**
  papers confirmed to exist (PACT'99; IEEE "Comparing the Performance of a
  64-bit Fully-Asynchronous Superscalar Processor versus its Synchronous
  Counterpart," ~2006), but the primary PDF fetch failed and no headline
  number was retrievable within budget. **[POINTER ONLY — no numbers cited;
  if the editor wants them, the IEEE record 1690069 is the target.]** They do
  not change D2E5-3's verdict (the entire async-superscalar branch, too,
  never shipped).
- **GreenArrays GA144 (Chuck Moore, clockless Forth array):** confirmed to
  exist as commercial exotic silicon, but its measured numbers could not be
  verified from a primary source this session, and its array framing carries
  a purity flag. **[DROPPED as unverifiable-at-primary + out-of-scope.]**
- **"Wave-pipelined instruction fetch/cache" proposals (2000s conference
  hits):** workshop-grade, no measured CPU numbers retrievable; subsumed by
  D2E5-1's verdict. **[DROPPED.]**
- **HP Snake / PA-7200 wave-pipelined cache RAM:** the Hot Chips reference
  (Kohlhardt) is via the survey's bibliography only; I could not fetch the
  primary Hot Chips record. The survey's own text is a strong secondary, so
  the instance stays in D2E5-1 with the ½-hour confirm step in its falsifier.
  **[KEPT with a verify-before-merge flag on the PA-7200 instance specifically.]**

## 7. Search log

1. wave pipelining CPU processor mechanism survey Cotten Flynn → survey PDF found + fetched.
2. "wave-pipelined" processor instruction datapath measured → unproductive (educational hits).
3. AMULET successor asynchronous processor Balsa SPA Southampton → festschrift + SPA records.
4. asynchronous RISC-V processor 2023 2024 measured clockless → 2024 Better-Than-Worst-Case paper.
5. FLEET asynchronous UW Oskin status → active revival (2026–27).
6. asynchronous out-of-order self-timed superscalar → Edinburgh/DCAP/HADES pointers.
7. **[429]** → backoff 45 s.
8. D.K. Arvind Edinburgh asynchronous superscalar DCAP AMULET → lineage confirmed, no numbers.
9. Apple DEP fusion dependency chain Dougall Johnson → firestorm.html fetched; term not found; 3c load→load datum found.
10. value prediction deep learning HPCA 2022/23 → unproductive (no such measured result).
11. **[429 ×2]** → backoff 60 s.
12. value prediction 2024 OoO IPC gain revisit → GLSVLSI'24 / IEEE'25 / Revisiting-Automatic-Pipelining.
13. transport triggered architecture 2023–2025 OpenASIP RISC-V hybrid → IEEE 2023/24 paper + OpenASIP roadmap.
14. asynchronous wave pipeline self-timed throughput → Surfing MICRO'03 + ASYNC'02, fetched.

(12 successful + 2 rate-limited-then-logged = 14 unique queries; 5 primary fetches, 1 failed.)

## 8. Single-core purity ledger

- **Compliant:** D2E5-1, D2E5-2 (within-unit circuit mechanisms, one stream),
  D2E5-3's AMULET/SPA/Silistix-as- SpiNNaker-NoC content (the NoC deployment
  is interconnect, not compute), D2E5-4, D2E5-5.
- **Flagged:** FLEET pointer (manycore framing; flagged, pointer only).
  SpiNNaker itself is a manycore chip — cited only as the deployment vehicle
  of catalogued-relevant async interconnect, never as a performance source.
- **Excluded:** none staged.

## 9. TOP-3 (strongest findings this worker)

1. **D2E5-4 — the VP-exclusion-zone audit verdict, with its three DB-editor
   actions:** the zone is closed from the inside (value prediction's own
   2024–25 renaissance measures 4–23% IPC — a *new, post-2015 measured*
   justification the DB lacked, beyond the 1997 superspeculation gap) and
   porous only at a boundary whose every member (LAP, Constable, silent-store,
   AVD/DVR, Ravenel, sentinel loads) is already catalogued. The audit also
   surfaces the DB's one stale premise: Apple's shipped LVP falsifies "industry
   never adopted VP," so M3-baseline residual headroom for E9'/CD-EDGE must
   net out value-side prediction already in the reference silicon — the same
   bounding move D2E3-5 made for the order side.
2. **D2E5-5 + D2E5-3 — two reference-silicon honesty corrections:** (a)
   Firestorm/Avalanche forwards load→dependent-load-base at 3 cycles vs 4 for
   ALU-chained hops — the pointer-chase hop the entire serial-chain portfolio
   targets is already special-cased in the reference machine's forwarding
   network, so every E9'/CD-EDGE band must be computed against 3c hops or it
   is strawmanning its own baseline; (b) the AMULET record's measured
   trajectory (0.5× → 0.5× → 1.0×, then self-termination) closes the
   asynchronous-CPU lane on IPC at exactly parity — with the 2024 async
   RISC-V datum (−30% power, simulated +10% speed at 65 nm) confirming async's
   value lives in perf/W, not IPC.
3. **D2E5-1 + D2E5-2 — the uncatalogued wave-pipelining quadrant, logged and
   honestly capped:** latch-free pipelining has three real CPU ancestors (the
   Model 91 multi-wave FPU adder, HP PA-7200's wave-pipelined cache RAM, the
   Stanford wave-pipelined vector unit), died of variation sensitivity, and
   its robust self-timed repair (Surfing, MICRO 2003 — timing pulse as event
   attractor, *negative* latency overhead, 2.3–2.9 GHz Spice issue rates on
   extracted layout) was demonstrated and never applied to a CPU. Whole-CPU
   band ~1.0–1.1× [MODEL]; it does not attack the campaign's thermal/PDN
   frequency wall. Staged so the execution-model map is complete — the wave-5
   mission's "say so if saturated" verdict applies here with the mechanism
   finally catalogued.

*Staged only — nothing merged into any NOVELTY_DB; no git operations performed;
this is the only file touched.*
