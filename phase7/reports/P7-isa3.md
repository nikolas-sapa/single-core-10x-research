# P7-isa3 — Custom instructions & accelerator-tile integration for ONE core: coprocessor interfaces, TIE-class datapaths, FPGA-softcore hybrids

**Worker:** P7-isa3 (Phase 7, wave 1; frontier "ISA and HW/SW co-design", worker 3 of 6).
**Date:** 2027-01-01.
**Method:** deconfliction grep of `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (headings +
targeted greps), `phase7/RECONCILIATION.md`, sibling reports `P7-isa1.md`,
`P7-isa2.md`; then 15 web-search attempts (11 with results, 2 HTTP-429 events
with 60 s backoff per campaign rule, 2 no-find queries). Search-engine
summaries treated as secondary sources; numbers carry the underlying primary
artifact (vendor guide / ACM DOI / arXiv) wherever one was surfaced, and are
labeled with the caveat that I read the search layer, not full PDFs, for most
of them.

## Deconfliction header — what the DB already covers (anchored, NOT re-logged)

- **Loosely-coupled coherent CPU–FPGA** (HARP 355 ns, coupled hash join ≤11.3×,
  FPGA regex 8–75×, string-sort boundary ~33%, FPGA DEFLATE 2–10×, eFPGA clock
  500 MHz–1 GHz / 4–8× deficit): division-12 lane d12-alt1, D12a-01..07 — closed
  at mechanism level. **My lane is the *tightly-coupled, in-datapath* class**
  (custom instructions, RFU in the pipeline, coprocessor interfaces), which the
  DB has NOT covered except through one datapoint: d9-hist1's reconfigurable
  fabric inside an OoO core (HPCA 2011 lineage, geomean 2.1× over a *dual-issue
  OoO*) — I build on it, not re-log it.
- **D12a-08 coprocessor consistency rule** (governance): core-attached engines
  invoked from the single thread are in-bounds on the same terms as AMX/SME.
  Every entry below is evaluated under that rule.
- **Vector ISAs** (SVE/RVV/SME gather & tile findings): P7-isa1/2 territory —
  not touched here.
- **AMU/AMI async-load family, E9' serial-chain endgame**: P7-isa2 territory.

**The research question, sharpened:** *where does literature show real
sequential-code speedups vs the same silicon as a CPU?* — i.e., same-silicon
comparisons (the identical core minus the custom datapath), single-threaded,
accelerator counted as part of the core's own pipeline. This report's finding
in one line: **the literature that satisfies the same-silicon condition
honestly converges on 1.2–3.2× end-to-end for general sequential code, with
per-kernel 2–25× confined to compute-dense, register-fed, irregularity-free
inner loops; the modern standardized RISC-V interface path (CV-X-IF) measures
0× for the short-latency ops people first try, because of interface latency.**

**Search log:** 15 attempts, 11 returned results, 2 rate-limited (429) with
backoff, 2 no-find (LegoCoP-verification queries ×2, D2D-gather re-hunt ×1 —
see "Dropped" below).

---

## E-ISA3-1 — CV-X-IF / RISC-V eXtension Interface: the interface tax is measured, and its honest endpoint for short ops is 0× [MEASURED, third-party + SPEC-vendor]

- **Mechanism.** The CV-X-IF (OpenHW; also the basis for the broader "RISC-V
  eXtension Interface" naming) standardizes offload from the core's issue stage
  to an external coprocessor, with independent issue/execute/commit/result
  channels, operand sourcing from the register-file bypass network, speculative
  offload with commit/kill, and recommended *timing budgets* per stage. The
  interface is designed so a coprocessor can accept a result-source cycle
  without stalling dependent core instructions — the performance-critical
  property per the spec.
- **The measured finding.** A CV-X-IF coprocessor implementing a fused
  multiply-accumulate on CV32E40X measured **zero speedup vs the baseline
  `mul; add` pair**: the MAC retired in 2 cycles, same as the original
  sequence, because the result must be registered and handed back over the
  interface — the interface latency consumed the fusion gain [MEASURED,
  third-party project report]. Conversely, a CV-X-IF accelerator-generation
  study measured **~34% average execution-time reduction (= ~1.5×) on FFT**
  when the offloaded blob is multi-cycle, and explicitly noted the *lack of
  direct memory access from the coprocessor* as the limiting design flaw
  [MEASURED, third-party]. A CEA-List PQC coprocessor (TYRCA) tightly coupled
  via CV-X-IF reported 94–95% runtime improvement on post-quantum-crypto
  kernels (~2×) [MEASURED, vendor-lab]; a CORDIC coprocessor (TOXOS) reports
  qualitative wins over glibc with no extractable number [not admitted as a
  quantitative claim].
- **Novelty vs DB:** the DB has no entry on any standardized coprocessor
  *interface* (it covers ISA extensions and coupled-FPGA attach, but not the
  integration contract itself). The MAC-0× datapoint is the sharpest new
  artifact: it prices the integration overhead of the modern standardized path.
- **Single-core judgment:** fully compliant — one hart's offload channel; the
  spec's multi-hart support is irrelevant here.
- **Honest band:** **0× for ops ≤2–3 core cycles** (interface round trip ≥
  the op itself); **~1.5× per-kernel for multi-cycle blobs** (FFT-class);
  **~2×** on the best cryptographic-blob case. Interface tax applies to every
  offload idea in the campaign: any accelerator concept must be sized so the
  blob amortizes the registered-issue/writeback round trip.
- **Cheapest falsifier (½ day, RTL/FPGA):** re-run the MAC coprocessor with
  combinational (same-cycle) result return vs registered; if the MAC then wins
  1.5–2×, the tax is placement (implementation), not intrinsic (spec) — which
  changes the design rule but not the 0× shipping-silicon verdict.

## E-ISA3-2 — Xtensa TIE/XPRES: the only shipping same-silicon custom-instruction datapoint class, and the baseline there is vendor-measured 5–25× per kernel [MEASURED, vendor, secondary-read]

- **Mechanism.** Tensilica Xtensa lets a licensee describe custom datapath
  extensions in TIE; the XPRES compiler auto-derives configurations and
  extension sets from C source (one cited run: 1.8 M configurations evaluated
  for an MPEG-4 decoder in 30 minutes). Crucially for this question, every
  published comparison is **same-silicon**: the identical Xtensa core, with and
  without the extension — the cleanest instance of "accelerator as part of the
  core datapath vs the same silicon as a CPU" in existence.
- **Evidence.** Vendor EEMBC claims of **5–25× (and higher) per-kernel gains**
  from custom instructions; IEEE Computer 2001–era configurability paper
  (Wang et al., Princeton-hosted PDF) describing the toolchain's measured
  loop-benefit claims; EE Times/design-reuse coverage of XPRES [all
  MEASURED-vendor, secondary-read — I could not independently verify individual
  EEMBC kernel numbers; treat 5–25× as the vendor band with selection bias
  toward FMA/DSP/CRC-style hot loops].
- **Novelty vs DB:** the DB has no Xtensa/TIE entry at all; the class that
  vendor marketing has claimed for 25 years is absent from the campaign's
  baseline catalogue.
- **Single-core judgment:** compliant — same core, extensions in the same
  pipeline; XPRES auto-vectorization itself is the ISA ancestor of today's
  RISC-V custom-extension toolchains.
- **Honest band:** per-kernel **5–25× on compute-dense regular hot loops**
  (vendor-reported, selection-biased); **Amdahl-limited end-to-end** — the
  DB's E3.0 census (86% of PolyBench loops DFG-extractable but the campaign's
  hot kernels probe/chase-shaped) says the campaign's workload classes would
  see **~1.0–1.2×** from the same machinery. No independent third-party
  end-to-end number surfaced in this lane.
- **Cheapest falsifier:** none possible without Xtensa tooling/licenses; the
  structural falsifier already exists: the campaign's E3.0 census bounds the
  hot-loop fraction for our kernels.

## E-ISA3-3 — The RFU classics (Garp, PRISC, Chimaera) + Molen: two decades of the same-silicon answer, and it is 1.2–3.2× end-to-end — with Molen the only Amdahl-honest prototype [MEASURED, third-party academic, secondary-read]

- **Mechanism.** The tightly-coupled reconfigurable-functional-unit family:
  **PRISC** (Razdan & Smith, 1994) puts an FPGA-programmable functional unit
  inside the pipeline, accelerating short instruction sequences with fast
  register access; **Garp** (Hauser & Wawrzynek, FCCM 1997) couples a MIPS core
  with a reconfigurable array through the memory subsystem and a register-move
  channel; **Chimaera** (Ye et al., ISCA 1999) integrates the RFU directly into
  a superscalar pipeline with RFU access to the register file; **Molen**
  (Delft, FCCM 2004 prototype) uses a polymorphic ISA (µcode set/execute ops)
  to call reconfigurable kernels.
- **The measured answer to the research question:**
  - **Garp:** 10–20× on stream/feed-forward kernels, but **2–3× when data
    dependencies limit pipelining** — the family's own admission that
    dependent/sequential structure is where the fabric stops paying (same
    chip, array on vs off).
  - **Chimaera:** **21–31% average on general-purpose code (1.21–1.31×)**;
    the "up to 160×" figure is hand-mapped kernel-only — an Amdahl-embedded
    hotspot number, exactly the pattern the campaign's D12a-03 "baseline
    provenance" rule flags.
  - **Molen (FCCM 2004 prototype):** MPEG-2 encoder end-to-end **2.64–3.18×**,
    decoder **1.56–1.94×**, reported at **93–98% of the theoretically
    obtainable (Amdahl-predicted) speedup** — the only member of the family
    that checked its end-to-end number against Amdahl's law, and the best
    honest end-to-end datapoint this lane has.
- **Novelty vs DB:** none of PRISC, Garp, Chimaera, Molen is in the DB; d9-hist1
  holds one later (2011–2013) coupled-fabric datapoint (2.1× geomean over a
  dual-issue OoO) which is *consistent* with the 21–31% Chimaera constant — the
  two independent generations triangulate the same band.
- **Single-core judgment:** compliant — all four are single-thread,
  datapath-integrated; Garp's memory-subsystem coupling is still one thread's
  sequential execution (unlike the D12a-01..07 coupled-FPGA lane, which uses
  fabric-side parallelism against the whole memory system).
- **Honest band:** general sequential code **1.2–3.2× end-to-end**;
  dependency-limited kernels **2–3× of what pipelining allows, i.e. ~1.2–1.5×
  effective**; hotspot numbers (10–25×, 160×) never multiplied into end-to-end
  claims.
- **Cheapest falsifier (1 day, simulation):** ChampSim/ gem5 single in-order
  core + an idealized RFU (arbitrary multi-input op, 1-cycle RF, zero
  interface tax) on the campaign's chained and KV kernels; if the idealized RFU
  yields <1.3× end-to-end, two decades of the RFU family are bounded on our
  workload classes and the lane closes at the Chimaera constant.

## E-ISA3-4 — Nios II custom instructions: the softcore vendor datapoint and its built-in scope warning [MEASURED, vendor + academic, secondary-read]

- **Mechanism.** Intel/Altera's Nios II softcore admits custom instructions
  inside the pipeline (combinational or multi-cycle, with variable-latency
  support) — the FPGA-softcore hybrid that made custom instructions a
  mainstream engineering practice. The vendor guide (UG-20286) documents
  measured example ratios for bit-manipulation/compute ops (CRC- and
  FFT-class); academic follow-ons report ~77% gain (≈1.8×) on a 256-point FFT
  with careful software optimization, ~15× for hardware-accelerated FFT vs pure
  software on the softcore, and 1.5–2× from custom SIMD floating-point
  instructions [vendor + academic, secondary-read; one search summary carried
  internally inconsistent CRC throughput figures — recorded directionally only,
  the absolute CRC number is **dropped as unverifiable**].
- **Novelty vs DB:** absent; this is the *softcore* half of the hybrid question
  (the DB's FPGA lane is hard-fabric attach, not custom instructions in a
  softcore pipeline).
- **Single-core judgment:** compliant — one softcore, instruction-level
  integration.
- **Honest band:** same shape as E-ISA3-2: **multi-× on compute-dense ops,
  ~1.0× on irregular/memory-bound work**, with the extra softcore caveat that
  the *baseline* (Nios II) is itself 10–100× slower than a hard core — so these
  ratios say nothing about absolute performance; the right reading is "custom
  instructions multiply the softcore's ALU throughput, not its memory system."
  The vendor guide itself steers users away from short sequences (latency of
  the custom path vs the replaced instruction pair) — the same interface-tax
  shape as E-ISA3-1.
- **Cheapest falsifier:** none warranted — the entry's function is scoping, not
  pricing; the campaign's softcore-hybrid conclusions are already governed by
  D12a-07 (fabric clock 4–8× deficit) plus this entry's scope rule.

## E-ISA3-5 — ARM custom instructions: the ARM side of the question is a governance answer, not a performance answer [SPEC-vendor; MEASURED-status-of-absence]

- **Mechanism.** Arm permits architecturally-sanctioned custom instructions
  **only at Armv8-M** (Cortex-M33/M55, free add-on since 2020); Armv8-A
  licensees cannot add instructions (Apple's AMX-class units are unarchitected
  coprocessors, not custom instructions). No measured single-core speedup from
  Armv8-M custom instructions surfaced in this session's searches.
- **Novelty vs DB:** absent; P7-isa2 covered x86-vs-AArch64 *architected* ISA
  deltas, but the *customization channel* asymmetry (x86: none; Armv8-A: none;
  Armv8-M: yes; RISC-V: open + standardized interface) was never recorded.
- **Single-core judgment:** compliant by construction; empty of numbers.
- **Honest band:** **no data** — the honest statement. Structural consequence:
  for any shipping high-performance single core (the campaign's silicon class),
  the custom-instruction lever exists *only* through RISC-V-class open cores or
  a new license class; every "add custom instructions to make sequential code
  faster" proposal must therefore start from a softcore/academic core — which
  per E-ISA3-4 starts 10–100× behind in absolute performance.
- **Cheapest falsifier:** none (a ruling about what exists, verified by vendor
  pages).

## E-ISA3-6 — The regime law this lane confirms: custom datapaths pay on compute-dense register-fed loops, and the campaign's kernels are structurally outside that regime [MODEL, anchored on measured both sides]

- **Mechanism.** Across 25+ years of the literature (Garp's own 2–3×
  dependency-limited admission; Chimaera's 21–31% general-purpose constant;
  CV-X-IF's MAC 0×; Nios II's short-sequence warning), every datapoint has the
  same two-sided shape: (i) the fabric/interface tax is amortized only by
  *multi-cycle, dependency-free, register-fed* blobs; (ii) dependent and
  memory-irregular code recovers nothing, because the custom datapath adds
  compute throughput, never memory-parallelism or latency relief. This is the
  campaign's own physics in another coordinate system: the E3.0 census says
  86% of loop *structure* is extractable but the campaign's hot kernels are
  probe/chase-shaped (L7: miss-throughput-bound); the 1.08× compiler-immunity
  anchor says dependency chains resist even perfect machinery; the saturation
  law says anything that behaves like a batch/latency device composes at ~1.0×.
- **Novelty vs DB:** the DB bounds each of these mechanisms separately; this
  entry records the *unifying* cross-generation constant for the
  custom-instruction lane specifically (1.2–3.2× end-to-end, 0× interface-tax
  floor) as a DB-level boundary on the whole class.
- **Single-core judgment:** the entry is the single-core ruling.
- **Honest band:** campaign workload classes (hash probes, BFS/CSR residuals,
  dependent chases): **~1.0–1.3× end-to-end from a perfect custom-datapath
  integration** [MODEL, anchored on Chimaera 1.21–1.31× general-purpose
  measured + the campaign's census]; compute-dense regular kernels:
  **2–25× per-kernel** [MEASURED, vendor/academic]; never multiply the second
  band into the first.
- **Cheapest falsifier:** E-ISA3-3's idealized-RFU simulation doubles as this
  entry's falsifier.

## E-ISA3-7 — Where the hybrid lane would actually meet the campaign: none of the interfaces reviewed moves memory-parallelism into the core's datapath [SYNTHESIS / MODEL]

- **Mechanism.** Surveying the integration contracts in this lane (TIE
  state registers, CV-X-IF's memory channels, Molen's µcode call/return, RFU
  register-file taps): every one transports *operands and results* through the
  core's register file or its load-store unit; none exposes the
  unordered/MLP-exposing gather semantics that P7-isa1/2 identified as the
  missing primitive, and none gives the coprocessor asynchronous memory-issue
  rights (the AMU/AMI property that actually monetizes latency). The one
  structural exception in the literature — coprocessor-owned memory channels
  (CV-X-IF's optional memory/memory-result channels; HWPE-style streaming
  engines on PULP, measured up to 5.53× on *streamable-parallel* embedded
  workloads in cluster settings [ACADEMIC, secondary-read; multi-core-adjacent
  config, not admitted as a single-core number]) — was measured to *limit*
  wins in the CV-X-IF FFT study precisely because the coprocessor lacked
  direct memory access.
- **Novelty vs DB:** the DB's async-memory lane (AMU/AMI, E-ISA2-6) and its
  gather-semantics lane (P7-ISA-6/7) are separate; this entry connects the
  *integration-contract* dimension to them: a custom-datapath program for the
  campaign should specify memory-issue semantics in the interface, not just
  datapath ops.
- **Single-core judgment:** compliant — memory channels scoped to one hart's
  accesses.
- **Honest band:** **~1.0×** from existing interfaces on campaign kernels;
  a modified interface with per-hart async memory-issue rights inherits the
  audited E-ISA2-6 band (**1.3–1.6× DRAM-regime**) — max()-composed, not
  multiplied, with batch/prefetch per Law 2.
- **Cheapest falsifier:** extend E-ISA3-3's idealized-RFU simulation with
  E-ISA2-6's ChampSim config (in-order core, 110 ns latency) and toggle the
  coprocessor's memory-issue rights; the delta between off and on is the price
  of the interface-contract change.

---

## Dropped as unverifiable this session

- **LegoCoP** (the RISC-V coprocessor-integration framework I believed to
  exist, from BSC-class groups): 3 targeted searches failed to surface it;
  dropped per campaign rules. If it exists, it belongs in E-ISA3-1's evidence
  column; re-hunt with direct archive/GitHub search, not web search.
- **"Direct-to-Data (D2D) off-chip gather" (Canakci et al.)** — P7-isa1's
  dropped claim; my re-hunt surfaced only IMPICA (already in DB, d12-alt2),
  not the D2D paper. Remains dropped.
- Absolute CRC throughput figures for Nios II custom instructions (internally
  inconsistent between sources; directionally consistent only).
- The TOXOS CORDIC "significant speedup" (no extractable number).
- Any "153× custom accelerator vs CPU" course-project figure (baseline-
  embedded by construction — the FPGA regex pattern D12a-03 flags).

## TOP-3 for the 10×-single-core question

1. **E-ISA3-3 — The RFU family's same-silicon verdict: 1.2–3.2× end-to-end for
   general sequential code, twice measured across two decades (Chimaera
   21–31% general-purpose; Molen 2.64–3.18× at 93–98% of its own Amdahl
   prediction), and Garp's own admission that dependency-limited code
   collapses the win to 2–3× of pipelining.** This is the direct answer to the
   assigned question: yes, real sequential-code speedups vs same silicon exist
   and are honestly measured — at 1.2–3.2×, not 10×, and the "10×-shaped"
   numbers in this literature are all hotspot figures with embedded baselines.
2. **E-ISA3-1 — The modern standardized path (CV-X-IF) starts at 0× for the
   ops people actually try first (MAC: 2 cycles either way, interface latency
   consumed it), and its measured wins (~1.5× FFT, ~2× crypto) require
   multi-cycle blobs.** A concrete, measured integration tax that any
   campaign accelerator proposal must amortize by design; cheapest falsifier
   (½ day) separates spec-intrinsic from implementation tax.
3. **E-ISA3-6/7 — The class boundary and the missing interface semantics:
   custom datapaths add compute throughput, never memory-parallelism; the
   campaign's kernel classes sit outside the win regime (~1.0–1.3× idealized
   ceiling [MODEL]); and the only interface change that could matter — per-hart
   async memory-issue rights in the coprocessor contract — inherits the
   audited 1.3–1.6× DRAM-regime band, max()-composed.** The custom-instruction
   lane cannot manufacture a 10× multiplier; its contribution to the
   portfolio is bounded and Law-2-shaped.

**Sources (primary artifacts):** OpenHW core-v-xif spec + CV32E40X user manual
(x_ext); CV-X-IF MAC zero-speedup project report; CV-X-IF accelerator
generation study (FFT 34%); CEA-List TYRCA (HAL cea-04662976) + Springer
978-3-031-84100-2_5; TOXOS (ResearchGate 396769087); "A Configurable RISC-V
Co-Processor with Instruction-Controlled Stream-Based Accelerators," ACM
TRETS, DOI 10.1145/3816253; Hauser & Wawrzynek FCCM 1997 (Garp); Razdan &
Smith 1994 (PRISC); Ye et al. ISCA 1999 + Hauck C-compiler paper (Chimaera);
Molen FCCM 2004 prototype (ce-publications.et.tudelft.nl/943); Tensilica
XPRES/TIE vendor pages (design-reuse, EE Times, Wang et al. IEEE Computer PDF);
Intel Nios II Custom Instruction User Guide UG-20286; Arm custom-instructions
pages (arm.com, newsroom.arm.com) + Forbes/Hackaday coverage; PULP HWPE/Snitch
surveys (arXiv 2412.20391, 2611.25947); eFPGA coverage (semiengineering,
Electronic Design); arXiv:2110.07822 (Amdahl extension, method only).
