# Memory Techniques (Software + Hardware Interface)

Complements `architecture/memory_hierarchy.md` (hardware view) and
`compiler.md` (toolchain view). This file catalogs the techniques themselves with
evidence classes.

## Software-side memory techniques

| Technique | Mechanism | Gain (published/known) | Evidence |
|---|---|---|---|
| Data layout (SoA, hot/cold splitting) | fewer cache lines touched per op | 1.3–3× | PROVEN |
| Structure padding/alignment | avoid false sharing, split loads | 1.05–1.3× | PROVEN |
| Blocking/tiling | raise arithmetic intensity | 2–30× (cache-bound kernels) | PROVEN |
| Software prefetch | hide latency explicitly | 1.2–3× on pointer/irregular | PROVEN |
| Non-temporal/streaming stores | avoid cache pollution | 1.1–1.5× streaming | PROVEN |
| Huge pages | TLB pressure down | 2–15% (TLB-heavy workloads) | PROVEN |
| NUMA/affinity pinning | locality | n/a single-core (keep memory local to core) | context |
| Compressed representations | bandwidth/capacity | 1.5–4× (bitmap indexes, delta encoding) | PROVEN |
| Arena/region allocation | allocator overhead + locality | 5–30% | PROVEN |

## Hardware-side memory techniques (interface effects visible to software)

| Technique | Mechanism | Gain | Evidence |
|---|---|---|---|
| Larger/better-prefetching caches | fewer misses | 1.1–1.6× W1/W2 | PROVEN trend |
| Stacked L3 (3D V-Cache) | capacity at low latency | +10–20% (games/SPEC-type) | PROVEN (AMD X3D) |
| On-package DRAM (LPDDR/HBM near-die) | latency −20–40%, bandwidth up | 1.2–1.6× W2 | PROVEN class (Apple M-series) |
| PIM (UPMEM/HBM-PIM) | compute at data | 4–16× mapped kernels | ACADEMIC→shipping-niche |
| In-cache compute (ISCAS) | compute inside SRAM | sim gains, nothing shipped | SIMULATED |
| Smart TLB/paging (2MB/1GB, CoW reduction) | fewer page walks | few–15% | PROVEN |
| CXL memory pooling | capacity, not latency | n/a for 10× core | out of scope |

## The memory-technique stack for each workload class (from models)

- **W1:** bigger private L2 (1.5–4 MB) + compression + prefetch → memory component
  of CPI roughly halves. [MODEL]
- **W2:** runahead + MLP-aware prefetch + near-memory helpers + (if permissible)
  algorithmic restructuring. Core-side alone ~2–3×; with PIM helpers ~3–4.5×
  [MODEL over ACADEMIC evidence]. DRAM latency term is never fully removed.
- **W3:** bandwidth: HBM/near-die DRAM + streaming stores + blocking; effectively
  removes the memory obstacle, leaving compute throughput.

## Known interactions / conflicts

- Prefetching + runahead: both inflate bandwidth demand; on shared-memory parts with
  limited off-die bandwidth they can *hurt* (feedback-directed prefetching, HPCA 2007,
  is the mitigation). Model treats as same-component (diminishing returns).
- Compression + near-memory compute: compress in cache, decompress at compute site;
  unexplored combination — flagged as a research probe.
- Software prefetch + huge pages: prefetch crossing page boundaries can trigger
  spurious page walks; measurable, avoidable.

## What we would build first (experiments/)

1. ChampSim with Bingo and runahead patches on W2 traces → validate the 2–3×
   core-side claim on *our* trace set (the literature's numbers are on theirs).
2. gem5 full-system W2 kernel (BFS, SpMV) with software prefetch variants.
3. Microbenchmark harness for stacked-cache / near-die latency emulation via
   allocation policy on Apple-class hardware (imperfect proxy, documented as such).
