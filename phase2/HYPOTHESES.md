# Phase 2 Hypotheses Register

Phase 1 claims, restated as falsifiable hypotheses. Each gets an owner, a test,
and a status. Red team (Lane 7) actively hunts counterexamples.

| ID | Hypothesis (from Phase 1) | Test / falsification path | Status |
|---|---|---|---|
| H1 | Conventional architectural improvement caps at ~2× vs Skylake | Re-derive from shipping-core data (M1→M4, Zen4→5, Raptor→Arrow); look for counterexample cores | OPEN |
| H2 | 2× is the ceiling for *core-side-only* memory-latency gains | Simulate/derive larger-MLP + PIM combos; find papers exceeding it | OPEN |
| H3 | Suite-level 10× requires algorithmic freedom (T3 impossible with validated set) | Red team: search for technique portfolios raising T3 above 3.2× | OPEN |
| H4 | Dataflow mapping of real software is the decisive open question | Lane 3 full attack; smallest-experiment design | OPEN |
| H5 | Frequency/power wall: perf/W peaks ~4.5–5 GHz | Re-derive with alternative models; check sub-threshold/near-threshold & specialized pipelines | OPEN |
| H6 | M3 experiment: pointer chasing is compiler-immune (2.7× O0→O2) | Extend: try prefetch/SoA/prefetch-distance variants on M3; check "compile-only" tricks (unroll, batching) | OPEN |
| H7 | 8–10-wide is the practical OoO limit | Search for evidence of 12+ wide feasibility (Hwang?, ARM Zeus leaks, academic wide cores) | OPEN |
| H8 | Phase 1's 10.6×/10.2×/8.8× composed projections are attainable in simulation | Red team: audit composition math, overlapping assumptions, trace realism | OPEN |
| H9 | Async-load "futures" ISA is [THEORETICAL] only | Search for prior art (C*?, I-structures, ESP, asynchronous ISAs, CHERI-adjacent) that may upgrade it to ACADEMIC | OPEN |
| H10 | In-cache/near-memory compute integration is the only way to attack the DRAM-latency term | Search alternatives: pointer prediction, address-generation acceleration, hardware traversal engines | OPEN |
