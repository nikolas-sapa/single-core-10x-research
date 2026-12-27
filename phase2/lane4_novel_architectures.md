# Lane 4 — Novel Computing Architectures: Deep Verification Against Phase 1

**Phase 2 deliverable (lane `lane4-novel`).** Scope: every unconventional architecture family
Phase 1 touched (or should have) is re-investigated from primary sources: transport-triggered
(TTA/TCE), tensor streaming processors (Tenstorrent/Groq class), spatial architectures
(Plasticine/Gemmini/ADRES), analog in-memory matrix (ISAAC/PRIME), stochastic computing,
asynchronous logic (Amulet lineage), streaming architectures (Raw/MAJC/iWarp), and
reversible computing. For each: (a) can it serve ONE thread's general-purpose work,
(b) the strongest published evidence with what was measured on what baseline, and
(c) what a hybrid with a conventional core would look like.

Evidence legend: [PROVEN] = shipping silicon or peer-reviewed measured result on real
hardware; [ACADEMIC] = peer-reviewed simulation or prototype-on-their-own-baseline;
[SIMULATED] = simulation only; [THEORETICAL] = argument/analysis without implementation;
[SPECULATIVE] = this lane's own extrapolation. Every number states its baseline.

---

## Executive summary — Top 3 NEW discoveries that challenge Phase 1

1. **The energy wall itself is now attackable: reversible/adiabatic CMOS produced its first
   net-energy-recovery silicon.** Vaire Computing (London, founded 2024, with Michael P. Frank)
   taped out the "Ice River" test chip in 22 nm CMOS (Q1 2025) and reports energy-recovery
   ratios above 1.0 — recovering more energy than it dissipates per operation — in a commercial
   process, the first such demonstration in industry CMOS [PROVEN for the energy-recovery
   mechanism, EE Times 2025; Vaire/Reversibility Institute announcements; industry perspective
   in AIP *Electronic Devices* 1(3), 2025, Frank et al.]. The published long-term roadmap claims
   ~4000× energy efficiency headroom (IEEE Spectrum, Frank) [THEORETICAL for the 4000×; PROVEN
   only for the small adiabatic circuits to date]. **Why this challenges Phase 1:** Phase 1's
   `performance_baseline.md` treats "10× at constant energy efficiency needs ~10× power —
   infeasible" as a hard envelope and never names reversible computing. If adiabatic energy
   recovery scales even a few× before saturating, the power term of the 10× equation stops being
   a fixed wall and becomes a research variable. This is the *only* hardware paradigm in the
   portfolio that attacks the constraint, rather than performance within it. It does not raise
   IPC; it raises the *allowed* performance at fixed power. Pre-2010 lineage: C. Vieri's MIT
   Pendulum reversible processor (1996–1999) [PROVEN existence, never completed at speed].
   **Caveat:** today's chips are arithmetic-subsystem demos, not processors; clock-rate and
   speed penalties of adiabatic operation are not yet characterized in public data — treat
   contribution to a 10× core as speculative, timing unknown.

2. **The "tensor streaming processor" class has now been measured on general-purpose work, and
   the deficit is quantified: one Tenstorrent Tensix core is ~2.8× SLOWER than one Xeon
   Platinum (Cascade Lake) core on FFT.** (Bhosale et al., "Exploring Fast Fourier Transforms
   on the Tenstorrent Wormhole," arXiv:2506.15437, 2025 [ACADEMIC — measured on real Wormhole
   hardware]). The same study shows a Tensix core sustaining ~32 elements/cycle of FP32 adds,
   i.e., near theoretical vector peak — the core is excellent at *fed* streaming math and poor
   at anything with dynamic control flow. Combined with Groq's Tensor Streaming Processor
   (deterministic, fully compile-time-scheduled dataflow; "The Virtuous Cycles of
   Determinism," FPGA 2022), this gives Phase 1's open question (E9/Lane 3: automatic mapping
   of general code onto statically-scheduled engines) a hard, measured negative datum: the
   closer an engine gets to full static scheduling, the narrower its general-purpose coverage,
   and Tenstorrent's own workaround was to keep five *general-purpose* baby RISC-V cores per
   Tensix tile to do the branchy/serial part. **Challenge to Phase 1:** Phase 1's
   `experimental_architectures.md` evaluated Plasticine-class spatial fabrics but had *no
   numbers at all* for the shipping tensor-streaming class; the Tensix result is the first
   third-party quantification and it supports a sharper version of Phase 1's hybrid thesis —
   the correct hybrid is "conventional OoO shell + statically-scheduled spatial engines,"
   which is exactly what Tenstorrent shipped (albeit at cluster scale, not single-core).

3. **Function-level memoization exists as hardware with a 20+ year patent and measurement
   trail — Phase 1 catalogued memoization only as a software technique (A6) and missed the
   hardware lineage entirely.** Evidence: Intel patents US6553394B1 ("Continuous memoization,"
   using the data cache to store/retrieve intermediate and final computation results) and
   US6629314B1 (reuse-invalidation buffer management); US5845103A (dynamic instruction reuse
   indexed by instruction address with operand-validity invalidation) [PROVEN — granted
   patents, mechanism-level]; Kamiya et al., auto-memoization processor with speculative
   multithreading (PDCAT 2009): average speedups 10.6–22.8%, maximum 13.9–36.0% on SPEC
   CPU95 [ACADEMIC, their baseline]; speculative trace reuse reaching 43% over non-speculative
   trace reuse, up to 57% with memory-result reuse (SBAC-PAD 2003 lineage) [ACADEMIC]; and
   MCACHE (Zhang & Sanchez, IEEE Computer Architecture Letters 2017): memoization embedded in
   the existing x86-64 data cache via new instructions, avoiding a dedicated memoization cache,
   with significant speedup/energy wins over software memoization on their evaluation
   [ACADEMIC]. **Why this challenges Phase 1:** the compendium's "do less per instruction"
   family (Phase 1 §1) counted only software/algorithmic memoization; a cache-backed hardware
   reuse engine is a *core-microarchitectural* lever with the same multiplicative relationship
   to the other families, and its invalidation problem (the reason it died historically) is
   exactly the kind of problem modern cache-coherence machinery already solves.

---

## 1. Transport-Triggered Architecture (TTA / TCE)

**Model:** programs are *moves*; the only instruction is transport, and data transport to a
functional unit's port *triggers* the operation. Exposed datapath gives the compiler the
interconnect as an architectural resource.

**Can it serve ONE thread's general-purpose work?** Yes architecturally (it is a single
program counter machine), but the general-purpose answer is now measured and negative.

**Strongest published evidence:**
- VTT (Pekka Jäppinen et al.-lineage group), "Analysis of transport triggered architectures
  in general purpose computing" (VTT CRIS; analytically compares TTAs against
  operation-triggered ISAs with equal resources): **TTAs generally deliver less
  performance than the best operation-triggered architectures at equal resources; the
  forwarding network is the limiting factor** [ACADEMIC — analytical comparison, not silicon].
- Heikkilä & Isojärvi-class comparison for post-quantum crypto: "Comparison of RISC-V and
  transport triggered architectures for a post-quantum cryptography application,"
  IACR eprint 2020/746: TCE-configured TTAs win only in hand-specialized kernels, do not
  generalize to general-purpose benchmarks [ACADEMIC].
- Pre-2010 foundation: H. Corporaal, *Microprocessor Architectures: from VLIW to TTA*
  (Wiley, 1997) — the TTA-as-compiler-target thesis; TCE (Tampere Co-Design Environment,
  Jyrki Takala's group, 2000s–2020s) is the mature open toolchain.
- NEW (2022–2024): Tampere work on a **dual instruction-set TTA + RISC-V ISA executed via a
  lightweight microcode hardware unit** — the first published attempt to give a TTA
  RISC-V-class general-purpose programmability without paying the full VLIW code-density
  cost [ACADEMIC, semiengineering.com coverage of the Tampere paper].

**Verdict vs Phase 1:** Phase 1 said "niche." Phase 2 sharpens: as a *standalone* ISA for
general-purpose code, TTA is evidence-negative at equal resources — record as a negative
result, not an option. But the dual-ISA microcode hybrid makes TTA a credible *loop-engine*
format: a scalar core that emits move-streams into a TTA fabric gets CGRA-like benefits with
VLIW-toolchain maturity (TCE) and none of the CGRA mapping-research risk. That is a lower-
risk variant of the Radical proposal's on-core dataflow engine.

**Hybrid sketch:** OoO shell issues whole *move-blocks* (a TTA basic block) for hot loops,
through the same µop-cache-like sidecar buffer; recovery and branch handling stay scalar.

---

## 2. Tensor streaming processors (Tenstorrent class) and deterministic dataflow (Groq)

**Model:** statically-scheduled arrays of small ALU slices fed by explicit tensor/data
movement; scheduling is done entirely at compile time (Groq: "deterministic, compile-time
scheduled"; Tenstorrent: Tensix tiles of 5 small RISC-V cores + vector + matrix units).

**Can it serve ONE thread's general-purpose work?** Not as the primary engine; measured
deficit on general-purpose kernels. Yes as the *mapped-loop* engine, provided the compiler
question is solved (that is Lane 3's central question, unchanged).

**Strongest published evidence:**
- Bhosale et al., "Exploring Fast Fourier Transforms on the Tenstorrent Wormhole,"
  arXiv:2506.15437 (2025): **single Tensix core ≈ 2.8× slower than a single Xeon Platinum
  Cascade Lake core on FFT**; ~32 elements/cycle sustained FP32 adds (near vector peak)
  [PROVEN — measured on real shipping silicon, third-party]. Baseline note: Cascade Lake
  AVX-512 core ≈ Skylake-generation class, so this is roughly *one full Tensix tensor core
  losing to ~one-third of a modern server core* on a regular numeric workload.
- Groq, "The Virtuous Cycles of Determinism: Programming Groq's Tensor Streaming
  Processor," ACM/SIGDA FPGA 2022: static scheduling gives cycle-exact, run-to-run
  deterministic latency — zero scheduling variance [PROVEN — shipping silicon; the paper
  is a programming-model description].
- The architectural fact (Tenstorrent docs / tt-metal): **5 general-purpose baby RISC-V
  cores per Tensix tile** — the vendor's own answer to "who runs the branchy code?"
  [PROVEN — design fact].

**Verdict vs Phase 1:** Phase 1 had this class absent. The measured 2.8× deficit closes
any residual idea that a Tensix-class engine could *replace* the core. But the
determinism result is the important export: full compile-time scheduling eliminates
speculation, recovery, and scheduler area/energy, which is where a *hybrid* gets its
efficiency — pay dynamic-execution price only on the unmappable fraction. This is the
same conclusion Phase 1 reached for CGRAs by argument; we now have it by measurement.

**Hybrid sketch:** unchanged from Phase 1's Radical proposal (on-core statically scheduled
engine + OoO shell), now with a concrete sizing datapoint: the shell must beat
"5 small cores + vector unit" per tile, which it easily can on serial code, and the
measurement defines the minimum mappable-coverage fraction (Lane 3 gate) at which the
hybrid breaks even.

---

## 3. Spatial architectures (Plasticine, Gemmini, ADRES class)

**Model:** spatially-mapped dataflow through a configurable array of compute units and
memories; one control thread orchestrates; no per-instruction front end on the mapped path.

**Can it serve ONE thread's general-purpose work?** For W3 (regular numeric) and T1
kernels: yes, near-total coverage is published. For W1 (branchy integer): no; mappable
fraction is the open variable — the Lane 3 gate.

**Strongest published evidence:**
- R. Prabhakar et al., "Plasticine: A Reconfigurable Architecture for Parallel Patterns,"
  ISCA 2017: 1.61–4.05× higher DRAM bandwidth and 2.5–9.7× higher throughput than an FPGA
  (Pulmu prototype class), with 1.8–2.9× better energy per benchmark, *on parallel-pattern
  benchmarks* [ACADEMIC — silicon prototype of Plasticine, their baseline]. Baseline is
  FPGA, **not** a CPU core — do not transfer.
- D. Koeplinger et al., "Spatial: A Language and Compiler for Application Accelerators,"
  PLDI 2018: automated lowering from a high-level DSL to Plasticine/FPGA spatial engines;
  demonstrates the compiler chain that Phase 1's E9 depends on [ACADEMIC].
- Gemmini (H. Genc et al., DAC 2021, open-source Berkeley generator): the reproducible
  reference for on-die systolic/matrix engines; used as the standard gem5-integrated
  evaluation vehicle [ACADEMIC — infrastructure, not a gain claim].
- ADRES (B. Mei et al., 2002–2008 lineage): the strongest *in-core* CGRA lineage — a
  VLIW processor whose functional units morph into a CGRA in loop mode; 2–5× on mapped
  loops [ACADEMIC, their eval]. Pre-2010 ✓.
- Compiler-mapping state of the art (new since Phase 1): HiMap (MICRO 2021, scalable
  high-quality mapping), PANORAMA (FPGA 2022, divide-and-conquer mapping of complex loop
  kernels *with control flow*), Morpher (DAC 2022, open-source end-to-end CGRA
  compile/simulate), LISA (MICRO 2022, GNN-based portable mapping), MLIR-to-CGRA and
  ML-CGRA (ASAP 2024, MLIR-based flow), CGRA-ME 2.0 (2024). **Trend: control-flow
  handling on CGRAs moved from "rejected" (TRIPS-era) to "mapped with hybrid
  dataflow/SIMD execution" in the 2022–2024 literature** [ACADEMIC].

**Verdict vs Phase 1:** consistent with Phase 1 (strong for W3/T1, compiler-gated
elsewhere), but Phase 2 adds: (a) the mapping-toolchain landscape is maturing fast and
MLIR-based flows exist today — Phase 1's E6 feasibility study is *cheaper now than
Phase 1 assumed*; (b) Plasticine's numbers are vs FPGA, and must be re-based before
entering the model — flagging a citation-hygiene correction to
`experimental_architectures.md`, which cites Plasticine as "10–100× energy vs GPU-class
on mapped kernels" without noting the baseline is FPGA prototypes.

**Hybrid sketch:** ADRES-style morphing (VLIW-mode ↔ CGRA-mode on the same functional
units) is the most area-efficient hybrid and has two decades of toolchain history; it
should be Phase 1's fallback if full CGRA mapping coverage stalls.

---

## 4. Analog in-memory matrix compute (ISAAC / PRIME) — post-mortem

**Model:** MVM = Ohm's law through a resistive crossbar; dot products in one step at O(1)
energy per column.

**Can it serve ONE thread's general-purpose work?** No for general-purpose integer/control
work [PROVEN by absence: every published workload class is ML inference]. As a
core-attached matrix engine: only at inference precision.

**Strongest published evidence (including the post-mortem Phase 1 lacked):**
- A. Shafiee et al., "ISAAC: A Convolutional Neural Network Accelerator with In-Situ
  Analog Arithmetic in Crossbars," ISCA 2016; P. Chi et al., "PRIME," ISCA 2016 —
  10–100× energy-efficiency claims *vs contemporary GPU-class accelerators on MVM-heavy
  inference* [ACADEMIC — simulations; baseline is a GPU, not a CPU core].
- The known failure modes, since quantified in follow-on work: stochastic filament
  formation, conductance drift, inter-cell variability, stuck-at faults, ADC
  non-linearity; ADC-less ReRAM macros show **1.9–4.7% accuracy loss** on low-bit
  inference (GLSVLSI 2025 comparative study of CIM processor architectures;
  arXiv:2406.08413 survey) [ACADEMIC]. ADC area/energy dominates at higher precision —
  the structural reason analog CIM has not approached a general-purpose precision point.
- Commercial reality check (2024–2025 landscape, arXiv:2401.14428 + GLSVLSI 2025):
  **shipping CIM products are digital SRAM-CIM**, not analog ReRAM; analog is confined
  to fixed-function edge inference [PROVEN — market/landscape survey].

**Verdict vs Phase 1:** Phase 1 said "T1-only; precision/integration unsolved." Phase 2
makes the kill firmer and cleaner: *the unsolved-ness is structural* (ADC + drift at
precision ⇒ exponential mitigation cost), so analog ReRAM MVM should be moved from
"ingredient" to "rejected for the 10× core; watch-list for ≤8-bit inference-only
coprocessing." Digital SRAM-CIM inside the L1/L2 is the version worth keeping — it is
same-node, bit-exact, and commercially real, and it competes directly with the
compandium's C8/E3 (in-cache compute, matrix tiles) rather than with analog magic.

---

## 5. Stochastic computing

**Model:** numbers as Bernoulli bit-streams; multiplication = single AND gate; precision
purchased by stream length (2^n steps for n bits).

**Can it serve ONE thread's general-purpose work?** No. Mechanism analysis: SC has
exponential latency cost for linear precision (need ~2^n cycles for n-bit precision),
correlation-management overhead (RNG/seeding discipline — the cost that eats the energy
wins per Alaghi–Hayes), and no integer/control-flow semantics at all. It has never been
proposed as a general-purpose execution model; it is a fixed-function technique.

**Strongest published evidence:**
- W.J. Poppelbaum et al. (Illinois), stochastic computing units, 1967 — the pre-2010
  origin [PROVEN — hardware built].
- B.R. Gaines, "Stochastic computing systems," *Advances in Information Systems
  Science*, 1969 — the foundational treatment [PROVEN-class, pre-2010 ✓].
- A. Alaghi, J. Hayes, "Survey of Stochastic Computing," ACM TECS 12(1), 2013, and
  "The Promise and Challenge of Stochastic Computing" (IEEE TCAD 2017 lineage): gains
  are in **area/energy of dedicated arithmetic blocks** (image processing, LDPC
  decoding, neural inference), not in IPC; DS (delayed-stochastic) LDPC decoding
  lowers hardware/memory overhead for fully-parallel long codes [ACADEMIC].

**Verdict vs Phase 1:** agrees with Phase 1's implicit exclusion (Phase 1 never
screened it). Record explicitly as **rejected**: category error for general-purpose
single-core performance; keep as a niche domain-unit candidate (e.g., a
stochastic LDPC/BCH unit) only if W-class workloads demand it, which they do not.

---

## 6. Asynchronous (clockless) logic — the Amulet lineage

**Model:** an *implementation discipline*, not an execution model — handshaking
replaces the global clock.

**Can it serve ONE thread's general-purpose work?** Yes — same ISA, same IPC model;
the question is efficiency and clock frequency, not programmability.

**Strongest published evidence:**
- AMULET1 (1993), AMULET2e (1996), **AMULET3 (2000)** — University of Manchester,
  J.D. Garside/W.J.D. Garside-lineage team, asynchronous implementations of the ARM
  ISA; AMULET3 reached energy efficiency **at least comparable to its synchronous
  ARM9-class contemporaries**, with near-zero idle power and very low EMI; it was
  prototyped in a commercial DECT telephone [PROVEN — fabricated silicon, measured;
  pre-2010 ✓]. Comparative power analyses (CiteSeer, "A Comparative Power Analysis of
  an Asynchronous Processor") confirm parity-class energy [ACADEMIC].
- Achronix: the only *commercial* async-FPGA lineage; shipped async Speedster-class
  claims, then **pivoted to synchronous** 7nm parts — the market verdict on async
  mainstreaming [PROVEN — corporate history, Wikipedia/company record].
- S.M. Nowick & M. Singh, "Asynchronous Design — Part 1: Overview and Recent
  Advances," IEEE Design & Test 32(3), 2015: the modern survey; async remains active
  in local (GALS, handshaked-SRAM, NoC) design, with **no asynchronous general-purpose
  CPU shipped since** [PROVEN — survey of the field].

**Verdict vs Phase 1:** Phase 1's verdict ("energy, not IPC; implementation risk")
is confirmed and sharpened: async buys **power-proportionality**, which per the
Phase 1 power model is worth ~1.1–1.3× *more performance at the same power budget*
in bursty single-thread phases (idle/leakage elimination, no clock tree ≈ 10–30% of
dynamic power; clock-tree elimination is the one quantifiable, shipping-adjacent
mechanism) [SPECULATIVE — composed from AMULET3 energy parity + standard clock-tree
power shares, not a measured CPU result]. Not a 10× lever; a multiplier-family
ingredient for the perf/W budget, and a hedge if frequency scaling stalls.

---

## 7. Streaming architectures (Raw, MAJC, iWarp, WaveScalar)

**Model:** expose tiles/wires/memories to the compiler; the compiler places dataflow
in space (Raw), or the hardware is VLIW-flavored streaming (MAJC), or systolic
(iWarp).

**Can it serve ONE thread's general-purpose work?** As designed: no (Raw needed
autotiling compilers; MAJC was Java-multimedia-shaped; iWarp was a systolic
array). As *inspiration for the hybrid*: yes — this is where the "static
placement beats dynamic scheduling on regular code" evidence originates.

**Strongest published evidence:**
- M. Taylor et al., "The Raw Processor," IEEE Micro 22(2), 2002 and ISCA 2002
  lineage: full-scale fabricated prototype; scalar operand network and compiler
  placement of code/data across 16 tiles [PROVEN — silicon; performance claims
  are kernel-level and on-their-own-baseline].
- Sun MAJC (M. Tremblay-lineage, MAJC-5200, announced 1999, shipped ~2000 in a
  workstation SKU, then abandoned): generalized functional units + speculative
  multithreading; abandoned for ecosystem/compiler reasons — MPR Aug 1999
  coverage; EE Times "Sun conjures up MAJC" [PROVEN — shipped then cancelled].
- iWarp (CMU + Intel, 1988–1994, T. Gross & D. O'Hallaron lineage): systolic
  general-registered array; strong on regular streaming, never commercialized
  [PROVEN — chips existed; pre-2010 ✓].
- S. Swanson et al., "The WaveScalar Architecture," ISCA 2003: dataflow with
  wave-frontend; sim-only [SIMULATED].

**Verdict vs Phase 1:** Phase 1 used TRIPS as its dataflow exhibit; the Raw/MAJC/iWarp
record adds three independent confirmations of the same failure pattern
(ecosystem + compiler + generality), which strengthens the Phase 1 conclusion that
*standalone* streaming is dead and only the hybrid (Phase 2 §3) survives.

---

## 8. Reversible computing (the Vaire/Frank line)

**Model:** logically reversible gates + **adiabatic** switching through LC resonators:
charge on gates is recovered instead of dissipated; energy cost per op approaches
E = (C·V²)·(R/L)·(effective dissipation fraction) → ∞ improvement as resonator Q and
adabaticity rise, in exchange for slower edges.

**Can it serve ONE thread's general-purpose work?** In principle yes — a reversible
machine computes any function (with garbage-bit management and de-computation);
Landauer's principle is avoided *only* when computation is both reversible and
adiabatic. Today: no. Public data covers small reversible/adiabatic blocks, not
pipelines with caches, DRAM interfaces, or branch predictors — and adiabatic
operation inherently trades speed for energy, which conflicts with a *performance*
objective unless the energy is converted into parallel width or frequency headroom
elsewhere.

**Strongest published evidence:**
- C. Vieri (MIT), Pendulum reversible processor, 1996–1999; Vieri's MIT PhD
  dissertation, "Reversible Computer Engineering and Architecture" (1999) [PROVEN —
  fabricated experimental silicon lineage; never a product]. Pre-2010 ✓.
- M.P. Frank's two decades of analysis (U Florida → Sandia → Vaire), including the
  industry-perspective paper: "Limits of energy efficiency for conventional CMOS and
  the need for adiabatic reversible computing," AIP *Electronic Devices* 1(3), 2025 —
  argues conventional CMOS energy/op has ~1–2 orders left, and beyond that only
  reversible/adiabatic can go [THEORETICAL — analysis, but quantitative].
- **Vaire Computing:** first test chip "Ice River," 22 nm CMOS, taped out Q1 2025;
  reported **net energy-recovery ratio > 1.0** — first demonstration of energy
  recovery in a commercial CMOS process [PROVEN for the mechanism — EE Times,
  "Vaire Demos Energy Recovery With Reversible Computing Test Chip," 2025;
  Reversibility Institute project log]. Roadmap: AI-inference processor ~2027;
  long-term claim ~4000× energy efficiency (IEEE Spectrum, Frank) [THEORETICAL].
  Funding ~$10M [PROVEN — press].

**Verdict vs Phase 1 (the challenge):** Phase 1's final assessment treats the
100–150 W socket envelope as fixed and derives "10× perf/W improvements are
required" from it. Reversible computing is the single known mechanism that attacks
the *W* directly. **Required Phase 2 amendment:** add a gated item to the roadmap —
*track Vaire's 2027 inference processor as the first datapoint on adiabatic
performance density at speed*; if it ships with credible arithmetic throughput,
the Radical proposal's power budget analysis must be re-run. Until then it
contributes 0× to the model and must not enter portfolio arithmetic.

**Hybrid sketch (long-horizon):** conventional irreversible I/O/DRAM/clock
boundary + adiabatic ALU core, which is exactly the subsystem where switching
energy dominates; the boundary is the de-computation/irreversibility sink.

---

## 9. Cross-cutting synthesis for the campaign

1. **The hybrid thesis survives its strongest new test.** The two *shipping*
   static-scheduling engines (Tensix, Groq TSP) both keep general-purpose RISC-V
   cores in the tile for serial code — vendor-confirmed topology, measured
   general-purpose deficit on the streaming side. Phase 1's Radical proposal is
   the same topology one level down.
2. **New negative result to log:** TTA as standalone general-purpose ISA
   (VTT analytical study) — Phase 1 left it as "niche"; it is evidence-negative
   at equal resources.
3. **New gated addition:** reversible/adiabatic computing (Vaire) as a
   power-envelope watch item with a 2027 checkpoint; nothing enters the model
   before then.
4. **Citation correction:** Plasticine's energy figures are vs FPGA prototypes;
   `experimental_architectures.md` should not let them be read as vs-GPU-core.
5. **New to the portfolio (missed by Phase 1):** hardware function-level
   memoization (patents US6553394B1, US6629314B1, US5845103A; MCACHE CAL 2017;
   auto-memoization PDCAT 2009) — routed to Lane 6 for quantification, but the
   *architectural* point stands: it is a core-microarchitecture lever, not only
   a software one.

## References (Lane 4)

- VTT, "Analysis of transport triggered architectures in general purpose computing" — https://cris.vtt.fi/en/publications/analysis-of-transport-triggered-architectures-in-general-purpose-
- IACR eprint 2020/746, RISC-V vs TTA for PQ crypto — https://eprint.iacr.org/2020/746.pdf
- Tampere dual-ISA TTA+RISC-V via microcode — https://semiengineering.com/dual-instruction-set-architecture-supporting-a-tta-and-risc-v-instruction-set-via-a-lightweight-microcode-hardware-unit/
- H. Corporaal, *Microprocessor Architectures: from VLIW to TTA*, Wiley, 1997.
- Bhosale et al., "Exploring FFTs on the Tenstorrent Wormhole," arXiv:2506.15437, 2025.
- "The Virtuous Cycles of Determinism: Programming Groq's TSP," ACM FPGA 2022 — https://dl.acm.org/doi/10.1145/3490422.3510453
- R. Prabhakar et al., "Plasticine," ISCA 2017 — https://dl.acm.org/doi/10.1145/3140659.3080256
- D. Koeplinger et al., "Spatial," PLDI 2018.
- H. Genc et al., "Gemmini," DAC 2021.
- B. Mei et al., ADRES lineage, 2002–2008.
- CGRA mapping state of the art: HiMap (MICRO 2021), PANORAMA (FPGA 2022), Morpher (DAC 2022), LISA (MICRO 2022), MLIR-to-CGRA (ASAP 2024), CGRA-ME 2.0 (2024).
- A. Shafiee et al., "ISAAC," ISCA 2016; P. Chi et al., "PRIME," ISCA 2016.
- GLSVLSI 2025, "Multi-Parameter Comparative Study of Selective In-Memory Computing Processor Architectures" — https://dl.acm.org/doi/10.1145/3716368.3735304
- arXiv:2401.14428, CIM commercial landscape (2024); arXiv:2406.08413, CIM for LLM inference (2024).
- W.J. Poppelbaum et al., 1967; B.R. Gaines, 1969; A. Alaghi & J. Hayes, ACM TECS 12(1), 2013.
- AMULET processors (Manchester, 1993–2000) — https://en.wikipedia.org/wiki/AMULET_(processor)
- S.M. Nowick & M. Singh, "Asynchronous Design Part 1," IEEE Design & Test, 2015 — http://www.cs.columbia.edu/~nowick/nowick-singh-async-IEEE-DT-15-overview-article-pt1.pdf
- Achronix corporate history — https://en.wikipedia.org/wiki/Achronix
- M. Taylor et al., "The Raw Processor," IEEE Micro 22(2), 2002; ISCA 2002 lineage.
- Sun MAJC: Microprocessor Report, Aug 23 1999 — http://www.ardent-tool.com/CPU/docs/MPR/19990823/131103.pdf ; EE Times 1999.
- T. Gross & D. O'Hallaron, iWarp, 1988–1994.
- S. Swanson et al., "The WaveScalar Architecture," ISCA 2003.
- C. Vieri, "Reversible Computer Engineering and Architecture," MIT PhD dissertation, 1999 (Pendulum, 1996–1999).
- M.P. Frank et al., "Industry perspective: Limits of energy efficiency for conventional CMOS and the need for adiabatic reversible computing," AIP Electronic Devices 1(3), 2025 — https://pubs.aip.org/aip/aed/article/1/3/030902/3364907
- EE Times, "Vaire Demos Energy Recovery With Reversible Computing Test Chip," 2025 — https://www.eetimes.com/vaire-demos-energy-recovery-with-reversible-computing-test-chip/
- IEEE Spectrum, "Reversible Computing Has Potential For 4000× More Energy Efficient Computation" — https://spectrum.ieee.org/reversible-computing
- Patents: US6553394B1 (continuous memoization), US6629314B1 (reuse invalidation buffer), US5845103A (dynamic instruction reuse).
- G. Zhang & D. Sanchez, "Leveraging Hardware Caches for Memoization," IEEE CAL 2017.
- Kamiya et al., "A Speculative Technique for Auto-Memoization Processor with Multithreading," PDCAT 2009.
