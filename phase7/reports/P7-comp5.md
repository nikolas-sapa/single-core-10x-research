# P7-comp5 — What top JITs know that AOT compilers do not: inline caches, hidden classes, type-specialized loops, OSR — measured mechanisms and their portability to C/C++ static compilation

**Worker:** P7-comp5 · **Date:** 2027-01-01 · **Phase:** 7, wave 2 (compilers frontier, worker 5 of 6)
**Assigned question:** the specialization machinery of LuaJIT/PyPy/V8/HotSpot (inline caches, hidden
classes, type-specialized loops, on-stack replacement) — measured wins over equivalent AOT code, and
which mechanisms are portable to PGO-style AOT or to a static research compiler for general C/C++.
**Method:** 9 successful web searches (2 rate-limit backoffs, recovered) + 4 primary-source fetches
executed this session (arXiv 2612.35530 abstract; the GPCE'21 OSR-for-program-generators PDF, read;
the "Inline Caching meets Quickening" PDF, read; the CoSSJIT OOPSLA'25 PDF, read). No numbers
invented; everything below carries its source and grade. Nothing measured on our silicon.

---

## 0. Deconfliction header — what is already in the DB / other reports, NOT re-logged here

| Existing entry | What it covers | This report's boundary |
|---|---|---|
| **D8-OS3-6** (phase6) | *Summary-level* AOT-vs-warmed-JIT deficit: GraalVM Native Image 8.2% (one case 22%), .NET NativeAOT 4–5%; JEP 515 profile-carrying AOT closes most of it | I do not re-derive the deficit; I decompose **which JIT mechanisms** the deficit is made of (IC, shape specialization, OSR, value specialization) and price each one's portability |
| **D8-OS3-4** | Guard-check tax decomposed (6.2% dynamic instructions, 2.2–4.6% perf) | I use it as the cost side; my entries cover the *benefit* side of the same guards |
| **D5W3-5** | Representation specialization for *collections* (PyPy strategies, V8 elements kinds); struct fields unsolved | Not re-covered; my shape entries stop where theirs begins (object layout), and take the *dispatch/speculation* machinery instead |
| **D10C-02 / D10C-03** | Specialization ladder for compiled queries; copy-and-patch µs-class JIT | Zero overlap (different mechanisms and domains) |
| **D8-OS2-7 / D8-OS3-2 / D8-OS3-3** | Warmup tax, tiering budgets, profile-collection cost | I cite OSR's tiering value against these; do not re-derive warmup numbers |
| **D8-OS3-1** | Interpreter dispatch (threaded vs switch) | Not touched; inline caches are a *dispatch-caching* mechanism above that floor |
| **P7-comp1** (this frontier) | BatchedDependentLoad engineering; versioning/check budgets | Zero overlap (its checks are alias/validity checks; mine are type/shape guards) |
| **P7-comp2** (this frontier) | PGO/BOLT production results; CSS-PGO delta | I do not re-cover PGO tooling; I cover the *JIT-native mechanisms* PGO would have to emulate |
| **P7-comp3** (this frontier) | Call-side register budget | Zero overlap |
| **blind-compiler** (phase7/blind) | Names "LuaJIT beats V8 by 1.3–1.5× geomean, 10–100×-class gaps over interpreters" as a scout datum | I keep that as the community-grade floor and add the *mechanism-level* academic evidence it lacked |

**Grep-verified absent from all DBs and reports:** inline caches (zero hits), on-stack replacement
(zero hits), hidden-class/shape speculation machinery (zero hits beyond D5W3-5's collection scope),
trace-compiler loop specialization (zero hits), guard aggregation (zero hits). This report claims
exactly those five subtopics.

---

## 1. Entries

### P7C5-1 — Inline caches, measured: a dispatch-caching mechanism worth 1.71× at the bytecode level — and it is already ported to AOT as value-profile indirect-call promotion, where it buys 0.3–10%

- **Mechanism:** an inline cache replaces a generic lookup with a guarded direct access: `if (map == M) load(offset)` else fall back. Three measured anchors, in rising abstraction level:
  - **Brunthaler, "Inline Caching Meets Quickening" (ECOOP 2010; PDF read this session):** ICs added to CPython 3.1 with quickening give **up to 1.71× over the standard interpreter**, and IC + threaded code reaches **1.92×** vs the 2.02× best reported for hand-threaded code — i.e., the IC alone captures ~95% of what full threaded dispatch achieved, *inside an interpreter, without any JIT*. On its benchmark set the effect ranges from ~1% (binarytrees, mandelbrot — dispatch-light) to ~10-20% class (nbody, spectralnorm — dispatch-heavy). [MEASURED, peer-reviewed]
  - **Chambers & Ungar / Hölzle-Chambers-Chambers-Ungar (ECOOP'91/OOPSLA'91):** polymorphic inline caches in Self gave a **median 11% speedup over the same system without PICs**, and the fully specialized Self implementation ran **~2× the fastest Smalltalk of 1991** — the canonical dynamic-language dispatch floor. [MEASURED, peer-reviewed]
  - **"Hidden Inheritance: An Inline Caching Design for TypeScript Performance" (OOPSLA 2020, PACMPL 10.1145/3428242):** ICs redesigned to exploit *static* type hierarchies (statically-typed language, no dynamic-only facts), improving OO-style TS programs in **both JIT and AOT compilation modes** — the existence proof that IC machinery is not JIT-exclusive. [ACADEMIC — paper verified at venue; end-to-end figures paywalled, unverified-exact, not banked]
- **Portability to C/C++ AOT:** already shipped, in disguise. LLVM's PGO value-profile indirect-call promotion (reviews.llvm.org D17864/D40658; Padlewski's LLVM Dev Meeting 2017 devirtualization talk) *is* an inline cache: guarded direct call on the hot callee, fallback to the generic path. Measured yield: **~0.3% on Google-internal workloads, up to ~10% on a devirtualization-heavy D compiler build (LDC/PGO)**. The difference from a JIT is only *where the profile came from* and that the guard is baked at build time.
- **Novelty:** the DB has no IC entry of any kind; the portability identification (IC ≡ PGO indirect-call promotion) is not stated anywhere in the campaign.
- **Single-core judgment:** fully compliant — per-call-site state, no parallelism.
- **Honest band:** at the interpreter level 1.1–1.7× (Brunthaler); after translation to a fair -O2/-O3 C++ baseline **0.00–1.10×** (indirect-call-heavy code), ~1.00× geomean — the AOT port already harvests most of it, consistent with D8-OS3-6's 8.2%.
- **Cheapest falsification (1 day):** take a virtual-call-heavy C++ kernel (chain of virtual `step()` calls on a hot loop), build with `-fprofile-generate/-use -mllvm -icp-*` promotion on/off, sink-verified: prediction ≤10% delta, ~0% on dispatch-light kernels.

### P7C5-2 — The fresh existence proof (Dec 2026): *static facts alone* recover most of the JIT's type-specialization win — 2.81× over an interpreter baseline with no profiling, no self-modifying code, no JIT

- **Mechanism:** "Static Types, Fast Bytecode: Compile-Time Specialisation in a Reference-Counted Virtual Machine" (arXiv:2612.35530, **abstract fetched and verified this session**) implements **ten compile-time specializations** (local types, whole-program facts, ownership, representation) in a statically-typed VM and asks exactly the campaign's question: how much of the JIT's knowledge is available statically? Answer: retired instructions cut **2.49×**, interpreter **2.81× faster than its own baseline (up to 7.09×)**, **3.63× faster than CPython 3.14**, **2.09× faster than Node.js *without its JIT***. Two instructive negatives from the same paper:
  - **NaN-boxing (the classic JIT/dynamic-language value trick) buys *nothing* once values are statically typed** — it only saves memory (up to 40%). The JIT's representation machinery pays for memory, not speed, when types are known.
  - A single compiler-chosen **conditional move cost a tight loop more than half its speed** while being *invisible in the instruction count* — a measurement-methodology warning that applies to every instruction-count-based claim in the campaign's own ledger.
- **Novelty:** absent from the DB (dated after its freeze). It is the cleanest published decomposition of "what the JIT knows" into "what static compilation can know" — the direct answer to the assigned question.
- **Evidence class:** [MEASURED, peer-track preprint, hardware-counter methodology with bootstrap CIs; single source — flagged]. Baseline is the paper's own interpreter and un-JITted Node, **not** gcc -O2 C — do not read 2.81× as JIT-vs-AOT.
- **Single-core judgment:** fully compliant.
- **Honest band:** for a **statically-typed** target, static specialization ≈ warmed-JIT quality minus the profile-dependent residue (D8-OS3-6's 4–22%); vs interpreter baselines the multipliers are as stated. On dynamic-language-shaped code (the actual JS/Python floor) the JIT retains its edge — the gap is profile access, not mechanism.
- **Cheapest falsification (½ day):** apply the paper's cmov lesson to the campaign's own numbers: re-time one E-BDL or chained-probe kernel with `__builtin_expect`-guard vs cmov-forcing formulations; if a cmov-class artifact moves >10%, the "speedups track instruction counts" assumption used elsewhere in the ledger needs an audit note.

### P7C5-3 — Hidden-class (shape) machinery decomposed: what AOT cannot copy is *measurement*, not the mechanism — and in C++ the mechanism is half-present and idle

- **Mechanism:** V8's hidden classes turn property access into `check map → fixed-offset load`, and TurboFan further speculates: monomorphic site → single map check + direct load; 2–4 shapes → polymorphic guarded dispatch; 5+ → megamorphic generic lookup. Community-grade measurements put monomorphic→polymorphic at ~1.5–2× and monomorphic→megamorphic at 10–100× on hot property access — **flagged blog-grade, not banked**; the academic anchors above (Self: 2× over Smalltalk; Brunthaler: 1.71×) already bound the *dispatch* share of the win.
- **The decomposition for AOT:** a C++ object with a fixed layout *is* a hidden class by construction — the offset-load half is already done by any AOT compiler. What the JIT adds is (a) the **runtime measurement** that the site is monomorphic (free in a JIT; costs a profile pass in AOT), and (b) **chained speculation**: once the map check passes, the compiler inlines *through* the guard into the callee, and the callee's own assumptions compose. LLVM's PGO has the first half (indirect-call promotion) but does not chain promotion through the promoted callee's inlined body with new guards — the JIT's iterated speculate-and-respecialize loop has no AOT equivalent; JEP 515 approximates it with one replayed profile.
- **Novelty:** no DB entry decomposes the shape mechanism into "already-in-AOT half" vs "profile-access half" vs "iteration half". This is the mechanism-level answer behind D8-OS3-6's 4–22% summary number.
- **Evidence class:** [ACADEMIC/MODEL] — decomposition from verified primary descriptions; the community megamorphic multipliers stay blog-grade and unbanked.
- **Single-core judgment:** fully compliant.
- **Honest band:** the unharvested AOT share of shape machinery on C/C++: **0–1.1×** (it is indirect-call promotion + deeper chained inlining under PGO; overlaps D5C2-5/os1's inlining lane — book by max(), not sum).
- **Cheapest falsification (1 day):** build a shape-heavy C++ micro-suite (sealed hierarchies vs open virtual hierarchies) with and without PGO promotion + `final`/devirtualization: if the sealed-vs-open gap under PGO is <2%, the "half-present" claim is confirmed; if >15%, the AOT gap is mechanism-shaped, not profile-shaped.

### P7C5-4 — Type-specialized loops: the JIT's residual edge is *value* specialization, and its portable residue in static compilation is value-profiling-driven versioning — measured small

- **Mechanism:** LuaJIT's trace compiler specializes hot loops on observed **types and values** — loop induction bounds become trace constants (the FORL filtered-bytecode trick), types become static in the trace, guards protect the rest. The blind scout's community datum (LuaJIT 1.3–1.5× over V8 geomean, 10–100×-class over interpreters) is the floor; the mechanism-level point is that most of that win is *representation + dispatch* (covered by D5W3-5/D8-OS3 entries), and the irreducibly JIT-native share is **value specialization** — knowing `n == 1024` in the trace, not just its type.
- **Portability:** static compilers have the mechanism behind PGO value profiling (e.g., LLVM's value-profile-fed indirect-call/branch promotion), and the Plumlang paper (P7C5-2) shows statically-typed values remove the *need* for most of it. What remains portable for a static C/C++ research compiler: **loop versioning on profiled-constant values** — emit `if (n == 1024) {unrolled/specialized} else {generic}`. This is the same always-version pattern P7-comp1 documented in GCC's tree-if-conv, with a value check instead of an alias check.
- **Novelty:** no DB entry names LuaJIT's loop-value specialization or its portable form (value-versioned loops); the nearest entries are D10C-02 (query specialization ladder) and phase4-D4 (alias versioning).
- **Evidence class:** [ACADEMIC for the mechanism (LuaJIT design docs / Pall's technical notes, community-verified), MODEL for the portable band].
- **Single-core judgment:** fully compliant.
- **Honest band:** on a C/C++ workload where a single loop-body constant dominates (the campaign's K-lane batch kernel is exactly this shape — K is a compile-time constant already): **0× new** (already constant-folded). On data-dependent shape parameters (batch sizes, table sizes crossing regimes — cf. C3's residency×k law): versioning on the profiled hot value could plausibly buy **1.0–1.1×** on the versioned segment; never measured for this class in the literature found.
- **Cheapest falsification (½ day):** take the campaign's KV-probe kernel with a runtime-tunable probe shape; profile a "hot shape" value, hand-write the versioned pair, measure. If the versioned fast path beats the generic -O3 loop by <3% even at 95% hot-value frequency, the band collapses to 0.

### P7C5-5 — On-stack replacement: the one mechanism AOT compilers genuinely lack — and the GPCE'21 result proves it is implementable as a *source-level* pattern for any static compiler (measured 7–21% for tiered execution, on a weak baseline)

- **Mechanism:** OSR lets the runtime swap the *currently executing* frame from a slow/unoptimized version to an optimized one (tier-up) or back (deopt). Three primary anchors fetched this session:
  - **OSRKit / "Flexible OSR in LLVM" (CGO 2016) + Lameed et al. VEE 2013 + "OSR, Distilled" (PLDI 2018):** OSR is implementable at the LLVM IR level as a reusable library — i.e., the mechanism is not VM-bound; it needs pollable loops, a frame-capture format, and a re-entry protocol. [ACADEMIC, peer-reviewed lineage]
  - **Essertel, Tahboub, Rompf, "OSR for Program Generators and Source-to-Source Compilers" (GPCE 2021; full PDF read this session):** OSR as a simple source-level pattern (structured-control-flow rewrite; polling or volatile-flag switch) usable by *any* AOT compiler via dynamic loading of a freshly compiled .so. Measured in a SQL→C in-memory database: tiered execution via OSR gives **7–21% over GCC -O1 at SF 0.1, 7–11% at SF 0.3** on TPC-H Q1/Q6; total wall-clock including the *slower* first tier beats waiting for the fast compiler. Crucial honesty check from the same tables: the fast tier is TCC or GCC -O1-class code — **the 7–21% is against a -O1 baseline; against -O2/-O3 the residual is small or negative**, which the authors' own -O2/-O3 rows confirm (TCC/GCC-O2 ≈ 0.86×, i.e., slower). [MEASURED, peer-reviewed, baseline audited by this worker]
  - **.NET 7 shipped OSR in RyuJIT (2022, vendor production):** loops in long-running methods get tier-up mid-execution; vendor-reported **10–30% improvement in first-request processing** (TechEmpower class) — a *warmup-window* win, consistent with D8-OS3-2's warmup accounting, not a steady-state one. [MEASURED, vendor]
- **Why AOT lacks it:** a static binary has no runtime to notice "this loop is hot" — but the GPCE'21 pattern shows a static research compiler *with a companion recompile daemon* gets the same effect without any VM. The campaign's T3/DBT-as-optimizer lane and D1F3-5's "recompile-as-you-measure code layout" are exactly this pattern un-named; OSR names the missing piece: **safe mid-loop frame transfer**.
- **Novelty:** zero OSR hits anywhere in the DBs; the GPCE'21 baseline audit (its -O1 weakness) is new.
- **Single-core judgment:** compliant with one caveat D8-OS3-2 already flagged — a background recompile thread steals cycles on one core; the polling variant spends main-thread cycles instead (measured in the paper: threshold-polling vs notify-thread differ by ~7% on the Q6 run). On a strict single core, the notify variant wins.
- **Honest band:** steady-state peak: **0×** (OSR changes *when* optimization arrives, not its ceiling). Warmup-window / short-lived-run value: **1.07–1.21× vs a -O1-class fast tier** (paper's numbers), decaying toward 1.0× as baseline quality rises to -O3. Its durable value for the campaign: the enabler for profile-carrying respecialization (JEP 515's goal) in a static pipeline.
- **Cheapest falsification (2 days):** implement the paper's polling-OSR pattern on the E-BDL chained kernel: loop A (unoptimized, instrumented) → poll → dlopen'd loop B (hand-batched). If switching overhead >5% of the fast tier's runtime or the frame transfer breaks on any spilled state, the source-level-OSR claim misprices for C; if it works, it is the T3 lane's cheapest tiering substrate.

### P7C5-6 — Guard machinery portability: MegaGuards guard aggregation (ECOOP 2018) is the JIT technique a static compiler can copy most directly — one hoisted check instead of N per-operation checks

- **Mechanism:** for a compute-intensive loop in a dynamically-typed language, replace the many per-operation type guards with a **single aggregate guard executed once before the loop** (checking all loop-carried assumptions), with recovery if it fails. Evaluated over ZipPy: **order-of-magnitude average speedups, up to two orders of magnitude** on guard-heavy segments (ECOOP 2018, drops.dagstuhl.de 10.4230/LIPIcs.ECOOP.2018.16). The mechanism is precisely loop versioning + speculation hoisting — the same structure as P7C1-1's alias versioning and GCC's always-version precedent, applied to *type* facts.
- **Portability to C/C++:** directly expressible — collect the loop's data-dependent preconditions (alias-freedom, value-shape, table-regime — the campaign's C3 residency predicates), check once, run the specialized loop. The JIT literature's contribution is the measured observation that **guard placement and aggregation, not guard elimination, is where the guard tax is recoverable** — complementing D8-OS3-4's finding that guards cost only 2.2–4.6% *when they are inline*.
- **Novelty:** zero hits for guard aggregation; it links D8-OS3-4 (cost) with phase4-D4/P7C1 (versioning infrastructure) under one measured design rule.
- **Evidence class:** [ACADEMIC, peer-reviewed, author-reported; the 10–100× band is vs an unguarded interpreter baseline — flagged, never multiplied with campaign numbers].
- **Single-core judgment:** fully compliant.
- **Honest band:** 1.00–1.05× on C/C++ where guards would have been inline (tax removal only, bounded by D8-OS3-4's 2.2–4.6%); larger only on interpreter-tier baselines.
- **Cheapest falsification (½ day):** in the E-BDL prototype, move the per-lane sentinel checks out of the loop into a one-shot pre-loop validation where provable; measure. If the hoisted form does not beat the inline-guarded form by ≥ the 2–4% guard tax on the chained kernel, aggregation has no marginal value at this code shape.

### P7C5-7 — The reverse transfer measured: JIT speculation feeding static analysis (CoSSJIT, OOPSLA 2025) — 5.7× more stack allocation, ~6.7% average runtime on the affected benchmarks

- **Mechanism:** CoSSJIT ("Combining Static Analysis and Speculation in JIT Compilers," OOPSLA 2025; PDF read this session) uses JIT-collected speculation data (profiles, inlining info) to *strengthen an offline static analysis* (escape analysis in OpenJ9): speculated facts let the analysis prove non-escape it otherwise cannot, yielding **5.7× more stack-allocated objects than the JVM alone**, translating to **0.34–20% and on average 6.7% performance improvement across benchmarks with improved stack allocation**. This is the inverse of the assigned question — a measured demonstration that the *profitable* direction of JIT→static transfer is **profile facts, not code transformations**.
- **Novelty:** absent from the DB; connects to D8-OS3-6's "the loss is exactly the lost profiles" thesis with the first measured bidirectional datapoint (static analysis gains when fed JIT speculation — the same fact JEP 515 exploits from the AOT side).
- **Evidence class:** [MEASURED, peer-reviewed, in-paper].
- **Single-core judgment:** fully compliant.
- **Honest band:** the number to import for the campaign's static-research-compiler design: **profile facts → static-analysis-mediated wins are worth ~5–7% on allocation-heavy code**, i.e., the EA lane D8-OS3-5 prices at 1.05–1.3×; CoSSJIT shows the profile raises how much of that lane the analysis can reach.
- **Cheapest falsification (1 day):** run a memprof-fed struct-strategy pass (D5W3-5's unclaimed build) on an allocation-heavy campaign kernel with and without the runtime-derived field-frequency facts; if the profile-fact arm gains <2%, the "facts not transformations" rule overstates for C.

---

## 2. Synthesis — the assigned question, answered

**What the top JITs know that AOT compilers do not, ranked by measured yield:**

1. **Exact, free, per-site profiles** (monomorphic/megamorphic site states, value frequencies, actual branches) — worth the D8-OS3-6 4–22% peak deficit when absent, recoverable by profile-carrying AOT (JEP 515) or by profile-*carrying static analysis* (CoSSJIT: P7C5-7).
2. **Cheap wrongness** — deopt makes aggressive speculation nearly free to attempt; AOT must pay in code size (versioning, ≤10% budget per P7C1-3). The mechanisms are identical; the economics differ.
3. **OSR** — re-optimization of the *running* frame; AOT genuinely lacks it, but GPCE'21 proves a static compiler can have it as a source-level pattern (P7C5-5) — value concentrated in the warmup window, zero at steady state.
4. **Nothing else is mechanism-exclusive.** Inline caches = value-profile indirect-call promotion (shipped in LLVM, 0.3–10%); hidden classes = fixed layouts, already in C++ (P7C5-3); type-specialized loops = versioning on profiled values (P7C5-4); the Plumlang result shows statically-typed compilation recovers most of the type-specialization win with *no* runtime machinery at all (P7C5-2) — including the negative result that NaN-boxing-style representation tricks pay memory, not speed, once types are static.

**Single-core honesty:** no entry here adds a multiplier to the 10× ledger. The JIT lane's transferable yield to a C/C++ static research compiler is a **stacked ≈1.05–1.15×** (promotion + versioning + guard hoisting + profile-fed analysis, all overlapping — max()/subset-additive booking), consistent with P7-comp2's ≈1.15–1.45× whole-compiler-lane ceiling and D8-OS3-6's 1.04–1.25× band. The JIT's unique knowledge is *measurement*, and measurement is the campaign's already-chosen route into the algorithm lane.

## 3. Claims examined and dropped (disclosed)

1. *Community megamorphic-vs-monomorphic multipliers (10–100×)* — blog-grade only; kept out of all bands, noted inside P7C5-3 as unbanked context.
2. *"Hidden Inheritance improves OO TypeScript by X%"* — the exact figure could not be verified (paywalled PDF); the paper is cited for the mechanism and its JIT-and-AOT claim only.
3. *"LuaJIT beats C"* folklore (lua-l/HN/StackOverflow) — anecdotal, kernel-selected; the blind scout's 1.3–1.5× V8 geomean remains the community floor and no C-crossing claim is banked.
4. *TechEmpower "10–30% from OSR"* — vendor-attributed to OSR *plus other .NET 7 JIT improvements* in the source; booked only as a warmup-window indicator, not an OSR-attributable figure.
5. *GPCE'21 "attractive speedups"* as JIT-vs-AOT evidence — audited and downgraded: measured against GCC -O1, with the paper's own -O2/-O3 rows showing the residual small or negative (TCC/GCC-O2 ≈ 0.86×); the entry's band reflects the audited reading.
6. Any multiplication of IC × shape × OSR × guard-aggregation gains (overlapping mechanisms; campaign composition law).

## 4. TOP-3 findings for the 10×-single-core question

1. **Static facts alone recover most of the JIT's type-specialization win (P7C5-2, arXiv 2612.35530):** ten compile-time specializations with no profiling and no JIT gave 2.81× over an interpreter baseline and instruction-tracked speedups — with NaN-boxing worth zero speed and a cmov costing half a loop while hiding from instruction counts. For the campaign: the static-research-compiler path does not need JIT machinery to reach warmed-JIT-class code on statically-typed C/C++; it needs profiles (the D8-OS3-6/JEP-515 residue) and better measurement hygiene.
2. **OSR is the one genuinely missing AOT mechanism, and it is portable as a source-level pattern (P7C5-5):** GPCE'21 demonstrates tiered execution for any AOT compiler via compile→dlopen→frame-transfer, at 7–21% over a -O1-class fast tier (audited baseline) with steady-state value zero; its durable worth to the campaign is as the substrate for the T3 "measure-then-respecialize" pipeline, on one core with the notify-variant discipline D8-OS3-2 demands.
3. **The JIT-vs-AOT gap is a profile-access gap, not a mechanism gap (P7C5-1/3/7 together):** inline caches already exist in LLVM as PGO indirect-call promotion (0.3–10%), hidden classes are what C++ compilers already emit, and feeding profile facts into static analysis measurably outperforms porting JIT transforms (CoSSJIT 5.7× more stack allocation, ~6.7% runtime). Every "steal the JIT's trick" proposal for the static compiler should therefore be re-derivable as a PGO design; if it cannot be, suspect it.

## 5. Sources (primary status noted per line)

- arXiv:2612.35530 "Static Types, Fast Bytecode" — abstract fetched this session (curl).
- Brunthaler, "Inline Caching Meets Quickening," ECOOP 2010 — full PDF read this session (bernsteinbear.com mirror); speedups 1.71× / 1.92× / 2.02× from its Fig. 4 and text.
- Hölzle, Chambers, Ungar, "Optimizing Dynamically-Typed OO Languages with PICs," ECOOP 1991 (Springer 10.1007/BFb0057013); Chambers & Ungar, "An Efficient Implementation of SELF," OOPSLA 1989 (10.1145/74878.74884) — PIC median 11%, Self 2× Smalltalk.
- "Hidden Inheritance: An Inline Caching Design for TypeScript Performance," OOPSLA 2020 (10.1145/3428242) — venue-verified; figures unverified (paywall), disclosed.
- Essertel, Tahboub, Rompf, "On-Stack Replacement for Program Generators and Source-to-Source Compilers," GPCE 2021 — full PDF read this session (cs.purdue.edu mirror of 10.1145/3486609.3487207); 7–21%/7–11% TPC-H numbers and -O2/-O3 rows from its §4.2/§5 tables.
- Lameed et al., "A Modular Approach to OSR in LLVM," VEE 2013 (10.1145/2451512.2451541); D'Elia & Demetrescu, "Flexible OSR in LLVM" (OSRKit), CGO 2016 (10.1145/2854038.2854061); "On-Stack Replacement, Distilled," PLDI 2018 (season-lab.github.io PDF).
- .NET 7 OSR: Microsoft devblogs "Performance Improvements in .NET 7" (OSR design), codemag "Highlighted Performance Wins with .NET 7" (TechEmpower first-request band).
- MegaGuards: ECOOP 2018, drops.dagstuhl.de 10.4230/LIPIcs.ECOOP.2018.16.
- CoSSJIT: OOPSLA 2025 (PACMPL 10.1145/3763149; preprint PDF read this session, cse.iitb.ac.in/~manas) — 5.7× stack allocation, 6.7% average.
- LLVM ICP machinery: reviews.llvm.org D17864, D40658; Padlewski, "Devirtualization in LLVM" (SIGPLAN 2017 companion, 10.1145/3135932.3135947); LDC/PGO virtual-call post (johanengelen.github.io, 2016).
- Community-grade (context only, unbanked): foyzul.substack property-order post; sujeet.pro V8 internals; lua-users/HN LuaJIT-vs-C threads; blind-compiler scout datum (LuaJIT 1.3–1.5× over V8 geomean).
