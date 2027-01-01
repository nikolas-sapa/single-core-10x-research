# P7-num6 — The semiring abstraction on ONE core, measured: serial Δ-stepping, BMSSP measured in practice, the mask as work elimination, serial direction-optimizing BFS, and why the semiring runtime loses where the formulation wins

**Worker:** P7-num6 (Phase 7, numerical-computing frontier, worker 6 of 6 — FINAL wave).
**Date:** 2027-01-01. **Repo:** single-core-10x-research.
**Inputs read first (per rules):** `FINDINGS_MAP.md` (full), `phase6/NOVELTY_DB.md`
(headings + targeted grep of BFS/SSSP/semiring/GraphBLAS/delta-stepping hits — key
deconfliction lines: 1122, 1314, 1729, 3110, 3451, 3601, 4037), `phase7/RECONCILIATION.md`
(full), sibling reports `P7-num1.md` … `P7-num5.md` (full).
**Method:** 13 successful web searches (one HTTP-429 pair, absorbed with a 50 s
backoff and retried) + six primary-source fetches with keyword-window extraction:
Meyer–Sanders J. Algorithms 2003 (delta-stepping, serial section fetched and quoted),
Beamer–Asanović–Patterson SC'12 (DOBFS, full text), Yang–Gu–Buluç–Owens ICPP'18
(push-pull GraphBLAS, full text incl. the masked-matvec microbenchmark section),
Beamer et al. IISWC 2020 (GAP framework evaluation, full text), arXiv:2511.03007
(BMSSP implementation study, full text), Davis Algorithm 9xx TOMS (GraphBLAS v1).
Where a fetch contradicted or failed to support a search-summary claim, the primary
text won (see per-entry notes and the dropped list).
**Evidence classes:** [MEASURED] = our silicon; [REPLICATED]; [ACADEMIC] =
peer-reviewed incl. in-paper third-party measurements; [SIMULATED]; [MODEL] =
my arithmetic/synthesis from cited measurements; [SPECULATIVE].
**No git. This is the only file written.**

---

## 0. Deconfliction — what is already covered and what I claim as UNCOVERED

Grep-verified across `phase4/5/6/NOVELTY_DB.md` and full reads of `P7-num1..5`:

- **F3 (GraphBLAS C-API 4.34× slower than tuned CSR, single-thread BFS, sink-verified,
  6 runs)** — the campaign's own [MEASURED] headline. I do NOT re-log it; NUM6-E is its
  missing **mechanism decomposition** (why it loses), built on external primaries.
- **SpTRSV serial/codegen side** — P7-num1-C owns it (level scheduling, graph
  transformation, the dual-RHS falsifier). NUM6-F covers only the **semiring-formulation
  side** (SpTRSV as repeated masked mat-vec = work MULTIPLICATION), a distinct claim,
  cross-linked, and explicitly declared an open-gap ruling.
- **BMSSP / Duan et al. 2025 deterministic O(m log^{2/3} n) SSSP** — logged in
  phase6 NOVELTY_DB (line ~3601) as theory with a work-deletion framing. NUM6-B is an
  **evidence UPDATE**: a primary-verified single-core implementation study now measures it.
- **Delta-stepping** — explicitly DROPPED by d6-algo2 (line 3110: "parallel-orientation
  literature, no good serial-baseline measurement"). NUM6-A picks up exactly that
  dropped thread with the serial measurement the drop note asked for.
- **Push→pull inversion** — phase6 line 3451 stages the "partial, in-place push→pull
  flip" as an uncatalogued middle (PageRank/SSSP). NUM6-D is the measured BFS-side
  evidence for the same lever (Beamer), which that staged idea cites no numbers for;
  cross-linked, not duplicated.
- **Bitset/SWAR BFS** (d6-algo2-2), **HyperANF** (D6c-4) — covered; untouched.
- **X2, batch laws, L7 regime law, composition laws, ρ-cycle discipline** — in-campaign;
  my falsifiers are designed on them (NUM6-A's confounder control is an X2-class check).

**Nearest uncovered subtopics claimed:** serial-form Δ-stepping measured vs Dijkstra;
BMSSP measured on one core; the mask's work-elimination anatomy (direction-asymmetric);
direction-optimizing BFS as measured work deletion with its locality tax; the semiring
runtime's fixed-cost decomposition below F3; SpTRSV's semiring formulation as an
anti-optimization; the win/lose synthesis.

---

## 1. NUM6-A — Serial Δ-stepping beats optimized sequential Dijkstra by 3.1× on random sparse graphs: the bucket queue as work elimination — or as representation?

- **Mechanism (Meyer & Sanders, "Δ-stepping: a parallelizable shortest path
  algorithm," J. Algorithms 49(1):110–152, 2003; primary PDF fetched, §6):** Δ-stepping
  replaces Dijkstra's fine-grained priority queue with buckets of width Δ over tentative
  distances; within a bucket, light-edge relaxations are resolved *without any heap
  operation*. For Δ = 1 and integer weights it coincides with Dial's implementation of
  Dijkstra. On random graphs with random edge weights their analysis (§5, fetched) gives
  ≤ 5·ln n phases and < 0.25n reinsertions at Δ ≈ 4/d̄, with all reachable nodes hit by
  paths of weight ≈ 2.15·ln n — i.e., on the random class, the global sorted order
  Dijkstra maintains is **locally superfluous, and the bucket structure deletes the
  heap's O(m log n) comparison work**. Their measured serial result (fetched, §6,
  verbatim): on random 3-regular graphs (n = 2¹⁹), sequential Δ-stepping is
  **3.1× faster than an optimized sequential implementation of Dijkstra's algorithm**;
  for denser random graphs (n = 2¹⁶, d = 32) the serial win is **1.8×**.
- **Novelty vs DB:** d6-algo2's drop note says exactly what was missing: "no good
  serial-baseline measurement." This is that measurement, from the algorithm's own
  authors — and it flips the campaign's frame on Δ-stepping: it is not merely a
  parallel-orientation algorithm; its **serial form is itself a measured work-elimination
  win on random-weight classes**, one the campaign had dropped as unmeasured.
- **The confounder (my analysis, [MODEL]):** Δ = 1 with integer weights IS Dial's queue —
  so part of the 3.1× may be a **queue-representation win (X2-class), not an
  algorithmic one**. The honest test separates (a) binary-heap Dijkstra, (b) dial-queue
  Dijkstra at Δ = 1, (c) Δ-stepping at Δ = 4/d̄. If (b) ≈ (c), the win is representation;
  the residual algorithmic content is only the multi-bucket windowing for real-valued
  weights and the phase-count reduction.
- **Evidence class:** [ACADEMIC, in-paper measured] — authors' serial numbers on
  2003-era hardware (INTEL Paragon-era; the serial baselines ran on one node); the
  *ratios* are the claim, absolute times are stale. Not replicated since on modern
  silicon to my search budget — which is precisely why it is an actionable falsifier.
- **Single-core judgment:** fully pure — the serial comparisons are single-thread by
  construction; nothing in the mechanism uses parallelism.
- **Honest band:** serial Δ-stepping vs binary-heap Dijkstra on **random sparse graphs
  with random weights: 1.8–3.1×** [ACADEMIC, two measured points]. On **road networks
  and adversarial/tie-heavy weight structures: ~1.0× or worse** — the bucket machinery's
  serial overhead has no parallelism to pay for it and the within-bucket structure
  carries no deleted heap work when bucket populations are tiny [MODEL, consistent with
  the implementation literature's finding that bucket overhead dominates without
  parallelism]. Never book the 3.1× outside the random-graph class.
- **Cheapest falsifier (½ day):** campaign rig, single core: implement (a) std::
  priority_queue Dijkstra, (b) dial-queue Dijkstra (Δ = 1, 32-bit integer weights),
  (c) serial Δ-stepping (Δ = 4/d̄); run on a random d = 3 graph (n = 10⁶) and one USA
  road graph; sink-verify distances. Predictions to falsify: (c) ≥ 1.5× over (a) on
  random; (c) ≤ 1.0× on road; (b) ≈ (c) on random integer weights (representation
  confounder). If (b) matches (c), re-log this entry as an X2-class representation win.

## 2. NUM6-B — BMSSP (Duan et al. 2025) measured on one core: the deterministic Dijkstra-beating SSSP is 3.56× SLOWER than Dijkstra at every reachable size; crossover requires n > 10⁶⁷ [evidence UPDATE to the phase-6 entry]

- **Mechanism and measurement (arXiv:2511.03007, "Implementation and Brief
  Experimental Analysis of the Duan et al. (2025) Algorithm for Single-Source Shortest
  Paths," fetched in full):** C++20, g++ -O3, std::priority_queue Dijkstra, run on an
  Intel Core i5-10400F (2.9 GHz) — no parallelism anywhere in the implementations
  (grep-verified: no threading). Three BMSSP variants evaluated (worst-case-preserving,
  constant-degree-normalized, expected-time). Verified results:
  **BMSSP-WC is 3.56× slower than Dijkstra on average over random instances with n >
  10³; best case 2.8× slower at n = 2¹⁷; no crossover up to n = 2²⁵ (84 s vs 22 s);
  on the full USA road network (2.3×10⁷ vertices, 5.8×10⁷ edges) 19 s vs 4 s
  (3.69× slower on average across the twelve USA instances).** The empirical
  time-ratio curve **closely follows the theory's predicted log⁻¹/³ n decay** — the
  implementation is asymptotically honest; the constants are simply enormous: the
  authors compute that the worst-case variant needs **n vastly exceeding 10⁶⁷** to win.
- **Novelty vs DB:** the phase-6 entry (line ~3601) booked the theory ("Dijkstra's
  *ordering* is superfluous — a work-deletion species the campaign's own theory
  predicts") with no measured residue. This closes it with the sharpest possible
  verdict shape: **the asymptotic work deletion is real and correctly measured, and it
  is worth exactly nothing on one core at every size the campaign can touch** — the
  same verdict KOSZ received (P7-num3-E), now on the most-celebrated algorithm of 2025.
  The empirical-ratio-follows-theory observation is itself valuable: it proves the
  failure is *constant-factor*, i.e., the lane could in principle be rescued only by a
  ~3.5× constant-factor engineering breakthrough on the BMSSP data structures, not by
  more theory.
- **Evidence class:** [ACADEMIC, in-paper measured] — single-core by construction;
  five averaged runs per instance; public code (github.com/lcs147/bmssp) enables
  replication. Caveat: the paper does not explicitly state thread pinning; nothing in
  the implementations is parallel.
- **Single-core judgment:** fully pure — this IS the single-core measurement.
- **Honest band:** book **1.0× (do not adopt)**: BMSSP loses 2.8–3.7× at n ≤ 2.3×10⁷,
  crossover beyond 10⁶⁷ [MEASURED on third-party silicon, theory-consistent]. The
  only bankable content is the BMSSP-CD/Expected variants' constant-factor findings
  (§7–8 of the paper), which still lose to Dijkstra.
- **Cheapest falsifier (½ day):** clone the public repo, run the three variants + Dijkstra
  on the campaign rig, single core, one random D3 graph and one road instance.
  Prediction: ratio in the 2.5–4× band everywhere. Kill (i.e., promote the lane) only
  if any variant lands within 1.2× of Dijkstra at n ≥ 10⁶.

## 3. NUM6-C — The mask's work elimination is real and direction-asymmetric: masked push deletes O(nnz(A)) → O(nnz(mask·A)); masked pull deletes NOTHING asymptotically — the one measured anatomy of semiring masking

- **Mechanism (Yang–Gu–Buluç–Owens, "Implementing Push-Pull Efficiently in
  GraphBLAS," ICPP'18, arXiv:1804.03327; full text fetched):** the paper decomposes
  DOBFS into three optimizations and **measures a masked-matvec microbenchmark** on
  kron_g500-logn21 (Figure 2, four variants): (1) unmasked row-based (push) matvec
  runtime is **flat in frontier size** — it always touches O(nnz(A)); (2) **masked
  row-based matvec scales with the unvisited count**, O(nnz(m·A)) — the mask deletes
  whole row reads, an *asymptotic* work elimination, provable and measured; (3)
  column-based (pull) matvec scales with frontier size O(nnz(f)·d̄) and **the mask adds
  no asymptotic benefit in the pull direction** ("we do not know of an algorithm for
  column-based matvec that can take advantage of the sparsity of m") — pull's
  elimination comes instead from **early-exit** (stop at the first frontier parent).
  The frontier representation conversion costs (sparse list ↔ bitmap) are measured as
  a non-negligible runtime fraction.
- **Novelty vs DB:** F3 recorded THAT GraphBLAS loses 4.34× on single-core BFS;
  nothing in the DB records **which part of the semiring formulation does real
  elimination work and which part is bookkeeping**. This is the anatomy: the mask is
  a genuine asymptotic work-elimination operator in the push direction; in the pull
  direction the elimination is early-exit, not masking; and both are ~10-line idioms
  in hand CSR — the abstraction's asymptotic content survives hand-porting in full,
  while its runtime tax does not.
- **Evidence class:** [ACADEMIC, in-paper measured microbenchmark] — Figure 2 scaling
  verified from the fetched text; their larger BFS experiments are GPU/multicore, but
  the microbenchmark's memory-access scaling is per-core by nature.
- **Single-core judgment:** fully pure for the microbenchmark claim.
- **Honest band:** the mask's elimination factor on push-dominated BFS levels is
  (nnz(A))/(nnz(mask·A)) — for mid-BFS levels on power-law graphs this is large
  (frontier-near vertices dominate); for the last levels ≈ 1.0. It is **not a
  constant multiplier** and must never be composed with NUM6-D (they are the same
  lever seen from two formulations — see composition notes).
- **Cheapest falsifier (½ day):** hand CSR push BFS on the rig, single core: (i) no
  mask (scan every adjacency of every vertex, filter by visited flag), vs (ii) masked
  (iterate only unvisited vertices' adjacency). Sink-verify identical trees.
  Prediction: (ii)/(i) time ratio tracks nnz-ratio within 20% — confirming the mask's
  content is portable out of the semiring runtime in full.

## 4. NUM6-D — Direction-optimizing BFS as measured work deletion: speedup ≈ 0.3 × edge-examination reduction — a third of the deleted work is recovered, the rest is a locality tax

- **Mechanism (Beamer–Asanović–Patterson, "Direction-Optimizing Breadth-First
  Search," SC'12; full text fetched):** bottom-up search hands parent-setting
  responsibility to the *child*, who scans in-adjacency until the first frontier hit —
  deleting edge examinations two ways (early stop; the frontier-transition step skips
  an entire top-down sweep). Measured: hybrid 3.3–7.8× on synthetic / 2.4–4.6× on real
  graphs vs top-down (16-core baselines; the *mechanism* is per-core); **Figure 13:
  speedup is "reasonably correlated" with edge-examination reduction with best-fit
  slope ≈ 0.3** — the other 0.7 is lost to: pull's destroyed spatial locality (child
  scans in-adjacency lists sequentially → cache-block waste), frontier data-structure
  conversions, and the mf-degree calculation; bottom-up ALONE is "modest speedups or
  even slowdowns"; the hybrid is required; even redundant grow/shrink checks in the
  control flow bought ~10%.
- **Novelty vs DB:** phase6 line 3451 stages the push→pull flip as an idea with no
  numbers; the DB has no measured account of **how much of a deleted-work win survives
  its own locality tax**. The 0.3 slope is exactly the campaign's L7 law quantified
  from the algorithm side: deleting work is only worth the memory-access pattern the
  deletion induces.
- **Evidence class:** [ACADEMIC, in-paper measured] — the slope and the decomposition
  are the authors' own measurements (multithreaded baseline; slope is baseline-shape
  dependent, flagged).
- **Single-core judgment:** the mechanism is thread-free (per-vertex early-exiting
  scans); the campaign's L7 law predicts the locality tax is *sharper* on one core
  (no other thread's prefetch to hide the sequential in-adjacency walks). Non-archival
  corroboration that the transfer holds: a GitHub issue (cldixon/ursa #452) reports
  "4–9× on one thread" for a direction-switching BFS — flagged WEAK, used only as a
  direction check, never booked.
- **Honest band:** on one core: **2–5× vs plain top-down on low-diameter power-law
  graphs** [MODEL from the measured 0.3 slope + edge-reduction data]; **~1.0× or
  negative on high-diameter graphs (road class)** — corroborated in the IISWC'20
  evaluation (fetched): GraphIt's always-push variant **beat direction-optimized GAP
  on Road by 40%** because "it eliminates the runtime overhead of checking the number
  of active vertices." Never book the 7.8×.
- **Cheapest falsifier (½ day):** hand CSR BFS, single core, one kron/Twitter-class
  graph and one road graph: top-down vs hybrid direction-optimizing with the Beamer
  heuristic (CBT/CTB), sink-verified. Predictions: ≥ 2× on the power-law graph;
  ≤ 1.0× on road. Count edge examinations and check the ~0.3 slope on this core.

## 5. NUM6-E — F3's missing mechanism: WHY the semiring runtime loses on light kernels — five named fixed costs, all verified in primaries

- **The five costs (all verified in fetched primary text):**
  1. **Generality tax on light kernels:** Beamer et al. IISWC'20 (GAP framework
     evaluation, fetched): "There are overheads associated with these additional
     layers of abstraction which may cause performance challenges for the GAP kernels
     with **low runtimes (BFS, SSSP and CC)**" — the abstraction's per-call cost is
     constant while the kernel shrinks; the loss concentrates exactly where F3
     measured it.
  2. **Representation forcing:** the GraphBLAS spec is defined up to 2⁶⁰ nodes and
     mandates **64-bit indices** while every competitor framework uses 32-bit — a
     2× index-traffic handicap the algorithm never chose (IISWC'20, fetched).
  3. **Frontier-representation conversion:** LAGraph's BFS keeps three internal
     representations (bitmap, sparse list, full parent vector) and pays conversions
     inside the timed region (IISWC'20, fetched) — the DOBFS lever (NUM6-D) partially
     eaten by its own conversion costs, but the runtime adds its own layer on top.
  4. **The API cannot express the work-elimination data structure:** IISWC'20
     (fetched): LAGraph's SSSP "uses a delta-stepping method … it is slower because
     it **cannot yet exploit the bitmap data structure**," which exists only inside
     BFS — i.e., **serial Δ-stepping's winning structure (NUM6-A's buckets) cannot be
     carried through the semiring API**. The abstraction loses precisely where the
     algorithm needs a custom elimination structure the API doesn't expose.
  5. **Fusion unshipped:** IISWC'20 (fetched): "GraphBLAS does include a non-blocking
     mode that could in theory allow kernels to be fused, but this is **not fully
     implemented yet**" — the abstraction's deferred fusion dividend (the theory's
     main *pro*-semiring argument) is unshipped as of that evaluation.
- **Novelty vs DB:** F3's verdict line ("representation wins come from the CSR
  conversion, not a sparse-linear-algebra runtime") now has a five-item mechanistic
  account, two items of which (4, 5) are structural API facts that no amount of
  implementation tuning fixes — they bound how much of F3's 4.34× is recoverable
  inside the runtime.
- **Evidence class:** [ACADEMIC, prose verified from fetched primaries; multithreaded
  context — direction-consistent with F3's single-core MEASURED result]. The IISWC'20
  per-cell ratio tables were extracted scrambled and CANNOT be attributed to
  frameworks row-by-row — no per-cell numbers booked (see dropped list).
- **Single-core judgment:** items 1–2, 4–5 are single-core-sharper (no threads to
  amortize per-call overhead); item 3 is neutral.
- **Honest band:** the five costs together account for F3's measured 3.5–5.0× gap
  [MODEL synthesis over MEASURED anchors]; item-by-item attribution is the falsifier.
- **Cheapest falsifier (1 day, rides F3's harness):** re-run F3's BFS with (a) 32-bit
  index types where the API permits (GrB_Index=32 build), (b) pre-converted frontier
  representations held outside the timed region, (c) descriptor static (no per-call
  descriptor parsing). If the 4.34× gap closes to < 2×, costs 1–3 dominate and are
  fixable; if it stays > 3.5×, items 4–5 (structural) dominate and the lane closes.

## 6. NUM6-F — SpTRSV's semiring formulation is a work MULTIPLICATION: level-scheduled triangular solve as repeated masked mat-vec costs O(levels) full passes; on serial-structured matrices the abstraction is the anti-optimization [MODEL — with measured corroboration]

- **Mechanism (derived, cross-checked):** a triangular solve Lx = b can be expressed
  in the GraphBLAS style as a sequence of masked sparse mat-vecs over level sets of
  the dependency DAG (the standard level-scheduling decomposition): x_level =
  b_level ⊖ L_level·x_<level, one masked mat-vec per level. Each level pass costs a
  full scan of that level's rows plus the mask machinery; total work ≈ Σ_levels
  (cost of a light kernel + per-call overhead). The serial CSR solve is ONE pass over
  nnz(L) with no per-level machinery. So the semiring formulation multiplies work by
  the number of levels: on 3D-mesh-derived L, levels ≈ O(n^{1/3})–O(n^{1/2}); on
  irreducibly serial structure (levels ≈ n), **the formulation multiplies work by ≈ n**.
  The per-call overhead term is NUM6-E's cost 1; the level-count term is new and
  specific to dependency-chain kernels.
- **Measured corroboration (imported, not re-logged):** P7-num1-C's fetched primary
  (Yılmaz, arXiv:2103.11445) shows generated machinery losing 1.74× to plain serial
  code on the serial `lung2` matrix — the machinery there is codegen, but the shape
  is identical: added structure around a dependency chain loses to the direct pass.
- **Novelty vs DB:** the DB has SpTRSV's serial/codegen story (num1-C) and the
  factorization story (num3-D), but no entry stating that **the semiring/graph
  formulation of SpTRSV — the natural "express it in GraphBLAS" move — is a work
  multiplication, not elimination, on one core**. This is the answer to my frontier
  question's tri-solve clause, and it is a NEGATIVE.
- **Evidence class:** [MODEL] (the O(levels) arithmetic is elementary and the
  per-call overhead term is [ACADEMIC]-anchored via NUM6-E item 1); the
  lung2-adjacent corroboration is [ACADEMIC, single point].
- **Single-core judgment:** fully pure — the multiplication is worst exactly on one
  core, where per-level passes cannot be overlapped across levels.
- **Honest band:** semiring-formulated SpTRSV vs serial CSR solve: **≤ 1.0× at every
  level structure; ~1.0/levels × on irreducibly serial matrices** [MODEL]. Book
  nothing for it; it exists only to fence the portfolio against the natural mistake.
- **Cheapest falsifier (½ day, rides num1-C's harness):** implement (a) serial CSR
  SpTRSV, (b) level-set decomposition executed as per-level masked mat-vecs
  (hand-written, generous to the formulation), on a 3D-mesh L and on lung2.
  Prediction: (b) ≥ 1.5× slower than (a) on lung2-class matrices; if (b) wins, this
  entry dies and the semiring SpTRSV lane opens.

## 7. NUM6-G — Synthesis ruling: where the semiring abstraction wins and loses on ONE core [MODEL synthesis over measured anchors]

- **Wins (channels):**
  1. **Output-sparsity masking in the push direction** — asymptotic work deletion,
     measured (NUM6-C); real and portable to hand code in full.
  2. **One formulation → runtime-selectable direction** — push/pull from a single
     expression (Yang et al.'s design point); on one core the value is the DOBFS
     lever itself (NUM6-D), not the API.
  3. **Heavy multi-hop fused calls** — Davis's Algorithm 9xx measurements (fetched):
     v1.2 single-threaded GraphBLAS behind RedisGraph did 6-hop queries at 1614 ms
     vs Neo4j's 1.3×10⁶ ms on the same graph — the abstraction amortizes when each
     call is heavy. (Baseline-engine caution: graph databases, not hand CSR — this
     is a productivity regime, not a frontier regime.)
- **Loses (channels):**
  1. **Per-call generality overhead on light kernels** — measured class evidence
     (NUM6-E item 1) + F3 [MEASURED].
  2. **Forced 64-bit representation** — 2× index traffic, algorithm-blind (NUM6-E 2).
  3. **Cannot express the winning elimination structures** (buckets for SSSP; bitmap
     plumbing into every kernel) — NUM6-E item 4; this is where serial Δ-stepping's
     1.8–3.1× (NUM6-A) is unreachable through the API.
  4. **Dependency-chain kernels multiply work** under level-set formulations
     (NUM6-F).
  5. **Fusion dividend unshipped** (NUM6-E item 5).
- **Verdict:** on one core the semiring abstraction is a **specification win and a
  measured execution loss** — its real work-elimination content (mask, early-exit,
  direction switching) survives hand-porting into ~tens of lines of CSR code at full
  asymptotic value, while its runtime tax (generality, representation forcing,
  unexpressable structures, unshipped fusion) survives no such port. The campaign
  should book the *algorithms* (DOBFS lever, masked push, bucket queue) and not the
  runtime. This is the F3 verdict generalized from one measurement to a mechanism
  account, with the recoverable-vs-structural split that makes F3 actionable.
- **Cheapest falsifier:** NUM6-E's falsifier is the collective test: if the
  structural costs (items 4–5) turn out recoverable in a runtime, the "abstraction
  tax is structural" ruling fails.

---

## Dropped / unverifiable claims (stated per rules)

1. **IISWC'20 Table IV/V per-cell ratios** (e.g., "BFS 13.74% on Road") — the PDF's
   table extraction is scrambled across framework columns and rows cannot be
   reliably attributed to SuiteSparse/GraphBLAS vs the best-across-frameworks value.
   **No per-cell numbers booked; only the paper's prose conclusions used.**
2. **"GraphBLAS up to 248,000× speedup"** (search synthesis, Algorithm 1037 context)
   — a marketing-composite, multithreaded, baseline-unauditable figure; untraceable
   to a verifiable single-core claim. **Dropped.**
3. **ursa issue #452 "4–9× on one thread"** — non-archival GitHub issue; used ONLY as
   a weak direction check in NUM6-D, never as evidence.
4. **Bit-GraphBLAS (arXiv:2201.08560) speedups** — verified to be GPU (cuSPARSE
   baselines, warp-centric design); single-core purity violation. **Excluded.**
5. **Meyer–Sanders' "simple linear time sequential algorithm" for a class of random
   graphs** — the theorem's class conditions (random weights, G(n, d/n)) are precise
   and the fetched text confirms it, but booking it would need the proof-level read;
   the measured 3.1×/1.8× serial numbers are booked instead, and the theorem is
   mentioned only as class-context.
6. **Any absolute single-core GB/s or per-call overhead constant for SuiteSparse:
   GraphBLAS** — no primary publishes one on modern single-core hardware; F3's
   relative 4.34× remains the only rig-level number.

## Composition notes (no numbers multiplied across unrelated entries)

- NUM6-C (masked push) and NUM6-D (pull early-exit) are **one lever family**
  (output-sparsity exploitation, two formulations): book the best of the family on a
  given level, never the product. The hybrid BFS booking is: 2–5× on low-diameter
  graphs, ≤ 1.0× on high-diameter.
- NUM6-A's serial Δ-stepping band is **potentially double-counted with the X2
  representation class** if its win turns out to be a queue-representation win —
  this is why the falsifier includes the dial-queue Dijkstra control arm. Book
  against (a) binary-heap Dijkstra only after that control runs.
- NUM6-B (BMSSP) and NUM6-A (Δ-stepping) are both SSSP work-deletion candidates on
  one core with opposite verdicts (measured-dead vs measured-alive-but-possibly-
  representational); an SSSP portfolio segment should adopt Δ-stepping's structure
  (via hand code, not the semiring API) and drop BMSSP, then compose nothing further
  — Dijkstra + tuned queue is the baseline either way.
- NUM6-E extends F3 and must never be multiplied with it: it is the same measured
  gap, decomposed.
- NUM6-F is a fence, not a lever: it deletes a portfolio error (expressing SpTRSV
  through semiring machinery), adding no multiplier.

## TOP-3 (ranked by single-core relevance × novelty × actionability)

1. **NUM6-E — the five-cost mechanism account of F3:** the campaign's own 4.34×
   GraphBLAS negative now has a verified mechanistic decomposition, including two
   *structural* API facts (bucket/bitmap structures unexpressable; fusion unshipped)
   that bound the recoverable share and one half-day falsifier with three fix-arms.
   This converts F3 from a verdict into a design rule: adopt the algorithms, not
   the runtime.
2. **NUM6-B — BMSSP measured 2.8–3.7× slower than Dijkstra on one core, crossover
   n > 10⁶⁷:** the 2025 algorithm-celebrity gets the campaign's standard
   theory-vs-one-core audit, closing the phase-6 open entry with public-code
   replication available; empirically the implementation even follows its own
   log⁻¹/³ n ratio curve — the failure is constant-factor, cleanly diagnosed.
3. **NUM6-A — serial Δ-stepping's measured 1.8–3.1× win over optimized sequential
   Dijkstra on random sparse graphs:** the exact measurement d6-algo2 said was
   missing when it dropped the topic, sourced from the algorithm's authors; with the
   dial-queue confounder control (b ≈ c ⇒ representation win, X2-class; b ≪ c ⇒
   genuine work deletion) it is either a new SSSP lever or a clean subsumption, and
   either outcome sharpens the portfolio.

**Frontier summary (one paragraph):** on ONE core, the combinatorial/sparse semiring
question resolves into a clean split between formulation and runtime. The
formulation's work-elimination content is real and measured — masked push deletes
O(nnz(A)) → O(nnz(mask·A)) (direction-asymmetrically: the mask deletes nothing in
pull, early-exit does), and direction-optimizing converts deleted edge examinations
into speedup at a measured ~0.3 slope, the rest paid to locality — and all of it
ports to ~tens of lines of hand CSR at full asymptotic value. The runtime loses
measurably: F3's 4.34× single-core gap now decomposes into five named costs, two
structural to the API (which also cannot express Δ-stepping's bucket structure, the
one SSSP lever with a measured serial win of 1.8–3.1× over optimized Dijkstra on
random graphs). Dependency-chain kernels (SpTRSV) fare worst: the semiring
formulation multiplies work by the level count. And the decade's most celebrated
work-deletion algorithm, BMSSP, measures 2.8–3.7× slower than Dijkstra on one core
at every reachable n (crossover > 10⁶⁷). Verdict: book the algorithms (masked push,
DOBFS lever, bucket queue in hand code), not the semiring runtime — exactly the
representation-over-abstraction law the campaign has now confirmed in its fifth
independent domain.

*No git operations; this file only. Entries STAGED here, not merged into any DB.*
