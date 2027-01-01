# P7-num2 — Randomized & low-rank NLA on one core: the exact-semantics lane (sketch-and-precondition, randomized-Nyström PCG, RPCholesky, HSS/HODLR compressed factorizations, certified error estimates)

**Worker:** P7-num2 (Phase 7 wave-1, numerical-computing frontier, worker 2 of 6).
**Date:** 2027-01-01. **Inputs read first:** `FINDINGS_MAP.md`,
`phase6/NOVELTY_DB.md` (grepped + full reads of every NLA-relevant entry),
`phase7/RECONCILIATION.md`.
**Evidence classes:** [MEASURED] = run on our silicon; [REPLICATED] = ≥2
independent runs; [ACADEMIC] = peer-reviewed/theorem-level incl. in-paper
third-party measurements; [SIMULATED]; [MODEL] = arithmetic from measured
constants by me this session; [SPECULATIVE] = unverified.
**No git. This is the only file written.**
**Searches:** 8 successful (4 HTTP-429 rate-limit events, all absorbed with
45–60 s backoff and retried).

---

## Deconfliction header (already catalogued — NOT re-logged here)

The assigned frontier is **largely covered at mechanism level by six existing
entries**; per rules I picked the nearest UNCOVERED subtopics and state them
explicitly:

| Already in DB | Entry | What it covers (do not re-log) |
|---|---|---|
| FMM as replace-direct-interaction matvec, exact within tolerance, **2–11× single-threaded** (Gumerov & Duraiswami JCP 2008) | phase4-D6 | the FMM/matvec axis of my question — covered |
| Black-box (Chebyshev, kernel-independent) FMM | phase5-F6a N7 | FMM generalization — covered |
| Randomized truncated SVD end-to-end CPU evidence (HMT; RSVDPACK single-core columns; RandBLAS/RandLAPACK; Acta Numerica 2020) | phase5-F6a N5 | "randomized SVD" axis — covered; my report adds only the **certification** layer (§NLA-7) |
| Sketch-and-solve LS **demoted** vs sketch-then-factorize (Murray et al. 2023), folded into N5 | phase5-F6a | my report extends with sketch-and-**precondition**'s stability record (§NLA-1/2), which N5 does not price |
| HIF-DE/HIF-IE near-linear direct solvers for **elliptic operators** | phase5-F6a N3 | sparse-elliptic sibling — covered |
| CMG/LAMG Laplacian solvers | phase5-F6a N1 | covered |
| NUFFT (FINUFFT), butterfly/Monarch, spectral sparsification | phase5-F6a N2/N4/N8 | covered |
| Stochastic DFT (sketching's end-to-end existence proof) | phase6-F9A-5 | covered |
| Quantile sketches (KLL/GK) in hot paths | phase6-D6c-1 | covered |

**Nearest uncovered subtopics actually researched here:** (1) sketch-and-
precondition least squares and its **backward-stability audit + fix** — the
"approximation without changing output semantics" question, answered in the
strongest possible form (same backward error as Householder QR); (2) randomized
Nyström **preconditioning** (KRR/SPD exact solves); (3) RPCholesky entry-eval
low-rank approximation incl. the 2024 accelerated variant; (4) **HSS/HODLR
compressed dense direct factorizations** (compress-the-factorization class —
distinct from FMM-as-matvec and HIF-as-elliptic-sparse); (5) block low-rank
sparse supernodal compression (honest negative); (6) **certified a posteriori
error estimates** for randomized low-rank output (the portfolio gate).

---

## NLA-1 — Sketch-and-precondition least squares, made backward-stable: randomized speed with **classical-direct-solver semantics** [ACADEMIC, in-paper MEASURED]

- **Mechanism:** Sketch A → B = SAᵀ-class projection, factor the small sketch
  to get a preconditioner P, then run a Krylov/iterative LS solver. The naive
  form (preconditioned LSQR) is unstable (§NLA-2). The **fix
  (Meier–Nakatsukasa–Townsend–Webb, SIMAX 45(2), 2024; and FOSSILS, Epperly &
  Nakatsukasa, arXiv:2406.03468, 2024):** run an **unpreconditioned** iterative
  LS solver on the system (AP)z = b and recover x = Pz. The computed x then has
  a backward error **comparable to applying that iterative solver to the
  original system** — i.e., the randomized stage only manufactures the
  preconditioner and provably cannot degrade the semantics; FOSSILS shows
  randomized LS can be "just as accurate and stable as classical direct
  solvers." The expensive random-sketch step is O(mn log k) with a fast
  transform (SRHT) vs the O(mn²) Householder QR it replaces.
- **Measured anchor (Avron–Maymounkov–Toledo, "Blendenpik," SISC 2012):**
  ~**4× faster than LAPACK's dlarlsb-era LAPACK LS solver** on large dense
  over-determined systems, with residuals in the same class as direct QR.
  LSRN (Wang–Xiao–Gu, SISC 2014) extends to over- and under-determined and
  was the fastest dense-LS solver in its test set. Both predate the stability
  fix — book the 4× against the *fixed* variant's stability guarantee, not the
  naive one.
- **Novelty vs DB:** N5 catalogued randomized SVD and demoted sketch-and-solve;
  neither entry records that the preconditioning route has since been given a
  **backward-stability theorem + practical fix (2024)** — this is the entry
  that converts "approximate NLA" from semantics-risky to
  semantics-preserving, which is exactly my frontier's question.
- **Single-core:** fully. Blendenpik's published tables and the stability
  papers' experiments are LAPACK-serial-shaped (sketch GEMM + small QR +
  short Krylov); no parallelism assumed.
- **Honest band:** **2–5× on dense over-determined LS segments** (m,n ≥ ~10⁴,
  solution rank not near n), against LAPACK dlarlsb-class baselines, at
  classical residual quality. 1.0× for small or rank-deficient-to-n systems
  (sketch overhead not amortized). Do NOT multiply with N5's RSVD band —
  different segment, and the LS solver and RSVD never run on the same
  instruction stream.
- **Cheapest falsifier (½ day):** NumPy/SciPy single-thread, m=20k, n=2k
  well-conditioned LS: Householder `lstsq` vs SRHT-sketch + preconditioned
  CG on (AP)z=b, paired EV-1, sink = backward error ‖Ax−b‖/‖A‖‖x‖+‖b‖ within
  10% of LAPACK's. Kill: <1.5× end-to-end or backward error degraded.
- **Sources:** arXiv:2302.07202 (stability audit, SIMAX 2024);
  arXiv:2406.03468 (FOSSILS, code: github.com/eepperly/Stable-Randomized-
  Least-Squares); Avron et al. SISC 2012 (cs.tau.ac.il/~stoledo/Bib/Pubs/
  BlendepikSISC.pdf); LSRN SISC 2014 (stanford.edu/group/SOL/papers/
  lsrn-sisc-2014.pdf).

## NLA-2 — De-rating: the naive sketch-and-precondition form is **numerically unstable** at machine precision on ill-conditioned LS [ACADEMIC — boundary/negative]

- **Mechanism:** Meier–Nakatsukasa–Townsend–Webb (SIMAX 2024) prove and
  demonstrate that the standard deployed form (sketch → factor →
  *preconditioned* LSQR to machine-precision tolerance) loses backward
  stability: on ill-conditioned problems the computed solution's backward
  error exceeds what a direct solver would deliver — the randomized
  preconditioner itself becomes the error source. The instability is exactly
  the failure mode my frontier's "without changing output semantics" clause
  guards against: the approximation silently changes the error class of the
  output.
- **Novelty:** new to DB (N5's demotion of sketch-and-solve was about
  *statistical* accuracy, not numerical backward stability).
- **Single-core:** N/A (governance entry).
- **Honest band:** for ill-conditioned κ(A) ≳ 10⁸ at double precision, naive
  sketch-and-precondition books **1.0×** (do not use it); use the NLA-1 fixed
  form or don't sketch. This is the standing rule for every approximation
  entry below.
- **Cheapest falsifier:** same harness as NLA-1 with κ(A) swept 10⁶→10¹²;
  confirm the audit's divergence between preconditioned-LSQR and the
  unpreconditioned-on-(AP)z=b variant.
- **Source:** arXiv:2302.07202; dx.doi.org/10.1137/23M1551973.

## NLA-3 — Randomly pivoted Cholesky (RPCholesky) + accelerated RPCholesky: kernel-matrix low-rank at **(k+1)N entry evaluations** [ACADEMIC, in-paper MEASURED]

- **Mechanism:** for a PSD matrix (kernel/Gaussian-covariance), maintain a
  residual-diagonal weight vector and sample pivots proportionally to it;
  each pivot costs O(N) residual updates — rank-k approximation for **(k+1)N
  entry evaluations and O(k²N) flops**, *without ever forming the N×N
  matrix* (the entry-access model). Epperly–Tropp–Webber, CPAM 2025
  (arXiv:2207.06503) show it matches or beats pivoted/adaptive cross
  approximation and uniform/leverage-score Nyström in practice, with failure
  probability →0 guarantees. The **accelerated variant** (Burt? no —
  Chen–Epperly–Tropp–Webber? cite: arXiv:2410.03969, "Embrace rejection:")
  adds block updates + rejection sampling and measures **>40× over vanilla
  RPCholesky** at equal approximation quality.
- **Novelty vs DB:** the DB's kernel-approximation lane has Nyström only as a
  *preconditioner* (§NLA-4 below) and stochastic DFT as system-level
  existence proof (F9A-5). Entry-eval low-rank (build a rank-k surrogate by
  touching O(kN) entries of an otherwise-unformable matrix) is uncatalogued —
  it is the X2 representation-switch shape for covariance/kernel objects.
- **Single-core:** fully — the algorithm is inherently serial and its cost is
  dominated by O(k²N) BLAS-1/2 updates.
- **Honest band:** T1 on kernel/covariance workloads (GP regression, KRR
  assembly, covariance surrogates): replaces O(N²) storage/O(N³) factorization
  with O(kN) entries + O(k²N) flops — feasibility-class where the dense
  baseline does not fit; vs *formed* pivoted Cholesky, ~1.5–3× flops plus the
  decisive storage win. The ">40×" is accelerated-vs-vanilla of the *same*
  approximation class — never quote it against a different baseline.
- **Cheapest falsifier (½ day):** Matérn-3/2 kernel, N=30k (dense form fits
  barely): RPCholesky rank-k vs full Cholesky at matched eigenspace error
  (‖A−Â‖₂ from the estimators of §NLA-7), single thread. Kill: rank needed
  for 1e-4 relative error not ≤ N/30.
- **Sources:** tropp.caltech.edu/papers/CETW25-Randomly-Pivoted-CPAM.pdf;
  arXiv:2410.03969 (accelerated, benchmarks + code); github.com/eepperly/
  Randomly-Pivoted-Cholesky.

## NLA-4 — Randomized Nyström preconditioning: **exact solves** of the ill-conditioned systems KRR and SPD solvers produce [ACADEMIC, in-paper MEASURED]

- **Mechanism:** form a randomized Nyström low-rank approximation K ≈ K_nys of
  the (regularized) SPD system, use it to build a preconditioner, run CG.
  Preconditioning changes **only the iteration count** — the fixed point is
  the exact solution of the *original* system, so output semantics are
  unchanged by construction (stronger than §NLA-1, which needs the stability
  fix). Frangella–Tropp–Udell ("Randomized Nyström Preconditioning," SIMAX
  2023; arXiv:2110.02820): Nyström PCG converges linearly with rate set by
  the *conditioned* system; measured: machine precision in **13 iterations**
  on shuttle-rf where unpreconditioned CG effectively fails; beats R&T-PCG and
  AdaIHS on iteration count and wall time with less storage. Díaz–Epperly–
  Frangella–Tropp–Webber ("Robust, randomized preconditioning for KRR,"
  arXiv:2304.12465): the same idea made robust across kernel width /
  regularization with provable bounds — the production-grade variant for
  ridge-regularized kernel systems.
- **Novelty vs DB:** uncatalogued. The DB has no "iteration-count deletion by
  randomized preconditioning" entry for NLA (F9B-1/F9B-2 own the
  learned-surrogate variant of iteration elimination — different mechanism:
  no training, no model, one eigendecomposition of a sketch).
- **Single-core:** fully — sketch, small eigendecomposition, CG with
  preconditioner applies are all serial-friendly; the KRR papers' core
  experiments are CPU-scale.
- **Honest band:** T1 on kernel/GP/SPD-solver segments: **10–100× fewer CG
  iterations** vs unpreconditioned CG at machine precision (band from the two
  papers' iteration tables); end-to-end wall-clock ≈ that × (1 + sketch cost /
  iteration cost) — quote **5–50× end-to-end vs plain CG** as the honest
  window, and unbounded vs direct O(n³) factorization above the memory
  crossover. Not a suite-wide multiplier (T2: only the SPD-solve segment).
- **Cheapest falsifier (½ day, composes with NLA-3's rig):** KRR on a 20k-point
  LIBSVM regression set, RBF kernel, λ=1e-6: plain CG vs Nyström-PCG
  (Frangella et al. recipe), single thread, sink = ‖(K+λI)x−y‖/‖y‖ ≤ 1e-8.
  Kill: <5× end-to-end or any iteration divergence.
- **Sources:** arXiv:2110.02820 (+ SIMAX dx.doi.org/10.1137/21M1466244);
  arXiv:2304.12465.

## NLA-5 — HSS/HODLR compressed **dense direct factorization**: the compress-the-factorization class, priced separately from FMM [ACADEMIC, in-paper MEASURED]

- **Mechanism:** matrices from integral equations, elliptic discretizations,
  and covariance/KDE operators have numerically low-rank off-diagonal blocks.
  HSS/HODLR factorizations compress those blocks (randomized sampling +
  interpolation in STRUMPACK's construction — Xia et al., "A distributed-
  memory package for dense HSS matrix computations using randomization,"
  arXiv:1503.05464 / ACM TOMS) so that **factorization costs O(n r²·levels)
  instead of O(n³)** and solve O(n r) per RHS, with the compression rank r
  (set by tolerance ε) as the explicit accuracy knob. The HSS-ULV solve error
  was measured better than a competing H-matrix implementation at rank 100 /
  leaf 256. Measured: **72.9× vs dense LU** on a structured synthetic at
  ε=1e-4; **1.8–5.4× vs ScaLAPACK** on real dense problems; but the same
  benchmarks show cases where compression overhead makes it **slower than
  dense** when the required rank grows (bandwidth-dominated kernels, high
  dimension).
- **Novelty vs DB:** D6 owns FMM (matvec), N7 black-box FMM (matvec), N3 HIF
  (sparse elliptic direct). The *dense-matrix compress-and-solve* class —
  one factorization, many RHS, no Krylov, accuracy = rank knob — was never
  priced. It is the multi-RHS sibling of N3 and the direct-solver sibling of
  N7.
- **Single-core:** yes — randomized HSS construction (Xia's randomization)
  is explicitly serial-friendly: id compression from matvecs, tree-structured
  ULV steps; the 2015-era measurements are small-core-era.
- **Honest band:** T1, dense structured-matrix segments with RHS count ≥ ~5
  or n ≥ ~10⁴ and off-diagonal rank r ≤ ~100 at the tolerated ε: **1.8–5.4×
  vs tuned dense direct; up to ~10² on the favorable-structured tail;
  1.0× or worse when r is large or RHS count is 1** (do not book the 72.9× —
  it is a favorable synthetic, quote it only as the class's existence proof).
- **Cheapest falsifier (1 day):** STRUMPACK dense-HSS (or HODLR matlab/py
  toolbox) vs LAPACK dgesv on a 2D-grid covariance matrix n=20k, ε=1e-6,
  5 RHS, single thread; sink = solve residual vs LAPACK. Kill: <2× on
  factorization+5 solves.
- **Sources:** arXiv:1503.05464 (STRUMPACK HSS, accuracy/speed tables);
  STRUMPACK docs/benchmarks (2–6× vs Hsolver, 1.8–5.4× vs ScaLAPACK class
  results).

## NLA-6 — Block low-rank (BLR) sparse supernodal compression: **mixed-to-negative on time, real on memory** [ACADEMIC, in-paper MEASURED — boundary/negative]

- **Mechanism:** inside MUMPS/PaStiX-class sparse direct solvers, compress the
  dense frontal/fill blocks low-rank with a threshold ε. Fill-in drops (memory
  up to **4.4×**), and Just-In-Time compression strategies measured up to
  **3.3× time** on favorable configurations — but in realistic end-to-end
  tests the compression overhead often **increases** time-to-solution unless
  ε is loosened, i.e., the accuracy knob is buying memory, not wall clock, on
  a single core.
- **Novelty:** uncatalogued (N3 covers a bespoke elliptic direct solver; BLR
  is the general sparse-solver retrofit). Logged as the honest negative that
  stops the portfolio from double-counting "hierarchical compression" on the
  sparse side.
- **Single-core:** the single-core story is exactly where the overhead bites —
  the favorable 3.3× numbers are communication-avoiding-parallel settings.
- **Honest band:** **1.0× time (book nothing)** for single-core T2; memory
  ≤4.4× is the only bankable single-core benefit; revisit only for
  memory-bound (not time-bound) segments.
- **Cheapest falsifier:** none needed beyond the cited papers' own
  configurations — treat as de-rated unless a memory-bound campaign segment
  appears.
- **Sources:** arXiv:1907.13442 (JOREK MHD, MUMPS/PaStiX 6.0 BLR on/off);
  P. Ramet HDR (PaStiX BLR design, StrategyScal/JIT numbers); Pouce-class
  automatic-rank MUMPS literature.

## NLA-7 — Certified a posteriori error estimation for randomized low-rank output: the per-run guarantee that makes every approximation above **admissible without semantics change** [ACADEMIC, in-paper MEASURED]

- **Mechanism:** Epperly–Tropp–Webber ("Efficient error and variance
  estimation for randomized matrix computations," SISC 46(1), 2024;
  arXiv:2207.06342): a **leave-one-out error estimator + jackknife resampling**
  for randomized SVD and randomized Nyström output that reuses the algorithm's
  own sketched products — **no extra matrix–vector products** — to estimate
  the realized spectral/Frobenius error of *the specific sample drawn*.
  Martinsson–Nakatsukasa–coauthors ("Efficient bounds and estimates for
  canonical angles in randomized subspace approximations," SIMAX 2024;
  arXiv:2211.04676) give computable a priori/a posteriori bounds on subspace
  angle errors, asymptotically tight under moderate oversampling, without
  knowledge of the true singular subspaces. Combined effect: randomized
  approximations stop being "probably fine at failure probability δ" and
  become **measured, per-run, certified** — the portfolio can accept them and,
  on certificate failure, fall back to the deterministic path, keeping output
  semantics exactly as specified by the tolerance.
- **Novelty vs DB:** entirely new mechanism class — the DB has accuracy
  *bounds* (a priori) for the catalogued RSVD (N5) but no per-instantiation
  certification layer. It is the numerical-computing mirror of the campaign's
  sink-verification discipline and of F9A-4's "when is a truncation legitimate"
  question, now answered with a measured certificate.
- **Single-core:** fully — estimators are O(output-size) postprocessing.
- **Honest band:** **0× direct** (postprocessing); indirect multiplier on the
  whole randomized-NLA portfolio: it converts each entry's honest band from
  probabilistic to certified, which is what allows composing them into the
  campaign's portfolio arithmetic without semantic risk.
- **Cheapest falsifier (hours, rides NLA-3/NLA-4 rigs):** run randomized SVD
  at fixed rank on 100 random seeds; verify the leave-one-out estimate
  brackets the true error (computed once against a dense reference) within
  its reported variance band every time. Kill: any certificate understating
  true error by >2×.
- **Sources:** tropp.caltech.edu/papers/ET24-Efficient-Error-SISC.pdf;
  arXiv:2211.04676; arXiv:2512.05286 (2025 survey, "Randomized algorithms for
  low-rank matrix and tensor decompositions," consolidating the certificate
  practice).

## NLA-8 — Randomized Kaczmarz and beyond-Krylov variants: row-action work deletion, evidence still shallow on one core [ACADEMIC — candidate, honest flag]

- **Mechanism:** randomized Kaczmarz (Strohmer–Vershynin 2009) projects onto
  one randomly weighted row per step with expected exponential convergence for
  consistent systems — per-iteration cost O(nnz(row)), memory O(n), and
  convergence independent of the number of equations. Recent theory
  (arXiv:2501.11673, "Randomized Kaczmarz methods with beyond-Krylov
  convergence," 2025) shows sketched-preconditioned variants beating Krylov
  lower bounds on some classes; bound-optimized variants (Kaczmarz++-family)
  reach target accuracy in **~8 inner iterations** in the cited experiments.
- **Novelty:** uncatalogued; f6a explicitly *dropped* Krylov recycling for
  lack of end-to-end evidence — this is the adjacent family with the same
  status, but with a 2025 theory upgrade.
- **Single-core:** mechanism fully serial and memory-light — the strongest
  structural fit to the campaign's single-core constraint of any entry here
  (cache-resident rows, no GEMM needed at all).
- **Honest band:** [MODEL from convergence theory + in-paper tables]: on
  highly over-determined consistent LS (tomography/CT/sensor style, m/n ≥ 10,
  moderate accuracy demanded), 2–10× over unpreconditioned CG/LSQR;
  **1.0× vs §NLA-1's sketch-and-precondition, which converges faster on the
  same dense problems** — Kaczmarz earns its slot only where m ≫ n and rows
  stream from disk. Book nothing until measured.
- **Cheapest falsifier (½ day, rides NLA-1's harness):** m=200k, n=2k
  consistent LS; sketch-and-precondition (NLA-1) vs randomized Kaczmarz to
  residual 1e-6, single thread. Kill: Kaczmarz not within 1.5× of
  sketch-and-precondition.
- **Sources:** Strohmer–Vershynin (arXiv:math/0702226); arXiv:2501.11673;
  arXiv:2612.13652 (bound-optimized variant).

---

## Dropped / unverifiable claims (stated per rules)

1. **"HODLR LU at 20 GFlop/s on a single CPU core"** — surfaced in a search
   summary attributed to an arXiv HTML page whose parent paper
   (arXiv:2208.06290) is a *GPU* HODLR paper; I could not verify the
   single-core figure in the primary source. **Dropped.**
2. **"50,000 RFFs match 20,000 Nyström features at 10× less memory"** —
   single-source (arXiv:1811.00155-adjacent), hardware/memory-budget
   conditions unstated in my retrieval. The Nyström-vs-RFF accuracy question
   (NeurIPS 2012 head-to-head) is real but the memory-budget claim is not
   load-bearing for the campaign. **Dropped** (the NLA-4 entry rests only on
   the preconditioning papers I verified).
3. **FMM accuracy-vs-time at matched tolerance, measured afresh** — D6's
   2–11× single-threaded exact-within-tolerance entry stands; I found no new
   primary single-core measurement that would upgrade or contradict it, so I
   did not re-log (dedup rule).
4. **FOSSILS beyond its own experiments** — the backward-stability claim is
   verified as a theorem + experiments for randomized LS; I did **not**
   generalize it to sketch-and-precondition *eigenvalue* or *matrix-function*
   problems, where no stability theory exists yet. Out of scope, unstated
   elsewhere.

## Composition notes (no numbers multiplied across unrelated entries)

- NLA-1 + NLA-2 are one mechanism (sketch-and-precondition) and its guard —
  book the band from NLA-1 only, never both.
- NLA-3 is the *building block* for NLA-4's preconditioner on kernel systems:
  their costs share the sketch, so a composed band must add costs, not
  multiply speedups. Both preserve or certify semantics, so they compose with
  the campaign's sink-verification discipline by construction.
- NLA-7 is a gate, not a multiplier: it converts every other entry's band from
  probabilistic to certified and adds its O(output) cost to the denominator.
- None of these entries reaches T3 (all require source-level algorithm
  swaps) — consistent with the campaign's T3 verdicts.

## TOP-3 (highest campaign value for the 10×-single-core question)

1. **NLA-4 — Randomized Nyström preconditioning (Frangella–Tropp–Udell;
   Díaz–Epperly et al.):** exact solutions of exactly the ill-conditioned SPD
   systems the campaign's workloads produce, 10–100× iteration cuts
   (5–50× honest end-to-end vs plain CG), serial by construction, falsifiable
   in half a day with public code. The cleanest measured "work reduction
   without output-semantics change" in this frontier.
2. **NLA-1/2 — backward-stable sketch-and-precondition LS:** ~4× (honest band
   2–5×) over LAPACK-class dense LS with a *theorem* that the randomized part
   cannot degrade the backward error — the semantics question answered in the
   strongest form, plus the audit entry that fences its naive misuse.
3. **NLA-7 — certified a posteriori error estimates (leave-one-out/jackknife,
   canonical-angle certificates):** near-free per-run certification that lets
   every randomized approximation in this report — and N5's catalogued RSVD —
   enter a portfolio with a *measured* error bound and a deterministic
   fallback. Zero direct speedup; maximum portfolio risk-reduction.
