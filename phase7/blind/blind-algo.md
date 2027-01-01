# blind-algo — Algorithmic Work Elimination

**Angle:** Problems where most computed work is provably unnecessary, and the algorithms / data views that skip it. Not "make each instruction faster" but "prove most instructions never needed to run."

**Method:** 9 web searches (3 rate-limited retries included), chasing citation chains into primary sources (Acar's CMU/Chicago tech reports, McSherry's Naiad/differential-dataflow papers, Concorde literature, FM-index benchmarking studies, Lemire's Roaring bitmap papers). No repo files read; no knowledge of other scouts' findings.

**Scoring frame used throughout:** a "single-core judgment" asks — if one core at fixed clock runs this instead of the naive baseline on a realistic workload, what wall-clock factor is honest? I distinguish algorithmic factor (work removed) from end-to-end factor (after overheads of the skipping machinery itself, which usually eat 1.5–3x and sometimes much more).

---

## Mechanism 1: Self-adjusting computation (change propagation over a memoized execution trace)

- **Mechanism:** Run the computation once while recording a dependency graph of every intermediate result. When the input changes slightly, re-execute only the affected subcomputations ("change propagation") and reuse everything else via memoization. The work skipped is *provably* unnecessary: it is exactly the subcomputation whose inputs did not change. Generalizes hand-written incremental algorithms (incremental Dijkstra, incremental parsing) to arbitrary programs.
- **Evidence:** Acar et al., "An Experimental Analysis of Self-Adjusting Computation" (CMU/Toyota Tech report, TOPLAS-era) — empirical speedups of orders of magnitude on dynamic inputs vs from-scratch recompute; Delta ML (Acar & Ley-Wild, AFP 2008) industrializes it. [MEASURED] for the empirical claims; [THEOREM] for the "only affected parts re-run" property, which is the whole point of the formalism.
- **Single-core judgment:** This is one of the few mechanisms where the skipping machinery is pure bookkeeping — no parallelism assumed, single-core friendly by construction. Overhead is the trace/memo cost during the initial run (often 2–5x) and propagation bookkeeping. When the delta touches a small fraction of the dependency graph, net win is routinely 10–1000x. When inputs change wholesale, it loses to recompute. Honest band: **10–1000x on small-delta workloads; 1–3x loss on full rewrites.**
- **Source:** https://www.cs.cmu.edu/~guyb/papers/ABBT06.pdf ; https://software.imdea.org/~rleywild/publications/afp08/afp08.pdf

## Mechanism 2: Differential dataflow / incremental view maintenance (Naiad lineage)

- **Mechanism:** Represent every collection as a set of (value, timestamp, multiplicity) *differences* rather than a snapshot. Operators are defined to consume and produce differences, so an update propagates work proportional to the size of the change, not the dataset. Iterative computations (PageRank, gradient descent) reuse partial state across iterations instead of restarting.
- **Evidence:** McSherry, Murray, Isaacs, Michael, "Differential Dataflow" (CIDR 2013) and Naiad (SOSP 2013): Naiad processes one second of updates in 24.4 ms where competing approaches take 7.1 s and 36.4 s — roughly 300–1500x on the incremental path. [MEASURED] (published microbenchmarks; single-node numbers included).
- **Single-core judgment:** Differential dataflow is framework-agnostic to parallelism; a single-threaded differential engine (McSherry's own later work runs single-threaded competitively) gets the full algorithmic win. The cost is an operator-rewriting tax and memory for traces. Honest band: **100–1000x on small deltas vs batch recompute; ~2–5x for heavily mutating workloads where deltas are large.**
- **Source:** https://www.cidrdb.org/cidr2013/Papers/CIDR13_Paper111.pdf ; http://www.michaelisard.com/pubs/differentialdataflow.pdf

## Mechanism 3: Pruned exact search — alpha-beta, A*, branch-and-cut

- **Mechanism:** Three instances of one idea: an admissible bound proves subtrees/paths/branches cannot contain the optimum, so they are never explored. Alpha-beta cuts minimax from O(b^d) to O(b^(d/2)) under perfect move ordering — doubling searchable depth at equal cost [THEOREM, Knuth & Moore 1975; Pearl]. A* expands only nodes on provably-optimal-potential paths; measured node expansions run 10–100x below Dijkstra on spatial grids [MEASURED, textbook-level, widely reproduced]. Branch-and-cut (Concorde) prunes TSP from (n−1)!/2 enumeration to practical solvability at n = 85,900+ [MEASURED, published records]; simple B&B is already ~10x over brute force at n=11.
- **Single-core judgment:** Purest form of work elimination — every skipped node is a theorem, not a heuristic bet (given admissibility). Zero parallelism needed; chess engines and Concorde are famously single-thread-effective at their core search. The catch: speedup depends entirely on bound quality (move ordering, heuristic tightness, cut families); adversarial or uninformative instances collapse toward the brute-force baseline. Honest band: **2x (bad ordering) to effectively unbounded vs enumeration (Concorde: "possible" vs "impossible"); typical 10–1000x vs the naive exact baseline.**
- **Source:** https://en.wikipedia.org/wiki/Move_ordering ; https://zenodo.org/records/15825858/files/TSPApproaches2025.pdf ; Concorde literature (Applegate, Bixby, Chvátal, Cook).

## Mechanism 4: Index that replaces scanning — FM-index / suffix arrays vs BLAST-style scanning

- **Mechanism:** Preprocess the text once into a compressed self-index (FM-index: BWT + rank structures) that answers substring queries in time proportional to the *query*, never touching most of the text. The skipped work — scanning the reference for every read — is provably unnecessary given the index. Suffix-array binary search gives O(m log n) per query vs O(m·n) scanning.
- **Evidence:** BWA/Bowtie vs BLAST-class tools: benchmarking studies (PLOS One 2013 RNA-seq evaluation; BMC Bioinformatics 2013 "Benchmarking short sequence mapping tools") show FM-index aligners completing in minutes what takes hours, at <1.5 GB memory; independent evaluations place the gap at 10–100x+ for short-read workloads. [MEASURED]
- **Single-core judgment:** FM-index queries are inherently sequential and cache-hostile (rank operations jump around the BWT), but they are single-threaded by design in BWA/Bowtie and still dominate. The skipped work is the entire scan of a 3 Gbp reference per query. Honest band: **10–100x vs per-query scanning for many-query workloads; ~1x (or negative) for a single query against a small text, since indexing costs more than it saves.**
- **Source:** https://journals.plos.org/plosone/article?id=10.1371%2Fjournal.pone.0052403 ; https://link.springer.com/article/10.1186/1471-2105-14-184

## Mechanism 5: Sublinear text scanning — Boyer–Moore family

- **Mechanism:** The bad-character / good-suffix heuristics let the matcher skip text characters it can prove cannot start a match. Average-case comparisons drop to O(n/m): for long patterns the algorithm *never looks at most of the text* — provably skipped work, no index required, streaming-friendly.
- **Evidence:** Knuth–Morris–Pratt lineage analysis and Moore's own retrospective ("The Boyer-Moore Algorithm", UT Austin) document sublinear behavior; glibc/memmem-class implementations ship tuned Boyer–Moore–family kernels precisely because of measured wins on long needles. [ACADEMIC] for the O(n/m) bound; [MEASURED] in the sense that production C libraries ship it on measured evidence.
- **Single-core judgment:** Zero-overhead relative to naive scanning (same memory, no index), pure win whenever the pattern is long enough for skips to exceed comparisons. Honest band: **~2–10x vs naive scan in practice; approaches ~m× asymptotically for pattern length m; ~1x for very short patterns (1–4 bytes) where SIMD scanning beats it.**
- **Source:** https://www.cs.utexas.edu/~moore/best-ideas/string-searching/

## Mechanism 6: Mathematical transform substitution — FFT in place of direct convolution / DFT

- **Mechanism:** The convolution theorem proves the DFT of a convolution factorizes into pointwise products of transforms: O(n²) multiply-adds become O(n log n). The eliminated work is not approximated away — the result is exact up to floating-point rounding. Same family: Strassen/FMM fewer multiplications, NTT for exact integer convolution.
- **Evidence:** Crossover measured at ~10–80 coefficient taps for CPU implementations (Stanford CCRMA / dsprelated analyses; Stack Overflow engineering reports); beyond crossover the asymptotic gap is n/log n — at n = 10^6 that is ~50,000x in operation count. [MEASURED] for crossover points; [THEOREM] for the complexity.
- **Single-core judgment:** FFT is the canonical single-core win — cache-blocked FFTW was built for exactly this and no parallelism is involved. The catch is that the win is asymptotic: for small n the transform overhead loses, and for the huge-n regime memory bandwidth, not arithmetic, starts to bound speedup, compressing the realized factor well below the operation-count ratio. Honest band: **10–500x end-to-end for large-n convolution/filtering vs a naive direct implementation; <1x below the crossover.**
- **Source:** https://ccrma.stanford.edu/~jos/sasp/FFT_versus_Direct_Convolution.html ; https://www.dsprelated.com/freebooks/mdft/Convolution_Theorem.html

## Mechanism 7: Summaries replacing exact computation — HyperLogLog-class sketches

- **Mechanism:** Counting distinct elements exactly requires memory proportional to distinct count and a dedup structure; a sketch keeps a fixed ~1.5 KB state and a single pass over hashed values. The eliminated work is the entire hash-set maintenance / sort / distinct machinery, replaced by O(1) per element — at the price of a small, bounded, tunable error.
- **Evidence:** Postgres-focused engineering benchmarks: HLL ≈ 2x faster than exact COUNT(DISTINCT) in a single 10M-row scan; with pre-aggregated sketches, latency on 100M+ rows drops from ~45 s to <100 ms (~450x) at ±0.4% error. [MEASURED] (engineering blog + reproduced repo; treat exact constants as workload-specific).
- **Single-core judgment:** The one-pass scan is embarrassingly single-core; the sketch even improves cache behavior (tiny working set). The honest caveat: this is a *accuracy-for-speed* trade, only valid where approximate answers are acceptable — but for telemetry/analytics that is most of the market. Pre-aggregation is doing part of the work (it is Mechanism 1/2 in disguise); pure single-pass-vs-single-pass is only ~2x. Honest band: **~2x same-pass; 100–450x when combined with pre-aggregated sketches; invalid if exactness is required.**
- **Source:** https://www.snowflake.com/en/blog/engineering/postgres-count-distinct-approximation/

## Mechanism 8: Incremental graph maintenance vs recompute-from-scratch

- **Mechanism:** Dynamic shortest-path / connectivity / reachability algorithms (Ramalingam–Reps style, and modern dynamic top-k work) repair the affected region of a previous solution instead of recomputing. The untouched region's work is provably reusable.
- **Evidence:** Experimental studies report speedups exceeding 60x over recomputation for dynamic top-k shortest paths (arXiv 2610.20062), and up to five orders of magnitude in favorable regimes for dynamic SSSP variants (INFORMS J. on Computing, "Speeding Up Dynamic Shortest-Path Algorithms"; Buriol, Resende et al.), with the honest caveat that worst cases exist where dynamic is no better. [MEASURED]
- **Single-core judgment:** These are sequential algorithms by nature; the speedup is pure work elimination with modest bookkeeping overhead. Worst case can degrade to recompute cost, so it is workload-gated (small edits per update → huge wins). Honest band: **10–1000x typical on real-world update streams; ~1x worst case.**
- **Source:** https://arxiv.org/abs/2610.20062 ; https://pubsonline.informs.org/doi/10.1287/ijoc.1070.0231

## Honorable mention (dropped from top tier)

- **Roaring bitmaps as a data view (vs hash sets):** ~4x faster intersections, up to 10x vs other compressed bitmaps (Lemire et al., arXiv 1402.6407) [MEASURED]. Real but mostly below the 5x bar alone; it earns its place *composed with* indexing/sketching rather than standalone. https://arxiv.org/pdf/1402.6407

---

## TOP-3

**1. Incremental computation as a programming model (Mechanisms 1 + 2 + 8).** Self-adjusting computation, differential dataflow, and dynamic graph algorithms are one idea at three levels of maturity, and it is the highest-leverage idea on this list: it converts "input changed slightly" from O(problem) to O(change), provably, with the machinery itself single-core-friendly. Measured bands reach 100–1000x+ on small-delta workloads, it composes with every other mechanism here, and the main costs (memo tables, versioning) are engineering, not physics. The generalizable principle: **never recompute what a proof says you already know.**

**2. Certified pruning of exact search (Mechanism 3).** Alpha-beta's √b branching, A*'s admissible-heuristic focus, and Concorde's branch-and-cut are the cleanest demonstration that *provable* work elimination beats raw speed: they turn "impossible in a lifetime" into "done this afternoon" on a single core, with the guarantee intact. The risk is bound quality — the mechanism is only as good as the theorem it uses to skip.

**3. Data views that replace scanning (Mechanisms 4 + 5).** FM-indexes and sublinear string search both delete the dominant cost of a huge real workload (scanning a corpus per query) with exact results, shipped and measured in production genomics and libc. The honest limits: they pay an indexing/preprocessing tax that only pays off over many queries or long patterns, and FM-index locality is cache-hostile — but at 10–100x measured, the margin absorbs that easily.

**Cross-cutting honest note:** nearly every mechanism here pays a fixed tax (index build, trace recording, sketch error, bound computation) and pays it off only under a workload regime (many queries, small deltas, long patterns, informative bounds). The 5–100x claim for this angle is therefore conditional on *matching the mechanism to the workload's redundancy structure* — which is itself the transferable insight: single-core 10x gains come from finding the redundancy in the workload and proving most of the work redundant against it.
