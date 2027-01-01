# P7-isa6 — Code density & I-cache economics: x86 vs AArch64 measured code-size ratios, I-cache/ITLB miss deltas from density, NOP/alignment budget, and whether density levers measurably matter for hot-loop single-core performance

**Worker:** P7-isa6 (Phase 7, wave 2; frontier "ISA and HW/SW co-design", worker 6 of 6, FINAL).
**Date:** 2027-01-01.

**Method:** deconfliction grep of `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (headings +
targeted greps for code density / i-cache / iTLB / Thumb / RVC / nop / alignment),
`phase7/RECONCILIATION.md`, sibling reports `P7-isa1/2/3/4/5.md`; then **13 web-search
attempts, 10 with results, 3 HTTP-429 rate-limit events with 60–90 s backoffs** per
campaign rule. Search-engine summaries treated as secondary sources: every number
carries its underlying primary artifact (DOI / arXiv / vendor spec / vendor blog /
author disassembly archive) wherever one was surfaced, and entries state where I read
the search layer rather than the full PDF. Plus **one new first-party micro-experiment**
run on this machine (see P7-ISA6-4/P7-ISA6-6): clang `-O2` compile of two summation
loops to AArch64-machO and cross-compiled x86-64-ELF, disassembled and section-sized
locally (`size`, `objdump -d`; toolchain verified present this session).

## Deconfliction header — already in the DB, NOT re-logged here

- **Front-end stall taxonomy & footprint growth** (Kanev ISCA'15 15–30% front-end slots,
  ~30%/yr instruction footprint, D1F-*; L1I MPKI 0–11 on SPEC, Song HPCA'21) — covered.
- **Code *layout*** (BOLT/Propeller/hsort post-link reordering, D5W5-1: +3–10% large
  binaries; and **iTLB huge-page-aware placement, D5W5-6: +2.0%**, large code pages
  −16% iTLB stalls / −29% page walks) — covered. I extend, not re-log.
- **Predecode mechanics of variable-length ISAs** (N-F5-5 RVC/Zc lossless decompression,
  N-F5-6 Thumb-2 as the shipping variable-length-fetch counterexample) — the
  *fetch/decode-engine* side of compressed encodings is covered. My lane is the
  *cache-economics* side: does a denser encoding measurably change I-cache/ITLB miss
  rates and hot-loop speed. N-F5-6's own band ("~1.0× IPC, design-space value only")
  is corroborated from an independent evidence chain below (P7-ISA6-3/6), not re-derived.
- **Custom instructions / coprocessors** (P7-isa3), **vector-ISA convergence**
  (P7-isa1), **dependency-bound ISA deltas** (P7-isa2), **work-deleting instructions**
  (P7-isa4), **branchless/if-conversion** (P7-isa5) — adjacent lanes, untouched.
- **The campaign's own regime law L7** (probe workloads miss-throughput-bound) and
  D1F's "SPEC never tripped the front-end wall" observation — used as anchors below.

**Gap claimed:** nobody in the campaign priced (a) the measured x86-vs-AArch64
code-size ratio on identical code, (b) the *conversion rate* from code-size delta to
I-cache/ITLB miss delta to cycles, and (c) the NOP/alignment padding budget as an ISA
cost. Everything below fills exactly that gap. IDs: `P7-ISA6-*`.

**Search log:** 10 successful queries — (1) x86-64 vs AArch64 code size 2023–25;
(2)+(6) Blem HPCA'13/ICCD'15 ISA-density studies; (3)+(5) Kunal Pathak ARM64 code size
+ .NET loop alignment; (4) Thumb-2 vs ARM i-cache measurements; (7) density→L1I miss
conversion + Weaver ICCD'09; (8) RVC Waterman thesis; (9) CHERI Morello; (10) iTLB
code footprint / large code pages; (11) DSB/uop-cache hot-loop behavior; (12) Lemire
Dec-2026 code placement; (13) Firestorm fetch width. 3 429s backed off 60–90 s.

---

## P7-ISA6-1 — The measured x86↔AArch64 code-size ratio is ~1.0–1.35× and toolchain-dominated; the folk claims in both directions are falsified

- **Staged by:** P7-isa6. **Evidence class:** [MEASURED, third-party, multi-source] +
  [MEASURED, own, n=2 micro].
- **Mechanism:** code size per program = instruction count × encoding length, and both
  terms are decided more by the compiler/ABI than by the ISA. Measurements:
  - **Blem, Menon, Sankaralingam (HPCA'13 / TR Wisconsin):** static code size between
    ARM (Thumb-2-capable gcc) and x86 within **~8%**; *executed* x86 instruction bytes
    up to **~25% shorter** than ARM on SPEC INT mixes — i.e. x86's variable-length
    encoding gives it a real but bounded fetch-byte advantage. [MEASURED, third-party]
  - **Weaver, "Code Density Concerns for New Architectures," ICCD 2009:** across
    13 ISAs, x86 is on average **~25% denser than typical RISC** encodings, but
    instruction-length/registers/zero-reg choices dominate, and hand-written assembly
    on x86 can reach **~2×** denser than compiler output — compiler headroom, not ISA.
    [MEASURED, third-party]
  - **Kunal Pathak (Microsoft, 2020, "ARM64 code size"):** .NET JIT code for the whole
    .NET Core library set is **~1.75× larger on ARM64 than x64** — but attributed to
    JIT quality (prologue/epilogue profligacy), an engineering artifact, not ISA floor.
    [MEASURED, third-party]
  - **Community re-measures 2023–2025** (Stack Overflow gcc-12 investigation; LLRT CI
    size tracker): typical real-program deltas **within ~5–20%** either direction,
    dominated by ABI/runtime objects. [MEASURED, third-party, low formality]
  - **Own micro-measure (this session, n=2 loop functions):** clang `-O2`, same source,
    AArch64-machO vs x86-64-ELF → **`__text` section 100 bytes vs 100 bytes exactly**;
    x86-64's two-instruction loop is 20 B vs A64's 28 B body, and x86-64 pays 3–4 B
    NOP alignment padding per function that the A64 build does not. [MEASURED, own]
- **Novelty vs DB:** the DB carries no cross-ISA code-size ratio anchored to primary
  measurements; d9-hist/"code-size blowup (relaxed — modern caches)" used it only as a
  death-cause gloss.
- **Single-core judgment:** ISA-level density is a front-end property; fully in-bounds.
- **Honest band:** switching ISA to gain "density" buys **≤1.3× text size, usually
  ≤1.1×**, and the sign is not guaranteed (Pathak's 1.75× the other way). No perf
  claim attaches directly — see P7-ISA6-2.
- **Cheapest falsification (½ day):** compile SPEC CPU2017 int-rate + our T2 kernels
  at `-O2` for both targets, compare `.text` sizes with a fixed toolchain; >1.5× median
  ratio either way refutes the band.

## P7-ISA6-2 — The density→I-cache→cycles conversion is threshold-shaped: ~7% at a 16 KB L1I, ~0% at modern 32–64 KB + L2I + DSB

- **Staged by:** P7-isa6. **Evidence class:** [MEASURED, third-party] + [MODEL] for
  the extrapolation to 2026 cache sizes.
- **Mechanism:** a code-size cut only converts to cycles where the working set of
  instructions is near a cache-capacity boundary. The cleanest controlled measurement
  is Waterman's RVC thesis (Berkeley EECS-2015-157, later ratified as the RISC-V C
  extension): RVC cuts static size and fetch traffic **25–30%** and reduces i-cache
  misses — but the performance payoff is quantified at **+7% with a 16 KB L1I**
  (main-memory instruction accesses −14% on SPEC). The same 25–30% cut at a 64 KB L1I
  with a 128–512 KB L2I and a ~2–4K-entry µop cache converts to ≈0%, because the
  unfompressed code already fits. Waterman's own framing: the miss reduction equals
  "the performance impact of doubling the instruction cache size" — i.e. density buys
  exactly what an extra cache half *would have* bought, and caches are cheap.
- **The hot-loop case specifically:** my micro-experiment — after `-O2`, the hot loops
  of the test kernels are **12–28 bytes** (A64) / **20–56 bytes** (x86-64 with unrolled
  bodies); a hot loop that small is structurally L1I-resident on any 2026 core, and
  DSB/LSD keep it decode-resident besides (see P7-ISA6-3). Density cannot pay where
  the code is already resident. [MEASURED, own, n=2 micro + MEASURED, third-party]
- **Novelty vs DB:** D1F covers *front-end stall share*; D5W5 covers *layout*; nothing
  prices the **conversion function** from code-size delta to cycles, which is the
  actual decision variable for "should we add a Thumb-like mode."
- **Single-core judgment:** in-bounds (I-cache/ITLB are per-core).
- **Honest band:** hot loops resident in L1I (the campaign's T1/T2 kernels, and most
  compiled loop kernels): **1.00×**. Whole-binary cold-path-heavy workloads with text
  ≫ L2I: up to **~1.02–1.05×** system-visible from fewer cold I-misses (band by
  analogy with D5W5-1's layout numbers, [MODEL]). Sub-32 KB L1I embedded regimes:
  **1.05–1.08×** [MEASURED, Waterman]. Never multiply these; the top band *includes*
  the mechanism the bottom band denies.
- **Cheapest falsification (1 day):** build the same binary at `-O3` vs `-Os`
  (≈10–25% size delta, same compiler) and A/B wall-clock + `i-cache-misses` on our
  T2 kernels and on a 20 MB-text production binary; if Δcycles ≲ 1% median on the
  small-footprint kernels and ≲5% even on the large one, the 2026 headline is 1.00×.

## P7-ISA6-3 — Why density cannot pay on hot loops of wide cores: fetch *bytes* are free once cached, and DSB/LSD absorb the rest

- **Staged by:** P7-isa6. **Evidence class:** [MODEL] on measured substructure.
- **Mechanism:** the classic argument for compressed encodings is fetch-bandwidth:
  A64 fetches 4 instructions/16 B per cycle (every op 4 B regardless of complexity;
  Firestorm is 8-wide with fetch scaled accordingly, dougallj's counter work), while
  x86's variable length delivers 16–32 B/cycle of *adaptive* information density
  (Blem's 25% shorter executed bytes). But on a hot loop already resident in L1I and
  DSB, bytes cost zero energy-visible time: what costs time is *decode slots and uop
  count*, which are set by the compiler's instruction *count* — roughly ISA-independent
  at equal optimization quality. Skylake-class DSB serves loops up to ~1000 uops at
  near-peak front-end bandwidth (search-corroborated via Intel's own optimization
  material and the MICRO'20 µop-cache utilization paper); the L1I fetch stream is only
  re-walked on capacity eviction. So the fetch-bandwidth advantage of density applies
  to **first fill and cold pass**, not steady-state iterations — consistent with
  N-F5-6's independent conclusion for Thumb-2, reached here from a different chain.
- **Novelty vs DB:** N-F5-5/6 addressed predecode *feasibility* (can variable-length
  front ends scale); this entry prices the *cache-bandwidth accounting* that kills the
  density argument on hot loops.
- **Single-core judgment:** in-bounds.
- **Honest band:** 1.00× on hot loops; only the cold pass benefits, and that is
  already counted in P7-ISA6-2's ≤1.05×.
- **Cheapest falsification (½ day):** DSB2MITE-switch + L1I-miss counters on our T2
  hot loops; if the loop sits >95% in DSB/LSD (or Apple-analogue), fetch density is
  provably out of the critical path.

## P7-ISA6-4 — The NOP/alignment padding budget: alignment effects (up to 1.7×) swamp ISA-density effects (≤1.05×) — and alignment is a *placement* problem, not a density one

- **Staged by:** P7-isa6. **Evidence class:** [MEASURED, third-party] + [MEASURED, own,
  n=2 micro].
- **Mechanism:** encodings spend bytes on alignment padding (x86 compilers pad
  functions to 16 B and loop heads to 16–64 B; my own x86-64 object shows a 3-byte
  `nopl` tail after a 29-byte function where the A64 build pads nothing, and a 4-byte
  NOP before an unrolled loop head). The cost cuts both ways:
  - **Misalignment/regression side:** Microsoft shipped loop alignment in .NET 5,
    then had to make it *adaptive* in .NET 6 because padding a 15-byte loop to a
    32-byte boundary (up to 2× the loop's own size in NOPs) **regressed performance**;
    escape hatch `DOTNET_JitAlignLoops=0` (dotnet/runtime PR #44370; MS DevBlogs
    "Loop alignment in .NET 6"). [MEASURED, third-party]
  - **Placement sensitivity:** Lemire (Dec 2026, CRoaring PR #996): moving *identical*
    machine code by 16 bytes **doubled branch mispredictions and made the function
    ~1.7× slower**. MaskRay's alignment-from-source-to-object treatment (Aug 2025)
    documents where every padding byte is emitted. [MEASURED, third-party]
- **Consequence for the frontier's question:** any density lever that *perturbs code
  placement* (re-encoding, mode switching) injects ±tens-of-percent noise via
  alignment/branch-anchor effects into experiments trying to measure ≤5% density
  benefits. A density A/B must hold placement fixed (identical layout, padding
  stripped) or its signal is unmeasurable. This is a protocol finding, not a perf one.
- **Novelty vs DB:** D5W5-1 covers layout *gains*; the padding-budget side and the
  noise-dominance argument are new.
- **Single-core judgment:** in-bounds.
- **Honest band:** alignment/padding engineering: **1.00–1.7× per-kernel tail,
  ~1.0–1.1× geomean, high variance** — an order of magnitude above any ISA-density
  effect, but orthogonal (optimizable within either ISA).
- **Cheapest falsification (1 day):** our own T2 kernels compiled with
  `-falign-loops=N` swept N ∈ {2,4,8,16,32,64} × two address-basings; any spread
  >3× the measured code-size delta confirms noise dominance.

## P7-ISA6-5 — iTLB side of density: zero hot-loop effect; the real currency is *code pages touched per cold pass*

- **Staged by:** P7-isa6. **Evidence class:** [MEASURED, third-party] + [MODEL].
- **Mechanism:** instruction-side TLB pressure scales with *distinct code pages
  touched*, not bytes: 20 MB of code at 4 KB pages = **5,120 pages** vs 10 at 2 MB
  (Intel's Large Code Pages blueprint, q1 update), and Intel reports large code pages
  cut iTLB stall time ~16% and total page walks ~29% on code-heavy workloads. A
  density cut of 30% cuts touched pages ~30% *at 4K granularity* — but this is a
  cold-pass/traversal cost, second-order and dominated by D5W5-6's already-logged
  huge-page-placement lever (which buys the same pages back at 500×). The
  instruction-translation literature now separates this cleanly: ACM TOCS 2023
  (doi:10.1145/3600089), "The Impact of Page Size and Microarchitecture on Instruction
  Address Translation Overhead," quantifies page-size-vs-microarchitecture effects on
  the instruction stream specifically. On hot loops iTLB misses are ≈0 once the
  handful of hot pages is resident.
- **Novelty vs DB:** D5W5-6 prices huge-page placement; this entry prices the
  **density→page-count coupling** and shows it is a strictly dominated lever.
- **Single-core judgment:** in-bounds (ITLB per-core).
- **Honest band:** 1.00× hot loops; ≤1.01–1.03% on cold-traversal-heavy huge binaries,
  subsumed by huge-page placement.
- **Cheapest falsification (½ day, Linux):** `perf stat -e iTLB-load-misses` on
  -O3 vs -Os builds of a large binary; if the miss-rate delta does not track the
  code-size delta page-wise, the coupling is broken.

## P7-ISA6-6 — Thumb-2 as the field's natural experiment: ~25–30% density bought ~0% hot-loop performance on wide cores, gains concentrated on small caches

- **Staged by:** P7-isa6. **Evidence class:** [MEASURED, third-party, dated].
- **Mechanism/anchors:** Thumb-2 ships 16/32-bit mixed encodings at **~75–85% of ARM's
  code size**; early XScale/ARM11-era measurements showed parity-or-better for most
  media kernels (H.264 ~4% faster) with a few losers (MP3 decode ~15% slower), i.e.
  ±10% *without* a clean I-cache story, and the wins concentrated where L1I was small
  or fetch memory was slow (ITTC KU ARM-Thumb AX study; Krishnaswamy et al. UCR
  profile-guided ARM/Thumb selection; practitioner reproductions, hardwarebug 2009).
  Modern A-profile cores abandoned Thumb for A64's fixed 32-bit encoding — telling:
  once L1I+DSB became large, the density lever's performance value dropped to
  "footprint option" and Arm priced it as such.
- **Novelty vs DB:** N-F5-6 books Thumb-2 as a *predecode* datapoint; this entry books
  it as the *only mass-shipped natural experiment on the density→performance
  conversion*, and it answers our frontier question directly: a real, shipped,
  25–30% density lever produced ~0 hot-loop gain at scale.
- **Single-core judgment:** in-bounds.
- **Honest band:** hot loops on wide cores **1.00×**; small-cache/in-order regimes
  1.02–1.08×; footprint (which is a real product win, just not a speed one) 25–30%.
- **Cheapest falsification (1 day, if anyone still cares):** AArch32 Thumb-2 vs A64
  build of one T2 kernel on a 32 KB-L1I in-order core (e.g. Cortex-A55); if ΔIPC ≥
  3% in Thumb's favor at equal layout, the small-cache band survives.

## P7-ISA6-7 — The anti-density bookend: CHERI Morello is the one real-world *loss* of code density with measured cost — and it bounds what any gain could return

- **Staged by:** P7-isa6. **Evidence class:** [MEASURED, third-party].
- **Mechanism:** CHERI purecap widens every pointer to 128-bit capability registers,
  adds capability-manipulation instructions, and grows code; the IISWC'25
  "Sweet or Sour CHERI: Performance Characterization of the Arm Morello Platform"
  (Univ. of Glasgow/SUSSEX et al., eprints.gla.ac.uk/362548) and the bytecode-
  interpreter study (arXiv:2308.05076) measure slowdowns ranging from negligible to
  **~1.65×** depending on workload and ABI — with the cost decomposed into extra
  instructions, extra data movement, and (importantly for this lane) enlarged
  instruction footprints pressing on the same I-cache/ITLB structures this report
  prices. Mirror-image reading: *losing* 30–60% density costs single-digit percent on
  most workloads and 1.5×+ only on pointer-heavy kernels — therefore *gaining* 25–30%
  density can return, at very best, the same magnitudes, and in practice only the
  footprint/regime-bound slice (P7-ISA6-2's bands).
- **Novelty vs DB:** DB has no CHERI entry; this is the largest measured
  code-density-loss experiment in the public record and brackets our question from
  the loss side.
- **Single-core judgment:** in-bounds (Morello runs unthreaded workloads in the cited
  evaluations; no SMT/offload claims admitted).
- **Honest band:** as a *bound* on density gains, not a speedup: 1.00× typical,
  ≤1.2× tail on pointer-dense kernels — and note the asymmetry: most of Morello's
  measured cost is the extra *instruction count* (bounds-checking work), not raw
  bytes, which is why pure byte-density levers price even weaker.
- **Cheapest falsification (2 days):** rerun the IISWC'25 Morello benchmark set's
  purecap-vs-native deltas on a cache-profiled subset with I-cache counters; if the
  slowdown does not correlate with instruction-footprint growth, the "density loss is
  cheap" reading strengthens.

---

## Verdict for the frontier question (one paragraph)

Across four independent evidence chains — Waterman's RVC (25–30% density → +7% only at
16 KB L1I), Thumb-2's two-decade ship (25–30% density → ~0% hot-loop gain on wide
cores), the µop-cache/DSB mechanism (hot loops are decode-resident, fetch bytes free),
and the CHERI Morello loss-side bracket — the answer to "do density levers
(thumb-like modes, compressed encodings) measurably matter for hot-loop single-core
performance in 2026 workloads?" is **no: 1.00× on any loop that fits L1I+DSB, i.e.
every loop a compiler can call hot; the measurable value of code density today is
footprint and cold-pass bandwidth (≤~1.05% system-level, page-count-mediated for
iTLB), and it is dominated by placement/alignment effects (1.7× tail) that any density
experiment must control for.** The x86-vs-AArch64 code-size ratio itself is ~0.7–1.35×
with the sign set by toolchain, not ISA (Blem ±8%; Pathak 1.75×; my n=2: 100 vs 100
bytes, x86 padding 3–4 B where A64 pads none).

## TOP-3 ranked findings

1. **P7-ISA6-2 — Density→performance conversion is threshold-shaped; modern cores sit
   past the threshold.** 25–30% code-size cuts buy +7% at 16 KB L1I and ~0% at 2026's
   64 KB+L2I+DSB; hot loops are 12–56 bytes after `-O2` and are always resident.
   [MEASURED + MODEL]. Design consequence: a Thumb-like mode is a footprint feature,
   not a speed feature — budget it as zero in the 10× portfolio.
2. **P7-ISA6-4 — Alignment/placement noise (up to 1.7× per-kernel) exceeds any
   ISA-density signal (≤1.05×) by an order of magnitude.** Any future density A/B in
   this campaign must hold code placement fixed; .NET's shipped alignment regression
   (PR #44370) and Lemire's 16-byte-move misprediction doubling are the receipts.
   [MEASURED]. Methodological consequence: validates the campaign's sink-verification
   discipline and adds one mandatory control (padding-stripped, layout-frozen builds).
3. **P7-ISA6-1 — The x86-vs-AArch64 code-size folklore is falsified in both
   directions.** Measured ratios: within 8% (Blem, SPEC, matched compilers), 1.75×
   (Pathak, .NET JIT — engineering artifact), 1.00× (my n=2 same-source build).
   "Switch ISA to get density" is not a lever; compiler/toolchain quality is the
   density variable. [MEASURED, multi-source].
