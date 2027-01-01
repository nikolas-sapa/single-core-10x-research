# d7-data (worker 6/6) — Wave 6 CLOSURE AUDIT: Division 7 (Data Structures)

- **Division:** Data structures (Division 7)
- **Worker:** d7-data6 (Phase 6, wave 6 — the FINAL planned worker per division; mandate: closure)
- **Date:** 2027-01-01
- **Repo:** `/Users/nikolassapalidis/single-core-10x-research`. This file is the ONLY
  output; no git commands run, no other file touched.

## What I read before searching (in order)

1. `AGENTS.md` (full) — evidence rules, single-core purity rule, never-invent rule.
2. `FINDINGS_MAP.md` (full, 101 lines) — STRONG/WEAK/PENDING ledger, relaunch queue.
3. `phase6/SYNTHESIS.md` (full, 203 lines + 3 addenda) — composition laws 1–6,
   C1/C2/C3/C5/F3/E3.0/E3.0b measured programs, executable composition model.
4. `phase6/NOVELTY_DB.md` (4,072 lines) — full heading map + all four Division-7
   sections read in full (D7D-1..5 wave 1; D7b-1..7 wave 2; D7c-1..8 wave 3 with
   the two disposition stubs; D7e-1..8 wave 4; W5-1..W5-8 wave 5), plus the
   wave-5 measured-lane block (C2/C3/E30) and the wave-5b e-law2x addendum.
5. `phase5/NOVELTY_DB.md` — the complete **f7a data-structures section D1–D10**
   (lines 970–1330): metadata-first SIMD tables, Iceberg, rank/select wave,
   Elias-Fano completion, ART, Maple Tree, FAST-class B-trees, "B-Trees Are
   Back", Qd-tree, Chilimbi/Yotov ranking rule.
6. All five sibling reports **in full**: `d7-data1.md`, `d7-data2.md`,
   `d7-data3.md`, `d7-data4.md`, `d7-data5.md`.

## Method

**7 web searches, all successful; zero HTTP-429 events this session** (no
backoff needed; pace kept deliberate regardless). Primary sources chased and
surfaced this session: arXiv:2505.01180 (BS-tree, HTML v2), the CWI/author PDF
of CHAMP (OOPSLA'15, michael.steindorfer.name), the ICFP'24 Snapshottable
Stores PDF (iris-project.org / dx.doi.org/10.1145/3674637), the VLDB 1999
CSS-tree PDF (vldb.org/conf/1999/P7.pdf), the immer/RRB ICFP'17 record and the
Hypirion transience thesis, the Judy-array record. Venue/year strings checked
against publisher or arXiv pages surfaced this session. Where a number was
reached only through search synthesis of a primary PDF, it is flagged inline
and in the honesty ledger — none silently promoted. Two threads could not be
verified against primaries and were DROPPED (see §4). No code experiments run
(report-only closure phase); all falsifiers designed, not executed.

---

## 0. Deconfliction — what I checked and did NOT re-log

Verified already catalogued across five waves + phase5 f7a (therefore **not**
staged as new here):

- **Hash tables, read path:** Swiss/F14/VF14 metadata-first class + Nicaud &
  Rotondo 2025 theory (f7a-D1); Iceberg/IcebergHT (f7a-D2); unchained dense-key
  (Birler DaMoN'24, D7D-1); MultiTable (D7D-2); tiny pointers (D7D-3);
  funnel/elastic (D7D-4); rapidhash (D7D-5); Robin Hood verdict (D7c-1);
  DuckDB production probe path + Linear-Chained (D7c-2); IMV (D7c-3); Vec-HT
  (D7c-4); perfect-hash aggregation + MPHF wave (D7c-7, and **measured
  in-house by C2**: 4.58× marginal — the DB's one Division-7-adjacent measured
  program); SimdHT-Bench (D7c-8); SoA production replication (D7e-6).
- **Ordered indexes, read path:** ART (f7a-D5); Maple Tree (f7a-D6);
  FAST/FAST+/CSB+ bit-packed line (f7a-D7, venue-corrected by W5-1);
  "B-Trees Are Back" (f7a-D8, update-priced by W5-7); SIP/TIP interpolation
  search (D7b-3); Masstree key-slice anchor (D7e-1); Bw-Tree negative (D7e-2);
  cache-oblivious carve-out (D7b-7 + f7a-D10/Yotov).
- **Filters & succinct:** SuRF/Proteus range filters (D7b-1); rank/select
  measurement wave (f7a-D3); Elias-Fano completion (f7a-D4); Ribbon +
  succinct-in-hot-loop shape rule (D7e-7); xor/Binary Fuse filters (D6b-7,
  Division 6); Qd-tree (f7a-D9); FSST (D7b-4); bit-vector/EF dynamic variants
  (W5-5).
- **Adaptive/working-set:** tango/multi-splay/zip negative (D7b-6); unified-
  bound theory closure (D7e-8); explicit hot-set overlays HotRing/TASL (D7e-4);
  split-ordered lists purity-flag negative (D7e-5); hot/cold placement
  (D7e-3).
- **Compression × mutation:** the entire W5-1..W5-8 block (bulk-rebuild
  architecture, the SIGMOD'24 seven-variant compression map, lazy-conversion
  mechanism class, fractal graveyard, dynamic compressed self-indices,
  CSR-vs-dynamic-graph verdict, mutation-tax rule).
- **Constraints used, never re-claimed:** ρ-cycle trap, saturation law,
  layout-unlocks-SIMD (5.46× / C1's amended regime-dependent coefficient),
  batch decoupling, Chilimbi layout-beats-prefetch, amortization predicate
  (D5W4-9), crossover rule (F9A-2), mutation-tax rule (W5-8), Eytzinger
  branch-free search (D6b-4 — the array-side sibling of my ordered-index
  entries; anything I stage there is cross-checked against it).

**Genuinely unscouted lanes confirmed by grep before searching** (zero hits in
phase2–phase6, both compendiums, and all five sibling reports): persistent/
immutable data structures in ANY form (HAMT, CHAMP, RRB-vector, transients,
snapshottable stores, rollback structures, retroactive structures); the
cache-line-sized-tree lineage proper (CSS-tree; gapped data-parallel trees;
BB-Tree; PLEX); Judy arrays; order-maintenance/list-labeling as a standalone
primitive; priority-queue/heap structure economics. All five are adjudicated
below — two stage entries, three close as named-but-not-worth-it.

**One structural observation for the synthesizer:** Division 7 never received
its own measured-experiment worker (the c-series c1/c2/c3/c5 workers covered
composition on other lanes; C2 is the closest, being a perfect-hash arm on a
KV workload). Every Division-7 falsifier across six waves is *designed, not
run*. The closure verdict below therefore rests on external measurement plus
in-house laws, and the division's honest state is "closed pending falsifiers,"
not "closed and verified."

---

## 1. Coverage audit — the division's sublanes after five waves

| # | Sublane | Waves that touched it | State |
|---|---|---|---|
| 1 | Hash tables, read path (metadata-first, bucketed, dense-key, fingerprints, MPHF, hash-function layer) | f7a D1/D2, wave 1 (D7D-1..5), wave 3 (D7c-1..8), C2 measured | **SATURATED.** All modern design points priced; the ~2× probe-segment ceiling identified; probe-deletion via MPHF measured in-house; the one open threat (IMV composition) already falsified by e-imv (Law-2 exception list empty at 32 MB) |
| 2 | Ordered indexes, read path (tries, bit-packed B-trees, adaptive layouts, interpolation, Eytzinger) | f7a D5–D8/D10, wave 2 (D7b-3/7), wave 4 (D7e-1/2), wave 5 (W5-1/2/7) | **SATURATED with one lineage hole** — the cache-line-sized-node ancestor line (CSS-tree/BS-tree) never logged; staged as D7g-1/D7g-2 below, then closed |
| 3 | Filters & succinct structures | f7a D3/D4, wave 2 (D7b-1), wave 4 (D7e-7), D6b-7 | **SATURATED.** The D7e-7 shape rule (succinct must be innermost + replace a heavier representation) is the lane's standing admission test |
| 4 | Adaptive / working-set structures | wave 2 (D7b-6), wave 4 (D7e-4/5/8) | **CLOSED on evidence.** Self-adjusted pointer trees: measured dead lever; explicit hot-tier overlays: the only live subclass (skew-only, single-source flags) |
| 5 | Learned index class | phase3 rebuttal, wave 2 (D7b-2/5), wave 5 (robustness boundary) | **CLOSED.** Negative-result wave hard; residual PGM-class band 1.1–2.31× owned by phase4 D5 |
| 6 | Compression × mutation | wave 5 (W5-1..8) | **CLOSED with a standing rule** (W5-8 mutation-tax rule) |
| 7 | **Persistent / immutable structures (HAMT/CHAMP/RRB/snapshots/rollback)** | **none — never searched** | **GAP — adjudicated this wave** (D7g-3): dead lever as a read structure, unpriced enabler for speculative recomputation |
| 8 | **Cache-line-sized trees (CSS-tree line, gapped data-parallel trees)** | partial via f7a-D7/D10 (CSB+ only) | **GAP — adjudicated this wave** (D7g-1/2): one live 2025 measured design; ancestor logged; then closed |
| 9 | Judy arrays / legacy cache-adaptive sparse structures | none | named, closed as not-worth-it (§3) |
| 10 | Order-maintenance / list-labeling; priority-queue structures | none | named, closed as not-worth-it / out-of-suite (§3) |

**Verdict:** the division is **saturable and now saturated** — sublanes 1–6
were closed by the five prior waves; sublanes 7–8 (the two this report was
mandated to name) were the only real gaps, adjudicated below; sublanes 9–10
close as named non-gaps. After this report, the only work left in Division 7
is *running the designed falsifiers* (which need the c-worker the division
never had), not finding new designs.

---

## 2. The entries

### D7g-1 — BS-tree: the gapped data-parallel B-tree (2025) — the one live measured design in the cache-line-tree lane, and it synthesizes three catalogued mechanisms [MEASURED, in-paper]

- **Staged by:** d7-data6. **Source:** *"BS-tree: A gapped data-parallel
  B-tree,"* arXiv:2505.01180 (2025, v2 HTML surfaced this session).
  **Tier:** T2.
- **Mechanism.** A B+-tree whose nodes are **gapped** (gap slots absorb
  insertions in place — the PMA/gapped-array idea, already catalogued in the
  learned-index context via ALEX's leaf layouts, phase4 D5) combined with
  **data-parallel (SIMD) branching** inside the node and a **node compression
  scheme with duplicate keys** maintained under updates. This is the first
  measured design that joins the three levers the division previously owned
  *separately*: gapped layout for mutation (W5-3's delta-tail, at node
  granularity), SIMD-legal node layout (layout-unlocks-SIMD), and compression
  with an update story (W5-1/W5-2). It is, in effect, the division's own
  composition, published by someone else — which makes it both a validation
  and a candidate adoption target.
- **Measured result:** throughput **1.5–2× over the best-performing
  alternatives from prior research** across query and update workloads,
  claimed as the first B+-tree combining minimal storage and high
  throughput. [MEASURED, in-paper, search-synthesis of the arXiv HTML;
  single-source — red-team flag; exact per-workload tables to be pulled
  before portfolio math]
- **Novelty vs the DBs.** No DB entry (grep-verified: "gapped", "BS-tree",
  "packed memory" absent). ALEX's gapped leaves are catalogued under the
  learned class, but no entry owns the *B-tree-native* gapped+SIMD+compressed
  point. **Purity note:** check the paper's single-thread columns before any
  credit (the design is data-parallel *within one core*; any parallel-eval
  numbers are excluded by construction).
- **Single-core applicability.** The mechanisms (in-node SIMD, gaps,
  compression) are all one-core inner-loop properties.
- **Potential gain (honest band).** T1 ordered-index segments under mixed
  read/update: **1.3–2× over the catalogued FAST-class/B-Trees-Are-Back
  line** [MODEL, bounded by the in-paper 1.5–2×, discounted for
  single-source and baseline-embedding risk]; ~1.0× on pure static lookups
  (where f7a-D7's ~6× class already stands). Under the saturation law it is
  max() against every probe-latency lever; its separable channel is
  **mutation-bearing ordered segments**, exactly the intersection W5
  established but left without a named adoptable design.
- **Implementation cost.** Medium (research code not confirmed open-source
  this session; the falsifier below is the cost anchor).
- **Cheapest falsifier (2 days).** E2f B-tree probe with an update stream:
  {unpacked B-tree, bit-packed + bulk rebuild (W5-1 architecture), BS-tree-
  style gapped + SIMD node} at update fractions {0, 1%, 10%, 50%}; predicted
  the gapped arm wins the mixed regimes and ties at 0%; if it never beats
  the W5-1 bulk-rebuild arm, the gapped mechanism is absorbed by the
  mutation-tax rule and the entry closes as a data point.

### D7g-2 — The cache-line-sized-tree ancestor line (CSS-tree, VLDB 1999; BB-Tree, EDBT 2019) — the lineage hole the mission named, now logged and closed [MEASURED, historical]

- **Staged by:** d7-data6. **Tier:** lineage anchor (prevents rediscovery;
  completes f7a-D7/D10).
- **Mechanism.** **CSS-tree** (Rao & Ross, *"Cache Conscious Indexing for
  Decision-Support in Main Memory,"* VLDB 1999, vldb.org/conf/1999/P7.pdf):
  index nodes sized **exactly to the machine's cache line**, child pointers
  eliminated entirely (position computed arithmetically from the node
  boundary) over a sorted array; measured **more than 2× faster than binary
  search** with small space overhead, dominating B+-tree/T-tree/BST in the
  paper's space-time comparison. **BB-Tree** (EDBT 2019,
  openproceedings.org/2019/conf/edbt/EDBT19_paper_27.pdf): the modern revival
  of the same idea — cache-optimized array layout for *linearized inner
  nodes*, measured fast single-thread lookups/scans on main-memory
  workloads.
- **Novelty vs the DBs.** The DB owns CSB+ (f7a-D10's one-line mention of
  Rao & Ross SIGMOD'2000 — the *pointer-space-eliminated* follow-up) but
  never the CSS-tree proper (the *cache-line-sized node* formulation) nor
  BB-Tree. This matters because the mission's phrase "cache-line-sized trees"
  names a *specific* design rule — one node = one line = one miss per level —
  that the catalogued entries only imply (FAST packs multiple keys per line;
  CSB+ removes pointers). The lineage shows the rule was first measured in
  1999 and has been re-derived at least twice since.
- **Why it was missed.** Pre-2010-flagged literature (the same blind spot as
  f7a-D7); CSS-tree's headline frames as "decision-support indexing," which
  reads as a DB-engineering result; BB-Tree sits in EDBT, outside the
  campaign's citation trails.
- **Single-core applicability.** Fully — one line per level is a one-core
  probe-economics statement.
- **Gain band.** 0× new (the rule is already *embedded* in the catalogued
  FAST-class and "B-Trees Are Back" entries — both price the same mechanism
  with better numbers). Role: (a) the f7a-D7 class gains its measured
  ancestor; (b) a design rule worth stating in the compendium: **"one cache
  line per tree level"** is the invariant behind every winning ordered-index
  layout 1999→2025, from CSS-tree through FAST to BS-tree — the ordered-index
  twin of the Swiss-table "one line per probe" invariant. The division's two
  index families share one law.
- **Implementation cost.** None (anchor). **Cheapest falsifier:** none needed
  (its numbers are superseded by catalogued entries); the D7g-1 falsifier
  covers the lane's live member.
- **Dropped related thread:** **PLEX** (a linearized in-memory B-tree) —
  surfaced this session only via secondary summaries of the "B-Trees Are
  Back" evaluation context; **the primary was not pulled and no independent
  number was verified**; logged here as an unverified pointer per the
  never-invent rule, not as an entry. **FB+-tree** (arXiv:2503.23397 /
  PVLDB 18, "latch-free update") — concurrency-first framing; single-thread
  lookup numbers exist but the mechanism's headline is lock-free; dropped
  under the D7e-2 precedent (never book a structure whose win is
  concurrency-shaped without extracting its one-core columns first — flagged
  for any future worker, not staged).

### D7g-3 — Persistent-structure reuse patterns: dead lever as a read structure, unpriced enabler for speculative recomputation [MEASURED negatives + ACADEMIC positive + MODEL synthesis]

- **Staged by:** d7-data6. **Tier:** T3/governance (enabler, not a technique
  with a standalone ×). This is the mission's "persistent-structure reuse
  patterns" clause, adjudicated honestly in both directions.
- **The read-path negative (measured, multiple independent sources).**
  HAMT-class immutable maps pay a **20–40% lookup overhead vs flat mutable
  hash tables** across independent measurements (Steindorfer's PhD
  evaluation of the JVM collection space; the PEP 603 CPython discussion
  record; community C implementations reporting ≥2× vs optimized mutable
  tables). Mechanism: per-level node indirection + popcount-select decode =
  extra dependent cache touches — the Chilimbi rule's failure mode exactly,
  and the same reason D7b-6 killed the adaptive-BST lane. **CHAMP**
  (Steindorfer & Vinju, OOPSLA 2015, doi 10.1145/2858965.2814312, CWI PDF
  surfaced) optimized the HAMT node layout (compressed prefix-tree, cache-
  friendly iteration arrays) and recovered **iteration 1.3–6.7× and equality
  3–25.4×** over prior HAMTs [MEASURED, in-paper] — but the *lookup* side
  remains behind flat tables; CHAMP's win is layout-law-shaped (contiguous,
  SIMD-comparable node arrays), which confirms rather than breaks the
  division's pattern. **Verdict: no DB entry should ever book a
  persistent structure as a lookup/scan lever. The read-path lane is closed
  on evidence, mirroring D7b-6/D7e-2.** [MEASURED, third-party +
  production-grade evaluations]
- **The reuse-path positive (the part five waves missed).** What persistent
  structures buy uniquely is **O(1) snapshot and proportional-cost rollback**
  via structural sharing — and that is the substrate the campaign's
  change-proportional-recomputation thesis needs for *speculative
  recomputation*: run a search/enumeration on a speculative branch, keep it
  if the guess pays, roll back in time proportional to the delta if it
  doesn't. Anchors, all verified this session:
  - **Snapshottable Stores** (Allain, Moine, Scherer, ICFP 2024,
    doi 10.1145/3674637): partial-persistence store with **no measurable
    overhead when backtracking is absent** and a measured **~27% speedup in
    a specific use case** vs the copy-based alternative [MEASURED,
    in-paper; the "specific use case" is editor-shaped, not
    campaign-kernel-shaped — do not transfer the 27%].
  - **Rollback/undo-stack data structures** (the competitive-programming and
    algorithm-engineering record): exact-reversal undo stacks give rollback
    cost proportional to changes made — change-proportional by construction
    [ACADEMIC/engineering consensus].
  - **RRB-vectors with transients** (Hypirion MSc thesis; immer, ICFP 2017
    *"Persistence for the Masses"*): the transient trick — batch updates
    in-place while uniquely owned, convert to persistent on demand — drives
    persistent-structure overhead toward mutable-array cost during batch
    phases [MEASURED, in-paper/thesis]. This is W5-3's
    hot-uncompressed/cold-compressed lifecycle, re-derived for *versioning*:
    transient-while-building, snapshot-when-done.
- **Novelty vs the DBs.** Nothing in phase2–6 or the compendiums mentions
  HAMT, CHAMP, RRB-vector, transients, snapshottable stores, rollback, or
  retroactive structures (grep-verified). The adjacent concept — cheap
  checkpointing — appears only in the *hardware* lane (D2E-3 CD-EDGE's
  checkpointed dataflow). This entry is the data-structure-side twin:
  software snapshots as the low-cost substrate CD-EDGE tries to buy with
  80–120 KB of hardware window state.
- **Single-core applicability.** Fully — all mechanisms are one-core
  (structural sharing is how one core avoids re-doing work).
- **Potential gain (honest band).** As a standalone structure: **1.0×**
  (dead lever, priced above). As a substrate: it *prices* the campaign's
  speculative-recomputation experiments rather than adding a multiplier —
  the honest band for any concrete use is **1.0–1.5× where a speculative
  branch-and-rollback replaces re-derivation from scratch** [MODEL,
  extrapolated from the Snapshottable/rollback cost structure + the
  campaign's own incremental-computation band (real but
  update-phase-only, ≈1.0× on batch suites)]. No portfolio credit until a
  campaign workload is named that is branch-and-retry-shaped — the same
  workload-predication pattern the e-wdcensus used for F9D.
- **Implementation cost.** Low for the falsifier (undo-stack rollback on the
  existing CSR/graph structures is ~100 lines; full persistence is not
  needed — partial/rollback suffices).
- **Cheapest falsification experiment (1–2 days).** In the BFS/graph
  harness with a speculative arm: iterative deepening or branch-and-bound
  over a graph structure, two arms — (a) re-run from scratch per branch
  attempt, (b) snapshot + undo-stack rollback per attempt. Predicted:
  (b) wins by the ratio of touched-nodes : total-nodes per attempt; if the
  campaign's workloads never produce <10% touched-node ratios, the enabler
  has no customer in this campaign and the entry closes as
  theory-complete/practice-out-of-scope (the D7b-6 pattern). This
  experiment doubles as the first measurement of the speculative-
  recomputation multiplier the SYNTHESIS's portfolio table has been
  carrying as an unmeasured term.

---

## 3. Named gaps that do NOT merit entries (the honest non-gaps)

Adjudicated per the "no more members of catalogued families" priority rule
and the never-invent rule:

1. **Judy arrays** — the classic cache-adaptive 256-ary sparse structure
   (Baskins, ~1999–2004). Verified this session: Judy IV's node sizing
   targeted **128-byte cache lines of ~2002 hardware** — mis-tuned for
   modern 64-byte lines; read-optimized, write-poor, complexity legendary;
   the modern successors (ART — catalogued f7a-D5; Roaring — catalogued
   phase2) own its regime. Closed as **superseded lineage**, same graveyard
   logic as W5-4's fractal trees. The one live signal ("Expanse:
   modernized Judy arrays," 2026 blog-grade modernization project) surfaced
   only as a blog project with no measured paper — dropped per rules.
2. **Cuckoo filters** — the third membership-filter family member. The DB
   already owns the filter upgrade line (Bloom → Xor → Binary Fuse, D6b-7)
   with the measured SOTA; the space/FPR/lookup frontier is covered;
   cuckoo adds nothing single-core beyond catalogued entries. Closed as a
   family member.
3. **Order-maintenance / list-labeling (Bender's lineage)** — the theory
   primitive behind PMAs and Teseo's segment layouts; its wall-clock value
   is already banked *through* the catalogued structures that use it
   (W5-6's sorted-dynamic-array ≤256-neighbor result, W5-3's gapped
   staging). No independent single-core lever. Closed as subsumed.
4. **Priority-queue/heap structure economics** (pairing heaps, k-ary
   in-cache heaps, radix/bucket heaps) — the campaign's T2 suite contains
   no heap-driven hot segment (BFS uses FIFO queues; the Dijkstra-shaped
   segments live in the D6b-1 CH/HL preprocessing family, which deletes the
   priority queue entirely — the superior resolution). Closed as
   out-of-suite; the one named residual is a radix-heap arm on any future
   shortest-path kernel, logged here so it is not rediscovered.
5. **Retroactive data structures** (Demaine, TALG) — verified this session
   (erikdemaine.org); pure theory with no measured wall-clock conversion,
   same pattern as D7e-8's unified-bound closure. Closed by precedent.
6. **Fusion/heterogeneous-node hash-table marginalia 2024–26** — every
   surfaced design in my sweep resolved to a member of the catalogued
   Swiss/Iceberg/unchained/MPHF points or to concurrency-first work
   (dropped under the D7e-2 precedent). No fourth design point was found;
   d7-data1's "third design point" (dense-key adjacency) plus MPHF
   (probe-deletion) appear to complete the design space for one-core
   probing. This is a *positive* closure claim: **the hash-table design
   space, as seen from six waves, has no uncovered quadrant left.**

---

## 4. Honesty ledger

- **BS-tree's 1.5–2×** — search-synthesis of the arXiv:2505.01180 HTML v2;
  single-source; per-workload tables not pulled; flagged in D7g-1, discounted
  in the band. Open-source status not verified this session.
- **CHAMP's iteration 1.3–6.7× / equality 3–25.4×** — search-synthesis of the
  OOPSLA'15 primary (CWI/author PDFs located); the lookup-side 20–40% HAMT
  overhead is a convergence of multiple independent sources of mixed grade
  (PhD thesis [ACADEMIC], PEP record [production], community C benchmarks
  [community]) — labeled honestly rather than averaged.
- **Snapshottable Stores' "no overhead when unused / 27% speedup"** —
  search-synthesis of the ICFP'24 PDFs (two independent copies fetched); the
  27% is explicitly use-case-bounded and NOT transferred.
- **CSS-tree's ">2× over binary search"** — the VLDB 1999 primary PDF is
  located; the factor is quoted at the level of the abstract-era claims;
  hardware regime (1999) makes the number direction-only by the repo's
  baseline rules — logged as lineage, never banked as a multiplier.
- **Judy claims** (21.9×/3.5–3.8× memory advantages) — Wikipedia/blog grade;
  used only to support the "superseded" closure, never as a number.
- **Dropped (unverifiable):** PLEX (no primary pulled; unverified pointer
  logged); "Expanse modernized Judy" (blog project, no measured paper); any
  "persistent trie for speculative analytics" paper — no such measured
  source found; the D7g-3 enabler band therefore rests on MODEL synthesis
  from three verified anchors, and says so.
- **Rate limits:** zero 429 events this session; 7/7 searches successful.

---

## 5. Staged NOVELTY_DB entries (do not merge from here)

```
### D7g (data structures — wave 6 CLOSURE, worker d7-data6)
- D7g-1 BS-tree: gapped data-parallel B-tree [MEASURED, in-paper, single-source
  — red-team flag]: arXiv:2505.01180 (2025); gapped nodes (PMA-at-node-
  granularity) + in-node SIMD branching + compression-with-update-story; 1.5-2x
  over prior best across query/update mixes; the first measured design joining
  the three levers the division owned separately; band 1.3-2x on mutation-
  bearing ordered segments [MODEL, discounted]; max() vs probe-latency levers;
  2-day three-arm falsifier vs W5-1 bulk-rebuild architecture.
- D7g-2 Cache-line-sized-tree lineage [MEASURED, historical anchor]: CSS-tree
  (Rao & Ross VLDB 1999 — nodes = exactly one cache line, no child pointers,
  >2x over binary search in its regime) and BB-Tree (EDBT 2019, linearized
  inner nodes) — the measured ancestor line behind f7a-D7/D8/BS-tree; design
  rule stated: one cache line per tree level (the ordered-index twin of the
  Swiss one-line-per-probe invariant); 0x new, lineage completion; PLEX logged
  as unverified pointer; FB+-tree dropped under the D7e-2 concurrency-first
  precedent.
- D7g-3 Persistent-structure reuse patterns [MEASURED negative + ACADEMIC
  anchors + MODEL enabler]: read path DEAD (HAMT lookup 20-40% tax vs flat
  tables, multi-source; CHAMP OOPSLA'15 recovers iteration/equality only);
  reuse path ALIVE as substrate: O(1) snapshots + change-proportional rollback
  (Snapshottable Stores ICFP'24 — no overhead when unused, use-case-bounded
  27%; rollback/undo stacks; RRB transients ICFP'17 = W5-3's lifecycle applied
  to versioning); prices speculative recomputation (CD-EDGE's software twin);
  band 1.0-1.5x WHERE branch-and-retry workloads exist [MODEL, workload-
  predicated]; 1-2 day snapshot-vs-rerun falsifier on the graph harness doubles
  as the first measurement of the portfolio's unmeasured speculative term.
- D7g-4 META — division closure [governance]: hash-table design space has no
  uncovered quadrant (Swiss / Iceberg / unchained-dense-key / MPHF-deletion
  complete the space for one-core probing); ordered-index lane closed under
  the one-line-per-level rule; adaptive, learned, compression-mutation lanes
  closed by waves 2/2/5; the only remaining Division-7 work is RUNNING the
  accumulated designed falsifiers (the division never received a c-worker;
  C2 is the closest measured proxy) — list: D7c-3 IMV (DONE, e-imv rejected),
  D7g-1, D7g-3, plus the W5-6 three-arm N* sweep.
```

**Composition note for the synthesizer:** D7g-1 attacks the mutation-bearing
ordered-index segment (max() against probe-latency levers; separable only via
W5-3-style mixed-read/write workloads). D7g-3 attacks nothing on the read path
— its value is *pricing* the speculative-recomputation term the composition
model currently carries as unmeasured; if its falsifier lands, the
hypergraph's work-deletion node gains a measured sibling. Nothing in this
wave changes the SYNTHESIS's measured-only portfolio numbers.

---

## TOP-3

1. **D7g-3 — Persistent-structure reuse patterns, adjudicated.** The mission's
   first named gap resolves into a clean two-sided verdict: immutable
   structures are a measured dead lever for hot-loop reads (20–40% lookup
   tax — the read-path lane closes with the same evidence shape as
   D7b-6/D7e-2), but their structural-sharing snapshot/rollback economics
   are the missing *software substrate* for the campaign's
   change-proportional-recomputation thesis — O(1) snapshots with
   no-overhead-when-unused, measured (ICFP'24), and a 1–2 day falsifier that
   would produce the first measured value for the portfolio's unmeasured
   speculative term.
2. **D7g-1 — BS-tree (2025): the division's own composition, published.**
   Gapped nodes + in-node SIMD + compression-with-an-update-story, measured
   1.5–2× over prior best across query/update mixes — the first design that
   joins what waves 3–5 owned only separately, and the live member of the
   cache-line-tree lane the mission named. Single-source flag attached;
   2-day falsifier against the W5-1 bulk-rebuild architecture.
3. **D7g-2 + the closure claim — the design space has no uncovered
   quadrant.** The cache-line-sized-tree lineage (CSS-tree VLDB'99 → BB-Tree
   EDBT'19 → BS-tree 2025) closes the ordered-index hole under one stated
   design rule ("one cache line per tree level" — the ordered-index twin of
   Swiss's one-line-per-probe), and after six waves the hash-table space
   (Swiss / Iceberg / unchained / MPHF-deletion) shows no uncovered point
   for single-core probing. **Division 7 is closed: the remaining work is
   execution — running the designed falsifiers the division never had a
   c-worker to run — not discovery.**

---
*End of report. Entries STAGED for the phase-6 DB editor; nothing merged, no
git commands run, no other files touched.*
