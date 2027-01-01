# P7-C-R2 — Composition design: representation + compression + SIMD for T2 analytics kernels

**Worker:** P7-C-R2 (Phase 7 composition/audit researcher lane).
**Date:** 2027-01-01.
**Assignment:** from P7-xd5 (quantization 2–4× bandwidth-bound; fusion ×
quantization sub-multiplicative) and the audited compressed-execution ≈2×
result, (1) design the composed representation story for T2 analytics
kernels, (2) identify the shared memory-traffic budget that makes gains
non-multiplicative, (3) propose the single cheapest experiment that would
falsify the composed band. Use the composition model; never multiply
unrelated numbers.
**Compliance:** no git commands used. This is my ONLY report file. Code and
raw outputs: `experiments/composition/budget_compose.py` (run), and
`experiments/benchmarks/c_r2_budget_falsifier.c` (staged, pre-registered,
compile-checked, NOT run) + `phase7/raw/p7-c-r2_budget_compose_output.txt`.

---

## 0. Deconfliction header (greps over FINDINGS_MAP.md, phase4–6 DBs, phase7/reports/)

- **The quantization/compression composition lane is open.** Greps for
  `quantiz|int8|FastLanes|PFOR` over `phase7/reports/` return only P7-ds3
  (no quantization content), P7-isa4 (instruction- *set* compression — a
  different mechanism), and P7-xd5 itself (the donor this report consumes).
  The P7-comp1..5 series contains **zero** compression coverage.
- **Relationship to P7-xd5:** xd5 measured and banded the levers (its §3
  quantization band, §1 fusion band, §6 sub-multiplicativity datum). This
  report does not re-log them; it does the composition-design step xd5's
  TOP-3 called for and adds the campaign-side account arithmetic.
- **Relationship to the phase-6 composition model:** I do not edit
  `phase6/hypergraph/composition_model_v2.py` (append-only discipline; C4's
  amendment stands). I run it as-is, and supply a same-account composition
  helper (`budget_compose.py`) that the model lacks: the v2 model composes
  *disjoint-account* components by product, which is legal; it has no
  mechanism for levers that debit the **same** traffic account. §3–§4 is
  that mechanism. A follow-up may port the helper into the model as an
  `analytics_scan_t2` profile — proposed, not done.
- All numbers below carry evidence labels; T1/T2/T3 kept separate (AGENTS.md).

## 1. Inputs (each priced on its own workload class — the iron rule)

| # | Anchor | Value | Class | Evidence |
|---|---|---|---|---|
| I1 | Compressed execution, real BI (38 queries), query-agnostic layout, honest same-hardware effect | **2.02× geomean**; 1.5–3× band; 26% of queries regress | **T2-analogous suite** (measured on GPU; work-reduction component transfers) | [AUDITED — phase3/lane_compressed_execution.md §6, FINDINGS_MAP line 30] |
| I2 | Quantization-as-representation, bandwidth-bound phases | **2–4×** | third-party, bandwidth-bound phases (LLM decode, int8 NLP) | [MEASURED — P7-xd5 §3] |
| I3 | int8 composed ON TOP of fused (Inductor+oneDNN) baselines | **1.3–1.6×**, not the ~2.4–5.6× product | third-party NLP suites | [MEASURED — P7-xd5 §6] |
| I4 | Fusion (producer-consumer, no materialized intermediate) | **1.15–1.4×** single-core end-to-end | third-party suites (TorchBench/HF/TIMM geomeans) | [MEASURED — P7-xd5 §1] |
| I5 | batch × compression | **1.007× (neutral)** | campaign, two kernels | [MEASURED — D7, FINDINGS_MAP line 25] |
| I6 | Layout-unlocks-SIMD; representation switch (chain→CSR) on the hash-join | interaction **1.45×**; representation **9.27×**; +SIMD 1.50× | **T1** (chained baseline — NOT a T2 number) | [MEASURED — phase4 §1, C5 §1] |
| I7 | Portfolio vs FAIR open-addressing baseline on the same class | **0.38–0.80× (negative)** | **T1** hash-join probe | [MEASURED — C4 §5.3] |
| I8 | Probe workloads are miss-throughput-bound; residency ≠ latency-binding | — | regime law | [MEASURED — C4 §5.4, L7] |
| I9 | Work deletion (perfect-hash probe deletion) composes multiplicatively *forward* | 4.33–4.82× total vs fair OA (32 MB), 2.45× DRAM | **T1**, dense-domain predicate | [MEASURED — C4 §4] |
| I10 | Phase-4 T2 portfolio estimate | **~5–7×**, gap to 10× ≈ 1.4–2× | T2 | [MODEL — phase4/SYNTHESIS.md §4] |

Iron-rule audit of the two places products were taken across workloads:
- I10's ~5–7× multiplies I6 (5.46×, measured on the T1 hash-join kernel
  against a *pointer-chained* baseline) with I1 (2×, measured on the BI
  suite) and D7's neutrality. That is exactly the cross-workload product the
  iron rule forbids, and C4's I7 shows the direction of the error: against a
  *fair* baseline the layout portfolio term can be ≤ 1. The T2 fair-baseline
  price of the representation lever **is** I1 (2.02×) — I6's 9.27× is the
  chained-baseline price and must never enter a T2 product. §4 recomputes.
- I3's sub-multiplicativity: the naive expectation (I2 × I4 ≈ 2.4–5.6×)
  multiplies a standalone quantization band with a standalone fusion band
  measured on *different* workloads; the composed measurement (1.3–1.6×) is
  the honest one. §3 explains why this is structural, not noise.

## 2. The composed representation story for T2 analytics kernels

Five stages, each gated by a measured law. The design principle throughout:
**book every lever against the account it actually debits, and compose
accounts by sum-of-bytes, not by product of speedups.**

**Stage 0 — regime gate (L7).** Classify each T2 phase: dependent-chase
(latency-bound), miss-throughput (random independent accesses, C4's probe
regime), or bandwidth-stream (sequential scan). Only the last two have a
traffic budget to spend at all. A representation change on a chase-bound
phase buys ~nothing (I8); on those phases the only legal levers are the
latency family (batch/prefetch/TLB, composed by max() per the saturation
law) and work deletion (I9).

**Stage 1 — representation switch, priced against the FAIR baseline.** The
representation multiplier is real (I6: 9.27×) but its *measured* value
depends on the baseline it replaces. T2's honest baseline is a modern
columnar engine, not a pointer chain; the audited fair-baseline price of
moving to a compressed columnar representation is I1: **2.02× geomean**,
1.5–3× band, with 26% of queries regressing. The regression tail is part of
the anchor, not noise to be averaged away: it is the signature of the
per-query sort-order precondition (phase3 lane §5) and it bounds the
non-traffic share of the account (§3).

**Stage 2 — compression/quantization: the bytes lever.** int8/int4 codes +
dictionary + per-block scale, laid out FastLanes/ALP-class so in-loop decode
is ≥40 values/cycle (nearly free — phase3 lane §4 [ACADEMIC, PROVEN-lineage]).
Effective bytes/element ratio q ≈ 2–8. On a T2 fair baseline this lever is
*the same lever as Stage 1's tail* — I1 already includes it. Its **marginal**
on top of an already-compressed engine is what the naive portfolio
double-books (§3, F1a).

**Stage 3 — SIMD, booked only on the residual compute.** SIMD-after-layout
is 1.50× on the T1 class (I6) and layout *unlocks* it (interaction 1.45×,
Law-1 ordering rule) — but under Stage 2, narrow codes widen the effective
lane count for free (a u16 code stream is 8-wide NEON vs 2-wide u64): most
of Stage 3's gain is already inside Stage 2's q. Book SIMD's marginal only
on the residual non-traffic term: suite-level v ≈ 1.0–1.2× (E3.0b census:
32.7% of dense-numeric time SIMD-able [MEASURED]).

**Stage 4 — account arithmetic (the composition rule).** Compose by
sum-of-bytes per unit of output:

  T = s_c + b_in + b_mid + b_idx  (normalized cycle account of the phase)
  S_composed = 1 / ( s_c/v + (b_in + b_idx)/q + b_mid·0 )

with s_c the non-traffic (decode/issue/branch) share, b_in the base column
stream, b_mid the materialized intermediate, b_idx index/pointer traffic;
q debits b_in+b_idx, fusion deletes b_mid, SIMD v divides the residual
compute. **Never multiply two levers that debit the same account term** —
their product double-books the overlap bytes. Across *disjoint* accounts
(traffic vs latency vs work-existence) the product is legal (C4's forward
multiplication of work deletion is the measured precedent, I9).

## 3. The shared memory-traffic budget — what exactly is shared, and why gains are non-multiplicative

**The budget is not "memory traffic" wholesale. It is the per-component
byte account of a phase — and the shared portion is the overlap of the
byte sets that two levers both claim to remove.**

- Quantization's measured band (I2: 2–4×) prices the bytes it saves
  *wherever they are* in the account — including intermediate tensors.
- Fusion's measured band (I4: 1.15–1.4×) prices the *deletion* of the
  materialized intermediate — the same bytes quantization claimed savings
  on.
- The product I2 × I4 therefore counts the overlap bytes' removal **twice**.
  The measured I3 (1.3–1.6× vs 2.4–5.6×) is the audit of that double-
  booking, and the mechanism needs no interaction term at all: on an
  already-fused baseline the traffic term is smaller, so the *marginal* of
  any further bytes-lever shrinks by shared-account saturation.
  `budget_compose.py` reproduces the band shape from the two-layer account
  (s_c = 0.35, q_eff ≈ 4.3, f = 1.5–2.0 ⇒ marginal 1.59–1.74×, against the
  measured 1.3–1.6×) — [MODEL, calibrated to I3 MEASURED].
- The same account reading unifies three other measured anchors:
  - I5 (batch × compression = 1.007 neutral): batch hides the latency of
    the very lines compression shrinks — after compression there is less
    latency left to hide. Overlap ≈ 1 ⇒ neutral.
  - I6 (layout → SIMD superadditive, 1.45×): layout changes the *regime*
    (dependent serial loads → independent contiguous streams), which is a
    different account from lane width; disjoint debits ⇒ super- rather than
    sub-additive.
  - I7 (portfolio ≤ 1.0× vs fair OA): the portfolio's per-probe traffic is
    2–3× the OA probe's (3+ lines vs 1.25, C4 §5.3) — a *debt* on the same
    account. The budget view predicts the sign flip that the loaded-session
    protocol had hidden.
- **The floor.** Because every bytes-lever only shrinks the traffic terms,
  the composed family saturates at the phase's non-traffic floor
  **S_max = 1/s_c**. Speedups measured in the traffic-bound regime (I1–I4)
  carry no information about s_c except through their own magnitude — which
  is why calibration (§4) and a falsifier (§5) are needed rather than more
  literature.

**One-sentence answer to the assignment:** the shared budget is the
**DRAM bytes moved per unit of suite output** (decomposed into base-stream,
intermediate, and index bytes); quantization debits it per element, fusion
debits it per materialization, layout debits it per line — and because all
three measured bands were taken while this account was the binding
resource, pairwise composition on one phase is a **byte-account sum capped
at 1/s_c**, with products double-booking the overlap and max() under-booking
disjoint components.

## 4. The composed band for T2 analytics kernels

Calibration (`budget_compose.py`, raw output archived): anchor I1 = 2.02×
with compression acting on the q-targeted bytes (b_in + b_idx = u) gives,
per (q, φ) with φ = b_mid share:

| q (bytes/element) | φ = 0.05 → s_c (floor 1/s_c) | φ = 0.15 → s_c (floor) |
|---|---|---|
| 3 | 0.193 (5.2×) | infeasible (s_c < 0.15) |
| 4 | 0.277 (3.6×) | 0.177 (5.7×) |
| 6 | 0.344 (2.9×) | 0.244 (4.1×) |
| 8 | 0.373 (2.7×) | 0.273 (3.7×) |

Plausibility filter [pre-registered]: calibrations with s_c < 0.15 are
rejected — a near-pure-traffic account cannot produce I1's 26%
query-regression tail under a query-agnostic layout. This leaves
φ ≤ 0.15 as the live region for T2 columnar pipelines (late
materialization keeps b_mid small; φ ≈ 1 is the ML-tensor regime where xd5's
I3 was taken).

Composed T2 band (compression 2.02× + fusion deleting φ + SIMD v = 1.0–1.2
on residual, by account sum):

> **T2 composed representation+compression+SIMD band: ≈ 2.3–3.3× suite
> geomean** (φ ≤ 0.15; central ≈ 2.9×), floor-capped at 1/s_c ≈ 2.7–5.2×.
> The only φ = 0.25 escape (q = 8 ⇒ 4.1–4.6×) is flagged for F1b below.
> The naive product of the booked bands would claim ≈ 4.2×
> (2.02 × 1.4 × 1.5) and the fully-naive stacking ≈ 6× — both illegal.

Consequences:
- **Against Phase-4's T2 estimate (I10, ~5–7×):** the estimate over-books
  the representation family by multiplying a T1-kernel layout+SIMD number
  with a suite-level compression number. The account-corrected
  representation-family contribution to T2 is **~2.3–3.3×**, not ~2× ×
  5.46×. The remainder of the phase-4 T2 gap to 10× must come from
  *different accounts*: work deletion (I9 — but its dense-domain predicate
  bounds its suite share; I1's own audit shows the per-query-workload
  precondition is expensive) and latency-family levers on chase segments.
  This report's claim is scoped: it re-prices **this family only**; it does
  not settle the whole T2 portfolio.
- **The 10× question:** the representation/compression/SIMD family is
  bounded by its non-traffic floor and cannot reach 10× on T2 analytics
  kernels on its own; 10× in this lane exists only as T1 regime changes
  against unfair baselines (I6) or sub-linear work (per-query-sorted RLE,
  GPU-measured only — phase3 lane §6).

## 5. The single cheapest experiment that would falsify the composed band

**F1 — the traffic-budget falsifier. One program, four arms, one day,
staged and pre-registered: `experiments/benchmarks/c_r2_budget_falsifier.c`
(compile-checked; NOT run — the decision rule below is registered before any
measurement, per campaign discipline).**

Design: filtered-aggregate scan over one column, 2^25 rows (256 MB, DRAM
bandwidth-stream regime) plus an L1-resident control (2^14 rows, 128 KB).
Four arms, byte accounts measured from the layout, no free parameters:
E64 (early-materialized u64, 12 B/row) · E16 (early u16, 6 B/row) ·
L64 (late-materialized u64, 8 B/row) · L16 (late u16, 2 B/row). Exact u16
value domain disclosed; sinks (exact sum + hit count) fail-closed on every
rep; seed, order rotation, scrub, taskpolicy-utility CPU-time-primary
protocol all inherited from the c4/c2 harness lineage.

Pre-registered decision rule (registered here, before measuring):
- **F1a — account arithmetic:** each measured ratio S(E16/E64), S(L64/E64),
  S(L16/L64) must fall within ±20% of its byte-account prediction (deflated
  by the L1-control floor). Outside ⇒ the byte-account sum is falsified
  (hidden costs: in-loop decode not free, write-allocate traffic, TLB) and
  the §4 band collapses with it. This is the core test: the model predicts
  the composed L16/L64 ratio tracks the *account sum* (≈4× traffic-wise,
  deflated by s_c) — not the product of the standalone bands (which here
  would over-claim) and not max() (which here would under-claim).
- **F1b — band ceiling:** S(L16/L64) at DRAM ≤ 3.5×. Above that, s_c < 0.15
  on T2-representative kernels and the §4 plausibility filter was wrong:
  the composed band is under-stated and must be widened (the φ = 0.25/q = 8
  corner becomes live).
- **F1c — mechanism:** in the L1-resident control every ratio vs its u64
  late arm must be ≤ 1.15×. If quantization still wins > 1.15× with no
  traffic budget to spend, quantization is not (only) a traffic lever as
  modeled — the shared-budget interpretation of I1/I2/I3 is falsified even
  if the speedups themselves stand.

Why this is the *cheapest* falsifier: it reuses the c4_comp.c harness
discipline (the sink gate, rotation, scrub are already debugged on this
machine), needs no new data source, no PMU access (EV-2 remains
environment-blocked), and each of F1a–F1c alone kills a distinct load-bearing
claim of the band. Predicted outcomes if the model is right: F1a holds,
F1b holds with margin, F1c holds at ≈1.0×.

## 6. What this report does NOT claim

- No cross-workload product is taken anywhere: I6's T1 numbers never enter
  the T2 band; I1 (suite-audited) is the only T2-class anchor, and the
  third-party I2–I4 enter only as band context and consistency targets.
- The 2.3–3.3× band is a MODEL band calibrated on one audited suite datum
  plus a plausibility bound — it is falsifiable by F1 and should be treated
  exactly as the model's other `_pending` items are.
- The falsifier is staged, not run; no measurement is claimed.
- No git commands were used; this file is append-only with respect to prior
  conclusions (I10's re-pricing is an amendment, argued in §4, not a silent
  edit).

## Provenance

- Donor anchors: P7-xd5 §1/§3/§6; phase3/lane_compressed_execution.md §4–§6
  (AUDITED); C4 §4–§5 and C5 §1–§3 (MEASURED, T1); phase4/SYNTHESIS.md §1/§4;
  FINDINGS_MAP lines 25/30/38; composition_model_v2.py (run as-is, output in
  session transcript; hashjoin profile shows measured-only 2.06× DRAM).
- Code: `experiments/composition/budget_compose.py` (run; deterministic).
- Raw: `phase7/raw/p7-c-r2_budget_compose_output.txt`.
- Staged: `experiments/benchmarks/c_r2_budget_falsifier.c` (compile-checked
  with Apple clang `-O2 -arch arm64`, not executed).

---

## TOP-3 ranked findings

1. **The shared budget has a precise form: the per-component byte account
   (base-stream + intermediate + index bytes per unit of output), and
   non-multiplicativity is exactly the double-booking of overlap bytes —
   quantization's measured savings on intermediates that fusion deletes.
   In byte-account form the campaign's scattered neutralities and
   superadditivities unify: batch × compression neutral (D7, 1.007),
   quantization-on-fused 1.3–1.6× vs 2.4–5.6× product (xd5 §6), layout→SIMD
   superadditive 1.45× (disjoint accounts). The composition rule for
   same-account levers is the account sum; products are legal only across
   disjoint accounts; everything floors at the phase's non-traffic share
   1/s_c. [MODEL, calibrated on I3 MEASURED]**
2. **The composed representation+compression+SIMD story for T2 analytics
   kernels prices at ≈2.3–3.3× suite geomean (central ≈2.9×), not the
   ~4.2× naive product nor Phase-4's implied ~6× stacking — the family's
   honest T2 contribution is the audited 2.02× plus only a marginal
   fusion/SIMD remainder, because they debit the same account. Phase-4's
   ~5–7× T2 estimate is over-booked on this family by a cross-workload
   product (T1 hash-join 5.46× × suite compression 2×); the T2 gap must be
   closed from the work-deletion and latency accounts instead. [MODEL —
   audited-anchor-calibrated, falsifiable]**
3. **The single cheapest falsifier (F1, one day, staged and
   pre-registered in `experiments/benchmarks/c_r2_budget_falsifier.c`)
   measures the byte-account arithmetic directly: four arms (early/late
   materialization × u64/u16), DRAM + L1-resident, with three independent
   kill conditions — account-sum deviation ±20% (F1a), composed ceiling
   3.5× (F1b), and a no-traffic-budget L1 control at 1.15× (F1c). If the
   L1 control shows quantization winning with nothing to spend, the
   shared-budget interpretation of the entire quantization lane dies even
   if its speedups stand. [PRE-REGISTERED, not run]**
