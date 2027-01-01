# P7-X-ORDER preregistration — the pipeline-order sensitivity falsifier for C-R1's fixed order
**Written BEFORE any timing number existed for this program.** Date: 2027-01-01.
Worker: P7-X (Phase 7 experiment-engineer lane, frontier: EXPERIMENT ENGINEER).
No git commands used. Raw data will land in `phase7/raw/p7ord_*`; report in
`phase7/reports/P7-X-ORDER.md` (the only report file this run writes).

## Question

P7-C-R1 fixed the composition order of the four hash-join levers —
**layout → SIMD → batch → work-deletion LAST** — on the strength of HE13
(composition is NOT associative; the marginal of lever k depends on the set
already applied). C-R1 never measured alternative orders. This run is the
falsifier: measure the most-plausible alternative orders of the same four
levers {L, S, B, D} on the C4 hash-join harness at two residency regimes.

**Kill condition (fixed now, before measurement):** if the best alternative
order's final composed program beats C-R1's order (final = scalar PH direct
index) by **>15%** (geomean over both booked sessions, 95% CI excluding 1.0)
at either regime, HE13 needs a stronger form. If the best alternative is
**≤5%** at both regimes, order-fixed composition is VALIDATED. 5–15% is a
grey zone: HE13 stands but C-R1's fixed order is demoted from "validated" to
"within band of alternatives."

## Lever semantics (fixed, carried from C4/c5 code — no redefinition)

- **L (layout):** replace the flat-OA slot table with CSR contiguous buckets
  (counting sort by `bucket_of(k)`); scalar in-bucket scan.
- **S (SIMD):** NEON-vectorize the in-table scan. On flat OA: 4-wide
  slot-compare linear probe (compare 4 consecutive transformed-key slots,
  match lane → hit, empty lane → miss, advance 4). On CSR: c5's `simd_bucket`.
- **B (batch):** K=16 issue-then-use staging. On flat OA: stage 16 hash
  positions + prefetch first-slot lines, then resolve. On CSR: stage 16
  (lo,hi) bucket ranges (c5 S3 form). After D: batch-32 + explicit prefetch
  (c4 arm D) AND batch-16 issue-use without prefetch (both measured; the
  order's final books the better — best-faith for the alternative orders).
- **D (deletion):** PH direct index over the dense domain; wholesale
  replacement of the probe loop (C-R1/c4 arm C semantics; pre-deletion
  structure is deleted, NOT retained).

## The order→final-program collapse (algebraic, declared BEFORE measurement)

Applying a lever = a code transformation of the current probe loop.
Under wholesale-D:

- **L after D: identity no-op.** The PH direct index is already a contiguous
  perfectly-ordered layout; there is no bucket/probe structure left to lay
  out (same algebra as C-R1 prereg amendment 1: `pp*PCAP + (k & (PCAP-1)) == k`).
- **S after D: NOT EXPRESSIBLE** on this ISA (Apple M3, NEON only, no gather;
  `ph[p[i]]` is one serial dependent load per probe). The lever's slot is 1.0
  (extinguished), declared here, not measured. Bring-up check: verify
  `__ARM_FEATURE_SVE` is NOT defined on this toolchain (if it were, an
  SVE-gather form would have to be built — none will be).
- **B after D: expressible in exactly two forms** (prefetch-32, no-prefetch-16),
  both measured; final books the better.
- **D last (any of the 6 permutations of {L,S,B} before it): final = scalar
  PH** — every pre-deletion structure is deleted wholesale.
- Endpoint telescoping: any ladder that passes through the same state has
  identical state code; the *product of marginals* along a ladder telescopes
  to final/baseline regardless of order. **Therefore order-sensitivity of the
  TOTAL can only arise from the final program differing** — i.e., from which
  levers survive to the final program (expressibility), not from marginal
  arithmetic. This is the sharpened form of HE13 this run tests.

**Consequence:** the 24-order space collapses to exactly TWO distinct final
programs: (i) scalar PH — the final of every order with D last (O1–O4 below);
(ii) PH + best-faith batch-after-D — the final of every order with D not last
(O5, O6; orders with S immediately after D are extinguished → same as (ii)
with B dropped... no: B after D is expressible, so D-not-last orders that
apply B after D end at (ii); an order D→S→L→B would end at (ii) via B only).
The 6 most-plausible orders, chosen to cover all three positions of D and all
instructive permutations of {L,S,B}:

| Order | Ladder | Final program (predicted) |
|---|---|---|
| **O1** | L→S→B→D (**C-R1 control**) | scalar PH |
| **O2** | L→B→S→D | scalar PH |
| **O3** | S→L→B→D | scalar PH |
| **O4** | B→L→S→D | scalar PH |
| **O5** | D→L→S→B (algorithm-first) | PH + best-faith batch-after-D |
| **O6** | L→S→D→B (residual-chain) | PH + best-faith batch-after-D |

The remaining 18 orders are algebraically identified with these six finals by
the collapse rules above; the derivation is the pre-measurement completeness
check. If a booked alternative order produced a final program OUTSIDE these
two forms, the collapse derivation is falsified and HE13's stronger form is
implied (this is kill-condition clause (b)).

## Arms (one program, one data build, identical logical work per arm)

Reuse of `c4_comp.c` discipline: same seed 88172645463325252, same partial
Fisher–Yates dense-domain selection, same probe stream (exact 25% hits,
misses in-domain), same OA/CSR/PH tables, same fail-closed sink gates, same
QoS clamp / CPU-time-primary protocol.

| Arm | State | Ladder roles |
|---|---|---|
| A | fair OA linear-probe baseline, scalar | baseline for every ladder |
| L | CSR contiguous buckets, scalar scan | O1–O4 step 1 |
| S | 4-wide NEON slot-compare linear probe on flat OA | O3/O4 step 1 |
| B | batch-16 issue-use on flat OA (staged + prefetch first-slot) | O4 step 1 |
| LS | CSR buckets + NEON `simd_bucket`, no staging | O1/O3 step 2 |
| LB | CSR buckets + batch-16 staging, scalar scan | O2/O4 step 2 |
| P | c4 arm B: CSR + SIMD + batch-16 (the {LSB} family state) | O1–O4 step 3 |
| PH | scalar PH direct index | **final of O1–O4** |
| PB | PH + batch-32 prefetch staging (c4 arm D) | batch-after-D form (i) |
| PN | PH + batch-16 issue-use staging, no explicit prefetch | batch-after-D form (ii) |

Ladder marginals (all from these 10 arms, no extra builds):

- O1: L/A · LS/L · P/LS · PH/P
- O2: L/A · LB/L · P/LB · PH/P
- O3: S/A · LS/S · P/LS · PH/P
- O4: B/A · LB/B · P/LB · PH/P
- O5: PH/A · (L,S no-op/extinguished) · best(PB,PN)/PH
- O6: L/A · LS/L · PH/LS · best(PB,PN)/PH

## HE13 marginal lattice (secondary endpoint, preregistered)

Same lever, different prior sets — HE13's claim is that these differ:

- **L on {}** = L/A; **L on {S}** = LS/S; **L on {B}** = LB/B.
- **S on {}** = S/A; **S on {L}** = LS/L; **S on {LB}** = P/LB.
- **B on {}** = B/A; **B on {L}** = LB/L; **B on {LS}** = P/LS; **B on {D}** = best(PB,PN)/PH.
- **D on {}** = PH/A; **D on {LSB}** = PH/P.

HE13-marginal CONFIRMED if any same-lever cross-prior pair differs by >15%
with CI exclusion. Predictions [MODEL, from C1/C2/C4/L5/Law-2]: S on {L}
(≈1.4–1.6×) ≫ S on {} (≈1.0–1.1×) [L5]; D on {LSB} (≈5.4×) > D on {} (≈4.3×)
[C4]; B marginals vary by prior (Law-2 subsumption after D ≤1.0).

## Predictions (fixed before measurement)

1. **O1–O4 finals identical within noise** (same C function): ratio ≈ 1.00.
2. **O5/O6 final ≤ C-R1 final**: best(PB,PN)/PH ≈ 0.85–0.95× warm, 0.50–0.70×
   DRAM (from C4's C/D = 0.93 warm / 0.58 DRAM) → alternative orders LOSE.
3. **Kill condition NOT expected to fire** → verdict VALIDATED (order-fixed
   composition), with HE13 sharpened to the expressibility form.
4. S on {} is the one genuinely new measurement: SIMD on the un-laid-out OA
   table. Honest band: 1.0–2.0× (4-wide windows cut chain depth ~4× at LF 0.5
   but the line is fetched anyway; no campaign number exists — this is new).

## Fixed configuration and protocol

- Footprints: 32 MB primary (POOL_BITS 21, DOM 2^22, PH 16 MB, NPROBE 2^21);
  DRAM control (POOL_BITS 25, DOM 2^26, PH 256 MB, NPROBE 2^20) — c4 values.
- n = 7 reps per session; **2 sessions per regime** (fresh process each);
  arm order rotated per rep (D8); warm = resident; cold = 256 MB scrub
  before every timed cold rep; `taskpolicy -c utility`; CPU time
  (getrusage) PRIMARY, wall + load1 recorded; QoS clamp as c4.
- Booking gate (fixed): a session books only if load1 ≤ 4.0 at every timed
  rep and wall/CPU ≤ 1.1; noisy sessions are re-run and logged
  archived-invalid (C-R1 convention).
- Fail-closed verification: value-sum AND hit-count identical across ALL 10
  arms on the warm-up pass AND every timed rep; hits == NPROBE/4 exactly;
  sentinel-safety build gates (c4). Any mismatch aborts the run.
- Statistics: paired per-rep ratios, geomean, 95% t-CI in log space (df=6,
  t=2.447), computed per session and pooled (two-session geomean).

## Decision rules (fixed before measurement)

- **KILL (HE13 stronger form needed)** if best alternative-order final beats
  PH by >15% (CI-excluded) at either regime, OR any booked order produces a
  final program outside the two predicted forms (collapse falsified).
- **VALIDATE** if best alternative ≤5% vs PH at both regimes.
- **GREY** otherwise (5–15%): HE13 stands, fixed order demoted to
  within-band; the exact margin is reported.
- Marginals are booked on-segment only: B/D marginals never multiplied across
  segments; locality levers max()-booked within the probe segment (Law-2);
  no marginal crosses a workload or baseline (iron rule).

Raw data: `phase7/raw/p7ord_runs_{32mb,dram}_s{1,2}.csv` +
`p7ord_sinks_{32mb,dram}.txt`. Harness:
`experiments/benchmarks/p7ord_comp.c`; analysis:
`experiments/benchmarks/p7ord_analyze.py`.

---
## AMENDMENT 1 (dated 2027-01-01, AFTER a preliminary look at the first booked
## sessions, BEFORE any decision rule was applied and BEFORE the deciding
## re-measurement — logged with reason)

**Confound found (rotation-invariant arm adjacency):** with NARM=10 and
rotation `a=(v+r)%NARM`, arm PN (index 9) runs immediately after arm PB
(index 8) in EVERY rep of every session. PB is PH + a prefetch-32 staging
pass that touches the ENTIRE ph working set PN will touch. In the warm pass
(no scrub between arms) this systematically warms PN's cache state; the
rotation decorrelates drift but not this fixed adjacency. Evidence from the
pre-amendment booked sessions (quarantined as
`p7ord_runs_*_PREAMEND_adjacency_confound.csv`, NOT decision-grade):
PN/PH warm = 0.723 [0.675,0.775] at 32 MB but PN/PH cold (per-arm scrubbed,
confound-free) = 1.497, and at DRAM PN/PH warm = 1.248 (PN loses even with
the warm-boost). The warm-side PH-vs-alternative comparison is therefore not
decision-grade. Note: C4's own warm rotation has the same flaw class (arm C
warms arm D immediately before it), so C4's warm "batch after deletion
0.93-0.98x" is also a warmed-predecessor reading; its cold reading
(0.53-0.60x) is confound-free.

**Amendment:** the warm pass becomes SELF-WARM-THEN-TIME: for every timed
warm rep, the SAME arm runs once untimed immediately before its timed run.
Every arm's timed warm state is then its own steady state — deterministic,
predecessor-independent, uniform across all 10 arms. Cold pass UNCHANGED
(256 MB scrub before every timed cold rep; already state-deterministic).
All other fixed configuration, arms, ladders, predictions, and the kill /
validate / grey rules are UNCHANGED. All four booked sessions are re-run
under the amended harness; the deciding data are the amended sessions
(`p7ord_runs_{32mb,dram}_s{1,2}.csv`), replacing the quarantined
pre-amendment ones under the same filenames. The pre-amendment numbers
remain on file as preliminary evidence and are disclosed in the report.

**Rationale for not treating the preliminary warm number as the verdict:**
applying the kill rule to an adjacency-confounded ratio would book a
measurement artifact. The amendment is logged before the deciding
measurement and applies uniformly to all arms (no arm is favored).
