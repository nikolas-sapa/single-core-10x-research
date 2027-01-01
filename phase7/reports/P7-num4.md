# P7-num4 — Iterative-method reformulation as work deletion on one core: restarted vs unrestarted Krylov, Chebyshev/tridiagonal-free variants, s-step (communication-avoiding) single-core relevance, and mixed-precision iterative refinement (2024–26 status)

**Worker:** P7-num4 (Phase 7, numerical-computing frontier, worker 4 of 6).
**Date:** 2027-01-01. **Repo:** single-core-10x-research.
**Inputs read first (per rules):** `FINDINGS_MAP.md` (full), `phase6/NOVELTY_DB.md`
(targeted grep of all Krylov/CG/GMRES/Chebyshev/s-step/mixed-precision/refinement
hits + full reads of the F9B block), `phase7/RECONCILIATION.md` (full),
`phase7/reports/P7-num1.md`, `P7-num2.md`, `P7-num3.md` (full).
**Method:** 9 successful web searches (3 HTTP-429 rate-limit events, absorbed with
40–75 s backoffs and retried) + primary-source fetches (curl/arXiv) of four
documents with abstract/full-text keyword extraction: arXiv:2412.19322v2 (full
HTML), arXiv:1701.03989, arXiv:2303.08953, arXiv:2409.03079. Where a search
summary's framing differed from or outran the fetched primary text, the primary
text won and the summary claim was dropped or flagged (noted per entry).
**Evidence classes:** [MEASURED] = run on our silicon; [REPLICATED] = ≥2
independent runs; [ACADEMIC] = peer-reviewed/theorem-level incl. in-paper
third-party measurements; [SIMULATED]; [MODEL] = arithmetic from measured
constants by me this session; [SPECULATIVE] = unverified.
**No git. This is the only file written.**

---

## 0. Deconfliction — what I checked and will NOT re-log

Grep-verified across `phase6/NOVELTY_DB.md` (4,072 lines), `phase5/NOVELTY_DB.md`,
and full reads of the three sibling Phase-7 reports:

- **Krylov iterative methods as a topic are ABSENT from all DBs** (grep:
  "Krylov", "GMRES", "Arnoldi", "Lanczos", "s-step", "Chebyshev iteration",
  "iterative refinement" — the only hits are F9B's cross-domain learned-surrogate
  framing and unrelated entries). My four assigned subtopics are all uncovered;
  I researched them directly, no substitution needed.
- **F9B-1/F9B-2 (learned simulators / K-elimination by trained surrogates)** —
  skips iterations via a trained model. My report covers the *classical*
  reformulation levers (restart, orthogonalization-free recursion, s-step
  blocking, precision); different mechanism, cross-linked, no overlap.
- **NLA-4 (randomized Nyström preconditioning, P7-num2)** — changes the
  *conditioning*, hence iteration count, of CG. Orthogonal to everything here
  (preconditioning composes with restart/orthogonalization/precision choices);
  cross-linked, and my NUM4-E convergence conditions assume a preconditioned or
  unpreconditioned system per the cited papers' own analysis.
- **NUM1-C (SpTRSV, P7-num1)** — its dual-RHS falsifier is the batching law
  applied to a triangular solve; my NUM4-D covers the same law applied to the
  Krylov *outer* loop (s-step). Cross-linked, different kernel.
- **X2/F3/layout/batch/saturation laws, L7 regime law** — in-campaign
  [MEASURED]; I build on them (NUM4-G is a synthesis *onto* L7, not a new law).
- **f6a dropped Krylov recycling "for lack of end-to-end evidence"** (noted in
  P7-num2's NLA-8) — my NUM4-F supplies exactly that missing evidence layer
  (classic SISC measurements + the 2022–24 recycling+IR line), closing that
  open thread rather than duplicating it.

**Dropped for verifiability (disclosed per rules):** the "1.8× DSGESV
single-threaded CPU speedup" figure (search-synthesis; no primary benchmark
located — replaced by the theoretical 2× FP32:FP64 ceiling, flagged in NUM4-E);
the search-summary claim that s-step Gram-matrix conditioning "remains stable
for s > 50" (unverifiable, contradicted in spirit by the primary stability
papers — dropped); absolute single-core GB/s numbers for any s-step or IR
implementation (none published single-core; only ratios used).

---

## 1. NUM4-A — Restart is a work–memory trade with NO general convergence guarantee: stagnation exists for every m, and the fix is adaptive restart, not a bigger m [ACADEMIC, in-paper measured]

- **Mechanism:** unrestarted (full) GMRES minimizes the residual over a growing
  Krylov space — the residual is monotonically non-increasing and the method is
  optimal in that space — but costs O(n·m) storage and O(m²·n) orthogonalization
  flops by iteration m, and the basis destroys cache locality long before m is
  large. Restarting (GMRES(m)) deletes the basis every m steps: memory drops to
  O(n) and per-cycle orthogonalization is capped — at the price of discarding
  the Krylov subspace, which can *multiply* the iteration count without bound.
  The theory is unambiguous (Zavorine–Elman–O'Leary, "Complete stagnation of
  GMRES," Linear Algebra Appl. + UMD report; Meurant 2019 residual-norm analysis;
  Embree/SIREV survey): for a nonsingular A with ≥ m+1 distinct eigenvalues
  there exist right-hand sides b for which GMRES(m) stagnates at that m, and
  systems exist where GMRES(m) stagnates **for every m** — restart can delete
  progress, not just work. The constructive fix in the literature is not a
  bigger m but *varying* m: Baker–Jessup(-Kolev), "A simple strategy for
  varying the restart parameter in GMRES(m)" (J. Comput. Appl. Math. lineage):
  stagnation in GMRES(m) often comes from the residual polynomial repeating the
  same pattern across cycles (characteristic of symmetric/skew-symmetric
  spectra); changing m between cycles disrupts the pattern, and their
  experiments show **fewer iterations and less total time than any fixed m**
  at negligible code change. Related: Giraud–Gratton-class "convergence in
  backward error of relaxed GMRES" work shows flexible/relaxed variants keep
  backward-error convergence guarantees.
- **Novelty vs DB:** entirely new surface (grep-verified). For the campaign
  this is the cleanest numerical-computing instance of the work-deletion
  *hazard* class: the deletion (dropping the basis) is free, but the deleted
  work was load-bearing — the honest band must carry an unbounded-downside
  term, exactly like the campaign's rt-c5 lesson ("the deleted baseline was
  doing work").
- **Evidence class:** [ACADEMIC, theorem + in-paper measured] — stagnation
  theory is theorem-grade; the adaptive-restart gains are author-measured;
  not independently replicated.
- **Single-core judgment:** fully pure — restart mechanics are serial by
  construction; on one core the memory term is *sharper* (a basis that spills
  DRAM slows every orthogonalization), so the trade is more one-core-relevant
  than on machines where basis memory is cheap.
- **Honest band (with convergence-risk band, as the frontier question
  demands):** fixed GMRES(m) vs full GMRES: **time ratio unbounded in both
  directions** — on easy spectra GMRES(m) costs ≈ full GMRES at ~1/m of the
  memory; on stagnation-prone spectra GMRES(m) can stall indefinitely
  (measured existence proofs for every m). Adaptive/varying-m restart:
  expected ≈ 1.0–1.3× time vs the best fixed-m tuned per problem, with the
  decisive property that it **removes the stall risk without a priori knowledge
  of the spectrum** — a risk-elimination win, not a speed win. Book the speed
  only after measurement on our matrices.
- **Cheapest falsifier (½ day):** on the rig, single core: 5 SuiteSparse
  matrices (mix of symmetric/nonsymmetric), fixed m ∈ {10, 30, 100} vs the
  Baker–Jessup varying-m strategy, tolerance 1e-8, sink-verified residuals.
  Kill: varying-m fails to match the best fixed m within 10% on ≥ 4/5 matrices,
  or no fixed-m configuration shows a memory/spill effect at large m.
- **Sources:** cs.umd.edu/~elman/papers/zavorine-elman-oleary.pdf (complete
  stagnation); cs.umd.edu/users/oleary/reprints/j64.pdf; gerard-meurant.fr/
  jdt_gm_2019.pdf; personal.math.vt.edu/embree/39961.pdf (SIREV review);
  Baker–Jessup, "A simple strategy for varying the restart parameter in
  GMRES(m)" (impacts.ucar.edu record; ResearchGate f0073f09);
  scielo.br "A safeguard approach to detect stagnation of GMRES(m)".

## 2. NUM4-B — The restart parameter m is a *cache-residency knob* on one core: an uncatalogued lever with a predicted optimum, untested anywhere [MODEL — flagged, cheap to test]

- **Mechanism:** on one core, a GMRES(m) cycle's dominant non-SpMV cost is the
  orthogonalization pass over the m-vector basis (BLAS-2/3 over n·m bytes) plus
  the basis updates. If (m+2)·n·8 bytes exceeds the cache hierarchy, every
  orthogonalization streams the basis from DRAM; if it fits L2/L3, the whole
  cycle is cache-resident. Classical restart advice (memory budgets on
  clusters) never prices the *single-core cache* term: on one core there is an
  m* ≈ (cache_bytes)/(8n) below which orthogonalization is cache-fast, and the
  optimal m trades stagnation risk (low m) against cache residency (m ≤ m*)
  and DRAM-resident orthogonalization (m > m*). This composes with the
  campaign's C3 law shape (batch-k multiplies residency requirements ~k× —
  here the basis IS the batch, and it must fit, not stream).
- **Novelty vs DB:** new. The DB has no entry treating an algorithm's own
  working-set parameter as the locality knob in numerical linear algebra
  (num1's formats are matrix-layout levers; this is an *algorithm-parameter*
  lever). Grep: "restart" zero Krylov hits.
- **Evidence class:** [MODEL] — mechanism arithmetic from known cache sizes
  and GMRES memory layout; no literature measurement found of
  m-optimum-vs-cache-size correlation. Explicitly flagged as unmeasured.
- **Single-core judgment:** pure by construction (the effect exists *only* on
  memory-hierarchy-bound single streams; on clusters the DRAM term dominates
  and the cache term is invisible — which is why the literature never priced
  it).
- **Honest band:** expected effect size: for n where the basis straddles L2/L3
  (n ≈ 10⁵–10⁷ on typical 1–2 MB L2 / 8–32 MB L3), the cache term can move
  per-cycle orthogonalization cost by ~2–4× (DRAM vs L3 bandwidth-class
  difference), i.e., total solve time by a fraction proportional to the
  orthogonalization share (typically 10–40% of Krylov time) → **expected
  1.05–1.5× from choosing m at the cache knee vs an m that spills**, before
  any convergence effect. Zero effect when n is small (basis always fits) or
  orthogonalization is a negligible share. Strictly do NOT compose this with
  NUM4-A's adaptive-m band — adaptive m must be constrained to ≤ m* for both
  to hold; unconstrained they compete for the same knob.
- **Cheapest falsifier (½ day, same harness as NUM4-A):** sweep m ∈ {8…256} on
  one n ≈ 10⁶ matrix at fixed tolerance; plot time-to-solution and
  orthogonalization time separately against m·n·8B vs L2/L3 sizes. Kill: the
  time(m) curve shows no feature at the cache knee (orthogonalization time
  flat across the L2/L3 boundary) — then the cache term is negligible on this
  core and the lever dies.

## 3. NUM4-C — Chebyshev / tridiagonal-free iteration: the inner-product-free reformulation deletes the serialization and the basis, but buys it with a spectral-boundary risk [ACADEMIC, in-paper measured + MODEL band]

- **Mechanism:** Chebyshev iteration replaces CG's coupled three-term
  recurrence (which carries two dot products per iteration — a serial
  SpMV → dot → update dependency chain — and, in Lanczos/GMRES, the
  sequentially-generated tridiagonal matrix) with a fixed three-term
  recurrence driven only by pre-computed spectral bounds [λmin, λmax]:
  **no inner products, no Krylov basis, O(1) vectors of storage**, fully
  streaming memory access. Gutknecht & Röllin, "The Chebyshev iteration
  revisited" (Parallel Computing 27, 2001) is the canonical treatment: with
  accurate spectral bounds Chebyshev matches CG's iteration count up to a
  small constant; its advantage is precisely the absence of inner products
  and synchronization; its risk is that the bounds must be supplied (from a
  few Lanczos/Lanczos-probing steps or problem knowledge) and that CG's
  superlinear convergence (which exploits spectral clustering discovered
  on the fly) is forfeited — Chebyshev is locked to linear convergence at
  the worst-eigenvalue rate. The same "polynomial instead of recurrence"
  idea is the basis-selection layer inside s-step methods (NUM4-D), where
  Newton/Chebyshev bases replace the ill-conditioned monomial basis — the
  "tridiagonal-free" family and the communication-avoiding family are one
  mechanism at two depths.
- **Novelty vs DB:** new (grep-verified). The DB's iteration-count levers are
  all preconditioning (NLA-4) or learned surrogates (F9B); this is the
  orthogonal axis: *delete the per-iteration dependency and the basis*, keep
  the iteration count.
- **Evidence class:** [ACADEMIC, in-paper measured] for Chebyshev-vs-CG
  comparability and the inner-product-free mechanism (Gutknecht–Röllin and
  the standard literature); [MODEL] for the single-core band below.
- **Single-core judgment:** fully pure. Honest structural point: on a single
  core the *classical* motivation (global-reduction latency) is nearly absent —
  a dot product is a cheap cache-resident reduction. What survives on one
  core is (a) the removal of the dot-product **dependency chain** that
  serializes SpMV pipelines (the same mechanism class as the campaign's
  E-law2x dependent-stream finding: independent work streams are what let
  MLP/ILP hide latency), and (b) the O(1) memory footprint (no basis → no
  spill, complementary to NUM4-B). What is *lost* is CG's superlinearity and
  robustness to bad spectral estimates.
- **Honest band (with convergence-risk band):** vs CG at equal tolerance,
  equal preconditioner: iteration count ratio 1.0–1.5× (Chebyshev worse,
  growing with spectral clustering spread); per-iteration time ratio ~0.9–1.0×
  on one core (dot products are cheap; the pipeline benefit is small because
  one core's OoO window already overlaps much of it). Net: **expected
  0.8–1.1× — book 1.0× on one core** unless the workload is memory-bound with
  provably tight spectral bounds, where up to ~1.2× is plausible [MODEL].
  Risk band: with λmax underestimated by >10–20%, Chebyshev diverges or
  stagnates (no self-correction — unlike CG, which is self-scaling); this is
  a hard semantics-preserving-only-if-bounds-verified method. On one core,
  CG + good preconditioner (NLA-4) dominates it in expectation.
- **Cheapest falsifier (½ day, rides NUM4-A's harness):** CG vs Chebyshev
  (bounds from 10 Lanczos iterations, verified a posteriori) on 3 SPD
  matrices, single core, tolerance 1e-8, sink-verified. Kill: Chebyshev
  ≥ 1.2× total time on all matrices (the pipeline/memory benefit is absent
  even in the favorable regime) — expected outcome per the band.

## 4. NUM4-D — s-step (communication-avoiding) Krylov on ONE core: the motivation is a parallel-machine artifact; the honest single-core residue is small, and the stability tax is real [ACADEMIC, in-paper measured (parallel) + MODEL de-rating — the honest-negative centerpiece]

- **Mechanism:** s-step Krylov methods (Carson–Knight–Demmel lineage; Hoemmen's
  thesis; Mohiyuddin et al., "Minimizing communication in sparse matrix
  solvers," SC'09) generate s Krylov basis vectors at once via a matrix-powers
  kernel (MPK) and do one orthogonalization/reduction phase per block:
  asymptotically s× fewer global synchronizations and fewer passes over data.
  Measured on a single *node* (multicore), the SC'09 work reports the MPK
  computing Krylov bases **up to 4.3× faster per iteration than the naive
  SpMV-based recurrence**, with the gain concentrated in matrices whose
  sparsity lets the growing basis stay on-chip. The catch, established across
  a decade of follow-up: fixed-s variants suffer **convergence delay and
  reduced attainable accuracy** (ill-conditioned Krylov bases in the monomial
  basis); the fixes are adaptive s (Carson, "The adaptive s-step CG method,"
  arXiv:1701.03989 — s_k chosen from a residual-gap bound so a user-specified
  accuracy remains attainable), stabilized bases (scaled Newton polynomials
  pushing stable s into the hundreds; "A numerically stable
  communication-avoiding s-step GMRES algorithm," arXiv:2303.08953), residual
  replacement, and — 2024 — a full **backward-stability framework** for s-step
  GMRES isolating exactly how the block orthogonalization choice enters the
  backward error (Carson & Ma, "On the backward stability of s-step GMRES,"
  arXiv:2409.03079).
- **Novelty vs DB:** new (grep-verified: "s-step" zero hits). More important
  is the *de-rating ruling* for this campaign: every one of these papers
  motivates s-step by **inter-node/network communication** or multi-core
  synchronization. On ONE core those costs are ~zero. The honest single-core
  residue is exactly three channels: (1) fewer DRAM passes — but only while
  the s-vector basis stays on-chip, i.e., s·n·8B ≲ L2/L3, which fails at
  campaign-scale n (the same residency arithmetic as NUM4-B); (2) removal of
  the dot-product dependency chain (same channel as NUM4-C — small on one
  core); (3) SpMV operand reuse inside the MPK (the 4.3× regime), which
  requires the matrix's active set to be cache-resident. The SC'09 4.3× is
  a **single-node multicore** number against a naive-SpMV baseline — it does
  not transfer to one core, and even its own authors attribute the gain to
  cache-resident regular-mesh matrices.
- **Evidence class:** [ACADEMIC, in-paper measured] for the parallel/single-
  node results and the stability results (primary abstracts/text fetched this
  session); [MODEL] for the single-core de-rating below — explicitly not
  measured on one core by anyone I could find, which is itself the finding.
- **Single-core judgment:** pure in mechanism; expected value near nil. This
  is the numerical-computing mirror of the campaign's AMU/DiAG audit pattern:
  a real, well-measured technique whose measured win lives on a resource
  (network/synchronization) that the single-core constraint deletes.
- **Honest band (with convergence-risk band):** on one core at campaign-scale
  n: **expected 1.0× (book nothing)**; best case ~1.1–1.3× if s·n·8B fits L3
  and the matrix is regular-mesh [MODEL, narrow]. Risk band: fixed s > ~4–8
  historically costs convergence delay and accuracy; the 2024-stabilized
  variants (adaptive s, Newton bases, residual replacement) restore
  classical-CG-comparable accuracy by construction, at the price of extra
  orthogonalization/monitoring work that eats precisely the margin the
  single-core residue offers. Net risk-adjusted: 1.0×.
- **Cheapest falsifier (1 day):** implement s-step CG (monomial and Newton
  basis, residual replacement) for s ∈ {2,4,8} on the rig, single core, one
  2D-Laplacian (cache-friendly) and one irregular matrix, vs classical CG,
  tolerance 1e-10, sink-verified. Predictions to falsify: (a) ≤ 1.15× on the
  Laplacian at s ≤ 4; (b) no accuracy degradation with residual replacement.
  If (a) fails (≥ 1.3× on the Laplacian), the cache-resident regime is real
  on this core and NUM4-B/D get promoted.

## 5. NUM4-E — Mixed-precision iterative refinement, 2024–26 status: the mature, theorem-backed "measured win where semantics is preserved" — with an explicit, mechanically-understood convergence boundary [ACADEMIC, theorem + in-paper measured]

- **Mechanism:** solve Ax=b by factorizing in low precision (u_f), then
  iterating: residual in high precision (u_r), correction solve with the low-
  precision factors, update in working precision (u). The fixed point carries
  the **working-precision backward error** — semantics preserved by
  construction, with convergence guaranteed while κ(A)·u_f ≲ 1 (Carson–Higham
  analysis lineage). Where plain LU-IR fails (κ near the boundary, indefinite/
  mixed-eigenvalue spectra), **GMRES-IR** (Carson–Higham 2018: solve the
  correction equation by GMRES preconditioned with the low-precision factors)
  extends the convergence region; the 2024–26 state of the art, verified from
  primary sources this session: (1) **five-precision GMRES-IR**
  (Amestoy, Buttari, Higham, L'Excellent, Mary, Vieublé, SIMAX 45(2), 2024 —
  the MUMPS team + Manchester): arbitrary precision assignments
  (bf16/fp16/fp32/fp64/fp128) for factorization, preconditioner application,
  and GMRES internals, with a generalized rounding-error analysis and
  convergence conditions for forward and backward error — fp16/bf16
  factorization becomes usable at higher κ than GMRES-IR3 allowed;
  (2) the field survey (Demmel-class team, "Mixed-precision numerics in
  scientific applications: survey and perspectives," arXiv:2412.19322, J.
  Supercomputing 2026) confirms the measured CPU-side state: **FP32-vs-FP64
  factorization ≈ 50% (1.5×) measured speedup with IR overhead < 10% of
  factorization time**; GMRES-IR "typically requires more LU solves than
  LU-IR and more memory (cast copies)" but "is typically more robust — it
  succeeds in some cases where LU-IR fails"; and on **CPUs, hardware FP16
  support "was still an issue"** — the survey's CPU-relevant ceiling is the
  2× FP32:FP64 throughput ratio, with lower precisions currently a GPU-only
  dividend (their 4×/3× FP16-tensor-core figures are V100 GPU numbers);
  (3) active 2025 extensions: GMRES-IR with **Krylov recycling** (Oktay &
  Carson, arXiv:2201.09827 → published), mixed-precision sketching inside
  GMRES-IR for least squares (SIMAX 2025), and adaptive-precision sparse
  approximate inverse preconditioning for GMRES-IR (Eng. with Computers,
  2025). LAPACK has shipped the mixed-precision `?GESV`-with-IR family since
  3.4/3.10 (dsgesv et al.), so the entry point is a library call, not a
  research prototype.
- **Novelty vs DB:** new (grep-verified: "iterative refinement" zero hits in
  any DB). This is the frontier's cleanest instance of the campaign's core
  question — a measured speedup whose output semantics (backward error) are
  *provably* unchanged, with the failure boundary known analytically rather
  than guessed.
- **Evidence class:** [ACADEMIC, theorem + in-paper measured] — convergence
  theorems (Carson–Higham; five-precision generalization) + measured speedups
  (survey's compiled results); the specific single-core CPU numbers are the
  survey's compiled ~1.5× figure, not our silicon.
- **Single-core judgment:** fully pure — IR is a serial loop around a
  factorization; all cited CPU measurements are 1–2-node CPU systems where
  the factorization dominates and threads are incidental to the ratio. The
  FP16/BF16 upside on CPUs is currently unrealized (survey's explicit gap) —
  with one exception the campaign should note: Apple AMX and Intel AMX
  execute FP16/BF16 matmul on ONE core, so the "tensor-core dividend" is not
  structurally multi-core; it is simply not yet wired into CPU IR libraries
  (no published CPU AMX-IR implementation found — flagged as the open gap).
- **Honest band (with convergence-risk band):** FP64-accuracy solves of
  dense/sparse LU-dominated systems, single core: **1.4–1.8× when
  κ(A) ≲ 10⁸–10⁹ (fp32 factorization)** [ACADEMIC ~1.5× measured + MODEL
  ceiling 2×]; **1.0× and a real stall/divergence risk when κ(A)·u_f ≳ 1**
  (κ ≳ 10⁷–10⁸ for fp32) — the risk is not noise, it is a proven boundary;
  GMRES-IR extends the usable range toward κ ≈ 1/u_f² at the cost of more LU
  solves per refinement step (measured: more solves, more memory, still
  faster than full-precision in the middle of the range, sometimes slower
  than plain high-precision factorization at the boundary — the survey's own
  honest caveat, quoted). Never book a speedup for a system whose κ you have
  not estimated; the cheap κ estimate (from the low-precision factorization
  itself) is part of the method's cost.
- **Cheapest falsifier (½ day):** on the rig, single thread: LAPACK `dgesv`
  vs `dsgesv` (fp32 LU + IR) on random dense systems with κ swept 10³→10¹²,
  n = 4k–16k; sink = backward error ≤ dgesv's within noise. Predictions to
  falsify: ≥ 1.4× for κ ≤ 10⁶; failure/stall appearing as κ → 10⁸–10⁹. Kill
  the entry if dsgesv < 1.2× at κ = 10³ (then this core's FP32 advantage is
  memory-bound away).

## 6. NUM4-F — Krylov recycling as cross-solve work deletion: ~50% fewer matvecs on slowly-changing sequences, now composed with mixed-precision IR [ACADEMIC, in-paper measured] — closes f6a's dropped thread

- **Mechanism:** when a sequence of related systems is solved (Newton–Krylov
  steps, time-stepping, continuation, shifted systems), the Krylov subspace
  built for solve k contains approximate invariant subspaces that remain
  useful for solve k+1. GCRO-DR (Parks–de Sturler–Mackey–Johnson–Feng, SISC
  28(5), 2006) recycles a deflated subspace across solves: measured reduction
  of **up to ~50% in iterations/matvecs** on sequences where both matrix and
  right-hand side change slowly, at the cost of maintaining and re-orthogonalizing
  against the recycled space. The 2024–26 development folds recycling into the
  mixed-precision stack: **GMRES-based IR with recycling** (Oktay & Carson,
  arXiv:2201.09827, 2022; journal 2024-era) recycles the Krylov space used for
  the *correction equations* across refinement steps, and 2025 work adds
  adaptive-precision sparse approximate inverse preconditioning to GMRES-IR
  (Eng. with Computers 2025) — i.e., the field is composing exactly the two
  mechanisms this report separates (NUM4-E × this entry), which is the warning:
  their published end-to-end numbers already include both; do not multiply.
- **Novelty vs DB:** new (grep-verified; f6a explicitly *dropped* Krylov
  recycling for lack of end-to-end evidence — this entry supplies the missing
  SISC-measured baseline plus the 2022–24 composed-with-IR line, closing that
  ledger item). It is work deletion *across* solves — a time axis no other
  entry in the numerical frontier occupies (NLA-4's preconditioner is
  within-solve).
- **Evidence class:** [ACADEMIC, in-paper measured] — SISC-published
  iteration reductions; the ~50% figure is the papers' reported range on
  slowly-changing sequences, not a universal constant; not replicated here.
- **Single-core judgment:** fully pure — recycling is bookkeeping + a
  modified initial space; all mechanisms serial.
- **Honest band (with applicability gate):** applies ONLY when ≥ ~3–5
  structurally-related solves occur (shared matrix or slowly-perturbed
  matrix); expected **1.3–2× on the solve-sequence segment** (iteration
  reductions ~30–50% at modest recycled-space cost) [ACADEMIC range, from
  the cited papers' experiments]; 1.0× for isolated solves (overhead only).
  Risk band: recycled subspaces built from a poor/deteriorating space can
  *slow* later solves (deflation of the wrong subspace); standard practice
  (GCRO-DR's residual-minimization over the recycled space) bounds this, but
  the band carries a "measure per sequence" caveat. Composes with NUM4-E
  inside the Oktay–Carson construction — book jointly from their paper's
  numbers, never as a product of the two bands.
- **Cheapest falsifier (1 day):** on the rig, single core: a Newton–Krylov
  or time-stepping sequence of 10 related systems on one SuiteSparse matrix;
  GMRES vs GCRO-DR (k = 10–20 recycled vectors), tolerance 1e-8, sink-verified.
  Kill: total matvec reduction < 20% across the sequence.

## 7. NUM4-G — Cross-cutting ruling: on one core, every Krylov reformulation acts through exactly three channels — and two of the four assigned subtopics have no channel [MODEL — synthesis onto L7, consistent with NUM1-A/NUM3-E]

- **Mechanism (decomposition):** a Krylov iteration's single-core cost
  decomposes into (1) **SpMV memory traffic** (the dominant term for
  large sparse systems — the campaign's L7 miss-throughput regime), (2) the
  **scalar-product/dependency chain** (two dot products per CG iteration
  serialize the pipeline; a latency term, the L7 latency regime, small on a
  wide OoO core), and (3) **basis storage/orthogonalization traffic** (zero
  for CG/Chebyshev, O(n·m) for GMRES). Mapping the four assigned subtopics:
  restart acts on (3) [real, NUM4-A/B]; Chebyshev acts on (2)+(3) [small on
  one core, NUM4-C]; s-step acts on (2)+(3) with the same residual channels
  [de-rated, NUM4-D]; mixed-precision IR acts on **none of the three** — it
  shrinks the arithmetic precision of the factorization, a fourth channel
  (bit-width of the dominant compute kernel) that only it occupies, which is
  precisely why it is the subtopic with the largest *measured*, lowest-risk
  single-core win. This is the same audit shape as the campaign's AMU and
  Strassen rulings (NUM1-F): a technique is worth its measured win only on
  the resource channel the single-core constraint leaves standing.
- **Evidence class:** [MODEL] — synthesis from the cited measurements; no new
  numbers.
- **Single-core judgment:** is the judgment.
- **Honest band:** predictive, not a speedup: expect future Krylov-adjacent
  proposals to be valuable on one core in proportion to how much of channels
  (1)/(3) they remove or how much they compress channel (4); proposals whose
  win is stated in synchronizations or network bytes book 1.0× here.
- **Cheapest falsifier:** none needed beyond the per-entry falsifiers above;
  the ruling is falsified collectively if NUM4-C/D's falsifiers return
  ≥ 1.3× on the campaign rig.

---

## Dropped / unverifiable claims (stated per rules)

1. **"DSGESV ≈ 1.8× over DGESV single-threaded"** — appeared only in
   search-synthesis text; no primary benchmark located this session.
   **Dropped as a citable number**; NUM4-E books the survey-compiled ~1.5×
   and the 2× theoretical FP32 ceiling instead.
2. **"s-step Gram-matrix conditioning remains stable for s > 50"** — search-
   summary claim, unverifiable and contrary to the primary literature's
   whole thrust (stability bounds s). **Dropped.**
3. **"up to 4.3×" matrix-powers-kernel speedup as a single-core number** —
   the SC'09 source's number is single-node multicore vs naive parallel SpMV;
   recorded with that scope, never booked single-core.
4. **GCRO-DR's exact per-paper matrices/percentages beyond the ~50% class
   figure** — primary PDF not fully parsed this session; the class-range
   statement only is used.
5. **Any absolute single-core timing for adaptive-s-step or five-precision
   GMRES-IR** — none published single-core; ratios and mechanisms only.

## Composition notes (no numbers multiplied across unrelated entries)

- NUM4-A and NUM4-B compete for the SAME knob (m): their bands are not
  additive; the composed policy is "adaptive m constrained to the cache knee,"
  and its band must be measured, not composed.
- NUM4-C and NUM4-D share one mechanism (polynomial/recurrence restructuring
  removing the dependency chain): book the better of the two, never both —
  and both are dominated by NUM4-E's channel on one core.
- NUM4-E and NUM4-F compose *inside* the Oktay–Carson GMRES-IR-with-recycling
  construction; their separate bands must not be multiplied — take the
  composed paper's numbers when booking a combined system.
- NUM4-E composes with NLA-4 (P7-num2) naturally (preconditioned systems,
  lower κ → wider IR convergence region) — a genuine multiplicative
  interaction *on the risk side* (wider usable band), not on speed; flag for
  the portfolio model.
- None of these entries reaches T3; NUM4-E is a library-call swap (T1-cheapest
  class), NUM4-A/F are algorithm-configuration swaps with public code
  (PETSc/Trilinos/GCRO-DR implementations exist).

## TOP-3 (ranked for the 10×-single-core question)

1. **NUM4-E — mixed-precision iterative refinement (FP32-factorize + IR;
   GMRES-IR; five-precision 2024 generalization):** the frontier's cleanest
   "measured win where semantics is preserved" — ~1.5× measured on CPU with
   IR overhead < 10%, a *theorem* that the output keeps working-precision
   backward error, an analytically-known failure boundary (κ·u_f ≳ 1), and a
   half-day falsifier that starts from a LAPACK call. It is also the only
   entry occupying a channel (precision/bit-width) no other campaign lever
   touches — a genuinely new axis for the portfolio, with the CPU-AMX/FP16
   gap flagged as the unexploited upside.
2. **NUM4-A — restart as work deletion with unbounded downside, fixed by
   adaptive restart:** the theory (stagnation exists for every m) converts
   "tune m" from a tuning chore into a risk-management decision, and the
   varying-m strategies deliver it free. Pairs with NUM4-B's uncatalogued
   cache-knee reading of m — one half-day experiment tests both.
3. **NUM4-F — Krylov recycling across solve sequences (~30–50% iteration
   cuts) and its 2022–24 composition with GMRES-IR:** closes f6a's dropped
   thread with SISC-grade evidence, occupies the cross-solve time axis no
   other numerical entry touches, and is the natural second lever inside any
   iterative-solver segment the campaign adopts.

**Frontier summary (one paragraph):** on ONE core, the iterative-method
landscape decomposes cleanly: the two "communication-avoiding" reformulations
the field invested in for parallel machines — Chebyshev/tridiagonal-free
iteration and s-step Krylov — lose their motivating cost on one core and
de-rate to ~1.0× (channels: dependency chain + basis traffic, both small
against SpMV memory traffic; NUM4-G), with real stability taxes that the
2023–24 stabilization literature pays back in extra work. Restart remains the
one structural knob with real single-core leverage — as a memory/cache-residency
trade (NUM4-A/B) whose danger (stagnation for every m) is neutralized by
adaptive restart at zero cost. The measured, semantics-preserving win of
2024–26 is mixed-precision iterative refinement — ~1.5× on CPU factorization-
dominated solves with backward error provably preserved and a known κ-boundary
(NUM4-E) — now being composed with Krylov recycling for sequences of related
systems (NUM4-F, ~30–50% iteration cuts). The open experimental gaps are all
half-to-one-day falsifiers on public code: the m-cache-knee sweep, the single-
core s-step probe, the dsgesv κ-sweep, and the GCRO-DR sequence test.

*No git operations; this file only. Entries STAGED here, not merged into any DB.*
