# P7-num3 — Direct sparse solvers & graph algorithms on one core: ordering quality (METIS vs spectral vs matching), supernodal vs multifrontal single-core behavior, and near-linear Laplacian solvers — theory vs measured single-core reality

**Worker:** P7-num3 (Phase 7 wave-1 frontier specialist, numerical-computing slot, worker 3 of 6).
**Date:** 2027-01-01. **Repo:** single-core-10x-research.
**Inputs read first (per rules):** `FINDINGS_MAP.md` (full), `phase6/NOVELTY_DB.md`
(headings + targeted greps), `phase5/NOVELTY_DB.md` §F6a (full read of N1–N3 — the
Laplacian/solver lane), `phase7/RECONCILIATION.md` (full), `phase7/reports/P7-num1.md`
and `P7-num2.md` (full).
**Method:** 14 successful web searches (two HTTP-429 rate-limit pairs absorbed with
50 s backoffs, retried) + primary-source fetches (markdownify) of five documents with
keyword-window extraction: arXiv:2303.00709 (abstract + results tables), arXiv:1502.07888
(full HTML results), RAL-TR-2016-004, RAL-TR-2016-017/NLAFET-WN6, arXiv:2511.09093
(results table), arXiv:2609.29765, rasmuskyng.com/research.html. Where a search
summary's framing differed from the fetched primary text, the primary text won and the
summary framing was dropped or corrected (noted inline).

---

## 0. Deconfliction — what I checked and will NOT re-log

Grep-verified across `phase4/5/6/NOVELTY_DB.md` and full reads of the F6a section:

- **CMG/LAMG Laplacian solvers** — phase5-F6a **N1** covers the "Spielman–Teng lineage
  actually works in practice" mechanism (CMG fastest-on-average, LAMG robustness winner,
  both dominating UMFPACK on Laplacian-class systems) and *cites* arXiv:2303.00709 as a
  recent continuation without its numbers. My NUM3-F is therefore logged as an **evidence
  UPDATE to N1** (new single-threaded head-to-head table, primary-verified), not a new
  entry — except for the KOSZ negative (NUM3-E), which is grep-verified ABSENT (zero hits
  for KOSZ/Kelner-Orecchia anywhere in the DBs).
- **Spectral sparsification in practice** — N8 (inGRASS, incremental). Not touched.
- **HIF-DE/HIF-IE near-linear direct solvers** — N3 (multifrontal mentioned there only
  as the baseline being beaten). The *supernodal-vs-multifrontal* kernel/tree question
  itself is ABSENT from all DBs (grep: "supernodal" zero hits; "multifrontal" appears
  only inside N3's framing).
- **Fill-reducing orderings** (METIS/nested dissection/AMD/spectral-Fiedler/learned/
  matching) — grep-verified ABSENT from all DBs ("METIS", "nested dissection",
  "minimum degree", "Fiedler", "fill-reducing": zero hits). This is the campaign's
  largest uncatalogued numerical-computing graph-algorithm surface and the core of my
  assignment.
- **SpMV/SpMM/SpTRSV, randomization, BLIS packing, Strassen, BLR/HSS compression**
  — covered by P7-num1/num2 and earlier DBs; not touched. (NLA-6's BLR entry compresses
  frontal/fill blocks *low-rank*; NUM3-D below is about the *structural* supernodal vs
  multifrontal execution question at full rank — a different point, cross-linked.)

**Dropped for verifiability (disclosed per rules):** the "2025 deterministic
O(m log^O(1) n) directed-Laplacian solver" claim (search-synthesis framing; I could not
pin a primary author/venue within budget — logged only as an unattributed 2025 direction,
no number booked); the exact iteration-count constant "66 million" for KOSZ on the BA
graph is quoted as printed in the fetched HTML but the harness's convergence setting
depended on it (kept, with the caveat in-text); the Gould–Hu–Scott 2007 per-solver
factorization-time tables (PDF not fetched; the MA57-won-the-bake-off *direction* is
multi-source corroborated, no absolute numbers booked).

---

## 1. NUM3-A — The ordering amortization law: multilevel ND minimizes fill, but a *cheaper* ordering can minimize TOTAL solve time [ACADEMIC, in-paper measured]

- **Mechanism:** Ashcraft, Duff, Hogg, Scott & Thorne, "Nested dissection revisited"
  (RAL-TR-2016-004, April 2016 — the design report for SPRAL ND, the ordering layer
  behind HSL MA86/MA87-class solvers). The report's headline finding, verified from the
  primary text: **multilevel methods generally produce the best orderings in fill-in and
  factor flops, but a non-multilevel ordering that is significantly less expensive to
  compute can reduce the total solution time** — i.e., ordering quality and ordering cost
  are two terms of one single-core budget, and the cheap ordering wins wherever
  (n × factorization-work saving) < (ordering-time saving). Supporting machinery:
  level-set and half-level partitioners, dense-row/column removal before ordering
  (near-dense rows poison every ordering algorithm — the report's §3.1).
- **Novelty vs DB:** the DB has no ordering entry at all (grep-verified). This is the
  *trade law* that governs the whole ordering lane: it prevents the naive "always spend
  more on ordering" reading of NUM3-B and is the exact shape of the campaign's
  composition laws (a lever with its own cost term, crossover-dependent).
- **Evidence class:** [ACADEMIC, in-paper measured] — HSL/SPRAL production-grade
  experiments across practical applications; per-matrix crossover points are in the
  report's tables (not extracted into this report — the PDF's table extraction was
  partial; the *direction* is the verified claim).
- **Single-core judgment:** fully pure — ordering is a single-thread graph pass; the
  trade is sharpest on one core where ordering time cannot be hidden on another thread.
- **Honest band:** [MODEL from the verified direction] on 3D-class problems the
  fill/flop gap between a good cheap ordering and multilevel ND is typically small
  (tens of percent) while ordering-time gaps are large factors (AMD/RCM-class cost
  ≪ METIS-class); crossover in total time sits at small n and at few-RHS usage —
  expect the cheap ordering to win total time below roughly 10⁵–10⁶ nnz on one core,
  multilevel ND above; unmeasured on our rig, treat the crossover as unknown.
- **Cheapest falsifier (½ day):** on the rig, single core: order a 3D-FEM Laplacian
  (n ≈ 10⁴, 10⁵, 10⁶) with (a) AMD, (b) RCM, (c) METIS-ND; time ordering + CHOLMOD
  factorization end-to-end. Prediction to falsify: (c) wins total time only at the
  largest n. If METIS wins everywhere, the amortization law does not hold on this core.

## 2. NUM3-B — Measured ordering-family head-to-head on identical matrices: spectral (Fiedler) ordering beats METIS-ND on fill-in ratio AND LU factorization time; AMD collapses on 3D-class; the learned family claws back ~20% [ACADEMIC, in-paper measured]

- **Mechanism:** the Factorization-in-Loop paper (GNN-based proximal fill-in
  minimization, arXiv:2511.09093, AAAI 2026; Chinese Academy of Sciences) reports, on
  SuiteSparse classes (CFD/MRP/SP/2D3D/TP/Other), a fill-in-ratio and **LU factorization
  time** table for every classical ordering family on the *same* matrices. Verified from
  the fetched table (fill-in ratio | LU time, seconds, "All" column): Natural 361.73 |
  679.09; **AMD 344.55 | 535.30; METIS-ND 91.19 | 123.52; Fiedler (spectral) 86.71 |
  65.28**; SeS_e 90.61 | 72.31; GPCE 90.52 | 65.21; UDNO 86.29 | 57.49; PFM 86.14 |
  (lowest in-class, abstract: −20% fill / −17.8% LU time vs SOTA baselines). Two honest
  readings: (1) **spectral ordering — usually dismissed as O(n³)-cost envelope-ordering —
  produced less fill AND ~1.9× less LU factorization time than METIS-ND on this suite**;
  (2) **AMD's degree heuristic collapses by ~4× in fill against separator-based
  orderings on 3D-class problems** (the classical 2D/3D asymptotics in measured form:
  ND gets O(n log n)/O(n^{1.5}) on 2D; degree heuristics blow up in 3D). Corroborating
  lineage: Pothen–Simon–Wang's spectral nested dissection measured **spectral vertex
  separators averaging ~65% the size of nested-dissection separators** on meshes.
- **Caveats (logged):** the LU-time column **excludes the ordering computation cost** —
  a Lanczos-computed Fiedler vector is far cheaper than the paper's table's
  "O(|V|³)" worst-case label suggests, but it is nonzero, and NUM3-A's law prices it;
  single factorization per ordering (no multi-RHS amortization column); the platform's
  BLAS and thread setting are the authors' (likely multi-threaded on large matrices —
  the *ratio between ordering families* is the claim, not absolute seconds).
- **Novelty vs DB:** entirely new surface (grep-verified absent). It prices the frontier
  question's first axis directly: ordering quality is a ~2× lever on factorization time
  *between ordering families*, larger than any single sparse-kernel micro-win in the
  campaign's portfolio, and it is free at the algorithm-choice level.
- **Evidence class:** [ACADEMIC, in-paper measured] with the exclusions above.
- **Single-core judgment:** pure — ordering choice changes only the work executed by
  the (single-thread) factorizer; spectral ordering via Lanczos/LOBPCG is serial-friendly.
- **Honest band:** on 2D/3D-structured and CFD-class matrices: expect
  spectral ≈ METIS ± 20% in fill, with the winner family-dependent; AMD ≤ 1.0×
  (often ~0.25× of METIS's quality) on 3D-class, ≈ 1.0–1.5× on very sparse
  low-degree graphs where AMD is the right cheap default (its ordering cost is the
  lowest of the three). Do NOT book the learned-family 20% without an inference-cost
  audit (GNN ordering time is not in the table).
- **Cheapest falsifier (1 day):** on the rig, single core, one 3D-FEM and one CFD
  SuiteSparse matrix: orderings (a) AMD, (b) METIS, (c) Fiedler via 30 LOBPCG
  iterations; time *ordering + CHOLMOD factorization* end-to-end. Prediction to
  falsify: (c) ≥ (b) in total time at n ≥ 10⁵ despite ordering cost; (a) loses by
  ≥ 2× in factorization time. If (b) wins total time against (c), NUM3-B's spectral
  result does not transfer past its authors' suite.

## 3. NUM3-C — Matching-based "orderings" are the stability tool of nonsymmetric LU, and *optimal* matchings are unnecessary [ACADEMIC]

- **Mechanism:** in nonsymmetric LU, matchings do not minimize fill — they
  **maximize the product of chosen diagonal entries** (maximum-product matching, mc64
  in HSL) so pivoting is stable and delayed pivots are suppressed, *after* which the
  fill-reducing ordering runs. Langguth & Uçar, "Using sub-optimal perfect matchings
  in sparse direct solvers" (HAL hal-05635926, 2026): measured across a large matrix
  set that the weight of an *arbitrary* (greedy-found) perfect matching is in the
  overwhelming majority of cases very close to the optimal one, and that sub-optimal
  matchings combined with standard matrix scaling deliver good results inside **two
  sparse direct solvers** — i.e., the O(α·m·√n)-ish optimal-matching machinery can be
  replaced by a cheap greedy pass with little quality loss. Downstream corroboration
  (direction, no numbers booked — see Dropped): Gould–Hu–Scott's TOMS 2007 bake-off of
  symmetric-indefinite solvers found MA57's default **MC64 scaling** decisive for its
  win over MUMPS/PARDISO/BCSLIB-EXT.
- **Novelty vs DB:** uncatalogued (grep: "matching" in the sparse-solver sense — zero
  hits). It fills the third axis of the assigned question: METIS (fill) vs spectral
  (separator quality, NUM3-B) vs matching (numerical stability + the preprocessing
  that makes any ordering's fill factor realizable).
- **Evidence class:** [ACADEMIC, in-paper measured] — Langguth–Uçar experiments in two
  solvers; mc64's necessity is production lore backed by the TOMS bake-off direction.
- **Single-core judgment:** fully pure — greedy matching and scaling are O(m)
  serial passes; optimal matching algorithms are also single-core-feasible but the
  entry's point is that they are *unnecessary*.
- **Honest band:** the win channel is not raw speed but (a) enabling the fill
  reductions NUM3-B books (without stable diagonals, indefinite solvers delay pivots
  and fill explodes), and (b) deleting the optimal-matching cost (a small constant
  fraction of factorization time). Book **~1.0× time directly**; treat as a
  precondition for the NUM3-A/B bands, plus a small saving from greedy-vs-optimal
  matching (sub-factor).
- **Cheapest falsifier (½ day):** MUMPS or SuperLU, single core, one hard
  indefinite SuiteSparse matrix: full mc64 vs greedy matching + row scaling; compare
  LU time and delayed-pivot count. Kill: greedy loses ≥ 20% time or 2× delayed pivots
  on more than a small minority of matrices.

## 4. NUM3-D — Supernodal vs multifrontal on one core: two levels of the same idea; the ordering sets the kernel size, and structure-adaptive tiling (sTiles) now beats every fixed structure [ACADEMIC, in-paper measured]

- **Mechanism:** both classes get their speed from running **dense BLAS-3 kernels**
  instead of column ops; they differ in where the dense blocks live. *Supernodal*
  (Ng–Peyton lineage; CHOLMOD): groups of factor columns with identical sparsity
  pattern become supernodes; dense GEMM/TPP on supernodes via the elimination tree;
  CHOLMOD's paper states the design goal of "a substantial fraction of BLAS-3 peak."
  *Multifrontal* (MA41/MA57/MUMPS lineage): each tree node **assembles a frontal
  matrix** (original entries + pending updates from children), factors it densely,
  and pushes the contribution block up. The single-core behavior is governed by the
  same two quantities: **how large the dense block is** (set almost entirely by the
  ordering — NUM3-A/B) and **how much assembly/scatter overhead each class pays**
  (multifrontal pays front assembly; supernodal pays for pattern-uniformity it only
  sometimes has). Where supernodes are small (irregular, near-random sparsity) both
  degenerate toward column-oriented sparse code at a small fraction of peak; the
  historical bake-off direction (Gould–Hu–Scott TOMS 2007, multi-source corroborated)
  is that the multifrontal MA57 won the symmetric-indefinite evaluation on robustness
  *and* speed — pivoting and front assembly generalize better than fixed supernodes.
  The 2025–26 state of the art resolves the degenerate case by abandoning the fixed
  choice: **sTiles** ("Dense Matrices Are Alike; Sparse Matrices Are Sparse in Their
  Own Way: A Structure-Adaptive Tile Cholesky Factorization," arXiv:2609.29765, KAUST):
  a lightweight symbolic-phase selector reads the factor's sparsity pattern and routes
  each tile — across matrices *and within one matrix* — to dense / semisparse
  (new *active-column tile* storing only columns the factorization will touch, so
  banded/arrowhead structures still reach BLAS-3 efficiency) / sparse regimes on one
  static schedule; verified from the fetched abstract: **beats the best fixed
  single-structure mode by 1.6–2.6× summed over a 60-matrix SPD suite, and every
  alternative solver (MUMPS, PaStiX, CHOLMOD, symPACK, oneMKL PARDISO) by 1.8–12.5×
  (Intel) / 2.6–10.1× (AMD)**, with the largest gains on the most structured
  (semisparse) matrices; workload motivated by INLA, where one pattern is
  refactorized thousands of times.
- **Novelty vs DB:** supernodal/multifrontal absent (grep-verified). sTiles is the
  campaign's X2 representation-switch operating *inside* a direct solver — per-tile
  format switching beats any single global format by ~2× on the same matrices, the
  same shape as C5/rt-c5's representation lesson, and it is the first DB entry where
  the "structure-adaptive data structure" lever appears in numerical linear algebra
  (cross-link: NUM1-B JitSpMM is the same idea one level down, per-matrix codegen).
- **Evidence class:** [ACADEMIC, in-paper measured] — sTiles numbers verified from the
  fetched primary text; caveat: Xeon/EPYC nodes, shared-memory (likely multi-threaded)
  executions; the *regime-relative* ratios are the claim, not single-core absolutes.
  CHOLMOD "substantial fraction of BLAS-3 peak" is [ACADEMIC, author claim].
- **Single-core judgment:** pure in mechanism — supernodal and multifrontal
  factorizations are both single-threadable; the sTiles selector is a symbolic-phase
  serial pass. The measured sTiles suite numbers must be de-rated for threads before
  any single-core booking; the *direction* (adaptive beats fixed) is kernel-level.
- **Honest band:** on one core, for SPD factorization at fixed ordering:
  supernodal ≈ multifrontal within a small factor (≪ 2×) when supernodes are large
  (3D mesh problems), both far from dense-GEMM peak as supernodes shrink; the
  ordering choice (NUM3-B) moves factorization time by more than the
  supernodal/multifrontal choice does — the *ordering is the bigger lever*, the
  kernel type is second-order. sTiles-class adaptation: expect 1.5–2.5× over a
  single fixed mode on structured-semisparse workloads single-core [MODEL from the
  suite-relative ratios]; ~1.0× on uniformly irregular sparsity.
- **Cheapest falsifier (1 day):** single core on the rig: CHOLMOD (supernodal) vs
  MUMPS (multifrontal) on one 3D-FEM Laplacian and one irregular CFD matrix at
  fixed METIS ordering, plus an INLA-style refactorization loop (100 refactorizations,
  same pattern). Predictions to falsify: (1) the two solvers land within 2× of each
  other on both matrices at fixed ordering; (2) reordering (NUM3-B) moves total time
  more than solver choice does. If solver choice dominates ordering choice, this
  entry's priority ranking is wrong.

## 5. NUM3-E — The near-linear Laplacian solver, measured on one core: the asymptotics are real and the constants are memory-access-shaped — KOSZ loses to *unpreconditioned* CG at every reachable size [ACADEMIC, in-paper measured — the theory-vs-reality centerpiece]

- **Mechanism:** KOSZ (Kelner–Orecchia–Sidford–Zhu 2013: low-stretch spanning tree +
  residual-tree correction cycles, O(m log^{1/3} n log^{1/3} log n) in theory) is the
  cleanest near-linear Laplacian solver ever implemented. The measured case study
  "Is Nearly-linear the same in Theory and Practice? A Case Study with a Combinatorial
  Laplacian Solver" (arXiv:1502.07888, with the follow-up "Engineering a Combinatorial
  Laplacian Solver: Lessons Learned," Algorithms 9(4):72, 2016 — Koutis-line authors)
  verified from the fetched HTML: **(a)** the near-linear scaling *is* there —
  Levenberg–Marquardt fits of wall time/cycles/FLOPs/memory accesses on 2D grids give
  exponent b ≈ 1 (linear from ~650×650) vs CG's b ≈ 1.5–1.6 (matching CG's O(n^{1.5})
  theory); **(b)** the hidden constant is so large that KOSZ **cannot compete with
  unpreconditioned CG even on a 1000×1000 grid** — "since KOSZ turns out to be not
  competitive, we do not need to compare it to more sophisticated algorithms";
  **(c)** on a Barabási–Albert graph (25,000 nodes, 100,000 edges) the *best tuned*
  KOSZ setting needed ≈ 66 million iterations (~3000 SpMV-equivalents in time) to
  reach relative residual 10⁻⁴, vs **204 SpMVs for unpreconditioned CG**; **(d)** the
  gap decomposition: FLOPs difference ≪ memory-access difference ≪ runtime difference
  — **the practical performance is bounded by memory access patterns, not floating
  point operations**.
- **Novelty vs DB:** N1 logged that the lineage "actually works in practice" via
  CMG/LAMG; the *negative* half — the theory-first algorithm whose near-linearity is
  confirmed but which loses to plain CG by orders of magnitude on one core, with the
  loss mechanism *identified as memory-access structure* — is uncatalogued. It is the
  sharpest measured instance of the campaign's central lesson in numerical computing:
  **asymptotic work reduction is worthless if it worsens the access pattern** — the
  exact L7-law shape (latency/miss-throughput regime vs FLOP count), found in the wild.
- **Evidence class:** [ACADEMIC, in-paper measured]; iteration counts and fit
  exponents verified from the primary text.
- **Single-core judgment:** fully pure — the study is single-threaded by design
  (cycles, one core; memory-access counters).
- **Honest band:** KOSZ-class tree-preconditioner solvers on one core: 1.0× vs CG
  at any workload-relevant size (n ≤ ~10⁶ edges); the theoretical scaling advantage
  would only pay off at sizes far beyond single-core memory. Book nothing.
- **Cheapest falsifier:** none needed — this entry IS the measurement; its falsifier
  is any credible single-core measurement showing a tree-preconditioner solver beating
  even unpreconditioned CG below 10⁶ edges (none exists to my search budget).

## 6. NUM3-F — Evidence UPDATE to phase5-F6a N1: the Kyng–Sachdeva approximate-Cholesky lineage actually shipped (AC/AC2), and its measured differentiator is *robustness*, not speed [ACADEMIC, in-paper measured, primary-verified]

- **Mechanism:** Gao, Kyng & Spielman, "Robust and Practical Solution of Laplacian
  Equations by Approximate Elimination" (arXiv:2303.00709v2, 2023): PCG preconditioned
  by a sampled approximate Cholesky factorization (Kyng–Sachdeva FOCS 2016 lineage —
  eliminate one row at a time, update the remainder by **sampling that provably
  maintains connectivity** in the remaining structure), AC (1 sample/entry) and AC2
  (2 samples/entry), implemented in **Julia, single-threaded**. Verified from the
  fetched primary text (worst-case total solve time per nonzero entry, residual 10⁻⁸):
  **AC2 < 7.2 µs/nnz across ALL tests — the only solver tested that converges
  everywhere** (all large SDDM SuiteSparse matrices up to 200M nnz + generated
  families); AC typically 1.5–2× faster but fails on engineered "Sachdeva stars";
  on grid problems CMG reaches **0.67 µs/nnz** and HyPre **0.77 µs/nnz** worst case —
  up to 4.1×/6.3× faster than AC/AC2 — **but CMG, HyPre, PETSc-BoomerAMG, and
  MATLAB-ICC all crash or fail to converge on some instances from a majority of the
  families tested** (Table 1 shows Inf for both CMG and HyPre on the full
  SuiteSparse SDDM set; ICC 2.44–4.76 µs/nnz on grid classes, also failing).
- **Update to N1:** N1's verdict ("CMG fastest on average, LAMG robustness winner,
  both dominate direct solvers") is now **amended** by this 2023 head-to-head:
  on general SDDM structure CMG/HyPre are *unreliable* (hard failures, not outliers),
  and the AGE-lineage solver wins the robustness crown that N1 gave to LAMG, at a
  ≤ 4–6× speed concession vs CMG's grid best-case. The theory-lineage solver's real
  shipped value is **never failing**, i.e., the property that lets a portfolio adopt
  it without a fallback path — the numerical mirror of the campaign's
  sink-verification/semantics discipline (NLA-7, P7-num2).
- **Novelty vs DB:** update, not new entry (deconfliction §0). The numbers are new to
  the DB; the single-threaded framing is now primary-verified (the abstract's own
  claim), closing the thread-setting caveat N1 left open.
- **Evidence class:** [ACADEMIC, in-paper measured, single-threaded by the authors'
  own statement; primary fetched this session].
- **Single-core judgment:** fully pure.
- **Honest band:** unchanged from N1's shape, now priced: Laplacian/SDDM solve
  segments on one core — CMG-class 0.67–0.77 µs/nnz on grid families when they
  converge (fastest), AC2 1.4–7.2 µs/nnz everywhere; vs CHOLMOD-class direct
  factorization the 3D-fill asymptotics still dominate at large n (the N1 falsifier
  stands: CMG vs CHOLMOD single-thread, kill < 3×).
- **Cheapest falsifier:** N1's existing falsifier (CMG vs CHOLMOD on the campaign's
  own workload-derived Laplacian, OMP_NUM_THREADS=1), extended with the AC2 Julia
  code (public, github.com/danspielman/Laplacians.jl) on the same instance: kill
  if no tested near-linear solver achieves ≥ 3× vs CHOLMOD end-to-end.

## 7. NUM3-G — The 2021–25 asymptotic frontier: log-factor improvements keep landing with zero measured single-core residue [THEOREM/ACADEMIC + MODEL — negative-space ruling]

- **Mechanism:** the best *proven* undirected Laplacian-solver expected runtime moved
  from Cohen et al. 2014's O(m √log n · log^{O(1)} log n · log(1/ε)) to
  **Saranurak & Wang, "Ultrasparse Ultrasparsifiers and Faster Laplacian System
  Solvers" (SODA 2021 / ACM ToA 2023): O(m · log^{O(1)} log n · log(1/ε)) expected**
  (verified from primary abstracts) — i.e., the sparsifier-recursion depth's leading
  √log n is gone, leaving iterated-log factors. A 2025 direction additionally reports
  the **first deterministic almost-linear-time solver for *directed* Laplacians**
  (O(m log^{O(1)} n log(1/ε)) — attribution unpinned within budget; logged as
  unattributed direction, see Dropped). Kyng & Baumann (SPAA 2024) parallelized
  approximate Gaussian elimination with work-efficiency — relevant only beyond one
  core. Meanwhile a 2026 continuation extends near-linear solvers to graph
  **p-Laplacians** (arXiv:2607.03503, continuation in p).
- **Novelty vs DB:** the DB has the ST-lineage *practice* story (N1) but no entry
  pricing the *theory frontier itself*. The ruling logged here is negative-space:
  **every measured theory-vs-practice datapoint in this report (NUM3-E, NUM3-F) shows
  the winning quantity on one core is the memory-access pattern, not the polylog
  factor** — a √log n → log log n improvement (~5–10× fewer sparsifier levels in
  the constant hidden behind log^{O(1)}) has never been measured as an end-to-end
  single-core win, and the KOSZ precedent (NUM3-E) shows the memory-access constant
  swallows polylog improvements by orders of magnitude at reachable n. Expected
  measured single-core value of the entire asymptotic lane: **1.0×** for any
  foreseeable workload [MODEL from NUM3-E/F].
- **Evidence class:** [THEOREM] (Saranurak–Wang complexity, primary-verified) +
  [MODEL] for the single-core ruling; the directed-2025 item [ACADEMIC, unattributed
  flag].
- **Single-core judgment:** pure — the ruling is that the lane has no single-core
  payoff channel; its transferable content is the *algorithmic idea* class (sampling
  that maintains connectivity — what made NUM3-F shippable), not the exponent.
- **Honest band:** book 1.0×; do not book any polylog improvement.
- **Cheapest falsifier:** none runnable — the falsifier is historical: any measured
  end-to-end single-core win by a log-factor-reduced solver over its predecessor at
  n ≤ 10⁸ nnz. Does not exist in the searched literature (2013–2026).

---

## Dropped / unverifiable claims (stated per rules)

1. **"2025 deterministic directed-Laplacian near-linear solver"** — search-synthesis
   attribution ("deterministic O(m log^O(1) n log(1/ε)) for directed Laplacians")
   could not be pinned to a primary author/venue within budget. **Dropped as a
   citable claim; kept as an unattributed direction in NUM3-G with a flag.**
2. **Gould–Hu–Scott 2007 absolute factorization-time tables** (MA57 vs MUMPS vs
   PARDISO numbers) — PDF not fetched; only the multi-source-corroborated
   *direction* ("MA57 won; MC64 scaling decisive") is used, no numbers.
3. **PFM's "20% fill / 17.8% LU-time reduction"** — kept only as the paper's own
   abstract claim; the full PFM row's LU time was cut in the fetched table and its
   inference (GNN) cost is not in the comparison — not booked as a band.
4. **Exact per-matrix crossover points in RAL-TR-2016-004** — table extraction from
   the PDF was partial; the trade *direction* is the verified claim; crossover
   numeric band in NUM3-A is [MODEL], labeled as such.
5. **sTiles on a single core** — measured on multi-threaded Xeon/EPYC; only
   regime-relative ratios and the mechanism are used (§4 caveat).

## Composition notes (no numbers multiplied across unrelated entries)

- NUM3-A/B/C are one decision layer (ordering + matching preprocessing) feeding
  NUM3-D (factorization kernels): their bands compose **additively in time**
  (ordering cost + factorization cost), never multiplicatively — the ~2× NUM3-B
  lever is *in* the factorization time NUM3-D measures, so booking both multiplies
  one win twice.
- NUM3-E/F/G are one lineage (near-linear Laplacian solvers) at three statuses:
  measured-negative (E), measured-robust (F), theorem-only (G). The lane's only
  bankable single-core band lives in NUM3-F's robustness framing.
- None of these entries reaches beyond T1 (algorithm-level swaps with public code:
  METIS/SPRAL ND, CHOLMOD, MUMPS, Laplacians.jl) — consistent with the campaign's
  T3 verdicts for source-level swaps, but these are *library-configuration* swaps,
  the cheapest class the campaign has.

## TOP-3 (ranked for the 10×-single-core question)

1. **NUM3-B — ordering quality is a measured ~2× lever on factorization time between
   ordering families, with spectral (Fiedler) ordering beating METIS-ND on BOTH
   fill-in ratio (86.71 vs 91.19) and LU time (65.28 vs 123.52 s) on SuiteSparse
   classes, and AMD collapsing ~4× on 3D-class.** Grep-verified absent from the DB;
   pure single-core; one-day falsifier; and it prices the largest per-decision
   software win this frontier has produced. The ordering is chosen once per matrix —
   exactly the "one cheap pass, whole-factorization payoff" shape the campaign loves.
2. **NUM3-E — the KOSZ measured negative: near-linear scaling confirmed (b≈1 vs
   CG's 1.5–1.6) yet it loses to UNPRECONDITIONED CG everywhere below ~10⁶ edges,
   with the loss decomposed as memory-access-pattern-bound, not FLOP-bound.** The
   cleanest external replication of the campaign's L7 law inside graph algorithms,
   and a hard fence on the entire "asymptotically better algorithm" lane: on one
   core, asymptotics only pay through the memory-access pattern they induce.
3. **NUM3-F — the AC/AC2 evidence update: the theory lineage shipped, single-threaded,
   and its measured differentiator is robustness (AC2 converges on 100% of tests,
   ≤ 7.2 µs/nnz) while the faster CMG (0.67 µs/nnz on grids) hard-fails on most
   general families.** Amends N1's ranking, closes the thread-setting caveat, and
   identifies the adoptable property for a portfolio: never-failing near-linear
   solvers at a ≤ 4–6× concession on their best case.

**Frontier summary (one paragraph):** on ONE core, the direct-solver stack is:
matching preprocessing (stability, greedy ≈ optimal — NUM3-C) → ordering (the ~2×
quality lever, spectral competitive with METIS, AMD a 3D trap — NUM3-A/B) →
factorization kernel (supernodal vs multifrontal is second-order at fixed ordering;
structure-adaptive tiling is the 2025 winner — NUM3-D). The near-linear Laplacian
lane splits cleanly: theory keeps improving polylogs with zero measured single-core
residue (NUM3-G), the first implemented theory solver lost to plain CG by
memory-access-pattern-bound orders of magnitude (NUM3-E), and the lineage's shipped
success (NUM3-F) won on never-failing robustness, not speed. The implementation gaps
that remain: no single-core measurement of sTiles-class adaptive solvers, no
end-to-end ordering-cost accounting for spectral/learned orderings, and no
crossover map for the cheap-vs-multilevel ordering trade on modern cores — all
half-day falsifiers, all with public code.

*No git operations; this file only. Entries STAGED here, not merged into any DB.*
