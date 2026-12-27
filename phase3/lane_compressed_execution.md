# Lane: Compressed Execution Audit — Phase 3

**Target claims audited:**
1. "Compressed execution measured 12.8× avg vs HeavyDB on real analytics (arXiv:2506.10092, 2025)"
2. "Compression-structure training 24×" (CPMA / tile-trees lineage, per phase2/lane6_algorithms.md)
3. Adjacent: BitWeaving, ALP/adaptive lossless, "PID vectorized", simdjson, dictionary+bitpacking end-to-end, 2023–2026 operate-on-compressed works.

**Deliverable:** what survives as a credible END-TO-END T2-class multiplier on a single core, with the preprocessing/conversion cost answered explicitly.

---

## 1. Verdict summary

| Claim | As stated in Phase 2 | Audit verdict |
|---|---|---|
| 12.8× avg vs HeavyDB (arXiv:2506.10092) | "on real analytics" | **Misattributed scope.** It is a **GPU vs GPU** comparison (NVIDIA A100 80 GB vs HeavyDB on the same A100), TPC-H **SF=100**, 8 queries, **geometric mean**. Not a single-core result in any sense. It is also a **composite** of three effects (engine, compression, capacity), of which compression alone contributes ~2× geomean on realistic data. |
| "24× compression-structure training" (attributed to CPMA) | arXiv, tile-trees lineage, 2023–24 | **Misattributed + distorted.** No "24×" or "training" claim exists in the CPMA paper (arXiv:2305.05055, PPoPP 2024). The 24× traces to **Yggdrasil** (Abuzaid et al., **NeurIPS 2016**): decision-tree training on RLE/dictionary-compressed features, vs **distributed Spark MLlib / XGBoost** baselines — a cluster-vs-cluster ML-training result, not single-core analytics. CPMA's own measured claims are ~1.2× avg graph algorithms, ~2× batch inserts, up to ~4× range queries vs PaC-trees (batch-parallel, multithreaded). |
| BitWeaving "HPE Labs VLDB 2013" | venue+affiliation wrong | **SIGMOD 2013**, Li & Patel, **UW–Madison**. Scan **kernel**-level only: BitWeaving/V ~10× vs a traditional (uncompressed) scan and ~6× vs SIMD scan at 12-bit codes, ~20× at 4-bit codes, ~4× for wider codes. Not end-to-end; never shipped as a full engine (lineage → QuickStep). |
| ALP (Grazulis? — no) | author wrong | **Afroozeh, Kuffó & Boncz (CWI), SIGMOD 2024** (doi:10.1145/3626717). Zstd-class ratios with **10–100× faster decode** than Zstd; community Rust port 20–27 GB/s decode. **Adopted in Apache Parquet (2026)** — on the path to [PROVEN]. Kernel-level (decode throughput), not end-to-end query. |
| "PID vectorized" | — | **UNVERIFIABLE — dropped.** No paper, system, or technique named "PID" in the vectorized/compressed-execution literature (searched acronym expansions; Phase 1/2 repo files never define it). Nearest real anchors are PDICT/PFOR (Zukowski et al., ICDE 2006) and SIMD-Scan (Willhalm et al., VLDB 2009). Per lane rules, the thread is dropped rather than cited. |
| simdjson 1–3.5 GB/s | "PROVEN" | **Confirmed [PROVEN].** Langdale & Lemire, VLDB Journal 2019: 2.5–3.5 GB/s, single core, standard-compliant, shipping open source. Note: it is a parser of *uncompressed* JSON, not compressed execution — it is evidence for the single-core SIMD scan ceiling, not a compression multiplier. |

---

## 2. Deep audit of arXiv:2506.10092 (Huang et al., "GPU Acceleration of SQL Analytics on Compressed Data", PVLDB 19, p320, 2025)

Full paper read (arXiv HTML v2, 3 Sep 2025). Methodology facts:

**What was measured — end-to-end, warm, pre-resident.**
- Full SQL queries (filter/join/group-by/aggregate/projection) implemented as PyTorch tensor programs over compressed representations (RLE, Index, dictionary, bit-width reduction). Decompression is *selective and in-loop*: e.g. RLE-mask AND plain-mask triggers a runtime conversion (RLE→Index or RLE→Plain) chosen by a selectivity threshold (20) tuned by offline profiling. So decompression is **not** one-time — but the *encoding* is.
- Timings are **warm query times, averaged over runs, after data is loaded** into GPU HBM (or CPU main memory) with caches warmed. **Encoding and sorting costs are excluded** — done offline before queries.
- Data scale: TPC-H SF 50/100/300; a production star schema (2.94 B-row fact table, 15 queried columns = 120.36 GiB plain → 56.84 GiB compressed); 34 public Tableau BI datasets (38 queries).

**The three baselines — what each "12.8×" actually is:**
1. **vs HeavyDB, 12.8× geomean, TPC-H SF=100, GPU vs GPU.** HeavyDB ran on the same A100 on plain/uncompressed data (the paper's related work classifies HeavyDB among systems that "consider input data to be already in plain format"). Crucially, the paper's own data show **HeavyDB loses to the authors' own *uncompressed* (plain) GPU execution on 6 of 8 queries** (HeavyDB wins only Q1 and Q6). So most of the 12.8× is *engine* (PyTorch tensor programs vs HeavyDB's execution), not compression. Baseline fairness is also weak on configuration: no HeavyDB tuning details are given.
2. **vs SQL Server, 12.8× sum-of-times at SF=50** (dropping to 2.6× at SF=300, a 6× larger dataset) — SQL Server on a **64-vCPU Azure D64s_v5** VM vs one A100. A multi-core-CPU-vs-GPU comparison that also includes a capacity effect (compressed data fits in 80 GiB HBM; uncompressed does not, avoiding PCIe). Production queries: 12.76× vs SQL Server, 9.52× vs Analysis Services (total).
3. **Same-hardware compression ablation (the honest number):** compressed vs plain *on the same A100, same framework*: TPC-H **up to 23.8×** (Q19 SF300: 470.1→19.8 ms) and 17.3× (Q6 SF300) — but with **query-specific sort orders** (see below); on **real BI datasets with a query-agnostic layout (V-order): geomean 2.02×, max 11.27×, and 10 of 38 queries SLOW DOWN (up to 3.13×)**. Only 73.7% of real queries benefit at all.

**The per-query-sort-order dependency (largest credibility caveat).**
The TPC-H results use **query-specific data ordering**: each table is re-sorted per query on that query's filter/join columns (Appendix B.1). Sorting l_returnflag reduces its runs from >105 M to 3 (avg run 2.86 → >100 M). The paper's own ablation shows the fragility: degrading compression from 30× to 1.87× (runs 20 M → 320 M) degrades Q17 by 6.6× and Q19 by 6×. A table cannot be simultaneously sorted eight different ways; the production/BI experiments switch to V-order (query-agnostic) precisely for this reason, and the real-data geomean drops to 2.02×.

**Single core:** the paper contains **no single-core (or any CPU-core) execution** of its compressed engine. All compressed-execution numbers are on an A100 (thousands of lanes, ~2 TB/s HBM, PyTorch kernels).

**Label:** [MEASURED] (in-paper, GPU) for the ablations; the Phase 2 claim as worded — single-core relevance, "on real analytics" — is **not supported**.

---

## 3. The "24× training" claim — resolved

Phase 2's text reads: "CPMA … yields up to **24× faster training** and **4× faster range queries** … (arXiv, tile-trees lineage, 2023–2024)".

- **CPMA** (Wheatman & Woodruff lineage; arXiv:2305.05055, **PPoPP 2024**, "CPMA: An Efficient Batch-Parallel Compressed Set Without Pointers"): full-text search finds **no "24×" and no "training"** claims. Measured: ~1.2× avg on graph algorithms, ~2× on batch inserts, up to ~3× insert throughput, **~4× range-query throughput** vs PaC-trees. The 4× is real; the 24× is not from this paper. CPMA is also batch-parallel (multithreaded), not single-core.
- The 24× actually comes from **Yggdrasil** (Abuzaid, Bradley, Liang, Feng, Yang, Zaharia, Talwalkar; **NeurIPS 2016**): training deep decision trees **directly on compressed data** (RLE per feature column + dictionary-compressed labels, vertical partitioning, sparse bitvectors) gives up to **24× speedup over existing methods — Spark MLlib and XGBoost**, i.e., *distributed* ML-training baselines.
- Verdict: the mechanism (operate on compressed representation → cache-resident → win) is real and measured, but the claim as propagated in Phase 2 is a **misattribution + scope error** (ML training vs analytics; cluster baselines vs single core). Correct citation: Yggdrasil NeurIPS 2016, 24× vs Spark MLlib/XGBoost, distributed, amortized over training epochs; CPMA PPoPP 2024, ≤4× range queries, batch-parallel. [ACADEMIC]

---

## 4. Adjacent claims, verified

**BitWeaving (Li & Patel, SIGMOD 2013).** Two layouts: BitWeaving/V (vertical, bit-sliced words) and /H (horizontal). Kernel-level scan results on compressed 4–16-bit coded columns: /V ≈ **10× vs traditional scan, ~6× vs SIMD scan** (12-bit codes), ~20× at 4-bit, ~4× above 12 bits. Predicates evaluated directly on packed bits — no decode in the loop. Scan-only; joins/aggregation not covered. T1 kernel-class evidence that coded-column predicate evaluation beats both uncompressed and decode-then-scan pipelines. [ACADEMIC]

**ALP (Afroozeh, Kuffó, Boncz; SIGMOD 2024) + FastLanes (Afroozeh & Boncz, VLDB 2023).** FastLanes: bit-unpacking layout decode at **>100 B ints/s** (scalar, auto-vectorized, ≥40 values/cycle) across Intel/AMD/Apple/AWS CPUs. ALP builds on it for floats: **Zstd-class ratios, 10–100× faster decode than Zstd**; adopted into **Apache Parquet (2026 announcement)**. These are decode-kernel numbers, but they are the mechanism by which "decompress in the loop" becomes nearly free on a single core — the key economic precondition for compressed execution without new hardware. [ACADEMIC, production adoption in progress → PROVEN]

**Dictionary + bitpacking end-to-end (the CPU-class anchors).**
- **MonetDB/X100** (Boncz, Zukowski, Nes; CIDR 2005) and Zukowski et al. ICDE 2006: lightweight compression (PFOR/PFOR-DELTA/PDICT) yields **up to ~3× end-to-end TPC-H improvement** when scan/bandwidth-bound, because decode speed ≈ bandwidth saved and more data is cache-resident. This is the oldest and cleanest *single-core-era* measurement that compressed execution beats uncompressed end-to-end. [ACADEMIC, shipping lineage (Vectorwise/Actian)]
- **C-Store** (Abadi, Madden, Ferreira; SIGMOD 2006): the taxonomy of direct operations on RLE/dictionary columns; per-operator CPU-cost reductions; established that compression-integrated execution is a design point, not a hack. [ACADEMIC]
- **BtrBlocks** (Fent, Kohn, Leis et al.; SIGMOD 2023): cascaded lightweight schemes decode **2.6×/3.6×/3.8× faster than Parquet / Parquet+Snappy / Parquet+Zstd**; end-to-end query wins follow when scans dominate. CPU, modern single-core-relevant. [ACADEMIC]
- **ZipFlow** (arXiv:2602.08190, 2026): compiler-based compressed data movement + execution on GPUs; **3.14× avg over DuckDB, 3.32× over SQL Server** end-to-end TPC-H. GPU; independent corroboration of the ~3×-over-modern-CPU-engines order for compressed+GPU stacks. [ACADEMIC]

**simdjson (Langdale & Lemire, VLDB Journal 2019).** 2.5–3.5 GB/s single-core standard-compliant JSON parsing; [PROVEN], shipping. Adjacent evidence for the single-core SIMD ceiling (memory-bandwidth-bound scanning), not a compressed-execution result.

**Direct-operable SIMD bit-slicing (arXiv:2608.26368, Aug 2026, single author).** Java Vector API bit-sliced predicate evaluation, no prior decompression; 2.4–10.8× "over scalar scans" (Java collections baseline!), 1.5–43× on extended types. **Heavily discounted**: non-peer-reviewed preprint, baseline is scalar Java, no comparison against DuckDB/vectorized engines. [SPECULATIVE as a 10× evidence point; mechanism consistent with BitWeaving.]

**Accelerating Tiled Programs with Lazy Hardware (De)compression** (arXiv:2612.18027, 2026, "Decompresso"): consumer-centric lazy hardware (de)compression — **25% geomean across 24 kernels, up to 42%**, 28% energy, 1.6% area, plus JIT compression (1.15×→1.24×); simulator + kernel measurements. This is the T3-adjacent (hardware, transparent-to-legacy) form of the idea, and it prices it honestly: **~1.25–1.42×**, an order below the software-encoding wins. [ACADEMIC — SIMULATED hardware + measured kernels]

**2023–2026 field check:** the operate-on-compressed line is active and converging on (a) FastLanes/ALP-class layouts making in-loop decode nearly free (now entering Parquet), (b) GPU systems executing directly on RLE/dictionary (2506.10092; ZipFlow), and (c) hardware lazy-decode aids (~1.25×). No 2023–2026 single-core work claims suite-level >3× from compression alone with query-agnostic layouts.

---

## 5. The preprocessing/conversion cost question — answered explicitly

1. **Encoding (compression) cost:** excluded in 2506.10092 (offline, before warm query timing) and in Yggdrasil (one-time per dataset, amortized over training). It is *not* free and is large relative to query times: the paper's production Q1 compressed columns (45.85 GB) take **2.16 s just to transfer PCIe→GPU at 21.2 GB/s**, while the measured query runs in ~12 ms — encoding (plus, for TPC-H, a per-query full-table sort) costs orders of magnitude more than one query. **Breakeven requires repeated querying of stable, redundancy-rich data** — the standard BI/warehouse regime, which is also the regime where the technique is marketed.
2. **The sort-order precondition:** the big TPC-H wins require **per-query table sorting** (offline, per query, infeasible to maintain jointly across queries); with a query-agnostic layout (V-order) the same engine's real-data geomean drops to 2.02× and 26% of queries regress. The compression "structure" is therefore query-workload-specific preprocessing, not free structure.
3. **Runtime conversion (decompression in the loop):** counted inside query times. The framework avoids it by design for RLE-RLE and RLE-dictionary operations, and pays it selectively (threshold 20) when mixed with plain columns; 10/38 real queries still hit the conversion path and slow down up to 3.13×.
4. **On modern CPU stacks the question mostly dissolves:** FastLanes/ALP-class decode at 20–100+ GB/s single-core means *decode-in-the-loop* is nearly free, and systems like DuckDB/BtrBlocks/X100 choose to decode rather than encode-per-query — at the price of the ~2–3× (scan-bound) class, not the >10× class. The >10× regime exists only where the compressed representation itself is **sub-linear work** (SUM over 3 runs instead of 300 M values), and that requires the per-query data layout above.

---

## 6. What survives as a credible END-TO-END multiplier on a single core

- **T2-class (representative suite, query-agnostic layout, preprocessing amortized):** **~1.5–3×** on scan/aggregation-bound analytics. Anchors: X100 up to ~3× (CIDR 2005); BtrBlocks 2.6–3.8× decode advantage propagating to queries when scan-bound; the 2506.10092 same-hardware geomean of 2.02× on 38 real BI queries (GPU, but the *work-reduction* component transfers); DuckDB/Parquet-class engines as the baseline regime. 26% of real queries regress — the multiplier is workload-conditional, not uniform.
- **T1-class (specific workload, per-query layout paid for):** **>10× achievable and measured — on GPU only** (up to 23.8× same-GPU ablation; RLE direct aggregation is genuinely sub-linear). A single-core CPU replication (BitWeaving-style scan + run-parallel aggregation on per-query-sorted columns) is **plausible but unmeasured** — flagged as the lane's smallest experiment (see §7). [ACADEMIC → candidate PROVEN after replication]
- **T3-class (legacy binary, no re-encoding):** **~1.25–1.42×** (Decompresso hardware lazy decode, simulator). Not a 10× lever.
- **The 12.8× number itself does not transfer to the single-core thesis.** It is (i) GPU-vs-GPU and GPU-vs-64-vCPU-CPU, (ii) mostly an engine-vs-HeavyDB effect (HeavyDB loses to plain PyTorch execution on 6/8 queries), (iii) partially a HBM-capacity effect, and (iv) inflated by per-query sort orders. The honest compression contribution with a realistic layout is **~2× geomean**.
- **Where the mechanism genuinely strengthens the 10× thesis:** compressed execution is one face of the *redundancy-exploitation / work-reduction* algorithm class (same face as change-proportional recomputation: don't revisit encoded-out redundancy). It **stacks** with SIMD scan (BitWeaving/FastLanes show the primitives compose) but it cannot supply a suite-wide ≥4.4–5.6× algorithmic multiplier on its own; Phase 2's §4 conclusion stands with the 12.8× removed as a pillar.

---

## 7. Corrections to propagate

1. phase2/SYNTHESIS.md §3 item 4 and lane6 §2/§5 + table row 5: replace "12.8× avg vs HeavyDB on real analytics" as a single-core-relevant claim with: "GPU (A100) compressed execution vs HeavyDB GPU, SF=100 geomean; engine-dominated; honest same-hardware compression effect = 2.02× geomean on real BI (query-agnostic layout), up to 23.8× with per-query sorting [MEASURED, GPU]."
2. lane6: fix "CPMA 24× training" → Yggdrasil (NeurIPS 2016, vs distributed baselines); CPMA's real numbers: ~1.2× graph, ~2× inserts, ≤4× range queries (PPoPP 2024).
3. lane6: fix BitWeaving venue (SIGMOD 2013, UW–Madison, not "HPE Labs VLDB").
4. lane6: fix ALP authorship (Afroozeh/Kuffó/Boncz, SIGMOD 2024 — "Grazulis" is not an author).
5. lane6: remove "PID vectorized" (unverifiable) or replace with the verified PDICT/PFOR + SIMD-Scan lineage.
6. Add Decompresso (arXiv:2612.18027) as the T3-priced data point (1.25× geomean) and ZipFlow (arXiv:2602.08190, 3.14× vs DuckDB) as the 2026 corroboration.

## 8. Smallest experiment (for the ladder)

**E-CE.1 (days):** On one M-class core, replicate the same-GPU ablation on CPU: TPC-H Q6/Q1 SF=10–50, columns sorted per-query vs V-order, RLE-direct SUM/COUNT vs DuckDB bitpacking scan. Falsifies the CPU transferability of the >10× T1 compressed-execution claim if run-parallel aggregation on sorted columns lands <3× vs DuckDB; validates the T2 ≈ 1.5–3× band if the query-agnostic variant lands there.
