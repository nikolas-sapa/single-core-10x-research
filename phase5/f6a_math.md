# F6a — Transforms & Low-Rank Beyond Catalogued (Phase 5, Wave 1)

Agent: W1-F6a · Division F6 (Mathematics), specialist A.
Scope assigned: spectral graph methods (Laplacian solvers — Spielman-Teng lineage,
practical status), randomized NLA (HMT: end-to-end CPU evidence), butterfly/folded
transforms, Chebyshev/FMM hybrids, tensor decomposition for kernels (CP/Tucker),
multipole/panel clustering, butterfly matrices.

Method: 9 web searches; both-direction citation chase on the strongest hits;
known 429 rate limit absorbed by waiting. Verified against phase4/NOVELTY_DB.md,
phase4/SYNTHESIS.md, phase5/AGENT_LEDGER.md (no phase5/NOVELTY_DB.md exists yet —
entries below are staged for it, not written into it).

## Catalogued exclusions (checked, not re-logged)

- FMM/hierarchical matrices generally (D6: 2–11× single-threaded, exact —
  Gumerov & Duraiswami JCP 2008). Everything below must be a *mechanism*
  the D6 entry does not cover, not another FMM data point.
- Tensor-network linear algebra (~1.3×, dropped). Sketching (generic).
- Sparse formats, asymptotics, mixed precision, ZDD enumeration, SWAR.
- Graph processing SOTA is W4-F7d's lane; indexing is W3-F7c's; Winograd/
  algebraic conv tricks are W3-F9c's. Boundary flags marked inline.

---

## Discovery summary

| # | Discovery | Label | T-lane | Headline evidence |
|---|---|---|---|---|
| N1 | CMG/LAMG: the Spielman-Teng lineage actually works in practice | [MEASURED] (in-paper, third-party benchmarked) | T1/T2 | CMG beats UMFPACK/MATLAB by orders of magnitude on Laplacian-class systems; LAMG SIAM J. Sci. Comput. 2012 head-to-head |
| N2 | NUFFT (FINUFFT) — the missing fast transform for irregular samples | [MEASURED] | T1 | FINUFFT SISC 2019: ≥2× faster than every other NUFFT single-threaded; ~10–100× vs direct DFT |
| N3 | HIF-DE/HIF-IE: near-linear *direct* solvers (not matvec) for elliptic operators | [MEASURED] | T1 | Ho & Ying CPAM 2016: linear (2D)/quasilinear (3D) complexity, beats multifrontal, growing margin with N |
| N4 | Butterfly factorization + Monarch: structured O(N log N) dense-matrix replacement | [ACADEMIC] | T1 | Li, Yang, Ying SIMUOD 2015 (CPU, O(N log N) verified); Dao et al. ICML 2020/2022 (headline numbers GPU-era) |
| N5 | Randomized truncated SVD as *end-to-end measured* production NLA | [MEASURED] | T2 | RSVDPACK SISC 2016 single-core benchmarks; scikit-learn default; Murray et al. 2023 software perspective |
| N6 | CP/Tucker decomposition of conv kernels (≠ dropped tensor-network LA) | [MEASURED] | T1 | Lebedev & Lempitsky ECCV 2016: 8.5× CPU layer speedup; Kim et al. ICLR 2016: 4× AlexNet whole-model |
| N7 | Black-box FMM (Chebyshev-kernel-independent FMM): generalizes D6's FMM class to arbitrary kernels | [ACADEMIC] | T1 | Fong & Darve JCP 2009 |
| N8 | Spectral sparsification in practice (inGRASS, VLDB lineage) | [MEASURED] | T1 | inGRASS NSF/par 2024: up to 200× runtime on incremental sparsification — ⚠ boundary flag vs W4-F7d |

---

## Novelty entries (STAGED — do not merge into NOVELTY_DB.md from this file alone)

### N1 — CMG / LAMG: the Spielman-Teng Laplacian lineage is *practically* fast

- **Mechanism.** SDD/Laplacian systems Ax=b are solved by multilevel graph
  elimination/sparsification producing a preconditioner for conjugate gradient,
  giving ~O(m) time with small constants instead of O(n^3) dense or O(n^3/3)
  sparse Cholesky/LU. The solver also returns *low-stretch spanning tree
  structure* usable as a preconditioner for broader SDD systems (Koutis,
  "Combinatorial preconditioners and multilevel solvers for problems in
  computer vision," CVIU 2011).
- **Why missed.** The campaign catalogued FMM/h-matrices (D6) and graph
  processing via GraphBLAS/CSR, but the single most famous "theory→practice
  happened anyway" story in numerical algorithms — Spielman-Teng
  (STOC'04/FoCM'07) → Koutis-Miller-Peng (FOCS'11) → CMG implementation →
  LAMG (Livne & Brandt, SIAM J. Sci. Comput. 34(4), 2012) — was never priced.
  That matters because the answer to "did near-linear Laplacian solvers ever
  get fast constants?" is *yes*: LAMG 2012 measured CMG faster on average than
  LAMG and both far ahead of UMFPACK/MATLAB backslash on Laplacian-class
  systems, with LAMG the robustness winner (CMG has occasional outliers).
  Koutis' own SDD-solver slides (FOCS'12 RandNLA workshop) state
  empirically-linear time in practice.
- **Strongest evidence.** Livne & Brandt, "Lean Algebraic Multigrid (LAMG),"
  SIAM J. Sci. Comput. 2012 (arXiv:1108.1310): head-to-head vs UMFPACK and CMG
  across graph families — LAMG robust, CMG fastest on average; both dominate
  direct solvers by large factors on large Laplacians. Koutis-Miller CVIU 2011
  applies combinatorial preconditioners to vision (Poisson-image-editing-class
  systems) with order-of-magnitude gains over direct MATLAB solving.
  Recent continuation: "Robust and Practical Solution of Laplacian Equations
  by Approximate Elimination" (arXiv:2303.00709, 2023) — the lineage is still
  being pushed in 2023–24, i.e., not dead literature.
- **Single-core compliance.** Fully. Serial algorithm, near-linear memory,
  no parallelism assumption; constants are small enough that single-threaded
  wins are the *published default* configuration of the era.
- **T-lane.** T1: any workload reducing to SDD systems (diffusion, image
  editing/graph cuts, resistor/flow networks, spectral embeddings, Gaussian
  random fields on meshes). T2: as a solver-swap inside a representative
  suite, contributes only on the subset with Laplacian structure — not a
  suite-wide multiplier. T3: no (needs source-level algorithm swap).
- **Cheap falsifier.** ≤1 day: build a Laplacian from the campaign's own
  workload (e.g., the W2 kernel's graph structure or a mesh Laplacian at
  10^6 dofs); run CMG (`cmg-py` pip package, Koutis' reference build) vs
  CHOLMOD/UMFPACK single-threaded; OMP_NUM_THREADS=1; paired A/B per EV-1.
  Kill criterion: <3× vs CHOLMOD on the actual system.

### N2 — NUFFT / FINUFFT: the fast transform the campaign never priced

- **Mechanism.** Uniform-sample FFT is catalogued implicitly under
  "asymptotics," but the transform family for *irregularly sampled* or
  *non-equispaced* data — NUFFT — replaces the O(N·M) direct Fourier sum with
  an FFT plus spreading/interpolation, O(N log N + M). FINUFFT
  (Barnett, Magland, af Klinteberg, "A parallel non-uniform fast Fourier
  transform library based on an 'exponential of semicircle' kernel," SIAM J.
  Sci. Comput. 41(5), 2019) uses an exponential-of-semicircle kernel that
  beats prior NUFFT codes while keeping the FFT core.
- **Why missed.** The compendium has FFT-class asymptotics but no entry for
  the nonuniform family, despite it being the standard tool wherever the data
  is not on a grid: MRI/spectroscopy reconstruction, radar/sonar, orbital and
  molecular simulation force tables, spherical-harmonic and fast-Legendre
  transforms (same family), audio rate conversion, kernel-density estimation
  in the frequency domain. It is a *representation switch* (uniform-grid
  embedding) exactly like the campaign's other T1 winners.
- **Strongest evidence.** FINUFFT SISC 2019 benchmark tables
  (arXiv:1808.06736): single-threaded, ≥2× faster than any other NUFFT
  implementation at matched accuracy (2–5× vs CMCL, 4–8× vs NFFT), and orders
  of magnitude over direct evaluation at large N. This is a single-core claim
  in the paper's own tables, not extrapolated from a GPU paper.
- **Single-core compliance.** Fully. The reported ≥2× over rival NUFFTs is
  explicitly single-threaded; the FFT core is cache-blocked. O(N log N) memory
  traffic, contiguous inner loops.
- **T-lane.** T1: strong on any nonuniform-frequency workload. T2: only if the
  suite contains one (flag for the workload census). T3: no.
- **Cheap falsifier.** ≤2 hours: `pip install finufft`; take the workload's
  (or a synthetic log-spaced) sampling pattern, compare FINUFFT types 1/2
  against a direct DFT at 10^7 points, 1e-9 accuracy, single thread.
  Kill criterion: <5× vs direct at the accuracy the workload tolerates.

### N3 — Hierarchical Interpolative Factorization: near-linear *direct* solvers

- **Mechanism.** HIF-DE/HIF-IE (Ho & Ying, "Hierarchical Interpolative
  Factorization for Elliptic Operators," Comm. Pure Appl. Math. 69, 2016;
  arXiv:1307.2895) composes skeletonization (interpolative/ID compression of
  separators) with multifrontal elimination: the fill-in that kills direct
  solvers is compressed at every level, yielding linear complexity in 2D and
  quasilinear in 3D. Solves the *factorized* system — one factorization, many
  right-hand sides, no Krylov iterations, no convergence risk.
- **Why missed.** D6 catalogued FMM as the "replace direct interaction" class
  (a matvec-speed technique); nobody priced the *direct-solver* sibling that
  removes both the matvec-iteration cost and the multifrontal O(N^1.5–2)
  factorization. For workloads with many RHS or ill-conditioned systems where
  CG stalls, this is strictly the better class and it was invisible.
- **Strongest evidence.** Ho & Ying CPAM 2016 numerical section: wall-clock
  and storage vs multifrontal, margins *growing* with N on 2D/3D Poisson and
  variable-coefficient operators; HIF-DE single-core timings in the paper's
  tables (the code, `HIF-DE`, is public, MIT-adjacent licensing; Ho's page
  klho.github.io hosts the PDFs).
- **Single-core compliance.** Fully. Published experiments predate the
  GPU-ification of the field; the algorithm is tree-structured serial with
  BLAS-3 leaves.
- **T-lane.** T1: PDE/diffusion-heavy segments with multiple RHS. T2: narrow.
  T3: no.
- **Cheap falsifier.** ~1 day: HIF-DE vs CHOLMOD on 2D Poisson at 10^6 dofs,
  5 RHS, single thread. Kill criterion: no win at 10^6 dofs.

### N4 — Butterfly factorization and Monarch matrices

- **Mechanism.** A matrix with the *complementary low-rank property*
  (off-diagonal blocks low-rank at every level, alternating orientations —
  characteristic of oscillatory/Fourier-integral and many learned matrices)
  factors into O(log N) block-diagonal layers: matvec cost O(N log N) with
  O(N log N)-ish parameters. Li, Yang, Ying, "Butterfly Factorization,"
  Multiscale Model. Simul. 13(2), 2015 (arXiv:1502.01379) builds it from
  sampled entries with smaller prefactors than Chebyshev-interpolated
  butterflies; multidimensional extension (Chen, Li, Ying, 2021,
  yingzhouli.com/pubs/mbf.pdf). Dao et al. ("Kaleidoscope matrices," ICML
  2020; "Monarch: Expressive Structured Matrices," ICML 2022,
  arXiv:2204.00595) show the same structure learned/substituted for dense
  weights.
- **Why missed.** Tensor-network LA was tried and dropped at ~1.3×, and that
  verdict apparently generalized to "structured matrices don't pay on CPU."
  Butterfly/monarch is a different family: its kernels are *many small
  block-diagonal GEMMs*, i.e., batched-in-one-core BLAS-3 with contiguous
  layout — precisely the shape that benefits from the campaign's
  layout-unlocks-SIMD law. The 2015 paper verifies O(N log N) application
  with CPU tables; the ML-era papers report 2× vs dense matmul and 1.7–2×
  end-to-end, but on tensor cores — so the *learned-weight substitution*
  claim is NOT yet single-core-measured.
- **Strongest evidence.** Li-Yang-Ying 2015 SIMUOD computational section
  (CPU, application complexity verified, small prefactors) — [ACADEMIC] with
  in-paper [MEASURED] tables. Monarch ICML 2022: 2× vs dense matmul, 2×
  training/1.7× fine-tuning speedups — GPU [MEASURED], CPU [SPECULATIVE].
  Stanford DAWN "Butterflies Are All You Need" (2020) demonstrated butterfly
  matvec beating dense on CPU for comparable accuracy.
- **Single-core compliance.** Matvec/factorization: yes. The headline
  ML-substitution numbers: not established on CPU — flag as open.
- **T-lane.** T1: oscillatory transforms, spectral integrals, any
  complementary-low-rank operator (incl. some attention-style maps).
  T2: no general entry. T3: no.
- **Cheap falsifier.** ≤1 day: NumPy single-thread, express a 2^20-point
  Fourier-integral-type matvec (or the workload's dense N×N transform, if
  any) as butterfly layers via block-diagonal einsum; compare vs dense GEMM
  under OMP_NUM_THREADS=1. Kill criterion: butterfly not ≥3× at 1e-6.

### N5 — Randomized truncated SVD: end-to-end CPU evidence exists and is old

- **Mechanism.** Halko-Martinsson-Tropp ("Finding Structure with Randomness,"
  SIAM Review 53(2), 2011, arXiv:0909.4061): random test matrix → subspace
  capture in a tall-skinny Q → project → small dense SVD. With 1–2 power
  iterations, cost ~O(mn k) instead of O(mn min(m,n)); the heavy steps are
  large contiguous GEMMs, which is exactly the regime where the campaign's
  measured batch/layout levers apply.
- **Why missed.** "Sketching" is catalogued as a generic entry, but the
  end-to-end single-core CPU *measurements* were never pulled: the campaign
  has no number for "randomized partial SVD vs LAPACK gesdd on a real
  covariance/problem." The claim catalogued is unmeasured; this lane's
  evidence is measured.
- **Strongest evidence.** RSVDPACK (Voronin & Martinsson, "Subroutines for
  computing partial singular value decompositions via randomized sampling on
  single core, multi core and GPU architectures," SISC 2016,
  arXiv:1502.05366): single-core timings where randomized partial SVD beats
  LAPACK's full SVD by large factors for k ≪ min(m,n) at controlled accuracy.
  Murray, Demmel, Mahoney et al., "Randomized Numerical Linear Algebra: A
  Perspective on the Field With an Eye to Software" (arXiv:2302.11474, 2023)
  consolidates software practice (RandBLAS/RandLAPACK) — the field treats the
  single-core win as settled, the campaign's DB does not. Also
  Martinsson-Tropp, Acta Numerica 2020, for the consolidated algorithm
  recipes and numerical experiments.
- **Single-core compliance.** Fully: all heavy steps are GEMM-shaped; no
  parallelism needed to win (RSVDPACK single-core columns prove it).
- **T-lane.** T2: whenever a suite kernel computes a truncated factorization
  (PCA, QR-based least squares, low-rank kernel approximations, LS problems
  at rank k≪n). Not a suite-wide multiplier. T1: yes for such workloads.
  T3: no.
- **Cheap falsifier.** ≤2 hours: sklearn `randomized_svd(n_iter=2)` vs
  `scipy.linalg.svd(full_matrices=False)` on the workload's (or a 20k×2k)
  matrix, OMP_NUM_THREADS=1, EV-1 paired protocol. Kill criterion: <2× at
  rank k = 100.

### N6 — CP/Tucker decomposition of conv kernels (distinct from the dropped tensor-network entry)

- **Mechanism.** A rank-R CP decomposition of a 4D conv weight tensor
  (out×in×kh×kw) becomes a sequence of small convs: 1×1 (channel reduce) →
  spatial R-branch → 1×1 (channel mix). Tucker-2 adds an even cheaper spatial
  core (Kim, Park, Choo et al., "Compression of Deep Convolutional Neural
  Networks for Fast and Low Power Mobile Applications," ICLR 2016: Tucker on
  spatial dims + CP on the core + fine-tuning). Rank-reduction of *weights*
  is an offline, one-time transformation; runtime is a fixed chain of small
  dense ops — batch-friendly, cache-resident.
- **Why missed.** The Phase 4 D5 negative entry "tensor-network LA (~1.3×)"
  covers tensor *trains* applied to linear-algebra operators. Kernel
  decomposition is a different mechanism on a different object (weight tensor
  rank, not operator structure), and it carries single-core CPU measurements
  an order of magnitude larger.
- **Strongest evidence.** Lebedev & Lempitsky, "Speeding-up Convolutional
  Neural Networks Using Fine-tuned CP-Decomposition," ECCV 2016
  (arXiv:1412.6553): **8.5× CPU speedup** on one layer of a 36-class character
  classification CNN (with fine-tuning to recover accuracy). Kim et al. ICLR
  2016: **4× whole-model AlexNet** speedup with 1.9% top-5 error increase.
  Both report CPU numbers.
- **Single-core compliance.** Yes — the measured speedups are CPU-based and
  the resulting op chain is standard small convs/GEMMs; no GPU required.
- **T-lane.** T1: conv-heavy workloads (graphics, vision, audio frontends).
  T2: only if the suite includes a conv kernel (census question; D5's
  "compressed execution ~2×" verdict did not test this class). T3: no
  (weights must be re-derived offline).
- **Cheap falsifier.** ~2 days: VBMF-Tucker-decompose one conv layer from a
  campaign kernel, fine-tune briefly, measure layer time single-threaded.
  Kill criterion: <2× layer speedup at acceptable accuracy.
- **⚠ Boundary flag.** W3-F9c (Winograd-class algebra on CPU workloads) must
  not double-log this: Winograd = algebraic reassociation at fixed rank;
  CP/Tucker = *rank reduction with accuracy budget*. Different mechanisms,
  composable in principle (decompose, then Winograd each small conv).

### N7 — Black-box FMM (Chebyshev-interpolated, kernel-independent) — an *extension* to the D6 FMM entry

- **Mechanism.** Fong & Darve, "The black-box fast multipole method," JCP
  2009: Chebyshev interpolation of the far field makes FMM kernel-independent
  — any smooth kernel works from kernel samples alone; an SVD compresses the
  M2L operator (the dominant cost). Complexity → O(N)/O(N log N), accuracy
  controlled by Chebyshev order.
- **Why missed / why logged as extension.** D6's FMM entry cites analytic
  expansions (Gumerov-Duraiswami). The black-box variant is what makes the
  class usable on *arbitrary* kernels without mathematics on each new kernel
  — i.e., it converts FMM from a per-problem technique into a drop-in for any
  translation-invariant interaction (incl. weird learned/empirical kernels).
  Logged as an extension of the catalogued entry, not a new class, to respect
  the dedup rule.
- **Strongest evidence.** Fong & Darve JCP 2009: near-linear scaling and
  accuracy tables on CPU; the paper's own timings are CPU-era. (GPU
  follow-ups report 30–70× vs single CPU — that ratio is cross-device, not a
  single-core claim.)
- **Single-core compliance.** Yes (CPU-era measurements; serial tree
  traversal, BLAS leaves).
- **T-lane.** T1 only, same as catalogued FMM. T2/T3: no.
- **Cheap falsifier.** Use existing bbFMM/PBBFMM3D code vs direct
  summation on the workload's actual kernel; kill criterion: no O(N)-to-O(N²)
  crossover advantage at 10^5 sources.

### N8 — Spectral sparsification in practice (⚠ BOUNDARY: overlaps W4-F7d)

- **Mechanism.** Sample edges by effective resistance (Spielman-Srivastava,
  STOC 2008 / SICOMP 2011) to get a sparse subgraph preserving all quadratic
  forms of the Laplacian; solve/iterate on the sparsifier. Practical line:
  inGRASS ("Incremental Graph Spectral Sparsification via Low-Resistance-
  Diameter Decomposition," 2024): >200× runtime speedup on incremental
  sparsification workloads; VLDB 2024 "Demystifying Graph Sparsification"
  benchmarks the family head-to-head.
- **Why it earns a slot.** This is the practical payoff of the same
  theory-tree as N1 (Spielman-Teng), applied not to solving systems but to
  *any algorithm whose cost scales with graph size while its output depends
  on spectral quantities* — flows, cuts, PageRank-class iterates.
- **Boundary flag.** W4-F7d owns "graph processing SOTA single-core."
  Recommendation: F6a contributes the spectral-sparsification mechanism; F7d
  contributes the data-structure side. Do not let C5 compose this twice.
- **Label.** [MEASURED] (VLDB 2024 benchmark tables; inGRASS runtime
  measurements).
- **Cheap falsifier.** Compare effective-resistance-sampled sparsifier (ε=0.1)
  vs full graph on a PageRank/cut workload at fixed output tolerance.

---

## Cross-cutting observations for the composition laws

1. **Interaction with D7's measured laws.** N5 and N6 are *GEMM-shaped* after
   transformation — they sit in the batch/layout-friendly regime, so the
   layout-unlocks-SIMD coefficient (1.45×) and batch decoupling (14.8× @ DRAM)
   plausibly compose multiplicatively *if* the bottleneck is bandwidth, per
   the saturation law. N1/N2/N3 are *latency/pointer-light, compute-light*
   solvers: expect them to hit the serial-chain wall instead — their
   speedups are algorithmic (complexity), which the saturation law does not
   cap, but their *constant-factor* headroom is small.
2. **The missed class-level claim.** The campaign has no measurement of ANY
   "complexity-reduction" technique (solver-swap, transform-swap) against its
   own workloads — the F6 verdicts so far (tensor networks 1.3×, cache-
   oblivious mixed) tested constant-factor techniques. N1/N2/N3 are a
   different species: they change the exponent. A T2 suite with one
   Laplacian-structured or nonuniform-transform kernel would flip one suite
   segment from ~1× to ~10×+.
3. **T3 note.** None of these apply to legacy binaries without source —
   consistent with Phase 4's T3 ceiling; the T3 portfolio should NOT book any
   F6a credit.

## Dropped / unverifiable threads (per rules)

- **Monarch/butterfly learned-weight substitution on CPU** — headline numbers
  are tensor-core-era; kept in N4 only as [SPECULATIVE] with a falsifier.
- **"Folded transforms"** as a named separate family — literature resolves
  into butterfly/monarch block structures; folded FFT variants add no
  independent single-core evidence. No entry.
- **Krylov recycling / deflation** — real literature but evidence for
  single-core end-to-end wins vs strong baselines was not findable in this
  sweep; dropped rather than half-claimed.
- **Fast multipole *panel clustering* as a separate mechanism (Rokhlin 1985
  lineage)** — subsumed by D6 FMM + N3 skeletonization; no independent
  entry.
- **RandNLA "sketch-and-solve" for least squares beyond RSVD** —
  approximation-heavy, accuracy-risky, and Murray et al. 2023 themselves
  demote it relative to sketch-then-factorize; folded into N5.

## Top-3 for the synthesizer

1. **N1 — CMG/LAMG Laplacian solvers (practical Spielman-Teng):** the flagship
   near-linear theory actually shipped with good constants, beats direct
   solvers by orders of magnitude, is single-core-native, and costs ~1 day to
   falsify against a real workload Laplacian.
2. **N2 — NUFFT/FINUFFT:** a whole fast-transform family absent from the
   compendium; single-core-measured ≥2× over the best rival NUFFT and
   orders-of-magnitude over direct evaluation; drop-in via pip.
3. **N6 — CP/Tucker conv-kernel decomposition:** 8.5× CPU layer speedup / 4×
   whole-model [MEASURED], mechanism distinct from the dropped tensor-network
   entry, composes with Winograd and layout/SIMD laws.
