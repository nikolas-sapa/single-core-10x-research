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

## New entries (Phase 4 — merged from division reports)

### D1 (forgotten architectures)
- Ordered-shred speculation: single-core reduction of Swarm→Chronos→eSW lineage (ISCA'14–ISCA'22); never built/priced; falsify by emulating task-granular aborts in E2f probe.
- Tagged-memory resurrection: Arm MTE shipping + 2026 post-mortem shows tag-check is a pipeline hazard (fixable), not an architectural law (arXiv:2601.11786).
- CHERI-picking: capability metadata as pointer-prefetch oracle, up to 3x over default prefetchers (Patel et al., PLOS 2023).
- Negative entries: MTA/XMT (pure TLP), M-Machine, Denver (translation ceiling evidence), Rekursiv (no perf evidence), EV8/Task-Superscalar (no new entries).

### D2 (memory frontier)
- Speculative VA->PA translation: predict PA, access, verify via concurrent walk; +15.3% avg single-core (Revelator, arXiv:2508.02007, 2025); second serial-chain lever; merge into E9' spec.
- Direct segments: base-bounds eliminates 99% of translation overhead (Basu/Hill/Swift ISCA'13).
- In-DRAM bulk copy: 4KB copy up to 11.6x lower latency, controller-only variant exists (RowClone/Ambit/CROW lineage; arXiv:1805.03502).
- Negative entry: CXL-as-scratchpad (1.5-4x latency, unhideable single-thread; IPDPS'25) — do not re-litigate.

### D3 (execution models)
- Continual Flow Pipelines: decouple scheduler entry from window entry (ASPLOS'04; HPCA'19 slice-core line) — reconciles MLP ceiling with bounded scheduler.
- cp.async-class deferred-copy ISA for CPU: proven on GPU (commit-group semantics), absent in CPU ISAs.
- Criticality-aware scheduling re-derived as window-scaling lever (ISCA'01/'16).
- Dead-value/kill-instruction renaming (Roth MICRO'97; Butts-Sohi ASPLOS'02) — untested with modern value profiling.
- Negative entries: HLE/RTM single-core; confidence-estimation gating.

### D4 (compiler frontier)
- BatchedDependentLoad LLVM pass: automates the E2f 4.2x transform; components exist (Pai MICRO'99 unroll-and-jam; CASH CGO'03; Clairvoyance CGO'17; Cimple PACT'18 1.3-6x MLP); 1-day falsifier designed.
- Post-link heap layout: PreFix (CGO'25, 21.7% avg, up to 74%, open source), HALO (CGO'20, <=28%); "BOLT for data"; applies to T3.
- DBT-as-optimizer for T3: Dynamo ran faster-than-native (ASPLOS'00, 10-25%); Rosetta-class overhead 5-10%.
- AutoFDO anchor: 10.5% geomean = 85% of instrumented FDO — PGO line is a ceiling; do not double-count.

### D5 (algorithms frontier)
- Error-bounded learned lookup: O(log eta) guarantees make learned indexes portfolio-safe; 1.13-1.71x + 83x footprint multiplier (PGM SIGMOD'20; ALEX PVLDB'22).
- SWAR/branchless parsing class: bytes->bit-lanes removes data-dependent branches; simdjson >2.5GB/s single core; generalizes to CSV/logs/wire formats.
- ZDD/frontier symbolic enumeration: 10^37-object sets in seconds single-core (Graphillion STTT'14; Knuth TAOCP 4B); >4x on enumeration segments.
- Dropped: dequantization, tensor-network LA (~1.3x), fractional cascading, cache-oblivious (mixed), FM-index joins (unverified).

### D6 (cross-domain)
- FMM/hierarchical matrices as general replace-direct-interaction class: 2-11x single-threaded, exact within tolerance (Gumerov & Duraiswami JCP 2008).
- Zone maps/min-max pruning as generic early-discard: order-of-magnitude on selective scans (IBM BLU).
- PPJoin prefix/positional filters: exact filter-then-verify, 2-3x over strong baseline, bit-identical output (Xiao SIGMOD'08).
- Dropped: BWT/FM-index joins (baseline-embedded), bloom-join (duplicate), adaptive QE (reduces to JIT/PGO), event-driven MD (already in DB), overlap-add (covered).

### D7 (composition — measured)
- Layout-unlocks-SIMD: interaction coefficient 1.45x [MEASURED]: SIMD on chained 1.02x vs on contiguous 1.48x; combined 5.46x on hash join (sink 262628).
- Saturation cancellation law: at most one latency-hider per bottleneck — batch x prefetch <=1.0x; batch x SIMD-after-layout = 0.96x. Portfolio math: max() over same-bottleneck techniques; re-measure after each composition step.
- Batch x compression: multiplicative-neutral (1.007) at 2GB/DRAM regime; batch16 alone 14.8x at ~110ns/hop.
- rho-cycle benchmark trap: random-mapping pointer chases self-cache after ~sqrt(N) hops and under-report miss latency up to ~50x; fix: single-cycle permutation (Sattulo). Threatens published latency measurements — retro-audit needed.
- interaction_graph.json: 15 nodes, 22 typed/weighted edges, 6 superadditive verdicts.

### D8 (verification/statistics)
- Scheduler confound: macOS E/P-core QoS placement unpinned; latency-bound kernels load-fragile (IQR 54%) vs batched (IQR 6%); EV-1 paired A/B + Welch harness required for sub-1.3x claims.
- Statistical upgrade: Kalibera-Jones 2013 CIs + dudect-style paired testing — replaces medians-only reporting.
- PMU path: Apple kperf user-space counters settle mechanisms by measurement (EV-2), incl. the inconclusive W3 result.
- Replication guide: exact commands + sink table + tolerances (d8_verification.md).
- All Phase 2/3 measured ratios re-verified from clean build: e2f 4.11x, batch 1.56x, hashjoin 1.54x — REPLICATED.
