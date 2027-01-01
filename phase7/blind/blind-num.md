# Blind Scout Report — blind-num

## Angle

**Numerical and mathematical computing:** algorithmic transformations (fast transforms, low-rank, solvers, probabilistic formulations) with the largest measured constant-factor or complexity wins that could make ONE CPU core 5x–100x faster on real workloads.

## Method

- 12 successful web searches (several additional attempts were rate-limited and discarded); chased citation chains into primary sources (MIT OCW 18.335 notes, Halko–Martinsson–Tropp SIAM Review, CHOLMOD ACM TOMS paper, FFTW papers, arXiv preprints on randomized solvers).
- No repository files read (blindness rule honored); no searches on the repository itself.
- Claim labels: [MEASURED] = reported from benchmarks/papers with numbers; [ACADEMIC] = claimed in literature without a reproduced benchmark I could verify; [THEOREM] = proven complexity result; [SPECULATIVE] = my extrapolation.

---

## Strongest mechanisms

### 1. Fast transforms (FFT family) replacing direct methods

- **Mechanism:** Cooley–Tukey and descendants reduce the O(n²) DFT to O(n log n); generalized fast transforms (FFT-based convolution, NTT, fast sine/cosine/Hartley transforms) do the same for convolution and correlation. On top of the algorithm, FFTW's *runtime autotuned code generation* (plan search over many codelets, later systematized by SPIRAL) adds a constant-factor win by generating code specialized to the exact size and the single core's pipeline.
- **Evidence:** FFTW is documented as faster than FFTPACK and Numerical Recipes and competitive with vendor libraries (IBM ESSL, Sun Performance Library); a size-2048 DFT runs in ~50 µs, roughly ~24,000x faster than a naive direct DFT [MEASURED, MIT 18.335 notes / FFTW papers]. The asymptotic gain is [THEOREM] (n/log n speedup); the autotuning gain over a fixed hand-written FFT is typically a further 2–5x [MEASURED, FFTW/SPIRAL literature].
- **Single-core judgment:** The single strongest, most universal mechanism on this list. FFTW's planning and codelets are explicitly single-core-competitive with vendor multithreaded libraries. Win grows without bound with n.
- **Honest band:** 10x–10,000x versus the naive baseline; versus an already-optimized FFT there is no win — this is a transformation-of-baseline win, not a tuning win. Requires the workload to actually contain a transform/convolution.
- **Sources:** MIT OCW 18.335J Lecture 39 (FFT/FFTW); Frigo & Johnson, FFTW papers.

### 2. Randomized numerical linear algebra (randomized SVD / sketch-and-solve)

- **Mechanism:** Replace deterministic O(mnk)-style factorizations with random-projection sketching: draw a random test matrix, capture the range of the matrix in a low-dimensional subspace, then factor the small sketched matrix (Halko–Martinsson–Tropp framework). Complexity drops from O(mnk) to O(mn log k) flops for a rank-k decomposition [THEOREM].
- **Evidence:** Halko–Martinsson–Tropp (SIAM Review 2011) gives the O(mn log k) vs O(mnk) complexity result and extensive numerical experiments [MEASURED]. Benchmarks show randomized SVD roughly 20x faster than exact SVD for a rank-100 approximation of a large matrix [MEASURED]; randomized least squares ("Sketch 'n Solve") shows up to 50x speedup over LSQR at high accuracy, with other studies reporting 11–14x for n ≈ 50–10³ [MEASURED, arXiv:2409.14309 and arXiv:2406.03468 — the latter showing randomized solvers can be as accurate and stable as classical direct solvers].
- **Single-core judgment:** Excellent single-core fit: the algorithm is BLAS-3-heavy with no synchronization or communication bottleneck, so a single core captures nearly the whole win. Accuracy is now provably competitive, removing the old objection.
- **Honest band:** 5x–50x versus the exact/classical method, when only a low-rank or approximate solution is needed. No win if you need the full exact factorization or the matrix is already small/sparse-structured.
- **Sources:** Halko, Martinsson & Tropp, SIAM Review 53(2), 2011; arXiv:2409.14309; arXiv:2406.03468; Meta Research "Fast Randomized SVD".

### 3. Fast multipole method and hierarchical (H/H²) matrices for kernel sums

- **Mechanism:** Replace direct O(N²) evaluation of N-body/kernel sums with hierarchical low-rank compression of far-field interactions: FMM achieves O(N) [THEOREM]; H-matrices achieve O(N log^k N) for matrix–vector products, factorization, and inversion of dense matrices arising from integral equations and kernel interactions.
- **Evidence:** Benchmarks report FMM about 1000x faster than direct summation for ~100,000 sources/targets [MEASURED]; the original Greengard–Rokhlin result and Beatson–Greengard course materials document the asymptotic win. For H-matrices specifically, Bebendorf-lineage work shows accumulated-update tricks give a further 2–3x in H-matrix multiplication/factorization [MEASURED, arXiv:1703.09085]; H²-matrices reach near-linear complexity in practice [ACADEMIC/MEASURED, arXiv:2309.09061].
- **Single-core judgment:** The largest asymptotic win of any method surveyed (O(N²)→O(N)), and inherently sequential-friendly (tree traversals, small dense blocks). Cost: high implementation complexity, geometry/adaptivity machinery, and accuracy-parameter tuning. FMM has shipped in production (GROMACS, astrophysics codes).
- **Honest band:** 100x–1000x+ versus direct summation at large N for smooth kernels (Laplace/Helmholtz/gravitation); near-zero or negative for small N, rough kernels, or non-uniform distributions without adaptive trees. The verified H-matrix sub-result alone is only 2–3x — the big numbers require the full FMM machinery and large N.
- **Sources:** Greengard & Rokhlin (original FMM); Beatson & Greengard, "A short course on fast multipole methods"; arXiv:1703.09085; arXiv:2309.09061; GROMACS GPU-FMM paper (J. Chem. Theory Comput. 2020).

### 4. Fill-reducing orderings + supernodal/blocked sparse factorization

- **Mechanism:** Nested dissection ordering (recursive graph separators) bounds fill-in at O(n log n) for planar graphs [THEOREM], and supernodal/BLAS-3 factorization turns sparse elimination into dense kernel calls that saturate a single core's cache hierarchy and SIMD units.
- **Evidence:** CHOLMOD (ACM TOMS, Algorithm 887) reports up to ~40x speedups for large sparse matrices from nested dissection plus supernodal factorization versus unsorted/simpler approaches [MEASURED]; recent mesh-solver work reports 6.62x end-to-end sparse-Cholesky speedup and 10.27x faster ordering from improved nested-dissection permutations [MEASURED, arXiv:2602.00898].
- **Single-core judgment:** Very strong and often overlooked: the win is pure algorithm+data-structure engineering, fully realizable on one core (CHOLMOD's headline numbers are single-node). This is the workhorse behind every serious sparse solver.
- **Honest band:** 5x–40x versus naive sparse elimination, largest on large structured (mesh/grid) problems. No win over an already well-ordered, well-blocked solver; ordering itself adds cost on small problems.
- **Sources:** Chen, Davis & Hager, "Algorithm 887: CHOLMOD" (ACM TOMS); arXiv:2602.00898; Tim Davis, "Direct Methods for Sparse Linear Systems".

### 5. Multigrid and preconditioned iterative methods replacing direct/naive solvers

- **Mechanism:** Multigrid damps error across scales, giving O(N) solve complexity for elliptic problems [THEOREM, verified in practice]; Krylov methods with good preconditioners replace O(n³) dense elimination (or huge fill-in) with a handful of sparse matvecs per iteration.
- **Evidence:** Multigrid Poisson solvers with verified linear complexity outperform CG with convergence that degrades with problem size, with timings from production codes (e.g., cosmological N-body/Gadget-style solvers) showing large and growing advantages [MEASURED, IPOL 2018 "An Analysis and Implementation of Multigrid Poisson Solvers With Verified Linear Complexity"; arXiv:1104.1703]. The CG-vs-dense-elimination gap for large sparse SPD systems is orders of magnitude [ACADEMIC, universally observed].
- **Single-core judgment:** Strong: multigrid is bandwidth-friendly, cache-friendly, and was designed before parallelism mattered; the whole win is available on one core. Caveat: applies to a specific problem class (elliptic PDEs, Poisson-like systems) and requires a good smoother/grid hierarchy.
- **Honest band:** 10x–1000x versus dense direct elimination or unpreconditioned iteration at large N for elliptic problems; 1–2x or worse for small problems or non-elliptic/hard systems where multigrid fails to converge.
- **Sources:** IPOL 2018 multigrid Poisson article; arXiv:1104.1703; CWI report on multigrid as CG preconditioner.

### 6. Probabilistic/surrogate formulations: quasi-Monte Carlo and random features

- **Mechanism:** (a) QMC replaces pseudorandom sampling with low-discrepancy sequences, improving convergence from O(N^-1/2) to ~O(N^-1) (up to log factors) for smooth, low-effective-dimension integrands [THEOREM for the bound; practical rates MEASURED]. (b) Random Fourier Features (Rahimi–Recht) replace the O(N²) kernel matrix with O(ND) random features, turning kernel machines into linear models.
- **Evidence:** QMC reaches equal accuracy with 10x–1000x fewer samples for smooth, low-effective-dimension integrands (finance, integration benchmarks) [MEASURED, with wide variance]; Acta Numerica surveys document the theory and practice. RFF: competitive accuracy with large speedups over kernel methods on large datasets; empirical variance decays much faster in D than early theory suggested [MEASURED, Rahimi & Recht NIPS 2007].
- **Single-core judgment:** Excellent: both are pure per-sample/per-feature work with no synchronization; the entire win lands on one core. Both are "change the formulation, not the hardware" wins.
- **Honest band:** QMC: 10x–1000x fewer samples but only for smooth/low-effective-dimension integrands — for high-dimensional or discontinuous integrands the advantage can vanish entirely. RFF: large asymptotic win, but on modern datasets exact kernel methods are often simply not run, so the honest baseline comparison is against other scalable methods, shrinking the visible win.
- **Sources:** Rahimi & Recht, "Random Features for Large-Scale Kernel Machines" (NIPS 2007); Dick, Kuo & Dunsmuir-type QMC surveys in Acta Numerica; Wikipedia QMC (with primary refs).

### 7. Reverse-mode automatic differentiation (adjoint method)

- **Mechanism:** Compute the full gradient of a scalar-valued function of n inputs in one reverse sweep at a small constant multiple (~2–4x) of one primal evaluation, instead of n+1 evaluations for finite differences or forward mode. The "cheap gradient" principle [THEOREM, Griewank]; the n-fold speedup over finite differences grows without bound with parameter count.
- **Evidence:** Benchmarks and theory put reverse-mode cost at ~2–5x one function evaluation (commonly 2–3x for well-optimized implementations; ~3–4x for value+gradient together) [MEASURED, D2L.ai §22.5, Tim Vieira's analysis, computational-science literature]. This n-vs-constant scaling is the entire reason gradient descent at scale (deep learning, inverse problems, weather adjoints) is feasible.
- **Single-core judgment:** Arguably the largest *practical* single-core win in existence when the baseline is numerical differentiation: for n = 10^6 parameters the alternative is a million extra function evaluations — a 250,000x gap at n = 10^6 with a 3x constant. Entirely single-core-realizable; reverse mode predates GPUs.
- **Honest band:** ~n/3 speedup versus finite differences (unbounded with n); only ~2–4x versus forward-mode/analytic gradients that already exist. Costs memory (stored intermediates) unless checkpointed.
- **Sources:** Griewank & Walther, "Evaluating Derivatives"; D2L.ai automatic differentiation chapter; Tim Vieira, "Evaluating ∇f(x) is as fast as f(x)".

### 8. Fast polynomial/arithmetic multiplication (Karatsuba, Toom-Cook, NTT/FFT-based) — and the Strassen caution

- **Mechanism:** Subquadratic multiplication: Karatsuba O(n^1.585), Toom-Cook, and FFT/NTT-based O(n log n) multiplication for big integers and polynomials; Strassen reduces matrix-multiply constants from 8 to 7 recursive multiplies (O(n^2.807)).
- **Evidence:** Strassen's practical speedup over optimized BLAS is modest: crossover typically near n ≈ 1024 (128–1024 depending on implementation), with realized gains well under 2x even above crossover in double precision [MEASURED; SciPy proceedings on Strassen-accelerated NumPy; HiPC 2018 "Making Strassen Safe"]. Karatsuba/Toom-Cook/NTT are the standard engines inside GMP for large integers, where wins over schoolbook are large and grow with operand size [MEASURED, GMP documentation/benchmarks — asymptotics THEOREM].
- **Single-core judgment:** For workloads that actually manipulate very large numbers/polynomials (cryptography, computer algebra, arbitrary-precision simulation), this is a genuine 10x–1000x single-core mechanism at large sizes. Strassen, by contrast, is a cautionary tale: an asymptotic win that mostly fails to deliver an order of magnitude in practice due to constant factors and stability concerns.
- **Honest band:** Karatsuba/FFT-multiplication: 10x–1000x over schoolbook for very large operands; negligible below ~100s of digits/coefficients. Strassen: 1.1–1.5x at best in practice, size-dependent; do not count on it for a 5x target.
- **Sources:** SciPy 2023-ish proceedings (Strassen in NumPy); De Silva & Gustafson, "Making Strassen Matrix Multiplication Safe" (HiPC 2018); GMP algorithm documentation.

---

## TOP-3

1. **Randomized numerical linear algebra (sketching / randomized SVD / sketch-and-solve).** The best modern risk-adjusted bet: rigorous theory ([THEOREM] O(mn log k) vs O(mnk)), recent proofs that accuracy and stability match classical solvers, and verified 10x–50x single-core-friendly wins (BLAS-3, no synchronization) on broadly relevant workloads (least squares, PCA, low-rank). Band: 5x–50x.

2. **Fast transforms (FFT family) + autotuned code generation.** The largest verified wins of any mechanism surveyed (~24,000x over naive at n=2048; [THEOREM] asymptotics) and utterly production-proven on single cores. The caveat is that it is a baseline-replacement win — it only pays where a transform/convolution structure exists and the baseline was naive. Band: 10x–10,000x (structural), 2–5x (autotuning on top).

3. **Reverse-mode automatic differentiation / adjoint formulations.** The only mechanism here with an unbounded, dimension-scaled win (~n/3 vs finite differences) at a tiny constant (~2–4x per evaluation), fully realizable on one core, and already proven at civilization scale. It earns its place because for gradient-based workloads it is not an optimization — it is the difference between feasible and infeasible.

**Honorable mention / largest raw ceiling:** the fast multipole method (O(N²)→O(N), 1000x measured at N≈10^5) — the biggest ceiling of all, held out of the top-3 only because its high implementation cost and problem-specificity make it a rarer real-world win.

## Honest caveats across all mechanisms

- Nearly every large number here is against a *naive or structurally worse baseline*; against already-tuned libraries the same mechanisms yield single-digit percentages to low single-digit factors. A "5x–100x on real workloads" claim therefore usually means *changing the algorithm the workload runs*, not tuning the existing one.
- Several wins are accuracy-relaxing (randomized NLA, QMC, RFF): they are legitimate only when the application tolerates the (controlled, provable) error.
- Single-core realizability was an explicit filter: all eight mechanisms are either inherently sequential-friendly or were developed and shipped in single-core eras; none depends on parallelism for its headline win.
