# P7-hist4 — Historical frontier, worker 4: Forgotten SIMD/vector machinery

**Worker:** P7-hist4 · **Date:** 2027-01-01 · **Phase 7, frontier wave 1**
**Assigned question:** iWarp, MAX-2, VIS/VIS3 lessons, Cray X1/X2 vector register
semantics, NEC SX-Aurora vector units as single-core references, Larrabee/KNL
legacy — **which vector semantics (mask-based, stride, gather-scoped) would
measurably help our probe/chase/BFS kernel classes if revived in an ISA today?**

## Deconfliction (rule 1 — what is already covered, NOT re-logged)

Grepped `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (4,072 lines, headings +
targeted terms), `phase7/RECONCILIATION.md`, sibling reports `P7-hist1/2/3.md`,
`P7-isa1/2/3.md`, and `phase7/AGENT_LEDGER.md`. Already covered at mechanism
level — **excluded from re-research:**

- **iWarp** — D9H4-7 (systolic register-chain delivery, general code ≈1 op/cycle,
  the fifth absorption-continuum data point). Mechanism closed; my report adds
  only the one uncovered sub-aspect (per-line gather cost statement, HIST4-1)
  and otherwise drops iWarp.
- **NEC SX foreground/background registers** — D9H5-1 (0× new; staging
  validation). **Fujitsu VP reconfigurable RF** — D9H5-2. **SX-9/SX-ACE ADB** —
  D9H5-3 (gather/list-vector staging buffer, subsumption-by-batch falsifier
  already designed). **Hitachi PVP** — D9H5-4. **SX-2/3 scalar calibration** —
  D9H5-7 (scalar path killed the vector industry).
- **AVX-512CD conflict-detection scatter-add** — DB R3 ("honestly mixed").
- **ISA-frontier Phase-7 siblings:** isa1's verdict "all three ISAs ship a
  gather; none ships one that is fast where the campaign's kernels live";
  isa2's SVE2.1 first-faulting loads and deferred-load taxonomy; isa3's custom-datapath regime law. My lane is the **historical vector-ISA semantics**
  calibration of exactly those verdicts — nearest uncovered subtopics chosen
  accordingly: *measured* SX-Aurora irregular-access performance (the external
  existence proof isa1's verdict lacked), Cray X1's masked-gather + mask-analysis
  compaction suite (zero DB coverage — grep `cray x1|cidx|cmprss` → 0), VIS/VIS3
  (grep `ultrasparc|faligndata|vis3` → 0), MAX-2 (grep → 0), and Larrabee's
  gather/permute semantics (grep `larrabee` → 0).

**Method:** 13 web-search attempts (10 successful; 3 HTTP-429 events, backed off
60–90 s per campaign rule) + direct fetch of four primary PDFs (Cray X1 CAL
manual S–2314–50; Larrabwe ACM TOG 2008 paper; Ruby Lee's MAX-2 IEEE Micro
paper; the BTW'19 SX-Aurora workshop paper) and the arXiv VE30 evaluation
(full text extracted and grepped).

## The honest meta-finding

The question's three candidate semantics are **not equally valuable.** The
historical record is unambiguous about which one carries the campaign's kernel
classes: every machine that made irregular (probe/chase/BFS-class) access fast
did so with the **gather-scoped** semantics — gather cost billed per *distinct
cache line*, not per lane (Larrabwe's own performance statement, Cray X1's
masked gather, the VE's LLC→register-direct memory system) — and with
**conflict-handling accumulation** (the VE's `vlfa`, 2023, is the one shipped
ISA instruction ever measured to carry a whole irregular kernel: 14.6× on a
real fluid-dynamics loop). Mask-based semantics helped only when **composed
into the gather** (mask selects which gather lanes execute AND compresses the
offset vector — the X1 suite); as standalone predication it is already
shipping (AVX-512/SVE) and the campaign's own SIMD-probing entries (IMV,
SimdHT) already exploit it. Stride semantics (the one semantics class nobody
asked about first) turns out to be nearly worthless for our kernels — stride
only helps affine regularity, which our kernels by definition lack — the
historical machines all treated it as the cheap baseline, never the lever.
**Revival ranking: gather-scoped ≫ composed-mask > stride.**

---

## Entries

### HIST4-1 — Per-line gather economics: the one vector-semantics clause every fast machine billed memory by the cache line, not the lane
- **Mechanism:** the gathered vector load whose throughput is bounded by
  *distinct cache lines touched*, not lanes: Larrabwe's design statement —
  "The speed of gather/scatter is limited by the cache, which typically only
  accesses one cache line per cycle. However, many workloads have highly
  coherent access patterns, and therefore take **much less than 16 cycles**"
  (Seiler et al., ACM TOG 27(3), 2008) — i.e. the LSU assembles line-locally,
  and lane-coherent gathers are nearly free. Cray X1: hardware gather/scatter
  as a *memory-reference addressing mode* (`vi,type[aj,vk],mm` — vector of
  64-bit offsets, mask-controlled, skipped lanes do not fault; CAL manual
  S–2314–50 §2.5.2). SX-Aurora VE: the LLC is *directly connected to the
  vector register files* (~400 GB/s per core; 16 MB LLC on VE20, 64 MB on
  VE30; 1.79 TB/s effective STREAM on VE30), so list-vector loads ride the
  vector memory path instead of a per-lane load port (Pietrzyk et al., BTW
  Workshop 2019; Takahashi et al., arXiv:2304.11921, 2023). The x86 contrast
  is the measured ceiling: AVX-512 gathers execute ~2 elements/cycle
  (Skylake-class, secondary measurements — SO/Colfax-class sources, flagged)
  because each lane issues an independent load.
- **Novelty vs existing DB:** isa1's P7-ISA-6 observed modern gathers are slow
  where our kernels live but had no external existence proof of a fast gather.
  This entry supplies it: three independent machine generations converged on
  "bill the line, not the lane" as the enabling clause, and the DB has no
  entry for that semantic statement.
- **Evidence class:** [ACADEMIC primary (TOG paper)] + [VENDOR primary (CAL
  manual)] + [ACADEMIC, author-measured (arXiv VE30, STREAM numbers)] — the
  AVX-512 2-elem/cycle figure is secondary and flagged as such.
- **Single-core judgment:** fully single-core (one VE core, one X1 SSP, one
  Larrabwe core). Directly on our BFS class: CSR-adjacency gathers and
  probe-index gathers are exactly lane-coherent-bursty patterns (adjacency
  lists of nearby vertices hit shared lines); the L7 regime law says probe
  workloads are miss-throughput-bound — a per-line-billed gather raises
  miss-throughput by assembling lines in the LSU instead of serializing lanes
  on the load port.
- **Honest band:** segment-level only. On gather segments of CSR-BFS and
  index-probe kernels: [MODEL, anchored] ~2–5× over per-lane gathers *on that
  segment* — derived from the lane-vs-line arithmetic (16 lanes → ~1 cycle per
  locally-coherent line vs 8–16 cycles per-lane), NOT end-to-end. Never
  multiply with layout or batch levers (Law-2 saturation regime — same
  memory-parity bottleneck, max() not product).
- **Cheapest falsification (1–2 days):** microbenchmark on our M-series core:
  16-lane gather from indices with controlled *distinct-line counts* (1, 4, 8,
  16 lines per 16-lane gather) vs lane-shuffled indices. If throughput scales
  with distinct lines rather than lanes on any shipping ISA (Apple AMX
  intrinsics / AVX-512 / RVV), the per-line clause is already latent and the
  ISA-revival question becomes a compiler-visibility problem instead.

### HIST4-2 — The Cray X1 mask-analysis compaction suite: mask-based semantics *composed with* the gather, not parallel to it
- **Mechanism:** the X1 ISA (CAL manual S–2314–50, primary) shipped a complete
  masked-compression pipeline: 64-bit **VM masks** control both elemental ops
  *and memory references* (masked gather/skip is fault-free); mask-analysis
  instructions **`first()`, `last()`, `pop()`** (mask → leading-element index /
  popcount); **`cidx()`** (mask → compressed index vector, count = set bits);
  **`cmprss()`** (compress vector); and **`scan()`** (mask + stride → prefix
  offsets, documented use: "constructing gather/scatter offset vectors for
  compression and expansion"). The composition: a probe loop's hit mask
  becomes a compressed index vector which *is* the gather offset vector for
  the next phase — mask, compaction, and irregular access form one continuous
  in-register chain. Vector element indexing from scalar registers is also an
  addressing mode (element access to V registers without a move instruction).
- **Novelty vs existing DB:** zero coverage of Cray vector *semantics* (grep
  `cray` in phase6 DB → only incidental mentions; nothing on X1). Distinct
  from R3 (AVX-512CD conflict *detection* — a different semantics) and from
  isa2's SVE LDFF1 (fault-suppression, not compaction composition).
- **Evidence class:** [VENDOR primary, shipped silicon 2002–2005] — the manual
  defines the semantics; no independent measured microbenchmark of the
  compaction chain exists (flagged).
- **Single-core judgment:** fully. This is the ancestor blueprint of SVE
  `COMPACT` + `INCP`/predicate-as-counter and AVX-512
  `VPCOMPRESSD`+`KORTEST` chains — but the modern revivals shipped the pieces
  *separately*, and the measured price map shows where the composition tax
  went: in-register compress is fast, **store-side compress is microcoded on
  Zen 4 (142 cycles measured by Lemire, 2025)** while Intel's is fast —
  i.e. the X1-style *register-resident* mask→index→offsets chain is the part
  the revivals priced cheaply, and the memory-adjacent part is where
  implementations diverge 100×.
- **Honest band:** the revival is already partially shipped, so the *revival*
  band is ~1.0× (use COMPACT/VPCOMPRESSD today). The uncovered remainder is
  the **one-instruction mask-to-gather-offset feed**: [MODEL] 1.1–1.3× on
  BFS frontier-building segments vs a two-instruction COMPACT+ARITH chain —
  small, and bounded by the campaign's own measurement that
  layout-unlocks-SIMD (1.48× contiguous) already sets the SIMD segment ceiling
  on these kernels.
- **Cheapest falsification (1 day):** implement the BFS frontier update in
  three arms on AVX-512: (a) scalar tail, (b) mask + VPCOMPRESSD + separate
  gather, (c) hand-fused mask→index→gather chain (intrinsics emulating
  `cidx()`+gather). If (c) − (b) < 5% of segment time, the X1 composition is
  software-reachable and closed as subsumed; if > 15%, the fused ISA affordance
  is a genuine gap worth naming in the ISA lane.

### HIST4-3 — `vlfa`: conflict-handling vector load-accumulate, the one shipped instruction ever measured to carry a whole irregular kernel
- **Mechanism:** the VE30 (next-gen SX-Aurora, 2023) introduced `vlfa` — a
  vector load-from-list instruction that performs the gather *and the indexed
  accumulation with overlap (conflict) resolution in hardware*, replacing the
  compiler's `list_vector` idiom (gather + scalar-side conflict correction).
  Measured (Takahashi et al., arXiv:2304.11921): **3.48× faster than
  `list_vector` and 4.72× faster than scalar-only** at 4/32 overlapping
  indices; degrades past ~8 overlaps and below scalar at >20 identical indices
  — an honest, characterized conflict-degree envelope; a real
  fluid-dynamics indexed-accumulation loop went **175.6 s → 12.0 s = 14.6×**
  from this one instruction's availability.
- **Novelty vs existing DB:** this is the *positive* calibration DB entry R3
  lacks — R3 records AVX-512CD conflict detection as "honestly mixed";
  `vlfa` is conflict-resolution-with-accumulation as the primary irregular-
  memory answer of a shipping ISA, with third-party measured numbers and an
  explicit overlap-degree cliff. No DB entry covers `vlfa` (grep → 0).
- **Evidence class:** [MEASURED, third-party, primary paper] — the strongest
  evidence class in this report.
- **Single-core judgment:** fully (VE core = single core, 16 of them share
  LLC/HBM; the microbenchmark is per-core). Directly on our scatter-add /
  hash-join-build / BFS-frontier-reduction classes: the campaign's C4
  hash-join and the C2 perfect-hash line both end in
  gather-then-accumulate-with-duplicate-keys — `vlfa` is exactly that
  primitive with the conflict problem made an ISA concern instead of a
  serialization concern.
- **Honest band:** on the affected segment, [MODEL, anchored on the VE
  measurements] ~2–5× for low-duplicate-key index streams (our KV/hash-join
  probes are usually low-overlap); **crosses below 1× (use scalar) past ~20/32
  duplicates** — the envelope must be profiled, not assumed. End-to-end on our
  kernels: unknown; the 14.6× real-kernel number is the vendor-favorable
  shape, and C2's Law-3 result (probe *deletion* 4.58× marginal) still
  outranks any latency-buffering ISA affordance per the composition laws.
- **Cheapest falsification (1 day):** software emulation in the E2f/C4
  harness: software-conflict-detected gather-accumulate (per-element load +
  duplicated-key correction) vs the plain batched form, sweeping duplicate-key
  rate 0→60%. If software correction within 1.2× of plain batch everywhere,
  the instruction is subsumed by the existing batch lever; if the correction
  tax exceeds 2× at moderate overlap, the hardware conflict unit earned its
  transistor count — a new DB datum.

### HIST4-4 — The long-vector graph existence proof (and its honest baseline audit): BFS/SSSP/PageRank vectorize on gather-friendly ISAs, by 4–14× — against baselines the campaign has already audited as soft
- **Mechanism/record:** three independent graph-on-VE studies: VGL (J.
  Supercomputing 2021) reports BFS/CC up to **14× vs Ligra/Galois/GAPBS**;
  the Lobachevskii J. Math. 2019 shortest-paths/PageRank work reports **15×
  vs Skylake, 5× vs NVGRAPH(Pascal)**; IPDPSW 2024 ("Graph Computing on Long
  Vector Architectures (Yes, It Works!)") reports **~4× on BFS/CC, ~20× on
  PageRank vs CPU**, and matches-or-beats *other vector implementations* by
  ~2× on average — with a graph representation designed for the long-vector
  ISA. The VE mechanism package: 64 vector registers × 256 elements × 8 B
  (**2 KB per register — the register file *is* an L1**, 128 KB of
  register-resident working set), list-vector loads, and the LLC-to-VR direct
  path (HIST4-1).
- **Novelty vs existing DB:** the DB's graph-SIMD entries are x86-centric
  (D6b-2 SWAR-BFS, D7c IMV probing, F3 GraphBLAS-negative). No entry records
  that a *vector ISA with fast list loads* has a shipped, third-party-measured
  graph processing record at all.
- **Evidence class:** [ACADEMIC, author-reported] — baselines are multicore
  CPU frameworks (Ligra/Galois are parallel) or vendor-favorable single
  comparisons; per the campaign's own GraphBLAS audit rule (F3: runtime
  wins = representation wins), these numbers embed representation + ISA +
  baseline softness and must not be quoted as ISA effect alone.
- **Single-core judgment:** the VE is single-core-relative (one core does the
  traversal), but several baselines are multicore — the honest transferable
  claim is narrower: *long-vector semantics (huge VRs + line-billed gathers)
  make BFS's frontier phase vectorizable where x86 ISA gives no such
  affordance*, consistent with our own finding that CSR+SIMD wins big only
  after layout (1.48× contiguous).
- **Honest band:** ISA-effect share after subtracting representation (CSR
  forms are used by all three studies): [MODEL, anchored] the vector-ISA share
  plausibly 1.5–3× of the quoted 4–14×; the rest is baseline softness and
  representation. Dropped from any composed claim; recorded as calibration.
- **Cheapest falsification (2 days):** re-run the campaign's F3 harness arm
  (tuned CSR BFS) against a register-blocked CSR variant that emulates the
  "register file as L1" trick (keep the active frontier's adjacency window in
  2 KB of NEON registers, stream gather indices through); if the register-
  block variant recovers most of the gap, the VE graph wins are
  software-extractable and the ISA share collapses.

### HIST4-5 — VIS/VIS3/VIS4: the zero-new-state vector ISA, alignment-by-one-instruction, and the in-register address-transform idea
- **Mechanism (three uncovered lessons from the UltraSPARC line):** (a)
  **FP-register-shared vector state** — VIS defined all vector ops on the
  existing FP register file with zero new architectural registers (Oracle
  SPARC SAM/Assembly Reference; Gwennap, MPR Dec 1994): a full SIMD extension
  bought for RF-budget zero. (b) **`FALIGNDATA`** — arbitrary byte-alignment
  extracted from a register pair under a GSR offset field: one instruction
  covers the alignment cases that otherwise need shuffle trees. (c)
  **`EDGE8/16/32` masks** — a scalar-controlled per-op mask for boundaries,
  the per-op (not per-bits) ancestor of predicated memory ops. VIS4 (SPARC
  M8, OSA2017) added 64-byte load/store and sum-of-products — the widest
  memory-op granularity ever shipped on a CPU ISA. The `ARRAY8/16/32`
  instructions perform **coordinate→blocked-address transformation in
  registers** — the idea of transforming *indices* in the register file
  instead of transforming memory traffic.
- **Novelty vs existing DB:** grep `ultrasparc|visual instruction|faligndata`
  → 0 prior entries. The lesson worth keeping is (a)+(c) as a packaging
  datum and the ARRAYx idea as the one genuinely unabsorbed semantic
  (in-register index transformation).
- **Evidence class:** [VENDOR primary (Oracle manuals)] + [ACADEMIC, MPR
  review] — no independent performance microbenchmark of the specific
  instructions (flagged); VIS-era measured records are workload-ancient.
- **Single-core judgment:** fully. (a) is directly relevant to the campaign's
  single-core constraint economics: if a revived vector semantics must cost
  zero new architectural RF, VIS is the proof it can be done (and its
  successor lesson: SVE/SSE both paid for separate state and suffered the
  transition taxes). The ARRAYx index-transform maps weakly onto our kernels
  (our gathers are pointer-, not coordinate-driven).
- **Honest band:** ~1.0× as a direct lever (all pieces absorbed or
  workload-mismatched); the zero-new-state packaging lesson is [THEOREM-class
  design constraint, not a speedup]. ARRAYx-class index transformation:
  [SPECULATIVE] <1.05× on probe kernels.
- **Cheapest falsification:** none needed for the closures; for the ARRAYx
  idea: ½ day attempting an in-register transform of hash-bucket indices
  (deinterleave tag/slot bits with VPCLMULQDQ/shr-merge tricks) vs memory-side
  struct splitting — if the software fixup wins on our probe kernel, the
  "transform indices, not memory" semantic earns an ISA-naming slot.

### HIST4-6 — MAX-2's minimal-permutation completeness law: two rearrangement instructions (MIX + PERM) + a shift-pair covered the practical shuffle space
- **Mechanism:** Ruby Lee's MAX-2 (IEEE Micro 1996, primary): the PA-RISC 2.0
  designers added **only two data-rearrangement instructions** — `MIX`
  (even/odd interleave from a register pair) and `PERMH` (any 16-bit subword
  permutation) — plus a register-pair **shift-right-pair** for arbitrary
  alignment, arguing these three cover practical multimedia alignment and
  rearrangement with minimal decode area. This minimal completeness was later
  vindicated by absorption: x86's PALIGNR/SSSE3 palignr (alignment),
  PAVGB-style mixes, and ultimately full VPERMB — every modern shuffle unit
  implements MAX-2's argument at finer granularity.
- **Novelty vs existing DB:** grep `max-2|perm|pa-risc` → 0 entries; the DB's
  shuffle/cross-lane lane has no design-economy law recorded.
- **Evidence class:** [ACADEMIC primary (Lee, IEEE Micro 1996)] + [ACADEMIC,
  absorption verdicts from shipped ISAs — the replication is structural, not
  numeric].
- **Single-core judgment:** fully. The transferable content for *this
  campaign* is a **design-economy law for any revived vector semantics**
  (HIST4-2/HIST4-1 proposals): permutation completeness is affordable at
  16-bit granularity via 2–3 instructions; do not budget a crossbar for
  shuffle fancy. For our kernel classes directly: ~1.0× — our bottlenecks are
  memory-parallelism, not lane rearrangement (the DB's measured SIMD-probing
  entries confirm horizontal ops are not the binding cost).
- **Honest band:** ~1.0× on probe/chase/BFS. Value: constraint law only.
- **Cheapest falsification:** none (design-law entry); audit check = confirm
  no campaign kernel's PMU profile is shuffle-port-bound (EV-2 unlock
  prerequisite).

### HIST4-7 — The VE's cache-as-staging-buffer topology: the hardware endpoint of the SX staging law, one level up from the ADB
- **Mechanism:** D9H5-1 recorded NEC's two-level register file as the staging
  law; D9H5-3 recorded the ADB as its software-assigned gather buffer. The
  SX-Aurora VE is the *third* endpoint of the same law, one level up: the
  shared LLC (16→64 MB) is wired **directly to the vector register files**
  (~400 GB/s per core), is **not coherent with the host**, and effectively
  *is* the staging buffer — vector loads/stores stream through it with no
  per-lane load-port arbitration (Pietrzyk et al. BTW'19; Takahashi et al.
  arXiv:2304.11921). Measured consequences: 1.79 TB/s effective STREAM
  (VE30); the BTW study also measured the VE's small-buffer (cache-resident)
  behavior and found read-intense tasks stall where data exceeds LLC — the
  VE has no L1/L2 below its register file, so *residency is binary*: VR or
  LLC-stream or HBM.
- **Novelty vs existing DB:** D9H5-3's falsifier predicted ADB ≈ batch
  (subsumption). The VE topology is the nearest uncovered piece: the staging
  structure moved into the *cache*, with the coherency tax deleted — the one
  hardware form of the campaign's C3 residency-composition law (batch multiplies
  residency requirements) that actually shipped.
- **Evidence class:** [ACADEMIC, author-measured (two independent studies)]
  + [VENDOR].
- **Single-core judgment:** per-VE-core fully; the 16-core LLC sharing is
  excluded from all ratios. The regime lesson is the valuable part: a core
  with **no private cache below its register file** converts the campaign's
  C3 law (layout × batch residency multiplication) into a binary scheduling
  problem — exactly the regime the L7 law distinguishes (miss-throughput- vs
  latency-bound). For our kernels the transferable judgment: our probe class
  lives in the L1/LLC residency regime where the VE shape *cannot* help (it
  has no such tier); the dependent-chase class might — but the VE's scalar
  unit is an order of magnitude off (D9H5-7), so the chase fraction would
  dominate.
- **Honest band:** ~1.0× transfer; value is the regime-topology calibration
  (third shipping endpoint of the staging law; second data point that deleting
  cache tiers below the register file buys bandwidth and loses the latency
  tier our chase class needs).
- **Cheapest falsification:** none new — D9H5-3's 2–4 h ADB-emulation
  falsifier covers the mechanism; add one arm: staging buffer sized at
  LLC-capacity vs register-capacity to test which staging granularity the
  batch lever actually needs.

---

## Explicitly dropped / unverifiable (disclosed)

- **VGL 14× / Lobachevskii 15× / IPDPSW 20× PageRank absolute numbers:** baselines
  are multicore frameworks or un-audited single-socket runs; recorded as
  calibration only (HIST4-4), never as ISA effect, per the campaign's F3 rule.
- **"Skylake gathers = 2 elements/cycle":** Stack Overflow/Colfax-grade
  secondary; used only as the qualitative per-lane contrast, flagged.
- **Cray X2 MaxVL = 128:** from a Springer encyclopedia entry + SC'07
  BlackWidow paper title/abstract only; primary manual not fetched this
  session — flagged secondary, excluded from quantitative claims. The X2's
  distinctive register semantics (unified 32 VRs, 64-bit elements) are
  catalogued but produced no separate entry: its novelty over X1's semantics
  (which are primary-sourced here) could not be verified this session.
- **iWarp:** mechanism-level coverage exists (D9H4-7); no uncovered
  sub-aspect survived deconfliction beyond the gather-cost statement folded
  into HIST4-1.
- **VIS4 64-byte load/store measured performance:** specification exists
  (OSA2017), no independent measurement found — dropped as a performance
  claim, kept as a packaging datum.
- **Any composed-multiplication arithmetic across these entries:** none
  performed. All bands are segment-level [MODEL] or measurement-anchored
  [MEASURED]; the composition laws (max-not-product, Law-2 saturation) apply
  across every pairing above and are respected in the TOP-3.

## TOP-3 for the 10×-single-core question

1. **Per-line gather economics (HIST4-1)** — the gather-scoped semantics with
   three-machine convergence: bill gathered loads by distinct cache line, not
   lane (Larrabwe's stated design + Cray X1's masked-gather addressing mode +
   the VE's LLC→VR direct path). This is the single semantics change that
   attacks our measured miss-throughput-bound probe/BFS regime at its actual
   bottleneck (line assembly in the LSU), with an honest segment band of
   ~2–5× [MODEL, anchored]. Cheapest falsifier: the distinct-lines-per-gather
   microbenchmark (1–2 days, no new hardware).
2. **`vlfa`-class conflict-handling gather-accumulate (HIST4-3)** — the one
   shipped ISA instruction third-party-measured to carry a whole irregular
   kernel (14.6× real fluid-dynamics loop; 3.48× over the compiler idiom),
   with a characterized duplicate-rate cliff. Supplies the positive
   calibration the DB's AVX-512CD entry (R3) lacks; falsifier is the
   software-emulation sweep in the C4/C2 harness (1 day).
3. **The X1 mask→compressed-index→gather-offset composition (HIST4-2)** —
   mask-based semantics help our kernels *only when fused into the gather*
   (mask selects lanes AND produces the next phase's offset vector); the
   modern partial revival (VPCOMPRESSD/COMPACT) prices the register-resident
   part cheaply but diverges 100× at the store-adjacent part (Zen 4's
   microcoded compress-store). Cheapest falsifier: the three-arm BFS frontier
   experiment (1 day) to decide whether the fused affordance is worth an ISA
   proposal or is already software-reachable.

**Ranking rationale:** (1) > (2) because per-line billing attacks the
campaign's dominant measured regime (miss-throughput) while `vlfa` attacks
the conflict-accumulation sub-class; (2) > (3) because it has the strongest
evidence class (third-party measured, shipping silicon); (3) is bounded by
the campaign's own layout-unlocks-SIMD ceiling on these kernels.

## Sources (primary where fetched)

- Cray Assembly Language (CAL) for Cray X1 Systems Reference Manual, S–2314–50
  (full PDF fetched: hack.org/~mc/texts/cray-x1-assembly.pdf) — VL/VM/element
  indexing, masked gather/scatter, cidx/cmprss/scan, first/last/pop.
- Seiler, Carmean, Sprangle, Forsyth et al., "Larrabee: A Many-Core x86
  Architecture for Visual Computing," ACM TOG 27(3), 2008 (full PDF fetched:
  tomforsyth1000.github.io/larrabee) — predication, gather/scatter one-line-
  per-cycle statement, register swizzle.
- Ruby B. Lee, "Subword Parallelism with MAX-2," IEEE Micro 16(4), 1996
  (full PDF fetched: Princeton rblee mirror) — MIX/PERM/shift-pair minimalism.
- Takahashi et al., "Performance Evaluation of a Next-Generation SX-Aurora
  TSUBASA Vector Supercomputer," arXiv:2304.11921, 2023 (full PDF fetched) —
  VE30 architecture, `vlfa` microbench (3.48×/4.72×, overlap cliff), 14.6×
  real kernel, STREAM 1.79 TB/s, LLC 64 MB.
- Pietrzyk, Habich, Damme, Lehner, "First Investigations of the Vector
  Supercomputer SX-Aurora TSUBASA as a Co-Processor for Database Systems,"
  BTW Workshopband (LNI), 2019 (full PDF fetched) — LLC→VR direct connection
  (~400 GB/s/core), 16 MB LLC, 3 TB/s LLC bandwidth, cache-residency behavior.
- VGL: J. Supercomputing 2021 (doi:10.1007/s11227-020-03564-9); Lobachevskii
  J. Math. 2019 (doi:10.1134/S1995080219110039); "Graph Computing on Long
  Vector Architectures (Yes, It Works!)," IPDPSW 2024
  (doi:10.1109/IPDPSW63119.2024.00169) — abstracts/snippets only, flagged.
- Oracle SPARC Assembly Language Reference Manual (VIS extension chapters);
  UltraSPARC IIIi User's Manual (cr.yp.to mirror) — FALIGNDATA/EDGE8/ARRAYx
  semantics; MPR Dec 1994 (Gwennap, ardent-tool mirror) — VIS design context.
- Lemire, "AVX-512 gotcha: compress to memory on Zen 4" (lemire.me, Feb 2025)
  and "Fast bitset decoding using AVX-512" (May 2022) — measured compress
  price map; Colfax Research Skylake AVX-512 analysis; SO #21774454 (gather
  implementation — secondary, flagged).
- Springer "Cray Vector Computers" encyclopedia entry + ResearchGate SC'07
  BlackWidow record (X2 MaxVL 128 — secondary, flagged).
