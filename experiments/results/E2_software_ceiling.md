# E1/E2 Results: Software Ceiling on Unchanged Hardware

**Measured experiment.** First measured results in this repository.

## Environment

- Machine: Apple MacBook, Apple M3 (per `sysctl machdep.cpu.brand_string`)
- Compiler: Apple clang 21.0.0 (clang-2100.3.34.2)
- OS: macOS (Darwin), default frequency policy (no DVFS pinning — **caveat**: turbo
  variation may affect absolute numbers; relative O0→O2 comparison is robust because
  both variants run interleaved under the same policy)
- Date: recorded at commit time of this file (see git log)
- Kernel timing: `clock_gettime(CLOCK_MONOTONIC)`, 8 reps/op, medians of 3 runs.

## Method

`experiments/benchmarks/bench.c`: three kernel archetypes at N=2^20:
- **W1 branchy**: data-dependent branch per element, random values
- **W2 chase**: permutation pointer-chase, 4 MB working set (mostly L2-resident on M3)
- **W3 numeric**: elementwise multiply-accumulate over float arrays

## Results (medians)

| Kernel | -O0 (ms/op) | -O2 -ffast-math -funroll (ms/op) | Speedup |
|---|---|---|---|
| W1 branchy | 5.0 | 0.7 | **7.1×** |
| W2 chase | 0.8 | 0.3 | **2.7×** |
| W3 numeric | 0.9 | 0.2 | **4.5×** |

## Interpretation (evidence class: MEASURED, this machine)

- W1's 7.1× is compiler-quality gain on *deliberately unoptimized* code — consistent
  with our expectation that -O0 is not a meaningful performance baseline; the honest
  software ceiling must be measured against -O2/PGO baselines, not -O0. (This
  experiment measured O0-vs-O2; the PGO/LTO/BOLT delta on top of -O2 is task E3.)
- W2's 2.7× is the smallest, as predicted: pointer chasing is latency-bound and
  compiler optimization cannot manufacture memory parallelism. **Direct empirical
  support for the memory-latency thesis in `architecture/memory_hierarchy.md`.**
- W3's 4.5× includes NEON vectorization + unrolling + fast-math reassociation.

## Threats to validity

1. No DVFS pinning (macOS user space): mitigated by interleaved runs; absolute
   ms/op have ~±15% spread across runs.
2. Working set fits M3 caches; the W2 result is *optimistic* vs true DRAM-chasing.
3. Single machine, single compiler. Cross-check on x86-64 (Skylake-class) is
   required before generalizing — that machine is not available in this
   environment; flagged as open replication task (E2b).

## Next experiments queued (see simulations/README.md)

- E3: PGO/LTO/BOLT delta on top of -O2 (requires profiling workflow)
- E4: SoA layout + explicit prefetch variants of W2 chase (tests 2–3× software
  prefetch claim on M3)
- E6-E8: ChampSim/gem5 simulation tasks for CGRA/runahead claims
