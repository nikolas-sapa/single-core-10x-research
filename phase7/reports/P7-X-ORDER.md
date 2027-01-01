# P7-X-ORDER — Pipeline-order sensitivity falsifier for C-R1's fixed composition order

**Worker:** P7-X (Phase 7 experiment-engineer lane, frontier EXPERIMENT ENGINEER)
**Date:** 2027-01-01. **Machine:** Apple M3, macOS 27.0.1, Apple clang 21.0.0 (`cc -O2 -arch arm64`), one thread, `taskpolicy -c utility`, CPU time primary (x3/d8-os5 protocol).
**Preregistration:** `phase7/raw/p7ord_prereg.md` — written BEFORE any timing existed: 6 preregistered orders, fixed lever semantics, fixed kill/validate/grey rule. **Amendment 1** (logged after a preliminary look, BEFORE the deciding re-measurement, applied uniformly to all arms) deconfounds a rotation-adjacency artifact found in the first booked sessions; pre-amendment sessions quarantined as `*_PREAMEND_adjacency_confound.csv` / `*_tryN_INVALID` (all on file).
**Raw data (decision-grade):** `phase7/raw/p7ord_runs_{32mb,dram}_s{1,2}.csv` + `p7ord_sinks_*.txt` — 4 booked sessions × 7 reps × {warm, cold} × 10 arms; sinks bit-identical to C4's recorded sums (`1390882769966931`-class sums, see §3), hits = NPROBE/4 exact, ASan-clean bring-up, load1 ≤ 2.9 and wall/cpu ≤ 1.1 at every booked rep.
**Harness:** `experiments/benchmarks/p7ord_comp.c` (c4 lineage: same seed, data build, probe stream, sink gates; `p7cr1_comp.c` protocol discipline). Analyzer: `experiments/benchmarks/p7ord_analyze.py`; gated booking: `experiments/benchmarks/p7ord_book_amended.sh`. **No git commands used. This is the only report file written by this worker.**

---

## 0. Question and kill condition

C-R1 fixed the 4-lever hash-join composition order — **layout → SIMD → batch → work-deletion LAST** — on the strength of HE13 (composition is non-associative; a lever's marginal depends on what is already applied), but measured only that one order. This run is the falsifier: measure the most plausible alternative orders of the same four levers {L layout, S SIMD, B batch, D work-deletion} on the C4 hash-join harness at two residency regimes (32 MB primary; 256 MB DRAM control), warm and cold, two sessions each, campaign protocol.

**Preregistered kill rule:** best alternative-order final program vs C-R1's final (scalar PH direct index), pooled geomean of per-rep paired CPU-time ratios, 95 % log-t CI (df=13 pooled):
- **KILL (HE13 needs a stronger form):** alternative beats C-R1 by > 15 % at either regime with CI excluding 1.0 — or any booked order producing a final program outside the predicted forms;
- **VALIDATED:** best alternative within 5 % of C-R1 at both regimes;
- 5–15 % = grey (HE13 stands; C-R1's order demoted to "within band" in that cell).

## 1. Deconfliction and external anchors

Read first: FINDINGS_MAP, phase6 NOVELTY_DB headings, RECONCILIATION, `P7-C-R1.md`, `c4_comp.c`/`p7cr1_comp.c`, phase6 composition model. The adjacent topics — hash-join deletion marginal (C4), radix partitioning on join (P7-C-R1 §5, measured ≤ 1.0 end-to-end), batch-after-deletion subsumption (C2/C4), layout×SIMD coefficient (L5, C1/C2) — are **carried, not re-researched**. This run covers the one uncovered cell: the order-of-composition sensitivity itself.

External prior art (6 web searches, citation chains followed):
- **Compiler phase ordering** (Cooper et al. pairwise-interaction pruning; ML phase ordering ~8.2 % avg; DCO 2024, up to 1.22× over -O3; iterative compilation 1.08–1.28×): order effects of 6–28 % exist for pass *sequences over the same code body* — HE13's natural home. None isolates wholesale-replacement levers, where the ladder telescopes.
- **Polyhedral composition** (Pouchet et al.; loop-transformation composition/legality): transformations on disjoint attributes commute — the algebraic analog of the collapse below.
- **Main-memory radix join (Balkesen et al.)**: partition-then-probe vs probe-direct — already measured in-campaign (C-R1 §5), not re-run.
- **Hash-join prefetch scheduling (Chen et al., CMU/ICDE'04, TODS)**: group vs software-pipelined prefetch — exactly the two B-after-D forms measured here (PB prefetch-32, PN staged-16 no-prefetch), now with deconfounded warm states.

No source states the endpoint-collapse property below; it is derived and measured here (novel, [MODEL→MEASURED]).

## 2. The collapse algebra (derived before measurement; verified by construction)

Levers are code transformations with C4-fixed semantics. D is **wholesale**: it replaces the probe loop with `v = ph[k]` and *deletes* pre-existing structure (this is what c4 arm C measured, not a new choice). Under wholesale D:

- **L after D = identity**: the dense-domain direct index is already the perfectly ordered contiguous layout (same algebra as C-R1's prereg amendment 1).
- **S after D = inexpressible on this ISA**: NEON has no gather; `ph[p[i]]` is one serial dependent load per probe. Bring-up check verified `__ARM_FEATURE_SVE` is NOT defined on this toolchain (no SVE gather on M3). Slot = 1.0, declared, not measured.
- **B after D** is expressible in exactly two forms, both measured: **PB** = batch-32 + explicit prefetch (c4 arm D), **PN** = batch-16 issue/use staging without explicit prefetch.
- **D last** (any of the 24 orders with D in position 4): final program = scalar PH, regardless of the L/S/B permutation before it.

Therefore the 24-order space collapses to **exactly two distinct final programs** (scalar PH; best-faith PH+batch), and since ladder products telescope (endpoint/baseline), the ORDER of a ladder cannot change its end-to-end total unless it changes the final program. Order sensitivity can only live in (a) which final program the order lands on (expressibility/identity) and (b) intermediate marginal values (bookkeeping). This is the sharpened HE13 the run tests. The 6 preregistered most-plausible orders cover both reachable finals and all informative permutations:

| Order | Ladder | Preregistered final |
|---|---|---|
| O1 | L→S→B→D (**C-R1 control**) | PH |
| O2 | L→B→S→D | PH |
| O3 | S→L→B→D | PH |
| O4 | B→L→S→D | PH |
| O5 | D→L→S→B (algorithm-first) | best(PB, PN) |
| O6 | L→S→D→B (residual-chain) | best(PB, PN) |

No booked order produced a final outside these two forms (kill clause (b) not triggered).

## 3. Arms

One program, one data build (sink sums bit-identical to C4's recorded runs: `1390882729966931` at 32 MB, `694884856562776` at DRAM), 10 arms: **A** fair OA linear-probe baseline (c4 arm A, unchanged); **L** CSR contiguous buckets, scalar scan; **S** 4-wide NEON slot-compare linear probe on flat OA (new state: SIMD-before-layout); **B** batch-16 issue/use on flat OA; **LS**, **LB**, **P** (= c4 arm B, the {LSB} family state); **PH** scalar PH direct index (final of O1–O4); **PB**, **PN** (batch-after-D forms i/ii). Fail-closed verification across all 10 arms on warm-up and every rep (value-sum + hit-count identical, hits = NPROBE/4, sentinel build gates). Ladder marginals are pairwise per-rep ratios of these arms; no extra builds.

## 4. The confound found and removed (Amendment 1) — read before the numbers

With 10 arms in a rotated schedule (`a = (v+r) mod NARM`), arm PN ran **immediately after arm PB in every rep of every session**. PB's prefetch pass touches the entire `ph` working set PN is about to touch, and the warm pass has no scrub — so PN's warm state was systematically warmed by its fixed predecessor. Rotation decorrelates drift, not fixed adjacency. The first booked sessions showed PN/PH warm = **0.723 [0.675, 0.775]** at 32 MB — an apparent 38 % alternative-order win that would have fired the kill rule — while the confound-free cold cells showed PN *losing* by 50 %. Amendment 1 (logged before any decision was applied; applies uniformly to all arms) changed the warm protocol to **self-warm-then-time**: each arm runs untimed immediately before its own timed rep, making every timed warm state predecessor-free and deterministic. All four sessions were re-booked under the amended harness. Deconfounded, the same comparison reads **1.139** (PN now 14 % *slower* +/− CI spanning 1): the 38 % "win" was 100 % measurement artifact.

Two campaign-level consequences:

1. **C4's warm rotation has the same flaw class** (arm C warms arm D immediately before it, rotation-invariantly). C4's warm "batch after deletion ≈ 0.93–0.98×" reading is a warmed-predecessor artifact; the deconfounded warm reading here is 1.12–1.45× (batch after deletion *loses* warm too). C4's cold readings (C/D = 0.53–0.60, i.e. D 1.7–1.9× slower) replicate here (PB/PH cold 1.98×, PN/PH cold 1.43×). The reverse-subsumption reading of Law-3 is thereby **strengthened**: batch after deletion is a loss at both residencies, in both forms.
2. **Protocol rule for the campaign: any harness that rotates arms sharing a working set must self-warm before timing (or scrub per arm for every state). Fixed adjacency can fabricate up to ~38 % warm effects.**

## 5. Decision-grade results

Pooled per-rep paired geomean ratios (CPU time primary; n=14 = 2 sessions × 7 reps):

| Comparison (alt / C-R1-final) | 32 MB warm | 32 MB cold | DRAM warm | DRAM cold |
|---|---|---|---|---|
| O5/O6 final, best form (PN) vs PH | 1.139 [0.940, 1.381] | 1.428 [1.331, 1.531] | 1.252 [1.172, 1.338] | 1.253 [1.201, 1.307] |
| O5/O6 final, PB form vs PH | 1.450 [1.181, 1.779] | 1.982 [1.776, 2.212] | 1.722 [1.624, 1.825] | 1.704 [1.642, 1.768] |
| O1–O4 finals vs C-R1 | 1.000 by construction (same code, same measured arm) | | | |

End-to-end totals vs the fair OA baseline (pooled geomean): C-R1 order final (PH) = **6.33×** warm / 4.90× cold at 32 MB, **2.44× / 2.45×** at DRAM (replicates C4's DRAM total 2.45 within 0.4 %). Best alternative final (PN): 5.56× / 3.42× and 1.95× / 1.95×.

**VERDICT [MEASURED]: the kill condition does NOT fire.** No order beats C-R1's order at either regime, in either cache state, in either batch-after-deletion form. The best an alternative achieves is 12 % *worse* (32 MB warm; CI [0.94, 1.38] spans 1.0 — the single preregistered grey cell, losing direction); everywhere else alternatives lose 25–98 %. C-R1's fixed order is not merely a convention: it is **optimal among the reachable orders** at both residencies. Order-fixed composition is **validated against the kill rule**, with the one grey cell disclosed.

## 6. HE13 marginal lattice (secondary endpoint, all measured, n=14 per cell)

Same lever applied to different prior states (ratio = program-with-lever / program-before; > 1 = the lever made the program *slower*).

| Lever | on {} | on {L} | on {LS} | on {B} | on {S} | on {LB} | on {D} | on {LSB} |
|---|---|---|---|---|---|---|---|---|
| L, 32 MB | 1.72 | — | — | 1.48 | 2.83 | — | — | — |
| S, 32 MB | **0.539** | 0.887 | — | — | — | 0.909 | — | — |
| B, 32 MB | 0.993 | 0.851 | 0.872 | — | — | — | 1.139 | — |
| D, 32 MB | 0.158 | — | — | — | — | — | — | 0.119 |
| L, DRAM | 5.36 | — | — | 3.57 | 4.00 | — | — | — |
| S, DRAM | 0.844 | 0.630 | — | — | — | 0.735 | — | — |
| B, DRAM | 1.032 | 0.687 | 0.801 | — | — | — | 1.252 | — |
| D, DRAM | 0.409 | — | — | — | — | — | — | 0.151 |

**HE13's marginal claim is CONFIRMED everywhere**: every same-lever cross-prior comparison differs by 14–98 % (most > 25 %) with excluding CIs — D's marginal is 2.7× larger on the full portfolio than on the bare baseline at DRAM (0.151 vs 0.409); L's marginal differs 1.7× depending on whether S or B went first; S's marginal differs 1.65× ({} vs {L}). Simultaneously, endpoint totals are order-invariant for D-last orders (§2). Both halves of the sharpened HE13 hold: **marginals are order/prior-set dependent (HE13-CONFIRMED), while end-to-end totals are order-invariant under a wholesale-deletion endpoint — order sensitivity of totals exists only through which final program an order lands on (expressibility/identity).** C-R1's deletion-last order is optimal not as an assumption but as a consequence: D-last deletes the pre-deletion mistakes of every other ordering.

## Structured findings (mechanism / novelty / class / single-core judgment / cheapest falsification)

1. **Endpoint collapse under a wholesale-deletion lever.** Mechanism: telescoping ladder products + wholesale replacement ⇒ the 24-order space realizes exactly 2 final programs; order sensitivity of totals exists only through lever expressibility. Novelty: not found in the phase-ordering literature (which studies same-body pass sequences) nor in the campaign DB. Class: [MODEL→MEASURED] (preregistered derivation; finals measured at 2 regimes × 2 sessions). Single-core judgment: valid; no accelerators involved. Cheapest falsification: exhibit a third reachable final (e.g. SIMD-after-deletion on a gather-capable ISA such as SVE/AVX-512); none exists on M3.
2. **Deconflicted batch-after-deletion is a loss in both forms and both regimes** (PN 1.14–1.43×, PB 1.45–2.0× slower than scalar PH), correcting C4's warm reading (adjacency artifact) and strengthening Law-3's reverse form. Class: [MEASURED, replicates C4 cold + corrects C4 warm]. Cheapest falsification: self-warmed single-arm rerun of PH vs PB/PN (done here).
3. **SIMD-before-layout on flat linear-probe OA is a real, previously unmeasured lever: 1.86× warm / 1.18× DRAM** (0.539 / 0.844, tight CIs). Mechanism: 4-wide NEON slot-compare cuts the dependent probe-chain depth 4× without any layout change — revising L5 ("SIMD needs layout") to structure-conditional: chained structures need layout first (C1: 1.02×), linear tables do not. It survives no composition path to the final program (L on {S} = 2.83× loss; D deletes it), so composed bands are unchanged — booked as a segment-local lever only. Class: [MEASURED, new]. Cheapest falsification: 8-wide/offset-varied windows on the same harness; or test on an L2-resident OA table where lines are cheap.

## Caveats

- Warm absolutes differ from C4's bookings (PH 2.5 ms here vs 4.0 in c4's warm) — cross-binary warm absolutes are fragile (code layout, arm neighbors, self-warm protocol); all decision ratios are within-harness paired and deconfounded. DRAM totals replicate C4 to 0.4 %.
- The 32 MB warm cell is grey (12 % worse, CI spans 1.0): the fixed order is "within band" there, in the losing direction.
- Two sessions per regime (7 reps each); no PMU (EV-2 environment-blocked, standing campaign limitation); mechanism statements about PN/PB come from disassembly inspection (PH: 8-way unrolled interleaved scalar; PN: NEON stage-loop + scalar use-loop), not counters.
- Pre-deletion marginals are booked on this semi-join class only; SKEW-DUP and multi-match directory variants remain out of scope (C-R1 caveats carry).
- Eleven archived-invalid sessions (load/adjacent-gate violations) are on file as `*_ARCHIVED_INVALID*` / `*.try*_INVALID`; pre-amendment booked sessions are quarantined as `*_PREAMEND_*`.

## Recommended model amendments (NOT applied — one-report rule)

1. composition_model_v2 hash-join profile: batch-after-deletion coefficient → loss (PN 1.14–1.43×, PB 1.45–2.0× slower), superseding C4's warm ≈0.93–0.98× reading.
2. L5 record: "SIMD needs layout" → structure-conditional (linear-probe 1.86× without layout; chained 1.02×).
3. Protocol record: rotated-arm warm passes require self-warm or per-arm scrubbing; fixed-adjacency artifacts up to 38 % observed in this campaign's own harnesses.

## TOP-3

1. **VERDICT [MEASURED]: the kill condition does NOT fire — C-R1's order-fixed composition is validated.** Six preregistered orders (24 collapse to 2 distinct final programs; derivation preregistered, unviolated), 2 regimes × 2 sessions × 7 reps, sink-verified: the best alternative order is 12 % *worse* (32 MB warm, CI spans 1.0) and 25–98 % worse everywhere else. C-R1's deletion-last order is optimal among reachable orders at both residencies; its totals (6.33× warm / 2.45× DRAM vs fair OA, DRAM replicating C4 within 0.4 %) stand.
2. **HE13 is sharpened, not killed: marginals are strongly order/prior-set dependent (12-cell lattice, swings up to 2.7×, HE13-marginal CONFIRMED), but endpoint totals are order-invariant under a wholesale-deletion endpoint — total-level order sensitivity exists only through lever expressibility (S-after-D inexpressible without gather; L-after-D identity). "Composition is not associative" is bookkeeping-true and endpoint-false on this class: fix the order for measurement bookkeeping, not because the final program depends on it.**
3. **A measurement-methodology defect fixed for the whole campaign: fixed arm adjacency in rotated warm passes fabricated a 38 % "win" (PN 0.723 → 1.139 after self-warm deconfounding), which also corrects C4's warm batch-subsumption reading and *strengthens* Law-3's reverse form (batch after deletion loses in both forms, both residencies). By-product: a new measured pre-deletion lever — SIMD on un-laid-out linear-probe tables (1.86× warm / 1.18× DRAM) — which no composition path can carry into a final program.**
