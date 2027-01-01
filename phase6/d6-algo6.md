# Phase 6 — Division D6 (Algorithms), worker algo6: WAVE-6 CLOSURE AUDIT — what five waves never searched, judged and closed

**Division:** Algorithms (D6)
**Worker:** d6-algo6 (wave 6, final planned worker per division)
**Date:** 2027-01-01
**Mandate:** closure. Audit what waves 1–5 covered in the algorithm space, name what they never searched, judge whether the gaps matter, and close the division honestly with a coverage table.

---

## 0. What I read (mandatory deconfliction inputs)

1. `AGENTS.md` — campaign rules, evidence classes, single-core purity, never-invent rule.
2. `FINDINGS_MAP.md` — in full (101 lines): graded ledger, the C5/rt-c5 fair-baseline amendment, C2's 4.58× work-deletion result, the relaunch queue, "the honest map to >10×".
3. `phase6/SYNTHESIS.md` — in full (203 lines, all three addenda): composition laws 1–6 + E1 exception, E3.0/E3.0b dataflow closure, the executable composition model in `phase6/hypergraph/`, the revised open list.
4. `phase6/NOVELTY_DB.md` — the complete merge (4,072 lines, waves 1–5; ~414 entries per SYNTHESIS Addendum 2). Read structurally in full (every section header), then line-by-line for every D6 section: D6b-1..10 (wave 2), D6c-1..9 (wave 3), D6d-1..9 (wave 4), D6-algo5-1..6 (wave 5), plus the wave-5 divisions whose mechanisms brush the algorithm space (D3M5 R1–R12 scatter lane, D10E-1/5/6 bit-level crypto classes, D7e-7 succinct-in-hot-loops), Appendix A (deconflicted-out), Appendix B (dropped threads, all waves), and both merge reports.
5. **Sibling reports of my division, read in full:** `d6-algo2.md` (10 entries: preprocess↔query axis, SWAR-BFS, vqsort, Eytzinger, fastmod, CRC folding, fuse filters, Hyperscan, k-clique, ALP/FSST), `d6-algo3.md` (9 entries: sketches, blocked Bloom, bitstate, HyperANF, incremental ladder, anytime, sampling, exchange-rate census, soft-heap negative), `d6-algo4.md` (9 entries: decode-share, ridge law, FastLanes FF, AnyBlox, dictionary-code arithmetic, USSR, Velox DELTA, reader ledger, accelerator boundaries), `d6-algo5.md` (6 entries/verdicts: stable-sort wave, in-place-merge negative, BMSSP negative, CO-BFS negative, radix-partitioned join, scan/grep closure). **Provenance note: `d6-algo1.md` does not exist** — the wave-1 slot for Division 6 was never filled (the DB's own lane context confirms "no wave-1 report existed for Division 6"; the f9a chemistry-lane failure left it open). Division 6 effectively began at wave 2.
6. Cross-checked outside the DB: `phase2/lane6_algorithms.md` (Roaring bitmaps catalogued there, SPE 2016), `phase4/d5_algorithms_frontier.md` (cache-oblivious drop verdict, fractional-cascading negative), `phase5/NOVELTY_DB.md` f7a sections (Roaring-vs-EF intersection falsifier already designed), `phase3/lane_incremental.md` (incremental framework), `phase6/d5-compiler4.md` D5W4-9 (**graph reordering already catalogued** — Balaji & Lucia IISWC'18, avg 1.47×/max 2.59× with the amortization predicate), `phase6/d12-alt4.md` (HNSW appears only inside a dropped boundary entry, as a baseline name).
7. Keyword census across `phase2–6/`, `optimization_techniques/`, `literature_review/` for gap candidates: `roaring, morton, z-order, pdep, pext, gallop, set intersection, posting list, HNSW, vector search, edit distance, bitap, shift-and, suffix array, suffix tree, union-find, disjoint set, triangle count, external memory, external sort, NVMe, SSD, ssd-resident, out-of-core, EM-BFS, TPIE, stxxl, Merkle, persistent data structure, minhash, LSH, RCM, reverse cuthill, gorder, rabbit order, vertex reorder, graph relabel, degeneracy order, space filling`.

**Method:** 6 web searches (1 synthetic answer treated as unverified data throughout; no 429s hit, no hammering). Primary sources surfaced and quoted at publisher level: Edlib (Oxford Bioinformatics 2017, primary page + PDF), SFVInt (arXiv:2403.06898, peer-reviewed variant-length decoding with measured cycles/value), Umbra (CIDR 2020 primary PDF URL verified), FlashGraph/MOSAIC (arXiv/tech-report PDFs), HNSW TPAMI 2020 context. Figures reached only via search-synthesis are labeled as such and de-rated below — per rule 2, anything I could not trace to a primary or clearly-attributed source was dropped rather than booked.

---

## 0.1 Deconfliction section — what I checked, and what the five waves already hold (NOT re-logged)

Everything below was screened before staging; my entries are argued as *new tiers/classes*, not new data points in a covered class:

- **Graphs:** representation (X2, 5,300×), direction-optimizing BFS, bit-parallel multi-source frontiers (D6b-2), sketch-propagation (D6c-4 HyperANF), preprocess↔query distance queries (D6b-1 CH/CRP/HL), k-clique enumeration (D6b-9), SSSP theory (D6-algo5-3 BMSSP, negative in practice), cache-oblivious BFS (D6-algo5-4, negative at cache scale), F3 GraphBLAS verdict. **Graph reordering/relabeling is already catalogued** — D5W4-9 carries the measured Balaji–Lucia numbers and the amortization predicate; I add nothing there.
- **Sort:** vqsort (D6b-3), stable-sort wave (D6-algo5-1), in-place stable merge negative (D6-algo5-2), learned-sort 1.49× over radix, AlphaDev base cases (D11-2), radix sort as the honest integer baseline. Canon-closed per d6-algo5.
- **Hash/join:** D7's four waves (Swiss/F14, Iceberg, dense-key, Robin Hood verdict, DuckDB probe path, perfect-hash aggregation, SimdHT-Bench) + D6's C2 probe deletion, D6d-5 code-domain joins, D6-algo5-5 radix partitioning. Every join phase catalogued.
- **Approximation/streaming:** D6c-1..9 (quantile sketches, blocked Bloom, bitstate, HyperANF, anytime, sampling, the exchange-rate census, soft-heap negative). Closed.
- **Incremental:** D6c-5 ladder (Fenwick/DABA/deque/segment tree/sqrt/sparse) + `phase3/lane_incremental.md`'s coarse framework. Closed.
- **Compressed execution:** D6d-1..9 (decode-share 46%, ridge law, formats/readers, USSR 2× E2E anchor) + phase-3 strike. Closed at 2–4× honest ceiling.
- **Canon audit:** d6-algo5 closed BFS/sort/join/scan/grep/SSSP per shape.
- **Scattered cross-checks that killed candidate gaps:** `Roaring` → catalogued (phase2 lane6; f7a holds a designed Roaring-vs-EF intersection falsifier — set-intersection-as-primitive is at least staged there). `gorder`/graph reordering → D5W4-9. `edit distance` → PPJoin filter-then-verify (phase4 D6.3) and the GSI APU hardware boundary (D12d-4) — but **no bit-parallel-DP entry** (see D6-algo6-3). `minhash` → D10E-7's sketch-first bio tricks (adjacent, not ANN). `fractional cascading` → dropped negative, phase4 D5. `FM-index` → dropped for joins, but BWA-MEM2 vectorized FM-index is catalogued (D7e-7).
- **Dropped-thread ledger check (Appendix B):** no prior D6 worker dropped anything resembling my four staged entries — d6-algo2's drops (PowerPush, GHTree, CORE-BFS, delta-stepping, small-N FFT, Monarch) and d6-algo5's drops (unsourced 2.7× BMSSP claim) are disjoint from this wave's space.

**Grep verdicts — zero hits anywhere in the campaign before this report:** `morton|z-order|pdep|pext|gallop|posting list|HNSW-as-entry|vector search|bitap|shift-and|suffix array|suffix tree|union-find|disjoint set|triangle count (standalone)|external memory|external sort|out-of-core|TPIE|stxxl|ssd-resistent*`.

---

## 1. COVERAGE AUDIT — the division's space, wave by wave

| # | Sub-area of the algorithm space | Covered by | Coverage verdict |
|---|---|---|---|
| 1 | Graph representation/traversal | waves 2,3,5 (X2, D6b-2, D6c-4, D6-algo5-4, F3) | **CLOSED** at cache scale; per-mechanism entries exist |
| 2 | Preprocess↔query amortization | wave 2 (D6b-1) | **CLOSED for metric/graph distance** — but only on *distance* queries; metric-space vector search was never searched (→ E2) |
| 3 | Work deletion (Law-3 algorithms) | waves 4,5 (C2, F9D-01..05, e-wdcensus) | **CLOSED as a class**; the one unmeasured composition (work-deletion on the hash-join class) is SYNTHESIS Addendum 3's, not re-opened here |
| 4 | Residency-shaping algorithms | wave 5 (D6-algo5-5 radix-partitioned join) + D5W4-9 reordering | **CLOSED** |
| 5 | Approximation / sketches / streaming | wave 3 (D6c-1..9) | **CLOSED** (exchange-rate census is the class's portfolio rule) |
| 6 | Incremental maintenance | wave 3 (D6c-5) + phase3 lane | **CLOSED** |
| 7 | Compressed-domain computation | wave 4 (D6d-1..9) + phase-3 strike | **CLOSED** at the 2–4× honest ceiling; >10× remains CPU-unmeasured (recorded, not claimed) |
| 8 | Sort canon | waves 2,5 | **CLOSED** (incl. the 2024 production wave and the in-place-merge negative) |
| 9 | Scan/grep canon | waves 2,4,5 | **CLOSED** (Hyperscan class; reader lane priced) |
| 10 | SSSP theory/practice | wave 5 (D6-algo5-3) | **CLOSED** (negative-in-practice, watch-list) |
| 11 | **External-memory / SSD-resident algorithms (one core)** | **NOBODY — zero grep hits** | **GAP → D6-algo6-1** |
| 12 | **Metric-space / vector nearest-neighbor search (ANN)** | **NOBODY as an entry** (HNSW appears only as a baseline inside one dropped D12 boundary note) | **GAP → D6-algo6-2** |
| 13 | **Bit-parallel dynamic programming / string matching (Shift-And, Myers)** | only adjacent classes (Hyperscan automata, GSI APU hardware) | **GAP → D6-algo6-3** |
| 14 | **Bit tricks census (systematic)** | 7 classes catalogued piecemeal; never swept as a class | **GAP → D6-algo6-4** |
| 15 | Union-find / disjoint-set (incremental connectivity) | zero hits | Minor gap — judged below, not staged at full entry grade |
| 16 | Morton/Z-order space-filling layout | zero hits | Minor gap — judged below |
| 17 | Persistent (functional) data structures | zero hits | Named, judged not-mattering below |
| 18 | Wave-1 slot | d6-algo1 never ran | Provenance defect of record; its presumable space (recent-graph/SOTA sweep) was absorbed by waves 2–5 |

**Honest summary:** 10 of 18 sub-areas are genuinely closed by five waves of work; 4 contain real uncatalogued material (rows 11–14); 3 are minor or judged immaterial (15–17); 1 is a provenance defect (18). The division is **not yet saturated** — but the four gaps are also the last ones the census can name, and none of them is a ≥2×-suite-wide mechanism on the campaign's current kernels without further measurement. After this report the space is closed at the mechanism-class level.

---

## 2. Entries (STAGED for the phase-6 DB editor — not merged anywhere)

### D6-algo6-1 — The external-memory / SSD-resident tier: the one tier of the storage hierarchy the algorithm division never visited

| Field | Content |
|---|---|
| **Mechanism** | The campaign's algorithm entries all assume RAM-resident data (the C3 law even prices the residency boundary at the DRAM/L2 line). There is a fourth tier: working sets **larger than RAM, resident on NVMe SSD**, where the binding resource is the storage interface, and the classical external-memory model (Aggarwal–Vitter, 1988 [THEOREM, foundation]; O(log_{M/B}(N/B)) sort bound) prescribes the algorithm shape: **convert random I/O into sequential scan via batched/partitioned/sort-based restructuring**. On one core with one NVMe queue this lever has a quantified band: sequential QD1 read ≈ 3.5–7 GB/s (Gen3/Gen4) vs 4 KiB random QD1 ≈ 15–30k IOPS ≈ 60–120 MB/s — a **~30–100× algorithmic multiplier available from restructuring alone**, independent of the CPU. The shipped existence proof of the design point is **Umbra** (Neumann & Freitag, CIDR 2020): variable-size pages (64 KiB base, exponential classes) + hybrid buffer management let a disk-based engine match in-memory performance on the cached working set while degrading gracefully beyond RAM — the algorithmic content is exactly "make page size a parameter and batch the I/O". |
| **Novelty** | Zero grep hits for `external memory|external sort|out-of-core|ssd-resident|TPIE|stxxl` across all phases. The closest catalogued neighbors are (a) d6-algo5-4's cache-oblivious BFS — which explicitly confined its external-memory evidence to "the disk-scale regime" and closed only the *in-cache* question, leaving the disk-scale regime itself uncatalogued; (b) D10C-04/05's LSM compaction entries (storage-engine write-path maintenance — not the read-path algorithm tier); (c) D7e-3's WiscKey (key-value separation). This entry is the tier-level completion. |
| **Evidence class** | [ACADEMIC, THEOREM] Aggarwal–Vitter EM model; [MEASURED, in-paper] Umbra's "equivalent performance to in-memory on the cached working set" (CIDR 2020 — primary PDF verified by URL, full text not opened in this budget; treat as author-reported); [MEASURED, third-party benchmark aggregation, blog-grade — de-rate ±2×] the QD1 sequential-vs-random bands (20-device NVMe roundups; Samsung 990 PRO spec'd 22k QD1 random-read IOPS); [MEASURED, in-paper] FlashGraph/MOSAIC show SSD-based graph processing is I/O-shape-bound, but their headline numbers are SSD-array/multi-core — **booked here only as mechanism corroboration, never as ratios**. |
| **Single-core applicability** | Fully compliant — one queue, one thread, one core. The EM model is single-processor by construction. Flag: most published out-of-core *systems* (FlashGraph, MOSAIC, ACGraph) are multi-core and their speedups are not bookable; the single-core claim rests on the interface-band gap (30–100×) and the Umbra design point, both single-core-relevant. |
| **Potential gain (honest band)** | T1 on SSD-resident segments (working set ≫ RAM): **~30–100× on random-I/O-bound segments converted to sequential/batched form** [MODEL from measured interface bands, de-rated blog-grade input]; near the RAM boundary the honest band is **≈1.0–1.5×** (Umbra's buffer management mostly restores parity with a well-configured in-memory engine rather than beating it). T2 as constituted (RAM-resident kernels): **0×** — this entry recruits a workload class the suite doesn't currently contain, exactly like D6b-8's scan-segment flag. |
| **Implementation cost** | Days for the falsifier (fio + a two-pass sorted-merge kernel); high to deploy properly (buffer-manager engineering, which is why it ships in DBMS products, not kernels). |
| **Cheapest falsification** | 1 day, no DBMS needed: single-core, single-queue NVMe — (a) fio QD1 sequential vs 4K-random on the campaign rig → measures the interface gap on OUR silicon; (b) 10⁸-key lookup workload 3× RAM-resident: random-read-per-key vs sort-keys-then-sequential-merge-join, identical output sink. Kill if the measured gap is <10× (then the QD1 numbers are device-specific) or if the sort-merge arm fails to amortize its sort at practical query counts (the D5W4-9 amortization predicate applies unchanged at this tier). |

### D6-algo6-2 — Metric-space / vector nearest-neighbor search (HNSW-class): a top-tier modern workload the division never screened

| Field | Content |
|---|---|
| **Mechanism** | Preprocess a metric space into a hierarchical navigable small-world graph; queries greedy-descend the layers, touching O(log N)-class vertices and computing a few hundred distances instead of N. It is **D6b-1's preprocess↔query amortization axis applied to metric similarity instead of road/graph distance** — and it is, by query volume, one of the largest deployed instances of that axis (every embedding-based retrieval system). |
| **Novelty** | No entry anywhere stages ANN/vector search; HNSW's only appearance in the repo is as a baseline name inside a *dropped* D12d boundary note (d12-alt4's ACRONYM record). Distinct from: learned-lookup (predicts array positions, not metric neighbors), D6b-1 (exact graph distances), SuRF/Proteus (key/range filters), D10E-7's sketch-first bio tricks (sequence space, different pruning contract). The class, its measured single-core bands, and its *failure tax* are all uncatalogued. |
| **Evidence class** | [THEOREM] none for recall guarantees (HNSW is heuristic — the honest flag the TPAMI paper itself carries); [MEASURED, in-paper + third-party] Malkov & Yashunin, TPAMI 2020 (primary; headline evaluations at 10⁵–10⁶ scale); independent single-thread benchmarks: at ef=80, **22.4× fewer distance computations than brute force but only 13.9× wall-clock speedup** — the 1.6× gap is the random-access-graph-traversal tax, the same mechanism the campaign measures as chase latency; crossover vs exact scan at **20k–50k vectors**; single-thread ~4.4–6.2k QPS at ≥0.95 recall on SIFT-1M (hnswlib/FAISS-class implementations). Specific QPS figures are third-party/blog-grade — de-rate; the distance-computation and crossover structure is robust across sources. |
| **Single-core applicability** | Fully — queries are one thread of pointer-chasing graph traversal; build is parallelizable but single-core forms exist (same flag shape as D6b-1). No accelerator involved at query time. |
| **Potential gain (honest band)** | T1 on retrieval segments above the crossover: **~14× wall-clock vs exact scan at ~0.95 recall** [MEASURED band, de-rated from 22.4×]; work-deletion character (computes a vanishing fraction of distances — Law-3 species), so it composes with the campaign's batch/layout levers per the class rules. Zero below ~20k vectors (exact scan wins — book the crossover, F9A-2 style). |
| **Implementation cost** | Hours to falsify (hnswlib is a header-plus-lib drop); low to adopt. |
| **Cheapest falsification** | Half a day: 10⁶×768-dim float vectors, single core, exact scan vs HNSW at matched recall checkpoints (0.90/0.95/0.99), taskpolicy-pinned, EV-1 paired; measure BOTH the distance-computation ratio and the wall-clock ratio — the gap between them is the campaign's known random-access tax, so the entry also doubles as a chase-tax measurement on a new workload. Kill if wall-clock <2× at 0.95 recall on our rig (then the crossover/bands are baseline-embedded). |

### D6-algo6-3 — Bit-parallel dynamic programming: Shift-And/Shift-Or and Myers' bit-vector edit distance — the DP-domain transform class the DB lacks

| Field | Content |
|---|---|
| **Mechanism** | Pack a *column of a dynamic-programming table* into one machine word and advance the whole column with a handful of boolean ops per input character: Shift-And/Shift-Or turns exact string matching into O(n·⌈m/w⌉) word ops; Myers (1999) does the same for edit-distance DP, computing Levenshtein distance in O(n·⌈m/w⌉) with m ≤ 64 in one word — a **w-fold work reduction on the DP segment** (w = word width), branch-free, and SIMD-extendable (process 4–16 patterns/columns per register). This is the third member of the campaign's bit-level mechanism family — bit-parallel *frontiers* (D6b-2), bit-parallel *sketch state* (D6c-4), and now bit-parallel *DP tables* — and the only one never staged. |
| **Novelty** | Grep `bitap|shift-and|myers|edit distance` — the only catalogued edit-distance content is PPJoin's filter-then-verify bounding (phase4 D6.3, a different mechanism: it avoids DP entirely on discarded pairs) and the GSI APU hardware boundary (D12d-4, an associative processor). Hyperscan (D6b-8) covers automata over streams, not bounded-error DP. No DB entry states the DP-packing transform. D6-algo5-6's grep-closure found "no new mechanism class" for grep — this class sits outside Hyperscan's automaton mechanism and was missed by that closure (its successor sweep searched the regex-engine literature, not the sequence-alignment literature). |
| **Evidence class** | [THEOREM] Myers 1999 (J. ACM-adjacent, classic); [MEASURED, in-paper, comparative]: Edlib (Šošić & Šikić, Bioinformatics 2017, primary at Oxford Academic) — Myers bit-vectors + SIMD, measured **fastest among compared edit-distance tools (SeqAn, Parasail) single-threaded**, with exact-output identity; widely replicated since (it is the pangenome tooling default). Exact per-tool ratios are in-paper and dataset-dependent — book the comparative verdict, not a headline ×. |
| **Single-core applicability** | Fully — one register file, one thread; SIMD lanes are per-core by definition. |
| **Potential gain (honest band)** | T1 on edit-distance/approximate-matching segments (fuzzy dedup, spell-check, bioinformatics, security scanning): **~4–16× on the DP segment vs scalar DP** (w-fold, m ≤ 128/512 with SIMD) [MODEL from the mechanism, anchored by Edlib's comparative win]; never suite-wide — the segment must exist. Composes with PPJoin-class prefilters (filter-then-bit-parallel-verify), different bottlenecks. |
| **Implementation cost** | Days (Edlib is open-source C++; the core is ~100 lines). |
| **Cheapest falsification** | Half a day: scalar DP vs Myers bit-vector vs Edlib on 10⁶ string pairs (m ≤ 64), single core, distance sinks identical; kill if <2× on the DP segment (then the strings/compile flags already auto-vectorize the scalar loop — a real possibility on ARM, honestly flagged). |

### D6-algo6-4 — THE BIT TRICKS CENSUS (mission-named): the bit-manipulation mechanism inventory, catalogued vs missing, with one staged gap (PDEP/PEXT deposit/extract)

The mission asked for a census. Here it is, as a coverage table — every bit-level mechanism class, where the DB stands, and what is missing. This is the division's lexicon-completeness check for the entire SWAR/bitboard lane.

| Bit-trick mechanism class | DB status | Entry |
|---|---|---|
| SWAR parsing (bytes→bit-lanes for digits/delimiters) | Catalogued — phase4 D5 | — |
| Bit-parallel graph frontiers (64 searches/word) | Catalogued — D6b-2 | — |
| Broadword sketch state (HLL unions, popcount) | Catalogued — D6c-4 | — |
| In-register LUT (PSHUFB/VPERMB/VPTERNLOG) | Catalogued — D10E-5 | — |
| Bitsliced constant-time crypto (LUT→boolean network) | Catalogued — D10E-1 | — |
| Rank/select wave + popcount cardinality | Catalogued — f7a D3 | — |
| Roaring-class bitmap sets + SIMD-EF intersection | Catalogued — phase2 lane6; f7a falsifier | — |
| GF(2) transforms (CLMUL folding, CLHASH) | Catalogued — D6b-6, D10E-6 | — |
| Reciprocal-domain (fastmod/Montgomery) | Catalogued — D6b-5 | — |
| **PDEP/PEXT deposit/extract (BMI2)** | **MISSING — zero hits** | **staged below** |
| **Morton/Z-order bit interleaving (spatial linearization)** | **MISSING — zero hits** | judged minor (see §3) |
| **Bit-parallel DP tables (Shift-And/Myers)** | **MISSING** | **staged — D6-algo6-3** |
| Prefix-XOR scan / bitboard LS1B / SWAR mod tricks | Missing individually | textbook subsumed — judged minor (see §3) |

**Staged sub-entry D6-algo6-4a — BMI2 PDEP/PEXT as a first-class mechanism class.** Mechanism: hardware bit deposit/extract turns scatter/gather-between-bitfields (bitstream decode, bitmap select, Morton encode/decode, column decode) into single 3-cycle instructions. Measured anchors: peer-reviewed SFVInt (arXiv:2403.06898) measures basic variable-length-integer bitstream decode at **8.5–11.8 cycles/value** with standard shifts/masks; PDEP/PEXT-class decoders are faster where the instructions are fast (Intel Haswell+, AMD Zen 3+: ~3 cycles) and catastrophically slower where they are microcoded (**AMD pre-Zen 3: ~18–300 cycles** — Lemire's bitset-decoding benchmarks; the portability cliff is the finding, exactly parallel to D6b-5's divider-generation caveat). Single-core: fully. Band: **~2–4× on bitfield-scatter/gather segments on hardware with fast BMI2; 1.0×-or-worse elsewhere** [MEASURED, peer-reviewed + blog-grade latency figures, de-rate ±1.5×]. Cheapest falsification: hours — bitstream-decode microbench on the campaign rig (Apple M3 has **no PDEP/PEXT** — the honest prediction is that the basic scheme is already optimal there, which would itself close the entry as an x86-scoped record; run it anyway, the negative books). Implementation cost: hours (decode kernels are public).

**Census verdict:** the DB's bit-trick lexicon was ~70% complete, with the missing 30% concentrated in BMI2 deposit/extract, DP-table packing, and Morton interleaving. No *mechanism class* of bit tricks beyond these is visible in the 2020–25 literature or instruction-set inventories; after this report the census is complete at mechanism-class granularity.

---

## 3. Minor gaps — named, judged, not staged at full grade

1. **Union-find / disjoint-set (incremental connectivity).** Zero hits. Mechanism (path-halving union-find replaces per-tick full relabeling in label-equivalence/connected-component kernels) is real but the campaign's kernels are probe-shaped, not relabel-shaped; the incremental ladder (D6c-5) already prices the recompute-pattern family generically, and no ≥2× end-to-end measured single-core result on a campaign-comparable kernel surfaced in budget. **Judged: T1-only niche; the falsifier (½ day: connected-components kernel A/B) is recorded here so a future worker can run it without re-deriving.** [ACADEMIC, no measured × booked]
2. **Morton/Z-order interleaving.** Zero hits. Mechanism: interleave coordinates so spatial locality becomes byte locality; a *layout* lever. Judged marginal for this campaign: the layout lane (PreFix, data-views, DynaSOAr, CSR) already owns the locality channel with measured multipliers, Morton's win band (1.1–1.4× on spatially clustered accesses [ACADEMIC]) is inside that channel's noise, and its falsifier would collide with C3's residency law rather than extend it. **Judged: absorbed by the layout family's max() set.** [ACADEMIC]
3. **Persistent (functional) data structures.** Zero hits — and correctly so: their value is undo/history/concurrency, and on a single core doing hot-loop work they *add* allocation and indirection (the opposite of the campaign's currency). **Judged: not-mattering; recorded so nobody stages "persistence for free rollback" without the negative context.** [MODEL]
4. **Merkle trees / integrity-verification structures.** Zero hits. They add hashing work; on a single core they are a cost, and the CRC/CLMUL lane (D6b-6) already owns the checksum segment. **Judged: not-mattering.** [MODEL]
5. **Heap-family alternatives (van Emde Boas queues, pairing heaps).** vEB *layout* is confirmed in f6a; the *priority-queue* side: soft heaps already carry the negative verdict (D6c-9); vEB/bucket queues win only at small universe sizes in narrow kernels. **Judged: closed by D6c-9's boundary entry plus the C2 probe-deletion result (which deletes the queue, the stronger move).** [ACADEMIC]

---

## 4. Single-core purity ledger

- **Pure, no flags:** D6-algo6-3 (bit-parallel DP — register/word level), D6-algo6-4a (PDEP/PEXT — instruction-level).
- **Flagged:** D6-algo6-1 (external-memory tier): the mechanism and both booked anchors are single-core/single-queue, but the literature's headline systems are multi-core SSD arrays — only the interface-band numbers and Umbra's design point are bookable; D6-algo6-2 (HNSW): query side pure; build side parallelized as published, single-core forms exist — book query-side ratios only; QPS figures third-party/blog-grade.

## 5. Composition notes for the DB editor

- **D6-algo6-1 is a tier entry, not a kernel entry:** it changes the *denominator resource* (storage interface instead of DRAM). It composes with the batch/residency laws at the storage tier (batch → queue-depth/sequential conversion is the same max()-capped latency-hiding shape; the EM sort bound is the work term). Predicted relationship: the C3 residency law's "batch-k multiplies residency requirement" now reaches down through DRAM to SSD — falsifiable in the same harness (§2 E1).
- **D6-algo6-2 is Law-3 work-deletion** (deletes distance computations), predicted multiplicative with layout levers, capped by the crossover rule (F9A-2) and by the random-access tax (the 13.9×-vs-22.4× gap is the campaign's own chase economics showing up in a new workload — same-bottleneck max() with any chase-latency lever).
- **D6-algo6-3 is work-reduction at w-fold on its segment**; max() against Hyperscan on regex-shaped matching, multiplicative with PPJoin-class prefilters (filter, then bit-parallel verify).
- **PDEP/PEXT (D6-algo6-4a) is hardware-generation-keyed** — join D6b-5's divider caveat as the same portability-law family; on the campaign's M3 rig the predicted result is a null (no BMI2), which books cleanly as an x86-scoped record.

## 6. DIVISION CLOSURE VERDICT

**The Algorithms division is closed after wave 6.** The final state of its mechanism inventory, at class granularity:

- **Representation switches** (X2/CSR, D7's structures) — closed.
- **Preprocess↔query amortization** (D6b-1 distance oracles; **now extended to metric space**, D6-algo6-2) — closed.
- **Work deletion** (C2, F9D class, e-wdcensus gate; BMSSP as unengineered theory) — closed.
- **Residency shaping** (D6-algo5-5, D5W4-9) — closed.
- **Bounded approximation** (D6c-1..9 + the exchange-rate census as portfolio rule) — closed.
- **Incremental maintenance** (D6c-5 ladder) — closed.
- **Compressed-domain computation** (D6d-1..9; honest ceiling 2–4×, >10× CPU-unmeasured and recorded as an open falsifier, not a claim) — closed.
- **Standard-algorithm canon** (d6-algo5's per-shape closures + this wave's completion of the one miss — bit-parallel DP, D6-algo6-3) — closed.
- **The storage tier below RAM** (D6-algo6-1) — was never visited; now catalogued with anchors and a 1-day falsifier. This was the division's largest true blind spot: every prior algorithm entry silently assumed RAM residency.
- **Bit tricks** (D6-algo6-4 census) — lexicon complete at mechanism-class granularity; one staged gap (BMI2) closes it.
- **Negatives ledger** (prevents re-derivation): soft heaps, in-place stable merge, cache-oblivious BFS/sort, BMSSP-in-practice, GraphBLAS-as-runtime, GSI/ACRONYM-class hardware boundaries, plus this wave's persistent-structures and Merkle not-mattering records.

**What closure does NOT mean:** the four entries above are staged, not measured on our rig; the division's honest unmeasured queue, in value order, is (1) SYNTHESIS Addendum 3's work-deletion-on-hash-join composition (the only path to a measured 10× on a fair baseline), (2) D6-algo6-2's HNSW falsifier (half a day, also measures the chase tax on a new workload), (3) D6-algo6-1's fio + sort-merge falsifier (one day, prices a tier the suite ignores), (4) D6-algo6-3's Myers-vs-scalar probe (half a day). No other ≥2×-class mechanism in the algorithm space is visible from wave 6's vantage: every named direction either has an entry, a negative, or a judged-not-mattering record.

---

## 7. TOP-3 strongest findings

1. **D6-algo6-1 — The external-memory/SSD-resident tier.** The single wholesale-unsearched region of the division's space: zero grep hits for the entire EM/out-of-core/SSD-resident vocabulary across every phase. It carries a theorem-grade model (Aggarwal–Vitter), a shipped design-point proof (Umbra, CIDR 2020), a quantified single-queue lever (~30–100× random→sequential at the interface, blog-grade de-rated), and a 1-day falsifier on our own rig — the campaign's batch/residency laws extended one tier down, on workloads the T2 suite doesn't yet contain.
2. **D6-algo6-2 — Metric-space ANN (HNSW-class) as a never-screened workload class.** One of the largest deployed instances of the division's own preprocess↔query axis, absent from all 414 DB entries, with measured single-core structure that reads like a campaign data point: 22.4× work deleted, only 13.9× wall-clock realized — the residual is exactly the pointer-chasing tax the campaign measures. Half-day falsifier.
3. **D6-algo6-3 + D6-algo6-4 — The bit-parallel DP class and the completed bit-tricks census.** Myers/Shift-And is the third bit-parallel mechanism family (after frontiers and sketch state) and the one miss in d6-algo5-6's grep-closure (it searched the regex literature, not the sequence literature) — now staged with a comparative measured anchor (Edlib, Bioinformatics 2017) and a hours-class falsifier; the census table fixes the division's bit-trick lexicon permanently, with BMI2's 3-cycle-vs-300-cycle generation cliff booked as the portability-law's newest member.
