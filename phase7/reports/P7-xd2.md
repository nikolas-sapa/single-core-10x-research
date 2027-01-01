# P7-xd2 — Cross-domain: database-system internals as single-core CPU wins (LSM compaction scheduling, ART, vectorized execution, zone maps, learned cardinality estimation)

**Worker:** P7-xd2 (Phase 7, cross-domain frontier specialist). **Date:** 2027-01-02.
**Frontier:** which measured single-core lessons from database internals (LSM
compaction scheduling, adaptive radix trees, vectorized execution from
VectorWise/Hyper, zone maps, learned cardinality estimation) transfer to
general single-core programs, and at what honest measured bands.
**Compliance:** no git; this report is my only file in the repo. 11 web
searches + 6 primary-source PDF fetches (CIDR 2005, CIDR 2011, ICDE 2013, BTW
2015, PVLDB 2015, VLDB'22 compaction papers); two HTTP-429s hit on search,
handled with 50–90 s backoffs.

---

## Deconfliction header

Checked before logging (greps over `FINDINGS_MAP.md`, `phase4/`, `phase5/`,
`phase6/` incl. `NOVELTY_DB.md`, and `phase7/`):

- **Zero prior DB coverage of my specific lane.** Grep for `LSM|compaction|
  VectorWise|zone map|cardinality|MonetDB|column store|pruning` across the
  phase-4/5/6 DBs returns no genuine hits; `phase7/reports/P7-ds1.md` covers
  **ART synchronization + persistence lifecycle** (Bw-Tree scaffolding tax,
  OLC, epoch reclamation) — a different mechanism surface. `P7DS1-3`'s "node
  layout, not stripping" conclusion is cross-referenced below, not restated.
- One pre-existing DB hook to honor: **"Learned-lookup footprint channel (83×)"
  is logged WEAK** in `FINDINGS_MAP.md`. My PGM-index entry (XD2-7) recovers
  the primary provenance of exactly that number and adds the dynamic-setting
  result — logged as an evidence upgrade, not a new finding.
- **Nearest neighbors, cross-referenced:** the campaign's **batch levers**
  (BatchedDependentLoad, batch×prefetch), **Law-3 work-deletion** (C2/C4),
  **L7 regime law** (miss-throughput-bound ≠ latency-bound), and **C3's
  batch-k×residency composition law**. My entries give these independent
  out-of-domain, decades-shipped replications — plus one *negative* finding
  (learned estimators are NOT a 10× lever) that disciplines the frontier.

Evidence-label discipline: every claim labeled [MEASURED] / [ACADEMIC] /
[VENDOR] / [MODEL] / [SPECULATIVE]; unverifiable threads **dropped** (§4).

---

## 1. Entries

Entry format: mechanism · novelty · evidence class · single-core judgment ·
honest band · cheapest falsifier.

### XD2-1 — Vectorized in-cache execution (MonetDB/X100 → VectorWise): interpretation-overhead deletion by batch-to-cache, NOT by SIMD lanes
- **Mechanism.** Tuple-at-a-time (Volcano) execution pays per-tuple dispatch:
  a virtual next() call, branch-rich code, and one cache-cold touch per tuple.
  X100's move is *not* SIMD-parallelism — it is: (a) process the query in
  ~100–1024-tuple column vectors so the working set sits in L1; (b) make each
  operator one tight scalar loop the compiler can pipeline; (c) never
  materialize intermediates wider than a vector. The 2005 paper's measured
  decomposition (Itanium2, 1533 MHz): multiplication in MySQL cost **49
  cycles/tuple** (≈90% of execution is interpretation), in MonetDB/MIL **75
  cycles/tuple** (memory-bound at 500 MB/s), in X100 **2.2 cycles/tuple** with
  aggregation at **6 cycles/tuple**; sustained bandwidth on the same
  multiplication rose from 500 MB/s (RAM-bound) to **>7.5 GB/s** because the
  vectors never leave cache. Headline: **1–2 orders of magnitude over
  tuple-at-a-time engines** on TPC-H, and X100 lands **within factor 2 of a
  hand-coded UDF** — i.e., after the dispatch overhead is gone, a further
  generic rewrite buys ≤2×.
- **The vector-size sweep is a campaign law rediscovered.** X100 §5.1.1
  measured throughput vs vector size: size 1 (tuple-at-a-time) is worst,
  optimal ≈1000, everything in **128–8K works, and performance *degrades* once
  vectors exceed cache** (total vector width ~40 B → >8K tuples overflows L1).
  This is C3's "batch-k multiplies the residency requirement ~k×" and the
  campaign's batch-saturation law, measured in 2005 in the domain that coined
  the technique: **the batch lever is cache-sized, not max-sized**.
- **Novelty (for this campaign).** The campaign's batch findings are about
  *memory-latency* batching (prefetch/MLP). XD2-1 is the *compute-dispatch*
  twin: batching exists to (i) keep data in L1 and (ii) amortize per-element
  dispatch/branching to ~0. The two batch levers are different mechanisms —
  this one deletes instructions (interpreter overhead up to 90% of time), the
  campaign's hides latency (batch×prefetch ≤1.0×). They are easily confused
  and have different ceilings; the DB should carry both.
- **Single-core judgment:** fully compliant — every cited number is one core
  (single-socket Itanium2/AthlonMP era); the mechanism predates SIMD as a
  requirement (X100's 2005 kernels were scalar loops; SIMD was exploited by
  the *compiler* auto-vectorizing them, later by hand in VectorWise).
- **Honest band.** **2–100×, wide and baseline-dependent** [MEASURED]: 100×
  only against tuple-at-a-time *interpreters*; ≤2× against anything already
  loop-compiled. On a general program, the transferable question is "what
  fraction of my time is dispatch/branching/virtual-call overhead on
  small-element loops?" — if the answer is <10% (typical for compiled C),
  this lever is ~1×. Never multiply this band with campaign batch numbers:
  they partially bank the same overhead in different clothes.
- **Cheapest falsifier.** Take any interpreter-dispatch loop (VM, iterator,
  per-item callback) on our harness; measure cycles/element; batch to
  cache-size chunks + flatten to one loop; re-measure. Also sweep the batch
  size (128→8K) to check the cache-cliff replicates. ~1 day.

### XD2-2 — HyPer's compiled data-centric execution: what beat vectorization, measured
- **Mechanism.** Compile the whole pipeline (up to the next pipeline breaker)
  into one straight-line code fragment so data is pushed into registers and
  never round-trips through operator interfaces. Neumann (CIDR 2011) measured
  HyPer-LLVM vs VectorWise on warm TPC-CH: **2–4× faster, query-dependent**,
  with PMU attribution: up to **10× fewer cache misses** than MonetDB, far
  fewer branches and mispredictions, executed-instruction counts tracking the
  runtime deltas; LLVM codegen also beat HyPer's own C++ backend on
  aggregation (keeping everything in registers), while compiling **>10×
  faster** than C++ codegen. (Neumann & Kemper BTW 2015 additionally measured
  unnesting-dependent-join runtimes falling from **157,616 ms to 7 ms** on one
  query — work-deletion by plan rewriting, same Law-3 class as C2.)
- **Novelty.** Quantifies the *ceiling of the batch lever* from the top:
  vectorization (batching) leaves 2–4× on the table vs register-resident
  compiled code on exactly the same queries. For the campaign this prices the
  distance between "batched interpretation" and "specialized straight-line
  code" — the same gap our D2E-3/CD-EDGE and T3-pipeline entries argue from
  the other side.
- **Single-core judgment:** fully compliant (compiled per-query, one thread
  per query pipeline).
- **Honest band.** **2–4× over vectorized; ~0× over already-specialized
  scalar code** [MEASURED]. Compilation cost (tens of ms with LLVM) is paid
  once per query shape — in a *short-lived* single-core program the compile
  time can consume the entire win: the lever has a runtime-vs-compile-time
  crossover, and no published price of that crossover for sub-second programs
  exists [MODEL, unpriced — disclosed].
- **Cheapest falsifier.** Port one campaign kernel to (a) batched interpreter
  and (b) naive `-O3` specialization; the (a)/(b) delta on our silicon checks
  the 2–4× band in an afternoon.

### XD2-3 — Adaptive Radix Tree: key-representation compression shrinks the pointer-chase height and halves the cache misses
- **Mechanism.** Replace comparison-based tree search with a trie whose node
  size adapts to occupancy (Node4/16/48/256) and whose height is
  ⌈k/s⌉ (key bytes / span) instead of O(log n) comparisons; path compression
  collapses non-branching segments. Each trie level is *one* deterministic
  index computation instead of a mispredictable comparison (ART's Node16 uses
  SSE to compare 16 bytes in one instruction). Measured single-threaded
  (Core i7-3930K, 16M keys, Table III of the ICDE 2013 paper): lookup =
  **188 cycles (dense keys) / 352 (sparse) vs 461 for FAST and 191 for a hash
  table**; ART with dense keys causes **only half as many L3 misses** as
  FAST/HT (2.6 vs 2.5 L3 hits/lookup, ~1.2–2.6 L3 misses); ART is **>2×
  faster than GPT**, a radix tree of *half the span* (twice the height) — the
  measured proof that height (chase count), not node work, is the currency.
  Also measured: small (65K) indexes are ~**10× faster** than large (256M)
  ones — "mostly caused by caching effects, and not by the asymptotic
  properties" (authors' own conclusion).
- **Novelty.** `P7DS1-4` logged ART's *concurrency scaffolding* being free on
  one core; XD2-3 logs the *core lookup mechanism* with the counter-level
  attribution, which connects directly to the campaign's pointer-chase lane
  (D3M2-5's TLB/serial-stage analysis, the 175–228 ns/hop DRAM regime): ART is
  a *representation switch* (X2-class) on the index structure that reduces
  both chase depth AND per-step branch misprediction. The dense/sparse cycle
  split (188 vs 352) also gives the DB a measured constant for how much of a
  trie's cost is key encoding vs chasing — 1.9× on this single variable.
- **Single-core judgment:** fully compliant — all cited numbers
  single-threaded.
- **Honest band.** **~2× vs same-order competing trees (GPT), ~2–2.5× vs FAST
  in cycles/lookup [MEASURED]; ~0× if your workload's index lookups are <10%
  of runtime.** vs an *already-good* baseline (hash table for point lookups,
  B-tree for ranges) expect the band 1.0–2.5×, keyed by key-distribution
  density — do not export the 10× small-index number; that is the cache-
  residency effect, already covered by the campaign's L7/footprint findings.
- **Cheapest falsifier.** Rebuild our T1 KV workload's index with an ART
  (single-file implementations exist) vs the current hash layout; measure
  cycles/lookup with the Sattolo-corrected chase. ~1 day.

### XD2-4 — LSM compaction scheduling: amortized reorganization work has a *schedule*, and the schedule moves tail latency 2–15×
- **Mechanism.** An LSM tree converts writes into deferred bulk merges;
  *when and how those merges run* is a scheduling problem distinct from the
  leveling-vs-tiering tradeoff. Primary measured results, single-node:
  (a) **Sarkar et al. (VLDB'21 design-space paper, RocksDB, 10 strategies,
  100+ knobs):** interleaving lookups with compactions raises **tail write
  latency 2–15×** vs serial execution, while mean compaction latency and
  write amp are nearly unchanged — the tail is a scheduling artifact, not a
  cost-model artifact; and compactions **warm the block cache**, making
  subsequent interleaved lookups **26–63% faster (non-empty) / 69–81%
  (empty)** than the 1/L-height theory predicts — reorganization work, correctly
  scheduled, *pre-pays* read latency. (b) **Spooky (Dayan et al., VLDB'22):**
  granulating merges correctly cuts total write amp by **≈2.5×** relative to
  partial merge (RocksDB's default family) while matching logical data size,
  and the WA reduction **translates to write throughput ~1:1**.
- **Novelty.** The campaign has no entry on *amortized background work
  scheduling*. The general transferable pattern: any design that defers
  reorganization (compaction, GC, rebuild, rehash, index rebuild — our own
  CSR conversion in C5/rt-c5 is exactly such a deferred reorganization!) has
  (i) a WA-vs-tail tradeoff decided by *when* the work runs, (ii) a 1:1
  WA→throughput exchange rate, and (iii) a positive side effect — the
  reorganization pass warms caches for subsequent reads. This is
  rt-c5's finding ("CSR conversion cost not amortizing at 1M-probe episodes")
  seen from the literature's side: scheduling the conversion *interleaved*
  with probes would have pre-warmed instead of stalling.
- **Single-core judgment:** compliant with a caveat, disclosed: the Spooky
  measurements use one write thread plus one query thread on one device; the
  *mechanism* (defer + schedule amortized work on one core, tail-vs-throughput
  exchange) is single-core-native. The 2–15× tail number is measured under
  I/O contention (SSD), so on a pure-compute single-core analog the band
  shrinks [MODEL, flagged] — the falsifier below prices it.
- **Honest band.** **Write-amp/space-amp reduction ~1.5–2.5× for scheduling
  policy changes at equal read cost [MEASURED]; tail-latency band 2–15×
  [MEASURED on I/O-contended single node, likely smaller compute-only]**; NOT
  a latency-loop speedup — it moves the same total work in time.
- **Cheapest falsifier.** Take our T1 KV workload with the C2 perfect-hash
  (whose build is a deferred reorganization); move the build from
  batch-at-episode-start to interleaved-with-probes in cache-sized slices;
  measure episode tail vs mean. ~½ day. If interleaving wins, we have the
  first measured instance of the compaction-scheduling law on campaign
  silicon.

### XD2-5 — Zone maps / synopses: work deletion bought with O(1) metadata per block, and its honest dependence on clustering
- **Mechanism.** Maintain per-block min/max (plus null counts) for each
  column; a predicate that cannot match a block's [min,max] deletes the block
  from the scan without touching it. IBM BLU (VLDB'13) ships this as an
  auto-maintained "synopsis table" (per-column summaries + (MinTSN,MaxTSN)
  row ranges) and orders predicates by cost, "adding inexpensive but possibly
  redundant predicates before more expensive predicates to attempt a coarse
  pre-filtration (e.g. adding min-max predicates before an in-list
  predicate)". Measured: BLU's **composite** (column store + dictionary
  compression + zone maps + late materialization) delivers **10–50×** on
  read-mostly BI queries; the synopsis's *individual* contribution is bounded
  by the pruned fraction, which is the honest number: **73.6% median scan-
  time reduction / 75% fewer bytes requested when 80–99% of row groups prune**
  (Parquet stats, third-party measurements), **0% pruning** for
  high-cardinality point lookups without added Bloom filters, and ≈0% on
  unsorted data.
- **Novelty.** A production-scale instance of **Law-3 work-deletion** with the
  cheapest possible metadata budget (bytes per block, not per value) — and,
  critically, with its **clustering precondition** explicit: pruning works
  exactly in proportion to how well the data is sorted on the filter column.
  The campaign's X2/CSR and C2/C4 results are all *runtime* representation
  moves; zone maps add the complementary *storage-time* move: sort the data
  once, so every later scan deletes work for free. This pairs with the C3
  locality law: clustering is the layout, zone maps are the batch-free way to
  exploit it.
- **Single-core judgment:** fully compliant (predicate evaluation over
  ~8-byte metadata; the BLU engine's SIMD/parallel features are composite
  components outside the mechanism logged here).
- **Honest band.** **0–50× end-to-end, entirely a function of pruning
  fraction × predicate selectivity × baseline scan cost** [MEASURED per-point,
  MODEL as a curve]: 0× on unsorted or adversarial data; 5–50× where filters
  align with clustering. The *mechanism-level* constant to import is not the
  speedup but the cost side: O(1) metadata + sort, i.e., work deletion at
  near-zero marginal read cost.
- **Cheapest falsifier.** Add 16-byte min/max metadata per 64-block segment of
  any array-scanning campaign kernel, sort on the filter key, measure. If
  deletion <2× on our workloads, the class is T1-only here too. ~½ day.

### XD2-6 — Learned cardinality estimation: the negative result that disciplines the frontier — better estimates buy 1.2–2×, robustness buys the 10×s
- **Mechanism.** Query optimizers estimate intermediate cardinalities to
  choose join orders/algorithms; machine-learned estimators (MSCN, DeepDB,
  FLAT, BayesCard) try to shrink the estimation error, thereby avoiding
  catastrophically wasted plans. Two primary measured bands: (a) the
  *disease* — Leis et al. (PVLDB 2015), JOB/TPC-H, all industrial systems:
  misestimates of **factor 1000+ are routine**, up to **10⁸ under- / 10⁴
  over-estimation**; PostgreSQL's estimates are wrong by ≥10× for **16% of
  1-join, 32% of 2-join, 52% of 3-join** intermediates; with estimated
  cardinalities, queries run **>10× slower than with true cardinalities**;
  with *true* cardinalities the cost model's own median error is only 38%.
  (b) the *learned cure* — measured end-to-end: FLAT cuts total execution
  time **47.8%** vs PostgreSQL's estimator, DeepDB 42.6%, BayesCard 36.9%,
  MSCN 28.3%; Robust-MSCN gives **1.2–2×**, and MSCN *increased* total
  time by 31% in one setting (optimization overhead). (c) the real lesson —
  Leis et al.'s *robustness* fixes (disable risky nested-loop joins; resize
  the hash table from runtime counts instead of estimates) shrank the
  worst-case gap to **<4% of queries off by >2×** — engineering against
  uncertainty, not better guessing, removed the catastrophic tail.
- **Novelty.** The campaign's "wasted work" lane has no measured entry on
  *decision-time estimate quality*. The finding is negative-shaped and
  DB-worthy: **learned estimators are a 1.2–2× lever (sometimes negative),
  not a 10× lever; the 10×-scale waste is deleted by making the runtime
  self-correcting** — adaptive structures that measure actual input sizes
  instead of trusting predictions. This is the same shape as L7 (regime
  predicates beat constant assumptions) and as C2's "the algorithm carried
  everything": spend the engineering on making the algorithm not-care, not on
  predicting.
- **Single-core judgment:** fully compliant (per-query CPU work; the training
  cost of learned models is a separate, disclosed amortization problem —
  same crossover caveat as XD2-2's compile time).
- **Honest band. ** **1.2–2× for learned estimators end-to-end [MEASURED,
  author-reported on Postgres baselines]; can be <1× when overhead exceeds
  the win [MEASURED]; the robustness alternative removes ~10× worst cases
  without a learned model [MEASURED, Leis et al.]**. Neither number is a
  general-program band: for a general single-core program, transfer only the
  principle — "replace size predictions with runtime-adaptive structures
  (rehashing, growth, backtracking) and the >10× tail collapses."
- **Cheapest falsifier.** Take any campaign kernel that sizes a structure from
  an upfront estimate (e.g., the C4 hash-join build); inject a 100–10,000×
  wrong size hint; measure (a) trusting it vs (b) runtime-resize. The
  (a)/(b) delta on a 10⁴ wrong hint is the local instance of the Leis band.
  ~½ day.

### XD2-7 — PGM-index: primary-source provenance for the DB's "learned-lookup footprint channel (83×)" — evidence upgrade, not a new finding
- **Mechanism.** A learned index (piecewise-geometric model) replaces B+-tree
  node traversals with a search over a compressed set of linear segments;
  lookup cost equals B+-tree class while the *footprint* shrinks orders of
  magnitude, so the resident fraction (and hence the L7 miss-throughput
  regime) changes.
- **Evidence (upgrades FINDINGS_MAP's WEAK 83× line to primary-source).**
  Ferragina & Vinciguerra (SIGMOD 2020 / PVLDB 13): static PGM **matches
  cache-optimized B+-tree lookup time with up to 83× less space**; the
  fully-dynamic variant improves B+-tree query+update time by **up to 71%**
  (i.e., ~1.7×) at **1140× less space**. [MEASURED, peer-reviewed]
- **Novelty.** Confirms the DB's existing entry's number and *bounds its
  shape*: the win is footprint-driven (cache), the time win alone is ≤1.7×.
  Consistent with the DB's learned-lookup channel being an *indirect*
  (cache-mediated) lever. No new mechanism claimed.
- **Single-core judgment:** fully compliant. **Band:** ≤1.7× time [MEASURED];
  83–1140× space [MEASURED]. **Falsifier:** none needed beyond the paper's
  open implementation; run it against a tuned B-tree on our silicon if the
  footprint channel is ever promoted.

---

## 2. Transferable patterns for general single-core programs

| # | Pattern (DB-internals provenance) | Maps to campaign finding | Transfer delta |
|---|---|---|---|
| T1 | **Batch to cache size, not to max size; delete dispatch, not just latency** (XD2-1, vector-size sweep 128–8K, cliff beyond cache) | C3 batch×residency law; batch lever | The compute-dispatch twin of the campaign's latency batch lever; different ceiling, different measurement; shipped industry-wide for 20 years |
| T2 | **Specialize past batching: straight-line compiled code is 2–4× over batched interpretation** (XD2-2, HyPer vs VectorWise, ≤10× fewer cache misses) | CD-EDGE / T3 pipeline lane | Prices the gap between batched and specialized execution from above; has an unpriced compile-time crossover for short-lived programs |
| T3 | **Compress the key representation to shrink chase height** (XD2-3, ART dense 188 vs sparse 352 cycles, 2× vs same-order tree) | X2 representation switch; D3M2-5 chase lane | Counter-level attribution (branches + misses) for representation switches on pointer-rich structures |
| T4 | **Schedule amortized reorganization work; it has a tail cost and a cache-warming credit** (XD2-4, 2–15× tail, 26–81% lookup warming) | rt-c5 CSR-conversion non-amortization; C2 | New DB pattern: deferred-reorg scheduling as a lever class with a 1:1 WA→throughput exchange rate |
| T5 | **O(1)-metadata work deletion gated on clustering** (XD2-5, zone maps) | Law-3 (C2/C4); X2 | Adds the storage-time half of work deletion: sort once, delete scans forever; 0–50× band keyed to clustering |
| T6 | **Estimates are not engines: runtime-adaptive robustness beats better prediction** (XD2-6, 1.2–2× learned vs <4%-off-by-2× robust) | L7 regime law; "algorithm carried everything" (C2) | Negative result: caps learned-estimation as a minor lever; the >10× tail is deleted by self-correcting structures |
| T7 | **Footprint-first indexes: equal time at 83–1140× less space** (XD2-7, PGM) | Learned-lookup footprint channel (WEAK→primary-sourced) | Evidence upgrade only |

**Honest synthesis.** The database-internals record agrees with the
campaign's central structure and adds no mechanism that threatens it: the
measured 10×+ wins in this domain came from **work deletion (zone maps,
unnesting), representation switches (ART, compressed execution), and
dispatch-overhead deletion (vectorization/compilation)** — exactly the
campaign's Law-3 / X2 / batch-and-specialize families — while learned
estimation, the field's headline "smart" lever, measured out at 1.2–2× with
negative cases. The one genuinely new pattern for the DB is **T4: amortized
reorganization scheduling** (defer, budget, interleave — with a measured
cache-warming credit), which our own rt-c5 episode suggests is live on
campaign workloads and costs ½ day to test.

---

## 3. TOP-3 (for the 10×-single-core question)

1. **XD2-1 — Vectorized in-cache execution.** The richest measurement in this
   lane: 49→2.2 cycles/tuple, 90% interpretation overhead, and the 128–8K
   vector-size sweep that independently reproduces the campaign's C3
   batch×residency law in 2005. Transferable as the *compute* batch lever
   with an honest 2–100× band and a 1-day falsifier on an interpreter loop.
2. **XD2-6 — Cardinality-estimation robustness (negative result).** The most
   decision-relevant finding: learned estimators buy 1.2–2× (sometimes
   negative); >10× catastrophic waste is deleted by runtime-adaptive
   structures instead. Directly caps a family of "smart estimation" ideas
   before they enter the portfolio, and hands us a ½-day falsifier (wrong-size
   hint injection) that would give the campaign its own measured instance.
3. **XD2-4 — LSM compaction scheduling.** The only new *lever class* in this
   report: amortized reorganization work has a schedulable tail cost (2–15×)
   and a measured cache-warming credit (26–81% faster subsequent lookups);
   Spooky's ≈2.5× WA cut translating 1:1 to throughput prices the exchange
   rate. Our own rt-c5 CSR-conversion result is the open instance — cheapest
   to test on existing harness.

(Ranked 4th–7th: XD2-3 ART's dense/sparse cycle split as a representation
constant; XD2-5 zone maps as near-zero-cost work deletion gated on
clustering; XD2-2 HyPer's 2–4× specialization gap; XD2-7 evidence upgrade.)

---

## 4. Dropped / unverified threads (stated, per rules)

- **BLU's "10–50×"**: verified from the primary abstract, but it is a
  *composite* (column store + compression + zone maps + late materialization
  + parallelism); I did **not** log it as a zone-map-alone band — the honest
  zone-map-alone points used are the third-party Parquet measurements
  (73.6%/75% reductions) plus the 0% adversarial cases.
- **Exadata "820 MBps I/O saved" / "59.4 GB avoided" blog anecdotes**
  (Richard Foote's blog, AWR reports): secondhand, unreproducible from
  snippets, no controlled baseline. **Dropped.**
- **"HyPer is 2× faster than vectorized" as a universal claim**: kept only as
  the measured 2–4× band on TPC-CH warm with one query's VectorWise crash
  (Q2) disclosed — the general claim "compiled beats vectorized everywhere"
  is [SPECULATIVE] beyond this band and not exported.
- **VectorWise "up to 31% transaction-processing speedup in live systems"**
  (from a search snippet): could not trace to a controlled condition.
  **Dropped.**
- **Spooky's absolute throughput figures**: the paper reports them only to
  three significant figures against a device-dependent SSD baseline; I
  logged the relative WA→throughput translation, not the absolutes.
- **Dostoevsky's specific WA/tail numbers**: my fetch of the primary PDF
  failed (VLDB served HTML); I used Sarkar's and Spooky's primary-measured
  numbers instead and did not quote Dostoevsky from memory. Disclosed as an
  unverified gap, not a dropped claim.
