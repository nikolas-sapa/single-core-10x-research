# Software Techniques Beyond the Compiler

(Runtime, system, and workload-shaping techniques that affect single-core performance
without changing hardware.)

## Runtime and managed systems

- **JIT tiering + inline caching + hidden classes (V8/PyPy/LuaJIT):** 5–50× over naive
  interpretation [PROVEN]; sometimes competitive with AOT C. Lesson: runtime
  specialization is algorithmically equivalent to hardware specialization.
- **Deoptimization guards:** pay a small tax to enable aggressive specialization;
  the model for any *hardware* speculative optimization's safety net.
- **GC design (generational, concurrent, region-based):** allocation rate dominates
  many managed-language profiles; region/arena allocators recover 5–30%.

## Systems software on the critical path

- **Syscall/ioctl elimination:** vDSO, io_uring-style batching; per-call cost ~100s of
  cycles → kernel-bypass paths can matter for I/O-shaped single-thread workloads.
- **Page-fault avoidance:** pre-faulting, MAP_POPULATE, huge pages.
- **Scheduler/timer noise:** single-thread benchmarks must pin cores and disable
  frequency scaling for reproducibility (our harness does; see experiments/).

## Binary optimization post-link

- **BOLT (CGO 2019):** profile-directed code layout: 5–20% on large binaries [PROVEN].
- **Superoptimization / lean provers (Souper, STOKE):** small inner loops, 5–30% on
  targeted fragments; not yet whole-program.

## Domain-specific software stacks (T1 evidence)

- BLAS/oneDNN vs naive: 10–100× [PROVEN].
- Halide/TVM schedules vs naive image pipelines: 3–30× [PROVEN, published schedules].
- Game engines' data-oriented design rewrites: 2–10× anecdotal-to-measured class.
  *(treat as [ACADEMIC]-adjacent; reproduce in our harness before citing internally)*

## The single-core scope check for software techniques

All software techniques are single-core-safe by construction (they change what the
one thread does). They are also the cheapest to validate: pure measurement on
existing hardware. Therefore the roadmap front-loads them (roadmap/short_term.md).

## Open software questions for this project

1. How much of W1 desktop code is memory-stall-bound vs front-end-bound *today*, on
   a Zen5/M4-class machine, with perfect compilation? (measurement task E1)
2. What is the realizable aggregate of PGO+LTO+BOLT+SoA+prefetch on a mixed suite?
   (task E2) — the honest software ceiling for T3-adjacent gains.
3. Can a futures-style async-load library (liburing-like for loads) recover W2
   pointer-chase stalls on current hardware? (task E3; feeds the Radical ISA design)
