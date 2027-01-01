# f9b — CROSS-DISCIPLINARY DISCOVERY: RL/robotics learned dynamics models as computation elimination

**Worker:** f9b (Phase 6, cross-domain lane). **Inputs read:** `FINDINGS_MAP.md`, `AGENTS.md`, `phase5/NOVELTY_DB.md` (f2a/f5a/f6a/f7a sections), phase4 DB via the map.
**Scope assigned:** RL/robotics — learned dynamics-model stepping replacing simulation iterations, with **measured** evidence.
**Dedup check:** nothing in phase4/NOVELTY_DB.md or phase5/NOVELTY_DB.md catalogues the amortization class (the "learned-lookup footprint channel" in FINDINGS_MAP §2 is a data-structure index, not a dynamics-model amortizer; the "solver-swap" species is absent). All entries below are **staged here, not merged**.

---

## The mechanism class being imported

The campaign's strongest measured levers are representation switches (edge-list→CSR ≈5,300×) and layout/batch composition. RL/robotics contributes a **third species the DB does not have**: *iteration-count elimination by amortization* — a learned model predicts in one forward pass what an iterative numerical method would compute over K iterations, at K·(cost per iteration) : (cost of one forward pass). This is distinct from constant-factor levers because the gain scales with the *iteration count of the replaced solver*, which grows with problem stiffness/accuracy demand — the same exponent-flipping property the F6a workers noted for near-linear Laplacian solvers, but arriving from the RL/control literature with its own measured numbers.

---

## N1 — Learned simulators replace iterative physics stepping [MEASURED]

- **Mechanism.** A graph-network simulator learns the per-step state transition from solver-produced trajectories, then rolls forward autoregressively. The replaced computation is the sparse iterative solve (position/pressure updates) the classical simulator performs every step.
- **Why missed.** The compendium catalogues FMM/spectral solver swaps (algebraic complexity reduction) but never *learned* transition kernels — the mechanism is not "a faster solver," it is "solver skipped entirely, replaced by trained inference."
- **Evidence.** Sanchez-Gonzalez et al., ICML 2020 ("Learning to Simulate Complex Physics with Graph Networks"): measured **4×–22× vs the ground-truth CFD solvers on the same CPU hardware**, with roll-out fidelity retained. FNO lineage (Li et al., ICLR 2021): 256×256 Navier–Stokes inference in **0.005 s vs 2.2 s pseudo-spectral (~440×)** — but the honest de-rating arrives from arXiv:2508.11119 ("Are Fourier Neural Operators Really Faster for Time-Domain Wave Propagation?", 2025): against a *well-optimized* finite-difference solver on identical hardware, FNOs can be **slower** — the win evaporates outside multi-query/parametric regimes.
- **Single-core compliance:** fully — inference is one thread; no extra processor anywhere.
- **Gain estimate:** 4–22× on the replaced segment, only in the **multi-query / repeated-simulation** regime where training cost amortizes. T1 (per-workload), T3 no.
- **Cheapest falsifier (≈1 day):** take the campaign's own E2d kernel with a physics-flavored inner loop (or a small 2D diffusion stepper); train the GNS surrogate on 20 solver trajectories; measure single-thread CPU forward-pass vs solver at matched tolerance. Kill if <2× or if accuracy-tolerance scaling forces a solver fallback in the hot path.

## N2 — PINN-MPC: learned prediction on the control critical path [MEASURED]

- **Mechanism.** Physics-informed networks replace the numerical integration step inside nonlinear-MPC's prediction loop, so each controller tick is a forward pass instead of an adaptive-step ODE solve.
- **Evidence.** arXiv:2502.01916 (articulated soft robots): prediction **up to 466× faster** than the physics-driven model with slight accuracy loss; a separate IK surrogate measured **4.2× over the analytical solver** at 0.41° mean joint error. TD-MPC2 (Hansen et al., TMLR 2024) supplies the planning-side number: learned latent dynamics let MPPI planning run with **up to 50% fewer iterations at inference with no performance drop** — a directly measured *iteration-halving* on the decision loop.
- **Why missed:** the DB has no control/decision-loop section at all; "planning as elimination" never entered the catalogue.
- **Single-core compliance:** yes; these results are single-thread control-loop measurements by construction (real-time robot control budgets).
- **Gain estimate:** 10–500× on the *control-loop segment only*; negligible for T1/T2 batch kernels unless the suite contains a decision loop. Portfolio impact: small but it defines a new, cheap lever class (N3).

## N3 — Amortized-iteration elimination as a general single-core law [ACADEMIC → SPECULATIVE]

- **Mechanism.** Any hot loop of the form "iterate a numerical fixed point / rejection sample / Krylov solve to tolerance ε" can be amortized into one forward pass *plus a residual solver for the tail*. The learned predictor supplies a warm start; the measured rule in the literature is that the tail shrinks super-linearly with predictor error, so the composition is: forward pass (constant cost) + 1–2 tail iterations instead of K.
- **Why it matters to the campaign's laws:** this is a *K-elimination* lever, so it composes with the batch/layout levers multiplicatively under the saturation law only where the eliminated iterations were the latency bottleneck — i.e., exactly the segment where batch decoupling measured 14.8× at DRAM. Prediction: largest measured gains will appear on iterative-solver kernels, near zero on the campaign's pointer-chasing kernels. That asymmetry is itself a falsifiable composition prediction.
- **Cheapest falsifier (≈half a day):** conjugate-gradient on the campaign's Laplacian-class workload with a learned preconditioner/warm-start; kill if tail iterations don't drop ≥2×.
- **Label discipline:** [ACADEMIC] for the class evidence above, [SPECULATIVE] for its transfer to T2 suite kernels on CPU — no one has measured it there.

---

## What gets dropped (unverifiable threads)

- "Learned world models eliminate environment compute for training" (Dreamer/MBPO 25× sample-efficiency): real, but the 25× is *sample* efficiency measured on GPU training rigs, not single-core CPU runtime — recorded here only as the origin of N1/N2, not staged as a CPU technique.
- Neural-operators-as-general-replacement: flagged dead by arXiv:2508.11119 for time-domain work on matched hardware; only the multi-query regime survives.

## Top-3 for the synthesizer

1. **N1 (learned simulators, 4–22× CPU-measured)** — the iteration-elimination species, with an honest negative result attached; T1-only, one-day falsifier.
2. **N3 (amortization law)** — new species for the DB; interacts with the saturation law exactly as solver swaps do; SPECULATIVE on CPU until the CG warm-start falsifier runs.
3. **N2 (TD-MPC2 iteration halving + PINN-MPC 466×)** — the measured control-loop numbers; prices a segment the compendium never had.

## Search log

1. Sanchez-Gonzalez GNS speedup vs CFD (4–22×, ICML 2020)
2. PINN surrogate MPC speedups (466× prediction, 4.2× IK)
3. TD-MPC2 planning overhead (10–50 ms, 50% iteration reduction)
4. FNO vs FEM/FD same-hardware honest comparison (arXiv:2508.11119)
5. Rate-limited retries (429) absorbed with waits — searches 5–6 of the planned 8 dropped rather than half-claimed.
