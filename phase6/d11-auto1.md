# d11-auto — AlphaDev successor work: RL-discovered kernels in production, and what else RL could find

**Worker:** d11-auto (worker 1/6), Phase 6 Division 11.
**Inputs read:** `FINDINGS_MAP.md`, `phase4/NOVELTY_DB.md`, `phase5/NOVELTY_DB.md` (full deconfliction, incl. grep sweep).
**Method:** 8 web-search attempts (6 successful, 2 rate-limited and retried); citation chase on every staged entry; unverifiable threads dropped per rules. No git; this file only.
**Sibling collision check:** grepped all 11 existing `phase6/*.md` reports — zero hits for AlphaDev/AlphaEvolve/Presage/FunSearch. Lane is unclaimed.

## 0. Deconfliction — what is catalogued and NOT re-logged

- **Superoptimization class** (STOKE/Souper frame): phase4 DB (compile-time, generic).
- **LLM superoptimization** (SuperCoder 1.46×/95% COLM'26, post-link-on-disassembly [SPECULATIVE]): f11a, phase5.
- **MLGO production bound** (+1.5% QPS = learned-heuristic ceiling, NEGATIVE datapoint): f11a.
- **Agentic/RL search over compiler configs** (ComPilot PACT'25, Compiler-R1 NeurIPS'25, WarmTuner, o4-llvm): f11a.
- **RL pass ordering** (IRCompass 1.09×, MA-HRL, MileStone): f11a.
- **Learned cost models** (Ithemal/Granite/GranLte): f11a.
- **ODeSSy** (SMT super-analysis, 1.44–4.01×, falsifier pending): phase5 (~line 1400).
- **Hardware RL-class prefetchers** (Bingo/Pythia/MLOP): phase4 DB memory section.
- **PreFix / HALO post-link heap layout**: phase4 D4.

**The gap:** the entire *AlphaDev program* — RL/evolutionary search that **discovers the kernel body itself** (not heuristics, not pass configs) and has **shipped in production** — is absent from every DB. Grep for `alphadev|alphatensor|alphaevolve` across all three catalogue files: zero hits. f11a's scope was learned heuristics/autotuning; discovery-by-search of instruction-level kernels was assumed to be the "superoptimization = toy" dead end that phase 4 logged pre-2023 and f11a only re-opened via the LLM branch (SuperCoder). The RL branch that already won — and is running in libc++ today — was never priced.

---

## 1. Discovery D11-1 — AlphaDev itself: the only AI-discovered routine shipped in a mainstream language runtime, uncatalogued

**[MEASURED, production]** Mankowitz, Michi et al., *"Faster sorting algorithms discovered using deep reinforcement learning,"* **Nature 618:257–261 (June 2023)**; DeepMind blog (2023); Wikipedia summary of adoption.

- **Mechanism.** Sorting reframed as a single-player "AssemblyGame": AlphaZero-lineage RL (deep network + MCTS) plays moves = x86 assembly instructions against a reward = correctness + latency; human-unknowable instruction sequences emerge that beat decades of hand-tuned C++/assembly routines. The discovered short-sorting networks and a `var`-sorting routine were **reverse-engineered from assembly to C++ and merged into LLVM libc++ (production since LLVM 16, 2023)** — the first AI-discovered algorithm in a mainstream C++ standard library, executed trillions of times daily.
- **Numbers.** Up to **70% faster for short sequences** (the sort hot path — partition base cases dominate real sorts) and **~1.7% on sequences >250k** vs the *previously shipped, hand-tuned* libc++ routines. Baseline: production libc++, not a toy.
- **Why missed.** Phase 4 catalogued "superoptimization" in its STOKE frame (too slow, toy workloads) and moved on; f11a covered the 2025+ LLM branch but treated AlphaDev's RL branch as implicitly subsumed. Nobody recorded that the RL branch *shipped*. This matters because it is the existence proof the campaign's whole "humans+compilers leave instruction-level moves on the table" thesis rests on — with a production timestamp.
- **Single-core compliance.** Perfect: scalar sequential x86; no parallelism, no extra cores.
- **Gain estimate for the campaign.** Sort kernel ≈ 1.7% (large) to ~1.7× (partition-dominated runs with short base cases); portfolio contribution small (T2 polish) — but the *mechanism class* (RL finds serial-chain/branch/copy eliminations in hot kernels) is the same class as the campaign's serial-chain thesis.
- **Cheapest falsifier (½ day).** Build the W2 kernels with current libc++ (post-AlphaDev) vs pre-LLVM-16 libc++ `std::sort` on sort-heavy campaign workloads; verify the ~1.7% large-N and larger short-N deltas reproduce on Apple silicon under the D8 paired-A/B harness.

## 2. Discovery D11-2 — AlphaDev's networks composed into classical sorts: up to ~2× from a *base-case substitution*

**[ACADEMIC, authors-measured, baseline flag]** *"Improving Merge Sort and Quick Sort Performance by Utilizing AlphaDev's Sorting Networks as Base Cases,"* arXiv:2503.05934 (March 2025).

- **Mechanism.** Classical merge/quick sorts call insertion sort at the recursion bottom; substituting AlphaDev's discovered sorting networks as base cases lifts the whole recursion. Reported: up to **2× on random arrays of ~10k**, ~1.5× held at 10⁶ elements (merge sort); ~1.5× on sorted arrays (quick sort).
- **Why missed.** Post-dates everything catalogued; and composition of a discovered micro-kernel into an algorithm skeleton is a pattern no DB entry captures (the DB logs discovered kernels and algorithms separately).
- **Baseline caution:** the 2× is against an unoptimized baseline in the paper, not against libc++'s already-AlphaDev-patched sort — treat the *marginal* gain over modern libc++ as unknown but plausibly small-to-moderate. Flagged, not dropped (mechanism is sound).
- **Single-core compliance.** Full.
- **Gain estimate.** On sort-segment workloads: 1.0–1.3× over current libc++ (honest marginal); saturates under D7's laws with any other sort-side lever.
- **Cheapest falsifier (1 day).** Plug the published networks into the campaign's sort-heavy kernel under the D8 harness vs current libc++.

## 3. Discovery D11-3 — AlphaEvolve: search-found *tiling and decomposition* improvements in production at 23% on a hot kernel

**[MEASURED, production + independently verified math result]** DeepMind, *"AlphaEvolve: A Gemini-powered coding agent for designing advanced algorithms"* (May 2025; white paper PDF on deepmind.google).

- **Mechanism.** Direct successor to AlphaDev: evolutionary program search with Gemini ensemble proposing code mutations, automated evaluators scoring on real hardware, best-so-far kept in a program database. Two result classes:
  1. **Kernel discovery:** optimized a matrix-multiplication kernel used in Gemini training by **23%**, cutting total Gemini training time ~1%; and scheduling/optimization work recovering **0.7% of Google-wide compute fleet usage**.
  2. **Algorithmic discovery:** first improvement over **Strassen's 1969** algorithm for 4×4 complex matrices — 48 scalar multiplications vs 49 — independently verified.
- **Why missed.** Same as D11-1: the DB's search-lane entries are all *heuristics/configs* (f11a) or classical superoptimizers; an evolutionary agent finding both micro-architectural tiling wins *and* new asymptotic-constant decompositions — in production — is a different mechanism with no entry.
- **Single-core compliance.** **Partial.** The 23% GEMM and 0.7% fleet numbers are GPU/datacenter (out of scope as-is). The *mechanism* — search over kernel decompositions scored by real single-thread measurement — is fully single-core compliant. The Strassen-class result is device-independent.
- **Gain estimate.** For T1/T2: unknown until run on CPU kernels; the honest prior is f11a's polish-band (1–9%) for tiling, with a fat tail where search finds a *decomposition* (representation change) and the gain jumps to the X2/CSR class (10×+ on that segment). This is the first mechanism with published evidence of crossing that band by search alone.
- **Cheapest falsifier (1–2 days).** Run an AlphaEvolve-recipe loop (any frontier LLM + measurement oracle) on the campaign's hash-join/scan kernels at clang -O3, D8 harness; classify every accepted mutation as heuristic-polish vs serial-chain/representation change. The taxonomy split is the informative output, not the mean gain.

## 4. Discovery D11-4 — Presage: agent-guided search over the *software prefetch* space — the campaign's biggest axis, automated

**[ACADEMIC]** Giordano, Ranganathan, Kasikci, Jain, *"Presage: Prefetch Search via Agent-Guided Experiments,"* arXiv:2609.22636 (Sept 2026).

- **Mechanism.** Profiles a program, then an LLM-agent harness autonomously searches the space of software prefetch insertions in large codebases — handling prefetch codependence and interference — and emits patches, with manual review + LLM-as-judge correctness gating; contributes a taxonomy of discovered transforms.
- **Why missed.** The DB's prefetch entries (Bingo/Pythia/MLOP, D2) are *hardware online predictors*; software prefetch placement was implicitly assumed to be a manual expert task. No entry covers *search over prefetch policy*. This is the AlphaDev pattern applied to the exact lever the campaign measured as its largest single mechanism (batch/latency hiding: 14.8× at true DRAM, batch×SIMD 5.46×).
- **Single-core compliance.** Full: software prefetch hints on one thread.
- **Gain estimate.** Unknown from the abstract level of evidence; bounded by the batch-lever class it occupies — under D7's saturation law it will *overlap* batch16/prefetch rather than add. Its campaign value is (a) finding non-obvious prefetch placements on pointer-chasing kernels where manual batching is hard, and (b) as the automation for the ρ-cycle-safe re-measurement loop.
- **Cheapest falsifier (1 day).** Reproduce the Presage recipe (agent + measurement loop) on the W2 traversal kernel; compare found placements vs the campaign's manual batch16. If found placements ≤ manual under D8 measurement, log negative — the campaign's hand search already saturated this kernel.

## 5. Discovery D11-5 — FunSearch: discovered *packing/allocation policy* ~0.03% above optimum, beating first-fit/best-fit

**[MEASURED, in-paper]** Romera-Paredes et al., *"Mathematical discoveries from program search with large language models,"* **Nature 625:468–474 (Jan 2024)**.

- **Mechanism.** LLM proposes heuristic programs, an automated evaluator keeps the best (island-based evolution). On online bin packing it discovered a policy: "pack into the least-remaining-capacity bin **only when the fit is very tight**" — beating first-fit/best-fit, within **~0.03% of optimum** on 100k-item instances (OR-Library, Weibull instances). Also found new cap-set constructions (pure math, out of scope).
- **Why missed.** The campaign catalogues allocation *throughput* (f2a: Exgen-Malloc) and *layout* (PreFix) but never policy *quality* for packing-shaped decisions (work partitioning, buffer bin-packing, batching granularity selection) — a class where search has now beaten the standard heuristics.
- **Single-core compliance.** Full (the discovered heuristic is a plain serial function).
- **Gain estimate.** Segment-level only (packing-shaped decisions); expects small E2E contribution but zero-cost composition with f2a's allocator findings (packing quality and allocation throughput are disjoint bottlenecks — product likely legal under the laws).
- **Cheapest falsifier (½ day).** Implement the published bin-packing heuristic; test on any campaign workload segment with bin-packing structure vs first-fit; verify the published gap class (≈0.1–1% bins saved).

## 6. Discovery D11-6 — KernelEvolve: agentic-RL kernel discovery is now a *production* system (boundary entry)

**[MEASURED, production — out of single-core scope as-built; pattern transfer only]** Meta, *"KernelEvolve: Scaling Agentic Kernel Coding for Heterogeneous AI Accelerators,"* ISCA 2026 / arXiv:2512.23236; Meta Engineering blog (Apr 2026). Agentic RL generates and validates kernels in production with a **self-evolving skill library** (successful optimizations become reusable skills). Same family, GPU-lane: CUDA-L2 (Su et al. 2025, RL, beats cuBLAS matmul), MaxCode (Ou et al. 2026, max-reward RL unifying iterative search), OpenAI's reported autonomous production-kernel rewrites.

- **Why logged at all:** it converts f11a's "polish layer" verdict into a two-regime law: learned **heuristics** = polish (MLGO +1.5%); learned **discovery with measurement in the loop** = production wins at 23% (AlphaEvolve) and unbounded kernel-space coverage (KernelEvolve). The difference is the oracle: heuristic models generalize badly; search-with-measurement doesn't need to.
- **Single-core compliance:** the as-built systems are accelerator-bound → **excluded from portfolio math**; the skill-library mechanism is the transferable piece (proposed in §7).
- **No falsifier needed** (boundary bookkeeping).

## 7. Forward synthesis — what else could RL find (staged proposals, labeled)

The pattern across D11-1/3/4/6: search+measurement finds (a) **serial-chain/branch eliminations** (AlphaDev's wins are all dependency-shortening moves — confirming the campaign's serial-chain thesis from the production side), (b) **tiling/decompositions** (AlphaEvolve), (c) **placement policies** (Presage, FunSearch). Campaign-grounded open applications, none catalogued, all [SPECULATIVE] until run:

1. **RL search for ordered-shred policy (feeds D1's falsifier).** The DB's ordered-shred entry says "falsify by emulating task-granular aborts in E2f probe" — nobody specified *who picks the shred boundaries*. An RL/agent loop over shred granularity with measured reward is the natural engine, exactly the Presage shape (search over a policy space, patches gated by correctness).
2. **Search over representation switches (the X2 class).** The campaign's largest result (BFS CSR ≈5,300×) was found by human insight. No system searches data-structure choice with a measurement oracle. AlphaEvolve's Strassen result shows search can cross representation boundaries. An agent over {struct-of-arrays, CSR, bitmask, succinct, ZDD…} per kernel is a concrete, novel, single-core-compliant proposal.
3. **Search over heap-layout policy (composes with PreFix, D4).** PreFix is classical optimization; RL-layout exists in adjacent domains (DRL OS page-layout MDP/PPO, AIMO, 2025, weak venue — supporting evidence only, not staged as its own discovery). Heap-object-layout *policy search* is open — but note the mechanism (config-space search) is catalogued via ComPilot, so this is an application note, not a new class.

## 8. Dropped / unverifiable threads (integrity log)

- **AlphaChip (Mirhoseini et al., Nature 2021) as "RL discovers layouts humans can't"** — famous, but the production-benefit claims are publicly contested (Dean vs Markov dispute); cited here only as the physical-design twin of the layout-search pattern, no × claimed, no entry staged.
- **AIMO DRL OS memory-layout framework (2025)** — single non-archival venue, no strong baseline; kept as one supporting line in §7.3 only.
- **"AI-discovered kernels in OpenAI production"** — blog-level sourcing, GPU-bound; folded into D11-6 as context, no number claimed.
- **arXiv:2601.15727 ("Towards Automated Kernel Generation in the Era of LLMs")** — survey-grade, GPU-centric; used only to corroborate the field exists.

## 9. Staged NOVELTY_DB entries (do not merge from here)

| # | Entry | Tier | Label | One-line |
|---|---|---|---|---|
| D11-1 | AlphaDev RL-discovered sorting, shipped in libc++ (Mankowitz et al., Nature 2023) | T2 | MEASURED (production) | first AI-discovered routine in a mainstream runtime; 70% short / 1.7% large vs hand-tuned baseline; falsifier = old-vs-new libc++ sort A/B, ½ day |
| D11-2 | AlphaDev networks as sort base cases (arXiv:2503.05934) | T2 | ACADEMIC | base-case substitution lifts whole recursion; ~2× vs naive, marginal over modern libc++ unknown; flag baseline |
| D11-3 | AlphaEvolve (DeepMind 2025): search-found tiling (23% GEMM prod) + Strassen-beating decomposition | T1/T2 | MEASURED (prod, GPU) / mechanism single-core-compliant | first published search-only crossing from polish-band into decomposition-band; falsifier = taxonomy-split mutation run on W2, 1–2 days |
| D11-4 | Presage agent-guided software-prefetch search (arXiv:2609.22636, 2026) | T2 | ACADEMIC | automates the campaign's biggest manual lever; saturation-law overlap with batch predicted — testable |
| D11-5 | FunSearch packing-policy discovery (Nature 625, 2024) | T2 | MEASURED (in-paper) | packing heuristics ~0.03% off optimum; composes with f2a allocator lane (disjoint bottleneck) |
| D11-6 | KernelEvolve (ISCA'26) + CUDA-L2/MaxCode: agentic-RL kernel discovery in production | boundary | MEASURED (accelerators) | excluded from single-core math; establishes the two-regime law: learned heuristics=polish, search+measurement=discovery |
| D11-7 | Proposals: RL shred-policy, representation-switch search, heap-layout policy search | T1/T2 | SPECULATIVE | the "what else" section — each inherits an existing falsifier slot from D1/D4/D7 |

## 10. Lane verdict for the synthesizer

This lane changes **process**, not the T2 multiplier: its measured single-core production delta is small (≈1.7% sort) and everything else is class-level or out-of-scope-hardware. Its strategic content is threefold: (1) the **existence proof** that RL search discovers production-shipped instruction-level moves humans missed — the campaign's serial-chain thesis now has a production precedent, not just a claim; (2) the **two-regime law** (heuristic-learning = polish ≈1.5%; search-with-measurement = discovery up to 23% on hot kernels and occasional representation changes) — which rescues the "ML is only polish" conclusion of f11a from over-generalization; (3) three concrete, uncatalogued, single-core-compliant **search applications** (shred policy, representation switches, layout policy) each of which automates a falsifier slot the campaign already has open.

## Top-3

1. **AlphaDev itself was never catalogued** (Nature 2023, libc++ production, 70%/1.7%): the campaign's central "humans leave instruction-level moves on the table" thesis has a shipped, production-timestamped proof, and the DB's superoptimization entry has been wrong-by-omission since phase 4.
2. **AlphaEvolve's two-regime evidence** (23% production GEMM via search-found tiling; Strassen-beating 48-mult decomposition): search-with-measurement crosses the polish band into decomposition territory — the only published mechanism that reaches the campaign's X2/CSR class by automation, falsifiable on W2 kernels in 1–2 days with a mutation-taxonomy split.
3. **Presage (2026): the prefetch-placement lever is now agent-searchable** — the campaign's largest measured axis (latency hiding, 14.8× batch class) gets an automation pattern with a built-in saturation-law test (predicts overlap with batch16, not addition), and it generalizes to the campaign's open ordered-shred falsifier.
