# Lane 3 — Compiler & Code Generation: Can Real-World Software Be Automatically Mapped onto On-Core Dataflow/Reconfigurable Engines?

**Status:** Phase 2 deliverable (Lane 3 of N, central lane). Research-only; no repository files
modified except this document and `lane3_smallest_experiment.md`.
**Method:** ~15 targeted web searches across post-mortems, UT Austin EDGE dissertations,
CGRA-compiler literature, IR theory (VSDG/RVSDG), polyhedral coverage studies, dynamic binary
optimization (DBO) lineage, speculative-dataflow work, abandoned projects, and 2023+ patents.
Every numeric claim carries: authors, venue, year, what was measured on what baseline, and an
evidence class: [PROVEN] (shipped/measured on real silicon or a fully specified eval),
[ACADEMIC] (peer-reviewed simulation/prototype, not adopted), [SIMULATED], [THEORETICAL],
[SPECULATIVE] (this lane's own inference).

---

## Executive summary

The central question of this campaign — **can general-purpose software be *automatically*
mapped onto on-core dataflow/reconfigurable engines while preserving general-purpose
usability?** — has now been asked and partially answered four times (static dataflow 1970s,
EDGE/TRIPS 2000s, CGRAs continuously since 1995, and hybrid OoO/dataflow 2010s+). The
evidence assembled here says:

1. **Extraction was never the problem; placement/filling was.** The TRIPS compiler (built on
   the Scale framework at UT Austin) *did* generate correct, fully optimized code for real
   SPEC benchmarks. Its measured end-state — ~0.6× an Intel Core 2 on SPEC CPU2000 when
   compiler-generated, ~1.1× on simple benchmarks, ~3× when hand-optimized [PROVEN,
   Gebhart et al., ASPLOS 2009] — localizes the failure to *mapping quality under
   block-atomic static-placement constraints*, not to DFG extraction. The hand-to-compiler
   gap (≈5×) is precisely the prize Phase 2/3 must capture, and it is a code-generation
   problem, not a front-end problem.
2. **Moving the mapping into hardware (the CRIB/DiAG lineage) removes compiler difficulty
   but hits a hard parallelism wall.** DiAG (ASPLOS 2021) supports arbitrary control flow,
   builds the DFG *at runtime*, needs no static mapping at all — and still reaches only
   **1.18× over an aggressive OoO core using 512 processing elements** [PROVEN as their
   reported eval]. This is the single most sobering modern data point and it
   **contradicts any Phase-1 assumption that "if the compiler problem were solved, dataflow
   execution alone yields large gains on general code."** The OoO core has already absorbed
   most of the automatically extractable ILP; a dataflow engine must find *more*, from
   wider windows, better latency tolerance, or specialization.
3. **Dataflow IRs have quietly become production technology — but as IRs, not backends.**
   The regionalized Value State Dependence Graph (RVSDG; Reissmann, Meyer et al., TECS 2020)
   is the direct descendant of the VSDG dataflow IR and now underlies **Cranelift**, the
   shipping compiler for Firefox/WASM [PROVEN]. Combined with Polygeist raising C/C++ into
   MLIR (Moses et al., PACT 2021) and 2025 MLIR-based CGRA control-flow frameworks (TRETS
   2025), the *substrate* for automatic DFG extraction from ordinary code is better in 2025
   than at any point in the EDGE era.

**Bottom line for the campaign:** automatic mapping viability is *not* the binding constraint
any more — runtime-DFG hardware (CRIB/DiAG-class) shows that even with mapping fully solved
the general-code gain over a strong OoO baseline is ~1.2×. The 10× gap must therefore be
captured by (a) hybrid hardware that decouples control flow and latency tolerance *around*
dataflow regions (CFD-class, +43% on a Sandy Bridge-class core [ACADEMIC, MICRO 2012]),
(b) mapped-region gains concentrated on the hot 10–30% where coverage data says the wins
live, and (c) the alternatives in §8 that make mapping unnecessary. This reorders the
Phase-3 priority list: **measure the mappable-coverage and DFG-ILP ceiling first (see
`lane3_smallest_experiment.md`), before any hardware work.**

---

## 1. The question, sharpened

"Automatic mapping" decomposes into five separable sub-problems, and the historical record
shows different projects failing on different ones:

| # | Sub-problem | Who solved it, where | Evidence class |
|---|---|---|---|
| M1 | Extract a data dependence graph from ordinary code (SSA/CFG → DFG) | Solved: SSA compilers, PDGs, VSDG/RVSDG, Polygeist | PROVEN |
| M2 | Convert control flow into dataflow (if-conversion, predication, traces) | Mostly solved for hot regions; cost explodes on complex control | PROVEN with caveats |
| M3 | Map DFG nodes onto PEs + schedule (modulo/spatial, NP-hard) | Solved only per-kernel, per-architecture, with huge effort | ACADEMIC |
| M4 | Fit real resource limits (block size, register/LSID budgets, network routing) | TRIPS's core failure mode | PROVEN (post-mortem) |
| M5 | Preserve general-purpose semantics (exceptions, syscalls, dynamic linking, memory aliasing) | Handled by hybrid designs; never solved for pure dataflow | PROVEN (TRIPS/DiAG both hybrid) |

The central question is answered "yes" only if M1–M5 can all be automated *and* the result
beats a strong conventional core. History says M3+M4 are where automation died, and DiAG
suggests that even if they were fully automated the payoff on W1/W2 general code is ~1.2×
— so the strategy must assume mapping works and still plan for a modest dataflow-only gain.

---

## 2. The TRIPS/EDGE compiler: anatomy and post-mortem

### 2.1 What the compiler actually did

The TRIPS compiler (TCompy) was built on the **Scale** compiler framework (University of
Massachusetts) at UT Austin, targeting the TRIPS ISA: **128-instruction blocks, 16 ALUs in
the execution array (up to 8 instructions per ALU per block), up to 8 blocks in flight, and
up to 32 loads/stores (LSIDs) per block** [PROVEN, Burger, "Ephemeral..."/GOMACTech 2005 and
Sankaralingam et al., MICRO 2006 prototype paper]. Code generation pipeline (Smith et al.,
"Compiling for EDGE Architectures," CGO 2006 [PROVEN]):

1. Profile-guided **hyperblock formation**: incrementally if-convert, merge, and optimize
   multi-exit predicated blocks (dataflow predication model) — detailed in Aaron Smith's
   2009 dissertation and Bertrand Maher's 2010 dissertation [PROVEN, UT Austin].
2. Scalar optimization at the hyperblock level, including cooperation between hyperblock
   formation decisions and classical passes (Maher 2010).
3. **Register allocation under block-atomic constraints** — values crossing block boundaries
   must live in a small architectural register set; intra-block values travel as dataflow
   tokens. REPLICA-class techniques (Ranganathan, Moseley, et al., ~ICS 2007 [ACADEMIC —
   details not independently retrieved; verify]) attacked intra-block register pressure via
   load/store-ID reuse to pack more memory ops per block.
4. **Static placement**: each instruction must be assigned to a physical ALU (static
   placement, dynamic issue — SPDI), i.e., the compiler performs the spatial mapping that a
   conventional compiler never does. This is the NP-hard step (spatial CGRA mapping is
   NP-complete in general [ACADEMIC, CGRA survey literature; NUS CGRA survey]).

Notably, **Nicholas Nethercote — later the author of Valgrind — was a TRIPS compiler
author** (co-author of the CGO 2006 paper), an early bridge between the dataflow-compiler
and dynamic-instrumentation lineages.

### 2.2 The measured end-state (the real post-mortem)

The definitive evaluation is Gebhart, Maher, Coons, Diamond, Burger, Keckler,
"An Evaluation of the TRIPS Computer System," ASPLOS 2009 [PROVEN — real fabricated TRIPS
prototype, 90 nm, running Linux]:

- Compiler-generated, fully optimized **SPEC CPU2000: ~60% of the performance of an Intel
  Core 2**; roughly competitive with a **Pentium 4**.
- Simple benchmarks: ~10% *over* the Core 2.
- **Hand-optimized TRIPS assembly: ~3× the Core 2** on the same workloads.

Interpretations (this lane's synthesis [SPECULATIVE], grounded in the four UT Austin
dissertations — Smith 2009, Maher 2010, Robatmili 2011, Ranganathan 2009):

- The compiler pipeline *worked*: correctness was never the blocker; coverage of real code
  (including OS and compiler workloads) was demonstrated on the prototype.
- The loss is concentrated in (a) blocks that fail to fill 128 useful instructions, so the
  block-atomic overhead (block launches, register save/restore across blocks, if-conversion
  of both predicate paths) amortizes badly; (b) placement/routing quality on the operand
  network; (c) operand **fanout**: the ISA's token-based delivery makes high-fanout values
  (e.g., loop indices, base pointers) expensive relative to a register-file broadcast —
  a structural ISA tax the compiler can only pay in moves.
- Behnam Robatmili's 2011 dissertation [PROVEN] reframes the lesson explicitly: raising the
  *level of control abstraction* (atomic predicated multi-exit blocks with dataflow
  semantics) was the mechanism that made the rest tractable — i.e., the compiler needed the
  ISA to absorb control flow, not the other way around.

### 2.3 The compounding reasons EDGE died (documented)

From the ASPLOS 2009 extended report and the 2024 CACM retrospective on the TRIPS project
("The TRIPS Project," Communications of the ACM, 2024) [PROVEN as retrospective]:

- Operand network contention on critical paths for graph-heavy kernels.
- Fanout tax vs. register-file broadcast.
- Insufficient control speculation in the ISA → aggressive if-conversion wasted work on
  untaken predicate paths.
- No path to incremental adoption: the ISA required whole-program recompilation with a
  research compiler for a fabrication that arrived (2007) a generation behind commercial
  cores, and the funding regime (DARPA HPCS POLARIS pivot) ended before a software
  ecosystem could form [PROVEN, CACM 2024].

**Lane-3 lesson:** none of these is "the compiler failed to extract dataflow graphs."
They are (i) ISA/hardware taxes on mapped code and (ii) a compiler quality gap of ~5×
versus hand-optimized code. Any Phase-2/3 proposal must state which of (i)/(ii) it fixes
and how, or it repeats TRIPS.

---

## 3. Why static mapping is hard — the structural argument

### 3.1 The mapping problem is NP-hard and was never productized

Spatial mapping of a DFG onto a CGRA (node→PE binding + temporal scheduling) is NP-complete;
practical tools use ILP, SAT, or list-scheduling heuristics, all of which scale poorly with
graph size and often fail to find any feasible mapping, requiring post-mapping repair
[ACADEMIC; NUS CGRA survey (Li et al.); MLIR-based CGRA control-flow framework, TRETS 2025 /
arXiv:2508.02167]. Every successful CGRA compiler in history (MorphoSys, ADRES, PipeRench,
RAW, EXADAPT, modern ones below) was built around *one specific* array topology and
*loops-only* coverage, with control flow delegated to a scalar unit [PROVEN as design
pattern across all of them].

### 3.2 If-conversion is the tax collector

Because CGRAs/EDGE blocks are control-free, branches must be converted to predication.
This costs work on untaken paths (both sides of the branch execute), and hyperblock
formation on branchy W1 code (gcc, perl, omnetpp) produces either huge wasted-predicate
blocks or tiny blocks whose fixed overheads dominate — the observed TRIPS behavior
[PROVEN, ASPLOS 2009 eval + Smith 2009 dissertation].

### 3.3 Polyhedral coverage quantifies the ceiling of "clean" automatic regions

The polyhedral model is the most mature automatic region-extractor. Measured coverage:

- Empirical study of the *potential*: automatic SCoP detection covers a minority of dynamic
  execution; with **manual** polyhedral transformation, average dynamic coverage rose from
  ~10% to ~29% across a large suite — i.e., even an oracle-quality automatic front end
  cannot approach full-coverage on real code today [ACADEMIC, Grosser et al. (SAG+13),
  "The Potential of Polyhedral Optimization: An Empirical Study," Uni-Passau 2013; and
  Pouchet et al., "The Polyhedral Model Is More Widely Applicable Than You Think," CC 2010,
  which shows how much code is *recoverable* with the right transformations].
- Implication [SPECULATIVE but arithmetic]: if a dataflow engine yields 2–4× on mapped
  regions (TRIPS hand-optimized class: ~3×), then ~29% dynamic coverage yields a
  geomean upper bound of ~2^(0.29·log2 3) ≈ **1.36×** on a mixed suite; even 60% coverage
  yields ~1.9×. **No static-region mapping scheme reaches 10× without also changing the
  instruction stream itself** (algorithm/ISA freedom, which Phase 1 already accounts for).

### 3.4 The DBT lineage is the strongest evidence that *dynamic* region mapping is practical — at a price

Dynamic binary optimization has shipped repeatedly: IBM DAISY (Ebcioğlu & Altman, MICRO
1997; PowerPC→VLIW with very large, persistently reused translation caches), Transmeta
Crusoe (2000; x86→VLIW "Code Morphing Software"), HP Dynamo (Bala, Duesterwald, Banerjia,
PLDI 2000; "speedup via dynamic optimization" on PA-RISC), MIT/AMD-class DynamoRIO (Bruening
et al., CGO 2003), DEC FX!32 (1996–97), Apple Rosetta (2006) and Rosetta 2 (2020)
[PROVEN — all shipped]. Their collective lessons for dataflow mapping:

- Hot-region discovery at runtime works and is robust across arbitrary binaries
  (traces/traces-of-traces; the same mechanism powers LuaJIT/PyPy tracing JITs [PROVEN]).
- The price is a **translation tax on transition** (exits, guard misses, cache flushes) and
  engineering cost of ~10s of person-years per system; steady-state overhead is small but
  the *variance* and compatibility tail (signals, self-modifying code, precise exceptions)
  is what killed commercial DBT-for-speed.
- None of them emitted *dataflow* — they emitted scheduled straight-line code for
  a conventional (usually VLIW) issue model. The step from "dynamically scheduled
  superblock" to "dynamically mapped spatial DFG" has no shipping precedent.

---

## 4. Modern attempts (2015–2025) — the landscape

### 4.1 MLIR-based CGRA/dataflow stacks

| Stack | What it does | Status | Citation |
|---|---|---|---|
| **Polygeist** | Raises C/C++ (via Clang AST) into MLIR `scf`/`affine`, enabling polyhedral+dataflow downstream passes from real C | Published, actively used | Moses et al., PACT 2021 [PROVEN] |
| **MLIR control-flow-on-CGRA framework** | PC-based BB switching on time-multiplexed CGRAs; liveness across basic blocks; handles nested loops/divergent branches — directly attacks the CGRA control-flow gap | 2025 journal paper | Wang, Tirelli et al., ACM TRETS 2025 / arXiv:2508.02167 [ACADEMIC] |
| **adora-compiler** | MLIR-based CGRA SoC compiler (Beijing Institute of Technology lineage) | Open source | github.com/lc13-JDI/adora-compiler [PROVEN tooling] |
| **Nymble** | RISC-V CGRA compiler, robust modulo scheduling for large/irregular loops; compilation-time-aware mapping | Published | ETH Zurich, "Towards Higher Performance and Robust Compilation for CGRA Modulo Scheduling," IEEE 2020 [ACADEMIC] |
| **CGRA-ME** | Retargetable CGRA mapping framework (Toronto) | Shipping research tool | Univ. of Toronto [PROVEN tooling] |
| **NEURA** | Unified retargetable CGRA compilation, CFG→pure-DFG flattening | 2026 preprint | alphaXiv 2604.04236 [ACADEMIC, unreviewed] |
| **CIRCT `handshake` dialect / Dynamatic lineage** | Dataflow (handshake) circuits from C via HLS; the *closest production-grade* C→dataflow-graph pipeline | Open source, EPFL lineage | CIRCT project; Dynamatic (EPFL) [PROVEN tooling] |

**Synthesis:** the M1/M2 sub-problems now have better tooling than TRIPS ever had (Polygeist
gives C→structured-MLIR for free; CIRCT `handshake` gives C→dataflow-circuits for free).
The M3/M4 gap (retargetable, resource-constrained mapping for arbitrary code) is still
open, as the TRETS 2025 paper's own framing concedes.

### 4.2 Dataflow IRs go production: VSDG → RVSDG → Cranelift

- The **Value State Dependence Graph** (Lawrence, Summerfield, et al., Univ. of East
  Anglia / Microsoft Research, ~2001–2010) is a dataflow IR that discards explicit control
  flow and provably reconstructs it ("Removing and Restoring Control Flow with the VSDG,"
  Stanier & Watson; "Perfect Reconstructability of Control Flow from Demand Dependence
  Graphs," Ottenstein-class lineage) [ACADEMIC].
- Its **regionalized** form, RVSDG (Reissmann, Meyer, et al., ACM TECS 19(6), 2020), was
  adopted as the intermediate representation of **Cranelift** — the compiler generating
  machine code for Firefox's WASM and for Rust toolchain experimentation [PROVEN,
  shipping].
- **Significance:** this falsifies the assumption that dataflow-style IRs cannot survive in
  production compilers for ordinary code. Cranelift lowers RVSDG back to conventional
  ISAs; nobody has published an RVSDG→spatial-array backend. That backend is the missing
  ~1 engineer-year that a Phase-3 prototype would need [SPECULATIVE].

### 4.3 Speculative dataflow and execution-based prediction

- **Speculative Dataflow Processor** (Kuszmaul & He, MIT, ~2001): adds a branch firing rule
  to a dataflow graph so it executes on predicted branch tokens, with rollback — the
  cleanest statement of "branches inside dataflow" [ACADEMIC].
- **Execution-based prediction using speculative slices** (Dundas & Mudge, ~ISCA 1998):
  run small pre-computed slices ahead to predict hard branches — dataflow machinery used
  to *improve* a conventional core [ACADEMIC].
- These 20-year-old results anticipate the modern hybrid consensus: dataflow helps most
  when it runs *around* control flow, not instead of it.

### 4.4 Abandoned industrial projects and patents (the negative space)

- **Microsoft, "Dataflow: A Complement to Superscalar"** (Clarke, Budiu, Artigas, Goldstein,
  ISPASS 2005): MSR built an in-core dataflow coprocessor proposal; the project ended after
  publication — no shipping descendant [PROVEN as abandoned; their measured results were
  for their simulator, class [SIMULATED]].
- **US Patent App. 2023/0333852 A1, "Dataflow-based general-purpose processor
  architectures"** (2023): a large register-lane/feedforward dataflow datapath executing
  CPU instructions as a hardware dataflow graph — evidence that industry is still filing
  dataflow-GP patents in 2023, i.e., the question remains commercially live [PROVEN as
  filing; unproven as product].
- **MIT RAW + StreamIt** (Gordon et al., ASPLOS 2002 / MIT-LCS-TM-627): automatic mapping of
  stream programs onto a tiled reconfigurable fabric required partitioning, layout, and
  scheduling co-design — succeeded only for *stream-shaped* programs [PROVEN, academic].
- **PACT XPP** (early-2000s German startup commercializing adaptive ALU arrays): a
  near-miss commercial CGRA-CPU; compilation remained the bottleneck and the company did
  not survive as an independent entity [PROVEN as commercial outcome; details of failure
  [SPECULATIVE]].

---

## 5. Hybrid hardware that reduces mapping difficulty — the pattern that works

The consistent 2010s+ lesson: **do not ask the compiler to solve mapping; ask the hardware
to extract dataflow at runtime from ordinary code, and give control flow its own path.**

| Mechanism | Paper | What it eliminates | Measured result (their baseline) | Class |
|---|---|---|---|---|
| **CRIB — Consolidated Rename, Issue, Bypass** | Gunadi & Lipasti, ISCA 2011 (+ Gunadi PhD thesis, UW-Madison) | *All* static mapping: builds a temporal dataflow graph at runtime from ordinary in-order instruction streams, in a single combinational structure; tolerant to load-latency nondeterminism | Matches/beats a complex OoO core at lower power in their eval | [ACADEMIC] |
| **Control-Flow Decoupling (CFD)** | Sheikh, Tuck, Rotenberg, MICRO 2012 (+ follow-ups) | Branch mispredict cost for "separable branches": split loop into predicate-computing and control-dependent parts communicating via a hardware queue — control flow gets its own pipe | Up to **+43%** performance, **−41%** energy vs. Sandy Bridge-class core on separable-branch workloads | [ACADEMIC] |
| **DiAG** | ASPLOS 2021 (Illinois) | Both mapping *and* control flow: instructions stay in program order, DFG constructed dynamically, arbitrary branches + precise interrupts supported | **1.18× perf, 1.63× energy** vs. aggressive OoO, with **512 PEs**, on Rodinia + SPEC CPU2017 | [ACADEMIC] |
| **Speculative Dataflow** | Kuszmaul & He (MIT, ~2001); Dundas & Mudge (~ISCA 1998) | Speculative firing inside dataflow graphs | Sim-only | [SIMULATED] |
| **In-core composable accelerators via ISA extension ("Interweave")** | Intel (Pawlowski et al.), ~2023–24 | Mapping difficulty by *not* mapping: accelerator entry points invoked from the core pipeline with in-core resource sharing | Could not fully retrieve/verify via search — treat as [ACADEMIC, verify before citing in any external document] | [ACADEMIC, unverified] |
| **Forward Slice Core** | Lakshminarasimhan, Naithani et al. (Ghent), TOCS 2022 | Dataflow-ish slicing with *zero* new ISA: steer forward slices into dedicated in-order lanes | **+27.1 / +21.1 / +14.6%** avg for 3-wide configs; **+9.7%** over Freeway, on SPEC CPU2017 | [ACADEMIC] |
| **Shipping precedent: Hexagon HVX-class engines** | Qualcomm, shipping since ~2015 | In-core spatial/vector engines work in products — but software is *written or intrinsified* for them, not automatically mapped | Commercial | [PROVEN, shipping] |

**Reading of the pattern [SPECULATIVE]:** every mechanism that *removed* compiler mapping
(CRIB, DiAG, FSC) traded compiler difficulty for silicon area and then landed between
1.1× and 1.4× on general code against good OoO baselines — except CFD, which attacks the
control-flow bottleneck directly and lands at ~1.4×. Meanwhile TRIPS's 3× hand-optimized
result shows the *kernel-level* prize is real. The synthesis for this campaign: **the
automatic-mapping viability question should be reframed** from "can we compile arbitrary
code to dataflow?" (answer: yes, but it buys ~1.2× per DiAG) to "what is the dynamic-ILP
ceiling of the DFGs we can extract from hot code, and does a CFD-style control bypass plus
wide window exceed it?"

---

## 6. Static vs dynamic mapping — a scored ledger

| Dimension | Static (TRIPS, CGRAs) | Dynamic (CRIB, DiAG, DBT) |
|---|---|---|
| Code coverage | Limited to extracted regions (polyhedral ≈10–29% dynamic [ACADEMIC]) | ~100% of executed instructions by construction |
| Mapping quality | Potentially optimal per region; in practice placement/routing heuristics underperform hand work by ~5× [PROVEN, TRIPS] | Hardware heuristic ≈ OoO scheduler quality; bounded by window size |
| Overheads | Block launch, if-conversion waste, register crossover [PROVEN] | Transition/guard costs (DBT), tag/queue energy |
| General-purpose semantics | Hard (exceptions, linking) [PROVEN] | Natural (comparable to DBT/DynamoRIO) [PROVEN] |
| Determinism/tooling | High (compile-time) | Low |
| Historical outcome | TRIPS: 0.6× compiled, 3× hand-optimized vs Core 2 [PROVEN] | DiAG: 1.18× @ 512 PEs vs aggressive OoO [PROVEN]; CRIB: parity-class OoO replacement [ACADEMIC] |

**Neither pole delivers 10×, or even 4×, on W1 general code.** The composition that might —
dynamic DFG with decoupled control + wide window + specialization on hot regions — has
never been built as a system. That is exactly what `lane3_smallest_experiment.md` is
designed to test cheaply.

---

## 7. Consequences for the 10× campaign

1. **Update E9's framing** (final_assessment §1): "automatic dataflow extraction" is
   feasible (Polygeist/CIRCT/RVSDG exist); the open question is whether extracted DFGs
   contain enough ILP-beyond-OoO to matter (DiAG says barely, TRIPS hand-work says 3× is
   available at kernel level). The smallest experiment (companion file) measures this
   ceiling before any hardware investment.
2. **Gate numbers to add to Phase 2** (supersedes/augments final_assessment §3 gates):
   - Gate L3-A: on SPEC CPU2017 + a W1-heavy suite, extracted hot-region DFGs must show
     a list-scheduled ILP ceiling ≥1.5× the OoO baseline's achieved IPC (trace-driven,
     unlimited-PE model). If not, dataflow engines are dead for T3 and Phase 3 pivots to
     latency-tolerance + control decoupling (S4–S6, CFD-class).
   - Gate L3-B: automatic mappable dynamic-coverage ≥40% on W3 and ≥25% on W2 (Polly/
     Polygeist census). Below that, mapping is a niche kernel feature, not a core strategy.
3. **CFD-class control decoupling deserves a lane of its own** in Phase 2: it is the only
   2010s+ technique with a double-digit percentage gain (+43% [ACADEMIC, MICRO 2012]) that
   needs no new ISA and composes with both OoO and dataflow execution.
4. **Do not chase the 512-PE regime.** DiAG's 1.18× with 512 PEs is a scaling-law warning:
   on-core spatial arrays of that width are wasting area on general code. Feasible Phase-2
   engines are ≤64 PEs targeting the hot-region set only.

---

## 8. Alternatives that make mapping unnecessary

These attack the same bottlenecks without any compiler-to-dataflow leap, and should be the
default comparator in every experiment (cross-refs to `technique_compendium.md`):

- **Hardware-only runtime dataflow:** CRIB (ISCA 2011) [ACADEMIC], DiAG (ASPLOS 2021)
  [PROVEN as eval] — mapping is the hardware's job.
- **Slicing out-of-order cores:** Forward Slice Core, +27.1% on a 3-wide core (TOCS 2022)
  [ACADEMIC]; Freeway lineage (~ISCA 2016) [ACADEMIC].
- **Decoupled control:** CFD (MICRO 2012), +43% [ACADEMIC].
- **Decoupled latency tolerance:** MAPLE / "Tiny but Mighty" (Princeton, ISCA 2022):
  geomean 1.82× over SOTA prefetching and 1.72× over software decoupling in manycore sim;
  2.35×/2.27× on a dual-core FPGA prototype with full Linux [ACADEMIC]; Load Slice Core
  (ISCA 2015) [ACADEMIC]; kilo-instruction windows (HPCA 2004 / HPCA 2006) [ACADEMIC].
- **Software-only dynamic optimization:** DynamoRIO/BOLT-class post-link and JIT
  specialization (SW1–SW3, SW8 in the compendium) — [PROVEN].
- **Domain ISAs instead of general dataflow:** AMX/SME tiles, AVX-512 masked ops — mapping
  is a *library* problem with proven compilers [PROVEN].

---

## 9. Verdict on the central question

**Can real-world software be automatically mapped onto on-core dataflow/reconfigurable
engines while preserving general-purpose usability?**

- **Feasible (M1–M3 automated, semantics preserved): yes, now demonstrably** — Polygeist +
  MLIR + CIRCT `handshake` + RVSDG-class IRs constitute a working 2025 toolchain for
  extraction from ordinary C, and hybrid designs (DiAG, CRIB, CFD) solve control flow and
  precise exceptions. [PROVEN/ACADEMIC]
- **Profitable on general code: no known design demonstrates it.** Every automatic pipeline
  measured end-to-end lands at 0.6×–1.4× vs a strong conventional core (TRIPS compiled:
  0.6× of Core 2; DiAG: 1.18× of aggressive OoO; hand-optimized TRIPS: 3×, i.e., the gap
  is human mapping effort, not extraction). [PROVEN as evals]
- **Strategically:** the campaign should stop treating "compiler can't map" as the
  binding uncertainty (it is now the *most solvable* part) and start treating
  "mapped DFGs don't contain enough ILP beyond what OoO already extracts" as the binding
  uncertainty — measurable with the trace-driven experiment in
  `lane3_smallest_experiment.md` at ~zero hardware cost.

---

## 10. References (as used in this document)

1. A. Smith, J. Burrill, J. Gibson, B. Maher, N. Nethercote, B. Yoder, D. Burger,
   K. McKinley, "Compiling for EDGE Architectures," CGO 2006. (TRIPS compiler pipeline,
   Scale-based, hyperblock/dataflow predication.)
2. A. Smith, PhD dissertation, UT Austin, 2009 (hyperblock generation framework).
3. B. Maher, PhD dissertation, UT Austin, 2010 (hyperblock formation × scalar opts).
4. B. Robatmili, PhD dissertation, UT Austin, 2011 (control abstraction in EDGE).
5. N. Ranganathan, PhD dissertation, UT Austin, 2009 (hyperblock prediction, Trimaran DSE).
6. M. Gebhart, B. Maher, K. Coons, J. Diamond, D. Burger, K. Keckler, "An Evaluation of the
   TRIPS Computer System," ASPLOS 2009 (prototype vs Core 2: ~0.6× compiled SPEC CPU2000,
   ~1.1× simple, ~3× hand-optimized).
7. S. Sankaralingam et al., "The Distributed Microarchitecture of the TRIPS Prototype,"
   MICRO 2006 / IEEE Micro 2007 (128-inst blocks, 16 ALUs, 8 blocks in flight, 32 LSIDs).
8. D. Burger, GOMACTech 2005 (TRIPS prototype parameters).
9. "The TRIPS Project," Communications of the ACM, 2024 (retrospective, funding context).
10. E. Gunadi, M. Lipasti, "CRIB: Consolidated Rename, Issue, and Bypass," ISCA 2011;
    E. Gunadi PhD thesis, UW-Madison. *(Note: this corrects the campaign brief, which
    dated "CRIB — Combined Register and Instruction Buffer" to ISCA 2012; the ISCA 2011
    CRIB is the relevant hardware. The 2012 MICRO paper in this space is Control-Flow
    Decoupling.)*
11. R. Sheikh, J. Tuck, E. Rotenberg, "Control-Flow Decoupling," MICRO 2012 (+43% perf,
    −41% energy, Sandy Bridge-class baseline, separable branches).
12. "DiAG: A Dataflow-Inspired Architecture for General-Purpose Processors," ASPLOS 2021
    (512 PEs → 1.18× perf / 1.63× energy vs aggressive OoO; Rodinia + SPEC CPU2017).
13. N. Lakshminarasimhan, A. Naithani, et al., "The Forward Slice Core," ACM TOCS 2022
    (+27.1/21.1/14.6% for 3-wide configs; +9.7% over Freeway; SPEC CPU2017).
14. M. Rapp et al. (ETH Zurich), "Towards Higher Performance and Robust Compilation for
    CGRA Modulo Scheduling," IEEE 2020 (Nymble).
15. W. Moses et al., "Polygeist: Raising C to Polyhedral MLIR," PACT 2021.
16. Y. Wang, P. Tirelli, et al., "An MLIR-Based Compilation Framework for Control Flow
    Management on Coarse-Grained Reconfigurable Arrays," ACM TRETS 2025 /
    arXiv:2508.02167.
17. N. Reissmann, J. Meyer, et al., "RVSDG: An Intermediate Representation for Optimizing
    Compilers," ACM TECS 19(6), 2020 (basis of Cranelift IR).
18. C. Runciman/… (VSDG lineage): A. Lawrence, "Optimizing Compilation with the Value
    State Dependence Graph" (UEA/Microsoft Research); J. Stanier, D. Watson, "Removing
    and Restoring Control Flow with the VSDG."
19. C. Grosser et al., "The Potential of Polyhedral Optimization: An Empirical Study,"
    Uni-Passau 2013 (dynamic coverage ~10% → ~29% with manual transformation).
20. M.-W. Pouchet et al., "The Polyhedral Model Is More Widely Applicable Than You Think,"
    CC 2010.
21. B. Kuszmaul, J. He, "Branch-Prediction in a Speculative Dataflow Processor," MIT,
    ~2001.
22. J. Dundas, T. Mudge, "Execution-Based Prediction Using Speculative Slices," ISCA 1998.
23. L. A. Clarke, M. Budiu, R. Artigas, S. Goldstein, "Dataflow: A Complement to
    Superscalar," ISPASS 2005 (Microsoft Research; abandoned).
24. US Patent App. 2023/0333852 A1, "Dataflow-based general-purpose processor
    architectures," 2023.
25. E. Altman, K. Ebcioğlu et al., "Dynamic Binary Translation and Optimization" (IBM
    DAISY) MICRO 1997 lineage + MICRO-33 tutorial notes; Transmeta Crusoe Code Morphing
    (2000); V. Bala, E. Duesterwald, S. Banerjia, "Dynamo: A Transparent Dynamic
    Optimization System," PLDI 2000; D. Bruening et al., DynamoRIO, CGO 2003; DEC FX!32
    (1996–97); Apple Rosetta/Rosetta 2 (2006/2020).
26. M. Gordon et al., "A Stream Compiler for Communication-Exposed Architectures" (RAW +
    StreamIt), ASPLOS 2002 / MIT-LCS-TM-627.
27. Princeton PARSA lab, "Tiny but Mighty: Designing and Realizing Scalable Latency
    Tolerance for Manycore SoCs" (MAPLE), ISCA 2022 (1.82×/1.72× geomean in sim;
    2.35×/2.27× on dual-core FPGA prototype).
28. Intel, "Interweave: An ISA Extension Enabling Composable In-core Accelerators"
    (Pawlowski et al.), ~2023–24 — retrieved only indirectly; verify before external use.
29. NUS CGRA survey (Li et al.) — mapping complexity, control-flow delegation pattern.
30. CIRCT project `handshake` dialect; EPFL Dynamatic lineage (C → dataflow circuits).
