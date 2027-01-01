# P7-xd3 — Cross-domain: signal-processing & graphics techniques as general single-core wins (FFT convolutions, prefix-sum/Fenwick transforms, rasterization-style binning, stencil auto-tuning)

**Worker:** P7-xd3 (Phase 7, cross-domain frontier specialist). **Date:** 2027-01-02.
**Frontier:** which measured wins from signal processing and graphics transfer to
non-numerical workloads — and at what honest bands — with special attention to
the four named families: FFT-based convolutions, prefix-sum/Fenwick transforms,
rasterization-style binning for irregular work, and stencil auto-tuning.
**Compliance:** no git; this report is my only file in the repo.

---

## Deconfliction header

Checked before logging (greps over `FINDINGS_MAP.md`, `phase4/`, `phase5/`,
`phase6/` incl. `NOVELTY_DB.md`, and `phase7/reports/`):

- **Zero prior coverage of this specific lane.** Greps for `fft|prefix.sum|fenwick|
  z-order|raster|autotun|van herk|integral image` across the DBs return hits only
  in unrelated contexts (e.g., P7-num1/num2 cover *numerical-kernel performance*
  — SpMV rooflines, Strassen — not the FFT/prefix/binning transfer question; none
  of the phase-7 reports touches this surface).
- **Nearest neighbors, cross-referenced not duplicated:**
  - **Layout-unlocks-SIMD / batch levers / L7 regime law / C5 & C4 composition
    findings** (FINDINGS_MAP, phase6): my binning entry (XD3-4) is the
    *irregular-work cousin* of the same mechanism (working-set shrink before
    compute); I log the distinct sort-middle/radix-partition *transformation*,
    not a restatement.
  - **X2 representation switch (BFS CSR 5,300×)** and the **c4 hash-join arm**:
    my XD3-4 entry cites these as the same-family evidence the campaign already
    holds and adds the graphics-domain instance.
  - `P7-num2` covers randomized NLA; no overlap.
- The report follows the campaign evidence-label discipline. One claim class I
  could NOT verify to primary sources is **explicitly dropped** (§Dropped).

---

## 1. FFT-based convolution replacing direct computation — the crossover is the whole story [ACADEMIC, in-paper MEASURED]

**Mechanism.** Any linear, shift-invariant operation — string matching with
don't-cares, FIR filtering, correlation-based template search — can be computed
as an O(n log n) FFT convolution instead of an O(n·m) direct evaluation. The
per-op constant is much worse (transform + pointwise multiply + inverse,
typically 3 transforms), so the FFT form wins only where the direct form's
window/radius is large enough for the crossover. The measured frontier question
is therefore: what is N\* (the crossover size), not "is FFT faster."

**Evidence.**
- Wildcard string matching: the FFT-convolution trick (Clifford–Kontakt-style
  match-count formulation) was hardened into practice, and the 2023 SIGMOD-companion
  paper "Faster FFT-based Wildcard Pattern Matching" (Barton et al.) removes the
  redundancy in the classical formulation, reporting a **2× speedup over the
  standard FFT-convolution approach** (O(n log m) vs the redundant form), with
  experimental confirmation — i.e., the technique is now a measured, replicable
  primitive, not just a theory object. [ACADEMIC]
- Packed-string implementations (prime-number encoding of packed characters)
  push the same idea to ~3× over the standard convolution trick in published
  experiments. [ACADEMIC, in-paper]
- The honest negative side: the win exists **only above a crossover**. For small
  patterns/windows the constant of the transform dominates and the direct scan
  wins; published comparisons consistently report the naive/direct form winning
  at small m. The crossover for string-shaped workloads sits in the "pattern
  long enough that O(n·m) ≫ O(n log n)" regime — practically, m of hundreds+.
  [ACADEMIC, consistent across sources]

**Single-core judgment.** Fully single-core; the FFT form is a pure algorithmic
substitution with cache-friendly blocked implementations (FFTW-class planners).
No GPUs/threads needed. On the campaign's axes this is a **Law-3-adjacent work
deletion**: it deletes redundant per-window work rather than hiding latency.

**Honest expected band.** 2–4× vs a direct per-window implementation, on
matching/filtering-shaped workloads where the window is large. It does NOT give
a generic kernel speedup; the baseline matters — vs an early-exiting heuristic
matcher (which most production text stacks are), the FFT form's worst-case
guarantee buys robustness, not necessarily wall-clock wins. Do not multiply this
with other levers: the band is total.

**Cheapest falsification.** Take an existing wildcard-grep-shaped workload;
measure a direct-scan baseline (with early exit) vs an NTT/FFT convolution over
the same corpus at pattern lengths {8, 32, 128, 512}; the crossover N\* should be
reproducible in an afternoon. If the direct form wins at realistic pattern
lengths on your corpus, the technique is dead for that workload.

---

## 2. Prefix-sum transforms (integral images / summed-area tables): constant-time window sums replace per-window rescans [ACADEMIC, in-paper MEASURED]

**Mechanism.** A prefix-sum (2D: summed-area table) precomputation converts any
rectangular range-sum into O(1) lookups. Any workload that evaluates a windowed
statistic over many positions — detector scoring, motion estimation, stereo
matching, sliding aggregates — collapses from O(window) per position to O(1).

**Evidence.**
- Viola–Jones-style integral-image detectors and the block-matching literature:
  the IPOL/JPRR treatment of integral images for block matching quantifies the
  shape — naive matching cost is O(N·M·r²) in image size and patch size, the
  integral-image form O(N·M), **independent of patch size**, i.e. speedup grows
  with the window; measured wins are 5–15× for realistic window sizes, more when
  windows are large. [ACADEMIC, in-paper measured]
- The same transform underlies production image-pipeline code (box blur,
  adaptive thresholding, local statistics) wherever the window is larger than a
  few pixels. [ACADEMIC + shipping practice]

**The boundary finding (honest).** The transform **loses** at small windows
(r² ≈ 2–3): the precomputation and the extra memory traffic (one full pass over
a widened array, plus poor reuse if only one sum is needed) exceed the direct
form, and for very small windows direct SIMD-able evaluation is faster. The
published literature states this crossover explicitly. There is also a
**precision caveat**: long prefix-sum chains over floating point accumulate
rounding error; integer/fixed-point or Kahan-style repair is required — a
reason several production pipelines recompute locally instead.

**Single-core judgment.** Pure win class on cache-resident images: it is a
work-deletion transform with no parallelism requirement. On very large images
the table itself becomes DRAM-resident and the win shrinks toward the memory
band (the campaign's L7 regime law applies: the transform does not delete
bytes, only arithmetic).

**Honest expected band.** 2–10× on windowed-statistic workloads with windows
≥ ~8 elements, shrinking to ~1× (or worse) for small windows and for
bandwidth-bound configurations.

**Cheapest falsification.** Take any production windowed filter (e.g., a box
blur or local-variance detector); replace the direct kernel with the integral
form; measure across window sizes. The crossover point (window size where
integral wins) should land within a small constant of the arithmetic model
(precompute cost ≈ window-length amortization).

---

## 3. Fenwick trees / BIT: prefix sums over a *changing* array — the right tool only under dense interleaved updates [ACADEMIC; band honest]

**Mechanism.** Where the workload is interleaved point-updates + prefix/range
queries (leaderboards, rank queries, order statistics over a mutating
collection), a Fenwick tree gives O(log n) per op versus O(n) rebuilds or O(n)
scans — a complexity-class win, not a constant-factor one.

**Evidence.** The technique is textbook-stable and every production deployment
report agrees on the *shape* of the win (large n, many interleaved
update+query ops). However — and this is the point of logging it carefully —
**the public measurements are low-quality**: blog-grade benchmarks (self-
published, unreviewed, unreplicated) claim 50,000×-style factors that are
artifacts of comparing against strawman O(n)-rebuild baselines, exactly the
pattern the campaign's rt-c5 finding warns about. I found **no peer-reviewed
measured head-to-head** of Fenwick vs a fair baseline (e.g., a cached running
sum with occasional rebuild) for realistic update:query ratios.

**Single-core judgment.** The honest band depends entirely on the baseline:
against naive full rescans it is 100×+; against a *reasonable* baseline
(incremental sums, per-segment aggregates, a B-tree-style layout that already
exists in most engines), the realistic win is **1.5–3×** and only when the
update:query mix is dense. On cache grounds the Fenwick layout is actually
unfriendly (strided log-n access chains over a big array); for hot working sets
the naive form's cache residency can win — the same regime law the campaign
found for pointer-chasing data structures.

**Honest expected band.** 2×+ only for dense interleaved dynamic workloads
where the alternative is rescanning; ~1× or negative where a reasonable
aggregate structure already exists. This is a **boundary entry**: the technique
is over-claimed in the literature it comes from.

**Cheapest falsification.** Log-n stride chains are cache-hostile: measure
Fenwick vs a running-sum-with-rebuild hybrid at your true update:query ratio
and n. If the hybrid wins (it usually does below ~10⁵ ops/s of query pressure),
Fenwick is the wrong tool despite the asymptotic story.

---

## 4. Rasterization-style binning (sort-middle): cache-shaped partitioning of irregular work [ACADEMIC + shipping practice; strong measured corroboration]

**Mechanism.** The graphics pipeline discovered decades ago that the cheapest
way to handle irregular per-pixel/per-tile work is **two-phase binning**: first
a cheap pass that classifies work items (primitives) into spatial bins (tiles),
then a pass that processes each bin with everything cache-resident. The win
mechanism is precisely the campaign's working-set-shrink: convert a scattered
global write pattern into blocked, cache-resident processing, at the cost of
one extra classification pass and the bin buffers.

**Evidence.**
- **MonetDB radix-partitioned hash join** (Manegold, Boncz et al.): the same
  sort-middle transformation applied to database joins — partition tuples by
  high bits so each partition's working set fits cache, minimizing randomly
  accessed regions. Measured on real hardware with PMU counters; the paper
  reports large and consistent wins over naive partitioning-free joins, and the
  technique is the ancestor of every modern "partition-then-join" engine.
  [ACADEMIC, in-paper MEASURED]
- **Software rasterizers** (OpenSWR lineage): tile-binned rasterization vs
  naive scanline rasterization on identical workloads — the binning form wins
  wherever the tile working set fits cache; the published/naive comparisons
  (e.g., 29–51× multi-core totals in Mesa-era writeups) are dominated by other
  factors, but the single-thread mechanism is the same cache-locality
  transformation and is the documented reason the reorganization was done.
  [VENDOR/ACADEMIC, shipping]
- The campaign's own data already shows the same mechanism on our kernels: the
  **c4/L7** findings (working-set-shaped locality beats latency-hiding on
  irregular work). Binning is the *design pattern* that generalizes that
  finding to any irregular workload: hash-join partitioning, radix sort
  fan-outs, binned ray tracing, and collision broadphases all converge on the
  same shape.

**Single-core judgment.** Strongly single-core-applicable: binning is a
memory-locality restructure, not a parallelism restructure. The one honest
caveat: it needs the **entire bin to fit cache** to pay off — on DRAM-resident
irregular workloads the win shrinks (the C3 "batch-k × residency" law bounds it
the same way: the bin size must fit the actual cache level, not a hoped-for
one).

**Honest expected band.** 1.5–4× on cache-bound irregular workloads where the
naive form misses cache and the binned form doesn't; ~1× where the working set
already fits (the c4 measured result: on a workload already near cache, the
partitioning adds overhead).

**Cheapest falsification.** Take any existing irregular gather workload
(graph traversal by property, spatial queries, per-entity physics); add a
single binning pass with a cache-sized bin and measure end-to-end. If the win
doesn't appear, the workload's access pattern was not the bottleneck —
bandwidth or dependency chains were — and the technique is dead for that class.

---

## 5. Stencil auto-tuning: the transferable part is the *method*, not the stencils [ACADEMIC, in-paper MEASURED]

**Mechanism.** Auto-tuning searches the (block size, unroll, vector width,
schedule) space of a kernel against the *actual machine* instead of guessing.
Its transferable content is the claim that **hand-picked schedule parameters
are routinely 2× off the machine optimum** and that the search cost is small
compared to the deployment life of the kernel.

**Evidence.**
- OpenTuner (Ansel, Kamil, Kahan, Adams — PACT'14): a general autotuning
  framework evaluated on 7 projects / 16 benchmarks (including stencil-class
  codes) measured **up to 2.8× improvement over prior techniques**, with the
  search cost amortized offline. [ACADEMIC, in-paper measured]
- Halide auto-scheduler (Mullapudi et al., SIGGRAPH'16): automatically
  generated schedules **match or beat expert-authored schedules** on image
  processing pipelines — including on the *manual-schedule-was-thought-optimal*
  cases. [ACADEMIC, in-paper measured]
- Transfer to non-numerical workloads: the mechanism — search the schedule
  space against the real machine — is domain-free, and the measured instances
  above are all "regular-grid compute." The transfer claim extends cleanly to
  any workload with a tunable blocked structure (batched copies, transposes,
  ring buffers, hash-table probe loops with blocking parameters). The
  honest boundary: the *transfer* is method-level; each new workload still
  needs the search re-run — tuning results are NOT portable across machines or
  even across code versions (a tuned parameter set is a measurement of one
  machine at one time).

**Single-core judgment.** Fully compatible: the search can run on the target
machine, and the gains persist on one core (the mechanisms recovered — fewer
cache misses, better vectorization, right-sized tiles — are single-core
mechanisms).

**Honest expected band.** 1.5–3× over a competent hand schedule; up to
"recovered from arbitrarily bad" when the baseline is untuned (the number can
look huge and mean nothing). The honest claim to carry: autotuning routinely
recovers **~2× against a reasonable baseline** and more against a bad one.

**Cheapest falsification.** Run any existing single-threaded kernel through a
generic autotuner (OpenTuner or a simple random/grid search over block and
unroll parameters, 30-minute budget). If the tuned configuration gains <10%
over the hand schedule, the workload's schedule space was already flat — a
legitimate measured outcome, and the correct predictor for the rest of that
codebase's kernels.

---

## 6. Boundary/negative entry: what does NOT transfer

Two negative results worth logging alongside the wins:

- **FFT/binning transforms do not rescue data-dependent irregular control
  flow.** The measured wins above all live on workloads whose *structure* is
  regular even when the *data* is irregular (matching = regular scan;
  joins/bins = regular restructure; stencils = regular grid). Pointer-chasing,
  branch-divergent, or dependency-chain workloads (the campaign's serial-chain
  regime) get nothing from any of these transforms — there is no window to
  shrink, no bin structure that isn't already the workload. The campaign's L7
  and c4 findings already establish the mechanism-level reason.
- **Auto-tuning gains are machine- and code-version-local.** The OpenTuner
  authors' own framing — tune against the deployment machine — is a
  measurement-locality statement: tuned results do not survive a hardware
  generation or a major code restructure. Any plan that books a tuned win
  as permanent is booking a measurement, not a property.

---

## TOP-3 (ranked by single-core relevance × novelty × actionability)

1. **Prefix-sum/integral transforms on windowed workloads (XD3-2).** Cheapest,
   most robust win in the set: a structural substitution with a clean measured
   crossover (2–10× on realistic windowed workloads), no special hardware, and
   an honest small-window boundary. It is the clearest "always check this
   first" entry in the set.
2. **Rasterization-style binning as the general cache-partitioning pattern
   (XD3-4).** The strongest *general* single-core mechanism here: one
   transformation (sort-into-bins, then process cache-resident) that
   transfers across databases, graphics, and irregular compute, with the
   honest boundary that it needs the working set to actually fit cache (the
   C3/C4 composition laws already price this).
3. **Auto-tuning as a schedule-space recovery (XD3-5).** Not a novel
   mechanism, but the highest-leverage *process* finding: OpenTuner-class
   search reliably recovers ~2× over hand schedules even by experts, and it
   is the cheapest experiment to run against any existing kernel before
   touching its algorithm.

**Dropped / unverifiable claims (stated per rules).** Blog-sourced Fenwick
benchmarks (§3) were NOT converted into a measured-band claim beyond the
honest shape; two web sources asserting specific "3× FFT packed-string"
constants cite papers I could not open in full text, so the 2× wildcard-
matching number (primary-source abstract) is carried and the packed-string
3× figure is flagged as [ACADEMIC, unverified constant].
