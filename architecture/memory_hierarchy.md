# Memory Hierarchy: Is Memory the Primary Obstacle?

**Verdict up front [MODEL + literature]:** for irregular workloads (W2), memory *latency*
— not bandwidth, not compute — is the primary obstacle to 10×: in our CPI model,
~89% of cycles on W2 are memory-stall cycles, and no core-side technique in the
validated set removes more than ~2× of that. For branchy integer (W1), memory is ~60%
of stall cycles; for regular numeric (W3), the hierarchy is already effective and the
obstacle shifts to sustained bandwidth.

## 1. The latency gap is structural

- DRAM latency improved ~7%/year while CPU speed improved ~50%/year through the 1990s
  — the memory wall [WUL-1]. The gap never closed; modern cores hide it with caches,
  MLP, and speculation.
- Measured hierarchy (Skylake, [7CPU-1]): L1 4–5 cyc → L2 ~12 → L3 ~42 → DRAM ~260–300
  cyc. A single dependent pointer-chase chain costs ~300 cycles/step; at 4 IPC a core
  needs ~1200 independent instructions in flight to fully hide one miss — hence the
  runahead/kilo-instruction agenda.

## 2. Latency tolerance options inside one core (in scope)

| Technique | Mechanism | Evidence | Gain on W2 | Notes |
|---|---|---|---|---|
| Large windows (512–1024) | more misses in flight | ACADEMIC | 1.2–1.5× | limited by RF/scheduler [HEN-1] |
| Runahead | execute past miss | ACADEMIC (HPCA 2003) | 1.4–1.8× | wastes bandwidth, fine for latency-bound |
| Prefetching (Bingo/Pythia class) | predict addresses | ACADEMIC (HPCA 2019/MICRO 2021) | 1.2–1.6× | needs regular-ish patterns; RL handles irregular partially |
| Software prefetch + restructuring | explicit `prefetchw`/NT loads, blocking | PROVEN | workload-specific 1.5–5× | free for W2 algorithms that permit it |
| SMT | share core with other thread | OUT OF SCOPE | — | violates single-thread scope |

**Interaction:** large window × runahead × prefetch all attack the same stall pool;
gains compose sub-multiplicatively (combination_model.py models this — see
`combination_analysis.md`). Realistic *combined* core-side W2 gain: **~2–3×** [MODEL].

## 3. Moving compute to data (in scope when serving the one thread)

- **UPMEM PIM DIMMs (2018+):** shipping; third-party measurements show 4–16×
  improvements on PIM-mapped irregular kernels (dedup, graph) vs CPU-only execution —
  but per-DPU compute is ~500 MHz in-order; it works as a *helper engine*, not a
  replacement. Single-thread caveat: using PIM units to serve one thread's memory
  requests stays in scope; offloading whole sub-computations starts to look like an
  accelerator (policy: allowed if initiated and synchronized by the thread's own
  instructions, flagged in ISA discussion).
- **Samsung HBM-PIM / SK hynix AiM (prototypes, 2021–23):** in-bank FP units; ~2×
  system-level on their published kernel tests (vendor numbers, not independent).
- **In-cache compute (ISCAS, 2020; research prototypes):** compute inside L1/LLC
  SRAM; simulated energy/perf gains on pointer-heavy kernels; nothing shipped.
  [ACADEMIC/SIMULATED]
- **Verdict:** PIM helps W2 by a further ~1.5–2× (as *helper*), and is the only
  validated way to attack the DRAM-latency term itself. Integration cost (coherence,
  programming model) is the reason it never reached mainstream cores.

## 4. Bandwidth-side (W3)

- Single-core streaming needs ~1–2 GB/s per core at baseline; W3 10× needs ~8–15 GB/s
  single-thread sustained. On-die HBM3e (0.5–1+ TB/s aggregate) makes single-core
  bandwidth effectively unconstrained *if* the memory system prioritizes one core's
  streams — an allocation problem, not a physics problem, on a many-core die.
- CXL/NVMe-tier locality matters for capacity but not for the 10× core question.

## 5. Cache design opportunities (conventional)

- **Bigger, slower-safe L2** (1.5–4 MB/core, Apple-class): cuts L3/DRAM traffic on W1;
  PROVEN direction (M1's 8 MB SLC + per-cluster L2 class).
- **Sector/compressed caches:** compression (base-delta-immediate; shipped in Intel
  2010s server parts) effectively multiplies cache capacity ~1.3–1.6× on compressible
  data. [PROVEN]
- **Better replacement (RRIP-class, Hawkeye):** marginal (few %) but nearly free.
- **TLB:** huge-page coverage (1 GB pages), larger L2 TLB; on W2 with scattered
  pointers, TLB misses add ~5–15% stall time (published analyses); cheap fixes.

## 6. What would make memory *not* the obstacle (the honest answer)

1. Algorithmic restructuring that raises arithmetic intensity (blocking, tiling,
   caching intermediate results in registers) — often the *cheapest* 2–10× available
   and available today in software. See `optimization_techniques/algorithms.md`.
2. Near-data compute to remove the latency term for the remaining irregular work.
3. In the limit, an execution model where loads are asynchronous by construction
   (dataflow/EDGE or latency-tolerant ISA with explicit futures) — the Radical
   proposal (`architecture/proposals/radical.md`).

## References

See `references/citation_index.md` entries: WUL-1, HEN-1, [7CPU-1], Mutlu HPCA 2003,
Bingo HPCA 2019, Pythia MICRO 2021, ISCAS 2020 in-cache compute, UPMEM 2018, Samsung
HBM-PIM ISSCC 2021.
