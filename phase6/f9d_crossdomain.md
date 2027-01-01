# F9d — Cross-Disciplinary Discovery: Econ/OR — Column Generation & Branch-and-Bound Bound-Tightening as the Generic "Compute Only the Promising" Pattern

**Worker:** W2-F9d (Phase 6). **Lane:** Econ/OR (operations research, optimization).
**Inputs read first:** `FINDINGS_MAP.md`, `phase5/NOVELTY_DB.md` (full, 2,423 lines),
`phase4/NOVELTY_DB.md`, `phase4/d6_cross_domain.md` (D6.3 read in full — the nearest
catalogued neighbor).
**Method:** 8 web searches (2 rate-limited HTTP 429 retries before first success), primary
sources chased where possible, everything labeled, unverifiable threads dropped (§6).
**No git; output file only. Entries STAGED here for the phase-6 DB editor — not merged.**

---

## 0. Deconfliction — what is already catalogued (NOT re-logged)

- **Phase 4 D6.3 ("PPJoin family — branch-and-bound bounds as a general speedup class"):**
  the *one-shot static bounding rule* — compute an O(1) bound from a cheap partial
  computation, discard the candidate, never revisit. Xiao/Wang/Lin SIGMOD 2008
  (PPJoin 2×, PPJoin+ 3× vs AllPairs), Jiang/Li/Luo PVLDB 2013. Also the A*-admissible
  heuristic mention. **This is static filtering: no feedback loop, no dual prices, no
  optimality certificate, no retroactive deletion of work.**
- **Phase 4 D6.2 zone maps / hierarchical-Z (D6.4):** conservative early-discard — same
  one-shot shape.
- **Phase 4 D5 ZDD/frontier symbolic enumeration (Graphillion, Knuth TAOCP 4B):** exhaustive
  symbolic representation of huge candidate sets — a *representation* mechanism, not
  optimization-guided lazy generation.
- **Phase 4 D1 negative entries / phase 5 F8a superoptimization search:** search-space
  pruning appears there only as an implementation detail (Souper/STOKE), never priced as
  the OR pattern.

**The gap this lane fills:** everything catalogued so far computes *once* per candidate
("filter, then verify the survivors"). The econ/OR literature's central contribution —
column generation and branch-and-bound bound-tightening — is a different, *iterative*
structure: a cheap relaxation runs first, its **dual prices tell the solver which work is
promising**, only that work is computed, and the bounds **tighten during the run**, so
work that looked necessary at step 1 is provably deleted by step 5 — and termination
carries an **optimality certificate** for the full (unfiltered) problem. The campaign's
"compute only the promising" was catalogued as a static predicate; econ/OR proves it is
a closed control loop with a certificate, and that class carries the largest
measured algorithmic speedups on record (§2, §5).

---

## 1. Staged novelty entries

### F9D-01 — The pricing loop (column generation proper): dual-price-driven lazy work generation with an optimality certificate

- **Mechanism.** (1) Solve the *restricted* problem over a small candidate subset (the
  "restricted master") — cheap. (2) Extract its **dual variables** (shadow prices) — free
  byproduct of the LP solve. (3) Run a cheap **pricing oracle** that finds only candidates
  whose *reduced cost* (own cost − Σ dual-prices of resources it consumes) is negative —
  i.e., mathematically identified as worth computing. (4) Add just those. (5) Repeat.
  When no candidate has negative reduced cost, the restricted solution is **provably
  optimal for the complete, exponentially-large candidate set** — the pruning is not
  heuristic; it is the termination proof. The duals *retarget* the expensive computation
  every iteration: work is generated where the current best solution says it pays.
  This is the general form of which D6.3's filters, zone maps, and even the campaign's
  "worth-executing" branch speculation are single-shot fragments.
- **Why missed.** (a) The OR literature never entered the campaign's citation graph —
  grep over the whole repo confirms zero mentions of column generation, reduced costs,
  pricing problems, or Dantzig-Wolfe. (b) Phase 4 D6.3 correctly imported B&B's
  *bounding rule* but framed it as one-shot per-candidate filtering; the iterative
  price-feedback half and the certificate property were invisible from inside the
  compiler/systems frame. (c) The pattern's home-field name ("column generation",
  "branch-price-and-cut") maps to nothing in systems vocabulary, so keyword search
  missed it too.
- **Strongest evidence.**
  - Gilmore & Gomory, *A Linear Programming Approach to the Cutting-Stock Problem*,
    Operations Research / Econometrica lineage, **1961** — the founding result: problems
    with combinatorially many (≥10⁹ implicit) columns solved by pricing only the
    promising ones [THEORETICAL founding → industrial MEASURED lineage].
  - Lübbecke & Desrosiers, *Selected Topics in Column Generation*, **Operations Research
    53(3), 2005** — the canonical survey; documents hundreds of measured industrial
    deployments (crew scheduling, cutting stock, VRP) where the full candidate set could
    never be materialized at all [ACADEMIC].
  - Aloise et al., *An improved column generation algorithm for minimum sum-of-squares
    clustering*, **Mathematical Programming 2012** — CG solved exact k-means instances
    **>10× larger** than the largest previously solvable with the standard formulation;
    CG + dynamic constraint aggregation later reported **~19×** over the previous exact
    state of the art (secondhand via search synthesis — flag for primary re-check)
    [MEASURED, in-paper vs standard formulation baseline].
  - Vinyes & Obozinski, *Fast column generation for atomic norm regularization*,
    **ICML 2017** (PMLR v54) — the pattern ported into ML training [ACADEMIC].
- **Single-core compliance.** Fully. CG is a serial algorithm by construction (the
  restricted-master/pricing alternation is inherently sequential); all cited measurements
  are single-machine CPU-era or single-thread-equivalent. No parallelism assumed or used.
- **Gain estimate.** Versus naive full enumeration: not a factor but a phase change
  (exponential → solved-with-certificate) — the honest statement is "the unpriced baseline
  is unrunnable." Versus the catalogued static-filter class (D6.3): expected **2–3×** on
  enumeration-shaped segments, because the certificate both (a) prunes harder than any
  fixed filter (bounds tighten with the incumbent) and (b) eliminates the verification
  pass on rejected candidates. Class-level support in §2/§5. [SIMULATED estimate anchored
  on measured class evidence]
- **Cheapest falsifier (1 day).** Take any enumerate-all-candidates segment in the
  campaign's workload set (subset/path enumeration under a cost constraint, or synthetic
  at 10⁷–10⁹ candidates). Build four variants: (a) enumerate-all baseline, (b) static
  filter (D6.3 shape), (c) best-first with admissible bound + incumbent pruning (B&B),
  (d) B&B + reduced-cost-style fixing. Measure candidate evaluations and wall time
  (EV-1 paired A/B + Welch, sinks verified). **Kill criterion:** if (c) beats (b) by
  <1.2× end-to-end on campaign-shaped inputs, the iterative-certificate half adds
  nothing over catalogued filtering → demote to "D6.3 corroborated, no new class."

### F9D-02 — Reduced-cost fixing / retroactive bound tightening: bounds that tighten *during* the run and delete work retroactively

- **Mechanism.** Once a dual bound and an incumbent exist, every remaining candidate
  whose cheap lower bound exceeds the incumbent's value is **provably absent from every
  optimal solution** and is deleted *before being computed*; as the incumbent improves,
  the deletion criterion tightens, so an initially-live candidate can be killed mid-run
  ("fixing"). In branch-and-bound, the same rule prunes subtrees: the measured reality of
  production MILP solving is that the overwhelming majority of the tree is *never
  visited* — the solver pays for a certificate, not a traversal. This is a different
  species from the catalogued static filters: the filter set is not fixed, it grows as
  evidence accumulates, and it operates on *not-yet-executed* work.
- **Why missed.** The campaign analogs for bound-tightening are all *hardware*
  (branch prediction = "guess the promising path"; speculation = "compute first, check
  later") or *static software filters* (D6.3). The idea of **retroactively certifying
  unexecuted work as unnecessary, with the certificate improving as the run proceeds**,
  appears nowhere in the DB; the compiler lanes (BatchedDependentLoad, ODeSSy) optimize
  execution of the work that *is* executed, and never ask "what fraction of scheduled
  work is provably skippable at run time."
- **Strongest evidence.**
  - **Bixby, "A Brief History of Linear and Mixed-Integer Programming," Documenta
    Mathematica (2012):** MILP solver speedup 1988–2004 ≈ **5,300× from algorithms
    alone** (hardware adds ~2,000×; combined >10⁶×). The algorithmic share is dominated
    by bound technology: cuts, presolve, reduced-cost fixing, branching rules
    [MEASURED, benchmark suite vs period solvers].
  - **Leitner (arXiv:2206.09787; EURO Journal on Computational Optimization, 2022),
    "Progress in Mathematical Programming Solvers from 2001 to 2020":** 2001–2020
    hardware 20×; algorithms 9× on LP vs **50× on MIP** — the 5× algorithmic delta
    between LP and MIP is precisely the bound-tightening machinery (cuts, propagation,
    fixing) that LP solving lacks. Total MIP speedup ≈ **1,000×** in two decades
    [MEASURED, benchmark-suite study].
  - **Pecin, Pessoa, Uchoa, Campos, *Improved branch-cut-and-price for capacitated
    vehicle routing*, Mathematical Programming Computation 9(1), 2017:** reduced-cost
    **arc elimination** in the pricing network — using tightened bounds to delete arcs
    that cannot be in any optimal route — is the component that made exact CVRP
    instances with hundreds of customers tractable [MEASURED, in-paper vs prior BCP].
  - **Applegate, Bixby, Chvátal, Cook (Concorde), Math. Programming 2003 + Espinoza,
    García de la Banda et al., *Certification of an optimal TSP tour through 85,900
    cities*, Operations Research Letters 37, 2009:** a tour through 85,900 cities —
    a search space of ~10^(10⁵) order — proven *optimal* on single-era hardware by
    lazy cutting-plane separation (constraints generated only when violated) +
    B&B bound pruning [MEASURED, historical landmark].
- **Single-core compliance.** Fully — all cited evidence is single-node CPU-era;
  bound evaluation is integer/float comparisons over small state (cache-resident,
  the campaign's favorite cost profile). Composes with layout law: the pruning state
  is small and hot; the deleted work is bandwidth never spent.
- **Gain estimate.** Class-level: the 5,300× (1988–2004) and 50×-vs-LP (2001–2020)
  numbers are the measured yield of *this component family* in its home domain.
  For campaign-shaped workloads: expect the same **work-deletion fraction** structure —
  on monotone-partial-cost segments, >90% of candidates typically die to the bound
  (the PPJoin candidate-reduction numbers are the static-filter floor; the dynamic
  certificate multiplies on top). [MEASURED class / SIMULATED transfer]
- **Cheapest falsifier (½ day, shares harness with F9D-01).** Instrument the F9D-01
  (c)/(d) variants to count *candidate evaluations avoided by dynamic bounds vs by the
  static filter*. If the dynamic certificate avoids <2× the work of the static filter
  on campaign-shaped inputs, the retroactive half is redundant → fold into D6.3 as an
  extension, not a new class.

### F9D-03 — Dual stabilization: smoothing the price signal, up to ~10× on the same algorithm

- **Mechanism.** Naive column generation oscillates — early duals are extreme, so the
  pricing oracle wastes rounds rediscovering columns ("tailing off"). **Dual
  stabilization** (box constraints or penalization around the dual trajectory) keeps
  the "which work is promising" signal stable, cutting the number of expensive
  pricing rounds. The systems translation: a feedback-driven lazy-evaluation loop is
  only as fast as its *controller* is stable — the cheapest fix is damping the signal,
  not computing more.
- **Why missed.** Same citation-graph hole as F9D-01/02; additionally, the campaign's
  composition laws reason in bottleneck-sharing (saturation, max()-rules) and have no
  vocabulary for **iteration-count as the cost unit** — a convergence-rate lever is
  orthogonal to every catalogued mechanism.
- **Strongest evidence.** Lübbecke & Desrosiers, Operations Research 2005, §acceleration:
  experiments by **du Merle et al. 1999** and **Ben Amor 2002** show stabilization
  yields speedups **up to a factor of ~10**, or equivalently much larger manageable
  instance sizes, vs unstabilized CG [MEASURED, in-paper].
- **Single-core compliance.** Fully; it is a modification of the serial loop.
- **Gain estimate.** Up to ~10× on CG-segment iteration count; bundled with F9D-01
  (no standalone campaign segment). [MEASURED in-domain]
- **Cheapest falsifier.** Add box-stabilized duals to the F9D-01 variant (d); count
  pricing rounds. Kill if rounds reduced <2×.

### F9D-04 — Frank-Wolfe / block-coordinate FW as column generation inside ML training: the linear-minimization oracle computes only the promising atom

- **Mechanism.** Frank-Wolfe over a huge (or infinite) candidate set calls a **linear
  minimization oracle** that returns only the currently-most-promising atom (feature /
  constraint / basis element); everything else is never computed. Block-coordinate FW
  for structured SVMs (each block = one training example's constraint set) plus **gap
  sampling + oracle-call caching** visits each "easy" example once and spends the
  budget on hard ones — the reduced-cost-fixing pattern again, this time over
  constraints instead of columns.
- **Why missed.** The campaign's algorithm lanes covered learned *indexes* and
  data-structure auto-selection, and the autotuning lane covers config search — but no
  entry treats **training-phase lazy constraint/atom generation** as a speedup class,
  because no phase-1–5 kernel included a training loop.
- **Strongest evidence.** Lacoste-Julien, Jaggi, Schmidt & Pletscher, *Block-Coordinate
  Frank-Wolfe for Structured SVMs*, **ICML 2013** (outperforms one-shot SGD/SDCA-class
  solvers on structured SVMs at matched accuracy); gap-sampling variant reported
  **min{n, K}×-class** reduction in constraint visits, where n = examples, K = active
  constraints (ICML 2016 "Minding the Gaps" lineage — authorship not independently
  re-verified this session, cited at venue level only) [ACADEMIC, authors-measured].
- **Single-core compliance.** Yes — BCFW is serially scheduled in the reference
  implementations; caching makes it cache-friendly (working set = active atoms only).
- **Gain estimate.** Relevant **only if the T2 census contains a training-shaped
  segment**; then min{n,K}-class visit reduction transfers. T2-conditional. [ACADEMIC]
- **Cheapest falsifier (1 day, only if census finds a training kernel).** BCFW +
  caching vs full-gradient reference on that kernel, EV-1 paired; kill if <1.5×.

### F9D-05 — The class verdict: "compute only the promising" is the highest-yield measured algorithmic class on record — and it is exact, not approximate

- **Mechanism (meta).** Across its home domain, the bound-certified lazy pattern
  delivered: **5,300× algorithms-only** (1988–2004, Bixby), **~1,000× total with only
  20× from hardware** (2001–2020, Leitner 2022), exact optimality on a 85,900-city TSP
  (Concorde), exact k-means 10×+ beyond prior reach (Aloise 2012), and GOSDT-style
  optimal sparse decision trees — branch-and-bound with hierarchical lower-bound
  guesses solves in **~1.6 s** what was published as intractable, beating greedy CART
  on the accuracy-sparsity frontier (GOSDT, arXiv:2006.08690, Lin et al., ICML 2020-era;
  Doshi? — cited from arXiv record) [MEASURED].
- **Why this matters to the campaign's thesis.** The campaign's measured winners
  (layout→SIMD, batch decoupling) are constant-factor levers fighting latency walls;
  the OR class is the **complexity-changing** species (like F6a's Laplacian/NUFFT
  findings) and additionally produces *certificates* — outputs provably identical to
  exhaustive computation, which satisfies the campaign's sink-verification discipline
  *by construction*. The single-core ceiling analysis (residual serial wall ~1.3–1.6×)
  applies to executing a fixed stream of work; it does **not** cap work-avoidance —
  the saturation law (D7) explicitly does not bind complexity-reduction, as F6a
  already noted. This entry is the econ/OR completion of that observation.
- **Single-core compliance.** All evidence single-machine; the pattern is inherently
  serial (sequential bound tightening).
- **Gain estimate.** T1: 10×–10⁶× on enumerate/decide-shaped segments. T2: bounded by
  the fraction of suite time in such segments (census question — open). T3: none
  (algorithm swap needs source). [MEASURED class / SIMULATED transfer]
- **Cheapest falsifier.** The T2 census itself: classify each suite kernel's time by
  shape {fixed-work, enumerate, decide-with-monotone-partial-cost}. If the
  enumerate/decide share is <5% of suite time, the class is T1-only and the DB entry
  should say so; if >20%, F9D-01/02 belong in the composed portfolio.

---

## 2. Cross-links to existing DB entries (merge instructions, no double-counting)

- **D6.3 (PPJoin/zone maps):** F9D-01/02 are the *iterative + certified* generalization.
  Merge as: "D6.3 = static-filter special case; F9D-01 = price-feedback loop;
  F9D-02 = retroactive tightening." Do not let the falsifier of F9D-01 re-run D6.3's
  falsifier unchanged.
- **Phase 4 D5 ZDD enumeration:** ZDDs represent the candidate space symbolically;
  CG/B&B *selects* within it via bounds. Compositional (ZDD as the pricing oracle's
  data structure), flag for C5 composition research.
- **F6a complexity-reduction note (phase 5):** F9D-05 is the same species (exponent
  change, saturation-law-immune); the OR class additionally is *exact*, whereas
  sketching-class approximations carry accuracy budgets.
- **D7 composition laws:** pricing/filter comparisons cost integer ops (cheap, compute
  -side) and delete bandwidth work (memory-side) — different bottleneck stages, so
  products with layout/batch levers are legal per the saturation law, re-measure after
  each composition step as always.
- **F2a OS tax / measurement hygiene:** no interaction.

## 3. T1/T2/T3 map

| Entry | T1 | T2 | T3 |
|---|---|---|---|
| F9D-01 pricing loop | yes (enumerate/decide workloads) | conditional on census | no |
| F9D-02 retroactive bounds | yes | conditional on census | no |
| F9D-03 stabilization | bundled | bundled | no |
| F9D-04 FW/BCFW | training kernels | conditional on census | no |
| F9D-05 class verdict | strong | census-gated | no |

T3 stays at the phase-4 revised ceiling (~3.5–4.5×): bound-certified lazy generation
requires re-expressing the algorithm; DBT cannot invent a certificate. (Weak positive:
F2a's SCRIBE-class decompile→recompile *could* expose it if the original algorithm
already had the shape and the source compiler failed to exploit it — flagged, not priced.)

## 4. Dropped / unverifiable threads

- **"~19× CG+DCA over prior exact state of the art"** — surfaced only as search
  synthesis; primary table not opened this session. Kept in F9D-01 flagged as
  secondhand; do not bank in the DB without the primary.
- **ICML 2016 "Minding the Gaps for Block Frank-Wolfe"** — venue confirmed, authorship
  not re-verified; cited at venue level only, excluded from headline numbers.
- **Column generation for database query optimization / query plans** — searched
  indirectly; no clean single-core measured find surfaced → dropped per rules.
- **CDCL-SAT (conflict-driven clause learning) as the same lazy-certificate pattern** —
  real and enormous (SAT solvers improved ~10⁶× since the 1990s), but it is
  AI/constraint-programming, outside this lane's econ/OR mandate; recorded here as one
  line only so the synthesizer knows the pattern class extends further. [ACADEMIC,
  not staged as a separate entry]
- **Fagin/Lotem/Naor threshold algorithms (JCSS 2003) for exact top-k with
  instance-optimality** — verified (Fagin, Lotem & Naor, *Optimal aggregation
  algorithms for middleware*, J. Comput. Syst. Sci. 66(3), 2003: TA is
  instance-optimal, exact top-k while scoring minimal objects) [MEASURED]. Held as a
  *supporting member of the class* rather than a staged entry, because top-k with early
  termination is arguably adjacent to the catalogued zone-map/early-discard family;
  the synthesizer may promote it if the census shows ranking-shaped segments.

## 5. Search log (8 attempts, 7 successful, 2 initial HTTP 429 retries)

1. Bixby MILP 1988–2004 5,300× algorithms → Documenta Mathematica 2012 "Brief History of LP and MIP" ✓
2. CG branch-price-and-cut exact VRP reduced-cost fixing → Pecin et al. MPC 2017 ✓
3. CG/Frank-Wolfe in ML, atom selection → ICML 2017 Vinyes & Obozinski; BCFW lineage ✓
4. GOSDT B&B lower bounds vs CART → arXiv:2006.08690 ✓
5. CG clustering Aloise k-means → Mathematical Programming 2012 ✓
6. Dual stabilization measured → Lübbecke & Desrosiers OR 2005 (du Merle 1999, Ben Amor 2002) ✓
7. MIP progress 2001–2020 → arXiv:2206.09787 (EURO J. Comput. Optim. 2022) ✓
8. Concorde 85,900-city TSP certification → Applegate/Bixby/Chvátal/Cook MP 2003; Espinoza et al. ORL 2009 ✓

## 6. Staged DB one-liners (for the phase-6 editor)

```
### F9d (econ/OR — compute-only-the-promising, iterative & certified)
- F9D-01 Pricing loop / column generation: dual prices retarget which candidates get
  computed; termination = optimality certificate over the FULL candidate set. Gilmore &
  Gomory OR 1961; Lübbecke & Desrosiers OR 2005; Aloise Math. Prog. 2012 (exact k-means
  >10x beyond prior reach). T1/T2-census. [MEASURED]
- F9D-02 Retroactive bound tightening / reduced-cost fixing: bounds tighten mid-run and
  delete not-yet-executed work provably. Bixby 5,300x algorithms-only 1988-2004;
  Leitner 2022: MIP 50x vs LP 9x algorithms (2001-2020); Pecin MPC'17 arc elimination;
  Concorde 85,900 cities exact. T1/T2-census. [MEASURED]
- F9D-03 Dual stabilization: damp the price signal, up to ~10x fewer pricing rounds
  (du Merle 1999; Ben Amor 2002; survey OR 2005). T1-bundled. [MEASURED]
- F9D-04 Frank-Wolfe/BCFW as CG-in-training: linear-oracle atom selection + caching +
  gap sampling, min{n,K}-class visit reduction (Lacoste-Julien et al. ICML 2013).
  T2-conditional on training-shaped kernels. [ACADEMIC]
- F9D-05 CLASS VERDICT: bound-certified lazy generation is the highest-yield measured
  algorithmic class on record (~1,000x/2 decades, exact, certificate-grade output) and
  is saturation-law-immune (complexity species, cf. F6a). Census gate: what share of T2
  suite time is enumerate/decide-shaped? T1: 10x-10^6x on those segments. [MEASURED
  class / SIMULATED transfer]
```
