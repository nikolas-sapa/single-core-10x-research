# Phase 3 Lane Report: Incremental / Self-Adjusting Computation

Lane: Incremental algorithms (differential dataflow, Adapton/self-adjusting
computation, incremental view maintenance, incremental compilers, memoization
hardware lineage). Context: `phase2/SYNTHESIS.md` §3.5 made
"change-proportional recomputation" a first-class mechanism and §3/C3 made the
**algorithmic multiplier ≥4.4–5.6× load-bearing** for any 10× suite claim. This
lane's job is to stress-test that multiplier with measured end-to-end numbers,
count the state/setup/update/validation costs, and find the realistic change
fraction in real workloads.

Evidence legend: [MEASURED] = numbers measured by the cited system's authors on
that system; [REPLICATED] = independently reproduced; [ACADEMIC] = peer-reviewed
result used qualitatively; [SIMULATED]/[MODEL]/[SPECULATIVE] as usual. T1 =
single workload, T2 = representative suite, T3 = legacy binary.

---

## 0. Executive summary

1. **The incremental family is real, measured, and shipping — but its gains are
   workload-conditional, not a core speedup.** End-to-end wins of 67× (rustc
   edit-rebuild, 26.1 s → 0.39 s [MEASURED]), ~290–1500× (Naiad maintaining
   connected components of the Twitter mention graph under 1 s of updates:
   24.4 ms vs 7.1–36.4 s per round [MEASURED, 8 cores]), and ~100× (timely
   dataflow progress-tracking fix, 350 ms → 4 ms per idle round on 1 M operators,
   1 worker [MEASURED]) all exist *in production-grade systems*. Every one of
   them is a win against a **recompute-from-scratch baseline on an update-heavy
   workload**. The same systems lose money against batch baselines when the
   change fraction is high or when only one update ever happens.

2. **The binding cost is the *validation floor*, not recomputation.** Dependency
   tracking has three priced components, and the literature prices all of them:
   (a) *from-scratch slowdown* of instrumented code: **~3.5× average (up to
   ~8.8× with GC)** for classic self-adjusting computation [MEASURED, Acar et
   al. ABBT06]; memory **13–20×** on Adapton's hardest benchmark (13.03× speedup
   bought with 19.97× memory on Chordata) [MEASURED]; (b) *per-node propagation
   cost*: **~30 ns/node** in Jane Street's Incremental — a 1 M-node graph costs
   ~30 ms to stabilize *even when nothing changed* [MEASURED]; (c) *recompute
   you can't avoid*: LINVIEW proved delta queries can be **as expensive as the
   original query** for non-linear SQL [ACADEMIC], and DBSP gives the same
   worst-case complexity for incremental and non-incremental evaluation of many
   operators [ACADEMIC]. Early cutoff (rustc/Salsa red-green + backdating) cuts
   (c) but not (b); durability tiers (rust-analyzer) attack (b) by tiering
   change frequency.

3. **A credible 4×+ *class* opportunity exists, but it is a T1/T2-conditional
   multiplier, not a suite-wide one.** The class = *update-heavy re-execution of
   an expensive computation*: edit-compile loops, IDE semantic analysis, build
   graphs, interactive/streaming views, online combinatorial algorithms, risk
   dashboards. It contributes **~1.0× on batch suites (SPEC-style) and ~1.0× on
   T3 legacy binaries** (hardware memoization's measured contribution there is
   10.6–22.8% avg / ≤36% max on SPEC CPU95 [MEASURED, Kamiya PDCAT 2009]) —
   so the lane does **not** rescue the 10× claim on the *current* T2/T3
   definitions. It *does* support the synthesis position that the 10× must be
   algorithm-first: if the workload model includes a maintenance/update phase
   (which real analytics, build, and IDE workloads have), the incremental
   multiplier is the strongest measured algorithmic lever in the portfolio.

---

## 1. The end-to-end cost model (what "incremental" actually charges)

Write the total cost of answering an update as:

```
T_update = T_track (build/maintain dependency structure, amortized over N updates)
         + T_validate (walk/check memo table to see what changed — paid even when nothing recomputes)
         + T_recompute (work on the changed fraction f)
         + T_memory (extra footprint, GC pressure, cache pollution)
vs.  T_batch = cost of full recomputation.
```

Measured values for each term, per system:

| Term | System | Measured cost | Source |
|---|---|---|---|
| T_track (from-scratch slowdown) | Self-adjusting computation (instrumented C / ML) | **~3.5× avg, ≤~8.8× with GC** vs uninstrumented | Acar, Blelloch, Blume, Tangwongsam, "An Experimental Analysis of Self-Adjusting Computation" (TCS 2006 / ABBT06) [MEASURED] |
| T_track (from-scratch slowdown) | Differential execution (interpreter) | **~10× init** (15 s vs 1.5 s at graph X=150, hash-table state caching) | Kumar, Pacak, Erdweg, "Incremental Computing by Differential Execution," ECOOP 2025 [MEASURED] |
| T_track (memory) | Adapton on Chordata | **19.97× memory** for 13.03× speedup | Hammer et al., PLDI 2014 [MEASURED] |
| T_validate (per-node floor) | Jane Street Incremental | **~30 ns/node** stabilize; 1 M nodes ≈ 30 ms even with zero changes | Jane Street, "Introducing Incremental" (2014 blog) [MEASURED] |
| T_validate (whole-subgraph tiering) | rust-analyzer | **~300 ms** of pure validation on std-lib queries per edit, before any recomputation; eliminated by durability tiers (2023) | rust-analyzer blog, "Durable Incrementality" 2023-07-24 [MEASURED] |
| T_validate + T_track (fingerprinting) | rustc incremental | Fingerprint computation "quite costly … a main reason why incremental compilation can sometimes be slower than non-incremental compilation"; on-disk cache rewrite "a few percent of total compilation time" | rustc-dev-guide, "Incremental Compilation in Detail" [MEASURED, engineering docs] |
| T_recompute (delta ≈ full) | LINVIEW (non-linear SQL) | Delta queries for e.g. ratios/matrices can be **as expensive as the original query** | Koch et al., SIGMOD 2014 [ACADEMIC] |
| T_recompute (worst-case complexity) | DBSP | Incremental evaluation **same complexity class as non-incremental** for many operations | Budiu, McSherry et al., VLDB 2024 [ACADEMIC] |
| T_memory (multi-versioning) | Differential dataflow / Materialize | Arrangements keep keyed multi-version state; compaction bounded at **~2× overhead**, plus 30–50% RAM slack budget for uncompacted history (vendor guidance) | Materialize docs/blog [MEASURED, production guidance] |
| T_memory (delta materialization) | DBToaster | Materializing higher-order delta queries trades **memory for update speed**; choosing what to materialize is the core open trade | Koch, "Do It Fast, Do It Incrementally" (EcoCloud 2013); Ahmad/Koch SIGMOD 2016 batching paper [ACADEMIC] |

**Reading of the table:** the incremental *mechanism* is cheap (nanoseconds per
node) but the *state* is expensive (2–20× memory, 3.5–10× from-scratch
slowdown) and the *validation floor* scales with graph size unless explicitly
tiered. The end-to-end question is therefore never "is f < 1?" but whether

    T_batch  >  T_track/N + T_validate + f · T_recompute + T_memory_cost

holds for the workload's *actual* change fraction f, update count N, and node
cost. Section 3 fills in f from real workloads.

---

## 2. Family-by-family: what was measured, on what baseline

### 2.1 Differential dataflow / Naiad / Timely / Materialize / DBSP

- **Differential dataflow** (McSherry, Murray, Isaacs, Isard, CIDR 2013):
  per-iteration work roughly proportional to the number of *differences* |δAᵗ|,
  not collection size |Aᵗ| [MEASURED, their prototype]. On the Twitter mention
  graph, connected components, 8 cores of a 48-core Opteron: **response to 1
  second of updates in 24.4 ms**, vs **7.1 s** (differential dataflow, full
  24 h horizon) and **36.4 s** (prior incremental dataflow) per comparable
  round; authors explicitly note the *observed* speedup was lower than the
  asymptotic one because "per-iteration overheads become more apparent when
  the amount of work is so small" [MEASURED]. This is the canonical
  change-proportional result — and it is a 290–1500× *per-update response*
  win against its own batch/incremental baselines.
- **Naiad** (Murray et al., SOSP 2013): same evaluation family; maintains SCC
  structure of a 24 h Twitter window at sub-second latency as tweets arrive,
  vs minutes-scale batch recomputation [MEASURED, 16+-node cluster; baseline =
  batch recompute].
- **Timely dataflow in production, single worker** (McSherry, Materialize blog
  "Speeding up Timely Dataflow by 100x," 2024): 1,000 dataflows × ~1,000
  operators on a laptop, 1 worker; advancing time on all inputs when only one
  had updates: **~350 ms/round → ~4 ms/round** after the "wake only if you
  hold a capability" change — i.e., the *control plane* of incremental
  execution was 87.5× of the useful work until it was fixed. The same post
  states the production observation that matters for change fraction: a
  Materialize catalog server runs ~12,000 operators over ~100 dataflows and
  "moment-by-moment most of these are dormant… of the 1,000 things you are
  trying to do, it is not uncommon that only a fraction of them are lighting
  up at any moment" [MEASURED].
- **DBSP** (Budiu, McSherry et al., VLDB 2024; Materialize's current engine
  lineage): automatic incrementalization with correctness theorems; the honest
  ceiling in the paper itself: for many operations incremental and
  non-incremental evaluation are in the **same complexity class**, and
  "significant overheads even when running on a single thread" exist for some
  queries [ACADEMIC].
- **Overhead vs hand-written code**: McSherry's own measurements attribute most
  of differential dataflow's constant-factor loss vs hand-written Rust to
  generic HashMaps and merge aggressiveness, closable with specialized data
  structures (blog posts 2015-09-29, 2017-02-11) [MEASURED].

**Verdict:** measured, shipping, strongest per-update numbers in the field;
constant-factor per-update and per-operator overheads are real but were
engineered down (30 ns/node control plane is the state of the art).
Composition note for the thesis: differential dataflow is *core-agnostic
software* — it runs on one worker — so it stacks with, and is orthogonal to,
the Phase 2 core-side stack (Hermes/AMU/W2).

### 2.2 Self-adjusting computation: Acar → Adapton → demand-driven frameworks

- **Lineage**: Acar et al., ICFP/PLDI 2002+ (SAC, asymptotically optimal update
  propagation); Hammer et al., PLDI 2014 (**Adapton**: composable,
  demand-driven; only demanded results are refreshed; hierarchical demanded
  computation graphs). 2015 follow-up (Hammer et al., "Incremental Computation
  with Names", OOPSLA 2015) fixes naming/thrashing. **ECOOP 2025
  "Incremental Computing by Differential Execution"** (Kumar, Pacak, Erdweg, JGU
  Mainz; ERC AutoInc) embeds change propagation in formal language semantics,
  machine-checked in Rocq, with a differential *interpreter*: order-of-magnitude
  speedups on Bellman-Ford under edge insertions *despite interpreter
  overhead*, stable over 40 consecutive changes (CV ≈ 8%), but **~10×
  initialization cost** (hash-table state caching) that the authors flag as an
  open engineering problem [MEASURED].
- **Costs measured**: from-scratch overhead 3.5× avg / ≤8.8× w/ GC (ABBT06);
  Adapton Chordata 13.03× speedup for 19.97× memory [MEASURED]. Memory
  management line (Hammer et al., ISMM 2008) reduced space 75% while keeping
  constant-factor time overheads [MEASURED].
- **Production descendants**: Meta's **Buck2** build system (2023–) is built on
  incremental-computation primitives (DICE engine); Jane Street's **Incremental**
  (OCaml) runs trading risk dashboards — config changes that restructure the
  computation graph update "efficiently in response to both simple data changes
  and more structural config changes" [PROVEN — shipping]; Jane Street reports
  reimplementing the library **seven times** before the current design
  (tech talk "Seven Implementations of Incremental") — engineering-cost
  evidence for the lane's "setup cost" accounting.

### 2.3 Incremental compilers and IDE analysis (rustc, Salsa, rust-analyzer)

- **rustc incremental compilation** (shipped since 2016): query-based with
  red-green + backdating; persisted on disk. Measured end-to-end: Kobzol's
  longitudinal run on `hyperqueue` (8-core laptop): **clean build 26.1 s vs
  incremental rebuild ~0.39 s** after a small source change (rustc 1.61) —
  ≈ 67× on the edit-rebuild loop [MEASURED]; the same data shows clean builds
  *improved* 1.53× over three years while incremental stayed ~0.3–0.4 s, i.e.
  the incremental floor is already near the disk+startup floor, not the
  recompute floor. Costs: fingerprinting can make incremental *slower* than
  non-incremental for some builds; cache rewrite ≈ a few % of compile time;
  incremental builds are always slower than clean ones when nothing is cached
  [MEASURED, rustc-dev-guide].
- **rust-analyzer / Salsa**: in-memory query graph; measured pain point:
  editing any file triggered ~**300 ms** of *pure validation* over std-lib
  queries (no recomputation at all) until durability tiers split the global
  revision into per-tier version vectors (2023) [MEASURED]. Memory:
  a Salsa port initially at ~2.2 GB RSS before LRU/tier tuning [MEASURED,
  PR #18964]; disk-persisted variants (Rust Glancer/Ajika, 2025) trade speed
  for <100 MB idle RAM [MEASURED, community project].
- **Datalog engines / semi-naive evaluation**: change-proportional fixpoint
  iteration is the oldest member of the family. Soufflé (Scholz et al.,
  "On Fast Large-Scale Program Analysis in Datalog," CC 2016): semi-naive +
  compiled execution **cuts execution time ~40% and uses <1/3 the memory of
  naive C++** on a context-insensitive points-to analysis of OpenJDK7
  [MEASURED]. Incremental Datalog (e.g., DOOP variants, Flix) shows the same
  pattern: gains are large when *updates* are small relative to the closure,
  and vanish when an update invalidates a large fraction of the fixpoint.

### 2.4 Incremental view maintenance (IVM) and DBToaster

- **DBToaster** (Koch et al.): compiles continuous SQL views into nested delta
  queries; reports **up to 4 orders of magnitude** speedup vs off-the-shelf
  engines (Postgres-class baselines) on streaming/financial/TPC-H-style feeds
  [MEASURED on synthetic feeds; baseline = unoptimized engines]. Costs: every
  materialized higher-order delta is a memory/selection decision; naive
  materialization blows up memory, and the SIGMOD 2016 batching work exists
  precisely because per-tuple delta processing has prohibitive constants
  [ACADEMIC].
- **The honest counter-evidence**: **LINVIEW** (Koch, Ahmad, Kennedy, Nikolov,
  SIGMOD 2014) — for non-linear SQL (ratios, nested aggregates), the delta
  query can be **as expensive as recomputing the view**; the paper's whole
  point is that IVM is a property of the *query shape*, not a free lunch
  [ACADEMIC]. **DBSP** (VLDB 2024) confirms the same worst case formally.
  Modern practice (e.g., Enzyme, arXiv 2026) is *cost-model-driven* choice
  between incremental refresh and full recompute per view — i.e., production
  systems now treat "incremental vs recompute" as an optimization decision,
  because neither dominates [ACADEMIC].

### 2.5 Memoization hardware lineage (cross-reference lane4 §3 / lane6 §6)

Phase 2 already catalogued this; the incremental-lane summary: dynamic
instruction reuse (Intel US5845103A), continuous memoization in the data cache
(US6553394B1), reuse-invalidation buffers (US6629314B1) [PROVEN — granted
patents, no shipping silicon]; auto-memoization processors **10.6–22.8% avg /
≤36% max on SPEC CPU95** (Kamiya et al., PDCAT 2009) [MEASURED]; MCACHE
(Zhang & Sanchez, IEEE CAL 2017) implements memoization in the existing cache
with two instructions [MEASURED, prototype]. **Lane verdict unchanged: hardware
memoization is a ~1.1–1.4× constant-factor mechanism on suites, not a 4×
mechanism. Its real role in the thesis is as the *accelerator of the delta
machinery* (memo-table probes, dependency validation) rather than as a
workload-level win.** Jane Street's 30 ns/node floor and Salsa's 300 ms
validation floor are exactly the costs a memoization cache attacks; no
published work measures that composition — flagged as an experiment below.

---

## 3. Realistic change fractions in real workloads

| Workload | What changes per event | Measured/estimated change fraction | Evidence |
|---|---|---|---|
| IDE (rust-analyzer-class) | 1 file of a crate of N files; downstream queries only | Per-keystroke re-analysis is a small fraction of the crate; the *validation* floor was the problem (300 ms on std-lib), fixed by tiering | [MEASURED] rust-analyzer blog 2023; change fraction itself [ACADEMIC] |
| Edit-compile loop | 1 leaf crate + dependents of a multi-crate project | 0.39 s vs 26.1 s full → effective re-executed fraction ≈ 1.5% of clean work in the best published case; typical Rust incremental saves 20–70% vs clean depending on change scope | [MEASURED] Kobzol 2025 (hyperqueue); internals.rust-lang.org 2016 beta numbers |
| Build systems | Edit closure: 1 file → its targets' transitive closure | Meta: sub-10 s local rebuilds on a monorepo-scale graph; "high cache hit rates" with remote caching | [MEASURED] Meta engineering blog 2023 (Buck2); hit-rate numbers not independently verifiable |
| Analytics dashboards / streaming views | New tick(s) vs full window; most dataflows dormant | "Only a fraction [of the 1,000 things] light up at any moment"; Materialize catalog server ~12,000 operators, mostly dormant moment-to-moment; Twitter CC: 1 s of updates processed in 24.4 ms | [MEASURED] Materialize blog 2024; CIDR 2013 |
| Simulation timestepping (explicit) | State evolves ~everywhere each step | **~100% — explicit schemes touch all state per step; dependency-tracking incrementalism buys ~0×**; wins come from adaptive discretization instead | [ACADEMIC] structural property of explicit integrators |
| Simulation with AMR / local refinement | Refined region vs full grid | Cell updates reduced to **7.2%**, runtime to **9.57%** of uniform mesh (shallow-water, ~10× gain) | [MEASURED] Mandli et al. (arXiv 1803.01450); "Metrics for Performance Quantification of AMR," J. Sci. Comput. 2021 |
| Online combinatorial algorithms (risk/config dashboards, spreadsheets) | Coefficient or config change | Change-propagation cost proportional to affected subgraph; Jane Street runs portfolio risk this way in production | [MEASURED] Jane Street blog; ABBT06 (experimental SAC) |

**Synthesis on f:** in the domains where incremental computation actually
ships, the *re-executed* fraction per event is empirically small — from ~1.5%
(edit-compile, best case) through single-digit percentages (AMR, streaming
views) — while in timestepping-heavy scientific code it is ~100% and the
technique is simply the wrong tool (AMR, a *different* change-proportional
mechanism, is the right one there). Dashboards and IDEs sit in the sweet spot
because their computation graphs are deep, node costs are heavy (type-check a
function ≫ 30 ns; evaluate a view over a keyed arrangement ≫ 30 ns), and
outputs are observed continuously.

---

## 4. When it wins / when it loses (the honest table)

| Condition | Incremental wins end-to-end when… | …and loses when… | Measured anchor |
|---|---|---|---|
| Change fraction f | f ≪ 1 per event (≈1–10% of state/working set), and events repeat (N large) | f ≈ 1 per event (explicit timestepping, full-refresh ETL, cold rebuilds) | Naiad 24.4 ms vs 7.1 s [MEASURED]; ECOOP 2025 10× init [MEASURED] |
| Update count N | Many updates amortize the 3.5–10× instrumentation/build cost | One-shot or few-shot: pay setup, harvest nothing | ABBT06 3.5×; ECOOP 2025 15 s init [MEASURED] |
| Node cost | Per-node computation ≫ ~30 ns validation floor (ms-scale node work) | Fine-grained cheap nodes (~1 op/node): bookkeeping dominates; reshape the graph (tree folding) or don't bother | Jane Street 30 ns/node; 1 M nodes = 30 ms idle [MEASURED] |
| Result stability (early cutoff) | Intermediate results often identical under input change (whitespace-only edit, no-op config) → backdating stops propagation | Outputs almost always change → red-green degenerates to full recompute + tracking tax | Salsa red-green/backdating [MEASURED, production] |
| Validation structure | Change frequencies tiered (durable vs volatile inputs) | One global revision across mixed-frequency inputs → 300 ms pure-validation floors | rust-analyzer durable incrementality [MEASURED] |
| Query/program shape | Delta is structurally cheaper (sums, counts, monotone/multiset semantics, Datalog semi-naive, graph relabeling) | Non-linear SQL, multiplicative/joins-with-skew, delta ≈ full | LINVIEW SIGMOD 2014 [ACADEMIC]; DBSP same-complexity caveat [ACADEMIC] |
| Memory budget | RAM headroom for 2–20× state | Memory-bound (Salsa 2.2 GB; Adapton 20×; differential arrangements +30–50% slack) → thrash or OOM kills the win | Adapton Chordata 19.97× [MEASURED]; Materialize memory guidance [MEASURED] |
| Baseline honesty | Baseline = full recompute-from-scratch of the same result | Baseline = a batch system that was going to recompute anyway *once*; or a cached/specialized baseline | All headline numbers above are vs recompute baselines |
| Workload class | T1/T2 *update phases*: IDEs, builds, dashboards, streaming views, online algorithms | T2 batch compute (SPEC-style), T3 legacy binaries | Hardware memoization ≤36% max on SPEC CPU95 [MEASURED]; no incremental mechanism retrofits T3 |

**One-sentence rule:** incremental computation buys approximately
`(1/f) − ε` where ε absorbs the 3.5× from-scratch tax, the 30 ns/node
validation floor, the 2–20× memory bill, and the delta-vs-full cost of the
query shape — it is a *per-workload-class* multiplier, not a portable one.

---

## 5. Verdict for the 10× thesis

**Q: Is there a credible 4×+ end-to-end single-core opportunity class?**
Yes — as a workload class, with production-grade measured evidence:
edit-compile/IDE loops (67× [MEASURED]), streaming/differential views
(24.4 ms vs 7.1 s per update round [MEASURED, 8 cores], 100× control-plane fix
at 1 worker [MEASURED]), AMR-class adaptive simulation (~10× [MEASURED]), and
online combinatorial algorithms (asymptotically optimal, 3.5× overhead
absorbed, order-of-magnitude wins in the SAC line [MEASURED]). All are
single-core-compatible software; differential dataflow and Salsa-style systems
run per-worker on one thread, and stack orthogonally with the Phase 2
core-side stack (Hermes/AMU/W2) rather than competing with it.

**But the load-bearing caveat:** the multiplier attaches to *update-heavy
phases of workloads*, not to a representative batch suite. Under the current
T2 definition (batch analytics + compute), the lane contributes ≈1.0× (via
incremental query re-optimization and compilation-phase savings only) and
under T3 ≈1.1–1.4× (hardware memoization ceiling). **Recommendation for the
final synthesis:** the 10× argument should (a) keep the algorithmic-multiplier
framing of C3, (b) source the ≥4.4–5.6× multiplier primarily from
change-proportional execution *on a workload model that includes a maintenance
phase* — and state that explicitly as a workload-model decision, not hide it —
and (c) use this lane's win/lose table as the boundary conditions.

### Suggested experiments (pre-registration sketches)

| ID | Experiment | Effort | Falsifies |
|---|---|---|---|
| E-INC1 | Validation-floor census: instrument Salsa/Jane-Street-style graphs with workload-truth node costs; measure T_validate vs T_recompute vs f on a real IDE/dashboard trace; test the 30 ns/node × graph-size floor | ~1 week | kills "validation floor is negligible" assumption in composed projections |
| E-INC2 | Single-worker differential dataflow vs honest batch-recompute baseline (not DBToaster's Postgres baseline) on one dashboard workload (TPC-H-derived stream), measuring end-to-end energy+time per update | ~1–2 weeks | prices the real per-update multiplier; corrects the 4-OOM synthetic-feed claims |
| E-INC3 | Compose E-INC2 with hardware-memoization model (MCACHE-class): does a memo-table accelerator cut T_validate enough to move f-thresholds? | ~1 week (model) | tests the lane4↔lane6 synergy claim, currently unmeasured |

### Threads dropped (could not verify)

- Exact Buck2/DICE cache-hit-rate percentages (Meta numbers are directional,
  not published per-workload) — cited qualitatively only.
- "1.77× incremental speedup" figure surfaced in search results for rustc was
  internally inconsistent (0.26 s vs 14.7 s clean) — dropped in favor of the
  self-consistent Kobzol series [MEASURED].
- Materialize's 2025 engine-rework status (Nautilus/etc.) — no verified
  measured comparison found; excluded.

---

## References (primary)

1. F. McSherry, D. Murray, R. Isaacs, M. Isard, "Differential Dataflow," CIDR 2013. (Measured: 24.4 ms vs 7.1 s / 36.4 s; per-iteration overhead note.)
2. D. Murray et al., "Naiad: A Timely Dataflow System," SOSP 2013.
3. F. McSherry, "Speeding up Timely Dataflow by 100x," Materialize blog, 2024 (single-worker measurements; 12,000-operator catalog server observation).
4. M. Budiu, F. McSherry et al., "DBSP: Automatic Incremental View Maintenance for Rich Query Languages," VLDB 2024.
5. M. Hammer, U. Acar, et al., "Adapton: Composable, Demand-Driven Incremental Computation," PLDI 2014 (Chordata 13.03× / 19.97×).
6. U. Acar, G. Blelloch, R. Blume, K. Tangwongsan, "An Experimental Analysis of Self-Adjusting Computation," ACM TOCL/TCS 2006 (3.5× avg / 8.8× GC from-scratch overhead).
7. P. Kumar, A. Pacak, S. Erdweg, "Incremental Computing by Differential Execution," ECOOP 2025 (10× initialization; stable update costs, CV ≈ 8%).
8. Jane Street, "Introducing Incremental," 2014 (30 ns/node); "Seven Implementations of Incremental" (tech talk).
9. rust-analyzer blog, "Durable Incrementality," 2023-07-24 (300 ms validation floor); Salsa reference, red-green algorithm.
10. rustc-dev-guide, "Incremental Compilation in Detail" (fingerprinting costs); K. Kobzol, "Why doesn't Rust care more about compiler performance?" 2025-06-09 (26.1 s vs 0.39 s on hyperqueue).
11. C. Koch et al., "LINVIEW: Incremental View Maintenance for Complex Analytical Queries," SIGMOD 2014; DBToaster papers (EcoCloud 2013; SIGMOD 2016 batching).
12. B. Scholz et al., "On Fast Large-Scale Program Analysis in Datalog," CC 2016 (Soufflé semi-naive: −40% time, <1/3 memory vs naive C++, OpenJDK7 points-to).
13. A. Mandli et al., AMR for shallow-water equations, arXiv:1803.01450; "Metrics for Performance Quantification of AMR," J. Sci. Comput. 2021 (7.2% cell updates / 9.57% runtime).
14. Memoization hardware lineage — see phase2/lane4_novel_architectures.md §3 and phase2/lane6_algorithms.md §6 (Intel patents US5845103A/US6553394B1/US6629314B1; Kamiya et al. PDCAT 2009 10.6–22.8% avg SPEC CPU95; MCACHE IEEE CAL 2017).
