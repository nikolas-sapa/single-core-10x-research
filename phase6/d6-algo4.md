# Phase 6 — Division D6 (Algorithms), worker algo4: Compressed-data computation beyond the catalogued — readers, decode rates, and the honest single-core ceiling

**Division:** Algorithms (D6)
**Worker:** d6-algo4
**Date:** 2027-01-01
**Mission lanes:** vectorized decompression-then-compute vs compute-on-compressed measured comparisons (single-core); dictionary-encoding arithmetic; bit-packed scan kernels measured; Parquet/ORC reader fast paths (DuckDB/ClickHouse measured single-thread decode rates); the honest single-core ceiling for compressed scan + filter + aggregate vs uncompressed; does the 12.8× strike (phase 3) hold against the best 2024–2025 readers.

---

## 1. What I read (mandatory deconfliction inputs)

1. `AGENTS.md` — campaign rules, evidence classes, single-core purity rule, never-invent rule.
2. `FINDINGS_MAP.md` — full graded map; the 12.8× strike is recorded as STRONG ("honest single-core compression ≈2× (1.5–3×; 10 of 38 real BI queries slow down)"); C5/C6 measured composition results noted.
3. `phase4/NOVELTY_DB.md` — in full (all D1–D8 sections).
4. `phase5/NOVELTY_DB.md` — full 2,423 lines, with the compression-adjacent sections read line-by-line: f7a D1 (metadata-first hash tables), D2 (Iceberg), D3 (rank/select wave), **D4 (Elias-Fano practical completion + the decompress-in-loop vs search-on-compressed distinction)**, D5 (ART), D7 (FAST B-trees), D9 (Qd-tree), D10 (Chilimbi ranking rule); f6a, f2a keyword-checked.
5. `phase6/NOVELTY_DB.md` — full 1,887 lines (merged waves 1+2), including Division 6 (D6b-1..10 from d6-algo2) and Division 7 (D7b-1..7 from d7-data2, incl. **D7b-4 FSST**), Appendices A/B.
6. **Sibling reports of my division, read in full:** `phase6/d6-algo2.md` (10 entries — its D6-algo2-10 already touches ALP/FSST) and `phase6/d6-algo3.md` (9 entries — approximation/streaming lane; no overlap with mine). Also keyword-swept `phase6/d7-data1/2/3.md` (closest neighbor division: d7-data3 covers DuckDB's probe/hash path — my reader lane is disjoint).
7. `phase3/lane_compressed_execution.md` — **the 12.8× strike, in full** (the claim I am ordered to attack), plus greps of `phase3/SYNTHESIS.md`, `lane_algorithm_discovery.md`, `lane_redteam.md`.
8. Keyword sweeps across `phase3/`, `phase4/`, `phase5/`, `phase6/`, `optimization_techniques/` for: `parquet|orc|duckdb|clickhouse|reader|btrblocks|fastlane|decode|ussr|omhash|oministore|gubner|prewhere|lazy material|anyblox|vortex|velox|IAA|analytics accelerator|sboost|optimistic|dictionary`.

**Method:** 17 successful web searches (3 hard 429 rate-limit hits; each retried after a 50–60 s backoff per the AGENTS.md pacing rule — no hammering); citation chains followed both directions on 6 threads (Duck-in-the-Lake ← decode-tax framing; FastLanes layout → FastLanes File Format; bandwidth-bound law → FastLanes "decode free at 3 bits"; dictionary-code arithmetic → C-Store → USSR/OMHash; AnyBlox → Vortex/PR ecosystem; IAA → DuckDB integration). Primary sources opened or verified: PVLDB 18 p4017 (AnyBlox), PVLDB 18 p4629 (FastLanes File Format), PVLDB 17 p148 (Zeng columnar formats), arXiv:2602.18775 (DaMoN'26), arXiv:2606.22423, arXiv:2608.02268, ICDE'20 USSR PDF, DaMoN'18 DOI, Velox lib.io blog, ClickHouse 25.8 release + Altinity blog, CMU ADMS'25 IAA paper PDF. One thread honestly dropped (see §6).

---

## 2. Deconfliction section — what is already catalogued (checked, NOT re-logged)

Every entry below was screened against the three DBs + the compendium before staging; my entries are argued as distinct mechanisms or measurement records:

- **BitWeaving/V+H** (phase3 audit, SIGMOD'13 numbers, kernel-level scan) — my bit-packed lane adds the *post-2024* reader/state only where it is a new artifact, not a restatement of the 2013 numbers.
- **ALP + FastLanes layout decode** (phase3: 10–100× faster decode than Zstd, 20–27 GB/s Rust port, Parquet adoption) and **f7a D4** (EF/PEF/SIMD decode ~0.7 cyc/int) — the *layout* and *codec* design points are catalogued. My new material is (a) the **decode-throughput law** that predicts the bandwidth ridge, (b) the **FastLanes File Format** as a system with end-to-end scan numbers, (c) measured **decode-cost share** in real readers.
- **FSST** (D7b-4, merged) — string codec; not re-logged.
- **BtrBlocks** (phase3: decode 2.6–3.8× faster than Parquet variants) — not re-logged; the "FastLanes ~7× faster than BtrBlocks" head-to-head is recorded only as a relative note inside my format entry.
- **X100/MonetDB PFOR/PDICT, C-Store compression-execution taxonomy, Vectorwise** (phase3) — the *storage-side* dictionary lineage. My dictionary entry is **code-domain arithmetic on group/join/hash paths with measured production ratios**, which no DB entry carries.
- **Zone maps** (phase4 D6), **Qd-tree** (f7a D9), **SuRF/Proteus** (D7b-1) — pruning/zone machinery; my ORC entry cites zone-map quality as a *reader* property (Zeng VLDB'24), not a new pruning technique.
- **DuckDB hash-table probe path** (d7-data3 D3-2) — join probe internals; disjoint from my file-format reader lane.
- **Decompresso hardware lazy decode** (phase3, ~1.25×), **ZipFlow** (GPU, 3.14× vs DuckDB), **arXiv:2506.10092** (the struck 12.8×), **arXiv:2608.26368** (SIMD bit-slicing, discounted) — all catalogued; my accelerator entries (IAA, Membrane, Oasis) are recorded as **purity-flagged boundaries**, new names, none restated.
- **simdjson** (phase3) — parse ceiling anchor; not re-logged.
- **The 12.8× strike itself** (phase3) — I attack *with new evidence*, I do not re-argue; see §5 verdict.

Grep verdicts: `anyblox`, `ussr`, `omhash`, `prewhere`, `lazy materialization`, `velox`, `IAA`, `sboost`, `duck in the lake`, `bandwidth-bound` — **zero hits in any DB or compendium** before this report. The reader fast-path lane (file formats, reader engineering, decode-rate measurement) is genuinely unscouted territory: phase 3 audited *compression multipliers* and *codec kernels* but never priced the *reader* as a kernel pipeline.

---

## 3. Entries (STAGED for the phase-6 DB editor — not merged anywhere)

### D6d-1 — The Parquet decode-share measurement: decoding is ~half of single-core query time on lakehouse data

| Field | Content |
|---|---|
| **Mechanism** | A measured attribution of single-core analytical query time when the DBMS reads Parquet directly: per-format parsing, RLE/defiltering, bit-unpacking, dictionary expansion, and filtering dominate the profile. This fixes the *denominator* for every compressed-scan claim: the max end-to-end gain from perfectly eliminating decode work is 1/(1 − f_decode). |
| **Evidence** | "Should I Hide My Duck in the Lake?" (DaMoN 2026; arXiv:2602.18775): **Parquet decoding alone = ~46% of TPC-H SF=30 runtime on DuckDB running on one core**; ~half of per-query runtime across TPC-H, ClickBench, and TPC-DS. The authors' proposed fix is SmartNIC offload (see D6d-9 boundary entry) — the *measurement* is the single-core-relevant part. [MEASURED] |
| **Novelty** | No DB entry quantifies decode cost share. Phase 3 audited compression *multipliers* (compressed vs plain) but never the decode-share profile of real readers; the "2× honest band" verdict had no cost-attribution anchor. This is the anchor. |
| **Evidence class** | [MEASURED] (in-paper, single-core profile; DaMoN'22 workshop lineage of the decode-tax argument, Oasis arXiv:2608.02268 states the same "decoding tax" framing for cloud paths). |
| **Single-core applicability** | The measurement is single-core by construction. Purity flag on the *proposed solution only* (SmartNIC hardware — recorded separately in D6d-9). |
| **Potential gain (honest band)** | Framework/ceiling term, not a technique: max gain from decode elimination alone ≈ **1.85×** (1/(1−0.46)) on Parquet-path TPC-H-class single-core runs [MODEL anchored on the measured share]. Sets how much of the compressed-execution thesis is actually a *reader-engineering* thesis. |
| **Implementation cost** | n/a (measurement anchor). |
| **Cheapest falsification** | Half a day: DuckDB TPC-H SF=10–30, one core, taskpolicy-pinned, PMU attribution of the scan operator + a decode-disabled ablation (native-format ingestion path as the zero-decode control); kill the anchor if the decode share lands <15% at SF=10 (i.e., the 46% is scale-dependent — then record the share curve, not the number). |

### D6d-2 — The decode-throughput ridge law: a predictive honest-ceiling instrument for compressed scans

| Field | Content |
|---|---|
| **Mechanism** | For a columnar scan, the achieved bandwidth fraction is **f = min(1, T_dec · b / (8β))**, where T_dec = decoder value throughput (values/s, compute-bound regime), b = bit-width per value, β = sustainable memory bandwidth. The scan is bandwidth-bound iff b < b* = 8β/T_dec (the "ridge"). Below the ridge, decompress-then-compute is already free and compression pays only the bytes-moved ratio; above it, decode cost caps the scan and compute-on-compressed or faster decoders pay. |
| **Evidence** | "When Is a Columnar Scan Bandwidth-Bound? A Decode-Throughput Law and Its Cross-Hardware Validation" (arXiv:2606.22423): validated across encodings, selectivities, and two dissimilar ISAs (x86/AVX2 and Apple M4/NEON) with low median error; reproduces FastLanes' "decode is free at 3 bits" as the high-T_dec limit. Open microbenchmark harness (github.com/samyama-ai/bandwidth-bound-scan). [MEASURED, cross-hardware] |
| **Novelty** | The DB has no predictive scan model of any kind. Phase 3's verdict (1.5–3× band) is an empirical summary; this law *explains and prices* it: with FastLanes-class T_dec (~70 values/cycle, D6d-3), b* is large enough that realistic BI column widths sit at or below the ridge — which is exactly why modern readers converge on the bytes-moved band and why the 12.8× composite had to be engine-dominated. The law also gives the campaign a per-kernel instrument: measure T_dec + β once on our M3, predict every compressed-scan ratio before running it. |
| **Evidence class** | [MEASURED, cross-hardware, third-party] — the strongest evidence class available short of running it ourselves. |
| **Single-core applicability** | Fully — the law is stated for one core's decode pipeline and one memory channel; no parallelism anywhere. |
| **Potential gain (honest band)** | Not a gain — a **ceiling instrument** (same tier as D8-OS-7's walk-share audit and D7's composition laws): converts "compressed scan" proposals from open-ended claims into one-parameter predictions. Consequence already extractable: with β ≈ 20–50 GB/s single-core and T_dec ≈ 5–10 Gval/s (conservative scalar-ish decoders), b* ≈ 16–40 bits — most real columns are *compute-bound on decode*, i.e., reader engineering (D6d-7/8) is the binding lever, not compression choice. [MODEL from measured parameters] |
| **Implementation cost** | Hours to apply (the harness is open; T_dec and β are two microbenchmarks). |
| **Cheapest falsification** | Half a day: measure T_dec for one unpacker and β (stream bench) on our M3; predict f for 3 Parquet columns of known b; verify against a kperf-counted scan (EV-2 protocol). Kill if the prediction misses by >2× — then the law is hardware-specific and gets demoted to [SIMULATED]. |

### D6d-3 — The FastLanes File Format (PVLDB 2025): the first Parquet successor measured end-to-end on the campaign's axis

| Field | Content |
|---|---|
| **Mechanism** | A self-contained file format (successor to Parquet from the same CWI group) whose columnar encoding is native FastLanes/FSST/ALP — SIMD-consumable bit-planes and symbol codes as the *storage* format, not a decode layer over byte-stream compression. The layout phase 3 catalogued (VLDB'23) is promoted to a file format with page/frame structure, statistics, and a reader. |
| **Evidence** | "The FastLanes File Format" (Afroozeh et al., PVLDB 18, p4629, 2025): better compression ratio **and** faster decompression than Parquet ("win-win"); summary claims ~40% better compression and ~40× faster decode than Parquet — the 40× is **kernel-only, low-bit-width, dataset-specific** and must not be booked end-to-end (flagged per the never-multiply-baselines rule). Unpacking rate up to ~70 values/cycle, ≈52 GB/s, bandwidth-bound at 3 bits. Open code (cwida/FastLanes + fastlanes-vldb2025 reproducibility package). [MEASURED, in-paper + reproducibility package] |
| **Novelty** | Phase 3 catalogued the FastLanes *layout* as a decode kernel; the **format-as-system** with end-to-end scan evidence is new. Adjacent catalogued items (BtrBlocks, ALP-in-Parquet) are codec-swap-into-Parquet design points; this is the replace-the-format design point. |
| **Evidence class** | [MEASURED] (peer-reviewed PVLDB'25 with reproducibility package); the 40× headline demoted to kernel-only [MEASURED, kernel], end-to-end band below. |
| **Single-core applicability** | Fully — single-core scan rates are the paper's own measurement regime (data-parallel decode works per-core). |
| **Potential gain (honest band)** | T1/T2 lakehouse scan segments: **1.5–3× end-to-end vs Parquet readers** [MODEL from decode-rate ratio + compression ratio, consistent with the phase-3 band]; more only on decode-bound column widths per D6d-2's ridge. |
| **Implementation cost** | Low to evaluate (reproducibility package); high to deploy (new format). |
| **Cheapest falsification** | 1 day: TPC-H SF=10 columns, single core, FastLanes FF scan+filter vs DuckDB Parquet reader vs native DuckDB format, EV-1 paired; kill if <1.2× E2E vs the Parquet path (then the format win is kernel-only and the phase-3 band absorbs it). |

### D6d-4 — AnyBlox: self-decoding datasets — the reader becomes per-dataset compiled code

| Field | Content |
|---|---|
| **Mechanism** | Ship the decoders *with* the dataset as sandboxed (Wasm-class) compiled units; any engine calls them through one interface. The reader fast path stops being a format-maintenance problem: each column carries its optimal decoder (FastLanes-style unpackers, FSST, RLE-specialized kernels), and the engine pays a uniform sandbox boundary instead of a per-format reader stack. |
| **Evidence** | AnyBlox (Gienieczko, PVLDB 18, p4017, 2025): **6 GB/s single-thread decode throughput with ~5% scan-latency overhead vs native implementations; >2× lower scan latency than Parquet scans** on analytical queries; pronounced on ClickBench; open reproducibility package (github.com/AnyBlox/vldb-2025). [MEASURED] |
| **Novelty** | New. The DB has no entry for the "decoder-as-shipped-code" mechanism; it is the structural answer to the reader-gap problem D6d-8 documents (every engine reimplements every format, badly). Cross-ref: Vortex (vortex-data, production Rust lakehouse format) is the engineering cousin; its bit-packed filtered-scan PRs (e.g., vortex #10281) are production evidence the same lane is active. |
| **Evidence class** | [MEASURED] (peer-reviewed, single-thread headline numbers in-paper). |
| **Single-core applicability** | Fully — single-thread scan latency is the reported metric; the sandbox boundary is one core's work. |
| **Potential gain (honest band)** | T1/T2 Parquet-path scan segments: **≥2× scan latency [MEASURED, in-paper]**; end-to-end query gain bounded by the decode share (D6d-1: ≤1.85× on TPC-H-class) [MODEL]. |
| **Implementation cost** | Medium (framework exists; integration = new read path). |
| **Cheapest falsification** | 1 day: run the AnyBlox reproducibility package single-threaded on our rig vs DuckDB's Parquet reader; sink = identical query results; kill if <1.3× scan latency (then the 2× is hardware-specific to their rig). |

### D6d-5 — Dictionary-code arithmetic, the 2025–26 production wave: group-by/join/hash on codes, not decoded values

| Field | Content |
|---|---|
| **Mechanism** | Keep low-cardinality columns in code space end-to-end through the operators: hash the code (fixed-width integer) instead of the string, group by codes, join by code equality, compute SUM/AVG with per-dictionary-entry precomputation and per-row integer arithmetic, aggregate and compare directly on encoded values. The decode that remains happens once per *dictionary entry*, not once per row. Distinct mechanism from BitWeaving (bit-sliced predicates) and from FSST (random-access string decode): this is **operator-domain code arithmetic**. |
| **Evidence (all measured, production-graded)** | Polars PR #30522 (2026): keeping Parquet dictionary-encoded strings as dictionaries instead of materializing — **group-by 1.4–2.4×, two-key group-by up to 1.9×, joins 1.2–1.5×** on 30M-row low-cardinality strings. quixote PR #1444: hash-join probes directly on codes — **2.2–6× across join types**. ClickHouse issue #137181: hash the LowCardinality key once per unique value — 10M×1M INNER JOIN **0.44 s → 0.33 s (1.33×)**. Databend PR #20873: encoded-column function eval/grouping/aggregate — ClickBench CPU time 399→344 s, TPC-H 0.73× CPU. MatrixOne issue #35435: decimal arithmetic + SUM/AVG + group lookups on codes in the scan. Academic root: C-Store's direct-operation taxonomy (catalogued, phase3 — storage side only) completed by **USSR/OMHash** (D6d-6). [MEASURED, production PRs + peer-reviewed root] |
| **Novelty** | No DB entry carries arithmetic-on-codes with measured ratios. The compressed-execution lane (phase3) covers *scan* predicates (BitWeaving) and *codec decode* (ALP/FSST); the group/join/hash operator path on code space is uncatalogued despite being shipped across at least five engines in 2025–26. |
| **Evidence class** | [MEASURED, production engineering records; ratios author-measured, single-source each — red-team flag: PR-grade numbers, not replicated studies]. |
| **Single-core applicability** | Fully — per-row/per-probe one-core work reduction; none of the mechanisms touches parallelism. |
| **Potential gain (honest band)** | Segment-level on string/low-cardinality join+group+aggregate paths: **1.2–6×** (join probe the top of the band, whole-ClickBench the bottom: ~1.16× CPU); ~0 on high-cardinality numeric columns (dictionary degenerates to raw). Composition: work-reduction species (like D6b's preprocess axis) — composes multiplicatively with layout/batch levers per the saturation laws' argument, then re-measure. |
| **Implementation cost** | Medium in an engine with dictionary columns; hours to falsify with Polars/ClickHouse settings toggles. |
| **Cheapest falsification** | Half a day: E2f-style hash join with string keys — probe on codes (dictionary-resident) vs decoded strings, single core, identical join output sink; predicted ≥1.5× on low-cardinality keys; kill if <1.2× (then the wins were engine-baseline-embedded). |

### D6d-6 — USSR/OMHash + OmniStore (ICDE 2020): the missing CPU-native measured anchor for compressed execution

| Field | Content |
|---|---|
| **Mechanism** | An execution engine designed *from the ground up* for compression-aware single-node query processing: partitioned optimistically-compressed hash tables (OMHash — compressed entries are stored and probed, decompression only on the rare mismatch path) and optimistic string compression (OmniStore — strings compared and hashed in compressed form with fast incompressibility detection). This is the full-system version of D6d-5's per-operator trick, published as a HyPer-lineage research engine. |
| **Evidence** | Gubner & Leis (CWU/TUM), "Efficient Query Processing with Optimistically Compressed Hash Tables & Strings in the USSR," ICDE 2020: **2× end-to-end on real BI workloads; up to 25× on micro-benchmarks; 4× (small strings) to 80× (large strings) on string compare/hash micro-kernels; hash probe incl. tuple reconstruction up to 2.5× with reduced LLC misses.** [MEASURED, in-paper, single-node] |
| **Novelty** | Absent from every DB (grep: zero hits). Strategic role: it is the *fair CPU baseline* the phase-3 audit said was missing — an independent, CPU-native, query-agnostic-layout demonstration that compressed execution lands at **~2× end-to-end real BI**, exactly inside the phase-3 honest band (1.5–3×). It corroborates the strike rather than reopening it. |
| **Evidence class** | [MEASURED, peer-reviewed; author-measured, baseline is a strong in-memory engine (HyPer-class), which the phase-3 audit standard requires]. |
| **Single-core applicability** | Yes — author measurements are single-node; the mechanisms (compressed probe paths, compressed string compare) are per-row one-core work. No purity flag beyond the usual author-reported caution. |
| **Potential gain (honest band)** | T2: **~2× E2E real BI** [MEASURED]; micro-segments (string-heavy probes) higher but baseline-embedded — book the 2×. |
| **Implementation cost** | High as a system; irrelevant as an anchor. |
| **Cheapest falsification** | 2 days: replicate the OMHash probe segment (compressed-entry hash table vs plain) in the E2f harness with string keys at 1.2–1.4× compression; predicted 1.5–2.5× on the probe; kill if <1.2× (then optimism-path overheads dominate at our sizes). |

### D6d-7 — Velox SIMD Parquet DELTA decode: the worst reader gap measured and closed (production record)

| Field | Content |
|---|---|
| **Mechanism** | Parquet's DELTA (binary-packed) encodings decode through a scalar bit-copy loop in most readers; replacing it with SIMD batched unpacking (single unaligned load + lane extraction) closes the gap to the PLAIN (pre-unpacked) encoding. |
| **Evidence** | Meta Velox engineering write-up, "From copyBits to SIMD: Accelerating Parquet DELTA Decoding in Velox" (2025): DELTA decode went from **8× slower than PLAIN to within 1.8×**; TPC-H Q12 wall time **2.9×** from the decode path alone (CPU time on the Q12 scan 5.0 s → 2.8 s with one unaligned-load fix). [MEASURED, production engineering, blog-grade rigor — single-source, red-team flag] |
| **Novelty** | No DB entry prices Parquet's DELTA/DELTA_BYTE_ARRAY decode gap — the single worst reader inefficiency in the format the entire lakehouse ecosystem reads. Companion finding: JVM-side explicit Vector-API SIMD often does NOT beat HotSpot C2's auto-vectorized scalar code on bit-unpacking (cdelmonte decode-shape lab, JDK 25) — the win requires native SIMD shapes, a portability caveat for any T2 booking. |
| **Evidence class** | [MEASURED, production] (vendor engineering measurements; not peer-reviewed). |
| **Single-core applicability** | Fully — decode loop on one core. |
| **Potential gain (honest band)** | Segment-level on DELTA-encoded columns: **1.6–3×** on the scan segment; E2E bounded by decode share (D6d-1). |
| **Implementation cost** | Low-medium (reader patch; Velox code open). |
| **Cheapest falsification** | Hours: microbench DELTA vs PLAIN decode before/after the Velox patch approach on our rig; kill if the scalar DELTA loop is already within 1.2× of PLAIN on M-series (i.e., the 8× gap is x86-specific). |

### D6d-8 — The reader fast-path ledger: measured reader-vs-native gaps define the lakehead T1 headroom

| Field | Content |
|---|---|
| **Mechanism** | A Parquet/ORC reader is a kernel pipeline (thrift metadata → page defiltering → RLE/bit-pack decode → dictionary expansion → zone pruning → lazy materialization), and each stage has a measured gap between shipped readers and the fast path: (a) **ClickHouse 25.8 native Parquet reader** (page-level min/max filtering + PREWHERE support): **avg 1.81×** read improvement over the previous reader; full-scan Parquet ≈ 1.5 GB/s/core vs native MergeTree faster (Altinity 2025 measurements); (b) **lazy materialization / late decoding** (ClickHouse 2025 release): decode only rows that survive the filter and columns that survive projection — case-study 219 s → 139 ms (1,576×) on a Top-N-over-wide-tables workload [extreme case, flagged workload-specific]; (c) **format comparison** (Zeng & Zhang, VLDB 17, p148, 2024: Parquet decodes fastest among Parquet/ORC/Arrow thanks to simpler integer encodings; ORC's finer-grained zone maps prune selections better; ORC's nested-structure decode cost grows with schema depth; and the VLDB Journal 2025 formats study — Parquet best compression/decode trade, ORC row-batch dictionary overhead). |
| **Evidence** | ClickHouse release notes + Altinity blog [MEASURED, vendor]; Zeng & Zhang PVLDB'24 + VLDB Journal 2025 (arXiv:2411.14331) [MEASURED, peer-reviewed]. |
| **Novelty** | No DB entry prices the *reader* at all — the campaign's compressed-execution audit treated "DuckDB-class engine" as the baseline but never decomposed the reader pipeline whose gaps (2–10× per stage, cumulative ~2–4× E2E on Parquet paths) are the T1 headroom for lakehouse workloads. |
| **Evidence class** | [MEASURED, vendor + peer-reviewed mix]. |
| **Single-core applicability** | Fully — all cited numbers have single-core-relevant configurations; flags: the 1,576× lazy-materialization case is Top-N-specific (do not book it as a scan multiplier); Altivity's 1.5 GB/s scan number is network-instance-influenced (treat ±2×). |
| **Potential gain (honest band)** | T1 (Parquet-path lakehouse scans): **2–4×** cumulative from reader fast paths [MODEL from the per-stage measured gaps]; T2: absorbed into the D6d-1 decode-share ceiling. |
| **Implementation cost** | High per system (reader rewrite); low to *verify* (settings/query-shape changes: PREWHERE-style filters, column pruning, row-group sizing). |
| **Cheapest falsification** | 1 day: DuckDB single-core TPC-H/ClickBench subset — {Parquet default, Parquet with aggressive row-group min/max pushdown, native format} paired A/B; the E2E spread estimates the reader-gap share; kill if <1.3× spread (then shipped readers are already near fast path on our rig). |

### D6d-9 — Accelerator offload boundary entries: IAA, Membrane, Oasis — priced and purity-flagged (record, do not book)

| Field | Content |
|---|---|
| **Mechanism** | Three 2025–26 systems move the decode off the CPU core: (a) **Intel In-Memory Analytics Accelerator (IAA)** integrated into DuckDB's Parquet reader for Deflate — beats Snappy **2.51× compression / 3.15× decompression**, fastest in most scenarios (CMU ADMS 2025 "A Hot Take on the Intel Analytics Accelerator for DBMSs"); (b) **Membrane** (arXiv:2504.06473): bank-level DRAM-PIM filtering; (c) **Oasis** (arXiv:2608.02268): FPGA SmartNIC Parquet decoding in the network datapath, almost **2× DuckDB throughput** by hiding decode. |
| **Novelty** | New names in the DB; staged as **boundary/negative for the single-core thesis**: IAA is a same-package dedicated engine (not a second general core, but not the one measured core either — an inline accelerator analogous to the excluded AMX-only-if-tiles caveat); Membrane and Oasis are explicit PIM/SmartNIC offloads. Their value to the campaign is *calibration*: the fair-hardware pricing of decode offload (2–3.15×) quantifies what the decode tax is worth externally, corroborating D6d-1's ~1.85× in-core ceiling. |
| **Evidence class** | [MEASURED, third-party/peer-reviewed] for the hardware numbers; **purity verdict: non-compliant** for Membrane/Oasis; IAA purity-flagged (dedicated accelerator — book nothing from it into single-core portfolio math). |
| **Cheapest falsification** | None needed — boundary record. |

---

## 4. The honest single-core ceiling for compressed scan + filter + aggregate (synthesis, per the mission)

Four terms, each with a measured anchor; the ceiling is their composition under the saturation laws:

1. **Decode-elimination term (reader engineering):** 1/(1 − f_decode) ≈ **1.85×** on Parquet-path TPC-H-class single-core workloads (f_decode = 0.46 measured, D6d-1); captured by FastLanes-class decoders (D6d-3/7), AnyBlox (D6d-4), reader fast paths (D6d-8). [MEASURED anchors + MODEL composition]
2. **Bytes-moved term (bandwidth-bound scans):** compression ratio 2–4× pays only where b < b* (D6d-2's ridge); with modern T_dec the realistic columns sit at/near the ridge, so the honest term is the phase-3 band: **~1.5–3×** [MEASURED, phase3 + FastLanes + USSR corroboration].
3. **Code-domain work-reduction term (dictionary arithmetic):** **1.2–6× segment-level** on string/low-cardinality group/join/hash paths (D6d-5/6), ~0 on high-cardinality numerics; work-reduction species, composes with terms 1–2 then re-measure. [MEASURED production]
4. **Sub-linear representation term (RLE/direct aggregation on per-query-sorted columns):** up to **23.8× GPU-measured** (phase 3); **no CPU replication exists** (searched explicitly — see §6 drop note). The only >10× single-core route; status unchanged from phase 3 and still unmeasured (E-CE.1 pending).

**Ceiling verdict (T2, query-agnostic layouts, preprocessing amortized):** **~2–4× end-to-end** — the phase-3 1.5–3× band, widened slightly upward by the code-arithmetic term, with every widening term carrying a production-PR evidence caveat. **(T1, per-query layouts):** >10× remains plausible-but-CPU-unmeasured; nothing in 2024–2026 literature has closed that gap.

## 5. Verdict on the 12.8× strike vs the best 2024–2025 readers

**The strike holds, and the new evidence reinforces it.** The best 2024–2025 readers (FastLanes File Format, AnyBlox, Velox SIMD DELTA, ClickHouse's native Parquet reader) do two things that compress the compression-multiplier rather than expand it: (a) they make decompress-then-compute effectively free at realistic bit-widths (70 values/cycle unpacking; the ridge law shows BI columns sit at/near bandwidth-bound), raising the *uncompressed-quality baseline*; (b) their measured end-to-end wins over Parquet paths (~1.8–2.2×) sit inside the honest band, confirming the decode tax was a reader-engineering gap, not evidence that compressed execution has a hidden 10×. An independent CPU-native engine (USSR, ICDE'20) lands at 2× E2E real BI with full compression-aware execution — the fair-CPU-baseline confirmation phase 3 wanted. The >10× regime still requires per-query-sorted sub-linear representations, GPU-measured only, CPU replication still absent. **Recommendation: the phase-3 corrections stand; add D6d-1's decode-share and D6d-2's ridge law as the mechanistic instruments; book D6d-5/6 as the CPU-native measured anchors.**

## 6. Dropped threads (verify-or-drop rule)

- **A CPU single-core replication of RLE-direct aggregation on per-query-sorted columns (the phase-3 E-CE.1 experiment):** explicitly searched ("RLE direct aggregation single-core CPU replication"); nothing published 2024–2026 does it. Dropped as a find — recorded as a *still-open falsifier*, not claimed.
- **"AnyBlox >2×" as a suite-wide claim** — in-paper scan-latency only; end-to-end bounded by D6d-1's ceiling; recorded, not extrapolated.
- **A specific "compiled Parquet decoder codegen" SIGMOD/ICDE paper** — search surfaced only AnyBlox (Wasm-carried decoders) and the VLDB Journal formats study; no separate codegen-decoder paper could be verified with measured numbers. Dropped rather than half-claimed; re-check if it appears.
- **Polars/ClickHouse "Parquet reading is 10–100× slower than native" style claims** — blog-grade, thread-count-inflated; only the single-core-relevant subsets (1.5 GB/s scan, 1.81× reader improvement) were booked, with flags.
- **The 18-billion-numbers/s SBoost figure and the FastLanes 40×** — kernel-only microbenchmarks; booked only inside their kernel-scope entries, never E2E.

## 7. Single-core purity ledger

- **Pure, no flags:** D6d-1 (measurement is single-core; solution flagged separately), D6d-2 (law is one-core), D6d-3, D6d-4, D6d-5, D6d-6, D6d-7, D6d-8.
- **Purity-flagged (recorded as boundaries, book nothing):** D6d-9 in full — IAA (dedicated same-package accelerator), Membrane (DRAM-PIM), Oasis (SmartNIC FPGA).

## 8. Composition notes for the DB editor (under the phase-4 D7 laws)

- **D6d-1's decode-share is a ceiling constant, not a technique** — same tier as D8-OS-7's walk-share: it caps, never adds.
- **D6d-2's ridge law amends the phase-3 band's mechanism column:** the 1.5–3× band is the bytes-moved term active only below the ridge; above the ridge, reader engineering (D6d-7/8) is the binding lever. Predicted interaction with the campaign's batch levers: decode-in-loop scans are stream-shaped (contiguous, prefetch-friendly) — batch decoupling's max() rule applies against D6d-2's bandwidth ceiling, so batch × compressed-scan gains saturate at β, consistent with the measured batch × compression = 1.007 neutrality (phase4 D7) — now explained, not just observed.
- **D6d-5/6 are work-reduction species:** compose multiplicatively with representation/layout levers (per the f6a argument), then re-measure; max() against FSST (D7b-4) where both would decode strings (FSST decodes strings, code-arithmetic avoids decoding — actually complementary: FSST for storage of high-entropy strings, code-domain ops for low-cardinality keys).

## 9. TOP-3 strongest findings

1. **The decode-share measurement + the ridge law (D6d-1 + D6d-2).** Parquet decoding is ~46% of single-core TPC-H query time on DuckDB, and a cross-hardware-validated law (f = min(1, T_dec·b/(8β))) predicts exactly when scans stop being compute-bound — together they give the campaign its first *predictive honest-ceiling instrument* for the entire compressed-scan lane: max decode-elimination gain ≈1.85×, bytes-moved band ≈1.5–3×, and an explanation of why batch × compression measured neutral. Both falsifiable in ~half a day each on our own rig.
2. **Dictionary-code arithmetic, the 2025–26 production wave + USSR as the fair CPU anchor (D6d-5 + D6d-6).** The first measured, single-core-native compressed-execution evidence the DB lacked: group-by/join/hash directly on codes at 1.2–6× segment level across five engines, and a peer-reviewed full system (ICDE'20) landing at 2× end-to-end real BI — independently confirming the phase-3 honest band and giving the strike its missing CPU-native corroboration.
3. **The reader fast-path ledger and its negative (D6d-8 + D6d-7 + D6d-3/4).** The reader pipeline — never priced anywhere in the campaign — carries measured stage gaps (DELTA decode 8×→1.8× after SIMD; reader improvements avg 1.81×; self-decoding datasets ≥2× scan latency; FastLanes FF a measured format replacement), defining a real 2–4× T1 headroom for lakehouse workloads — while the honest negative stands: **no 2024–2026 work replicates the >10× compressed-execution claim on a single CPU core**, so the 12.8× strike holds unamended.
