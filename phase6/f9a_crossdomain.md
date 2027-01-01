# f9a — Cross-Domain Discovery: Chemistry → CPU (Linear-Scaling Electronic Structure)

**Worker:** f9a relaunch (Phase 5 wave-1 failure; Phase 6 division worker).
**Date:** Phase 6 session. **No git; output file only.**
**Inputs read:** `FINDINGS_MAP.md`, `phase5/NOVELTY_DB.md`, `phase4/NOVELTY_DB.md`.
**Dedup check:** grep for DFT / electronic structure / FMO / divide-and-conquer /
linear-scaling / density matrix across phase2/3/4/5 → **zero hits** (only NUFFT's
"direct DFT" mention and an unrelated FPGA mapping line). Phase 4 D6 catalogues
FMM/hierarchical matrices (the *interaction* stage of electronic structure) and
event-driven MD (RESPA), but nothing on the *eigensolve* stage, on density-matrix
methods, or on fragment decomposition. The lane is genuinely unscouted.
**Method:** 8 web searches (2 rate-limited retries); both directions chased on the
live threads; unverifiable threads dropped (§7).

---

## 0. Headline answer to the assignment question

**When do linear-scaling (O(N)) electronic-structure methods win end-to-end on 1 core?**

1. **They win by feasibility, not speed ratio, and only above a crossover.**
   Measured crossover points: ~**200 atoms** (BigDFT-class, water/insulators),
   ~**500 atoms** (metals; W supercells, arXiv:1711.10993), **>20,000 basis
   functions** (CP2K's sparse-SCF regime). Below crossover the cubic-scaling
   conventional method with good constants wins outright.
2. **On a single core the honest evidence is thinner than the field advertises.**
   Every flagship O(N) code (ONETEP, Conquest, SIESTA, BigDFT, CP2K-DBCSR) is
   parallel-first; published wall clocks are multi-core/multi-node. Single-core
   O(N) runs at 10³–10⁴ atoms take days — they win because O(N³) on the same
   system is *months*, i.e., the effective ratio grows with N without bound,
   but no one publishes the single-core 1-vs-1 wall clock.
3. **Fragment methods (FMO/many-body expansion) actively LOSE on one core below
   the crossover** — and often near it: FMO3 on a water hexamer is *slower* than
   full MP2 (Herbert's own accounting); fragment overhead (many pair/triple
   calculations + embedding assembly) is a real cost, not a free lunch
   (Herbert, JCP 151, 170901, 2019).

The transferable discoveries are therefore not "use O(N) DFT" but the three
mechanisms underneath (§1–§4), which map onto the campaign's existing laws with
one genuinely new theoretical ingredient (§4).

---

## 1. DISCOVERY F9-01 — Diagonalization → sparse fixed-point purification: the exponent-changing representation switch the campaign priced for PDEs but not for eigensolves

**Label:** [ACADEMIC, with in-paper MEASURED tables]

- **Mechanism.** The dominant cost of Kohn-Sham DFT/SCF is the **O(N³)
  diagonalization/eigensolve**. Linear-scaling methods replace it with a
  *polynomial fixed-point iteration on the density matrix* — trace-correcting
  (TC) and trace-resetting (TRS) purification (Niklasson, JCP 118, 8611, 2003),
  SP2 Fermi-operator expansion, canonical purification — whose only primitive is
  **sparse matrix–matrix multiplication (SpGEMM)**. Complexity drops from
  O(N³) to O(N) *iff* the density matrix is sparse, which it provably is for
  gapped systems: the single-particle density matrix decays **exponentially**
  with distance between basis centers (Ismail-Beigi & Arias, PRL 79, 3962, 1999
  — "Sparsity of the density matrix in Kohn-Sham DFT", the paper's own
  measurements). This is a **representation switch** in exactly the campaign's
  X2 sense (edge-list → CSR, 5,300×): same mathematical object, representation
  chosen so the *operator's structure* becomes the *data structure*.
- **Measured evidence.**
  - Niklasson TC/TRS: linear scaling demonstrated to **11,650 atoms / 67,204
    Gaussian basis functions**; TRS faster and more accurate than prior
    purification schemes, especially in the low-filling (metallic) limit.
    [MEASURED, in-paper]
  - CP2K sparse SCF: linear-scaling regime begins **>20,000 basis functions**;
    single SCF step for 775,386 basis functions in ~122 s (5,184 nodes —
    parallel, flagged below). [MEASURED, in-paper, parallel hardware]
  - swSpAMM (parallel sparse-blocked matrix multiply for SCF): up to **14.5×
    vs xMath library** on the SpAMM kernel, 2.2× in 2D benchmarks — the
    kernel-level win is real even before system-level composition.
    [MEASURED, kernel level]
  - BigDFT crossover ~200 atoms; tungsten localized-basis study
    (arXiv:1711.10993, 2017) crossover ~500 atoms for metals — the crossover
    moves *outward* exactly when sparsity degrades. [MEASURED, in-paper]
- **Why the campaign missed it.** Phase 4 D6 catalogued FMM/hierarchical
  matrices — which attack the *two-electron interaction build* — and phase 5
  f6a catalogued Laplacian/elliptic direct solvers (HIF-DE) and fast transforms.
  Nobody priced the *eigensolve* stage, which in quantum chemistry is the
  single largest cubic cost. f6a's own observation ("the campaign has no
  measurement of ANY complexity-reduction technique") extends here: this is a
  second species in the same class — **iterative purification replaces global
  eigendecomposition** — with a different object (density matrix, not Poisson
  system) and a *stronger* locality guarantee (exponential, per Ismail-Beigi,
  vs algebraic for many PDE kernels).
- **Single-core compliance.** Fully. TC/TRS/SP2 are serial sparse-block
  algorithms; the parallelization (GDDI/DBCSR) is opportunistic, not structural.
  The one honesty flag: **single-core end-to-end wall clocks at crossover sizes
  are essentially unpublished** — the codes are built for clusters. Any
  portfolio claim must be grounded by our own falsifier (below), not by
  published cluster tables.
- **Gain estimate.** [THEORETICAL exponents + MEASURED crossover points]
  T1 (workloads reducible to gapped SCF-class problems): unbounded with N once
  N > crossover — at 10⁴ atoms the ratio vs cubic is ≥10³× by arithmetic.
  T2 (suite with such a segment): flips one segment from intractable to
  feasible; not a suite-wide multiplier. T3: none (needs source-level rewrite).
- **Cheapest falsifier (≈half a day, fully controlled).** Build a 1D gapped
  tight-binding chain (known exponential localization length), N = 2k–20k.
  Compare `numpy.linalg.eigh` (O(N³)) vs SP2/TC purification with block-sparse
  SpGEMM at fixed truncation tolerance, OMP_NUM_THREADS=1, EV-1 paired A/B,
  sink = density matrix trace + energy within tolerance. **Kill criterion:**
  purification not ≥5× at N=10⁴ or not ≤1e-6 energy error. If it survives at
  the synthetic level, the second falsifier is PySCF's O(N) add-ons vs default
  SCF on a 1,000-atom water cluster — one day.

## 2. DISCOVERY F9-02 — The crossover honesty law: linear scaling loses below a regime threshold, and the threshold is measurable, portable, and sparsity-gated

**Label:** [MEASURED, synthesized across five independent code families]

- **Mechanism.** O(N) methods pay large constants (purification iterations ×
  SpGEMM cost per iteration, localization/projection setup, embedding
  corrections). The crossover N* scales with (a) the localization length
  (gap-dependent: insulators ≪ metals), (b) basis diffuseness (the "diffuse
  basis sets curse sparsity" result, arXiv:2502.04631 — accuracy-favorable
  diffuse functions *destroy* the sparsity the whole method depends on),
  (c) number of SCF iterations needed to amortize setup.
- **Measured evidence.** Crossover values above (BigDFT ~200 atoms;
  tungsten ~500; CP2K >20k basis functions); ONETEP's own documentation
  concedes a single workstation handles ~100 atoms conventionally and O(N) is
  targeted at parallel machines. Herbert JCP 2019 documents fragment-method
  *losses* at small size (see §3).
- **Why the campaign missed it.** The campaign has an honesty-infrastructure
  pattern (ρ-cycle trap; honest ~2× compression ceiling; AMU regime audit) but
  never imported the *crossover concept* from chemistry, where it is standard
  practice to publish the N* at which a new algorithm becomes worth using.
  This is a portable methodological rule: **every complexity-reduction
  technique in the novelty DB should carry a measured N* or its equivalent**
  (e.g., GraphBLAS's crossover vs hand-tuned CSR is exactly F3's pending
  question; the chemistry literature treats this as table stakes).
- **Single-core compliance.** N/A (methodological entry). It *sharpens*
  single-core claims: on one core, constants hurt more (no parallelism to
  amortize), so crossover sizes *shift upward* — plausibly 2–5× the published
  (parallel-tuned) values. [SIMULATED estimate from constant-factor reasoning]
- **Gain estimate.** De-rating entry: caps where §1's and §3's claims apply.
- **Cheapest falsifier.** Not needed for the rule itself; the rule is a
  requirement we impose on other entries.

## 3. DISCOVERY F9-03 — FMO / many-body expansion: the fragment strategy loses on one core at small-mid N and is accuracy-fragile — a de-rating for the whole "divide into local regions" intuition

**Label:** [MEASURED, with in-paper tables and a critical-review source]

- **Mechanism.** FMO (Kitaura, Fedorov, Nagase lineage) splits a molecule into
  fragments, runs ab initio on monomers + pair (FMO2) / triple (FMO3)
  corrections with an embedding field, and totals. Aggregate cost
  = Σ O(n_f³ · C(n_fragments, m)) vs supersystem O(N³), N = n_f × K. Wins
  only when K · n_f³ + K²·(2n_f)³-ish ≪ N³, i.e., above the crossover and with
  genuinely weak inter-fragment coupling.
- **Measured evidence.**
  - Water hexamer: FMO3 **no time savings vs full MP2**; for small/moderate
    systems fragmentation is *more expensive* in aggregate CPU time.
    [MEASURED, in-paper timings; Herbert JCP 151, 170901 (2019) "Fantasy
    versus reality in fragment-based quantum chemistry"]
  - EFMO (Fedorov/Kitauchi lineage): reported **2–5× over conventional ab
    initio for polypeptides**, energy errors 2–6 kcal/mol. [MEASURED,
    author-reported]
  - Herbert's critical review: fragment methods carry accuracy/stability
    problems (on-the-fly charges, sensitivity to fragment definition, large-
    basis-set fragility), and their headline scalability assumes massive
    parallelism (GAMESS GDDI uses hundreds of cores — nearly perfect scaling,
    which is the *point*: fragments are embarrassingly parallel).
- **Why the campaign missed it.** "Divide into near-independent local regions,
  solve each at higher accuracy than affordable globally, add boundary
  corrections" is the campaign's own compositional pattern (per-block solving
  in layout/blocking work), so it looked already-covered — but the chemistry
  literature is the only place with a **published adversarial audit of when
  the decomposition fails end-to-end** (Herbert 2019). That audit is the
  import, not the method.
- **Single-core compliance.** **Fails** at small/mid N on one core; the win
  mechanism is parallel fan-out, which the campaign's constraint forbids.
  Stage as a **de-rating/boundary entry**: do not let C5/C6 book "fragment-
  style decomposition" as a single-core lever without Herbert-style accounting
  (aggregate cost vs supersystem cost, boundary correction quality).
- **Gain estimate.** 1.0× (not a win) below crossover on 1 core; 2–5× on
  peptide-class systems in the parallel regime [MEASURED] — out of scope here.
- **Cheapest falsifier.** Herbert's tables already falsify the naive claim;
  for the campaign the check is: any staged "divide-and-conquer" entry must
  publish its aggregate-vs-supersystem cost ratio and error bound, per the
  chemistry precedent.

## 4. DISCOVERY F9-04 — Kohn's nearsightedness as the missing *theory* behind the campaign's sparse-representation wins: locality is provable, gap-gated, and exponential

**Label:** [THEORETICAL, with MEASURED support]

- **Mechanism.** Kohn's "nearsightedness of electronic matter" (PNAS 102,
  11635, 2005): local properties depend only on the potential in a neighborhood;
  influence decays exponentially — **gated by a spectral gap** (HOMO–LUMO gap;
  metals/zero-gap systems destroy locality and with it every O(N) method).
  Ismail-Beigi & Arias (PRL 1999) measured the density-matrix decay directly
  and derived the sparsity the O(N) machinery consumes.
- **Why the campaign missed it.** The campaign's X2-class wins (edge-list→CSR
  on BFS, 5,300×) and its sparse-format entries are *empirical*; nothing in
  the DB states the **conditions under which a locality representation switch
  is legitimate** — the chemistry answer is precise: (a) exponential off-
  diagonal decay of the relevant operator, (b) a spectral gap gating it,
  (c) truncation with an explicit error bound derived from the decay rate.
  Diffuse-basis-set study (arXiv:2502.04631) shows the failure mode: improve
  the basis, lose the sparsity, lose the algorithm.
- **Single-core compliance.** N/A (theory entry). It feeds three things:
  (1) F3's GraphBLAS-vs-CSR framing — predict from decay/gap where CSR-style
  truncation is *exact within tolerance*, not just fast;
  (2) the ρ-cycle retro-audit — random pointer chases on graphs with poor
  locality structure are precisely the "gapless metal" failure case;
  (3) a falsifiable design rule for BatchedDependentLoad-class transforms:
  only chase dependencies whose "coupling" decays — otherwise the chain has
  no exploitable structure.
- **Gain estimate.** Indirect; governs which other entries survive.
- **Cheapest falsifier.** Synthetic: plot off-diagonal decay of a controlled
  operator family (gap vs no gap); verify the O(N) win correlates exactly with
  the gap — half a day, piggybacks on F9-01's falsifier.

## 5. DISCOVERY F9-05 (extension, not new class) — Stochastic DFT: sketching's measured end-to-end chemistry existence proof

**Label:** [ACADEMIC, measured at system level; single-core evidence thin]

- **Mechanism.** Replace "compute all orbitals" with "estimate the density at
  controlled variance from random vectors" (second-order Newton–Schulz on
  random samples; Baer/Neuhauser/Rabani lineage). Wall-clock advantage grows
  with system size and temperature — exactly where the deterministic
  diagonalization is most hopeless. Fabian et al., WIREs Comput. Mol. Sci.
  2019 (arXiv:1809.08307) consolidates: sDFT is the practical tool for
  10³–10⁴-atom finite-temperature systems where diagonalization cannot run
  at all.
- **Why logged as an extension.** Phase 4 D5 catalogues "sketching" generically
  but with no measured end-to-end case. Chemistry supplies one where the
  baseline is *infeasible*, not just slower — the strongest possible form of a
  complexity-reduction claim. Random-vector parallelism is opportunistic;
  serial variants work. [ACADEMIC]
- **Single-core compliance.** Compliant in mechanism; like §1, end-to-end
  single-core wall clocks are unpublished. Feeds the same falsifier family.
- **Gain estimate.** T1: feasibility-class (baseline cannot run). T2/T3: none.
- **Cheapest falsifier.** Same harness as F9-01; add a stochastic-purification
  arm and check variance/error vs the deterministic purification arm.

---

## 6. Staged NOVELTY_DB entries (do not merge from here)

| # | Entry | Tier | Label | One-line |
|---|---|---|---|---|
| N1 | Density-matrix purification (TC/TRS/SP2) replacing diagonalization via SpGEMM | T1 | ACADEMIC + in-paper MEASURED | O(N³)→O(N) on gapped systems; crossover ~200–500 atoms / >20k basis functions; single-core end-to-end unverified — falsifier = 1D chain SP2 vs eigh, half day |
| N2 | Crossover honesty rule (measured N* mandatory for complexity-reduction entries) | methodology | MEASURED | every exponent-changing entry must carry its measured crossover; single-core constants shift N* upward 2–5× [SIMULATED] |
| N3 | Fragment/FMO de-rating: divide-into-local-regions fails on 1 core below crossover; accuracy-fragile | boundary/negative | MEASURED | Herbert JCP'19 audit; FMO3 slower than full MP2 at water-hexamer scale; blocks fragment-style bookkeeping in C5/C6 |
| N4 | Kohn nearsightedness as locality-switch theory (gap-gated exponential decay) | theory | THEORETICAL + MEASURED support | states *when* CSR-class representation switches are exact within tolerance; feeds F3 and ρ-cycle audit |
| N5 | Stochastic DFT as sketching's end-to-end existence proof (extension to D5 sketching) | T1 | ACADEMIC | baseline-infeasible regime; serial-compliant mechanism; shares N1's falsifier |

## 7. Dropped / unverifiable threads

- **Single-core published wall clocks for ONETEP/Conquest/SIESTA at 10³–10⁴
  atoms** — searched directly; the field does not publish them (all flagship
  timings are multi-core). Dropped as unverifiable; covered by N1's falsifier
  instead. This is itself the honest answer to the assignment.
- **HONPAS / RESCU / specific-code parallel tables** — parallel-only;
  mechanism already covered by N1; dropped.
- **"Divide-and-conquer DFT" (Yang 1991) as a distinct entry from FMO** —
  same fragment family, same single-core failure profile; folded into N3 to
  avoid double-logging.
- **Machine-learned potential reuse of fragment data** — ML-application
  direction, not a CPU-speed technique; out of scope.

## 8. Search log

1. linear-scaling DFT O(N) crossover measured benchmark → BigDFT ~200 atoms, metals ~500 (§1, §2)
2. FMO/GAMESS timing vs conventional, large peptides → EFMO 2–5×, GDDI parallel-first (§3)
3. density matrix purification Niklasson TC/TRS → 11,650 atoms / 67,204 basis functions (§1)
4. SpGEMM replaces diagonalization SCF wall time → CP2K >20k basis functions; swSpAMM 14.5×/2.2× (§1)
5. Kohn nearsightedness / exponential decay / gap → Ismail-Beigi-Arias PRL 1999; diffuse-basis failure (§4)
6. stochastic DFT wall clock → Fabian WIREs 2019 (§5)
7. ONETEP/Conquest/SIESTA single-core timings → **none published**; single-workstation ~100 atoms conventional (§7)
8. FMO2/FMO3 single-processor vs full MP2 + Herbert audit → water-hexamer loss; JCP 151, 170901 (2019) (§3)
