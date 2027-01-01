# d7-data (worker 3/6) — Hash-table design space 2020–2025: Robin Hood lineage, SIMD probing in production engines, perfect hashing, prefetch-distance tuning

**Phase 6 division worker report (worker d7-data3).**
**Date:** 2027-01-01.

**What I read before searching (deconfliction inputs, in order):**
`AGENTS.md`, `FINDINGS_MAP.md`, `phase4/NOVELTY_DB.md` (full),
`phase5/NOVELTY_DB.md` (full 2,423 lines, including the complete f7a
data-structures section D1–D10), `phase6/NOVELTY_DB.md` (the merged wave-1 DB,
incl. Division 7 / d7-data1's five entries), and both sibling reports in full:
`phase6/d7-data1.md` (hashing beyond Swiss/F14: unchained dense-key, MultiTable,
tiny pointers, funnel/elastic, rapidhash) and `phase6/d7-data2.md` (learned
indexes/succinct filters/interpolation search/FSST/adaptive-BST negative).

**Method:** 13 web searches (11 returned results; 1 HTTP-429 rate-limit burst of
2 handled by a 45 s backoff + single-query retries per rule 4 — no hammering).
Citation chase was both-directional where the thread was live (Vec-HT ←→ F14
authorship; DuckDB Linear-Chained → CIDR'25 paper; SicHash → MPHF survey →
PHOBIC/ShockHash). All venue/year strings checked against publisher or arXiv
pages surfaced this session. No git; this file is the only output.

---

## 0. Deconfliction — what I checked and did NOT re-log

Verified already catalogued (therefore **not** staged as new here):

- **Metadata-first SIMD hash tables (SwissTable/F14/VF14/hashbrown)** + the
  2025 theory anchor (Nicaud & Rotondo, arXiv:2610.02385: cache-locality
  dominates, quadratic ≈ random probing measured) — phase5 f7a-D1.
- **Iceberg / IcebergHT** (stabilizing hash, 4-lane fingerprint buckets;
  SEA'22/JEA'23/SIGMOD'23) — phase5 f7a-D2.
- **Unchained dense-key hash tables** (Birler et al., DaMoN 2024; 2× avg vs
  open addressing, ≤20× vs chaining under skew) — phase6 d7-data1 D1 /
  phase6 NOVELTY_DB D7D-1.
- **MultiTable** (arXiv:2609.39233; 2.1× vs hashbrown, load to 1.0) — d7-data1
  D2. **Tiny Pointer hash tables** (arXiv:2607.28892) — d7-data1 D3.
  **Funnel/elastic hashing** (arXiv:2501.02305) — d7-data1 D4.
  **rapidhash** — d7-data1 D5.
- **AMAC / vectorized hash joins / DuckDB probing** (Polychroniou SIGMOD'15,
  PVLDB'23; AMAC SIGMOD'18) — phase3 algorithm lane; the f7a deconfliction
  notes DuckDB/AMAC probing explicitly.
- **Interpolation search on sorted arrays (SIP/TIP, SIGMOD 2019)** and
  **SuRF/Proteus range filters** — d7-data2 E3/E1 (my "interpolation-friendly"
  lane cross-references these; nothing re-logged).
- **ρ-cycle trap, saturation-cancellation law, layout-unlocks-SIMD (5.46×),
  batch decoupling 14.8× @ ~110 ns/hop, Chilimbi layout-beats-prefetch rule** —
  phase4 D7/D8, phase5 D10; used below as constraints only.
- **Learned lookup** — killed (phase3); PGM-class residual owned by phase4 D5.

Everything below is **new relative to all four DBs**. The lanes that were
genuinely unscouted: (a) the *measured Robin Hood vs linear/quadratic* design
space and its modern verdict, (b) DuckDB's actual production probe path
(salt/branch-free/Linear-Chained — the phase-3 note says "AMAC/DuckDB probing"
but no design internals were ever logged), (c) IMV and Vec-HT (the two papers
that *compose* SIMD probing with prefetching on the probe path — directly
relevant to the campaign's 5.46× composition question), (d) Chen/Ailamaki's
prefetch-distance work as the historical anchor the batch law rediscovered,
(e) the 2024–25 production prefetch-distance engineering (DuckDB/ClickHouse),
(f) perfect hashing in query engines (DuckDB perfect-hash aggregation + the
2021–24 MPHF wave).

---

## 1. Headline answer: measured SOTA for a 32 MB single-thread hash join, and does anything beat 5.46×?

**The campaign's 5.46× (layout-unlocks-SIMD composition, phase4 D7) survives as
the measured one-core composition-level claim; nothing in this sweep beats it
as a *composition*, but three findings sharpen the 32 MB regime specifically:**

1. **32 MB is above the M3 P-core L2 (16 MB) but inside the system cache —
   the regime is exactly where probe prefetching is worth its full latency
   (Chen/Ailamaki measured up to 4.04× on the join phase when the table misses
   cache) and exactly where the saturation law binds:** metadata-first SIMD
   probing and batched dependent probing both attack the same miss-latency
   bottleneck, so per the campaign's own measured law (batch×SIMD-after-layout
   = 0.96×) they must be booked as **max(), not product**. The one paper that
   claims their *composition* wins is IMV (PVLDB'20, D3-3 below) — a direct
   red-team target for the saturation law, and the single most valuable
   falsification target this sweep found.
2. **The measured per-design ceiling at 32 MB is ~2× on the probe segment no
   matter which "winner" you pick** (Swiss-class ~2×; unchained ~2×;
   MultiTable ~2.1×; SIMD probing >2× over scalar in SimdHT-Bench) — every
   modern measured design converges on "one metadata cache line + one value
   cache line per probe," and once you are at that floor, only *latency
   hiding* (batch/prefetch, D3-4/D3-6) or *miss avoidance* (radix
   partitioning — catalogued blocking; DuckDB's radix-partitioned overflow,
   D3-2) moves the number. This is the campaign's structure, independently
   rediscovered by six years of table design.
3. **The one unpriced lever left at 32 MB is production prefetch-distance
   tuning:** DuckDB prefetches upcoming probe buckets **64 rows ahead**
   (measured TPC-H SF100 Q09 3.11 s → 2.92 s on an 8-thread run — the
   *single-thread* share of that gain is unmeasured; D3-6 flags it), and
   ClickHouse added adaptive look-ahead prefetch with a **table >4×L2
   enablement threshold** (D3-6). Neither is measured single-thread at 32 MB —
   that measurement is the cheapest decisive experiment in this report.

**Verdict on beating 5.46×:** at 32 MB the honest composed expectation is
5.46×-equivalent probe-segment performance maintained (not improved) plus the
footprint→residency channel from space-efficient tables; the only candidate
mechanism that could push *past* it — SIMD-probe × batched-probe superadditivity
claimed by IMV/Vec-HT — contradicts (or stress-tests) the measured saturation
law and must be re-measured, not believed. [MODEL from MEASURED parts]

---

## 2. The entries

### D3-1 — The Robin Hood verdict: measured loser at working loads, and its one surviving property is interpolation-friendliness

- **Evidence class:** [MEASURED] (two independent third-party measurement
  studies + theory anchor). 
- **Mechanism & evidence.** Robin Hood hashing (Celis 1986) equalizes probe
  distances by displacement-stealing on insert. The measured head-to-heads:
  (a) **Richter, Götz, Heyder, "A Seven-Dimensional Analysis of Hashing
  Methods and its Implications on Query Processing," PVLDB 9(3), 2015/16**
  (CMU 15-721 course mirror: richter-vldb2015.pdf): across hash functions ×
  load factors × table sizes × access patterns, linear probing with a good
  hash is the best all-round design at practical load factors; Robin Hood's
  documented advantage is *variance bound* (predictability, worst-case), not
  mean throughput. (b) **Nicaud & Rotondo 2025** (already catalogued f7a-D1)
  measured quadratic probing ≈ random probing and retired collision-count
  optimization as the metric. (c) A 2024 DiVA master thesis ("Time evaluation
  of lookups with Robin Hood Hashing and Linear Probing," diva2:1739869)
  re-measured on modern hardware: Robin Hood beats linear probing only at
  **load ≥ ~90% and mostly on unsuccessful (negative) lookups**.
- **Novelty vs the DBs.** No DB entry mentions Robin Hood at all — the design
  space's most-cited pre-Swiss alternative was never priced, and this verdict
  (a measured *negative*) is what prevents a future worker from "discovering"
  RH as a lever. It also retro-explains *why* the industry converged on
  Swiss: Swiss keeps linear probing's cache behavior and adds SIMD metadata —
  it is strictly the layout-law answer, not a probe-order innovation.
- **The surviving property (the actual staged finding):** Robin Hood with
  linear probing stores keys in non-decreasing order of their home hash —
  the table is a **natural sort**. Consequences, each interpolation-friendly:
  (1) interpolation probing over the *hash-ordered* array is possible
  (composes with SIP/TIP, d7-data2 E3, at zero extra space); (2) ordered scans
  in hash order are sequential; (3) sorted-by-home layout makes probe-side
  value gathering cluster — a layout channel Swiss-class tables deliberately
  gave up (they keep hash order only in the metadata byte, not the keys).
  Practitioner record: Skarupke ("I Wrote the Fastest Hashtable,"
  probablydance.com 2017) and Infognition's RH analysis (2014) document the
  sorted property; Khuong (pvk.ca 2013/2019) documents RH's probabilistic
  worst-case bounds. [ACADEMIC + MEASURED, practitioner-grade]
- **Single-core applicability.** Fully — all of it is one-thread probe
  economics; nothing hides a second processor.
- **Potential gain (honest band).** As a table design: **1.0×** (≤1.05× vs
  tuned linear probing at load <0.9; the RH swap is a dead lever). The
  interpolation-on-hash-order residue: **1.1–1.3× on the probe segment**
  [SPECULATIVE — no direct measurement of interpolation probing over RH
  tables on modern silicon was found; SIP/TIP's 1.2–2× is on *sorted
  columns*, not RH tables].
- **Implementation cost.** Low (RH table ≈ 100 lines; interpolation probe adds
  ~20).
- **Cheapest falsification experiment (1 day).** E2f hash-join harness, load
  sweep 0.5→0.95, clean permutation keys: {linear probing, RH, RH+interpolation
  probe}; kill RH outright if <1.05× at load 0.7 (expected kill); kill the
  interpolation residue if <1.05× at load 0.9. ρ-trap protocol applies.

### D3-2 — DuckDB's production probe path, 2019–2025: salt-fingerprints, branch-free probing, Linear-Chained tables — the metadata-first class validated by an engine's changelog

- **Evidence class:** [MEASURED, production] (source-verified PRs, docs, CIDR
  paper).
- **Mechanism.** DuckDB's composite hash table (LinearProbe HT for the
  collision-free case; salt = upper hash bits stored in the 64-bit entry;
  salt checked before any key comparison) plus **RowMatcher** SIMD key
  comparison on salt matches, **branch-free probing** (merged 2025, PR
  #28081), and since **v1.1.0 (2024) the Linear-Chained Hash Table** (Groß,
  ten Wolde, Boncz, "Adaptive Factorization Using Linear-Chained Hash
  Tables," CIDR 2025, vldb.org/cidrdb/papers/2025/p21-gro.pdf): a collision
  bit in the salt marks build-phase collisions; chains are stored contiguously
  so duplicate keys emit chain pointers instead of re-probing, enabling
  runtime-switched factorized / worst-case-optimal join processing.
- **Novelty vs the DBs.** The phase-3 lane logged "AMAC/DuckDB probing" as a
  citation without a single design detail. The staged content: DuckDB's probe
  path is the *working proof* of the metadata-first class under production
  constraints — 8-bit fingerprints (salt), SIMD key matching (RowMatcher),
  branch elimination, and a chain structure chosen for duplicate robustness
  rather than raw hit throughput. The CIDR'25 paper's measured context:
  DuckDB's binary join beats Umbra's WCOJ in all their tests; single-threaded
  vs multi-threaded speedup gap shows parts of the factorized path are not
  parallelized — i.e., the *single-thread probe path is where the operator
  spends its time*.
- **Single-core applicability.** Fully — every named mechanism is a
  one-thread probe-path change; DuckDB's parallelism is orthogonal (morsels).
- **Potential gain (honest band).** Not a new lever — an *anchor*: it bounds
  what a production engine achieves on a 32 MB join and validates the
  catalogued Swiss-class ~2× lookup band in production conditions. The
  Linear-Chained duplicate-chain emission is the one portable mechanism for
  duplicate-heavy join segments (unpriced; band unknown, ≤ the unchained
  table's 2× [SIMULATED]).
- **Implementation cost.** Medium (chain emission changes the emit path, not
  the probe primitive).
- **Cheapest falsification experiment (1–2 days).** In the E2f harness, add a
  duplicate-heavy arm (key multiplicity sweep 1→64) and compare the campaign's
  flat table vs a salt+collision-bit linear-chained variant; predicted ≥1.3×
  at multiplicity ≥8; kill if the flat table matches it (then the mechanism is
  absorbed by the catalogued unchained table, max() rule).

### D3-3 — IMV (Interleaved Multi-Vectorizing, PVLDB 13(1) 2020): the measured claim that SIMD probing + prefetch *compose* — the saturation law's strongest external stress test

- **Evidence class:** [MEASURED, author-reported, in-paper; single-source] —
  red-team flag.
- **Mechanism.** Fang, Zheng, Weng, "Interleaved Multi-Vectorizing," PVLDB
  13(1) p226 (2019/2020). IMV reorganizes the SIMD hash-join probe so that
  vector lanes alternate between *probing* and *prefetch issue* across a
  batch: instead of prefetch-then-SIMD (two phases, the shape the campaign
  measured as ≤1.0× when composed), the prefetches are interleaved inside the
  vectorized loop so each lane's miss latency is hidden by the other lanes'
  compute. Claimed to outperform AMAC on probe throughput for large tables
  (the search synthesis puts AMAC's own band at up to ~2× on large tables and
  IMV-class prefetch gains ~1.19× in the compared setting — exact table sizes
  and factors need the PDF pull; flagged honestly: I could not extract the
  paper's full table from search alone).
- **Novelty vs the DBs.** AMAC is catalogued (phase3); IMV is not. It is the
  only post-AMAC design that directly claims to beat AMAC on the probe path
  *without* a compiler transformation — a pure loop-organization change.
- **Single-core applicability.** Fully — SIMD lanes on one core; no second
  processor anywhere.
- **Potential gain (honest band).** On the campaign's 32 MB regime:
  **1.1–1.5× over batch-16/AMAC-style probing [SPECULATIVE band from the
  1.19×-class in-paper numbers + the latency-scaled batch law]; the honest
  alternative outcome is 1.0× (saturation law wins) — this is a coin the
  experiment below flips.**
- **Implementation cost.** Low — a loop reorganization of the existing E2f
  batched probe (~1 day of restructuring).
- **Cheapest falsification experiment (2 days).** E2f harness at the 32 MB
  table point (true L3-resident/DRAM-bound), Sattolo-safe keys: {scalar,
  batch-16, batch-16+SIMD-metadata, IMV-style interleaved}. Predictions to
  discriminate: (i) if IMV ≈ batch-16 → saturation law confirmed, entry
  becomes a negative-result anchor; (ii) if IMV > 1.1× over batch-16 → the
  saturation law has a *measured* exception at 32 MB and the composition math
  needs an amendment. Either outcome is a win for the campaign. **This is the
  highest-value falsifier in this report.**

### D3-4 — Vec-HT (ECOOP 2023): batch-lookup hash tables measured end-to-end, from the F14 author

- **Evidence class:** [MEASURED, in-paper; venue-reviewed].
- **Mechanism.** Shahrokhi & Shaikhha, "An Efficient Vectorized Hash Table for
  Batch Computations," ECOOP 2023 (LIPIcs vol. 263, art. 27; edin-dal/vecht on
  GitHub). Batch API (groups of keys, not per-key): a prefetch loop issues
  all bucket fetches for the batch first, then a vertical-vectorization loop
  resolves; both standard and *group* prefetching placements evaluated
  (prefetch commands at the head of the vertical loop). Same author lineage as
  F14/VF14 (Meta's metadata-first tables) — this is the *batch-lookup*
  completion of that design space.
- **Novelty vs the DBs.** The campaign catalogued per-probe batch (AMAC) and
  the metadata-first table; Vec-HT is the measured **batch-API × SIMD ×
  prefetch three-way on one table** — the exact combination shape the
  campaign's C5 portfolio composes, measured by someone else, reviewed at
  ECOOP. Not in any phase DB.
- **Single-core applicability.** The batch-lookup and prefetch/SIMD mechanisms
  are single-core; the paper also reports parallel results, which must be
  stripped (flag: cite only the single-thread columns; parallel numbers are
  out-of-scope by construction).
- **Potential gain (honest band).** Relative ordering evidence rather than a
  portable multiplier: it establishes that on modern CPUs the batched lookup
  beats per-key lookup mainly through prefetch headroom — consistent with the
  campaign's batch law; expected contribution to the 32 MB join once
  re-measured: the **max() branch** of the probe-segment lever (no new
  multiplicative term unless D3-3's coin flips in its favor).
- **Implementation cost.** Low-medium (open source; C++ templates).
- **Cheapest falsification experiment (2 days).** Port vecht's batch-lookup
  loop into the E2f harness at 1/16/32 MB tables, single-thread, vs the
  campaign's batch-16; kill (as a new entry) if vecht ≤ batch-16 within noise
  — then it is a replication data point, not a technique.

### D3-5 — Chen/Ailamaki/Gibbons/Mowry (ICDE 2004 / TODS 2007): the prefetch-distance-tuning ancestor — the campaign's batch law was independently discovered 20 years ago and measured at up to 4.04×

- **Evidence class:** [MEASURED, peer-reviewed, in-paper tables].
- **Mechanism.** "Improving Hash Join Performance through Prefetching"
  (TODS 32(3), 2007; cs.cmu.edu/~chensm/papers/hashjoin_tods_preliminary.pdf):
  cache misses exceed **80% of user time** in standard hash joins; two
  schemes — **group prefetching** (fixed look-ahead distance d: probe d
  buckets ahead) and **software-pipelined prefetching** (explicit pipeline
  stages with a prefetch buffer), both for build and probe. The "To Prefetch
  or Not to Prefetch" analysis gives the enabling conditions: random access
  streams without cache conflicts. Measured join-phase speedups
  **1.29–4.04×** (best schemes 3.02–4.04× over the no-prefetch join on their
  memory-resident setup), partition phase 1.37–3.49×.
- **Novelty vs the DBs.** The campaign derived the batch law from its own E2b
  measurements (11.6×/13.8×/18.2×/14.8×) and catalogued AMAC (2018) as the
  software embodiment; the 2004/2007 ancestor — which already did the
  **prefetch-distance tuning** my mission names, including the group-size =
  distance knob — was never logged. Two reasons it matters now: (a) it is
  independent *external validation* of the batch law at a different
  technology point (old Xeon, weak MLP → smaller measured band — exactly the
  "batch scales with latency" prediction); (b) its cost model ("prefetch
  buffer", stage divisions) is the ready-made design for the campaign's
  BatchedDependentLoad pass's probe-side instantiation.
- **Retro-audit note (binding per the ρ-cycle rules):** the 4.04× is a 2004
  Xeon number with a different latency regime and weaker MLP hardware — it
  must never be multiplied with campaign numbers; its role is
  direction-and-mechanism validation only. The modern re-measurement is
  D3-3's falsifier.
- **Single-core applicability.** Fully — group/pipelined prefetch is one
  thread; the paper's parallel variants are ignorable.
- **Potential gain (honest band).** 0× *new* (subsumed by the catalogued
  batch lever); value is validation + design template. If D3-3's coin flips
  against composition, this entry is the fallback proof that
  distance-tuned probing was always the right frame.
- **Implementation cost.** None (evidence anchor).
- **Cheapest falsification experiment.** None needed (citation completion);
  the mechanism is already re-measured by the campaign's own E2b/E2f runs.

### D3-6 — Production prefetch-distance tuning, 2024–25: DuckDB's 64-row bucket prefetch and ClickHouse's adaptive look-ahead with a >4×L2 gate

- **Evidence class:** [MEASURED, production engineering; magnitude flags
  below].
- **Mechanism.** (a) **DuckDB** (Kuiper et al., "Saving Private Hash Join,"
  PVLDB 18, 2025, vldb.org/pvldb/vol18/p2748-kuiper.pdf + PR #27782): the
  dense probe loop prefetches upcoming probe buckets **64 rows ahead**,
  overlapping the random bucket fetches with the current row's work; measured
  on TPC-H SF100 Q09: **3.11 s → 2.92 s (−6.2%) on an 8-thread c7a run** —
  the single-thread share is *not* isolated (flag; the mechanism is
  thread-independent, the measurement is not single-thread-clean).
  (b) **ClickHouse** (PR #102444, 2024): adaptive software prefetch for the
  hash-join probe — a helper picks the look-ahead distance and prefetching is
  enabled only when the table is large enough (documented gate: **>4× L2**);
  below the gate the hardware prefetcher/branch prediction regime makes
  software prefetch noise. This is exactly the campaign's batch law ("batch
  scales with latency; measure after each composition step") expressed as a
  production enablement threshold.
- **Novelty vs the DBs.** No DB entry contains any production prefetch-distance
  engineering for probing; the campaign's 32 MB question is answered in
  production by a rule of thumb (4×L2 ≈ 64 MB on server parts; 32 MB sits
  *under* the ClickHouse gate on most parts — directly relevant).
- **Single-core applicability.** Fully — one thread's prefetch instructions.
- **Potential gain (honest band).** At 32 MB on M3-class silicon: **0–15% on
  the probe segment** [SPECULATIVE, bounded by the Chen 1.29× floor at the
  low end and DuckDB's −6% at the top end of credible production numbers].
  The decisive unknown is single-thread isolation — the falsifier is the
  measurement.
- **Implementation cost.** Trivial (an intrinsic in the probe loop + a
  working-set gate).
- **Cheapest falsification experiment (hours).** E2f harness, 32 MB table,
  single thread: {no prefetch, prefetch d=8, d=16, d=32, d=64} sweep with
  Sattolo-safe keys, EV-1 paired A/B. Predicted: win grows with distance up
  to ~16–32 then flattens (saturation); if the entire sweep <3%, the 32 MB
  regime is already hidden by the campaign's batch lever (max() confirmed)
  and the entry closes as an engineering note.

### D3-7 — Perfect hashing in query engines: DuckDB's perfect-hash aggregation and the 2021–24 MPHF wave — a built, thresholded engine lever the DB never priced

- **Evidence class:** [MEASURED, production + peer-reviewed construction
  literature; query-time numbers flagged as search-synthesis, see honesty
  ledger].
- **Mechanism.** Two layers. **(a) In-engine:** DuckDB's
  `PhysicalPerfectHashAggregate` / `PerfectAggregateHashTable` — when the
  optimizer knows the group-key domain is small and dense (integer keys;
  `perfect_ht_threshold`, default 2048, duckdb.org/2022/03/07/
  aggregate-hashtable + deepwiki 8.3), the key *minus its minimum* is used as
  a direct array index: no hash, no probe, no collision code — the
  layout-law endpoint (work deleted, not hidden). Same idea powers the
  2026 "faster string aggregations with dimension tables" work (duckdb.org
  blog, 2026-10-02) where a perfect-hash join against a small dimension table
  replaces string hashing. **(b) Construction side:** the minimal-perfect-
  hash wave — PTHash (Pibiri & Trani, SIGMOD 2021), SicHash ("Small Irregular
  Cuckoo Tables for Perfect Hashing," arXiv:2210.01560), ShockHash
  (arXiv:2310.14959), PHOBIC ("Perfect Hashing With Optimized Bucket Sizes
  and Interleaved Coding," ALENEX 2024, KIT), consolidated in "Modern Minimal
  Perfect Hashing: A Survey" (arXiv:2506.06536, 2025). Search-synthesis
  numbers: PTHash ~2.3 bits/key with tens-of-ns-class queries; SicHash ~2.4
  bits/key at similar query time and faster construction; RecSplit reaches
  1.56 bits/key at higher query cost (tree traversal). **Exact ns figures not
  verified against the primary PDFs this session — treat as ±2× and re-pull
  before any portfolio math.**
- **Novelty vs the DBs.** The DBs have MPHF nowhere (grep: no "perfect hash"
  entry in phase2–6). The mechanism class is the *degenerate* end of the
  hash-table design space my mission maps: when the key domain is known at
  build time, the probe cost collapses to one array load — the only design
  point that beats the ~2× probe-segment ceiling of Swiss-class tables
  *structurally* (it deletes the probe), but only for the aggregation /
  dimension-join segment with small dense domains.
- **Single-core applicability.** Fully — one array index per key; MPHF
  construction is offline.
- **Potential gain (honest band).** On qualifying segments (group-by with
  dense integer domains, dimension-table joins): **2–4× on the lookup segment
  [MODEL from the threshold design + production adoption; no direct single-
  core MPHF-join benchmark was found — honest gap]**; suite-level: segment-
  bounded, likely <1.2× on T2. Not applicable when keys are unpredictable
  integers of unknown domain (the campaign's W2 join).
- **Implementation cost.** Low for the aggregation path (DuckDB's is ~1k
  lines); MPHF construction libraries are drop-in (PTHash C++, RecSplit).
- **Cheapest falsification experiment (1 day).** E2f harness, add a
  dimension-table arm: 10⁶-row join with keys drawn from a known 2¹⁴ domain,
  {Swiss-style table, direct-index perfect table}; predicted ≥2× on the
  probe segment; kill if <1.2× (then the hash cost was never the bottleneck
  even in-cache — informative either way).

### D3-8 — SimdHT-Bench (2020): the cross-architecture measured confirmation that SIMD probing beats scalar probing >2×, and that horizontal ≈ vertical

- **Evidence class:** [MEASURED, peer-reviewed benchmark suite].
- **Mechanism.** SimdHT-Bench (Shankar, Lu et al.; IEEE Xplore 9042069 /
  NSF PAR 10193586) characterizes SIMD-aware hash-table designs on modern
  CPUs (including AVX-512 Sapphire Rapids-class and Graviton4-class in
  follow-ups): bucket-based SIMD compare designs (BBC) beat scalar linear
  probing **>2×** on read throughput by deleting probe branches; SIMD group
  designs achieve 1.45–2.04× on server Get throughput; **horizontal vs
  vertical SIMD lookup organization shows no measurable difference** for
  typical workloads.
- **Novelty vs the DBs.** The DB has the Swiss-class ~2× number (production)
  and the 2025 theory; SimdHT-Bench is the *independent benchmark-suite*
  replication of the class's mechanism across architectures — the
  [REPLICATED] grade the f7a-D1 entry currently lacks. One line, not a new
  technique.
- **Single-core applicability.** Fully (single-thread Get is the measured
  mode).
- **Band:** corroborates, does not add: max() inside the catalogued
  metadata-first class entry.
- **Cheapest falsification experiment.** None (replication anchor).
- **Bonus community datum (flagged, community-grade):** the cuckoo-probe-bench
  repo (KaranocaVe) measures **SIMD ≈ unrolled scalar at identical prefetch
  look-ahead, with prefetch delivering 2.03–3.47× over un-unrolled scalar** —
  i.e., at matched MLP, SIMD's probe advantage may be branch-elimination, not
  bandwidth. Community repo, not peer-reviewed; one line only. [MEASURED,
  community-grade] — and it is a third probe of the same saturation-law
  question as D3-3.

---

## 3. Honesty ledger / dropped threads

- **Exact ns-level MPHF query times** (PTHash/SicHash/PHOBIC): search
  synthesis only this session (one result string contradicted itself —
  "248 ns for construction" is clearly garbled); **numbers not banked**;
  re-pull from arXiv PDFs before portfolio use. [flagged in D3-7]
- **DuckDB 64-row prefetch single-thread share:** the only measurement found
  is an 8-thread number; recorded with that caveat, not silently promoted.
- **IMV's exact speedup table:** in-paper numbers needed; the 1.19×-class
  figure comes from search synthesis against the PVLDB PDF and is labeled
  [SPECULATIVE-band] in D3-3 rather than [MEASURED].
- **Vec-HT's headline factor:** I verified the paper's mechanism, venue, and
  open-source artifact, but not a quotable ×; deliberately no × is claimed
  above.
- **Dropped (unverifiable or out-of-scope):** any 2020–25 "Robin Hood
  renaissance" paper — the modern record resolves to the DiVA thesis +
  practitioner blogs; no peer-reviewed RH-vs-Swiss measurement exists (that
  gap itself is logged in D3-1). "Griffin MPHF," "Bipartite PHF join" — no
  primary sources found; dropped per the drop-unverifiable rule. FPGA hash
  joins (CIDR'14, 600 MT/s build) — accelerator, violates single-core purity;
  excluded. ClickHouse PR numbers beyond the enablement threshold — not yet
  merged/benchmarked at PR time; excluded.
- **Rate limits:** one 429 burst (2 queries); handled with a 45 s backoff and
  single retries; no further 429s.

---

## 4. Staged NOVELTY_DB entries (do not merge from here)

```
### D7d (data structures — hash-table design space, worker d7-data3)
- Robin Hood verdict [MEASURED, negative + residue]: linear probing beats RH at load <0.9
  (Richter PVLDB'15 7D analysis; DiVA diva2:1739869 thesis); RH survives only as the
  natural-sort/interpolation-friendly property (1.1-1.3x probe band, SPECULATIVE);
  RH-as-table-design logged as measured dead lever; falsifier 1 day.
- DuckDB production probe path [MEASURED, production]: salt-fingerprint LinearProbe +
  RowMatcher SIMD keys + branch-free probing (PR #28081) + Linear-Chained HT v1.1.0
  (CIDR'25 Groß/ten Wolde/Boncz); anchor/validate f7a-D1 class; duplicate-chain
  emission portable for multiplicity-heavy joins; falsifier 1-2 days.
- IMV interleaved multi-vectorizing [MEASURED in-paper, single-source]: SIMD-probe +
  prefetch interleaved in one loop, claims to beat AMAC on large-table probe; the
  saturation law's strongest external stress test (batch x SIMD-after-layout was
  0.96x in-house); 2-day falsifier at 32 MB is the highest-value experiment in this
  report.
- Vec-HT (ECOOP'23, LIPIcs 263, edin-dal/vecht) [MEASURED]: batch-API x SIMD x
  prefetch on one table, F14-author lineage; single-thread columns only; expected
  max() vs batch-16; 2-day port falsifier.
- Chen/Ailamaki TODS'07 prefetch distance anchor [MEASURED, peer-reviewed]: group +
  software-pipelined prefetch, join-phase 1.29-4.04x (2004 Xeon regime; never
  multiply with campaign numbers); external validation of the batch law + ready-made
  design template for BatchedDependentLoad's probe side.
- Production prefetch-distance tuning 2024-25 [MEASURED, production]: DuckDB 64-row
  bucket prefetch (-6.2% on TPC-H SF100 Q09, 8-thread — single-thread share
  unmeasured); ClickHouse adaptive look-ahead gated at table >4xL2; 32 MB sits under
  the gate on most parts; hours-cheap d-sweep falsifier at 32 MB single thread.
- Perfect hashing in query engines [MEASURED, production + ACADEMIC construction]:
  DuckDB PhysicalPerfectHashAggregate (perfect_ht_threshold=2048, key-min as array
  index — probe deleted, not hidden); MPHF wave PTHash SIGMOD'21 / SicHash
  arXiv:2210.01560 / ShockHash / PHOBIC ALENEX'24 / survey arXiv:2506.06536; 2-4x on
  qualifying dense-domain segments [MODEL]; MPHF ns figures flagged unverified.
- SimdHT-Bench (IEEE 2020) [MEASURED, REPLICATED-grade]: SIMD probing >2x over scalar
  linear probing across architectures; horizontal ≈ vertical; community datum: SIMD ≈
  unrolled scalar at matched prefetch (branch-elimination mechanism). Corroboration
  line for f7a-D1, max() inside the class.
```

**Composition note for the synthesizer:** D3-2..D3-6 and D3-8 all attack the
probe miss-latency/cache-touch bottleneck ⇒ **max() against each other, the
catalogued Swiss/F14 + Iceberg entries (f7a-D1/D2), and d7-data1's five
entries**; the space channels (MultiTable, tiny pointers — d7-data1 D2/D3) and
the *probe-deletion* channel (D3-7, dense domains only) are the only separable
second terms. The realistic portfolio addition from this lane at 32 MB:
**maintain the 5.46×-equivalent probe segment, gain footprint headroom, and
one open question (D3-3) that either amends the saturation law or closes the
SIMD×batch composition question permanently.**

---

## TOP-3 strongest findings

1. **D3-3 — IMV (PVLDB'20):** the only measured design that claims SIMD
   probing and prefetch/batch *compose* on the probe path — a direct, 2-day
   falsifiable stress test of the campaign's measured saturation law at
   exactly the 32 MB point the mission asks about. Whichever way it lands it
   is decisive: an amendment to the composition math or a replicated null.
2. **D3-7 — Perfect hashing in query engines:** a built, thresholded,
   production-proven design point (DuckDB `PhysicalPerfectHashAggregate`)
   that *deletes* the probe rather than accelerating it — the only structural
   route past the ~2× probe-segment ceiling all modern tables converge on —
   plus the 2021–24 MPHF construction wave (PTHash/SicHash/PHOBIC) the DB
   never priced. Bounded to dense-domain segments; 1-day falsifier.
3. **D3-5 + D3-6 — the prefetch-distance lineage, 2004 → 2025:** Chen et
   al.'s group/software-pipelined prefetching (measured 1.29–4.04× on the
   join phase) is the historical, independently-measured discovery of the
   campaign's batch law, and 2024–25 production engines (DuckDB 64-row
   prefetch; ClickHouse's >4×L2 adaptive gate) already run it — but nobody
   has measured it single-threaded at 32 MB. An hours-cheap d-sweep either
   books the residual gain or closes the lane as absorbed by max().

**Headline verdict repeated:** nothing found beats the campaign's 5.46×
composition as a *measured composition*; the open threat to it is IMV/Vec-HT's
SIMD×prefetch-interleaving claim (TOP-3 #1), and the open addition is
probe-deletion via perfect hashing on qualifying segments (TOP-3 #2).
