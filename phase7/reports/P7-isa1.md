# P7-isa1 — Frontier: ISA & HW/SW co-design — SME2 / AVX10 / RVV 1.0 convergence

**Worker:** P7-isa1 (Phase 7, wave 1). **Date:** 2027-01-01.
**Inputs read first (per rules):** `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (ISA-relevant
entries), `phase7/RECONCILIATION.md`, plus the prior ISA lane reports
(`phase5/f5a_isa.md`, `phase5/s4_supercomputers.md`, `phase6/d9-hist5.md`).

## Deconfliction header

**Already in the DB — not re-logged here:**
- SVE/RVV VLA, AMX/SME tiles, scatter/gather+mask, dual-ISA translation — catalogued
  as **unpriced baselines** (phase4 `NOVELTY_DB.md` ISA line; phase4
  `d7_interaction_graph.md`; phase5 `f5a_isa.md` "already catalogued — do not re-log"
  list).
- Vector-ISA history absorptions: Fujitsu VP list-vectors/masks, chaining (phase6
  d9-hist5 — explicitly "not logged" as baselines).
- Gather/scatter as a *measured* campaign result: the campaign's own NEON-only finding
  that BFS's post-CSR loop is dominated by a random `dist[]` gather with **no NEON
  gather available on this ISA** (C1-1, phase6) — a campaign measurement, not a
  literature entry; I build on it, not re-log it.
- Hand- vs auto-vectorization de-rating (D10-xdom4, phase6) — extended, not re-logged.

**What is new in this report:** every prior ISA entry in the DB is either a *baseline
citation* or *pre-silicon*. Nobody priced what the newest shipped vector/tile ISAs
actually deliver **in measured hardware** (Apple M4 = SME1; A19 Pro-class = SME2;
SpacemiT K1 = RVV 1.0), and nobody asked the "missing primitive" question against the
campaign's own workload classes (hash probes, BFS/CSR, dependent chains). That gap is
filled here. Entries carry new IDs `P7-ISA-*`.

**Search log:** 11 web-search attempts, 8 returned results, 3 rate-limited (429) with
30–60 s backoffs per the rules. Three attempts failed to surface the "Direct-to-Data
(D2D): off-chip gather" paper I believed existed (Canakci et al.); per the rules that
citation is **dropped as unverifiable this session** (see P7-ISA-7). Search-engine
summaries were treated as secondary sources: numbers below carry the underlying
primary artifact (arXiv ID / vendor page) wherever one was surfaced, and are labeled
[MEASURED, third-party] with the caveat that I read the search layer, not the full
PDF, for most of them.

**Single-core purity:** all findings below are single-thread, single-core results
(the SME2 ExecuTorch numbers are explicitly "on a single CPU core"); no SMT/cluster/
offload claims were admitted.

---

## P7-ISA-1 — SME on Apple M4: the tile-ISA class finally has a measured price — and it is a GEMM-only price

- **Staged by:** P7-isa1. **Evidence class:** [MEASURED, third-party academic — arXiv:2409.18779, "Hello SME!", FSU Jena, SC'24 Workshops; secondary-source read].
- **Mechanism:** SME's ZA tile is an architectural 2D accumulator: outer-product
  instructions accumulate directly into the tile, deleting the per-iteration
  vector-register writeback and reduction traffic that bounds NEON/SVE GEMM. On the
  M4's P-core the paper measures **501 GFLOPS FP32 via FMLA, a ~16× uplift over
  single-vector (SSVE) streaming-SVE mode** [MEASURED, third-party].
- **Novelty vs DB:** the DB carries "AMX/SME tiles" only as an unpriced ISA baseline
  (phase4 line; phase5 f5a; phase6 d12-alt3 cites it "for the consistency rule" with
  no numbers). This is the first measured price of the class on shipping silicon.
- **Single-core judgment:** compliant — one core's tile unit, one thread.
- **Honest band:** the win exists **only where the loop body is dense outer-product
  work**. The campaign's kernels (hash probes, BFS, dependent chases) have no FMA-
  dominant inner loop; for them the honest band is **~1.0×** — the tile datapath has
  no gather path into ZA, so the class that the DB kept as "ISA baseline" is now
  *measured-irrelevant* to the campaign's workload classes, not merely unpriced. The
  band matters for T3: any legacy binary's GEMM/conv segments get the SME multiplier
  for free via a future toolchain; nothing else does.
- **Cheapest falsifier:** none needed for the number (third-party measured, two
  independent repos exist: `tzakharko/m4-sme-exploration`, `scalable-analyses/sme`).
  Relevance falsifier already run by the campaign: the E3.0 census (phase6) shows the
  hot loops of our kernels are probe/chase-shaped, not FMA-shaped — the ~1.0× band on
  our classes follows from our own census.

## P7-ISA-2 — SME2 in shipped silicon (A19 Pro-class, 2026–27): measured 2–4× on regular kernels, vendor-measured

- **Staged by:** P7-isa1. **Evidence class:** [MEASURED, vendor, secondary-source read — Arm community blogs; PyTorch/ExecuTorch blog]. Shipping-silicon claim: A19 Pro confirmed SME2-class; M5 family reported SME2; **caveat:** one search source lumped M4 into "SME2" — M4 is SME1 per the Hello SME paper; treat the exact SME2-vs-SME1 SKU map as [SPECULATIVE] where the sources disagree. Fujitsu Monaka (SME2 server part) had **not shipped** as of this session [MEASURED-status of *absence*: consistent across sources].
- **Mechanism:** SME2 adds multi-vector (2/4-register) arithmetic and memory ops,
  ZT0 lookup-table state, and non-temporal multi-vector loads — throughput on the
  same tile idea, plus lower per-op instruction overhead.
- **Measured numbers (all vendor-reported, single core where stated):**
  DSP/signal-capture kernels on a Dimensity 9500-class part: **2.14–2.42× vs NEON**
  (3.59 ms → 1.58 ms per capture) [MEASURED, vendor]. ExecuTorch/XNNPACK on-device
  inference, single CPU core: **INT8 1.83× (556→304 ms), FP16 3.9× (1,163→298 ms)**
  [MEASURED, vendor].
- **Novelty vs DB:** first entry in the DB with measured numbers from *shipping*
  SME2 silicon; the "2–3× over NEON for vectorizable workloads" folklore now has a
  vendor-measured band on two workload families.
- **Single-core judgment:** compliant (the FP16 number is explicitly single-core).
- **Honest band:** 1.8–4× on regular, dense, predictable-access kernels — the same
  class boundary as P7-ISA-1. **0× on the campaign's probe/chase kernels**: none of
  the measured wins involves an irregular access; multi-vector loads widen
  *contiguous* streams, which the campaign's layout-unlocks-SIMD law already
  monetizes in NEON (measured 1.48× contiguous vs 1.02× chained — SME2 does not
  change that law, it scales its constant).
- **Cheapest falsifier:** ½ day — rerun the campaign's c5 ladder's SIMD stage as an
  SME2 multi-vector variant on an A19 Pro / M5 (if one is reachable) and check the
  contiguous-vs-chained ratio stays ~1.5:1.0 (Law 1's shape) rather than improving
  the chained case. If SME2's multi-vector loads lift the *chained* case, Law 1's
  coefficient needs a regime note.

## P7-ISA-3 — SME2 LUTI: the one new primitive shaped like a campaign kernel — and why it still misses

- **Staged by:** P7-isa1. **Evidence class:** [MEASURED, vendor — Arm SME2 architecture spec + learn.arm.com LUTI paths; shipped on SME2 parts].
- **Mechanism:** ZT0 is a 512-bit architectural table register; **LUTI2/LUTI4** take
  packed 2-bit/4-bit indices from Z registers and emit the selected table entries
  expanded into Z registers, feeding SDOT/SMOPA directly. This is a *lookup table
  resident in the register file, indexed per-lane* — structurally the closest thing
  any of the three ISAs ships to the campaign's perfect-hash/C2 work-deletion shape
  (C2-1, phase6: 4.58× marginal from deleting probe work).
- **Novelty vs DB:** no DB entry covers register-resident table lookup as an ISA
  primitive (TBL/TBX and vrgather are catalogued only implicitly inside the
  vector-ISA baseline line, without the LUTI indexing framing).
- **Single-core judgment:** compliant — pure per-core datapath.
- **Honest band:** as shipped, **~1.0× on campaign kernels**. The index width is the
  wall: LUTI4 addresses a 16-entry table (4-bit index); hash probes and CSR neighbor
  gathers index 10⁶-entry tables. LUTI is a *decode* primitive for packed low-bit
  payloads, not a *probe* primitive. Its significance is the pattern: an ISA-provided
  register-resident lookup exists, and the gap between it and what the campaign
  needs (16-bit+ indexed lookup into an L1-resident table, per-lane) is exactly one
  architectural constant (index width) — a concrete, nameable "missing primitive"
  candidate for the convergence survey question (see P7-ISA-7).
- **Cheapest falsifier:** ½ day — take the C2 perfect-hash probe's final
  verification stage (small fingerprint/dictionary compare after the hash) and check
  whether its table fits 16 entries per 512-bit ZT0. If the fingerprint stage maps
  (e.g., 4-bit fingerprint → 16-entry validity/verify table), a measurable SME2-arm
  exists; if not, the entry stands at ~1.0× and LUTI is logged as pattern-only.

## P7-ISA-4 — AVX10.2: the x86 side of the "convergence" has zero measured single-core data

- **Staged by:** P7-isa1. **Evidence class:** [SPECULATIVE/vendor-spec for performance; MEASURED-status-of-absence for silicon]. Sources: Intel AVX10.2 architecture specification (public PDF, rev. Jan 2026); Hot Chips 2026 coverage (Chips and Cheese; Tom's Hardware).
- **Mechanism (what it actually is):** AVX10.1 adds **no new instructions** — it is a
  rebrand/superset of the AVX-512 subset legacy (F/CD/VL/DQ/BW/IFMA/VBMI/VBMI2/
  BITALG/VNNI/GFNI/VPOPCNTDQ/VPCLMULQDQ/VAES/BF16/FP16) under one EVEX-based
  cross-product banner. AVX10.2 adds FP16/FP8 conversion+dot instructions, 8-bit
  integer MAC (`vpdpbsud`-class), new FP compare helpers, and 256-bit static-rounding
  encodings — an ML/media refresh, **no memory-ordering, no gather, no indexing
  innovation**.
- **Silicon status (as of this session, 2027-01-01):** no shipping AVX10.2 part;
  Diamond Rapids (2H 2027) and Nova Lake are the announced vehicles; 512-bit vector
  support returns at Nova Lake [all vendor-announced, unshipped].
- **Novelty vs DB:** the DB's dual-ISA-translation and convergence mentions never
  recorded the *asymmetry*: as of today the SME2 side of the convergence has
  shipping silicon with measured kernels (P7-ISA-1/2), RVV 1.0 has shipping silicon
  with independent measurements (P7-ISA-5), and the AVX10 side has **nothing
  measurable** — every "AVX10 performance" number in circulation is a projection.
- **Single-core judgment:** compliant but empty — no single-core measured claim
  exists to admit.
- **Honest band:** undefined by construction; the honest statement is **"no data"**,
  not a band. The convergence narrative ("the ISAs are converging") is currently
  one-part-silicon, two-parts-paper.
- **Cheapest falsifier:** parked until Diamond Rapids/Nova Lake silicon ships; then
  rerun the campaign's c1 ladder's SIMD arms under AVX10.2 intrinsics (one day).

## P7-ISA-5 — RVV 1.0 on real kernels: measured, and the measurement is about the *core*, not the ISA

- **Staged by:** P7-isa1. **Evidence class:** [MEASURED, third-party academic — arXiv:2608.28097 "Great Expectations: Benchmarking the Real-World Performance of RVV 1.0 in HPC"; arXiv:2605.10860 "Closer in the Gap"; RISE project SpeexDSP report; secondary-source read].
- **Mechanism/numbers:** on shipping RVV 1.0 parts (SpacemiT K1/X60 class): BLAS
  efficiency **30–50% of peak** on most RVV platforms (load-store port contention,
  memory bandwidth); in-order cores make *static scheduling* the bottleneck — Clang
  21 vs GCC 15 SGEMM **2.4× vs 1.85×** on the same ISA, and vectorized STREAM can
  **regress** vs scalar under unsuitable memory-access ordering; tuned BLIS on the
  newer K3 reaches 75–80% FP64 peak. Real-kernel wins exist: SpeexDSP resampler
  **3.59–3.71×** under RVV [MEASURED, third-party].
- **Novelty vs DB:** the DB has RVV only as a VLA/masking baseline; this is the first
  entry recording that RVV 1.0's measured real-kernel performance is dominated by
  *implementation and scheduling quality*, with the ISA's state-based control
  (vsetvl/LMUL) neutral-to-helpful — i.e., the RVV 1.0 "convergence" datapoint
  measures the compiler, not the ISA.
- **Single-core judgment:** compliant (single-core in-order parts).
- **Honest band:** for the campaign: **T3 relevance only, and negative-leaning** —
  if the T3 pipeline (DBT/SCRIBE/PreFix) ever targets RVV in-order parts, vector
  codegen is a *gamble* (can regress), reinforcing the campaign's existing
  hand-vectorization de-rating (D10-xdom4) with a second, cross-ISA data point. On
  the campaign's M-series rig: 0×.
- **Cheapest falsifier:** none needed (multi-source measured); the actionable
  residue is the D10-xdom4 falsifier extended to an RVV target if one enters the
  lab.

## P7-ISA-6 — The convergence's real verdict: all three ISAs ship a gather; none ships one that is fast where the campaign's kernels live

- **Staged by:** P7-isa1. **Evidence class:** [MEASURED, third-party — arXiv:2608.09077 "RVANNS: Mixed-Precision Indexing and Locality-Aware Graph Traversal on RISC-V" (cross-ISA gather comparison); Spatter gather/scatter methodology (arXiv:1811.03743); Johnny's Software Lab AVX2 gather measurement (practitioner, secondary); secondary-source read].
- **Mechanism (the finding):** cross-ISA measurements on the same irregular
  workloads: **AVX-512 gather** gains only **1.2–1.8×** over scalar/AVX2 in
  memory-bound cases and execution-side inefficiency (predicate/tail handling) can
  mask the memory limit; **SVE gather** shows both cache degradation (+30% MPKI
  class) and execution inefficiency (−57% IPC class) on the measured workload;
  **RVV's unordered gather** (`vlxei` non-ordered variants, which license hardware
  reordering) degrades IPC by only **−12.6%** and delivers **2.27–2.76×** over
  SIMD+FP32 baselines on HNSW-class graph traversal — the best measured gather of
  the three, and the win tracks the *ordering relaxation*, i.e., exposed memory-level
  parallelism, not the opcode.
- **Connection to the campaign's own measurements (the reason this entry exists):**
  C1-1 (phase6) measured BFS's post-CSR loop dominated by the random `dist[]` gather
  with **no NEON gather** — layout×SIMD interaction collapsed to 1.08–1.12× there.
  L7 (phase6) proved probe workloads are **miss-throughput-bound** (~1.25 overlapped
  accesses), not latency-bound. The cross-ISA literature lands exactly on the same
  axis: what separates a good gather from a bad one is sustained overlapped misses,
  which is L7's variable. The three-ISA convergence converged on shipping the
  *instruction*, not the *mechanism*; the mechanism gap is measured, on all three
  ISAs, by third parties.
- **Novelty vs DB:** no DB entry records cross-ISA gather-throughput measurements or
  the unordered-vs-ordered gather distinction as the operative variable.
- **Single-core judgment:** compliant — single-thread gather throughput.
- **Honest band:** for the campaign's BFS-class residual: an idealized gather that
  sustains L7's observed ~1.25-overlap ceiling instead of serialized lane misses is
  bounded by the same miss-throughput limit — plausibly **1.1–1.4× on the BFS
  residual** [MODEL, anchored on C1's 1.08–1.12× measured interaction and the RVV
  unordered result], not a 10× lever; on KV probes (already throughput-saturated,
  C2-subsumed) ~1.0×.
- **Cheapest falsifier:** ½ day on existing hardware — hand-write the gather loop as
  K independent software-pipelined scalar (or NEON-per-lane) streams with K tuned to
  L7's overlap knee (K≈4–16, per e-law2x's schedule-keyed finding) on the BFS
  harness. If manual MLP scheduling recovers most of the hypothetical 1.1–1.4×,
  the gap is scheduling (software-closable) and the ISA is exonerated; if not, the
  hardware replay/serialization tax is real and the entry's band firms up.

## P7-ISA-7 — The missing primitive the campaign's workload classes would most benefit from (survey-request synthesis)

- **Staged by:** P7-isa1. **Evidence class:** [MODEL / ACADEMIC synthesis — built on P7-ISA-6's measured cross-ISA data + the campaign's own measured L7/C1/C2 results].
- **The answer:** not a new opcode — an **execution-semantics primitive: the
  MLP-exposing (unordered, per-lane-completing) gather**. Evidence chain: (i) RVV is
  the only one of the three that even *names* the semantics (ordered/unordered
  variants) and its unordered form is the measured best (P7-ISA-6); (ii) the
  campaign's own two measured kernels sit exactly on the failure modes — BFS's
  `dist[]` gather (no NEON gather at all; C1) and KV probes (miss-throughput-bound;
  L7); (iii) SME2's LUTI shows the ISA-design direction already acknowledges
  register-resident lookup (P7-ISA-3) but stops at 4-bit indices — a 16-bit-index
  LUT-class instruction targeting an L1-resident table would cover the *hit*-regime
  half of the gap. Secondary candidate named for completeness: AVX-512's
  VPCOMPRESS-class *compress/expand* exists on x86 and (as vcompress/COMPACT) on
  RVV/SVE — not missing; the genuinely missing piece across all three is the
  memory-parallel gather semantics above.
- **Honesty note (dropped claim):** I believed a 2023 HPCA/MICRO paper existed
  proposing direct-to-DRAM gather hardware ("Direct-to-Data (D2D) off-chip gather",
  Canakci et al.). Three targeted searches failed to surface it this session; per
  the campaign rules it is **dropped, not cited**. If it exists, it is the
  hardware-side twin of this entry and should be re-hunted with a direct archive
  search, not a web search.
- **Single-core judgment:** compliant — per-core LSU/issue semantics; no coherence
  or threading involved.
- **Honest band:** bounded by L7: the primitive removes the *serialization* inside
  gather, not the misses; expected **1.1–1.4×** on the BFS-class residual
  [MODEL], **~1.0×** on already-saturated KV probes, and it composes with the
  campaign's levers under the existing laws (Law 2: it is a latency-hider —
  max(), never product, with batch/prefetch).
- **Cheapest falsifier:** P7-ISA-6's falsifier doubles as this one (the manual-MLP
  probe measures exactly the headroom the primitive would monetize). Secondary: the
  C2 fingerprint/LUTI mapping probe (P7-ISA-3) prices the hit-regime half.

---

## TOP-3

1. **P7-ISA-6 — The gather convergence gap, measured cross-ISA and matched to the campaign's own L7/C1 results.** The strongest finding: the three ISAs converged on shipping gather *instructions*; the measured differentiator is unordered/MLP-exposing semantics (RVV's −12.6% IPC vs SVE's −57%), which is exactly the variable the campaign's L7 regime law already quantifies on its own kernels. Cheapest falsifier (½ day, existing hardware) is decisive either way.
2. **P7-ISA-7 — The missing primitive: MLP-exposing gather semantics, not a new opcode.** The survey answer the mission asked for, anchored on measured evidence on both sides (cross-ISA literature + campaign-internal L7/C1/C2), with an honest 1.1–1.4× band on BFS-class residuals and Law-2 composition discipline (max, not product).
3. **P7-ISA-1/2 — The tile-ISA class (SME/SME2) now has measured prices on shipping silicon: 1.8–16× on dense/regular kernels, measured-irrelevant (~1.0×) on every campaign workload class.** This converts the DB's last unpriced "ISA baseline" (AMX/SME tiles) into a closed, bounded entry and hardens the campaign's thesis that the remaining single-core frontier on irregular kernels is memory-semantics, not datapath width.

**Dropped for unverifiability:** the "Direct-to-Data (D2D) off-chip gather" paper (3 failed searches — see P7-ISA-7); the exact SME2-vs-SME1 SKU attribution for M5-family parts (sources conflict; flagged inside P7-ISA-2).
