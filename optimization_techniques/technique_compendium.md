# The Technique Compendium: Every Known Way to Make a Single Core Faster

The master reference. ~70 techniques across every pipeline stage, each with
mechanism, best-validated gain (with source context), and evidence class. This is
the "index" file: deep discussion lives in the domain files; numeric factors live
in `modeling/scripts/`.

Legend: gain figures are **on the attacked component, in the cited study's context**
unless marked "(ours)". Do not transfer numbers across baselines without reading the
cited context. Evidence classes as defined in README.

---

## 1. Front end (fetch → decode → µops)

| # | Technique | Mechanism | Best validated gain | Class | Citation |
|---|---|---|---|---|---|
| F1 | µop cache (DSB) | cache decoded µops, skip decode | 1,536-µop DSB on Skylake; front-end energy −10–20% | PROVEN | INTEL-1, AGNER-1 |
| F2 | Loop Stream Detector | lock small loops in IDQ, replay µops | removes decode for tight loops | PROVEN | INTEL-1, WikiChip Skylake |
| F3 | 8–10-wide decode, dual cluster | parallel decode banks | ~1.5× component (ours, from Firestorm/Zen5 evidence) | PROVEN | DOU-1, AMD-2 |
| F4 | Instruction fusion (macro/µop) | fuse cmp+jcc, load+op | 10–30% dynamic stream compression | PROVEN | DOU-1, AGNER-1 |
| F5 | Decoupled fetch/branch unit | fetch runs ahead on its own PC | IBM z-class; reduces branch bubble | PROVEN | IBM redbooks |
| F6 | Trace caches | cache instruction *traces* | P4-era; superseded by DSB | PROVEN (historical) | INTEL-1 history |
| F7 | Early fetch bypass for known-target branches | fetch at predicted target same cycle | few-cycle bubbles removed | ACADEMIC | front-end literature |
| F8 | "I See Dead µops" security-aware µop cache redesign | partition/aging policies | enables DSB use without leakage; perf-neutral | ACADEMIC | Ren et al., ISCA 2021 |

## 2. Branch prediction & control flow

| # | Technique | Mechanism | Best validated gain | Class | Citation |
|---|---|---|---|---|---|
| B1 | TAGE-SC-L 64KB | geometric-history tagged predictors + statistical corrector | best-known realistic: MPKI 3.99 on CBP benchmarks; 8→64KB only +2.7% IPC best case | PROVEN/ACADEMIC | Seznec 2014; ISCA 2021 BP paper |
| B2 | Perceptron/neural hybrids | linear learning over long histories | wins on long-history-sensitive workloads | ACADEMIC | Jiménez & Lin HPCA 2001; Google patent family |
| B3 | Last-Level Branch Predictor (LLBP) | LLC-resident predictor for big working sets | targets server-scale history | ACADEMIC | LLBP, MICRO 2024 |
| B4 | Decoupled indirect prediction (ITTAGE) | separate indirect target predictor | large gains on virtual-call-heavy code | PROVEN-class | Seznec JWAC-2 2011 |
| B5 | Branch runahead | run past impossible branches, recover on resolution | removes bubbles for data-dependent branches | ACADEMIC | Pruett & Patt (HPCA ~2010; verify page) |
| B6 | Precode/predication-heavy ISA | branchless kernels via cmasked ops | removes branches at source | PROVEN | AVX-512/SVE mask support |
| B7 | Hybrid branch+value prediction | predict branch *outcomes* as values | controversial; collapses vs good BP baselines | SPECULATIVE | Lipasti 1996; Sazeides 2003 |
| B8 | Zero-bubble speculative front end (checkpoint-on-branch) | allocate both paths on low-confidence branches | converts mispredict bubble to dual-path cost | ACADEMIC | CPR-lineage |

## 3. Scheduling, dependencies, window

| # | Technique | Mechanism | Best validated gain | Class | Citation |
|---|---|---|---|---|---|
| S1 | 512–640-entry ROB | more in-flight work | Apple-class shipped; ~1.15× component | PROVEN | DOU-1 |
| S2 | Checkpoint Processing & Recovery | checkpoint instead of monolithic ROB | scalable large windows | ACADEMIC | Akkary et al., MICRO 2003 |
| S3 | Out-of-order commit / kilo-instruction | early ROB release; decoupled commit | enables 1000+ windows | ACADEMIC | Cristal HPCA 2004; Pericaş HPCA 2006 |
| S4 | Load Slice Core | memory slices bypass stalled instructions | scalable latency tolerance | ACADEMIC | Carlson et al., ISCA 2015 |
| S5 | Forward Slice Core | steer forward slices to dedicated queues | higher ILP+MLP at low complexity | ACADEMIC | TOCS 2022 |
| S6 | Tiny but Mighty | decoupling API + HW queues for latency tolerance | large speedups w/o memory-hierarchy change | ACADEMIC | Princeton, ISCA 2022 |
| S7 | Clustered/distributed scheduler | split scheduler into banks/clusters | beats monolithic at width 8+ | PROVEN | Apple/Zen5 designs |
| S8 | Dependence prediction (memory rename) | predict memory dependencies, speculate past | reduces false serialization | PROVEN | Intel memory-disambiguation |
| S9 | Critical-path-first scheduling | prioritize on critical path | few-% on OoO; larger in-order | ACADEMIC | scheduling literature |
| S10 | Speculation control (confidence estimators) | gate speculative work by confidence | saves energy, minor IPC; enables aggression | ACADEMIC | classical |

## 4. Execution units & dataflow

| # | Technique | Mechanism | Best validated gain | Class | Citation |
|---|---|---|---|---|---|
| E1 | Vector (SIMD) 128→512→1024-bit | per-instruction data parallelism | 2–8× on vectorizable | PROVEN | AVX/SVE literature |
| E2 | FMA + dot-product units | fuse mul+add, horizontal ops | ~2× on numeric inner loops | PROVEN | ISA manuals |
| E3 | Domain units (AES/SHA/CRC/GFNI/AMX) | fixed-function inside pipeline | 2–10× per domain | PROVEN | Intel manuals |
| E4 | On-core CGRA/DFG engine | spatial execution of mapped loops | 2–4× on mapped kernels | ACADEMIC | TRIPS; Plasticine lineage |
| E5 | Multiscalar / TLS on one thread | speculative decomposition across lanes | simulation-only | ACADEMIC | Sohi ISCA 1995 |
| E6 | Morphing core (OoO↔in-order) | adaptive structure sizing | 22% perf claim (their eval, TLP-heavy) | ACADEMIC | MICRO 2012 |
| E7 | Variable-latency / approximate units | lower precision, early termination | 2–4× where error budget exists | ACADEMIC | approximate computing lit. |

## 5. Load/store & memory pipeline

| # | Technique | Mechanism | Best validated gain | Class | Citation |
|---|---|---|---|---|---|
| M1 | Memory disambiguation + speculation | execute loads past stores speculatively | major; shipped since Core-era | PROVEN | INTEL-1 |
| M2 | Larger load/store buffers | more misses in flight | component ~1.1–1.3× | PROVEN (scale) | AGNER-1, DOU-1 |
| M3 | Store-to-load forwarding hardening | reduce false forwarding stalls | few-% on pointer code | PROVEN | microbench literature |
| M4 | Early load issue / address-computation bypass | issue loads before full OoO resolution | 1.05–1.15× | ACADEMIC | load-issue literature |
| M5 | Coalescing/bank-spread L1 | tolerate bank conflicts | vector-heavy kernels | PROVEN | GPU-derived designs |

## 6. Caches, TLB, and hierarchy

| # | Technique | Mechanism | Best validated gain | Class | Citation |
|---|---|---|---|---|---|
| C1 | Larger private L2 (1.5–4MB) | cut L3/DRAM traffic | 1.1–1.6× W1 | PROVEN (Apple) | DOU-1 |
| C2 | 3D-stacked L3 (X3D-class) | capacity at low latency | +10–20% gaming/ST | PROVEN | AMD-3 |
| C3 | Cache compression (BDI) | ~1.3–1.6× effective capacity | PROVEN (server) | — | Intel server parts |
| C4 | Smart replacement (RRIP/Hawkeye) | better victim choice | 1–5% | PROVEN | Jaleel et al. 2010 |
| C5 | Sectoring, dead-block prediction | fetch/retain only used data | bandwidth, not latency | ACADEMIC | dead-block lit. |
| C6 | Huge pages / big TLB / speculation-safe walks | fewer page walks | 2–15% on TLB-heavy | PROVEN | OS literature |
| C7 | Non-uniform cache access-aware placement | place hot lines near owner | server-class gains | ACADEMIC | NUCA lit. |
| C8 | In-cache compute (ISCAS) | ALUs inside SRAM arrays | sim-only | SIMULATED | ISCAS 2020 |

## 7. Prefetching & memory prediction

| # | Technique | Mechanism | Best validated gain | Class | Citation |
|---|---|---|---|---|---|
| P1 | Spatial prefetching (Bingo) | spatial-pattern association | 47.8% speedup, 62.6% coverage (SPEC2017, their eval) | ACADEMIC | HPCA 2019 |
| P2 | RL prefetching (Pythia) | online RL action selection | +3.4–20.2% over Bingo/MLOP | ACADEMIC | MICRO 2021 |
| P3 | Sandbox prefetching | safe evaluation of aggressive prefetchers | high perf, bounded risk | ACADEMIC | recent |
| P4 | MLOP (offset-based, multiple) | cover irregular strides | baseline class | ACADEMIC | 2019 |
| P5 | Software prefetch (hint-level) | explicit prefetchw/NT | 1.2–3× on W2 kernels | PROVEN | our E-planned; widely known |
| P6 | Feedback-directed prefetch control | accuracy/threshold governance | prevents bandwidth waste | ACADEMIC | HPCA 2007 |
| P7 | Continuous Runahead Engine | memory-controller runahead of load chains | 43.3% weighted speedup (their 4-core eval) | ACADEMIC | Hashemi et al., MICRO 2016 |
| P8 | IMPICA | execute pointer chases in 3D-stacked memory | removes round-trips for chases | ACADEMIC | Hsieh et al., ICCD 2016 |
| P9 | Themis software-defined prefetching | SW-defined policies w/ HW exec | research-stage | ACADEMIC | arXiv 2025 |

## 8. Latency tolerance (whole-core)

| # | Technique | Mechanism | Best validated gain | Class | Citation |
|---|---|---|---|---|---|
| L1 | Runahead execution | execute past blocking miss | 1.4–1.8× W2 (their evals; ours ~1.6× factor) | ACADEMIC | HPCA 2003 |
| L2 | Kilo-instruction windows (S1+S2+S3 composed) | window ≥ miss latency × MLP | enables L1/P1 to matter | ACADEMIC | HPCA 2004/2006 |
| L3 | Async-load futures (ISA) | loads return tickets; consumers wait | modeled 1.3×+ on W2 [THEORETICAL] | THEORETICAL | ours; radical proposal |
| L4 | Near-memory compute (UPMEM/HBM-PIM) | compute at memory | 4–16× mapped kernels (3rd-party UPMEM studies) | ACADEMIC→niche shipping | UPMEM |
| L5 | Software pipelines/decoupled access-execute | overlap memory+compute by construction | 2–4× on streaming | PROVEN (DSPs) | Smith 1982 lineage |

## 9. ISA & encoding

| # | Technique | Mechanism | Best validated gain | Class | Citation |
|---|---|---|---|---|---|
| I1 | Vector-length-agnostic ISAs (SVE/RVV) | portable vector code | removes recompile/perf cliffs | PROVEN | ARM/RISC-V specs |
| I2 | Matrix tiles (AMX/SME) | tile matmul in pipeline | large on ML kernels | PROVEN | Intel/ARM manuals |
| I3 | Scatter/gather + masked ops | vectorize irregular access | 1.5–4× where legal | PROVEN | AVX-512/SVE |
| I4 | Dual-ISA via binary translation | legacy compatibility + new ISA | 10–30% steady-state overhead | PROVEN (mechanism) | Crusoe, Rosetta 2 |
| I5 | Custom/opaque encodings (fusion-friendly) | enable µop fusion pairs | stream compression | PROVEN | x86 design practice |
| I6 | Software-managed cache/SPM controls | deterministic hot-data placement | DSP-proven; novel for CPUs | THEORETICAL | instruction_set.md §4 |

## 10. Compiler & software (cross-ref compiler.md, software.md)

| # | Technique | Gain | Class |
|---|---|---|---|
| SW1 | PGO | 3–15% | PROVEN |
| SW2 | LTO | 2–10% | PROVEN |
| SW3 | BOLT post-link layout | 5–20% (large binaries) | PROVEN |
| SW4 | Devirtualization+inlining | 5–25% OO code | PROVEN |
| SW5 | Auto-vectorization | 2–8× per loop | PROVEN |
| SW6 | Polyhedral (Polly-class) | 1.2–4× affine kernels | ACADEMIC→shipped |
| SW7 | SoA/layout transformation | 1.3–3× | PROVEN |
| SW8 | JIT specialization (V8-class) | 5–50× vs interpreter | PROVEN |
| SW9 | Superoptimization (Souper/STOKE) | 5–30% fragments | ACADEMIC |
| SW10 | Runtime specialization libraries | workload-dependent 2–10× | PROVEN (BLAS-class) |

## 11. Algorithms (cross-ref algorithms.md)

| # | Technique | Gain | Class |
|---|---|---|---|
| A1 | Asymptotic improvements | unbounded | PROVEN |
| A2 | Blocking/tiling | 2–30× cache-bound | PROVEN |
| A3 | Mixed-precision iterative refinement | 2–8× | PROVEN (libraries) |
| A4 | Sparse format matching | 2–10× SpMV-class | PROVEN |
| A5 | Sketching/probabilistic structures | 2–10× memory-bound phases | PROVEN |
| A6 | Memoization/caching | workload-specific | PROVEN |
| A7 | Approximate computing | 2–100× where error tolerated | PROVEN (domains) |

## 12. Semiconductor, package, physical (cross-ref semiconductor_technology.md)

| # | Technique | Gain | Class |
|---|---|---|---|
| T1 | GAA nanosheet nodes | ~15% perf or ~30% power/gen | PROVEN (18A 2025) |
| T2 | Backside power delivery | IR-drop relief, ~5% | PROVEN (PowerVia) |
| T3 | CFET (stacked FETs) | ~2× density, mid-2030s | THEORETICAL |
| T4 | 3D hybrid bonding (SoIC-class) | stacked memory/logic | PROVEN class |
| T5 | On-package DRAM/HBM | −20–40% latency class for memory | PROVEN (Apple-class) |
| T6 | High-k/metal gate, strained Si (history) | enabled 45nm+ | PROVEN (historical) |
| T7 | Integrated voltage regulation | per-domain DVFS | PROVEN |
| T8 | Better cooling (vapor chamber, direct die) | sustain boost | PROVEN |

## Coverage check against the mission brief

Brief §4A–G items are covered by: A→§1–4; B→§5–8; C→§12; D→§4,9; E→§10; F→§11;
G→§4,8 + experimental_architectures.md. Nothing in the brief's enumeration is
missing from this compendium; techniques found beyond the brief (F8, B3, B5, S4–S6,
P3, P7–P9, SW9, T4) are the additions from the deep-dive literature search.
