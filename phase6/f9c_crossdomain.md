# F9c — Cross-Disciplinary Discovery: Sequential Monte Carlo / Particle Filters Replacing Exact Inference Loops

**Worker:** W2-F9c (Phase 6, cross-domain assignment).
**Inputs read first (per rules):** `FINDINGS_MAP.md`, `phase5/NOVELTY_DB.md` (full dedup grep), `phase4/NOVELTY_DB.md`.
**Output:** this file only. No git.
**Method:** 8 web searches (log at §8); both-direction citation chase on the strongest threads; unverifiable threads dropped (§7).

## 0. Dedup check — the lane is unscouted

Grep across `phase4/NOVELTY_DB.md` + `phase5/NOVELTY_DB.md` (2,423 lines) for
`monte carlo|particle|SMC|inference|MCMC|sampling|probabilistic|Bayes|belief`:
the only hits are (a) a passing mention that SuperCoder's LLM proposal replaces
STOKE's *MCMC search* (f-LLM entry — compiler search, not inference), (b) the
word "sampling" in FINUFFT/RSVDPACK contexts, (c) SMC = "self-modifying code"
in the E2K hardware-DBT checklist (different expansion). Sketching (generic),
ZDD enumeration, zone maps, and learned lookup are catalogued; **sequential
Monte Carlo as an inference mechanism is absent from every catalogue.** The
nearest catalogued class is D5's ZDD/frontier *exact* enumeration — SMC is its
approximate sibling and never entered. Everything below is new relative to the DB.

## 1. Headline: the direction of the win is conditional — and that is the discovery

The naive version of this assignment ("replace exact inference loops with
particle filters for speed") is **measurably false at small state dimension**:

- Comparative study of bioprocess monitoring: EKF 4 hours, UKF 19 minutes,
  EnKF 5 hours, **PF 50 hours** on the same problem — the particle filter is
  ~150× slower than the UKF it "replaces" [MEASURED, ScienceDirect chapter,
  "Comparison of Particle Filter and Extended Kalman Filter Algorithms for
  Monitoring of Bioprocesses"]. A second study: 5,000 particles ≈ 2.5 min CPU
  per batch [MEASURED, same source class].

So the honest discovery is a **scope law, not a speedup**:

> **SMC-scope law:** particle filters/SMC pay off on a single core exactly when
> the exact inference loop is *itself super-linear or intractable* — O(S²)
> joint updates, exponential hypothesis enumeration, exponential junction
> trees — or when the posterior is multimodal/non-Gaussian so the exact loop
> computes the wrong thing. At small state dimension with a decent deterministic
> approximation available (UKF-class), SMC is a 10–150× *slowdown*.

This makes SMC a **complexity-reduction class**, the same species as F6a's N1–N3
(CMG/LAMG, NUFFT, HIF — "change the exponent, not the constant"), which the
DB's cross-cutting note already flags as the *untested* species. Four entries
below; three are mechanisms, one is the scope/negative entry.

## 2. DISCOVERY F9-06.1 — Rao-Blackwellized particle filters as a complexity-class replacement for the exact joint-inference loop (FastSLAM lineage)

**Label:** [MEASURED, in-paper CPU tables, pre-GPU era].

- **Mechanism.** The exact loop (EKF-SLAM) maintains a single joint Gaussian
  over robot pose + all landmarks and pays **O(M²) per update** in the
  covariance, O(M³) on relinearization. The RBPF replacement (Montemerlo &
  Thrun, *FastSLAM: A Factored Solution to the SLAM Problem*, AAAI/UAI 2002;
  FastSLAM 2.0 IJCAI 2003; IJRR 2007 journal version) factors the posterior via
  conditional independence of landmarks given the path, **marginalizes the
  continuous part analytically** (one small EKF per landmark per particle) and
  **samples only the discrete path part** — with tree-structured landmark
  storage the per-step cost drops to **O(M log M)** per particle. The general
  transform is the Rao-Blackwell principle: *integrate out analytically every
  subspace with tractable conditional structure; spend particles only on the
  residual.* Rao-Blackwellization sharply reduces estimator variance, so it
  also needs **fewer particles** than a plain PF at equal accuracy (Khan,
  Balch, Dellaert, *A Rao-Blackwellized Particle Filter for EigenTracking*,
  CVPR 2004 — same reduction applied to vision tracking).
- **Why missed.** SLAM/robotics inference literature never entered the
  campaign's citation graph; phase 4's D6 covers FMM (interaction kernels) and
  graph processing, and phase 5's f6a covered numerical solvers — but state-space
  *inference* structure sat between divisions. Also, the mechanism's name
  ("particle filter") hides that its payoff here is a **complexity-class
  reduction of an exact loop**, which reads like the wrong direction given the
  PF-is-slow folklore.
- **Strongest evidence.** FastSLAM IJRR 2007 / IJCAI 2003 papers carry CPU-era
  runtime tables; the complexity claim O(M²)→O(M log M) is benchmarked against
  EKF-SLAM, and the practical consequence is qualitative: EKF-SLAM saturates
  around 10²–10³ landmarks, FastSLAM runs at 10⁵ — the win is "feasible vs not"
  at the top end and ~10–100× wall-clock in the regime where both run.
  Complexity arithmetic at M = 10⁴, log₂ M ≈ 13, ratio ≈ 10⁴/13 ≈ **770×
  asymptotic**; treat the honest in-regime estimate as **10–100×** [MEASURED
  complexity, in-paper measured runtimes].
- **Single-core compliance.** Perfect: published experiments are CPU-era,
  serial, and the RB transform *removes* work rather than parallelizing it.
- **Gain estimate (T-classing).** **T1** on any workload with an exact joint
  Gaussian/joint-state loop (tracking, sensor fusion, factor-graph-style state
  estimation): 10–100× where M ≥ 10³. **T2**: near-zero on the campaign's
  hash-join/traversal/enumeration suite unless a census finds an inference
  loop — this is the same "census question" F6a posed for Laplacian structure.
  **T3**: no (source-level algorithm swap).
- **Cheapest falsifier (≈1 day).** Implement EKF-SLAM vs FastSLAM-1.0 on a
  synthetic 10³–10⁴-landmark problem, single thread, EV-1 paired A/B + Welch,
  fixed seeds, error matched on endpoint RMSE. Kill criterion: <10× at M = 10³
  or the RBPF's degeneracy (particle deprivation) dominating at realistic
  particle counts.

## 3. DISCOVERY F9-06.2 — Sampling replaces exponential hypothesis enumeration: Monte Carlo data association vs Multiple Hypothesis Tracking

**Label:** [MEASURED, in-paper; IEEE TAC 2009].

- **Mechanism.** MHT's exact data-association loop enumerates association
  hypotheses whose count **grows exponentially** with targets × observations ×
  time; practical MHT survives only with aggressive pruning (N-scan-back,
  M-best), which is itself an accuracy-compromising approximation. Oh, Russell
  & Sastry, *Markov Chain Monte Carlo Data Association for Multi-Target
  Tracking*, IEEE Transactions on Automatic Control 54(3), March 2009
  (Berkeley ERL tech report 2005): MCMCDA approximates the posterior over
  associations by **sampling the exponentially large association space in
  polynomial time**, and the paper measures accuracy competitive with or
  better than pruned MHT at a fraction of the enumeration cost, scaling to
  scenarios where exact enumeration is infeasible. Same mechanism family as
  FastSLAM (sample the discrete association structure, track each hypothesis
  cheaply) — this is the pattern's second independent instantiation.
- **Why missed.** Exactly the FastSLAM reason: multi-target tracking is not in
  any phase's division scope, and "MCMC" reads as statistics, not as an
  algorithmic-replacement lever. The DB's D5 ZDD entry prices *exact*
  enumeration; the complementary "when enumeration blows up, sample it"
  decision rule was never written down.
- **Strongest evidence.** IEEE TAC 2009 (peer-reviewed, measured on synthetic +
  real multi-target data) — the field's standard citation for the replacement;
  corroborated by the MHT-revisiting literature (Kim et al., ICCV 2015) which
  confirms unpruned MHT is "computationally intractable due to exponential
  growth of the hypothesis space" [ACADEMIC].
- **Single-core compliance.** Fully: MCMCDA is a serial sampler; no
  parallelism needed for the win (the paper's results are single-workstation
  era).
- **Gain estimate.** Exponential→polynomial: at 10 targets × 10 observations
  over 100 frames the hypothesis space is ~10^{100+}; the honest gain vs
  *pruned* MHT (the fair baseline) is the **10–1000× band, growing with scene
  complexity** [MEASURED in-paper vs pruned MHT; the vs-exact number is
  "exact never finishes"]. **T1** (tracking/association workloads); **T2**
  census-dependent; **T3** no.
- **Cheapest falsifier (≈2 days).** Pruned-MHT (N-scan-back, standard
  parameters) vs a seeded MCMCDA on 10-target synthetic data, single thread;
  kill if MCMCDA needs more wall-clock than pruned MHT at equal
  association-accuracy — the known failure mode is MCMC burn-in dominating on
  short frames.

## 4. DISCOVERY F9-06.3 — SMC samplers as the approximate fallback for exact graphical-model inference (junction-tree / evidence-counting class)

**Label:** [ACADEMIC — accuracy-side evidence strong, pure speed-vs-exact
numbers regime-limited; staged as class-entry with falsifier].

- **Mechanism.** Exact inference on a discrete graphical model costs
  O(N·2^{treewidth}) via junction trees and is only exactly feasible on
  near-tree graphs. Naesseth, Lindsten & Schön, *Sequential Monte Carlo for
  Graphical Models*, NeurIPS 2014: an SMC sampler with adaptive deterministic
  approximations (belief-propagation-informed proposals) **dominates loopy BP
  and mean-field in accuracy at comparable cost** and gives unbiased-ish
  evidence estimates where exact methods cannot run at all. The family
  extends to evidence counting / partition-function estimation in discrete
  models (PMCMC kernels "almost as efficient as exact simulation" with
  moderate particle counts — Naesseth et al. NeurIPS 2014 + JMLR-lineage
  follow-ups). For the DB's framing: **this is the approximate sibling of D5's
  ZDD enumeration** — a decision rule the catalogue lacks: *run the exact
  structure (ZDD/junction tree) when it fits; when the structure blows up,
  sample the same sequential decomposition with SMC instead of approximating
  blindly.*
- **Why missed.** The campaign catalogued exact enumeration (ZDD) and generic
  "sketching", and f6a priced the numerical-solver siblings (CMG/LAMG, HIF) —
  but graphical-model inference is its own literature island, and its SMC
  papers frame themselves as statistics, not as algorithm-replacement levers.
- **Strongest evidence.** NeurIPS 2014 (peer-reviewed; comparisons vs
  deterministic approximations, not vs exact — the vs-exact claim is
  structurally "exact can't run", which is why the label is ACADEMIC rather
  than MEASURED-speedup). Secondary: Naesseth et al., *Elements of Sequential
  Monte Carlo* (Foundations & Trends in ML, 2019) consolidates the class.
- **Single-core compliance.** Fully: SMC samplers are serial algorithms; all
  NeurIPS'14 experiments are workstation-era.
- **Gain estimate.** Not a constant-factor claim: the class converts
  "intractable" into "runs in minutes" — vs *feasible* exact runs the honest
  band is **1–10× at matched accuracy on loose tree structures, ∞-band where
  exact exceeds memory** [ACADEMIC].
- **Cheapest falsifier (≈1 day).** Take a 50–100-node loopy model with
  treewidth ≥ 15: exact via junction tree (will blow memory) vs SMC sampler
  at fixed particle budget; verify against a Gibbs gold standard. Kill
  criterion: SMC's evidence-log-variance unusable at any budget ≤ 10⁵
  particles.
- **⚠ Campaign-verification boundary (honest flag).** The campaign's sink
  discipline is byte-identical output (D8). SMC output is stochastic — it
  enters the portfolio **only** (a) with a fixed-seed RNG (bit-reproducible)
  and (b) on workloads whose spec carries an *error tolerance*, not an exact
  answer. That is a real admission gate, not a footnote: it excludes SMC from
  the T2 suite's verification loop unless the suite defines tolerance-based
  sinks.

## 5. DISCOVERY F9-06.4 (negative/scope entry) + two single-core implementation findings

### 5.1 The PF-vs-UKF scope entry (do not compose)

**Label:** [MEASURED]. As §1: PF is 10–150× slower than UKF at small state
dimension; EnKF/EKF comparisons same direction. DB entry should read:
*"Particle filter as replacement for UKF/EKF-class exact-or-deterministic
loops: negative entry; SMC pays only under the SMC-scope law (§1)."* This is
the de-rating entry that stops a future worker from booking a false positive.

### 5.2 Particle-filter kernels are the campaign's measured laws in miniature (implementation-side, composition notes)

**Labels:** mixed — SoA numbers [MEASURED, blog-grade]; resampling
complexity [ACADEMIC/MEASURED]; the ρ-cycle linkage is my own
[SPECULATIVE→testable].

- **Particle propagation is the batch/layout-friendly shape.** Particles are
  independent → the propagate/weight loop is SoA-arrayable, branchless-able,
  batch-prefetchable: it sits squarely inside the measured
  layout-unlocks-SIMD (1.45× interaction) and batch-decoupling regimes. A
  memory-optimization writeup reports **up to 3.2× throughput from AoS→SoA on
  particle-update kernels** [MEASURED, blog-grade, treat ±2×], consistent with
  the campaign's own SoA verdicts. So *where* SMC wins, the campaign's D7 laws
  apply on top multiplicatively-ish — the technique and the portfolio laws
  compose rather than compete.
- **Resampling is the bottleneck and it is a scatter.** Systematic resampling
  is O(N) (Douc & Cappé, 2005, "Comparison of resampling schemes") but is a
  random-gather over particle storage; the parallel-resampling literature
  (Murray et al., arXiv:1301.4019, "Parallel resampling in the particle
  filter") exists precisely because resampling dominates runtime at large N.
  Two campaign-grade hooks: (a) resampling is a *reorder-the-heap* problem —
  PreFix-class layout and Exgen-class allocator findings (F2-05.1/05.2)
  plausibly compose here; (b) **the ρ-cycle trap (D7) applies to resampling
  benchmarks unmodified**: particle-index → particle-slot access is a
  random-mapping pointer chase, and PF papers benchmark resampling with plain
  random index streams, i.e., with permutation streams that self-cache after
  ~√N hops. **Published PF resampling latencies are therefore candidates for
  the same ~50× under-statement the campaign found in pointer-chase
  literature** [SPECULATIVE as a claim about published numbers; the trap
  itself is campaign-MEASURED]. Cheapest check (≈2 h): re-benchmark a
  systematic-resampling kernel with Fisher–Yates vs Sattolo index streams on
  the M-series rig.
- **Adaptive/anytime particle counts.** ESS-triggered resampling and adaptive
  particle allocation give SMC a continuous accuracy↔time knob no exact loop
  has — relevant only under the §4 tolerance-gate admission rule.

## 6. Integration with the composition laws

- **Species:** F9-06.1/06.2/06.3 are complexity-reduction (exponent-changing),
  so the saturation-cancellation law (D7) does **not** cap them — same carve-out
  the DB already grants D5 ZDD enumeration and F6a's N1–N3. Their
  *constant-factor residue* (the sampling loop itself) then falls under the
  normal laws, where §5.2's layout/batch hooks apply.
- **Boundary flags.** F9-06.1 (RBPF) vs f6a's N1 (CMG/LAMG): both are
  "marginalize/analytics replace the expensive exact loop" — RBPF is the
  *sequential/state-space* instance, CMG/LAMG the *static-solver* instance;
  different mechanisms (importance sampling vs combinatorial preconditioning),
  no double-count. F9-06.4-negative is a hard stop entry, not a technique.
- **Honest portfolio weight:** this lane moves **T1 workloads with
  inference/enumeration/association structure** and moves the T2 suite ≈ 0%
  unless the workload census finds such loops (a census question worth one line
  in E3.0). It is a genuine discovery lane, not a headline multiplier.

## 7. Dropped threads (unverifiable / out of scope)

- **SMC steering of LLM decoding (Lew et al. lineage)** — mechanism real, but
  no single-core runtime speedup claims found within search budget; not a perf
  lever. **[DROPPED]**
- **"3–87× Anglican speedups"** — benchmark-design-dependent (the source
  itself flags they exploit Anglican's features); no exact-inference baseline.
  **[DROPPED]**
- **Probabilistic C >100× vs Anglican** — measures compiled-vs-interpreted
  PPL *engines* (the campaign's language-floor lane, F2c-adjacent), not
  SMC-vs-exact. Recorded as context only.
- **TSP SMC hybrids** — the comparison base was branch-and-bound *without*
  SMC preprocessing; evidence quality too low to price a vs-exact number.
  **[DROPPED]**
- **Bernoulli filters / jump-Markov PF variants** — variants of 06.1's RB
  principle without independent end-to-end evidence found. **[DROPPED]**

## 8. Search log (8 queries)

1. particle filter vs Kalman filter cost benchmark CPU → §1 scope finding (bioprocess table)
2. Rao-Blackwellized PF / FastSLAM vs EKF-SLAM complexity → §2
3. SMC probabilistic programming Gen/Anglican runtimes → §7 (dropped threads)
4. SMC discrete graphical models counting/MAP vs exact → §4 (Naesseth NeurIPS'14)
5. SIMD/single-core resampling O(N) → §5.2
6. FastSLAM 2.0 runtime/landmark structure → §2 corroboration
7. PF replacing enumeration/Viterbi in embedded tracking → weak; folded into §4/§7
8. Monte Carlo data association vs MHT exponential enumeration → §3 (Oh/Russell/Sastry TAC'09)

(One rate-limit retry wave absorbed between queries; two additional planned
queries — RB variance reduction detail, TSP hybrid detail — were covered by
queries 6 and 8 results respectively.)

## 9. Staged NOVELTY_DB entries (do not merge from this file)

| # | Entry | Tier | Label | One-line |
|---|---|---|---|---|
| N1 | RBPF as complexity-class replacement for exact joint-inference loops (FastSLAM lineage; Rao-Blackwell as a general transform) | T1 | MEASURED (in-paper CPU) | O(M²)→O(M log M) per step; 10–100× in-regime, feasibility-class beyond; falsify vs EKF-SLAM at 10³ landmarks, 1 day |
| N2 | Sampling replaces exponential association enumeration (MCMCDA vs MHT, Oh/Russell/Sastry IEEE TAC 2009) | T1 | MEASURED (in-paper) | exponential hypothesis enumeration → polynomial sampling; 10–1000× vs pruned MHT; 2-day falsifier |
| N3 | SMC-sampler fallback rule for intractable exact graphical-model inference (Naesseth NeurIPS'14) — approximate sibling of D5 ZDD | T1 | ACADEMIC | converts "exact can't run" → runs; ⚠ tolerance-gate admission rule vs D8 byte-identical sinks |
| N4 | SMC-scope negative entry: PF is 10–150× slower than UKF at small state dimension | — | MEASURED | do not book PF-replaces-exact wins outside the §1 scope law |
| N5 | PF-kernel implementation hooks: propagate = batch/SoA-friendly (3.2× blog-grade AoS→SoA); resampling = scatter subject to the ρ-cycle trap → retro-audit published PF resampling timings | T2 (composition) | MEASURED blog + SPECULATIVE trap-transfer | SMC residue composes with D7 laws; ρ-cycle check ≈2 h |

---

## Top-3

1. **N1 — Rao-Blackwellization as a general replace-the-exact-loop transform
   (FastSLAM lineage):** a shipped, CPU-measured, complexity-class reduction
   (O(M²)→O(M log M)) that the DB missed because "particle filter" reads as
   statistics; it is the *sequential/state-space* sibling of F6a's CMG/LAMG
   find and is falsifiable in one day at 10³ landmarks.
2. **N2 — MCMCDA vs MHT (IEEE TAC 2009):** the cleanest "sampling replaces
   exponential enumeration" evidence found — polynomial-time approximation of
   a hypothesis space of size ~10^{100}, measured against pruned MHT; the
   missing decision rule for when D5's ZDD exact enumeration should hand over
   to sampling.
3. **N4+N5 — the scope law and the ρ-cycle transfer:** the honest pair that
   keeps this lane from becoming a false positive — PF *loses* to UKF below
   the scope threshold (10–150× measured slowdown), and PF *resampling
   benchmarks* are subject to the campaign's own ρ-cycle trap (Fisher–Yates
   index streams self-cache; published resampling latencies may be ~50×
   under-stated) — a 2-hour retro-audit with campaign-native tools.
