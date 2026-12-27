# Phase 3, Lane: Algorithm Discovery — ranked 4×+ end-to-end single-core opportunities

**Scope.** Find credible 4×+ END-TO-END single-core (software-only, runs on today's
silicon) algorithmic opportunities that Phase 1/2 missed, across: databases
(vectorized vs compiled engines; learned indexes vs B-trees), graphs
(frontier/BFS CSR variants, GraphBLAS), search/simulation (event vs time-stepped,
Wigner/MD), compilers (superoptimization, e-graphs/equality saturation), numerical
(FFTW wisdom vs oneDNN, Strassen thresholds, mixed precision with refinement), and
ML inference on CPU (oneDNN int8 vs fp32, quantization end-to-end).

**Method.** 13 web searches + direct extraction of the primary PDFs (Kersten et al.
PVLDB 2018; Davis TOMS GraphBLAS; Huang et al. SC16 Strassen; Smallenburg et al.
EDMD 2022). Claims below are drawn from primary sources wherever the number was
load-bearing; secondary-sourced numbers are labeled as such. Evidence legend:
[MEASURED] (third-party-measured, running code), [ACADEMIC] (authors' own
measurements), [VENDOR] (vendor-run benchmark), [MODEL]/[SPECULATIVE] (explicitly
marked). T1 = single workload, T2 = representative suite, T3 = legacy binary
unchanged. Numbers are never stated beyond what the cited source measured.

**Relationship to Phase 2 lane 6.** Lane 6 already claimed: differential
dataflow/incremental computation, succinct data structures, compressed execution
(12.8× vs HeavyDB), hardware memoization, and the learned-index reality check.
Those are *not re-argued here*; this lane is the adjacent discovery sweep it did
not cover. Two of its verdicts are confirmed by new independent evidence below
(learned indexes ≤2.3×; Strassen/mixed-precision ≤~2× single-core).

---

## 0. The cross-cutting finding (before the ranking)

The measured 4×+ cases in this lane all share one shape, and it is *not* "a better
algorithm for the same representation." They are all **representation-class or
execution-model switches**:

- row-interpreter engine → vectorized/compiled engine (§1),
- generic graph DB / pointer objects → CSR or sparse-matrix algebra + direction
  switch (§2),
- time-stepped dynamics → event-driven/event-chain dynamics, or single time step →
  multiple time step splitting (§3),
- fp32 arithmetic → int8/VNNI narrow-precision arithmetic (§6).

This converges with lane 6's mechanism ("never materialize or never revisit the
unchanged world") and with Phase 2's §3 item 5: the algorithmic multiplier the 10×
thesis needs (≥4.4–5.6× on T2) exists, but it is purchased by *changing what the
program computes on*, not by optimizing the current form. Nothing in this lane
produces 4× from optimization *within* a representation — the per-domain negative
results (§5, §7) quantify that ceiling.

---

## 1. Databases — engine-class switch, not vectorized-vs-compiled

**The famous fight is a non-fight [MEASURED].** Kersten, Leis, Kementsietsidis &
Neumann (.ethz/tum), "Everything You Always Wanted to Know About Compiled and
Vectorized Queries But Were Afraid to Ask," PVLDB 11(11), 2018, measured
single-thread compiled (Typer) vs vectorized (Tectorwise) on TPC-H SF100,
identical data structures: compiled faster by up to **74% (Q1)**, vectorized
faster by up to **32% (Q9)**. Their own words: these are small differences,
"especially when compared to the performance gap to other systems… the difference
between HyPer and PostgreSQL is between one and two orders of magnitude." SIMD on
top of either model: 8.4× on the ideal microbenchmark, **1.4× on the realistic
query (Q6)**, 2.3× hash / 1.4× probe. Baseline: Skylake i9-7900X, 1 core.
**Verdict: vectorized-vs-compiled is ≤1.7× — not a lane. The lane is the gap
between a naive row-at-a-time Volcano interpreter and either modern engine.**

**The 4×+ end-to-end evidence [MEASURED, T2/T3].** Gaffney, Prins, Neumann, Ailamaki
& Fekete, "SQLite: Past, Present, and Future," PVLDB 15(11), 2022, running the same
analytical workload through both engines: DuckDB beats SQLite **3–8× on the
narrowest flight and 30–50× on the widest** (single machine, unmodified queries).
Baseline = the most widely deployed legacy single-core engine in the world. This is
end-to-end, suite-level, software-only, and T3-compatible in the practical sense:
the legacy *data* and query surface are unchanged; only the engine under them
changes. HyPer/Umbra lineage (Kemper & Neumann ICDE 2011; Durner, Leis & Neumann,
"Tidy Tuples and Flying Start," VLDB Journal 30, 2021) shows the compiled engine
side costs no latency at scale (µs-class compilation).

- T1: up to ~100×+ per query vs legacy row interpreters [MEASURED, cited in Kersten 2018].
- T2: 3–50× DuckDB vs SQLite across SSB/TPC-H flights [MEASURED].
- T3: yes via engine swap under unchanged data/API (drop-in SQLite/Postgres
  wire-compatibility layers) [PROVEN in production].

**Components below 4× (do not double-count):** vectorized hash-join/scan SIMD
primitives 1.4–2.7× (Kersten 2018, [ACADEMIC]); Polychroniou & Ross vectorized
joins >2× vs scalar (PVLDB 2023, "Analyzing Vectorized Hash Tables across CPU
Architectures," [ACADEMIC]); data-chunk compaction up to 63% on DuckDB JOH/TPC-H
(Fu et al., SIGMOD 2025, [ACADEMIC]).

## 2. Graphs — the strongest measured 4×+ class in the lane

**(a) GraphBLAS / sparse-matrix algebra vs graph databases [MEASURED, T2,
single-threaded].** Davis, "Algorithm 9xx: SuiteSparse:GraphBLAS," ACM TOMS 45(4),
2019. The BFS is re-expressed as masked sparse matrix–sparse vector multiply
(frontier = sparse vector), replacing per-vertex pointer chasing. In the
RedisGraph benchmark embedded in the paper (32-core machine, but
**SuiteSparse:GraphBLAS v1.2.0 was single-threaded** and RedisGraph 1.0 is
single-threaded): 1-hop BFS over 300 sources on graph500 (2.4M nodes/64M edges)
and twitter7 (41.6M/1.47B edges): **16.2× faster than TigerGraph, 53.8× than
Neo4j, 34.6× than Neptune, 69.7× than JanusGraph, 235.6× than ArangoDB**; 2-hop:
**36.5–783×**. Triangle counting: GraphBLAS-parallel 104–282 M edges/s vs 5–25
sequential tuned C on the same graphs. Baselines are shipping graph databases —
i.e., this is simultaneously a T3 result (replace the graph DB) and a T2 result.
Software-only. Caveats: [VENDOR-run] benchmark (RedisLabs) for the database table,
albeit reported in the TOMS paper; large wins reflect both the algebraic algorithm
and the baseline engines' per-hop overhead — the honest decomposition is
representation switch + baseline inefficiency.

**(b) Direction-optimizing BFS (CSR frontier direction switch) [ACADEMIC].**
Beamer, Asanović & Patterson, "Direction-Optimizing Breadth-First Search," SC 2011
+ Beamer's dissertation (scottbeamer.net/pubs/beamer-thesis.pdf): hybrid
top-down/bottom-up (push/pull) BFS achieves **3.3–7.8× on Kronecker synthetic
graphs and 2.4–4.6× on real social-network graphs** vs conventional top-down BFS,
by reducing edge *examinations* — an algorithmic, thread-count-agnostic reduction,
though the paper's headline numbers were taken on a parallel machine. On
single-core social-graph workloads the honest expectation is the low end (~2–4×),
T1/T2. Software-only. This composes with (a) (GraphBLAS's own BFS uses the same
dense-frontier insight).

**(c) CSR/set-adjacency vs naive representations [ACADEMIC, sub-4× alone].**
Dynamic CSR variants (Swag, Wang et al. VLDB 2022; GraphKLEETS set-adjacency,
Fuchs et al. VLDB 2023) pay ≤1.4× vs static CSR for BFS to buy updates; static CSR
itself vs naive pointer-object graphs is the multi-× component already implicit in
(a)/(b) and in GraphIt (Zhang et al., SOSP 2018: up to ~4.7× avg over the best
prior shared-memory frameworks, single socket). **Graph-lane verdict: representation
switch (CSR/SPMV algebra) + direction switch is the lane's most credible 4×+,
with the GraphBLAS-vs-DB numbers as end-to-end evidence.**

## 3. Simulation — event-driven and multiple-time-step are measured 4×–20×

**(a) Event-driven vs time-stepped/cell-list hard-sphere dynamics [MEASURED].**
Smallenburg et al., "Efficient event-driven simulations of hard spheres,"
arXiv:2201.01100 (2022; JCP-class), benchmarking against the standard Dynamo
package: adding a **neighbor-list event calendar: ~50% speedup**; storing only one
event per particle (SingleEvent): **another ~50%**; total **4–10× over Dynamo
depending on system size**; software prefetch on the ordered event calendar adds
15–25% at large N (separate 2025 arXiv:2612.19905 study). The event-driven model
itself (advance by events, not by fixed Δt) is the structural win; the measured
4–10× is engineering *within* event-driven, i.e., conservative. Event-chain
Monte Carlo (NEC) beats EDMD further on particle displacements/s in the same
paper's Table I. T1/T2. Software-only.

**(b) Multiple time stepping (r-RESPA) [ACADEMIC].** Tuckerman, Berne & Martyna,
J. Chem. Phys. 97, 1990–1992 lineage: force splitting by timescale gives **10–20×
on an 864-molecule Lennard-Jones model** vs single time step; production packages
(Tinker-HP etc.) report **4–7× vs 1 fs velocity-Verlet** in practice. T1 (strong),
T2 (moderate). Software-only, composes with (a) in different regimes (dense
continuous MD vs sparse-event systems).

**(c) Wigner-line algorithms — dropped.** No credible single-core CPU 4×+ measured
evidence found for any "Wigner" simulation algorithm (the 2025 Wigner-formulation
SGD work, arXiv:2510.25910, is a quantum-speedup theory paper, not a CPU datapoint).
Per the no-invention rule, the thread is dropped rather than cited.

## 4. Compilers — mostly killed, one honest surprise

**(a) Superoptimization at scale — killed [MEASURED].** Souper (Regehr et al.,
2014–; EPFL/Utah lineage, arXiv:1711.04422 for the synthesizing-superoptimizer
methodology): deploying Souper on real code gives ~**4.4% smaller binaries and
~2% runtime effect** (measured across real corpora); its value is discovering new
peephole rules for LLVM, not direct speed. Baseline: clang -O3. STOKE (Schkufza,
Sharma & Aiken, ASPLOS 2013) matches or exceeds gcc/icc -O3 only on small crypto /
linear-algebra kernels. T1-only, ≤~1.3× on hand-picked kernels. **Not a 4× lane.**

**(b) Equality saturation (egg) — compile-time only [ACADEMIC].** Willsey, Nandi,
Wang, Tatlock & Panchekha, "egg: Fast and Extensible Equality Saturation," PLDI
2021: the wins are **3000× over Herbie's prior simplifier and 2.2× more from
deferred rebuilding** — all *compile-time*. The best runtime datapoint found:
Tensat (Yang et al., MLSys 2021) tensor-graph superoptimization — 300× less
optimization time and graphs **16% faster** at runtime. Herbie itself improves
floating-point accuracy (median error halved), not throughput. **Verdict: not a
4× runtime lane; it is an enabler for the representation switches above
(query plan rewrites, tensor graphs) and for autotuning search (§5a).**

## 5. Numerical — everything caps below 4× on a single core

**(a) FFTW wisdom / plan-based algorithm selection [ACADEMIC, ~≤2×].** Frigo &
Johnson, "The Design and Implementation of FFTW3," Proc. IEEE 93(2), 2005:
runtime plan search ("wisdom") matches or beats vendor libraries by construction,
with library-vs-library differences concentrated in non-power-of-2 sizes
(practitioner benchmark: gemmi benchmarking-fft; FFTW typically slightly ahead of
MKL in its measured ranges). Not 4×; but note the *mechanism* (empirical plan
search) is the same one that made oneDNN/tuning stacks work — the transferable
idea, not the FFT numbers.

**(b) Strassen — killed for single-core [MEASURED].** Huang, Smith, Henry & van de
Geijn, "Strassen's Algorithm Reloaded," SC16: switch point for single-core
double-precision gemm is **n ≈ 2000** (their improved packing lowers it to 500);
gains above that are modest (~1.1–1.5× at very large n, one/two-level ABC
Strassen vs BLIS/MKL dgemm, Ivy Bridge @ 3.54 GHz single core). Confirms Phase 2
lane 6 §9. Not 4×.

**(c) Mixed precision with iterative refinement [ACADEMIC, ~2× single-core].**
Carson & Higham (SIMAX 38, 2018, 3-precision CARP) and Abdelfattah et al.
(IPDPS 2016-class; MAGMA): FP64-accurate results via FP32 factorization run at the
FP32:FP64 CPU throughput ratio — **~2× on AVX-512 x86**, up to the ~4× fp16/fp8
ladder only on tensor-core/AMX-class silicon (and ~2–3× realized in solvers).
Composable ingredient (§6 stacks it), not standalone 4×. Software-only within
today's silicon at the ~2× point.

## 6. ML inference on CPU — the one quantifiable suite-level result, ~3×

**INT8 vs FP32 end-to-end [VENDOR, T2].** Intel, "Improve Inference with INT8
Quantization for x86 CPU in PyTorch" (Intel developer article, 4th-gen Xeon w/
AMX, PyTorch x86 quantization backend built on oneDNN+FBGEMM): **geomean 2.97×
over FP32 across a broad CNN/model suite** (FBGEMM backend alone: 1.43×);
2.97× is AMX-assisted — VNNI-only (Ice Lake-class, 2019+) machines measure ~2×.
LLM weight-only INT8 on CPU decode is memory-bound: ~2×. End-to-end: yes, geomean
over suites, production path (ONNX Runtime/PyTorch int8). **Below 4× alone, but
software-only on 2019+ silicon, and the strongest *robust* suite-level multiplier
in this lane** — it also stacks with the precision ladder (§5c) and with
quantized-execution database techniques (Phase 2 lane 6 §5: 12.8× executing on
compressed data). Honest composition warning: quantization of weights/activations
and compressed execution overlap (both narrow the representation); the composed
number is bounded by whichever factor dominates memory traffic, not their product.

## 7. Learned indexes vs B-trees — killed as a standalone class (rebuttal record)

- Kraska et al., SIGMOD 2018 (RMI): up to 1.5–3× lookup vs tuned B-trees + orders
  of magnitude smaller [ACADEMIC].
- Rebuttal 1: Wang, Ma et al. (Tsinghua), "Learned Index: A Comprehensive
  Experimental Evaluation," PVLDB 16(8), 2023: across 15+ learned and tuned
  classical indexes, learned models are **not uniformly better**; wins concentrate
  on read-heavy ordered data; updates erase most gains.
- Rebuttal 2: Liu et al., "Why Are Learned Indexes So Effective but Sometimes
  Ineffective?" PVLDB 18(9), 2025: root-causes the wins to footprint/locality;
  best tuned learned variant (PGM++) reaches **up to 2.31× vs original PGM**, and
  optimized B-trees close much of the gap at comparable space.
- Ferragina-lineage and Hadian & Heinis (EDBT 2019, interpolation-friendly
  B-trees) show the same win is available *inside* B-trees.
- **Verdict: matches Phase 2 lane 6 §7 exactly. The ≤2.3× "learned" win is a
  locality/footprint win — buy it with succinct/compressed structures (lane 6 §4),
  not with a model. Dropped as a 4× candidate.**

---

## 8. Ranking: credibility × gain (end-to-end, single-core, software-only)

| Rank | Opportunity | Best measured end-to-end number (baseline) | T-tier | Software-only | Evidence | Credibility×gain |
|---|---|---|---|---|---|---|
| 1 | Graph: algebraic/CSR representation + direction switch (GraphBLAS BFS, dir-opt BFS) | 16–783× vs 5 graph DBs (single-thread GraphBLAS, TOMS 2019); 2.4–4.6× dir-opt BFS alone (SC 2011) | T2/T3 | Yes | [MEASURED]+[ACADEMIC] | **High×High** |
| 2 | DB: engine-class switch (naive row interpreter → vectorized/compiled engine) | 3–50× DuckDB vs SQLite on SSB flights (PVLDB 2022); 1–2 OOM vs Postgres (Kersten 2018) | T2/T3 | Yes | [MEASURED] | **High×High** |
| 3 | Simulation: event-driven/event-chain + neighbor-list engineering | 4–10× vs Dynamo (SingleEvent, 2022); NEC further; +15–25% prefetch | T1/T2 | Yes | [MEASURED] | **High×High (domain-narrow)** |
| 4 | Simulation: r-RESPA multiple-time-step | 10–20× (LJ model, Berne lineage); 4–7× production | T1/T2 | Yes | [ACADEMIC] | **Med×High** |
| 5 | ML inference: INT8/VNNI/AMX quantization | 2.97× geomean vs FP32 (PyTorch x86, Xeon-4 AMX); ~2× VNNI-only | T2 | Yes (2019+ silicon) | [VENDOR] | **Med×Med** |
| 6 | Numerical: mixed precision + iterative refinement | ~2× single-core (FP32 vs FP64 AVX-512), FP64-accurate | T2 | Yes | [ACADEMIC] | Med×Low |
| 7 | DB internals: vectorized-vs-compiled, SIMD primitives | ≤1.7× single-thread; 1.4–2.7× SIMD primitives | T2 | Yes | [MEASURED] | High×Low |
| 8 | Learned indexes | ≤2.31× (PVLDB 2025), workload-dependent | T2 | Yes | [MEASURED] | High×Low → killed |
| 9 | Compilers: superoptimization / equality saturation | ~2% runtime (Souper); 16% graphs (Tensat); compile-time 300–3000× | T1/T2 | Yes | [MEASURED] | High×Low → killed |

**Composition note for the 10× ledger.** Ranks 1–4 are mutually compatible only
within a workload class (a graph job, a DB job, an MD job) — they are alternative
*representations*, like lane 6's classes. The honest T2 arithmetic is therefore:
pick the dominant workload mix, take its representation-switch multiplier
(2–50×), and add the representation-independent stack (Phase 2 memory/futures
2.6–3.6×, quantization/precision ~2×) — the algorithmic multiplier ≥4.4–5.6× the
thesis needs is met **if the portfolio contains a graph/DB/simulation segment**,
and is not met by ranks 5–9 alone. Ranks 1–3 are also the only entries with
*single-threaded, end-to-end, running-system* measurements attached.

**Falsification experiments this lane implies (cheap → expensive):**
- F1 (days): run GapBS direction-optimizing BFS single-core on 3 SNAP social
  graphs vs naive top-down CSR — tests whether the 2.4–4.6× SC11 range survives
  at 1 thread.
- F2 (days): DuckDB vs SQLite on this machine, single-thread, SSB SF10 — direct
  replication of the PVLDB 2022 gap.
- F3 (1–2 wk): SuiteSparse:GraphBLAS 2.x BFS/triangle-count on one core vs a
  tuned CSR hand implementation (not a graph DB) — isolates the algebraic
  algorithm's contribution from baseline-engine inefficiency (the honest part of
  the 16–783× claim).

## Sources (primary unless noted)

- Kersten, Leis, Kementsietsidis, Neumann, PVLDB 11(11), 2018 — vldb.org/pvldb/vol11/p2209-kersten.pdf (numbers extracted from PDF this session).
- Gaffney, Prins, Neumann, Ailamaki, Fekete, "SQLite: Past, Present, and Future," PVLDB 15(11), 2022 — vldb.org/pvldb/vol15/p3535-gaffney.pdf.
- Kemper & Neumann, "HyPer," ICDE 2011; Durner, Leis, Neumann, "Tidy Tuples and Flying Start: Umbra," VLDB Journal 30, 2021.
- Polychroniou, Raghavan, Ross, SIGMOD 2015; Polychroniou & Ross, "Analyzing Vectorized Hash Tables across CPU Architectures," PVLDB 16(11), 2023; Fu et al., "Data Chunk Compaction in Vectorized Execution," SIGMOD 2025.
- Davis, "Algorithm 9xx: SuiteSparse:GraphBLAS," ACM TOMS 45(4), 2019 — people.engr.tamu.edu/davis/publications_files/toms_graphblas.pdf (numbers extracted from PDF this session; RedisGraph tables are RedisLabs' benchmark).
- Beamer, Asanović, Patterson, "Direction-Optimizing Breadth-First Search," SC 2011; Beamer dissertation, scottbeamer.net/pubs/beamer-thesis.pdf.
- Zhang et al., "GraphIt," SOSP 2018; Swag, VLDB 2022; GraphKLEETS, VLDB 2023; Ligra, SB13.
- Smallenburg et al., "Efficient event-driven simulations of hard spheres," arXiv:2201.01100 (2022) (numbers extracted from PDF); prefetch study arXiv:2612.19905 (2025); Bannerman et al., "DynamO," arXiv:1004.3501 (2010).
- Tuckerman, Berne, Martyna, JCP lineage (r-RESPA, 1990–1992); Tinker-HP RESPA reports.
- Regehr et al., Souper (arXiv:1711.04422 for methodology lineage); Schkufza, Sharma, Aiken, STOKE, ASPLOS 2013; ODeSSy arXiv:2611.17737 (2025/26).
- Willsey, Nandi, Wang, Tatlock, Panchekha, "egg," PLDI 2021; Yang et al., "Tensat," MLSys 2021.
- Frigo & Johnson, "The Design and Implementation of FFTW3," Proc. IEEE 93(2), 2005; gemmi benchmarking-fft (practitioner).
- Huang, Smith, Henry, van de Geijn, "Strassen's Algorithm Reloaded," SC16 — arXiv:1605.01078 (numbers extracted from PDF).
- Carson & Higham, SIMAX 38(3), 2018; Abdelfattah et al., IPDPS 2016; ICL mixed-precision survey icl-utk-1392-2020.
- Intel, "Improve Inference with INT8 Quantization for x86 CPU in PyTorch" (vendor article; 2.97× geomean, 4th-gen Xeon/AMX).
- Kraska et al., SIGMOD 2018; Tsinghua, "Learned Index: A Comprehensive Experimental Evaluation," PVLDB 16(8), 2023; Liu et al., PVLDB 18(9), 2025 (up to 2.31×, PGM++); Hadian & Heinis, EDBT 2019; Graefe, "B-tree indexes, interpolation search, and skew."
