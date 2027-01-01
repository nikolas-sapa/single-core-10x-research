# P7-alt2 — Spatial/CGRA for single-core general-purpose use in 2026: irregular code, embedded-vendor programs, and the mapping-cost story

**Worker:** P7-alt2 (Phase 7, frontier: alternative execution models). **Date:** 2027-01-01.
**Mission:** CGRA and spatial architectures for SINGLE-core general-purpose use in 2026 —
ADRES, Plasticine, embedded CGRA work from Samsung/Intel, MIT spatial compilers; measured
or simulated single-core-equivalent gains on *irregular* code; and the honest mapping-cost
story (why did TRIPS/EDGE struggle, what changed?).

## Deconfliction header

Read before writing: `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (Division 12 wave-3 and
D2E division in full), `phase7/RECONCILIATION.md`, `phase7/reports/P7-alt1.md`,
`phase7/blind/blind-alt.md`. **Not re-logged here** (already in the DB):

- **D12c-3** (ADRES-class: 2–5× vs its own VLIW mode, ~400 MHz silicon, morpher design),
  **D12c-2** (post-2015 CGRA census: no win vs a modern OoO baseline), **D12c-5/-6**
  (universal-fabric pricing; RFU lineage), **D12c-8** (four-decade lane-count law).
- **D2E-1/-3/-4** (WaveScalar null; CD-EDGE design; TRIPS whole-block flush as a priced
  constant), **DiAG 1.18×** (FINDINGS_MAP STRONG), **CG-OoO 0.93×** (D12c-1).
- **D9H-1** (DySER: the coupled spatial datapath, measured).
- **P7-alt1** (the whole 2024–26 CGRA-compiler/mapping landscape: Rewire, GEM, MapZero,
  ML-CGRA, HyCUBE, Ubitium, MLIR control-flow framework, LOOPer correction). Its verdict —
  mapping not solved, no vs-OoO number anywhere in 2024–26 — is adopted, not repeated.
- **blind-alt §1, §7** (Plasticine/Spatial/Gemmini headline numbers at the accelerator
  level; TRIPS prototype ~0.5–0.6× vs Opteron).

**Nearest UNCOVERED subtopics claimed here:** (1) the *irregular-code* slice — measured
utilization/speedup of CGRAs on data-dependent access and control flow (not the mapper
landscape, which alt1 owns); (2) the *embedded-vendor production history* — Samsung's
shipped SRP and Intel's non-program; (3) the *mapping-cost story as narrative synthesis* —
what concretely changed between TRIPS and the 2024–26 stack, priced against the campaign's
laws. Attribution correction (like alt1's E8): **"MIT spatial compilers" does not check
out** — Fractal (MICRO'22) is NUS (Wijerathne, Li, Karunaratne, Peh, Mitra); the
control-flow-on-fabric MICRO'22 work with real silicon is **RipTide (CMU, + collaborators)**;
the "Spatial" compiler is Stanford (PLDI'18). Logged as E2.

**Search log:** 9 web searches (2 HTTP 429 → 50–90 s backoff; 7 successful distinct
queries). Primary PDFs pulled where obtainable; two claims could not be verified past
search-level summaries and are flagged in "What I could not verify."

---

## The verdict up front

**Nothing in 2022–2026 changed the single-core-general-purpose picture: no CGRA or spatial
architecture has produced a measured wall-clock win over a modern OoO core on irregular
code, and the newest evidence strengthens the negative.** What the window *did* produce is
(a) the first quantitative measurement of *how badly* CGRAs fail on irregular memory —
spatial utilization collapses to **1.43%** on data-dependent access beyond scratchpad
capacity (E5), (b) the first full-stack silicon that executes *arbitrary control flow on
the fabric* — but in the energy corner, at microcontroller-class performance (E4), and
(c) a production-history data point the campaign lacked: Samsung's SRP, the only
dual-mode VLIW/CGRA ever shipped at smartphone scale, was **retired and replaced by a
plain Cortex-A5 coprocessor** — the market itself rejecting the CGRA for embedded
general-purpose use (E1). The mapping-cost story is now fully priced: what changed since
TRIPS is *where control flow and reconfiguration live*, not any new ability to beat an
OoO core (E7).

---

## Entries

### E1 — Samsung SRP: the only dual-mode VLIW/CGRA ever shipped at scale — and it was replaced by a Cortex-A5

- **Mechanism:** Samsung's Reconfigurable Processor is an ADRES-class dual-mode core:
  a VLIW mode and a coarse-grained reconfigurable array mode sharing the datapath,
  contexts indexed by loop PC (the same zero-reconfiguration-morph design D12c-3 prices).
  It shipped in production Exynos SoCs (Exynos 4 era) running audio codecs and other
  multimedia loops in smartphones, cameras, printers, and SmartTVs — the only major-vendor
  production deployment of a CGRA-as-core in a general-purpose device, ~a decade before
  Ubitium's 2025 tape-out (alt1 E7).
- **The telling end:** AnandTech's Exynos 5430 coverage (2014) records that Samsung
  *replaced* the SRP audio block with a dedicated **Cortex-A5 coprocessor ("Seiren")**.
  The company that had the CGRA in millions of phones chose a stock in-order core for the
  follow-on. A fixed VLIW/CGRA dual-mode fabric lost a *fixed-function-adjacent* slot to
  an off-the-shelf CPU core.
- **Novelty vs DB:** D12c-3 stages ADRES-class generically; the SRP production history,
  its Exynos deployment, and its replacement were absent. This is the campaign's first
  *commercial-survival* data point in the reconfigurable division — the analogue of the
  commercialization post-mortems staged for MTA/Monsoon/Itanium (d9-hist1 deconfliction).
- **Evidence class:** [ACADEMIC, historically shipped — vendor/verification paper +
  AnandTech coverage]. The academic ULP-SRP paper claims 36× speedup / 54× energy vs an
  ARMv8 processor (biomedical DL); baseline unverified, presumed unoptimized — the stale-
  baseline ρ-variant (D12c-2) applies; not quoted as a band.
- **Single-core judgment / honest band:** the SRP existed precisely because one core could
  not do audio DSP efficiently, and its win was 2–5×-class vs in-order on fixed loop nests
  — the ADRES 2–5× band, unchanged. On general/irregular code it ran as a VLIW at
  ~400 MHz-class clocks (D12c-3's ~10× clock deficit vs a modern OoO). Its replacement by
  a Cortex-A5 is the field's own revealed preference: **1.0× general-purpose; the slot
  itself was judged cheaper as a hard core.**
- **Cheapest falsification:** archival — obtain the SRP verification paper's SoC table and
  AnandTech's primary quote; if the 5430's audio path actually kept the SRP, the
  replacement claim drops (the ADRES 2–5× band, already in the DB, does not depend on it).

### E2 — CORRECTION: "MIT spatial compilers" is a misattribution; and Intel has no CGRA program

- **Mechanism:** Two attribution checks the mission required, both negative or
  correcting: (a) the MICRO 2022 CGRA compilation framework named "Fractal" is from NUS,
  not MIT; MIT's name is attached to no measured CGRA line I could find; the
  control-flow-capable fabric-and-compiler system of that vintage is **RipTide**
  (MICRO 2022, CMU-led, entry E4). The Stanford **Spatial** compiler (PLDI'18) is the
  real "spatial compiler" (blind-alt §1 already holds its numbers: 2.9× mean over
  SDAccel, FPGA-targeted — not a single-core-CPU result). (b) **Intel:** targeted search
  finds *no* Intel Labs CGRA publication with measured results in the open literature.
  Intel's 2024 presence in this space is **patents only** (US20240232127A1 /
  US20240233068A1: statically-reconfigurable dataflow processors for tiled affine
  transforms, host CPU + CGRA array + compiler-emitted configuration files) —
  pre-commercial, unmeasured, and affine-shaped (i.e., the D12c-5 "regular kernels only"
  zone).
- **Novelty vs DB:** both absent. The Intel-negative is a genuine negative-space finding
  for the "what did industry do" lane; it also calibrates the mission premise: the
  "Samsung/Intel embedded CGRA" pair resolves to *one shipped lineage (Samsung, retired)*
  and *one patent trove (Intel, unmeasured)*.
- **Evidence class:** [ACADEMIC, negative/attributive]. Fractal authorship verified
  against the paper's own listing; Intel patents are primary (USPTO); the absence claim
  is bounded by search, disclosed as such.
- **Single-core judgment:** none — this entry removes a phantom lever. A patent-only
  program cannot book a band; the affine-transform patent shape predicts the D12c-5
  universal-fabric fate if it ever ships.
- **Cheapest falsification:** one Google Scholar sweep of Intel Labs' publication list
  2015–2026 for "reconfigurable"; any measured Intel CGRA paper overturns the negative.

### E3 — The memory wall of CGRAs, measured: 1.43% spatial utilization on irregular access; runahead recovers to 3.04× over the crippled baseline, not over a CPU

- **Mechanism:** the sharpest irregular-code number in the CGRA literature
  ("Re-thinking Memory-Bound Limitations in CGRAs," ACM, 2025 — arXiv:2508.09570).
  Conventional CGRAs couple the fabric to scratchpads (SPM) with affine addressing; when
  the working set exceeds the SPM or addresses become data-dependent, the fabric stalls
  wholesale — measured **spatial utilization as low as 1.43%**. The paper's fixes —
  runahead execution (speculative address/data generation past uncertain loads) and
  cache reconfiguration — recover an **average 3.04× (max 6.91×)**, plus 6.02% from
  cache configuration. This is the first explicit irregular-memory mechanism in the
  CGRA domain.
- **Honest reading (campaign lens):** 3.04× over a baseline running at 1.43% utilization
  is a *recovery of self-inflicted loss*, not a gain over a von Neumann core — an OoO
  core's hardware runahead (D2E lineage) never drops to 1.43% in the first place. The
  paper never claims a vs-CPU number, and none can be inferred.
- **Novelty vs DB:** D12c-2's census prices *architectures*; this is the first entry that
  prices the *irregular-memory mechanism itself* inside CGRAs. It supplies the
  quantitative floor under the qualitative "advantage collapses on control-heavy code"
  statements in blind-alt §1 and D12c-8: the collapse number is **~70× utilization loss**
  (1.0 → 0.0143) on data-dependent access.
- **Evidence class:** [MEASURED, in-paper simulation platform].
- **Single-core judgment / honest band:** on irregular code (dependent loads, pointer
  chasing — the campaign's CSR/BFS/serial-chase anchors), the CGRA's honest vs-OoO band
  remains **≪1× pre-fix and ≈1.0–1.2× post-fix** (the fixed fabric reaches parity-class
  behavior, never documented superiority). The runahead mechanism is an OoO property
  being re-implemented, badly, at fabric scale.
- **Cheapest falsification:** E3.0-census cross-check — take the campaign's
  pointer-chasing kernel, run it through the paper's own (open) evaluation flow; if
  utilization stays >10% without runahead, the 1.43% figure is kernel-cherry-picked.

### E4 — RipTide (MICRO'22, silicon): arbitrary control flow on the fabric — solved, in the energy corner, at microcontroller-class performance

- **Mechanism:** the first full-stack CGRA that compiles **arbitrary C control flow and
  memory access onto the fabric** without falling back to a host core for control: a
  µcore on the fabric resolves control, single-cycle reconfiguration overlaps with
  execution, and the compiler (energy-minimal dataflow) maps both straight-line and
  branchy regions. This is the direct mechanistic answer to what killed TRIPS-era
  spatial execution (block-atomic commit, control flow offloaded to sequential
  islands) — built, taped out, and measured.
- **Measured results:** 2.4× more energy-efficient than prior performance-oriented
  CGRAs; **6.6× energy vs the authors' own von Neumann core** (25% vs the
  state-of-the-art energy-minimal CGRA); 1900× / 490× energy vs TI MSP430 / Cortex-M3 on
  end-to-end NN inference (μW-class baselines); demonstrator silicon: up to
  601 int32 MIPS/mW at 0.59 V, **148 MIPS at 0.90 V**.
- **The honest half:** the entire win is energy. 148 MIPS is a Cortex-M0/M3-class
  performance figure; no throughput comparison to any performance-oriented core exists
  or is claimed. "Arbitrary control flow" was achieved by *surrendering* the performance
  objective — the fabric wins where the comparison core is weakest.
- **Novelty vs DB:** P7-alt1's E5 covers the 2025 MLIR control-flow framework
  (compiler-vs-compiler, no silicon); D12c covers energy-efficient CGRA silicon
  generically. RipTide is the first entry holding *measured arbitrary-control-flow
  fabric silicon*, and it cleanly splits the D2E question: control flow on fabric is
  solved **exactly at the point where single-thread performance stops being the goal**.
- **Evidence class:** [MEASURED, in-paper silicon].
- **Single-core judgment / honest band:** energy **6.6× vs a matched scalar core**
  (bookable only as energy, per campaign convention); performance vs any modern OoO
  **≪0.01×**; vs the campaign's 2 GB working set, the fabric's on-chip memory class is
  KiB–MiB (D12c-5's storage wall, unchanged). Band on irregular code: **1.0× perf,
  ~6× energy** — a T1-conditional energy-only datapoint, not a 10x lever.
- **Cheapest falsification:** none needed at paper level; the falsifier is the
  performance half — any replication showing RipTide-class control flow at >1 GHz with
  an OoO baseline would overturn; the 148 MIPS ceiling plus D12c-3's clock arithmetic
  makes that a δ>2 impossibility under D12c-5.

### E5 — STRELA/X-TRELA (2024–25): the 2026 template is DySER-shaped — control flow stays on the CPU, and the contribution is reconfiguration economics

- **Mechanism:** the newest measured open CGRA line (STRELA, arXiv:2404.12503; ASIC
  successor X-TRELA, IEEE 2025/26) makes the division of labor explicit: a low-power
  RISC-V core keeps all control-intensive and irregular sections; the elastic streaming
  CGRA takes data-oriented kernels, with support for *multi-shot* kernels (repeated
  reconfiguration between invocation rounds) — i.e., the design absorbs control flow by
  never mapping it, and prices reconfiguration per invocation instead of pretending it
  is free. Measured: best speedups **17.63× (one-shot) / 18.61× (multi-shot)**, SoC-level
  energy savings **9.05× / 11.10×**, 72.7 / 116.0 MOPs/mW — vs the host core and vs
  UE-CGRA-class predecessors.
- **The honest half:** the baseline is an embedded in-order RISC-V microcontroller —
  D12c-2's census pattern exactly, in 2024. Multi-shot support *acknowledges* the
  reconfiguration tax that D12c-5 prices at 0.1–2.5 ms; the win is amortization
  engineering, not its deletion.
- **Novelty vs DB:** D9H-1 (DySER) established the coupled-topology entry from 2011–13;
  STRELA is its 2024 replication with open silicon and, critically, with the
  *multi-shot reconfiguration tax made a first-class measured variable*. The DB had no
  entry pricing reconfiguration *per invocation* in the coupled regime.
- **Evidence class:** [MEASURED, in-paper; RTL→ASIC line].
- **Single-core judgment / honest band:** 17–19× vs an in-order microcontroller on
  regular kernels collapses under the campaign's re-baselining rule (Hameed D12c-7:
  ~2–5× per regular kernel vs a modern OoO); vs the modern OoO, **1.0–1.2× suite,
  ~2–5× mapped kernels**, D12c-2 band reaffirmed. Multi-shot economics: each
  reconfiguration is a serial-residue event — under the s·δ Amdahl cap (D12c-5), a
  multi-shot kernel re-entering the fabric k times adds k·δ to the serial fraction;
  wins survive only while k is small and the kernel large.
- **Cheapest falsification:** the arithmetic — model one multi-shot invocation chain on
  the campaign's hash-join kernel (directory variant, C4 follow-up) with δ from D12c-5;
  if amortized reconfiguration <1% of runtime at realistic k, the tax is negligible and
  the coupled-CGRA case strengthens materially.

### E6 — Onyx (MICRO'22, 12 nm silicon): the irregular boundary the field actually crossed is *sparse tensor algebra* — not pointers

- **Mechanism:** Onyx is the first fully programmable CGRA-based accelerator for
  arbitrary sparse tensor algebra kernels (TACO-shaped, Stanford/Kjolstad lineage), with
  hardware for sparse parallelization and coordination that raises both temporal and
  spatial fabric utilization. Measured on 12 nm silicon: up to **6.2× runtime reduction
  vs a CGRA baseline** (i.e., vs the same fabric without the sparse-support machinery)
  and **4.7× runtime vs an FPGA** across image-processing and ML applications.
- **Honest half:** "irregular" here means data-dependent *affine* structure (indices,
  formats), not dependent *addresses* — the exact boundary the polyhedral entry D5W4
  (data-dependent trip counts, not addresses) and the E3.0 census drew. No CPU baseline
  appears. The result refines, rather than breaks, the campaign's boundary: fabrics
  crossed from dense to sparse-affine, and stopped at the affine wall.
- **Novelty vs DB:** the D12c census and blind-alt hold Plasticine/Gemmini (dense) and
  the mapping landscape; Onyx's sparse-tensor silicon result and its 6.2×-vs-own-baseline
  decomposition (the entire win attributable to sparse-parallelization machinery on the
  same fabric) were absent. It is also the cleanest measured demonstration that
  *utilization machinery*, not fabric topology, is where irregular gains come from.
- **Evidence class:** [MEASURED, silicon].
- **Single-core judgment / honest band:** sparse-tensor kernels, vs modern OoO with
  the D12c-7 re-baselining rule: **~2–5×** (multi-core-free, per-kernel); pointer-chasing
  class: **~1.0×** (E3/E5 walls apply). Composes with the campaign's CSR representation
  lever only as max(), not product (saturation-cancellation law) — both attack the same
  irregular-iteration overhead.
- **Cheapest falsification:** software TACO-generated sparse kernel on the campaign rig
  vs the campaign's hand CSR composition; if the software side reaches within 3× of
  Onyx's per-kernel numbers, the fabric share is baseline-embedded (the D12a-08
  consistency rule).

### E7 — SYNTHESIS: the mapping-cost story priced — what changed since TRIPS is *where control flow, reconfiguration, and memory live*; what did not change is the missing OoO baseline

- **Mechanism (the four concrete deltas between TRIPS-era EDGE and the 2024–26 stack):**
  1. **Control flow:** TRIPS block-atomic commit made control flow a whole-block flush
     (D2E-4's priced constant) — the single largest billed cost. The 2024–26 answers are
     three and they are all *avoidances*: keep control on the host CPU (STRELA, and
     DySER before it — D9H-1); resolve it on-fabric with a µcore and abandon the
     performance objective (RipTide, E4); or compile control flow hierarchically and
     still get compiler-vs-compiler, not compiler-vs-CPU, wins (MLIR framework, alt1
     E5). Nobody re-attempted block-atomic dataflow on general code — the one design
     point the triad of refutations (PipeRench/CG-OoO/DiAG, D12c-6) makes unfundable.
  2. **Reconfiguration:** TRIPS-era fabrics paid block reconfiguration in the
     pipeline; overlays pay 0.1–2.5 ms (D12c-5). The surviving designs pay ~zero by
     construction: compile-time context morphing (ADRES/SRP, E1) or single-cycle
     overlapped reconfiguration (RipTide, E4) — or they amortize it honestly per
     invocation (STRELA multi-shot, E5). Reconfiguration as a wall is solved;
     generality is the price each solver paid (D12c-3).
  3. **Memory:** TRIPS's distributed LSQ bet on compile-time memory disambiguation;
     the 2024–26 stack concedes memory to hardware — caches with reconfiguration and
     runahead (E3) — i.e., the fabric importing the OoO core's memory machinery in
     order to not collapse on irregular code (1.43% utilization). The mechanism
     TRIPS promised to delete is being re-added, piecewise, as the price of irregular
     survival.
  4. **Tooling:** DSL/MLIR front ends and learned mappers (alt1 E2/E3) cut mapping
     effort and intra-CGRA cost (Rewire: 13.5× faster compilation) — but against other
     mappers, with the 2026 survey still naming mapping as the adoption bottleneck.
- **What did not change:** every measured 2022–26 result is vs an in-order/VLIW/DSP/
  FPGA/other-CGRA baseline (D12c-2's falsifier held through 2026, alt1 E1); no system
  measures itself against a ≥4.5 GHz OoO core on irregular code. The vs-modern-OoO
  honest band is therefore **unchanged: 1.0–1.2× suite on general code** (DiAG/CG-OoO),
  2–5× on mapped regular kernels vs in-order-class cores, ~1.0× on pointer-chasing —
  now with a measured mechanism (E3) explaining the 1.0×, not just a census behind it.
- **Novelty vs DB:** the DB holds each fragment (D2E-4, D12c-3/-5, D9H-1, alt1's
  landscape); the four-delta synthesis connecting them into the mapping-cost story was
  un-staged. It is also the entry that finally answers the campaign's original
  "alternative execution models" premise with a mechanism chain rather than a census.
- **Evidence class:** [ACADEMIC, synthesis over MEASURED parts].
- **Single-core judgment:** for the 10x-single-core question, the CGRA/spatial lane's
  contribution is **bounded and already priced**: energy 6.6×-class (E4), regular-kernel
  2–5× (D12c-7 re-baselined), irregular ~1.0× with a measured collapse mechanism (E3).
  No delta composes past the saturation laws with the campaign's software portfolio.
- **Cheapest falsification:** the standing one — a single 2026–27 paper measuring any
  full-stack CGRA against a modern OoO core end-to-end on SPEC-class integer code at
  >1.2×. Absent that, the lane stays closed at the census level.

---

## TOP-3 (ranked for the 10x-single-core question)

1. **E3 — the 1.43% utilization collapse on irregular memory.** The first mechanism-level
   number behind the campaign's "CGRAs ≈1.0× on irregular code" census: the fabric loses
   ~70× of its spatial utilization on data-dependent access, and the published fix is a
   re-implementation of OoO runahead that only climbs back to parity-class. This converts
   the D12c-2 census band into a causal explanation — the strongest form of the negative
   result this lane can produce.
2. **E7 — the four-delta mapping-cost synthesis.** Block-atomic commit → host-side or
   µcore control; millisecond reconfiguration → zero-by-construction or amortized;
   compile-time memory disambiguation → hardware caches+runahead; manual mapping →
   learned tooling. Every surviving 2024–26 design is TRIPS with the fatal constants
   removed — and every removal was paid for in generality or performance, leaving the
   vs-OoO band untouched at 1.0–1.2×. This is the portable lesson for any future
   "spatial core" proposal the campaign evaluates.
3. **E1 — Samsung SRP's production arc, from Exynos silicon to replacement by a
   Cortex-A5.** The only real-world experiment in "put a dual-mode VLIW/CGRA in a
   general-purpose device," run by the vendor with millions of units — and retired for a
   stock in-order core. It prices the T3 kill (custom ISA/fabric) with market data
   instead of paper data, and it is the cheapest lever for red-teaming any future
   embedded-CGRA claim in the campaign.

## What I could not verify (dropped or flagged)

- **Spatial/PLDI'18 "up to 16.7× vs optimized CPU":** one search-level summary asserted
  this vs a 6-core processor; the follow-up search against the primary paper recovered
  only the verified 2.9×-over-SDAccel mean (FPGA-targeted). The 16.7× figure is
  **flagged, not booked**; blind-alt's FPGA-level numbers stand unchanged.
- **ULP-SRP's 36×/54× vs ARMv8:** search-level only; baseline presumed unoptimized
  (stale-baseline ρ-variant). Not booked as a band; recorded under E1 with the caveat.
- **X-TRELA's ASIC measurements:** the IEEE entry is behind a paywall; only its
  existence and the STRELA-level numbers were verifiable. No X-TRELA-specific figure
  is quoted.
- **Plasticine's own irregular-pattern numbers (PageRank/SGD on the simulated chip):**
  covered at summary level by blind-alt §1 (simulation-backed, up to 5.95× vs GPU);
  no per-workload irregular table was retrievable past the ISCA'17 PDF's search-level
  summary, so no new Plasticine number is staged here — the irregular claim remains
  simulation-only in the literature, which is itself part of E7's story.
- **3DRA (dynamic-dataflow CGRA, 731 MIPS/mW claim):** two searches, no primary source
  retrievable. Dropped entirely per rule 4.
