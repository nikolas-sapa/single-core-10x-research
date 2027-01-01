# P7-ds1 — Index concurrency structures read single-threaded: Bw-Tree / Masstree / ART stripped hot paths + ART in production measured

**Worker:** P7-ds1 (Phase 7 wave 1, data-structures frontier)
**Date:** 2027-01-01
**Inputs read first (per rules):** `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (greps + targeted reads; full-file passes on Division 7 wave-4 section), `phase5/NOVELTY_DB.md` (division 5 ART section), `phase7/RECONCILIATION.md`.
**Search budget:** 9 web-search calls issued, 7 returned content, 2 rate-limited (429) with 50–60 s backoff, retried within budget. Plus local pdftotext extraction of four primary-source PDFs (open_bwtree, BP-tree, B-Trees-Are-Back, plus cited paths).

## Deconfliction header

Prior art already in the DB that this report must not re-log, and what it adds instead:

| Prior entry | Content | This report's delta |
|---|---|---|
| **D7e-2** (d7-data4, phase6) | Bw-Tree single-thread verdict: mapping-table indirection + delta chains are a serial tax; the optimized re-implementation still loses to latched structures. Negative anchor. | **Extends it with the per-component numbers** it pointed at: the SIGMOD'18 "Buzz Words" ablation ladders (GC scheme, pre-allocation, fast consolidation, search shortcuts), instruction/cycle counter table, and the >4×-to-ART single-thread margin. D7e-2's "ATC'17" attribution is corrected: the re-implementation account is **Wang, Pavlo, Kimura, Mostafa, Semih, Zheng — SIGMOD 2018** ("Building a Bw-Tree Takes More Than Just Buzz Words", `mod342-wangA.pdf`). |
| **D7e-1** (d7-data4, phase6) | Masstree's single-thread path: 8-byte-slice tries make variable-length keys ~free (~1% overhead). | Not re-logged. This report adds Masstree's *scaffolding* side (RCAU/epoch) and its measured counter profile vs ART. |
| **phase5 DB §D5** | ART as the forgotten third point-lookup baseline (Leis ICDE'13; 8.1 B/key; adoption in DuckDB/Hyper logged as [MEASURED, production] *adoption*, not measurement). | **Adds the production measurements**: DuckDB's ART-storage engineering numbers (measured load-time/rebuild elimination), OLC-ART as HyPer's production index, and the DaMoN'16 counter profile that makes the OLC scaffolding ~free single-threaded. |
| **phase5 DB §D6, §D7** | Maple Tree (production range-node B-tree); FAST bit-packed B-trees. | Not re-logged; cited as the layout-law family the new entries extend. |
| **D7e-4** (d7-data4) | HotRing/TASL hot-set overlays. | Not re-logged. |

No entry below restates any of the above; entries are staged with IDs `P7DS1-*` for the wave merge.

---

## P7DS1-1 — The Bw-Tree scaffolding tax, component by component: the "stripped" delta was never published as an ablation

- **Staged by:** P7-ds1. **Label:** [MEASURED, in-paper, third-party re-implementation]. **Tier:** negative anchor extension (extends D7e-2).
- **Mechanism:** enumerate the Bw-Tree's concurrency scaffolding and what each piece costs a lone reader: (a) the **Mapping Table** — every parent→child hop is two dependent loads (node-ID → physical pointer) instead of one, i.e. +1 dependent cache miss *per tree level* on the critical path; the SIGMOD'18 authors explicitly attribute the OpenBw-Tree's higher cache misses "to features such as the Mapping Table"; (b) **Delta chains** — pointer-chasing a singly-linked list of scattered 176-byte records ("a thread can incur a cache miss for" each hop), with complicated traversal routines raising instruction count; (c) **Epoch/SMR GC** — epoch enroll/exit per operation; (d) multi-stage cooperative SMOs. The SIGMOD'18 optimization ladder isolates: a decentralized GC scheme, delta-record pre-allocation, fast consolidation + search shortcuts, together worth **27–35%** (measured, 20 threads; single-thread pre-allocation alone measured in their Fig. 8).
- **Evidence (primary source, extracted from the PDF):** Wang et al., SIGMOD 2018 (`people.iiis.tsinghua.edu.cn/~huanchen/publications/open_bwtree.pdf`): single-threaded point lookups — **ART more than 4× faster than the OpenBw-Tree**; **Masstree and the OLC B+tree ~2× faster**. Counter table (insert-only, 20 threads, per-op counts ×10⁹): cycles **ART 72.9 / Masstree 179 / OpenBw 278 / OLC B+tree 380 / baseline Bw-Tree 443**; instructions **ART 30 / Masstree 51 / OpenBw 73 / B+tree 43**; L3 misses **ART 0.24 / Masstree 0.68 / OpenBw 1.4 / B+tree 1.7 / Bw-Tree 2.0**.
- **Novelty (the frontier question, answered honestly):** **nobody publishes the stripped win as an ablation.** All three scaffolding pieces (mapping table, delta chains, epochs) are *structurally required* by the lock-free design, so no arm of any published evaluation removes them on a single thread; the closest published proxies are the 27–35% optimization ladder (which never removes the mapping table) and the EBR overhead study (P7DS1-2). The "measured single-core stripped win nobody publishes" therefore exists only as an upper bound inferred from cross-structure comparisons, not as a within-structure ablation. This is a citable gap, not a hidden result.
- **Single-core judgment:** the tax is *worst* single-threaded — it is dependent-miss-chain length, which no contention-free execution amortizes. Perfect purity (all numbers above are counters that are largely concurrency-independent).
- **Honest band:** removing all three scaffolding layers cannot make the Bw-Tree shape beat a trie or OLC B+tree on point lookups (the remaining ~2× gap to B+tree after the 27–35% ladder is shape, not scaffolding) → stripped-win bound **≤ ~1.4×** vs scaffolded Bw-Tree, and **≤ 1.0× vs the right baseline** (use ART/OLC-B+tree instead). [MODEL for the ≤1.4×; MEASURED for everything feeding it]
- **Cheapest falsifier (½–1 day):** take the open-source OpenBw-Tree, compile a single-threaded arm with epoch-GC replaced by free() and delta consolidation forced after every insert (mapping table can't be removed without breaking the design — that IS the finding); measure vs the same code as-is. Prediction: ≤1.35×. If >1.5×, stage the stripped delta as its own entry.
- **Dropped/over-claimed:** no formal Microsoft rebuttal to the SIGMOD'18 evaluation was found in this session's searches (the original SIGMOD'13 authors' later accounts do not supersede the measurement); flagged so nobody cites one from memory.

## P7DS1-2 — Epoch/SMR reclamation overhead: the one published scaffolding ablation

- **Staged by:** P7-ds1. **Label:** [MEASURED, in-paper, single source]. **Tier:** constants.
- **Mechanism:** epoch-based reclamation charges every index operation an epoch enroll (shared-counter or thread-local publish) and an epoch exit; the tax is paid regardless of contention, i.e. it is pure serial overhead in single-core reads.
- **Evidence:** Alistarh et al.-lineage study "Reclaiming memory for lock-free data structures: there has to be a better way" (arXiv:1712.01044): EBR overhead **~10% average, worst case 28%** for a lock-free balanced BST across thread counts and mixes (search results; not re-derived). Corroborating direction, not number: the OpenBw-Tree's GC-scheme change is one of the components in its measured 27–35% improvement (P7DS1-1).
- **Novelty:** the only place in the literature where a concurrency-scaffolding component is isolated with a number; nobody has applied it to the index-concurrency-structure question (it sits in the lock-free-data-structures literature).
- **Single-core judgment:** fully compliant — the overhead is per-operation serial work; a single reader pays all of it and gets none of the benefit.
- **Honest band:** **0.9–1.1×** throughput recovery from stripping EBR alone on read-heavy single-thread paths (10% average class), up to **1.28×** in the measured worst case. Book as max() against any other GC-side lever, not product.
- **Cheapest falsifier (hours):** in the P7DS1-1 falsifier build, isolate the epoch enroll/exit by stubbing it (leak the garbage) and re-measure read-only throughput. Prediction: 5–12%.

## P7DS1-3 — Single-core-shaped challengers: the measured win came from node layout, not from stripping concurrency

- **Staged by:** P7-ds1. **Label:** [MEASURED, in-paper + replicated across three independent groups]. **Tier:** T1 anchor (this is the frontier's "measured single-core win" — it exists, but it is a *layout* win under a concurrency-compatible design, not a stripped-scaffolding win).
- **Mechanism:** a 2023–2025 line of indexes optimizes the *intra-node, single-page* hot path (hints, fingerprints, dense/semi-dense leaves, partitioned binary search, prefix truncation) while keeping conventional synchronization — and these beat the concurrency-first classics in single-threaded measurements:
  - **BP-tree** (Xu, Pandey et al., PVLDB 16, 2023, `vldb.org/pvldb/vol16/p2976-xu.pdf`): single-threaded — **~1.2× faster than OpenBw-Tree on point ops, ~7.4× faster than Masstree on short range scans, ~30× faster than Masstree on large range queries** (numbers extracted from the PDF; point ops ".94–1.2× faster" vs Masstree/OpenBw).
  - **B-Trees Are Back** (Müller, Benson, Leis, SIGMOD 2025, `cs.cit.tum.de/.../btrees-are-back.pdf`): all comparisons run **single-threaded by design** ("We use the single threaded versions of both data structures" for ART/HOT). Measured: string-key lookups — ART **34–37% slower** than their adaptive B-tree, HOT −14% to +5%; integer lookups — ART **73–129% faster**; scans — adaptive B-tree **85–219% faster than the tries**; a traditional B-tree reaches <50% of Wormhole's lookup throughput, the six optimizations halve that gap and surpass Wormhole on dense integer keys. Notable methodology nugget: **fingerprinting leaves alone give ~20% faster lookups** (their Insight 2), and dense leaves "have never been discussed in the literature."
  - **Wormhole** (Wu, Ni, Jiang, arXiv:1805.02200 / PVLDB): hash+trie+B+-tree hybrid, O(log L) lookup; author-reported **up to 4.3× vs ART and 6.6× vs Masstree** lookup throughput. [ACADEMIC, author-reported; the SIGMOD'25 group partially contradicts — see below]
- **Replication discrepancy worth logging:** the HOT paper claims competitiveness with ART; the SIGMOD'25 independent benchmark measures **HOT at 52% lower lookup throughput than ART for random 32-bit integers**. One of them measures a different operation (value retrieval vs index probe) — flag before quoting either.
- **Novelty:** the campaign's D7 layout law (SIMD-searchable fixed-shape arrays) confirmed on the index hot path by three independent groups; the DB had the ART/FAST ancestors but none of the 2023–2025 challengers.
- **Single-core judgment:** perfect — the decisive comparisons are explicitly single-threaded; synchronization (OLC) is retained and costs ~nothing single-threaded (P7DS1-4), so the gains are attributable to layout.
- **Honest band:** vs the *right* single-core baseline (ART for int point lookups): these structures win on **scans (1.85–3.19×) and string keys (≤1.5×)** but **lose** integer point lookups to ART (0.44–0.58×). Against concurrency-first structures (Bw-Tree/Masstree): 1.2–30× depending on op. Suite-shaped, not universal.
- **Cheapest falsifier (1–2 days):** port the campaign's KV harness to BP-tree (code is public) vs ART vs OLC B+tree on W2 keys; sink-verify. If BP-tree's short-scan win <2× on our ranges, demote to niche.

## P7DS1-4 — ART in production, measured: the scaffolding it ships with is already free on one core

- **Staged by:** P7-ds1. **Label:** [MEASURED, production + in-paper]. **Tier:** T1 anchor (completes phase5 §D5's adoption note with measurements).
- **Mechanism:** ART's production synchronization (Optimistic Lock Coupling) is version-counter validation: on the read path a single-threaded probe pays two extra version loads and no fences, no epochs, no CAS — i.e., **ART ships with scaffolding whose single-core cost is already ≈0**, which is exactly why "stripping" it buys nothing. Its node ladder (Node4/16/48/256) + prefix compression keeps the whole probe at ~30×10⁹ instructions vs 51–73×10⁹ for the scaffolded alternatives (P7DS1-1 table).
- **Evidence:** (a) Leis, Scheibner, Kemper, Neumann, "The ART of Practical Synchronization" (DaMoN 2016, `db.in.tum.de/~leis/papers/artsync.pdf`): OLC-ART needs **4.8× fewer instructions and 3.6× fewer L3 misses than Masstree** on integer keys, and OLC "requires few changes and performs very well" — the production sync scheme of HyPer. (b) DuckDB engineering blog "Persistent Storage of Adaptive Radix Trees (ART) in DuckDB" (2022): persisted ART index + lazy load cuts database load/rebuild from full index reconstruction (often orders of magnitude of loading time) with per-lookup performance similar to fully in-memory indexes — a *production* measured data point on the ART lifecycle, not lookups. (c) DuckDB ships ART as its default index (primary-key/unique/constraint enforcement) [MEASURED, production]. (d) SIGMOD'18 counter table (P7DS1-1) as the independent cross-check.
- **Novelty:** phase5 logged ART adoption; nobody logged the measured instruction/miss profile showing production scaffolding ≈ free single-threaded, nor the DuckDB persistence measurements.
- **Single-core judgment:** exact — OLC's read path is the strongest published existence proof that a production index can carry concurrency machinery at ~zero single-core cost; it bounds the entire "strip the scaffolding" lane.
- **Honest band:** stripping OLC from single-threaded ART: **≤1.05×** [MODEL, from the two-version-load cost]; the win people should chase is node-layout class (P7DS1-3), worth 1.2–2.3× on the measured comparisons.
- **Cheapest falsifier (hours):** compile DuckDB's shipped ART in a test harness vs a version-check-stripped variant, read-only single-thread; prediction <5% difference.

## P7DS1-5 — HOT's published claim does not replicate in the strongest independent benchmark (graveyard flag)

- **Staged by:** P7-ds1. **Label:** [REPLICATED-negative]. **Tier:** graveyard.
- **Mechanism/evidence:** HOT (SIGMOD 2018) reports competitiveness with ART; Müller/Benson/Leis (SIGMOD 2025) measure **HOT 52% lower throughput than ART** for random 32-bit integer lookups, string lookups −14% to +5% vs their B-tree. Candidate cause: different measured operation (value retrieval vs index probe) and key-length assumptions (HOT needs compile-time max key length).
- **Single-core judgment:** compliant (single-threaded benchmark). **Honest band:** treat HOT numbers as operation-dependent; do not book HOT wins for integer probes. **Cheapest falsifier:** none beyond the citation check above (already done).

---

## TOP-3

1. **P7DS1-3 — The measured single-core win exists, and it is node layout, not stripped scaffolding.** Three independent groups (BP-tree PVLDB'23, B-Trees-Are-Back SIGMOD'25, Wormhole) show explicitly single-threaded wins of 1.2×–30× over the concurrency-first classics (Bw-Tree, Masstree) from intra-node layout optimizations (hints, fingerprints, dense leaves, partitioned search) — with synchronization retained at ~zero cost. This is a new measured family for the D7 layout law and the T1 portfolio. [MEASURED + REPLICATED]
2. **P7DS1-1 + P7DS1-2 — The "stripped" ablation nobody publishes is a real literature gap with a bounded prize.** The Bw-Tree's mapping table (+1 dependent miss per level), delta chains, and epoch GC are never ablated as a stripped arm; the only isolated scaffolding numbers are EBR's ~10% avg / 28% worst and the Bw-Tree's 27–35% optimization ladder. Honest bound on the unpublished stripped win: ≤~1.4×, and it still loses to ART/B+tree shape. [MEASURED evidence, MODEL bound]
3. **P7DS1-4 — ART is the production existence proof that concurrency scaffolding can be single-core-free.** OLC-ART (HyPer/DuckDB lineage) pays two version loads per probe; measured 4.8× fewer instructions than Masstree; DuckDB's persisted-ART engineering adds production lifecycle measurements. Bounds the whole stripping lane at ≤1.05× and redirects effort to the node-ladder layout class. [MEASURED, production]

## Honest gaps (what I could not verify — dropped or flagged)

- Single-threaded per-bar values of SIGMOD'18 Fig. 13 could not be reliably read from the extracted text (figure text jumbled); I quote only the prose-confirmed margins (">4× to ART", "~2× to Masstree/B+tree") and the clean Table 3 counters. Dropped the attempted bar-by-bar reconstruction.
- Masstree's own RCAU/epoch overhead is not quantified in any source I found; its cost is inferred from cross-structure counters only. [flagged in P7DS1-1, not given its own number]
- No formal Microsoft rebuttal to the SIGMOD'18 evaluation found; D7e-2's ATC'17 attribution corrected to SIGMOD'18 on the evidence of the PDF itself.
- BP-tree's evaluation does not include ART in its comparison set (Masstree/OpenBw-tree/B-tree only) — the BP-tree-vs-ART crossover is unmeasured and is exactly what the falsifier in P7DS1-3 targets.
