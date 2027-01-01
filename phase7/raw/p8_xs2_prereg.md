# P8-XS2 preregistration — Generalization study of the P7-X-S2 incremental-BFS repair result

Written BEFORE any P8 timing existed. Date: 2027-01-03 (session start). Worker: P8-XS2 deep-dive.
Reads first: P7-X-S2.md, P7-G21.md, P7-C-R7.md (G1/G3 specs), e_s2.c harness, G26 protocol reports.

## 0. Prior-art ruling (novelty discipline, from literature check performed BEFORE design)

- P7-X-S2's "hand-rolled change propagation" (Arm B) is **not novel**: its deletion phase
  (recompute best in-neighbor, raise dist, cascade children) IS the Even–Shiloach tree level-raising
  procedure in its *simplified* form (no sorted in-edge pointers, full in-adjacency rescan) — this is
  exactly the SES/SI practical family measured by Hanauer, Henzinger & Schulz,
  "Fully Dynamic Single-Source Reachability in Practice" (arXiv:1905.01216), whose own study found
  SES-class implementations win or place second everywhere. Its insertion phase is standard monotone
  relaxation (the incremental half of the same family). P8 therefore books **no algorithmic novelty**
  for arm B; the P7-X-S2 "125.5x" claim is re-labeled in this study as a measurement of the
  **SES/SI practical form of established dynamic-reachability algorithms** on the campaign rig.
- King's fully-dynamic reachability/SSSP (hierarchical clustering, O(n^(2/3)-class) recertification):
  no engineered practical implementation in reach; consistent with P7-G21-4's treatment of post-ES
  theory, King's algorithm is NOT implemented and NOT booked. Disclosed as a scope boundary.
- SWSF-FP (Ramalingam–Reps / batch dynamic SSSP lineage) IS implemented here as arm S
  (bulk epoch-batched label-correcting repair), because it is the established *batch* practical form
  and P7 measured only the per-edit sequential form.
- Recompute-threshold hybrids (SES(5,.5)-style) implemented as arm T; G21-P3 predicts interior
  threshold optima beat both pure dynamic and pure rebuild.

## 1. Questions (preregistered)

Q1 (structure): Does the P7-X-S2 band transfer across graph families — uniform random (P7's family),
  scale-free (power-law in-degree), road-like (2-D grid, local + avenue edges, high diameter),
  mesh-like (torus regular mesh, degree 5)?
Q2 (update patterns): dependence on batch size b in {1, 10, 100, 1e3, 1e4} (= rho 1e-6..1e-2 at the
  scaled NE), and on regime: mix (P7 semantics), dec (deletions only, ES home turf), ins (insertions
  only; pool = NE/2 pre-deleted so the stream sustains; pure-decrease regime).
Q3 (established-algorithm comparison): sequential SES/SI repair (arm B) vs bulk SWSF-FP-class
  epoch repair (arm S) vs full recompute (A) vs threshold hybrid (T). Per-edit vs bulk crossover
  as a function of b.
Q4 (cost accounting): initialization cost, per-epoch state-maintenance cost (b=0 pass),
  update-processing split (structural apply vs repair), memory overhead — measured separately.
Q5 (correctness): full-output (2^NV-entry dist map, INF included) per-epoch oracle equality on
  every maintained-arm timed stream, fail-closed; cross-arm sink equality everywhere.
Q6 (transfer): filesystem-change tracking, build-system dependency graphs, DB update patterns —
  assessed against the measured regime curve (affected-region ratio is the transfer variable).

## 2. Design

Scaled rig (sweeps): NV = 448^2 = 200,704 vertices (grid-perfect for road/mesh), NE = DEG*NV
(random/sf/mesh DEG=5 => NE=1,003,520; road DEG=4 => NE=802,872). 40 epochs/pass.
Full-scale confirmation: NV=2e6 (grid g=1414 => 1,999,396), DEG=5 (NE≈1e7) as in P7.
Generators (SIMULATED, disclosed): random = uniform dst; scale-free = dst = floor(NV*u^0.5)
(power-law in-degree, Zipf-like exponent ~1); road = grid E,S edges + 2 local rand edges
(manhattan dist <= 8); mesh = torus N,S,E,W + (i+1,j+1) diagonal. Self-loops excluded at build.
Single source v0. Unit hop distances. 40 epochs/pass.

Arms (one unified binary, flag-toggled; identical edit streams across arms — RNG stream is
arm-independent because repairs make no RNG calls):
- A: full campaign CSR BFS recompute per epoch (fair baseline, P7-X-S2 arm A).
- B: per-edit sequential repair (P7-X-S2 arm B == SES/SI class, see §0).
- S: bulk SWSF-FP-class repair: apply all epoch edits structurally, then one FIFO label-correcting
  pass seeded with broken-tree heads + insertion relaxations; exact fixpoint (BFS Bellman equation).
- T(thr): S + SES-style recomputation threshold: if epoch pops > thr*NV, rebuild instead. thr in {0.05, 0.25}.

Regimes: mix (50% del to pool / 50% revive-with-new-dst, pool0=NE/25, P7 semantics),
dec (deletions only), ins (insertions only from pool, pool0 = NE/2 so 40 epochs x 1e4 sustained;
initial BFS computed on the sparser graph — pure-decrease regime, disclosed).

Protocol: taskpolicy -c utility, single thread, CLOCK_PROCESS_CPUTIME_ID primary; self-warm
(1 untimed pass immediately before each timed pass, identical stream schedule); per rep:
each arm twice, ABBA-order (even rep: A,B,S,T,T,S,B,A; odd: reversed). n=7 reps x 2 sessions
(separate process batches). Paired per-rep log-ratios, log-t 95% CIs (df=6 session, pooled df=13).
Cross-session absolute comparisons banned (G26-D2); ratios only.

Gates (all fail-closed, retained on fire):
G1 cross-arm sink equality per (config, rep) — all arms, all reps, else abort analysis.
G2 full-map oracle equality after EVERY epoch in verify mode for B, S, T (every rep, every config);
   oracle = independently structured frontier-copy BFS over the same live-edge set.
   A: oracle equality on rep 0 per (config, session) + G1 everywhere.
G3 internal monotonicity self-check on raises (raise implies all in-edges scanned best).
G4 ASan sweep on the shipped binary across families/regimes.
G5 pool-capacity guard (die on overflow) — sized pool0 + total stream edits.
G6 self-loop parent exclusion (inherited from P7 bug #3).

Separate cost measurement (Q4): per-pass split timers (structural apply / repair / recompute),
pops counter (affected region = pops/NV per epoch), init timing (build+initial BFS),
state-maintenance pass (batch=0), maxrss + structural byte accounting of maintained state.

## 2. Predictions (preregistered, falsifiable)

P1 (structure transfer): pooled S(B vs A) at batch=100 (rho~1e-4) CI-lower > 5 on EVERY family in
  mix regime. KILL (per family): CI upper < 2 at batch=100 => X-S2 band does not transfer to that
  structure. Prediction from P7 caveats: road/mesh worse than random at equal rho (long repair
  cascades), sf >= random (hub distances shrink diameters).
P2 (regime): ins-only S >= mix S at equal batch (decrease-only repair is cheaper); dec-only S
  degrades with b faster than mix (ES O(mn) worst-case flavor) — direction only, no numeric band.
P3 (bulk vs sequential): S beats B by >= 2x (CI-separated) at batch >= 1e3; within 1.2x at b <= 100.
  If B >= S everywhere: book "per-edit repair sufficient at these densities" (negative for SWSF-FP
  on unit-weight BFS at this scale).
P4 (threshold hybrid, G21-P3 replication): an interior thr exists that dominates both pure-S and A
  on road/mesh at batch=1e4 (the worst repair region); if no interior optimum on ANY family,
  record negative vs G21-P3.
P5 (accounting): state-maintenance cost (b=0) < 1% of one A epoch; init overhead of parent+slot
  maps <= 2x plain BFS init; B-maintained state overhead >= 40 bytes/vertex + ~5 bytes/edge
  (structural prediction, checked against code accounting).
P6 (full-scale transfer): S(B vs A, mix, batch=1e3, NV=2e6) within 3x of the scaled-rig value for
  the same family (scale robustness of the regime curve); else flag scale-dependence.

## 3. Decision rules (preregistered)
- Book per-family honest bands only from pooled paired log-ratios with CIs; no post-hoc subset
  selection; dropped/disclosed configs listed explicitly.
- max()-slot across the work-deletion family (G1/G2/G3/G21/X-S2): P8 bands REPLACE the X-S2 band
  per (family, regime); never multiplied with any other lever.
- Transfer claims (Q6) only at [MODEL]+[MEASURED-anchor] grade, anchored to measured affected-region
  ratios; no new primary speedup claimed for FS/build/DB without measurement.

## Dropped-by-design (disclosed)
- All-pairs / multi-source; weighted SSSP (Ramalingam-Reps full generality); King's algorithm
  (no engineered form; see §0); parallelism of any kind; persistent/memory-durable variants;
  adapton arm (P7 already priced the generic-DDG class at 75-450x worse than recompute; not repeated).
