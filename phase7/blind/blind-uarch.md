# Blind Scout Report: CPU Microarchitecture — Where Modern OoO Cores Leave Performance on the Table

**Scout:** blind-uarch
**Angle:** CPU microarchitecture — headroom left in modern out-of-order cores, per published analyses and academic proposals
**Date of investigation:** 2026 (session time)

---

## Angle

Single-core performance on real workloads is dominated by four structural walls in every shipped out-of-order (OoO) core: (1) the instruction-window / ROB scaling wall, (2) the branch-misprediction wall, (3) the memory-latency wall (data + instruction), and (4) the data-dependence wall (true serial chains, load-hit-store). This report surveys published mechanisms that attack each wall, judges how much single-core speedup each realistically buys, and is explicit that **no single microarchitectural mechanism credibly delivers 5–100x on real workloads** — the honest ceiling from stacking the best published techniques is roughly 1.5–3x, with the remainder of any 5–100x claim having to come from outside microarchitecture (algorithms, data layout, or problem redefinition).

## Method

- **Web searches performed: 8 successful** (plus 3 rate-limited retries that produced no content and were discarded).
- Search coverage: OoO window-size diminishing returns and bottleneck analysis; branch prediction beyond TAGE/perceptron (Bullseye, BranchNet); decoupled front-end / FDIP / runahead; value prediction (VTAGE, EVES); runahead execution & Continual Flow Pipelines; wide-core design practice (Apple M1 Firestorm as the production extreme); AI/RL-guided design-space exploration; memory dependence prediction and store-to-load forwarding; thread-level speculation; prefetching state of the art (Pythia vs Bingo vs SPP+PPF); scalable instruction windows (CPR).
- Citation chains chased: primary sources preferred (HPCA/ASPLOS/MICRO/ISCA papers on authors' pages, arXiv preprints, gem5 repositories). Sources are listed per mechanism.
- Labels used: [MEASURED] (measured on hardware or a detailed simulator with published numbers), [ACADEMIC] (proposed/evaluated in academic literature only, never shipped), [SPECULATIVE] (my judgment/inference), [THEOREM] (not used — no formal theorems surfaced on this angle).

---

## Mechanisms

### 1. Decoupling instruction-window size from cycle-critical structures (CPR, Continual Flow Pipelines, checkpointing)

- **Mechanism:** The ROB, wakeup/select logic, and monolithic scheduler are the cycle-time bottleneck that caps practical window size (~200–630 entries in production). Checkpoint Processing and Recovery (CPR) replaces the ROB with selective checkpoints and hierarchical store queues; Continual Flow Pipelines (CFP) extract long-latency ops ("late-binding") into a side pipeline so the scheduler stays small while the *effective* window grows. Runahead is the degenerate case: discard work past the stall, keep only the prefetch side-effects.
- **Evidence:** [ACADEMIC/MEASURED-sim] Mutlu et al., "Runahead Execution: An Alternative to Very Large Instruction Windows for Out-of-Order Processors" (HPCA 2003): ~23% IPC gain over baseline OoO with a small window, effectively mimicking a much larger window (https://users.ece.cmu.edu/~omutlu/pub/mutlu_hpca03.pdf). Srinivasan, Rajwar et al., "Continual Flow Pipelines" (ASPLOS 2004): exceeds both conventional OoO and runahead, keeps cycle-critical structures small (https://pages.cs.wisc.edu/~rajwar/papers/asplos04.pdf). Akkary et al., "Checkpoint Processing and Recovery" (MICRO 2003): 2048-entry windows at high clock (https://microarch.org/micro36/html/pdf/akkary-CheckpointProcessing.pdf). None of these shipped in a production high-end core.
- **Single-core judgment:** The production extreme (Apple M1 Firestorm: 8-wide decode, ~630-entry ROB) shows the industry answer was "build the big structures anyway" at high area/power cost [MEASURED, widely reported: e.g., https://ark.marianposaceanu.com/apple-silicon-single-thread-performance]. The academic answer — decouple — was never productized, which is the clearest signal of *unharvested* headroom on this axis. Realistic gain: 1.2–1.5x on memory-intensive phases, less on compute-bound code.
- **Honest band:** 1.1–1.5x realistic; ~1.5x ceiling on memory-bound workloads; nowhere near 5x alone.
- **Sources:** HPCA'03 runahead paper; ASPLOS'04 CFP; MICRO'03 CPR; IEEE Micro'03 CPR (https://pages.cs.wisc.edu/~rajwar/papers/cpr_ieeemicro03.pdf).

### 2. Fetch-directed instruction prefetching / decoupled front-end (FDIP)

- **Mechanism:** Split the front-end: a prediction-only engine runs ahead of fetch, generating fetch-target predictions and driving L1I prefetch, so instruction-cache misses and BTB misses stop stalling decode.
- **Evidence:** [MEASURED-sim] Original FDP is MICRO'99; modern re-evaluation "Exposing Shadow Branches" (arXiv:2408.12592) shows FDIP matters for modern wide cores and the gem5 decoupled front-end was merged into mainline gem5 in 2025 (v25.1) after years as the gem5-fdp fork (https://github.com/dhschall/gem5-fdp). Apple's big cores are widely reported to use FDIP-like decoupled front-ends [MEASURED-by-inference, secondary sources]. Known integration issues exist (gem5 issue #2808: IPC degradation with FDP enabled in some configs) — so the benefit is front-end-bound workloads only.
- **Single-core judgment:** Large gains only where the front-end is the bottleneck (large server binaries, JITted/interpreter code). Spec: it is already in the best production cores, so remaining headroom from FDIP *per se* is small; the frontier is extending prediction ahead of the BTB (e.g., the CPython work in Mechanism 4).
- **Honest band:** 1.0–1.15x on already-FDIP cores; up to ~1.3x if a core lacks it.
- **Sources:** arXiv:2408.12592; gem5-fdp repo; gem5 issue #2808.

### 3. Value prediction / load-value prediction (VTAGE, EVES) — predicted but never shipped

- **Mechanism:** Predict the *values* that loads and computations produce and speculatively consume them, breaking true data-dependence chains that no amount of window or prefetching can break.
- **Evidence:** [ACADEMIC] Seznec, "Exploring value prediction with the EVES predictor": +25–37% IPC over a 3.2-IPC baseline with 48-entry structures (https://microarch.org/cvp1/papers/Seznec.pdf). Perais & Seznec, "Practical Data Value Speculation for Future High-End Processors" (HPCA 2014): VTAGE+stride up to ~65% speedup on aggressive pipelines, highly dependent on recovery mechanism (https://inria.hal.science/hal-00904743/document). "Architecting Value Prediction around In-Order Execution" (2024/25): +38% geomean, in-order IPC approaching OoO (https://hal.science/hal-05032246v1/document). No production high-end CPU has shipped value prediction [SPECULATIVE but strongly supported by absence in all published microarchitecture disclosures].
- **Single-core judgment:** This is the single largest *unharvested* academic result aimed directly at the dependence wall. The reasons it never shipped (verification cost, recovery complexity, power, security surface) are engineering, not impossibility. Value prediction is the one mechanism on this list that attacks dependencies the other mechanisms cannot touch.
- **Honest band:** 1.1–1.4x realistic on SPEC-like code at sane cost; up to 1.65x in aggressive published configurations; highly workload-dependent; near-zero on pointer-chasing code with unpredictable values.
- **Sources:** EVES (CVP-1); HPCA'14 value speculation; HAL-05032246.

### 4. Pushing branch prediction past TAGE-SC-L, especially indirect branches in real software

- **Evidence:** [ACADEMIC/MEASURED-sim] (a) "Taming Wild Branches: Overcoming Hard-to-Predict Branches using the Bullseye Predictor" (CBP 2025, arXiv:2506.06773): a small set of hard-to-predict branches dominates residual MPKI; adding per-branch perceptrons to TAGE-SC-L targets them (https://arxiv.org/html/2506.06773v1). (b) BranchNet (MICRO 2020): offline CNNs predict hard branches that online predictors cannot (https://microarch.org/micro53/papers/738300a118.pdf — note: link found in search results is the MICRO'24 proceedings path; the paper is MICRO 2020). (c) "Improving Indirect Branch Prediction in Interpreters via Hardware/Software Co-Design" (arXiv:2609.34263): CPython server workloads show 15.2–25.5× the indirect-branch MPKI of SPEC INT; a hardware lookahead engine cutting indirect MPKI 73.7% yields 3.2% harmonic-mean IPC, up to 7.8% on some workloads. (d) Security mitigations (Retpoline) deliberately defeat indirect prediction, costing 5–30% throughput on indirect-call-heavy code [MEASURED, per the cited analyses].
- **Single-core judgment:** Conditional-branch prediction is near a practical plateau; the residual is concentrated in (i) hard-to-predict branches needing offline/learned models and (ii) indirect branches in interpreter/JIT/virtual-call-heavy real software — exactly the workloads SPEC understates. Removing retpoline-style penalties on indirect calls is a 5–30% swing on affected server code [MEASURED, workload-specific].
- **Honest band:** 1.03–1.1x typical on SPEC-like code; up to 1.3x+ on indirect-heavy real software if mitigation penalties are lifted and H2P branches are covered.
- **Sources:** arXiv:2506.06773; arXiv:2609.34263; BranchNet (UT Austin TR-HPS-2019-002, https://hps.ece.utexas.edu/pub/TR-HPS-2019-002.pdf); TAGE-SC-L (ACM TOCS, https://dl.acm.org/doi/pdf/10.1145/3226098).

### 5. Memory-dependence prediction and the load-hit-store wall

- **Mechanism:** Loads speculatively execute before prior stores resolve; predictors (Store Sets) decide when it is safe. The residual cost is true store-to-load forwarding latency and conservatively stalled ambiguous loads.
- **Evidence:** [MEASURED-sim] Chrysos & Emer, "Memory Dependence Prediction Using Store Sets" (ISCA 1998): near-perfect prediction performance vs oracle (https://acg.cis.upenn.edu/milom/cis501-Fall10/papers/store-sets.pdf). Mutlu et al., "Criticality-Based Optimizations for Efficient Load Processing" (HPCA 2009): prioritizing critical-path loads yields measurable gains (https://www.cs.cornell.edu/~bracy/resources/pubs/hpca2009-lcp.pdf). Production cores already implement aggressive forms of this (store-to-load forwarding at load-use in ~4–5 cycles vs ~14+ on a false dependency in some x86 designs [MEASURED by microbenchmark literature; exact cycle counts vary by microarch]).
- **Single-core judgment:** Most of the theoretical gain here is already harvested in production; remaining headroom is criticality-aware scheduling and reducing store-to-load-forward latency, worth single-digit percentages.
- **Honest band:** 1.0–1.1x remaining.
- **Sources:** Store Sets paper; HPCA'09 criticality paper; JILP 2000 load-speculation survey (https://cseweb.ucsd.edu/~calder/papers/JILP-00-LoadSpec.pdf).

### 6. Hardware prefetching: RL-based and beyond — real but shrinking headroom

- **Mechanism:** Predict future cache lines; the frontier moved from stride/streams to offset-based learning (SPP+PPF, Bingo) to reinforcement-learning controllers (Pythia) that trade accuracy against bandwidth in real time.
- **Evidence:** [MEASURED-sim] Bera et al., "Pythia" (MICRO 2021): +20.2% over Bingo and +9.5% over SPP+PPF in the most bandwidth-constrained config, with remaining gaps acknowledged on highly regular and on bandwidth-saturated workloads (https://people.inf.ethz.ch/omutlu/pub/Pythia-customizable-hardware-prefetcher-using-reinforcement-learning_micro21.pdf). The same group's "homogeneous" bottom line across the literature: each prefetcher generation buys ~5–15% on memory-bound subsets, a shrinking fraction of the suite [ACADEMIC synthesis].
- **Single-core judgment:** Prefetching is the most actively harvested mechanism on this list; every modern core ships multi-level prefetchers. The residual gap is in irregular/pointer-chasing access patterns, which is also where prefetch accuracy is worst — a genuine but hard frontier. Cross-cutting note: prefetching gains do not stack linearly with Mechanism 1 (both attack the same memory-latency wall).
- **Honest band:** 1.05–1.2x over the current SOTA on memory-bound workloads; ~0 on compute-bound.
- **Sources:** Pythia (MICRO'21); SPP+PPF and Bingo papers (as cited within Pythia's evaluation).

### 7. AI/RL-driven microarchitecture design-space exploration ("Computer Architecture's AlphaZero moment")

- **Mechanism:** Automated search (RL, evolution, LLM agents) over microarchitectural design spaces finds non-intuitive designs humans miss, and compounds gains across prefetchers, branch predictors, and cache replacement simultaneously.
- **Evidence:** [ACADEMIC] "Computer Architecture's AlphaZero Moment: Automated Discovery" (arXiv:2604.03312): an evolved prefetcher exceeds MLOP/SPP+PPF by up to 6.7% (L1D) / 2.6% (L2); an evolved branch predictor retains 97.62% of TAGE-SC-L's geomean IPC at 10.6% of its area; cache replacement beats Mockingjay by up to 1.7%. "Agentic Architect" (arXiv:2604.25083) extends this with LLM-agent search. [SPECULATIVE] These are per-component gains, not whole-core gains; the compounding effect across components is plausible but unmeasured at whole-core scale in these papers.
- **Single-core judgment:** Not a mechanism per se, but the most credible *accelerator* for squeezing the remaining single-digit percentages out of every other mechanism on this list — and, per the 97.6%-at-10%-area result, for freeing area/power that can be spent on Mechanisms 1 and 3. That area-reallocation path is the indirect route by which AI-DSE could contribute a multiplier rather than an increment.
- **Honest band:** Indirect: 1.0–1.3x via reallocation; direct per-component: 2–7%.
- **Sources:** arXiv:2604.03312; arXiv:2604.25083; SIGARCH blog "The Architect's Role in the Era of Agentic Co-Design" (https://www.sigarch.org/architecture-systems-are-changing-the-architects-role-in-the-era-of-agentic-co-design/).

### 8. Thread-level speculation as single-thread latency tolerance (on-chip helper threads)

- **Mechanism:** Use adjacent cores/threads as speculative successors of the single logical thread, speculating past hard-to-predict branches and long-latency dependent loads; violations roll back. Effectively converts thread-level parallelism into single-thread latency tolerance.
- **Evidence:** [MEASURED-sim] Steffan et al. (ISCA 2000) and Stanford PPoPP'03 work: ~1.5–2.1x on parallelizable regions, up to ~2.8x combined with ILP, but overall-program speedups of only 8–46% due to sequential bottlenecks and speculation overhead (https://www.cs.cmu.edu/~steffan/items/isca00/, https://arsenalfc.stanford.edu/kunle/publications/hydra_PPoPP03.pdf). Practical heuristics reach 80–95% of the oracle bound [ACADEMIC].
- **Single-core judgment:** If "one CPU core" is interpreted strictly (one thread of control, any hardware underneath), TLS is the only mechanism in the literature with a demonstrated >2x ceiling. It has never shipped in a general-purpose product because the common case wastes energy and the programming-model benefit overlaps with just writing parallel code [SPECULATIVE, from absence + the cited analyses].
- **Honest band:** 1.1–2.8x on the right workloads; median real-workload gain much lower (~1.1–1.5x).
- **Sources:** ISCA'00 Steffan; PPoPP'03 Hamid/Palachandran (Stanford); ISCA'09 dynamic tuning paper (https://www-users.cse.umn.edu/~zhai/publications/isca09.pdf).

---

## Top-3

1. **Value prediction / load-value prediction (Mechanism 3).** The largest published, repeatedly-replicated single-core speedup mechanism that has never shipped. It uniquely attacks the data-dependence wall, which every other mechanism works around rather than through. Conservative band 1.1–1.4x, up to ~1.65x published. If any *single* microarchitectural mechanism could be a step-change rather than an increment, this is the candidate — and its non-adoption is an engineering-risk decision, not a physics limit. [ACADEMIC]

2. **Decoupling window size from cycle-critical structures — CPR / CFP / runahead family (Mechanism 1).** The window-scaling wall is the defining constraint of every shipped OoO core; the academic literature has working, simulated answers that trade a modest IPC gain for keeping frequency high, and industry answered by brute-forcing 630+ entry ROBs instead. Unharvested headroom of 1.2–1.5x on memory-bound phases, and it composes with (rather than duplicates) prefetching on the instruction side. [ACADEMIC/MEASURED-sim]

3. **Attack the residual of branch prediction in *real* software, not SPEC (Mechanism 4).** The measured 15–25× indirect-branch MPKI gap between CPython-class workloads and SPEC INT, plus retpoline-style mitigation costs of 5–30% on indirect-heavy code, means the biggest *real-workload* branch-prediction win is not a better TAGE but (a) hardware/software co-design for indirect prediction in interpreters/JITs and (b) lifting security-mitigation penalties via hardware support (e.g., safe indirect-branch mechanisms). [MEASURED/ACADEMIC]

**Honest bottom line:** Stacking the best of the above credibly yields ~1.5–3x on favorable workloads and far less on median code. The 5–100x question is not answered inside microarchitecture; every credible path to that magnitude must change what is computed (algorithms, data representation, domain-specific execution), not merely how fast a generic OoO core chases the same instruction stream. Microarchitecture's remaining role is as a 1.5–3x multiplier on top of whatever the algorithm level delivers.

---

## Source index (primary where possible)

1. Mutlu et al., Runahead Execution, HPCA 2003 — https://users.ece.cmu.edu/~omutlu/pub/mutlu_hpca03.pdf
2. Srinivasan, Rajwar et al., Continual Flow Pipelines, ASPLOS 2004 — https://pages.cs.wisc.edu/~rajwar/papers/asplos04.pdf
3. Akkary et al., Checkpoint Processing and Recovery, MICRO 2003 — https://microarch.org/micro36/html/pdf/akkary-CheckpointProcessing.pdf
4. Seznec, EVES value prediction, CVP-1 — https://microarch.org/cvp1/papers/Seznec.pdf
5. Perais & Seznec, Practical Data Value Speculation, HPCA 2014 — https://inria.hal.science/hal-00904743/document
6. Architecting Value Prediction around In-Order Execution — https://hal.science/hal-05032246v1/document
7. Behrendt et al., Bullseye Predictor, CBP 2025 — https://arxiv.org/html/2506.06773v1
8. Improving Indirect Branch Prediction in Interpreters — https://arxiv.org/abs/2609.34263
9. BranchNet, MICRO 2020 — https://hps.ece.utexas.edu/pub/TR-HPS-2019-002.pdf
10. Seznec, An Alternative TAGE-like Conditional Branch Predictor (TAGE-SC-L), ACM TOCS — https://dl.acm.org/doi/pdf/10.1145/3226098
11. Chrysos & Emer, Store Sets, ISCA 1998 — https://acg.cis.upenn.edu/milom/cis501-Fall10/papers/store-sets.pdf
12. Mutlu et al., Criticality-Based Optimizations for Load Processing, HPCA 2009 — https://www.cs.cornell.edu/~bracy/resources/pubs/hpca2009-lcp.pdf
13. Bera et al., Pythia, MICRO 2021 — https://people.inf.ethz.ch/omutlu/pub/Pythia-customizable-hardware-prefetcher-using-reinforcement-learning_micro21.pdf
14. Computer Architecture's AlphaZero Moment — https://arxiv.org/pdf/2604.03312
15. Agentic Architect — https://arxiv.org/html/2604.25083
16. Steffan et al., Scalable Thread-Level Speculation, ISCA 2000 — https://www.cs.cmu.edu/~steffan/items/isca00/
17. Using TLS to Simplify Manual Parallelization, PPoPP 2003 — https://arsenalfc.stanford.edu/kunle/publications/hydra_PPoPP03.pdf
18. Exposing Shadow Branches / gem5 FDIP — https://arxiv.org/html/2408.12592 ; https://github.com/dhschall/gem5-fdp
19. McFarlin & Zilles, Discerning the Dominant OoO Performance Advantage, ASPLOS 2013 — https://zilles.cs.illinois.edu/papers/mcfarlin_asplos_2013.pdf
20. Performance bottlenecks detection through microarchitectural sensitivity — https://arxiv.org/html/2402.15773v1
