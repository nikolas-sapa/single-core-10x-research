# Phase 2 Hypotheses Register

Phase 1 claims, restated as falsifiable hypotheses. Each gets an owner, a test,
and a status. Red team (Lane 7) actively hunts counterexamples.

| ID | Hypothesis (from Phase 1) | Test / falsification path | Status |
|---|---|---|---|
| H1 | Conventional architectural improvement caps at ~2× vs Skylake | Re-derive from shipping-core data (M1→M4, Zen4→5, Raptor→Arrow); look for counterexample cores | CONFIRMED-with-nuance (lane7): SPECspeed int ≤2.1×, Geekbench 6 up to 2.8× — ceiling is suite-dependent ±35% |
| H2 | 2× is the ceiling for *core-side-only* memory-latency gains | Simulate/derive larger-MLP + PIM combos; find papers exceeding it | WEAKENED FURTHER (lane2 + E2b): Zen5 = 58 misses in flight; and software issue/use decoupling measured 10.3× on latent-parallel pointer work (E2b) — the ceiling only holds for truly serial chains |
| H3 | Suite-level 10× requires algorithmic freedom (T3 impossible with validated set) | Red team: search for technique portfolios raising T3 above 3.2× | OPEN (no counterexample found in cycle 1) |
| H4 | Dataflow mapping of real software is the decisive open question | Lane 3 full attack; smallest-experiment design | REFUTED-in-framing (lane3): DiAG (ASPLOS 2021) shows mapping-in-hardware still yields ~1.18× on general code — the binding uncertainty is ILP-in-graphs, not mapping |
| H5 | Frequency/power wall: perf/W peaks ~4.5–5 GHz | Re-derive with alternative models; check sub-threshold/near-threshold & specialized pipelines | DIRECTION CONFIRMED, CALIBRATION WEAKENED (lanes 1,7): wall is thermal+PDN (9.2 GHz @ liquid helium on consumer silicon); model omits leakage, sustained-vs-burst V |
| H6 | M3 experiment: pointer chasing is compiler-immune (2.7× O0→O2) | Extend: try prefetch/SoA/prefetch-distance variants on M3; check "compile-only" tricks (unroll, batching) | CONFIRMED (corrected): real chase gains 1.08× O0→O2 (was 2.7× from a self-loop bug — see E2 correction) |
| H7 | 8–10-wide is the practical OoO limit | Search for evidence of 12+ wide feasibility (Hwang?, ARM Zeus leaks, academic wide cores) | WEAKENED→AMENDED (lane1): Inria TACO 2015 line shows 16-wide CLUSTERED issue at constant clock, +25–40% IPC; limit applies to monolithic schedulers only |
| H8 | Phase 1's 10.6×/10.2×/8.8× composed projections are attainable in simulation | Red team: audit composition math, overlapping assumptions, trace realism | WEAKENED (lane7): corrected T2 ≈ 4.5–5.7×; 10× requires algo multiplier ≥4.4–5.6× even granting every hardware claim |
| H9 | Async-load "futures" ISA is [THEORETICAL] only | Search for prior art (C*?, I-structures, ESP, asynchronous ISAs, CHERI-adjacent) that may upgrade it to ACADEMIC | UPGRADED (lane2): AMU (CARRV 2022→TACO 2024) — built RISC-V extension, loads commit without waiting, 2.42× on memory-bound workloads |
| H10 | In-cache/near-memory compute integration is the only way to attack the DRAM-latency term | Search alternatives: pointer prediction, address-generation acceleration, hardware traversal engines | WEAKENED (lane2): Hermes (MICRO 2022) predicts DRAM-bound loads and bypasses L1/L2/L3 probes; survives only for serial dependent chains |
