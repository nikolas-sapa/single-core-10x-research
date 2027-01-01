# Blind Scout Report: Data Structures & Representation (blind-data)

## Angle

How the **layout and format of data itself** — independent of (or orthogonal to) the algorithm operating on it — changes single-core CPU speed, and the strongest *measured* examples. This includes: field vs. struct interleaving (SoA/AoS), cache-optimized tree/array layouts, lightweight compressed encodings, dictionary encoding, bitmap representations, hash-table metadata layouts, perfect-hash representations, and succinct representations.

## Method

- 11 web searches attempted; 9 returned results (2 rate-limited and retried/dropped).
- Citation chains chased from blog posts into primary sources: Algorithmica (hpc), CuriousCoding (static search trees), Khuong & Morin (ACM JEA), Lemire/Boytsov (SIMD-BP128, SPE 2015), Boncz/Zukowski/Nes (MonetDB/X100, CIDR 2005), Afroozeh & Boncz (FastLanes, VLDB 2023), Chambi/Lemire et al. (Roaring, arXiv:1402.6407 and 1603.06549), Pibiri & Trani (PTHash, arXiv:2104.10402), Langmead et al. (Bowtie, Genome Biology 2009), Bender/Demaine/Farach-Colton (cache-oblivious B-trees, FOCS 2000 / SICOMP), O'Neil & Quass bit-sliced indexing lineage, CSR-Adaptive SpMV survey (arXiv:2404.06047).
- Labels: [MEASURED] = published or reproducible benchmark numbers; [ACADEMIC] = peer-reviewed claim without an end-to-end single-core number I could verify; [THEOREM] = proven bound; [SPECULATIVE] = my judgment, dropped where unverifiable.

---

## The 8 strongest mechanisms

### 1. Cache-optimal search-tree array layouts (Eytzinger / B-tree / vEB / S+ trees)

- **Mechanism:** Keep the *same* comparison-search algorithm, but reorder the array into an implicit heap-order (Eytzinger) or pack B-tree nodes/S+ super-nodes into cache lines so the top levels of the tree sit in one or two cache lines and the access pattern becomes prefetchable. Combine with branchless comparisons and software prefetch. van Emde Boas layout achieves the same without knowing the cache size: search cost Θ(1 + log_{B+1} N) memory transfers — asymptotically optimal. [THEOREM]
- **Evidence:** Khuong & Morin, "Array Layouts for Comparison-Based Searching" (ACM JEA 2017, arXiv:1509.05053): naive sorted-array binary search is ~3x faster than C++ `std::set` (red-black tree) purely from layout/pointer removal; Eytzinger is fastest at large n. CuriousCoding static search trees: on a 4 GB input, ~27 ns/query vs ~1150 ns for standard binary search — **40x**; Eytzinger+branchless+prefetch alone measured ~6–12x at 1 GB (batched), ~2x for single batched queries on very large arrays. [MEASURED]
- **Single-core judgment:** The largest clean, single-core, layout-only win I found. It works because the workload is latency-bound on pointer-free DRAM misses; the layout converts ~log2(N) unpredictable misses into ~log_{cache-line} (N) predictable ones.
- **Honest band:** **2x–40x** depending on whether queries are batched/prefetchable (40x batched at 4 GB; 2–6x for single queries; <1x for data already in L2).
- **Source:** https://curiouscoding.nl/posts/static-search-tree/ ; arXiv:1509.05053 ; https://en.algorithmica.org/hpc/data-structures/binary-search/

### 2. Lightweight columnar compression: bitpacking + dictionary + RLE (FastLanes class)

- **Mechanism:** Encode numeric columns in fewer bits (min-max FOR, delta, dictionary, RLE, bitpacking) so a scan moves far fewer bytes; decode with SIMD in a layout (FastLanes) where all bit-width kernels are uniform and register-friendly. Scans become bandwidth-bound, and the decoded stream can be *faster than scanning the uncompressed array*.
- **Evidence:** FastLanes (Afroozeh & Boncz, VLDB 2023): decoding **>100 billion integers per second** per core, with decode functions store-bound even writing to L1; queries on compressed data faster than on uncompressed in-memory arrays. Lemire & Boytsov (SIGMOD/SPE 2015, arXiv:1209.2137): SIMD-BP128 ~2x faster than the then-fastest varint-G8IU/PFOR; >4 billion ints/s decode on a single desktop core. Damon'15 (Polychroniou et al.): lightweight compression alongside SIMD fast scans without decompression cost. [MEASURED]
- **Single-core judgment:** Probably the most production-validated mechanism on this list — it is the core of DuckDB, Parquet engines, ClickHouse. Single core, single column: bandwidth saving directly multiplies scan speed.
- **Honest band:** **1.5x–10x** for scan-heavy workloads vs naive row storage; >10x only when fused with dictionary/RLE selectivity or when comparing against a badly laid out baseline.
- **Source:** https://www.vldb.org/pvldb/vol16/p2132-afroozeh.pdf ; arXiv:1209.2137 ; https://dl.acm.org/doi/10.1145/2771937.2771943

### 3. Dictionary encoding + columnar vectorized execution (the X100 stack)

- **Mechanism:** Replace repeated large values with small integer codes into a per-column dictionary, store column-at-a-time, and execute vector-at-a-time instead of tuple-at-a-time. This is layout-of-data plus layout-of-execution, but the enabling move is representational: small fixed-width codes fit many values per cache line and per SIMD register and make in-cache vectorized predicate evaluation possible.
- **Evidence:** MonetDB/X100 (Boncz, Zukowski, Nes; CIDR 2005) reports outperforming commercial DBMSs by **one to two orders of magnitude (10x–100x)** on compute-intensive queries over in-memory data, attributing this to columnar + dictionary ("enumerated") storage + vectorization; hundreds of MB/s to >1 GB/s per core scan throughput at 2005 CPU speeds. [MEASURED]
- **Single-core judgment:** The clearest real-world demonstration that changing representation (not inventing new algorithms) yields order-of-magnitude single-core speedups in a mature system class.
- **Honest band:** **10x–100x vs 2005-era commercial row engines**; against a modern well-engineered row store, the band collapses to roughly 2x–10x. The 100x end is partly credit for execution model, not layout alone.
- **Source:** https://www.cidrdb.org/cidr2005/papers/P19.pdf

### 4. Roaring bitmaps (hybrid dense/array/run-container representation)

- **Mechanism:** Represent integer sets as two-level containers — dense bitmaps for high-density blocks, sorted 16-bit arrays for sparse blocks, run-length containers for contiguous ranges — chosen adaptively per 65,536-value chunk. Set operations become chunk-dispatched word-AND/OR loops, largely branch-predictable and SIMD-friendly.
- **Evidence:** Chambi, Lemire, Kaser, Danieluk, "Better bitmap performance with Roaring bitmaps" (arXiv:1402.6407; Software—Practice & Experience 2016) and follow-up arXiv:1603.06549: intersection **~4–5x faster than WAH and Concise** across densities, with cases up to ~900–1000x, plus lower memory. Used in production (Lucene/Elasticsearch, Druid, Spark, ClickHouse). [MEASURED]
- **Single-core judgment:** A rare example where the *compressed* representation is faster than both the uncompressed bitmap and the prior compressed schemes — representation choice removed the usual compression/speed tradeoff.
- **Honest band:** **4x–1000x vs WAH/Concise** (tail cases drive the 1000x); vs an uncompressed bitset, Roaring is faster mainly on sparse/low-density data, roughly 1x–5x.
- **Source:** https://arxiv.org/abs/1402.6407 ; https://ar5iv.labs.arxiv.org/html/1603.06549

### 5. Branch-free, pointer-free sorted structures replacing pointer-chasing trees

- **Mechanism:** Replace pointer-based structures (red-black trees, skip lists) with implicit-index contiguous arrays (sorted arrays, Eytzinger/B-tree arrays), removing per-node pointer loads, allocator locality loss, and branch mispredicts on tree descent.
- **Evidence:** Khuong & Morin: plain sorted array ~3x faster than `std::set` for search; branch-free binary search up to 2x faster than branchy for n within L1/L2; >6x for 1000+-key range scans with layout-optimized structures. [MEASURED]
- **Single-core judgment:** This is "layout" in its purest form: no new algorithm, just deleting indirection. It generalizes to any pointer-heavy structure (linked lists → SoA arrays with u32 indices).
- **Honest band:** **2x–6x** for lookup workloads vs pointer-based containers; can exceed this on huge datasets where every tree level is a DRAM miss.
- **Source:** arXiv:1509.05053 ; https://dl.acm.org/doi/10.1145/3053370

### 6. Open-addressing hash tables with SIMD-scanned metadata (SwissTable class)

- **Mechanism:** Store a 1-byte control byte per slot in a contiguous 16-slot group; scan a whole group's control bytes with one SIMD compare to filter candidates before touching keys. Flat arrays replace per-node allocation (chaining) — the layout change (open addressing + metadata array) is what makes the SIMD probe possible.
- **Evidence:** Abseil `absl::flat_hash_map` vs `std::unordered_map`: ~25 ns vs ~60 ns per integer-key lookup (**~2–3x**); insert 20–25 ns vs 250+ ns at 4M keys (~10x) in independent benchmarks (hashbench, Renzibei benchmark). [MEASURED]
- **Single-core judgment:** Biggest adoption success of this list — Google, Rust std `HashMap` (hashbrown), .NET, Zig all converged on this layout independently, which is strong evidence the ~2–5x band is real and robust.
- **Honest band:** **2x–3x lookup, up to ~5–10x insert/erase** vs node-based chaining at scale; ~1x for tiny tables fitting in L1.
- **Source:** https://github.com/allenwang0/hashbench ; https://renzibei.com/en/analysis-and-conclusion/

### 7. Minimal perfect hash functions (PTHash class) for static key sets

- **Mechanism:** For a static key set, replace general-purpose hashing + collision handling with a learned/constructed MPHF (~2–3 bits/key) mapping keys directly to their slot — lookup becomes hash + a couple of memory touches, no probing, no empty-slot scanning.
- **Evidence:** PTHash (Pibiri & Trani, arXiv:2104.10402, SIGIR 2021): for the same space budget, **2–4x (up to 2–6x) faster lookups** than prior state-of-the-art MPHFs, at 2–3 bits/key, billions of keys supported; survey arXiv:2506.06536 confirms PTHash/PTHash-CLI as the speed frontier. [MEASURED]
- **Single-core judgment:** A representation that converts a data-structure problem (hash table) into a pure function evaluation. Strong for read-only workloads (dictionaries, filters, indexes); the restriction to static data is the main practical cost.
- **Honest band:** **2x–6x** vs the best competing MPHF lookups; vs a good general hash table, roughly 1.5x–4x end-to-end (collision handling and cache misses removed).
- **Source:** https://arxiv.org/pdf/2104.10402 ; https://arxiv.org/pdf/2506.06536

### 8. Succinct FM-index / Burrows-Wheeler representation (Bowtie class)

- **Mechanism:** Represent a large text (human genome) via BWT + compressed rank/select structures (~2 bits/base) so that pattern matching needs only the index in RAM — the compact representation itself fits in cache hierarchy portions where the naive suffix-array representation cannot, turning a workload that was I/O- or memory-capacity-bound into one that runs at CPU speed.
- **Evidence:** Langmead et al., "Ultrafast and memory-efficient alignment of short DNA sequences to the human genome" (Genome Biology 2009): Bowtie aligns reads at ~25x+ the throughput of earlier likely-unique-alignment tools while using ~1.3 GB for the human genome index (vs multi-GB suffix arrays of the era); the FM-index is credited as the main contributor. Bowtie2 index ~3.2 GB. [MEASURED]
- **Single-core judgment:** Here the representation doesn't just speed up a fixed workload — it changes which workloads are feasible on one core/one machine. Bandwidth saved by 2-bits/base encoding directly converts to aligner throughput.
- **Honest band:** **~10x–25x** vs predecessor alignment approaches of 2009 (combined representation + algorithm); vs a naive in-RAM suffix array today, more like 2x–5x throughput plus a 4–8x memory reduction.
- **Source:** https://link.springer.com/article/10.1186/gb-2009-10-3-r25 ; https://bowtie-bio.sourceforge.net/bowtie2/manual.shtml

---

## Dropped / lower-confidence candidates

- **AoS→SoA re-layout alone:** solid but the honest band is only **1.4x–4x** (Algorithmica, dev.to/medium benchmarks; also Stack Overflow discussions showing AoS can win on small data or non-vectorized loops). Kept as context, not a top mechanism — too small alone.
- **Cache-oblivious van Emde Boas B-trees (Bender/Demaine/Farach-Colton):** [THEOREM] Θ(1 + log_{B+1} N) transfers without knowing B, but measured single-core gains over a well-tuned cache-aware B-tree are modest (~1–2x); folded into mechanism 1. Source: https://erikdemaine.org/papers/CacheObliviousBTrees_SICOMP/paper.pdf
- **Bit-sliced indexes + SIMD predicate evaluation:** O'Neil & Quass lineage plus recent BitEngine (VLDB'26) reporting 2.4x–10.8x over scalar scans [MEASURED] — strong, but partially overlaps mechanisms 2/4; noted as an adjacent confirmed win.
- **Adaptive sparse-matrix formats (CSR-Adaptive ~14.7x over CSR):** the headline numbers are GPU-oriented; single-core CPU evidence was thin in what I could verify. Dropped as a top mechanism.

## TOP-3

1. **Cache-optimal search-tree array layouts (Eytzinger → B-tree/S+ super-nodes, branchless + prefetch)** — the cleanest single-core layout-only win: same algorithm, re-laid-out data, measured **40x** on 4 GB inputs (batched), 2–6x realistic unbatched, plus a matching asymptotic theorem for the vEB variant. Best evidence quality-to-spectacle ratio found.
2. **Lightweight columnar compression with SIMD decode (FastLanes / bitpacking / dictionary)** — >100 billion integers/s/core decode, scans on compressed data faster than on uncompressed; the mechanism that rebuilt the DBMS industry's single-core scan performance, from MonetDB/X100 (10x–100x vs 2005 commercial engines) through DuckDB today.
3. **Roaring bitmaps** — a representation where compression *increases* speed (4–5x, up to ~1000x vs WAH/Concise intersections) rather than trading it for space; independently validated by its adoption as the standard bitmap format across Lucene, Druid, ClickHouse, and Spark.
