# Lane 8: Experimental Engineering Results (Phase 2)

## E2b — Can software recover pointer-chase latency? [MEASURED, Apple M3]

**Date:** Phase 2 cycle 2 (see git log). **Tool:** `experiments/benchmarks/chase_variants.c`,
`cc -O2` (Apple clang 21), medians of 3 runs, 2²⁰ hops each run over the same
Fisher-Yates permutation (4 MB, DRAM/L3-resident).

### Results (ms per 2²⁰ hops; lower is better)

| Variant | k=1 | k=4 | k=8 | k=16 | k=32 |
|---|---|---|---|---|---|
| dependent (serial chain) | **5.75** | — | — | — | — |
| k-chains interleaved | 7.08 | 10.90 | 12.69 | 14.79 | ~28 |
| **batch (issue-then-use)** | 9.46 | **2.56** | **1.39** | **0.86** | **0.56** |

### Findings

1. **The batch restructure recovers ~10.3×** (5.75 → 0.56 ms) on the same number
   of pointer dereferences: staging k independent next-pointer loads, *then*
   using them — the software analogue of an async-load/futures ISA (AMU, TACO
   2024) and of issue/use decoupling. ~6 cycles/hop at k=32 vs ~55–60 cycles/hop
   serial (DRAM/L3 latency class), i.e., an effective MLP of ~8–10.
2. **Naive interleaving (k-chains) fails**: monotonically worse with k —
   load-use chaining inside the round-robin loop defeats MLP, and register
   pressure/spills dominate at k=32. *Form matters:* decoupled issue/use beats
   interleaved dependency chains. This is precisely why an ISA-level futures
   mechanism should outperform compiler scheduling alone.
3. **Honest scope limit [IMPORTANT]:** the batch variant changes semantics —
   it advances k *independent* chains instead of one serial chain. This is
   possible when the workload has latent independence (graph frontiers, batched
   lookups, hash joins); it is impossible for a truly serial chain where each
   hop's address depends on the previous hop's *value*. This measured result
   therefore *strengthens the AMU/futures thesis for latent-parallel code* and
   confirms lane 2's finding that serial dependent chains remain hardware-only
   territory (IMPICA-class).
4. Compiler check: the gather `perm[cur[j]]` is an indirect load; assembly
   inspection shows no vectorization of the batch loops (Apple clang -O2,
   no gather vectorization) — the effect is memory-parallelism, not SIMD.

### Consequences for hypotheses

- **H2 (2× core-side ceiling): WEAKENED further** — the *software-visible* part
  of the ceiling collapses when code exposes latent independence: ~10× on this
  microbenchmark. The honest combined statement: serial chains are
  compiler-immune AND software-immune (hardware traversal needed); latent-
  parallel chains are recoverable TODAY with software restructuring, no new
  hardware required.
- **H6:** confirmed for serial chains (1.08×, E2 correction).
- **New proposal input:** an "AMU-style futures" ISA + compiler batch
  restructuring pass becomes the highest-evidence W2 lever in the portfolio —
  software proof-of-concept now measured at 10.3× on the microbenchmark.
  Next: replicate on a real algorithm (BFS frontier / hash-join probe) — E2c.

## E3.1-mini — Analytical ILP ceiling of the Phase 1/2 kernels [MODEL]

Dependency-graph parallelism (max independent ops per step), by construction:

| Kernel | Graph shape | Analytical ILP ceiling | OoO capture (est.) |
|---|---|---|---|
| W3 numeric (dot product) | flat reduction tree | ~N-wide | high (MLP+vector) |
| W1 branchy loop | loop-carried acc + data-dependent branches | ~2–4 | high already |
| W2 serial chase | pure dependent chain | **1** | complete |

Consistent with E2/E2b measurements: where the ceiling is >1, OoO+vector already
capture most of it (explaining Phase 1's "hardware adds little" on W3); where it
is 1, nothing but chain-breaking (batching/structures) or in-memory execution
helps. This sharpens the DiAG finding (lane 3): the dataflow ceiling is capped by
the same graph-ILP limit — **the frontier is not execution machinery, it is
dependency-graph shape, i.e., algorithms.**

## Pending (require toolchain/hardware not present here)

- E3.0 coverage census (needs LLVM/MLIR build with Polygeist — not installed on
  this machine; effort ~1 day install + 1 week analysis).
- E2c: batch-restructuring on a real workload (BFS frontier, hash join).
- E7': ChampSim Hermes/AMU-class validation (needs trace hardware or public traces).
