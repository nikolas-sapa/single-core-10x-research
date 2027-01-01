# P7-auto3 — SyGuS-derived optimization, algorithm-substitution synthesis (shuffles / permuters / hash functions), and the MLGO learned-cost-model lineage: measured single-core wins with search-cost accounting

**Worker:** P7-auto3 (Phase 7, wave 2, frontier: automated discovery, worker 3 of 6)
**Date:** 2027-01-01
**Assigned question:** SyGuS/program-synthesis-derived optimizations; DNA/algorithm-substitution synthesis (synthesizing SIMD shuffles, permuters, hash functions); neural/learned cost models in LLVM (MLGO lineage) — measured single-core wins on real kernels, with search cost accounting.

**Method:** 15 web searches (2 HTTP-429 events, 45–50 s backoffs per protocol); primary sources read at abstract + verified-summary level (CGO'25 paper page + tech-report PDF, OOPSLA'24 PDFs, arXiv abstracts, Google Research blog). Nothing measured on our silicon; every number below carries its source grade; nothing invented.

---

## Deconfliction header (read first)

**Already covered at mechanism level — NOT re-logged here** (cross-referenced only):
- d11-auto1: AlphaDev (D11-1/2), AlphaEvolve (D11-3), Presage, FunSearch, KernelEvolve/CUDA-L2/MaxCode.
- d11-auto2: classical search ceilings (SPIRAL/FFTW/OSKI/Orio/Ansor, STOKE 1.6×, Souper ~2%, the 1.05–1.23× heuristic-space cap with the 12% oracle bound, D11B-8's Souper 5–25× compile cost, D11B-9's stochastic-RA boundary).
- d11-auto5 / wave 5: pulse-superopt, Trivet, Alive2 38.2% gap, LPO/Lampo, EPSO, Chompy, LLM-Vectorizer; **the catalogued Hydra (amortization entry) and Minotaur (name only) references**; Souper archived 2025-10-30.
- P7-auto1 (worker 1): the 2024–26 LLM line, KernelBench-Verified sign-flip, SuperCoder/ODeSSy/UJOpt evidence-updates.
- P7-auto2 (worker 2): superopt/eqsat/autotuning toolchains, Cranelift self-audit, WarmTuner budget anatomy, KernelShift, EggMind, POPL'26 eqsat analysis.
- P7-comp2 (compilers frontier, discovered by grep): **LOOPer already logged there** — learned deep-cost-model polyhedral autoscheduler, geomean 1.84× over Tiramisu / 1.42× over Pluto, PolyBench, single-threaded. Dropped from this report as a duplicate; the learned-cost-model entry below covers the *LLVM-native* lineage only.

**Genuinely uncovered subtopics found by grep** (zero or name-only hits across phase4/5/6 DBs and phase7 reports): SyGuS as a framework and its competition/solver results; Minotaur's measured numbers and search cost; Hydra's measured coverage metric; hash-function synthesis (CGO'25); the SIMD permutation/shuffle synthesis lineage; Vemal; MLGO's production runtime numbers. These are the entries. **"DNA" could not be resolved** (see Dropped).

---

## S1 — SyGuS proper: the framework's measured wins are in *solver capability*, not kernel runtime — the whole measured payoff arrived via its descendants

- **Mechanism:** SyGuS (syntax-guided synthesis, Alur et al.) fixes a grammar + specification and lets an SMT-backed solver search for programs; the annual SyGuS-Comp standardized the workload. Its optimization-relevant heritage: the **bit-vector category** (equivalent instruction-sequence synthesis — the same problem Souper/Minotaur later productized) and a **compiler-optimizations category**.
- **Measured (solver metrics, not runtime):** EUSOLVER solved **742/745 bit-vector benchmarks** at SyGuS-Comp 2016 (787/858 overall); Euphony won the compiler-optimizations and bit-vector categories at SyGuS-Comp 2017, most benchmarks in **<7 s**; a later metagrammar study (gradient descent over grammars) solved **26% more** of 1,699 bit-vector benchmarks within a **300 s/benchmark timeout**. [ACADEMIC, peer-reviewed competition reports]
- **Novelty:** zero `sygus` hits anywhere in the campaign DBs — the lineage root was never logged.
- **Evidence class:** [ACADEMIC].
- **Single-core judgment:** fully in-scope as *search-cost data*: SyGuS established that SMT-guided synthesis reliably searches instruction-sequence space at seconds-per-benchmark scale — the cost point every descendant (Souper's SMT-hours, Minotaur's minutes) trades against. Direct measured **kernel-runtime** wins from SyGuS proper: none found.
- **Honest band:** **0× direct** on kernel runtime; capability datapoint only. The framework's value is indirect — it is the formal substrate of D11B/D11E's catalogued wins.
- **Cheapest falsifier:** none needed (boundary/lineage entry; the descendants' falsifiers below cover it).

## S2 — Evidence-update (amends the catalogued Minotaur): the one synthesis system with soundness-by-construction on SIMD code measures 1.5–7.3% average over -O3, minutes-class search cost

- **Mechanism:** Minotaur (OOPSLA 2024) synthesizes SIMD-containing instruction sequences on x86 from pre-superpositioned LLVM IR, with correctness by construction of the synthesis semantics and **LLVM-MCA as the cost model**; enumerates partially symbolic candidates, one **60-second Z3 timeout per solver query** — search cost is minutes-class per target instruction sequence (aggregate per-function synthesis time not published in accessible sources; flagged below).
- **Measured:** **average 7.3% (max 13%)** on GMP's benchmark suite; **average 1.5% (max 4.5%, 638.imagick)** on SPEC CPU 2017 — i.e., on real kernels over clang -O3. [MEASURED, author-reported, peer-reviewed OOPSLA'24]
- **Novelty vs DB:** the DB carries Minotaur as a name (D11E-4's "3 of 25 missed optimizations" find-rate, D11E-8's niche placement, D11B-8's falsifier stub) with **no measured magnitude and no search-cost figure**. Both banked here.
- **Evidence class:** [MEASURED, author-reported].
- **Single-core judgment:** fully (SIMD-width vector code, single thread).
- **Honest band:** **1.015–1.073× average, ≤1.13× max over -O3** on SIMD-rich C code (GMP/SPEC shapes); consistent with the D11B-6 fragment band — this is the *upper half* of the heuristic band with the verification cost pre-paid (soundness by construction instead of Alive2 post-hoc).
- **Cheapest falsifier (1 day, already staged by D11E-8, now with a number to beat):** run Minotaur's artifact over the campaign's contiguous-layout SIMD arm; preregistered ≤1.05× (our arm already exploits the shuffle structure it targets); >1.13× upgrades the fragment band.

## S3 — Evidence-update (amends the catalogued Hydra): synthesis *generalizes* 75% of LLVM's own backlog of missed peephole optimizations — production value is upstream patches, not end-to-end speedup

- **Mechanism:** Hydra (OOPSLA 2024) takes missed-optimization counterexamples, uses program synthesis + Alive2 verification to derive **generalized, formally verified peephole rules emit as LLVM C++**; the fleet-wide amortization pattern the DB already logged (certificate paid once, replayed everywhere — same pattern as pulse-superopt's ProofCache and EPSO's 795 offline-mined rules).
- **Measured:** **generalizes 75% of the ungeneralized missed peephole optimizations LLVM developers posted to the LLVM issue tracker**; no end-to-end runtime delta published. [MEASURED, coverage metric, author-reported, peer-reviewed OOPSLA'24]
- **Novelty vs DB:** DB had the amortization mechanism without the number; also without the key implication: the *unit of production value* for the synthesis line is a verified rule merged upstream, worth ~its share of the ≤2% Souper-class band (D11B-8), not a standalone ×.
- **Evidence class:** [MEASURED, author-reported].
- **Single-core judgment:** fully (peephole layer is core-agnostic).
- **Honest band:** 0× direct end-to-end banked; rule-coverage 75%. Feeds the fragment band, never exceeds it.
- **Cheapest falsifier:** none beyond the staged Souper/Hydra battery (P7-auto2's F-B covers the band).

## S4 — Hash-function synthesis (CGO 2025): the automated-discovery lane that lands exactly on the campaign's Law-3 work-deletion mechanism — measured ~50× hash-only, 2–11% end-to-end

- **Mechanism:** "Automatic Synthesis of Specialized Hash Functions" (Hoffmann et al., CGO 2025, Google Research + PUC-RS): given the key format and distribution, synthesize a hash function emitting optimized C++ for x86/ARM — the automated analog of the campaign's C2 perfect-hash substitution, working at the *hash-layer* instead of the *probe-structure* layer.
- **Measured:** hashing-only speedups of **up to ~50×** vs general-purpose hash functions (C++ STL / Google Abseil) depending on key format and distribution; **end-to-end benchmark speedups 2%–11%**. [MEASURED, author-reported, peer-reviewed CGO'25]
- **Novelty:** zero hits (`hash` in DBs covers only hand-designed functions: D7D-5 rapidhash, C2's perfect hash). First synthesis-produced hash entry.
- **Evidence class:** [MEASURED, author-reported].
- **Single-core judgment:** fully (hashing is single-core bound work).
- **Honest band and the C2 comparison:** the 50× is the same kernel-vs-full-program artifact the campaign prices everywhere: the *end-to-end* honest band is **1.02–1.11×**. C2 measured a **4.58× marginal** for hand-built perfect-hash probe deletion on the same mechanism class (Law-3) — i.e., on this lane the *algorithmic* hand substitution beats the *synthesized* substitution by ~a factor of several end-to-end, and synthesis automates only the weakest part of the substitution (the mixing function, not the probe structure). Mechanism-class confirmation that the hash layer is rich; magnitude-class confirmation that automation of it is currently shallow.
- **Cheapest falsifier (1 day):** in the E2f probe harness, swap in a synthesized specialized hash (artifact or CGO recipe) vs `absl::Hash` at load 0.7, paired Welch n≥5, sink-verified. Prediction: ≤1.05× end-to-end on our clean-key workload (their 11% upper tail comes from adversarial key distributions we don't have); a >1.2× result would upgrade synthesis to a serious C2-adjacent lever.

## S5 — The SIMD shuffle/permutation synthesis lineage: the oldest measured synthesis-for-performance wins, all domain-captive on permutation-heavy kernels

- **Mechanism:** synthesize minimal instruction sequences for data movement — decomposing arbitrary permutations into the target's shuffle/permutation instructions. This is SPIRAL's expression-optimization thesis instantiated at the instruction level (SPIRAL the system is catalogued; the permutation-synthesis numbers are not).
- **Measured (single-core SIMD unless flagged):**
  - Franchetti & Püschel, "Generating SIMD Vectorized Permutations" (CC'08): minimal-shuffle solutions for three permutation classes; **up to 3.7× on FFT interleaving strides up to 8**. [ACADEMIC, peer-reviewed]
  - "Generation of permutations for SIMD processors" (LCTES'05): compiler decomposition scaling with SIMD width, **up to 35% on important kernels**. [ACADEMIC, peer-reviewed]
  - "Optimizing data permutations for SIMD devices": eliminates **up to 77% of permutation instructions**, **average 48% (VMX) / 68% (SSE2)** performance improvement. [ACADEMIC, author-reported]
  - Boundary (GPU, out of single-core scope, recorded to prevent later mis-banking): Swizzle Inventor (ASPLOS'19) data-movement synthesis, **1.5–45×** on GPU kernels; Hexcute (CGO'26) automated layout synthesis for GPU programs; TANGRAM (MICRO'16) kernel synthesis.
- **Novelty:** the three CPU numbers are absent from all DBs (SPIRAL logged as a system, never with its permutation-synthesis magnitudes).
- **Evidence class:** [ACADEMIC].
- **Single-core judgment:** the VMX/SSE2 results are single-core SIMD — in scope; the GPU entries are boundary (D11-6 convention).
- **Honest band:** **1.35–3.7× on permutation-dominated kernel segments** (FFT/tensor kernels of the 2005–08 era); **~1.0× on permutation-sparse code** — our post-layout SIMD arms (layout-unlocks-SIMD 5.46× composition) already paid the shuffle bill by hand, and the campaign's kernels are permutation-sparse. The mechanism that made this lane historic — nobody can write optimal shuffles by hand — is the same mechanism that limits it here: it only pays where shuffles dominate.
- **Cheapest falsifier (2 days):** inventory the shuffle/permutation instructions in the campaign's contiguous-SIMD arm via `llvm-mca`/`-mllvm -debug-only=...` vs a synthesized-minimal permutation count (CGO'08-style lower bound); prediction: ≤5% reducible shuffle cost on our kernels; >20% would open a synthesis pass lane on the T3 pipeline.

## S6 — Learned cost models in LLVM (MLGO lineage): production numbers confirm the polish band, and the one measured learned-vectorizer datapoint is 1.015× — while the same technique leaves LLVM for the polyhedral space and reaches 1.42× (vs polyhedral baselines only)

- **Mechanism:** replace compiler heuristics with offline-trained models that make *decisions inside existing passes* (inlining-for-size, regalloc priority advisor, vectorization profitability) under a supervised/RL framework (MLGO, in-production LLVM).
- **Measured:**
  - **MLGO production:** regalloc-for-performance policy **+0.3% to +1.5% QPS** across internal Google workloads; inlining-for-size **6.3% code-size reduction on Fuchsia C++ translation units**, up to **7% vs -Oz** (up to 20% in some cases) — size, not speed. [MEASURED, first-party Google Research blog + LLVM devmtg slides, production]
  - **Vemal** (imitation-learning auto-vectorization, NeurIPS 2019): **1.015× geomean runtime over LLVM's SLP vectorizer on NAS, single-core**, with 22.6% higher reduction in LLVM's own cost model — the learned model nearly saturates the cost model without converting it to runtime. [MEASURED, author-reported, single-core confirmed]
  - Already logged, not re-banked: MLGOPerf ≤2% (D11D-3), MLGO +1.5% (D11B-6/D11B-9), stochastic-RA boundary (D11B-9).
  - Cross-reference (other frontier, do not double-bank): **LOOPer** — the same learned-cost-model idea in the polyhedral space — measures **1.42× over Pluto / 1.84× over Tiramisu**, single-threaded (P7C2-4), i.e., learned cost models pay ~40× more when the search space is *schedules of transformations* than when it is *decisions inside one pass*.
- **Novelty:** MLGO's production runtime numbers (0.3–1.5% QPS) and Vemal's 1.015× are absent from all DBs (grep `MLGO|MLGOPerf|viper|vemal`: heuristic-band mentions only).
- **Evidence class:** [MEASURED, author-reported/first-party production].
- **Single-core judgment:** fully (regalloc/inlining/vectorization are single-thread decisions; Vemal's NAS numbers single-core).
- **Honest band:** **1.000–1.015× end-to-end for in-LLVM learned decisions** — the strongest measured confirmation yet of the polish-band law (five systems at 1.05–1.23× now extended downward to ~1.01× for production learned heuristics). Search-cost accounting: training is offline at Google scale (corpus generation + GPU-free inference at compile time — training cost never published in comparable units; disclosed, not priced).
- **Cheapest falsifier (½ day, already staged as D11B-9's):** MLGO regalloc advisor vs exhaustive heuristic variants on one campaign kernel under D8; confirm ≤1.05×.

## Dropped claims (disclosed, not banked)

1. **"DNA" — unresolved.** Three targeted searches ("DNA + algorithm substitution", "DNA + synthesis + hash/shuffle/kernel", "DNA: + compiler venues") surfaced no verifiable system with that acronym in the algorithm-substitution synthesis space; the only "DNA +" hits were protein-engineering (biological DNA shuffling) and an unrelated LLM-prompt paper. The frontier's "DNA/" prefix is treated as likely shorthand; the algorithm-substitution lane is covered by the systems actually found (S4's hash synthesis; the substitution-existence side already owned by X2/C2/C4, AlphaEvolve D11-3, ODeSSy E-2). Explicitly not invented around.
2. **Minotaur aggregate synthesis time per function** — not published in accessible sources; only the per-query 60-s Z3 timeout is banked.
3. **Hydra end-to-end runtime delta** — none published; coverage metric (75%) only.
4. **Hash-synthesis search cost** (synthesis time per function) — not retrievable at abstract/report level; the S4 band is runtime-only. Flagged, not estimated.
5. **Chlorophyll (ASPLOS'14 synthesis-aided SIMD compiler)** — superopt +15%, partitioning +5% on a low-power spatial target (GA144), out of single-core-x86 scope; synthesis-cost figures not verifiable at abstract level — recorded as boundary context only, not an entry.
6. **LOOPer** — covered by P7-comp2 (compilers frontier); cross-referenced in S6, not double-banked.
7. Any multiplication across entries — forbidden; not performed.

---

## Synthesis — the assigned question, answered

**Measured single-core wins on real kernels, with search cost:**

| System | Mechanism class | Measured single-core win | Search cost | Evidence |
|---|---|---|---|---|
| SyGuS solvers (2016–) | SMT grammar-guided synthesis | 0× direct (solver capability: 742/745 bitvector benchmarks, <7 s each) | seconds/benchmark | [ACADEMIC] S1 |
| Minotaur (OOPSLA'24) | synthesis + LLVM-MCA, sound by construction | **1.5% avg / 4.5% max SPEC; 7.3% avg / 13% max GMP over -O3** | minutes-class per target (60-s Z3 timeout/query) | [MEASURED] S2 |
| Hydra (OOPSLA'24) | synthesis + Alive2 rule generalization | 0× direct; **75% of LLVM's missed-peephole backlog generalized** | amortized fleet-wide | [MEASURED] S3 |
| Hash synthesis (CGO'25) | algorithm-substitution (hash layer) | **2–11% end-to-end; ~50× hash-only vs STL/Abseil** | unpublished (flagged) | [MEASURED] S4 |
| Permutation synthesis (CC'08/LCTES'05/SIMD-perm) | shuffle decomposition | **up to 3.7× FFT segments; 48–68% avg on permutation-heavy kernels; ~1.0× permutation-sparse** | offline, domain-captive | [ACADEMIC] S5 |
| MLGO (production LLVM) | learned inlining/regalloc decisions | **0.3–1.5% QPS; 6.3% size (Fuchsia)** | offline training at Google scale (unpriced, disclosed) | [MEASURED] S6 |
| Vemal (NeurIPS'19) | learned vectorization policy | **1.015× geomean vs SLP (NAS, single-core)** | offline training | [MEASURED] S6 |

**The pattern across every row:** synthesis and learned models measure best where they *substitute a primitive* (hash: ~50× primitive-level, 2–11% end-to-end; shuffles: 1.35–3.7× segment-level) and worst where they *tune decisions inside existing passes* (MLGO/Vemal: ≤1.5%). None of them changes the representation or the algorithm's work count — the campaign's two 10× lanes (X2-class representation, Law-3 work-deletion) — except S4, which touches the work-deletion lane at its shallowest layer and is beaten there by the hand algorithmic route by several times. Search costs range from seconds (SyGuS solvers) through minutes (Minotaur) to unpublished/offline-scale (hash synthesis, MLGO training) — no entry in this lane carries a search cost that is *large* in wall-clock terms relative to its win; the binding costs are verification (pre-paid by construction in Minotaur/Hydra) and training-corpus construction (never published in comparable units anywhere in the lane — a standing accounting gap this report prices as unpriceable from public sources).

---

## TOP-3 findings for the 10×-single-core question

1. **Hash-function synthesis is the only entry in this lane that lands on a campaign 10×-mechanism (Law-3 work-deletion), and it measures the lane's automation ceiling from below** (S4): ~50× on the primitive, 2–11% end-to-end, versus C2's hand-built 4.58× marginal on the same mechanism class. Automated synthesis currently automates the mixing function, not the probe-structure deletion where the multiplier lives. Cheapest falsifier (1 day): synthesized specialized hash vs `absl::Hash` in the E2f probe at load 0.7; preregistered ≤1.05× — a >1.2× result re-routes the C2 follow-up queue toward synthesis.
2. **Minotaur is the measured existence proof that synthesis can beat -O3 *with verification pre-paid* — at 1.5–7.3% average, exactly the fragment band's upper half** (S2): soundness by construction replaces Alive2 post-hoc verification, and the 60-s-per-query search cost is the cheapest measured in the whole superoptimization lineage. It defines what a T3-pipeline synthesis pass could realistically bank on pointer-sparse SIMD code: ~1.0–1.1×, never the representation change. Falsifier already staged (D11E-8), now with numbers to beat (≤1.05× predicted on our hand-SIMD arm).
3. **The learned-cost-model ledger closes the loop with a two-sided measured law** (S6 + P7C2-4 cross-ref): inside LLVM's passes, learned models measure 1.000–1.015× end-to-end (MLGO production 0.3–1.5% QPS, Vemal 1.015×) — the polish-band floor; the identical technique applied to the *schedule* search space (LOOPer, 1.42× over Pluto) pays ~40× more, and still lands at ~1.0× on the campaign's non-affine workloads. Learned cost models are schedule-space tools, not representation/algorithm tools — which is why the 10× in the automated-discovery division stays with measured-oracle search over representations (X2/C2/C4), where the only published cross-over (AlphaEvolve's 23% tiling, D11-3) came from search-with-measurement, not from any model in this report.
