# Phase 6 — Division D6 (Algorithms), worker algo2: Complexity-reduction findings not yet catalogued

**Division:** Algorithms (D6)
**Worker:** d6-algo2
**Date:** 2027-01-01
**Mission lanes:** recent (2020+) graph algorithms; succinct/compressed computation trade-offs; FFT-adjacent transform tricks for common kernels; batched small-problem algorithms; branchless/branch-elimination rewrites. Bar: credible ≥2× end-to-end potential, not already catalogued.

---

## 0. What I read (mandatory deconfliction inputs)

1. `AGENTS.md` — campaign rules, evidence classes, single-core purity rule.
2. `FINDINGS_MAP.md` — full graded map; relaunch queue; composition laws status.
3. `phase4/NOVELTY_DB.md` — **in full** (D1–D8 sections; the algorithm-relevant sections D5 + D6 read twice).
4. `phase5/NOVELTY_DB.md` — **in full, all 2,423 lines** (f2a/f5a/f6a/f7a/f8a/f11a/f12a/s3/s4). f6a (transforms & low-rank) and f7a (data structures) read line-by-line as the closest neighbors.
5. `phase4/d5_algorithms_frontier.md` (algorithm division) and keyword sweep of `phase4/d6_cross_domain.md` (FMM, zone maps, PPJoin, Winograd/overlap-add, io_uring sections).
6. All 15 existing `phase6/*.md` files keyword-swept (`fft|batch|branchless|succinct|swar|graph|laplacian|fmm|hierarchical`); `d7-data1.md` read in detail (succinct hash-table lane — closest neighbor).

**Method:** 10 successful web searches, zero hard rate-limit failures (2 heavy searches spaced apart by design); citation chains followed forward/backward on 6 of the 10 threads. Primary sources used: arXiv HTML/PDF (2201.01174, 2205.05982, 1509.05053, 1304.4661, 2101.03652), USENIX NSDI'19 page, ACM DL, Dagstuhl LIPIcs, Google open-source blog, zlib-ng/zlib PR logs, Lemire's blog benchmarks, GitHub engineering PRs (Ursa #422/#482, pg_warren #48), Microsoft Research TR (hub labeling), Parquet project blog (ALP adoption).

## 0.1 Deconfliction verdicts (checked, NOT re-logged)

Already in the DBs — every entry below was screened against these and is argued as a *distinct mechanism*, not a new data point:

- **FMM/hierarchical matrices** (phase4 D6), **black-box FMM** (f6a N7), **CMG/LAMG Laplacian solvers** (f6a N1), **HIF-DE** (f6a N3) → my entries contain no near-neighbor/solver-swap of that family.
- **NUFFT/FINUFFT** (f6a N2), **butterfly/Monarch** (f6a N4), **Winograd/overlap-add convolution** (phase4 D6.5) → no further transform entries staged; the FFT-adjacent lane landed on *arithmetic-transform tricks for non-Fourier kernels* (CRC folding, fastmod) instead, which the DB lacks entirely.
- **SWAR/branchless parsing** (phase4 D5), **metadata-first SIMD hash tables / Iceberg** (f7a D1/D2), **Elias-Fano / SIMD-decode family** (f7a D4), **rank/select wave** (f7a D3), **FAST bit-packed B-trees** (f7a D7), **succinct tiny-pointer hash tables + unchained dense-key table** (phase6 d7-data1) → positioned explicitly in the entries where adjacency exists.
- **ODeSSy check elimination / UJOpt** (f8a), **learned lookup PGM** (phase4 D5), **Qd-tree** (f7a D9) → the branchless lane here is *hand-derived algorithmic rewrites*, not compiler passes or learned predictors.
- **GraphBLAS/CSR/direction-optimizing BFS** (phase4 baseline; direction-optimizing re-surfaced in my sweep — not re-logged), **Graphillion/ZDD enumeration** (phase4 D5), **inGRASS sparsification** (f6a N8, boundary with F7d).
- **Compendium rows checked:** "fast sorting" (generic, complexity-reduction row), "probabilistic data structures: Bloom/count-min, 2–10× memory-bound phases" (generic), "domain units AES/SHA/CRC/GFNI" (E3 hardware row), "FFT vs DFT". No entry anywhere for: preprocessed distance oracles, bit-parallel traversal, vectorized partition/selection, Eytzinger search, invariant-divisor arithmetic, carry-less CRC folding, xor/fuse filters, SIMD automata, k-clique listing, float/string scan-native codecs.

**Dropped threads (per the verify-or-drop rule):** personalized-PageRank forward-push (SIGMOD'21 PowerPush) — faster in their plots, but no quotable ≥2× end-to-end number surfaced after honest effort → dropped. GHTree/Gomory-Hu practical min-cut — could not verify measured single-core ratios in search budget → dropped. "CORE-BFS"/XBFS supercomputer/GPU BFS — multicomponent/GPU, violates purity → dropped. Delta-stepping — parallel-orientation literature, single-core gains modest and unmeasured against good serial baselines → dropped. Small-N FFT tricks (split-radix, Rader, precomputed twiddles) — textbook, already subsumed by the "FFT vs DFT" complexity row → dropped. Monarch-on-CPU — already staged [SPECULATIVE] by f6a N4 → not duplicated.

---

## 1. Entries (STAGED for the phase-6 DB editor — not merged anywhere)

### D6-algo2-1 — Preprocessed distance-query family: Contraction Hierarchies, Customizable Route Planning, Hub Labeling/PLL

| Field | Content |
|---|---|
| **Mechanism** | Split the "answer many point-to-point distance queries on a fixed graph" problem into a one-time preprocessing phase that builds a hierarchy (node contraction + shortcut arcs) or a 2-hop label per vertex; the *query* is then a bidirectional upward search (CH) or an intersection of two small hub lists (HL/PLL) touching orders of magnitude fewer vertices than Dijkstra on the same graph. Query output is bit-exact (exact distances, exact paths). |
| **Novelty** | Not in the compendium, phase2–4 DBs, or any phase5/6 file. The campaign catalogued representation switches on *one-shot traversals* (X2: edge-list→CSR 5,300×) but never the **preprocess↔query amortization axis** — the third species of graph speedup after representation and layout. Closest catalogued item is learned-lookup (phase4 D5), which predicts *positions*, not graph distances. |
| **Evidence class** | [MEASURED, production + peer-reviewed]: CH query times <0.1 ms vs multi-second Dijkstra on continental networks (>10⁴×) — Geisberger/Sanders et al. lineage, shipped in OSRM since 2012 (Wikipedia/project docs); Hub Labeling microsecond queries, >10⁶× vs Dijkstra (Abraham et al. MSR TR-2010; PLL, arXiv:1304.4661); Storandt ISAAC 2022 for the current HL algorithmic state. All headline query numbers are single-core. |
| **Single-core applicability** | Queries: fully compliant, pure single-core. **Flag:** preprocessing as published is usually parallelized (arXiv:2412.18008), but a single-core preprocessing pass exists in all original formulations — it just takes minutes-to-hours one time; per-query economics are unaffected. No accelerator anywhere. |
| **Potential gain (honest band)** | T1 on any query-heavy segment: **10⁴–10⁶× vs Dijkstra on road-scale graphs; ~10²–10⁴× on social/complex networks for HL/PLL** (PLL's advantage shrinks on small-diameter graphs where labels grow). Not a T2 suite-wide multiplier — applies only where many distance queries hit a fixed graph. |
| **Implementation cost** | Query + preprocessing ~1–2 weeks from published pseudocode (or days using existing open code: OSRM, RoutingKit). |
| **Cheapest falsification** | ≤1 day: implement bidirectional-Dijkstra + CH on a 10⁶-node road graph (DIMACS road networks), single core, vs serial Dijkstra; exact-output sink check; expect ≥10³× on queries. Kill if <100× (labels/hierarchy not compressing the search). |

### D6-algo2-2 — Bit-parallel multi-source graph traversal (SWAR-BFS): 64 frontiers per machine word

| Field | Content |
|---|---|
| **Mechanism** | Run 64 BFS/reachability searches simultaneously by packing one source's visited-frontier into each bit of a 64-bit word; one per-node operation advances 64 searches at once (AND with the adjacency bitset). The same trick gives bitset Warshall transitive closure at O(V³/64) and 64-wide multi-source frontiers for closeness/centrality/diameter passes. It is the phase4 SWAR class (bytes→bit-lanes) *generalized to graph frontiers* — a mechanism the DB never states for graphs. |
| **Novelty** | New. Phase4 D5's SWAR entry is parsing-only ("generalizes to CSV/logs" [SPECULATIVE]); no graph-traversal entry anywhere uses bit-parallelism. Distinct from GraphBLAS (algebraic semiring on whole vectors) and from direction-optimizing BFS (edge-direction heuristic) — orthogonal, composable with both. |
| **Evidence class** | [MEASURED, engineering-grade] + [ACADEMIC]: 6× less CPU time for closeness centrality with identical output bits in production PRs (cldixon/ursa #422/#482; ExaDev/pg_warren #48 — "64 sources per pass, one bit each"); ALENEX 2025 Cluster-BFS (Wang & Gu, cs.ucr.edu) reports the bit-level component alone contributes ~20× (their 500–1119× headline requires threads). Warshall-bitset is textbook. |
| **Single-core applicability** | Fully compliant: the ~20× bit-level component is one core, one instruction stream. **Flag:** the ALENEX'25 headline numbers (500×–1119×) are thread-parallel — do NOT book them; only the ~20× bit-level term is pure. |
| **Potential gain (honest band)** | T1 on enumeration/centrality/closure segments: **10–20×** (bounded by word width and per-bit utilization; lower when sources saturate early). Composes with CSR (X2-class) — different bottleneck (compute vs representation). |
| **Implementation cost** | Days. Frontier as `uint64_t` bitmap, adjacency as bitset rows or CSR + on-the-fly word extraction. |
| **Cheapest falsification** | Half a day: 64-source batched BFS vs 64 sequential BFS runs on the campaign's traversal kernel, Sattolo-safe graph, identical visited-sets as sink. Kill if <3× (bit utilization too low on the actual graph). |

### D6-algo2-3 — Vectorized branchless partitioning/selection: vqsort-class sorting

| Field | Content |
|---|---|
| **Mechanism** | Replace comparison-swap partitioning (branchy, mispredict-bound on adversarial orderings) with SIMD partition: compare a full vector against the pivot, compress-store matches into both sides via `vpcompressb/compresd`-class instructions; a branchless partition with zero mispredicts and ~width× fewer compare operations. Quicksort recursions + a sorting-network base case complete the design. |
| **Novelty** | New as a *measured artifact*. The compendium has only a generic "fast sorting" complexity row (no artifact, no number); f8a/d11 covered *compilers searching for schedules*, not this algorithm. It is also the flagship member of the branchless-rewrite lane: branch elimination by *data-movement substitution* (compress-store), a mechanism distinct from predication (catalogued) and from ODeSSy's check-deletion. |
| **Evidence class** | [MEASURED, vendor + peer-reviewed]: Google open-source blog + benchmarks (2022): ~10× vs `std::sort` on AVX-512 hardware; independent peer-reviewed confirmation in Blacher, Giesen, Kuehne, "Vectorized and performance-portable Quicksort" (arXiv:2205.05982; ACM JEA 2023), portable across SIMD widths, ported to Crusoe/Graviton-class arms. |
| **Single-core applicability** | Fully: single thread, AVX2-class minimum (10× headline is AVX-512; AVX2 portability version measured lower in the paper). |
| **Potential gain (honest band)** | T1 on sort-heavy segments: **5–10× vs std::sort (AVX-512), 2–4× vs std::sort (AVX-2)**, exact-same output. Sorting is a common T2 kernel (index builds, top-k, joins) — contributes only on the sort segment of a suite. |
| **Implementation cost** | Low if adopting the open implementation (highway-based, Apache-2.0); ~1 week to integrate + adapt comparator. |
| **Cheapest falsification** | Half a day: build vqsort, sort 10⁷ int64 + 10⁷ uint16 keys single-thread on the campaign rig vs std::sort, identical output sinks. Kill if <2× on AVX-512 hardware. |

### D6-algo2-4 — Eytzinger-layout branch-free search with software prefetch (batched binary search)

| Field | Content |
|---|---|
| **Mechanism** | Store the sorted array implicit-heap-style (Eytzinger) so a binary search reads cache lines in BFS order of the search path, issue k-ahead prefetches derived from already-known branch outcomes, and eliminate the data-dependent branch entirely (arithmetic index update). Transforms a mispredict-serial + cache-serial search into a hidden-latency pipeline. |
| **Novelty** | New. Adjacent catalogued items: learned lookup (phase4 D5 — *predicts* positions; different mechanism: fixed layout, no model), FAST bit-packed B-trees (f7a D7 — node-structured index; Eytzinger is the single-flat-array design point Khuong–Morin show *beats* the B-tree layouts head-to-head), EF/SIMD decode (f7a D4 — compressed sequences, not search). The distinction from FAST must be kept: no nodes, no pointers, one contiguous array. |
| **Evidence class** | [MEASURED, academic, widely replicated]: Khuong & Morin, "Array Layouts for Comparison-Based Searching," ACM JEA 2019 (arXiv:1509.05053) — Eytzinger + branch-free + prefetch is the fastest layout/search combination for large n, beating binary/B-tree/vEB layouts; ~2–3× vs classic binary search out of cache in their tables. |
| **Single-core applicability** | Fully; also composes with the campaign's measured batched-probing form (search k queries at once through the same prefetched path) — batched small-problem lane. |
| **Potential gain (honest band)** | T1/T2 on binary-search-bound segments: **2–3×** vs tuned `std::lower_bound` when the array exceeds L2; ~1.0–1.2× in-cache (the ρ-cycle trap warns the out-of-cache numbers are the honest ones here — layout effects are real, unlike self-caching probe sequences). Not ≥2× suite-wide. |
| **Implementation cost** | Days (layout permutation + 30-line loop); read-only data structures only. |
| **Cheapest falsification** | Half a day: 10⁸-element sorted array, lower_bound vs Eytzinger+prefetch, out-of-L2 working set, EV-1 paired A/B. Kill if <1.3× (then it duplicates the already-counted footprint channel). |

### D6-algo2-5 — Invariant-divisor arithmetic: fastmod/libdivide/Montgomery-class transforms

| Field | Content |
|---|---|
| **Mechanism** | When a divisor/modulus is fixed across a batch, precompute one magic multiplier; per element, multiply-high + shift replaces the multi-cycle hardware `div` (whose latency the scheduler cannot hide across a dependency chain), with zero branches. Montgomery form generalizes this to modular multiplication rings (crypto, NTT, big-int kernels). This is a *transform trick for a common kernel* (integer div/mod) exactly in the FFT-adjacent sense: re-express the arithmetic in a domain where the expensive operation becomes multiplies. |
| **Novelty** | New — no div/mod entry anywhere in compendium or DBs. Adjacent to SWAR (phase4 D5) in spirit (branchless arithmetic rewrite) but a different mechanism (reciprocal-domain transform, not bit-lanes). |
| **Evidence class** | [MEASURED, blog-grade + widely replicated]: Lemire–Kurz–Rupp, "Improved modular decomposition"/fastmod (2019, lemire.me benchmarks): ~2×+ over compiler-emitted division and over libdivide on Skylake-class; libdivide (Ridiculous Fish) production. Honest caveat from the same sources: on Cannonlake+ the hardware divider improved, shrinking the margin — the band is CPU-generation-dependent. Montgomery: [ACADEMIC, standard practice in crypto/NTT production libraries]. |
| **Single-core applicability** | Fully; batched small-problem lane by construction (amortizes precomputation across a batch of operations sharing the divisor). |
| **Potential gain (honest band)** | T1 on mod/div-heavy segments: **2–5×** on Skylake-class dividers; **1.1–1.5×** on recent cores with fast dividers. Never a suite-wide term. |
| **Implementation cost** | Hours (well-understood magic-number math; libdivide/fastmod open code). |
| **Cheapest falsification** | Hours: hash-index/mod-partition kernel A/B, divisor fixed per run, EV-1 harness, PMU `div`-stall counters before/after. Kill if div-stall cycles <5% of the kernel (then nothing to transform). |

### D6-algo2-6 — CRC/checksum via carry-less-multiply folding (GF(2) transform trick)

| Field | Content |
|---|---|
| **Mechanism** | Reframe CRC-32 as polynomial remainder over GF(2) and use `PCLMULQDQ`/`pmull` carry-less multiplies to *fold* 64-byte blocks of the message into the running CRC (Barrett-style final reduction): a table-lookup+carry-chain loop becomes ~2 CLMULs per 16 bytes, fully pipelined across lanes. The same GF(2)-transform gives SIMD erasure-coding (Isa-l) and GHASH. |
| **Novelty** | Positioned as the *realization gap* behind compendium row E3 ("domain units AES/SHA/CRC/GFNI, 2–10× per domain, PROVEN"): the hardware row exists, but no DB entry states the algorithmic folding that actually delivers it, nor that deployed code (legacy zlib byte-tables) still leaves 2.5–8× on the table — a concrete T3-adjacent gap (drop-in library swap). |
| **Evidence class** | [MEASURED, production]: zlib-ng PRs (CLMUL 8-byte + 64-byte folding paths), zlib PR #1366 (Chromium-derived PCLMUL kernel), measured ~8 bytes/cycle on Skylake-class (≈0.125 cyc/byte, near the port-5 CLMUL throughput limit) vs ~1–1.5 bytes/cycle for slicing-by-8 tables; 12→30→61→81 GB/s portable→CLMUL→AVX2→AVX512 on 1 MiB inputs in independent 2024–25 benchmarks. |
| **Single-core applicability** | Fully: one core, one SIMD unit; the AVX-512 path is a bigger constant on the same mechanism. |
| **Potential gain (honest band)** | T1/T3 on checksum-bound segments: **2.5–8×** vs table-based (baseline-dependent); relevant wherever checksums/hashes gate I/O or integrity paths. |
| **Implementation cost** | Low — adopt zlib-ng/isa-l implementations (permissive licenses). |
| **Cheapest falsification** | Hours: benchmark campaign build with table CRC vs CLMUL-folded CRC on 1 MiB and 4 KiB buffers; verify identical CRC outputs; kill if segment is not checksum-bound. |

### D6-algo2-7 — Xor / Binary Fuse filters: the 2020–24 measured upgrade of the catalogued Bloom row

| Field | Content |
|---|---|
| **Mechanism** | Invertible-hash fingerprint filter: n keys → one fingerprint per key XOR-distributed into slots; a query recomputes the candidate slot triple and checks 3 fingerprint loads with no branches (SIMD-friendly). Binary Fuse filters (2022) construct from a *peeling* solve so storage lands within ~13% of the information-theoretic lower bound (vs 44% overhead for Bloom, 23% for Xor). |
| **Novelty** | Completes a catalogued class, in the same way f7a D3 completed rank/select: compendium row "probabilistic data structures — Bloom filters, count-min — 2–10× memory-bound phases, PROVEN" is stale at its 2000s design point. Mechanism is different from Bloom (per-key fingerprints on a solved linear system vs per-element hashed bits with false-positive collision noise). Zone maps (phase4 D6) are *ordering* pruning; filters are membership — disjoint mechanisms. |
| **Evidence class** | [MEASURED, academic, peer-reviewed]: Graf & Lemire, "Binary Fuse Filters: Fast and Smaller Than Xor Filters," arXiv:2201.01174 (ACM JEA 2023); Xor filters (ACM JEA 2020): ~1.5–2× faster lookups than Bloom at 40% less space; Binary Fuse: within 13% of lower bound, construction >2× faster than Xor, query speed maintained. |
| **Single-core applicability** | Fully; the win channels are exactly the campaign's two: fewer cache lines per query + smaller footprint (cache-residency multiplier — the same channel the PGM entry (phase4 D5) identified but via a different structure). |
| **Potential gain (honest band)** | Component-level: **1.5–2× on membership-check segments + footprint −30–45%** feeding the cache-residency channel; not standalone ≥2× end-to-end except in filter-dominated workloads (then more). Staged because it is a free swap where Bloom already exists. |
| **Implementation cost** | Hours — reference C implementations are small and public. |
| **Cheapest falsification** | Hours: drop-in replace a Bloom gate in a campaign kernel; measure lookup segment + working-set deltas; kill if <1.2× segment gain and no measurable footprint channel. |

### D6-algo2-8 — Hyperscan-class SIMD automata matching (shufti/truffle literal sieves + hybrid NFA/DFA)

| Field | Content |
|---|---|
| **Mechanism** | Two-layer transform for pattern matching: (1) SIMD character-class sieves (shufti/truffle) that use one SIMD shuffle/compare to *disqualify most stream positions* before any automaton step — the prefilter is a byte→bitmask transform, branchless and cache-light; (2) only surviving positions reach the NFA/DFA, whose state width was engineered so transitions fit in a few cache lines. Decomposition of the pattern set into literal + automaton parts amortizes across thousands of patterns. |
| **Novelty** | New. f4a/phase4 SWAR-parsing covers *parsing*; there is no automata/regex entry anywhere. It is a filter-then-verify instance (phase4 D6 PPJoin class) but with a SIMD-sieve prefilter mechanism the DB lacks, and it is one of the largest *shipped* single-core text-throughput results in existence. |
| **Evidence class** | [MEASURED, production + peer-reviewed]: Intel Hyperscan, NSDI 2019 (Wang et al., "Hyperscan: A Fast Multi-pattern Regex Matcher for Modern CPUs") — >10 Gbps single core, thousands of patterns, vs few-hundred-Mbps traditional engines (10–100× class on the same task). |
| **Single-core applicability** | Fully: headline numbers are per-core streaming throughput. |
| **Potential gain (honest band)** | T1 on multi-pattern-scan segments (log/IDS/wire inspection): **10–100× vs conventional regex engines**; T2 only if the suite contains a scan segment. |
| **Implementation cost** | Low to adopt (open source); zero to falsify. |
| **Cheapest falsification** | Half a day: matched-pattern scan of a 1 GB log with std::regex/PCRE vs Hyperscan, identical match sets as sink; kill if the segment isn't scan-bound. |

### D6-algo2-9 — Sparse k-clique enumeration via degeneracy orientation + recursion (Danisch–Sozio lineage)

| Field | Content |
|---|---|
| **Mechanism** | Orient the graph by degeneracy order, recurse on induced subgraphs with effective-degeneracy-bounded lists; lists stay tiny on power-law graphs so the recursion visits each clique once with small per-node cost — same-output replacement for naive/pivot enumeration whose cost explodes. |
| **Novelty** | New (no enumeration entry beyond ZDD/symbolic, phase4 D5 — this is the *explicit* enumeration counterpart, output-identical, no symbolic set algebra). Year honesty: the core paper is 2018 (WWW), slightly pre-2020, but it anchors a 2020+ practical wave (k-clique counting, temporal variants) and was never screened by the campaign's census. |
| **Evidence class** | [ACADEMIC→MEASURED, in-paper]: Danisch, Balalau, Sozio, "Listing k-cliques in Sparse Real-World Graphs" (WWW 2018; hal-02085353) — single-threaded version ~an order of magnitude faster than prior SOTA on real graphs, exact same output. |
| **Single-core applicability** | Fully: the sequential version already wins; parallelism is optional. |
| **Potential gain (honest band)** | T1 on clique/motif-counting segments: **5–20× vs prior enumerators** (graph-dependent). |
| **Implementation cost** | Days (pseudocode complete in paper; open implementations exist). |
| **Cheapest falsification** | 1 day: k=3,4 on a campaign-scale graph, vs pivot-based baseline, identical output lists. Kill if <2× on the actual graph family. |

### D6-algo2-10 — Scan-native compressed formats beyond integer codes: ALP (floats) and FSST (strings) — minor entry, dedup-flagged

| Field | Content |
|---|---|
| **Mechanism** | ALP (SIGMOD 2024) detects float values that are integers after a diatomic cut (c₁·10ᵉ), bit-packs them with EF-class codes, and decodes **~2.6 doubles/cycle** — an order of magnitude faster random access than other lossless codecs (reproducibility report confirmed). FSST (VLDB 2020) compresses strings via an 8-bit symbol table learned per block, decompressing at LZ4-class GB/s with *random access* per string, enabling query-on/lazy-decompress-in-scan. |
| **Novelty** | f7a D4 catalogued the monotone-*integer* EF/SIMD family and the "decompress-in-loop vs search-in-compressed" distinction. ALP and FSST are the float and string instances **not** covered by that entry (different value domains, different mechanisms: cut-transform vs symbol table), and both carry 2024–25 production adoption (Parquet/ DuckDB) that makes them the deployable design points. Staged as one minor entry with the duplication flag explicit. |
| **Evidence class** | [MEASURED, peer-reviewed + reproducibility report]: ALP SIGMOD'24 + reproducibility report (ACM SIGMOD 2024); FSST PVLDB 13(12) 2020; DuckDB scan measurements 10–21% (single-thread FSST scan improvement) — modest end-to-end, the headline is decode rate. |
| **Single-core applicability** | Fully. |
| **Potential gain (honest band)** | T1 on memory-bound scan segments over float/string columns: **~2×** where the compressed column drops below the bandwidth wall (the honest mechanism: bytes moved), 1.1–1.3× otherwise. Included for completeness of the compressed-computation lane, not for the ≥2× bar on its own. |
| **Implementation cost** | Low (libraries open; Parquet integration shipping). |
| **Cheapest falsification** | 1 day: scan 10⁹ doubles under ALP vs uncompressed vs ZSTD-decode-then-scan on the campaign rig; the gain must appear as bytes-moved reduction (PMU), else kill. |

---

## 2. Single-core purity ledger

- **Pure single-core (no flags):** D6-algo2-3 (vqsort), -4 (Eytzinger), -5 (fastmod/Montgomery), -6 (CRC folding), -7 (fuse filters), -8 (Hyperscan), -9 (k-clique), -10 (ALP/FSST).
- **Flagged:** D6-algo2-1 (CH/HL): *queries* are single-core; published *preprocessing* often uses threads — the single-core form exists but costs more one-time preprocessing time; book only query-side ratios. D6-algo2-2 (bit-parallel BFS): the ~20× bit-level term is pure; the 500–1119× figures in ALENEX'25 are thread-parallel and are explicitly **not booked**.

## 3. Composition notes for the DB editor (under the phase-4 D7 laws)

- **Same-bottleneck max() pairs:** Eytzinger (D6-algo2-4) vs learned-lookup/FAST (already catalogued) — all attack search-on-miss-latency; max(), not product. Fuse filters (D6-algo2-7) vs zone maps (phase4 D6) — both prune before touching data, but by disjoint mechanisms (membership vs range ordering); compose, then re-measure.
- **Predicted-multiplicative pairs:** representation/preprocess species (D6-algo2-1, -2, -9) compose with the campaign's measured layout/batch levers because they change *work*, not *latency hiding* — same argument f6a made for solver swaps; treat as the "exponent-flipping" species, capped only by segment coverage.
- **New species named for the census:** the preprocess↔query amortization axis (D6-algo2-1) and the GF(2)/reciprocal arithmetic-domain transforms (D6-algo2-5, -6) are two mechanism classes absent from the workload census questions to date.

---

## 4. Top-3 strongest findings

1. **Preprocessed distance-query family (D6-algo2-1).** 10⁴–10⁶× measured, shipped for a decade, exact outputs, single-core queries, cheap to falsify — the campaign's largest catalogued graph result (X2, 5,300×) has an unlogged sibling class that dwarfs it on the query-heavy regime, and it defines the preprocess↔query amortization axis the census never asked about.
2. **Vectorized branchless sorting (D6-algo2-3).** ~10× vs std::sort, peer-reviewed, open source, AVX-512 single core; the flagship of a branchless-rewrite mechanism (compress-store partitioning) that generalizes to selection/partition/join kernels — and a direct candidate kernel for the campaign's layout-unlocks-SIMD composition tests.
3. **Bit-parallel multi-source traversal (D6-algo2-2).** ~20× pure single-core term from a one-day implementation; the first staged instance of SWAR applied to graph frontiers; composes with X2/CSR under the saturation laws; production-verified in two independent codebases with bit-identical outputs.
