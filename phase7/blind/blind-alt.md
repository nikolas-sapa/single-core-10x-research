# Blind Scout Report: blind-alt

## Angle

Beyond von Neumann: dataflow, spatial, near-memory, in-memory, and reconfigurable execution — restricted to **measured results that can be attributed to one core (or one accelerator "core")**, not fleet/wafer/wafer-scale aggregates. The central question I kept asking of every claim: *if you strip away the 640-DPU array, the 16-chip system, the 8xH100 node, what does ONE execution unit buy you over ONE conventional CPU core?*

## Method

- Web searches: **12** (several retries against rate limits; 12 distinct successful queries).
- Citation chains chased from search results into primary sources: ISCA/MICRO/PLDI papers (Plasticine ISCA'17, Ambit MICRO'17, Tesseract ISCA'15, Spatial PLDI'18, SambaNova SN40L arXiv 2405.07518, Groq LPU arXiv 2408.07326), Hot Chips 33 (Samsung Aquabolt-XL), UPMEM benchmarking papers (arXiv 2105.03814, 2510.15927, DIMES'23), TRIPS evaluation (ASPLOS/UT Austin tech report), ISSCC CIM macros.
- Labeling: [MEASURED] = number appears in a primary paper/talk on real silicon or detailed simulation; [ACADEMIC] = simulation-only or secondhand; [SPECULATIVE] = my extrapolation, clearly flagged. Claims I could not anchor were dropped (e.g., Wave Computing DPU per-core numbers — no primary source surfaced in my searches).

## Headline finding (honesty first)

Every "10x–100x" number I could verify in this space is one of three things: (a) kernel-specific (bulk bitwise, GEMM, GEMV), (b) measured against a weak or mismatched baseline (FPGA, in-order RISC core, unfused software baseline), or (c) a many-core aggregate misread as single-core. The one genuine general-purpose dataflow CPU ever built as silicon (TRIPS) measured **slower** than a contemporary out-of-order core. That negative result is the single most important calibration point in this entire angle, and it is consistently under-cited.

---

## Mechanisms

### 1. Spatial execution / dataflow CGRAs and systolic arrays (Plasticine, Spatial, Gemmini)

- **Mechanism:** Compile a loop nest's dataflow graph once into a spatial arrangement of coarse-grained functional units connected by configured switched circuits. No instruction fetch, no register renaming, no dynamic scheduling; intermediate values flow through pipelines and on-chip buffers instead of memory. Eliminates ~all control overhead and most data movement of a von Neumann core.
- **Evidence:** Plasticine (ISCA'17): [MEASURED] 33.0x over Stratix V FPGA on GEMM, 40.0x on gather-distribute, up to 76.9x perf/W, and up to 5.95x over a GPU on specific workloads (simulation-backed architecture study). Spatial (PLDI'18): [MEASURED] mean 2.9x over Xilinx SDAccel HLS on a real VU9P FPGA. Gemmini (Berkeley, taped out in TSMC 16nm and Intel 22FFL): [MEASURED] 127x over the Rocket host CPU on MobileNetV2. NEURA (2026, compiler framework): [MEASURED] 2.71x geomean over SOTA baselines on real applications.
- **Single-core judgment:** One spatial core genuinely beats one CPU core by a wide margin *on regular, data-parallel, loop-nest code* — Gemmini's 127x vs an in-order Rocket is real silicon, and a tuned OoO core would still lose by ~10x+ on dense GEMM-class work. On branchy, pointer-chasing, or control-heavy code the advantage collapses (this is exactly where TRIPS died).
- **Honest band:** **10–100x vs one CPU core on regular kernels; 1–3x or worse on control-heavy code.** The 127x number is vs an in-order core; discount ~5–10x for a modern OoO core.
- **Source:** Prabhakar et al., "Plasticine," ISCA 2017 (stanford-ppl.github.io); Koeplinger et al., "Spatial," PLDI 2018 (ppl.stanford.edu/papers/pldi18_koeplinger.pdf); Genc et al., "Gemmini," arXiv:1911.09925.

### 2. Processing-in-memory at the DRAM level with real silicon (UPMEM DPUs)

- **Mechanism:** Put a simple in-order core (DPU) next to each DRAM bank so computation happens where the bytes live, eliminating the off-chip memory round trip that dominates von Neumann execution on memory-resident data.
- **Evidence:** "Benchmarking a New Paradigm" (arXiv:2105.03814, real UPMEM hardware): [MEASURED] 23.2x over Xeon with 2,556 DPUs, 10.1x with 640 DPUs — but these are system aggregates. The per-core numbers: "UPMEM Unleashed" (arXiv:2510.15927): [MEASURED] a single optimized DPU achieves 1.6–2x on integer add and 1.4–5.9x on integer multiply vs baseline CPU implementations, ~5x on INT8 multiply. "A Full-System Perspective on UPMEM Performance" (DIMES'23): [MEASURED] data transfer overhead frequently erases most of the single-kernel advantage.
- **Single-core judgment:** One DPU vs one CPU core is only ~1.5–6x, and only on integer kernels that fit the DPU's simple ISA. The headline 23x is 2,556 cores, not one. Also, a single modern OoO core with SIMD beats a single DPU on most things; PIM's real win is bandwidth-per-core at scale.
- **Honest band:** **1.5–6x single-DPU vs single CPU core on friendly integer kernels; ~1x or negative on general code.**
- **Source:** Oliveira et al., arXiv:2105.03814; Friesel et al., DIMES 2023; "UPMEM Unleashed," arXiv:2510.15927.

### 3. In-DRAM bulk bitwise operations (Ambit)

- **Mechanism:** Perform bitwise AND/OR/XOR *inside* the DRAM array by activating three rows simultaneously and exploiting charge-sharing on the bitline — one "operation" processes an entire multi-KB row in the time of one DRAM access, with no CPU involvement and no data movement.
- **Evidence:** Seshadri et al., MICRO 2017: [MEASURED] average 32x speedup and 35x energy reduction over an Intel Skylake CPU across seven bulk bitwise operations; 44x throughput with 8 DRAM banks vs Skylake, 32x vs an NVIDIA GTX 745. (Simulation of a DRAM-array modification, validated against real DRAM timing behavior.)
- **Single-core judgment:** This is the cleanest large single-core-equivalent number in the whole space: one CPU core doing a bulk bitwise op gets replaced by DRAM hardware ~32x faster. But the op class is narrow (bitwise, set operations, bitmap indexes, database filters). Ambit-derived techniques (e.g., bulk bitwise-based bulk ops) do not generalize to arithmetic.
- **Honest band:** **~30x for bulk bitwise/bulk-data operations specifically; not generalizable.**
- **Source:** Seshadri et al., "Ambit: In-Memory Accelerator for Bulk Bitwise Operations Using Commodity DRAM Technology," MICRO 2017 (cs.cmu.edu/~18742/papers/Seshadri2017.pdf).

### 4. In-memory MAC in HBM (Samsung Aquabolt-XL HBM-PIM)

- **Mechanism:** Programmable multiply-accumulate units (PCU/DLU pairs) placed inside each HBM bank, executing simple kernels (GEMV, activation) where the weights live; host CPU orchestrates. Removes the activation-weight movement that makes memory-bound inference memory-bandwidth-bound.
- **Evidence:** Samsung Hot Chips 33 (2021) + IEEE Micro 2022 (real silicon, in HBM2 production process): [MEASURED] up to 8.9x speedup on GEMV microkernel, 3.5x on speech recognition vs HBM2 baseline system, >70% energy reduction; >2x system performance on targeted workloads.
- **Single-core judgment:** These are system numbers with a host CPU involved, but the win is attributable to memory-side parallelism replacing one core's memory-bound loop. For a single-core-bound, memory-bound GEMV workload, several-x is credible; it does nothing for compute-bound work.
- **Honest band:** **3–9x on memory-bound GEMV-class kernels; ~1x elsewhere; energy win (>2x) more robust than speed win.**
- **Source:** Kim et al., Hot Chips 33, "Aquabolt-XL HBM2-PIM" (2021); Lee et al., IEEE Micro 2022.

### 5. Deterministic compile-time-scheduled spatial dataflow with on-chip SRAM (Groq LPU)

- **Mechanism:** The entire model's dataflow graph is statically scheduled at compile time into a VLIW-style spatial pipeline over a tensor/matrix processing unit array with all weights resident in on-chip SRAM (230 TB/s on-chip bandwidth). No caches, no speculation, no dynamic scheduling, no HBM round trips — the von Neumann memory hierarchy is simply deleted for this workload.
- **Evidence:** LPU paper (arXiv:2408.07326) + production serving benchmarks: [MEASURED] median time-to-first-token 80 ms vs 280 ms for H100 (3.5x); ~800 tok/s on Llama 3 70B from one chip vs an 8xH100 node lagging behind; independent trackers (Artificial Analysis) show it as fastest among ~15 API providers on output tok/s. Single-stream latency is the cleanest single-"core" comparison in production AI today.
- **Single-core judgment:** One LPU chip beats one GPU — and even multi-GPU nodes — on single-stream latency by 2–4x. This is the only mechanism in my set with production, end-to-end, third-party-verified wins. Caveat: it only works because LLM inference is a giant static dataflow graph; it is not general-purpose.
- **Honest band:** **2–4x on single-stream LLM inference latency vs a GPU; narrow workload class; SRAM capacity limits model size per chip.**
- **Source:** "LPU: A Latency-Optimized and Highly Scalable Processor for LLM Inference," arXiv:2408.07326; Artificial Analysis public benchmarks.

### 6. Reconfigurable dataflow fabric with massive on-chip SRAM (SambaNova RDU)

- **Mechanism:** A coarse-grained spatially reconfigurable fabric where the compiler fuses whole model graphs into pipelined dataflows; enormous on-chip SRAM (520 MB on SN40L across three tiers) keeps intermediates and weights on chip; spatial multicast and reconfiguration per layer.
- **Evidence:** SN40L paper (arXiv:2405.07518): [MEASURED] 2–13x vs unfused baselines; ~3.7x over DGX H100 on reported workloads; 4x online-inference speedup and 5x small-LSTM training vs A100; 2.5–5.6x energy efficiency vs H200 on Llama 70B; 15–31x faster model switching.
- **Single-core judgment:** All numbers are chip- or system-level; the RDU is one chip (many PEs, one scheduling domain), so "per-core" is ill-defined. Treating one RDU chip as one "core," the honest per-chip advantage over one GPU is roughly the low end of those ranges (2–5x), achieved mostly by fusion + SRAM residency rather than raw compute.
- **Honest band:** **2–13x per chip vs GPU baselines on fused inference/training workloads; much of it attributable to on-chip SRAM capacity, not dataflow per se.**
- **Source:** "SambaNova SN40L: Scaling the AI Memory Wall with Dataflow and Composition of Resources," arXiv:2405.07518.

### 7. General-purpose dataflow CPUs — the negative control (TRIPS EDGE)

- **Mechanism:** Explicit Data Graph Execution: compiler lays out a dataflow graph of large blocks (up to 128 ops) spatially across ALUs in a grid; intra-block dataflow with no fetch of individual instructions, inter-block von Neumann execution. The serious attempt to get spatial benefits for *general-purpose* code on a real CPU.
- **Evidence:** TRIPS prototype (UT Austin, real 130nm chip, ASPLOS'10-era evaluation): [MEASURED] ~50–60% of AMD Opteron performance on SPEC CPU2000 in cycle counts; behind a Core 2 in nearly all cases; competitive only with a Pentium 4.
- **Single-core judgment:** This is the discipline point. A decade of effort, real silicon, a serious compiler — and general-purpose dataflow lost to a conventional OoO core by ~2x. The spatial win in mechanism 1 does not transfer to control-heavy integer code because dataflow graphs there are small, dynamic, and memory-pointer-dependent.
- **Honest band:** **0.5–0.6x (slower than the baseline OoO core) on general-purpose code. Any proposal claiming general-purpose dataflow speedups must explain why it beats this result.**
- **Source:** Burger, Keckler et al., "An Evaluation of the TRIPS Computer System," ASPLOS 2009 / UT Austin extended technical report.

### 8. Near-memory graph/pointer-chasing accelerators (Tesseract, GraphP)

- **Mechanism:** Pointer chasing (graph traversal, hash joins, sparse traversal) is latency-bound and cache-hostile on von Neumann cores; putting simple cores at the memory vaults and shipping the *function* to the data eliminates the round trip per hop.
- **Evidence:** Ahn et al., Tesseract (ISCA'15, simulation): [MEASURED] ~2.3x over HMC with conventional (offload) use; ~2.8x further from PIM execution vs that baseline; GraphP (HMC-based co-design) reduces communication and energy further vs Tesseract. These are simulation numbers, not silicon.
- **Single-core judgment:** Per-memory-vault speedup is modest (2–3x) because pointer chasing is latency-serial even near memory; the real gain is parallelism across vaults, which is not single-core. UPMEM real-hardware results (mechanism 2) bound what silicon actually delivers here.
- **Honest band:** **1.5–3x per memory-side unit on pointer-chasing kernels; [ACADEMIC] (simulation only).**
- **Source:** Ahn, Hong, Mutlu, Yoo, "A Scalable Processing-in-Memory Accelerator for Parallel Graph Processing," ISCA 2015.

---

## What I dropped and why

- **SRAM compute-in-memory macros (ISSCC 2023–24: 32–137 TOPS/W):** the numbers are energy-efficiency (TOPS/W), not throughput vs a CPU core on a real workload; could not construct an honest single-core speedup claim. Dropped as unsupported for this question.
- **Wave Computing DPU / dataflow for DNN (2018–2019):** company collapsed; no primary per-core measurements surfaced; claims unverifiable.
- **Flexagon (MICRO'23) sparse dataflow:** 4.59x vs SIGMA-like simulators — accelerator-vs-accelerator simulation, no CPU baseline; kept out of the top mechanisms but noted as confirming that dataflow *choice* flexibility is worth ~1.3–4.6x within sparse accelerators. [ACADEMIC]
- **Any "100x general-purpose" claim:** no primary source in this space survived the single-core attribution test.

## TOP-3

1. **Spatial/dataflow execution of regular kernels (CGRA/systolic, mechanism 1).** The only mechanism with a genuine three-digit measured win over a CPU core (Gemmini: 127x vs Rocket, real silicon), and a consistent 2.9–40x band across independent groups (Stanford Spatial, Plasticine, Berkeley). It is the mechanistically sound core of "beyond von Neumann": delete instruction fetch and data movement for code whose dataflow is static. Honest band vs a modern OoO core: **~10–30x on regular kernels, ~1x elsewhere** — and TRIPS (mechanism 7) proves the "elsewhere" boundary is real, not a software artifact.
2. **In-/near-memory compute at the DRAM level (mechanisms 2, 3, 4).** Ambit's 32x on bulk bitwise is the largest verified single-core-equivalent speedup in the entire space; UPMEM (1.4–5.9x single DPU, real silicon) and HBM-PIM (8.9x GEMV, real silicon) bracket what shipping compute to memory actually buys per unit. The honest aggregate story: **~5x per single near-memory unit on memory-bound or bulk ops, 30x+ only for the narrow bulk-bitwise class** — the order-of-magnitude gains come from replicating units, not from making one faster.
3. **Deterministic statically-scheduled spatial dataflow with SRAM-resident state (mechanisms 5, 6).** The only members of this entire angle delivering measured, third-party-verified, production wins over modern GPU baselines today (Groq 3.5x TTFT single-stream; SambaNova 2–13x fused). The lesson generalizes beyond AI: **compile-time scheduling + killing the memory hierarchy for a static dataflow beats faster cores on workloads whose graph is known at compile time** — and fails completely when it isn't (TRIPS).

**Cross-cutting verdict for the study:** the honest ceiling of "one beyond-von-Neumann core vs one von Neumann core" on *general* workloads is ~1–3x, with TRIPS as the measured negative proof. The 10–100x claims that survive scrutiny are all (a) workload-restricted to static dataflow or bulk memory operations, and (b) powered as much by eliminating data movement (SRAM residency, in-place DRAM compute) as by the execution model itself. Any 100x-on-everything claim from this family should be treated as a category error until it beats TRIPS on SPEC.
