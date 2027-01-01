# P7-C-R3 — E-BDL2: the automated-engine next iteration — build plan + prototype skeleton

**Phase 7 composition/audit researcher:** C-R3 · **Date:** 2027-01-01 (session) · **Machine:** Apple M3, macOS 27.0.1 (same box as all cited sessions; shared load — named confound, E-BDL §5)
**Status:** [PLAN + SKELETON] — **no number in this report was measured this session.** Every measured value is cited to its prior session with evidence class. The pre-registration `phase7/raw/e_bdl2_prereg.md` was written before this report and before any E-BDL2 timing exists; every decision rule below traces to it. Code artifact: `experiments/prototypes/e_bdl2/` (skeleton; build optional). No git operations performed.

---

## 1. Why E-BDL2, in three measured sentences

The E-BDL `BatchedDependentLoad` pass closed ~100% of the manual batch gap on the
synthetic straight-line chase — **1.90x [1.50, 2.21] vs naive at K=8** [MEASURED,
T1, `phase7/reports/E-BDL.md` §4]. On the real hash-join probe the same technique
family delivers **1.47x [1.32, 1.87] only in the hand-written BRANCHY issue/use
form**, while the automated pass is structurally blocked and even its best
automated form (hand-predicated + pass) nets **0.92–1.02 (NULL)** [MEASURED, T1,
`phase7/reports/P7-X-BDL-GEN.md` §3–4]. E-BDL2 is the next iteration that attacks
exactly the three measured blockers and wires the campaign's one proven
measurement engine (champ5b's SPRT+anchor retrofit, 56% rep saving, 3/4 sessions
converged under weather that killed 5/5 champ5 sessions [MEASURED, T1,
`phase7/reports/E-CH2.md`]) over the pass's own parameters.

## 2. The three blockers X-BDL-GEN documented, and the E-BDL2 answer

| Blocker (exact reject string) | Measured failure [T1] | E-BDL2 design | Skeleton |
|---|---|---|---|
| **B1** `inner loop is not {header, body}` — the key-match branch makes a 4-block loop | pass REJECTS the real probe as written; the branchy manual form is the only WIN (1.47x) | **Guard synthesis for control flow**: accept multi-block inner loops; classify the loop-body DAG into a per-lane cloning plan; emit per-lane **branchy diamonds** that PRESERVE the key-match branch — the automation of the winning manual form. Never `select` for the payload (measured 0.49x alone, A4) | `findRecurrencePhi` + `planBranchyLane` written; `emitBranchyForm` contract-complete stub |
| **B2** `outer header has multiple phis` — the register accumulator (limitation L1) | all X-BDL-GEN pass arms forced onto the array-sink merge form | classify outer-header phis: induction vs **item-scoped accumulator** (preheader incoming = identity reset, latch incoming from merge region). Per-lane accumulator copies, merged at batch exit in ascending item order — exact, no reassociation | `isItemScopedAccumulator` stub (OFF by default until rung 2) |
| **B3** `store/call/atomic in inner loop` (BFS frontier shape) | pass rejects every BFS loop; ALL BDL forms NULL there (≤1.09) while prefetch is the lever (1.20x [1.10, 1.26]) | **Do not transform — label and route.** The pass keeps the reject but emits machine-readable verdicts; the discovery loop's ledger routes BFS-class loops to the prefetch lever. Honest scope: BFS has no load-fed address recurrence (PATTERN-ABSENT); a store-handling rung is out of scope | `Verdict` taxonomy + `PATTERN_ABSENT` routing in `e_bdl2_pass.cpp`, consumed by `discover.py` |

Key design decision, from the measured data: the recurrence core is
**"header phi advanced by a load whose address depends on that phi"** — not the
2-block shape. X-BDL-GEN §5 proved the pattern already covers the two-level
dependent gather (`col[] → dist[]`), so the classifier, not the block count, is
the applicability boundary.

## 3. Build plan (staged, each rung gated by the previous)

| Rung | Work | Est. | Gate to proceed |
|---|---|---|---|
| **R1** (this session) | Skeleton + prereg (`e_bdl2_pass.{h,cpp}`, `champ5b_bdl2.py`, `discover.py`) | done | — |
| **R2** | B1 Branchy emitter + B2 accumulator support; build driver both ways (static Polygeist tree + homebrew llvm@18 plugin — the two proven links, E-BDL §1; known API traps listed in `experiments/prototypes/e_bdl2/README.md`) | 2–3 d | **Chase regression gate (P3):** pass output on the branch-free chase, sink-identical, paired band 1.6–1.9x overlapping A1's CI. No branchy-kernel measurement before this passes |
| **R3** | champ5b integration: 16-cell lattice (K∈{4,8,16,32} × guard∈{branchy, select, partial-25, partial-50}), anchor = pass-off naive binary; **SPRT constants reused verbatim from E-CH2's prereg** (δ=0.05, α=β=0.05, LN_A=+2.9444, LN_B=−2.9444, MAX_CELL_PULLS=12 — measured constants of this machine class, NOT re-tuned) | 1 d | F2 (below); 4 sessions ≥15 min apart, D8 rotation, n≥5 paired Welch confirm block on champion vs baseline |
| **R4** | Discovery loop stages 4–5 (paired benchmark + keep/reject) on the 3 reference kernels; append-only ledger `phase7/raw/e_bdl2_ledger.csv` | 1 d | F3/F6: zero sink mismatches, zero false keeps on BFS |
| **R5** (optional) | Partial guard mode: hoist key load, predicate payload behind profiled miss gate M* | 1 d | F5 kill switch |

Measurement protocol is inherited unchanged from E-BDL-GEN (7 reps × 2 sessions
= 14 paired observations, CPU-time primary, `taskpolicy -c utility`, EV-1 QoS
clamp, D8 order rotation, one timed rep per launch, sink gate on every timed
rep) — and the pass verdict **always uses the canonicalization control**
(`canon`-style), never the raw naive binary, because the pipeline itself
measured 1.15x [T1, X-BDL-GEN §6.3].

## 4. Falsification criteria (pre-registered; kill conditions, not success metrics)

- **F1 — guard synthesis for control flow is worthless:** best branchy cell on the real hash-join probe has median paired speedup **< 1.15 vs `canon`** (recovers < ~50% of the manual gap A2 leaves over the 1.15x canon control) → "the pass can express the winning form" is dead; BDL reverts to manual-only, X-BDL-GEN's verdict stands.
- **F2 — tuning layer adds cost, not information:** champ5b champion region outside {K≥8} × {branchy, partial} in ≥ 2 of 4 sessions, or region lock > 30 pulls → integration reverted; (K, guard) pinned at the A2 form (K=16, branchy).
- **F3 — classifier unsafe:** any sink mismatch on any rep → session fail-closed halt (whole candidate pipeline, not just the arm); any PATTERN-ABSENT loop labeled BDL-candidate on a reference kernel → permanent mandatory human-review gate on all auto-keeps (false keeps are worse than false rejects; c1-comp sink-gate precedent).
- **F4 — composition violation:** any headline multiplying A1 with A2 or any cross-workload product (e.g., BDL2 × BFS prefetch) → retracted per the iron rule (`phase6/hypergraph/composition_model_v2.py`); composed claims only via same-workload profiles.
- **F5 — partial-predication hypothesis dies:** `partial(M*=0.25)` NULL on the hash-join probe → guard space closes to {select, branchy}; the miss-rate-gate idea is closed.

## 5. Expected honest bands (pre-registered predictions; all T1, per-kernel)

| ID | Prediction | Band | Basis (evidence class) |
|---|---|---|---|
| P1 | Branchy guard, hash-join, champion K | **1.25–1.45x vs canon** (≥85% of A2's 1.47x; pass-at-equal-K beat the hand form 1.13x on the chase, offset by diamond codegen risk) | MODEL from A1+A2 [MEASURED anchors] |
| P2 | Select guard, hash-join | 0.85–1.05; champ5b must rank it `worse`. A WIN falsifies X-BDL-GEN's miss-rate explanation | MODEL from A3+A4 [MEASURED] |
| P3 | Chase regression gate | 1.6–1.9x, CI overlapping A1's [1.50, 2.21] | MODEL from A1 [MEASURED] |
| P4 | BFS, every cell | NULL (≤1.10); scanner labels ≥95% of BFS loops PATTERN-ABSENT | MODEL from A6 [MEASURED] |
| P5 | champ5b region lock ≤ 20 pulls; rep saving ≥ 40% vs fixed-5 | from A7's measured 56% | MODEL from A7 [MEASURED] |
| P6 | Discovery keeps chase + hash-join only; ZERO false keeps on BFS | from A1+A2+A6 | MODEL [MEASURED anchors] |

Honest transfer statement for the report headline that would result if P1 holds:
BDL2's automated band on the real chained-probe class would be **~1.25–1.45x**
— i.e., the automated engine is expected to land at 85–98% of the manual form's
1.47x, not at the synthetic 1.90x, and at exactly 1.0 (NULL) on BFS. T2/T3
transfer is not claimed and not measurable this session.

## 6. Scope and confounds

1. **Skeleton, not build:** `emitBranchyForm`/`emitPartialForm` are
   contract-complete stubs; the emitter is the entire risk of R2 (the E-BDL
   emitter exists and is proven; the branchy one is new IR work).
2. champ5b integration is an adapter over the measured engine; the SPRT's
   nominal-not-exact error guarantees and bandit selection bias carry over
   unchanged (E-CH2 §6) — mitigated there and here by the final paired
   champion-vs-baseline confirm block.
3. One machine, shared load, 3 reference kernels: everything in this report is
   T1. The K-sensitivity of the chain-length crossover (X-BDL-GEN §6.5) remains
   unmeasured; R3's K axis measures it, but only on these kernels.
4. The partial-predication form (X-BDL-GEN §6.4's untested alternative) is the
   one genuinely new hypothesis; everything else is automation of measured wins.

---

## TOP-3

1. **E-BDL2's center of gravity is B1, not B2/B3:** guard synthesis for control
   flow (branchy lane diamonds) is the only change that stands between the
   measured 1.47x [1.32, 1.87] manual win and an automated pass; F1 prices the
   kill cleanly (pass < 1.15x vs canon ⇒ manual-only stands). [PLAN, anchored
   on MEASURED T1]
2. **champ5b integrates as an adapter, not a rewrite:** 16-cell lattice over
   (K, guard) with E-CH2's SPRT/anchor constants reused verbatim — the tuner's
   job is to settle guard mode and K per kernel (expect branchy × K≥8, P5:
   region lock ≤ 20 pulls), and F2 removes it the moment it costs more than it
   informs. [PLAN, machinery MEASURED in E-CH2]
3. **The discovery loop's value is its failure modes:** PATTERN-ABSENT
   routing (BFS → the measured 1.20x prefetch lever) plus the fail-closed sink
   gate and zero-false-keep rule (F3) mean the loop can only lose budget, never
   correctness — the honest expected outcome is keeps on chase + hash-join,
   NULLs everywhere else, and a ledger that records the applicability boundary
   in machine-readable form. [PLAN, boundaries MEASURED in E-BDL + X-BDL-GEN]

— C-R3, Phase 7. Prereg: `phase7/raw/e_bdl2_prereg.md` (precedes any E-BDL2
measurement). Skeleton: `experiments/prototypes/e_bdl2/` (smoke-tested
driver-gated; no timing). All cited numbers: E-BDL.md, P7-X-BDL-GEN.md,
E-CH2.md — each [MEASURED], T1, same machine, never multiplied across
workloads or baselines. No git operations performed.
