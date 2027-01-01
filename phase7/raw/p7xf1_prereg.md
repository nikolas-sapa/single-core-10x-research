# P7-X-F1 preregistration — protocol amendments logged BEFORE any measurement

**Date:** 2027-01-01 (all amendments below logged before the first timed rep).
**Experiment:** F1, the composed-representation falsifier pre-registered in
`phase7/reports/P7-C-R2.md` §5 with staged source
`experiments/benchmarks/c_r2_budget_falsifier.c` (compile-checked, never run).
**This file logs the standing-protocol amendments applied to the staged harness
BEFORE measurement, and the analysis plan. The DECISION RULE ITSELF (F1a/F1b/F1c
thresholds) is unchanged from P7-C-R2 §5 and is NOT amended.**

## Amendments (all logged pre-measurement, applied uniformly to all arms)

- **A1 — Unified same-body flag-toggled arms (P7-X-GALLOP G5 standing rule).**
  The staged file hand-wrote four loop functions; Apple clang -O2 codegen
  swings of ±2.5× between same-algorithm bodies can exceed the claimed
  effects. The run harness replaces the four bodies with ONE kernel body in
  which arm identity is selected by volatile runtime flags (`g_width` ∈ {2,8},
  `g_late` ∈ {0,1}) read once per call into locals. All four arms execute
  byte-identical machine code; any codegen handicap applies to every arm.
  Per-row byte accounts are unchanged (E64 12, E16 6, L64 8, L16 2 B/row).
- **A2 — ABBA-interleaved blocks (P7-G26-1).** 7 blocks/session; each block
  runs the 4 arms in forward order (0,1,2,3) then reverse (3,2,1,0) — the
  4-arm mirror generalization of the ABBA quartet, cancelling linear drift
  exactly per block. Analysis uses within-block paired log-ratios (2 per arm
  pair per block → 14 pairs/comparison/session). No seed-shuffled ad-hoc order.
- **A3 — Self-warm-then-time in the L1-resident control (P7-X-ORDER
  Amendment 1).** The staged harness skips the scrub in l1 mode and runs arms
  back-to-back warm — exactly the fixed-adjacency hazard that fabricated a 38%
  effect in X-ORDER. In l1 mode each arm now runs UNTIMED immediately before
  its own timed rep (predecessor-free warm state).
- **A4 — Per-arm scrub in the DRAM regime.** The staged harness scrubs once
  per rep, before the first arm of the rotation; arms in later rotation
  positions inherit LLC state from their predecessor. The run harness scrubs
  (256 MB xs64 fill) immediately before EVERY timed DRAM execution, making the
  pre-execution cache state identical (cold) for every arm regardless of
  position. No sleep-based pacing is used anywhere (P7-G26-5: pacing sleeps
  measure thermal history, not mechanism).
- **A5 — Layout-stratified binaries (P7-G26-6).** K=3 binaries of the SAME
  source: v0 plain `-O2 -arch arm64`; v1 `-O2 -falign-functions=64`; v2
  `-O2 -falign-loops=32` (+ padding translation unit shift if a flag is
  unsupported). Every F1a/F1b/F1c verdict must hold per-variant; a claim whose
  per-variant band crosses its threshold is reported as layout-band-limited,
  not adopted. (Per G26 this is optional for ≥2× claims; adopted here anyway
  because F1c's threshold, 1.15×, sits in the 10–50% band where the lottery
  lives.)
- **A6 — Load gate.** 1-min loadavg < 12 at every launch (campaign quiet-bar);
  wall and CPU time recorded per rep; wall/CPU divergence checked per rep as
  the co-tenant-injection guard (E-EV2S precedent). Sessions violating the bar
  are archived INVALID and re-run.
- **A7 — Statistics.** Paired log-t intervals only (df = pairs−1), per session
  and pooled across 2 sessions; no percentile bootstrap (P7-G26-3). Sessions:
  2 independent sessions per regime per variant, time-separated, ratio-only
  cross-session comparisons (P7-G26-5).
- **A8 — Sink gate (unchanged, made explicit).** Exact u64 sum of mix(v) over
  matches + match count must equal the E64 warm-up reference on EVERY timed
  rep of EVERY arm in BOTH regimes; any mismatch fails the session closed.

## Amendments logged after the smoke test, BEFORE any booked session

The l1 smoke passed (sinks clean); the dram smoke exposed a regime problem:
with the staged 1-element-row kernel, L16 ≈ L64 (Δ < 0.5%) and E64/L64 ≈
1.09× at DRAM — the streaming bytes are effectively free and the kernel is
compute-bound (s_c ≈ 0.93), NOT the "DRAM bandwidth-stream regime" the staged
design names. The following are logged before any booked session:

- **A9 — Three kernel FORMS, one program, all pre-registered here.**
  - `uni` (PRIMARY): the staged semantics (per-element mix sink, 1-element
    rows) in the A1 unified flag-toggled body. F1a/F1b/F1c verdicts are taken
    on this form only.
  - `spec` (SECONDARY, codegen control): the staged file's four specialized
    loop functions verbatim, same protocol. Diagnoses whether any uni-form
    verdict is a unified-body codegen artifact. Never merged into primary
    verdicts; reported beside them.
  - `wide` (DIAG, regime probe): rows of W=8 elements; selectivity still 25%
    by row ((r&3)==0); row aggregate = XOR of the 8 elements, sink = exact
    sum of mix(row XOR) over selected rows — identical across all four arms
    by construction (E arms materialize the raw 8 elements of each selected
    row into T and recompute the identical sink in phase 2). Byte accounts
    per row: E64 = 64+16+16 = 96 B, E16 = 16+16+16 = 48 B, L64 = 64 B,
    L16 = 16 B — the SAME account ratios 2.0 / 1.5 / 4.0 as staged. Never
    merged into primary verdicts (E-EV2S DIAG precedent). Its purpose: test
    whether ANY scalar compiled filtered-aggregate on this machine can enter
    the bandwidth-stream regime the §4 band presumes.
- **A10 — F1a prediction form refined (parameter-free, per-arm floors).** The
  staged text says predictions are the byte ratios "deflated by the
  L1-control floor". Refined to use each arm's OWN measured L1 floor:
  with c_a = arm a's L1-mode CPU geomean and d = (t_DRAM(L64) − c_L64)/b_L64
  (ms per accounted byte-row unit, anchored on the L64 DRAM cell),
  S_pred(a/b) = (c_a + b_a·d)/(c_b + b_b·d). No free parameters. PASS iff
  each measured ratio is within ±20% of S_pred. (With a shared-s reading the
  numbers are nearly identical; the per-arm form is strictly fairer to the
  early arms' extra phase-2 compute.)
- **A11 — MDE honesty rule (P7-G26-2 applied to the falsifier itself).** If
  the measured traffic term is so small that every prediction collapses to
  within the n=14 paired MDE (≈18%) of 1.0, the falsifier is declared
  VACUOUS-FOR-THE-BAND (it cannot distinguish the account model from its
  alternatives), the regime-gate failure is reported as the primary finding,
  and no claim about the 2.3–3.3× band's magnitude is booked from this
  harness either way.

## Analysis plan (fixed before measurement)

1. Per variant × regime × session: 14 within-block paired log-ratios per
   comparison C1 = t(E64)/t(E16) (account 2.0), C2 = t(E64)/t(L64) (account
   1.5), C3 = t(L64)/t(L16) (account 4.0). Report geomean ratio + 95% log-t CI.
2. **F1a:** the byte-account prediction for each comparison, deflated by the
   L1 control with NO free parameters: anchor on L64. Let c = L1-mode CPU
   geomean of L64 (non-traffic floor), and d = (t_DRAM(L64) − c)/8 (ms per
   accounted byte-row unit, from the DRAM L64 cell). Prediction for
   S(a/b) = (c + b_a·d)/(c + b_b·d) with {b} = {12, 6, 8, 2}. PASS if each
   measured ratio lies within ±20% of its prediction.
3. **F1b:** S(L16/L64) = C3 at DRAM ≤ 3.5× (per variant).
4. **F1c:** in l1 mode, every arm ratio vs L64 (E64/L64, E16/L64, L16/L64)
   ≤ 1.15× (per variant).
5. Verdicts: each of F1a/F1b/F1c KILLS the composed band independently, per
   P7-C-R2 §5. Predicted-iff-model-right: F1a holds, F1b holds with margin,
   F1c ≈ 1.0×.

## Launch record

- **A12 (logged 17:39–17:44, during the s3 booking, before any s3 data was
  analyzed):** a third, time-separated session (s3) per cell was added after
  s1/s2 ran back-to-back (17:37–17:38) — session-independence check per
  P7-G26-5. Pooled analysis n = 42 paired log-ratios per comparison (3
  sessions × 14). s1/s2 verdicts and s3 verdicts agree (see analysis output);
  one s3 spec/v2 DRAM cell absorbed a visible co-tenant burst (~20 ms on all
  arms) with paired ratios unaffected — the ABBA pairing working as designed.
- Binary hashes (sha256): v0 39c61e92…, v1 a341c106…, v2 ca2a75f8…
  (full: `p7xf1_binary_hashes.txt`; rebuild command in f1_run.sh).
- All 54 launches under 1-min loadavg < 12 (6.3–10.9 at launch; loadavg
  recorded per rep in every CSV). Two runner attempts failed before any
  measurement (exit 127/66 — shell cwd/quoting bugs, no sessions booked);
  the corrected runner booked the remainder.
- Smoke tests (never booked, used only for sink verification and the A9
  regime discovery): `/tmp/f1_smoke_*.csv`, not archived as evidence.
- Booked raw CSVs: `phase7/raw/p7xf1_{form}_{variant}_{mode}_{s1|s2|s3}.csv`
  (54 files). Analysis: `experiments/composition/f1_analyze.py` (run;
  deterministic) → `phase7/raw/p7xf1_analysis_out.txt`.
