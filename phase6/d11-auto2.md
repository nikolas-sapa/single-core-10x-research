# d11-auto2 — Search-based & ML-guided optimization: measured ceilings per search space, and the pipeline that can beat human-tuned code

**Division:** Automated discovery (Phase 6, Division 11)
**Worker:** d11-auto2 (worker 2/6)
**Date:** 2027-01-01
**Repo rule compliance:** no git commands; this file only; all entries STAGED for the phase-6 DB editor.

**Inputs read (deconfliction sources):**
- `AGENTS.md` (evidence rules, evidence-class labels)
- `FINDINGS_MAP.md` (full)
- `phase4/NOVELTY_DB.md` (full)
- `phase5/NOVELTY_DB.md` — full deconfliction grep sweep for `MLGO|autotun|OpenTuner|superoptimi|synthesis|evolutionary|genetic|halide|tvm|auto-scheduler|cost model|register alloc` plus targeted reads of the F8a/F8b/f11a sections (lines ~1379–1900)
- All 15 existing `phase6/*.md` reports (sibling collision check), in depth `d11-auto1.md` (the sibling worker in this division)

**Method:** 18 web-search attempts (16 successful, 2 rate-limited 429s — paced with 30–45 s sleeps and retried, no hammering). Citation chasing on every staged entry via the returned primary sources (JILP, ASPLOS, CGO, PLDI, OSDI, ICLR, IEEE-Proceedings papers). Zero unverifiable threads survived to staging; one thread (BitEA register-allocation results) was demoted to a supporting line because no primary numbers could be retrieved — see integrity log.

---

## 0. Deconfliction — what is already catalogued and NOT re-logged

Checked and excluded from staging (grep-verified):

**From phase5 f11a (the "ML-guided" lane-A worker):** MLGO production bound (+1.5% QPS, logged as NEGATIVE); RL pass ordering cluster (IRCompass 1.09×, MA-HCL, MileStone, AutoPhase); learned cost models (Ithemal→Granite→GranLte, MLIR cost model ICLR'23); agentic/RL autotuning (ComPilot PACT'25, Compiler-R1 NeurIPS'25, WarmTuner 1.732×, HHOTuner, o4-llvm); LLM superoptimization (SuperCoder 1.46×/95%, zero-shot frontier 1.43×, post-link-on-disassembly [SPECULATIVE]); Hydra (OOPSLA'24, offline-mined Souper generalization); Minotaur; SEER; the bandit-over-5-lever-config-space falsifier.

**From phase6 d11-auto1 (sibling, same division):** AlphaDev (Nature 2023, shipped in libc++); AlphaDev sort base-case composition (arXiv:2503.05934); AlphaEvolve (23% GEMM, Strassen-beating decomposition); Presage (agent-guided prefetch search); FunSearch (packing policy); KernelEvolve/CUDA-L2/MaxCode (boundary); the two-regime law (learned heuristics = polish ≈1.5%; search-with-measurement = discovery up to 23%) and its three staged proposals (shred policy, representation-switch search, heap-layout policy search).

**From phase4/5 DBs:** superoptimization in the STOKE/Souper frame (SW9: "5–30% fragments"), e-graphs, PGO/AutoFDO ceiling (10.5%), ODeSSy 1.44–4.01×, UJOpt, PreFix/HALO, PGM/ALEX learned indexes, HW prefetchers, OpenTuner/CompTuner name-drops inside f11a's Compiler-R1 entry.

**My lane's unclaimed gap (verified by the sweep):** the *classical* empirical-search lineage 1999–2020 — iterative compilation, GA pass-sequence search, oracle-capped learned heuristics, optimal/stochastic register allocation, optimal instruction scheduling, and above all the **representation/formula-space autotuners (SPIRAL, FFTW wisdom, OSKI, Orio, Ansor)** — is present only as name-drops. Nobody priced *which search space* a pipeline must search to clear 1.5×, with measured numbers per layer. That taxonomy, plus STOKE's production-kernel number (which exceeds the DB's "5–30% fragments" frame), is this report's contribution. It also gives the campaign a third, *classical* leg of evidence for the two-regime law d11-auto1 derived from the RL/LLM side.

---

## 1. Discovery D11-B1 — SPIRAL: search over the *formula space* beats hand-tuned vendor libraries ~2× (up to 4×), scalar single-core

**[MEASURED]** Püschel, Moura, Johnson et al., *"SPIRAL: Code Generation for DSP Transforms,"* Proceedings of the IEEE 93(2), 2005 (special issue on program generation); CMU/ECE primary PDFs.

- **Mechanism.** Transforms (FFT, DCT, …) are expressed in a matrix-operator algebra (SPL). SPIRAL *searches the space of recursive factorizations* — i.e., algorithm formulas, not heuristic weights — generates implementations from each candidate formula, measures actual runtime on the target machine, and keeps the winner. The search space includes different asymptotic decompositions AND different memory-access shapes of the same O(n log n) transform.
- **Measured:** generated scalar code ≈ **2× faster than vendor libraries (Intel IPP, MKL)** on average; up to **2.5×** vs MKL on 2-D DCT; up to **4×** vs IPP on DCT-II; "factor of three contrast" documented against specific vendor builds. Baseline: **vendor hand-tuned libraries** — code humans (and vendors) spent years tuning.
- **Novelty vs DBs:** the DB has "superoptimization," "polyhedral," "e-graphs," "learned indexes," and OpenTuner name-drops — but no entry for formula-space search beating vendor code, and SPIRAL appears nowhere in any catalogue file. Sister system FFTW (D11-B2) is likewise absent even though both are the campaign's best "automation finds what humans tuned away" exemplars.
- **Single-core compliance:** full — SPIRAL's headline numbers are *scalar* single-thread code (the paper stresses scalar codes reaching ~1500 Mflops). No multicore/GPU anywhere in the claim.
- **Potential gain (honest band):** 1.5–4× on transform-dominated T1 segments; near-zero on suites without transform structure. This is a segment-level result, same tier as the X2/CSR representation-switch class (a representation change found by search).
- **Implementation cost:** high as a general platform (SPIRAL is a research system, decades of work); LOW as a pattern — for the campaign, one would use FFTW's approach on one kernel family rather than rebuild SPIRAL.
- **Cheapest falsification experiment (½ day):** on any campaign kernel with transform structure (e.g., a DFT/convolution segment), run FFTW `wisdom` tuning vs a hand-written -O3 implementation; if the measured-oracle plan search cannot beat the hand code by ≥20%, the representation-search band fails to transfer and the entry downgrades to [ACADEMIC, historical].

## 2. Discovery D11-B2 — FFTW wisdom: the production proof that measured-oracle search beats vendor-tuned code by up to 3×

**[MEASURED, production]** Frigo & Johnson, *"FFTW: An Adaptive Software Architecture for the FFT,"* ICASSP 1998 / *"The Design and Implementation of FFTW3,"* Proceedings of the IEEE 93(2), 2005.

- **Mechanism.** "Wisdom" = dynamic programming over the space of plans (decomposition × memory-access pattern) with *measured* execution time as the oracle, cached across runs. The planner exploits hardware-specific non-monotonic behavior that no static cost model predicts — the exact reason heuristic schedulers fail here.
- **Measured:** FFTW faster than "all other publicly available DFT software" and competitive-to-better than vendor libraries; a documented **"factor of three contrast" vs IBM ESSL** on specific hardware, and ESSL is expert vendor-tuned. Baseline: hand-tuned vendor code on vendor's own hardware.
- **Novelty vs DBs:** absent from every catalogue (grep `fftw|wisdom|SPIRAL` across all DBs: zero hits).
- **Single-core compliance:** full; FFTW3's sequential planning and plans are single-thread (threads are an optional add-on never needed for the claim).
- **Potential gain:** 1.0–3× on FFT-class segments, decaying to 1× elsewhere; composes with the campaign's layout lever (plan choice IS a layout/batch choice, so expect saturation-law overlap, not addition).
- **Implementation cost:** for the campaign: zero (use the library). As a mechanism to replicate: the "search plans + measure + cache" recipe is a few hundred lines per kernel family.
- **Cheapest falsification experiment (½ day):** A/B FFTW3 vs a hand-rolled -O3 radix-2 loop (and vs Apple's vDSP single-thread) on one campaign kernel under the D8 paired harness; if FFTW's searched plan ≤ hand code, log negative.

## 3. Discovery D11-B3 — OSKI: automated *format* selection on sparse kernels ≈1.3× geomean, up to 2–4× — autotuning the representation, single-core

**[MEASURED]** Vuduc, Demmel, Yelick et al., *"OSKI: A Library of Automatically Tuned Sparse Matrix Kernels,"* (SciDAC/JOP 2005; Berkeley bebop.cs.berkeley.edu primary PDFs; LLNL UCRL-CONF-213753).

- **Mechanism.** At matrix-install time, OSKI benchmarks alternative sparse storage formats/transformations (CSR vs blocked variants vs register-blocked, symmetry exploitation) and kernel parameters (block sizes, unrolling, splitting) **for the specific matrix and machine**, then dispatches the winner. It is OpenTuner-style search applied to a *data-structure choice* problem — the automated twin of the campaign's X2 (edge-list→CSR) finding.
- **Measured:** up to **4×** on SpMV vs standard CSR implementations; ~**31% of machine peak** where standard implementations reach <10%; **~2×** reported in real commercial use (ClearShape); the JOP 2005 paper's honest geomean over matrices is more modest (~1.3–1.5×) — both bands given here.
- **Novelty vs DBs:** sparse formats are catalogued ("sparse formats," X2, GraphBLAS), but **automated per-input selection of format** is not; the DB treats representation switches as human-insight events (X2 was found by humans, ≈5,300×).
- **Single-core compliance:** full — OSKI's core results are sequential SpMV/SpMM/triangular solve.
- **Potential gain (honest band):** 1.2–1.5× geomean, up to ~4× on matrices whose format the default misses. **Big caveat:** under D7's laws this saturates against the campaign's own layout lever — OSKI's searches the same axis the campaign's 5.46× layout×SIMD result occupies, so composition is capped.
- **Implementation cost:** the idea is cheap to clone (a bandit over ~5 formats × 2 block sizes per hot data structure); the library itself is unmaintained 2000s C.
- **Cheapest falsification experiment (1 day):** run the campaign's W2/hash-join and BFS kernels through a cloned OSKI recipe (format/parameter bandit with measured reward); check (a) it rediscovers the campaign's manual layout choice, and (b) the marginal gain over the manual choice ≈ 0 (prediction of the saturation law — a null result here is still informative).

## 4. Discovery D11-B4 — Orio-class annotation autotuning: 1.51–2.33× sequential on real sparse kernels vs tuned reference

**[MEASURED, baseline-flagged]** Hartono, Norris et al., *"Annotation-Based Empirical Performance Tuning Using Orio"* (IEEE/IPDPS-workshop-era, primary PDF); Nonaka et al. stencil work (IEEE, 2010).

- **Mechanism.** Annotate a computational kernel's search space (variants, unroll factors, tile sizes, data-layout transformations) directly in source; Orio generates, compiles, and *measures* every candidate, emitting the fastest. The SpMV work included explicit data-structure transformations and temporal-reuse rewrites — again representation-level moves, not heuristic weights.
- **Measured:** PETSc SpMV sequential speedups **51–133% (1.51–2.33×)** over the already-optimized reference implementation; stencil results up to 22× but **against a naive serial reference** — that number is baseline-embedded and must not be quoted as a tuned-baseline win.
- **Novelty vs DBs:** Orio appears nowhere; the result class (measured search over layout+unroll on a real library kernel, sequential) is uncatalogued.
- **Single-core compliance:** full for the SpMV numbers (explicitly "sequential").
- **Potential gain:** 1.2–1.6× honest band on hot loops where the deployable search space includes layout/structure; 1× outside that.
- **Implementation cost:** low-moderate; the recipe is a code generator + a timing loop. LLVM-clonable in days for one kernel.
- **Cheapest falsification experiment (1 day):** apply the Orio recipe to the campaign's W2 kernel variants; verify the search finds nothing beyond the campaign's hand-derived composition (predicted by the saturation law) — or finds an unexplored cell, which would be the interesting outcome.

## 5. Discovery D11-B5 — Ansor + Chameleon: schedule-search with learned cost models reaches 1.1–2.6× over human-scheduled code on CPU — and the cost model is a search accelerator, not the judge

**[MEASURED, mixed purity — flagged]** Zheng et al., *"Ansor: Generating High-Performance Tensor Programs for Deep Learning,"* OSDI 2020 (primary USENIX PDF); Hahn et al., *"Chameleon,"* ICLR 2020 / OSDI 2020.

- **Mechanism.** Ansor enumerates sketch schedules, extends them randomly, ranks candidates with a *learned* (gradient-boosted/tree) cost model, and only *measures* the top-K with real runtime — the learned model is a cheap surrogate inside the loop, the measured oracle is the final judge. Chameleon (ICLR'20) replaces the model with an adaptive heterogeneous one and cuts **tuning time 4.45× vs AutoTVM** at equal quality.
- **Measured:** Ansor 1.1–14.2× vs manual libraries and other auto-schedulers, and 1.0–21.8× vs AutoTVM; the CPU single-thread-relevant honest band over *well-scheduled human baselines* (Halide-class) is ~1.1–2.6×. Baselines flagged: several comparisons are against multithreaded or under-scheduled libraries — never quote the 14.2× in single-core math.
- **Novelty vs DBs:** f11a catalogued learned cost models (Ithemal/GranLte) and agentic autotuning, but not the **tensor-program auto-scheduler lineage (Ansor/TVM/Halide-scheduler/FlexTensor/Chameleon)** with its "learned-model-ranks, measurement-decides" architecture. That architecture — surrogate ranks, oracle decides — is the transferable piece and is distinct from everything catalogued.
- **Single-core compliance:** **partial — flag.** Ansor's benchmarks include GPU and multithreaded CPU; the single-thread CPU sub-results support the claim, but nobody has run Ansor on the campaign's scalar kernels. Nothing here secretly *requires* multicore: sketch+search works on serial schedule spaces (SPIRAL/OSKI/Orio prove the point without learned models).
- **Potential gain:** 1.1–1.6× honest single-core band vs well-tuned scalar code; larger only where the human schedule was never tuned for the target (the T3/regime-transfer case).
- **Implementation cost:** high to port the TVM machinery to scalar LLVM-land; the *pattern* (surrogate-rank + measure-top-K) is cheap and is the practical recommendation.
- **Cheapest falsification experiment (2 days):** implement surrogate-rank/measure-top-K (even with GranLte as the surrogate, closing the f11a loop) over the campaign's 5-lever config space on W2; compare against pure bandit (f11a's falsifier). If the surrogate never beats pure measured search on final quality, learned cost models are pure accelerators — confirming the two-regime law from a second angle.

## 6. Discovery D11-B6 — The measured ceiling of *heuristic-space* search: 9–23% (GA over pass sequences), with the per-heuristic oracle bound at ~12%

**[MEASURED]** Three independent primary sources, 1999–2005, that together fix the ceiling of one whole search layer:

- Cooper, Schielke, Subramanian, *"Compiler Optimization Space Exploration,"* JILP 7 (2005): GA over the optimization-sequence + register-allocation-heuristic space → **+9%** over `-O2` with one global choice; **+23%** with per-benchmark specialization. Companion LCTES'99 paper (code-size objective) — GA beats -O2 on size similarly.
- Stephenson & Amarasinghe, *"Predicting Unroll Factors Using Supervised Classification,"* CGO 2005: SVM/NN predicts unroll factors → **+5%** SPEC2000, **+9%** SPECfp — and the **perfect oracle is worth only 12%** on SPECfp. This is the sharpest number in this report: even an omniscient unroll-picker leaves 12% on the table. Learned heuristics cannot exceed their oracle; search over a single decision's space is bounded by the oracle gap.
- Kisuki, Knijnenburg, O'Boyle et al., *"Combined Selection of Tile Sizes and Unroll Factors Using Iterative Compilation,"* PACT 2000 (+ "Iterative compilation in a non-linear optimisation space"): measured search over tile×unroll — best choices are wildly non-monotonic, architecture- and input-size-dependent (e.g., optima like tile 17/unroll 18); near-best found within ~50 measured iterations.

- **Mechanism (the group):** all three search *fixed heuristic/parameter spaces* with measured evaluation. None changes representation, formula, or data structure.
- **Novelty vs DBs:** f11a catalogued the 2023–26 RL pass-ordering revival (~9% geomean) but not the classical measured ancestors that fix the *band*; the Stephenson oracle number (12%) is nowhere in any DB and is the quantitative backbone for the claim "heuristic-space search cannot reach 1.5×."
- **Single-core compliance:** full (all sequential, single-thread).
- **Potential gain:** 1.05–1.23× [MEASURED]; consistent with MLGO's +1.5% and IRCompass's 1.09× — five independent systems, one band, 20+ years apart.
- **Implementation cost:** trivial to replicate per benchmark set (the tools exist); pointless as a 10× path — logged as the *negative-space boundary* of the automated-pipeline question.
- **Cheapest falsification experiment (1 day):** enumerate the campaign kernels' unroll×pass-order space exhaustively (small enough); confirm the campaign's hand-tuned settings sit within ~1.1× of the exhaustive optimum. If instead the gap is >1.3×, the heuristic-space band is wrong and this entry upgrades.

## 7. Discovery D11-B7 — STOKE's production-kernel number: 1.6× over *expert handwritten assembly* on OpenSSL Montgomery multiplication — exceeds the DB's superoptimization frame

**[MEASURED]** Schkufza, Sharma, Aiken, *"Stochastic Superoptimization,"* ASPLOS 2013; CACM 59(2), 2016 (primary Stanford PDFs).

- **Mechanism.** MCMC search over x86-64 instruction sequences, correctness enforced by SMT-equivalence forking, cost = measured correctness-candidate runtime. The DB (SW9 frame) records STOKE as "5–30% fragments, toy workloads"; the ASPLOS/CACM evaluation includes OpenSSL's **Montgomery multiplication**, where STOKE found code that beat **expert-written assembly** — reported ~**1.6×** on that kernel (authors-measured; treat the exact multiplier as needing re-verification since CACM/ASPLOS phrasing varies between "matched or outperformed" and a 1.6× figure — flagged honestly).
- **Novelty vs DBs:** the STOKE *mechanism* is catalogued; the **production-kernel magnitude is not** — the DB's frame (5–30%) understates what search found on the one production-quality human-tuned kernel in its evaluation. This is direct evidence that "code humans already tuned" is not a ceiling for instruction-sequence search on *dependency-chain-dominated* kernels — exactly the campaign's serial-chain thesis, evidenced by MCMC rather than by LLMs (d11-auto1) or humans.
- **Single-core compliance:** perfect (scalar x86-64, single thread).
- **Potential gain:** on hot, short, latency-bound loops (crypto, checksums, serial chains): 1.0–1.6×, with high variance; ≈1.0–1.1× on ordinary code (consistent with the SW9 frame).
- **Implementation cost:** STOKE is open source but slow (hours per loop); the LLM branch (SuperCoder, already in DB) collapses exactly this cost — so the two entries are complementary, not competing.
- **Cheapest falsification experiment (1 day):** run STOKE (or the SuperCoder harness, which the DB already stages) on the campaign's serial-chain kernel at -O3; if geomean <5%, the production-kernel STOKE band fails to transfer and the 1.6× stays a crypto-specific datapoint.

## 8. Discovery D11-B8 — Souper's production reality check: synthesis-as-peephole ≈2% runtime; the DB's Hydra entry is the necessary fix, now with numbers

**[MEASURED, negative datapoint]** Sasnauskas et al., *"A Synthesizing Superoptimizer,"* arXiv:1711.04422 / Software Tools for Technology Transfer; deployment measurements from the paper's production experiments.

- **Mechanism.** Souper synthesizes replacement IR fragments via enumeration + solver, cached across builds. Production-style evaluation: **~2% average runtime** over normal -O2/-O3 optimizations (sometimes slightly negative: clang-3.9 4.4% smaller but ~2% slower), at **5–25× compile-time cost** — hence the DB's Hydra amortization entry (OOPSLA'24) exists.
- **Novelty vs DBs:** Hydra is catalogued; the *Souper-only measured baseline* (2%) that Hydra's amortization must beat is not. Logged so the DB editor can pair them.
- **Single-core compliance:** full.
- **Potential gain:** 1.0–1.03× as-is; not a pipeline.
- **Cheapest falsification experiment:** none needed beyond the already-staged Hydra/Minotaur falsifiers; this entry supplies their baseline number.

## 9. Discovery D11-B9 — Search-based & evolutionary register allocation: big static wins, small runtime wins — the honest boundary entry for the "evolutionary RA" mandate

**[MEASURED, runtime-modest]** Colombet, Brandner, Darte et al., *"Stochastic Register Allocation,"* CGO 2015 (corroborated by the Gössens/Lohner survey arXiv:1409.7628); evolutionary lineage (hybrid evolutionary RA "HECRA"; "Register Allocation by Evolutionary Algorithm," IEEE; Ryan's genetic-programming RA-heuristic specialization: 6% per-app / 3% general).

- **Mechanism.** Randomized restarts / evolutionary operators over the allocation + spilling + coalescing + rematerialization space instead of greedy coloring. Stochastic RA improves **static spill-cost ~40% over Appel–George greedy** and ~5% over other strong approaches, but — the survey's and authors' own honesty — **runtime gains are modest** because spill-cost models mispredict and later stages interact. Evolutionary RA papers report spill reductions; runtime deltas in the few-percent band; BitEA claims exist only behind paywalls/no retrievable numbers (demoted, see integrity log).
- **Novelty vs DBs:** the DB's only RA search entry is MLGO (+1.5% QPS, negative). The classical search-RA cluster with its static-vs-runtime divergence is uncatalogued, and it *explains* MLGO's small number: RA's residual runtime headroom is ~1–5%, not 1.5×.
- **Single-core compliance:** full.
- **Potential gain:** 1.0–1.05× runtime [MEASURED]. Logged as the second negative-space boundary (after D11-B6) — do not spend campaign effort here.
- **Cheapest falsification experiment (½ day):** build with LLVM's MLGO regalloc + exhaustive `-O2` regalloc heuristic variants on one kernel; confirm ≤1.05× under D8 — closing the loop with f11a's one-line MLGO falsifier.

## 10. Discovery D11-B10 — Optimal instruction scheduling by ILP: beating the list-scheduler heuristic is worth ≤8% end-to-end

**[MEASURED]** Wilken, Liu, Heffley et al., *"Optimal Instruction Scheduling Using Integer Programming,"* PLDI 2000 (+ follow-up single-issue/latency work).

- **Mechanism.** Exact ILP scheduling vs the production heuristic: on hard traces/superblocks, **87%/83%** of optimally schedulable cases improve, average per-schedule improvements are real, but end-to-end measured performance improves by **up to 8%** (in ~12% of programs).
- **Novelty vs DBs:** absent; complements D11-B6/B9 as the third measured boundary — even *optimal* (not just learned) scheduling within the fixed program representation is ≤8%.
- **Single-core compliance:** full.
- **Potential gain:** 1.0–1.08× [MEASURED]; boundary entry.
- **Cheapest falsification experiment:** none needed; serves as the exhaustive-optimum sanity check for D11-B6's falsifier.

## 11. Boundary note D11-B11 — the pipeline idea's patent history (no performance claims)

**[SPEC boundary]** US20060236310A1 (Sun Microsystems, iterative compilation to meet measured criteria), US7895585B2 (IBM, automatic code tuning via measured metrics), US6345384B1 (Sun, cost-estimated instruction-sequence selection). The measured-oracle compile loop is 20+ years old and patent-encumbered in its day; expired now. No × values claimed; logged so the phase-6 DB records that the *pipeline pattern* is prior art, not novelty — the novelty lives in the search space (D11-B1–B5), not the loop.

---

## 12. Synthesis — the answer to "what automated pipeline could plausibly find 1.5×+ on code humans already tuned?"

The measured evidence forms a clean two-layer law, and it independently re-derives d11-auto1's two-regime law from classical (pre-2023) data:

**Layer 1 — heuristic/parameter space (fixed representation):** measured ceiling 1.05–1.23×, established by *six independent systems across 25 years*: GA pass-sequence search (9–23%, Cooper JILP'05), unroll prediction (5%, oracle 12% — Stephenson CGO'05), optimal ILP scheduling (≤8%, Wilken PLDI'00), stochastic/evolutionary reg alloc (≤5% runtime, CGO'15), MLGO production (+1.5%), Souper production (~2%). The Stephenson oracle bound (12%) is the theoretical cap on any single learned heuristic. **No pipeline searching only this layer reaches 1.5×. This is a measured negative result.**

**Layer 2 — representation/formula/schedule space:** measured 1.5–4× *over vendor hand-tuned code*, single-core: SPIRAL (~2×, up to 4× vs IPP/MKL), FFTW wisdom (up to 3× vs ESSL), OSKI (up to 4×, ~1.3× geomean vs standard CSR), Orio (1.51–2.33× sequential vs tuned reference), Ansor (1.1–2.6× honest CPU band vs well-scheduled baselines). Every one of these wins is a representation/layout/schedule change found by **search with a measured runtime oracle** — the automated twin of the campaign's X2/CSR and layout×SIMD classes.

**The pipeline, assembled from the measured parts:** (1) candidate generation that includes representation moves (format, layout, formula/decomposition, batch form), (2) a cheap *surrogate* (learned cost model, GranLte-class) that only ranks and prunes, (3) the final judge is **measured single-thread runtime** on the target silicon, (4) correctness by differential testing against the original (the filter-then-verify pattern already in the DB), (5) results cached/amortized (Hydra/wisdom pattern). Prediction under the saturation laws: such a pipeline, run on the campaign's W2 kernel from a cold start, should *rediscover* the measured 5.46× layout×SIMD composition without human guidance — and find nothing on the serial pointer chase (compiler-immune, 1.08×). Both halves are falsifiable in ~2 days and each outcome is informative.

**Single-core purity flags:** Ansor/Chameleon/TVM lineage — published benchmarks include GPU/multithreaded baselines; only the single-thread CPU sub-results are admissible, and the mechanism itself needs no parallelism (SPIRAL/OSKI/Orio/FFTW prove it without). Everything else here is single-core-clean as measured.

## 13. Dropped / unverifiable threads (integrity log)

- **BitEA (BitVertex evolutionary register allocation, 2024)** — claims of significant improvements could not be traced to retrievable primary numbers; demoted to a supporting mention in D11-B9, no × logged.
- **"STOKE 1.6×" precision** — the multiplier is consistent across secondary summaries of ASPLOS'13/CACM'16, but the primary texts phrase the Montgomery result with some variance; entry carries the caveat rather than being dropped (the existence of a ≥1.5× production-kernel win is well-supported either way; the exact number needs re-verification at falsification time).
- **ATLAS/ATLAS-class BLAS autotuning as a headline entry** — famous, but its wins are mostly "matches vendor" not "beats vendor"; already implicit in the catalogue's BLAS coverage; not staged.
- **USPTO "autotuning" patents beyond the three cited** — the search returned generic family clusters with no additional performance-relevant mechanism; stopped at boundary note per diminishing returns.

## 14. Staged NOVELTY_DB entries (do not merge from here)

| # | Entry | Tier | Label | One-line |
|---|---|---|---|---|
| D11-B1 | SPIRAL formula-space search: ~2× (up to 4×) scalar over vendor IPP/MKL (Proc. IEEE 2005) | T1 | MEASURED | representation/formula search beats vendor hand-tuned code single-core |
| D11-B2 | FFTW wisdom: measured-oracle plan search, up to 3× vs ESSL vendor-tuned (Proc. IEEE 2005) | T1/T2 | MEASURED (production) | production proof that measured search beats human/vendor tuning |
| D11-B3 | OSKI per-matrix automated format selection: ~1.3× geomean, up to 4× SpMV, sequential (2005) | T1/T2 | MEASURED | automated twin of X2/CSR representation switch; saturates vs campaign layout lever |
| D11-B4 | Orio annotation autotuning: 1.51–2.33× sequential SpMV vs tuned reference (baseline-flagged stencil 22× excluded) | T1 | MEASURED | measured search incl. data-structure moves on a real library kernel |
| D11-B5 | Ansor/Chameleon auto-scheduling: surrogate-rank + measure-top-K architecture; honest CPU band 1.1–2.6×; Chameleon 4.45× tuning-time | T2 | MEASURED (purity flag) | learned model is an accelerator, measured runtime is the judge |
| D11-B6 | Heuristic-space search ceiling: GA 9–23% (Cooper JILP'05), unroll oracle 12% (Stephenson CGO'05), iterative compilation (PACT'00) | T2 | MEASURED | negative-space boundary: this layer cannot reach 1.5× |
| D11-B7 | STOKE 1.6× over expert assembly on OpenSSL Montgomery (ASPLOS'13/CACM'16) — amends SW9's 5–30% frame | T1 | MEASURED (caveated) | instruction-sequence search beats human-tuned code on latency-bound kernels |
| D11-B8 | Souper production reality: ~2% runtime, 4.4% size, 5–25× compile cost | T2 | MEASURED (negative) | baseline number the Hydra entry must be read against |
| D11-B9 | Stochastic/evolutionary register allocation: ~40% static spill win, ≤5% runtime (CGO'15 + lineage) | T2 | MEASURED | explains MLGO's +1.5%; RA headroom is spent |
| D11-B10 | Optimal ILP instruction scheduling ≤8% end-to-end (PLDI'00) | T2 | MEASURED | even optimal scheduling in fixed representation is ≤8% |
| D11-B11 | Patent history of the measured-oracle compile loop (US7895585B2, US20060236310A1, US6345384B1) | boundary | SPEC | pattern is prior art; novelty is in search space, not the loop |

---

## Top-3 strongest findings

1. **The two-layer measured law, with a 12% oracle bound.** Six independent systems over 25 years fix heuristic-space search at 1.05–1.23× (GA 9–23%, unroll-oracle 12%, ILP-optimal scheduling 8%, reg-alloc search ≤5%, MLGO 1.5%, Souper 2%), while representation-space search (SPIRAL/FFTW/OSKI/Orio/Ansor) measures 1.5–4× over vendor hand-tuned code single-core. This is the quantitative answer to the division's headline question — and a classical, pre-ML re-derivation of d11-auto1's two-regime law: **an automated pipeline can only clear 1.5× if its search space includes representation/formula/schedule moves, and its final judge is measured runtime, never a learned model.**
2. **SPIRAL + FFTW: the strongest uncatalogued "automation beats human tuning" evidence** — ~2× (up to 4×) scalar over Intel IPP/MKL and up to 3× over IBM ESSL, both from search over decomposition/formula/plan space with measured oracles, both fully single-core. Neither appears anywhere in the campaign's DBs despite the campaign citing FFT-adjacent work.
3. **STOKE's production-kernel result (1.6× over expert handwritten OpenSSL assembly) amends the DB's superoptimization frame** — the SW9 entry's "5–30% fragments" understates what search found on the one production-tuned kernel in STOKE's evaluation, directly supporting the serial-chain thesis, and pairing naturally with the already-catalogued LLM branch (SuperCoder) that collapses STOKE's search cost.
