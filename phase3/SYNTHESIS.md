# Phase 3 Synthesis: Closing the 10× Gap — What the Campaign Settled

Integrates five lane reports (1,515 lines), the clean-checkout reproduction, and
the E2d measurements. Phase 2's `SYNTHESIS.md` is preserved; where they conflict,
**this file wins.** Evidence labels throughout; nothing below is unaudited.

## 1. Claims reproduced / falsified this phase

| Claim | Verdict | Evidence |
|---|---|---|
| Phase 2 measured results replicate | **REPLICATED** (clean clone, ratios hold; absolute numbers noisy under load) | `phase3/lane_experiments.md` §A |
| E2b "10.3× software futures PoC" | **WITHDRAWN** — plain OoO with a fused 4-accumulator loop runs 0.53 ns/deref vs staged 0.58; the 10–13× is the OoO MLP ceiling on a 32-chain workload we constructed; explicit staging is worth ≤1.8× (consistent with AMAC 2.3×, PVLDB 2015) | `phase3/lane_redteam.md` §1, measured |
| E2c "1.35× is the real-workload ceiling" | **SPLIT** — marginal batching gain real; ceiling refuted: well-engineered probe (contiguous bucket layout + batched head issue + prefetch) measures **5.4×**, layout alone **3.7×** (consistent with Chen et al., ICDE 2004) | `phase3/lane_redteam.md` §2, measured |
| "12.8× compressed execution" (arXiv:2506.10092) | **STRUCK as pillar** — GPU-only work (A100 vs HeavyDB on the same A100); composite of engine-vs-engine; second 12.8× is GPU vs 64-vCPU SQL Server. Honest single-core T2-class compression multiplier: **~2×** (1.5–3×; 2.02× geomean on 38 real BI queries, 10 of 38 *slow down*) | `phase3/lane_compressed_execution.md` |
| AMU 2.42× as W2/DRAM-latency input | **REGIME ERROR** — measured at 1 µs far-memory latency (11× at 2 µs, in-order NutShell FPGA); does not license DRAM-latency core-side use; honest core-side W2 hardware ceiling drops to **~1.3–1.6×** | `phase3/lane_hardware_enablers.md` |
| Hermes headline numbers | **CORRECTED** to paper's own: +11.5% standalone, +5.4–6.2% on top of Pythia; but artifact is production-grade and public (CMU-SAFARI/Hermes) — E7' is cheap and honest now | `lane_hardware_enablers.md` |
| DiAG 1.18× as dataflow cap | **CONFIRMED as datapoint, WEAKENED as ceiling** — fair baseline (12-core 8-issue OoO, freq-normalized), but area never normalized (88 mm² @ 45 nm for 512 PEs) and Fmax risk unquantified (synthesized mesh could be ~0.3–0.45× effective) | `lane_redteam.md` §3 |
| T2 portfolio 4.5–5.7× | **WEAKENED to ≈3.2–5.0×** (memory-factor overlap, 1.25×→1.1× frequency, security tax omitted); 10× needs algorithmic multiplier **≥5.0–6.2× (≥6.3–7.8× hardened)** | `lane_redteam.md` §4 |

## 2. The strongest new result of the campaign

**The software ceiling on W2-class workloads is ~4× higher than Phase 2 believed —
and it's mundane engineering, not exotic algorithms.** Same hash-join workload,
same sinks: **5.4×** from contiguous bucket layout + batched head issue +
prefetch (layout alone 3.7×) — **independently reproduced at 4.2× without
prefetch** (E2f, sink-verified identical work; first run caught and fixed an
uninitialized-sums bug via the sink check). This is [MEASURED], reproduces Chen
et al. (ICDE 2004, 2.0–2.9×) and exceeds it, and directly attacks the "algorithmic multiplier
must be exotic" narrative. E2d added: batch recovery *grows with latency*
(11.6×/13.8×/18.2× at 1/4/16 MB tables), and prefetch composes weakly with batch
(≈0 additional) — prefetch×batch must never be multiplied in a portfolio.

## 3. Measured T1 / T2 / T3 positions after Phase 3

- **T1 (single workload):** multiple measured ≥4–10× paths exist software-only
  (GraphBLAS-class representation switches 16–783× vs shipping engines — caveat:
  baseline-engine inefficiency embedded; direction-optimizing BFS 2.4–4.6×;
  event-driven sim 4–10×; rustc incremental rebuild ≈67× on edit-heavy phases).
- **T2 (representative suite):** hardware portfolio **≈3.2–5.0×**; compression
  adds **~2×** (band: 1.5–3×, honest, with layout costs); incremental adds ≈1.0×
  on batch workloads (wins only on update-heavy phases); representation-switch
  engineering adds measurably ~1.5–2× per dominant class (hash-join evidence:
  5.4× on W2 segment). **Gap to 10× after all measured classes: ~1.3–2×** —
  no longer a fantasy multiple, but not yet demonstrated as a composed whole.
- **T3 (legacy binary):** ~2.7–3.6× stands (hardware enablers shrank, not grew).
- **10× remains unproven as an end-to-end composed result** on any T2 suite. The
  campaign's honest claim: the gap narrowed from "requires a miracle multiplier"
  to "requires ~1.3–2× composed on top of five individually-measured classes."

## 4. The decisive remaining experiments (cheapest-first)

1. **F3 (lane_algorithm_discovery):** GraphBLAS vs hand-tuned single-core CSR —
   isolates the true algorithmic component of the 16–783× claims; decides
   whether representation switching survives as the ≥4× T2 class. Days.
2. **E2f:** engineered batch probe forms (remove per-node bookkeeping; layout
   first, not wider K — red team's directive). Already 5.4×; next form target
   ~2× more. Days.
3. **E3.0 coverage census** (LLVM/MLIR/Polygeist — build in progress): what
   fraction of real program time is extractable-and-profitable DFGs. ~1–2 weeks.
4. **DiAG Fmax reconstruction** (lane_redteam §3): one paper + 45 nm synthesis
   data decides whether dataflow is capped at 1.18× or ~0.3× effective. Days.
5. **E7' with Hermes public code:** honest pricing of hierarchy-latency removal
   (+11.5% standalone anchor) in ChampSim. ~1 week.
6. **E9' / Ravenel HPCA 2025 replication:** speculative dependent-load issue
   from predicted addresses — the only remaining serial-chain hardware lever.

## 5. Ranked engineering path (current best knowledge)

1. **Now (software-only, shipping silicon):** layout + batch + prefetch
   engineering per workload class (measured 3.7–5.4× on W2 kernel; vector/quant
   ~3× on W3; PGO/LTO/BOLT ~1.2×) → ~4–6× class-by-class, *if* applications are
   re-engineered. This is the T1/T2.5 position today.
2. **Near-term (hardware, conventional):** 16-wide clustered + Hermes-class
   bypass + big windows + compression-friendly memory → the ≈3.2–5.0× portfolio
   over the *same* software baseline.
3. **The 10× endgame:** compose 1+2 with structural algorithm classes
   (compressed execution as default via Parquet/FastLanes; incremental/memoized
   maintenance phases; representation switches per domain) — measured pieces
   sum to ~1.3–2× remaining gap, which is *engineering*, not physics.
4. **Serial-chain workloads are the residual hard wall** (hardware-only:
   IMPICA-class + address prediction; E9' is last chance).

## 6. Honesty ledger (cycle 3)

- 2 of our own claims withdrawn/corrected under red-team attack (E2b mechanism,
  E2c ceiling); 1 external pillar struck (12.8× GPU composite); 1 regime error
  corrected (AMU); 2 citation corrections (MIMDRAM HPCA'24; Yggdrasil NeurIPS'16).
- 1 unverifiable thread dropped per report (Sherlok, PID vectorized, Wigner
  algorithm on CPU, BitSlicer).
- Baseline-fairness caveats recorded where wins embed opponent inefficiency
  (GraphBLAS 783× vs slow DB; DuckDB vs SQLite).
- Open items carried forward: DiAG Fmax, E3.0 build (LLVM installing), E2f,
  F3, E7', E9'.
