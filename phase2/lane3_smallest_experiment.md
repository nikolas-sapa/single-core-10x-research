# Lane 3 — The Smallest Experiment That Can Prove or Falsify Automatic-Dataflow-Mapping Viability

**Companion to:** `lane3_compiler_mapping.md` (Lane 3, Phase 2).
**Purpose:** find the *minimum-cost* measurement that resolves the campaign's largest
uncertainty — E9 in `final_assessment.md` ("automatic dataflow extraction from compiled
code") — before any hardware is designed or any gate number is trusted.
**Effort scale:** ranked from half a day to ~2 engineer-months. Tools are named and are
all open source (LLVM ≥17, Polygeist, MLIR, CIRCT, DynamoRIO, Valgrind, QEMU, gem5,
ChampSim).

---

## Executive summary

The smallest decisive experiment is **not** a CGRA simulator and **not** a new ISA. It is a
**two-stage trace-driven ceiling measurement** (E3.0 + E3.1 below, ~1–2 person-weeks
total): (1) measure how much dynamic instruction coverage of real code falls inside
regions that today's automatic extractors can reach, and (2) for the hot regions, measure
the *ILP ceiling* of the extracted dataflow graphs with an unlimited-hardware list
scheduler, compared against the same traces replayed on an OoO baseline. This converts the
campaign's key debate — "the compiler can't map" vs. "the mapped graphs don't contain
enough ILP beyond OoO" — into two numbers with explicit falsification criteria. Only if
both numbers pass (coverage ≥ ~25–40% by class, DFG ILP ceiling ≥1.5× OoO achieved IPC)
is a mapping-heavy Phase-3 engine justified; anything less redirects the budget to
latency-tolerance and control-decoupling hardware (S4–S6, CFD-class), which the literature
says is where the remaining general-code headroom actually is.

---

## 1. The hypothesis under test

**H-L3:** *Automatically extracted dataflow graphs from real-world software contain
sufficient exploitable concurrency beyond an out-of-order core's own scheduling ability
to justify on-core dataflow/reconfigurable hardware — and the regions containing that
concurrency are automatically reachable at high enough coverage to matter for T2/T3.*

H-L3 is a conjunction. It fails if **either** conjunct fails, so the experiment tests them
separately and in the cheapest possible order.

Derived from the lane findings: TRIPS's 3× hand-optimized result shows the kernel-level
prize exists; DiAG's 1.18×-at-512-PEs result shows runtime extraction may not capture it;
polyhedral's 10–29% dynamic coverage shows static reachability may not capture it. Nobody
has measured the conjunction.

---

## 2. Effort-ranked ladder of experiments

### E3.0 — Coverage census (half a day to 2 days; do this first, always)

**Question:** what fraction of *dynamic* instructions in W1/W2/W3 workloads lies inside
regions that automatic extractors can reach today?

**Method:**
- Compile SPEC CPU2017 (gcc/perl/xalancbmk/omnetpp for W1; lbm/mcf-ish for W2; bwaves/
  imagick-class for W3) with `clang -O3 -flto` through **Polygeist** (C/C++) or LLVM's
  Polly pipeline; additionally run the **CIRCT `handshake` (Dynamatic) flow** on the same
  C sources as a second, independent extractor definition.
- Instrument with LLVM (or Valgrind `lackey` / DynamoRIO for binary-level ground truth)
  to accumulate per-region dynamic instruction counts; classify each dynamic instruction
  as: inside-SCoP (Polly), inside-CFG-flattenable-dataflow-region (handshake flow),
  inside-if-convertible-trace (deterministic-branch hyperblock), or outside-everything.
- One script, ~200 lines of C++/Python on top of existing tools. No simulator.

**Output:** a coverage table per workload class (the ~10–29% polyhedral figure from
Grosser et al. 2013 is the expected anchor for the SCoP column; the interesting new number
is the union-of-extractors column).

**Falsification (conjunct A):** if union-of-extractors dynamic coverage < **20% on W2/W3**
or < **10% on W1**, automatic mapping cannot contribute meaningfully to T2/T3 under any
per-region speedup short of ~10× per region, and H-L3 fails regardless of ILP results.
If coverage is ≥40% (W3) / ≥25% (W2), the coverage conjunct passes for Phase-2 purposes.

### E3.1 — DFG ILP ceiling, trace-driven, unlimited hardware (1–2 weeks)

**Question:** for the hot regions that E3.0 says are reachable, does the *extracted DFG*
actually contain more exploitable concurrency than an OoO core already extracts?

**Method:**
1. Collect instruction traces of the top hot regions (DynamoRIO on x86-64 native, or
   QEMU `tcg` plugins for portability; ~10M instructions per region is plenty for ILP
   statistics).
2. Linearize each hot region into straight-line trace windows (exactly what a tracing JIT
   does), if-convert data-independent side exits, then build the dependence graph:
   register dependence from the trace's SSA, memory dependence from address signatures in
   the trace (same tool family as the trace-driven scheduling literature). ~1–2K lines of
   Python/C++.
3. Compute the **unlimited-PE list-schedule length** per window: longest path through the
   DFG where memory ops carry L1-latency for hits (a *latency-oblivious* upper bound) —
   this gives `DFG-IPC-ceiling`. Separately replay the same traces through a **ChampSim**
   or **gem5 O3CPU** model calibrated to Skylake parameters (the campaign reference) to
   get `OoO-achieved-IPC` for the identical dynamic instructions. Ratio = headroom.
   Also record the **CRIB-style temporal-DFG** variant (ring of N PEs, no spatial mapping)
   as the "mapping difficulty removed" comparator — this is cheap because temporal
   scheduling of an acyclic window is just a priority queue.

**Output:** `headroom = DFG-IPC-ceiling / OoO-achieved-IPC`, per class, with a
mapped-coverage-weighted geomean. This single number decides whether mapping difficulty
even matters.

**Falsification (conjunct B):** if headroom < **1.3×** on W1 and < **1.5×** on W2/W3
hot regions, no amount of mapping-quality work (the thing that cost TRIPS its 3×) can pay,
because the graphs contain less exploitable ILP than a good OoO core already extracts —
DiAG's 1.18×-at-512-PEs outcome generalizes, and the automatic-mapping path is **falsified
for the 10× campaign** at the hardware-strategy level (software-only JIT-style
optimization may still be profitable). If headroom ≥1.5× (W1) / ≥2× (W3), H-L3's ILP
conjunct passes and E3.2 is justified.

### E3.2 — Minimal MLIR mapping prototype (3–4 weeks; only if E3.0+E3.1 pass)

**Question:** does a *fully automatic* pipeline — source → MLIR → DFG → scheduled mapping —
preserve correctness and capture a useful fraction of the E3.1 ceiling under realistic
resource limits?

**Method:**
- Polygeist → MLIR `scf`/`affine` → a new ~1K-line MLIR pass that lowers region bodies to
  a minimal dataflow dialect (or reuse CIRCT `handshake`) → a greedy list-scheduler that
  maps onto a synthetic 8×8 PE array with 1-cycle PEs, L1-attached, no routing cost, then
  a second config with a 2-hop mesh routing cost.
- Execute the mapped regions *interpretively in a trace-driven microsim* (a few hundred
  lines; reuse the E3.1 dependence-graph machinery) against the same ChampSim baseline.
  No RTL, no gem5 modifications required at this stage.

**Falsification:** if the automatic mapper captures < **60% of the E3.1 ceiling** on
simple kernels (the TRIPS hand-vs-compiled failure mode), the bottleneck is mapping
quality and the honest conclusion is "automatic mapping is not viable without a
mapping-quality breakthrough" — quantify the captured fraction and stop.

### E3.3 — Control-decoupling comparator (2–4 weeks, optional but high-value)

**Question:** does the cheaper alternative — decoupled control flow in a conventional core
— reach the same total as mapped dataflow, without any dataflow ISA?

**Method:** implement a CFD-lite / CRIB-lite mode in gem5's O3CPU: predicate-generating
slice executed into a hardware queue feeding predicated execution (CFD, MICRO 2012) —
or, cheaper still, use the existing **ChampSim predicated/masked-execution** knob plus
if-conversion passes in LLVM to emulate the software-visible half. Compare against the
E3.2 result on the same traces. CFD's published anchor: up to +43% perf, −41% energy on a
Sandy Bridge-class core for separable branches [ACADEMIC].

**Decision rule:** if E3.3 ≈ E3.2 on W1, the campaign's general-code gains should be
pursued with decoupled control on a conventional core, and the dataflow engine budget
should be reallocated. This is the *single most likely outcome* given the literature
[this lane's prediction, SPECULATIVE].

### What we deliberately do NOT build (and why)

- **No RTL, no FPGA** — every decision above is decidable from traces and calibrated
  simulation; RTL-level faithfulness is a Phase-3 question that only matters if E3.2
  passes.
- **No full gem5 CGRA model** — gem5 has no maintained CGRA/dataflow model; writing one is
  months of work to answer a question E3.1 answers for free.
- **No binary-lifting DFG extractor from stripped binaries** — needed only for T3-legacy;
  E3.1's trace-based extraction is a strict upper bound on what any lifter could recover,
  so if the ceiling is low, lifting is pointless; if the ceiling is high, the lifting
  engineering follows the DBT playbook (DynamoRIO-class tooling) as a separate project.

---

## 3. Expected result (pre-registered)

| Stage | Metric | Expected (this lane's prediction, before running) | Basis |
|---|---|---|---|
| E3.0 | Union-of-extractors dynamic coverage | W3: 40–70%; W2: 15–35%; W1: 8–20% | Polyhedral 10–29% [ACADEMIC]; hot-region concentration; W1 pointer-heavy code resists extraction |
| E3.1 | Headroom over OoO achieved IPC | W3: 1.5–2.5×; W2: 1.2–1.8×; W1: 1.1–1.4× | DiAG 1.18× @ 512 PEs [PROVEN]; TRIPS hand-optimized 3× [PROVEN]; FSC +27% [ACADEMIC]; OoO already absorbs most short-window ILP |
| E3.2 | Auto-mapper capture of ceiling | 50–70% on regular kernels, <40% on W1 | TRIPS compiled=0.6× vs hand=3× [PROVEN]; CGRA mapper heuristics lose to ILP |
| E3.3 | CFD-lite on same traces | +15–40% on W1 | CFD +43% [ACADEMIC] |

**Most likely overall outcome:** E3.0 and E3.1 pass on W3, fail on W1 — confirming that
automatic dataflow mapping is a *kernel-domain* multiplier (2–4× on mapped regions, worth
~1.3–1.6× at suite level, consistent with final_assessment's Phase-2 arithmetic) and is
**not** the route to T3. The 10× suite target then rides on composition: vector/domain
ISAs + latency tolerance + control decoupling, exactly as Phase 1 modeled.

## 4. Falsification criteria, stated once, unambiguously

- **H-L3 falsified** if: (E3.0) union coverage <20% on W2/W3, **or** (E3.1) headroom <1.3×
  on W1 and <1.5× on W2/W3, **or** (E3.2) auto-mapper captures <60% of ceiling on regular
  kernels.
- **H-L3 confirmed** if E3.0 ≥40/25% (W3/W2) and E3.1 ≥1.5×/2× (W1/W3) and E3.2 ≥60%
  capture — in that case Phase 3's dataflow-ISA investment is justified, with E3.3 as the
  control condition it must beat.
- Any single failing conjunct kills the *automatic-mapping* strategy; it does **not** kill
  (a) hand-mapped kernels for T1, (b) DBT-style runtime specialization, or (c) CFD-class
  control decoupling — those are tracked as separate campaign options.

## 5. Cost accounting

| Stage | Effort | Hardware | Risk |
|---|---|---|---|
| E3.0 | 0.5–2 days | none (any x86-64 Linux box) | trivial |
| E3.1 | 1–2 person-weeks | none | trace tooling quirks (DynamoRIO API) |
| E3.2 | 3–4 person-weeks | none | mapper tuning rabbit hole (timebox: 60% capture or conclude) |
| E3.3 | 2–4 person-weeks | none | gem5 O3CPU surgery; timebox or use ChampSim knob |

Total to a decision on the campaign's biggest open question: **≈1.5–2.5 person-months,
zero hardware spend**, versus the alternative — repeating TRIPS at 10×-scale ambition.

## 6. Tools named (all open source)

LLVM ≥17 + Polly + MLIR + CIRCT (`handshake` dialect), Polygeist (C→MLIR), DynamoRIO
(tracing/instrumentation), Valgrind `lackey` (ground-truth dynamic counts), QEMU TCG
plugins (portable tracing), ChampSim and/or gem5 (O3CPU Skylake-calibrated baseline),
Python/C++ for the dependence-graph and list-scheduler microsim. No licenses, no
fabrication, no vendor dependencies — the whole ladder reruns on a laptop.
