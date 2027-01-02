# P7-X-S1 — Dynamic-graph repair falsifier: the measured repair-vs-rebuild crossover on the campaign's BFS workload

**Worker:** P7-X-S1 (Phase 7 experiment-engineer lane, frontier EXPERIMENT ENGINEER).
**Date:** 2027-01-01 → 2027-01-02. **Machine:** Apple M3, macOS 27.0.1, Apple clang 21.0.0 (`cc -O2 -arch arm64`), one thread, `taskpolicy -c utility`, CPU time primary (x3/d8-os5 protocol).
**Preregistration:** `phase7/raw/p7xs1_prereg.md` — written BEFORE any timing existed, with four dated amendments (0–3), all applied uniformly to all arms and all BEFORE the first booked rep (Amendment log in §4).
**Raw data (decision-grade):** `phase7/raw/e_s1_runs_s{1,2}.csv` (882 booked rows each = 21 batch cells × 7 reps × 6-invocation blocks) + `e_s1_verify_s{1,2}.csv(.stderr)` (441 per-epoch-oracle verify runs each) + `p7xs1_analysis_out.txt` (analyzer output). A quarantined non-compliant session-2 batch (back-to-back spacing violation, caught in review) is retained as `p7xs1_QUARANTINED_PRESPACE_*` and booked nowhere.
**Harness:** `experiments/e_s1.c` (sibling of `e_s2.c` per C-R7's shared-harness ruling: identical graph build, edit stream, oracle, gate machinery); driver `experiments/e_s1_run.sh`; analyzer `experiments/e_s1_analyze.py`. **No git commands used. This is the only report file written by this worker.**

---

## 0. Question and preregistered decision rule

P7-C-R7 §G3 priced dynamic-graph repair (score 1.30, top of the queue); P7-G21 supplied the measured literature anchors and prescribed this exact falsifier: **batch-size sweep of repair-vs-rebuild economics on the campaign's BFS workload, with the crossover located, not assumed.** The task's three arms, on ONE unified flag-toggled binary over a shared 1e7-edge CSR (NV = 2e6, mean out-degree 5, xorshift64* fixed seed, dual in-CSR, per-slot liveness flags, 4e5-slot insertion pool — byte-identical structures for every arm):

- **A (rebuild-once):** apply the whole batch un-repaired; ONE full campaign-style CSR BFS per epoch (the task's fair baseline: per-epoch consumption, not naive per-edge recompute).
- **B (hybrid-threshold dynamic repair):** per-edit incremental repair — S2's change-propagation machinery (parent-edge break → FIFO label-correcting increase repair; insertions → monotone decrease cascade) — with the threshold rule "rebuild when batch > k*". k* is MEASURED by the sweep, never assumed.
- **C (Even–Shiloach-class, optional per task, implemented):** the named-class engine — decremental direction = classic ES level-decay wavefront (per-level buckets, one reprocessing per level increase), incremental = the same decrease cascade; made practical by the literature's own fix (SI/SES-style per-repair work cap, Amendment 0), which converts pathological climbs into rebuilds.

**Gates (fail-closed, all green for every booked row):** mode `verify` replays the identical seeded stream and compares the FULL 2e6-entry dist map against a from-scratch oracle BFS after EVERY epoch (and the initial state); cross-arm sink equality enforced per 6-invocation block; verify-sink == block-sink per arm; wall/cpu ≤ 1.10 on every booked invocation (quiet-machine gate); any violation → block re-run (never booked), session aborts after 12 failed tries.

**Decision rules (preregistered):** P1 (G21: ≥4× at b ≤ 6) supported iff S_B = T_A/T_B ≥ 4 with CI excluding 1.0 at every b ∈ {1,2,4,6}, replicated; P2 (G21: dynamic LOSES at large batches) supported iff some tested b has S_B < 1 significantly with an interior crossover; k* = bracket [largest significant win, smallest significant loss]. Batch axis: decision cells b ∈ {1..10000 log-spaced}, crossover-localization cells b ∈ {2e4, 5e5, 1e5, 2e5, 5e5, 1e6} (Amendment 1). n = 7 reps × 2 sessions, balanced order-decorrelated 6-invocation blocks (ABBA generalized to three arms), self-warm per invocation (X-ORDER Amendment-1), paired log-t CIs (df 6/13). MDE honesty (G26-2): n=7 pairs resolve ≈ ±18%; all verdict cells here are multi-x, far outside that band.

## 1. Headline result: the crossover is real, interior, and 4 orders of magnitude away from the literature's placement

**Measured verdict [MEASURED, our silicon, pooled n=14, all gates green]:**

| b (edits/epoch) | ρ = b/NE | S_B = T_A/T_B [95% CI] | S_C = T_A/T_C [95% CI] | T_C/T_B |
|---|---|---|---|---|
| 1 | 1e-7 | **140.7** [139.0, 142.4] | 140.1 [137.8, 142.5] | 1.00 |
| 6 | 6e-7 | **141.7** [139.8, 143.6] | 67.1 [32.8, 137.3] | 2.11 |
| 64 | 6.4e-6 | 139.8 [138.5, 141.2] | 3.79 [2.69, 5.33] | 36.9 |
| 512 | 5.1e-5 | 105.6 [88.1, 126.7] | **0.89** [0.84, 0.94] | 118.7 |
| 4096 | 4.1e-4 | 59.1 [52.5, 66.4] | 0.77 [0.77, 0.78] | 76.4 |
| 10000 | 1e-3 | 29.3 [27.0, 31.9] | 0.78 [0.77, 0.78] | 37.8 |
| 100000 | 1e-2 | 3.51 [3.20, 3.86] | 0.78 [0.78, 0.79] | 4.5 |
| 200000 | 2e-2 | **1.94** [1.86, 2.02] (last win) | 0.80 [0.79, 0.81] | 2.4 |
| 500000 | 5e-2 | **0.82** [0.79, 0.86] (first loss) | 0.82 [0.81, 0.83] | 1.00 |
| 1000000 | 1e-1 | 0.49 [0.47, 0.52] | 0.83 [0.81, 0.85] | 0.59 |

Per-pass medians (session 2): A ≈ 1.72–2.78 s (b-independent full-rebuild cost, rising ~15% at ρ=0.1 from churned-CSR cache effects); B ≈ 13.7 ms (b=1) → 6.0 s (b=1e6); C ≈ 13.8 ms → 3.3 s.

- **P1 SUPPORTED — by ~35× the predicted margin.** The prediction was ≥4× at b ≤ 6 [G21]; the measured win is **141×** (tight CIs, replicated in both sessions). The mechanism G21 named (work ∝ affected region, not |V|+|E|) is real and enormous at small batches on this workload.
- **P2 SUPPORTED — the loss regime exists and was located.** Repair loses at b = 5e5 (0.82×) and 1e6 (0.49×); **measured k*_B ∈ [200000, 500000)** (ρ ∈ [0.02, 0.05)). G21's crossover arithmetic (b ≈ 5–6, from the matching workload's 12× per-update ratio) transfers in MECHANISM but not in LOCATION: on this BFS workload the repair is so cheap per edit (~40–60 ns amortized: most edits are O(1) no-ops; only ~21% of deletions hit tree edges) that the crossover sits ~4–5 orders of magnitude higher in batch space.
- **G21-3's hybrid-threshold claim VALIDATED:** both repair engines show interior optima (B: wins ≤ 2e5, loses ≥ 5e5; C: wins ≤ 256, loses ≥ 512) — "the practical winner is the bounded-repair + threshold-rebuild hybrid" is confirmed on our silicon, and the optimal threshold is workload-specific over 3+ orders of magnitude.
- **The G21 0.77× loss anchor transfers almost exactly — but only for the ES-class engine.** Arm C's loss-regime plateau is **0.77–0.83×** across two decades of b — the literature's measured "dynamic maintenance ≈ 0.77× of one static solve" (end-of-stream baseline) reproduces here as the level-decay formulation's per-epoch cost once its work cap keeps triggering rebuilds. The label-correcting formulation (B) does NOT reproduce it: its repair is strictly cheaper, pushing its own crossover 400× further out.
- **Named-class tax [MEASURED]: ES level-decay costs up to 136× more than the label-correcting repair at the same exactness** (T_C/T_B peaks 136 at b = 1024), because the bucket waveform re-scans in-edges once per level-increase while the FIFO repair settles each affected vertex once. On unit-weight random graphs, the 45-year-old classic formulation is dominated by the simpler one — the campaign's "simplicity beats machinery" law (X2, F3, C2) holds inside the dynamic-graph family itself.
- **Consumption caps the win: the S_B plateau at ≈ 140× is the rebuild-to-consume ratio.** Both arms pay a per-epoch dist-scan (the sink fold, ~1.7 ms); with per-edit repair cost near zero, S_B saturates at full-rebuild/fold ≈ 140× no matter how cheap repair gets. This is G21's "consumption-coupled" condition made directly visible: the observable band is bounded by the consumer, not the repair.

## 2. Correctness finding: a silent wrong-answer mode of incremental BFS repair, caught only by the per-epoch oracle gate

The first session-1 attempt (VOIDED, never booked — the gates did their job) failed at b = 500000, rep 3: arm B's dist map diverged from the oracle (repair said 9, oracle said 11). Root cause, traced with an integrity checker + event trace built for the purpose (`E_S1_CHK` / `E_S1_EDGE` / `E_S1_VERT`, retained in the harness): **when a deleted tree edge's child reattaches via a PARALLEL edge from the same source vertex, a same-level reattachment branch that compares only the parent VERTEX (`bw != par[x]`) skips the write — leaving `psl[x]` pointing at the deleted edge.** The distance map stays briefly correct (the parallel edge exists), so the defect is invisible until a later edit invalidates the stale slot — a delayed, silent wrong-answer mode exactly of the kind the campaign's sink-verified fail-closed discipline exists to catch. Fixed (slot-identity check); the fix is a one-line change to shared lineage: **the same latent defect sits in `experiments/e_s2.c`'s `del_repair` — not touched by this worker (one-report rule); X-S2's own per-epoch oracle gates protect its booked data, but the fix should be ported.** This is also direct evidence for the campaign methodology: without per-epoch exact-output gating, this defect would have produced plausible-looking speedups from a subtly-wrong repair arm.

## 3. Protocol honesty: co-tenant load, gates, and one quarantined session

- The machine was heavily co-tenanted throughout (other agent sessions active, including sibling X-S2 runs). Recorded load1 at booking: **min 1.75, median 2.83, max 44.72** (n = 1764) — NOT quiet by the campaign's historical load1 ≤ 2.9 bar at ~half the reps. The operative defense is the wall/cpu ≤ 1.10 gate on every booked invocation (CPU-time primary), plus ABBA-style balanced block order and self-warm: reps that failed the gate were re-run, never booked (gate-failure counts in the session logs; e.g. session 1: 26 re-runs). No claim of quiet-machine conditions is made; the paired within-block ratios are the only currency used (G26-D2: absolute cross-session comparisons banned).
- **One protocol deviation was caught in review and fixed by re-running:** the first session-2 batch started 7 s after session 1 ended (prereg requires ≥ 10 min spacing). That batch is quarantined (`p7xs1_QUARANTINED_PRESPACE_*`), booked nowhere, and session 2 was re-run with compliant spacing (started 1h52m after session 1 end). The quarantined batch's verdicts agree with the booked ones in direction and rough magnitude — noted as a robustness check, not evidence.
- Layout-band check (G26-6): every decision ratio lands far outside the 0.9–1.1 layout-lottery zone (nearest: C's 0.89 at b = 512); no layout-stratified rebuild was mandatory, and the single-binary shared-body design removes the axis.
- Bring-up: ASan+UBSan clean across {A,B,C} × {1,2,7,100,1e3,5e3,2.5e4} on a scaled graph; two real bugs found and fixed pre-booking (the slot-identity defect above; the ES climb pathology → Amendment 0's cap, which is the literature's own remedy).

## 4. Amendment log (all pre-booking, in `p7xs1_prereg.md`)

0. Arm C implemented as thresholded ES (SI/SES-style per-repair work cap = NE/10; breach → epoch-end rebuild) after plain bucket-ES reproduced its documented O(n·m) climb pathology at bring-up.
1. Grid extended with crossover-localization cells (b up to 1e6) after the unbooked shakeout showed no crossover ≤ 1e4; EPOCHS 40 → 20 (halves wall-time; inference unit is the paired rep); inner-repeat R tables frozen.
2. Window rule replaces fixed R: every timed invocation repeats whole passes (identical seeded stream per pass — this also fixed a per-pass sink-equality defect where repeats stream-continued instead of replaying) until ≥ 300 ms timed CPU; per-pass cost = total/passes.
3. The slot-identity correctness fix (§2); all pre-fix session-1 rows voided; session 1 restarted on the fixed binary.

## 5. Cross-links and bookkeeping

- **P7-G21:** the ≥4×-at-small-batch prediction is confirmed and strengthened (141×); the loss-at-large-batch prediction is confirmed with its location measured (k*_B ∈ [2e5, 5e5)); the 0.77× end-of-stream anchor reproduces as the ES-class formulation's plateau but does NOT bind the label-correcting formulation; the "hybrids beat both pure strategies" claim is measured-validated. FINDINGS_MAP's WEAK "incremental-computation ≥4×: update-heavy only; ≈1.0× on batch" line now has a graph-level measured anchor pair: **4–140× (b ≤ 1e4, consumption-coupled BFS) / 0.49–0.82× (b ≥ 5e5)**, crossover measured, not assumed.
- **P7-C-R7 S1:** the score-1.15 pricing (band 5–100× at delta ratios ≤ 1e-3 vs fair baseline) is validated in shape; the measured point at ρ = 1e-3 is 29×, inside the predicted band.
- **P7-G1 (framework tax):** the measured 141–150× headroom at small b dwarfs the 1.87–4.0× framework tax — a framework route would retain ~35–80× here; at b ≥ 1e5 (S_B ≤ 3.5×) it would not survive.
- **P7-X-S2:** shared-harness latent defect port note (§2); S2's gates hold.
- **W5-6:** the same crossover exists at the layout layer (static CSR beats dynamic stores on query-dominated workloads); this falsifier extends it to the algorithm layer and locates both endpoints of the regime.

## TOP-3

1. **VERDICT [MEASURED]: both preregistered predictions confirmed, with the crossover located where nobody predicted.** Per-edit repair beats per-epoch full-recompute by 141× at b ≤ 6 (prediction: ≥4×) and loses by 0.49× at b = 1e6 (prediction: loss at large batches); the measured crossover for the label-correcting repair is k*_B ∈ [2e5, 5e5) edits/epoch (ρ ∈ [0.02, 0.05)) — 4–5 orders of magnitude beyond the literature's b ≈ 5–6 placement, because per-edit repair on unit-weight random graphs costs ~40–60 ns and most edits are O(1) no-ops. The hybrid-threshold design space is real (G21-3 validated) and its optimum is workload-specific over 3+ decades.
2. **A new measured mechanism split inside the dynamic-BFS family: the classic Even–Shiloach level-decay formulation costs up to 136× more than a plain FIFO label-correcting repair at identical exactness, and ONLY the ES-class formulation reproduces the literature's 0.77× loss plateau (measured here at 0.77–0.83×).** "Dynamic vs rebuild" verdicts are formulation-relative before they are workload-relative — any campaign claim must name the repair formulation, the baseline, and the consumer.
3. **Two campaign-grade methodology payloads: (a) a silent wrong-answer mode of incremental BFS repair (parallel-edge slot-identity defect) that survived ~1e6 correct epochs before surfacing, caught only by the per-epoch oracle gate — with a one-line fix to be ported to the sibling S2 harness; (b) the consumption bound: with a per-epoch consumer, the observable repair win saturates at rebuild/fold-consumer ≈ 140× regardless of repair speed — so "how much work the consumer does per epoch" is a first-class variable in any dynamic-algorithm benchmark, alongside batch size.**
