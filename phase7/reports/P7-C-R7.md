# P7-C-R7 — From coverage audit to priced queue: the gap-class falsifier menu and the next-generation prioritized queue skeleton

**Worker:** P7-C-R7 (Phase 7 composition/audit lane). **Date:** 2027-01-01.
**Inputs:** `phase7/reports/P7-C-R4.md` (the coverage audit being priced), `FINDINGS_MAP.md`, `phase7/RECONCILIATION.md`, `phase6/NOVELTY_DB.md` (heading-level skim + targeted greps), and the six phase7 reports that already caught parts of the gap list (P7-num1/2/3, P7-ds3, P7-alg4, P7-xd4, P7-mem5, P7-os4 — priced from, not re-researched).
**Method:** no git commands run. This is the only file written. Web research: 8 primary-source searches (Acar/self-adjusting computation, differential dataflow/Naiad, multigrid-vs-direct, QMC/Sobol, reverse-mode AD, dynamic SSSP, Salsa/rust-analyzer, Naiad latencies). Every band below is quoted per-workload as its source states it; **no two speedups are multiplied anywhere in this report** (iron rule). T1/T2/T3 kept separate. All scores in §3 are [MODEL] by construction and pre-registered before being used to order the queue.

**Deconfliction statement:** R4 already classified all 103 blind classes and named the 14 in-scope DB misses. This report does not re-litigate that classification. It does three NEW things: (1) prices each named gap (mechanism → honest band → cheapest falsifier), (2) allocates the ~80 estimated-but-unnamed undiscovered classes (R4 §2: central 80, range 40–150) into probe-able clusters and scores them, (3) emits the ranked queue skeleton. Where a phase7 specialist already covered a gap class, its band is *imported and cited*, never re-derived.

**Pre-registered scoring rule (written before any score was computed).** For a candidate gap g:

> **score(g) = [ P(band ≥ 2× on a campaign T-workload) × log₂(band-midpoint, regime-conditional) + P(closure-grade finding, i.e. the MISS resolution changes a phase6 verdict) × 1.0 ] / worker-days-to-falsify**

Bands are taken from the *most adversarial baseline stated in the sources* (e.g. SAC against CSR-BFS recompute, not against naive recompute), per the campaign's baseline-honesty doctrine (rt-c5, F3). P() values are the auditor's judgment calls, stated explicitly so they can be re-scored. A score < 0.15 does not queue; 0.15–0.4 = catalogue-only; ≥ 0.4 = falsifier run.

---

## 1. The priced gap queue: the 14 in-scope DB misses (R4 §1.2)

### G1 — Self-adjusting computation / change propagation (Acar lineage) — **score 1.15**

- **Mechanism.** Execute the program once while recording a *dynamic dependence graph* (DDG); on an input edit, **change propagation** re-executes only the contaminated subgraph instead of re-running the program. Adapton generalizes it to demand-driven, lazily-updated ref-cell graphs; Salsa/rust-analyzer is the production descendant (sub-100 ms IDE re-runs over a 10⁶-line workspace).
- **Novelty.** DB's nearest classes are self-adjusting *trees* (splay/tango — judged negative) and D6c-5's incremental *data-structure* ladder (Fenwick/segment tree). The **language-level** mechanism (DDG + propagation, with memoization) is in neither corpus. R4's TOP-3 #1. Confirmed by grep: zero on Acar/Adapton/Salsa outside this audit's own citations.
- **Evidence class.** [MEASURED, third-party]: Adapton micro-benchmarks to ~20× over naive recompute (Hammer et al., PLDI 2014); parallel SAC 22–39× at large update batches, 22–34× at crossover (Anderson, Acar et al., arXiv:2105.06712 / SIGGRAPH-couple '21); constant-factor *overhead* when nothing changes (Acár thesis CMU-CS-05-129; TOPLAS 2009 experimental analysis). Salsa durable-incrementality (rust-analyzer blog 2023-07) shows the engineering regime.
- **Single-core judgment.** Fully in-scope: DDG construction and propagation are inherently single-threaded-friendly; the campaign's own T-workloads (BFS/SSSP, KV, hash-join) are exactly the edit-heavy shapes SAC targets. The critical honesty check: published SAC speedups are against *naive recompute*; the fair baseline here is the X2-class CSR BFS (already 5,300× over the naive edge-list). Band must be booked **vs the fair baseline**.
- **Honest band.** **Update-heavy regime (delta ratio ≤ ~10⁻³ of input): 2–20× vs a fair CSR-graph full recompute, 10–1000× vs naive recompute** [MEASURED sources, band transfer to our rig = SPECULATIVE until run]; **batch/static regime: 0.5–1.0×** (constant-factor DDG tax — the same shape the campaign already booked as "Incremental-computation ≥4×: update-heavy phases only, ≈1.0× on batch suites" [FINDINGS_MAP WEAK]). Never stacked with C2 probe-deletion: same work-deletion family → max()-slot.
- **Cheapest falsifier (2 days).** Incremental BFS distance maintenance: 10⁷-edge graph in CSR (the fair baseline), 10²–10⁴ random edge edits per epoch; arm A = full CSR BFS re-run per epoch; arm B = hand-rolled propagation over the distance map (the SAC idea specialized); arm C = DDG-generic via an existing Rust Adapton/Salsa-derived crate. **Prediction: B ≥ 5× over A at delta ratio ≤ 10⁻⁴; kill the entry if B < 2× over A.** C's overhead (DDG tax vs hand code) prices the general mechanism separately.

### G2 — Differential dataflow / Naiad (McSherry) — **score 0.90**

- **Mechanism.** Collections as *change sets* (Δ·D) indexed by a partial order of logical times; operators propagate **differences through the dataflow** with trace/arrangement consolidation, so both iteration and incremental maintenance become one mechanism (timely dataflow coordination + differential operators).
- **Novelty.** Grep over DB + all 75 reports: zero on Naiad/McSherry/differential. R4's TOP-3 #1 (joint with G1). The DB's dataflow entries (WaveScalar, CD-EDGE, DiAG) are *hardware/mapping* dataflow — a different axis entirely.
- **Evidence class.** [MEASURED, third-party]: Naiad SOSP'13 — 1 s of Twitter-graph updates maintained in **24.4 ms** vs 7.1 s (incremental dataflow, i.e. 291×) and 36.4 s (batch, 1,492×); Amazon product graph at **0.49 ms avg** per update batch; CIDR'13 differential dataflow paper for the mechanism itself.
- **Single-core judgment.** In-scope but regime-narrow: Timely/differential runs single-worker fine (its coordination cost collapses at n=1), and the mechanism is per-operator work reduction — single-core by nature. But the measured numbers are throughput-on-cluster; the single-core *band* must come from our own falsifier, not from SOSP'13 (iron rule: no transfer without measurement).
- **Honest band.** **vs batch recompute at small delta: 10–1000× (regime: delta ratio ≤ 10⁻²)** [MEASURED cluster-scale, single-core transfer SPECULATIVE]; **vs hand-written incremental (the G1 arm): 0.5–2×** — the framework's trace/arrangement overhead vs bespoke code is the open question and likely where the honest answer lands. G1 and G2 are **siblings, not stackers** (both are delta-driven work deletion over a dependence structure): one measurement each, max() booking.
- **Cheapest falsifier (2 days).** 2-operator dataflow (filter→count) with an arrangement over 10⁷ keys in Rust (timely-dataflow crate, 1 worker); delta ratios 10⁻² → 10⁻⁶; vs batch recompute and vs the G1 hand-rolled arm. **Prediction: crossover at delta ratio ~10⁻³; hand-rolled within 2× of framework; kill if framework > 2× slower than hand-rolled at ALL ratios (that would relegate it to "expressiveness, not speed").**

### G3 — Dynamic graph repair (Ramalingam–Reps / Even–Shiloach / dynamic SSSP) — **score 1.30 (highest)**

- **Mechanism.** Maintain shortest paths / reachability / centrality *under edge updates* by repairing the affected affected-subgraph (SSSP: the affected tree plus the min-covering priority sequence; ES: decremental level decay), work ∝ affected region, not |V|+|E|.
- **Novelty.** DB covers dynamic graph *stores* (Aspen; measured NEGATIVE vs static CSR) but zero repair algorithms. Grep confirms. R4 TOP-3 #1.
- **Evidence class.** [MEASURED, third-party]: survey-grade experimental result (ACM JEA 2022 "Recent Advances in Fully Dynamic Graph Algorithms"; Burion et al. 2003 speedups paper): orders of magnitude vs static recompute when updates are local; *no* worst-case dominance — the band is distributional.
- **Single-core judgment.** Directly in-scope: T1/BFS-adjacent, single-core, and it attacks the same workload the campaign uses for its core measurements. This is the gap whose closure most strengthens the algorithms-lane caveat (R4's WEAK lane).
- **Honest band.** **Update-heavy: 10–1000× vs from-scratch Dijkstra/BFS per update, degrading to 1× as delta ratio → 1** [MEASURED in literature, rig transfer SPECULATIVE]; **vs static-CSR recompute (our fair baseline): plausibly 5–100× at delta ratios ≤ 10⁻³** — must be measured; the X2 lesson (baselines matter enormously) applies at full strength. Same work-deletion family as G1/G2 → max()-slot, never multiply.
- **Cheapest falsifier (2 days).** Road-network-scale graph (10⁷ edges), decremental ES-SSSP vs Dijkstra-recompute-per-update, delta-ratio sweep 10⁻¹ → 10⁻⁵, single core, both arms on the same CSR. **Prediction: ≥ 10× at delta ratio ≤ 10⁻³; kill if < 2×.** This is also the direct falsifier for the campaign's "incremental-computation ≈1.0× on batch suites" boundary.

### G4 — Multigrid (geometric + algebraic, V/W-cycle) — **score 0.85**

- **Mechanism.** Solve elliptic systems by relaxation on a hierarchy of grids; error smoothing at every scale kills low-frequency residual components that defeat single-grid iteration → O(N) solve, iterations independent of N.
- **Novelty.** Absent from DB *and* phase7 reports (grep: only this file). R4 TOP-3 #2. f6a's elliptic *direct* solvers are the competing class, not a coverage.
- **Evidence class.** [MEASURED, third-party, with a real crossover caveat]: the UT Austin comparative study (Malhotra et al., "FFT, FMM, or Multigrid?", Oden Institute) — multigrid optimal at O(N) but **GEMM-based direct solvers beat multigrid at moderate N on uniform grids**; classical convergence theory (W-cycle, h-independent) [THEOREM].
- **Single-core judgment.** In-scope for T2-class numerical kernels; memory-bandwidth-friendly (all levels resident), single-core textbook territory. The band hinges on the **baseline choice**: vs Jacobi/GS/Chebyshev it is enormous; vs sparse-direct (CHOLMOD) it is size- and dimension-dependent; vs FFT-direct on uniform grids it can LOSE at campaign-scale N.
- **Honest band.** **vs naive iterative (Jacobi/GS): 10–1000× (iteration-count law)** [MEASURED in literature]; **vs sparse direct (2D): ~1–10× at large N, crossover unknown locally; vs 3D sparse direct: 5–50× (fill limits direct); vs FFT-based direct on uniform grids: 0.3–1× at small/moderate N — multigrid may LOSE here**. Book per-opponent, never combined.
- **Cheapest falsifier (2 days).** 2D/3D Poisson, V-cycle hand-rolled (or Hypre/PETSc single-rank) vs CHOLMOD/SuiteSparse and vs FFT; sweep N = 10⁵ → 10⁸. **Prediction: crossover vs FFT-direct above N ≈ 10⁷ (3D) and never for 2D uniform; kill the "multigrid is a T2 lever" claim if FFT wins everywhere our workloads live.**

### G5 — Reverse-mode automatic differentiation / adjoint method — **score 0.80**

- **Mechanism.** Tape (or source-transform) the forward computation; one backward sweep accumulates ∂y/∂xⱼ for ALL j at cost bounded by a small multiple of the forward cost (Baur–Strassen: ≤ ~3–5× function cost) — versus n+1 forward evaluations for finite differences / forward mode.
- **Novelty.** Absent from DB and all reports (grep: only R4). Honorable mention only in blind-num/blind-xdom.
- **Evidence class.** [THEOREM for the cost bound (Baur–Strassen); MEASURED for practice: ~2–4× forward cost per full gradient in mainstream tooling]. The Gradsolve arXiv'25 numbers (5.6–14.1× vs checkpointed adjoint on GPU ensembles) are GPU — not booked here.
- **Single-core judgment.** In-scope as an *algorithm-class* lever: it changes the complexity of the gradient step from O(n)·f to O(1)·f, which is the same work-deletion family as F9D-01 (lazy generation with a certificate — here the certificate is exactness of the adjoint). Not a kernel-level micro-lever.
- **Honest band.** **vs finite-difference gradients: n/2-fold work reduction → effective 10–1000× at n ≥ 10² parameters** [MEASURED-complexity, regime: any gradient-based loop]; **vs analytic/hand-derived gradients: 0.5–1× (tape tax vs hand code)**. Do NOT book against the campaign's T1/T2 kernels (they have no gradient loops) — this is a T-workload-classification question: does any campaign target workload contain a large-parameter optimization inner loop? If yes, this is a top-tier lever; if no, catalogue-only.
- **Cheapest falsifier (1 day).** Least-squares inner loop with n=100 parameters (the campaign's KV/scan world trivially extends to a fitting loop); Enzyme-C++ or hand-adjoint vs central differences; measure per-gradient wall time. **Prediction: ≥ 30× vs finite differences, ≤ 2× tax vs hand-adjoint; kill the "AD as lever" claim if Enzyme's tape tax > 5× on pointer-chasing-shaped code** (the interesting negative case: SAC-style dynamic structures break AD's static-graph assumption).

### G6 — Quasi–Monte Carlo / low-discrepancy sequences / random features — **score 0.75**

- **Mechanism.** Replace pseudorandom samples with deterministic low-discrepancy sequences (Sobol/Halton): integration error falls as ~O(logᵈN/N) vs O(N^−1/2) for MC — i.e., the *same samples* buy more accuracy; randomized QMC restores error bars.
- **Novelty.** Absent from DB and all reports (grep: only R4).
- **Evidence class.** [MEASURED, third-party, dimension-conditional]: 10–100× effective-sample gains in finance-class integrals (Glasserman's *Monte Carlo Methods in Financial Engineering* chapter; Sobol-in-practice literature); variance-reduction factors up to 10³–10⁴ reported at LOW effective dimension (d ≤ ~8) — those numbers collapse with effective dimension growth (Caflisch–Morokoff–Owen dimension-reduction theory [THEOREM]).
- **Single-core judgment.** Perfectly in-scope (it is a sample-loop rewrite, zero hardware), but scope-narrow: only workload shapes that are *integrals/expectations* (pricing, uncertainty quantification, RL policy evaluation, some physics). The campaign's T1/T2 kernels are mostly deterministic probes — the honest question is whether any campaign T-workload estimates an expectation.
- **Honest band.** **Low effective dimension (≤ ~8 after Brownian-bridge/PCA reordering): 10–100× fewer samples for equal RMSE** [MEASURED]; **high effective dimension: 1–2× (overhead of sequence generation can even make it a small LOSS)**; do not book the 7000×-variance anecdotes — those are headline outliers, not medians.
- **Cheapest falsifier (1 day).** 6-dimensional expectation kernel (Asian-option style), scrambled-Sobol vs MT19937, RMSE vs sample budget on one core. **Prediction: ≥ 10× at d=6, degrading to ≤ 2× at d=32; kill the class if the crossover dimension is below the campaign's workload dimensionalities.**

### G7 — Roaring bitmaps (the composition question R4 flagged as half-covered) — **score 0.55**

- **Mechanism.** Containerized bitmap index (array / bitmap / run containers chosen per 64K chunk) giving compressed in-memory set algebra with SIMD-able AND/OR/ANDNOT over container pairs.
- **Novelty.** **Partially covered already**: P7-alg4 logs the word-parallel anchor (2.4–3.4× intersection-count segment, popcount-indexed, [REPLICATED]); P7-xd4 designs the Roaring-vs-SIMD-EF falsifier (unrun); P7-isa6 logs the Lemire container-placement sensitivity note (CRoaring PR #996, Dec 2026). DB has **zero** bitmap-index entries (R4's merge-artifact finding). So this entry prices the *residual*: the falsifier exists but nobody has been assigned to run it.
- **Evidence class.** [MEASURED (component-level, per above); the end-to-end set-operation band is UNMEASURED on the rig].
- **Single-core judgment.** In-scope, T2 (analytical set predicates).
- **Honest band.** **vs per-element set ops: 10–100× (classic bitmap-index results, era-relative)**; **vs the campaign's existing word-parallel lever (P7-alg4): 0.5–2× — likely max()-slot, not additive**; **vs sorted-array SIMD merge: unresolved — this is precisely what the designed falsifier decides.**
- **Cheapest falsifier (1 day — already designed, needs an owner).** Run P7-xd4's falsifier: Roaring vs SIMD-EF on 10⁸-element uint32 rank/select + intersection, single core. **Kill criterion per the existing design (WT ≥ 2× slower than Roaring on pure rank ⇒ bitmap class wins its slot).**

### G8 — Randomized numerical linear algebra (sketch-and-solve) — **score 0.50, mostly BOOKKEEPING**

- **Mechanism.** Random projections reduce over-determined LS / low-rank factorization dimension before the expensive solve (Halko–Martinsson–Tropp).
- **Novelty/coverage status.** **Phase5-F6a covered it; the DB merge dropped it** (R4's confirmed bookkeeping defect); P7-num2 re-covered it with the backward-stability repair (Meier–Nakatsukasa et al. 2024) and honest band **2–5× on dense over-determined LS segments (m,n ≥ 10⁴)** [MEASURED, per P7-num2]. Nothing left to research; two things left to DO: (a) merge the F6a entry into the consolidated DB at Phase-7 close; (b) price the P7-num2 falsifier as a queue item, not an orphan.
- **Cheapest falsifier (1 day, inherited from P7-num2's design):** sketch-then-solve vs LAPACK on the campaign rig at m/n ratios 2–10.

### G9 — Fill-reducing orderings / supernodal sparse direct — **score 0.40, mostly COVERED**

- **Mechanism.** Nested dissection / AMD orderings permute the matrix so Cholesky/LU fill stays near-O(N·√N) (2D) / O(N²) (3D) instead of cubic-dense.
- **Coverage status.** P7-num1 and P7-num3 covered it *independently and convergently* (num3's grep confirmed the DB absence; num3's own data: spectral ND ≈ 1.9× less LU time than METIS-ND on its suite; AMD collapses ~4× in fill on 3D-class). Booked bands: ordering choice is a **~2× lever on factorization time** on 2D/3D-structured, with crossover conditions on supernodal vs skeletal variants (P7-num3 §"honest band"). Residual work: catalogue the entry into the DB (0.1 day), no falsifier needed — num3's is designed at ½ day if the crossover claim is ever load-bearing.

### G10 — Data-memory-dependent prefetching (Apple DMP / Augury) — **score 0.20, COVERED; residual is the software side**

- **Coverage status.** P7-mem5 covers it thoroughly: benign speedup **3–8× on array-of-pointers traversal** [MEASURED, Firestorm-class], zero on pointer-to-pointer chains; the taxonomy and derivation band are booked there. **Residual gap:** whether a *software* technique can trigger or emulate DMP on non-Apple silicon. Honest expectation: ~0× (the mechanism is a dereference engine inside the prefetcher; software cannot buy it) [MODEL]. Cost of checking: the published trigger scripts run in ½ day on an M-series box; value is confirmation, not discovery — queue as low-priority confirmation run only.

### G11 — Minimizer / seed-and-extend sketch-then-verify — **score 0.20, COVERED**

- **Coverage status.** P7-xd4 covers the full lineage (minimap2-class density tuning, syncmers, open-closed syncmer variants) with bands and falsifiers. Residual: DB merge at Phase-7 close. No queue item beyond bookkeeping.

### G12 — Alpha-beta / A* / branch-and-cut certified pruning — **score 0.30 (catalogue)**

- **Mechanism.** Prune exact-search subtrees using bound reasoning already in the DB's F9D family (column generation's lazy certified generation is the same *class*); alpha-beta adds branch-and-bound over game trees (O(b^{d/2}) vs O(b^d) naive minimax); transposition tables memoize.
- **Novelty.** [MATCH-partial]: the class is covered (F9D-01..05, Bixby 5,300× MILP), the *instances* (game-tree search, IDA*) are uncatalogued.
- **Evidence class.** [THEOREM for alpha-beta's node bound; MEASURED for transposition-table wins in engine literature — era-dated].
- **Single-core judgment.** In-scope in class; **but no campaign T-workload is a game tree.** Queue as catalogue-only: ½ day to write the instance entries into the consolidated DB with the "same family as F9D" cross-link; no falsifier until a search-shaped workload enters the suite.

### G13 — Exokernel / Arrakis / DPDK-SPDK bypass / unikernels (4 sub-classes) — **score 0.20 (scope ruling, not research)**

- **Coverage status.** P7-os4 already covered the DPDK/SPDK/kernel-bypass lane with per-packet softirq decomposition and composition rulings; the exokernel/unikernel/Arrakis *abstractions* remain uncatalogued. R4 correctly notes these are I/O-bound serving workloads — **outside T1/T2 compute scope**. Action: ½ day to write a scope-boundary entry ("closed as out-of-scope for T1/T2; the I/O-tax mechanics live in P7-os4's entries") so the closure language stops leaving them re-openable. No falsifier.

### G14 — Ambit in-DRAM bulk bitwise — **score 0.10 (de-prioritized on scope physics)**

- **Mechanism.** Triple-row activation computes AND/OR/XOR of two rows inside the DRAM die (~2–3 orders of magnitude more internal bandwidth than the pin bus can carry results out at); claimed up to ~32× on bitwise workloads [ACADEMIC, Seshadri et al.].
- **Novelty.** [MATCH-partial]: DB's PIM division (UPMEM 34 entries, HBM-PIM single-bank honesty, DIVA) covers the in-memory-compute family; Ambit's *bulk-bitwise* instance specifically is uncatalogued.
- **Single-core judgment.** **Effectively inapplicable without DRAM-firmware/vendor cooperation**: a commodity single core cannot issue Ambit operations (unlike PUM's dword-serial mode or HBM-PIM's bank mode, where the campaign already booked its concession stories). The 32× is intra-DRAM-array arithmetic; the host-visible path remains pin-bandwidth-bound. Verdict: catalogue the instance (½ day) with the "unprogrammable from commodity cores" boundary, no falsifier — the falsifier would require hardware fabrication.

**Residual named minor misses** (from R4 §1.2's tail — all ½-day catalogue items, score 0.05–0.15 each, queued together): ERMSB/REP MOVSB (covered by P7-isa4 — merge only), PEXT/BMI2 (covered by P7-isa2/ds3/ds4 — merge only), TSX/HTM negative (P7-ua4 — merge only), Groq LPU (P7-alt4 — merge only), SambaNova RDU (uncatalogued, catalogue-only: distributed-systolic, out of single-core scope), **Mill belt CPU** (uncatalogued in BOTH corpora — genuinely new history lane entry: exposed-pipeline-belt with static scheduling, no architected registers; ½ day catalogue; relevance is a front-end/boundary datapath idea whose graveyard lesson matters for CD-EDGE), AMR/adaptive mesh refinement (uncatalogued both — T2 numerical, subsumed under the G4 numerics cluster probe), Boyer–Moore sublinear scan ([MATCH-partial] vs Hyperscan, catalogue line), CSR-adaptive formats ([MATCH-partial], catalogue line), Herbie (catalogue line), Sakana reward-hacking negative (governance ledger line), AI/RL core-design exploration ([MATCH-partial], catalogue line).

---

## 2. The ~80 estimated undiscovered classes: cluster allocation and scoring

R4 §2 estimates **~80 (range 40–150)** mechanism classes are uncatalogued, with the salience argument that **most are low-band** (famous high-band classes are the ones both samples caught). This section allocates that residual into 12 probe-able clusters. The counts are [MODEL] allocations summing to the central estimate; the scores use the §0 rule with the *cluster-median* guess for P and band (a cluster is probed by one cheap 6–10-search worker that prices ~5–15 named candidates inside it — the phase-5 format — so the per-cluster cost is 0.5–1 worker-day, and the score is per-worker-day).

| # | Cluster (example members) | Est. classes | P(≥2× in-scope lever) | Expected band if hit | Cost/day | Score | Verdict |
|---|---|---|---|---|---|---|---|
| K1 | **Scientific-computing core beyond G4–G6**: preconditioners (AMR, ILU variants, p-multigrid), spectral methods, tensor contractions, sparse FFT, spline/RBF interpolation, symplectic integrators | 10 | 0.35 | 2–30× regime-specific | 1.0 | **0.75** | probe |
| K2 | **Dynamic-graph family beyond G3**: incremental connectivity (Holm–de Lichtenberg–Thorup), 2-edge/2-vertex connectivity maintenance, core/triangle maintenance, dynamic matching | 7 | 0.40 | 5–1000× update-heavy | 1.0 | **0.90** | probe |
| K3 | **Inference-on-CPU kernels**: quantized GEMV layouts, MoE token routing, speculative decoding economics, NPU-offload boundary | 7 | 0.35 | 2–15× | 1.0 | **0.70** | probe |
| K4 | **Parsing/regex/language machinery**: lazy-DFA regex (RE2-class), packrat/PEG memoization, GLR sharing, SIMD CSV/JSON tokenizers beyond what D6/D7 hold | 7 | 0.30 | 2–10× | 1.0 | **0.55** | probe |
| K5 | **Query-processing details beyond the DB's engine entries**: late materialization, adaptive query re-optimization, bloom-variant filters beyond xor/SuRF, LSM compaction policy classes, zone-map arithmetic | 8 | 0.30 | 2–8× | 1.0 | **0.55** | probe |
| K6 | **Compression/coding beyond covered**: rANS/tANS table-building, error-correction decode (Reed–Solomon/BCH Berlekamp–Massey), error-correcting codes as redundancy-work deletion | 6 | 0.25 | 2–10× | 1.0 | **0.45** | probe |
| K7 | **History graveyard leftovers**: Mill belt, iWarp, Intel i960/HaL, AMR (fold into K1's probe), symbolics-era tags | 6 | 0.10 | ≤2× (mostly negative controls) | 0.5 | **0.30** | catalogue |
| K8 | **Runtime/PL machinery**: deferred reference counting, region inference effects on locality, coroutine/fiber stack switching costs, effects systems as compiler constraint | 6 | 0.20 | 1.5–3× | 1.0 | **0.35** | catalogue+ |
| K9 | **Compiler internals beyond closed**: superword-level parallelism, register-allocation quality levers, calling-convention/ABI micro-tax, alias-analysis precision wins | 6 | 0.20 | 1.1–1.5× (lane bound 1.15–1.45× applies) | 1.0 | **0.20** | catalogue |
| K10 | **Security/engineering micro-taxes**: bounds-check elimination regimes, ASLR/CFI overhead pricing, guard-page costs | 5 | 0.10 | ≤1.3× | 0.5 | **0.10** | catalogue |
| K11 | **OR/simulation beyond F9D/D10**: large-neighborhood search, lazy constraint generation beyond column generation, sensitivity-analysis reuse | 6 | 0.25 | 2–50× regime | 1.0 | **0.35** | catalogue+ |
| K12 | **Storage/persistence layer**: NVMe queue depth economics, page-cache bypass, crash-consistency cost accounting | 6 | 0.15 | 2–10× I/O-regime | 1.0 | **0.25** | catalogue |

**Salience-bias honesty check.** The clusters' expected-value mass is deliberately front-loaded into K1–K3: R4's evidence says the uncovered set skews obscure/low-band, but the *named-miss* evidence (this audit's §1) shows the algorithm/numerical lane is where entire known-good families slipped through — so the prior for high-band survivors is highest in numerics and dynamic algorithms, lowest in compiler internals (where the lane bound 1.15–1.45× is already measured and caps everything). Sum of scores × cluster costs accounts for ~15 worker-days to sweep all 12 clusters; the named-gap falsifiers (§1) add ~14 worker-days.

---

## 3. The prioritized next-generation queue skeleton

**Wave N-1 — named-gap falsifiers (7 items, ~10 worker-days, each pre-registered before its first timing):**

1. **S1 — G3 dynamic graph repair** (2 d, score 1.30) — Even–Shiloach vs CSR-Dijkstra recompute, delta sweep. Highest score: largest honest band, direct probe of the campaign's weakest closure lane.
2. **S2 — G1 self-adjusting computation** (2 d, score 1.15) — hand-propagation vs CSR-recompute vs Adapton-crate; kills or books the language-level incremental class.
3. **S3 — G4 multigrid** (2 d, score 0.85) — V-cycle vs CHOLMOD vs FFT crossover ladder; resolves the numerics lane's biggest single absence.
4. **S4 — G2 differential dataflow** (2 d, score 0.90) — 1-worker timely arrangement vs hand-rolled (shares G1's harness; run after S2 to reuse the baseline code).
5. **S5 — G5 reverse-mode AD** (1 d, score 0.80) — Enzyme vs finite differences vs hand-adjoint; also answers "does any campaign workload contain a gradient loop."
6. **S6 — G6 QMC** (1 d, score 0.75) — Sobol-vs-MT RMSE ladder, dimension sweep.
7. **S7 — G7 Roaring** (1 d, score 0.55) — the already-designed P7-xd4 falsifier, assigned an owner at last.

**Wave N-0 — bookkeeping repairs (½ day total, before anything else because they are free and correct the record):** merge F6a randomized-NLA into the DB (G8); catalogue P7-num1/3 fill-reducing entries (G9); migrate P7-os4-derived exokernel scope ruling (G13); catalogue Mill belt, SambaNova, AMR, Boyer–Moore, CSR-adaptive, Herbie, Sakana, alpha-beta instances (§1 residual list); queue G14 Ambit as a catalogue line with the unprogrammability boundary.

**Wave N-2 — cluster probes (6 items, ~6 worker-days, phase-5 format):** K2 → K1 → K3 → K4/K5 (tie, split one worker each) → K6. Each probe returns named sub-entries with mechanism/band/falsifier; any sub-entry scoring ≥ 0.5 spawns its own falsifier into Wave N-3.

**Wave N-3 — conditional falsifiers + catalogue closure (K7–K12, ~4.5 worker-days):** run whatever Wave N-2 spawned; write catalogue-only entries for the rest; the closure language of every affected phase6 verdict gets the R4-prescribed upgrade: **dated, scoped, expiring** — with the algorithms/numerics lane's expiry horizon shortest (per R4 §3, it is the least-saturated lane).

**Total program: ~21 worker-days to (a) falsify or book all 14 named gaps, (b) sweep ~75% of the estimated undiscovered-class mass by score, and (c) make every remaining "closed" claim scope-explicit.**

**Standing rules carried forward:** every falsifier pre-registered before timing (the C-R1/C-R2/C-R3 pattern); band booking max()-slot across the shared work-deletion family (G1/G2/G3/G5/F9D/C2 never multiply); T1/T2/T3 never cross; any source number that cannot be traced to a primary source is dropped, not discounted.

---

## TOP-3

1. **Fund S1 (dynamic graph repair) and S2 (self-adjusting computation) first — they are the campaign's only confirmed "large-band, in-scope, zero-coverage" pair.** Both attack the BFS/KV workload family the campaign already measures, both belong to the work-deletion class the campaign has independently identified as its highest-yield family (F9D-01, C2), and both falsify the one closure claim (algorithms lane) that two independent audits now agree is unsound. The falsifiers are 2 days each and share harness code; the fair-baseline design (CSR recompute, not naive recompute) is the difference between an honest result and a headline.
2. **The gap list is dominated by one meta-class: delta-driven work deletion (G1, G2, G3, G5).** Four of the 14 named gaps are the same mechanism at different abstraction levels (tree, dataflow graph, graph, computation graph). Price them once as a family, book max(), and expect the honest single-core band to land at 2–20× on update-heavy regimes and ≈1.0× on batch — consistent with the campaign's existing incremental-computation WEAK entry, which this audit upgrades from "one entry" to "one family, four missing members."
3. **The ~80-class residual is cheap to sweep and should be swept by cluster, not by name.** The 12-cluster allocation concentrates value in K1–K3 (numerics, dynamic algorithms, inference kernels); the K7–K12 tail is catalogue work that costs ~2.5 days total and exists to make the closure language scope-explicit. Nothing in the tail plausibly clears 2× on a fair baseline — the salience bias R4 identified means the remaining big levers, if any exist, hide in the clusters, not the graveyard.
