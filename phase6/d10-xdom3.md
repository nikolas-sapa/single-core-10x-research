# D10-xdom (worker 3/6) — Cross-Domain Transfer III: Database-Engine Internals and HPC Techniques Reinterpreted for One Core

**Worker:** W3-D10c (Phase 6, division d10-xdom, slot 3/6). **Date:** 2027-01-01.
**Division scope assigned:** compiled query pipelines (HyPer lineage measured),
vectorized-vs-compiled measured comparisons on single core, adaptive query
processing as runtime specialization, JIT-based hash joins, storage-engine
tricks (LSM compaction avoidance, learned layout), HPC communication-avoiding
algorithms as cache-blocking for one core, performance-portability layer insights.

**Inputs read first (per rules 1):** `AGENTS.md` (full), `FINDINGS_MAP.md` (full),
`phase4/NOVELTY_DB.md` (full), `phase5/NOVELTY_DB.md` (structure + all section
headings + targeted reads of the f7a data-structures block D1–D10, the f2a
managed-runtime block, and grep sweeps over all 2,422 lines),
`phase6/NOVELTY_DB.md` (the merged wave-1 DB — all 877 lines, both reads),
sibling phase-6 reports: `d10-xdom1.md` (full), `d10-xdom2.md` (full),
`d7-data1.md` (skim + deconfliction section), `d7-data2.md` (head + LSM-delta-store
note), `d6-algo2.md` (grep), `f9a/f9b/f9c/f9d_crossdomain.md` (headings), plus the
primary deconfliction source `phase3/lane_algorithm_discovery.md` §1–2 (the
compiled/vectorized section, read in full) and targeted greps of
`optimization_techniques/technique_compendium.md` + `_vol2.md`.

**Method:** 15 successful web searches; 4 HTTP-429 rate-limit responses, each
handled by a 50–60 s backoff and a single-query retry (no hammering, per rule 4).
Primary sources chased to venue/author/DOI where the snippet permitted; claims
that could not be pinned to a primary source are labeled [BLOG]/[SPECULATIVE]
or dropped.

**Output:** this file only. No git commands. Entries **STAGED** for the phase-6
DB editor; nothing merged.

---

## 0. Deconfliction — what I checked and will NOT re-log

This division's assignment overlaps more prior work than any other, so the
checklist is long. Everything below is verified catalogued and **not re-staged**:

- **Vectorized-vs-compiled measured comparison, single core:** already the
  *explicit verdict* of `phase3/lane_algorithm_discovery.md` §1 — Kersten, Leis,
  Kementsietsidis & Neumann, PVLDB 11(11), 2018 ("Everything You Always Wanted
  to Know About Compiled and Vectorized Queries…"): compiled faster ≤74% (Q1),
  vectorized ≤32% (Q9), **the fight is ≤1.7× and "not a lane"**; SIMD on either
  model 1.4–2.3× on realistic queries. My assignment's first two bullets are
  therefore largely settled; what I add is only the *uncatalogued residue* of
  that lineage (entries D10C-01..03), not the comparison itself.
- **HyPer lineage measured:** Kemper & Neumann ICDE 2011; Umbra "Tidy Tuples and
  Flying Start" (VLDB Journal 30, 2021, µs-class compilation latency) — both
  cited in phase3 §1. Not re-logged; D10C-02 extends the lineage only where it
  is genuinely new (adaptive specialization, JITHub 2026).
- **Engine-class switch:** DuckDB vs SQLite 3–50× [MEASURED] (Gaffney et al.,
  PVLDB 15(11), 2022) and the generic "DuckDB-class engine switch" (phase4
  compendium list). Not touched. The X100 entry below (D10C-07) is an
  *amendment* to this entry's mechanism column (materialization *grain*), not a
  restatement.
- **Vectorized hash joins / AMAC / DuckDB probing** — phase3 lane §7/appendix;
  Polychroniou et al. — catalogued. Not touched.
- **Adaptive query processing generically:** phase4 D6 **dropped** "adaptive QE
  (reduces to JIT/PGO)". I respect that drop: no entry below re-litigates it as
  a standalone lane. D10C-02 stages only the *measured 2018–26 specialization-
  ladder evidence* the drop never had, and D10C-03 stages the copy-and-patch
  *compilation-machinery* enabler — both extensions with cross-references to the
  drop, not re-openings.
- **Hash-table design space:** Swiss/F14 metadata-first (f7a D1), Iceberg/IcebergHT
  (f7a D2), unchained dense-key tables (d7-data1 D7D-1), MultiTable (D7D-2),
  funnel/elastic hashing (D7D-4) — the entire probe-side space is catalogued with
  the binding max() composition note. No hash-join *structure* entry below.
- **Learned layout (index side):** Qd-tree learned data layout (f7a D9),
  "B-Trees Are Back" adaptive node layouts (f7a D8), learned-lookup class killed
  (phase3 rebuttal), PGM/ALEX error-bounded (phase4 D5). D10C-05 stages the
  *storage-engine* learned-layout continuum (LSM-bush), which is a different
  mechanism (compaction layout, not lookup layout) and cross-links to Qd-tree
  rather than duplicating it.
- **Zone maps / bitmap / rank-select / Elias-Fano / ALP-FastLanes/BitWeaving /
  FSST** — f7a D3/D4, d7-data2 E1, phase3 compressed-execution lane. Not touched.
- **Incremental computation / change-proportional recomputation**
  (differential dataflow, Adapton, DBToaster-class) — catalogued (phase3 cost
  tables). Not touched. (DBToaster's push-based compiled pipelines are subsumed
  by that entry.)
- **Blocking/tiling generic** — compendium row A2, "2–30× cache-bound, PROVEN".
  D10C-06 adds only what A2 lacks: the *lower-bound theory* and the
  beyond-blocking CA members, argued explicitly in that entry.
- **Managed-runtime JIT cycles and the "portable-implementation tax"** — f2a
  (phase5, "JIT compilation cycles stolen from the single measured core",
  managed floor 1.1–1.5×/2–10×). D10C-08's portability entry is the
  *framework-level* (Kokkos/RAJA) measurement of the same tax on a different
  axis, cross-linked, with different evidence.
- **Software pipelining / modulo scheduling, occupancy rule, packing** —
  d10-xdom2 D10B-01/02/03. Not touched (my entries cross-link where relevant).
- **Hyperscan regex automata** — d6-algo2-8. Not touched.

Nothing staged below duplicates any of the above; every overlap is used as a
cross-link.

---

## 1. Staged novelty entries

### D10C-01 — Relaxed operator fusion: staged materialization points inside compiled query pipelines

- **Staged by:** d10-xdom3. **Label:** [MEASURED, in-paper, single-core components]. **Tier:** T1/T2.
- **Mechanism.** Full fusion (every operator inlined into one compiled pipeline)
  and full materialization are both dead ends; the measured optimum is *staged
  fusion*: the compiled pipeline inserts explicit staging points where a small
  batch of intermediates is materialized so that (a) the next segment can
  vectorize, (b) prefetching can run ahead of the join build, and (c) the
  compiled code stays branch-light. This is the DB-engine rediscovery of the
  campaign's batch-decoupling + occupancy rules — **published before our laws
  and measured on our exact bottleneck class** (scan→filter→aggregate→join).
  It is also the DB-engine statement of the X100 lesson (D10C-07): materialize
  *vectors, never columns/tuples*.
- **Evidence.** Menon (CMU), Pavlo et al., *"Relaxed Operator Fusion for
  In-Memory Databases: Making Compilation, Vectorization, and Prefetching Work
  Together At Last,"* SIGMOD 2022: staged fusion **reduces execution time of
  OLAP queries by up to 2.2×** over the fully-fused compiled baseline and is
  **up to 1.8× over other in-memory DBMSs**; the mechanism is exactly
  compilation × vectorization × prefetching *composition*, i.e., an external
  partial replication of our interaction-graph composition questions. Note the
  attribution fix: this paper is Menon/Pavlo (CMU), *not* Fent/Neumann — my own
  first recall was wrong and search corrected it.
- **Novelty vs the DBs.** Phase3 catalogued the engine switch and the SIMD
  primitives (1.4–2.3×); nobody staged *where materialization points belong
  inside a fused compiled pipeline* — the composition answer for the scan-join
  family, from a paper whose title is literally the composition problem.
- **Single-core applicability.** Total — the 2.2× is single-query, single-thread
  scan/filter/aggregate/join pipelines; no parallelism anywhere in the design.
- **Honest gain band.** On an *already* compiled+vectorized engine: the
  remaining staged-vs-fused delta is the 2.2× band on the specific query shapes;
  on the campaign's hand-written kernels the transferable knob is the staging
  granularity, already priced by D10B-03's occupancy inequality → expect the
  **max() class**, not additive. Portfolio role: third-party composition
  evidence for the interaction graph, and a named prior art for any "fuse
  everything" assumption.
- **Implementation cost.** Low to falsify; medium to adopt (staging is a
  buffer-plus-bounds-check inside an existing fused loop).
- **Cheapest falsification experiment (1 day).** In `hashjoin_variants.c`, add a
  staged variant of the batch16 pipeline: materialize an intermediate vector of
  probe results between the probe and the payload fetch, sweep the staging
  width {16…2048}. Kill: if no staging width beats plain batch16 by ≥5% on the
  DRAM-resident configuration — then staged fusion is subsumed by our batch
  sweep on our kernels, and the entry demotes to "external corroboration only."

### D10C-02 — The specialization ladder, measured: adaptive execution of compiled queries (interpret→compile→switch), JITHub 2026

- **Staged by:** d10-xdom3. **Label:** [ACADEMIC, in-paper measured; JITHub numbers author-reported, baseline-flagged]. **Tier:** T2 (T1 for short-lived-query workloads).
- **Mechanism.** Reframed per the assignment: adaptive query processing is
  **runtime specialization with a cost model on the ladder rungs** — run an
  interpreted (LLVM-IR bytecode) pipeline immediately at interpreter speed,
  compile in the background, switch per query segment (even mid-plan) when the
  remaining work amortizes compilation. The unit of adaptivity is *when to pay
  for specialization*, not which plan. Kohn, Leis & Neumann, SIGMOD 2018
  ("Adaptive Execution of Compiled Queries," Umbra's precursor): interpretation
  of compiled IR gives sub-ms first-token latency while masking 100s-of-ms LLVM
  compilation for short queries; Flying Start (VLDB J 30, 2021) cut the
  compilation side to µs–ms with a fast backend.
- **Fresh measured evidence (2026):** **JITHub** (arXiv:2612.37907, "An
  Adaptive, Low-Latency, and Portable Query Compilation Framework"): adaptive
  runtime-statistics-guided compilation gives **3.05× over PostgreSQL on JOB,
  2.05× over DuckDB on JOB, 1.65×/1.08× on DSB** — the DuckDB arms are the
  honest ones (modern engine baseline); the PostgreSQL arms are
  baseline-embedded (JOB is Postgres-hostile; same audit class as
  GraphBLAS-vs-RedisGraph, F3).
- **Novelty vs the DBs.** Phase4's drop of "adaptive QE" was a mechanism
  prediction ("reduces to JIT/PGO") with zero numbers attached; neither that
  drop nor any phase records the *measured* ladder (interpreter-rung cost,
  switch policy, per-segment granularity) or the 2026 JITHub numbers. This
  entry banks the measured residue and explicitly leaves the phase4 drop
  standing for "adaptive plan selection" (Eddy-class) — that part stays dropped.
- **Single-core applicability.** Total for the mechanism (one stream
  interpret→switch); **flag:** *background compilation threads* violate strict
  one-core purity if counted; in single-core accounting the compilation cost is
  paid serially and the ladder still wins whenever remaining work > compilation
  cost — the policy is exactly our amortization mathematics (same shape as the
  JIT-ladder catalogued in f2a's managed-runtime floor, but for query kernels).
- **Honest gain band.** vs PostgreSQL-class interpreted engines: 2–3× on
  complex-query workloads [MEASURED, baseline-embedded]; vs DuckDB-class modern
  engines: **1.0–1.3×** (JITHub 2.05× on JOB is the optimistic edge; 1.08× on
  DSB is the honest central estimate) [AUTHOR-REPORTED]. T3: the ladder is a
  latency-model entry, not a throughput multiplier.
- **Implementation cost.** High to adopt (interpreter rung + switch policy);
  low to falsify (read JITHub's methodology; the DuckDB arm is the falsifier).
- **Cheapest falsification experiment (½ day, no build).** Extract JITHub's
  DuckDB-on-JOB per-query table; recompute the 2.05× geomean excluding queries
  where DuckDB's own adaptive mode was already in play; if the residual is <5%
  on a modern baseline, demote the entry to "adaptive = compilation-latency
  masking only" and keep Kohn'18 as the sole mechanism citation.

### D10C-03 — Copy-and-patch compilation: the µs-class JIT that removes the compilation-latency objection — measured on hash joins

- **Staged by:** d10-xdom3. **Label:** [ACADEMIC (OOPSLA) + BLOG (DB deployment numbers — do not bank the blog at face value)]. **Tier:** T2 enabler / T3-adjacent.
- **Mechanism.** Pre-compile binary *stencils* (machine-code fragments with
  holes); instantiation = memcpy + patch 3–4 immediates — native-quality code
  in **~10 µs/query-plan-segment class** (order: 1 ms/Kb of bytecode [BLOG]).
  This is the missing middle between Kohn'18's slow-LLVM ladder and
  interpretation: it makes *JIT-specialized hash joins* payable even per-segment
  on short queries — specialization of the probe kernel per key-width/hash/
  partition count without LLVM's 100s-of-ms.
- **Evidence.** Xu & Kjolstad, *"Copy-and-Patch Compilation,"* OOPSLA 2022
  (PACMPL 6(OOPSLA1), doi:10.1145/3485513, arXiv:2011.13127): the algorithm and
  its SQL/bytecode targets [ACADEMIC]; the same lineage now ships in Python's
  specializing interpreter and was applied to database joins: Cognica's 2026
  engineering blog reports **2–4× faster hash/nested-loop joins and 5–10× on
  stored procedures** at sub-ms compilation [BLOG, vendor, unreviewed — flag].
  The OOPSLA paper itself demonstrates SQL-query stencils including hash-join
  code and reports TPC-H-scale compilation throughput [ACADEMIC, in-paper].
- **Novelty vs the DBs.** The DB has JIT specialization (compendium SW8,
  V8-class, 5–50× vs interpreter) but nothing on *compilation-latency
  engineering* as the enabler of per-segment JIT kernels; the campaign's
  BatchedDependentLoad and DBT-as-optimizer designs both assumed specialization
  is either AOT or too slow to pay per segment. Copy-and-patch is the measured
  refutation of that assumption (stencil instantiation is memcpy-class).
- **Single-core applicability.** Total — the mechanism is memcpy+patch on the
  one thread; compilation latency here is µs, i.e., payable inline (unlike
  D10C-02's background-compile flag).
- **Honest gain band.** vs interpreted/slow-compiled segments: the Cognica
  2–4× join figure is plausible-but-unbanked [BLOG]; honest band **1.5–3× on
  segments currently paying interpretation or stale-code penalties; ~1.0× on
  segments already running hand-written kernels** — our kernels *are*
  hand-specialized, so the campaign-relevant role is T3 (DBT/JIT layer for
  legacy binaries) and the BatchedDependentLoad substrate.
- **Implementation cost.** Medium (stencil library must be built per-ISA); low
  to evaluate on existing open stencil libs (Python's copy-and-patch stencils).
- **Cheapest falsification experiment (1 day).** Microbench: hand-written hash
  probe vs copy-and-patch-instantiated stencil of the same loop (steal the
  stencils from any open implementation), single core, EV-1 paired. Kill: if
  stencil code >15% off the hand-written kernel, the "native-quality in µs"
  claim dies and with it the per-segment-JIT premise.

### D10C-04 — LSM compaction avoidance reinterpreted: reclaiming the single core from an invisible second consumer

- **Staged by:** d10-xdom3. **Label:** [MEASURED, multiple independent papers]. **Tier:** T1 (storage-engine workloads), T2-narrow.
- **Mechanism.** In an LSM store, compaction is a *second, hidden consumer of
  the same CPU*: merging/sorting rewrites every byte up to **40× (write
  amplification, measured in leveling-class LSMs)**, so on one core the
  foreground thread either loses cycles to background compaction or stalls on
  write stalls. The compaction *policy* — not the data structures — decides how
  much of the one core the store spends on maintenance. Reinterpretation for
  the campaign: this is a **bandwidth/CPU-budget policy lever** of exactly the
  shape of our saturation law — WA reduction converts directly into foreground
  cycles on the single core.
- **Evidence (three independent measurements).**
  1. **Dostoevsky** (Dayan, Idreos, Stratos/Radovanović/Karamanolakis, PVLDB
     11(10), 2018): leveling runs WA as high as 40×; **Lazy Leveling** and the
     Fluid design strictly dominate prior designs in the WA/RA/space trade;
     measured end-to-end on RocksDB-class workloads. [MEASURED]
  2. **WiscKey** (Lu et al., FAST 2016): key–value separation removes values
     from the merge path — **10–66× lower write amplification** vs LevelDB on
     YCSB-class workloads. [MEASURED]
  3. **"Rethinking The Compaction Policies in LSM-trees"** (Wang, Qiu, Yuan,
     Zhang, SIGMOD 2025, PACMMOD 3(3) art. 207): a dynamic-programming
     compaction *planner* that treats compaction as a throughput investment
     under a CPU budget reaches **1.5–3× the average query throughput of
     leveling and up to 1.8× of lazy leveling, while spending ~0.18 of a single
     core on compaction vs ~0.62 for leveling** (their Fig. 1). This is the
     sharpest single-core statement in the literature: two-thirds of a core
     reclaimed by policy alone. [MEASURED]
- **Novelty vs the DBs.** Zero LSM entries exist anywhere in phases 1–6 (the
  only "compaction" hits are Mesh/Halde *heap* compaction, f2a lane — a memory
  footprint lever, different mechanism). "Learned layout" assignments went to
  index-side Qd-tree. The storage-engine lane is genuinely unscouted.
- **Single-core applicability.** Total — the SIGMOD'25 planner's own framing is
  a *per-core CPU budget*; no parallelism required, and the win shrinks nothing
  at one core (it is largest at one core, where the 0.44-core compaction share
  is taken from the only thread). **Flag:** WA numbers were measured with
  SSD/I-O framing; the CPU-cycle share (0.18 vs 0.62 cores) is the
  single-core-transferable constant and is the number to trust.
- **Honest gain band.** Foreground throughput 1.5–3× vs leveling-class default
  policies on write-heavy storage workloads [MEASURED, RocksDB]; ~1.0× on
  read-only analytics (no compaction to avoid); the 66× WiscKey WA figure is an
  I/O metric — the CPU-side honest band is the 0.18-vs-0.62-core constant.
- **Implementation cost.** High to adopt in full (planner); trivial to falsify
  (read + RocksDB config sweep).
- **Cheapest falsification experiment (½ day).** RocksDB (or the campaign's KV
  microbench): leveled vs universal/FIFO vs size-tiered compaction under a
  write-heavy YCSB-A mix, one core pinned, measure foreground throughput +
  `compact` CPU seconds. Kill: if foreground delta <10% when compaction CPU
  share is capped at the measured 0.18/0.62 constants — then the WA→cycles
  conversion does not hold at this scale.

### D10C-05 — LSM-bush: the *storage-engine* learned-layout continuum (Qd-tree's sibling on the compaction side)

- **Staged by:** d10-xdom3. **Label:** [MODEL (analytic cost model) + SIMULATED (evaluated against the model, not on a production store)]. **Tier:** T2-narrow.
- **Mechanism.** Between the two poles of the LSM design space (leveling: one
  sorted run per level, low read amplification, WA up to 40×; tiering: many
  runs, low WA, high read cost), **LSM-bush** (Dayan & Idreos, SIGMOD 2019,
  "The Log-Structured Merge-Bush & the Wacky Continuum") places an exponential
  fanout *within* each level — the bottom level is leveled, upper levels
  increasingly tiered — yielding a **layout continuum** chosen by a worst-case
  cost model, with WA O(C + log log N / F) vs O(C + L) for classical trees.
  It is "learned layout" for the *write path*: the layout is solved from the
  workload cost model rather than hand-picked, the storage-engine sibling of
  Qd-tree's read-path partitioner.
- **Novelty vs the DBs.** f7a D9 catalogued Qd-tree (read-path learned
  layout); no entry covers write-path layout optimization or the WA/RA
  continuum formalism. Dostoevsky (D10C-04) is the *design-space* paper;
  LSM-bush is the *continuum/optimization* completion — cross-linked, not
  duplicated.
- **Single-core applicability.** Total — layout choice, not parallelism; the
  WA reduction converts to foreground cycles exactly as in D10C-04.
- **Honest gain band.** The paper's wins are model-based projections + microbench
  validation [SIMULATED]; the measured relatives (Lazy Leveling, Dostoevsky's
  Fluid) bound the honest end-to-end band at **1.2–2× foreground on write-heavy
  mixes vs leveled defaults** [MEASURED via the Dostoevsky family]. T1-only.
- **Cheapest falsification experiment (½ day, piggybacks D10C-04's rig).** Same
  RocksDB sweep, add `level_compaction_dynamic_level_bytes` +
  per-level size ratios emulating a bush profile; kill if the bush profile's
  foreground throughput is not within 10% of the SIGMOD'25 planner's — then the
  continuum formalism adds nothing over the planner and folds into D10C-04.

### D10C-06 — Communication-avoiding algorithms reinterpreted: the *theory completion* of cache-blocking, plus s-step Krylov as a beyond-blocking member

- **Staged by:** d10-xdom3. **Label:** [THEOREM (lower bounds) / ACADEMIC (measured, mostly parallel — single-core transfer flagged)]. **Tier:** theory + T1-conditional.
- **Mechanism.** The HPC "communication-avoiding" program is the formal
  version of cache-blocking: (a) **lower-bound side** — Hong & Kung's red-blue
  pebble game (1981) and Ballard–Demmel–Holtz–Schwartz (SPAA/IPDPS 2009–2011
  lineage) prove any conventional O(n³) matmul must move **Ω(n³/√M) words**
  between slow and fast memory, and the **3D algorithm matches this bound** —
  i.e., for matmul, blocking is *provably optimal* and the only remaining
  question is constant factors (which the BLIS packing entry, D10B-02, owns).
  (b) **Beyond-blocking side** — **s-step Krylov methods** (Hoemmen, Berkeley
  EECS-2010-37; Carson et al.) restructure CG/GMRES to generate s Krylov basis
  vectors per matrix read: **s SpMVs + one Gram–Schmidt pass instead of s
  full per-iteration passes**, cutting passes over the (bandwidth-expensive)
  matrix by ~2× per s and global reductions by O(s). CA-GMRES measured
  **2.23×–4.1×** on HPC platforms [ACADEMIC, parallel rigs].
- **Novelty vs the DBs.** Compendium row A2 owns blocking as a *practical*
  lever with no theory attached: the DB contains **no I/O-lower-bound entry
  and no s-step member** — i.e., no way to answer "is this blocking already
  optimal or is there slack?" The campaign's blocking verdicts (2–30×,
  PROVEN) can now be graded against a floor, and the s-step member is a
  *traffic-reduction* lever that is not a tiling (it changes the algorithm's
  memory-pass structure — the same axis as D10-04's active-set split).
- **Single-core applicability.** (a) Theory: exact — the Hong-Kung model *is*
  one processor with a cache of size M. (b) s-step: mechanism is per-core
  (fewer matrix passes), but **flag:** all measured headline numbers are
  multi-core/GPU; on one core the honest expectation is the traffic reduction
  (~2× fewer matrix passes) *times* numerics risk: monomial bases lose
  orthogonality (mitigated by Chebyshev basis) — treat single-core gains as
  **1.1–1.4× on bandwidth-bound sparse-iterative segments [SPECULATIVE until
  measured]**, and potentially ≤1.0× where the extra basis-maintenance flops
  dominate.
- **Honest gain band.** Theory entry: no ×, but it caps/prices A2's blocking
  claims (matmul blocking at the floor ⇒ any residual gain must come from
  constants: packing (D10B-02), not more blocking). s-step: 2.23–4.1×
  [MEASURED, parallel rigs — de-rate to 1.1–1.4× single-core, SPECULATIVE].
- **Implementation cost.** Low for the falsifier; medium to adopt (basis
  maintenance code).
- **Cheapest falsification experiment (1 day).** Conjugate gradient on the
  campaign's Laplacian-class workload (the one F9B-3's falsifier already
  uses — shared harness): classic CG vs 2-step Chebyshev-basis s-step CG, one
  core, DRAM-resident matrix, count matrix passes + wall time at matched
  tolerance. Kill: if the s-step variant's pass reduction does not survive
  end-to-end (≤1.0×) — then the lever is parallel-communication-only and the
  entry reduces to the theory half.

### D10C-07 — The MonetDB→X100 materialization-grain lesson: the abandoned *vectorized but fully-materializing* engine (graveyard amendment)

- **Staged by:** d10-xdom3. **Label:** [MEASURED, in-paper]. **Tier:** graveyard amendment to the catalogued engine-switch entry.
- **Mechanism.** MonetDB v4 (the 1990s BAT model) was *already* columnar and
  vectorizable — and was abandoned anyway, because it **fully materialized
  every intermediate operator result**; X100 (Boncz, Zukowski, Nes, CIDR 2005)
  kept the columnar+vectorized substrate and changed only the
  *materialization grain* (vectors-in-CPU-cache staging instead of
  whole-column BATs) and the primitive pipelining — measured **10–100× faster
  than the previous MonetDB technology and commercial DBMSs** on TPC-H 100GB,
  explicitly attributed to cache/bandwidth avoidance of intermediate
  materialization. The mechanism the graveyard records: **materialization
  grain is a first-order performance axis inside an engine class, not just
  between classes** — the DB's "engine switch" entry implicitly bundles it.
- **Novelty vs the DBs.** Phase3 §1 catalogued row-interpreter→vectorized
  (Kersten) and engine-class switch (DuckDB/SQLite); the *materialization-grain
  axis* (tuple vs vector vs column staging) appears nowhere, nor does the
  MonetDB-v4 abandonment as the measured failure mode of the wrong grain.
  Cross-links: it is the DB-engine instance of the campaign's batch-decoupling
  law (staging buffer = batch), and d10-xdom2's D10B-03 occupancy inequality
  (footprint per staged item × items ≤ cache) predicts exactly where X100's
  vector size sits.
- **Single-core applicability.** Total — the 10–100× class is single-thread
  scan/join work on 2005 hardware; the axis (grain of intermediates) is pure.
- **Honest gain band.** No new × (subsumed: the axis is already inside the
  measured batch/staging results); value = (a) external 2005 replication of
  the staging-grain law, (b) a graveyard warning for any "materialize
  intermediates for simplicity" proposal in the portfolio.
- **Cheapest falsification experiment (hours).** None needed as an amendment;
  optionally, in the D10C-01 staged-fusion falsifier, add a
  whole-column-materialization arm — if it does not lose ≥2× to the staged
  vector arm at DRAM-resident sizes, the grain claim is mispriced.

### D10C-08 — Performance-portability layers: the measured insight is *layout-discipline enforcement at zero abstraction cost*, not the frameworks

- **Staged by:** d10-xdom3. **Label:** [MEASURED, third-party evaluations]. **Tier:** methodology / T2-narrow.
- **Mechanism.** A decade of Kokkos/RAJA evaluations converges on one result:
  the *framework overhead* on CPU backends is small and the *performance
  variance* across a port comes almost entirely from **memory-layout and
  mapping policy** (Kokkos `View` layout, execution-space × memory-space
  pairing): measured overheads of **~0–5% vs hand-optimized OpenMP in the best
  ports, ~14% typical vs plain OpenMP, and up to ~2× for the naive RAJA
  path** (Artigues et al., Concurrency Computat.: Pract. Exper. 2020, PIC code;
  TeaLeaf mini-app evaluations, SC15 poster lineage). The frameworks win by
  making layout a *first-class, searchable parameter* — the same discipline the
  campaign's layout law demands, enforced by API shape rather than by
  programmer virtue.
- **Novelty vs the DBs.** Nothing in any phase logs performance-portability
  layers; the transferable content is not "use Kokkos" but: (a) a measured
  bound on abstraction cost (0–14%) that licenses adding a layout-policy
  abstraction layer *inside* the campaign's kernels without paying the
  portable-implementation tax f2a catalogued for managed runtimes (cross-link:
  same tax, framework axis, evidence different); (b) the design rule
  "layout policy must be a runtime-searchable parameter" — directly feeds
  D11-7's representation-switch search (an agent sweeping layout policies is
  exactly how Kokkos ports get tuned).
- **Single-core applicability.** Total — CPU-backend numbers are single-core
  in the Artigues evaluation where serial paths were measured; flag that the
  TeaLeaf-class evaluations are often OpenMP-multithreaded — the *overhead*
  numbers transfer, the *speedup* numbers do not. [flagged inline]
- **Honest gain band.** No standalone × (methodology): it prices the cost of
  the abstraction the portfolio should use (≤14%) and predicts where naive
  abstraction loses (2× — the RAJA naive-path number as the caution).
- **Cheapest falsification experiment (½ day).** Template-parameterize the
  layout of the E2f hash-join working set (SoA/AoS/interleaved) behind a
  compile-time policy; verify -O2 codegen is bit-identical to the hand-written
  variants (zero-overhead check) and that a runtime policy switch costs <2%.
  Kill: if abstraction costs >5% on the hot loop — then hand-written per
  layout remains mandatory and the entry is a negative note.

---

## 2. Dropped / unverifiable threads (honesty ledger)

- **"Copy-and-patch hash join 2–4×"** — the only source carrying the number is
  the Cognica vendor blog (2026); no peer-reviewed DB paper found carrying
  measured hash-join copy-and-patch numbers (the OOPSLA'22 paper demonstrates
  the mechanism and compilation throughput, not an audited join-speedup
  table). Kept in D10C-03 with the [BLOG] flag; the join number is **not
  banked**.
- **Fent/Neumann authorship of relaxed operator fusion** — my initial recall;
  search corrected it to Menon/Pavlo (CMU). Recorded so nobody re-misattributes.
- **TRIP (VLDB 2020, "Taming Write Amplification in LSM-based Storage
  Systems")** — exists (arXiv:2007.12805) but my searches returned only
  secondhand/derived numbers (2–10× class, unattributed); per rule 2 I did not
  bank a specific factor — carried as a supporting citation in D10C-04
  without numbers.
- **"JIT hash joins" as a distinct technique beyond copy-and-patch + compiled
  engines** — no dedicated primary paper found under that exact name (3 query
  variants); the mechanism class is fully covered by D10C-03 + catalogued
  Kersten'18. Dropped as a separate entry rather than invented.
- **CedarDB ("fastest database you've never heard of")** — VC-blog-level,
  no accessible measured tables; dropped per source-quality rules.
- **Communication-avoiding symmetric Gauss-Seidel / TSQR as separate entries** —
  measured evidence is parallel-machine; the single-core transfer would be a
  second SPECULATIVE instance of D10C-06(b) with no independent anchor;
  folded into D10C-06 rather than staged separately.
- **Patent sweep (compiled query plans 1990–2010)** — the failed s1 worker's
  lane; no patent was verified this session within search budget; noted for
  the relaunch queue, no claims made.

## 3. Cross-links for the phase-6 DB editor (no double-counting)

- D10C-01 ↔ D10B-03 (occupancy rule) and phase4 D7 (batch laws): staged fusion
  is the third-party measured instance of the same composition question.
- D10C-02 ↔ phase4's "adaptive QE reduces to JIT/PGO" drop: drop stands for
  plan-selection; this entry banks the measured specialization *ladder*.
- D10C-03 ↔ D10C-02 and phase4 D4 (BatchedDependentLoad / DBT-as-optimizer):
  copy-and-patch is the µs-class instantiation substrate for both.
- D10C-04/05 ↔ f2a (allocators) and D8-OS entries: different consumer of the
  same one core (background maintenance vs kernel faults); the 0.18-vs-0.62
  core constant is the storage-engine analogue of D8-OS-5's shootdown noise.
- D10C-05 ↔ f7a D9 (Qd-tree): read-path vs write-path learned layout, one
  cross-link, no duplication.
- D10C-06 ↔ compendium A2 (blocking) and D10B-02 (packing): the theory floor
  for both; s-step is the only member beyond tiling.
- D10C-08 ↔ f2a portable-implementation tax and D11-7 (representation-switch
  search): prices the abstraction, feeds the search loop.

## 4. Single-core purity ledger

- Fully pure: D10C-01, D10C-04, D10C-05, D10C-06(a), D10C-07.
- Pure with inline flags: D10C-02 (background-compile thread must be paid
  serially in single-core accounting), D10C-03 (pure), D10C-06(b) (measured
  evidence is parallel-rig; transfer SPECULATIVE), D10C-08 (some cited
  evaluations multithreaded; overhead numbers transfer, speedups do not).
- No entry requires GPU/accelerator/multicore to function; the flagged ones
  have their evidence base outside the constraint, which is stated.

## 5. Search log (15 successful, 4 rate-limited retries)

1. Relaxed operator fusion (Menon/Pavlo SIGMOD'22) → D10C-01.
2. JIT hash joins / query compilation → D10C-02/03 leads (JITHub, copy-and-patch, Mutable).
3. LSM compaction/write amplification (Dostoevsky, compaction design space) → D10C-04.
4. Adaptive query processing / runtime specialization → D10C-02 (Kohn'18, JITHub).
5. "Adaptive Execution of Compiled Queries" details → D10C-02.
6. Copy-and-patch compilation primary sources → D10C-03.
7. LSM-bush learned layout → D10C-05. *(after 429×2 + backoff)*
8. s-step Krylov measured → D10C-06(b). *(after 429 + backoff)*
9. Kokkos/RAJA overhead evaluations → D10C-08.
10. WiscKey WA numbers (FAST'16 correction from my OSDI misremember) → D10C-04.
11. TRIP VLDB'20 numbers → secondhand only; no numbers banked.
12. SIGMOD'25 compaction planner identification ("Rethinking The Compaction
    Policies in LSM-trees", 1.5–3×, 0.18 vs 0.62 cores) → D10C-04. *(after 429 + backoff)*
13. 3D matmul / Hong–Kung lower bound → D10C-06(a).
14. X100 vs MonetDB measured numbers → D10C-07.
15. Kohn'18 overhead specifics → qualitative only; no unbanked numbers.

---

## 6. TOP-3 strongest findings

1. **D10C-04 — LSM compaction avoidance as single-core cycle reclamation
   [MEASURED, three independent papers].** The SIGMOD 2025 compaction planner
   reclaims ~0.44 of the one core (0.18 vs 0.62 cores on compaction) and
   delivers 1.5–3× foreground throughput vs leveling defaults — the sharpest
   "the single core has an invisible second consumer" result in any
   literature, in a lane (storage engines) with zero entries anywhere in the
   campaign's catalogues. Half-day falsifier on a stock KV store.
2. **D10C-01 — Relaxed operator fusion [MEASURED, SIGMOD 2022].** Up to 2.2× on
   the scan→filter→aggregate→join pipeline by choosing *where to stage
   intermediates* inside a fully compiled engine — third-party, published,
   single-core evidence that the composition of
   compilation×vectorization×prefetching is decided by staging granularity,
   i.e., an external partial replication of our measured interaction laws, and
   the named prior art for any "fuse everything" proposal.
3. **D10C-06 — Communication-avoiding theory as the floor under cache-blocking
   [THEOREM + ACADEMIC].** Hong–Kung/Ballard lower bounds give the campaign
   its first I/O-optimality criterion for blocking (A2's 2–30× verdicts can be
   graded against a provable floor), plus one beyond-blocking member (s-step
   Krylov) whose single-core transfer is honestly labeled SPECULATIVE with a
   one-day shared-harness falsifier.

---

*End of report. Entries STAGED for the phase-6 DB editor; nothing merged, no
git commands run, no other files touched.*
