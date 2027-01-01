# P7-comp3 — Whole-program/link-time register reuse, interprocedural regalloc, calling-convention engineering: the call/ret + save/restore + spill cycle budget, priced

**Worker:** P7-comp3 · **Date:** 2027-01-01 · **Phase:** 7 (compilers frontier, worker 3 of 6)
**Assigned question:** how many cycles do real programs lose to call/ret, save/restore, and register spills that LTO-era toolchains fail to recover; what niche research (interprocedural regalloc, shrink-wrapping successors, stack-slot coloring) closes the gap; honest bands on real programs.

**Method:** 10 successful web searches (2 early 429s, backoff, recovered); primary sources fetched via search-result excerpts from upstream LLVM/GCC issue trackers, mailing lists, the GCC manual, and two fresh primary measurements (Igalia's Nov-2025 IPRA campaign; the July-2026 "register deprivation" experiment). No numbers invented; nothing measured on our silicon.

---

## 0. Deconfliction header — what is already logged, NOT re-logged here

| Existing entry | What it covers | This report's boundary |
|---|---|---|
| D11B-9 (phase6) | Stochastic/evolutionary regalloc: static spill cost −40% vs Appel–George but **runtime residual ≈1–5%**; MLGO +1.5% QPS | I do not re-derive the regalloc-headroom ceiling; my spill entries *corroborate it from a new direction* (per-spill marginal cost, ILP-optimal limits) |
| N-3 / D9H4 (phase5) | Register windows w/ hardware spill-fill (E2K/29K), Itanium RSE | I work only the **software/compiler** side; ISA affordances cited, not re-derived |
| d1-front4 return-prediction entry (phase6) | RSB/return prediction, band ≤1–2% general, >5% deep recursion | My call/ret accounting uses their framework; I do not re-log the RSB mispredict channel |
| D5C2-5, P7-os1, P7-comp2 | PGO/LTO/BOLT stacking, inlining-adjacent LTO wins (1.10–1.25× stacked) | I exclude inlining's indirect-call elimination; I price the *residue after inlining*: the call/ret + save/restore + spill cycles LTO cannot reach |
| D5C2-4 (phase6) | Polyhedral domain wall | Zero overlap |
| P7-comp1 | BatchedDependentLoad engineering | Zero overlap (different pass family) |

**Scope statement:** no prior DB entry (grep-verified: "spill", "shrink-wrap", "calling convention", "interprocedural reg", "stack slot" — only the entries above surface) prices the *non-inlined call residue*: the call/ret pair cost, prologue/epilogue save/restore, argument-register ABI pressure, and spill traffic that whole-program toolchains leave on the table. That residue, and the niche literature attacking it, is this report's exclusive content.

---

## 1. The quantified pool: what call/ret + save/restore + spills actually cost

Assembling the measured pieces, all on real programs or microbenchmarks on shipping silicon:

**Call/ret pair.** A well-predicted call/ret pair executes in ≈3–6 cycles on modern x86-64 (RSB hit); a mispredicted ret costs ≈20+ cycles (stuffedcow RAS microbenchmarks, Henry Wong, 2018 — the standard public measurement). But out-of-order execution overlaps most of this with surrounding work; the *retired-instruction* share of call/ret in hot loops is tiny, and the d1-front4 entry already bounds the RSB-mispredict channel at ≤1–2% general. The recoverable, prediction-independent part of a call pair is its issue slots plus the mandatory push/pop semantics — single-digit cycles per call, mostly hidden.

**Frame-pointer elimination (the one prologue component with a clean A/B measurement).** Fedora's own benchmarking for the 2023 `fno-omit-frame-pointer` change measured keeping frame pointers at **+2.4% kernel time, +2% Blender render time** (Fedora change page); Phoronix sweeps found occasionally larger outliers. Read in reverse: the *previously harvested* prologue-elimination win was ~2–4% — i.e., a single prologue component is worth at most a few percent, and default `-O2` has had it since the 1990s.

**Callee-saved save/restore (the LTO-recoverable part).** Three independent measurements:
- LLVM RFC "Remove redundant callee-saved push/pops via Prolog/Epilog Hoisting" (2024): moving saves to call sites where actually clobbered → **≈3% wall-time reduction** on benchmarks (proposal-stage figure, author-reported).
- LLVM `ShrinkWrap` pass (2015, D9210): optimal save/restore-point splitting gave **3.8% fewer dynamic instructions** on 473.astar (the pass's headline eval).
- GCC "separate shrink-wrapping" on x86 (2024/25 patch series, `-fshrink-wrap-separate`): dynamic-instruction reductions of **0.29–1.8%** across SPEC CPU2017 (502.gcc_r −1.80%, 526.blender_r −1.33%, …) and **runtime up to +2.8% (ZNVER5) / +4.2% (EMR) on 511.povray_r**, no regressions reported.

**Spills.** The July-2026 "register deprivation" experiment (rjp.io) forced additional spills by reserving registers on small kernels: marginal cost per added spill ranged **0% (SipHash, 23 forced spills, no slowdown — OoO hides reloads it consumes every iteration) to 2.2% per spill (FIR)**, with weak correlation (r ≈ 0.55) between spill count and slowdown. On the other side, ILP-optimal spilling (Appel–George; the combinatorial-regalloc survey) improves runtime by **up to 9.7%** over heuristic spill choices on some benchmarks, and SSA-based spilling (Braun et al., CC 2009) cut executed reloads 54.5% vs linear scan on CINT2000 — but those are *allocator-quality* ceilings against imperfect allocators, not headroom over shipped LLVM greedy (which is already close to linear-scan-plus and is itself the D11B-9 subject).

**Synthesis (the assigned question's answer):** for a modern `-O2`/LTO binary on a regular desktop ISA, the *unharvested* call-side pool — redundant save/restore + ABI-register pressure + recoverable spill code, after inlining — is **≈1–5% on call-heavy, control-flow-rich programs (compilers, interpreters, OO code) and ≲1–2% on loop-kernel code**, where calls are rare and spills are OoO-hidden. It is not zero (that is why GCC's `-fipa-ra`, `ShrinkWrap`, and `StackColoring`/`StackSlotColoring` all ship by default), but every measured recovery on top of the defaults lands at or below the few-percent band, and the pools overlap (same prologue instructions counted twice if summed naively — so the *total* recoverable is the max of the components, not their sum, per campaign composition law 1). There is no call-side 10× or even 1.5× in this lane on desktop ISAs.

**Evidence class:** [MEASURED] for each component (third-party, primary sources), [MODEL] for the assembled band.

---

## 2. Entries

### P7C3-1 — The 40-year-old whole-program register-allocation idea is still not default in LLVM (2025), and its measured ceiling is ≤3.5% / geomean ≈0.5%

- **Mechanism:** allocate callee-saved registers across the call graph so a register clobbered in no callee needs no save/restore anywhere. Originated by Wall (PLDI 1986, "Global Register Allocation at Link Time"), extended by Santhanam & Odnert (PLDI 1987) and Steenkiste & Hennessy (TOPLAS 1990, +small % on call-heavy LISP). LLVM's IPRA (GSoC 2016) implements it behind `-enable-ipra`; it remains **default-on only for AMDGPU** — RISC-V enablement is still blocked by an open miscompile (issue #126594, missed `ra` save), with further correctness bugs filed as recently as 2025 (#196865, skipped callee-saved saves) and adverse interaction with the MachineOutliner. Igalia's 8-month 2025 campaign on RISC-V measured the payoff once correctness was patched: **up to 3.2–3.42% (538.lbmc-class benchmarks), geomean ≈0.4–0.5%**, no regressions. GCC ships the same idea as `-fipa-ra` (default at -O2/-O3 since GCC 4.x) with similarly small measured effect.
- **Novelty vs DB:** no prior entry covers IPRA, Wall 1986, or the "proven 40 years ago, still correctness-blocked" trajectory. The *pattern* matches D5C2-4 (theory-complete, integration/perf-blocked) but this is the first register-side instance.
- **Evidence class:** [MEASURED] (Igalia production campaign; LLVM/GCC issue trackers; GCC manual).
- **Single-core judgment:** fully compliant — pure single-thread register discipline.
- **Honest band:** **1.00–1.035× best case on call-heavy code; 1.000–1.005× geomean** on general programs (already largely banked by `-fipa-ra`/equivalents in GCC; LLVM users get it only by opting in). Zero for campaign pointer-chase kernels (no calls in the hot loop).
- **Cheapest falsification (½ day):** rebuild one W2 kernel + one call-heavy mini-program with `-enable-ipra` vs default, sink-verified, n≥5: prediction ≤2% delta on the kernel, ≤1% geomean; a >5% geomean gain falsifies the ceiling.

### P7C3-2 — Shrink-wrapping successors: per-component placement is the last harvestable prologue mechanism, worth ≤1–4%, and it is now shipping

- **Mechanism:** place each save/restore (or each *component* — frame, LR, each callee-saved register) at its individually earliest-safe/latest-safe CFG point instead of function entry/exit. Lineage: Chow & Hennessy's priority-based coloring + shrink-wrapping (SE 1984) → LLVM's single-point `ShrinkWrap` (2015) → **GCC's separate shrink-wrapping (2024/25)**, which splits prologue into independent components: measured **0.3–1.8% dynamic-instruction reduction** across SPEC2017 and up to **+4.2% runtime on one benchmark (povray, EMR)** with zero regressions — the largest clean call-side number found in this whole investigation. An LLVM dataflow-based rewrite landed as PR #191784 (2025/26).
- **Novelty vs DB:** absent (grep: "shrink-wrap" zero hits in DBs). Also the first DB entry where a *call-side* mechanism produces a ≥2% single-benchmark runtime gain without profile games.
- **Evidence class:** [MEASURED] (GCC patch-series benchmarks; LLVM review D9210; both primary).
- **Single-core judgment:** fully compliant.
- **Honest band:** **1.00–1.04× on the friendliest workloads (deep control flow, many partially-executed prologues); ≈1.00–1.01× suite geomean; 1.00× on straight-line hot loops** (nothing to shrink). Note the mechanism's real payoff is partly *code size*, where it can exceed 10% — irrelevant to the 10×-speed question.
- **Cheapest falsification (½ day):** build the W2 suite with `-fshrink-wrap-separate` on/off (GCC 15+) and `-fshrink-wrap` (LLVM) on/off; prediction: geomean within ±1%, no single kernel >4%.

### P7C3-3 — Spill cost is heterogeneous and OoO-masked: per-spill marginal cost 0–2.2% (a 30× spread), which bounds every smarter-allocation scheme

- **Mechanism:** the register-deprivation experiment forces spill counts up register-by-register and measures: cost per added spill ranges from **zero (SipHash: 23 added spills, no measurable slowdown — the OoO window absorbs load/store pairs that retire anyway) to 2.2% (FIR)**, correlation between spill count and slowdown ≈0.55. This independently explains (a) why stochastic/regalloc-quality improvements (D11B-9) convert static spill-cost gains into only ~1–5% runtime, (b) why ILP-optimal spilling's 9.7% best case (Appel–George; combinatorial-regalloc survey, arXiv:1409.7628) and SSA-spilling's 54.5% reload reduction (Braun et al., CC'09) are *allocator-vs-allocator* deltas, not headroom over the shipped allocator.
- **Novelty vs DB:** first per-spill marginal-cost measurement in the DB; converts the campaign's "spill code" cost lines from a single coefficient into a workload-dependent distribution, and gives D11B-9's 1–5% ceiling a mechanistic grounding (if spilled values are consumed/produced every iteration, the OoO window hides them; only *cold* or *rate-limited* spills cost).
- **Evidence class:** [MEASURED] (third-party blog experiment, single source — flagged single-source; methodology reproducible).
- **Single-core judgment:** fully compliant.
- **Honest band:** recovering *all* removable spills on a call-heavy program: ≤1–5% (consistent with D11B-9); on a hot inner loop with pressure: up to ~5% *only if* spills sit on the iteration's critical path; typically ≈0% when the OoO window hides them. Never multiplicative with anything.
- **Cheapest falsifier (1 day):** rerun the deprivation methodology on one campaign kernel (reserve registers via `-ffixed-reg`/`-fcall-saved-reg`): if a ~10-spill step shows >20% slowdown (i.e., per-spill cost ≫2.2%), the OoO-hiding generalization is wrong for our workload class.

### P7C3-4 — Calling-convention engineering pays on *irregular* ISAs, not on x86-64/AArch64: SDCC's search-found ABIs (code size −9–27%) do not transfer

- **Mechanism:** Krause ("Efficient Calling Conventions for Irregular Architectures", arXiv:2112.01397; earlier CGO'17) enumerated thousands of candidate ABI register maps for 8-bit/embedded targets and found large code-size wins (e.g., **Whetstone −27.2%, Dhrystone −13.2%** code size; ~3% on Coremark/stdcbench) — enough that SDCC changed its default ABI, breaking compatibility. The mechanism: on irregular ISAs the default convention wastes scarce register-file capacity on argument/scratch roles no benchmark confirms. On regular RISC loads-store ISAs with ≥16 GPRs (x86-64: 16; AArch64: 31), the System-V/AAPCS split already leaves the allocator adequate freedom; remaining ABI gains reduce to exactly the IPRA/shrink-wrap components already priced (P7C3-1/2). Internal-only conventions (Intel `__regcall`, LTO-private custom conventions as discussed for Rust — mcyoung 2024 essay, [MODEL/blog]) shave argument-marshalling on leaf-call chains: percent-level, already approximated by inlining.
- **Novelty vs DB:** first ABI-engineering entry; establishes the boundary: **ABI design is a register-capacity lever, and on 16+ GPR desktop ISAs that lever is spent.**
- **Evidence class:** [ACADEMIC] (peer-reviewed; author-reported numbers, single source).
- **Single-core judgment:** fully compliant.
- **Honest band:** **1.00–1.03× on desktop ISAs (mostly already banked); 1.1×+ code-size/ISA-efficiency wins confined to embedded/irregular targets the campaign does not measure on.**
- **Cheapest falsifier (1 day):** compile the W2 kernels with `-mregcall` (Intel register-call convention) + LTO vs default x86-64 ABI, sink-verified: prediction ≤2% total; a >5% win would reopen the ABI lane.

### P7C3-5 — Stack-slot coloring and spill-slot reuse are already shipped and buy cache footprint, not cycles

- **Mechanism:** LLVM's `StackColoring` (merges disjoint alloca lifetimes) and `StackSlotColoring` (merges spill slots) run by default at -O2; GCC does the equivalent in the IRA/frame machinery. Their measured effect is *frame-size reduction* (stack occupancy, cache footprint, deep-recursion safety), not cycle recovery: the reloads themselves still execute. The only cycles-relevant residue is reduced L1 pressure for very large frames — invisible on campaign-style kernels. Open upstream work (LLVM issue #109208/109204 family, "improve stack slot reuse"; planned global stack-coloring unification) targets *frame size*, confirming the community's own diagnosis of where the remaining value is.
- **Novelty vs DB:** absent; logs the pass family as CLOSED — a scope ruling that prevents future workers from proposing "stack-slot coloring" as an unexploited speed lever.
- **Evidence class:** [ACADEMIC — primary source-verified pass existence and purpose] + [MODEL] for the negligible-cycle inference.
- **Single-core judgment:** compliant.
- **Honest band:** **1.00× runtime** (band 0.99–1.01×); frame-size benefits are real but outside the speed question.
- **Cheapest falsifier (½ day):** `-fno-stack-clash-protection`-clean build with stack coloring disabled (`-mllvm -color-eh-edge-splits=0`-class toggles or a patched build) on one deep-recursion kernel: runtime delta predicted within ±1%.

### P7C3-6 — Synthesis: the call-side pool is real but bounded at ≈1–5%, it composes additively-or-less, and its research frontier is correctness engineering, not new algorithms

- **Mechanism:** stacking the components honestly (they overlap on the same prologue instructions, so take max/subset-additive, not product): IPRA ≤3.5%/0.5% geomean ∪ separate shrink-wrap ≤4.2% worst-benchmark/≈1% geomean ∪ residual spill polish ≤~2% ∪ ABI ≈0 → a whole-program call-side recovery program lands at **≈1.02–1.07× on call-heavy programs, ≈1.00–1.02× on loop kernels** over a full LTO -O2 baseline that already includes `-fipa-ra`/shrink-wrap/stack-coloring. The dominant reasons the remainder is unrecovered are (a) correctness long tails (IPRA's decade of miscompiles; ShrinkWrap's edge-splitting hazards), (b) the OoO window masking small costs, and (c) ABI/interposition constraints at module boundaries — all *engineering* walls, matching the campaign's repeated "theory-complete, integration-blocked" pattern (Polly/Graphite; IPRA 40 years).
- **Novelty vs DB:** the only place the whole call-side cycle budget is priced; feeds the campaign's compiler-lane ceiling directly.
- **Evidence class:** [MODEL] from [MEASURED] components.
- **Single-core judgment:** compliant; the conclusion *strengthens* the campaign's algorithm-first verdict — this lane cannot contribute the missing multiplier.
- **Honest band:** as stated; explicitly *not* multiplicative with PGO/layout lanes (overlapping mechanisms: inlining already deletes calls; layout already reorders prologue execution).
- **Cheapest falsifier (2 days):** compile one call-heavy real program (e.g., a small interpreter) with every flag off (`-fipa-ra`, `-fshrink-wrap*`, `-fomit-frame-pointer`, `-fno-stack-clash-protection`) and every flag on, measure: if the *total* flag-on-vs-flag-off gap exceeds ~12%, some component's individual band is wrong and must be re-priced.

---

## 3. Claims examined and dropped (disclosed, not cited)

1. *Phoronix's "14% geomean slowdown from frame pointers"* — the number as surfaced is inconsistent with Fedora's own 2–4% change-page measurements and with an instruction-budget sanity check (frame pointer costs ≤3 instructions per call); kept out of the bands, Fedora's own numbers cited instead.
2. *"ILP register allocation gives 9.7% speedup"* — decomposed before use: it is vs heuristic allocators of the 1990s/2000s era, not vs shipped LLVM greedy; retained only inside P7C3-3's allocator-vs-allocator framing, never as user-facing headroom.
3. *"Call/ret costs 10–20 cycles"* (search-synthesis consensus figure) — conflates mispredict recovery with steady-state; replaced by the stuffedcow decomposition (3–6 cycles predicted / 20+ mispredicted); the naive figure is dropped.
4. An unverified claim that LLVM once shipped IPRA on by default for x86 — contradicted by the issue record (only AMDGPU); dropped.
5. Any multiplication of IPRA × shrink-wrap × spill-recovery percentages (overlapping mechanism, forbidden by composition law).

---

## 4. TOP-3 findings for the 10×-single-core question

1. **The call-side cycle pool is measured, small, and mostly already banked: ≈1–5% on call-heavy programs, ≲1–2% on loop kernels, over a full modern LTO -O2 baseline (P7C3-6).** The 10× question gains nothing from this lane; its honest use is as a *negative-space* result that further concentrates the campaign on algorithm/representation levers (X2, C2), with the per-spill heterogeneity result (P7C3-3) explaining *why* the OoO core makes this pool so shallow.
2. **Interprocedural register allocation is the cleanest example of a 40-year-stalled mechanism: Wall 1986 → LLVM IPRA, still not default-on outside AMDGPU in 2025, held back by miscompiles, with a measured payoff of ≤3.5% / ~0.5% geomean (P7C3-1).** Lesson for the campaign: when a niche technique has survived four decades without default adoption, the ceiling is why, not the bureaucracy — price the ceiling first.
3. **The one genuinely live sub-lane is per-component shrink-wrapping, now shipping in GCC (2024/25): ≤4.2% on the best workload, ~1% geomean, zero-regression (P7C3-2)** — worth a one-line "adopt" for any campaign-produced binaries (free at build time), and a template for how the T3/DBT pipeline should treat call-side overhead: reuse shipped passes, never write a new one.

## Sources

- Wall, "Global Register Allocation at Link Time," PLDI/SIGPLAN 1986 (pages.cs.wisc.edu/~fischer/cs701.f14/wall-global.pdf); Santhanam & Odnert, PLDI 1987 (dl.acm.org/doi/10.1145/93548.93551); Steenkiste & Hennessy, TOPLAS 1989 (dl.acm.org/doi/10.1145/59287.59289).
- Igalia Compilers Team, "Boosting RISC-V Application Performance: An 8-Month LLVM Journey" (May 2025) and "Unlocking ~15–16% More Performance…" (Nov 2025), blogs.igalia.com/compilers (IPRA: up to 3.2–3.42%, geomean ≈0.4–0.5%).
- LLVM: IPRA issue #126594 (RISC-V enablement blocked), #196865 (skipped callee-saved saves), GSoC 2016 status thread (groups.google.com/g/llvm-dev); "Prolog/Epilog Hoisting" RFC (discourse.llvm.org, 2024, ≈3%); `ShrinkWrap` D9210 (astar −3.8% dynamic instructions); PR #191784 (dataflow shrink-wrapping); `StackColoring`/`StackSlotColoring` sources + issue #109204.
- GCC: `-fipa-ra` docs (gcc.gnu.org/onlinedocs, default at -O2/-O3); "x86: Enable separate shrink wrapping" patch series V3 (mail-archive.com/gcc-patches, 2024/25: −0.29…−1.8% dynamic instructions; +2.8% ZNVER5 / +4.2% EMR on 511.povray_r).
- Call/ret microbenchmarks: Henry Wong, "Microbenchmarking Return Address Branch Prediction," blog.stuffedcow.net, 2018.
- Spill costs: "Register deprivation: spills and runtime under forced register scarcity," rjp.io, 2026-07-19 (per-spill 0–2.2%, r≈0.55, SipHash 23 spills/0%); Braun et al., "Register Spilling and Live-Range Splitting for SSA-Form Programs," CC 2009 (−54.5% reloads vs linear scan); Appel & George, "Optimal Spilling for CISC Machines with Few Registers," 2000 (ILP upper bound); Göös/Lozano et al. survey, "Combinatorial Register Allocation and Instruction Scheduling," arXiv:1409.7628 (PBQP up to 13.6% faster vs graph coloring on irregular ISAs).
- Calling conventions: Krause, "Efficient Calling Conventions for Irregular Architectures," arXiv:2112.01397 (SDCC: Whetstone −27.2%, Dhrystone −13.2% code size; default-ABI switch); Ramsey & Peyton Jones, "Custom Calling Conventions in a Portable Assembly Language," LCTES 1998; mcyoung, "The Rust Calling Convention We Deserve," 2024 [MODEL/blog].
- Frame-pointer tax: Fedora Changes/fno-omit-frame-pointer wiki (kernel +2.4%, Blender +2%); Python 3.11 frame-pointer measurements (python-dev lists).
