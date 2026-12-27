# Existing Architectures: What Shipped, What It Proves

Survey of shipping and prototype single-core designs, with the transferable lessons
for a 10× objective. All performance figures are third-party or vendor-measured,
cited; none are our measurements.

## The state of the art in shipping single cores (2024–2026 era)

| Core | Width (decode) | ROB | Frequency ceiling | Notable techniques | Evidence |
|---|---|---|---|---|---|
| Intel Skylake (2015) — our baseline | 4–5 | 224 | 4.2–5.0 GHz | µop cache, memory disambiguation | [AGNER-1] |
| AMD Zen 4 (2022) | 4→6 dispatch | 512 | 5.7 GHz | µop cache 6.9K, larger L2 | [AMD-1] |
| AMD Zen 5 (2024) | 8-wide dispatch claim | ~576 | 5.7 GHz | dual-cluster front end, full AVX-512 | [AMD-2] |
| Apple Firestorm (M1, 2020) | 8-wide | ~630 | 3.2 GHz | µop fusion-heavy, huge windows, deep prediction | [DOU-1], [GB5-1] |
| Apple Everest (M3/M4 gen, 2023–24) | 9–10-wide (est.) | ~670+ | ~4.4 GHz | improved BP, widened back end | analysis pieces [DOU-1 lineage] |
| IBM z17 / Telum II (2024–25) | ~6–7 wide | very large | ~5.5 GHz | transactional memory assist, huge L2 | IBM redbooks |
| Intel Lion Cove (2024) | 8-wide | 576 | 6.0+ GHz (Arrow Lake) | no SMT, deeper buffers | Intel Hot Chips 2024 |

**What the trend proves:** decode width went 4→8–10, ROB 224→~600, frequency 4.2→6.0
GHz over a decade — roughly **2.0–2.5× aggregate single-thread gain per core
generation-over-generation**, consistent with our baseline's claim that the world's
best is ~2× Skylake. **Nobody reached 10× by conventional means.** [PROVEN]

## Architectures that made the big swings (and what happened)

### Apple Firestorm (2020): the wide-OoO ceiling demonstrated
- First mainstream 8-wide decode; ~630-entry ROB; large saturating BTB.
- Result: ~1.7–1.9× Skylake-era IPC at ~1/2 the clock. [DOU-1], [GB5-1]
- Lesson: there *is* headroom above x86 mainstream widths, but it bought <2×, and
  branchy integer code gains less than numeric code.

### Intel Itanium (2001): static scheduling at scale failed
- Compiler was to find ILP with full information; dynamic memory behavior defeated it.
- Lesson (transferable): any 10× plan that assumes the compiler can statically
  resolve dynamic behavior must quantify the residual uncertainty penalty.

### Transmeta Crusoe (2000): binary translation worked, but wasn't enough
- Software x86→VLIW translation; competitive briefly, then lost to native progress.
- Lesson: translation is viable as a *compatibility layer* (see our Radical proposal),
  but the translated ISA must have a large structural advantage to pay for itself.

### TRIPS EDGE prototype (2007): dataflow control worked in silicon, modestly
- 16 ALUs arranged as spatial DFG tiles; up to 128 instructions/graph.
- Reported ~2× over contemporaneous superscalar on regular code; less on irregular.
- Program cancelled 2009. Lesson: **dataflow control is real but compiler/OS support
  never matured**; today's CGRA/spatial compilers (Plasticine ISCA 2017, ML kernels)
  partially address that gap for restricted domains.

### In-memory compute: UPMEM (2018) — first shipping PIM
- DRAM DIMMs with embedded DPU cores; measured 10–30× bandwidth improvement for
  PIM-mapped kernels vs CPU-only on irregular workloads (vendor + third-party
  measurements; see memory_hierarchy.md). But each PIM core is weak; it is a
  *memory-side helper* for one CPU thread, which keeps it inside our single-core
  boundary only when used as latency-tolerance machinery for the same thread.

## Design conventions worth questioning (from this survey)

1. **The single retire context.** All shipping cores retire in order through one ROB.
   Kilo-instruction/out-of-order-commit work (HPCA 2004) shows the ROB is a structural
   latency bottleneck that industry has avoided attacking.
2. **The store/load interface to memory.** Every core funnels all data movement
   through a hierarchical cache/tlb stack designed in 1985. UPMEM-style asymmetry
   (compute near data) has never been integrated into a *core's* pipeline.
3. **Instruction supply as fixed cost.** ~25–35% of energy is instruction delivery
   (Horowitz ISSCC 2014 analysis class); µop caches recaptured some; EDGE/dataflow
   eliminates the category entirely for loop bodies.
4. **Frequency has ~1.3–1.45× left** (6.0 GHz demonstrated at severe perf/W cost;
   our power model). After that, all gains are architectural.
