# E-BDL2 — PRE-REGISTRATION (stated before any measurement)

**Runner:** E-BDL2 engine — automated-engine next iteration (Phase 7, report P7-C-R3).
**Session type:** PLAN + PROTOTYPE SKELETON. **No timing number exists yet.** This file
fixes every decision rule, lattice, and expected band BEFORE the harness in
`experiments/prototypes/e_bdl2/` is ever run with timing enabled. Any amendment must be
dated below, before the first timed rep (E-BDL-GEN precedent: `e_bdlgen_prereg.md`).

## Inputs (prior evidence, all T1 — one machine, one compiler, same-session paired)

| # | Anchor | Value | Source |
|---|---|---|---|
| A1 | Synthetic chase, pass K=8 (simple case) | 1.90x [1.50, 2.21] | phase7/reports/E-BDL.md §4 |
| A2 | Real hash-join probe, hand **branchy** issue/use K=16 | 1.47x [1.32, 1.87] | phase7/reports/P7-X-BDL-GEN.md §3 |
| A3 | Real probe, hand-predicated + pass (net vs naive) | 0.92–1.02 (NULL) | P7-X-BDL-GEN §3 |
| A4 | Predication alone vs naive | 0.49x [0.46, 0.62] | P7-X-BDL-GEN §3 |
| A5 | BFS: prefetch lever | 1.20x [1.10, 1.26] | P7-X-BDL-GEN §3 |
| A6 | BFS: every BDL-form arm | 0.95–1.09 (NULL) | P7-X-BDL-GEN §3 |
| A7 | champ5b SPRT rep saving vs fixed-5 | 56% (1144 vs 2575 reps) | phase7/reports/E-CH2.md |

Iron rule: none of A1–A6 may be multiplied with any other. Each E-BDL2 verdict is
measured on its own workload, same-session, paired. T1 labels only (one workload class,
one machine); no T2/T3 transfer claims.

## Arms (fixed before measurement)

Three reference kernels, unchanged from prior sessions:
1. **chase** (`e_bdl_chase.c` shape, branch-free chain) — regression gate for the pass;
2. **hash-join probe with key-match branch** (`e_bdlgen_hashjoin.c`, NBUK=2^18,
   POOL=2^21, NPROBES=2^20, 25% hits — E2c data exactly);
3. **BFS frontier expansion** (`e_bdlgen_bfs.c`, NV=2^18, DEG=4) — expected
   PATTERN-ABSENT (negative control).

Per kernel, arms = `{naive, canon}` (controls, as in E-BDL-GEN) + pass output at every
(K, guard) lattice cell (§Lattice). The `canon` control is mandatory: X-BDL-GEN §6.3
measured the canonicalization pipeline itself at 1.15x, so pass-vs-naive verdicts use the
pass's own control (`canonp`-style comparison), never the raw naive binary.

## Lattice (champ5b cells)

- **K ∈ {4, 8, 16, 32}** (campaign's measured best was 16; 4 and 32 are exploratory).
- **Guard ∈ {select, branchy, partial(M*)}**:
  - `select`: the E-BDL-GEN hand form (unconditional load + `select`) — expected loser
    at 75% miss rate (A4: 0.49x), included as the guard-synthesis negative control;
  - `branchy`: multi-block lane diamonds, key-match branch PRESERVED, no speculative
    payload loads (the A2-winning form, automated);
  - `partial(M*)`: hoist only the key load per hop, predicate only the payload load
    behind a profiled miss-rate gate M* ∈ {0.25 (measured hit rate), 0.5}; untested form
    (X-BDL-GEN §6.4) — the new hypothesis of E-BDL2.
- **Anchor cell** = `naive` binary (pass-off), constant for the whole session; anchored
  log-ratios exactly as E-CH2 (anchor re-measured every 5 pulls, interpolated between).

## Decision rules (fixed; identical to the E-BDL-GEN rules, reused so verdicts compose)

Statistics: 7 reps × 2 sessions ≥15 min apart = 14 paired observations per arm pair;
CPU time (`CLOCK_PROCESS_CPUTIME_ID`) primary, wall secondary; `taskpolicy -c utility`;
EV-1 QoS clamp in-process; D8 order rotation; one timed rep per process launch;
sink gate fail-closed on EVERY timed rep (bit-identical sink vs the naive sink).

- **WIN**  = median paired ratio ≥ 1.10 AND 95% log-t CI excluding 1.0.
- **NULL** = otherwise.
- **REJECT-BY-PASS** = the pass refuses the loop (blocker string logged, no binary).
- **PATTERN-ABSENT** = scanner classifies no load-fed address recurrence.
- **Session abort** = champ5b drift machinery (E-CH2 constants unchanged:
  δ=0.05, α=β=0.05, LN_A=+2.9444, LN_B=−2.9444, MAX_CELL_PULLS=12,
  MIN_PULLS_VERDICT=2, DRIFT_CONFIRM=0.15, DRIFT_ABORT_WINDOW=15). SPRT params are
  REUSED from E-CH2's pre-registration (not re-tuned) — they are measured constants of
  this machine/kernel class, and re-tuning them per-experiment is what the anchor
  retrofit exists to prevent.
- **Keep/reject (auto-discovery)**: KEEP a transformed loop iff WIN on the paired block;
  REJECT otherwise; a REJECT arm's binary is deleted from the candidate pipeline and the
  ledger row is permanent (append-only).

## Expected honest bands (pre-registered predictions, evidence-classed)

| ID | Prediction | Band | Class |
|---|---|---|---|
| P1 | branchy guard, hash-join, champion K | 1.25–1.45x vs canon (≥85% of A2's 1.47x; pass-vs-hand loss bounded by E-BDL's precedent where the pass at equal K was 1.13x FASTER than hand form, offset by diamond codegen risk) | MODEL from A1/A2 |
| P2 | select guard, hash-join | 0.85–1.05 vs canon (must land 'worse' in champ5b; a WIN here falsifies X-BDL-GEN §4's miss-rate explanation) | MODEL from A3/A4 |
| P3 | chase regression gate, champion cell | 1.6–1.9x, CI overlapping A1's band | MODEL from A1 |
| P4 | BFS, every cell | NULL; scanner labels ≥95% of BFS loops PATTERN-ABSENT | MODEL from A6 |
| P5 | champ5b region lock | ≤ 20 pulls to champion region; rep saving ≥ 40% vs fixed-5 | MODEL from A7 (56%) |
| P6 | Auto-discovery keep verdicts | KEEP on chase + hash-join only; ZERO false keeps on BFS (fail-closed) | MODEL from A1+A2+A6 |

## Falsification criteria (kill the E-BDL2 claims if observed)

- **F1 (guard synthesis for control flow is worthless):** best branchy-guard cell on the
  real hash-join probe has median paired speedup < 1.15 vs `canon` (recovers < ~50% of
  the manual gap A2 leaves over the 1.15x canon control) → the "pass can express the
  winning form" claim is dead; BDL stays manual-only and the portfolio note reverts to
  X-BDL-GEN's verdict.
- **F2 (tuning layer adds cost, not information):** champ5b champion region not in
  {K≥8} × {branchy or partial} in ≥ 3 of 4 sessions, or region lock > 30 pulls →
  integration reverted; (K, guard) pinned at the A2 form (K=16, branchy) without tuning.
- **F3 (classifier unsafe):** any sink mismatch on any rep of any arm → session
  fail-closed, candidate pipeline halted (not just the arm). Any PATTERN-ABSENT loop
  labeled BDL-candidate on the 3 reference kernels → mandatory human-review gate on all
  future auto-keeps (false keeps are worse than false rejects; c1-comp's sink-gate
  precedent).
- **F4 (composition violation):** any headline that multiplies A1 with A2, or any
  cross-workload product (e.g., BDL2 × BFS prefetch) → report retracted per campaign
  evidence rules; composed claims only via `composition_model_v2.py` same-workload
  profiles.
- **F5 (partial-predication hypothesis dies):** if `partial(M*=0.25)` is NULL on the
  hash-join probe, the miss-rate-gated guard synthesis idea is closed and guard ∈
  {select, branchy} only.

## Amendments

(none yet — this file precedes the first timed rep)
