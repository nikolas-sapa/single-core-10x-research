# P7-comp2 — PGO/BOLT, e-graph equality saturation, and polyhedral successors (2024–2026): measured end-to-end single-core results

**Worker:** P7-comp2 (Phase 7, worker 2 of 6, frontier: compilers)
**Date:** 2027-01-01
**Question assigned:** PGO+BOLT production results; e-graph/egglog equality saturation on hot loops; polyhedral (Polly-successor) restructuring — measured end-to-end single-core gains on real programs, not microbenchmarks.

**Method:** 10 web searches plus primary-source verification (LOOPer abstract fetched directly from arXiv; Foresight CC'26 PDF downloaded and read in relevant sections). No numbers invented; every figure below carries its source and grade. Nothing was measured on our silicon.

---

## Deconfliction header (read first)

Already covered at mechanism level by the campaign — **not re-researched here**:

- **PGO/BOLT/Propeller production results**: D5C2-5 (AutoFDO ceiling, six fleets), D5W5-1 (code-layout family, BOLT 52.1% flag), and decisively the **P7-os1 report**, which already answered the stacked-pipeline question with the PostgreSQL PGO+LTO+BOLT measurement (+5.5–12% over -O3) and the rule that every >20% post-link claim is a non-PGO-baseline artifact. This leg of my assignment is closed at mechanism level; I log only the 2024–2026 delta (entry P7C2-1).
- **E-graph machinery**: D5C2-2 (ROVER, sketch-guided eqsat), D5C2-3 (eggcc/RVSDG, statewalk 520× extraction, "empty quadrant" verdict voided), D11E-1/4/8 (pulse-superopt, LPO, Chompy/EquiForge). Extraction and rule discovery are catalogued. **Not covered anywhere** (grep-verified): production *deployment* of e-graphs and its measured end-to-end effect (Cranelift aegraph — zero hits for "Cranelift"), and the 2025–26 egglog/MLIR application line (DialEgg, Foresight/LIAR). Those are entries 2–3.
- **Polyhedral**: D5C2-4 logged the SCoP/affine domain wall as NEGATIVE for the campaign. Not logged anywhere: the measured post-Polly successor systems (Polygeist's sequential result, LOOPer, LOOPRAG) nor Polly's own 2025 maintenance collapse — the concrete answer to "what succeeded Polly". Entries 4–5 cover these.

Scope statement per campaign rules: the PGO+BOLT leg being covered at mechanism level, I took the nearest uncovered subtopics — (a) the 2024–26 production delta, (b) end-to-end eqsat *results* (not machinery), (c) the measured polyhedral-successor landscape.

---

## P7C2-1 — 2024–2026 production delta: CSS-PGO closes most of the sampling-vs-instrumentation gap; BOLT matures on AArch64; naive PGO defaults can regress

- **Mechanism / findings:**
  1. Meta's CSS-PGO (context-sensitive sampling + pseudo-instrumentation, upstreamed as LLVM `-csspgo`) recovers **>60% of the gap between AutoFDO and full instrumentation**, worth **+1–5% on top of AutoFDO** on production datacenter services (He/Yu/Wang, LLVM devmtg 2024 talk + preprint).
  2. LLVM devmtg 2025 carried a dedicated **BOLT-on-AArch64 tutorial** (profile → relayout → validate workflow, compared against Propeller/AFDO/CS-PGO/temporal-PGO families), plus a talk on an LTO+PGO+BOLT AArch64 clang build in which **default settings regressed some applications** — profile quality, not tool choice, is the binding variable.
  3. A 2025 PGO landscape survey (arXiv:2507.16649) consolidates the adoption story (AutoFDO at Google: 8× more FDO users, doubled cycles in FDO-optimized binaries).
- **Novelty vs DB:** the CSS-PGO delta and the "default flags can regress" caveat are absent from the DB (no CSSPGO hits). The AutoFDO ceiling itself is already D5C2-5.
- **Evidence class:** [MEASURED, vendor production + preprint; each number single-source].
- **Single-core judgment:** fully single-core-relevant (layout, inlining, devirtualization on the hot path). **No new headroom**: the delta sits inside the os1 stacked band and explains why fleets cluster at its low end.
- **Honest band:** +1–5% incremental over an existing AutoFDO build; no regime where this lane alone exceeds ~1.25× over a fair non-PGO baseline (re-confirms the os1 verdict with 2024–26 evidence).
- **Cheapest falsification (½ day):** build one W2 kernel with `-fprofile-sample-use` (perf-derived profile) vs `-fprofile-generate/-use` (instrumented) on our silicon; prediction: instrumented ≥ sampled by 0–5%, both ≤ ~15% over -O3 — matching the gap-closure claim.

## P7C2-2 — Equality saturation reached *production* (Cranelift aegraph): measured end-to-end effect ≈ 1.0× runtime — eqsat ships as architecture, not as speed

- **Mechanism:** Cranelift (Bytecode Alliance; ships in wasm runtimes, Firefox/WASI paths, optional rustc backend) rebuilt its entire mid-end around an **acyclic e-graph ("aegraph")**, replacing GVN and the pre-legalizer peephole with one rule-based rewrite + extraction pipeline (accepted RFC #27, mainlined 2023–2024; retrospectively described in cfallin's 2026 blog "The acyclic e-graph"). This is the first full production mid-end built on equality saturation.
- **Measured result (first-party):** code-quality **parity** with the old pipeline (all previous optimizations reproduced); compile time ~1–5% slower overall (SpiderMonkey ~1% slower compile; bz2 ~15% faster compile); **runtime gains attributable to the e-graph itself: none demonstrated** — the author states the multi-value representation "may not yet provide significant performance benefit... doesn't hurt much", with modest results so far on the Sightglass suite.
- **Novelty vs DB:** zero hits for Cranelift/aegraph. This is the missing *production* datapoint for the e-graph line (D5C2-2/3 are research-grade): a full eqsat mid-end ships today, on real programs, with an end-to-end runtime delta of ~1.0×.
- **Evidence class:** [MEASURED, production, first-party engineering blog + accepted RFC].
- **Single-core judgment:** fully single-core (scalar mid-end, no parallel assumptions). Its value is unification, verifiability (individually checkable rules — the substrate for the D5C2-2 certificate pattern and LPO-style rule discovery), not speed.
- **Honest band: 1.0× runtime (0.98–1.05× plausible tail); compile time −1…−5%.** Do not credit eqsat itself with speedups that later *synthesized rules* might buy — that belongs to the rule-discovery line (D11E).
- **Cheapest falsification (1 day):** build one Sightglass/Criterion hot kernel with the e-graph mid-end disabled vs enabled (legacy paths retained in-tree), sink-verified runtime; prediction ≤ ±2%.

## P7C2-3 — The 2025–26 eqsat-on-loops line (DialEgg, Foresight/LIAR): end-to-end wins appear only when eqsat's output is handed to a tuned library — eqsat acts as a *representation-switch finder*, not a code optimizer

- **Mechanism:**
  - **DialEgg** (Zayed & Dubach, CGO 2025 companion): dialect-agnostic MLIR optimizer driven by egglog rewrite packs; reported ~**1.14–1.20×** over its MLIR baseline — **unverified-exact** (paywalled PDF; single search-synthesis source); flagged, not banked.
  - **Foresight** (Van der Cruysse, Zayed, Peng, Dubach — CC 2026; **primary PDF read**): a parallel/customizable eqsat engine. Its headline numbers (geomean ~16× faster saturation; "1.7× stencil2d / 2.6× 80mm") are **engine saturation-speed and parallel-scaling numbers, not generated-code gains** — a search-synthesis claim to the contrary was corrected against the primary. Foresight's runtime evaluation reimplements **LIAR** (idiom recognition over PolyBench kernels): eqsat recognizes that e.g. 2mm composes to gemm/transpose/memset and **replaces the loops with BLAS library calls**. Run-time gains (Fig. 9) therefore come from the library/representation switch; the eqsat machinery itself "consistently matches or slightly outperforms" the baseline, and alternative strategy encodings (SymPy-style vs Isaria-style) *time out or regress* on different kernels.
- **Novelty vs DB:** zero hits for DialEgg, Foresight, LIAR. First end-to-end (not machinery-level) answer to "does eqsat pay on hot loops?": directly **~1.0–1.2×**; total gain bounded by the value of the representation/library switch it discovers — which is the campaign's X2/C2 representation-switch lane, with eqsat as a cheap search substrate.
- **Evidence class:** [ACADEMIC] (Foresight: primary read; DialEgg: flagged single source).
- **Single-core judgment:** yes — sequential PolyBench kernels, CPU BLAS in LIAR's evaluation; Foresight's parallelism is compile-time only. The literature contains no evidence of eqsat *codegen* beating LLVM on single-threaded hot loops; its demonstrated role is detection, after which algorithm-lane mechanisms (CSR switch, perfect hashing, work deletion) carry the gains.
- **Honest band:** direct codegen 1.0–1.2×; total gain = the discovered switch's worth, never multiplied with it (same mechanism; campaign composition laws).
- **Cheapest falsification (1 day):** run DialEgg (open source) on `probe_chain`-class and one stencil kernel, rules on/off, sink-verified. Prediction: pointer/irregular loops unchanged (≤2%); affine stencils within ~1.2× of MLIR -O3.

## P7C2-4 — Polly is collapsing; the measured successors are MLIR-raised and learned-schedule systems — all still affine-gated, so D5C2-4's wall stands

- **Polly's decline (verified from upstream records):** `PolyhedralInfo` removed Oct 2025 (LLVM Weekly #616); legacy-PassManager decoupling tracked in llvm-project issue #82046; ScopPass infrastructure removed in the Polly 23 release notes. Polly is being *reduced*, not succeeded in-tree; action moved to MLIR-based and learned systems.
- **Polygeist** (Moses et al., PACT 2021; the campaign already uses its toolchain for the E3.0 census, but its measured gains were never logged): raising C to MLIR yields **geomean 2.53× sequential on PolyBench, vs Polly 1.41× and Pluto 2.34×**. Caveat: all baselines are polyhedral baselines; this is **not** 2.53× over a fair -O3 stack (not isolated in the abstract; must not be read that way).
- **LOOPer** (Benyamina et al., arXiv:2403.11522; abstract fetched directly from arXiv): learned deep-cost-model polyhedral autoscheduler extending coverage to non-rectangular iteration domains and multi-nest programs; **geomean 1.84× over Tiramisu and 1.42× over Pluto on PolyBench**, single-threaded execution.
- **LOOPRAG** (ASPLOS'26, arXiv:2512.15766; LLM+RAG loop-transform search): vs **Clang-Polly: 0.78× on PolyBench and 0.72× on TSVC — i.e. it loses to Polly** on the standard suites; its 5.48× average is on the authors' own LORE suite, and its "up to 11–14× vs base compilers" is the familiar weak-baseline artifact. A clean confirmation of the campaign's baseline-honesty law inside the LLM-for-loops class.
- **Novelty vs DB:** Polygeist's measured gains, LOOPer, LOOPRAG, and the Polly-decline timeline: all zero hits.
- **Evidence classes:** Polly decline [MEASURED, upstream records]; Polygeist [ACADEMIC, peer-reviewed, author-reported]; LOOPer [ACADEMIC, abstract-verified, author-reported]; LOOPRAG [ACADEMIC, venue-listed, including its own negative cells].
- **Single-core judgment:** all sequential results are single-core-relevant **on affine code only**. E3.0 already established the campaign's hot workloads (pointer chases, hash probes) are non-affine by construction — no schedule expresses `next = *next` — and pointer-heavy programs spend their time there. These systems fight over Polly's original island with better schedulers; the campaign frontier is untouched.
- **Honest band:** on PolyBench-class affine code, ~1.4–2.5× over polyhedral baselines (not over -O3; vs -O3 expect the historical Polly-class ~1.2–2× on the affine subset). On campaign/irregular workloads: **1.0×** (zero SCoPs, no effect).
- **Cheapest falsification (½ day; D5C2-4's designed falsifier plus one arm):** Polygeist→polyhedral pass over the W2 kernels; prediction: zero SCoPs in `probe_chain`-class loops, <5% SCoP coverage suite-wide. Add one arm: LOOPer on the affine subset vs plain `-O3 -march=native` to pin the fair-baseline gain.

## P7C2-5 — Cross-leg synthesis: the honest 2024–2026 ceiling of the whole compiler lane, stacked, on real programs

- Every leg of the assignment now has an end-to-end number, and they do **not** compose near an order of magnitude:
  - PGO+LTO+BOLT stacked on real large programs: **1.10–1.25×** (P7-os1's measured PostgreSQL stack + D5C2-5's fleets; the 2024–26 delta of P7C2-1 sits inside this).
  - Equality saturation, production (Cranelift) and research (eggcc, DialEgg, Foresight/LIAR): **~1.0× direct**; payoff routes through discovered representation/library switches, i.e. through the algorithm lane.
  - Polyhedral successors: 1.4–2.5× over polyhedral baselines on affine-only synthetic suites; **1.0× on campaign workloads** (D5C2-4 wall + E3.0 census: pointer-heavy programs have few loops, all the time).
- Composition honesty: polyhedral gains apply only to the affine time-slice (small in campaign workloads); the PGO layer applies everywhere but is ≤ ~1.25×; the axes barely overlap (layout/inlining vs loop transformation). A Max/subset-additive view, not a product: the full compiler lane on real single-threaded programs lands at **≈ 1.15–1.45×** over a fair -O3 baseline, with the top of the band only on affine-loop-heavy code. The 10× question is not alive in this lane — consistent with the campaign's algorithm-first verdict (X2, C2, rt-c5) and the serial-pointer compiler-immunity result (1.08×).
- Evidence class: [MODEL] composed from the MEASURED/ACADEMIC entries above plus the campaign's measured E3.0 census.

## Dropped claims (disclosed, not cited above)

1. *"rustc merged a new e-graph-based MIR peephole optimizer in 2025"* — no primary merged-PR record found; dropped. Cranelift's aegraph carries the production-eqsat point alone.
2. DialEgg's exact "1.14–1.20×" — single search-synthesis source; ACM PDF paywalled; retained only under an explicit unverified-exact flag, never banked.
3. "Eqsat reaches 95.34% of LLVM code size / 20× faster than auto-tuning" — surfaced in one synthesis with no locatable primary; dropped.
4. "Foresight achieves 1.7×/2.6× application speedups" — falsified by primary-source read (engine saturation speeds, not generated-code runtime); corrected in P7C2-3.
5. Any multiplication of eqsat gain × discovered-library-switch gain (same-mechanism double-count, forbidden by campaign composition laws).
6. BOLT-vs-Propeller "Search 4%/3%" pairing — already dropped by P7-os1; not reintroduced.

## TOP-3 findings for the 10× single-core question

1. **The production eqsat existence proof is a null result for speed** (P7C2-2): a full e-graph mid-end ships today in Cranelift and buys ~1.0× end-to-end. Its demonstrated value is *detecting that a hot loop is a known computation* (LIAR→BLAS), which routes the payoff through the campaign's representation/algorithm lane — the cheapest 10×-adjacent use of eqsat is as a detector feeding the T2/algorithm portfolio, not as an optimizer.
2. **The polyhedral successor generation (Polygeist 2.53×, LOOPer 1.42–1.84× — both vs polyhedral baselines on PolyBench) fights over an island the campaign's workloads are not on** (P7C2-4 + D5C2-4): affine-only, with LOOPRAG's 0.72–0.78× vs Polly as a fresh out-of-suite warning. Band on campaign workloads: 1.0×.
3. **The entire 2024–2026 production compiler stack tops out at ≈1.10–1.25× stacked over fair baselines** (P7-os1's measured PostgreSQL stack + D5C2-5's fleets, corroborated by the 2024–26 CSS-PGO delta and the 2025 AArch64 work) — with a new caveat: naive PGO/BOLT defaults can regress; profile quality (context-sensitive sampling) is the binding variable, not tool choice.

## Sources

- CSS-PGO: He/Yu/Wang, "Revamping Sampling-Based PGO with Context Sensitivity and Pseudo-Instrumentation" — LLVM devmtg 2024 slides (llvm.org/devmtg/2024-04/slides/Technical/He-Yu-Wang-Oh-RevampingSamplingBasedPGO.pdf) + preprint (htyu.github.io). PGO landscape survey: arXiv:2507.16649.
- BOLT on AArch64 tutorial, LLVM devmtg 2025: llvm.org/devmtg/2025-10/slides/tutorials/mpeis.pdf; session pages llvm.swoogo.com/2025devmtg (BOLT tutorial; AArch64 LTO+PGO+BOLT stack talk with default-flag regressions).
- Cranelift aegraph: bytecodealliance/rfcs #27 (accepted); cfallin.org blog "The acyclic e-graph" (2026); docs.rs/cranelift-egraph.
- eggcc: "Efficient Extraction for Effectful E-graphs", PACMPL/OOPSLA, doi 10.1145/3839530 (statewalk 520×, Bril parity) — already D5C2-3; re-verified here.
- DialEgg: doi 10.1145/3696443.3708957 (CGO 2025 companion; paywalled — figure flagged).
- Foresight: Van der Cruysse, Zayed, Peng, Dubach, "Parallel and Customizable Equality Saturation", CC 2026; primary PDF read (jonathanvdc.github.io/files/2026-cc-foresight.pdf).
- Polygeist: Moses et al., PACT 2021, c.wsmoses.com/papers/Polygeist_PACT.pdf (seq. 2.53× / Polly 1.41× / Pluto 2.34×, PolyBench).
- LOOPer: arXiv:2403.11522 (abstract fetched directly from arXiv; geomean 1.84× over Tiramisu, 1.42× over Pluto, PolyBench, single-threaded execution).
- LOOPRAG: arXiv:2512.15766 / doi 10.1145/3779212.3790182 (ASPLOS'26): 0.78× PolyBench, 0.72× TSVC vs Clang-Polly; 5.48× on LORE.
- Polly decline: LLVM Weekly #616 (Oct 2025, PolyhedralInfo removal); llvm-project issue #82046 (legacy-PM removal); polly.llvm.org Release Notes 23.0.0.
- Rust toolchain PGO/BOLT (pre-2024, corroborative only): rustc-dev-guide "Optimized build"; rust-lang/rust PR #112235.
