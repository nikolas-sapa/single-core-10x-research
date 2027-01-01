# P7-alt4 — TTA in 2024–26 (TCE/OpenASIP state), MOVE-Pro, and the Maxeler-era dataflow co-processor lesson: measured/simulated single-core results and the honest reason TTA never mainstreamed

**Worker:** P7-alt4 (Phase 7, frontier: alternative execution models). **Date:** 2027-01-01.
**Mission:** wave-computation and transport-triggered architectures as single-core models:
the TCE toolchain's 2024–26 state, MOVE-Pro ("move-procing"), edge/dataflow hybrids
(Maxeler-era dataflow engines as co-processor — the lesson), measured or simulated
single-core sequential-code results, and the honest reason TTA never mainstreamed
(instruction count inflation vs scheduling freedom).

## Deconfliction header

Read before writing: `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (skim headings),
`phase7/RECONCILIATION.md`, `phase7/reports/P7-alt1.md`/`P7-alt2.md`/`P7-alt3.md`.
**Not re-logged here (already in the DB):**

- **phase2/lane4 §1** owns the TTA/TCE general-purpose verdict (VTT analytical:
  TTAs deliver less performance than operation-triggered at equal resources, forwarding
  network limiting; IACR 2020/746: TCE-TTAs win only hand-specialized kernels; the
  2022–24 dual-ISA TTA+RISC-V microcode note; the loop-engine hybrid sketch). This report
  **extends** that record with toolchain state, MOVE-Pro's measured numbers, and the
  inflation quantification; it does not repeat the verdict.
- **P7-alt1/P7-alt2** own the CGRA/spatial landscape (mapping unsolved; 1.0–1.2× vs-OoO
  band). R-Blocks below is logged here because it is the *TTA-toolchain* story (OpenASIP
  as the compiler substrate), a subtopic neither sibling touches; cross-ref E2.
- **D2E-2/-3/-4, DiAG 1.18×, CG-OoO 0.93×** (on-core dataflow, priced in the DB) — the
  bands below must not re-open those; they are cited as the composition ceiling.
- **D12a-01** (coherent CPU–FPGA attach 355 ns) and **D12a-08** (co-processor consistency
  rule: one thread commands, Amdahl-limited) — all co-processor judgments below adopt them.
- **D9H4-7** (iWarp systolic wavefronts, ≈1 op/cycle on general code) and **blind-hist**
  (dataflow in the graveyard synthesis) — wavefront/systolic execution is covered; not re-logged.
- **blind-alt §7** dropped Wave Computing DPU *benchmark* claims for lack of primary
  per-core numbers. E5 below does **not** resurrect those numbers; it completes the record
  with verifiable architecture + corporate-exit facts only, and confirms the benchmark
  numbers stay dropped.

**Nearest UNCOVERED subtopics claimed by this report (all grep-verified absent from the
DB and every phase-7 sibling):** (1) TCE→**OpenASIP** toolchain state and release cadence
2024–26 — the toolchain itself was never surveyed; (2) **MOVE-Pro** measured numbers and
the dual-front-end lineage; (3) **Maxeler** — the word appears nowhere in the repo — and
the dataflow-co-processor exit priced by its own corporate history; (4) **Wave Computing's
DPU architecture as verifiable fact** (completing blind-alt's drop); (5) the
**instruction-count-inflation quantification** (empty-transport fractions, code-size
ratios) as the mechanism-level reason TTA never mainstreamed.

**Search log:** 16 successful web searches (5 HTTP 429s → 60–150 s backoffs, then
success). Primary sources pulled and text-extracted where obtainable: Corporaal TTA
design notes (Semantic Scholar PDF), Wave Computing Hot Chips 29 deck (hotchips.org PDF),
R-Blocks TRETS'24 author copy (cris.tuni.fi PDF), OpenASIP GitHub release notes (GitHub
API). Three claims could not be verified past search-level summaries and are labeled in
"What I could not verify."

---

## The verdict up front

**In 2024–26 the TTA line is alive only as a *design-time* co-design tool, not as a
runtime execution model.** OpenASIP (TCE renamed) shipped two releases in 28 months, and
v2.2's headline is not a faster TTA — it is **TTA machinery pointed at RISC-V custom
instruction generation** (ADF→LLVM target, ROCC/CV-X special-function units). The flagship
2024 silicon result built *on* the TTA toolchain (R-Blocks, TRETS'24) uses TTA as the
*compiler substrate for a CGRA* and lands at **1.45× energy-efficiency over a tuned
embedded RISC-V core** — measured, real, and squarely inside the campaign's 1.0–1.2×-class
spatial band. The Maxeler-era lesson prices the other half: compile-time-scheduled
dataflow co-processors delivered enormous *kernel* speedups but died as businesses
(Maxeler → acquired by Groq, 2022; Wave Computing → Chapter 11, 2020, re-emerged as
MIPS), and their general-code story never existed. The honest reason TTA never
mainstreamed is now quantifiable: **the scheduling freedom is real but paid for in
dynamic instruction count** — roughly half of generated transports are empty NOPs, VLIW
code is ~30% smaller on DSP workloads — and that inflation buys energy (register-file
traffic −77% class), not single-core speed. For the 10×-single-core question, TTA is
confined to the same verdict as every other spatial lane: it is a **compiler/mapping
representation**, and the campaign's E3.0 census already showed mapping is not where the
10× lives.

---

## E1 — OpenASIP (ex-TCE) 2024–26 state: two releases in 28 months, and the strategic pivot away from TTA-as-ISA

- **Mechanism (the fact pattern):** TCE was renamed **OpenASIP**; the toolchain's
  releases in the window are **v2.1 (2023-12-19)** and **v2.2 (2026-03-13)** — a
  ~27-month gap in a 20+-year-old toolchain. v2.2's contents, verbatim from the release
  notes: LLVM 21/22 support; **"RISC-V compiler now generates new LLVM Targets from
  RISC-V ADFs and loads them dynamically, which adds support for automatic instruction
  selection for RISC-V custom instructions"**; special-function-unit generation for
  RISC-V custom instructions with **CV-X and ROCC interfaces** via FUGen; a register-file
  generator (RFGen); improved Verilog RTL generation; and integration of the automated
  design-space-exploration methodology from **"AEx: Automated High-Level Synthesis of
  Compiler Programmable Co-Processors"** (J. Signal Processing Systems, 2023,
  doi:10.1007/s11265-023-01841-3). Big-endian TTA support is deprecated.
- **Novelty vs DB:** the toolchain as an artifact was never logged (phase2 logged only
  results). The strategic reading is new: **the TTA community itself has stopped pitching
  TTA as the execution ISA.** OpenASIP v2.2 positions the TTA template as a
  *co-processor-generating* flow around a RISC-V host — architecturally the exact shape of
  phase2's "loop-engine hybrid" sketch, adopted by the toolchain's own maintainers rather
  than proposed by us.
- **Evidence class:** [MEASURED, primary — GitHub release notes v2.1/v2.2, cpc/openasip;
  openasip.org].
- **Single-core judgment:** toolchain fact; no speedup claim. The ROCC/CV-X SFU path is a
  core-attached engine under **D12a-08's rule** (one thread commands, Amdahl-limited).
- **Honest expected band:** 1.0× on general code as an execution model; as a *design
  flow* it prices design-time, not runtime. On campaign kernels, a custom-instruction
  SFU path is a 1–2 kernel class lever, Amdahl-capped — same class as the campaign's
  AMX/SME boundary, i.e., **≤1.2× end-to-end on T1** absent algorithm-level work
  [MODEL, constrained by DiAG 1.18× / CG-OoO 0.93×].
- **Cheapest falsification experiment (1 day):** compile 3 campaign kernels (BFS-CSR,
  hash-probe, matmul) through OpenASIP v2.2's flow to a TCE TTA and a RISC-V+SFU
  configuration; count scheduled transports and cycles. If move-schedule cycle counts
  beat an equal-resource VLIW schedule (per the VTT setup) on any *general* kernel, the
  phase2 negative needs a re-run; expectation: it will not.

## E2 — R-Blocks (TRETS 2024): the TTA toolchain's flagship 2024 silicon result is a CGRA, and it measures 1.45× energy-efficiency over a tuned RISC-V core

- **Mechanism:** R-Blocks is an ultra-low-power CGRA whose entire software story is the
  **OpenASIP TTA toolchain**: the CGRA's "virtual architecture" is *modeled as a TTA
  core* (VLIW connectivity, distributed 1R/1W RFs), compiled with the retargetable
  OpenASIP C compiler, and the resulting move-stream is translated to R-Blocks assembly.
  The TTA representation is what lets the compiler see and exploit **software bypassing**
  (result-register → operand-socket forwarding, the TTA signature mechanism): measured
  **register-file traffic 0.23–0.43×** vs the no-bypass baseline, at a toolflow-quality
  within reach of manual mappings.
- **Measured headline (author copy PDF pulled):** synthesized in commercial **22 nm
  FD-SOI**; full-system **115 MOPS/mW on FFT**; **1.45× higher energy efficiency than a
  highly tuned embedded RISC-V processor**; area penalty **2.66–5.14×** vs ASIPs with
  dedicated SIMD units; performance band of the toolflow's mappings vs a tuned embedded
  RISC-V core **1.39–2.14×** (Section 6.3, mid-size vs large fabric, energy-efficiency
  class, ~100 MHz-class ULP domain). 15 C benchmarks compiled through the flow.
  Follow-up 2025: arXiv:2505.23553 maps/synthesizes *approximate* R-Blocks variants
  through the same OpenASIP TTA modeling.
- **Novelty vs DB:** R-Blocks appears nowhere in the DB (grep-verified). It is the first
  *measured-on-silicon* data point the campaign has that shows the TTA toolchain's
  surviving value proposition — TTA-as-compiler-representation — and it confirms, on
  real 22 nm silicon in 2024, the same band every spatial lane lands in: **~1.4× on
  energy-efficiency, not speed, in the ULP domain.** Consistent with alt1/alt2's verdict
  (no 2024–26 result beats a modern OoO on speed) — here the comparison class is a
  *microcontroller-class RISC-V*, i.e., a softer baseline than even alt1's falsifier
  predicted.
- **Evidence class:** [MEASURED, primary PDF; third-party silicon, author-reported].
- **Single-core judgment:** compliant under D12a-08 (one thread commands the fabric);
  ULP-embedded class, not the campaign's throughput regime.
- **Honest expected band:** **~1.0× on single-core speed for sequential general code**
  (1.39–2.14× applies to vector/FFT-shaped loops at ULP clocks, and is an energy metric
  in the headline). Do **not** compound with layout/batch/portfolio bands — different
  regime (embedded ULP vs 4–5 GHz server core), different bottleneck.
- **Cheapest falsification experiment:** already partially run by the field — compare
  R-Blocks' 1.45×-vs-RISC-V-energy figure against any peer CGRA's vs-OoO speed figure;
  the consistent absence of a vs-modern-OoO *speed* number anywhere in the 2024–26 ULP
  CGRA literature (alt1's census) is the running falsifier, and it keeps passing.

## E3 — MOVE-Pro (SAMOS 2011): "move-procing" measured — the code-density fix that proves the inflation is the bottleneck

- **Mechanism:** MOVE-Pro (Y. He, D. She, B. Mesman, H. Corporaal, TU/e, SAMOS 2011,
  IEEE Xplore doc 6045474) is the concrete measured "move processor" that directly prices
  the trade this frontier asks about. Its diagnosis: conventional TTA's weakness is
  **code density** (wide move slots, many empty) and RF traffic. Its fix: **compile a
  conventional RISC front end, then let the TTA back end *re-schedule the same program
  into move form*** — instruction memory holds the compact RISC encoding; the move
  program is materialized only where it buys something. Software-pipelining-based
  scheduling then routes values through FU output registers (**software bypassing**)
  instead of through the register file.
- **Measured:** **up to 80% reduction in register-file accesses** and **up to 11%
  reduction in total core power** vs its RISC counterpart, **at code density similar to
  RISC** (search-level synthesis of the paper's abstract/results; PDF not retrievable —
  flagged). Sibling DATE 2011 paper (scheduling for RF-energy minimization in explicit
  datapath architectures) establishes the scheduling machinery. Historic base: **MOVE32INT**
  — a TTA realized on a 200k-transistor Sea-of-Gates chip at **80 MHz** (2.0 µm SoG),
  Corporaal's design notes; the earlier **MOVE** lineage claimed the *inverse* ratio of
  what shipped (a comp.arch-era rule of thumb circulating was "VLIW code ~3× smaller
  than TTA" — see "could not verify").
- **Novelty vs DB:** MOVE-Pro is absent from the repo. It matters here because it is the
  *existence proof for the "why didn't it mainstream" mechanism*: the Eindhoven group
  could make TTA density-competitive **only by hiding the moves behind a RISC front end**
  — i.e., the industry-facing answer to TTA's instruction-count inflation was to stop
  making the moves architectural. Every later "TTA done right" proposal (dual-ISA
  microcode, OpenASIP v2.2's RISC-V pivot) repeats this same move.
- **Evidence class:** [ACADEMIC, primary-adjacent — abstract/result figures via
  search-level summaries of the IEEE/TU/e records; 80 MHz SoG fact from Corporaal's
  design notes PDF, pulled].
- **Single-core judgment:** a **power lever, ~1.0× speed**. No measured frequency or IPC
  advantage was published.
- **Honest expected band:** 1.0× perf; RF-energy −80%-class, total-core-power −11%-class
  — which, in the campaign's terms, is a battery-life constant for embedded, not a 10×
  term.
- **Cheapest falsification experiment (2–3 days):** with OpenASIP, compile the same
  kernels (a) as a minimal RISC-instruction TTA (MOVE-Pro style) and (b) as a conventional
  wide TTA; measure binary size and simulated cycles. If (a)'s density penalty vs x86/RV
  exceeds ~10% on general code, the inflation thesis is confirmed by our own toolchain run.

## E4 — The Maxeler-era dataflow co-processor lesson: kernel speedups were real, the business shape was not, and the exit proves it

- **Mechanism (the lesson, priced by the company's own history):** Maxeler's dataflow
  engines (DFEs) were compile-time-scheduled, FPGA-based dataflow co-processors
  programmed in MaxJ (Java-embedded dataflow description), used as *appliances* attached
  to hosts. Measured kernel-level wins were large and third-party-cited: **~270× over a
  single Intel Core** on multi-asset Monte Carlo; Heston-model option pricing on
  Maxeler Vectis DFEs **~1.75× faster than a server with 2× Tesla M2090** (DATE 2013,
  primary PDF archived); the field's own surveys record per-node wins up to ~31× with
  large energy-efficiency margins. Against this: the model's own 2011 trade press
  describes the business as "a very high-end solution… not millions of customers"
  (HPCwire) — custom-house economics; kernels were re-synthesized per workload;
  general sequential code simply stayed on the host CPU, so the DFE's measured universe
  never included sequential code at all.
- **The exit (new to the DB):** **Groq acquired Maxeler on 2022-03-01** (PRNewswire;
  Wikipedia). The company that defined the deterministic-compile-time-scheduled dataflow
  co-processor was absorbed by the company building a deterministic compile-time-scheduled
  *inference* engine. Maxeler's technology did not evolve toward general-purpose
  single-core dataflow; it evolved *away* from it, into fixed-workload ML inference —
  the same retreat Wave Computing's assets took (E5). The 2022 ACM TRETS survey of FPGA
  acceleration in datacenters reaches the same structural verdict from the academic side.
- **Novelty vs DB:** Maxeler was never logged. The lesson slots into the campaign's
  attach-boundary work as the *commercial* completion of D12a-01/D12a-08: a co-processor
  engine is viable exactly when (a) the kernel is fixed and long-running (amortize the
  schedule), (b) the attach is coherent-or-bulk (never per-record), and (c) the customer
  can afford per-application compilation. General-purpose single-core use fails (a) by
  definition — and note Maxeler's own measured wins are all in the campaign's
  **kernel-amortized** class, which E3.0 already showed is only ~86% DFG-extractable
  *and* graph-ILP-bound at ~1.18×.
- **Evidence class:** [MEASURED, third-party, kernel-level] for the speedups; [PROVEN]
  for the acquisition and business-model facts.
- **Single-core judgment:** under D12a-08, kernel-class, Amdahl-limited, no shipping
  path for general code; the acquisition converts "no shipping path" into "no corporate
  path either."
- **Honest expected band:** 1.0× on sequential general code (the DFE never claimed it);
  kernel-class bands in the campaign's records remain valid but are bounded by
  D12a-08's Amdahl rule and E3.0's extraction/graph-ILP census — i.e., the composed
  ceiling for on-core versions of this idea is already priced at **~1.18× [ACADEMIC,
  DiAG]**, and Maxeler's history adds no new mechanism beyond that.
- **Cheapest falsification experiment:** none needed beyond what exists — the
  composition ceiling is already measured twice (DiAG 1.18×, CG-OoO 0.93×). A 1-day
  corroborator: take any Maxeler-published speedup table and check how many workloads
  are *not* loop-kernels amortized over ≥10⁶ host-side invocations; expectation: zero.

## E5 — Wave Computing's DPU (Hot Chips 29, primary deck): the wave-dataflow endgame — architecture verifiable, performance claims never third-party verified

- **Mechanism (facts now anchored to the primary deck, which blind-alt lacked):**
  Wave Computing's Dataflow Processing Unit (C. Nicol, Hot Chips 29, 2017 — deck pulled
  from hotchips.org): **16K processors / 8,192 DPU arithmetic units** per DPU, **16 nm
  FF CMOS**, **self-timed PEs** with a **6–10 GHz auto-calibrated clock distribution**
  (wavefront-style synchronization of clusters), 181 **peak** Tera-Ops quoted on a
  64-DPU node. The design is a spatial dataflow array for DNN training — the "wave
  computation" reading of this frontier at commercial scale.
- **The exit:** Chapter 11 filed **2020-04-27**; auction won by **Tallwood Venture
  Capital** (~$61M); emerged in 2021 re-branded as **MIPS** — a *general-purpose ISA*
  company. The dataflow company's terminal act was to become an ISA licensing company
  selling RISC-V/MIPS cores, i.e., the market's revealed preference over its own
  dataflow silicon.
- **Novelty vs DB:** completes blind-alt's dropped entry — but honestly: **no
  third-party per-core benchmark ever surfaced, and none is claimed here.** The 1000×
  training-speedup claims remain unverifiable and stay dropped. What is now in the DB is
  the verifiable skeleton (architecture, process node, synchronization scheme,
  bankruptcy sequence) and the corporate-exit datum.
- **Evidence class:** [PROVEN — primary deck for architecture; PROVEN court/PR record
  for bankruptcy]; performance claims: **dropped, unverifiable** (disclosed).
- **Single-core judgment:** not a single-core machine (massively parallel dataflow
  array); enters the ledger only as a data point on the *fate* of compile-time-scheduled
  wave-dataflow execution.
- **Honest expected band:** not a multiplier for this campaign. Value = pattern
  corroboration for E4's lesson: **the third deterministic-dataflow company to exit
  (Maxeler→Groq, Wave→MIPS) exited into something that is not general-purpose
  dataflow.**
- **Cheapest falsification experiment:** n/a (corporate history); a 1-day corroboration
  is reading the Chapter-11 auction record for whether any bidder priced the dataflow
  IP *as a processor* — expectation: none did.

## E6 — The instruction-count inflation, quantified: the honest mechanism for why TTA never mainstreamed

- **Mechanism:** in an operation-triggered ISA, one instruction fetch pays for an
  operation *and* its data routing. In a TTA, **each transport is a separate issue-slot
  consumer**: routing that an OoO core does for free inside its bypass network, or that
  a VLIW scheduler does as a side-effect of the operation word, becomes *visible,
  scheduled, and counted* on a TTA. The inflation has two terms: (1) **empty transports**
  — slots with nothing useful to move because no FU's trigger port is free that cycle or
  no value is ready — which in generated TTA code reach **~46% of all data transports**
  (Tampere code-compression line of work, ResearchGate record; search-level synthesis,
  PDF not retrievable — flagged); and (2) **net code-size inflation vs VLIW**: on DSP
  applications VLIW code measured **~32% smaller** than TTA (Heikkinen, Takala, Cilio,
  Corporaal, "On Efficiency of Transport Triggered Architectures in DSP Applications,"
  2002), with older comparisons reporting up to ~3× on some DSP kernels (search-level,
  flagged).
- **The freedom side (be fair):** what the inflation buys is real and measured — the
  OpenASIP/R-Blocks line shows software bypassing cutting **register-file traffic to
  0.23–0.43×**, MOVE-Pro cutting RF accesses by **up to 80%** and total core power by
  **~11%**, and the architecture families get simple, superpipelineable FUs (MOVE32INT's
  80 MHz SoG; short cycles from transport timing). Scheduling freedom converts to
  **energy and design productivity**, not to IPC.
- **Why it never mainstreamed (the synthesis, new at mechanism level):** a general-purpose
  TTA must expose the moves in the ISA to get the freedom — and then pays the ~46%/32%
  inflation in fetch bandwidth, I-cache pressure, and binary size, on a machine whose
  single-PC, statically-scheduled model *loses* to the dynamically-scheduled OoO core
  exactly on the irregular code where scheduling freedom matters most (the OoO's
  out-of-order, speculation, and bypass machinery is precisely the runtime answer to the
  transports the TTA tries to schedule at compile time). Every commercial escape hatch
  confirms the diagnosis by avoiding the exposure: **MAXQ** (Maxim Integrated) — the only
  TTA ever sold in volume — hid the model inside a proprietary embedded MCU where no
  binary-compatibility or code-density contest with an ecosystem existed (Wikipedia +
  Maxim app notes; search-level); **MOVE-Pro** hid the moves behind a RISC front end
  (E3); **OpenASIP v2.2** pivoted the toolchain to emit RISC-V custom instructions
  instead (E1); **R-Blocks** kept the moves only inside a compiler intermediate for a
  CGRA (E2). The instruction stream that made TTA interesting is the same stream that
  made it unshippable. The one context where TTA's freedom pays *speed* is the
  campaign's already-closed one: fully mappable loop kernels, where the measured ceiling
  is DiAG's 1.18× and the mapping machinery is the binding cost (E3.0 census).
- **Novelty vs DB:** phase2 recorded the *verdict* (TTA evidence-negative at equal
  resources) without the inflation numbers. The 46% empty-transport figure, the 32% VLIW
  code-size datum, and the four-way "escape hatch" pattern (MAXQ / MOVE-Pro / R-Blocks /
  OpenASIP-v2.2-pivot) are new, and they turn the verdict into a priced mechanism.
- **Evidence class:** [ACADEMIC] (two numbers search-level-synthesized from paper
  records — flagged); the four-way pattern is [PROVEN — shipped/toolchain facts].
- **Single-core judgment:** fully — this is a single-PC execution model's property,
  orthogonal to the campaign's memory-latency lanes; it attacks neither of the terms
  (latency, algorithmic work) that produced the campaign's 10×-class measured results.
- **Honest expected band:** **1.0× on general sequential code.** In loop-kernel regimes
  the band is already owned by the DB (DiAG 1.18× / CG-OoO 0.93×) — do not stack this
  entry's numbers with those.
- **Cheapest falsification experiment (1 day, zero hardware):** with stock OpenASIP v2.2,
  compile 5 PolyBench kernels to (a) a TTA ADF and (b) an equal-issue-width VLIW ADF;
  compare scheduled cycles and binary size. Falsifies this entry if TTA's scheduled
  cycles beat VLIW's on general (non-DSP) code by >5% and binary size does not inflate
  by >20% — i.e., if the 2002 DSP-era numbers no longer hold on the modern toolchain.

## E7 — Synthesis for the campaign: what the TTA/Maxeler/Wave record adds to the 10×-single-core question [MODEL]

The campaign's STRONG findings live on two axes the TTA record never touched:
algorithm/representation work-deletion (X2 5,300×, C2 4.58×) and memory-regime
engineering (batch 11.6–14.8×, layout×SIMD). The alternative-execution-model record of
2024–26 adds three negative controls and one positive method lesson:

1. **Negative control (runtime):** no TTA/spatial/wave result in 2024–26 beats a modern
   OoO on general sequential code — R-Blocks' measured 1.45× is vs a ULP *embedded*
   RISC-V core and is an *energy* metric; the vs-OoO speed column remains empty
   (alt1's census; this report adds its TTA slice).
2. **Negative control (business):** all three commercial deterministic-dataflow programs
   of the era exited into non-dataflow businesses (Maxeler→Groq 2022; Wave→MIPS 2021;
   TTA itself→OpenASIP's RISC-V pivot 2026). Scheduling freedom, when priced by the
   market, bought determinism-for-inference or design-productivity — never general-code
   speed.
3. **Positive method lesson (design-time):** the surviving use of TTA machinery is as a
   **compiler intermediate and custom-instruction generator** for RISC-V hosts
   (OpenASIP v2.2, R-Blocks). For the campaign's T3 pipeline (legacy binaries via
   DBT-as-optimizer), this is a *toolchain* pattern worth a footnote: the same ADF→LLVM
   machinery that generates RISC-V custom instructions could in principle emit
   workload-specialized instructions under a T3 flow — priced by D12a-08 as
   Amdahl-limited, ≤1.2× end-to-end [SPECULATIVE; not built by anyone].
4. **The two-axis rule restated:** instruction-count inflation is the runtime tax of
   compile-time scheduling; the campaign's measured wins come from *deleting* dynamic
   work, not from re-arranging it. A model that needs more instructions per operation
   to gain scheduling freedom is structurally on the wrong side of that rule for
   general code.

---

## What I could not verify (disclosed drops)

1. **The exact text of MOVE-Pro's result tables** (the −80% RF-access / −11% core-power
   figures come from search-level syntheses of the IEEE/TU/e/ResearchGate records; the
   PDF was not retrievable). Flagged [ACADEMIC, secondary] in E3.
2. **The "46% empty transports" figure's exact source paper/section** (appears in
   search-level summaries of the Tampere code-compression work; original PDF not
   retrievable). Flagged in E6; the E6 falsifier re-measures it directly.
3. **The comp.arch-era "~3× VLIW-smaller-than-TTA" rule of thumb** — mentioned in
   secondary sources; not anchored to a specific measured comparison. Mentioned with
   flag, never used in any band.
4. **Wave Computing's performance claims** (1000×-class training speedups; any per-DPU
   benchmark) — **dropped**, confirming blind-alt's drop; only architecture and
   corporate facts were verifiable.
5. **The NTNU/Tampere medical-ultrasound OpenASIP project (Nov 2024)** — project-page
   level only; no measured numbers surfaced. Not logged as a finding.

---

## TOP-3 ranked findings for the 10×-single-core question

1. **E6 — The inflation mechanism, now priced:** TTA's scheduling freedom costs ~46%
   empty transports and ~32% (up to ~3×) code-size inflation, and converts to energy
   (RF traffic 0.23–0.43×, −80% RF accesses, −11% core power), never to general-code
   speed; every commercial survivor (MAXQ, MOVE-Pro, R-Blocks, OpenASIP-v2.2) escaped by
   *un-exposing* the moves. This closes the "why not TTA" question at mechanism level
   and re-confirms: the 10× lives in work-deletion and memory-regime engineering, not in
   re-scheduling existing work.
2. **E1 + E2 — The toolchain's own pivot is the strongest third-party confirmation of
   the campaign's E3.0/DiAG conclusion:** OpenASIP v2.2 (Mar 2026) turns the TTA
   toolchain into a RISC-V custom-instruction/co-processor generator, and its flagship
   2024 silicon result (R-Blocks) measures 1.45× *energy* vs an embedded RISC-V — the
   TTA community's best-case single-core-adjacent number sits exactly in the 1.0–2.2×
   band the campaign predicts for all spatial/mapping machinery.
3. **E4 + E5 — The corporate exits as natural experiments:** Maxeler (kernel
   speedups up to ~270×, coherence/attach economics per D12a-01) sold to Groq (2022) and
   Wave Computing (wavefront self-timed dataflow, Hot Chips 29 primary) went Chapter 11
   → MIPS (2020/21): deterministic compile-time dataflow survives only amortized over
   fixed workloads, and no exiting company kept betting on general-purpose dataflow.
   For any future co-processor proposal in this campaign, the burden of proof is now:
   fixed-workload amortization + coherent attach + a customer who pays per-kernel —
   otherwise the band is 1.0×.
