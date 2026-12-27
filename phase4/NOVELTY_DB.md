# Novelty Database — already-catalogued techniques (do NOT re-log as new)

Agents: before claiming a discovery, check here + `optimization_technique_compendium.md`/`_vol2.md`
+ `phase2/` + `phase3/` lane reports. Add new entries below in your division section.

## Already covered (abbreviated)

Front end: µop cache, LSD, wide/dual-cluster decode, fusion, trace cache.
Branch: TAGE-SC-L, perceptrons, LLBP, multipath/dual-path/wish branches, branch
runahead, dis/eager execution (Uht), predication.
Window/scheduling: CPR checkpoints, OoO commit, kilo-instruction, load-slice,
forward-slice, CRIB-lineage, clustered schedulers, memory rename/disambiguation,
critical-path scheduling, speculation confidence.
Memory: runahead (+continuous), Bingo/Pythia/MLOP/Sandbox prefetching,
feedback-directed control, Hermes bypass, AMU async loads, IMPICA, UPMEM/HBM-PIM,
ISCAS in-cache compute, MIMDRAM (PUD, HPCA'24), compression (BDI, decode-in-loop),
3D-stacked cache/X3D, huge pages, NUCA, dead-block, RRIP/Hawkeye.
ISA: SVE/RVV VLAs, AMX/SME tiles, scatter/gather+mask, dual-ISA translation,
SPM control, futures concept.
Compiler/software: PGO/LTO/BOLT/Propeller-class, devirt/inlining, auto-vectorization,
polyhedral/Polly, SoA/layout, JIT specialization, superoptimization, e-graphs
(compile-time), ERMSB-class micro-quirks (dark matter).
Algorithms: asymptotics, blocking, mixed precision+refinement, sparse formats,
sketching, memoization (software), differential dataflow/Adapton/incremental VMs
(cost tables in phase3), compressed execution (~2x T2 honest), succinct structures,
GraphBLAS/CSR/direction-optimizing, DuckDB-class engine switch, event-driven/RESPA.
Hardware-enabler evidence: AMU (µs-regime caveat), Hermes (+11.5%), Ravenel HPCA'25
(address prediction +38.4% in-order), 16-wide clustered (Inria TACO'15, +14.3/+29.6),
CRIB, Control-Flow Decoupling (MICRO'12).
Physical: GAA, PowerVia, resonant clocking, 3D hybrid bonding, HBM/on-package,
thermally-limited ~6 GHz (9.2 GHz helium record), perf/W knee ~4.5-5 GHz.
Excluded/negative: value prediction (probe-only), VLIW/EPIC, optical/neuromorphic/
quantum-as-CPU, SMT-as-single-thread, TTA standalone, stochastic computing,
Optane tiering, Multiscalar (boundary).

## New entries (Phase 4 — agents add below)

(empty — seeded by divisions)
