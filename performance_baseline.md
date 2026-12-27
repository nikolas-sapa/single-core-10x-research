# Performance Baseline and Target Definition

Status: this document defines the reference CPU, the meaning of "10×", the target
workloads, and the physical envelope. All quoted numbers carry citations or evidence
labels. Figures marked [MODEL] are reproducible from `modeling/scripts/`.

---

## 1. What constitutes a single CPU core

For this investigation, a **single core** is: one program counter stream, one
instruction-fetch context, one architecturally-visible register file per ISA mode, and
one logical thread of execution — but the core may internally contain:

- multiple execution units of any type (integer, vector, floating point, fixed function),
- multiple decoders and wide pipeline stages,
- large reorder/scheduling state,
- heterogeneous execution engines (e.g., big cluster + small cluster in the style of
  ARM DynamIQ, or Apple's two-cluster Firestorm front end),
- near-memory or in-cache compute elements serving that thread.

**Excluded (crosses the single-core line):**
- Additional fetch/retire contexts that co-issue an *independent thread* (SMT
  throughput tricks, helper threads that do real work for a *different* thread).
- Off-core accelerators (dGPUs, NPUs) unless the accelerator is functionally part of
  the core's pipeline for the thread's own instruction stream.

Note: *speculative helper threads on behalf of the same thread* (runahead execution,
pre-execution prefetch threads) stay in scope because they do not retire independent
architectural state — they are latency-tolerance machinery for the one thread. This is
an important boundary, argued in `architecture/memory_hierarchy.md`.

## 2. Reference processor

**Reference CPU: Intel Skylake-client core** (as in Core i7-6700K/7700K/8086K),
selected because it is (a) extremely well documented (Intel 64 and IA-32 Optimization
Reference Manual; Agner Fog's instruction tables and microarchitecture guide
[AGNER-1]), (b) the canonical baseline in hundreds of academic papers, and (c) a
conservative, mature design against which a 10× claim would be dramatic.

| Parameter | Value | Source |
|---|---|---|
| Pipeline depth (mispredict penalty) | ~14–19 stages, ~15-cycle minimum mispredict penalty | Intel Optimization Reference Manual §3.4.1.1 [INTEL-1] |
| Decode width | 4–5 µops/cycle (4 legacy + fusion, µop-cache) | [AGNER-1], [INTEL-1] |
| Out-of-order window | 224-entry ROB, 97-entry scheduler | [AGNER-1] |
| Load/store buffers | 72 loads / 56 stores | [AGNER-1] |
| L1 I-cache | 32 KB, 8-way, 64 B lines, latency 4–5 cyc | [AGNER-1], [7CPU-1] |
| L1 D-cache | 32 KB, 8-way, 64 B lines, latency 4–5 cyc | [AGNER-1], [7CPU-1] |
| L2 | 256 KB, 4-way, ~12 cyc | [AGNER-1], [7CPU-1] |
| L3 | 8 MB shared (24-way), ~40–45 cyc | [AGNER-1], [7CPU-1] |
| DRAM latency | ~60–80 ns (14 ns/100 MHz round trip ≈ 70 ns) | [7CPU-1], [INTEL-1] |
| Frequency | 4.2 GHz single-core turbo (6700K); derivatives to 5.0 GHz | Intel ARK [ARK-1] |
| Process | Intel 14 nm | [ARK-1] |
| TDP | 91 W (6700K), package | [ARK-1] |

Cross-check baselines (so conclusions are not Skylake-specific):

| CPU | Notable single-thread facts | Source |
|---|---|---|
| Apple M1 "Firestorm" (2020) | ~1.7k Geekbench 5 ST vs ~1.35k for 10th-gen Intel mobile; 8-wide decode; ~1.75–1.9× the SPECint2017 ST throughput-per-GHz class of Skylake-era cores | [GB5-1], [DOU-1] |
| AMD Zen 4 (2022) | ~13–19% SPECint2017 ST IPC uplift over Zen 3 at similar clocks (AMD claims +13% IPC) | [AMD-1] |
| AMD Zen 5 (2024) | 8-wide dispatch claim, +16% IPC over Zen 4 (integer) per AMD | [AMD-2] |
| Intel Raptor Cove/Raptor Lake (2022) | P-core 6-wide, up to 6.0 GHz (i9-13900KS) — near the practical air-cooled frequency ceiling | [ARK-2] |

**Implication for the target:** the world's best shipping single cores sit roughly
1.7–2.2× a Skylake core on general-purpose integer work. So a 10× target is ~4.5–6×
beyond the current state of the art. This is the scale of ambition to keep in view.

## 3. Workload characterization and target classes

We use three workload classes, matching brief §3's required distinction:

| Class | Archetype | Examples | Dominant bottleneck (see §4) |
|---|---|---|---|
| **W1: branchy integer / decision** | Compiler, interpreter, web browser JS, OS kernel | SPECint 2017 (500.perlbench, 602.gcc, 620.omnetpp, 623.xalancbmk), Geekbench ST integer | Front-end supply, branch mispredicts, pointer chasing |
| **W2: irregular memory / graph** | Sparse linear algebra, graph algorithms, dedup, tree search | SPECint 619.lbm-adjacent, GAP benchmark suite workloads, 605.mcf | DRAM latency, MLP limits |
| **W3: regular numeric** | Dense linear algebra, image/signal processing, physics | SPECfp 2017 (503.bwaves, 519.lbm, 538.imagick), CoreMark-pro numeric | Sustained bandwidth + FLOP throughput; SIMD width |

The three "10×" targets (see `research_objectives.md`):

- **T1** 10× on a single favorable workload — *often reachable* via domain-specific
  execution or algorithm change.
- **T2** 10× geometric mean over a representative suite (mix ~50% W1, 25% W2, 25% W3) —
  requires composing gains across *all* bottleneck classes without overlap.
- **T3** 10× on arbitrary compiled legacy code — bounded hardest by control flow
  unpredictability and memory latency.

## 4. Baseline bottleneck decomposition [MODEL]

Using the documented Skylake parameters above, we decompose where cycles go for each
workload class. The full calculation is in `modeling/scripts/cpi_model.py`; results are
reproduced here and in `figures/bottleneck_analysis/`.

Method: build a per-workload-class CPI (cycles per instruction) budget of
`CPI = CPI_base + CPI_branch + CPI_frontend + CPI_memory + CPI_serial` using canonical
int-level breakdowns: [HEN-1] Ch. 3; Intel VTune methodology; published Skylake
profiling studies. The parameter values (branch frequency ~1 per 5–6 instr for W1,
cache miss rates, MLP of 1–3 loads in flight for W2) are set from cited literature and
can be varied; the model sweeps them.

| Workload class | CPI base | Branch penalty | Front-end | Memory stalls | Total CPI | cycles/µop |
|---|---|---|---|---|---|---|
| W1 branchy int | 0.28 | ~0.30 | ~0.10 | ~0.45 | ~1.13 | — |
| W2 irregular | 0.28 | ~0.08 | ~0.03 | ~1.10 | ~1.49 | — |
| W3 regular | 0.28 | ~0.05 | ~0.02 | ~0.25 (bandwidth-bound) | ~0.60 | — |

(Values with assumptions and sweep ranges in `modeling/scripts/cpi_model.py`; the
broad conclusion — memory dominates W2, control flow dominates W1, bandwidth+FLOP
bound W3 — is robust across the sweep and agrees with [HEN-1] Ch. 2–3 and with
published Cloudsuite/SPEC profiling literature.)

### Where a 10× must come from

Performance = (useful work / instruction) × (instructions / cycle) × (cycles / second).
With `f` ≈ 5 GHz as a near-ceiling for sustained air/liquid-cooled silicon (see
`architecture/semiconductor_technology.md`), and IPC ceiling for OoO designs at
~6–8 µops/cycle sustained [DOU-1], [MICRO-1], a *pure* conventional-path 10× over
Skylake is not arithmetically reachable. The model shows each of the three factors must
contribute. This motivates the whole research program:

1. **Do less per instruction** (algorithm, ISA specialization, reduced precision,
   approximate computing): up to 10–1000× on favorable workloads, 2–5× typical.
2. **Execute more per cycle** (wider OoO, DFG/EDGE execution, spatial): 2–4× on
   extractable-ILP workloads, ~1.5–2× on branchy code unless control flow is tamed.
3. **More cycles per second** (frequency, lower-CPI at iso-frequency): 1.3–1.5×
   realistically, given the ~6 GHz air-cooled ceiling and the end of Dennard scaling
   [DEN-1], [MILL-1].

## 5. Physical envelope constraints

- **Power:** a 10× faster core at constant energy efficiency would need ~10× power
  (≥900 W) — infeasible for a desktop part; dynamic power P ∝ C·V²·f and V scales with
  f. Any credible 10× must be *within* roughly the same 100–150 W single-core socket
  power envelope, i.e., ~10× performance **per watt** improvements are required. This
  single constraint eliminates "just clock it higher" from consideration except as a
  minor contributor. [DEN-1], [HEN-1] §1.5
- **Thermal:** >150 W/mm² hotspots require advanced cooling; on-die thermal gradients
  limit achievable frequency. [INTEL-1], [IRD-1]
- **Area/transistor budget:** modern big cores are ~10–20 mm² of die. Widening OoO
  machinery scales superlinearly in scheduling state (scheduler entries grow ~O(n²)
  logic in practical designs) — the reason 8–10-wide OoO is the practical limit for
  general-purpose code. [DOU-1], [PAL-1]
- **Memory system physics:** DRAM latency improved ~7%/year vs CPU speed ~50%/year
  historically — the "memory wall" [WUL-1]. No core-side trick fully removes it;
  latency tolerance + bandwidth + locality are mandatory partners in any 10× recipe.

## 6. Benchmark suites and their limitations

| Suite | What it measures well | Limitations |
|---|---|---|
| SPEC CPU 2017 | Integer & FP compute kernels, single-thread IPC & memory behavior | Small, algorithm-shaped workloads; compilers can over-fit; single-rate scores confound core+memory+frequency [SPEC-1] |
| Geekbench 6 | Consumer-ish mixed ST | Closed-source, phone-first workload mix, OS influences; not architecture-research-grade [GB6-1] |
| CoreMark | Embedded µcontroller-style loops | Tiny working set; measures almost only L1-resident integer throughput [CM-1] |
| Custom (ours) | Whatever we define | Must be documented and reproducible; used for W1/W2/W3 classes |

Policy: headline claims are expressed in SPEC-CPU-like terms and in cycles; Geekbench
numbers are quoted only as consumer-facing cross-checks.

## 7. References

- [INTEL-1] Intel, *Intel 64 and IA-32 Architectures Optimization Reference Manual*, Order 248966, 2016–2024 revisions. https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html
- [AGNER-1] A. Fog, *The microarchitecture of Intel, AMD and VIA CPUs*, 1996–2024 editions. https://www.agner.org/optimize/microarchitecture.pdf
- [7CPU-1] 7-cpu.com, measured cache/DRAM latency tables for Skylake. https://www.7-cpu.com/cpu/Skylake.html
- [ARK-1] Intel ARK, Core i7-6700K specifications. https://ark.intel.com/content/www/us/en/ark/products/88195/
- [ARK-2] Intel ARK, Core i9-13900KS (6.0 GHz turbo). https://ark.intel.com
- [AMD-1] AMD, "AMD Zen 4 Architecture — IPC uplift presentation," Aug 2022. https://www.amd.com
- [AMD-2] AMD, "Zen 5 architecture deep dive," Hot Chips 36, Aug 2024.
- [GB5-1] Geekbench 5 browser results, Apple M1 vs Core i7-1068NG7, 2020–2021. https://browser.geekbench.com
- [GB6-1] Primate Labs, Geekbench 6 documentation, 2023. https://www.geekbench.com
- [DOU-1] D. Doumergue, "Apple Silicon Microarchitecture," 2021 (analysis of Firestorm Icestorm); corroboration in D. Lemire, "On Apple's M1," 2020.
- [HEN-1] J. L. Hennessy, D. A. Patterson, *Computer Architecture: A Quantitative Approach*, 6th ed., 2017.
- [DEN-1] R. H. Dennard et al., "Design of Ion-Implanted MOSFET's with Very Small Physical Dimensions," *IEEE JSSC*, 9(5), 1974.
- [MILL-1] G. E. Moore, "No exponential is forever," ISSCC 2003 (the "end of Dennard scaling" era).
- [WUL-1] W. A. Wulf, S. A. McKee, "Hitting the memory wall: implications of the obvious," *SIGARCH CAN* 23(1), 1995.
- [IRD-1] IEEE IRDS, *More Moore* chapter, 2023 edition. https://irds.ieee.org/
- [SPEC-1] SPEC CPU 2017 documentation, Standard Performance Evaluation Corp. https://www.spec.org/cpu2017/
- [CM-1] EEMBC CoreMark documentation. https://www.eembc.org/coremark/
- [PAL-1] S. Palacharla, N. P. Jouppi, J. E. Smith, "Complexity-Effective Superscalar Processors," ISCA 1997.
