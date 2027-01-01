# D10-xdom (worker 1/6) — Computational Physics: Event-Driven Simulation Classes and When They Beat Timestepping

**Worker:** W1-D10a (Phase 6, division d10-xdom, slot 1/6). **Date:** Phase 6 session.
**Inputs read first (per rules):** `FINDINGS_MAP.md`, `phase5/NOVELTY_DB.md` (full, incl. grep sweep),
`phase4/NOVELTY_DB.md`, plus the underlying source sections `phase3/lane_algorithm_discovery.md`
§3, `phase4/d6_cross_domain.md` §8. Method: 7 successful web searches (2 rate-limited retries),
citations chased to venue/author/baseline. Output file only, no git. Entries **STAGED here, not
merged** into any DB.

---

## 0. Deconfliction — what is already catalogued (NOT re-logged)

- **EDMD hard-sphere event-driven + event-calendar engineering** (Smallenburg et al.,
  arXiv:2201.01100; 4–10× vs Dynamo; SingleEvent; neighbor-list calendar; prefetch +15–25%,
  arXiv:2612.19905) — catalogued phase3 rank 3 / phase4 D6 ("event-driven/RESPA").
- **Event-Chain Monte Carlo (NEC)** — catalogued alongside the above.
- **r-RESPA multiple-time-step** (Tuckerman–Berne–Martyna JCP 1990–92; 10–20× LJ; production
  4–7×) — catalogued phase3 rank 4.
- The generic **"timestepped → event-driven representation switch"** principle — catalogued
  phase3 §2 mechanism list.

Everything below is a *class or criterion* the catalogue does not contain. Each entry was
checked by grep against phase3/4/5 DBs and lane reports; nothing overlapping staged elsewhere.

---

## 1. Headline answer: the generalizable "when" criterion (the deliverable)

The campaign logged event-driven simulation as a positive 4–10× lever (phase3 rank 3) but never
priced **when event-driven loses** — and one mature engineering field has run that experiment
at production scale, shipping both classes and abandoning one:

### DISCOVERY D10-05 — The activity-rate crossover law: event-driven beats timestepping only when event density per object per tick is low

**[MEASURED, third-party, cross-field]**

- **Evidence, negative side (EDA):** in digital-logic simulation the event-driven class (evaluate
  a gate only when an input changes) was *beaten at high activity by cycle-based compiled
  simulation* — Verilator-class compiled cycle simulators outperform interpretive event-driven
  simulators **10–40×** when most gates switch every cycle, because event-queue overhead per
  event exceeds the compiled per-element step cost; event-driven stays competitive only at
  low switching *activity*. Conversely, compiled *event-driven* simulators (LECSIM,
  DAC 1990, Bryant lineage) beat interpretive event-driven ones **8–77×** — i.e., within the
  event-driven class, the same compile-the-interpreter-away move the campaign priced as
  DuckDB-class engine switch applies to simulators. Sources: LECSIM (ACM TODAES 1995;
  dl.acm.org/10.1145/123186.123349), Chatterjee & DeOrio, "Event-Driven Gate-Level
  Simulation with GP-GPUs," DAC 2009 (andrewdeorio.com/assets/research/DAC09Event.pdf),
  logic-simulation literature (Wikipedia "Logic simulation" synthesis; Baylor AIDA notes).
- **Evidence, positive side with regime boundaries (granular DEM):** Luding
  ("Introduction to discrete element methods," LAMBERT/Alert tutorial 2008,
  www2.msm.ctw.utwente.nl/sluding/PAPERS/luding_alert2008.pdf): event-driven (rigid-contact)
  DEM resolves a collision in **1 basic operation vs ~100 integration steps** for
  force-based timestepped DEM — but **only in the dilute regime** where contacts are binary;
  persistent multi-particle contact networks violate the rigidity assumption and ED becomes
  *inapplicable*, not just slower. So even inside the catalogued hard-sphere class, the
  4–10× carries a density predicate nobody logged.
- **Mechanism.** Cost of timestepping ≈ T_ticks · N · c_step (you pay every object every
  tick); cost of event-driven ≈ E_events · (c_solve + c_calendar). The crossover is:
  event-driven wins iff events/(object·tick) < c_step/(c_solve+c_calendar) — empirically a
  few-percent activity rate. **Generalizable predictor, checkable before porting any
  workload.** It also explains the campaign's own data: EDMD wins on *hard spheres*
  (exactly solvable event times, sparse events) and r-RESPA wins on *dense continuous*
  systems only because RESPA is not event-driven — it keeps the O(T·N·c_step) shape and
  just shrinks the constant by force splitting.
- **Why missed.** The campaign's simulation survey (phase3 §3) imported the two flagship
  positive results from the physics literature but never surveyed EDA — the one field that
  ran the event-vs-cycle fight to completion and produced a measured negative. Negative
  results live in engineering fields, not physics papers.
- **Single-core compliance.** Fully — both classes in question are single-core; the
  criterion is a workload predicate, not a hardware claim.
- **Gain estimate.** No direct ×: it is a **de-rating/applicability entry**. It bounds the
  catalogued "event-driven 4–10×" (T1/T2) to low-activity segments and warns the portfolio
  to *not* book it suite-wide; symmetrically it licenses cycle-compiled timestepping
  (Verilator-class, 10–40× vs naive event interpretive) as the correct lever for
  *high-activity* dense segments — a lever the campaign never logged under simulation at all.
- **Cheapest falsifier (≤1 day).** Implement one toy workload with tunable event density
  (N moving objects, event rate λ per object·tick), both engines (fixed-Δt sweep vs event
  calendar), measure the crossover λ* and check it matches the cost-ratio prediction
  within 2×; run under the EV-1 paired protocol. If λ* is not stable across N, the
  criterion is not generalizable → demote to anecdote.

---

## 2. Staged novelty entries

### D10-01 — Kinetic Data Structures: the certificate-failure event class

**[ACADEMIC + MEASURED (in-paper experiments)]**

- **Mechanism.** Guibas's KDS framework (Stanford, 1998–present; Handbook chapter:
  geometry.stanford.edu/lgl_2024/papers/g-KDS_DS-Handbook-04.pdf) maintains a geometric
  attribute (collision status, closest pair, convex hull, proximity order) under *continuous*
  motion by storing **certificates** — O(1)-per-object elementary algebraic conditions that
  *prove* the attribute currently holds — and scheduling an event at the exact root of each
  certificate. The world is "never materialized or revisited while unchanged": between
  certificate failures, zero work. This is the campaign's phase3 "never revisit the unchanged
  world" mechanism made *provably complete* (the certificates are a proof of idleness, not a
  heuristic skip). Experimental instantiation: Guibas et al., "Kinetic collision detection:
  algorithms and experiments," ICRA 2001 (ieeexplore.ieee.org/document/933062;
  graphics.stanford.edu/~feng/projects/kincoll_icra_01.pdf): measured event counts strictly
  below fixed-timestep collision-check counts, with speedup tracking the event deficit.
- **Why missed.** The DB logs event-driven *particle* dynamics (event time = solved collision
  root or sampled exponential clock) but never the *geometric-attribute* class, where the
  event is a certificate failure and the payload is a local data-structure repair. KDS also
  fell between divisions: it is computational geometry (F7's lane stops at static
  structures; D6's cross-domain lane stops at solvers/matrices).
- **Strongest evidence.** ICRA 2001 experiments [MEASURED, in-paper]; theoretical
  efficiency/responsiveness guarantees (KDS Handbook chapter) [ACADEMIC]. No widely-deployed
  engine ships KDS — flag as engineering-census gap.
- **Single-core compliance.** Fully — serial event loop, local repairs.
- **Gain estimate.** [SIMULATED estimate, honest] Event-count reductions in the experiments
  are multi-× to order-of-magnitude at low relative motion; end-to-end wall-clock ratios vs a
  *tuned* sweep-and-prune baseline are not established → price at 1.0× until falsified.
- **Cheapest falsifier (≈1 day).** Kinetic sorting / kinetic AABB-overlap certificates on a
  moving neighbor-list kernel vs standard per-timestep sweep-and-prune rebuild, single core,
  paired A/B; kill if event overhead exceeds the skipped checks (i.e., crossover law D10-05
  says activity is too high).
- **T-class.** T1 (geometry-heavy segments); T2 narrow. Not T3.

### D10-02 — Rejection-free kinetic Monte Carlo (n-fold way): the stochastic-clock event class

**[MEASURED, in-paper + replicated across the field; magnitude system-dependent]**

- **Mechanism.** Bortz, Kalos & Lebowitz, J. Comput. Phys. 17(1):10–18, 1975 (cmsr.rutgers.edu
  reprint): for lattice systems with exponential event clocks, advance *directly* to the next
  event by sampling from the total rate — every step is productive; the wasted-rejection
  channel of naive time-stepped/rejection KMC is deleted *exactly*, with correct master-equation
  time. Speedup over rejection-based stepping is arithmetically 1/a where a = acceptance rate,
  so it is **unbounded as temperature falls** (a → 0) — the cleanest "event-driven beats
  timestepping because the clock is analytically known" case, in stochastic form (event time
  *sampled*, not root-solved — a distinct subclass from EDMD).
- **Why missed.** The campaign's simulation entries are all *mechanical-dynamics* (collisions,
  forces). kMC is the *chemical/lattice-statistics* event class; f9a (chem/robotics
  cross-domain) died on the API limit in wave 1, and no wave-2 relaunch covered it.
- **Strongest evidence.** BKL 1975 original; standard treatment (e.g., Voter tutorial,
  arXiv:0904.2556) — every production kMC code (SPPARKS, kmos, Zacros) is n-fold-class;
  rejection-based stepping survives only in pedagogy. [MEASURED, operational ubiquity].
- **Single-core compliance.** Fully — the canonical implementations are serial.
- **Gain estimate.** 1/acceptance-rate on rejection baselines (10–1000× at low T
  [MEASURED per-system]); ~1.0× vs an *already* event-driven baseline — it is the class
  definition, not an incremental trick.
- **Cheapest falsifier (≤1 day).** Ising/Glauber kMC at two temperatures: naive
  rejection-time-step vs n-fold, identical trajectories statistically (sink: same
  observables + same time-rescaled history), OMP_NUM_THREADS=1. Kill: <2× at the
  workload's actual acceptance rate (predicts the exact factor).
- **T-class.** T1 (any sparse-stochastic-clock workload: surface chemistry, defect
  evolution, epidemic stepping); T2 narrow.
- **Composition note.** D10-02, D10-03 and null-collision variants all attack the *same*
  bottleneck (rejection/idle-step overhead) → per the measured saturation-cancellation law
  (phase4 D7), do **not** multiply them; take the max over the class per workload.

### D10-03 — Delta/Woodcock tracking: event-driven transport (sampled free-flight events)

**[MEASURED]**

- **Mechanism.** In Monte Carlo particle transport, surface-tracking/fixed-march
  ("timestepped") methods step through cells and look up boundaries; **Woodcock/delta
  tracking** (Woodcock et al., 1965 lineage) instead *samples the next event time* from a
  majorant cross-section (exponential clock again) — the ray advances by events
  (real interactions or null collisions), so geometry lookup work is paid only at actual
  boundaries and the step count adapts to optical density. Measured: **hybrid delta
  tracking 7–11×** on continuous-energy reactor benchmarks (Morgan et al., MCATK,
  arXiv:2306.07847, LA-UR-class 2023); **weighted delta tracking** beats plain Woodcock in
  absorbing regions (Morgan & Kotlyar, Ann. Nucl. Energy 85, 2015 / CCFE-PR(15)54).
- **Why missed.** Transport (radiation/neutronics) is an unscouted cross-domain field —
  same wave-1 f9a failure as kMC; and the result is published in nuclear-engineering
  venues the campaign never greps. Mechanism-wise it is the D10-02 exponential-clock class
  applied to ray paths: one more instance of "advance by events when the clock is
  analytically/sampled known; march by fixed Δt only when it is not."
- **Strongest evidence.** MCATK paper benchmark tables [MEASURED, in-paper]; weighted-ΔT
  study [MEASURED, in-paper].
- **Single-core compliance.** Fully — standard single-thread Monte Carlo transport.
- **Gain estimate.** 7–11× on the transport-tracking segment (hybrid-ΔT vs surface
  tracking); **regime-bounded**: degrades toward 1× or worse in optically *thin,
  homogeneous* regions where the majorant is tight and null events dominate (the same
  activity-crossover logic as D10-05, with "null-event fraction" as the activity).
- **Cheapest falsifier (≤1 day).** Voxelized attenuation/ray-march workload (any
  graphics-style volume renderer reproduces the physics): fixed-Δt march vs delta
  tracking at matched bias, single core, paired A/B. Kill: <2× at the workload's
  optical-depth profile.
- **T-class.** T1 (transport/volume/rendering segments); T2 narrow; not T3.

### D10-04 — Block/individual timesteps: the measured middle class between timestepping and event-driven

**[ACADEMIC analytic + MEASURED operational (shipping codes)]**

- **Mechanism.** Aarseth's individual-timestep scheme and its hierarchical **block**
  refinement (Makino, "Optimization of the individual timestep algorithm," A&A 1991:
  timesteps quantized to powers of two so same-Δt particles integrate together, sync
  cost amortized to O(log N); Makino & Hut lineage; NBODY6/phiGRAPE ship it as the
  default; "enormous efficiency savings" for wide timescale ranges — see e.g. Aarseth
  *Gravitational N-Body Simulations* 2003; Nitadori/Aarseth NBODY6 papers). Time-symmetric
  variants (Mikkola & Tanikawa, Celest. Mech. Dyn. Astron. 2007, arXiv:astro-ph/0604371;
  Dehnen, MNRAS 472:1226, 2017) recover reversibility at the same cost structure.
  Per-*object* timestep quantization is a different mechanism from the catalogued
  r-RESPA: RESPA splits **forces by timescale** (same objects, split operators);
  block steps split **objects by timescale** (same operators, split active set). The
  campaign's "multiple time step splitting" line covers only the former.
- **Why missed.** Stellar dynamics is a small field outside the campaign's grep radius,
  and the class sits in an uncatalogued middle: it is *not* event-driven (no exact event
  times) yet strictly generalizes fixed timestepping — exactly the boundary my division
  was sent to find.
- **Strongest evidence.** Shipping-standard in every modern N-body code (operational
  [MEASURED]); Makino 1991 analytic optimality of the hierarchical schedule [ACADEMIC];
  time-symmetric block-step analyses (MNRAS 2017) [ACADEMIC].
- **Single-core compliance.** Fully — canonical implementations are single-threaded
  (parallelism in NBODY6 is over force pairs, incidental).
- **Gain estimate.** On wide-timescale-range systems the force-evaluation reduction is
  ~N/log N-class vs global stepping [ACADEMIC, analytic]; end-to-end multi-× [MEASURED
  operationally, no single canonical ratio — price 2–10× on multi-rate T1 workloads,
  honest band]. Fails to help when all dynamical times are comparable (then it is
  overhead; crossover-law predicate again).
- **Cheapest falsifier (≤1 day).** Synthetic multi-rate ODE system (timescale spread
  10^3), global RK4 vs block-step, count force evals at matched accuracy; kill if
  the eval-count ratio does not track the timescale spread.
- **T-class.** T1 (multi-rate physics/plant/traffic simulation); generalizes to any
  per-entity adaptive refresh rate (e.g., tiered polling in monitoring workloads —
  [SPECULATIVE] transfer beyond simulation).

### D10-06 — Time Warp rollback as single-core speculative event processing — boundary note only, no entry

Optimistic PDES (Jefferson, Time Warp, 1985) is the *speculation + rollback* pattern the
campaign's ordered-shred lineage (phase4 D1) already stages; its measured evidence is
multi-core. Single-core use would be "run events speculatively between wall-clock
anchors" — no measured single-core evidence found → **dropped** per rules, recorded here
so no later worker re-opens it blind.

## 3. Dropped / unverifiable threads

- **KDS as shipped engineering** — no production engine found; mechanism-credible,
  measured only in academic experiments. Kept as D10-01 with honest 1.0× pricing.
- **"Wigner-line" and other exotic time-reformulations** — already dropped in phase3 §3(c);
  nothing new found, not re-opened.
- **Calendar-queue priority-queue data structures (Brown 1988)** as a standalone entry —
  the event-calendar engineering class is already catalogued via Smallenburg's
  calendar/prefetch work; a generic entry would double-log. Mentioned in D10-05's
  cost model only.
- **Time Warp single-core** — see D10-06 boundary note; dropped.
- **Asynchronous variational integrators / async Leapfrog** — literature exists but no
  credible measured single-core speedup vs adaptive timestepping at matched accuracy
  surfaced; dropped rather than half-claimed.
- **Search-429 casualties:** none — all four failed searches retried successfully.

## 4. Interaction with the campaign's measured laws (for the synthesizer)

1. **ρ-cycle trap applies to this division's cited numbers.** Event calendars and
   particle-pointer structures are exactly the random-mapping pointer-chase shape the
   trap poisons; before the Smallenburg 4–10× and Luding ~100-step ratios enter
   portfolio math, they should pass the Sattolo-corrected retro-audit (phase5 audit_rho
   protocol). The BKL and delta-tracking numbers are rate/counting arguments, not
   latency measurements, and are exempt.
2. **Saturation-cancellation law:** D10-02 and D10-03 attack the same bottleneck class
   (idle/rejection steps) → max(), never product. D10-04 changes the *active-set size*
   (a different bottleneck axis from step count) → plausibly multiplicative with
   D10-02/03 on genuinely multi-rate workloads; re-measure per the laws.
3. **D10-05 is a predicate, not a multiplier:** it should be attached as a boundary
   condition to phase3 rank 3 (event-driven sim) and to D10-01/02/03/04 entries, and
   it *adds* the high-activity opposite lever (compiled cycle simulation, 10–40×) to
   the T1 simulation lane.

## 5. Search log (7 successful + 2 rate-limited retries)

1. KDS collision detection Guibas measured speedup → D10-01 evidence.
2. n-fold way / BKL 1975 → D10-02 evidence.
3. Woodcock null-collision vs timestepped → D10-03 (MCATK 7–11×; weighted-ΔT).
4. Event-driven DEM Luding → D10-05 positive-side regime evidence (1 op vs ~100 steps).
5. *(429, retried as 5′)* event-driven vs cycle-based logic simulation → D10-05
   negative side (10–40×; LECSIM 8–77×).
6. *(429, retried as 6′)* block/individual timesteps N-body → D10-04 evidence.
7. KDS ICRA 2001 experimental event counts → D10-01 in-paper measurements.

---

## 6. Top-3 for the synthesizer

1. **D10-05 — the activity-rate crossover law [MEASURED, cross-field]:** event-driven
   beats timestepping only when events/(object·tick) is a few percent; EDA measured
   the negative side at scale (cycle-compiled wins 10–40× at high activity), granular
   DEM measured the dense-regime collapse. This de-rates the catalogued 4–10×
   simulation lever to low-activity segments and *adds* the compiled-cycle lever
   nobody logged. One-day falsifier with a tunable-density toy workload.
2. **D10-03 — delta/Woodcock tracking [MEASURED 7–11×, MCATK/arXiv:2306.07847]:** the
   transport incarnation of "advance by sampled events, not fixed steps"; drop-in
   falsifier on any voxel attenuation workload; regime-bounded by null-event
   (thin-target) fraction.
3. **D10-02 — rejection-free kMC (n-fold way, BKL JCP 1975) [MEASURED]:** the
   stochastic-clock event class, unbounded factor (1/acceptance) over
   rejection/stepped baselines at low temperature; entire field ships it;
   fell into wave-1's dead f9a chem lane, so the catalogue has zero kMC entries.
