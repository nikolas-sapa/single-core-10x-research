# d12-alt3 — Reconfigurable computing strictly single-core: CGRA follow-ups post-2015, soft-core-with-hard-FP, ADRES-class ISA extension, and the universal-instruction-fabric cost question

**Division:** d12-alt (Alternative computing), worker 3/6 (Phase 6 breakthrough hunt). **Date:** 2027-01-01.
**Mission slice:** CGRAs post-2015 with measured single-thread results; FPGA soft-core with hard floating
point (the Nios/Zynq measured numbers); CGRAs as instruction-set extensions (ADRES-class measured); and the
reconfigurable-fabric pricing question — what would a universal-instruction fabric cost in area/latency vs
the campaign's measured 5.46× composition.

**Inputs read (in this order):**
1. `AGENTS.md` (full) — evidence rules, tier discipline, single-core purity.
2. `FINDINGS_MAP.md` (full) — graded findings, the 5.46× composition anchor, ρ-cycle trap.
3. `phase4/NOVELTY_DB.md` (full) — exclusions list, D1/D3/D4 entries, co-processor precedents.
4. `phase5/NOVELTY_DB.md` §F12a (lines ~1960–2250) — the five-family alternative-computing ruling,
   especially the FPGA-overlay KILL (550 MHz overlay Fmax, PCIe 1–2 µs, 0.1–2.5 ms reconfiguration).
5. `phase6/NOVELTY_DB.md` (section index + Division 12 section in full) — merged wave-1 DB; confirms
   D12a-01..08 are the *merged* records of d12-alt1.
6. Sibling reports `phase6/d12-alt1.md` (full: FPGA datapath offload lane) and `phase6/d12-alt2.md`
   (full: PIM/CIM/analog/optical lane).
7. `phase2/lane4_novel_architectures.md` (grep-targeted) — the catalogued CGRA coverage: ADRES lineage
   2002–2008 ("2–5× on mapped kernels"), Plasticine/Gemmini, Morpher/LISA/MLIR-to-CGRA/CGRA-ME 2.0
   catalogued as *tools*, hybrid-sketch fallback. No measured post-2015 numbers recorded.
8. Repo-wide greps for `Nios`, `MicroBlaze`, `Kuon`, `Xtensa`, `soft-core`, `reconfigurable` — confirmed
   absent from every DB and compendium except a Blackfin/Xtensa zero-overhead-loop aside in
   `phase5/s3_elbrus.md` (front-end topic, unrelated).

**Method:** 24 web-search queries; 3 returned HTTP 429 and were retried after 45–60 s backoff (no
hammering, per house rules). Citation chains followed both directions: X-28 silicon paper → its 2026
citing survey → the 100 MHz-class CGRA silicon census; ADRES energy papers → CGRA survey (De Sutter
et al.) → FDRA → CG-OoO; Hameed ISCA'10 → CACM'11 version; PipeRench ISCA'99 → its Table 1 numbers.
Two claims could not be verified in primary sources and were DROPPED (see §4), not softened.

**Output:** this file only. No git. Entries STAGED for the phase-6 DB editor — do not merge from here.

---

## 0. Deconfliction — what is already catalogued (NOT re-logged) and what my lane adds

| Already catalogued | Where | My treatment |
|---|---|---|
| ADRES lineage 2002–2008, "2–5× on mapped kernels"; Plasticine; Morpher/LISA/MLIR-to-CGRA/CGRA-ME 2.0 as mapping *tools* | phase2/lane4_novel_architectures.md §3 | Not re-logged. I add: the **measured** post-2015 numbers (FDRA, Morpher's own tables, FP-CGRA-on-RISC-V, X-28 silicon), the **energy** half of ADRES's own measurements (43–71% savings vs 8-issue VLIW — perf band is actually the smaller half), and the **~400 MHz SoC clock class** that sets the ADRES serial deficit at ~10×, not the 4–8× of d12-alt1's eFPGA datapaths. |
| DiAG (ASPLOS 2021) 1.18× on general code; "graph-ILP is the binding question" | FINDINGS_MAP STRONG list; AGENTS.md | Anchored, not re-derived. It is the *measured* vs-OoO CGRA-class floor; my CG-OoO find (−7% vs OoO) is its independent second measurement — a REPLICATION-class confirmation, logged as such, not as a new mechanism. |
| DySER (coupled spatial datapath), Stanford Imagine, RAW's operand-network bottleneck | phase6/NOVELTY_DB.md D9H-1/D9H-2/D9H-3 | Not re-logged; they are the block-level spatial lineage. I cover the *instruction-level* reconfigurable-fabric lineage (PRISC/OneChip/REMARC/PipeRench), which appears **nowhere** in the repo (grep-verified). |
| FPGA-overlay KILL (T2/T3), coherent attach 355 ns, eFPGA 500–750 MHz, per-kernel offload wins (hash join, regex, sort boundary, compression), the co-processor consistency rule D12a-08 | phase5 f12a; phase6/d12-alt1.md | Respected. My soft-core findings (D12c-04) *strengthen* the kill's core mechanism with instruction-level measured numbers; my fabric-pricing entry (D12c-05) answers a question d12-alt1 deliberately left open (it priced custom datapaths, not a universal-instruction fabric). All my entries adopt D12a-08's consistency rule. |
| UPMEM/HBM-PIM/CIM/optical measured-unit behavior | phase6/d12-alt2.md | Zero overlap (they explicitly did not touch CGRA/soft-core/fabric-pricing). |
| AMX/SME tiles, AMU, HBM-PIM, MIMDRAM as catalogued core-attached co-processors | phase4 DB; phase5 f12a | Cited only for the consistency rule; no new claims. |
| Value prediction, VLIW/EPIC, TTA-standalone exclusions | phase4 DB | respected; note ADRES is not "VLIW/EPIC" (it morphs), so re-opening the ISA-extension slice is legitimate, and I bound it honestly. |

**Lane cleanliness:** nothing in any DB, compendium, or phase report records (a) post-2015 measured
CGRA numbers with baseline provenance, (b) soft-core hard-FP measured constants, (c) the Kuon–Rose
FPGA/ASIC gap, (d) the CG-OoO head-to-head, (e) the PipeRench/RFU lineage, or (f) a priced answer to
the universal-instruction-fabric question. All six are this report.

---

## 1. Findings

### F1 — CG-OoO: the honest head-to-head of coarse-grain spatial scheduling vs an OoO core on SPEC — performance 7% LOWER, 1.9× better EDP [SIMULATED]

**Mechanism.** CG-OoO (Mohammadi, Aamodt, Dally; arXiv:1606.01607, 2016; ACM TACO Dec 2017,
doi:10.1145/3151034) executes code in coarse-grain blocks (avg 5 ops for SPECint, 17 for SPECfp) with
compiler-assisted spatial scheduling inside blocks and dynamic OoO dispatch across them — i.e., the
strongest published form of "give the single core coarse-grain reconfigurable/scheduled execution."

**The number that matters:** at iso-conditions on SPEC CPU2006, CG-OoO's harmonic-mean performance is
**7% below the OoO baseline**; its win is energy: it closes 64% of the in-order↔OoO energy gap at OoO
performance, i.e., **1.9× better on 1/EDP**. The mechanism that earns the energy win (batched coarse-
grain scheduling) buys nothing for a single thread's wall-clock on general code.

- **Evidence class:** [SIMULATED] — architectural simulation, not silicon; quote it as the honest
  simulated head-to-head, not a measurement.
- **Novelty vs DBs:** absent from every DB. This is the campaign's missing *second* measurement of the
  DiAG conclusion: DiAG (ASPLOS'21, measured silicon-ish, mapping solved in hardware) got ≈1.18× on
  general code; CG-OoO (simulated, scheduling morphed into the core itself) got ≈0.93×. Two independent
  architectures, one conclusion: **coarse-grain spatial scheduling does not beat a modern OoO core's
  wall-clock on general code; its entire return is energy.** The FINDINGS_MAP reframing ("the binding
  question is graph-ILP beyond OoO, i.e., algorithms") is thereby replicated from a second direction.
- **Single-core applicability:** fully compliant — it *is* a single-core proposal; no multicore escape.
- **Potential gain (honest band):** 0.93× on general code (T2/T3: negative); up to ~1.9× on
  energy-limited operation (not wall-clock — do not book as time).
- **Implementation cost:** full core redesign (block scheduler + scheduler OoO fabric); enormous — and
  the return is energy, which the campaign's 10× question does not price.
- **Cheapest falsifier:** none needed beyond this — but it slots into the E3.0/E3.1 falsifier design:
  when measuring graph-ILP beyond OoO, CG-OoO is the *expected-null* reference point; any compiler-side
  spatial mapping claiming >1.1× on general code must explain what it has that CG-OoO (scheduling in
  hardware) and DiAG (mapping in hardware) both lacked.

### F2 — The post-2015 measured CGRA census: every published single-thread win is vs in-order/VLIW/DSP baselines; none vs a modern OoO core [MEASURED, in-paper, baseline-sensitive]

**Mechanism.** CGRAs win by II=1 pipelining of regular loops — lane count, not clock (d12-alt1's
governing law). The question the mission asks is what is *measured* post-2015, and against what
baseline. The census:

- **FDRA** (ACM TRETS 2023, doi:10.1145/3614224): non-ML kernels, **1.79–2.53× vs a VLIW core**; 1.46×
  on task-level parallelism for a 5×5 array. [MEASURED, in-paper]
- **Morpher** (DAC 2022 / arXiv:2309.06127, edge CGRA at 100 MHz fabric clock, 50 MB/s host transfer):
  headline **25.28× on CONV** is vs the **unoptimized base** single-core host implementation; the same
  paper's **GEMM-U-C number is 3.54× vs the optimized host baseline**. The ratio collapses ~7× under
  baseline optimization — a textbook instance of d12-alt1's FPGA-flavored ρ-variant (stale-baseline
  inflation). [MEASURED, both numbers, in-paper]
- **FP-CGRA DSP accelerator** (J. Signal Processing Systems 2020, doi:10.1007/s11265-020-01630-2):
  max **4.61× — vs a DSP-optimized ultra-low-power RISC-V** (i.e., a core class ~10× weaker than a
  laptop core). [MEASURED, in-paper]
- **MLIR control-flow-on-CGRA framework** (2024): 2.1× — **vs other CGRA compilation toolflows**, not
  vs any CPU. [MEASURED, compiler-level]
- **X-28** (Smets et al., IEEE Solid-State Circuits Letters 2020, 28 nm silicon, imec/KU Leuven — the
  ADRES-descended silicon continuation): peak **584.9 GOPS/W** on a 103-tap FIR, **2.9× vs
  state-of-the-art 2-D CGRAs** — an *energy-efficiency* record; real-time 512-point FFT and 5×5 conv
  demonstrated on silicon. [MEASURED on fabricated silicon] No absolute-vs-CPU speedup is claimed
  anywhere in the paper; the CGRA silicon class runs ~100–400 MHz.

**Why this matters:** phase2/lane4 recorded the ADRES band "2–5×" without baseline provenance and the
tool lineage without performance numbers. The census shows the *post-2015* literature moved to
edge/energy targets and **never re-ran the vs-OoO comparison** — because DiAG and CG-OoO already
answered it. The honest vs-modern-OoO band on general code is **≤1.2×, centered on 1.0×** (DiAG 1.18×
is the optimistic anchor; CG-OoO 0.93× the pessimistic one).

- **Novelty:** the census + the baseline-provenance column are new; individual papers are not
  "discoveries" but their *conjunction* (nobody beat OoO and nobody tried since 2021) is the finding.
- **Single-core applicability:** compliant — all cited results are single-thread host + array.
- **Potential gain (honest band):** T1 mapped-loop segments vs a VLIW-class in-order baseline: 1.5–5×;
  vs a 5 GHz OoO core: **1.0–1.2× on general code, ~2–5× on highly regular loop segments** (de-rate
  further for the fabric clock deficit, F5/F6). T2/T3: no portfolio value beyond what software batch/
  layout already delivers (saturation law: same-bottleneck, max()).
- **Implementation cost:** full toolchain (mapping is NP-hard; Morpher/LISA-class stacks are
  person-years) + fabric area; the campaign already prices DiAG's mapping machinery as the cautionary
  spend.
- **Cheapest falsifier:** paper-level (1 day): tabulate every post-2015 CGRA result's CPU baseline
  clock/IPC class against d12-alt1's D12a-02-style provenance rule; prediction — **no entry in the
  table has a ≥4.5 GHz OoO baseline**. If one exists and shows >1.3×, this entry dies.

### F3 — ADRES-class as ISA extension, measured: 2–5× exists only vs the core's *own VLIW mode*; silicon class ~400 MHz; morphing is the only zero-reconfiguration ISA-extension design that survives T2 phase changes [MEASURED + ACADEMIC]

**Mechanism.** ADRES (Mei et al. 2002–2008): one fabric, two modes — VLIW mode (the core, in-order,
multi-issue) and CGA mode (the same functional units re-wired as a loop-mapped spatial array). The
ISA-extension promise: *no* reconfiguration latency (context words indexed by the loop PC, not
re-synthesized), which is exactly what kills overlay-class fabrics for T2 (f12a's 0.1–2.5 ms swap).

**The measured numbers:**
- CGA mode on mapped loops: **2–5× vs the same chip's VLIW mode** (catalogued in phase2/lane4 without
  provenance; re-verified against the primary lineage). The *energy* measurements are stronger and were
  never catalogued: **43–71% energy savings vs an 8-issue VLIW** on the 4×2×4 array; interconnect
  optimization −40% total core energy; architecture enhancements +60–70% perf at −50% energy.
  [MEASURED, in-paper, vs in-order VLIW]
- **CRISP** (imec, "Coarse-Grained Reconfigurable Instruction Set Processor" lineage): **~2.5×
  average speedup vs a RISC processor** on multimedia applications at +18% energy; the image-stream
  variant's 83× is vs 2006-era DSPs (in-order, weak baseline — do not quote). [MEASURED, in-paper]
- **Silicon clock class:** ADRES-descended SoC implementations run **~400 MHz class** — vs a 4–5 GHz
  OoO core that is a **~10× serial-clock deficit**, worse than d12-alt1's eFPGA datapath number (4–8×)
  because ADRES carries the VLIW core + configuration memory on the same constrained clock domain.
  [ACADEMIC, class-level; the X-28 "4.75 GHz" figure circulating informally could not be verified in a
  primary source and is DROPPED]
- **Coverage bound:** the 2–5× applies to *mapped* loops only; CG-OoO (F1) and DiAG bound what the
  morphing idea yields on everything else.

- **Novelty:** phase2/lane4 has the mechanism; the DB lacks the energy measurements, the CRISP 2.5×
  anchor, the ~400 MHz clock class, and the following ruling: **ADRES-class is the only ISA-extension
  CGRA design whose reconfiguration cost is zero, and its honest vs-OoO gain on a suite is ~1.0–1.2×** —
  the ISA-extension slice of reconfigurable computing is therefore *bounded* by two independent lines.
- **Single-core applicability:** fully compliant; the fabric serves the single instruction stream by
  construction (this is the D12a-08-consistent shape at its purest).
- **Potential gain (honest band):** T1 mapped-loop segments: 2–5× vs *in-order* cores, ~1–2× vs
  modern OoO on the segment (clock deficit eats most of it); T2 suite: ~1.0–1.2× (DiAG/CG-OoO bound);
  T3: KILL (needs recompilation for the custom ISA).
- **Implementation cost:** moderate-high — fabric + config memory (~2× core area class, per the
  pricing model F6) + NP-hard mapper in the toolchain.
- **Cheapest falsifier:** the E3.0/E3.1 census already designed by the campaign: measure what fraction
  of real-program cycles lie in *mappable* regular loops (ADRES's own coverage studies claim high
  coverage for DSP, low for integer code) × the 1–2× per-segment gain — if the product is <1.15×, the
  ISA-extension lane is closed permanently. Half a day on the existing Polygeist harness.

### F4 — Soft-core with hard FP (Nios II / MicroBlaze on fabric): per-op 12× over its own software emulation, but 50–100× below a modern hard core; hard-FP DSPs on fabric are a different animal [MEASURED, vendor + academic]

**Mechanism under test:** the fabric's *strongest* general-instruction configuration — a mature soft
core (Nios II/f, MicroBlaze) with the fabric's floating-point resources (DSP slices / FPU custom
instruction) — as a single-thread execution device. This is the sharpest probe of "can the fabric
execute instructions?" because it is the configuration the fabric industry itself optimized hardest.

**The measured numbers:**
- Integer IPC: Nios II/f **~0.9–1.16 DMIPS/MHz**, MicroBlaze **~0.92–1.19 DMIPS/MHz** [VENDOR
  datasheets]. At fabric clocks (500–750 MHz, d12-alt1 D12a-07) that is **~450–900 DMIPS absolute**,
  vs a modern 4–5 GHz OoO core at ~40k+ DMIPS class → **50–100× deficit on general code**, compounding
  d12-alt1's 4–8× clock deficit with a ~5–10× IPC deficit (1–2-wide in-order vs 6-wide OoO).
- Floating point: Nios II FP add/multiply in software emulation cost **165/117 cycles**; with the FPU
  custom instruction **14/16 cycles** — a ~12× per-op speedup [MEASURED, vendor + academic course
  materials]. Absolute soft-core FP throughput remains ~2–3 orders below a hard core; double precision
  is software-only in standard configurations [VENDOR].
- Energy: MicroBlaze-with-FPU ≈ **6 MFLOPS/W vs Zynq's hard Cortex-A9+NEON ≈ 55 MFLOPS/W** — the hard
  FPU is ~9× more energy-efficient, on the same die, next to the same fabric
  (arXiv:2011.04983 benchmarking study). [MEASURED, independent study]
- Absolute double-precision MFLOPS for these soft cores: **not published anywhere I could verify** —
  stated as an honest gap rather than estimated.

**The verdict this lane delivers:** "soft core with hard FP" is a *measured confirmation* of the kill's
mechanism at instruction level: the fabric can be taught FP ops cheaply (12×/op) but cannot be taught
to be a core (50–100× on general code). Meanwhile hard-FP *DSP arrays* on the fabric (DSP48 blocks at
500–750 MHz, hundreds of lanes) are a custom-datapath device — that animal belongs to d12-alt1's lane
and is already priced there; it is not an instruction-execution device.

- **Novelty:** the Nios/MicroBlaze constants appear nowhere in the repo (grep-verified); f12a used the
  SNAPEA 550 MHz overlay number only.
- **Single-core applicability:** compliant and *the* purest single-thread configuration of the fabric.
- **Potential gain (honest band):** 1.0× and below for general code (negative); the entry's value is
  as a **priced negative**: no soft-core configuration, including hard-FP custom instructions, comes
  within an order of magnitude of the host core.
- **Cheapest falsifier:** none needed — vendor datasheets + the 165→14-cycle table are the evidence;
  the falsifiable claim is the *composed* pricing (F6), not these constants.

### F5 — The universal-instruction fabric, priced: no configuration dominates the free 5.46× software composition [MODEL from MEASURED constants]

**The question (mission item 4):** a reconfigurable fabric that behaves like a *universal instruction
set* — able to take any hot instruction stream the way software takes any instruction stream — what
does it cost in area and latency, compared against the campaign's measured 5.46× composition
(layout × SIMD × batch, free on existing silicon)?

**Constants (all measured above or already in the DB):**
1. Fabric-logic overhead vs hardwired: **20–35× area, 3.4× delay, 14× dynamic power** for LUT-based
   logic vs ASIC standard cells (Kuon & Rose, "Measuring the Gap Between FPGAs and ASICs," FPGA 2006 /
   IEEE TCAD 2007; hard blocks reduce the *area* gap to ~4.7× best case, delay unaffected).
   [MEASURED, 90 nm, the standard citation]
2. eFPGA fabric density/clock: **~0.4 mm² per 1K LUT at 16 nm** (Flex Logix EFLX-2.5K = 1.0 mm²;
   EFLX-100 = 0.05 mm²; 7 nm ~0.2 mm²/tile), 500–750 MHz production silicon (d12-alt1 D12a-07).
   [MEASURED, vendor]
3. Fabric-as-instruction-executor deficit: **50–100×** on general code (F4), of which 4–10× is clock
   (F3/F4/D12a-07) and the rest is IPC (1–2-wide in-order vs 6-wide OoO).
4. Reconfiguration latency: 0.1–2.5 ms per context swap for LUT-fabric-class reconfiguration (f12a);
   zero only for ADRES-style static morphing (F3) — which forfeits generality (compile-time mapping).
5. On-fabric storage: BRAM/eSRAM tens-of-MB class at 2–20 mm² fabric area; the campaign's measured
   composition lives on a **2 GB** working set (batch at ~110 ns/hop, 14.8×) — two orders above what
   fabric-resident storage can hold at any acceptable area.

**The pricing (arithmetic, no simulation):**
- **Universal** (fabric takes arbitrary code): 50–100× slower general instructions × 3–40× area
  (100K+ LUTs to reach core-class instruction throughput × 0.4 mm²/KLUT) — the fabric path to the
  5.46× composition starts **two orders of magnitude in the hole** on the very instructions it must
  execute to *set up* the composition (layout passes, batch loops' control). Dead by arithmetic.
- **ADRES-class extension** (universal only for mapped loops): ~2× area, zero reconfiguration latency,
  1–2× honest per-segment vs OoO (F3) — cannot reach 5.46× on any suite (F1/F2 bound). Dead by bound.
- **Custom datapath** (not universal — per-kernel): the only configuration with measured >5× wins, and
  those are d12-alt1's entries (hash join ≤11.3× unaudited, regex 8–75×, sort 6.7× keyed). This
  confirms the sharp dichotomy: **every measured fabric win is a custom datapath; every measured
  universal-instruction configuration loses.** There is no measured middle.
- **Latency structure of the break-even:** with the fabric clock deficit δ≈8 and fabric lane
  throughput equal to a core lane, Amdahl with serial residue s gives speedup ≤ 1/(s·δ) as lanes → ∞:
  s = 1% → cap 12.5×; s = 5% → 2.2×; s = 10% → 1.25×. **Reaching 5.46× requires serial residue ≤ ~4%**
  *and* the parallel part mapped to ≥~30 effective lanes — i.e., exactly the regular-loop kernels
  F2/F3 measured, and exactly not the composition's own control flow. The 5.46× software composition
  has no serial residue at all in the fabric sense: it is the same single instruction stream running
  on a 5 GHz core. The fabric must *beat free software that is already 5.46×*, starting 4–8× behind
  on clock — possible only for kernels with >40-lane regular parallelism that the 5.46× composition
  cannot also absorb (the saturation law says the batch/SIMD levers already took them).

- **Evidence class:** [MODEL] — assembled from MEASURED constants (1, 2, 4 vendor/published), the
  MEASURED deficits (3, 5 campaign + literature), and two lines of arithmetic. The model's falsifiable
  content is the s·δ Amdahl cap, which is exact given the constants.
- **Novelty:** nobody in the campaign priced the fabric alternative to a composed software win; f12a
  killed overlays on clock, d12-alt1 priced custom datapaths; the *universal* case was left implicit
  and is now explicitly closed.
- **Single-core applicability:** the model is single-thread by construction — the fabric serves one
  instruction stream; no multicore escape assumed anywhere. **Purity flag:** the one configuration
  with measured wins (custom datapath) is in-bounds only under the D12a-08 consistency rule (same
  terms as AMX/SME/AMU), and every such win is T1, Amdahl-limited, unshipped.
- **Potential gain (honest band):** universal-instruction fabric: **1.0× or worse on any suite**
  (negative, priced); per-kernel custom datapath: as d12-alt1, T1 only.
- **Implementation cost:** 20–400 mm² fabric-class area (config-dependent), full toolchain, and a
  fabrication path that no CPU vendor has shipped.
- **Cheapest falsifier:** the arithmetic itself — one page: if any reader disputes a constant, the
  cap 1/(s·δ) moves linearly in δ; to overturn the verdict a fabric would need δ < 2 (i.e., ≥2.5 GHz
  fabric logic at <2× core area), which Kuon–Rose's 3.4× delay gap plus 20 years of eFPGA shipping
  data (500–750 MHz) preclude. One afternoon of literature re-check; no hardware.

### F6 — The RFU lineage (PRISC '94 / OneChip / REMARC '98 / PipeRench '99): the universal-instruction fabric with free reconfiguration was built and measured 25+ years ago — 2–11.75× vs a weak-core baseline, then died with the baseline [ACADEMIC, historically measured]

**Mechanism.** A Reconfigurable Functional Unit *inside the pipeline* (PRISC, Razdan & Smith, Harvard
1994: programmable fabric as pipeline FU; OneChip, MIT 1998; REMARC, Stanford 1998: 64 small
reconfigurable units coupled to a RISC core) or a *virtually reconfigurable* streaming fabric (PipeRench,
Goldstein et al., CMU ISCA 1999: pipeline reconfiguration with **single-cycle context virtualization**
— reconfiguration latency engineered to zero *before* ADRES made it free).

**The measured numbers:** PipeRench, 100 MHz, 128-bit, 53 stripes, on a 33 MHz PCI bus, vs a
**330 MHz UltraSPARC-II**: JPEG kernels **2.02–11.75×** (Table 1, ISCA'99); PGP and streaming-media
kernels in the same band. [MEASURED, in-paper — on 1999 silicon and a 1999 bus]

**Why it died and what it teaches:** the fabric executed *some* instruction streams well and paid for
context setup everywhere else; the wins were vs a weak (in-order-era, 10× slower) core over a slow bus;
as cores got faster the deficit grew to today's 50–100× (F4) and the lineage vanished from the
mainstream. **The modern re-derivation (2024–26 CGRA wave, F2) repeats the identical pattern:** wins
quoted vs in-order/edge cores, silence vs OoO. This is the third independent time the same boundary
was measured (1999, 2008 ADRES, 2021 DiAG/CG-OoO) — the campaign should treat "reconfigurable fabric
beats OoO on general code" as a **thrice-refuted hypothesis**.

- **Novelty:** grep-verified absent from the repo (d9-hist1 covered DySER/Imagine/RAW — block-level
  spatial; PRISC/PipeRench are instruction-level and pre-date those). Exactly the abandoned-project
  lane the methodology asks for.
- **Single-core applicability:** fully compliant — every one of these was a single-thread design.
- **Potential gain (honest band):** historical ceiling 2–12× vs contemporary *in-order* cores;
  normalized to a modern OoO core: ~1.0× and below. No modern claim.
- **Cheapest falsifier:** none needed — this entry is a bound, like d12-alt2's D12b-06: any new
  "fabric-as-instruction-set" proposal must explain why it beats three measured refutations
  (PipeRench '99, CG-OoO '16/'17, DiAG '21).

### F7 — Hameed et al. (ISCA 2010 / CACM 2011): the measured upper bound of ISA-extension custom datapaths — 6–14× per kernel vs a simple in-order core, +1.6–2.4× from algorithm-specific "magic" instructions, 6.9–27× energy — with the baseline caveat that caps it [MEASURED (RTL), baseline-sensitive]

**Mechanism.** The definitive "understanding sources of inefficiency in general-purpose chips" study
(Hameed, Qadeer, Wachs, Azizi, Solomatnikov, Lee, Horowitz, Kozyrakis — Stanford/UCSC): replace
general-purpose execution of fixed kernels with *custom function units* (CFUs), measured per sub-
algorithm of H.264: IME 16-way SIMD datapath **10×**, FME 18-way **14×**, Intra/DCT/Quant 8-way **6×**;
operation fusion adds 1.6–2.4×; energy-efficiency gains **6.9–27×**.

- **Why it matters here:** this is the measured ceiling for *instruction-set-extension* fabrics — what
  a fabric gains when it is allowed to be algorithm-specific (the "magic instruction" limit), on
  regular kernels, executed from one thread. It is the positive counterweight inside the same paper
  that catalogs the general-purpose core's inefficiencies.
- **Baseline caveat (the cap):** the baseline is a **simple in-order core**, not a modern OoO core.
  Against a 6-wide 5 GHz OoO that already issues SIMD, the per-kernel speedups shrink roughly by the
  core-class ratio — the honest modern band is **~2–5× on the same regular kernels**, landing exactly
  on d12-alt1's hash-join/regex numbers. Consistent, not contradictory: the fabric's win is lane count
  on regular work, at every point in the 35-year record.
- **Evidence class:** [ACADEMIC, RTL-based measurement, in-paper] — not silicon; label honestly.
- **Single-core applicability:** compliant — CFUs invoked from one thread; judged under the D12a-08
  consistency rule (same terms as AMX/SME).
- **Potential gain (honest band):** 2–5× per regular kernel vs a modern OoO core (T1); ~1.0× on
  general code (CFUs exist only for mapped kernels); Amdahl-limited in any suite.
- **Cheapest falsifier:** covered by F2's falsifier (the baseline-provenance table) — this entry rides
  the same check.

---

## 2. Synthesis — the mission questions answered

1. **CGRA follow-ups post-2015, measured single-thread:** the field's measured wins are 1.5–5× and
   exclusively vs in-order/VLIW/DSP/edge baselines (F2); the two honest vs-OoO data points in the
   entire record are DiAG (1.18×) and CG-OoO (0.93×) — which agree with each other and against the
   field's marketing. **Mostly negative, as the mission predicted.**
2. **FPGA soft-core with hard FP:** measured constants say 50–100× deficit on general code, ~12×/op
   on FP vs its own software emulation, ~9× energy deficit vs the hard FPU beside it (F4). The soft
   core is the fabric's best *instruction* executor and it is not close.
3. **ADRES-class as instruction-set extension:** the measured band (2–5×) is real but its baseline is
   the core's own VLIW mode; silicon runs ~400 MHz class (~10× clock deficit); morphing solves the
   reconfiguration wall (the one genuinely valuable mechanism in this lane) and still bounds a suite
   at ~1.0–1.2× (F3). The ISA-extension slice is bounded by two independent lines.
4. **The universal-instruction fabric vs the 5.46× composition:** priced and closed (F5). Every
   measured fabric win in 35 years is a custom datapath; every universal-instruction configuration
   loses by 1–2 orders; the s·δ Amdahl cap means the fabric cannot even *defend* the 5.46× the
   software composition already gets for free, let alone beat it. The only live remnant is
   d12-alt1's custom-datapath T1 lane under the D12a-08 rule.

**Boundary conditions worth carrying into the DB (from F2/F5):** the fabric hypothesis revives only
where ALL of: (a) kernel is a regular II=1 loop with ≥30 lanes; (b) serial residue < 4%; (c) working
set fits on-fabric storage (tens of MB); (d) the comparison baseline is a *modern* core at matched
compiler effort. Four conditions, every one of which the campaign's own kernels meet only partially —
and the record shows that when any condition fails, the fabric's measured answer is ≤1.3× or negative.

**Durable export beyond the entries:** d12-alt1's governing law ("the fabric wins on parallel lane
count, loses on clock, and the win survives exactly as far as the workload is regular") is now
**independently replicated across four decades and three architectures** (PipeRench 1999, ADRES
2002–2008, CG-OoO 2016, Morpher/FDRA/X-28 2020–2023) — the single most robust negative constraint in
the alternative-computing division, worth a cross-reference in the D7 composition section next to
d12-alt2's OLTPim cross-ref.

---

## 3. Staged NOVELTY_DB entries (do not merge from this file)

| # | Entry | Tier | Label | One-line |
|---|---|---|---|---|
| D12c-01 | CG-OoO (TACO 2017): coarse-grain spatial scheduling vs OoO on SPEC = 0.93× perf, 1.9× 1/EDP | negative (perf) / T1 (energy) | SIMULATED | the honest second measurement of the DiAG conclusion; coarse-grain scheduling buys energy, never wall-clock, on general code |
| D12c-02 | Post-2015 CGRA census: all measured single-thread wins vs in-order/VLIW/DSP baselines (FDRA 1.79–2.53× vs VLIW; Morpher 3.54× opt-GEMM, 25× vs unoptimized; FP-CGRA 4.61× vs edge RISC-V; X-28 = energy record only) | census / negative | MEASURED (in-paper, baseline-sensitive) | no post-2015 CGRA result faces a ≥4.5 GHz OoO baseline; Morpher's 25×→3.54× collapse is the stale-baseline ρ-variant measured |
| D12c-03 | ADRES-class ISA extension measured: CGA mode 2–5× vs *own VLIW mode*, 43–71% energy savings vs 8-issue VLIW; CRISP 2.5× vs RISC; silicon ~400 MHz class → ~10× clock deficit; morphing = the only zero-reconfig ISA-extension design | T1 segment / T2 bounded | MEASURED + ACADEMIC | honest suite-level vs-OoO gain ~1.0–1.2× (DiAG/CG-OoO bound); T3 KILL (custom ISA) |
| D12c-04 | Soft-core hard-FP constants: Nios II/f 0.9–1.16, MicroBlaze 0.92–1.19 DMIPS/MHz → 50–100× general-code deficit at fabric clocks; FP add/mult 165/117 → 14/16 cycles with FPU custom instruction (~12×/op); MicroBlaze-FPU 6 vs hard A9 55 MFLOPS/W | negative (priced) | MEASURED (vendor + academic) | the fabric's best instruction executor is ~2 orders below the host core; hard-FP DSP arrays are custom datapaths (d12-alt1's lane), not instruction devices |
| D12c-05 | Universal-instruction fabric priced vs the 5.46× composition: Kuon–Rose 20–35× area / 3.4× delay / 14× power; eFPGA ~0.4 mm²/KLUT, 500–750 MHz; s·δ Amdahl cap (δ≈8): s=1% → 12.5×, 5% → 2.2×, 10% → 1.25×; 5.46× needs s ≤ ~4% + ≥30 lanes + on-fabric storage | negative (pricing) | MODEL (from MEASURED constants) | every measured fabric win is a custom datapath; every universal-instruction configuration loses by 1–2 orders; no configuration dominates the free software composition |
| D12c-06 | RFU lineage (PRISC '94, OneChip, REMARC '98, PipeRench '99): pipeline-internal reconfigurable fabric with single-cycle context virtualization, measured 2.02–11.75× (JPEG/PGP) vs 330 MHz UltraSPARC-II | historical bound | ACADEMIC (historically MEASURED) | the universal-fabric-with-free-reconfig idea is 25+ years old; thrice-refuted hypothesis now (PipeRench, CG-OoO, DiAG) |
| D12c-07 | Hameed ISCA'10/CACM'11 CFU ceiling: 6–14× per H.264 sub-kernel vs simple in-order core, +1.6–2.4× "magic" fusion, 6.9–27× energy | T1 (magic-instruction limit) | ACADEMIC (RTL-measured) | the measured upper bound of algorithm-specific ISA extension; modern re-baselined band ~2–5× per regular kernel — same numbers as d12-alt1's offload lane |
| D12c-08 | Four-decade replication of the lane-count law (cross-ref D12a/D7) | cross-ref | MEASURED | "fabric wins on lane count, loses on clock, survives only as far as the workload is regular" now replicated 1999→2023 across PipeRench/ADRES/CG-OoO/Morpher-FDRA-X-28 |

## 4. Dropped threads (per rules)

- **"X-28 at 4.75 GHz"** — circulated informally (my own prior recollection included it); could not be
  verified in any primary source after two targeted searches (Xplore abstract, TU/e research portal,
  citing surveys — all silent on absolute frequency, one citing paper places the silicon class at
  ~100 MHz targets). Dropped; X-28 is booked only for its verifiable 584.9 GOPS/W silicon measurement.
- **"4× vs general-purpose CPU at 1.6× area overhead"** (surfaced mid-sweep, secondhand, no
  attributable primary source found) — insufficient provenance; dropped rather than half-claimed.
- **Absolute double-precision MFLOPS for Nios II/MicroBlaze with FPU** — not published in any source
  reached; stated as an honest gap in F4 rather than estimated.
- **CRISP's 83× image-pipeline figure** — vs 2006-era DSPs (in-order, weak baseline); the 2.5× vs RISC
  figure is the only quotable one. The 83× is recorded here only so a future auditor knows it exists.
- **CGRA-ML / CGRA4ML speedups** — ML-workload-focused (out of the campaign's non-ML scope; the
  10×-vs-Raspberry-Pi figure is a weak-baseline edge result of the same shape as F2's census); not
  logged as a mechanism.
- **REMARC/OneChip detailed numbers** — PipeRench is the best-documented member; the others cited for
  lineage only, no numbers claimed.

## 5. Search log (24 queries; 3 × HTTP 429, retried after 45–60 s backoff)

1. X-28 CGRA 28nm measured speedup → 13×-vs-FPGA-class claim + open-hardware CGRA lead
2. X-28 "data forwarding" results → 584.9 GOPS/W, 2.9× vs SOTA 2D CGRAs (F2)
3. ADRES measured speedup/energy 2002–2008 → 43–71% energy savings vs 8-issue VLIW (F3)
4. CGRA post-2015 vs processor baselines → Morpher-vs-CGRA-ME toolflow lead
5. Morpher DAC 2022 measured → 25.28× vs unoptimized base / 3.54× vs optimized GEMM (F2)
6. [429] X-28 frequency → backoff 45 s
7. X-28 frequency retry → unresolvable → DROPPED
8. X-28 abstract verification → confirms energy-efficiency framing, no absolute-vs-CPU claim
9. Nios II / MicroBlaze FP vs Zynq hard FPU → 6 vs 55 MFLOPS/W (F4)
10. Soft-core DMIPS/MHz → 0.9–1.16 / 0.92–1.19 (F4)
11. Nios II FPU custom instruction → 165/117 → 14/16 cycles (F4)
12. CRISP measured → 2.5× vs RISC; 83× vs DSPs (dropped) (F3)
13. CGRA4ML 2025 → 10× vs Raspberry Pi (dropped, weak baseline); FDRA 1.79–2.53× vs VLIW lead (F2)
14. [429] CGRA control flow 2020–24 → backoff 50 s
15. CGRA control-flow retry → MLIR framework 2.1× (toolflow baseline); FP-CGRA 4.61× (F2)
16. "4× vs CPU, 1.6× area" chase → unattributable → DROPPED
17. Xtensa TIE measured → 40–300× vs base ISA on DSP kernels; Hameed/CACM anchor surfaced (F7)
18. Kuon & Rose gap → 20–35× area / 3.4× delay / 14× dynamic power (F5)
19. CGRA vs OoO head-to-head → CG-OoO: −7% perf, 1.9× EDP⁻¹ (F1)
20. CG-OoO verification → Mohammadi/Aamodt/Dally, TACO 2017, SPEC CPU2006, 64% energy-gap closure (F1)
21. eFPGA area constants → EFLX-2.5K 1.0 mm² @16nm; ~0.2 mm²/tile @7nm; Speedcore <10K–1M LUTs (F5)
22. imec 4.75 GHz check → unverifiable → DROPPED; ADRES SoC ~400 MHz class confirmed
23. Hameed ISCA 2010 numbers → IME 10×, FME 14×, Intra/DCT/Quant 6×, fusion 1.6–2.4× (F7)
24. PipeRench ISCA'99 → 2.02–11.75× vs 330 MHz UltraSPARC-II, 100 MHz 53-stripe fabric (F6)

## 6. TOP-3

1. **D12c-01 + D12c-02 — the vs-OoO question is now closed by two independent measurements:** CG-OoO
   (coarse-grain scheduling morphed into the core itself: 0.93× on SPEC) and DiAG (mapping solved in
   hardware: 1.18×) bracket the honest CGRA-on-general-code outcome at ≤1.2×, while the entire
   post-2015 measured CGRA literature quotes speedups only against in-order/VLIW/DSP/edge baselines —
   Morpher's own 25×→3.54× collapse under baseline optimization is the stale-baseline trap measured
   inside a single paper. The campaign's algorithm-first reframing gains a second, independent
   confirmation.
2. **D12c-05 — the universal-instruction fabric is priced and loses to free software:** with Kuon–Rose
   (20–35× area, 3.4× delay), eFPGA shipping constants (0.4 mm²/KLUT, 500–750 MHz), the soft-core
   instruction deficit (50–100×), and the s·δ Amdahl cap, no universal configuration can even defend
   the campaign's already-measured 5.46× composition, let alone beat it; every measured fabric win in
   35 years is a custom datapath. The reconfigurable-fabric question is a negative with arithmetic,
   not opinion.
3. **D12c-06 — the RFU lineage (PRISC/OneChip/REMARC/PipeRench): the exact universal-fabric
   experiment, built and measured 25+ years ago** — pipeline-internal fabric, single-cycle context
   virtualization (reconfiguration latency solved *before* ADRES), 2–11.75× vs a 330 MHz in-order
   core, then extinction as cores sped up. Together with F1 it makes "reconfigurable fabric beats OoO
   on general code" a **thrice-refuted hypothesis** (1999, 2016, 2021) — the strongest possible
   prior against any future resurrection claim, and the cleanest historical anchor in this division
   since d12-alt2's DIVA 3.3× bound.
