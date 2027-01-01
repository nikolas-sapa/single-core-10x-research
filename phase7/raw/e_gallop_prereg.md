# E-GALLOP — PRE-REGISTRATION (stated before any measurement)

**Runner:** P7-X-GALLOP (Phase 7). **Mission:** falsifier for P7-alg2 / OA-2
("galloping: 1.3–2× on sorted-intersection and natural-run-merge segments with
skewed gap distributions; ~1.0–1.1× on uniform random; insurance ~0").
Implements the OA-2 "cheapest falsifier" spec verbatim, extended to a
crossover sweep.

This file is written BEFORE the harness is built and before any timing number
exists. It fixes the decision rule so the verdict cannot be fitted post hoc.

## Design point (fixed before measurement)

- u32 sorted arrays, unique elements, 2^20 elements in the LARGER list
  (4 MB — L2-boundary on the M3, the regime where the claim was made).
- Two operator families, both measured as standalone kernels over the same
  dataset family:

  **A. Sorted-set intersection** (`intersect`), arms:
  - `A1 std::set_intersection` — the stdlib two-pointer linear scan
    (the real baseline: stdlib does NOT binary-search; this is the arm
    OA-2 must beat to matter).
  - `A2 fixed-binary` — SvS-style: for every element of the smaller list,
    one binary search into the larger (upper_bound).
  - `A3 gallop` — galloping search: for every element of the smaller list,
    exponential search forward from the current cursor in the larger list
    (gallop 1,2,4,... then bounded binary search back). Smaller-list-driven
    like A2; the ONLY difference from A2 is probe schedule.

  **B. Natural-run merge** (`merge`), arms:
  - `B1 std::merge` — plain linear merge (Timsort's fallback merge).
  - `B2 gallop_merge` — Timsort-mode one-way galloping merge: linear
    compare loop; when one run wins MIN_GALLOP=7 consecutive comparisons,
    switch to exponential search on the other run for the next cut point.
    (This is the exact mechanism OA-2 claims; 7 is Timsort's constant.)
  - `B3 oneshot_bin_merge` — one binary search to locate the short run's
    position in the long run, then one plain merge of the overlap region
    (the classic "merge with binary search" competitor; if THIS matches
    gallop_merge, galloping's adaptivity is not needed, only any
    sub-linear search is).

- Dataset family (all sorted, distinct u32, seeded splitmix64):
  - `unif_r{1,8,64}` — two independently drawn random subsets of
    universe 2^24, length ratio 1:1 / 8:1 / 64:1. Natural overlap fraction
    (measured and reported, ~1% at 1:1). The "uniform random" insurance
    case is `unif_r1`.
  - `ovl_p{0.001,0.01,0.05,0.2,0.5}_r1` — overlap fraction p of the
    smaller list guaranteed inside the larger (hit positions drawn
    uniform-random), remainder random non-matching. Mean hit-gap in the
    larger list ≈ 1/p for hits + misses mix; this sweep IS the crossover
    scan (gap density from dense to sparse).
  - `skew_p{0.01,0.2}_r64` — ratio 64:1 with the same two overlap levels:
    the Lemire shape (r64) at both regimes.
  - `blocky_p0.1_r1` — hits placed in geometrically-distributed bursts
    (heavy-tailed gaps): gallop's favored input per the mechanism claim.
  - `merge_natural_r{8,64}` — the smaller run is a contiguous random
    slice interleaved into the larger run's range at every element
    (maximally interleaved: gallop should NOT fire); and
  - `merge_presorted_k{1,8}` — larger run built from `k`-element
    displacement bursts on a sorted array (mild disorder → long winning
    streaks → gallop MUST fire; k=8 is the "95%-presorted" case the
    OA-2 falsifier names).
- All arms see BYTE-IDENTICAL datasets within a session; input generation
  is outside all timed regions. Buffer-warming identical (one untimed
  pass of arm 1 before reps).

## Decision rule (fixed before measurement)

Primary metric: CPU time (`CLOCK_PROCESS_CPUTIME_ID`) ns per output-relevant
element (intersection: ns per larger-list element; merge: ns per total
element). Wall time recorded secondary. Paired per-rep ratios arm/baseline
within session, same rep index. 7 timed reps per session × 2 sessions
(session B = separate process, different seed ⇒ different data).

- **OA-2 SUPPORTED** iff, in BOTH sessions:
  (i) `gallop` (A3) ≥ 1.30× over the BEST of {A1, A2} on at least one
  skewed config (any `skew_r64`, `blocky`, or `ovl_p0.001`) with 95% log-t
  CI excluding 1.0; AND (ii) `gallop` ≥ 0.87× (≤13% insurance) on
  `unif_r1`; AND (iii) `gallop_merge` (B2) ≥ 1.30× over the BEST of
  {B1, B3} on `merge_presorted_k8` with CI excluding 1.0; AND (iv)
  B2 ≥ 0.87× on `merge_natural_r1..64`.
- **FALSIFIED** iff in BOTH sessions: (a) no skewed config reaches 1.30×
  over the best plain arm, OR (b) insurance > 15% (A3 < 0.87× on `unif_r1`
  or B2 < 0.87× on the natural merges). OA-2's 1.3–2× band and its
  "insurance ~0" premise then both die; the lane closes at the OA-2
  falsifier's stated kill condition.
- **GRAY**: either condition met in only one session, or point estimates
  straddle the bars with CIs including them. Burden of proof stays with
  the claim.
- Secondary honesty metric: the actual 2× claim — if SUPPORTED but the
  best skewed ratio is < 2.0×, report band as measured (e.g. 1.3–1.6×),
  not the paper's band.

## Crossover pre-registration (predicted before measurement)

The mechanism cost model: linear scan pays O(gap); gallop pays
O(log gap) per hit + O(1) per miss overhead + branch mispredicts on the
gallop loop. PREDICTIONS (stated now):
1. Crossover between gallop and linear scan on the `ovl_p*` sweep lies
   between mean-gap 16 and 64 (i.e., p between ~1.5% and 6%): below it
   linear wins, above it gallop wins, monotone in p.
2. At ratio 64:1, fixed-binary (A2) loses to gallop (A3) at ALL overlap
   levels tested (binary search's log(2^20)≈20-step scan is the loser
   OA-2's mechanism targets) — gallop/A2 ≥ 1.3× somewhere in the sweep.
3. Insurance on `unif_r1` is < 10% (OA-2 claims "~0"): gallop's miss-side
   overhead is one compare + cursor advance per element.
4. On `merge_presorted_k1..k8`, gallop_merge beats plain merge and the
   win grows with k; on `merge_natural` it is within insurance bounds.
If predictions 1–4 hold in direction, the mechanism story (adaptive
exploitation of realized gaps) is confirmed at crossover granularity;
any flip is reported as a finding, not smoothed over.

## Protocol (fixed before measurement)

`taskpolicy -c utility` per process (D8/EV-1 clamp). One thread.
Compile: Apple clang++ -O2 -std=c++17 (campaign compiler; no -ffast-math,
no PGO). 2 untimed warm reps, then 7 timed reps per (arm × config).
Rep order circular-rotated across arms to decorrelate drift. Per-rep
fail-closed verification: every arm's output vector compared EXACTLY
against an independent oracle (std::set_intersection for family A —
the same code is both baseline and oracle; std::merge for family B).
Because oracle == arm 1, arm 2/3/B2/B3 outputs are additionally checked
against a SECOND oracle: a hand-written linear scan with different
control flow, plus sink-folded output checksum equality across all arms.
Any mismatch ⇒ rep discarded, process exits 2, no timing reported for
that config. Loadavg recorded per launch; sessions rejected if
loadavg > 12 (quiet-machine bar) — CPU time is primary so a hot machine
biases toward the null, never the claim. No git commands.
Raw → `phase7/raw/e_gallop_s{A,B}.csv`; this prereg →
`phase7/raw/e_gallop_prereg.md` (written before build).

## ADDENDUM 1 (appended BEFORE any A5/B4 measurement; only smoke-run data inspected)

Smoke run exposed an ATTRIBUTION confound: on `m_alt` (win streaks
impossible, gallop can never fire) the gallop-merge arm beat std::merge
~2.4× — a loop-codegen effect, not the galloping mechanism. To separate
mechanism from loop shape, two same-code-style linear CONTROL arms are
added: **A5 `lin_ctrl`** (cursor-based linear intersection, identical
structure to A3 minus the gallop) and **B4 `lin_ctrl`** (the hand-written
linear merge, identical to the B2 linear mode minus mode/streak logic).
DECISION RULE AMENDED (tightened, never loosened): every occurrence of
"BEST of {A1, A2}" now reads "BEST of {A1, A2, A5}", and every
"BEST of {B1, B3}" reads "BEST of {B1, B3, B4}". Crossover statements
(prediction 1) likewise compare A3 vs A5. The first session-pair
(e_gallop_sA/sB.csv) is retained on disk as the stdlib-referenced
record; the CONTROL RUN (e_gallop_sA2/sB2.csv) is the primary evidence
for the verdict. Crossover prediction restated against the
like-for-like pair: A3 overtakes A5 when mean A-gap ≳ 8–64; below it
A3 ≤ A5 (gallop pays probe overhead with no payout).

## ADDENDUM 2 (appended BEFORE any unified-arm measurement)

The m_alt anomaly (gallop arm 2.4× faster than every other arm with
zero gallop firings, not reproducible when the same loop is compiled
standalone) isolates a CODEGEN confound: Apple clang specializes the
linear path differently depending on whether gallop branches are
present in the function body, and that codegen swing (~2.5×) is larger
than the claimed galloping effect. Arm-level comparisons vs stdlib or
vs separately-compiled linear controls are therefore NOT mechanism
evidence on this compiler. The attribution-critical comparison is the
UNIFIED ARM PAIR: one function body containing both the linear path
and the gallop path, with a runtime flag (volatile-loaded, immune to
constant folding) selecting which path executes after the shared
8-step prefix:
  - `uni_gallop` (A6/B5): flag ON — exhaustive-8 prefix then
    exponential search (intersection) / streak-triggered gallop
    (merge, MIN_GALLOP=7).
  - `uni_lin` (A7/B6): flag OFF — same shared prefix, then the linear
    scan continues to completion (intersection) / streaks never
    trigger (merge, threshold INT_MAX).
Both arms are the SAME machine code with different flag values;
branch predictor and icache state are identical by construction.
The delta between them IS the galloping mechanism, nothing else.

DECISION RULE (final, amends Addendum 1): the mechanism verdict is
made on the uni pairs ONLY:
  - Mechanism SUPPORTED iff uni_gallop ≥ 1.30× vs uni_lin on at least
    one skewed intersection config AND on at least one presorted-merge
    config (m_k* or m_cluster), with 95% log-t CIs excluding 1.0 in
    BOTH control sessions, AND uni_gallop ≤ 1.05× (≤5% insurance) on
    x_unif_r1 and on m_alt/m_nat (no-fire/low-fire cases).
  - Mechanism FALSIFIED iff in BOTH sessions uni_gallop ≥ 1.0 nowhere
    (never beats the identical-code linear), or insurance > 5%.
  - GRAY otherwise. Arm-level (stdlib etc.) results are reported as
    deployment context with the codegen caveat attached, and never
    used for the verdict.
Crossover (prediction 1) likewise read from the uni pair across the
ovl_p sweep and the m_k sweep. Sessions A3/B3 (new code) are primary;
A/B and A2/B2 are retained as the codegen-artifact record.
