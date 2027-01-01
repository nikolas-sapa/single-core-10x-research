# D10-xdom (worker 4/6) — Cross-Domain Transfer IV: Signal Processing / Media Codecs / Robotics-Controls as Transfer Sources

**Worker:** W4-D10d (Phase 6, division d10-xdom, slot 4/6). **Date:** 2027-01-01.
**Division scope assigned:** signal processing and media codecs as transfer sources —
(i) software pipelining in DSP compilers (extend the d10-xdom2 D10B-01 substrate with
measured codec wins), (ii) polyphase and blocked FIR patterns as cache-blocking
templates, (iii) video-codec inner-loop optimization literature (x264/x265 measured
single-thread hand optimizations vs compiler), (iv) robotics/controls: fixed-point and
table-lookup approximations with error bounds measured on real controllers.

**Inputs read first (per rules 1):** `AGENTS.md` (full), `FINDINGS_MAP.md` (full),
`phase4/NOVELTY_DB.md` (full), `phase5/NOVELTY_DB.md` (structure + heading sweep +
targeted reads of the f2a allocator block, f6a transforms block, f7a data-structures
head; 2,422 lines swept), `phase6/NOVELTY_DB.md` (the merged waves-1–2 DB, 1,887
lines — keyword-swept for dsp/codec/x264/x265/polyphase/fixed-point/robotics/control/
LUT/lookup/pipeline plus full reads of every Division-10 section: D10-01…05,
D10B-1…6), and my division's sibling reports `d10-xdom1.md` (full), `d10-xdom2.md`
(full), `d10-xdom3.md` (head + deconfliction), plus the f9a–f9d cross-domain files
(heads + keyword greps for robotics/fixed-point/lookup topics).

**Method:** 12 successful web searches; 3 HTTP-429 rate-limit responses, each handled
by a 60–70 s backoff and a single retry (per rule 4, no hammering). Citations chased
to venue/author/baseline where the snippet permitted; claims that could not be pinned
to a primary source are labeled accordingly or dropped (§8 honesty ledger). This file
is the only output; no git commands run; no other file modified. Entries are **STAGED**
for the phase-6 DB editor.

---

## 0. Deconfliction — what I checked and will NOT re-log

Checked by grep + full section read against all four catalogues and the sibling reports:

- **Software pipelines / decoupled access-execute (generic)** — compendium row L5;
  phase4 d4 dormancy note. **D10B-01 (d10-xdom2)** already merged the *modulo-scheduling
  machinery* substrate (AArch64 MachinePipeliner upstream 2024, Rau MICRO'94 lineage,
  5 test-suite loops >5% on Neoverse V1). My assignment explicitly extends that entry —
  entries D10D-1 and D10D-2 below are *addenda to D10B-1*, not new classes. Cross-linked.
- **Blocking/tiling, cache-blocking templates** — compendium row A2 ("2–30×, PROVEN").
- **Overlap-add / overlap-save blocked convolution** — explicitly catalogued
  (phase4 D6 dropped-notes: "overlap-add (covered)"). I do NOT re-log blocked-FFT
  convolution; the polyphase entry (D10D-3) is scoped narrowly to what overlap-save
  does *not* cover (see its novelty argument).
- **d10-xdom2's dropped thread** "polyphase/multirate signal processing as loop
  restructuring — reduces to streaming pipelining + blocking." D10D-3 stages only the
  *computation-elimination identity* (skip discarded outputs) and the *commutator-as-
  layout-producer* mechanism, both of which are neither pipelining nor blocking; the
  restriction is argued explicitly in the entry.
- **SWAR/branchless parsing, mixed precision + refinement, approximate computing
  (generic), variable-latency approximate units (E7)** — compendium + phase4 D5.
  D10D-5 (fixed-point/LUT from controls) is scoped to what those do not contain: the
  *formal bounded-error budget + stability argument* from control theory, measured on
  real controllers. Cross-linked to A7/E7.
- **Learned dynamics / PINN-MPC amortization (f9b), FastSLAM/SMC inference (f9c),
  "compute only the promising" class verdict (f9d)** — catalogued by my division's
  wave-1 siblings. The polyphase identity is cross-linked to F9D-05's class verdict
  (it is an exact structural instance of "compute only the kept"), not re-claimed.
- **ERMSB-class micro-quirks (dark matter)** — catalogued. The dav1d gather datum
  (D10D-4) is a per-instance measured corroboration, cross-linked, not a new class.
- **STOKE 1.6× over expert assembly (D11-B7, d11-auto2)** — catalogued; used as an
  upper-bound prior in D10D-4's band arithmetic.
- **Auto-vectorization (generic), PGO/LBO/BOLT** — catalogued. D10D-4 stages the
  *measured codec counter-evidence ledger* (a ceiling/de-rating entry of the same
  species as d1-front2's front-end-stall-fraction), which no DB contains.
- **Loop buffers / LSD / SKL150, zero-overhead loop hardware** — phase6 DB (D1F2
  entries, Cortex-A77 loop buffer, µop-cache census). The TI Hexagon/M-class
  hardware-loop *patent + ISA* note (§6) is recorded as a cross-link/boundary note,
  not a new entry.
- **Event-driven sim, WFA, BLIS packing, occupancy rule** — d10-xdom1/2. Untouched.

---

## 1. ADDENDUM D10D-1 to D10B-1 — Measured DSP-compiler pipelining leverage on real codec/audio workloads: DSPstone's 8× FIR gap and TI's "90–95% of hand code" vendor contract

**[MEASURED, historical + vendor-documented]**

- **Mechanism (extension of catalogued D10B-1).** D10B-1 established that the modulo-
  scheduling substrate is now upstream (LLVM AArch64 MachinePipeliner) and priced its
  standalone Neoverse-V1 residue at ~1–3%. What the DB still lacks is the *historical
  measured record of how much the DSP pipelining compilers captured on real codec
  kernels* — the field's only production-scale data on "static pipeline schedule vs
  compiler baseline":
  1. **DSPstone (RWTH Aachen, Zivojinovic–Velarde–Schönfelder–Meyr, ICSPAT 1994 /
     v0.2 1995; maintained as a public benchmark suite by the RWTH ISS chair):**
     on ADSP-21xx-class fixed-point DSPs, the C compiler's FIR-convolution code ran
     **~8× slower than hand-written assembly**; other DSP kernels showed 2–4× gaps
     [MEASURED, 1990s compilers, ADI/DSP5600/TMS320C5x]. The mechanisms were not
     register pressure but *expressiveness*: circular addressing, dual-memory bank
     assignment, saturating arithmetic, and zero-overhead loop setup have no C
     spelling, so no optimizer — modulo-scheduling included — can recover them from
     portable C. This is the sharpest historical statement of the campaign's
     "compilers are bottlenecked by what the source language cannot say" thesis.
  2. **TI TMS320C6000 Programmer's Guide (SPRU198K, 2011) + Optimizing C Compiler
     Tutorial (SPRU425A):** TI's own vendor contract — with `-o3 -pm` + intrinsics +
     `restrict` + trip-count/alignment directives, **most loops reach 90–95% of hand-
     optimized assembly** on the 8-slot VLIW; the remaining critical loops close to
     within 5–10% via the linear-assembly assembly-optimizer [VENDOR, MEASURED
     in TI's app reports]. The same guide's patented machinery (prologue/epilogue
     collapsing, US6754893B2; variable-II loop exit, US20030120882A1; staged loop
     instructions, US9038042B2) exists precisely to amortize pipelining overheads
     that show up on short trip counts.
  3. **Modern continuation — the pipeliner's *trigger* is the failure point, not the
     schedule quality:** tilelang-hexagon PR #65 (xwhzz, 2025): hand-forced
     software-pipelined HVX maps took a flash-attention 64×1024 kernel from
     **149.9 µs → 76.1 µs (~2.0×)** and the exp inner loop from **4.75 → 1.92 µs
     per KV block (~2.5×)**; the PR's own analysis notes LLVM's pipeliner *did not
     trigger* for the target loops (memory-dependence analysis limits and register
     pressure heuristics) — the schedule machinery was fine, the *legality analysis*
     refused to fire [MEASURED, HVX vector DSP, single thread; ⚠ HVX is a DSP vector
     unit — single-core-pure per se, but a different ISA class from laptop cores].
- **Novelty vs DBs:** D10B-1 is staged and merged; nothing here contradicts it. The
  addendum contributes (a) the DSPstone 8×/2–4× measured historical floor, (b) the
  TI 90–95% vendor contract (the *best documented* "compiler vs hand" number for
  pipelining-heavy code anywhere), and (c) the modern trigger-failure datum showing
  where the pipeliner's value leaks. Merge as an addendum paragraph under D10B-1,
  not a separate DB row.
- **Single-core applicability:** fully pure — DSP pipelines are one instruction
  stream; the HVX flag above is noted.
- **Honest gain band (transfer to laptop-class OoO cores):** the DSP historical
  numbers do NOT transfer at face value — a 12-wide OoO window hides much of what a
  4-slot VLIW could not. Honest reading: **on loops the pipeliner *can* legally
  trigger on, ~1–3% suite-level (D10B-1's band stands); the addendum's real value is
  the diagnosis that the gap concentrates in (i) language-inexpressible idioms
  (saturating/wrapping fixed-point, circular buffers) and (ii) pipeliner
  trigger failures — both software-addressable.** Band: 1.0–1.05× suite, up to
  ~2× on the specific trigger-blocked kernels [MODEL + MEASURED components].
- **Implementation cost:** zero (addendum). For the trigger-failure audit: a day of
  `llvm-mca` + `-Rpass=pipeliner` on campaign kernels.
- **Cheapest falsification experiment (½–1 day):** run the campaign's e2d compute
  loops through upstream LLVM with `-mllvm -enable-aa-sched-mi`-style flags and
  `-Rpass='pipeliner'`; count how many hot loops the pipeliner declines and why.
  Prediction to falsify: "≥1 hot loop is declined for a reason a hand-annotation
  fixes, with >5% kernel-level gain when fixed."

## 2. ADDENDUM D10D-2 to D10B-1 — The abandoned industry experiment: TriMedia's compiler-scheduled software codecs worked at production scale, and the bit-stream serial chain is what got hardwired

**[PROVEN-shipped (history) / ACADEMIC (interpretation)]**

- **Mechanism/record.** Philips/NXP TriMedia (TM-1000, 1997 → TM3282, 2009; group
  terminated 2010) was the one industry-scale attempt to run *entire codec stacks as
  compiler-scheduled software* on a C-programmable VLIW core: 5–8 issue slots, up to
  ~45 functional units, custom DSP/SIMD operations, hardware cache prefetch; DVD-rate
  MPEG-2 decoding ran in software on a ~150 MHz VLIW core [PROVEN-shipped, Wikipedia +
  Microprocessor Report 2005 coverage (Tom Halfhill, IN-STAT/MPR)]. The architecture
  added custom instructions per codec generation (H.264 ops in later models) — and,
  tellingly, the final TM3282 added a **bit-stream coprocessor for entropy
  coding**: the one loop that is a true serial dependency chain (CABAC-class
  context-adaptive arithmetic decoding) was the component the industry eventually
  hardwired [PROVEN-shipped].
- **Why it matters to the campaign (two independent confirmations):**
  1. It is production-scale evidence that modulo-scheduling compiler machinery
     (D10B-1's substrate) carried *whole products* — the "pipelining as
     infrastructure" thesis, validated by a shipped product line, not a paper.
  2. It independently confirms the campaign's serial-chain thesis from an unexpected
     field: when a media company had both a compiler-scheduled software stack and
     silicon budget, the component they chose to hardwire was the serial
     context-adaptive entropy chain — the same conclusion the DB's E9'/serial-chain
     endgame reaches about ONE-core-relevant serial dependencies. CABAC decoding is
     the canonical "cannot be pipelined by the compiler because the dependency is
     true and data-dependent" kernel; SIMD acceleration studies of HEVC decoding
     (see D10D-4's sources) likewise report CABAC as the stage SIMD *cannot*
     accelerate while interpolation/DCT stages take 5–8× [MEASURED, third-party].
- **Novelty vs DBs:** absent from all DBs (grep-verified: no TriMedia entry anywhere).
  Staged as a **historical-evidence entry** (like phase4's Elbrus E2K "PROVEN-shipped"
  entry) — no new mechanism, two confirmations of existing theses.
- **Single-core applicability:** fully pure (single VLIW core products).
- **Gain band:** none by itself — evidence entry. It caps nothing and adds nothing
  arithmetically; it raises the evidential weight of D10B-1 and the serial-chain lane.
- **Cheapest falsification:** none needed (historical record); the falsifiable
  residue is CABAC-as-serial-chain, testable by profiling `cabac_decode_decision`
  IPC on any open HEVC decoder — expected low IPC, branch-mispitch dominated.

---

## 3. DISCOVERY D10D-3 — The polyphase decomposition as an exact "compute only the kept output" identity: factor-M operation elimination and the commutator as a runtime layout producer

**[THEOREM (operation-count identity) / MEASURED (implementations, field) / SPECULATIVE (CPU transfer)]**

- **Mechanism.** Decimate-by-M with an N-tap FIR: the naive implementation computes
  N multiplications per *input* sample and discards M−1 of every M outputs;
  the polyphase decomposition (Bellanger/Daguet 1974; Vaidyanathan, *Multirate
  Systems and Filter Banks*, 1993) computes only the outputs that survive: **N
  multiplications per output — a factor-M operation reduction, exact, no accuracy
  change, bit-identical output** [THEOREM — textbook identity]. Implementation
  evidence: M-fold tracked by operation count on DSPs and CPUs; one low-rigor
  recent benchmark reports ~3.8× at M=32 and ~1.9× at M=16 vs the naive form on a
  general-purpose CPU [BLOG-grade measurement; the identity itself is not in
  doubt — the *constant* is]. Second mechanism, the transfer-relevant one: the
  **polyphase commutator** reorders coefficient/input indexing so each active
  subfilter reads a *contiguous stride-M slice* — i.e., the multirate structure is
  simultaneously a **runtime layout producer** (it converts interleaved-decimated
  access into per-phase contiguous vectors) exactly in the sense of D10B-2's
  packing class, at zero copy cost.
- **Novelty vs DBs — the narrow scope, argued.** (a) Overlap-add/overlap-save blocked
  convolution is catalogued (phase4 D6) and covers the *blocking* half of "blocked
  FIR"; D10D-3 does not touch it. (b) d10-xdom2 dropped "polyphase as loop
  restructuring — reduces to streaming pipelining + blocking"; that ruling is correct
  for the loop-*structure* reading, and D10D-3 is staged *only* as the two mechanisms
  that ruling does not cover: the **computation-elimination identity** (a member of
  F9D-05's "compute only the promising/present" exact class — the discarded outputs
  are work that is provably deleted, the same species as change-proportional
  recomputation) and the **commutator-as-layout-producer** (a member of D10B-2's
  packing class, cross-linked). If the DB editor judges these members already
  covered by those classes, merge as class instances rather than a new row.
- **Single-core applicability:** fully pure — one thread, no accelerators; the
  identity is arithmetic bookkeeping.
- **Honest gain band:** wherever a workload *decimates/subsamples after filtering*
  (resampling, downscaled pyramids, strided aggregations with an averaging window,
  anti-aliased mip generation): **the op-count reduction is exactly M×; end-to-end
  bounded by the filtered-decimation phase share** [THEOREM × T1/T2 phase-share
  discipline]. Where the workload never computes discarded outputs, gain is 1.0× —
  the transfer candidate is precisely code written the naive way (filter-then-
  subsample loops), which is common in unoptimized code and absent in tuned DSP
  libraries.
- **Implementation cost:** low (loop reindexing; a day per site).
- **Cheapest falsification experiment (½ day):** add a decimating-average pyramid or
  resampler site to the campaign's e2d suite; naive filter-then-keep vs polyphase
  commutator, sink-verified identical, single core. Prediction to falsify: ≥M/2× on
  the phase at M=8 (the /2 discounts cache effects from the op-count identity).

---

## 4. DISCOVERY D10D-4 — The video-codec hand-optimization ledger: production codecs still leave ~4–5× end-to-end on the table to a *compiler-only* build, and the gap decomposes into three software-addressable mechanisms

**[MEASURED (third-party, shipped software) / MODEL (decomposition)]**

- **The measured ledger (single-thread per-kernel unless noted):**
  1. **x264:** a build with assembly disabled encodes **~4.6–5.4× slower** than the
     shipped asm build (user-measured A/B: 8.47 fps vs 1.58 fps; second study
     reports 4.63–4.68× CPU-time inflation); 63–66% of x264's code is hand-written
     assembly; the project's own configure warning is "x264 will be several times
     slower" without a supported assembler [MEASURED, third-party A/B + project docs;
     ⚠ encode-level numbers usually taken with default thread counts — the asm/C
     *ratio* is per-iteration and roughly thread-independent since both builds
     parallelize identically, but a strictly single-thread A/B is the falsifier below].
  2. **libjpeg-turbo:** official claim **2–6× over baseline libjpeg**, single core,
     across x86 (MMX→AVX2), Arm NEON, etc. [MEASURED, vendor, shipped] — with the
     documented honest caveat that much of it is SIMD *vs unvectorized scalar
     baseline*, not asm vs autovectorized C.
  3. **HEVC stage-level (academic, single-thread Haswell):** interpolation filter
     **8.1×**, IDCT **5.47×** with AVX2 hand-SIMD; **CABAC ~1×** (the serial chain,
     see D10D-2) — "HEVC real-time decoding" (Chi et al.) and "SIMD Acceleration for
     HEVC Decoding" [MEASURED, in-paper].
  4. **dav1d (AV1):** removing gathers from the AVX2 film-grain kernels made those
     functions **2–3× faster** (dav1d 1.5.5, R. Bultje) — and the AVX2 path had been
     *slower than SSSE3* before the fix because gathers stall the vector pipeline
     [MEASURED, vendor release notes]. A per-instance confirmation of the catalogued
     micro-quirk/dark-matter class (cross-link: ERMSB-class, phase4 compendium).
  5. **Compiler coverage floor (why the gap is structural, not laziness):** Maleki
     et al., "An Evaluation of Vectorizing Compilers," PACT 2011 (MSR/UIUC): the
     best auto-vectorizers of GCC/ICC/XLC vectorize **only 18–30% of loops in
     real-world applications** (45–71% on synthetic benchmarks) [MEASURED, 2011
     compilers — the honest note is that coverage has improved since; the codec
     A/B numbers above are the 2020s end-to-end confirmation the gap persists].
- **The decomposition (MODEL, anchored by the above):** the codec asm dividend =
  (a) **SIMD-ization autovectorizers decline** (data-dependent masks, saturating
  arithmetic, horizontal reductions, non-unit strides — Maleki's coverage gap) ≈ the
  2–6× scalar-C band; (b) **instruction-selection/scheduling micro-tuning** (gather
  removal, shuffles, unroll+register-blocking within a kernel) ≈ the 10–15%
  intrinsics-vs-asm residue and the 2–3× gather-fix instances; (c) **algorithms
  untouched** (CABAC stays serial). Mechanisms (a) and (b) are software-addressable
  on one core — (a) by source-level restructuring (the campaign's layout/SoA lane),
  (b) by intrinsics + post-link search (cross-link: D11-B7 STOKE 1.6× over expert
  assembly bounds what search can add above a human).
- **Novelty vs DBs:** auto-vectorization is catalogued as a generic technique; no DB
  contains the *measured counter-evidence ledger* — a de-rating/ceiling entry of the
  same species as d1-front2's front-end-stall-fraction entry ("front-end stalls cap
  every core-side lever at (1−f)"). This entry says: **"compiler-typical output caps
  kernel-heavy media workloads at ~1/4–1/5 of hand-optimized throughput; the campaign's
  T2/T3 portfolio arithmetic must not assume compilers capture the SIMD lane's
  measured gains."** It also sharpens the layout-unlocks-SIMD law's deployment
  condition: the law's SIMD stage (1.50–1.61× measured on campaign kernels) was
  *hand-written NEON* — an autovectorized build would capture an unknown fraction.
- **Single-core applicability:** fully pure — all headline numbers are single-core
  or thread-independent ratios; flags noted inline.
- **Honest gain band (as a portfolio lever):** this is a *methodology/de-rating*
  entry, not a fresh multiplier: it converts the campaign's existing SIMD credits
  from "free under -O2" to "requires hand-vectorization or search," and opens a
  T3 lane: **hand-vectorizing the top-5 profiled inner loops of a legacy binary's
  hottest kernel ≈ 1.5–3× on that kernel** [MODEL, anchored by the codec ledger's
  per-kernel bands; not measured on campaign kernels]. Do not book it as a suite
  multiplier.
- **Implementation cost:** high per-kernel in hand (days/week per loop); low with
  intrinsics; the falsifier is trivial.
- **Cheapest falsification experiment (½ day):** build the campaign's
  `hashjoin_variants.c` NEON stage both ways — hand intrinsics vs
  `-O3 -fvectorize`-only — and sink-verify. Prediction to falsify: the
  autovectorized contiguous build captures <60% of the hand-NEON gain (i.e.,
  ≤1.35× of the 1.48–1.61× band). If it captures ≥90%, the de-rating is overblown
  for simple kernels and the entry narrows to data-dependent-mask code.

---

## 5. DISCOVERY D10D-5 — Controls/robotics: the bounded-error approximation contract — fixed-point and table-lookup approximations are *safe by stability margins*, with measured cycle wins on real controller silicon

**[MEASURED (controller silicon) / THEOREM (stability argument) / SPECULATIVE (CPU transfer)]**

- **Mechanism.** Real-time control is the one production domain where numerical
  approximation is *routinely deployed with a formal error budget*:
  1. **Fixed-point vs float, same silicon:** Silabs AN0051 and ARM's Cortex-M4/M7
     DSP white paper measure CMSIS-DSP kernels on the *same* Cortex-M4F: **Q15
     fixed-point ≈ 26–37% faster than float on average, and >2× on SIMD-exploiting
     functions** (SIMD lane doubling: 2×16-bit lanes per 32-bit register)
     [MEASURED, vendor app-notes]. The honest counterweight: on wide x86-64
     SIMD, int16/int8 multiply chains *also* widen lanes (int8 GEMM-class wins
     2–3× are the ML-inference instance) but scalar fixed-point on x86 is usually a
     loss — the transfer is via lane widening + cache footprint, not ALU latency.
  2. **Table-lookup + interpolation vs library functions:** Cortex-M4 @168 MHz,
     `sin()` ≈ 520 cycles vs LUT+linear interpolation ≈ 80 cycles (**~6.5×**;
     StackOverflow-grade measurement, treat as ±2×) [MEASURED, microbench-grade];
     LUT sizing gives a *closed-form* worst-case error bound: for an N-entry table of
     a twice-differentiable function, max linear-interp error ≤ (Δθ²/8)·max|f″| —
     the approximation is *certified before deployment*, unlike generic approximate
     computing (cross-link: compendium A7, which lacks the certification step).
  3. **Why the budget is safe (the control-theoretic theorem):** a closed loop's
     sensitivity function S(jω) attenuates output-side disturbances below crossover;
     a *bounded* actuator/measurement distortion therefore produces a bounded output
     error scaled by ‖S‖, and limit-cycle risk from quantization is eliminated or
     shaped by dither — Schuchman's condition (Wannamaker–Lipshitz–Vanderkooy–Wright,
     "Quantization and Dither: A Theoretical Survey," JAES 48(6), 2000) makes the
     quantization error white and input-independent [THEOREM]. The measured side of
     the same argument: Peterchev & Sanders, "Quantization Resolution and Limit
     Cycling in Digitally Controlled PWM Converters," IEEE PESC 2000 — measured
     limit cycles in real digital power converters and derived the minimum
     resolution for their absence: **error bounds from control hardware, measured on
     real controllers** [MEASURED, real controllers].
  4. **Automation of the budget:** Wu et al., "Automatic approximation for
     1-Dimensional Feedback-Loop Computations: a PID Benchmark" (QUB/Heriot-Watt,
     2022): automatic per-computation bit-width reduction preserving closed-loop
     accuracy — −62% area/−27% power on FPGA [ACADEMIC, measured on FPGA; the CPU
     transfer is the *bit-width→lane-widening* channel].
  5. **Confounded case, recorded for honesty:** the MultiWii (8-bit fixed-point) →
     Betaflight (32-bit float) flight-controller comparison is a *hardware* change,
     not a math-mode measurement — it cannot price fixed-point [DROPPED as evidence;
     the same-constraint control-loop constraint remains: loop rate is the metric,
     and fixed-point Q15 is what made 250 Hz possible on ATmega328P-class silicon].
- **Novelty vs DBs:** approximate computing (A7) and variable-latency approximate
  units (E7) are catalogued *without* the certification contract; f9b/f9c catalogue
  the inference/amortization side of robotics, not the numerical-approximation side.
  The genuinely new content: **"bounded-error approximation with a pre-deployment
  certificate + a stability argument for its tolerance"** as a portfolio-safe
  approximation class, with the controls domain supplying both the formal guarantee
  (Schuchman/‖S‖) and the measured-on-real-hardware precedent (Peterchev–Sanders,
  CMSIS numbers).
- **Single-core applicability:** fully pure — single-loop controllers are the
  original single-core real-time workloads.
- **Honest gain band:** on microcontroller-class cores (T2 embedded segment):
  **1.3–2× on transcendental/filter phases, measured** [MEASURED]. On laptop-class
  x86-64/Apple silicon: **~1.0–1.15× end-to-end, only where (a) per-iteration
  transcendentals are hot, (b) int-lane widening applies to a SIMD-dominant kernel,
  or (c) the data is already integer-format (codecs, sensors) so fixed-point removes
  a convert** [SPECULATIVE transfer; likely near-zero on the campaign's current
  kernels — flag: probably a T1-embedded lane entry, not a T2 multiplier].
- **Implementation cost:** medium (error-budget derivation + LUT generation +
  sink/accuracy verification).
- **Cheapest falsification experiment (1 day):** on the campaign rig, replace
  `sinf` in a hot loop with a 1024-entry LUT+lerp (certified 1e-5 max error), single
  core, EV-1 paired A/B. Prediction to falsify: ≥1.2× on the transcendental phase;
  <2% end-to-end unless a transcendental-heavy kernel is added to the suite —
  the second outcome itself is a useful DB datum (bounds the lever's T2 relevance).

---

## 6. Boundary notes (recorded, not staged as entries)

- **Hardware loop instructions (TI US9038042B2 "staged loop instructions"; Hexagon
  `loop0/loop1` + `endloop`; Arm M-class Low Overhead Branch extension LE/WLS/DLS):**
  the ISA-level complement of software pipelining — zero-overhead branches shrink the
  loop's front-end cost so the modulo schedule's II is not corrupted by taken-branch
  bubbles. On big OoO cores the loop buffer/µop cache (catalogued: D1F2 census,
  Cortex-A77 loop buffer, SKL150 entry) already absorbs this; staged as a cross-link
  to those entries, not a new technique. Its home domain is the in-order
  microcontroller class where the fixed-point/controls lane (D10D-5) actually lives —
  one coherent T1-embedded sub-portfolio: hardware loop + Q15 + LUT.
- **CABAC/arithmetic decoding as a serial-chain exhibit** — folded into D10D-2
  (evidence) rather than a new entry; the falsifier is a one-afternoon IPC profile
  of any open HEVC decoder's CABAC loop.

---

## 7. Cross-links for the phase-6 DB editor (merge instructions, no double-counting)

- D10D-1, D10D-2 → append as addenda/paragraphs **inside D10B-1** (same mechanism,
  new evidence); D10D-2 additionally cross-links to the serial-chain endgame (E9')
  and phase4 D1 (Elbrus PROVEN-shipped precedent).
- D10D-3 → instance of F9D-05's exact "compute only the promising" class and
  D10B-2's packing class; merge as class instances or a thin new row with those
  cross-links. Explicitly NOT overlap-save (catalogued) and NOT the dropped
  loop-restructuring reading.
- D10D-4 → methodology/de-rating entry; cross-links: Maleki PACT'11, D11-B7
  (STOKE), ERMSB dark-matter class (dav1d instance), d1-front2's stall-fraction
  precedent, and the layout-unlocks-SIMD law's deployment condition.
- D10D-5 → extension of compendium A7/E7 with the certification contract;
  cross-links f9b (robotics amortization), T1-embedded sub-portfolio note (§6).

## 8. Honesty ledger — dropped or downgraded claims

- **"Polyphase gives 3.8× at M=32 measured"** — single blog-grade source; staged the
  identity as [THEOREM] and the constant as [BLOG-grade, unverified]. The falsifier
  re-measures it.
- **x264 no-asm numbers** — third-party A/B + a second study; encode-level and
  usually multithreaded. Labeled accordingly; a single-thread A/B is written into
  the falsifier.
- **libjpeg-turbo 2–6×** — vendor claim with a *documented* baseline caveat
  (unoptimized scalar baseline); the entry carries the caveat rather than the
  inflated reading.
- **MultiWii vs Betaflight loop rates** — dropped as confounded (hardware changed
  with math mode).
- **"TI compiler reaches 90–95% of hand assembly"** — vendor guide claim; labeled
  [VENDOR]. No independent replication found; the DSPstone numbers (same field,
  earlier compilers) are independent but predate it by 15 years.
- **Searches that returned only forums/aggregators without primary text** — not
  cited.

---

## 9. TOP-3 strongest findings

1. **D10D-4 — the video-codec hand-optimization ledger.** Measured, shipped-software
   evidence (x264 4.6–5.4× no-asm; libjpeg-turbo 2–6×; HEVC stages 5–8×; dav1d
   gather-fix 2–3×; Maleki's 18–30% auto-vectorization coverage) that the compiler
   captures only a minority of the SIMD lane's gains on kernel-heavy real workloads.
   It is the campaign's first *de-rating* of its own SIMD credits and directly
   hardens the flagship C5 portfolio arithmetic (whose 1.50× SIMD stage was
   hand-written NEON).
2. **D10D-1/2 — the DSP pipelining evidence addenda.** DSPstone's measured 8× FIR
   compiler gap (the expressiveness diagnosis), TI's documented 90–95%-of-hand
   vendor contract, the shipped TriMedia production validation of compiler-scheduled
   software codecs, and the modern trigger-failure datum (~2× left on the table when
   LLVM's pipeliner declines to fire) — together they convert D10B-1's substrate
   entry from "exists" to "evidenced across three decades, with a named failure
   mode (trigger legality) that is cheap to audit."
3. **D10D-5 — the bounded-error approximation contract from controls.** The only
   approximation class in the literature deployed with pre-deployment certificates
   and stability proofs (Schuchman dither; Peterchev–Sanders measured limit cycles
   on real converters; CMSIS Q15 +26–37%/>2× same-silicon measurements), giving the
   campaign a portfolio-safe approximation template — honestly scoped as a
   T1-embedded lane with near-zero expected T2 multiplier on current kernels.

---

*End of report. Entries STAGED for the phase-6 DB editor; nothing merged, no git
commands run, no other files touched.*
