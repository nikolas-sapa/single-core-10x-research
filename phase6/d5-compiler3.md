# Phase 6 — Division d5 (Compilers), Worker 3: Automatic algorithm substitution at scale — what could automate the campaign's CSR/SoA transformation?

**Division:** Compilers · **Worker:** d5-compiler3 · **Date:** 2027-01-01

## 0. What I read before searching (deconfliction inputs)

- `AGENTS.md` (full) and `FINDINGS_MAP.md` (full) — evidence rules, C5/CSR context (9.27×), T1/T2/T3 discipline.
- `phase4/NOVELTY_DB.md` (full, 87 lines) — confirmed catalogued: PGO/LTO/BOLT/Propeller, devirt/inlining, auto-vectorization, polyhedral/Polly, SoA/layout (generic), JIT specialization (generic), superoptimization, e-graphs compile-time, sparse formats (generic), BatchedDependentLoad pass.
- `phase5/NOVELTY_DB.md` (2422 lines; keyword-swept for flashmeta/synthesis/tvm/ansor/jit/specializ/layout/soa/sparse/mlir/alphadev/halide/numba/pypy/turbofan/v8/luajit/truffle/graal/polygeist + full read of the compiler sections ~1379–1660 and the runtime-floor section ~225–250). Confirmed catalogued: ODeSSy, UJOpt, proof-guided optimization, SCRIBE, Hydra/Minotaur/Iago/SuperCoder, eqsat 2023–26, profile-guided data-structure replacement (negative/thin), V8 tier ladder + managed-runtime floor, AlphaDev program (phase6 d11-auto1).
- `phase6/NOVELTY_DB.md` (877 lines; keyword-swept for the same terms + division sections). Confirmed catalogued from my siblings: d5-compiler1 (PreFix internals + HeapSiteSplit/ContextHeapID/ColocateAndRecycle successor design), d5-compiler2 (executed BatchedDependentLoad falsifier, ROVER/sketch-guided eqsat, eggcc effectful e-graphs, polyhedral negative verdict, PGO+LTO six-fleet corroboration, devirtualization rate-vs-gain dissociation, **Hundt PLDI'06 field-level structure layout** — the dead ancestor of profile-driven field automation).
- `phase6/c5-comp.md` context via `FINDINGS_MAP.md` (CSR representation 9.27×, C5 portfolio 14.78×).

**Deconfliction verdict — genuinely unclaimed ground for this worker:** the FlashMeta/
program-synthesis-for-optimization *construction-framework* line (GreenThumb/LENS);
TVM/Ansor-class autoscheduling with CPU-only measured results; MLIR's sparse tensor
compiler (automatic CSR/DCSR code generation); Sympiler (pattern-specialized sparse
code generation); JIT *collection-representation* specialization (PyPy list
strategies / V8 elements kinds) and the measured JS-numeric floor; the annotation-
guided AoS→SoA "data views" Clang extension line; and the hardware-side DTU data-
transformation line (logged only to be flagged out of scope). AlphaDev/FunSearch/
Presage (d11-auto1), heap-object layout (d5-compiler1), field-clustering layout
(d5-compiler2's Hundt entry), and all synthesis-for-check-elimination (f8a) are
**excluded as catalogued** — I do not re-log them; where they bound one of my
findings I cite them as priors.

**Method:** 18 web searches (2 rate-limited HTTP 429s, each followed by a 45–50 s
backoff and successful retry — no hammering); citation chains followed via paper
mirrors (USENIX/ACM/arXiv/OSTI/McGill Sable); no repo file modified except this
one; no git commands run.

---

## 1. The mission question, answered up front

**What exists that could automate the campaign's CSR/SoA transformation (9.27×
measured) for arbitrary structs?**

Nothing shipped does it profile-driven and fully automatically. The automation
landscape splits into four bands, all verified this session:

1. **Annotation-guided (semi-automatic), measured, live:** the "data views" Clang
   extension (§2) — programmer annotates fields, compiler performs the AoS→SoA
   conversion; measured **2–3× on real SPH kernels on Intel CPUs**. This is the
   nearest existing tool to the campaign's transform, minus the CSR/pointer-
   elimination part.
2. **Automatic, but DSL-bounded:** MLIR's sparse tensor compiler (§3) generates
   CSR/DCSR code *automatically* from tensor-algebra syntax — the campaign's
   representation switch exists as a production compiler feature, but only inside
   a sparse-tensor DSL, not for arbitrary C structs. Sympiler (§4) does the same
   for sparse factorizations/solves (1.5–3.8× over tuned libraries).
3. **Automatic, runtime, but collection-granularity only:** JIT representation
   specialization (§6) — PyPy list strategies, V8 elements kinds, JSC unboxed
   arrays *do* automate representation switching, measured and shipped for a
   decade — but only for element-homogeneous collections, never per-field inside
   structs. The struct-field gap is exactly where the campaign's 9.27× lives.
4. **Hardware, out of scope:** the DTU on-the-fly data-transformation line (§7)
   achieves layout automation with a dedicated engine between LLC and DRAM —
   flagged non-compliant.

The honest composed answer: the campaign's CSR/SoA win decomposes into
(a) pointer-graph elimination (algorithmic, outside compiler automation — X2's
finding), and (b) field-layout conversion (automatable, with (1)–(3) as
precedents). A profile-driven, annotation-free field-layout pass remains unbuilt;
the nearest unclaimed design is d5-compiler1's HeapSiteSplit extended with a data-
views-style field view consumer fed by memprof callstack profiles (§8).

---

## 2. D5W3-1 — "Data views": annotation-guided AoS→SoA in Clang, measured 2–3× on real scientific kernels [ACADEMIC]

- **Mechanism:** a Clang extension + annotation scheme ("data views") that lets a
  programmer declare per-struct-field storage-format intent; the compiler performs
  the AoS→SoA conversion, generates the conversion views, and keeps the annotated
  source minimally invasive (works with existing libraries). Follow-up adds
  annotation-guided GPU offloading and explicit masking replacing branches.
- **Evidence:** Radtke & Weinzierl (Durham University), arXiv:2405.12507 (2024,
  *Compiler support for semi-manual AoS-to-SoA conversions with data views*), and
  the journal version *Annotation-guided AoS-to-SoA Conversions and GPU Offloading
  With Data Views in C++*, Concurrency and Computation: Practice and Experience
  (Wiley, 2025, DOI 10.1002/cpe.70199; arXiv:2502.16517). **Measured:** replacing
  branches with explicit masking + SoA views on a heavily-templated real SPH code
  gives **2–3× on the tested kernels on Intel CPUs**; benchmarked on Intel CPU,
  ARM CPU, Grace-Hopper. CPU numbers are single-thread-relevant; the GPU-offload
  half of the paper is out of scope. [ACADEMIC, author-reported, not
  campaign-verified]
- **Novelty vs the DBs:** the DB's layout entries are heap-object placement
  (PreFix/HALO/HDS — d5-compiler1), field clustering (Hundt — d5-compiler2), and
  generic "SoA/layout". A *live, measured, Clang-integrated AoS→SoA converter* was
  never logged; this is the concrete tool the DB's generic entry pointed at.
- **Single-core purity:** yes for the CPU results (pure layout + masking; the
  branch→mask rewrite is exactly the layout-unlocks-SIMD precondition, D7's 1.45×
  interaction coefficient in production form).
- **Honest gain band:** 1.5–3× on hot struct-field kernels where the fields are
  scan-consumed (SPH-class); ~1.0–1.1× on pointer-chase-dominated kernels (the SoA
  conversion does not remove the chase — the CSR part does). [MODEL, anchored by
  the measured 2–3× and the campaign's layout law]
- **Implementation cost:** low as a *user* of the tool (annotations); the tool
  itself is published. Extending it with a memprof-driven *automatic* field-view
  proposal (no annotations) is the novel residual — medium cost, per §8.
- **Cheapest falsification experiment (~1 day):** apply the data-views extension
  to the campaign's fat-node W2 kernel (struct-heavy hash-join payload); measure
  sink-verified A/B vs the campaign's hand CSR. Prediction: recovers the field-
  layout share (≥1.3×) but not the pointer-elimination share; if it recovers
  ≥5×, the campaign's CSR attribution to representation-per-se is wrong — a
  decisive attribution experiment either way.

## 3. D5W3-2 — MLIR sparse tensor compiler: automatic CSR/DCSR code generation as a shipped production feature [ACADEMIC]

- **Mechanism:** tensor-algebra code (linalg ops on sparse tensors) + a *format
  as input, not code* design: the compiler reads a sparse tensor type (CSR, DCSR,
  block formats, encodings/dimension orders) and generates the entire sparse
  iteration/insertion/scatter code automatically, with automatic vectorization on
  dense inner dimensions (AVX512-class) and automatic storage-layout conversion.
- **Evidence:** Bik, Penporn Koanantakool, Tatiana Shpeisman, Nicolas Vasilache,
  Zhengrin Bao, Mehdi Amini et al. (Google), *Compiler Support for Sparse Tensor
  Computations in MLIR*, ACM TOPLAS 2022 (DOI 10.1145/3544559; arXiv:2202.04305).
  **Measured (in-paper):** MLIR-generated CSR code within ~parity of TACO on
  sparse kernels, **~1.27× over TACO on sparse-tensor reading/packing**
  (rowband 8K configuration), wins attributed to SIMD on dense inner rows.
  [ACADEMIC, in-paper measured; single-threaded readings confirmed in paper]
- **Novelty vs the DBs:** DBs have "sparse formats" (algorithms, generic) and the
  F3 GraphBLAS negative result (GraphBLAS 4.34× *slower* than hand-tuned CSR on
  single-thread BFS). The MLIR sparse compiler is a *third point* in that space
  and the first that is a **production compiler substrate generating the CSR
  transformation automatically** — it was never logged. It does not contradict
  F3: F3 measured a sparse-LALG *runtime*; MLIR measured *codegen* parity/better
  vs TACO on tensor algebra.
- **Single-core purity:** yes for scalar/SIMD codegen; the paper's parallel modes
  flagged out of scope.
- **Honest gain band:** for campaign kernels — the DSL boundary is the wall:
  arbitrary C structs are not tensor algebra. Band on the *class it covers*
  (any computation expressible as tensor algebra): automatic CSR conversion is
  **free** (zero manual effort vs the campaign's hand-rewritten CSR); over a
  naive edge-list baseline the X2-class win transfers, but F3 shows runtime-based
  entry points can lose. [MODEL]
- **Implementation cost:** low for covered workloads (MLIR is installed in this
  repo's toolchain per FINDINGS_MAP E3.0 note); high to bend it to non-tensor
  struct graphs.
- **Cheapest falsification experiment (~½ day):** express the campaign's BFS as
  linalg sparse ops with CSR encoding in MLIR, single-thread, and measure vs the
  campaign's hand-tuned CSR (the F3 winner). If MLIR codegen lands within
  1.2× of hand-tuned CSR, the campaign gains a *zero-effort* representation
  switch for tensor-expressible kernels; if it lands >2× slower, DSL-bounded
  automation is confirmed as still not replacing hand transformation.

## 4. D5W3-3 — Sympiler: automatic pattern-specialized sparse code — the "inspect the data structure, generate the kernel" automation pattern, measured [ACADEMIC]

- **Mechanism:** decouple the *symbolic analysis* (sparsity structure of the
  input) from the *numerical kernel* (Cholesky, sparse triangular solve, LU):
  inspect the actual sparsity pattern, then **generate specialized code** whose
  loop structure, supernode blocking, and dependency chains are derived from the
  pattern — specialization without DSL rewrite of the numerics.
- **Evidence:** Cheshmi, Kamil, Strout, Dehnavi, *Sympiler: Transforming Sparse
  Matrix Codes by Decoupling Symbolic Analysis*, SC 2017 (arXiv:1705.06575).
  **Measured:** generated code beats tuned libraries — **avg 3.8× over Eigen,
  1.5× over CHOLMOD** on sparse Cholesky/triangular-solve; symbolic analysis
  amortizes across repeated solves (and pays off even for one-shot execution vs
  Eigen). [ACADEMIC, in-paper measured, single-core subset of results]
- **Novelty vs the DBs:** never logged anywhere in phase4/5/6 or the compendiums
  (verified by grep for sympiler/taco/cheshmi/dehnavi/sparse-polyhedral — zero
  hits). It is the missing *measured* proof that "inspect data structure →
  automatically generate specialized code" beats tuned handwritten libraries —
  the same automation shape as the campaign's CSR rewrite, in a domain where it
  is published and replicated (successor line ParSy/'22–'24 refactors exist).
- **Single-core purity:** yes — the SC'17 evaluation includes sequential
  generated code vs sequential library baselines; its later parallel extensions
  (ParSy lineage) are flagged out of scope.
- **Honest gain band:** 1.5–3.8× on sparse linear-algebra segments vs tuned
  libraries [MEASURED class]; ~1.0× outside sparse-factorization-shaped kernels.
  For the campaign it is the *pattern* (pattern-aware codegen) more than the
  domain.
- **Implementation cost:** high to generalize; low to test.
- **Cheapest falsification experiment (~1 day):** rerun Sympiler's published
  Cholesky/triangular-solve comparison on one modern core (its code is open) vs
  current Eigen 3.4/CHOLMOD; if the 2025 libraries have closed the gap to <1.2×,
  the automation wins were baseline-era and the class gets demoted like
  GraphBLAS was. Either result is bankable.

## 5. D5W3-4 — TVM/Ansor-class autoscheduling applied to CPU-only workloads: measured, but domain-bounded [ACADEMIC]

- **Mechanism:** search over schedule spaces (tiling, ordering, fusion, unroll)
  guided by **learned cost models** (AutoTVM's gradient-boosted trees; Ansor's
  sketch-based space + learned ranking; MetaSchedule/TensorIR's RL + measured
  trace replay) — the "hardware-aware neural architecture for kernels" line: the
  cost model learns the hardware, the search learns the kernel's schedule.
- **Evidence:**
  - *Ansor* (Zheng et al., OSDI 2020): on **Intel CPU operators** vs AutoTVM/
    FlexTensor/Halide auto-scheduler, speedup band **1.1–22.5×** (vs AutoTVM
    specifically 1.0–21.8×; paper mirrors agree on the range). [ACADEMIC,
    in-paper measured]
  - *TensorIR/MetaSchedule* (Feng, Zheng et al., ASPLOS 2023, DOI
    10.1145/3575693.3576933): competitive with hand-optimized libraries on x86
    CPUs. [ACADEMIC, in-paper measured]
  - Caveat (mine, from the papers' evaluation tables): the entire band is on
    **dense tensor operators** (matmul/conv/pooling) — regular, affine,
    vectorizable. No published Ansor-class result exists for pointer-chasing or
    dependent-load kernels.
- **Novelty vs the DBs:** TVM/Ansor/autoscheduling never appears in any
  catalogue (verified by grep: tvm/ansor/autosched → zero hits in phase4/5/6).
- **Single-core purity:** yes — CPU-operator results are measured on single
  cores in the papers (multi-thread variants exist and are flagged).
- **Honest gain band for the campaign:** on regular dense segments, autoscheduling
  is a **free 1.1×–several× vs naive schedules** (the 22.5× tail is vs weak
  baselines); on the campaign's irregular kernels: **~1.0×** — the schedule
  space (tiling/ordering of affine loops) cannot express load-batching of
  dependent addresses (d5-compiler2's §1 measured that no existing pass
  restructures load→address recurrences; Ansor's sketch rules are affine-loop
  transformations and inherit that wall). [MODEL, anchored by the measured band
  and the d5-compiler2 falsifier]
- **Implementation cost:** low to apply to regular segments (TVM is mature);
  the cost is recognizing which campaign kernels are schedule-space-coverable.
- **Cheapest falsification experiment (~1 day):** run TVM MetaSchedule
  autotuning on one regular campaign kernel (the CSR scan is too irregular; use
  the dense re-partition kernel) vs `-O3`; also run it on `probe_chain` and
  record zero improvement as the honest negative datapoint.

## 6. D5W3-5 — JIT representation specialization: the mechanism exists for collections, is missing for structs — and the measured JS numeric floor is ~2× [ACADEMIC + MEASURED-floor]

- **Mechanism:** dynamically-typed-language JITs *automatically specialize data
  representation at runtime*: PyPy **list strategies** (per-list representation
  chosen from observed element types: unboxed int/float/str lists, empty/one-element
  strategies), V8 **elements kinds** (SMI-only/double/object arrays, unboxed),
  JavaScriptCore's unboxed double/contiguous storage. This is a shipped,
  default-on, zero-annotation automation of exactly the "choose the right
  representation" transformation — at *collection* granularity.
- **Evidence:**
  - Bolz, Diekmann, Tratt, *Storage Strategies for Collections in Dynamically
    Typed Languages* (OOPSLA 2013; soft-dev.org PDF) — the strategy mechanism,
    with measured per-benchmark effects; PyPy overall ≈5–6× CPython on real
    benchmarks, representation strategies a major contributor. [ACADEMIC,
    in-paper measured]
  - Herrera, Chen et al. (McGill Sable), *Numerical Computing on the Web* /
    *WebAssembly and JavaScript Challenge* (2018): **sequential JS is within
    ~2× of native C on many scientific applications**; WASM closes most of the
    rest. [ACADEMIC, measured]
  - f2a (phase5) already logged the V8 tier ladder floor (~2–3× C hot loops) —
    my contribution is the *representation-specialization mechanism* and the
    McGill numeric-kernel floor, not the tier ladder.
- **Novelty vs the DBs:** new. The DB's only JIT entries are the generic
  "JIT specialization" and the f2a runtime floor; nobody logged that
  **representation-switching automation is already solved in JITs at collection
  granularity and unsolved at struct-field granularity** — which is the sharpest
  statement of the mission gap.
- **Single-core purity:** yes (all sequential measurements).
- **Honest gain band:** inside a JS/Lua/Python numeric kernel: the JIT floor
  (~2× of C) is the *bound* — you cannot win back what the runtime's object
  model spends; the strategy mechanism is how the floor is reached. For the
  campaign the value is a **design precedent**: a memprof-profiled
  "struct-strategy" pass that picks per-struct representations (SoA fields,
  unboxed tag-less hot fields) is the field-granularity analogue of list
  strategies. [MODEL for the analogue; MEASURED for the precedent]
- **Implementation cost:** the runtime precedent cost nothing to adopt; a
  struct-strategy LLVM pass is medium (legality = d5-compiler1/2's noted hard
  part).
- **Cheapest falsification experiment (~½ day):** measure the same numeric
  kernel in (a) C AoS, (b) C SoA, (c) V8 typed-array JS, (d) V8 object-array JS
  (the JIT's automatic specialization); the (d)−(c) delta *is* the measured cost
  of struct-representation non-specialization in the most-deployed JIT on
  Earth — a direct campaign-attributable number.

## 7. D5W3-6 — [FLAGGED OUT OF SCOPE] Programmable data layouts via on-the-fly hardware transformation (DTL/DTU)

- **Mechanism:** a Data Transformation Unit between LLC and DRAM executes a
  Data Transformation Language program, gathering scattered elements into dense
  logical cache lines transparently — layout automation with zero software
  materialization.
- **Evidence:** *Programmable Data Layouts via On-The-Fly Data Transformation*
  (BU DiSC lab, ASPLOS'27 submission; arXiv:2610.15193), evaluated on a
  FireSim quad-core RISC-V SoC. [ACADEMIC, in-paper SIMULATED (FPGA-emulated)]
- **Single-core flag:** **non-compliant as-built** — it is dedicated hardware in
  the memory path (the campaign's rule: hardware-in-memory-path automation is a
  hardware proposal, not a compiler technique). Logged so the DB holds the
  boundary; its *software extraction* (compile-time layout materialization that
  mimics the DTU's transforms) is subsumed by §2/§8.

## 8. D5W3-7 — The synthesis-for-optimization line, resolved: FlashMeta is a negative; GreenThumb/LENS are the real measured line [ACADEMIC]

- **FlashMeta** (Polozov & Gulwani, OOPSLA 2015): a framework for
  programming-by-example inductive synthesis (data-driven domain-specific
  deduction), deployed in PowerShell/Cortana-class PBE tools. **Verdict: negative
  for this campaign** — it synthesizes *programs from examples*, not optimized
  code; its "optimizations" are synthesis-pipeline efficiency. Logged to close
  the mission's pointer honestly; do not spend budget.
- **GreenThumb** (Phothilimthana, Thakur, Bodík, Dhurjati, **CC 2016**, DOI
  10.1145/2892208.2892233): an extensible **superoptimizer-construction
  framework** — decompose compilation into synthesis subproblems (partitioning,
  **layout**, codegen), retargetable search (enumerative/stochastic/SAT).
  **Measured 1.7–10× on compute-intensive kernels vs conventional optimizing
  compilers.** [ACADEMIC, in-paper measured]
- **LENS** (Phothilimthana et al., ASPLOS 2016): stochastic superoptimization
  with probabilistic models to guide search. [ACADEMIC]
- **Novelty vs the DBs:** the DB's superoptimization frame (SW9; f8a's
  Souper/Hydra/Minotaur/Iago/SuperCoder) covers *fragment rewriting of existing
  code*. GreenThumb's decomposition — where **data-layout choice is itself a
  synthesis subproblem with a 1.7–10× measured yield** — was never logged, and
  it is the published ancestor of "synthesize the layout" (vs profile-fix the
  layout): the direct automation route for the field-layout half of CSR/SoA.
- **Single-core purity:** yes (kernels, single core).
- **Honest gain band:** 1.7–10× is on compute-intensive *kernels* vs 2016
  compilers [MEASURED in-paper]; representative-code transfer band 1.1–1.5×
  [MODEL]; fragment-scope limits apply (SW9 economics) unless Hydra-class
  amortization (f8a) is applied.
- **Implementation cost:** high (framework construction); the reusable idea is
  cheap (layout-as-synthesis-subproblem in the HeapSiteSplit search space).
- **Cheapest falsification experiment (~1 day):** add one layout-variant
  dimension (SoA vs AoS vs hot/cold field split) to the e2f probe's variant
  enumeration and let a search (even exhaustive, 3–5 variants) pick the layout
  from measurements; if measured-selection beats hand-choice on a *new* kernel,
  "layout as synthesis subproblem" is validated cheaply.

## 9. D5W3-8 — Talk-grade pointer: Structure Peeling Using Runtime Memory Identifiers (SPRMI), LLVM Dev Meeting 2023

- A 2023 LLVM Developers' Meeting talk presenting structure peeling driven by
  runtime memory identifiers, described in the program as an AoS→SoA-class
  optimization. No paper, no published numbers found this session; web-search
  synthesis of its mechanism is otherwise [DROPPED] per the honesty rules —
  banked only as a **pointer** that industrial interest in automatic SoA-class
  passes reached the LLVM forum in 2023. Cheapest follow-up: obtain the talk
  slides (llvm.org/devmtg/2023-10/) and grade properly. [ACADEMIC, talk-grade,
  no numbers]

## 10. Dropped / unverifiable this session

- **FlashMeta as a kernel-optimization framework** — negative verdict (§8), kept.
- **LuaJIT numeric-kernel "close to C" claims** — multiple blog/forum
  measurements, mutually inconsistent (one C-vs-LuaJIT-FFI measurement showed
  C 0.607 s vs LuaJIT-FFI 47.8 s on the same workload) — blog-grade,
  contradictory; dropped rather than band-averaged. The academic McGill floor
  (§6) replaces it.
- **"Hardware-aware neural architecture" beyond cost models** (NAS-derived
  kernels) — the mission phrase resolves to the learned-cost-model line inside
  Ansor/TensorIR (§5) plus d11-auto1's AlphaDev program (catalogued); no
  distinct uncatalogued hardware-aware-NAS-for-CPU-kernel result survived
  verification.
- **TALC** (IISc lineage, *Data Layout Optimization for Portable Performance*,
  Springer'15; OSTI LLNL-TR): automatic layout selection measured **1.02–1.10×
  on Intel Sandybridge** (IRSmk/LULESH) with the larger claims (22× IRSmk on
  POWER7, 7.4× parallel) being other-architecture/parallel results. Kept as an
  honest *negative anchor*: automatic layout selection on x86 single core
  yielded ~1.1× on structured-grid codes — consistent with d5-compiler2's
  layout-automation bands. [ACADEMIC, in-paper measured]
- **Halide auto-scheduler standalone CPU numbers** — verifiable only
  secondhand via the Ansor comparison (§5); no independent primary number
  banked.

---

## Staged NOVELTY_DB entries (for the phase-6 editor; do not merge from here)

- **D5W3-1** Data-views Clang AoS→SoA extension (arXiv:2405.12507; CCPE 2025,
  DOI 10.1002/cpe.70199): annotation-guided semi-manual SoA conversion +
  branch→mask; **2–3× measured on SPH kernels, Intel CPU**; nearest existing
  route to automating the field-layout half of the campaign's CSR/SoA;
  attribution falsifier 1 day. [ACADEMIC]
- **D5W3-2** MLIR sparse tensor compiler (TOPLAS 2022, DOI 10.1145/3544559):
  automatic CSR/DCSR code generation from tensor algebra, format-as-input;
  ~1.27× over TACO packing, parity on kernels; free representation switch for
  tensor-expressible kernels; MLIR-vs-hand-CSR falsifier ½ day. [ACADEMIC]
- **D5W3-3** Sympiler (SC'17, arXiv:1705.06575): sparsity-pattern inspection →
  auto-generated specialized sparse kernels; **3.8× over Eigen, 1.5× over
  CHOLMOD** (single-core subsets); the measured "inspect structure, generate
  kernel" pattern; re-run vs 2025 libraries falsifier 1 day. [ACADEMIC]
- **D5W3-4** TVM/Ansor/MetaSchedule autoscheduling on CPU-only (OSDI'20
  1.1–22.5× on Intel CPU operators vs AutoTVM/FlexTensor/Halide-scheduler;
  ASPLOS'23 competitive-with-hand-optimized on x86): free 1.1×–few× on regular
  dense segments, ~1.0× on irregular campaign kernels (affine schedule space
  cannot express load→address recurrences — d5-compiler2 §1 falsifier).
  [ACADEMIC]
- **D5W3-5** JIT collection-representation specialization (PyPy list
  strategies, OOPSLA'13; V8 elements kinds; JSC unboxed storage): shipped,
  automatic, default-on representation switching — collection-granularity only;
  struct-field granularity is the open gap the campaign's 9.27× lives in;
  McGill numeric floor: sequential JS ≈ within 2× of C (2018). [ACADEMIC +
  MEASURED floor]
- **D5W3-6** DTL/DTU on-the-fly hardware data transformation (arXiv:2610.15193,
  ASPLOS'27 sub): layout automation by dedicated LLC→DRAM hardware engine —
  **flagged non-single-core-compliant**; logged as boundary only. [ACADEMIC,
  SIMULATED on FireSim]
- **D5W3-7** Synthesis-for-optimization resolution: FlashMeta (OOPSLA'15) =
  PBE tooling, negative for kernels; **GreenThumb (CC'16) superoptimizer-
  construction framework with layout as a synthesis subproblem, 1.7–10× on
  compute-intensive kernels vs conventional compilers** + LENS (ASPLOS'16) —
  the published ancestor of layout-as-synthesis; variant-enumeration falsifier
  1 day. [ACADEMIC]
- **D5W3-8** SPRMI structure-peeling talk pointer (LLVM Dev Meeting 2023) —
  talk-grade, no numbers, slides to be graded. [ACADEMIC, talk-grade]
- **Negative anchor** TALC automatic layout selection: 1.02–1.10× on x86
  single-core structured-grid codes. [ACADEMIC]

---

## TOP-3

1. **The struct-field representation gap is the finding (D5W3-1 + D5W3-5).**
   Automated representation switching *exists and is measured* on both sides of
   the gap — annotation-guided AoS→SoA in Clang (2–3× on real SPH kernels) at
   the static end, JIT collection strategies in every major runtime at the
   dynamic end — but nothing does it profile-driven and field-granular for
   arbitrary structs, which is precisely where the campaign's 9.27× CSR/SoA
   win lives. The unclaimed build is small: a memprof-fed field-view proposal
   pass on top of d5-compiler1's HeapSiteSplit and the published data-views
   machinery. The 1-day attribution falsifier (data-views on the W2 kernel,
   predicting it recovers the field-layout share but not the pointer-
   elimination share) is decisive for how the 9.27× is decomposed.
2. **Sympiler (D5W3-3) is the uncatalogued measured proof that "inspect the
   data structure, generate the specialized kernel" beats tuned human
   libraries** (3.8×/1.5× vs Eigen/CHOLMOD, SC'17, single-core) — the
   algorithm-substitution-by-codegen pattern the mission asks about, in a
   domain where it shipped; cheap to re-verify against 2025 libraries, and
   demotable the same way GraphBLAS was if the gap has closed.
3. **Two honest bounds that protect the portfolio:** (a) TVM/Ansor-class
   autoscheduling — never previously logged — is measured strong (1.1–22.5×)
   only on regular dense tensor operators and is structurally blind to
   dependent-load recurrences (~1.0× on campaign kernels, consistent with the
   executed §1 falsifier of d5-compiler2); (b) the synthesis-for-optimization
   line resolves to GreenThumb's layout-as-synthesis-subproblem (1.7–10× on
   2016 kernels) with FlashMeta a negative — synthesis value concentrates in
   *choosing layouts and kernels*, not in rewriting fragments (Souper-class
   economics, f8a).
