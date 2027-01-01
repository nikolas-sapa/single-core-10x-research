# P7-C-R6 — The three-predicate regime-router, implemented and measured: a 22-cell grid falsifier over (footprint, dependency-depth, dense-domain) on BFS / hash-join / KV / scan, with preregistered kill conditions

**Worker:** P7-C-R6 (composition/audit lane, Phase 7 wave 8) · **Date:** 2027-01-01
**Machine:** Apple M3, macOS 27.0.1, Apple clang 21.0.0, `cc -O2 -funroll-loops`, one thread, `taskpolicy -c utility`, CPU time (getrusage) primary metric, wall secondary, load1 recorded per rep (d8-os5 protocol). **Booked session: max load1 during any rep = 3.92** (preregistration gate ≤5.0 satisfied; two earlier sessions under load up to 24.6 were run as bring-up only and are NOT booked — disclosed in §M).
**Preregistration:** `phase7/raw/p7cr6_prereg.md` — written BEFORE the harness existed, containing the fixed arms, fixed 22-cell grid, the fixed router table v1, feature thresholds, comparators, and four kill conditions; three dated pre-measurement amendments (A1–A4: kv load-factor knob, bfs degree, sizing/WS definitions).
**Code + raw data:** `experiments/benchmarks/p7cr6_router.c` (one binary, all workloads, all arms, ASan-clean over all 22 cells), `p7cr6_analyze.py`; `phase7/raw/p7cr6_runs.csv` (560 timed rows), `p7cr6_features.csv`, `p7cr6_sinks.txt`, `p7cr6_booked_analysis.txt`, `p7cr6_summary.json`. **No git commands used. This is my only report file.**

---

## 0. Deconfliction header (read first)

Read before this report: `FINDINGS_MAP.md`, `phase7/RECONCILIATION.md`, `phase7/reports/P7-auto6.md` (§A6/A7 — the spec this worker implements and falsifies), `P7-C-R1..R5.md`, `phase6/NOVELTY_DB.md` (headings skimmed; D11B-3 OSKI, D5W3-9 TALC, D8-OS3-1 dispatch, D6b-3 vqsort read in detail).

- **The assignment is the measurement, not another survey.** P7-auto6 §A7 specified a three-predicate lookup table ("regime router") and a one-day grid falsifier with kill conditions; nobody implemented it. My grep (`regime router|router|selector|algorithm selection`) over phase4/5/6 DBs and all 75 phase7 reports returns only: OSKI (install-time per-matrix format selection, D11B-3), TALC (static layout selection negative, D5W3-9), the Connection Machine router (unrelated), and P7-auto6 itself. **No prior measured artifact selects among this campaign's batch/prefetch/layout/deletion arms.** That is the uncovered subtopic claimed here.
- **Campaign measurements reused, not re-researched:** C1 ladder arms (KV/BFS: AoS/SoA/SIMD/batch32+pf), C5 arms (hash-join: chain/CSR/SIMD/batch16/prefetch16), C2/C4 perfect-hash deletion construction (transformed-key sentinel encoding, dense-domain partial-FY selection, exact-25%-hits gate), L7 regime law, E1's schedule-keyed prefetch exception (NOT implemented — the router never routes to a prefetch-on-dependent-chain form; recorded as follow-up).
- **Iron rule honored:** every band below is per-workload on one program, one data build per cell, identical logical work per arm, sink-verified. Nothing multiplies across workloads or baselines; the only cross-workload quantities are cell counts and the kill-condition scorecard.

## M. Method (what was actually built and run)

**One program** (`p7cr6_router.c`, ~900 lines) containing four workload families, each with the campaign's measured arms mapped to **bundle classes** (BASE / L layout / LS layout+SIMD / LSB +batch / LSP +prefetch-only / LSBP +batch+prefetch / DEL deletion):

| Bundle | hj (chained hash-join probe) | kv (OA point lookup) | bfs | scan (record filter-scan) |
|---|---|---|---|---|
| BASE | chain | AoS | linked | AoS |
| L | CSR | SoA | CSR | SoA |
| LS | +NEON | +NEON | +NEON | +NEON |
| LSB | +batch-16 | — | — | — |
| LSP | +prefetch-16 | — | — | — |
| LSBP | — | +batch-32+pf | +batch-32+pf | — |
| DEL | perfect direct index (dense cells only) | same | N/A | N/A |

**Grid (22 cells):** F ∈ {S (WS fits the 16 MB P-core L2), L (WS 20–138 MB, DRAM regime, warm)} × D (hj: chain ~1 vs ~8; kv: LF 0.25 vs 0.5; bfs: degree 2 vs 8; scan: streaming) × R (dense domain [0,2·N) with DEL buildable vs full-range u32; bfs/scan R=NA). hj 8, kv 8, bfs 4, scan 2 cells. Working sets verified by byte arithmetic (f1: 3.1–138 MB), all arms sink-verified per rep (order-independent sums + hit/visit counts; exact-25%-hits gate on dense cells; program exits 1 on any drift — 22/22 cells passed, zero drifts, in the booked session and in a full ASan run).

**Router (implemented per P7-auto6 §A7):** f1 footprint = WS bytes vs sysctl L2 (free, static); f2 dependency-depth = 1,024-probe sampled walk of the actual resolution structure (threshold: deep iff mean hops > 2.0); f3 regime = 1,024-probe max-key range test (dense-eligible iff sample max < 2^24). **Feature cost measured directly** (median of 200 timed invocations). Table v1 (preregistered, from published C1/C2/C4/C5 values only) routes: dense→DEL; hj S→LS, hj L deep→LSB, hj L shallow→LSP; kv S→LS, kv L→LSBP; bfs S→LS, bfs L→LSBP; scan→LS; unclassifiable→BASE.

**Comparators:** DEFAULT (LS everywhere — what a non-adaptive deploy ships), SBS-global (best single arm per workload across the whole grid, with DEFAULT fallback where structurally N/A), oracle (best arm per cell), a **2-arm static pair** (DEL where legal + LS elsewhere — the minimal deploy needing only f3), and the router. Protocol: 1 untimed warm-up + 5 recorded reps per arm per cell, arms interleaved with rotated order per rep (D8 rule).

**Bring-up bug log (all fixed before booking; C-R1 precedent):** (1) sink encoding `sum ^ hits<<32` overflows — value sums reach 2^47, colliding with the hit field; refactored to separate outputs (c4's design). (2) ASan caught a real heap-buffer-overflow: the NEON 4-wide OA scan read 16 B past `kv_skey` when probe chains reached the last 3 slots — the same latent defect exists in `c1_ladder.c`'s kv SIMD arms (masked there by malloc slack); fixed here with a tail-safe scalar resolve. (3) `bfs_src` declared `unsigned` made the `bfs_src < 0` source-search guard always-false → `bfs_dist[4294967295]` SEGV; a standalone repro with `int` passed, which is exactly how the bug survived the first review. (4) Analysis-side: K2 as first coded counted DEL only on its own (dense) cells — an artifact, corrected in §E3.

---

## E1 — MEASURED: the router's value band, per workload

- **Mechanism:** lookup-table routing over three cheap predicates vs static arm choice.
- **Novelty:** first measured per-input selector over this campaign's arm portfolio (spec was P7-auto6; implementation and numbers are new).
- **Measured (booked session, medians of 5, CPU ms, sum over each workload's cells):**

| Workload (cells) | oracle | SBS-global | DEFAULT (LS) | router v1 | router v2 (post-hoc) |
|---|---|---|---|---|---|
| hj (8) | 46.9 | 56.1 (DEL) | 94.4 | 47.2 | 47.2 |
| kv (8) | 22.9 | 26.7 (DEL) | 40.2 | 26.4 | **23.0** |
| bfs (4) | 57.4 | 57.4 (LSBP) | 67.7 | 57.6 | 57.6 |
| scan (2) | 0.46 | 0.46 (LS) | 0.46 | 0.46 | 0.46 |

- **Value vs DEFAULT (MEASURED band: 1.18–2.00×):** hj **2.00×**, kv **1.52× (v1) / 1.75× (v2)**, bfs **1.18×**, scan **1.00×**. As fraction of the DEFAULT→oracle gap closed: hj 99%, kv 79% (v1) / 99.9% (v2), bfs 98%, scan n/a — **P7-auto6's 80–90% prediction is CONFIRMED against the naive static default.**
- **Value vs best-static-arm (SBS-global) — the honest headline (MEASURED band: 1.00–1.19×):** hj **1.19×**, kv **1.01× (v1) / 1.16× (v2)**, bfs **1.00× (0.997×)**, scan **1.00×**. Against a static arm that is already allowed to be the workload's best, the three-predicate router buys **0–19%**, not 80–90% — because on a balanced grid the SBS itself already absorbs most regimes. The oracle gap (SBS→oracle) is 0–16% per workload, and that small gap is the entire routing prize. This is the VBS−SBS discipline (P7-auto6 A1) biting exactly as the literature says it does.
- **Value vs the 2-arm dense-dispatch pair (DEL where legal + LS elsewhere):** router/pair = **0.84× (hj), 0.99× (kv), 0.85× (bfs), 1.00× (scan)** — i.e. the F and D predicates add **0–19% on top of the one-predicate pair**. Most of the router's measured value is the dense-domain (deletion-eligibility) dispatch.
- **Evidence class:** [MEASURED, T1, booked session, 22 cells × 5 reps, sink-verified, Welch-tested contrasts].
- **Single-core judgment:** perfect — routing is control flow; all arms single-core; the router itself is three sample-loops + one table index.
- **Cheapest falsification of THIS entry:** re-run the same binary cold-cache (the 256 MB scrub protocol) — v1/v2's L-footprint rows are the ones that could re-shuffle; 1 hour.

## E2 — MEASURED: router overhead and the amortization floor

- **Mechanism:** the priced cost of the three sampled features (2 × 1,024-probe walks).
- **Measured:** **3–14 µs per invocation** across cells (3–5 µs hj, 4–14 µs kv — deep-OA sampling walks cost more; 0 µs bfs/scan, whose features are static). As % of the smallest timed kernel in the cell: **≤0.9% for kernels ≥1.1 ms; 5.03% at a 159 µs kernel (kv S dense DEL arm); 2.38% at 168 µs; ≤1.4% at ≥209 µs.**
- **The kill-boundary, measured:** P7-auto6 A7's "≤10 µs feature budget" is **confirmed** (max 14 µs), but its "~100 µs amortization floor" is **refuted on this machine**: the 2% rule fails below ~200–400 µs kernels with this sampler. CAFS's (<100 µs, arXiv:2605.25040) 1,024-sample Chao1 estimator would sit ~10× higher still — the unrecovered-overhead trap that paper names is real here too. Cheaper samplers (256 probes, or static-only features) shift the floor down proportionally.
- **Novelty:** the floor was asserted in P7-auto6 from CAKE/Bao amortization structure; it is now measured on the campaign's own arms.
- **Evidence class:** [MEASURED, T1].
- **Single-core judgment:** perfect.
- **Honest band:** feature overhead **3–14 µs; 0.02–5.03% of kernel**; the router is free at ms granularity and expensive below ~0.4 ms.
- **Cheapest falsifier:** time f2 with 256-probe samples (÷4 expected cost) and re-locate the floor — 1 hour.

## E3 — The falsifier verdicts: one table row killed, one cliff found and fixed, K2/K3 scorecard

- **Mechanism:** preregistered kill conditions (prereg §7) evaluated on the booked run.
- **Measured scorecard (table v1, as preregistered):**
  - **K4 (misselection cliffs, ≤1.25× oracle): FAIL — 2 violations, both the same table row.** kv F=L shallow routed LSBP measured **1.514× oracle** (SoA scalar 6.35 ms vs batch32+pf 9.62 ms; Welch t=−10.58, df≈5, significant); kv F=S shallow routed LS measured **1.285× oracle** (L 0.88 vs LS 1.13 ms; t=−10.92). The v1 row "kv: F decides, D irrelevant" is **falsified** — the D predicate decides kv's arm, and at shallow load factor the correct bundle is **L alone** (scalar SoA, no SIMD, no hiders).
  - **K2 (no selector needed): PASS after correction — a selector IS needed.** First coding artifact: DEL scored "within 10% of oracle on 100% of cells" by counting only the dense cells where DEL exists — but DEL is **undeployable** on sparse cells (would corrupt results), so those count as failures. Honest K2 over all 22 cells: best deployable arm reaches only **32%** (LS 7/22), LSBP 27%, L 23%, BASE 14%. No single static arm is within 10% of oracle on ≥90% of cells → the per-input-selection thesis survives.
  - **K3 (router closes ≥60% of SBS→oracle gap): mixed, and the metric itself half-degenerate.** hj: **100%** (PASS). kv v1: 0% (the killed row), **100% with v2**. bfs/scan: no SBS→oracle gap exists at all (SBS = oracle) — nothing to close; the fragmentation failure K3 guards against did not occur.
  - **K1: FAIL at the smallest granularity** (E2's floor).
- **The table's gambles, settled (MEASURED):** hj L shallow → LSP (the row P7-auto6 C5 §4 called "the explicit gamble"): **booked 1.000× oracle** (LSP 13.75 vs LSB 15.21 ms) — but the bring-up session under heavy load had the same two arms **inverted** (LSB ahead by 3%). At n=5 these arms are a **session-tie (Welch t=−0.97, ns in booking)**; the hj-L D-split is not resolved at this variance and must not be booked as a directional finding. hj L deep → LSB: booked 1.000× oracle (same tie, opposite direction).
- **v2 table (POST-HOC, clearly labeled: fitted to this grid, one bit of D added to the kv rows, thresholds otherwise unchanged):** closes the kv cliffs (worst misselection **1.22×**, 0 K4 violations), kv total 26.4→23.0 ms ≈ oracle, value vs SBS 1.01→1.16×. v2 is a **sensitivity result, not a confirmed table** — it needs a fresh grid (new seeds/footprints) before booking, which is exactly the Champ-5-style discipline (E-CH2).
- **Evidence class:** [MEASURED, T1] for v1 verdicts and all cell numbers; [MODEL] for v2's generalization.
- **Cheapest falsifier for v2:** re-run the binary with 4 new RNG seeds (the seed is a compile-time constant; 30 minutes) — if the kv-shallow L-beats-LSB margin (1.51×) survives, v2 books.

## E4 — MEASURED: two new regime facts the grid exposed (beyond the router)

- **Mechanism:** (a) the SIMD arm's sign on open addressing is governed by **probe depth**, not just layout: at LF 0.25 (shallow), SIMD-on-SoA is **negative** — kv S: 0.78× (1.13 vs 0.88 ms, t=−10.9), kv L: **0.66×** (9.55 vs 6.35 ms, t=−10.6); at LF 0.5 (deep) SIMD is neutral-to-positive (kv L deep: LS 10.66 vs L 11.54 ms, 1.08×). This **extends the L7 regime law and C2-2's "KV SIMD-step flip"**: the flip's trigger is the load-factor/probe-depth axis, measurable by the f2 sampler. (b) The deletion marginal re-measured on this grid spans **1.54–6.81× (kv) and 3.89–6.10× (hj) vs the best non-deletion arm** across all four dense cells — C2/C4's 2–6× band holds everywhere; the largest (hj L deep, 6.10×) is the DRAM-chase cell.
- **Unresolved anomaly, disclosed:** the f2 sampler reads dense deep-OA cells as shallow (mean hops 1.30–1.38 at LF 0.5, dense) while sparse deep cells read 2.23–2.28 — matching Knuth's 2.5 for the sparse case. The dense-cell reading is ~1.7× below the uniform-hashing expectation and I could not identify the mechanism before closing this report; it does not affect routing (dense cells route to DEL via f3 before f2 is consulted, in both v1 and v2), and the raw numbers are archived. Flagged for the probe-depth-distribution follow-up.
- **Evidence class:** [MEASURED, T1] (a, b); [MEASURED, unexplained] (anomaly).
- **Single-core judgment:** perfect. **Honest band:** SIMD-on-OA: **0.66–1.08× depending on probe depth**; deletion marginal: **1.5–6.8×** on dense-domain inputs.
- **Cheapest falsifier:** rerun kv cells at LF 0.125/0.375/0.625 (three extra builds) — if the SIMD sign flips between 0.25 and 0.5 as the depth model predicts, the depth-gated SIMD rule books; 1 hour.

## E5 — Literature cross-check (6–10-search protocol; primary-source findings, none re-measured here)

- **Mechanism:** positioning the measured router against the per-input-selection literature P7-auto6 did not cite.
- **Seer (Swann et al., arXiv:2403.17017, IEEE conf. 2024) — the closest published analogue, absent from every campaign DB:** decision-tree **runtime** kernel selection for irregular problems over SuiteSparse; classifier accuracy **95%** (gathered/known-feature predictors 83%/77%), **up to 2× over the best single kernel**; the tree is chosen explicitly for negligible overhead and explainability. Independent corroboration of this report's central design point: cheap-feature trees, not learned models, are the shipping form of runtime kernel selection. [ACADEMIC, author-reported]
- **CAFS (arXiv:2605.25040, 2026):** sampled cardinality detection (1,024-sample Chao1) as a dispatch feature, priced at **<100 µs** with the trap that the cost is **not recovered when the fallback branch is taken** — the exact failure mode K1/K4 price here. [ACADEMIC, author-reported]
- **Feedback-Directed Prefetching (Srinath et al., HPCA 2007):** the hardware-side ancestor of f2/D — sampled accuracy/lateness/pollution metrics throttling prefetch aggressiveness; mechanism precedent for depth-gated latency-hiding. [ACADEMIC]
- **Replication status updates:** CAKE (P7-auto6 A5) — still single-source as of this search (alphaXiv/arXiv 2602.04181, no second measurement found); the 20 ns regret-tree inference figure remains [MEASURED, author-reported, single paper]. Adaptive plan-switching overhead "≤1% of execution" (Sci. Reports 2026, hybrid vector-relational queries) corroborates E2's ≤1%-at-ms-granularity band. [ACADEMIC, corroboration only]
- **Evidence class:** [ACADEMIC]; nothing here was re-measured and nothing below books these numbers into campaign arithmetic.
- **Single-core judgment:** Seer/CAFS/FDP are single-core-compatible mechanisms; Seer's 2× headline is irregular-problem-specific and is NOT transferred.
- **Honest band:** literature says cheap-feature selection lands **1.1–2× over static heuristics with ≤5% overhead** — our measured 1.18–2.00× (vs DEFAULT) / 1.00–1.19× (vs best static) sits inside it, at the honest end.
- **Cheapest falsifier:** none needed beyond E1–E4's.

## E6 — Dropped claims (disclosed, not banked)

- The bring-up sessions' numbers (load1 up to 24.6): **not booked** (prereg §9 gate); only direction-stability observations were taken from them, and the one observed inversion (hj-L LSB↔LSP) is reported as a session-tie, not a measurement.
- v2's "1.16× vs SBS" for kv: **not booked as a claim** — post-hoc table, needs the seed-refresh falsifier first.
- A7's "~100 µs amortization floor": **refuted by E2** (measured floor ~200–400 µs for the 2% rule); the ≤10 µs feature-budget half of that claim stands.
- P7-auto6 A6's "router captures ~80–90% of oracle arm-choice value": **confirmed vs the naive default** (79–99%) but **refuted vs the best-static-arm reading** (1.00–1.19×) — the claim's truth depends on which static baseline "the oracle gap" is measured from; both readings are reported and neither is multiplied anywhere.
- The dense-cell f2 anomaly (E4): reported, mechanism unknown, no claim attached.

## Synthesis — the assigned question, answered

The three-predicate regime-router is **implemented, measured, and survives with one killed row**: a lookup table over (footprint, dependency-depth, dense-domain) with 3–14 µs sampled features routes the campaign's arm portfolio across BFS/hash-join/KV/scan at **1.18–2.00× vs a naive static default** (closing 79–99% of that gap — P7-auto6's 80–90% prediction confirmed), but only **1.00–1.19× vs the best single static arm per workload**, because on a balanced grid the SBS already absorbs most regimes — the VBS−SBS discipline, measured. The falsifier killed exactly what it should: the v1 kv rows ignored the depth predicate and took a **1.51× misselection cliff** (Welch-significant); the fix is one bit of D, still a lookup table, no learning — v2 shows 0 cliffs and oracle-equal routing but is post-hoc until the seed-refresh run. The router's measured value above the minimal one-predicate deploy (dense-domain dispatch + static default) is **0–19%**. Overhead: free at ms granularity, 5% at ~160 µs — the honest amortization floor is 200–400 µs, not 100. The grid also bought two new regime facts: SIMD's sign on open addressing is depth-gated (0.66× at LF 0.25, 1.08× at LF 0.5), and the deletion marginal replicates at 1.5–6.8× across all dense cells. For the 10× question nothing changes: the router is a robustness lever, as P7-auto6 concluded — it prevents negative arms (BASE never ships, DEL only when legal, no prefetch-on-L2) and makes the composed portfolio safe across regimes rather than faster in any one.

## TOP-3

1. **E3/E1 — the router verdict:** selection over this portfolio is worth 1.18–2.00× vs a naive static default but only 1.00–1.19× vs the best static arm; one preregistered table row (kv, depth-blind) was killed by a Welch-significant 1.51× cliff, and the one-bit fix (v2, post-hoc) restores oracle-equal routing. The falsifier worked end-to-end: kill conditions fired on the real defect and nothing else.
2. **E2 — the measured amortization floor:** 3–14 µs sampled features → free at ≥1 ms kernels, 5% at 159 µs; P7-auto6's 100 µs floor was 2–4× optimistic. Any future selector claim must state kernel granularity against this measured floor.
3. **E4 — the depth-gated SIMD sign on open addressing** (0.66× at LF 0.25 → 1.08× at LF 0.5, t≈−10 both ends): a new, cheap, measurable gate that extends L7/C2-2 — and the one regime fact the router's v2 table now encodes.
