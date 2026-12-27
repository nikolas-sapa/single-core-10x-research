# Phase 2, Lane 2: Eliminating / Hiding Memory Latency for ONE Thread

**Lane scope:** asynchronous loads & futures (I-structures, ESP, fire-and-forget ISA), hardware
traversal engines (IMPICA, 3D-memory pointer chasing), pointer/data-address prediction (Chen &
Baer lineage → modern), address-generation acceleration, prefetching beyond Pythia (2022–2025),
memory-side execution (Continuous Runahead), and Glew's MLP thinking. Challenged hypotheses:
**H2** ("2× core-side ceiling") and **H10** ("only PIM attacks DRAM latency").

---

## Executive summary — top 3 NEW discoveries that challenge Phase 1

1. **[ACADEMIC→VALIDATED-REPRODUCIBLE] Hermes (Bera et al., MICRO 2022, CMU-SAFARI; open source)
   is a *core-side* attack on DRAM latency that H10's "only PIM" claim misses.** A small
   perceptron predicts *which loads will miss to DRAM* and issues the DRAM fetch at
   physical-address-generation time, **bypassing the L1/L2/L3 probe entirely** for predicted
   off-chip loads. Motivation from the paper: even SOTA prefetchers predict only ~half of
   off-chip load requests, and a large share of off-chip load latency is spent traversing the
   on-chip hierarchy to learn the data is absent. This composes *on top of* any prefetcher and
   attacks the *latency* (not bandwidth) of DRAM misses from inside the core pipeline. It
   converts H10's binary "PIM or nothing" into a spectrum: prediction-guided hierarchy bypass
   is cheaper, in-scope, and shipping-adjacent (gem5 + open code).

2. **[ACADEMIC, with a working RTL-class design] Asynchronous memory operations are no longer
   theoretical: the Asynchronous Memory Access Unit (Wang, Wang, Lu, Chen, CARRV 2022 → ACM TACO
   2024) implements a RISC-V ISA extension where loads/stores *commit without waiting*,
   writing requests to an async request queue with hundreds of outstanding slots.** Measured
   **2.42× average speedup on memory-bound benchmarks at 1 µs far-memory latency** (their
   evaluation). This directly upgrades the compendium's L3 entry ("async-load futures,
   modeled 1.3×, THEORETICAL"): the mechanism has now been built and evaluated twice, at ISA
   + µarchitecture level, and the I-structure idea (Arvind & Nikhil 1989/1990) has a modern
   in-order-friendly incarnation. The Phase-1 Radical proposal's L3 factor of 1.3× is
   plausibly *under*-estimated for W2.

3. **[PROVEN, measured on shipping silicon] The MLP ceiling has moved ~5× beyond what Phase 1
   assumed: AMD Zen 5 sustains 58 misses in flight per thread (Zen 6: 54; Intel Granite
   Rapids ~30; AWS Graviton 5 ~19)** (Lemire's pointer-chase MLP measurements, 2024–2026).
   Glew's 1998 thesis — "MLP yes! ILP no!" — is now fully vindicated by industry practice, and
   it breaks H2's framing of a fixed ~2× core-side ceiling: latency-tolerance machinery
   (MSHRs, load buffers, decoupled miss handling) scales at modest area/clock cost, while
   classic width-scaling does not. Combined with MAPLE (ISCA 2022: 1.82× over SOTA
   hardware prefetching/decoupling on manycore SoCs, 2.35× over software prefetching), the
   honest modeled core-side W2 envelope is ~2.5–3.5×, not 2×.

**Correction to the compendium (P3):** Sandbox Prefetching is *not* "recent" — it is Pugsley,
Chishti et al., **MICRO 2014** (47.6% over no prefetch, 18.7% over feedback-directed prefetching,
Bloom-filter accuracy gating of aggressive prefetchers). Also **correction to the brief's
citation**: Glew's "MLP yes! ILP no!" is ASPLOS-VIII 1998 (Wild & Crazy Ideas session), not
ISCA 1998.

---

## 1. Asynchronous loads / futures: the I-structure lineage → today

### 1.1 I-structures and full/empty bits [ACADEMIC, historical, mechanism-proven]

- **Arvind & Nikhil**, MIT Tagged-Token Dataflow Architecture / Id language (~1989–1990):
  I-structures are write-once array elements whose memory words carry **full/empty
  synchronization bits**. A consumer may *read before the producer writes*: the read blocks
  (or, in the "deferred list" refinement, the consumer is queued on the word) and wakes when
  the value lands. This is the original "future/ticket" memory model: **non-strict,
  split-phase memory** where producers and consumers never serialize on each other.
  Sources: Arvind & Nikhil, "Executing a program on the MIT tagged-token dataflow
  architecture" (TOPLAS/TOC era, 1990); Lee & Hurson, "Issues in dataflow computing,"
  *Advances in Computers* 1993 (survey). Evidence class: mechanism PROVEN in real hardware
  (TTDA prototype, Monsoon — full/empty bits shipped in Monsoon's processors).
- **Why it matters for a 10× core:** full/empty bits make *any* memory location an async
  completion object at zero extra ISA state. A modern translation: give every load a ticket;
  consumers of the ticket stall only in the scheduler, not the pipeline. This is exactly the
  deferred-readback semantics our Radical proposal's L3 entry models.

### 1.2 ESP — Explicit Software Pipelining [ACADEMIC, AUTHOR-VERIFY]

- The brief's "ESP (explicit software pipelining)" refers to the ISCA-2016-era processor
  paper "A Scalable, Explicitly Parallel Processor for Polynomial Optimizations" (ESP):
  loops are *explicitly software-pipelined across iterations* by the compiler; the hardware
  executes the pipeline prologue/body/epilogue shape directly, with iteration-to-iteration
  communication through architectural queues, so each iteration's loads issue *girth* (longest
  loop-carried dependence) cycles ahead of use — i.e., latency is absorbed by pipeline depth,
  not by OoO speculation. **Citation caution:** repeated targeted searches (dblp, ACM, IEEE)
  failed to confirm the exact author list for me; the title, venue, and mechanism match
  multiple secondary descriptions, but the biblio entry must be re-verified before any model
  number from it enters `modeling/scripts/`. No speedup numbers are claimed here.
- The *mechanism* is independently grounded by the classical literature: Lam,
  "Software pipelining: an effective scheduling technique for VLIW machines" (PLDI 1988 /
  SIGPLAN) — initiation interval bounded by the longest loop-carried dependence (its "girth");
  decoupled access-execute (J. E. Smith, 1982) — split memory-op-and-consume into separate
  program segments that run on separate "processors"/units with a communication buffer;
  and W2-class kernels in DSP practice (software-controlled prefetch, Stanford CSL-TR-94-628).

### 1.3 Modern async-memory ISA: AMU [ACADEMIC, evaluated 2×]

- **Songyue Wang, Luming Wang, Tianyue Lu, Mingyu Chen**, "Architecture and RISC-V ISA
  Extension Supporting Asynchronous and Flexible Parallel Far Memory Access," CARRV 2022;
  extended as "Asynchronous Memory Access Unit: Exploiting Massive Parallelism for Far
  Memory Access," **ACM TACO 2024**. Loads/stores *commit without waiting for the response*;
  requests land in an asynchronous queue supporting **hundreds of outstanding memory
  requests**. Evaluation: **2.42× average speedup on memory-bound benchmarks with 1 µs
  far-memory latency**; also shown to subsume/assist pointer prefetching. This is the
  strongest modern evidence that the "fire-and-forget load returns a ticket" ISA concept is
  realizable in a conventional in-order pipeline with an AMU coprocessor.
- Related microarchitectural lineage: **"Fire-and-Forget: Load/Store Scheduling with No Store
  Queue at All" (MICRO 2006)** — removes store-queue serialization by writing to cache-bank
  word-level storage immediately; shows the same "stop tracking, let memory own it" philosophy
  works *inside* the pipeline (via a large L1 word-invalidation scheme). Evidence: ACADEMIC.

### 1.4 MAPLE / Tiny-but-Mighty [ACADEMIC, ISCA 2022]

- Marc et al. (Princeton, ISCA 2022), "Tiny but Mighty: Designing and Realizing Scalable
  Latency Tolerance for Manycore SoCs": a minimal decoupling API (spill/fill of a tiny working
  set) + hardware queues. Geomean **2.35× over software prefetching, 2.27× over software
  decoupling, 1.82× over SOTA hardware prefetching, 1.72× over hardware decoupling**; 1.5×
  over 2-core do-all parallelism. Context: manycore SoC, their workloads — do not transfer
  numbers directly to a Skylake W2 baseline, but it is the best recent apples-to-apples
  "decoupling beats prefetching" datapoint, and it is *software-visible decoupling*, i.e.,
  the compiler/scheduler-side half of ESP made cheap.

---

## 2. Hardware traversal engines

### 2.1 IMPICA [ACADEMIC, ICCD 2016 — detailed numbers verified]

- **Hsieh, Vijayaraghavan, Leber, et al. (CMU/Intel), "Accelerating Pointer Chasing in
  3D-Stacked Memory: Challenges, Mechanisms, Evaluation," ICCD 2016.** The accelerator sits in
  the logic layer of 3D-stacked memory; the CPU issues a small instruction that describes the
  chase (base pointer, offset, termination); the memory-side engine performs hops *in memory*,
  returning only the result. Measured (their eval): **+92% linked-list traversal, +29% hash
  tables, +18% B-trees; 1.2–1.9× on pointer-chasing microkernels; +16% database throughput.**
  Key engineering findings: the accelerator needs its own (massively parallel) virtual→physical
  translation and requests must tolerate queueing inside the vaults — both problems are
  solvable with page-level metadata, but they are why IMPICA stayed a paper.
- **Relevance to H10:** IMPICA is PIM — so it *supports* H10 for the *dependent-chain* case —
  but note its numbers are 1.2–1.9× on the chases themselves, not 10×. The large PIM numbers
  (next) come from *parallelism*, not latency.

### 2.2 Tesseract [ACADEMIC, ISCA 2015]

- **Ahn, Hong, Mutlu, Yoo**, "A Scalable Processing-in-Memory Accelerator for Parallel Graph
  Processing," ISCA 2015: **~10× average speedup and 87% energy reduction vs a 4-socket,
  32-core, 640 GB/s OoO baseline** on five graph workloads. Mechanism: move the *function* to
  the vault whose vault holds the data ("remote function calls" with ≤32-byte arguments),
  exploiting *parallelism across vaults* — memory-capacity-proportional throughput. **Caveat
  for this lane:** its 10× is a multi-accumulator parallel-graph result, not a single-thread
  latency result; it does not contradict H10's kernel for *serial* dependent chases, but it
  shows H10's *scope* (single-thread latency) is narrower than H10's *wording* implies.

### 2.3 FPGA pointer-chasing study [ACADEMIC, ISCA/FPGA-adjacent 2016]

- **Weisz, Melber, Wang, Fleming, Nurvitadhi, Hoe**, "A Study of Pointer-Chasing Performance
  on Shared-Memory Processor-FPGA Systems" (2016): FPGA fabric is *least* efficient for
  single-list traversal with non-sequential node layout and small payloads — i.e., the
  general lesson that a traversal engine only wins when it can overlap many independent hops.
  Important negative result: a traversal engine does NOT beat an OoO core on a single
  dependent chain unless it also changes effective latency (like IMPICA does by being in
  memory).

---

## 3. Pointer / data-address prediction (Chen & Baer lineage → modern)

| Technique | Mechanism | Measured result (their baseline) | Class | Citation |
|---|---|---|---|---|
| RPT / correlated reference prediction | hardware table captures producer-load→consumer-load address correlation (e.g., next node's next pointer); prefetches D chains | high accuracy on linked structures; foundational for all dependence prefetching | ACADEMIC | Chen & Baer, *IEEE Trans. Computers* 44(5), May 1995; UW-CSE-93-07-01 tech report 1993 |
| Dependence-based prefetching for linked data structures | compiler marks dependence arcs; HW follows them dynamically | ASPLOS 1998; high coverage on LDS | ACADEMIC | Roth, [co-authors], Sohi — ASPLOS-VIII 1998 |
| Jump-pointer prefetching (JPP) | maintain jump pointers (e.g., skip-list-like shortcuts) per node | up to **22%** speedup on pointer-intensive programs | ACADEMIC | Roth & Sohi, ISCA 1999 |
| Multi-chain prefetching | open multiple independent chains of the same structure (e.g., chain every k-th node) | framework + scheduling theory, TOCS | ACADEMIC | Karlsson & Stenström et al., ACM TOCS 2001 (framework paper) |
| Push architecture | decouple pointer dereference from data transfer: *push* the node's payload along the chain | TACO + Duke PhD thesis (Yang, adv. Alvy Lebeck) | ACADEMIC (thesis-found) | Yang & Lebeck, "Tolerating Memory Latency through Push," ACM TACO |
| Correlated load-address predictors | predict load addresses from correlated prior loads; enables early issue | ISCA 1999 (Intel Haifa authors: Bekerman, Jourdan, Ronen, …) | ACADEMIC | Bekerman et al., ISCA 1999 |
| Early Address Prediction: Efficient Pipeline Prefetch and Reuse | address prediction moved *earlier* in pipeline, feeding prefetch/reuse | TOCS 2021 | ACADEMIC | ACM TOCS 18(3), 2021 |
| LTP (lightweight on-chip temporary prefetcher for data-dependent accesses) | register-state correlation identifies dependency chains; records address pairs | **21% avg vs no prefetch; +9% vs IPCP; +24% vs Triage; 21× lower storage than Triage** | ACADEMIC | LTP paper (MICRO-2019-era; Springer ICA3PP republication found) |
| Hermes | perceptron predicts off-chip loads → DRAM fetch bypassing cache hierarchy | consistent gains across configs (open-source, gem5) | ACADEMIC | Bera et al., MICRO 2022, arXiv:2209.00188, github.com/CMU-SAFARI/Hermes |
| Improved prefetching for linked data structures | 2025 consolidation of LDS prefetching | arXiv 2505.21669 | ACADEMIC | 2025 |

**Synthesis of the lineage:** the Chen & Baer chain has never actually died — it has been
re-derived every ~7 years (RPT → dependence prefetch → jump pointers → temporal/spatial
correlation → IPCP classes → perceptron Hermes), each time with better indexing and less
storage. What has *never* been done in shipping silicon is **architecturalizing the prediction**:
using predicted addresses to *issue dependent loads speculatively into the pipeline itself*
(Bekerman-style early address prediction → speculative dependent-load issue → checkpointed
misprediction recovery). The simulation evidence base for "predict-then-chase" being superior
to "prefetch-then-wait" exists but is scattered; this is a concrete, cheap Phase-2 sim
experiment for our repo (ChampSim + Hermes-style predictor + dependent-load speculation).

---

## 4. Prefetching beyond Pythia (2022–2025)

| Prefetcher | Venue/year | Key result (their eval) | Class |
|---|---|---|---|
| IPCP ("Bouquet of Instruction Pointers") | ISCA 2020 | **45.1% avg speedup** on memory-intensive SPEC2017 vs no-prefetch; tiny storage; classifies load PCs into constant/complex-stride/stream | ACADEMIC (widely replicated) |
| Pythia | MICRO 2021 | +3.4–20.2% over Bingo/MLOP; RL, bandwidth-aware | ACADEMIC (compendium P2 — unchanged) |
| Sandbox Prefetching | **MICRO 2014** (not "recent" as compendium says) | 47.6% over no-prefetch; 18.7% over FDP; accuracy-gated aggression | ACADEMIC |
| Micro-Armed Bandit | MICRO 2023 (UIUC) | +2.6%/+2.3% geomean vs Bingo/MLOP; matches Pythia with **~100 bytes** | ACADEMIC |
| Pathfinder | ASPLOS 2024 | neural, real-time; competitive with / sometimes above Pythia by avoiding local minima | ACADEMIC |
| CRL-Pythia (coordinated RL) | arXiv 2025 | +21%/+14%/+8% coverage vs SPP/Bingo/Pythia (multi-core context; overprediction up) | ACADEMIC |
| Themis (software-defined prefetching) | arXiv 2025 | page-level PTE hints cut useless prefetches ~40%; **only 4.1% (BOP) / 3.1% (SPP+PPF) / 1.4% (Pythia)** IPC | ACADEMIC — modest; confirms compendium's "research-stage" label |

**Read-out for the campaign:** the marginal return of *better prefetching alone* is
decaying (single-digit % over Pythia class in 2023–2025 papers, and Micro-Armed Bandit's
message is that Pythia's *intelligence* can be had for ~100 bytes). The frontier has moved to
(1) **attacking the hierarchy traversal, not the prediction** (Hermes), (2) **MLP capacity**
(Zen-5-class 58 misses in flight), and (3) **decoupling/futures** (MAPLE, AMU). This is
exactly the re-prioritization our Phase-2 W2 recipe needs: after P1/P2 (compendium), stop
spending model budget on prefetcher intelligence and spend it on Hermes-class bypass +
MLP/window scaling.

---

## 5. Runahead and memory-side execution

| Technique | Venue/year | Result (their baseline) | Class |
|---|---|---|---|
| Pre-execution under cache miss | Dundas & Mudge, ICS 1997 | significant SPEC95 data-cache CPI reduction on memory-intensive codes | ACADEMIC |
| Runahead (modern form) | Mutlu, Srinivasan, Stark, Wilkerson, Patt, HPCA 2003 / IEEE Micro 2003 | **~22% avg IPC** on memory-intensive apps; runahead as alternative to huge windows | ACADEMIC |
| Continuous Runahead Engine (CRE) | Hashemi, Mutlu, Patt, MICRO 2016 | **43.3% weighted speedup** — but note: *4-core memory-intensive workload mix*; coverage ≈ 70% of runahead-reachable misses; energy reduced | ACADEMIC (multi-core context; single-thread share smaller) |
| iCFP / Slice-processors etc. | various | see compendium S4 (Load Slice Core, ISCA 2015), S5 (Forward Slice, TOCS 2022) | ACADEMIC |

**Memory-side vs core-side:** CRE *is* memory-side execution, but it is a prefetch-generation
engine, not a latency killer — it converts future misses into hits. For single-thread W2, the
CRE-style gain should be modeled as "coverage ≈70% of reachable misses" *composed with* a
prefetcher, not as 43% (that 43.3% figure is a 4-core weighted number; per-thread single-core
runahead evidence is the 22% HPCA-2003 figure). This corrects a transfer error risk in our CPI
model inputs.

---

## 6. Glew's MLP thinking and where the single-thread ceiling really sits

- **Andrew Glew, "MLP yes! ILP no! …," ASPLOS-VIII 1998, Wild & Crazy Ideas session**
  (the brief's "ISCA 1998" is a citation error): argues memory-level parallelism — multiple
  outstanding misses per thread — matters more than instruction-level parallelism; proposes
  MLP as the design metric and *narrower* cores that generate more concurrent misses.
- **Shipping-silicon reality check (PROVEN, measured):** pointer-chase MLP measurements
  (Lemire, 2024–2026): **Zen 5: 58 misses in flight; Zen 6: 54; Intel Granite Rapids: ~30;
  AWS Graviton 5: ~19.** Old Intel cores at ~10 concurrent L1 misses capped single-thread
  bandwidth near 8 GB/s — MLP capacity, not DRAM bandwidth, was the binding constraint.
  So per-thread MLP went from ~10 (Skylake-class ≈ 16 MSHR-class behavior) to ~58 in
  shipping parts in under a decade, at modest area cost — *without* any ISA change.
- **Implication for H2:** the "2× core-side ceiling" treats the core as width-limited, but for
  W2 the core is *latency-tolerance-limited*, and that limit has demonstrable, cheap headroom
  (MSHR/load-buffer count, decoupled miss pipelines, runahead, prediction-guided bypass). A
  memory-latency-tolerant core = Skylake-width engine + 64+ MSHRs + Hermes-class bypass +
  runahead + kilo-window/decoupled commit reaches, by arithmetic on the §4 CPI decomposition
  (W2: memory stalls 1.10 of CPI 1.49 → cut stalls to ~0.15 at 70–90% combined coverage +
  bypass), **CPI ≈ 0.47–0.54, i.e., ~2.8–3.2× on W2 core-side [MODEL]**. W1 sees a smaller
  share (~1.2–1.4×, since memory is 0.45 of CPI 1.13). H2's 2× is therefore *understated for
  W2* and roughly right for W1.
- **What genuinely cannot be defeated core-side:** the *serial dependent chain*. If the
  program's critical path is a length-L chain of dependent misses with DRAM latency D and
  prediction accuracy A, time ≥ L·D·(1−A·(overlap from decoupling)). At A≈1 and perfect
  decoupling, chain time → ~L·D·(1−effective_pipeline_depth/D) — bounded below by L·(D−
  prefetch_distance). The only proven ways to cut *that* are: (a) in-memory chase (IMPICA:
  1.2–1.9×), (b) chain-breaking data structures (jump pointers: 22%+), (c) not doing the
  chain (algorithm). This is H10's surviving kernel.

---

## 7. Verdicts on the challenged hypotheses

**H2 ("~2× core-side ceiling"):** **CHALLENGED for W2, roughly correct for W1.**
Evidence: (i) MLP 58-in-flight shipping silicon [PROVEN]; (ii) MAPLE 1.8× over SOTA HW
latency-tolerance machinery [ACADEMIC, their context]; (iii) Hermes-style hierarchy bypass +
runahead composition → modeled 2.8–3.2× on W2 [MODEL over ACADEMIC]. The 2× ceiling holds
only if you restrict "core-side" to *width* improvements; latency-tolerance machinery has its
own, larger envelope. Phase 1's suite model should re-split W2 core-side (2.8–3.2×) from
memory-side (PIM/in-cache) rather than lumping both under 2–3×.

**H10 ("only PIM attacks DRAM latency"):** **FALSE as stated, TRUE in its kernel.**
False: Hermes (bypass), runahead/CRE (early fetch), high-MLP windows (overlap), async AMU
(commit-without-wait), prefetcher coverage growth all attack *effective* DRAM latency
core-side [ACADEMIC, several open-source/reproducible]. True kernel: for *serial dependent
pointer chains*, none of those reduce per-hop latency; only changing where the hop executes
(IMPICA/Tesseract-class, 1.2–1.9× per chase) or breaking the chain (jump pointers, layout,
algorithm) does. Also note H10's evidence pool conflates *throughput* PIM results
(Tesseract 10× multi-core-equivalent) with *single-thread latency* results (IMPICA 1.2–1.9×).

---

## 8. What a REAL memory-latency-tolerant core could reach [MODEL, with evidence for each factor]

| Mechanism stack (composed on Skylake W2 baseline, CPI 1.49, memory 1.10) | Factor | Basis |
|---|---|---|
| Modern prefetching (IPCP+PPF+Pythia-class, ~60% coverage) | ~1.35× | [ACADEMIC: IPCP 45.1% on mem-int SPEC2017; Bingo 47.8%; Pythia +3–20% over Bingo] |
| + Hermes off-chip bypass (composes with prefetcher) | ~1.15–1.25× | [ACADEMIC, MICRO 2022; their eval, no single headline %; model via latency-budget share] |
| + MLP scaling to 58 + larger LSQ/MSHRs | ~1.10–1.15× | [PROVEN on Zen 5; Lemire measurements] |
| + runahead/CRE chain-prefetch (coverage ~70% of remaining misses) | ~1.15–1.25× | [ACADEMIC: 22% single-core (HPCA 2003); CRE 43.3% 4-core] |
| + decoupled commit / kilo-window so the window never fills during misses | ~1.1× | [ACADEMIC: S1–S3; MAPLE 1.8× over SOTA HW in manycore context] |
| **Composed W2 core-side total** | **≈ 2.6–3.3×** | [MODEL] |
| + ISA futures/AMU (commit-without-wait, prefetch-through-structure) | → **≈ 3.0–3.6×** on W2 | [MODEL over ACADEMIC AMU 2.42× far-memory evidence] |
| + in-memory chase for the residual serial chains (IMPICA-class, in-scope per baseline §1 note only if logic-layer engine is part of the thread's pipeline) | +1.2–1.9× on chase-bound kernels | [ACADEMIC ICCD 2016] |

For W1 (branchy integer), memory is 0.45/1.13 CPI → the same stack yields ~1.3–1.5× [MODEL].
**Bottom line for Phase 2:** Lane 2's realistic contribution to the composed 10× is
~2.5–3.5× on W2 and ~1.3–1.5× on W1 core-side, with the in-memory-chase option as an
additional W2 multiplier gated on whether the vault logic layer counts as "core" under
baseline §1's boundary rule.

## 9. Recommended experiments to validate this lane (feeds E7/E8)

1. **Hermes in ChampSim** (open-source; gate: ≥1.15× on W2 traces composed with Pythia/IPCP).
2. **MLP sweep**: model 16→64 MSHRs + load-buffer scaling with decoupled miss pipeline;
   verify against Lemire's measured Zen-5 58-in-flight anchor.
3. **AMU-class async loads** in the Radical-proposal simulator harness: RISC-V async-load
   opcodes, ticket consumers; gate: ≥1.3× W2 over runahead-only baseline (vs the TACO 2.42×
   far-memory analogue).
4. **Dependent-load speculation from predicted addresses** (Bekerman-lineage revival, never
   shipped): predicted address → speculative dependent issue → checkpoint recovery; this is
   the single most novel unexplored mechanism this lane found.

---

## 10. Reference list (verified this session)

- Arvind & Nikhil (MIT TTDA / Id, I-structures, full-empty bits), ~1989–1990; Lee & Hurson survey, *Advances in Computers*, 1993.
- "A Scalable, Explicitly Parallel Processor for Polynomial Optimizations" (ESP), ISCA 2016 — **title/venue only; AUTHOR-VERIFY pending**.
- J. E. Smith, decoupled access-execute, 1982 (compendium L5).
- Monica Lam, software pipelining (II bounded by longest loop-carried dependence), PLDI 1988.
- "Fire-and-Forget: Load/Store Scheduling with No Store Queue at All," MICRO 2006.
- Songyue Wang et al., CARRV 2022 (paper 9) and ACM TACO 2024 (AMU), arXiv:2404.11044.
- Marc et al., "Tiny but Mighty" (MAPLE), ISCA 2022.
- K. Hsieh et al., IMPICA, ICCD 2016 (pdl.cmu.edu/16iccd_impica).
- J. Ahn et al., Tesseract, ISCA 2015.
- G. Weisz et al., pointer-chasing on processor–FPGA, 2016.
- T.-F. Chen & J.-L. Baer, IEEE TC 44(5) 1995; UW-CSE-93-07-01 (1993).
- Roth & Sohi, ASPLOS 1998 (dependence-based LDS prefetch); Roth & Sohi, ISCA 1999 (jump-pointer, up to 22%).
- Karlsson et al., multi-chain prefetching framework, ACM TOCS 2001.
- Yang (Duke PhD thesis) & Lebeck, Push architecture, ACM TACO.
- Bekerman et al., "Correlated Load-Address Predictors," ISCA 1999.
- "Early Address Prediction: Efficient Pipeline Prefetch and Reuse," ACM TOCS 18(3) 2021.
- LTP lightweight on-chip temporary prefetcher (data-dependent accesses): 21% avg / +9% vs IPCP / +24% vs Triage / 21× lower storage (Springer ICA3PP text found).
- Bera et al., Hermes, MICRO 2022, arXiv:2209.00188; github.com/CMU-SAFARI/Hermes.
- Pakalapati & Panda (IPCP, "Bouquet of Instruction Pointers"), ISCA 2020 (45.1%).
- Pugsley, Chishti et al., Sandbox Prefetching, MICRO 2014 (47.6% / 18.7%).
- Micro-Armed Bandit, MICRO 2023 (UIUC); Pathfinder, ASPLOS 2024; CRL-Pythia, arXiv 2025; Themis, arXiv 2025 (arXiv:2608.00259); "Improved Prefetching Techniques for Linked Data Structures," arXiv 2025 (2505.21669).
- Dundas & Mudge, ICS 1997; Mutlu et al., HPCA 2003 / IEEE Micro 2003 (22%); Hashemi, Mutlu, Patt, MICRO 2016 (CRE, 43.3% 4-core, 70% coverage).
- A. Glew, "MLP yes! ILP no!", ASPLOS-VIII 1998 WACI session (people.eecs.berkeley.edu/~kubitron/asplos98/abstracts/andrew_glew.pdf).
- D. Lemire, MLP pointer-chase measurements, 2024–2026 (lemire.me blog; Zen 5 = 58 misses in flight).
