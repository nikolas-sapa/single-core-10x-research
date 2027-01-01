# Phase 6 — Division: OS and Runtime — Worker d8-os3

**Worker:** d8-os3 (Phase 6, single-core-10x-research campaign)
**Date:** 2027-01-01
**Repo:** /Users/nikolassapalidis/single-core-10x-research
**Output:** this file only (staged for the phase-6 DB editor). No git, no other files touched.
**Lane:** the JIT/AOT runtime tax in depth — tiered-compilation warmup budgets
measured (V8/JVM/ART), profile-collection overhead, deopt costs, what AOT gives
up vs JIT, interpreter-dispatch costs (computed goto vs switch, threaded code),
and runtime-check elimination in managed languages (escape analysis, array-bounds
check elimination). Closing question: the honest managed-runtime tax on
single-core numeric kernels today.

---

## What I read (mandatory deconfliction inputs, in order)

1. `AGENTS.md` — evidence rules, label taxonomy, single-core purity rule.
2. `FINDINGS_MAP.md` — all-phase graded map.
3. `phase4/NOVELTY_DB.md` (full, 87 lines).
4. `phase5/NOVELTY_DB.md` — sections relevant to this lane read in full:
   `f2a_os_runtime` (OS tax, managed-runtime floors, allocators), `f5a_isa`,
   `f6a_math`, `f7a_datastructures` (head), `f8a_compilers` (compiler synthesis,
   devirt-adjacent), `f11a_autodiscovery` (ML-guided optimization); keyword sweep
   over the remainder (jit/JVM/V8/ART/interpreter/dispatch/deopt/escape/bounds/
   tiered/AOT/warmup) — no other hits.
5. `phase6/NOVELTY_DB.md` (full, 877 lines — the merged wave-1/2 database).
6. **Sibling reports (same division):** `phase6/d8-os1.md` (page-table walk
   elimination: HawkEye, mTHP/contpte, MADV_COLLAPSE, CBMM, shootdowns, pkeys,
   walk-share audit) and `phase6/d8-os2.md` (XRP, mTHP/contpte, THP dark side,
   MADV_POPULATE, VMFUNC, UINTR, **warmup-tax elimination** (CRaC / JEP 483 /
   V8 code cache / PGO native images), single-hot-thread OS mode, FUSE-io_uring,
   io_uring passthrough).
7. Adjacent division reports: `phase6/d5-compiler2.md` (devirtualization rates
   §6, PolyJIT §4, PGO gaps §5), `phase6/d2-exec1.md`/`d2-exec2.md` (execution
   models), `phase6/d9-hist2.md` (graveyard; Azul LVB).
8. Phase-1 compendium keyword sweep: `optimization_techniques/{technique_compendium,compiler,software}.md`
   — JIT/dispatch items found: SW8 "JIT specialization (V8-class) 5–50× vs
   interpreter [PROVEN]"; compiler.md §3 "Dynamic languages: tracing/JIT
   (PyPy, V8, LuaJIT) 5–50× over naive interpreters, 1–3× over AOT C on some
   workloads"; "Binary translation/JIT re-specialization: Dynamo, Rosetta 2
   10–30% steady-state recovery"; software.md "Deoptimization guards: pay a
   small tax to enable aggressive specialization".

## Deconfliction — what is already catalogued (I checked; NOT re-logged)

- **JIT specialization headline (5–50× vs interpreter)** — compendium SW8 +
  software.md; also f2a's tier ladder (Ignition→Sparkplug→Maglev→TurboFan with
  compile costs ~10 µs / ~10× cheaper than TurboFan / ~1 ms per function).
  My entries add measured *budgets* and *tax components*, not the ladder.
- **Managed-runtime floor (JVM C2 ≈1.1–1.6× of C on hot numeric loops;
  GraalVM Native Image RSS/startup)** — phase5 f2a §3. I extend with the
  *measured AOT-vs-JIT peak deficit band* and the profile-carrying-AOT fixes,
  not the floor itself.
- **Warmup-tax *elimination* mechanisms (CRaC 53 ms vs 4,352 ms; JEP 483 42%
  faster startup; V8 code cache 20–40%; PGO native images)** — d8-os2 OS-7,
  already staged. My RT-2 prices the *warmup budget itself* (how long, how many
  invocations, what the tiers cost) and adds two warmup-reduction mechanisms
  OS-7 does not have (JIT-scheduling policy, compilation offload + its purity
  flag). Explicitly written to extend OS-7, not repeat it.
- **DBT-as-optimizer (Dynamo 10–25%, Rosetta 2)** — phase4 D4 / compendium.
- **Devirtualization rates vs gains (59%/53% Firefox, ≤1% end-to-end)** —
  d5-compiler2 §6 (C/C++-side). My check-elimination entries (RT-5) cover
  *managed-runtime* EA/bounds checks, which no report touched; the
  dispatch-related parts of my RT-1 do not overlap d5-compiler2's vtable-devirt
  analysis (different mechanism: bytecode dispatch, not virtual calls).
- **ODeSSy check-removal / guard cloning** — phase5 f8a (proof-gated static
  pass). Different mechanism (static, LLVM-level) from my JIT-tier entries.
- **Division 8 lane (translation/OS tax)** — d8-os1's seven entries and the
  phase-5 f2a OS-tax table. My lane is entirely user-space runtime; the only
  touchpoint is f2a's managed-floor table, which I *decompose* below.
- **PGO/LTO class (AutoFDO 10.5%, +5–15% band)** — phase4 D4 + d5-compiler2 §5.
  RT-3's "profile collection cost" is the *cost side* the class never carried.

**Verdict: the JIT/AOT tax quantification lane (warmup budgets, profile
overhead, deopt costs, AOT-vs-JIT peak deficit, interpreter dispatch economics,
managed check elimination) is absent from every catalogue; genuinely unscouted.**

## Method

**13 web searches returned results; 3 rate-limited (429), each retried after a
30–60 s backoff and 2 of 3 succeeded.** Primary sources chased where surfaced
(JILP/TOPLAS/PPPJ/VEE/ECOOP/ISMM/OSDI PDFs and abstracts, Inria HAL, IEEE
Xplore, PyPy project pages, V8/JDK materials). Every number below is quoted
with its source and the baseline it was measured on; blog/vendor-grade numbers
are labeled as such and banded accordingly. No benchmark was run by this
worker (report-only phase); all falsifiers are designed, not executed.

---

## Entries (STAGED — do not merge from here)

### RT-1 — Interpreter dispatch on modern cores: the folklore inversion (threaded code ≈ switch) — T2 interpreter segment [MEASURED, ACADEMIC + community]

- **Mechanism.** Bytecode interpreters pay a per-bytecode dispatch: fetch,
  update PC, indirect branch through the dispatch table. Pre-2003 folklore
  (and the 2003 measurements) said this dominates interpreter runtime.
  Two generations of measurements bracket the truth:
  - **2003 (the old world):** Ertl & Gregg, "The Structure and Performance of
    Efficient Interpreters" (JILP 2003): switch-based dispatch consumed **more
    than half of runtime** in their configurations; direct-threaded interpreters
    (each opcode ends by jumping to the next handler) cut indirect-mispredict
    and instruction count, running **up to ~2× faster** than switch dispatch
    (their model bounds it at 2.55× at 12-cycle mispredict penalties); related
    CASES 2003 paper (Ertl/Gregg) documents the same for VM interpreters on
    superscalar pipelines. The dispatch loop's indirect branch is one branch
    with many targets — classic predictor-aliasing stress.
  - **2015 (the modern world):** Rohou, Swamy & Seznec, "Branch Prediction and
    the Performance of Interpreters — Don't Trust Folklore" (Inria, HAL
    hal-01100647, IEEE/bundle 2015): on Nehalem→Haswell-class cores with
    TAGE/ITTAGE-class indirect predictors, the threaded-code advantage
    **shrinks to ~0–15%** and continues to shrink each generation; the switch
    dispatch misprediction story is largely obsolete. Modern mispredict
    penalties are 13–20 cycles (Skylake ~16–20, Apple Firestorm ~13–19), and
    predictors now handle interpreter indirect branches well.
  - **2024–26 confirmations:** CPython's computed-goto vs switch: **2–4%**
    interpreter-loop speedup (nelhage's "Performance of the Python 3.14
    tail-call interpreter" analysis; SQLite: computed goto **4.4% faster on the
    interpreter, ~0.8% end-to-end** — SQLite forum, project-lead measurements).
  - **Software levers that remain live:** superinstructions / fused opcodes and
    multi-level threaded code reduce the *number* of dispatches and the target
    set of the indirect branch (Gregg, Casey, Ertl et al., "Optimizing Indirect
    Branch Prediction Accuracy in Virtual Machine Interpreters," TOPLAS 2005;
    Casey et al., multi-level threaded code) — this is what modern engines
    actually do (CPython 3.11+ specialized/fused instructions gave the big
    wins, not the goto form).
  - **Hardware direction (flagged):** arXiv:2609.34263 (2025/26) proposes a
    hardware lookahead engine supplying dispatch targets in 2–3 cycles —
    hardware, out of software scope; logged so nobody re-derives it as a
    software lever.
- **Novelty.** No DB entry covers interpreter dispatch mechanics at all; the
  compendium's "5–50× vs interpreter" line implicitly prices the interpreter
  as a monolith. The *folklore-inversion* (dispatch tuning is now worth ~2–5%,
  not 20–50%) is a de-rating entry protecting future effort.
- **Evidence class:** [MEASURED] for the 2003 and 2015 papers and the
  SQLite/CPython measurements (two community-lead-grade, two peer-reviewed).
- **Single-core applicability:** total — all effects are one-core front-end/
  predictor effects. Nothing multicore anywhere.
- **Potential gain (honest band):** switch→computed-goto on modern cores:
  **0–5% on the interpreter loop, ~0–1% end-to-end** [MEASURED];
  superinstruction/fusion redesign: **5–20% interpreter-loop** [MEASURED
  class, TOPLAS-era + CPython 3.11 evidence]; whole-tier replacement by JIT is
  the catalogued 5–50× line, not re-logged.
- **Implementation cost:** trivial (dispatch style) to moderate (fusion needs
  opcode-pair profiling).
- **Cheapest falsification experiment (~½ day):** build the campaign's W2
  numeric kernel as a toy bytecode + two dispatchers (switch vs computed goto)
  in C; paired A/B under EV-1 (phase4 D8). Prediction: <2% difference on an
  M3-class core — falsifying the folklore, not the paper.

### RT-2 — Tiered-compilation warmup budgets, measured: the tax in numbers — T1 short-lived runs [MEASURED, vendor/production-grade; extends d8-os2 OS-7]

OS-7 priced warmup *elimination* mechanisms. This entry prices the warmup
*budget itself* — what one core pays, and for how long, in the four major
tiered runtimes:

- **JVM (server class):** Lion et al. (Google), "Don't Get Caught in the Cold,
  Warm-up Your JVM," OSDI 2016: JVM warmup (time from process start to peak
  JIT performance) was **≈21 s and constant across data sizes** for
  Spark-class queries; short queries pay order-of-magnitude slowdowns because
  peak arrives after they end. Warmup cost = interpreted/baseline-tier
  execution + compilation CPU on the same core (HotSpot compiles on background
  threads, but on a **single-core host that background thread steals the
  measured core's cycles** — the tax is real even when "asynchronous").
- **V8:** tiering thresholds (invocation-count based; `--invocation-count-for-*`
  flags): Ignition→Sparkplug **~8 invocations**; Sparkplug→Maglev **~500**
  (with stable type feedback); Maglev→TurboFan **~6,000**; TurboFan compile
  ~1 ms/function vs Maglev ~10× cheaper to compile. Consequence: a function
  called a few hundred times in a short-lived script *never* reaches the
  optimizing tier — it runs Sparkplug/Maglev-class code (5–50× slower than
  tier-4 on cold/short code, per the catalogued band).
- **PyPy (trace JIT):** official guidance is to "give it at least a couple of
  seconds"; measured warmup **3.5–30 s** before peak depending on workload
  (pypy.org performance page + warmup-improvements post, 2015). Trace JITs
  pay *more* warmup than method JITs — loops must be traced before optimization.
- **ART (Android):** hybrid AOT+JIT+profile-guided recompilation; peak
  performance is **delayed by hours** because background AOT recompilation is
  deliberately scheduled during idle charging (Android Open Source Project JIT
  docs; vendor write-ups). Baseline Profiles (pre-compiled profiles shipped
  with the app) recover ~15% app performance / ~30% method-profile coverage
  [VENDOR, Android Gradle Plugin 8.2 guidance].
- **Warmup-window scheduling as a same-core lever (NEW):** Kristien et al.,
  "Mitigating JIT Compilation Latency in Virtual Execution Environments,"
  VEE 2019: a *scheduling policy* for the JIT's compilation queue ("Dynamic
  Heat" — re-rank pending compilations by continuously updated hotness) gave
  **1.32× average speedup over the state-of-the-art task-farm scheme during
  the warmup window** (SPEC CPU2006; 1.2× BioPerf; up to 2.31×) by executing
  **>48% fewer interpreted instructions** before the hot code is compiled.
  This is a *policy* change on the same core — no second processor — and no
  catalogue entry touches JIT-queue scheduling.
- **Compilation offload with a purity flag:** JITServer (IBM OpenJ9; OOPSLA
  2020 / USENIX ATC'22, Khrabrov et al.): offloading JIT compilation to a
  remote server cut warmup time **up to 87%** and local compilation CPU
  **60–75%** (cold-run local compile CPU ~81 s → ~13 s on their web workloads).
  **[PURITY FLAG]: this removes the warmup tax only by spending a second
  processor — non-compliant as a single-core technique; logged as the
  non-compliant boundary of the warmup lever, same family as io_uring SQPOLL.**
- **Novelty.** OS-7 has the elimination mechanisms; the measured budgets
  (21 s JVM / 6,000-invocation V8 / 3.5–30 s PyPy / hours ART) and the VEE'19
  scheduling policy are new. Closest catalogued: OS-7 (no budget numbers, no
  scheduling policy), f2a tier ladder (compile costs only).
- **Evidence class:** [MEASURED, production/vendor-grade] for the budgets;
  [MEASURED, in-paper] for Dynamic Heat and JITServer.
- **Single-core applicability:** budgets — total (the tax is inherently
  single-core; see the background-compile-thread note). Dynamic Heat —
  compliant. JITServer — **flagged non-compliant**.
- **Potential gain (honest band):** steady-state **0**; short-lived T1 runs
  (CLI tools, per-request, CI, batch-of-small-runs) **2–10× on the warmup
  segment** via elimination (OS-7) or **1.2–1.3× during the window** via
  scheduling alone [MEASURED, VEE'19].
- **Implementation cost:** budgets = free knowledge; scheduling = moderate
  (JVM/V8 compiler-queue internals); JITServer = out of scope.
- **Cheapest falsification experiment (~1 day):** run the campaign's W2
  numeric kernel in a JVM, wall-clock from launch to peak (paired A/B, EV-1);
  verify the warmup share of a 10 s run; then re-run with
  `-XX:TieredStopAtLevel=1` and with the JEP 483 AOT cache. If warmed peak
  arrives <5% into the run, warmup is a non-item for long T2 runs (expected);
  if short runs never reach C2, the 2–10× band is confirmed on our kernel.

### RT-3 — Profile-collection overhead: internal counters cheap (~1–3%), external instrumentation catastrophic (4×–82×) — T2 + measurement hygiene [MEASURED]

- **Mechanism.** Tiered JITs collect profiles in low tiers to feed high-tier
  speculation: invocation/backedge counters, branchtaken/notaken, receiver-type
  data in HotSpot MDOs; type-feedback in V8. Two distinct cost regimes:
  1. **JIT-internal profile collection** (tier-3 C1-with-profiling in HotSpot,
     Ignition feedback in V8): Oracle's tiered-compilation materials put the
     profiled tier at **~2.3% more instructions executed and ~1.0% lower IPC**
     vs the same tier without profiling [VENDOR/ACADEMIC, Oracle OpenJDK tiered
     compilation documentation; blog-grade precision]. The cost is deliberately
     amortized by tiering (profile only until tier-up).
  2. **External instrumentation-based profiling** (agents, -Xprof-class, manual
     bytecode instrumentation): Mueller, Binder & Marr, "The Cost of Profiling
     in the HotSpot Virtual Machine" (ISMM 2024, ACM 10.1145/3679007.3685055):
     measured application slowdowns of **4× to 82×** — instrumentation injects
     counters that (a) consume cycles and (b) **change JIT tiering/optimization
     decisions** (the observer effect), invalidating the profile's
     representativeness. Companion result: Burchell et al., MPLR 2024
     ("Towards Realistic Results for Instrumentation-Based Profilers for
     JIT-Compiled Systems") — instrumentation-based profilers on JITs
     systematically mis-measure where time goes.
- **Campaign relevance (two-fold).** (a) *Cost line:* the runtime's own profile
  tax is a real component of the warmup-window cost (RT-2) — ~1–3% during the
  profiled tier's residence, paid once. (b) *Measurement hygiene:* any
  attempt to profile our way to the managed-tax decomposition using
  instrumentation on a JITing workload changes the answer — the D8 scheduler
  confound family extends here: **never instrument a tiering workload to
  measure it; use sampling (safepoint-bias-aware) or PMU counters.** This
  extends the phase-4 D8 statistics entry (no measurement-hygiene entry for
  profilers existed).
- **Novelty.** The DBs price the PGO *gain* class (AutoFDO 10.5%, phase4 D4)
  and never the profile-*collection cost*, and no entry warns against
  instrumentation-on-JIT measurement. New.
- **Evidence class:** [MEASURED, peer-reviewed ISMM'24] for the 4×–82× band;
  [VENDOR/ACADEMIC, blog-grade ±2×] for the internal ~1–3% figure.
- **Single-core applicability:** total — profiling cost lands on the one core;
  sampling-based profilers land signal on the one core too. No flags.
- **Potential gain (honest band):** not a speedup technique — a cost line
  (−1–3% during warmup) and a measurement rule. The 4×–82× number prices
  what you must *not* do.
- **Cheapest falsification experiment (~1 hour):** run the JVM numeric kernel
  (RT-2's harness) with (i) no agent, (ii) a bytecode-instrumentation agent,
  (iii) a sampling profiler; compare peak-tier steady-state times. Prediction:
  (ii) shifts the steady state ≥1.5×; (iii) <5%. If (ii) does not shift, the
  observer effect is weaker than published on our workload.

### RT-4 — Deoptimization: checks are frequent but cheap on modern cores; events are expensive but rare; strategy tuning is a startup lever — T2 [MEASURED, ACADEMIC]

- **Mechanism.** Speculative JIT optimizations (type inference, receiver
  specialization, numeric-type narrowing) install **guard checks** whose
  failure triggers deoptimization: discard optimized code, materialize
  interpreter state, re-profile, recompile. The cost decomposes into:
  (a) *steady-state check tax* — guards execute every iteration;
  (b) *event tax* — each deopt costs µs–ms (state materialization) plus
  recompilation (~1 ms/function at TurboFan-class tiers) plus wasted prior
  compilation; (c) *thrash tax* — repeated deopts at the same site reset
  profiling (HotSpot rewrites the action to InvalidateReprofile, then
  InvalidateStopCompiling past a threshold — mechanism per ECOOP'17 below).
- **Measured:**
  - **Check tax (V8):** "Overhead of Deoptimization Checks in the V8
    JavaScript Engine" (IEEE conf. publ. 7581268, 2016): conditional deopt
    checks account for **>6.2% of dynamic instructions on average (Octane)**;
    8 of 15 Octane benchmarks carry >5 deopt checks per 100 instructions.
    But *removing* them entirely yielded only **+2.2%** on high-performance
    Intel cores (**+4.6%** on low-power Intel) — modern OoO cores absorb the
    checks (branch prediction + spare slots). The honest guard tax at peak:
    **~2–5% of runtime** [MEASURED].
  - **Event tax (Graal):** Zheng, Bulej & Binder, "An Empirical Study on
    Deoptimization in the Graal Compiler," ECOOP 2017: deopts cluster
    repeatedly at the *same sites*, wasting reprofiling/recompilation work;
    an **adaptive deoptimization strategy** (choice of strategy had negligible
    steady-state impact) improved **startup 6.4% on DaCapo/ScalaBench and 5.1%
    on Octane** mainly by avoiding wasted compilation.
  - **Kotzmann & Mössenböck (VEE 2005)** — see RT-5 — demonstrated EA in
    *dynamic* compilation that survives deoptimization, i.e., the check/event
    machinery can coexist with aggressive optimization.
- **Novelty.** The compendium has one line ("Deoptimization guards: pay a
  small tax to enable aggressive specialization") with no numbers. The
  check-tax (6.2% instr → 2.2% perf) dissociation and the strategy-tuning
  startup win are new.
- **Evidence class:** [MEASURED, peer-reviewed] (IEEE 2016; ECOOP 2017).
- **Single-core applicability:** total — guards and deopt handlers run on the
  hot thread's core. No flags.
- **Potential gain (honest band):** steady-state numeric kernels: the guard
  tax is **~2–5%** — the *floor* of what static compilation saves; strategy
  tuning: **+5–6.4% startup-segment** [MEASURED]. For stable numeric kernels
  (no polymorphism, stable types) deopt *events* ≈ 0 — the event tax is an
  OO-code phenomenon.
- **Implementation cost:** strategy tuning is runtime-internal; users get it
  for free only when the runtime ships it (Graal-class engines).
- **Cheapest falsification experiment (~½ day):** on a warmed JVM/V8 numeric
  kernel, toggle the guard-heavy specialization path (e.g., run with numeric
  types monomorphic vs one polymorphic call site); measure steady-state delta
  and count deopts (JFR `-XX:+LogCompilation` / V8 `--trace-deopt`).
  Prediction: monomorphic ≈ guard-tax floor 2–5%; one polymorphic site ≫.

### RT-5 — Managed-runtime check elimination, measured: escape analysis 27.4%, array-bounds check elimination 40% on numeric code — T1/T2 numeric kernels in managed runtimes [MEASURED, ACADEMIC]

The mission's "eliminating runtime checks in managed languages" item. Two
primary measurements, both from the JKU Linz HotSpot lineage, both peer-reviewed,
neither in any DB:

- **Escape analysis / scalar replacement:** Kotzmann & Mössenböck, "Escape
  Analysis in the Context of Dynamic Compilation and Deoptimization," VEE 2005
  (JKU; the first EA implementation that tolerates dynamic deoptimization):
  **27.4% average execution-time improvement** on their benchmark set;
  scalar replacement eliminated **~3.8 of 5.3 million allocations per run**
  in the multithreaded applications studied. Mechanism: non-escaping objects
  are decomposed into scalars — allocation, header, GC write barrier, and the
  object's memory round-trips all disappear.
- **Array-bounds check elimination:** Würthinger, Wimmer & Mössenböck, "Array
  Bounds Check Elimination for the Java HotSpot Client Compiler," PPPJ 2007:
  range-analysis BCE achieved **40% average speedup on SciMark** (dense
  numeric kernels — near the theoretical maximum for that suite) and **2%
  average / 12% max on SPECjvm98** (mixed OO code).
- **The dissociation that answers the mission's question:** check elimination
  pays **hugely on numeric kernels and marginally on OO code** — dense arrays
  with affine indices give the analysis everything it needs; pointer-chasing
  OO code gives it nothing. This is the managed-runtime mirror of the
  campaign's layout-unlocks-SIMD law: *the same kernel shape (dense,
  index-addressed, bounds-analyzable) that unlocks SIMD also unlocks check
  elimination.*
- **Modern status (context):** C2/Graal/RyuJIT all carry BCE+EA descendants
  (Graal's BCE in its lowering; .NET JIT hoists bounds checks; dynamic PGO
  feeds devirtualization). The measured JKU numbers bound the *class*, and
  nothing better has been published for BCE since — the class is mature; its
  value is conditional on (a) reaching the optimizing tier (RT-2) and (b)
  writing the kernel in the analyzable shape.
- **Novelty.** No DB entry covers EA or BCE at all (grep-verified across all
  four catalogues). Genuinely new. Distinct from d5-compiler2 §6 (virtual-call
  devirtualization, C/C++ side, ≤1.5%).
- **Evidence class:** [MEASURED, in-paper, peer-reviewed, 2005/2007 vintage —
  band applies to the class, treat exact numbers as era-baseline].
- **Single-core applicability:** total — pure compiler analysis on one core.
- **Potential gain (honest band):** on a managed numeric kernel that reaches
  the optimizing tier: **1.1–1.4×** from check elimination + scalar replacement
  vs the same code without it [MEASURED band, era-baseline]; end-to-end on
  mixed suites 1.02–1.12×. This is *inside* the already-quoted 1.1–1.6× C2-vs-C
  floor (f2a) — i.e., the floor numbers already assume these optimizations
  fire; the entry's role is to identify *which* cost component they remove and
  to warn that failing to reach tier-4 forfeits it entirely.
- **Implementation cost:** zero to the user (runtime built-in) unless writing
  kernels whose bounds/indexing the analysis cannot prove — then the fix is
  source shaping (idiomatic loops, final lengths, primitive arrays), i.e.,
  campaign-side code discipline.
- **Cheapest falsification experiment (~½ day):** write the W2 numeric kernel
  idiomatically in Java (hot loop over `long[]`/`int[]`), run on a warmed JVM
  vs a deliberately unanalyzable variant (lambda-indexed list objects); verify
  via `-XX:+PrintCompilation`/JFR that tier-4 is reached and measure the delta
  with EV-1 paired A/B. Kill criterion for the *entry*: if the idiomatic-vs-C
  gap is <5%, the managed tax on numeric kernels is smaller than the
  decomposition predicts and RT-7 must be revised downward.

### RT-6 — What AOT gives up, measured: 4–22% peak deficit vs warmed JIT, closed by profile-carrying AOT — T1/T2 [MEASURED, vendor/community]

- **Mechanism.** AOT compilation must fix optimization decisions at build
  time without runtime profiles: it cannot speculatively devirtualize on
  observed receiver types, inline to observed depth, narrow numeric types from
  feedback, or scalar-replace based on runtime escape behavior. Everything it
  gives up is a *profile* — which is why the fix is to ship profiles.
- **Measured deficit (AOT vs warmed JIT, steady state):**
  - GraalVM Native Image (Java): **8.2% lower peak throughput than HotSpot**
    on long-running CPU-bound workloads (GraalVM 24-era vendor/community
    benchmarks); ~22% in one Spring Boot service benchmark (warmed JVM ~470 vs
    ~386 RPS) [VENDOR/community, mixed rigor]; GitHub reports up to 5× on some
    numeric microbenchmarks where the JIT's runtime profiling finds
    specialization AOT cannot [COMMUNITY, single-source].
  - .NET: **NativeAOT ~4–5% slower steady-state throughput** than RyuJIT with
    Dynamic PGO on CPU-bound workloads [VENDOR/community, 2025–26 benchmarks].
  - Startup/footprint: AOT wins by orders of magnitude (catalogued in f2a §3
    and OS-7: 90–98% RSS reduction, ms startup) — not re-logged.
- **The closing mechanisms (profiles travel):** JEP 483 (Java 24, AOT cache:
  pre-loaded+linked classes, 42% faster startup — catalogued OS-7) and
  **JEP 515 (Java 25, AOT method profiles)**: a training run's method profiles
  are cached in the AOT cache and consumed at build time, moving the
  JIT's profile-guided decisions *before* first execution — the
  profile-carrying AOT class. PGO-instrumented native images are the same
  pattern (catalogued). Consequence: the JIT-vs-AOT peak gap is now an
  engineering delta, not a law, but it is *not yet zero* — no measured result
  shows profile-carrying AOT matching a warmed JIT on numeric kernels.
- **Novelty.** f2a catalogued the trade generically ("at some peak-throughput
  cost vs the JIT ... ±30%"); the measured 4–22% deficit band, the
  mechanism decomposition (all lost value = lost profiles), and JEP 515 as
  the closing move are new.
- **Evidence class:** [MEASURED, vendor/community-grade; the 8.2% figure is
  the most defensible; the 22% and 5× are single-source].
- **Single-core applicability:** total — peak-throughput deltas on one thread.
  No flags. (AOT-training runs happen offline; that is amortization, not a
  second processor.)
- **Potential gain (honest band):** choosing warmed JIT over AOT for
  compute-bound workloads: **1.04–1.25× peak** [MEASURED band]; choosing AOT
  for short-lived runs: the OS-7 warmup lever dominates. The campaign's
  numeric T1 kernels should run *warmed JIT or AOT-with-profiles*, never cold
  AOT-without-profiles.
- **Cheapest falsification experiment (~1 day):** the RT-5 Java kernel,
  three ways: warmed JVM (tier-4), GraalVM Native Image (default), Native
  Image + PGO profile. Prediction: warmed JVM ≥ Native Image default by ≥5%;
  PGO-native closes ≥half the gap.

### RT-7 — SYNTHESIS: the honest managed-runtime tax on single-core numeric kernels today — [MODEL] over [MEASURED] parts

Decomposition of what a tiered managed runtime costs one core, on a hot
numeric kernel, in each cost component, with each component's measured anchor:

| Component | Steady-state cost | Warmup-window cost | Anchor |
|---|---|---|---|
| Interpreter/baseline-tier execution before peak | 0 (amortized) | **5–50×** on tier-0/1 code; dominant for short runs | catalogued SW8 band + RT-2 budgets |
| JIT compilation CPU (same core: background threads are not free on one core) | ~0 | ~1 ms/function (TurboFan-class); 60–75% of local CPU during cold runs (JITServer's measurement of the local share) | RT-2; JITServer ATC'22 |
| Profile collection (internal, tier-3/feedback) | 0 after tier-up | ~1–3% while the profiled tier runs | RT-3 |
| Deopt guard checks | **~2–5%** | same | RT-4 (6.2% instr → 2.2–4.6% perf, V8) |
| Bounds/escape checks *if* the optimizing tier never runs | up to **~40%** (numeric) | same | RT-5 (SciMark 40%) |
| GC write barriers / allocation | **<2% avg, ≤6% worst**; ~0 for allocation-free numeric loops | same | Blackburn et al., ISMM 2004 ("Barriers: Friend or Foe?": inlined fast-path barriers 2–6%) |
| GC pauses (per-collection, off the steady loop) | workload-dependent; modern collectors 7–82% more wall-clock in the worst measured production cases (Cai et al., "Distilling the Real Cost of Production Garbage Collectors," OOPSLA 2021, arXiv:2112.07880) | — | [MEASURED] |
| Runtime metadata / code-cache I-cache pressure | uncatalogued residual, expected small; PMU-checkable | — | [SPECULATIVE] |

**Verdict (the honest answer to the mission's closing question):**
- **Steady state, hot numeric kernel, optimizing tier reached:** the managed
  tax is **~1.05–1.25× vs equivalent C** (guards 2–5% + barrier/GC residual
  0–6% + metadata residual) — consistent with, and now *decomposed from*, the
  catalogued 1.1–1.6× C2-vs-C floor. **[MODEL over MEASURED parts]**
- **Steady state, managed *pointer-chasing*/OO code:** **2–10×** of C
  (catalogued f2a floor; RT-5's dissociation explains why — nothing for the
  check-elimination analyses to bite on).
- **Short-lived runs / tier never reached:** **5–50×**, and this is the
  dominant regime for CLI/serverless/CI/batch-of-small-runs — where the
  catalogued OS-7 warmup-elimination levers (2–10×) apply. **The managed
  tax is conditional on tiering, and tiering is conditional on run length.**
- **Portfolio rule:** for T1/T2 numeric kernels, run them either warmed-JIT or
  profile-carrying-AOT; never price "managed" as a flat 10–20% — price it as
  the component table above. For the 10× endgame: the managed-runtime tax is a
  constant-factor substrate tax (~1.1× at best case), NOT a 10× lever in
  either direction; its value to the campaign is (a) the short-run regime,
  where warmup dwarfs everything (2–10× segment), and (b) measurement hygiene
  (RT-3), which protects every other number.

- **Single-core purity audit of my own entries:** RT-1 compliant (front-end/
  predictor effects); RT-2 budgets compliant (background-compile-thread point
  is that they *cost* the single core); **RT-2 JITServer and RT-3's
  multi-core-isolation notes flagged** — offload/sacrificial-core designs are
  logged only as non-compliant boundaries; RT-4 compliant; RT-5 compliant;
  RT-6 compliant (training runs offline); RT-7 inherits all flags.

## Dropped / unverifiable threads (honesty ledger)

- **"Cruise" (OOPSLA 2019, Google JVM warmup):** search surfaced only the
  OSDI'16 predecessor (Lion et al.), whose 21 s warmup figure I banked; the
  Cruise paper's own numbers could not be pulled this session → dropped.
- **PolyJIT 2.07×** — already staged by d5-compiler2 with the
  primary-PDF-unreachable caveat; not re-logged.
- **WASM-vs-JS numeric deltas (1.6–1.8×)** — community/blog-grade only
  (shape-of-code 2023 edition, GitHub benches); the candidate academic paper
  behind them could not be verified to primary-source level (author list
  unconfirmable) → dropped rather than half-claimed; the WASM-vs-JS question
  stays priced at "wasm ≥ JS on numeric, band unverified."
- **Profile-pollution in Graal as a separate named mechanism** — the ECOOP'17
  study covers the observable consequence (wasted recompilation, RT-4); the
  distinct "profile pollution" literature surfaced only as citation fragments
  → folded into RT-4, no separate entry.
- **JEP 515 exact gains** — the JEP describes the mechanism (AOT method
  profiles); I found no independent measured delta beyond JEP 483's 42%
  startup (catalogued OS-7) → mechanism banked, no new number claimed.
- **ITAGE/lookahead hardware dispatch (arXiv:2609.34263)** — hardware-only,
  flagged out of software scope inside RT-1; not a software entry.
- **Osprey/AOT-for-JavaScript-class transpilers (early 2000s)** — searched;
  only thin secondary sources; the modern JEP/GraalVM line covers the same
  mechanism better → dropped.

## Staged novelty entries (for the phase-6 DB editor)

| # | Entry | Tier | Label | One-line |
|---|---|---|---|---|
| RT-1 | Interpreter-dispatch folklore inversion (threaded ≈ switch on modern cores) | T2 (interpreter segment) | MEASURED | JILP'03: switch >50% of runtime, threaded ~2×; 2015 Inria: gap now ~0–15%; CPython/SQLite 2–5% — dispatch tuning is dead as a headline lever; superinstructions remain |
| RT-2 | Measured tiered-warmup budgets (21 s JVM / ~8-500-6000 invocations V8 / 3.5–30 s PyPy / hours ART) + Dynamic Heat scheduling 1.32× | T1 short-lived | MEASURED | extends OS-7: prices the budget and adds the only same-core warmup-window lever (JIT-queue scheduling, VEE'19); JITServer flagged non-compliant |
| RT-3 | Profile-collection cost: internal 1–3%, external instrumentation 4×–82× (ISMM'24) | T2 + hygiene | MEASURED | first cost-side entry for the PGO class; measurement rule: never instrument a tiering workload |
| RT-4 | Deopt decomposition: checks >6.2% of dynamic instr → only 2.2–4.6% perf; adaptive strategy +6.4%/5.1% startup (ECOOP'17) | T2 | MEASURED | guard tax ~2–5% steady state; event tax negligible for stable numeric kernels |
| RT-5 | Managed check elimination measured: EA 27.4% (VEE'05), BCE 40% SciMark / 2% SPECjvm98 (PPPJ'07) | T1/T2 numeric | MEASURED | numeric-kernel shape unlocks check elimination exactly as it unlocks SIMD; class mature, conditional on tier-4 |
| RT-6 | AOT gives up 4–22% peak vs warmed JIT; all lost value = lost profiles; profile-carrying AOT (JEP 515) closes it | T1/T2 | MEASURED (vendor/community) | warmed-JIT ≥ AOT by 1.04–1.25× peak on CPU-bound; run numeric kernels warmed or PGO-AOT |
| RT-7 | Honest managed-tax decomposition table (7 components, each anchored) | synthesis | MODEL over MEASURED | steady-state numeric ≈1.05–1.25×; OO 2–10×; short-lived 5–50× conditional on tiering — substrate tax, not a 10× lever |

---

## TOP-3 strongest findings

1. **RT-5 — managed check elimination is a numeric-kernel lever, measured at
   40% (SciMark BCE, PPPJ'07) and 27.4% (EA, VEE'05):** the honest managed tax
   on hot numeric kernels is mostly *checks and profiles*, and it disappears
   iff the kernel reaches the optimizing tier in an analyzable shape. The
   dissociation (numeric 40% vs SPECjvm98 2%) is the managed-runtime mirror of
   the campaign's layout-unlocks-SIMD law. Half-day falsifier on our own
   kernel.
2. **RT-2 — the warmup budgets, measured, plus the one same-core lever:
   21 s constant JVM warmup (OSDI'16), V8's 8/500/6,000-invocation tier
   ladder, 3.5–30 s PyPy, hours-delayed ART peak — and Dynamic Heat's 1.32×
   (up to 2.31×) during the window by JIT-queue rescheduling alone, no second
   processor. For short-lived T1 runs the warmup segment (2–10× with the
   catalogued OS-7 eliminators) is the only managed-runtime lever that
   matters.**
3. **RT-1 — the interpreter-dispatch folklore inversion:** the two decades of
   "computed goto / threaded code wins 20–50%" now measure at 0–5% on modern
   predictors (Rohou/Seznec 2015; CPython 3.14 2–4%; SQLite 0.8% end-to-end) —
   a de-rating that redirects interpreter work to opcode fusion/superinstructions
   (the thing CPython 3.11+ actually shipped) and protects the campaign from
   booking a dead micro-lever.
