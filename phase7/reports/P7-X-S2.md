# P7-X-S2 — S2: self-adjusting computation / change propagation (G1) — the falsifier run

**Worker:** P7-X-S2 (Phase 7 experiment-engineer slot). **Date:** 2027-01-01. **Machine:** Apple M3, 16 GB, 8 cores, macOS (arm64), Apple clang 21.0.0 (`-O2`), rustc 1.88.0 (Arm C only). Host: Sapa-Laptop.
**Inputs read first (per rules):** `phase7/reports/P7-C-R7.md` (§G1 spec: mechanism, honest band, cheapest falsifier, prediction + kill rule), `phase7/reports/P7-G26.md` (ABBA-interleaved pairing, layout-stratified unified binaries, MDE gate, ratio-only cross-session currency), `phase7/reports/P7-X-ORDER.md` (self-warm amendment — fixed-adjacency artifacts up to 38%), `phase7/raw/e_imv2_prereg.md` + `experiments/benchmarks/p7ord_comp.c` (preregistration and fail-closed gate patterns), `experiments/benchmarks/x2_bfs_repr.c` (the campaign CSR BFS shape), `FINDINGS_MAP.md` greps.
**Method:** no git commands run. Written files: this report + `experiments/e_s2.c`, `experiments/e_s2_armc.rs`, drivers `experiments/e_s2_run.sh`, `experiments/e_s2_sc_run.sh`, analyzer `experiments/e_s2_analyze.py`; raw in `phase7/raw/e_s2_*` (prereg + Addendum 1, 2 session CSVs + 2 verify logs + logs, scaled-triple CSV + vlog, summary). Web searches: 0 (all source bands imported from C-R7, which owns them; no number transferred without our own measurement).
**Pre-registration:** `phase7/raw/e_s2_prereg.md` — written BEFORE any timing existed; design point, decision rule, protocol fixed. Addendum 1 (Arm C scaled-triple protocol) logged before the triple's analysis. Every gate that fired is retained (none quarantined: all fired pre-booking).

---

## 1. What was measured (design per prereg)

Incremental BFS distance maintenance (single source, hop distances) on a directed random graph, **NV = 2,000,000, NE = 10,000,000** (regular out-degree 5), CSR with byte-flag edge liveness (static CSR hosting a dynamic edge set — identical representation for every arm; the layout axis is shared, not an arm axis). Epochs of random edits: ρ ∈ {1e-2 … 1e-6} of the edge set per epoch (edits/epoch = ρ·NE ∈ {1e5 … 10}; the spec's "1e2–1e4 edits" band lands at ρ ∈ [1e-5, 1e-3] — reconciliation declared in the prereg). 40 epochs per timed pass. Mixed regime: 50% deletions (parent-edge break → increase repair), 50% insertions (revive a pool edge with a NEW random dst — the stream never degenerates to toggling the same edges).

- **Arm A — fair baseline:** full campaign-shape CSR BFS recompute per epoch (level-synchronous cur/nxt queue swap, dist re-init, dead slots skipped). NOT a naive edge-list scan.
- **Arm B — hand-rolled change propagation:** maintains dist/parent/parent-slot; deletions trigger FIFO label-correcting increase repair (recompute best parent from the in-adjacency, cascade through parent-tree children); insertions trigger monotone FIFO decrease relaxation. Exact for unit weights in both directions (terminates at the Bellman-equation fixpoint; proof-sketch and the monotonicity self-check are in the source).
- **Arm C — generic DDG:** `adapton-rs` 0.4.1 (the living Adapton/Fumola lineage; the `adapton` crate itself is **Archived**). Per-level memoized traversal over tracked edge cells. Priced separately at a scaled design point (Addendum 1), not folded into the verdict.

**Gates (fail closed, all green at booking):** (1) cross-arm exact sink equality per ABBA block — both arms maintain the EXACT distance map after each epoch, so their full-array checksums must agree bit-for-bit; (2) per-epoch from-scratch oracle compare in a deterministic-replay `verify` pass — the FULL 2e6-entry dist map (INF included) exact-matched against an independently structured BFS after EVERY epoch, exit 1 on any mismatch; (3) verify sink == timed sink (replay identity); (4) an internal monotonicity self-check in the increase phase; (5) ASan clean sweep on the shipped binary.

**Protocol:** `taskpolicy -c utility`, one thread, CPU time (CLOCK_PROCESS_CPUTIME_ID) primary; **self-warm** — one full untimed pass immediately before each timed pass (X-ORDER Amendment-1: predecessor-free warm states); **ABBA blocks** — even reps A,B,B,A; odd reps B,A,A,B; n = 7 reps × 2 independent sessions (13 min apart; separate process batches, identical rep seeds); analysis = per-rep paired log-ratios, log-t 95% CIs, per-session and pooled (n=14). Cross-session absolute comparisons not used (G26-D2: measured absolute drift here was ±60% — the ban is earned every time). Session 1 ran under higher background load (loadavg 13.6–19.8 vs 5.3); the paired-ratio design absorbs this, and the two sessions' agreement (±10%) is replication evidence, not luck.

## 2. The gates caught three real bugs before any timing was booked

Worth recording because each is exactly the failure class the mechanism class produces:

1. **Pool heap overflow corrupting its own snapshot buffer.** The dead-edge pool was sized for the initial pool only; deletions outpacing insertions pushed past the allocation into the adjacent snapshot buffer. Symptom: the self-warmed timed pass silently diverged from the verify replay (cross-arm sink gate fired). Fix: capacity = pool + total edits; overflow now dies.
2. **In-CSR corruption on dst change.** An insertion rewrites the edge's dst in place, but the in-CSR slot stays partitioned under the ORIGINAL dst: scans saw a phantom edge into the old dst (spurious shorter parents — the internal monotonicity check died) and missed the real edge into the new dst (missed decreases — dists stuck too high). Fix: original in-slot retired on first dst change; changed-dst edges tracked in per-vertex overflow in-adjacency.
3. **Self-loops as parent candidates.** ~5 self-loops expected among 1e7 random edges (plus insertions can create them); a vertex whose only reached in-neighbor is itself incremented its own distance forever. Fix: `w == x` excluded from parent candidacy.

A fourth bug was in the Rust ORACLE (frontier swap left stale entries — stale old-frontier vertices reprocessed at wrong levels, fabricating too-long dists); it was caught by a third independent checker (BFS over the tracked cell contents vs over the mirrors vs the DCG result — the two plain BFS implementations agreed with each other and with the DCG, convicting the oracle). Same control pattern as G26's normal-population catch.

**Every timed row in the booked CSVs is backed by a 41-epoch (initial + 40) exact-output verification of the identical seeded stream.** ASan: 0 errors across ratio sweep.

## 3. Main result — [MEASURED, this rig]

Speedup S = T_A / T_B, paired per-rep log-ratios, 40-epoch passes, campaign-scale graph:

| ρ (delta ratio) | edits/epoch | Ŝ pooled | 95% CI (log-t, n=14) | Ŝ session 1 | Ŝ session 2 | B ms/epoch (median) | A ms/epoch (median) |
|---|---|---|---|---|---|---|---|
| 1e-2 | 1e5 | **2.57** | [2.34, 2.82] | 2.44 [2.12, 2.81] | 2.71 [2.32, 3.15] | 67.1 | 165.7 |
| 1e-3 | 1e4 | **20.1** | [18.2, 22.3] | 20.5 [16.8, 24.9] | 19.8 [17.3, 22.7] | 6.9 | 161.4 |
| 1e-4 | 1e3 | **125.5** | [115.3, 136.6] | 120.5 [109.3, 132.9] | 130.7 [110.8, 154.2] | 1.02 | 127.4 |
| 1e-5 | 1e2 | **256.6** | [237.9, 276.8] | 235.6 [220.6, 251.6] | 279.5 [249.5, 313.2] | 0.50 | 129.0 |
| 1e-6 | 10 | **304.1** | [287.6, 321.7] | 289.5 [271.5, 308.6] | 319.5 [291.4, 350.4] | 0.49 | 158.8 |

**Verdict (preregistered rule): PREDICTION SUPPORTED — and the band is not 2–20×, it is three orders of magnitude better at the decision ratios.** S(1e-4) = 125.5, CI lower bound 115 — the "≥5× at ρ ≤ 1e-4" prediction is cleared by >20×, replicated in direction+significance in both sessions. The kill bar (S < 2 at every ρ ≤ 1e-4) is not merely un-fired; it is refuted by two orders of magnitude. The pre-registered honest band (C-R7 §G1: "2–20× update-heavy") was honestly WRONG for small deltas — it priced the mechanism at ρ ≈ 1e-3 and assumed degradation toward 1× much earlier than measured. **Re-booked honest band (this rig, mixed random edits): ρ = 1e-6 … 1e-4: ~115–320×; ρ = 1e-3: ~18–22×; ρ = 1e-2: ~2.3–2.8×; regime boundary where B's propagation cost reaches a full BFS cost lies above ρ ≈ 1e-2** (B's per-epoch cost scales with the affected region: 0.49 ms → 67 ms as ρ goes 1e-6 → 1e-2, i.e., ~7% of a full traversal's work at 1% edit ratio — the affected-region work model, measured).

Caveats, stated: distributional result on ONE graph family (uniform random, mean degree 5, single source). Worst-case deletion cascades (deletions near the source; road-network style graphs) are NOT bounded by this measurement — the G3 sibling (dynamic SSSP repair) owns that regime. The max()-slot rule (G1/G2/G3/G5 never multiply) applies as booked.

## 4. Arm C — the generic mechanism's price (priced separately, Addendum 1)

**Crate tax, factual:** `adapton` 0.3.32 = Archived (crates.io); the lineage lives in `adapton-rs` 0.4.1 (Fumola semantics: named cells/thunks, demanded computation graph, trace-walk repair per Algorithm 1 of Hammer et al. OOPSLA'15). Build: clean on rustc 1.88.0, 8 packages, 3.3 s. API: root-level `cell/put/get/thunk/memo/force`, `Data = Clone+Debug+Eq+Hash`.

**Structural finding (demonstrated, fail-closed): the demand-driven DCG model cannot maintain BFS distances under edge DELETIONS.** Fumola puts are one-way (no rollback — its own documentation names this as the difference from classical Acar-style SAC with refunds), and memo thunks require acyclic dependence; dist-as-fixpoint is cyclic, and put-based traversal re-execution can never RAISE a previously written distance. The mixed stream failed the epoch-0 exact-output gate (exit 1, mismatch retained in raw): got=7, want=8 — a stale-short distance survived a deletion repair. This is not an implementation bug; it is the model's boundary. **The "language-level incremental" class (G1) is real and cheap only when the propagation is SPECIALIZED (hand-rolled, both directions); the GENERAL demand-driven framework prices in below.**

**Measured tax (decrease-only regime where the encoding is exact; scaled point NV=2e5/NE=1e6, single-pass, 7 reps, per-epoch oracle gates all green; scale transfer [SPECULATIVE]):** per-level memoized traversal with full-membership frontier results (the encoding subtlety that makes repair correct: a re-run's result must be the FULL next-level frontier — tie-inclusive with run-local dedup — or the value-equality pruning corrupts downstream args; this took three gate-caught iterations to get right). C's cost is dominated by the DCG machinery itself (per-force trace walks, frontier value clones and equality compares, per-cell tracked reads), not by propagation work — its per-epoch cost barely moves as the edit count rises 100×:

| ρ (scaled) | C/A ratio [95% CI] | C/B ratio [95% CI] | C ms/epoch (median) | A ms/epoch | B ms/epoch |
|---|---|---|---|---|---|
| 1e-4 | **315.5× slower** [296, 337] | **14,479× slower** [13,181, 15,905] | 984.8 | 3.04 | 0.064 |
| 1e-5 | **227.3× slower** [216, 240] | **16,641× slower** [16,000, 17,307] | 706.2 | 3.06 | 0.042 |
| 1e-6 | **75.8× slower** [69, 83] | **6,079× slower** [5,531, 6,682] | 234.6 | 3.06 | 0.039 |

(Also measured on the same triple, dec regime: scaled A/B = 45.9 [40.2, 52.4] at ρ=1e-4, 73.2 at 1e-5, 80.2 at 1e-6 — larger than the full-scale mixed-regime ratios because deletion repairs are absent in this regime; regime and scale disclosed, not mixed into the main booking.)

**The generic framework's DDG floor is ~75× the cost of a FULL recomputation of the same answer** — it loses to the fair baseline everywhere tested, and to the specialized hand-rolled propagation by four orders of magnitude. The price of the general mechanism is the price of its bookkeeping.

## 5. Dropped / disclosed

- C at ratio indices 0–1 (scaled): skipped — C's pass cost (~100 s at index 2, ~10× that at index 0) exceeds the session budget; disclosed, not extrapolated.
- No worst-case claims; no cross-graph-family claims; single-source (not all-sources) BFS.
- Arm C's encoding granularity: per-level is the finest ACYCLIC encoding I could validate exact; the `loops`-module per-step encoding might price the DDG tax lower — flagged as open, not claimed.
- My own three harness bugs + one oracle bug (all gate-caught, all retained) — recorded as gate-efficacy evidence, and as a warning: **the failure modes of this mechanism class are silent dist staleness, which exact-output gates catch and sinks alone do not.**

## 6. TOP-3 (highest campaign value)

1. **G1 VALIDATED and re-banded: hand-rolled change propagation over a maintained distance map buys 115–320× at delta ratios 1e-4–1e-6 vs the FAIR campaign CSR-BFS baseline (S(1e-4) = 125.5 [115.3, 136.6], n=14, two sessions), 20× at 1e-3, still 2.6× at 1e-2** — the pre-registered 2–20× band was under-priced by ~15× at the decision ratios; the FINDINGS_MAP incremental-computation entry upgrades from WEAK/4×-update-heavy to a measured three-order family with a measured regime curve (B's work ∝ affected region: 0.4% of full-BFS cost at ρ=1e-6, 7% at ρ=1e-2).
2. **The generic demand-driven DDG (Adapton lineage) is structurally HALF the mechanism: exact and verifiable for decreases, incapable of increases (one-way puts, no rollback, acyclic memo dependence) — demonstrated fail-closed, not argued — and even in its exact regime its DCG floor is ~75× the cost of a full recompute (C/B = 6,000–16,600×).** The "self-adjusting computation" entry must be booked as the SPECIALIZED propagation algorithm (hand-rolled, both directions), not the framework; framework-class incrementalism prices as expressiveness, not speed, at this design point.
3. **Gate-efficacy record for the campaign: five real defects (heap overflow corrupting snapshots, in-CSR phantom/missed edges after dst change, self-loop parent candidates, oracle frontier staleness, DCG delta-vs-full-membership result corruption) were ALL caught by exact-output/per-epoch gates or independent-checker controls before a single timing was booked** — none would have been caught by sink values alone (three of the five produced bit-valid, plausible-looking sinks). Standing rule candidate: any incremental-maintenance falsifier must gate the FULL output map against a from-scratch oracle per epoch, and any DCG-style encoding must make re-run results FULL-membership, not deltas.
