# Phase 6 — Division D7 (Data structures), Worker d7-data5 — Wave 5

- **Division:** Data structures (Division 7)
- **Worker:** d7-data5 (Phase 6, wave 5)
- **Date:** 2027-01-01
- **Mission:** the unexplored COMPRESSION × MUTATION intersection — updatable
  compressed structures (the bit-packed B-tree line with in-place update)
  measured; plus the lesson from the LSM compaction-avoidance lane
  (`d10-xdom3`) on whether **lazy layout conversion beats eager** for the
  campaign workloads; if saturated, audit the four siblings' coverage and name
  gaps.
- **Repo:** `/Users/nikolassapalidis/single-core-10x-research`. This file is the
  ONLY output; no git commands run, no other file touched.

## What I read before searching (in order)

1. `AGENTS.md` (full) — evidence rules, single-core purity rule.
2. `FINDINGS_MAP.md` (full, 101 lines).
3. `phase5/NOVELTY_DB.md` — section map of all 2,422 lines + the full f7a
   data-structures section D1–D10 (incl. **f7a-D7 FAST-class bit-packed
   B-trees** and **f7a-D8 "B-Trees Are Back"**, my mission's anchor entries) +
   keyword greps (compress, bit-pack, b-tree, lsm, succinct, delta, PFor,
   Roaring, dictionary).
4. `phase6/NOVELTY_DB.md` — full section map of all 3,046 lines (waves 1–4
   merged); full reads of every Division-7 section (D7D-1..5 wave 1, D7b-1..7
   wave 2, D7c-1..8 wave 3, D7e-1..8 wave 4), the Division-6 wave-4
   compressed-data block (D6d-1..9), the wave-4 measured-lane block (C2/C3,
   E30), and `D8-OS4-3` (the one prior mention of Teseo — allocator-side).
5. All four sibling reports **in full**: `d7-data1.md` (hashing beyond
   Swiss/F14), `d7-data2.md` (learned indexes / range filters / interpolation /
   FSST / adaptive-BST negative / CO carve-out), `d7-data3.md` (hash design
   space, IMV, prefetch-distance lineage, perfect hashing), `d7-data4.md`
   (adaptive/hot-set, Bw-Tree, hot/cold, SoA production, succinct end-to-end).
6. `phase6/d10-xdom3.md` (full) — the LSM compaction-avoidance lane
   (D10C-04 compaction planner, D10C-05 LSM-bush), per the mission's second
   clause.

**Terminology note (honesty):** the mission's "the SF-line" does not resolve to
any named structure in the literature (verified: searches for "SF-tree" return
only the unrelated SB-tree of Acta Informatica 1997 and a 2025 IEEE time-series
SB-Tree). I read it as **the staged/FAST-class bit-packed B-tree line with
in-place update** — i.e., the f7a-D7 (FAST/FAST+, CSB+) and f7a-D8
("B-Trees Are Back") family, which is exactly what the mission gloss calls it.
If the mission meant something else, this report still covers the intended
space: compression × mutation on ordered indexes.

## Method

**15 successful web searches; 3 HTTP-429 rate-limit events, each handled by a
45–60 s backoff and a single-query retry (rule 4 — no hammering).** Citation
chase both directions where live (FAST SIGMOD'10 ←→ its TODS'11 extension;
Umbra CIDR'20 ←→ the VLDB'22 MVCC follow-up; Teseo SIGMOD'21 ←→ the SIGMOD'25
"Revisiting dynamic graph storage" study that benchmarks it; dynamic r-index
arXiv'25 ←→ move-r SEA'24 ←→ dynamic grammar self-index ESA'26). Venue/year
strings checked against publisher, arXiv, ACM DL, or vendor-documentation
pages surfaced this session. No code experiments run (report-only phase); all
falsifiers are designed, not executed. Several in-paper numbers were reached
only through search synthesis of the primary PDFs — each such case is flagged
inline and in the honesty ledger; none is silently promoted.

---

## 0. Deconfliction — what I checked and did NOT re-log

Verified already catalogued (therefore **not** staged as new here):

- **FAST/FAST+ lookup results (up to ~6× lookup vs uncompressed), CSB+-tree,
  "B-Trees Are Back" adaptive node layouts** — phase5 f7a-D7/D8. My W5-1/W5-2
  entries below are the **update-side amendments** to exactly these two
  entries (their lookup side is catalogued; their mutation side is not).
- **BitWeaving / ALP / FastLanes decode line, the ~2× honest compression
  ceiling, the decode-share and ridge-law entries** — phase3
  `lane_compressed_execution.md` + phase6 D6d-1..2. Not touched.
- **FastLanes File Format, AnyBlox, dictionary-code arithmetic, USSR/OMHash,
  Velox DELTA decode, reader fast-path ledger, IAA/Membrane/Oasis boundaries**
  — phase6 D6d-3..9. Not touched. (D6d-5's dictionary-code arithmetic is the
  *query* side of dictionary encoding; my lane is the *mutation* side —
  dictionary growth/rebuild — flagged in W5-8, not staged as a separate
  technique.)
- **FSST, SuRF/Proteus, SIP/TIP, Learned Sort, adaptive-BST negative,
  cache-oblivious carve-out** — d7-data2 (D7b). Not touched.
- **Swiss/F14, Iceberg, unchained tables, MultiTable, tiny pointers, funnel
  hashing, rapidhash, Robin Hood verdict, DuckDB probe path, IMV, Vec-HT,
  Chen/Ailamaki prefetch, production prefetch tuning, perfect-hash
  aggregation + MPHF wave, SimdHT-Bench** — d7-data1/d7-data3 (D7D/D7c).
  Not touched.
- **Masstree, Bw-Tree verdict, production hot/cold split (RocksDB tiered
  compression / TWCS), HotRing/TASL overlays, split-ordered lists, SoA
  production replication, succinct-in-hot-loop shape rule, unified-bound
  closure** — d7-data4 (D7e). Not touched. Note d7-data4's D7e-3 covers
  compression *placement by temperature* in LSMs — my W5-3 covers compression
  *conversion scheduling* (lazy vs eager), a different mechanism; cross-linked.
- **LSM compaction avoidance (Dostoevsky, WiscKey, SIGMOD'25 planner),
  LSM-bush, Bε-adjacent write-path layout** — d10-xdom3 (D10C-04/05). My
  W5-4 (fractal-tree/TokuDB graveyard) is the **B-tree-side twin** of D10C-05
  and cross-links to it; W5-3's lazy-conversion taxonomy is the *layout*
  analog of D10C-04's *policy* finding; neither is re-logged there.
- **Teseo** — appears once in the corpus, in `phase6` D8-OS4-3 (d8-os4,
  allocator division): "LLAMA/Teseo/PMA measured failure modes (locality
  scatter, rebalance cost) surveyed; the honest residual for one core is the
  amortization question." My W5-6 is the **layout-conversion** angle (Teseo's
  adaptive segment conversion + the 2025 measured CSR-vs-dynamic verdict the
  allocator entry did not have), explicitly cross-linked to D8-OS4-3 and to
  D5W4-9 (the amortization predicate); the allocator-side content is not
  repeated.
- **Qd-tree, ART, Maple Tree, rank/select wave, Elias-Fano static completion,
  Chilimbi/Yotov rules, ρ-cycle trap, saturation law, layout-unlocks-SIMD,
  batch decoupling, amortization predicate (D5W4-9), crossover rule (F9A-2)** —
  phase4/5/6 as cited; used below as constraints and cross-links only.
- **Learned-index update economics ("Are Updatable Learned Indexes Ready?"
  PVLDB 2022; SIGMOD 2023 disk-resident audit)** — d7-data2 E2 covers the
  wave; my W5-5 stages only the members that wave did not have (the
  *compressed* dynamic PGM variant, the 2024–26 dynamic compressed self-index
  wave, and the SIGMOD 2026 robustness follow-up), cross-linked to E2.

**Genuinely unscouted lanes confirmed by grep before searching** (zero hits in
phase2–6 + compendiums): the *update/insert economics* of every catalogued
compressed structure; lazy-vs-eager layout conversion as a mechanism class
(Umbra, columnstore delta rowgroups/tuple movers, HANA delta merge, Bf-Tree);
the fractal-tree/Bε graveyard; dynamic compressed self-indices; the measured
CSR-vs-dynamic-graph verdict.

---

## 1. The headline answer to the mission's second clause

**Lazy layout conversion beats eager for the campaign's workloads — but only
under a threshold policy, and the measured literature says the winner is
"batch-convert on a trigger," never "convert per update" and never "never
convert."** Three independent lines converge:

1. **Dynamic graph storage, measured (W5-6):** the SIGMOD 2025 four-system
   study found static CSR beats *every* incremental structure by up to 11× on
   analytics, with the dynamic structures paying 4.1–8.9× space (Aspen
   3.3–10.8×). For query-dominated workloads (the campaign's BFS/analytics
   regime), eager batch conversion (X2's CSR rebuild) dominates all lazy
   incremental structures — the opposite of what "avoid the 59.8 ms
   conversion" would suggest. Lazy structures only win when the mutation rate
   is high relative to query rate.
2. **Production storage engines (W5-3):** every mature system (Umbra, SQL
   Server columnstore, Vertica, SAP HANA, Bf-Tree) converged on the same
   design — a write-optimized uncompressed staging structure + a cost-gated,
   batched conversion into the compressed read-optimized representation
   (Umbra at page-eviction, SQL Server at 1,048,576 rows/~5 min, HANA at a
   cost function). Nobody ships per-update conversion; nobody ships no
   conversion.
3. **The theory (W5-4/W5-5):** Bε-trees/fractal trees and buffer-delta
   variants of compressed indexes (dynamic PGM) formalize exactly this:
   buffer mutations, merge amortized — cost becomes proportional to
   *change volume per merge*, the campaign's change-proportional-recomputation
   multiplier applied to layout.

The campaign-relevant consequence is stated as W5-8 (the N\* rule): every
compressed-structure entry in the DB should carry a measured
rebuild-vs-update crossover; for the campaign's own workloads the falsifier in
W5-6 is the experiment that produces it.

---

## 2. The entries

### W5-1 — The bit-packed B-tree line's update story is *bulk rebuild*, not in-place update — and that is the finding [MEASURED, in-paper; extends f7a-D7]

- **Staged by:** d7-data5. **Label:** [MEASURED, in-paper, search-synthesis of
  the primary PDF]. **Tier:** T2 amendment to f7a-D7.
- **Mechanism.** FAST (Kim, Chhugani, Satish, Kaldewey et al. — the primary
  PDF is **SIGMOD 2010**, `kaldewey.com/pubs/FAST__SIGMOD10.pdf` **—
  correction to f7a-D7, which dates it ICDE 2010**; the TODS 2011 paper is the
  journal extension) handles updates not by in-place bit surgery but by
  **architecture-sensitive bulk rebuild**: the paper reports index trees over
  64M keys rebuilt in under 0.1 s, i.e., the update path is
  change-proportional re-materialization, and the bit-packed layout is treated
  as a *derived, rebuildable* representation. This is structurally identical
  to the campaign's X2 result (edge-list → CSR conversion) applied inside an
  index: pay conversion, then collect the 5–6× lookup win the entry already
  records.
- **Novelty vs the DBs.** f7a-D7 priced the lookup side only; the update side
  (bulk rebuild < 0.1 s / 64M keys; per-op in-place update absent) was never
  recorded. The correction (SIGMOD'10, not ICDE'10) is also new.
- **Single-core applicability.** Fully — rebuild is one thread's work; the
  paper's GPU results are out of scope and excluded.
- **Potential gain (honest band).** No new multiplier: it *prices* the
  mutation tax of the catalogued 6× lookup lever at "one bulk rebuild per
  update batch," i.e., the amortization predicate (D5W4-9) resolved to
  batch-rebuild for this family. Portfolio role: makes f7a-D7 usable in
  update-bearing scenarios instead of silently assuming in-place updates are
  free.
- **Implementation cost.** None (amendment).
- **Cheapest falsifier (half a day).** In the E2f B-tree probe, implement
  bit-packed nodes + bulk-rebuild update at batch sizes {10², 10³, 10⁴, 10⁵};
  predicted: lookup win ~2× out-of-cache (the f7a-D7 number), update
  amortization crossing per-op in-place B-tree updates somewhere between 10³
  and 10⁵ updates per rebuild. The crossover N\* is the deliverable.

### W5-2 — "Revisiting B-tree Compression" (SIGMOD 2024 + VLDB Journal 2025): the measured compression×mutation map *inside* the node — the study the f7a-D7/D8 entries were missing [MEASURED]

- **Staged by:** d7-data5. **Label:** [MEASURED, peer-reviewed, in-paper;
  exact factors not extracted this session — see honesty ledger]. **Tier:** T2
  anchor.
- **Source:** Gao, Ballijepalli, Wang, *"Revisiting B-tree Compression: An
  Experimental Study,"* **SIGMOD 2024** (PACMMOD 2(2), doi:10.1145/3654972,
  cs.purdue.edu PDF); extended as *"An Evaluation of B-tree Compression
  Techniques,"* **VLDB Journal 2025** (s00778-025-00950-8).
- **Mechanism.** A controlled experimental study of **seven widely used
  B-tree node-compression techniques** (prefix compression, column/split
  compression, dictionary/front-coding variants, etc.) measuring
  **compression ratio, search throughput, and insert (update) throughput** on
  synthetic and real datasets. Headline findings (search-synthesis of the
  primary PDF): **head+tail compression is the best all-round design** on both
  throughput and ratio (including URL-like high-similarity-prefix keys); a
  **prefix-vector representation increases throughput across all compression
  variants** — i.e., the layout detail (keeping prefixes in a scannable side
  vector) recovers the search speed that naive prefix compression costs.
- **Novelty vs the DBs.** The DBs own the *lookup* results of compressed
  node layouts (f7a-D7/D8) but contain **no measured comparison of
  compression techniques under mutation** — this is the missing map, and it
  directly serves the mission's "bit-packed B-trees with in-place update,
  measured" clause: it is exactly that measurement, done by a third party
  across seven variants.
- **Single-core applicability.** Fully — search and insert microbenchmarks on
  in-memory B-trees; the study's concurrency dimension is ignorable.
- **Potential gain (honest band).** Not a new multiplier — a **selection
  table**: for any update-bearing index segment the campaign builds, head+tail
  (+ prefix vector) is the default candidate; naive prefix compression is the
  measured anti-pattern when updates matter. Expected effect on portfolio
  math: prevents booking a compression win that mutation would erase; upside
  on string-key segments unpriced until the paper's tables are pulled.
- **Implementation cost.** Low to adopt head+Tail in a custom B-tree (~200
  lines); the study's artifact would settle selection without implementation.
- **Cheapest falsifier (1 day).** Pull the paper's per-variant
  insert-throughput table; re-plot its compression-ratio-vs-update-cost
  frontier; if no variant dominates plain uncompressed nodes at ≤2× update
  cost, the compressed-in-place-update premise of this whole lane dies and
  W5-1/W5-3 inherit the conclusion "compress only the cold tier" (which is
  what W5-3's production systems do anyway).

### W5-3 — Lazy layout conversion: the production mechanism class the DB never named (Umbra, SQL Server columnstore, Vertica, HANA, Bf-Tree) [MEASURED, production]

- **Staged by:** d7-data5. **Label:** [MEASURED, production, four independent
  systems; latency numbers vendor-documented, see ledger]. **Tier:** T2
  (storage-shaped segments), T1-adjacent for the in-memory cases.
- **Mechanism (the class).** All four systems implement the same three-stage
  lifecycle for compressed representations under mutation:
  1. **Hot tier: uncompressed, fixed-shape, write-optimized** (Umbra: newly
     inserted leaf data lives uncompressed in fixed-size leaf nodes; SQL
     Server: delta rowgroups are uncompressed B-trees; Vertica: memory-only
     WOS; HANA: delta store).
  2. **Trigger: a cost-gated threshold, never per-update** (Umbra: conversion
     to bit-packed compressed form happens lazily when the leaf leaves the
     hot buffer tier; SQL Server: at 1,048,576 rows per delta rowgroup, with
     the **tuple mover** compressing closed rowgroups on a ~5-minute cycle
     and a ≥102,400-row bulk-load bypass straight to compressed form; HANA:
     delta merge triggered by a **cost function** weighing merge cost —
     documented as roughly linear in main-store size — against memory and
     query gains; Bf-Tree: variable-size mini-pages (64–4096 B) cached over
     compressed read-optimized leaves).
  3. **Cold tier: compressed, immutable, read-optimized** (bit-packed
     variable-size pages in Umbra; VertiPaq-compressed segments in SQL
     Server; compressed ROS in Vertica; compressed main store in HANA).
  The design constant every system converged on: **conversion is batched,
  triggered by a cost model, and never performed inline with the mutating
  path** — the storage-engine instantiation of the campaign's amortization
  predicate (D5W4-9) and the direct answer to "does lazy beat eager."
- **Novelty vs the DBs.** d7-data4's D7e-3 covers compression *placement by
  temperature* (which level gets compressed) in LSMs; d10-xdom3's D10C-04/05
  cover compaction *policy* and write-path layout. **The conversion-scheduling
  mechanism itself — uncompressed-hot → compressed-cold with a cost-gated
  batched mover — appears nowhere** in phase2–6 or the compendiums, despite
  being the single most-deployed compression×mutation mechanism in production
  databases (SQL Server since 2012, Vertica since ~2005).
- **Sources:** Neumann & Freitag, *"Umbra: A Disk-Based System with In-Memory
  Performance,"* CIDR 2020 (db.in.tum.de/~freitag/papers/p29-neumann-cidr20.pdf);
  Microsoft Learn columnstore architecture docs (delta store / tuple mover /
  1,048,576-row and 102,400-row thresholds); Vertica WOS/ROS architecture
  documentation; SAP Help Portal delta-merge documentation. **Bf-Tree** (Hao,
  Chandramouli et al., PVLDB 17, 2024, vldb.org/pvldb/vol17/p3442-hao.pdf) is
  the modern research synthesis of the same pattern for range indexes;
  its reported 2.5× scan win vs RocksDB is baseline-embedded and NOT banked.
- **Single-core applicability.** The mechanism is a serial pipeline on one
  core. **Purity flag (same class as D10C-02):** SQL Server's tuple mover and
  Vertica's mover are background threads in production; in single-core
  accounting their cost is paid serially from the same core — which is
  precisely why the cost-gated threshold matters (it is the same
  "invisible second consumer" structure D10C-04 found for compaction, here
  applied to layout conversion rather than merge policy).
- **Potential gain (honest band).** On the campaign's T1/T2 in-memory
  kernels: the *design* transfers as "keep the mutation tail uncompressed,
  batch-convert at threshold" — expected effect is protecting the catalogued
  compressed-execution wins (the ~2× band) from being erased by per-update
  conversion costs, rather than adding a new multiplier. On storage-shaped
  segments: large, but outside the single-core CPU envelope (same caveat as
  D7e-3). Band: **protective, 1.0–1.2× vs a naive always-compressed or
  always-uncompressed design under mixed read/write [MODEL]**; the decisive
  number is the measured threshold, which is W5-6's falsifier output.
- **Implementation cost.** Low for the campaign's kernels (a delta tail +
  threshold-merge is ~150 lines on top of the existing CSR/array structures).
- **Cheapest falsifier (1 day).** In the E2f KV/BFS harness: three arms —
  (a) always-uncompressed, (b) eager re-encode per update batch, (c) delta
  tail + threshold re-encode, threshold swept over 2 orders of magnitude.
  Predicted: (c) dominates at every mixed workload; (b) collapses as the
  threshold → 1. If (a) beats (c) everywhere, the compressed representation
  was never paying for itself under mutation and the whole lane closes as
  "compress only at rest."

### W5-4 — The fractal-tree/Bε graveyard: mutation amortization measured, patented, and abandoned [MEASURED vendor + THEOREM core; graveyard]

- **Staged by:** d7-data5. **Label:** [MEASURED, vendor claims + third-party
  adoption record; asymptotic claim THEOREM-level (Bender et al.); no clean
  peer-reviewed × found — see ledger]. **Tier:** graveyard entry (prevents
  rediscovery; names the one live residue).
- **Mechanism.** The Bε-tree (Bender et al.) generalizes the B-tree by
  buffering up to ε·B messages per node and flushing them in batches: updates
  become O(log_{1/ε} N) amortized instead of O(log N) page writes — **the
  formal statement that mutation cost can be made change-proportional inside
  an ordered index**, the B-tree-side twin of LSM-bush (D10C-05, which is the
  LSM-side continuum of the same trade). TokuDB/TokuMX commercialized it as
  "fractal tree indexes" with claimed orders-of-magnitude insert wins over
  InnoDB-class B-trees, especially beyond memory; reads pay a small
  message-collection overhead.
- **The graveyard record.** Tokutek acquired by Percona (2015); patents on
  the fractal-tree mechanism restricted its use to Percona products; Percona
  **deprecated and removed TokuDB in Percona Server 8.0.28 (May 2022)**;
  MariaDB dropped it at 10.5 (2020). Death causes per the record: patent
  enclosure, maintenance burden, and the NVMe/DRAM-scale era eroding the
  write-amplification niche — the same "concurrency mechanism whose win
  evaporates at one core on modern hardware" audit pattern as D7e-2 (Bw-Tree).
- **The live residue for this campaign.** The *mechanism* (message buffering
  = change-proportional mutation) is sound and is exactly what W5-3's
  production systems re-derived without the patent encumbrance (delta
  rowgroups ≈ a one-level Bε buffer). The single-core lesson: **one level of
  buffering captures most of the amortization; the deep fractal hierarchy was
  where the complexity and the patents lived.** This bounds any future
  proposal: a one-level delta buffer is the right complexity point for
  campaign kernels (matching W5-3's falsifier design).
- **Novelty vs the DBs.** "Fractal tree," "TokuDB," "Bε-tree" appear nowhere
  in phase2–6 or the compendiums (grep-verified); D10C-05 covers LSM-bush
  only, with no B-tree-side entry and no graveyard record.
- **Single-core applicability.** Fully — the mechanism is serial; TokuDB's
  claimed wins are write-path and I/O-flavored, so **no × is banked**.
- **Potential gain.** 0× banked. Value: graveyard guardrail + the one-level
  design rule + the formal link between D10C-05's LSM continuum and ordered
  indexes.
- **Implementation cost.** N/A (do not implement beyond W5-3's one-level
  falsifier).
- **Cheapest falsifier (½ day, rides W5-3's rig).** Add a second buffer level
  to the W5-3 delta-tail arm; if two levels do not beat one level by ≥10% at
  any threshold on the campaign's workloads, the one-level rule is confirmed
  and the fractal hierarchy is priced as dead complexity for single-core use.

### W5-5 — Dynamic compressed self-indices became practical in 2024–26: mutation directly on compressed representations [ACADEMIC, in-paper measured; niche]

- **Staged by:** d7-data5. **Label:** [ACADEMIC (asymptotics) + MEASURED
  in-paper (implementation studies); all search-synthesis of primary PDFs;
  single-source each]. **Tier:** T3/niche (highly repetitive data only).
- **Mechanism (the wave).** Four independent results, none in any DB:
  1. **Dynamic PGM-index** (Ferragina & Vinciguerra, PVLDB 13(8), 2020): the
     compressed learned index made fully dynamic via **delta buffers +
     periodic merge** — author-reported up to **71% faster** query/update vs
     B+-tree at up to **1140× less space** [ACADEMIC, author-reported];
     independent evaluations note delta-buffer lookups pay a multi-structure
     search tax [MEASURED, third-party].
  2. **Dynamic r-index** (arXiv:2504.19482, 2025): the RLBWT self-index made
     updatable in O((m + L_max) log n) per operation — practical for
     repetitive texts; reported update times ~0.8–0.9 s on enwiki/chr19-scale
     inputs [MEASURED in-paper; scale context not independently verified].
  3. **move-r** (Bertram et al., SEA 2024, LIPIcs 301): the r-index
     re-engineered for cache efficiency — the *static* compressed self-index
     getting the FAST-style layout treatment [MEASURED, in-paper].
  4. **Dynamic grammar-compressed self-index in δ-optimal space** (ESA 2026,
     LIPIcs 388): grammar-compressed self-index with insertions/deletions,
     scaling with repetitiveness δ; reported competitive with the static
     r-index on queries while supporting updates [ACADEMIC, in-paper].
  Plus: **Dynamic Elias-Fano** (Pibiri & Venturini, CPM 2017, LIPIcs 78) —
  the monotone-sequence decoder the campaign already owns (f7a-D4) made
  dynamic at O(log log u) amortized via buffered chunks [THEOREM +
  implementation]. And the boundary: **"Understanding Robustness Issues of
  Updatable Learned Indexes"** (Xie et al., SIGMOD 2026) extends d7-data2's
  E2 negative wave to the newest systems.
- **Novelty vs the DBs.** d7-data2's E2 covered the *updatable learned index*
  evaluation wave (ALEX/LIPP/PGM-delta) and d7-data4's D7e-7 covered *static*
  r-index alignment. Neither recorded that **the compressed self-index class
  itself became updatable in 2024–26**, nor the dynamic-EF completion of
  f7a-D4. This entry is that gap, cross-linked to both.
- **Single-core applicability.** Fully — all are serial data-structure
  operations; construction parallelism in some papers is ignorable.
- **Potential gain (honest band).** Narrow: highly repetitive sequences
  (pangenomes, versioned text, monotone ID streams) where the alternative is
  rebuild-per-update. Band **1.5–3× vs rebuild-per-update on
  update-heavy-repetitive segments [MODEL from the in-paper update costs]**;
  ~1.0× elsewhere. The campaign's own workloads (permutation keys, graphs)
  are not repetitive-text-shaped — **no portfolio credit claimed**.
- **Implementation cost.** High (research-grade C++); the move-r artifact is
  the most usable.
- **Cheapest falsifier (literature, ½ day).** Before any implementation:
  check whether the dynamic r-index's measured update throughput exceeds
  batch-rebuild throughput (static r-index rebuild is minutes for these
  sizes — if rebuild-per-N-updates is cheaper at every realistic batch size,
  the dynamic structures lose to the W5-3 threshold policy and the entry
  closes as theory-complete/practice-irrelevant, mirroring D7b-6's pattern).

### W5-6 — The CSR-vs-dynamic-graph verdict (SIGMOD 2025): eager batch conversion beats every lazy structure for query-dominated workloads — the measured answer for the campaign's workloads [MEASURED, third-party, peer-reviewed]

- **Staged by:** d7-data5. **Label:** [MEASURED, third-party, in-paper;
  cross-link to D8-OS4-3 and D5W4-9]. **Tier:** T1/T2 anchor for the
  mutation question.
- **Source:** *"Revisiting the Design of In-Memory Dynamic Graph Storage,"*
  **SIGMOD 2025** (PACMMOD, doi:10.1145/3709720; arXiv:2502.10959; Gao et
  al.) — a controlled re-evaluation of Aspen, LiveGraph, Teseo, Sortledton
  against static layouts, single-thread included.
- **Mechanism & findings.** (a) **Static CSR beats all four dynamic graph
  stores on analytics, by up to 11×**, and every dynamic structure pays
  **4.1–8.9× space** over CSR (Aspen 3.3–10.8×) — the dynamic machinery
  (versioning, GC, segment metadata, per-vertex indexes) is pure overhead
  when the query:mutation ratio is high. (b) For **small neighbor sets
  (≤256)** a plain sorted dynamic array wins search/insert/scan outright —
  the dynamic machinery does not even pay for itself locally. (c) Teseo's
  *adaptive layout conversion* (per-segment choice between sparse-array-with-
  gaps and dense CSR-like fragments, converted when a segment's density
  crosses thresholds) is the best-of-class dynamic design — the same
  threshold-gated conversion W5-3 found in production engines, applied at
  segment granularity. (d) LiveGraph's sequential-layout adjacency wins
  scans — layout beats structure, again the Chilimbi rule.
- **Novelty vs the DBs.** The corpus's only Teseo mention (D8-OS4-3) is an
  allocator-side survey of failure modes with the amortization question left
  open; this study *answers* that question with numbers, and no DB entry has
  the CSR-vs-dynamic verdict, the space-constant table, or the small-neighbor
  result. Cross-links: extends D8-OS4-3 (its "CSR built once and reused vs
  rebuilt per query" residual is now externally measured); instantiates
  D5W4-9's amortization predicate with a measured N\*; confirms on graph
  workloads what W5-3 shows on storage engines.
- **Single-core applicability.** Fully — single-thread numbers are the
  study's own evaluation mode; concurrency features of the systems are
  irrelevant at one core (and are part of what the space overhead pays for —
  a purity note in the campaign's favor).
- **Potential gain (honest band).** For the campaign's graph workloads: the
  finding *protects* the X2/C5 CSR-conversion investment and bounds the
  mutation-side alternative: **batch re-CSR on a threshold beats incremental
  structures by up to 11× on query-dominated mixes [MEASURED, their
  workloads]**; incremental structures win only at high mutation rates, and
  then by single-digit factors at 4–9× the memory. For the campaign's
  59.8 ms CSR conversion cost (rt-c5's non-amortizing case): the implication
  is that the fix is not a lazy structure but a **cheaper batch conversion or
  a higher query:mutation ratio per conversion** — testable directly.
- **Implementation cost.** Low for the falsifier below; zero for the anchor.
- **Cheapest falsifier (1 day — the experiment this report exists to
  schedule).** In the campaign's BFS/KV harness with a mutation stream:
  three arms — (a) eager re-CSR every k updates, (b) CSR + unsorted delta
  tail with threshold merge at k′ > k (the W5-3 policy), (c) a dynamic
  structure (Teseo-class segment layout, simplified to one segment level).
  Sweep the query:mutation ratio over ≥2 orders of magnitude. Predictions:
  (a) wins at high query ratios (the study's regime), (c) wins only at high
  mutation ratios, (b) dominates (a) whenever conversion cost is not
  amortized and (c) whenever it is. The measured crossover(s) are the N\*
  values W5-8 asks the DB to record. Kill condition for the whole lazy lane:
  if (a) dominates (b) and (c) at every ratio on campaign-sized graphs,
  lazy conversion is closed for this campaign and eager batch conversion is
  the standing rule.

### W5-7 — AMENDMENT to f7a-D8 — "B-Trees Are Back" has a measured update constant: +~20% instructions per insert, paid back by cache locality [MEASURED, in-paper]

- **Staged by:** d7-data5. **Label:** [MEASURED, in-paper, search-synthesis
  of the primary PDF]. **Tier:** amendment to phase5 f7a-D8 (one line + the
  constant).
- **Mechanism.** Müller, Umarov & Leis (TUM), SIGMOD 2025
  (cs.cit.tum.de/.../btrees-are-back.pdf): the adaptive six-layout B-tree's
  packed/adaptive leaf layouts cost **≈20% more CPU instructions per insert**
  than the unpacked layout; for integer keys this is outweighed by the
  improved cache locality (net win), i.e., the compression×mutation exchange
  rate for the modern packed-B-tree line is measured and favorable — the
  exact number the f7a-D8 entry lacked. The paper also confirms the optimal
  leaf layout is workload-dependent (motivating its runtime adaptation) and
  that the design goal is cache-miss reduction at bounded update cost.
- **Novelty / role.** Completes f7a-D8's pricing; together with W5-1 and
  W5-2 it means the bit-packed in-place-update line now has all three
  constants the campaign needs: lookup win (f7a-D7, ~6×), update tax (this
  entry, +20% instructions), and the update *architecture* (W5-1, bulk
  rebuild / W5-2, head+tail). No new mechanism; a one-line amendment.
- **Single-core applicability.** Fully. **Gain band:** 0× new (completes an
  existing entry's ledger). **Falsifier:** none needed beyond the W5-2 pull;
  if the W5-2 study's update numbers contradict the +20% figure materially,
  amend again with the measured value.

### W5-8 — META — The mutation-tax rule: every compressed-structure entry in the DB needs a measured update cost and a rebuild-vs-update N\* [MODEL + governance]

- **Staged by:** d7-data5. **Label:** [MODEL, governance; extends F9A-2
  (crossover honesty rule) and D5W4-9 (amortization predicate) from
  *conversion* generally to *compressed representations under mutation*
  specifically]. **Tier:** meta.
- **Mechanism.** This sweep found the same failure mode in every DB entry
  that touches compression: the lookup/scan side is priced, the mutation
  side is not (f7a-D7's FAST, f7a-D8's B-Trees-Are-Back, the ALP/FastLanes
  decode entries, FSST in d7-data2). W5-1/W5-2/W5-7 show the missing numbers
  exist and are favorable-but-nonzero (+20% instructions/insert; bulk-rebuild
  architecture; head+Tail as the mutation-friendly encoding). The rule: any
  entry claiming a compressed representation must state (a) its measured
  update/append cost or declare the representation immutable-and-rebuilt,
  and (b) the crossover N\* (updates per rebuild, or query:mutation ratio)
  at which the compressed representation beats the uncompressed one —
  F9A-2's rule applied to the mutation axis. The W5-6 falsifier is the
  campaign's first N\* measurement of this kind.
- **Single-core applicability.** Trivially (it is a bookkeeping rule).
- **Cheapest falsifier.** None (governance); it is falsified if any existing
  DB entry can show its compressed-representation claim survives arbitrary
  mutation rates without a rebuild cost — none found in this sweep.

---

## 3. Division-7 coverage audit (the mission's "if saturated" clause)

The division is **not saturated**, but it is *asymmetrically* covered: four
siblings between them exhausted the **read/probe path** (hash tables
exhaustively: d7-data1/3; ordered lookup + filters + learned class:
d7-data2; adaptive/hot-set + succinct deployment: d7-data4) and left the
**mutation/write path** and the **compression×mutation intersection**
unscouted — this report fills that. Remaining gaps I can name after the
audit, for any future worker:

1. **The read-side cost of lazy conversion** (queries that hit the
   uncompressed hot tier pay non-compressed scan rates; SQL Server's
   documented behavior and the D6d reader-ledger's method would price it) —
   a half-day extension of W5-3, not done here.
2. **Versioning/GC costs of multiversion compressed structures** (Umbra's
   MVCC paper, VLDB 2022, surfaced in my searches; not read in depth) — the
   "invisible second consumer" audit pattern (D10C-04) applied to
   version garbage rather than compaction.
3. **Trie family beyond ART** (HOT, Height-Optimized Tries, SIGMOD 2018,
   surfaced incidentally in my SB-tree search) — a sibling of the catalogued
   f7a-D5, likely marginal per the "no more members of catalogued families"
   priority rule; logged here so it is not rediscovered as new.
4. **Compression inside the hash-table mutation path** (USSR/OMHash,
   D6d-6, covers the read side; insert-time re-encoding costs of compressed
   hash tables are unpriced) — likely small; noted for completeness.

---

## 4. Honesty ledger / dropped threads

- **"SF-line"** — no such structure name exists in the literature (verified
  by search; nearest names are the unrelated 1997 SB-tree and a 2025
  time-series SB-Tree). Interpreted as the staged/FAST-class bit-packed
  B-tree line per the mission's own gloss; stated up front.
- **FAST update number** ("bulk updates, 64M keys rebuilt in <0.1 s") —
  search-synthesis of the SIGMOD'10/TODS'11 primary PDFs; marked as such in
  W5-1; the f7a-D7 venue correction (SIGMOD 2010, not ICDE 2010) is backed by
  the primary PDF filename/venue page itself.
- **W5-2's findings** (head+Tail best; prefix vector helps all variants) —
  search-synthesis of the SIGMOD'24 abstract/PDF and the VLDB-Journal
  extension record; exact per-variant factors deliberately NOT banked until
  the tables are pulled (the falsifier does not need them).
- **W5-3's numbers** — thresholds (1,048,576 rows; 102,400-row bypass;
  ~5-minute tuple-mover cycle) are from Microsoft's own documentation
  [MEASURED, vendor-documented]; HANA's merge-cost shape (linear in main
  size, memory doubling, single-threaded per partition) is from SAP's
  documentation [VENDOR-DOCUMENTED, not independently measured]; Umbra's
  hot-uncompressed/cold-compressed lifecycle is from the CIDR'20 paper
  [MEASURED, in-paper, design-level; no latency number banked]. Bf-Tree's
  2.5×-vs-RocksDB is baseline-embedded and explicitly not banked.
- **W5-4** — TokuDB's "orders-of-magnitude insert wins" is vendor/Wikipedia-
  grade [SPECULATIVE as a number; the mechanism's asymptotic claim is
  THEOREM-level via the Bε literature]; no peer-reviewed head-to-head was
  found — recorded as a gap, not invented. The abandonment record (Percona
  8.0.28 deprecation, May 2022; MariaDB 10.5) is documented fact.
- **W5-5** — every number is author-reported or search-synthesis of primary
  PDFs; the dynamic PGM's 71%/1140× are the authors' own; the dynamic
  r-index update times carry an unverified-scale flag; no portfolio credit
  claimed anywhere in the entry.
- **W5-6** — figures (up to 11× CSR advantage; 4.1–8.9×/3.3–10.8× space
  overheads; ≤256-neighbor crossover) are search-synthesis of the arXiv/ACM
  versions of the SIGMOD'25 paper; direction and magnitudes are consistent
  across the two independently fetched versions (arXiv HTML + author PDF);
  exact tables to be pulled before any portfolio multiplication (same rule as
  W5-2).
- **Dropped threads:** "BF-Tree: Approximate Tree Indexing" (Athanassoulis,
  VLDB 2014) — a *Bloom-filter* tree, name-collides with W5-3's Bf-Tree; no
  mutation content for this campaign, dropped. "Write-Optimized B-Trees"
  (VLDB 2004) — surfaced in search; superseded by the Bε/TokuDB +
  LSM-bush coverage; dropped as a redundant family member. SAP HANA delta
  merge *numbers* beyond the documented cost-shape — vendor marketing
  territory, dropped. Patents on fractal trees — existence verified via the
  Percona discontinuation record; performance content not evaluated
  [SPECULATIVE, freedom-to-operate note only].
- **Rate limits:** 3 × HTTP-429; each handled with a 45–60 s backoff and a
  single retry; no hammering.

---

## 5. Staged NOVELTY_DB entries (do not merge from here)

```
### D7f (data structures — compression × mutation, worker d7-data5)
- W5-1 FAST update architecture amendment [MEASURED, in-paper; extends f7a-D7]:
  the bit-packed B-tree line's update path is bulk rebuild (64M keys <0.1s),
  not in-place bit surgery — change-proportional re-materialization; venue
  correction: FAST is SIGMOD 2010 (not ICDE 2010); half-day crossover-N*
  falsifier in the E2f B-tree probe.
- W5-2 "Revisiting B-tree Compression" (Gao, Ballijepalli, Wang, SIGMOD 2024;
  VLDB J. 2025) [MEASURED, peer-reviewed]: seven node-compression techniques
  measured under search AND insert; head+tail compression best all-round;
  prefix-vector representation lifts throughput across all variants — the
  missing measured compression×mutation map inside the node; 1-day
  table-pull falsifier.
- W5-3 Lazy layout conversion, the production mechanism class [MEASURED,
  production, four systems]: uncompressed-hot staging + cost-gated batched
  conversion into compressed-cold (Umbra CIDR'20 page lifecycle; SQL Server
  delta rowgroups + tuple mover at 1,048,576 rows/~5 min + 102,400-row bulk
  bypass; Vertica WOS/ROS; SAP HANA delta merge with cost function; Bf-Tree
  PVLDB'24 mini-pages) — never per-update, never never; the storage-engine
  instantiation of D5W4-9; background-mover purity flag (serial cost on one
  core); 1-day delta-tail+threshold falsifier.
- W5-4 Fractal-tree/Bε graveyard [MEASURED vendor + THEOREM core]: mutation
  amortization inside ordered indexes, formalized (Bε) and commercialized
  (TokuDB), patented, abandoned (Percona 8.0.28 removal, 2022); one-level
  delta buffering captures most of the win — the B-tree-side twin of
  D10C-05; 0× banked; half-day two-level-vs-one-level falsifier rides W5-3.
- W5-5 Dynamic compressed self-indices 2024–26 [ACADEMIC + MEASURED
  in-paper, single-source each]: dynamic PGM (PVLDB 13(8) 2020, delta
  buffers, author-reported 71%/1140×), dynamic r-index (arXiv:2504.19482),
  move-r (SEA 2024), dynamic grammar-compressed self-index (ESA 2026),
  dynamic Elias-Fano (CPM 2017) — mutation directly on compressed
  representations, practical only for highly repetitive data; SIGMOD 2026
  robustness study extends the d7-data2 E2 negative; no portfolio credit;
  half-day literature falsifier (rebuild-per-N vs dynamic update).
- W5-6 CSR-vs-dynamic-graph verdict (SIGMOD 2025, arXiv:2502.10959)
  [MEASURED, third-party]: static CSR beats all four dynamic graph stores by
  up to 11× on analytics; dynamic structures cost 4.1–8.9× space (Aspen
  3.3–10.8×); sorted dynamic array wins for neighbor sets ≤256; Teseo's
  threshold-gated per-segment layout conversion is best-of-class dynamic —
  the measured answer to "lazy vs eager" for the campaign's workloads;
  cross-links D8-OS4-3 + D5W4-9; 1-day three-arm (eager / delta-tail /
  dynamic) ratio-sweep falsifier is the report's headline experiment.
- W5-7 AMENDMENT to f7a-D8 [MEASURED, in-paper]: "B-Trees Are Back" measured
  update constant: adaptive packed layouts cost ~+20% instructions/insert,
  repaid by cache locality for integer keys — the compression×mutation
  exchange rate for the modern packed-B-tree line; one-line amendment.
- W5-8 META mutation-tax rule [MODEL/governance; extends F9A-2 + D5W4-9]:
  every compressed-structure entry must carry a measured update cost (or
  declare immutable-and-rebuilt) and a rebuild-vs-update crossover N*;
  this sweep found the mutation side unpriced in every compression entry
  the DB owns.
```

**Composition note for the synthesizer:** none of W5-1..W5-8 adds a
multiplicative term to the probe/scan portfolio — they price and protect the
*mutation* side of the catalogued compression and layout wins (the ~2×
compressed-execution band, the f7a-D7 6× lookup, the X2 conversion). The two
actionable experiments are W5-6's three-arm ratio sweep (produces the
campaign's first measured lazy-vs-eager N\*) and W5-2's table pull (selects
the mutation-safe node encoding). Under the saturation law, W5-3's delta-tail
design composes with the existing portfolio only through the
work-deletion/amortization channel (C2's Law-3 class), not the
latency-hiding channel.

---

## TOP-3 strongest findings

1. **W5-6 — The CSR-vs-dynamic-graph verdict (SIGMOD 2025).** The measured
   answer to the mission's lazy-vs-eager question for the campaign's own
   workloads: static CSR + batch re-conversion beats every incremental
   structure by up to 11× on query-dominated workloads, while the dynamic
   alternatives pay 4–9× space; lazy structures win only at high mutation
   rates, and then modestly. The designed three-arm falsifier (eager re-CSR
   vs delta-tail-with-threshold vs dynamic structure, ratio-swept) produces
   the campaign's first measured rebuild-vs-update N\* — the number the
   amortization predicate (D5W4-9) has needed since it was written.
2. **W5-3 — Lazy layout conversion as a named production mechanism class.**
   Four independent production systems (Umbra, SQL Server columnstore, 
   Vertica, HANA — plus the research synthesis in Bf-Tree) converged on the
   same compression×mutation design: uncompressed hot staging, cost-gated
   batched conversion, immutable compressed cold tier — never per-update,
   never never. The DB had compression placement (D7e-3) and compaction
   policy (D10C-04) but not conversion scheduling; this fills it, with a
   1-day falsifier on the campaign's own kernels.
3. **W5-2 + W5-1 + W5-7 — the bit-packed in-place-update line, fully priced
   for the first time.** The mission's named target now has all three
   constants: the lookup win (f7a-D7, ~6×, with a venue correction to SIGMOD
   2010), the update architecture (bulk rebuild, W5-1), the update tax
   (+~20% instructions/insert, W5-7), and the third-party measured map of
   seven compression techniques under mutation with head+Tail + prefix-vector
   as the mutation-safe design point (W5-2, SIGMOD 2024). Together they
   convert f7a-D7/D8 from lookup-only entries into update-safe ones — and
   W5-8 turns that into a standing rule for the whole DB.

---
*End of report. Entries STAGED for the phase-6 DB editor; nothing merged, no
git commands run, no other files touched.*
