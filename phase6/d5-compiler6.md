# Phase 6 — Division d5 (Compilers), Worker 6: WAVE-6 CLOSURE AUDIT

**Division:** Compilers · **Worker:** d5-compiler6 (wave 6 — FINAL planned worker, closure mandate) · **Date:** 2027-01-01

## What I read before searching (deconfliction inputs)

- `AGENTS.md` (full) — evidence-label rules, T1/T2/T3 discipline, single-core purity, append-only amendments.
- `FINDINGS_MAP.md` (full) — C5/C2 context, the relaunch queue, "what's left" map, the E2f-falsifier and F-D5-1 staging.
- `phase6/NOVELTY_DB.md` (4,072 lines, waves 1–5 merged, 414 entries) — full structure read: header/ledger, all Division-5 blocks (lines ~793–810, ~1660–1711, ~2389–2429, ~2763–2795, ~3525–3574), the wave-4/5 scheduling and pass-ordering entries (lines ~1990–2001, ~2093–2119), the merge reports and appendices. Grep-swept for: register alloc/regalloc/IPRA/ipa-cp/call clon/function clon/call-site/interprocedural constant/modulo schedul/software pipelin/vectoriz.
- `phase6/SYNTHESIS.md` (full, incl. all three addenda) — composition model, open list, E3.0b verdict.
- Sibling reports, full: `d5-compiler1.md` (PreFix internals + HeapSiteSplit/ContextHeapID/ColocateAndRecycle), `d5-compiler2.md` (executed BatchedDependentLoad falsifier, ROVER/sketch-egsat, eggcc, polyhedral negative, PGO+LTO six-fleet corroboration, devirt rate-vs-gain, Hundt PLDI'06), `d5-compiler3.md` (data views, MLIR sparse tensor, Sympiler, TVM/Ansor, JIT collection strategies, DTU boundary, GreenThumb, SPRMI, TALC), `d5-compiler4.md` (MemProf in-tree, van der Spek MTC, Jikes OOR, escape analysis→D8-OS3-5, QUDA, DynaSOAr, data-views extension, inlining rates, amortization predicate, DSL pricing), `d5-compiler5.md` (large-binary function layout + ablations, partial-profile failure mode, profile inference, ICP/spec-inlining five-source closure, µop-cache software layout, iTLB channel, devirt lane closure).
- Cross-greps: `phase4/NOVELTY_DB.md`, `phase5/NOVELTY_DB.md`, `optimization_techniques/technique_compendium.md` (+vol2) for the same keyword sets, to rule out coverage in pre-phase-6 catalogues.

**Method:** 6 web searches (no HTTP-429 hits; no hammering), all primary-or-near-primary sources named per claim. Direct network fetch is blocked from this sandbox (wave 5's `curl` finding replicated: I did not attempt), so flag-semantic claims rest on search-verified pages, each named inline — same evidence posture d5-compiler5 documented. No git commands run; no repo file modified except this one. No code executed (the closure mandate is a coverage audit, not measurement; all measurable falsifiers are staged, not run).

---

## 1. Deconfliction — what the five waves already own (I do not re-log any of this)

| Lane | Owner (wave) | Status |
|---|---|---|
| Heap-object placement (PreFix/HALO/HDS/poolalloc, successor pass design) | d5-compiler1 | staged, falsifier F-D5-1 pending |
| Batched-dependent-load automation gap + **executed** falsifier (no shipped pass recovers ≥6% of the 1.70× manual gain) | d5-compiler2 §1 | [MEASURED] |
| E-graph enablers (ROVER, sketch-guided eqsat, eggcc effectful/RVSDG) | d5-compiler2 §2–3 | enabler, staged |
| Polyhedral on irregular code | d5-compiler2 §4 | NEGATIVE (domain wall: dynamic bounds ≠ dynamic addresses) |
| PGO+LTO class ceiling (AutoFDO 10.5% + six-fleet 1.05–1.15×; amended for T3 by wave 5) | d5-compiler2 §5 → d5-compiler5 D5W5-1 | closed with T3 amendment |
| Devirt + speculative inlining + ICP | d5-compiler2 §6, d5-compiler4 D5W4-8, d5-compiler5 D5W5-4/7 | LANE CLOSED (≤0.8–1.5% E2E, 3 production anchors) |
| Field-level structure layout (Hundt PLDI'06, `-fipa-struct-reorg` death) | d5-compiler2 §7 | resurrectable ancestor, staged |
| AoS→SoA tooling (data views, MLIR sparse, Sympiler, TVM/Ansor, JIT strategies, AoSoA, TALC, DTU boundary, GreenThumb, SPRMI) | d5-compiler3 (+4's extensions) | staged; DSL priced (D5W4-10) |
| MemProf/MemPGO in-tree status (cloning half-built upstream) | d5-compiler4 D5W4-1 | [PROVEN-in-tree]; falsifier re-aimed at shipped passes |
| Automatic CSR-ification (van der Spek MTC, DynaSOAr, OOR) | d5-compiler4 D5W4-2/3/6 | staged; amortization predicate D5W4-9 |
| Function-layout/I-cache on large binaries (hfsort/BOLT/Propeller/Codestitcher/MFS + ablations), iTLB channel, µop-cache-aware layout (SPECULATIVE) | d5-compiler5 D5W5-1/5/6 | staged |
| Partial-profile failure mode (CPython `.cold` regression) | d5-compiler5 D5W5-2 | failure-mode entry |
| Profile inference (1.16×→1.3×, in-tree) | d5-compiler5 D5W5-3 | new mechanism class |
| Instruction scheduling / modulo scheduling (MachinePipeliner AArch64 upstream; optimal-ILP scheduling ≤8% in ~12% of programs) | phase6 DB lines ~1990–2001, D11B-10 | covered (wave 4 + d11) |
| Pass-ordering / heuristic search (Cooper JILP'05 +9%/+23%, Stephenson oracle-12%, MLGO) | phase6 DB line ~2093, phase5 DB ~1808 | covered |
| Register-allocation heuristic quality (MLGO regalloc +1.5% QPS; D11B-9 stochastic-RA boundary: big static wins, small runtime wins) | phase5 DB ~1808–1824, phase6 DB D11B-9 | covered |

**Genuinely unclaimed ground found this session (wave 6):** interprocedural register
allocation as a named mechanism (the RA entries above cover heuristic quality, not the
cross-call boundary); call-site cloning / function specialization *rates and limits*
as its own lane (devirt was closed, but argument-constant cloning was never priced);
compiler-side phase-dispatch/multiversioning (the never-launched "dispatch-on-phase"
relaunch item); interprocedural PRE/computation reuse as a compiler analogue of the
work-deletion lane. All four are priced below and all four close at ≤1.1×-class —
the closure finding is that the remaining search space is margin-land, not headroom.

---

## 2. Coverage audit — what five waves never searched, and whether it matters

The mandate names two candidate gaps (interprocedural register allocation, call-site
cloning limits); I searched both, plus two self-identified ones, and then enumerated
the never-searched residuals and judged each immaterial without spending a search on
it (verdicts inline, all [MODEL] with the mechanism named).

### D5W6-1 — Interprocedural register allocation (IPRA): the named gap is real, in-tree, and worth ~0.5–1% geomean [CLOSED as marginal]

- **Mechanism:** conventional RA frees caller-saved registers at every call and
  re-spills callee-saved ones per function; IPRA tracks which registers a callee
  actually clobbers across the whole call graph and shortens per-function
  prologues/epilogues, eliminating cross-call spill traffic. The academic ancestor
  keeps the interprocedural interference graph chordal so each procedure colors
  independently: SSA-LLP ("SSA with Launch and Landing Pads") and the
  Brisk et al. ICCAD'07 optimal polynomial-time interprocedural RA; Rastello's
  SSA spill-complexity line. [ACADEMIC, verified via EPFL PDFs + ResearchGate records]
- **Evidence (in LLVM today):** Igalia's 8-month LLVM RISC-V campaign (May and Nov
  2025 posts) and the Rise Project RP009 report measured IPRA on SPEC:
  up to **3.2–3.42%** execution-time improvement on individual benchmarks, geomean
  **−0.39% to −0.50%**, no observed regressions; enabling LTO increases the number
  of functions IPRA can optimize by a **215.6% geomean** (scope effect, not a gain
  effect). IPRA is **not enabled by default** for CPU targets (open bugs); it ships
  enabled only for AMDGPU. [ACADEMIC, vendor-blog in-paper measured]
- **Novelty vs the DBs:** the DB's RA entries are heuristic-quality (MLGO regalloc
  +1.5% QPS; D11B-9's stochastic-RA boundary). The cross-call-boundary mechanism and
  its measured band were never logged. **Single-core:** fully (per-core spill traffic).
- **Honest gain band:** **0.5–1% geomean, ≤3.5% tail** on call-dense/spill-dense code;
  ~0% on the campaign's T1 kernels (pointer-chase and scan loops are call-sparse and
  low-register-pressure — the manual E2f harness has effectively zero call overhead,
  which is why the executed falsifier saw no RA-shaped effect). [MODEL over MEASURED parts]
- **Implementation cost:** a flag + an LTO build (in-tree); engineering cost ~zero,
  validation cost nonzero (the open bugs are the reason it is not default).
- **Cheapest falsification experiment (½–1 day):** rebuild one call-dense campaign
  binary (or a T3-class app) with `-fipra` + LTO vs plain LTO; kill threshold <1%
  median → confirm the D11B-9-class boundary from the interprocedural side.
- **Closure verdict:** real, shipped, cheap — and marginal. Book as a **1.005–1.01×
  constant** in the T3 portfolio at most; it does not change any composition result.

### D5W6-2 — Call-site cloning / function specialization: the rate-vs-gain dissociation REPLICATES the devirt pattern — killed as a standalone lever, kept as an enabler [CLOSED]

- **Mechanism:** clone a function per argument-constant context so downstream
  propagation, unrolling, and loop simplification see constants. GCC's `ipa-cp`
  + cloning and LLVM's Function Specialization (`-ffunction-specialization`, LTO)
  are the shipped mechanisms; "partial inlining" (peeling the entry block out of a
  function at call sites) is the sibling.
- **Evidence:** (a) GCC's ipa-cp default-enablement thread (primary GCC list
  archive): testing IPA-CP + cloning on SPEC and C++ benchmarks found the change
  compile-time-free and code-size-neutral-to-better, but **"no significant
  performance improvements were measured on SPEC2006"** [MEASURED, primary thread].
  (b) LLVM FuncSpec production datapoints: **+3.57% on SPEC zstd** (Neoverse V2,
  code size +3.53%, PR #243942); **+10% on 505.mcf** (LLVM Dev Meeting 2021 slides),
  **~+8.25%** on mcf with LTO (third-party re-runs) [MEASURED, vendor].
  (c) LLVM value-profile-guided function specialization RFC: **~1%** on typical
  benchmarks [MEASURED, vendor RFC]. (d) Cornell CS-6120 partial-inlining study:
  7.59% average with optimal parameters [ACADEMIC, student-grade — kept for the band
  shape, not the value].
- **The pattern:** the same rate-vs-gain dissociation d5-compiler2 measured for
  devirtualization (53–59% speculation rates vs ≤1.5% E2E) recurs for cloning:
  clones are created readily (the heuristics fire), but end-to-end gain concentrates
  in a handful of specialization-friendly kernels — and the standout is **mcf**,
  which is exactly the allocator-heavy pointer-chase shape the campaign's T1 tier
  already captures through representation transforms at 2–9×, dwarfing the +8–10%.
- **Novelty vs DBs:** never priced anywhere in phase4/5/6 (verified by grep).
  **Single-core:** fully.
- **Honest gain band:** **≤1.05× geomean**, tail 1.08–1.10× on mcf-class kernels
  [MEASURED class]. **Enabler value (retained):** clones are how constant context
  reaches hot loops — they feed the unroll/batch-guard machinery the division's
  D5C2-1 pass needs; the monomorphic-structure oracle (D5C2-6/D5W5-7) extends to
  argument-constant contexts at zero cost.
- **Cheapest falsification experiment (1 day):** build the e2f-class kernel (or any
  config-parameterized hot loop) with FuncSpec+LTO vs LTO; prediction: <2% on
  campaign kernels, >5% only where a hot loop is called through a
  constant-heavy wrapper. Either way the lane closes at the same number as devirt.

### D5W6-3 — Compiler-side phase dispatch / multiversioning: the never-launched relaunch item, closed at ≤1.05× [BOUNDARY]

- **Mechanism:** generate multiple specializations of a hot region (per phase, per
  value-class, per ISA feature) and switch at runtime — the compiler-side form of
  the "dynamic dispatch-on-phase" composition researcher that FINDINGS_MAP lists as
  never launched. Components verified: GCC/Clang function multiversioning (shipped,
  ISA-feature-driven — no perf content for one core beyond ISA enablement);
  **value-profile-guided function specialization ~1%** (LLVM RFC, [MEASURED]);
  multiphased PGO exists as **Google patents US9612809B2/US10175965B2** —
  [SPEC] only, no public measured CPU production numbers found; ProSpec
  (profile-guided specialization) measured max 5.6× / avg 1.42× — **GPU kernels,
  purity-flagged out of scope**.
- **Novelty vs DBs:** d1-front5 (wave 5) owns the bytecode-dispatch co-design;
  d9/d7 own phase detection as a *measurement* concept; the compiler-side
  multiversioning lever was never priced. **Single-core:** fully.
- **Honest band:** ≤1.05× (the ~1% value-specialization anchor); the phase-switch
  variant's value is already booked on the data side (ρ-cycle phase-aware policy),
  so the compiler version would double-count. [MODEL over MEASURED parts]
- **Cheapest falsification experiment (½ day):** multiversion one campaign kernel on
  its dominant input-class axis (e.g., LF bands for KV) with manual versioning +
  a branchless selector; kill <2%. Prediction: kill — phase granularity in real
  workloads is coarser than per-function.

### D5W6-4 — Interprocedural PRE / computation reuse: the compiler analogue of the work-deletion lane — thin, subsumed [CLOSED as subsumed]

- **Mechanism:** hoist/eliminate recomputation across call boundaries using function
  summaries (GCC's interprocedural PRE machinery) or path-based memoization.
- **Evidence:** weak — a 14%-tail result on a single polymorphic benchmark via
  predication-augmented PRE (ResearchGate-hosted; weak grade), no production geomean
  found. [ACADEMIC, thin]
- **Why subsumed:** the campaign's work-deletion lane (C2's perfect-hash 4.58×
  marginal; e-wdcensus's bimodal census) already owns recomputation elimination at
  the algorithm level, where the measured wins are 100× larger than anything IPRE
  has ever demonstrated; a compiler pass can only catch the residual recomputation
  that survives algorithm choice — bounded by the same ρ-trap discipline.
  **Verdict: do not spend campaign budget; log as a boundary note under the
  work-deletion lane rather than a compiler lever.** [MODEL, over thin ACADEMIC parts]

### Never-searched residuals judged immaterial without spending searches (each [MODEL], mechanism-named)

| Residual | Why it cannot matter for this campaign |
|---|---|
| Spill-slot coalescing / stack-frame layout | sub-% class; bounded by D11B-9's small-runtime-wins boundary on the same resource |
| TBAA/alias-analysis precision beyond -O3 | the campaign's kernels are single-pointer-pattern; the executed falsifier (D5C2-1) showed shipped passes already saturate what alias precision buys on them |
| NOP/alignment padding | folded into D5W5-1's layout ablations (front-end class) |
| Identical-code-folding / section GC | footprint, not latency; indirect-call side is the devirt lane (closed) |
| Exception-handling paths | zero for the campaign's C-shaped kernels |
| Compile-time/build speed | out of scope (runtime performance campaign) |
| SLP vs loop vectorization split | generic autovec is catalogued (phase4 compendium); the campaign's Law-5 amendment (vectorizable-fraction scaling) already prices the residual |
| Whole-program dead-code elimination | subsumed by LTO class (D5C2-5/D5W5-1); no separate latency channel |

---

## 3. The closure ruling (division d5)

**The division's search space is saturated.** After six waves, every mechanism class
in the compiler space that can carry a single-core multiplier is either (a) measured
and catalogued, (b) closed as a negative with multi-source evidence, or (c) staged
with a concrete falsifier. The two named candidate gaps from the mission both close
below 1.1×: IPRA at 0.5–1% geomean (shipped, off by default, in-tree) and call-site
cloning at ≤1.05× geomean with a mcf-class tail (replicating the devirt
rate-vs-gain dissociation).

**What the compiler division actually contributes to the 10× campaign** — unchanged
by this audit, now with the space sealed around it:

1. **The automation gap that clears 1.2× is exactly one:** batched-dependent-load
   staging (D5C2-1, [MEASURED] 1.70× in-harness, ≈6% recovered by any shipped pass).
   Everything else in the division is ≤1.35×-on-class or enabler-grade.
2. **The layout automation stack** (HeapSiteSplit/ContextHeapID ← half-built as
   MemProf upstream, D5W4-1; field-level Hundt class; data-views tooling) — staged,
   falsifiers executable against shipped passes, band 1.1–1.35× on
   heap/struct-intensive apps.
3. **The negative ledger is now the division's second-largest asset:** polyhedral
   (domain wall), devirt (≤0.8–1.5%, 3 production anchors), spec-inlining/ICP
   (≤1.05×, 5 sources), autovec-blind scheduling spaces (executed falsifier),
   TALC/GreenThumb-bounded layout selection, DSL pricing rule, amortization
   predicate — plus wave 6's IPRA/FuncSpec/phase-dispatch/IPRE closures.

**Remaining open items in the division are experiment-execution items, not search
gaps** (each already staged by a named sibling; I change nothing but their count):

| Open falsifier | Owner/staged by | Cost |
|---|---|---|
| F-D5-1: HeapSiteSplit vs shipped MemProf/tcmalloc hot-cold passes | d5-compiler1, re-aimed by D5W4-1 | 1–2 days |
| E2f-falsifier: ODeSSy/UJOpt-class check elimination on our kernels | FINDINGS_MAP §2 | 1 day |
| eggcc RVSDG lift: can the stage-loop rewrite be stated at all | D5C2-3 | 1–2 days |
| MLIR-vs-hand-CSR; Sympiler-vs-2025-libraries; data-views attribution on W2 | D5W3-1/2/3 | ½–1 day each |
| FuncSpec arm on an e2f-class kernel (this wave, §D5W6-2) | d5-compiler6 (staged) | 1 day |

**Single-core purity audit:** every mechanism priced in this report is one-thread,
no-accelerator by construction (spill traffic, cloning, compile-time machinery,
per-core front-end). ProSpec's GPU result (D5W6-3) is explicitly purity-flagged and
excluded from every band. Nothing in this report secretly requires multicore/GPU.

---

## 4. Dropped / unverifiable this session

- **Multiphased PGO production speedups** — mechanism exists only as Google patents
  (US9612809B2/US10175965B2); no public measured CPU production numbers surfaced;
  kept at [SPEC]-grade inside D5W6-3, no band booked.
- **"Optimal polynomial-time IPRA" CPU-compiler measured numbers** — the
  Brisk/SSA-LLP line's evaluations are HLS/ASIP-context [ACADEMIC]; no CPU-backend
  E2E number found beyond LLVM's own 0.4–0.5% geomean (which is the number banked).
- **Cornell CS-6120 partial-inlining 7.59%** — student-project grade; carried only
  as band-shape evidence inside D5W6-2, not as a claim.
- **IPRE "14% on a polymorphic benchmark"** — single weak source, no geomean,
  ResearchGate-hosted; logged thin in D5W6-4 and not banked as a number.

## 5. TOP-3

1. **Both mission-named gaps are real but marginal — the division's search space is
   now sealed.** IPRA: in-tree, off by default, [MEASURED] 3.2–3.42% max / 0.39–0.50%
   geomean on SPEC (Igalia/RP009 2025), ancestor SSA-LLP [ACADEMIC]; call-site
   cloning/specialization: heuristics fire readily but "no significant SPEC2006
   improvement" on default-enablement (GCC primary thread), with gains concentrated
   at +3.6–10% on zstd/mcf-class specialization-friendly kernels — the same
   rate-vs-gain dissociation as the closed devirt lane, and the tail kernels are
   ones the representation lane already captures at 2–9×. Book both as ≤1.05–1.01×
   constants; neither changes the portfolio.
2. **The compiler division's whole 10×-campaign contribution concentrates in ONE
   open automation gap** — batched-dependent-load staging (D5C2-1, measured 1.70×
   in-harness, no shipped pass recovers more than ≈6% of it) — plus the staged
   layout-automation stack (MemProf-in-tree HeapSiteSplit + Hundt field class,
   1.1–1.35× on heap/struct-intensive apps). Wave 6 confirms there is no third
   candidate anywhere in the searched space: scheduling, pass-ordering, RA quality,
   autovec, IPRA, cloning, phase dispatch, and IPRE are all bounded ≤1.1×-class by
   measured or DB-catalogued evidence.
3. **The division closes with a negative ledger as its second asset.** Seven lanes
   carry multi-source measured kills or domain walls (polyhedral, devirt,
   spec-inlining/ICP, shipped-pass scheduling blindness, TALC layout selection,
   DSL economics, plus wave 6's IPRA/FuncSpec/phase-dispatch/IPRE boundary notes),
   every PGO-class entry now carries the partial-profile risk term, and all
   remaining division work is five staged ½–2-day falsifiers — none of which can
   move the portfolio by more than the layout-stack band.
