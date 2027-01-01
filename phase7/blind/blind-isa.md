# Blind Scout Report: blind-isa

## Angle

Instruction sets and hardware/software co-design: shipped, proposed, or historical ISA features and instructions that unlock disproportionate (5x–100x) single-core speed on real workloads. The lens is: which ISA mechanisms change the *work per instruction* or remove *per-iteration overheads*, rather than just making each instruction marginally faster. Special attention to counter-evidence, because most ISA features sound impressive and deliver 2–5%.

## Method

- 9 web searches (one batch of 3, then 6 more after rate-limit backoff).
- Sources prioritized: Intel white papers (AES-NI, CLMUL, AMX), peer-reviewed benchmarking papers (Langdale & Lemire simdjson, Spatter gather/scatter, SC13 TSX evaluation, RVV 1.0 HPC benchmarking, magic-bitboard study), patents (US7272704B1 hardware looping), and practitioner benchmarks (calomel OpenSSL, TalkChess, FSU/LCTES zero-overhead loop papers).
- Claims labeled [MEASURED] (independent benchmark or production data), [ACADEMIC] (paper result, not widely reproduced), [THEOREM] (mathematical/structural argument), [SPECULATIVE] (extrapolation, flag if you rely on it).
- Did not read any of the forbidden repository files; no repository-specific web searches.

## The 8 strongest mechanisms

### 1. Fused domain-specific instructions (crypto round instructions: AES-NI, SHA-NI, CLMUL)

- **Mechanism:** Collapse an entire multi-round domain kernel into one instruction operating on architectural state. AES-NI performs a full AES round (SubBytes + ShiftRows + MixColumns + AddRoundKey) in one uop; SHA-NI performs two SHA-256 message-schedule rounds; PCLMULQDQ does 64x64→128 carry-less (GF(2)) polynomial multiplication, enabling CRC "folding" and GCM's GHASH. The win is not one faster op — it is replacing table lookups (cache-pressure-bound, constant-time-hostile) or bit-twiddling software pipelines with direct datapath logic.
- **Evidence:** AES-128-GCM on OpenSSL goes from ~212 MB/s (software) to ~1,357 MB/s with AES-NI — ~6.4x [MEASURED, calomel.org benchmark; Intel's own claims are in the same 3–10x band]. SHA-NI achieves ~0.8–2.2 cycles/byte for SHA-256 vs ~8–12 cycles/byte for optimized scalar software — roughly 3.5x–10x depending on buffer size and µarch [MEASURED, dev.to benchmark compilation + Intel data]. CLMUL-based CRC folding for generic polynomials documented in Intel white papers (Gopal, Gueron et al.) with large speedups over byte-at-a-time table CRC [MEASURED, Intel white paper; independent magnitude not verified].
- **Single-core judgment:** The single most reliable 5–10x single-core multiplier ever shipped, but *only* on the narrow kernels the instructions target. The general lesson is more important than the instances: when a hot loop matches a fused composite instruction, the core doesn't get faster — the program gets ~10x shorter.
- **Honest band:** 5–10x on matching kernels; ~1x everywhere else. Cannot reach 100x alone.
- **Source:** calomel.org AES-NI SSL performance study; Intel AES-NI/CLMUL white papers (Gueron); dev.to SHA-NI vs ARMv8 crypto benchmarks; Intel "Fast CRC Computation Using PCLMULQDQ" (Gopal et al.).

### 2. Matrix/tile register extensions (Intel AMX, Apple AMX, Arm SME)

- **Mechanism:** Add 2D register tiles (e.g., AMX: 8 × 1KB tiles) and a TMUL unit that performs C += A×B over a whole tile in one instruction. This changes the arithmetic-intensity ceiling of the core itself: instead of one FMA per instruction, one instruction retires hundreds of FMAs, so the core's compute density stops being limited by decode/issue bandwidth.
- **Evidence:** Intel reports up to ~8x BF16/INT8 GEMM throughput vs AVX-512 VNNI on the same core [MEASURED, Intel AMX documentation + vendor-adjacent writeups]; independent SpMM/GeMM fusion work on AMX cites up to ~13.7x over equivalent AVX-512 BF16 implementations in isolated experiments [ACADEMIC, single study — treat the upper figure cautiously]. Apple's M-series AMX (undocumented unit) drove similar large ML gains on single cores before NEON/SME caught up [MEASURED, community benchmarks; primary docs absent because Apple never documented it].
- **Single-core judgment:** The clearest shipped path to >5x single-core on the dominant modern workload (dense linear algebra / ML inference). This is the archetype of "the workload's inner math becomes one instruction."
- **Honest band:** 5–14x on dense matmul-shaped kernels vs best scalar/SIMD code; limited to numeric linear algebra today.
- **Source:** Intel AMX product documentation (intel.com); ScholarBro-indexed TFS tile-aware fusion paper; Intel "What is AMX" pages.

### 3. Wide predicated vector ISAs (AVX-512 masking, SVE, RVV) plus length-agnostic vectorization

- **Mechanism:** Wide SIMD (256–512+ bit) multiplies work per instruction; *predication* (mask registers in AVX-512, `vl`-agnostic tail handling in RVV/SVE) removes loop tails, branchy element filtering, and gather/scatter fallback code — historically the reason SIMD speedups collapsed on irregular code. Vector-length-agnostic encoding (SVE, RVV 1.0) additionally makes the software investment survive future wider hardware.
- **Evidence:** simdjson parses at 2–3 GB/s on one Skylake core — several times faster than RapidJSON, using a quarter or fewer of the instructions, primarily via SIMD classification steps [MEASURED, Langdale & Lemire, arXiv:1902.08318]. Typical SIMD-vs-scalar speedups on regular numeric kernels: 4–8x at 256-bit, up to 16x at 512-bit when compute-bound [MEASURED, widely reproduced]. Counter-evidence on the irregular side: linear access beats gather/scatter by 3–6x on AVX-512 and up to 8x on AVX2 — i.e., the gather *instruction* often does not deliver vector speedup on sparse code [MEASURED, Spatter, arXiv:1811.03743; ACM MEMSYS papers]. RVV 1.0 on current hardware reaches only 30–80% of peak FP64 efficiency depending on load/store-port balance, generally behind AVX2 today [MEASURED, "Great Expectations" RVV 1.0 HPC benchmark, arXiv:2608.28097].
- **Single-core judgment:** The workhorse: dependable 2–8x, occasionally 16x, on data-parallel code. The masking/predication features matter more for *irregular* workloads than raw width. Vector-length-agnostic ISAs are the best co-design bet for making the speedup durable across hardware generations.
- **Honest band:** 2–8x typical, up to 16x compute-bound; ~1–2x on pointer-chasing/irregular code unless the algorithm is restructured.
- **Source:** Langdale & Lemire (arXiv:1902.08318); Spatter (arXiv:1811.03743) + ACM MEMSYS '23 workflow paper; "Great Expectations: Benchmarking RVV 1.0 in HPC" (arXiv:2608.28097); Arm SVE architecture docs.

### 4. Microcoded composite memory/string operations (ERMSB/FSRM REP MOVSB, non-RFO protocols)

- **Mechanism:** A single architectural instruction (REP MOVSB) expands in microcode to wide internal loads/stores with a special no-RFO cache protocol, beating what an ordinary software loop can express, because the microcode can use microarchitectural machinery (non-temporal 256-bit internals, cache-line ownership elision) that no user-mode instruction sequence can request.
- **Evidence:** ERMSB (Ivy Bridge+) sustains >20 GB/s copies, competitive with or exceeding hand-written AVX loops for large aligned copies, with the added benefit of avoiding LLC pollution via the non-RFO protocol [MEASURED, practitioner benchmarks + Agner Fog-style microarchitecture documentation]. Historically this pattern is old: x86 string instructions and their successors repeatedly outperformed "obvious" software loops. Caveats: startup overhead makes it lose below ~256B (until FSRM on Ice Lake); on AMD it often loses to AVX loops [MEASURED].
- **Single-core judgment:** Proof that ISA-level "one instruction = whole operation" can hide microarchitectural state (the no-RFO protocol) unreachable from software. Bounded though: it accelerates memory movement, not computation; memory bandwidth caps the gain.
- **Honest band:** 1–1.5x over best software memcpy for large copies (the baseline was already fast); the interesting part is the *mechanism class*, not the magnitude.
- **Source:** Intel optimization manuals via ERMSB/FSRM discussions (Stack Overflow, comp.arch threads); parallelprogrammer.substack.com "Covert Caches: Fast Strings Edition".

### 5. Zero-overhead hardware loops (DSP loop buffers, Blackfin ZOLB, hardware loop counters)

- **Mechanism:** Dedicated loop-start/end/counter registers let hardware re-dispatch a body without fetching, decoding, or branching loop-control instructions — removing the ~3–5 cycle per-iteration tax that dominates short loop bodies.
- **Evidence:** Documented across DSP families (Blackfin, DSP16000) and patented (US7272704B1); LCTES/academic studies of Zero-Overhead Loop Buffer exploitation show real cycle savings on small hot loops, and reduced code size [ACADEMIC, Uh & Whalley LCTES '99; Springer LNCS study]. On modern big OoO cores, branch predictors and loop-stream detectors already recapture most of this, so the visible gain shrinks [MEASURED, general µarch literature — indirect].
- **Single-core judgment:** Big relative win on small/in-order cores (where a 4-cycle loop overhead on a 10-cycle body is ~40%) and in embedded DSP work; small on big cores. Relevant as a co-design lesson: per-iteration *fixed overheads* are what ISA features can delete; that principle scales up to vectors and tiles.
- **Honest band:** 1.2–2x on tiny in-order-core loops; near-zero on large OoO cores with modern loop caches.
- **Source:** Wikipedia "Zero-overhead looping"; Uh & Whalley et al., LCTES '99 (cs.fsu.edu); US7272704B1 patent; Analog Devices DSP programming guides.

### 6. Bit-manipulation extensions (BMI2 PDEP/PEXT, popcnt, CLZ, Zbb/Zbs) — the instructive disappointment

- **Mechanism:** Single instructions for bit deposit/extract, population count, find-first-set — operations that cost software 10–30 instruction sequences (magic-bit multiplication tables, de Bruijn lookup, SWAR tricks).
- **Evidence:** In chess engines — the canonical PEXT use case, replacing magic-bitboard table lookups — PEXT move generation gives only ~2–3% over magic bitboards in Stockfish-style benchmarks, ~5% in perft(6) movegen, and less post-NNUE [MEASURED, backscattering.de/magics2.pdf (Clausthal); TalkChess; josherv.in]. Why so small: the table lookups it replaced were L1-resident and pipelined; the instruction removes instructions but not the load-store pressure that actually bound the code.
- **Single-core judgment:** Include as a negative control. It shows the boundary condition of the whole angle: a fused instruction yields 5–100x only when it removes the *binding* resource (cache misses, issue slots, dependency chains). When it removes instructions that weren't the bottleneck, you get 2%. Any proposal in this space should be judged by "what resource does this delete?" not "how many ops does it fuse?"
- **Honest band:** 1.02–1.05x in its flagship application.
- **Source:** magics2.pdf (TU Clausthal magic bitboard study); TalkChess threads; josherv.in chess engineering notes.

### 7. VLIW / compiler-exposed parallelism (Itanium, DSP VLIW) — the cautionary half of co-design

- **Mechanism:** Move scheduling from hardware to compiler: bundles of statically-parallel operations, predication, and speculative loads so hardware stays simple. In principle frees transistor budget for more functional units per core.
- **Evidence:** Itanium failed commercially largely because static scheduling couldn't cope with unpredictable branches, cache latency, and evolving implementations — and VLIW code is not binary-compatible across implementations, so each silicon generation invalidated the compiler's work [ACADEMIC/well-documented history, course materials + retrospective analyses]. The counterpoint: VLIW/EPIC *did* win in narrow, statically-analyzable domains — DSPs (TI C6x), and its ideas persist in every DSP core shipped today [MEASURED, production DSPs].
- **Single-core judgment:** Not a mechanism that delivers 5x, but the boundary that explains where co-design works: compile-time-predictable workloads (signal processing) yes; general-purpose code no. Any modern "compiler-exposed" proposal (e.g., exposed-latency designs, the Mill's belt [SPECULATIVE — never shipped, unmeasured]) must answer the Itanium objection first.
- **Honest band:** 1–2x general-purpose (and it didn't ship competitively); 2–5x historically in DSP niches vs contemporaries.
- **Source:** IA-64 retrospective course notes (UC Davis, CUHK lecture materials); comp.arch discussions; TI C6x documentation.

### 8. Hardware transactional memory / lock elision (TSX) — single-threaded relevance test

- **Mechanism:** Speculatively execute a critical section as an atomic transaction; hardware elides the lock, so uncontended synchronization becomes nearly free, and (on one core) spin/atomic sequences inside a transaction avoid their serialization cost.
- **Evidence:** ~1.41x average over lock/atomics-based HPC implementations [MEASURED, Yoo, Hughes et al., SC '13 (pages.cs.wisc.edu/~rajwar/papers/SC13_TSX.pdf)]; up to 4–5x transactions/sec in favorable database-like microbenchmarks [MEASURED, Intel HPCA TSX paper], with heavy dependence on abort rates. Intel disabled TSX on several parts due to correctness/verification issues — a shipped feature that had to retreat.
- **Single-core judgment:** Weak fit for the question. Its wins come from *inter-core* coordination; for a single core running a single thread the mechanism adds little. Listed because it's the most common "exotic ISA feature" answer, and the data says it doesn't belong in a single-core 5–100x story.
- **Honest band:** 1–1.5x in HPC, multi-threaded contexts; ~1x single-threaded.
- **Source:** SC '13 TSX performance evaluation (Rajwar et al.); Intel TSX HPCA paper; Wikipedia TSX (disablement history).

## TOP-3

1. **Fused domain-specific composite instructions (AES-NI / SHA-NI / CLMUL class).** The only shipped mechanism with a *proven, reproducible 5–10x* single-core record on real workloads, validated in production (OpenSSL, kernels, every TLS stack). The transferable principle: find the hot loop whose binding resource is "too many instructions for one arithmetic transformation" and turn the whole transformation into one instruction. Its limit is generality, which the next mechanism generalizes.
2. **Matrix/tile register extensions (AMX, Apple AMX, Arm SME).** The generalization of #1 to the dominant modern kernel (dense matmul): 8–14x measured single-core over prior-best SIMD. It is the current frontier of "workload math becomes one instruction," and SME's streaming-mode tiles suggest the model still has headroom [MEASURED for AMX; SME headroom SPECULATIVE].
3. **Wide predicated, vector-length-agnostic vector ISAs (AVX-512 masking, SVE, RVV).** The general-purpose 2–8x (up to 16x) workhorse, with predication/masking and length-agnostic encoding as the co-design features that make the speedup survive irregular code and future hardware. The evidence also carries the key caveat: gather/scatter frequently fails to deliver (3–8x slower than linear), so the ISA only pays when the *algorithm* is restructured around it — genuine hardware/software co-design, not a drop-in instruction.

**Cross-cutting conclusion for the study:** across all nine searches, the mechanisms that hit 5x+ share one property — they delete the workload's *binding resource* (cache-miss-bound table lookups, issue-bandwidth-bound inner math, per-iteration control overhead), not merely add faster functional units. Mechanisms that fuse non-binding work (PEXT) or shift scheduling to compilers for unpredictable code (Itanium) measure in the 1–5% or failure range. Any 100x claim should therefore be scrutinized: nothing found here exceeds ~14x on a single core; 100x figures in this space historically come from algorithmic change, not ISA features.
