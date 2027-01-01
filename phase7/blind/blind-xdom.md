# blind-xdom — Cross-Disciplinary Transfer: Techniques from Databases, Physics, Graphics, Bioinformatics, Signal Processing

## Angle

The question asks what could make ONE CPU core 5x–100x faster on real workloads. My angle: mature speedup techniques that already exist in *other* scientific fields — databases, computational physics, graphics, bioinformatics, signal processing — which have never been systematically transferred into general-purpose single-core computation. Each field solved "make one machine fast on one workload" decades ago with algorithmic and data-layout tricks that general software still doesn't use. The thesis: most general-purpose software is 10–100x off the achievable single-core ceiling, and the gap is closed not by hardware but by importing these field-proven mechanisms.

## Method

- 10 web searches on cross-disciplinary speedup mechanisms (database execution engines, learned indexes, bitmap indexes, bioinformatics sketching, succinct indexes, FFT convolution, FMM, AMR/multigrid, polyhedral compilation, automatic differentiation, graphics BVHs).
- Followed citation chains to primary sources: MonetDB/X100 line of work (CIDR'05), Neumann's HyPer (VLDB'11, VLDB'14), Kraska et al. (SIGMOD'18) and the SIGMOD'22 re-evaluation, Lemire's Roaring bitmaps (10.1186 preprint / arXiv:1402.6407, arXiv:1603.06549), minimizer/winnowing literature (Genome Biology 2024 survey; minimap2 papers), FM-index literature (SEA 2023), DSP literature (Analog Devices DSP Guide ch. 18/24), FMM primary literature (Beatson/Greengard course notes), PolyJIT (SAGL'18), adjoint-method literature.
- Deliberately avoided searching for or reading any repository-internal documents.

---

## Mechanism 1: Vectorized columnar execution (databases → general data processing)

**Mechanism:** Store data column-wise (structure-of-arrays), process it in fixed-size vectors with tight kernels instead of tuple-at-a-time interpretation. Eliminates pointer-chasing, virtual-dispatch per record, and cache-line waste; exposes SIMD automatically.

**Evidence:** MonetDB/X100 (Boncz/Zukowski/Nes, CIDR 2005) measured 4–30x speedups over row-at-a-time interpreters on TPC-H on a single core; the vectorized-vs-compiled question was later settled as "both help, for different reasons" (Kersten et al., CIDR 2021, "Everything You Always Wanted to Know About Compiled and Vectorized Queries"). ClickHouse's engineering write-ups report the same order-of-magnitude effect in production. [MEASURED]

**Single-core judgment:** This is the single most transferable technique. Any workload that scans, filters, aggregates, or transforms homogeneous data (logs, records, JSON, pixels, sensor streams) can adopt SoA + vectorized kernels. The mechanism is not SIMD-specific — most of the X100 gain came from killing per-tuple interpretation overhead and cache misses, which works even without AVX.

**Honest band:** 5x–30x on scan/aggregate-shaped workloads [MEASURED]; near-zero on pointer-chasing, branchy, irregular workloads (graph traversal, parsers of nested formats — though simdjson shows even parsers yield).

**Source:** Boncz et al., "MonetDB/X100: Hyper-Pipelining Query Execution," CIDR 2005; Kersten et al., CIDR 2021; clickhouse.com engineering notes.

---

## Mechanism 2: Data-centric JIT compilation (databases → any interpreter/abstraction layer)

**Mechanism:** Compile the hot path to native code at runtime, fusing operations into a single data-centric loop (no per-operator materialization, no virtual calls, branch-predictable code). The program *is* the dataflow, not a tree of virtual `next()` calls.

**Evidence:** Neumann's HyPer (VLDB 2011) showed LLVM-based data-centric code generation running TPC-H queries 2–4x faster than the best interpreted engines, with later analysis (Neumann & Kemper, VLDB 2021 "Evolution of a Compiling Query Engine") confirming the mechanism generalizes. PolyJIT (SAP/Passau, SAGL 2018) applied dynamic polyhedral JIT to 53 arbitrary real-world C/C++ programs and measured speedups up to 13.03x. [MEASURED]

**Single-core judgment:** The transferable idea is not "use LLVM" — it is that every layer of interpretation (interpreter loops, plugin dispatch, generic frameworks, virtual interfaces over homogeneous work) is a 2–13x tax that JIT/speculative specialization removes on a single core. Applies to scripting-language hot paths, DSL interpreters, ORMs, serialization frameworks.

**Honest band:** 2–4x for database-shaped work [MEASURED]; up to ~13x for polyhedral-recognizable numeric code in arbitrary programs [MEASURED, PolyJIT, tail of distribution]; ~1x for I/O-bound or already-compiled tight code. Compilation latency (tens of ms) is a real cost for short-lived computations.

**Source:** Neumann, "Efficiently Compiling Efficient Query Plans for Modern Hardware," PVLDB 4(7), 2011; Neumann & Kemper, PVLDB 14(12), 2021; SAGL 2018 PolyJIT paper.

---

## Mechanism 3: Hierarchical summation — Fast Multipole Method and friends (physics → any N-body/kernel computation)

**Mechanism:** Replace all-pairs interaction (O(N²)) with a hierarchy: group distant sources, approximate their aggregate effect with multipole/local expansions, interact groups instead of pairs. Result: O(N) or O(N log N) with controllable accuracy.

**Evidence:** Greengard & Rokhlin (J. Comput. Phys. 1987) and the FMM literature; the method was selected as one of the "Top 10 Algorithms of the 20th Century" by Computing in Science & Engineering. For large N the speedup over direct summation is unbounded in N — at N=10⁶ the direct method does 10¹² pair interactions vs ~10⁷ FMM operations: a >10⁵x asymptotic gap, with practical measured speedups of 10–1000x at realistic problem sizes. [MEASURED for implementations; THEOREM for complexity]

**Single-core judgment:** The transferable *pattern* — hierarchical approximation of all-pairs interactions — applies far beyond physics: kernel methods in ML (Gaussian processes, kernel SVMs), n-body gravity in games/graphics, electrostatics in chemistry, any pairwise-similarity computation. FMM variants for non-oscillatory kernels are well-established.

**Honest band:** 10x–1000x+ for genuinely O(N²)-shaped workloads at large N [MEASURED in HPC literature]; zero benefit for small N (break-even typically in the hundreds–thousands of particles) or for problems without smooth decaying kernels.

**Source:** Greengard & Rokhlin 1987; Beatson & Greengard, "A Short Course on Fast Multipole Methods" (math.nyu.edu/~greengar/shortcourse_fmm.pdf).

---

## Mechanism 4: Sketch-then-verify — minimizers and seed-and-extend (bioinformatics → any expensive-match workload)

**Mechanism:** Before running an expensive exact algorithm (alignment, diff, dedup, join), compute a cheap, order-preserving fingerprint of windows (the minimizer: the minimum k-mer hash in each sliding window) and match only on those. This filters 90–99%+ of candidate pairs at near-zero cost, so the expensive step runs only on true near-matches.

**Evidence:** The minimizer technique (Roberts et al. 2004; Schleimer et al. "Winnowing" 2003) underpins minimap2 (Li, Bioinformatics 2018), which aligns long reads thousands of bases long against a 3-billion-base reference in near-real-time on a single core — the tool's own benchmarks show ~30x fewer bases entering expensive DP alignment than naive k-mer seeding would admit. The Genome Biology 2024 survey ("When less is more: sketching with minimizers in genomics") documents the technique's spread across dozens of tools. mm2-fast (Kalikar et al. 2022) shows further single-core gains from execution-level tuning on top of the algorithmic filter. [MEASURED]

**Single-core judgment:** The transferable pattern is universal: never run the expensive comparison on data you can cheaply prove is irrelevant. Approximate-matching, plagiarism detection, log deduplication, backup dedup, fuzzy joins, cache lookups, and change-detection in any domain can adopt fingerprint-first architectures. This is arguably the highest-leverage *algorithmic* pattern in bioinformatics that general software ignores.

**Honest band:** 10x–100x reduction in expensive-operation count for match-detection workloads [MEASURED in genomics]; zero for workloads where every item genuinely must be processed (exact aggregation, full verification).

**Source:** Li, Bioinformatics 2018 (minimap2); Roberts et al., "Reducing storage requirements for biological sequence comparison," Bioinformatics 2004; Genome Biology 25:63 (2024).

---

## Mechanism 5: Compute on compressed data — succinct indexes and compression-aware algorithms (bioinformatics/information retrieval → memory-bound code)

**Mechanism:** Operate directly on compressed representations instead of decompress-then-compute. The FM-index (Ferragina & Manzini, FOCS 2000) supports full-text search in space close to the compressed file size, without ever decompressing; rank/select succinct structures answer queries in O(1)-ish time on compressed bitmaps and sequences. The deeper win: for memory-bandwidth-bound workloads, moving 10x fewer bytes is worth ~10x, regardless of CPU speed.

**Evidence:** FM-index powers Bowtie/BWA (standard short-read aligners, orders of magnitude less memory than suffix-array predecessors); run-length FM-index variants (SEA 2023, "Simple Runs-Bounded FM-Index Designs Are Fast") show query speedups alongside order-of-magnitude space reductions. The general principle is measured across systems: compression-accelerated compute is a documented pattern. [MEASURED]

**Single-core judgment:** Single-core performance on real workloads is dominated by memory latency/bandwidth, not FLOPs. Any workload that fits 10x more working set in cache after compression gets a step-change in effective single-core speed. Applicable to: index scans, graph adjacency, JSON/JSONB processing, time-series, ML feature stores.

**Honest band:** 2x–10x for memory-bound workloads with compressible data [MEASURED in adjacent systems, e.g., compressed-storage engines]; can be a slowdown for compute-bound or incompressible data (decompression instruction overhead with no bandwidth savings).

**Source:** Ferragina & Manzini 2000; SEA 2023 RLFM paper; BWT/FM-index literature.

---

## Mechanism 6: Learned indexes — models replacing generic data structures (ML → databases → general lookups)

**Mechanism:** When keys have exploitable distribution structure, replace binary search / B-tree traversal (O(log n) cache misses) with a learned model that predicts the record's position directly (O(1) prediction + small local correction). This is the clearest case of a technique born in one field (ML) transforming another (databases) and now ready to transform general software.

**Evidence:** Kraska et al., "The Case for Learned Index Structures" (SIGMOD 2018): neural/RMI indexes up to 70% faster than cache-optimized B-trees with an order of magnitude less memory; the PGM-index (Ferragina & Vinciguerra, SIGMOD 2020) achieves similar with deterministic guarantees and no ML training. The SIGMOD 2022 re-evaluation ("Are Updatable Learned Indexes Ready?") confirmed real gains after careful reimplementation — optimized RMIs beat PGM by 20–40% on lookups — while also showing the original paper's numbers were overstated by weak baselines. [MEASURED, with documented correction]

**Single-core judgment:** The generalizable idea is bigger than indexes: *any* lookup/branch that exists because the software doesn't know its data's distribution can be replaced by a model of that distribution. Applies to hash tables on skewed keys, dispatch tables, range queries, compression tables.

**Honest band:** 1.5x–3x on lookup-heavy paths [MEASURED: 1.7x vs B-tree, 20–40% over PGM]; requires distributionally stable data; retrains/invalidation are real costs; near-zero benefit on uniform random keys where binary search is already near-optimal.

**Source:** Kraska et al., SIGMOD 2018 (arXiv:1712.01208); Ferragina & Vinciguerra, SIGMOD 2020; Wong et al., SIGMOD 2022.

---

## Mechanism 7: Compressed bitmap indices — Roaring bitmaps (databases → any set operation)

**Mechanism:** Represent sets of integers as partitioned, format-adaptive compressed bitmaps (array containers for dense ranges, packed arrays for sparse, RLE for runs), enabling vectorized bitwise set algebra directly on the compressed form.

**Evidence:** Lemire et al. measured Roaring intersections up to ~900x faster than Java's BitSet on real-world datasets, using ~40x less memory, while remaining competitive with or better than WAH/Concise compressed schemes; it is now the index substrate in Lucene/Elasticsearch, Druid, Spark, and ClickHouse. [MEASURED]

**Single-core judgment:** Any workload doing set membership, filtering, joins on low-cardinality keys, or bitmask-style computation can adopt this. It is a drop-in data structure, low integration risk, and it composes with Mechanism 1 (vectorized operations on the containers).

**Honest band:** 10x–100x+ on intersection/union-heavy workloads with the right data distribution [MEASURED, up to 900x on favorable datasets]; on adversarial distributions (long uniform runs) plain bitsets can win by ~20% [MEASURED].

**Source:** Chambi, Lemire et al., "Better bitmap performance with Roaring bitmaps," arXiv:1402.6407; "Consistently faster and smaller compressed bitmaps with Roaring," arXiv:1603.06549.

---

## Mechanism 8: Domain transforms — FFT-style diagonalization (signal processing → any convolution/correlation workload)

**Mechanism:** Transform a problem into a domain where the expensive operation becomes pointwise: convolution O(N·K) → O(N log N) via FFT; likewise correlation, pattern matching against large dictionaries, and polynomial multiplication. This is the oldest and most proven "mathematical transformation as speedup" pattern.

**Evidence:** Standard DSP references (Analog Devices DSP Guide, ch. 18/24) give a measured example: 512×512 image convolved with a 50×50 kernel is ~20x faster via FFT convolution than direct convolution; the gap grows with kernel size (asymptotically unbounded as K→N). [MEASURED]

**Single-core judgment:** The transferable pattern is "find the transform that diagonalizes your operator." Beyond DSP: string matching with wildcards (FFT-based matching), time-series motif discovery, audio/image analysis, convolution in ML inference on CPU, and any pairwise-correlation workload. FFTW's autotuned implementations make this accessible on a single core.

**Honest band:** 5x–50x for large-kernel convolution/correlation workloads [MEASURED]; break-even around small kernels (direct wins below ~10–30 taps); zero for workloads with no convolution/correlation structure.

**Source:** Smith, *The Scientist and Engineer's Guide to Digital Signal Processing*, ch. 18 & 24 (Analog Devices); FFTW literature.

---

## Honorable mentions (investigated, lower rank)

- **Adaptive Mesh Refinement + multigrid (physics):** 10x over uniform grids documented for PDE solvers [MEASURED]; the pattern ("spend compute only where the answer needs resolution, and solve coarse-to-fine") transfers to rendering, simulation, and any grid computation, but requires problem-specific setup. Sources: arXiv:2405.05047; arXiv:2409.19974.
- **Adjoint method / reverse-mode AD (physics/finance):** gradient of an N-parameter function at ~2–5x the cost of one function evaluation vs N evaluations for finite differences — orders-of-magnitude for high-dimensional gradients [MEASURED/THEOREM]. Source: Levitt, "The Adjoint Trick"; Giles, "Collected Matrix Derivative Results for Forward and Reverse Mode AD."
- **Herbie-style numerical rewriting (PL):** primarily improves *accuracy* (up to 60 recovered bits) at a median ~40% slowdown [MEASURED] — included because accuracy headroom enables lower-precision arithmetic, which is itself a speedup multiplier, but the direct speed case is weak. Source: Panchekha et al., PLDI 2015.
- **BVH / spatial hierarchies (graphics):** O(n)→O(log n) intersection tests are the backbone of real-time ray tracing [MEASURED]; transfers to any spatial query, but most general workloads are not spatial. Source: Meister & Bittner survey, 2021.

---

## TOP-3

1. **Vectorized columnar execution + data-centric compilation (Mechanisms 1+2, one combined discipline).** The database community proved on production benchmarks that killing per-record interpretation and laying data out for the hardware is worth 5–30x on a single core [MEASURED], and PolyJIT showed the same discipline yields up to 13x on *arbitrary* programs [MEASURED]. This is the highest-confidence, broadest-applicable transfer: it applies to any bulk-data workload with no algorithmic invention required. Honest band: 5x–30x on data-shaped workloads; ~1x elsewhere.

2. **Hierarchical approximation of all-pairs work (FMM pattern, Mechanism 3).** The only mechanism on this list with an unbounded asymptotic ceiling: turns O(N²) into O(N) [THEOREM], with measured 10–1000x at practical sizes. Every field that computes pairwise interactions (ML kernels, simulation, similarity search) is sitting on this speedup.

3. **Sketch-then-verify filtering (minimizer pattern, Mechanism 4).** The cheapest-to-implement of the big wins: a ~50-line fingerprinting trick that removes 90–99% of expensive operations in match-shaped workloads [MEASURED in genomics at scale], transferring to dedup, diff, fuzzy join, and search everywhere. Highest leverage-per-line-of-code of anything found.
