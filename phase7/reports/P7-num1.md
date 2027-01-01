# P7-num1 — Frontier: Numerical computing on ONE core — SpMV/SpMM/tri-solve measured SOTA (2020+) and the remaining software-vs-roofline gaps

**Worker:** P7-num1 (Phase 7, wave-1 frontier specialist, numerical-computing slot).
**Date:** 2027-01-01. **Repo:** single-core-10x-research.
**Inputs read first (per rules):** `FINDINGS_MAP.md` (full), `phase6/NOVELTY_DB.md`
(structure + targeted grep of all sparse/BLIS/Strassen/roofline hits, full reads of
D10B-2, D10B-3, D11B-3, D11B-4, D5W3-2 and the line-2405 codegen entry),
`phase7/RECONCILIATION.md` (full).
**Method:** 11 successful web searches (2 rate-limited pairs → 35–45 s backoffs, then
retried per rule 4) + primary-source fetches of four papers (ar5iv/arXiv HTML, ICS'22
PDF) with keyword extraction. Where a fetched primary source contradicted or did not
support a search-summary claim, the summary claim was DROPPED (noted per entry).

---

## 0. Deconfliction — what I checked and will NOT re-log

Grep-verified across `phase6/NOVELTY_DB.md` (4,072 lines) and `phase5/NOVELTY_DB.md`:

- **OSKI (D11B-3)** — per-matrix sparse-format autotuning, 1.2–1.5× geomean band.
  My format-survey entry (NUM1-E) cross-links it as the *automated* half; I log
  only the 2020+ survey's *negative-space* finding, not format selection itself.
- **Orio (D11B-4)** — annotation-driven empirical tuning of sparse kernels. Not touched.
- **MLIR sparse tensor compiler (D5W3-2)** — DSL-bounded automatic CSR/DCSR codegen.
  My JitSpMM entry (NUM1-B) is the **JIT/per-matrix-assembly** point of the same
  class with a *vendor-library (MKL)* baseline — a different, unlogged artifact;
  cross-linked, not duplicating.
- **Structure-specialized codegen beats libraries** (DB line ~2405, SC'17 lineage:
  3.8× over Eigen, 1.5× over CHOLMOD) — dense-expression compile-time specialization.
  NUM1-B is runtime JIT for SpMM; distinct point, credited.
- **BLIS/Goto packing (D10B-2)** — packing as a layout class, TLB co-sizing, base-case
  casting. I add only an evidence UPDATE (GEMMFIP 2023), marked as such, no new entry.
- **AlphaEvolve tiling + Strassen-beating decomposition (D11-3)** — search-found
  decompositions. My Strassen entry (NUM1-F) is about the *measured single-core CPU
  ridge-point boundary* — a different claim; cross-linked.
- **CSR / representation switches (X2, F3 GraphBLAS verdict), batch decoupling,
  saturation-cancellation law, L7 regime law** — catalogued and [MEASURED] in-campaign;
  I build on them (NUM1-C's dual-RHS falsifier is designed *on top of* the batch law).
- **Grep-verified ABSENT from all DBs:** SpTRSV (triangular solve) as a kernel entry —
  zero hits; JitSpMM — zero; A64FX/ECM single-core decomposition — zero (A64FX appears
  only as a frequency-history note, line ~3732); SpMM dense-dynamic-blocks/AMX — zero;
  2024 SpMV systematic survey — zero; Strassen–Winograd Apple-Silicon — zero.

Dropped for verifiability: the HPCG single-core "% of bandwidth" figures from search
summaries (synthesis was vague, no primary number retrievable within search budget);
the "147× faster than MKL single-threaded BCSR" quote (baseline-engine-inefficiency
shape, could not be traced to a primary source this session); DDB's headline speedup
number (the ICS'22 PDF fetch yielded front matter + method, not the results table —
mechanism logged, number not).

---

## 1. NUM1-A — The single-core SpMV roofline gap is IN-CORE (reduction latency), not memory: the A64FX ECM decomposition

- **Mechanism:** Alappat et al. (Univ. Erlangen; arXiv:2009.13903, 2020; journal version
  CPE 2022) build the Execution-Cache-Memory model for one A64FX core (SVE 512-bit) and
  decompose single-core SpMV by hand. The CRS inner-product form serializes on the
  **horizontal reduction chain**: fadd/fmla latencies (~9 cy class) stacked per row,
  with short inner loops (HPCG matrix Nnzr ≈ 27 → 4×512-bit fmad chains) and loop
  overhead on top; unrolling doesn't fix it because Nnzr is rarely a multiple of the
  vector length. Then the **gather** (col-index load + L1 gather, ~5.5 cy per their
  Table II) is the next in-core limiter. Only after switching to **SELL-C-σ with C=32**
  (block format → segmented reduction → 4-way unroll on top of SVE) does the model
  predict and measurement confirm that **data transfer becomes the bottleneck**, letting
  one core approach its CMG bandwidth ceiling (~202 GB/s of ~230 GB/s theoretical per
  core-memory group, for the memory-resident HPCG matrix).
- **Novelty:** the DB logs *which sparse format wins* (D11B-3 OSKI) but never the
  **mechanism decomposition of the single-core gap**: on one core, the software-vs-
  roofline gap for SpMV is dominated by a serial reduction latency chain + gather
  issue cost, not by bandwidth starvation. This is exactly the campaign's L7
  distinction (latency-bound vs miss-throughput-bound) showing up inside a "classic
  memory-bound" kernel, and it names the fix class: segmented reduction = the same
  ILP/batch-decoupling lever (E2f), i.e., the roofline gap on one core is a *core-side
  latency* gap wearing a bandwidth costume.
- **Evidence class:** [ACADEMIC, model-validated] — single-core ECM predictions within
  max 20% error on in-memory data sets; the paper's headline modeling is explicitly
  single-core-validated before the (multicore) scaling sections.
- **Single-core judgment:** fully pure — the model and its validation are per-core;
  bandwidth figures quoted per CMG/core group apply to one core.
- **Honest band:** on modern big OoO x86 cores the in-core reduction chain is better
  hidden (wider windows) than on A64FX's modest OoO, so the *absolute* gap shrinks;
  the qualitative result (CRS well below single-core STREAM; block+segmented-reduction
  formats materially closer) is architecture-independent. Expect CRS at well under 50%
  of single-core STREAM bandwidth on irregular matrices, tuned block formats at
  roughly 60–80% — band from model + corroboration (NUM1-E), not measured here.
- **Cheapest falsifier (½ day):** on the campaign rig, single-core: (1) STREAM-triad
  copy bandwidth one core; (2) CRS SpMV and SELL-8/16 SpMV on the same SuiteSparse
  matrix, sink-verified. Prediction to falsify: CRS < 50% of one-core STREAM while
  SELL ≥ 70%; if CRS already sits ≥ 80% of STREAM on the campaign's matrices, the
  in-core-bottleneck claim does not transfer to this core.

## 2. NUM1-B — JitSpMM: per-matrix JIT assembly codegen for SpMM, measured 1.4× avg over Intel MKL (up to 2.3×) and 3.8× over icc auto-vectorization

- **Mechanism:** Zeng et al., "JitSpMM: Just-in-Time Instruction Generation for
  Accelerated Sparse Matrix-Matrix Multiplication" (arXiv:2312.05639, 2023). AOT sparse
  kernels must be branch-general: per-row nnz loops, guards, generic register allocation.
  JitSpMM emits **per-matrix specialized assembly at run time** — straight-line SIMD for
  the actual row densities, frequent row data register-cached, branch and index overhead
  deleted, workload split chosen (row/nnz/merge) per matrix. Measured avg speedups
  **1.4× over Intel MKL's SpMM (max 2.3×)**, **3.8× over icc -O3 -mavx512f
  auto-vectorized baseline**, across 14 datasets, with profiling attributing the win to
  deleted memory traffic and branches rather than SIMD width.
- **Novelty:** same automation class as D5W3-2 (MLIR sparse codegen) and the line-2405
  SC'17 codegen entry, but a genuinely unlogged point: **runtime JIT specialization
  against a vendor-library baseline in 2023** — direct evidence that the gap between
  the best one-core library SpMM and structure-specialized code is still ~1.4× average
  *post-MKL*, i.e., vendor sparse libraries sit measurably below the software frontier
  on the exact kernels the campaign targets. The 3.8× over auto-vectorization is the
  same shape as the campaign's "compiler can't see the structure" findings (E2/E3).
- **Evidence class:** [ACADEMIC, measured] — authors' numbers on 14 SuiteSparse-class
  datasets; **caveat logged honestly:** the fetched text confirms platform "multi-core
  CPUs" and does not state whether the MKL baseline ran single-threaded; the *ratios*
  are the claim, not absolute single-core GB/s. Not independently replicated.
- **Single-core judgment:** fully pure in mechanism (per-matrix codegen is per-core;
  nothing in the design needs threads). Thread-setting of the baselines unverified.
- **Honest band:** 1.3–1.6× avg / up to ~2.3× over the best vendor AOT library on
  SpMM-shaped work; ~3.5–4× over naive auto-vectorization. Expect less on very
  regular matrices (little structure to specialize on) and more on high row-density
  variance — consistent with the OSKI band shape (D11B-3).
- **Cheapest falsifier (1 day):** compile the MLIR sparse-tensor path (D5W3-2) for the
  same 2–3 matrices and time both against MKL `sparse_matrix_spmm`, single core, on the
  campaign rig; if neither beats MKL by ≥ 20% on any matrix, the "vendor gap persists"
  claim dies on this rig.

## 3. NUM1-C — SpTRSV on one core: generated parallel machinery LOSES to handwritten serial code on serial-structured matrices; the kernel IS the campaign's serial-chain regime

- **Mechanism:** Yılmaz, "Graph Transformation and Specialized Code Generation For
  Sparse Triangular Solve (SpTRSV)" (arXiv:2103.11445; extended from a TR/BASARIM 2020
  paper). SpTRSV is a ragged **dependency DAG**; level scheduling exposes thread
  parallelism but adds sync/scheduling overhead that is pure loss when level width ≈ 1.
  Primary-source fetch of the results section confirms the telling number: on the very
  serial `lung2` matrix, the framework's own **serial generated code runs 1.98 ms vs
  1.14 ms for a serial handwritten level-set code** (avg over 10¹⁰ iterations as
  printed; per-iteration ~µs scale) — generated machinery loses ~1.74× to plain serial
  code when the dependency chain is long. The paper's actual lever is **equation
  rewriting** (row-wise algebraic regrouping that breaks dependency-graph edges to
  create ILP/parallelism) + codegen for the transformed graph. An earlier search
  summary framed these two numbers as "generated 1.74× slower"; the primary text
  supports the serial-vs-serial reading above — the summary's framing was corrected
  against the source.
- **Novelty:** grep-verified: **no triangular-solve entry exists anywhere in the
  campaign DB** — a conspicuous hole, because SpTRSV is the cleanest real-kernel
  instance of the campaign's serial-chain thesis: its single-core ceiling is the
  dependency chain, its only single-core levers are (a) level-set ordering (the
  serial baseline), (b) **algorithm-level graph transformation** (an instance of the
  graph-ILP thesis — the win comes from changing the dependence graph, not from
  mapping machinery), and (c) data layout (Smith & Zhang 2011 lineage, already
  catalogued as layout-unlocks). Straight support for the campaign's central
  reframing from inside numerical linear algebra.
- **Evidence class:** [ACADEMIC, measured, single-matrix] — the 1.98/1.14 ms numbers
  are author-reported on one very-serial matrix; direction (serial ≥ machinery on
  serial-structured matrices) is consistent with the wider field but un-replicated here.
- **Single-core judgment:** fully pure — the reported serial comparisons are
  single-thread by construction.
- **Honest band:** on a single core, SpTRSV ≈ dependency-chain latency × chain depth;
  expected software headroom over naive row-loop: the level-set ordering already
  captures most of it (it IS the naive loop); graph transformation buys only what
  intra-chain ILP the rewritten equations allow — plausibly 1.1–1.5× on
  transformation-friendly matrices, ~1.0× on irreducibly serial ones [MODEL +
  single-point ACADEMIC evidence].
- **Cheapest falsifier (½ day, high value):** implement serial CSR SpTRSV on the
  campaign rig with (a) natural row order, (b) level-set order, (c) the dual-RHS
  variant (solve for two independent b-columns interleaved). Prediction from the
  campaign's own batch law: (c) ≈ large win (independent chains = latency-hidden,
  exactly the E2f/E-law2x mechanism) while (b) ≈ 1.0× vs (a). If (b) wins big on a
  serial matrix, the chain-bound picture is wrong; if (c) does NOT compose, the batch
  law fails to transfer to the one real numerical kernel where it should apply most.

## 4. NUM1-D — SpMM on matrix units: Dense Dynamic Blocks (DDB) routes detected dense sub-blocks to AMX/MMA-class units

- **Mechanism:** Yesil, Moreira, Torrellas, "Dense Dynamic Blocks: Optimizing SpMM for
  Processors with Vector and Matrix Units Using Machine Learning Techniques" (ICS'22,
  UIUC/IBM). Insight: SpMM has more arithmetic per nonzero than SpMV, and modern cores
  carry **matrix-multiply assists** (IBM MMA; Apple AMX; AVX512-BF16/AMX on Intel). DDB
  finds *dynamically-sized* dense column-blocks inside row-blocks (no fixed r×c grid —
  unlike BCSR), executes them on the matrix unit as small GEMMs, the irregular residue
  on SIMD, and uses an ML classifier (SpMM-OPT) to pick slicing parameters per matrix.
  DDB-HYB is an explicit intermediate design point between full dense-block GEMM and
  CSR. Primary PDF fetch confirmed the mechanism and evaluation shape (SuiteSparse
  matrices, POWER9-class MMA hardware); the headline speedup table did not survive the
  fetch, so no number is logged.
- **Novelty:** the DB has no **matrix-unit-for-sparse** entry at all (grep: AMX/MMA
  absent); OSKI/BCSR entries are block *storage* formats on SIMD, not dynamic dense-
  block *detection routed to a matrix unit*. It is also the natural single-core answer
  to the DB's own observation that SpMM (b ≥ 4 columns) unlocks reuse SpMV lacks.
- **Evidence class:** [ACADEMIC, mechanism verified from primary; speedups not
  extracted → dropped]. Authors' venue ICS'22 (top tier); independent replication: none.
- **Single-core judgment:** fully pure — a matrix assist is part of ONE core's issue
  resources (no thread involvement).
- **Honest band:** [MODEL] wins concentrate on matrices with meaningful dense
  substructure (FEM/structural, some PDE matrices); on near-random sparsity DDB
  degenerates toward CSR (their own HYB design point concedes this). Directionally
  1.2–2× on blocky matrices, ~1.0× on irregular ones — consistent with the OSKI band;
  treat as hypothesis until falsified.
- **Cheapest falsifier (1–2 days):** the campaign rig (M3) has Apple AMX. Prototype:
  scan a SuiteSparse matrix for maximal all-dense r×c blocks, AMX GEMM the blocks +
  scalar/SIMD the residue, vs plain CSR SpMM single core, sink-verified. If blocky
  matrices don't clear 1.2×, the matrix-unit lane closes for this class.

## 5. NUM1-E — The 2024 systematic SpMV survey: format space is saturated, the roofline gap is NOT closed, and the wins that remain are exactly the campaign's three levers

- **Mechanism:** Cao et al. (approx.), "A Systematic Literature Survey of Sparse
  Matrix-Vector Multiplication" (arXiv:2404.06047, 2024). Primary fetch confirms the
  taxonomy: 40+ years of formats organized as (i) regular slicing/blocking, (ii)
  irregular partitioning, (iii) bit/index compression (DCSR delta coding, CSX-class),
  (iv) hybrid/adaptive per-matrix selection, plus architecture-centric (SIMD gather,
  GPU warp schemes) and library comparisons (cuSPARSE vs CUSP/Merge/MAGMA/CSR5/Ginkgo —
  where measured "wins" are largely **baseline-engine inefficiency**, the same shape the
  campaign already caught in F3/GraphBLAS). The survey's own framing: format count keeps
  growing while every family attacks the same three things — irregular access (layout),
  load imbalance (scheduling), and instruction overhead (compression/codegen).
- **Novelty:** negative-space finding worth logging: **after 100+ formats, no 2020–24
  format family claims bandwidth-roofline closure on irregular matrices on one core** —
  the honest residual gap on a single core is the in-core/latency triad of NUM1-A/C
  (reduction chains, dependency chains, generality overhead), i.e., the survey
  independently corroborates that the remaining single-core SpMV gap is NOT a missing
  format. Cross-links: D11B-3 (automated selection is the surviving mechanism),
  D11B-4 (empirical tuning), F3 (baseline-engine caution).
- **Evidence class:** [ACADEMIC, survey] — no primary measurement of its own beyond
  the library comparison tables; claims used here are structural (taxonomy + what the
  field does NOT claim).
- **Single-core judgment:** fully applicable (format/kernel mechanisms are per-core;
  GPU sections excluded from judgment).
- **Honest band:** per-format single-thread wins over plain CSR cluster at 1.2–2×
  (vectorized block/mask formats) per the survey's coverage and OSKI's geomean; treat
  "up to 5×" class numbers as matrix-specific outliers [ACADEMIC, survey-level].
- **Cheapest falsifier:** this is a corroboration entry; its falsifier is NUM1-A's
  (if a simple format closes the gap to ≥ 90% of one-core STREAM on irregular
  matrices, the "no format closes it" negative-space claim dies).

## 6. NUM1-F — Strassen–Winograd vs the single-core ridge point: why the one place arithmetic-subexponentiaity could pay is exactly where it DOESN'T on one core

- **Mechanism (boundary ruling, mostly MODEL):** Strassen–Winograd trades multiplies
  for extra additions ⇒ **more memory traffic per useful FLOP saved ~12.5% per level**.
  It therefore wins only where the machine is compute-bound at GEMM's arithmetic
  intensity — i.e., a high ridge point (FLOPs/byte). Measured instance: Qin et al.
  (approx.), "Strassen–Winograd Matrix Multiplies and Apple Silicon" (arXiv:2612.03052,
  Dec 2026): a thin in-place SW wrapper over unmodified Accelerate crosses over at
  N ≈ 2,000 **on Apple-Silicon unified-memory GPUs** (ridge ≈ 23–28 FLOPs/byte),
  with the gains concentrated in large-matrix LLM prefill. One CPU core sits at the
  opposite corner: ~64–128 FLOP/cy of SIMD FMA against ~30–60 GB/s of single-core
  bandwidth ⇒ ridge ≈ 2–5 FLOPs/byte ⇒ **large-N GEMM on ONE core is bandwidth-bound,
  so SW's added traffic strictly hurts** — the measured GPU crossover does not transfer
  down; the transfer direction is backwards (SW becomes viable as you add cores/GPU
  lanes, not on the campaign's single core).
- **Novelty:** D11-3 logged search-found decompositions (AlphaEvolve); the DB has no
  entry for the *ridge-point boundary condition* that prices where Strassen-class
  algorithms can and cannot pay — and on one core the answer is a clean negative with
  a mechanism (bandwidth, not multiply count). This closes a "why didn't the exponent
  tricks show up in our single-core portfolio" hole.
- **Evidence class:** [ACADEMIC, GPU-measured (crossover N≈2000, ridge 23–28)] +
  [MODEL] for the single-core CPU extrapolation (ridge arithmetic from known M3-class
  per-core FLOP/bandwidth ratios, not measured here).
- **Single-core judgment:** pure — and the ruling *protects* single-core purity: the
  mechanism is one-core-bandwidth economics.
- **Honest band:** on one CPU core: SW expected ≤ 1.0× (slower) for all N where the
  campaign operates, except possibly very large N where packing costs amortize and the
  added-additions traffic just breaks even — an extremely narrow window, unmeasured
  [MODEL]. GPU/unified-GPU regime: 1.05–1.3× measured band above crossover [ACADEMIC].
- **Cheapest falsifier (½ day):** on the campaign rig, single core: measure one-core
  GEMM at N = 2048/4096 vs one-core STREAM-triad to get the empirical ridge point; run
  a minimal 1-level Winograd wrapper over Accelerate GEMM. Prediction to falsify:
  wrapper ≥ 1.0× nowhere below N ≈ 8k; if it wins at N = 2–4k on one core, the
  ridge-point model of this core is wrong.

## 7. Evidence UPDATE (no new entry, per deconfliction)

- **D10B-2 (BLIS packing):** GEMMFIP (Xu, TOMS/SC'23-wiki lineage, arXiv:2302.08417 +
  TOMS 2023) confirms the packing-frame family remains the SOTA structure on Arm
  (matches/beats ArmPL, close to OpenBLAS on Graviton 2), and its authors note the
  unpacked-memory microkernel as the residual gap — no revision to the D10B-2 band
  needed; cited as 2023-era confirmation that **dense single-core GEMM at ≥ 90% of
  core peak is solved** while sparse sits at the NUM1-A/C triad — the asymmetry that
  defines this frontier.

---

## TOP-3 (ranked by single-core relevance × novelty × actionability)

1. **NUM1-A — the single-core SpMV roofline gap is in-core (reduction-chain latency + gather), not bandwidth.**
   The cleanest external confirmation of the campaign's L7 law inside the canonical
   "memory-bound" kernel, with a validated model (±20%) and a named fix class
   (segmented reduction = batch/ILP lever). Directly actionable: the falsifier is a
   half-day on the campaign rig and doubles as a new measured data point for L7.
2. **NUM1-C — SpTRSV: the DB's missing serial-chain kernel; on serial matrices, machinery loses to serial code; graph transformation (algorithm-level) is the only lever; dual-RHS batching is the campaign law's sharpest untested prediction.**
   Fills a grep-verified hole, strengthens the algorithm-first thesis from inside
   numerical linear algebra, and its falsifier composes three campaign laws in one
   afternoon of work.
3. **NUM1-B — JitSpMM: ~1.4× avg over Intel MKL SpMM (up to 2.3×) in 2023.**
   Measured proof that vendor sparse libraries still sit below the software frontier
   on the campaign's exact kernel class, via the same codegen/representation lever the
   campaign already owns — with the honest caveat that the baseline thread-setting is
   unverified from the fetched text.

**Frontier summary (one paragraph):** on ONE core, 2020+ measured state of the art is:
dense GEMM ≈ closed (BLIS-class ≥ 90% of core peak; packing frame confirmed 2023);
SpMV ≈ 30–70% of single-core bandwidth roofline depending on format, with the residual
gap decomposed as in-core latency chains, not bandwidth (A64FX ECM, ±20%); SpMM leaves
~1.4× avg against the best vendor library, closeable by per-matrix codegen; SpTRSV on
serial-structured matrices is dependency-chain-bound with no measured software fix
beyond ordering; and Strassen-class arithmetic tricks are priced OUT on one core by the
ridge point. The remaining software-vs-roofline gaps on one core are exactly the
campaign's three owned levers — ILP/batch on latency chains, algorithm-level graph
rewriting, and structure-specialized codegen — and the half-day falsifiers above put
all three on the campaign rig.

**Dropped claims (could not verify — saying so per rules):** HPCG single-core
bandwidth fractions (search synthesis vague, no primary number); "optimized BCSR
147× vs MKL single-threaded BCSR" (untraceable quote); DDB headline speedup number
(PDF fetch incomplete); any absolute GB/s numbers for JitSpMM/MKL (thread setting
unverified).

*No git operations; this file only. Entries STAGED here, not merged into any DB.*
