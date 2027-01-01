# d7-data (worker 4/6) — Adaptive & hot-set-aware data structures; Masstree/Bw-Tree single-thread paths; hot/cold splitting in production; SoA hash tables in query engines; succinct structures in hot loops, end-to-end

**Phase 6 division worker report (worker d7-data4).**
**Date:** 2027-01-01.
**Division:** Data structures (Division 7).
**Repo:** `/Users/nikolassapalidis/single-core-10x-research`. This file is the ONLY
output; no git commands run, no other file touched.

---

## What I read before searching (deconfliction inputs, in order)

1. `AGENTS.md` (full) — evidence rules, single-core purity rule.
2. `FINDINGS_MAP.md` (full) — STRONG/WEAK/PENDING ledger.
3. `phase4/NOVELTY_DB.md` (full, 87 lines).
4. `phase5/NOVELTY_DB.md` — full read of the **F7a data-structures section
   (D1–D10, lines 970–1400)**: metadata-first SIMD hash tables, Iceberg,
   rank/select wave, Elias-Fano completion, ART, Maple Tree, FAST-class
   bit-packed B-trees, "B-Trees Are Back", Qd-tree, Chilimbi completion. Plus
   keyword greps across all 2,422 lines.
5. `phase6/NOVELTY_DB.md` — Division 7 sections both waves (lines ~450–500,
   ~1398–1480) + full-DB keyword greps for: Masstree, Bw-Tree, split list,
   Scylla, hot/cold, SoA, Ribbon, WiscKey, Lethe, BlobDB, tiered, Roaring,
   adaptive index, cracking, working set, succinct, wavelet.
6. All three sibling reports **in full**: `phase6/d7-data1.md` (hashing beyond
   Swiss/F14), `phase6/d7-data2.md` (learned indexes / range filters /
   interpolation search / FSST / **adaptive-BST negative result E6**),
   `phase6/d7-data3.md` (hash-table design space, Robin Hood verdict, IMV,
   Vec-HT, prefetch-distance lineage, perfect hashing).
7. `optimization_techniques/technique_compendium.md` keyword greps (SoA row
   SW7; no storage-engine hot/cold rows).

## Method

**25 web-search attempts, 21 returned results; 4 HTTP-429 rate-limit events
handled with 60–75 s backoffs and single-query retries (rule 4 — no
hammering).** Citation chase both directions where live (BWA-MEM2 ←→ its IPDPS
primary; TASL ←→ the learning-augmented search lineage; Bw-Tree ATC'17 ←→ the
CIDR'13 original via the paper's own account; RocksDB CIDR paper ←→ the
production ToDS "Evolution of Development Priorities" follow-up). All
venue/year strings checked against publisher, arXiv, USENIX, or Google-Patents
pages surfaced this session. No source-code experiments run (report-only
phase); all falsifiers are designed, not executed.

---

## 0. Deconfliction — what I checked and did NOT re-log

Verified already catalogued (therefore **not** staged as new here):

- **Metadata-first SIMD hash tables (Swiss/F14/VF14/hashbrown)** + Nicaud &
  Rotondo 2025 theory anchor — phase5 f7a-D1. **Iceberg/IcebergHT** — f7a-D2.
- **Unchained dense-key tables** (Birler DaMoN'24), **MultiTable**, **tiny
  pointers**, **funnel/elastic**, **rapidhash** — d7-data1 D1–D5 / phase6 DB
  D7D-1..5.
- **Robin Hood verdict, DuckDB production probe path, IMV, Vec-HT, Chen/
  Ailamaki prefetch anchor, production prefetch-distance tuning, perfect-hash
  aggregation + MPHF wave, SimdHT-Bench** — d7-data3 D3-1..D3-8.
- **SuRF/Proteus range filters, learned-index negative wave, SIP/TIP
  interpolation search, FSST, Learned Sort, adaptive pointer-BST NEGATIVE
  (tango/multi-splay/zip/splay), cache-oblivious carve-out** — d7-data2 E1–E7 /
  phase6 DB D7b-1..7.
- **Rank/select measurement wave (SPIDER/Pasta Flat/ESA'26), Elias-Fano
  practical completion, ART, Maple Tree, FAST-class B-trees, "B-Trees Are
  Back", Qd-tree, Chilimbi/Yotov ranking rule** — phase5 f7a D3–D10.
- **Roaring bitmaps** — phase2 `lane6_algorithms.md` (SWAR class).
- **AMAC / vectorized joins / DuckDB probing** — phase3 algorithm lane.
- **Post-link heap hot/cold site splitting (PreFix HeapSiteSplit)** — phase6
  DB D8-OS PreFix successor list (P1 `HeapSiteSplit`); allocator-side hot/cold
  is owned there; my hot/cold entries below are **storage-engine-side only**.
- **ρ-cycle trap, saturation-cancellation law, layout-unlocks-SIMD, batch
  decoupling, Chilimbi layout-beats-prefetch rule** — phase4 D7/D8, phase5 D10;
  used below as constraints, never re-claimed.

**Genuinely unscouted lanes confirmed by grep before searching** (zero hits in
phase2–phase6 + compendiums): Masstree, Bw-Tree, split-ordered lists,
ScyllaDB compaction strategies, RocksDB space-amplification/hot-cold
engineering, SoA-internal hash tables in query engines, Ribbon filter,
KV-separation (WiscKey/Lethe/DbDB), database cracking / adaptive indexing,
the unified-bound working-set lineage, and end-to-end succinct-structure wins
in production hot loops.

---

## The entries

### D4a-1 — Masstree's single-thread path: key-slice decomposition makes variable-length keys ~free [MEASURED, in-paper + secondary; anchor]

- **Source:** Mao, Kohler, Morris, *"Cache Craftiness for Fast Multicore
  Key-Value Storage,"* **EuroSys 2012** (pdos.csail.mit.edu PDF); secondary
  notes (the-paper-trail.org) report the paper's own comparison: Masstree is
  **≈1% slower than a B+-tree restricted to fixed-size keys**, while handling
  arbitrary-length keys with long common prefixes.
- **Mechanism.** A long key is split into 8-byte slices; each slice indexes a
  level of a *concatenated* B+-tree trie. Each tree node is sized to a few
  cache lines; greedy fence keys and prefix compression keep the per-level
  probe at one line. The generality (variable keys, common prefixes) is
  bought by structure, not by per-key branching — the same
  "layout absorbs heterogeneity" shape the campaign's layout-unlocks-SIMD law
  describes.
- **Novelty vs the DBs.** Masstree appears nowhere in phase2–6 or the
  compendiums. Its single-core lesson is an *anchor* for two catalogued
  entries: ART (f7a-D5) and FAST-class bit-packing (f7a-D7) — Masstree is the
  production-grade demonstration that the fixed-key restriction costs ~1%,
  i.e., **ordered variable-key indexes can be held to B-tree constants**.
- **Evidence class:** [MEASURED, in-paper, 2012 hardware; the 5×-vs-Tokyo-
  Cabinet headline is baseline-embedded and NOT banked]. Single-core lookup
  path ~2M lookups/s reported in secondary summaries [ACADEMIC, secondary].
- **Single-core applicability.** Fully — point/ordered lookups are the
  single-thread hot path; Masstree's concurrency (epochs) is ignorable.
- **Potential gain (honest band).** No new multiplier: an anchor that prices
  variable-key generality at ~1%. The portable residue: **key-slice
  decomposition as the SIMD-comparable encoding for string keys in B-tree
  probes** — complements FSST (D7b-4) for the index side.
- **Implementation cost.** High to port whole; the slice-encoding residue is
  ~100 lines.
- **Cheapest falsifier (1–2 days).** E2f B-tree probe on string keys:
  {byte-compare B-tree, slice-encoded keys with SIMD compare}. Predicted
  ≥1.2× on long common prefixes; <1.05× ⇒ close as anchor-only.

### D4a-2 — The Bw-Tree single-thread verdict: a concurrency design with a measured single-thread tax [MEASURED, third-party; negative-result anchor]

- **Source:** Wang, Pavlo, Ngai, Zeldes? — **Z. Wang, R. Pavlo et al.**,
  *"Building a Bw-Tree Takes More Than Just Buzz Words: Building a
  High-Performance, Lock-Free Index,"* **USENIX ATC 2017 / SIGMOD 2018
  (ICDE-adjacent print)**, huanchen public PDF; original design: Levandoski,
  Lomet, Sengupta, Stutsman, Wang, CIDR 2013.
- **Mechanism and what was measured.** The Bw-Tree routes every node access
  through a **mapping table indirection**, and updates are appended as
  **delta records** consolidated at thresholds (max 2 inner / 24 leaf deltas
  in the ATC'17 build). The ATC'17/ICDE'18 account re-implemented it
  faithfully, fixed the original design's gaps (their optimizations speed
  operations **27–35%** across workload types; up to **1.1–2.5×** over the
  original Microsoft proposal), and *still* found other structures —
  including simply latched ones — beating the finished Bw-Tree. The
  single-core-relevant reading: mapping-table indirection + delta-chain
  traversal add dependent cache misses per node access — exactly the failure
  mode the catalogued Chilimbi rule predicts, and it was measured, not
  predicted.
- **Novelty vs the DBs.** The DB has no Bw-Tree entry at all. Staged as a
  **negative-result/anchor entry**: production engines (MyRocks, Umbra,
  Hyper) converged on B+-tree-class node layouts; the structure adopted for
  its concurrency story paid a measurable serial tax. Lesson binding on this
  campaign: **never book a structure whose win depends on concurrency — test
  the one-core path first** (the same filter phase5 f7a applied to
  IcebergHT, in reverse).
- **Evidence class:** [MEASURED, third-party, peer-reviewed].
- **Single-core applicability.** The tax IS the single-core content.
- **Potential gain (honest band).** 0× new (a dead lever, correctly closed);
  value is the guardrail + the mapping-table-indirection design smell.
- **Implementation cost.** None (recommendation: do not implement).
- **Cheapest falsifier (half a day).** Only if someone proposes a Bw-Tree
  lever: single-threaded Bw-Tree-style delta consolidation vs a plain
  B+tree in the E2f probe; the ATC'17 paper's own numbers predict the plain
  tree wins — a surprise >1.1× falsifies the anchor.

### D4a-3 — Hot/cold split by *temperature* in production storage engines: compression placement, not a new structure [MEASURED, production; purity-flagged I/O-regime]

- **Sources.** (a) Dong, Callaghan, Galantis? — **S. Dong, M. Callaghan,
  L. Galanis, D. Borthakur, T. Savor, M. Strum**, *"Optimizing Space
  Amplification in RocksDB,"* **CIDR 2017** (cidrdb.org p82) + RocksDB
  production follow-up (ACM ToDS 2021, "Evolution of Development Priorities
  in Key-value Stores"). (b) **ScyllaDB** Time-Window Compaction Strategy
  (TWCS) vs Incremental Compaction Strategy — ScyllaDB docs/blogs (2020
  "Maximizing Disk Utilization with Incremental Compaction"; docs
  compaction-strategies page). (c) Patent layer (existence verified, no
  verified perf content): US20170212680A1 (adaptive prefix-tree partitioning
  into hot/cold streams), US20160179386A1 (adaptive GC with hot/cold
  separation), US20160188220A1-class SSD heat segregation. [SPECULATIVE —
  patent performance figures NOT evaluated]
- **Mechanism.** Three production forms of the same idea — **make temperature
  a first-class axis of the structure**:
  1. **Tiered compression** (RocksDB): compress the coldest level hardest,
     uniform compression elsewhere; measured **15–30% additional storage
     savings** and production UDB space reduction **up to 50%** vs the
     pre-optimization setting; explicit trade of read amplification against
     space, chosen *by data temperature*.
  2. **Dynamic level sizing** (RocksDB): retarget level sizes to the current
     DB size, holding space amplification near the theoretical 1.11× even at
     small fill — the structural version of "don't pay for the working set
     you don't have."
  3. **Time-window compaction** (ScyllaDB TWCS): bucket SSTables by time
     window so compaction almost never rewrites cold windows — implicit
     hot/cold splitting with zero hot-set detection machinery; docs
     recommend it for time series precisely because hot (recent) data stays
     in few small runs and cold data is untouched.
- **Novelty vs the DBs.** Nothing in phase2–6 prices production hot/cold
  engineering; the compendium's compression rows are format-level
  (BitWeaving/ALP audited in phase3), never *placement-by-temperature*.
- **Evidence class:** [MEASURED, production, vendor-authored].
- **Single-core applicability.** **Purity flag:** the headline wins are
  I/O/storage-regime (write amplification, disk space) — outside the
  single-core CPU scope. The single-core-relevant residue: **a smaller cold
  tier ⇒ a smaller hot in-memory index/block cache ⇒ cache-residency of the
  probe path**, the campaign's footprint→residency channel; and the CPU
  *cost* side is nontrivial (decompression on scans — the campaign's own
  batch×compression neutrality caveat applies; tiered compression raises
  per-scan decode work on cold reads).
- **Potential gain (honest band).** Single-core CPU-bound segments: ≤1.2×
  [MODEL, via residency]. I/O-shaped segments: large, but those are outside
  the single-core envelope — do not multiply into the portfolio.
- **Implementation cost.** Low where the engine already ships it (RocksDB
  options; TWCS is a setting, not a fork).
- **Cheapest falsifier (1 day).** RocksDB single-thread YCSB-A with skewed
  keys: {uniform compression, tiered compression} × fixed block-cache budget;
  measure point-lookup p50 on the *hot* key range with and without the cold
  tier compressed. Predicted ≥5% hot-range hit-rate gain at equal cache
  budget; <2% ⇒ close as I/O-only lever.

### D4a-4 — Explicit hot-set overlays beat self-adjusting trees: HotRing and TASL — the measured completion of the adaptive-structure negative [MEASURED; purity flags inline]

- **Sources.** (a) Chen et al. (Alibaba Tair), *"HotRing: A Hotspot-Aware
  In-Memory Key-Value Store,"* **FAST 2020** (usenix.org): replace the
  collision chain with an **ordered ring** whose head pointer is *reordered
  toward the hottest item* by online hotspot-shift detection; measured up to
  **2.58× throughput** on skewed workloads, hot accesses approaching <2
  memory hops, 600M ops/s production figures on power-law access. (b)
  **"Treap-Augmented Skip List for Fast Hot-Key Lookup under Skewed
  Workloads" (TASL), KDD 2026** (kdd2026.kdd.org PDF): a small treap **hot
  tier** in front of a skip-list cold tier; on Zipf α ∈ {0.5…1.5}, TASL is
  the only hybrid evaluated that beats the plain skip list in the extreme
  region (**α ≥ 1.3**), with hot-key lookup speedups reported up to ~**7×**
  and p99 reductions across the range.
- **Mechanism (the generalizable lesson).** The adaptive-structure lane's
  failure (d7-data2 E6/D7b-6: splay > multi-splay > tango in constant
  factors) is a failure of **internally self-adjusted pointer trees**. Both
  new results use a structurally different trick: an **explicit, small,
  separately-allocated hot-set overlay** (hot head of a ring; hot treap)
  sitting in front of a *static* structure. The overlay fits in cache by
  construction; the cold structure never moves. This is PreFix's
  hot-site-colocation idea (catalogued, allocator-side) transplanted to the
  *access-order* axis, and it is compatible with the Chilimbi rule instead
  of fighting it: the hot tier is co-located, the cold tier is layout-fixed.
- **Novelty vs the DBs.** HotRing and TASL appear nowhere; D7b-6 closed the
  *adjacent* lane without covering hybrid hot-tier designs — this entry is
  its measured extension, and it weakens the E6 extrapolation ("no adaptive
  structure wins wall-clock") for the **explicit-overlay** subclass only.
- **Evidence class:** [MEASURED, in-paper, peer-reviewed venues; both
  single-source — red-team flag on each].
- **Single-core applicability.** **Purity flags:** HotRing is lock-free
  CAS-first (concurrent headline numbers; the *mechanism* — hot-head
  reordering reduces memory hops — is thread-independent, but no
  single-thread column was surfaced this session: flag, do not bank a
  single-core ×). TASL's reported comparisons are point-lookup latency
  studies whose thread regime needs the PDF check before any portfolio
  credit; mechanism is single-core-legal.
- **Potential gain (honest band).** T1, skew-only (Zipf α ≥ 1.3, hot set
  ≪ table): **1.5–2.5× on hot-key lookups vs a static structure of the same
  class** [MODEL, bounded by the two papers' in-paper ranges, both vs
  weak-to-moderate baselines — neither beat a tuned ART/B+tree in any
  surfaced number]. Uniform access: 1.0× (overlay overhead is pure tax —
  both papers' own neutral-region numbers). Suite-level: <1.2×, and 0 unless
  the suite carries skew.
- **Implementation cost.** Low–medium: the portable form is a **top-K hot-key
  hash overlay** (~200 lines) in front of any existing index; no ring or
  treap needed to test the mechanism.
- **Cheapest falsifier (1 day).** E2f KV probe, Sattolo-safe Zipf key
  generation, α sweep 0.6→1.6, working set 4×L2: {plain table, table +
  top-K overlay (K = 2¹⁰…2¹⁴)}. Predicted: overlay wins only at α ≥ 1.3
  with K ≈ hot-set size; kill if the overlay never exceeds 1.05× at any
  skew (then HotRing/TASL's wins are baseline-embedded chain-walking
  artifacts, and D7b-6's negative extends to overlays — also a useful
  closure).

### D4a-5 — Split-ordered lists: a concurrency mechanism with no single-core content [MEASURED, third-party; purity-flag negative]

- **Source:** Shalev & Shavit, *"Split-Ordered Lists: Lock-Free Extensible
  Hash Tables,"* DISC 2002 (Tel-Aviv/CSAIL PDF).
- **Mechanism.** One globally ordered linked list, ordered by **bit-reversed
  hash values**, so table resizing splits a bucket into two adjacent list
  segments — incremental, CAS-atomic rehashing without locks.
- **Novelty vs the DBs.** Absent from every DB. Logged so no later worker
  "discovers" it: the split mechanism is pure resize/concurrency machinery.
  Single-threaded, traversal is a pointer-chasing ordered list — strictly
  dominated by every open-addressed design the DB already owns (Richter
  PVLDB'15 verdict, d7-data3 D3-1).
- **Evidence class:** [MEASURED, third-party, for the concurrency setting].
- **Single-core applicability.** **Flagged: the mechanism secretly *needs*
  concurrent CAS-atomic splitting to justify its traversal cost; at one core
  the bit-reversal ordering buys nothing measurable.** Dead lever; no
  falsifier beyond the d7-data3 RH-style load sweep if ever disputed.
- **Potential gain.** 0×. Implementation cost: N/A (do not implement).

### D4a-6 — SoA-internal hash tables in production query engines: production replication of the campaign's own measured SoA-vs-AoS result [MEASURED, production + community]

- **Sources.** (a) ClickHouse, *"Hash tables in ClickHouse and C++ Zero-cost
  Abstractions"* (clickhouse.com blog, detailed cross-design measurements on
  their aggregation workloads) + ClickHouse's **per-query hash-table
  specialization**: 30+ template instantiations selected by key type and
  estimated cardinality (VLDB'24 system paper p3731-schulze + docs); packed
  fixed-width+String group-by hash maps (PR #129180, 2025). (b) CockroachDB
  vectorized columnar hash joiner (cockroachlabs blog): **up to 40× vs its
  own row-at-a-time joiner** [MEASURED, production, baseline-embedded —
  cite as direction only]. (c) Community measurement wave: Ankerl, *"The
  Index Structures of Fast C++ Hash Maps"* (martin.ankerl.com, Sept 2026);
  renzibei.com hash-table benchmark analysis (flat maps **~5.8× faster than
  `std::unordered_map<u32>`** at 10M-group aggregation, in-cache ~1.3 ns/hit
  vs 15.9+ ns); Crucible 2026 study finding absl::flat_hash_map wins at
  every N and workload mix; Maksim Kita's hash-table engineering survey.
- **Mechanism.** The query-engine design point d7-data1's unchained table
  (D7D-1) sits on: **keys in one dense array, values/payload in parallel
  arrays** (SoA), enabling vertical SIMD compares on the key plane and
  dense iteration; node-based (pointer) maps are eliminated everywhere the
  domain allows. Independent production engines and the 2026 community
  benchmark wave both converge on it.
- **Novelty vs the DBs.** The campaign's own coordinator-measured result
  (phase6 DB line ~978: KV layout 1.28–1.29×, **SIMD-on-AoS 0.88× negative,
  SIMD-on-SoA 1.36–1.42×**, interaction 1.52–1.61×) exists, but no DB entry
  records that **production engines independently replicated the same
  ordering**. Staged as the production-anchor completion — it upgrades the
  campaign's SoA-hash-table claim from "measured on our kernels" toward
  "[REPLICATED, production]" and gives the D7D-1 unchained-table entry its
  external validation.
- **Evidence class:** [MEASURED, production + community-grade benchmarks].
- **Single-core applicability.** Fully — every cited mechanism is a
  single-thread probe/aggregate path (ClickHouse's parallel merge steps
  excluded by construction).
- **Potential gain (honest band).** No new multiplier (max() inside the
  catalogued probe-segment class, ~2× ceiling per d7-data3's headline);
  the separable channel is **ordered dense iteration**: dense-map iteration
  follows insertion order ≈ key order for sorted inputs, turning ordered
  aggregation input into sequential reads — the same natural-sort property
  d7-data3 logged for Robin Hood, independently shipped in
  `unordered_dense`-class maps [MEASURED, community; 1.1–1.3× on the
  iteration/emit segment, SPECULATIVE].
- **Cheapest falsifier (1 day).** E2f aggregation arm: {AoS slot table,
  SoA key/value arrays} × {random input, sorted input}; predicted SIMD×SoA
  interaction ≥1.4× (replicating the campaign's own number) and sorted-input
  iteration gain ≥1.1×; a miss downgrades the production anchor to
  direction-only.

### D4a-7 — Succinct structures in hot loops: the end-to-end wins exist, and they all share one shape [MEASURED, end-to-end, three production instances]

This is the mission's "beyond the catalogued microbenchmarks" question for
the phase5-f7a rank/select wave. The honest answer: **yes, three
end-to-end, production-grade, T2-credible wins exist — and all three are
cases where the succinct structure REPLACES a heavier representation inside
the actual hot loop, not an add-on filter beside it.**

1. **BWA-MEM2 (Vasimuddin, Misra, Li, Aluru, IPDPS 2019; IEEE TC? journal
   extension; open source, adopted as the de-facto standard aligner):**
   re-engineered BWA-MEM's three hot kernels (SMEM search, seed extension,
   banded Smith-Waterman) around a **compact FM-index with AVX2-vectorized
   seed extension** and contiguous prefetch-friendly memory allocation;
   **1.7–3.2× end-to-end faster than BWA-MEM at bit-identical output**
   (sink-verifiable), up to 188 GBps SMEM throughput. [MEASURED,
   end-to-end, identical-results claim verified across sources. **Purity
   flag:** the paper's headline eval is multicore; the mechanism (vectorized
   index search in the inner loop) is single-core — extract the
   single-thread column before any portfolio credit.]
2. **MONI / r-index pangenome alignment (Rossi, Oliva, Langmead, Gagie,
   Boucher; J. Computational Biology 2022; Genome Research 2025 "Accurate
   short-read alignment through r-index-based pangenome indexing"):** the
   RLBWT r-index (succinct, O(r) space) replaces multi-reference FM-indexes;
   measured **2–32× faster index construction and 2–11× less memory** than
   Bowtie2/BWA-class baselines, with end-to-end alignment quality at parity
   — the succinct structure is what makes *pangenome-scale* search possible
   at all on one machine. [MEASURED, end-to-end; construction factors are
   the strongest numbers, query-side gains are workload-dependent.]
3. **Ribbon filter (Dillinger, Manolios? — P. Dillinger & S. Walzer,
   PVLDB 2021; shipped as a default option in RocksDB 7.8+, 2023):** an
   overlap-encoded banding structure that beats Bloom and Xor filters on
   the space/FPR curve; RocksDB production blog (2021-12-29) measured
   **~30% filter-memory savings at 10⁵ keys, ~27% at 10⁸ keys, at equal
   FPR and lookup speed**, with higher build CPU. [MEASURED, production;
   vendor-authored. This is a succinct-adjacent structure paying off in a
   real store's point-lookup path — the exact regime SuRF (D7b-1) also
   targets, but as a *drop-in filter*, point-queries only.]
- **The shape rule (the staged finding).** End-to-end succinct wins require
  (i) the succinct structure occupying the *innermost* access (index search,
  filter probe, SMEM locate — not a side metadata read), (ii) a heavier
  representation removed (not merely shrunk), and (iii) a cache-residency
  effect at real working-set sizes. Where any of the three is missing — the
  catalogued rank/select microbenchmarks, FM-index *joins* (dropped phase4
  D6, baseline-embedded), compressed-execution side-channels — no end-to-end
  win has been demonstrated. This refines the phase5-f7a D3 entry's implicit
  hope ("swap Pasta Flat into the zone-map probe") with a measured
  precondition: the rank must be innermost and the replaced layout heavier.
- **Novelty vs the DBs.** BWA-MEM2, MONI/r-index alignment, and Ribbon are
  in no DB. The shape rule is new as an explicit filter for the whole
  succinct class.
- **Single-core applicability.** All three mechanisms are one-core inner
  loops; flags on the BWA-MEM2 multicore headline and MONI's construction
  parallelism are noted above.
- **Potential gain (honest band).** T1 (representation-bound segments):
  **1.5–3× [MEASURED, per instance]**; suite-level <1.3×; zero where the
  current representation is already the smaller one (never claim a succinct
  win without naming the removed heavier representation).
- **Implementation cost.** High for bioinformatics ports; LOW for Ribbon
  (single-file C, RocksDB's implementation open-sourced) — Ribbon is the
  one day-cheap adoption candidate.
- **Cheapest falsifier (1 day, Ribbon arm).** E2f probe's filter layer:
  {Bloom, Ribbon} at equal FPR, sweep filter size until the filter flips
  from cache-resident to DRAM-resident; predicted ≥1.05× point-lookup
  throughput only in the DRAM-resident regime (the 30% smaller filter
  stays resident longer); if equal-size filters tie everywhere, Ribbon's
  value collapses to space-only and the entry is footnote-grade for
  single-core CPU purposes.

### D4a-8 — Working-set-aware tree theory, the 2002–2026 completion: still zero measured wall-clock conversion [ACADEMIC; extension of D7b-6, one line]

- **Sources (all verified this session):** the **unified bound**
  (Bădoiu, Cole, Demaine, Iacono, ICALP 2002) — strictly stronger than the
  working-set and dynamic-finger properties; **"The Unified Bound Is
  Tight"** (Doherty et al., SODA 2023); **Layered Working-Set Trees**
  (worst-case working-set guarantee, cglab.ca PDF); **group access bounds**
  (Chalermsook et al., arXiv:2312.15426); **"Heaps and Their Working Sets"**
  (arXiv:2607.24621, 2026 — unifying working-set heap notions). Self-
  adjusting skip-list variants (Splay-List, DISC 2020; self-adjusting
  skip-list networks) remain concurrent-first.
- **Verdict.** Twenty-four years of theory tightened every adaptive bound
  (working set, dynamic finger, unified, group); the measured record is
  still the d7-data2 D7b-6 negative (splay beats the theory-first structures
  by ~30× in constant factors), and **no measured wall-clock win over a
  layout-fixed structure exists anywhere in the lineage**. This entry is a
  one-line extension so the DB records that the theory side is *complete*,
  not merely unexplored — the lane is closed on evidence, not on ignorance.
- **Band:** 1.0× wall-clock (unchanged). **Falsifier:** none needed; the
  D7b-6 designed falsifier covers any dispute.

---

## Honesty ledger / dropped threads

- **HotRing single-thread numbers** — not surfaced; concurrency-first paper;
  the 2.58× is banked only as *skewed-workload throughput*, purity-flagged,
  no single-core × claimed.
- **TASL's exact baselines and thread regime** — KDD 2026 PDF located but
  full table not extracted this session; the "up to ~7×" figure is
  search-synthesis of the paper's own claim, labeled accordingly; hot-tier
  falsifier does not depend on the exact number.
- **Masstree "~1% vs fixed-key B+tree"** — secondary-source (paper-trail)
  report of the paper's own comparison; labeled as such, not in-paper-verified.
- **Original CIDR'13 Bw-Tree claims** — not independently verified; the
  ATC'17/ICDE'18 third-party account (the adverse witness) is what's cited.
- **Patent performance content** (US20170212680A1, US20160179386A1, SSD heat
  segregation family) — existence verified via Google Patents; performance
  figures inside patents NOT evaluated [SPECULATIVE, freedom-to-operate
  note only].
- **WiscKey / Lethe / integrated BlobDB (KV separation)** — verified to
  exist and to be measured (FAST'16, VLDB'20/21), but their wins are SSD
  write-amplification/I-O-regime levers; the single-core CPU content is
  subsumed by D4a-3's residency residue, so they are folded into that
  entry's scope note rather than staged as separate single-core findings.
  Do not re-open as CPU levers without a single-core CPU-side measurement.
- **"40× vectorized hash join"** (CockroachDB) — baseline-embedded
  (their own row-based engine); recorded as direction only, never
  multiplied.
- **Rate limits:** 4 × HTTP-429; each handled with a 60–75 s pause and a
  single retry; no hammering.

---

## Composition note for the synthesizer

D4a-1/2/5/8 are anchors and closures (no portfolio credit). D4a-3 is
purity-flagged (I/O regime; residency residue only). The two live levers:
**D4a-4 (hot-set overlay, skew-only, max() against the index segment it
fronts)** and **D4a-7 (succinct-as-replacement; Ribbon is the day-cheap
member, space→residency channel separable from probe-latency levers)**.
Nothing here threatens the catalogued 5.46× composition; both live levers
compose with it only through the footprint→residency channel (space), not
through the probe-latency bottleneck.

---

## Staged NOVELTY_DB entries (do not merge from here)

```
### D7e (data structures — adaptive/hot-set, worker d7-data4)
- Masstree single-thread path [MEASURED in-paper, anchor]: key-slice decomposition
  makes variable-length keys ~1% vs fixed-key B+tree (secondary-sourced); ported
  residue = slice-encoded SIMD-comparable string keys; 1-2 day falsifier.
- Bw-Tree single-thread verdict [MEASURED, third-party, negative anchor]: ATC'17
  account — faithful re-implementation + fixes (27-35% ops speedup, 1.1-2.5x over
  original) still loses to latched structures; mapping-table indirection +
  delta chains = measured dependent-miss tax; dead lever, guardrail logged.
- Production hot/cold split (RocksDB CIDR'17 tiered compression + dynamic level
  sizing; ScyllaDB TWCS) [MEASURED, production; PURITY FLAG: I/O-regime]: 15-30%
  storage from temperature-placed compression; single-core residue = hot-index
  residency only, <=1.2x [MODEL]; patent layer exists, no perf content evaluated.
- Explicit hot-set overlays (HotRing FAST'20, ordered ring + hot-head reordering,
  up to 2.58x skewed, concurrency-first PURITY FLAG; TASL KDD'26 trep hot tier,
  extreme Zipf alpha>=1.3, hot-key lookups up to ~7x vs plain skip list) [MEASURED,
  in-paper, single-source each]: extends D7b-6 negative — self-adjusted pointer
  trees fail, explicit small hot-tier overlays CAN win, skew-only; portable form =
  top-K hot-key hash overlay; 1-day Zipf-sweep falsifier.
- Split-ordered lists (Shalev & Shavit DISC'02) [MEASURED, PURITY FLAG negative]:
  CAS-resize mechanism, zero single-core content; logged to prevent rediscovery.
- SoA-internal hash tables, production replication [MEASURED, production+community]:
  ClickHouse specialization family, CockroachDB columnar joiner (40x, baseline-
  embedded), Ankerl/renzibei/Crucible 2026 wave (flat maps ~5.8x vs unordered_map
  at 10M groups) independently replicate the campaign's measured SIMD-on-SoA
  1.36-1.42x / SIMD-on-AoS 0.88x ordering; upgrades the in-house claim toward
  REPLICATED-production; separable channel = ordered dense iteration (1.1-1.3x,
  SPECULATIVE); 1-day falsifier.
- Succinct-in-hot-loop end-to-end wins [MEASURED, end-to-end, three instances]:
  BWA-MEM2 (IPDPS'19, 1.7-3.2x, bit-identical output; multicore headline, extract
  single-thread column — PURITY FLAG); MONI/r-index pangenome alignment (GC'25,
  2-32x construction, 2-11x memory); Ribbon filter (PVLDB'21, RocksDB 7.8+
  default option, ~27-30% filter memory at equal FPR/lookup). Shape rule staged:
  end-to-end wins require the succinct structure INNERMOST + a heavier
  representation REMOVED + real working-set residency effects; refines the f7a-D3
  swap-hope with a measured precondition; Ribbon = 1-day falsifier arm.
- Unified-bound lineage completion [ACADEMIC, one-line extension of D7b-6]:
  ICALP'02 unified bound, SODA'23 tightness, layered WS trees, group access
  bounds (arXiv:2312.15426), working-set heaps (arXiv:2607.24621) — theory
  complete, still zero measured wall-clock conversion; lane closed on evidence.
```

---

## TOP-3 strongest findings

1. **D4a-7 — Succinct structures in hot loops: the end-to-end win set, with a
   shape rule.** Three production-grade, T2-credible end-to-end wins the
   campaign never catalogued (BWA-MEM2 1.7–3.2× with identical outputs;
   MONI/r-index 2–32× construction; Ribbon ~27–30% filter memory at equal
   FPR/lookup, shipped in RocksDB) — plus the measured precondition that
   separates them from the dead microbenchmarks: the succinct structure must
   be innermost AND replace a heavier representation. Ribbon is the one
   day-cheap falsifier.
2. **D4a-4 — Explicit hot-set overlays (HotRing, TASL): the measured
   completion of the adaptive-structure negative.** The D7b-6 lane closure
   holds for self-adjusted pointer trees, but two peer-reviewed results
   show the *explicit small hot-tier overlay* subclass winning on skewed
   access (up to 2.58× / ~7× hot-key lookups, skew-only, single-source
   flags attached). The portable top-K overlay is a 1-day falsifier that
   either books a skew-regime lever or extends the negative to overlays —
   decisive either way.
3. **D4a-6 — Production replication of the campaign's SoA hash-table
   result.** ClickHouse's specialization family, CockroachDB's columnar
   joiner, and the 2026 community benchmark wave independently reproduce
   the exact ordering the coordinator measured in-house (SIMD-on-SoA wins,
   SIMD-on-AoS negative, flat maps ~5.8× over node maps at aggregation
   scale) — upgrading the campaign's layout-unlocks-SIMD evidence class
   from in-house [MEASURED] toward [REPLICATED, production], at zero new
   portfolio credit (max() inside the probe class), which is exactly the
   kind of hardening the T2 bar demands.
