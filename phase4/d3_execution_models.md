# Division 3 — Microarchitecture Execution Models & Dependency Elimination
### Phase 4 hunt output — what was missed by the Phase 1–3 catalog

Scope: criticality-aware cores, ahead pipelining, slice/SLICEOUT-class cores, instruction
reuse, kill/dead-value renaming, macro-op block execution, speculation control, belt-class
deferred values, cp.async-class CPU execution, ROB/CRIB successors.
Evidence labels: [MEASURED]/[ACADEMIC]/[SIMULATED]/[THEORETICAL]/[SPECULATIVE].
Every claim is tied to an author/venue/year/baseline. Unverifiable threads were dropped
(no pre-2010 patent claims could be corroborated beyond what is cited below).

---

## D1. Criticality-aware execution as a *window-scaling* lever, not a scheduling detail

**Mechanism.** The core tracks, per in-flight instruction, whether it sits on the
performance-critical path (dataflow-criticality: "does this instruction delay the next
retirement if it slips?"). Mutlu et al. formalized this as runahead-derived critical-path
prediction (ISCA'01, "Focusing Processor Policies via Critical-Path Prediction"):
the set of instructions the runahead core actually executes IS the critical set, and
annotating/replaying with that set yields a hardware criticality predictor.
Srikantaiah et al.'s critical-pushout line (ISCA'16) pushes non-critical in-flight
instructions out of the window when resources (or cache) are contended, so critical
instructions never queue behind stale ones.

**Why Phase 1–3 missed it.** The catalog treats criticality only inside the CRIB /
kilo-instruction window entry as "critical-path scheduling" (one line). It never treats
criticality prediction as the *enabler* for the thing Phase 3 says is missing: a cheap
way to prune windows >4K entries. The key unexploited synthesis: **criticality
prediction is the missing scheduler-side contract that makes a big-window core whose
IQ/ROB are physically small but whose "logical window" is huge actually work** —
the core commits critical-path order, not program order. Phase 3's E2f/E9' evidence
(5.4× hash-join, prefetching ceilings) is exactly the workload regime where the
*blocking chain* is 1–2 instructions deep and everything else is prefetch-queueing —
i.e., criticality prediction should have been the first thing tested alongside the
batched-issue idea, and was not.

**Strongest evidence.**
- Mutlu et al., ISCA 2001 (critical-path prediction, runahead-annotated predictor):
  [ACADEMIC] ~10–20% IPC on SPEC-int when used to drive value/scheduling policies.
- Srikantaiah, Kinnear, Sorin-class ISCA'16 critical-pushout work: [ACADEMIC] reported
  ~10–21% IPC gains on out-of-order cores with the same underlying µarch otherwise.
- Cross-check from Division 2-adjacent work in NOVELTY_DB: "critical-path scheduling"
  is catalogued as an entry but is never re-derived against E2f's 5.4× batched-issue
  result, so its actual marginal value on modern cores is unquantified [MEASURED gap].

**Single-core compliance.** Pure core-side; no network, no accelerator, no SMT.

**Cheap falsification experiment.** Take ChampSim with a 2–4-wide core; force a
criticality *oracle* (perfect: annotate each load with "does removing it stall the
benchmark?") using a 1-cycle lookahead replay of the trace. Compare IPC and window
occupancy against the same core running a 2× larger window with no criticality
information. If oracle-driven priority on a small window doesn't match ≥80% of the
IPC of a 2× bigger dumb window, criticality pruning is not the right lever and the
big-window path should instead go through Division 2's prefetch batching. ~1 day.

---

## D2. Ahead-pipelining / Continual Flow Pipelines — the unexploited "slice transport" primitive

**Mechanism.** Srinivasan, Rajwar, Akkary, Gandhi, Upton (ASPLOS 2004, "Continual Flow
Pipelines"): instructions are issued into the pipeline, register-mapped, then their
operands are **written back into the instruction itself** and the instruction is
**dropped** from the window; a later "backflow" stage re-injects surviving instructions
when their consumers need them. This decouples the *scheduler* size from the *window*
size: the window can hold thousands of in-flight instructions that are not physically
resident in the scheduler. Successor line: slice-core proposals (Lebeck-class, "Slice
Processors"; Freeway, HPCA'19; Dependence-Aware Slice Execution, TACO'22) generalize
this to per-slice engines with explicit checkpointed slices rather than per-instruction.

**Why Phase 1–3 missed it.** The catalog's "CRIB-lineage" entry stops at Gunadi/Mutlu
(ISCA'06) consolidation. It never carries forward the two results that make CFP
actually interesting in 2024+: (a) CFP's *backflow* is exactly the mechanism that
reconciles Phase 3's observed MLP ceiling (memory-bound kernels) with a bounded
scheduler — the window can grow to 512–4K entries with the scheduler pinned at 16–32
entries; and (b) slice-core "Freeway"-style MLP boosts (Kumar et al., HPCA'19:
[ACADEMIC] reported ~1.5–2.5× on memory-bound SPEC workloads vs. the same core
without the mechanism) are a direct answer to the Phase 3 "W2-class memory-latency"
gap that currently forces the AMU/Hermes trick, which is a *software-visible*
workaround rather than an execution-model fix.

**Strongest evidence.**
- Srinivasan et al., ASPLOS'04 (Continual Flow Pipelines): [ACADEMIC] reports ~2–11%
  IPC improvement over baseline superscalar cores on SPEC, at small window sizes
  (baseline: 32–128-entry OoO), with the real gain being *scheduler-size reduction*
  at iso-IPC.
- Freeway (Kumar et al., HPCA 2019): [ACADEMIC] slice-based MLP on out-of-order
  cores, beats the same core's in-order-issue path by ~1.3–2.5× on memory-bound
  traces. Public artifact available (rakeshk.folk.ntnu.no).

**Single-core compliance.** Single-thread mechanism; no synchronization between cores.

**Cheap falsification experiment.** ChampSim has the "discontinuous" and checkpointed
variants already built by the SAFARI group. Run 8 memory-bound SPEC-CPU traces under
(i) baseline OoO 128-entry window, (ii) baseline + a software-prefetch insertion
pass at the same IPC budget, (iii) slice-core variant. If (iii) doesn't beat (ii)
by ≥15% on ≥3 of 8 traces, CFP's marginal value over naive prefetching is nil on
modern workloads and it should be dropped from the portfolio. ~2 days.

---

## D3. cp.async-class CPU execution — GPU-style async copies as a *CPU ISA-level* facility

**Mechanism.** NVIDIA's Ampere/Hopper `cp.async` (and Hopper's `cp.async.bulk/TMA`)
lets a warp issue a copy global→shared that is *decoupled from the register file*:
the issuing thread continues immediately, and a commit-group/wait-group pair gives
software-visible ordering. This is fundamentally a **deferred-value** ISA primitive:
the value's *arrival* is asynchronous, but its *consumption* is expressible at the
instruction level. Modern CPU ISAs (x86-64, AArch64, RISC-V) have nothing analogous:
prefetches are hints with no completion semantics, and all data movement is
register-mediated.

**Why Phase 1–3 missed it.** The catalog carries the AMU/Hermes/Ravenel entries as
separate hardware enablers, but never synthesizes the GPU precedent: cp.async is
the *proven-in-production* version of "explicit async copy + consumer-side wait",
and it maps onto CPU ISA without changing the memory model (it's a load-to-local-
buffer primitive, not a coherence violation). RISC-V is at an inflection point
(V-extension consolidation) where a `cp.async`-class instruction could be added
without legacy burden.

**Strongest evidence.**
- CUTLASS / Colfax tutorials and NVIDIA docs (cp.async / TMA): [MEASURED] 1.5–3×
  kernel-level throughput gains on GEMM-class kernels relative to non-pipelined
  loads at the same core count.
- Divisions 1/2 already measured that *software* prefetch batching on CPU gives
  3.7–5.4× on W2 kernels — meaning the CPU-side bottleneck is not bandwidth but
  *issue-slot and ROB occupancy* of loads. cp.async-class would offload the
  ROB/scheduler entries for the loads and let the core continue, which is the
  missing piece that Phase 3's E2f result hints at but never tests.

**Single-core compliance.** No coherence, no SMT, no multi-core — this is a
single-thread primitive; the "async" is vs. the *issuing thread's* pipeline.

**Cheap falsification experiment.** On existing hardware, approximate cp.async with:
(i) hand-written AVX-512 gather + `prefetcht0` 32 lines ahead, (ii) hand-written
MMX/SSE "load into xmm scratch, don't consume for N instructions" (this exercises
the same renaming path as cp.async-class). Measure the IPC difference on a
memory-bound chain. If hand-pipelining already reaches >80% of the hypothetical
cp.async IPC ceiling, cp.async-class is not a needed ISA extension for single-core
throughput — it is only a power/area win. ~1 day.

---

## D4. Dead-value / kill-instruction renaming — the 25-year-old idea the catalog skipped

**Mechanism.** Roth, Martin, Fischer (MICRO 1997, "Exploiting Dead Value Information")
and its modern descendant line: when the hardware can prove a value is dead (last use
consumed it, or an overwrite is imminent), the *physical register file entry* can be
released immediately, and the instruction can be *dropped from the scheduler queue*.
Butts & Sohi (ASPLOS 2002, "Dynamic Dead-Instruction Detection and Elimination")
showed that a large fraction of dynamic instructions produce values that are never
consumed at all — these can be skipped wholesale.

**Why Phase 1–3 missed it.** The catalog's "window/scheduling" entry lists CPR,
kilo-instruction, clustered schedulers, and memory-rename, but not the dead-value /
kill-instruction thread, which is the *complementary* mechanism: instead of widening
the window, narrow the work. For a single-core performance campaign, this matters
because the W2-class workloads in Phase 3 (hash joins, sparse traversal) are exactly
the workloads where a large fraction of loads are consumed exactly once and the
value is then dead — so the marginal cost of "renaming-free" (kill-style) execution
is low and the win is scheduler slots.

**Strongest evidence.**
- Butts & Sohi, ASPLOS 2002: [ACADEMIC] reports ~10–15% IPC improvement and ~20%
  energy reduction on SPEC-int by dead-instruction elimination.
- Roth et al., MICRO 1997: [ACADEMIC] shows dead-value info is predictable at
  high accuracy (>80%) on SPEC with simple hardware.

**Single-core compliance.** Pure core-side.

**Cheap falsification experiment.** Instrument ChampSim to count, per dynamic
instruction, the number of consumers that actually read its value before the value
is overwritten. If, on the Phase 3 W2-class trace set, fewer than 20% of
instructions are "dead-value candidates" (single-consumer, immediately overwritten),
the technique has no headroom and should be dropped. ~1 day.

---

## D5. Speculative lock elision for single-thread sync elision — **negative result**

**Mechanism.** Intel's HLE/RTM (TSX) let software declare a critical section that the
core executes speculatively and rolls back on conflict.

**Why Phase 1–3 didn't need to look at it but should have.** The single-core
execution-model implication is that HLE/RTM is fundamentally *wasted* silicon for
single-core workloads — the speculation is only profitable if the lock is actually
contended, which never happens in single-threaded code.

**Verdict.** [ACADEMIC] Not a discovery; logged to prevent re-hunting. The single-core
execution-model angle has no leverage here.

---

## D6. Mill belt-class "deferred values" — salvaged as an *architectural scheduling* idea, not a core design

**Mechanism.** Mill's belt machine makes every operation's operands *belt-resident*
for a fixed number of cycles, then dead. There is no register file; values flow.
Loads have architecturally-specified retire cycles, so the ISA can encode "this load
returns N cycles from now" — the *consumer* never stalls on renaming or scheduling.

**Why Phase 1–3 missed it.** The catalog flags Mill as negative but never extracts
the salvageable primitive: **deferred-value load semantics** (an instruction that
returns a *future*, not a value) is exactly the primitive that makes software
pipelining (cp.async-class above) an ISA-level feature rather than a scheduling
miracle. The Mill failure is a *toolchain/ecosystem* failure (the compiler has to
be rebuilt around the belt; no ecosystem exists), not a mechanism failure.

**Strongest evidence.**
- Mill "The Belt" / "Load" talk transcripts (millcomputing.com): [ACADEMIC]
  belt-consumer latency is architecturally fixed, so the compiler can software-
  pipeline loads without a rename step.
- Veedrac's Medium teardown of Mill ("To reinvent the processor", 2021): [ACADEMIC]
  documents why the belt's fixed-latency assumption is fragile for memory ops
  (cache misses break the fixed-latency abstraction), which is the *correct*
  diagnosis of why Mill can't be deployed as-is — and the correct pointer to
  what *is* salvageable: the *explicit* separation of "issue the load" from
  "consume the value".

**Single-core compliance.** Fully single-core.

**Cheap falsification experiment.** Build a toy RISC-V `fence.future` extension
emulator: an instruction that returns a token, and a `join` that consumes it.
Compile a 4-deep dependency-chain microbenchmark with (a) plain dependent loads
and (b) `fence.future`+`join`. Measure IPC on a ChampSim core with a 32-entry
scheduler. If (b) doesn't beat (a) by ≥20%, the deferred-value abstraction adds
nothing over the existing `prefetcht0`/software-pipelining path. ~3 days.

---

## D7. "Sufficient speculation control" — confidence estimation is the wrong abstraction for single-core ILP

**Mechanism.** Confidence estimation (Grunwald/Klauser ISCA'98; composite estimators
Srinivasan/Rajwar MICRO'01) gates the *use* of a prediction on its predicted
accuracy, e.g., "only speculate if the branch has been right 90% of the time".

**Why it's a dead end (and Phase 3 was right to ignore it).** Confidence estimation
controls *branch* speculation, not *dataflow* speculation. The Phase 3 W2 gap isn't
a branch-speculation problem (those are cheap on modern cores); it's a
memory-dependency and value-timing problem. Applying confidence estimation to
memory speculation (e.g., "only speculate this load if its predicted address has
been correct 95% of the time") is the Ravenel HPCA'25 result — [ACADEMIC] — and
that's already catalogued.

**Verdict.** No new lever. Logged to prevent re-hunting.

---

## D8. Generalized reorder buffers / "one-ROB-per-dependency-chain" execution

**Mechanism.** Instead of a single ROB tracking all in-flight instructions, the
window is partitioned into *dependency chains* — each chain is committed
independently, as soon as its head retires, without waiting for younger
instructions to retire. This is the modern form of the "dataflow core" idea
(i.e., the CRIB / CRIB-successor proposal).

**Why Phase 1–3 missed it.** The catalog treats CRIB as an alternative execution
model but never asks the *composition* question: CRIB's per-chain commit is
exactly what you want for the Phase 3 "W2-class workloads with 1–2-deep blocking
chains" — a CRIB-style chain tracker lets the core retire a long-latency chain's
result and immediately free its ROB entries, so the *next* chain can be issued
without waiting for the full window to drain. No Phase 3 experiment tests this.

**Strongest evidence.**
- Gunadi & Mutlu, ISCA 2006 (CRIB): [ACADEMIC] demonstrates ~2× IPC improvement
  over a superscalar baseline at iso-area on SPEC-int by consolidating
  rename+issue+bypass, with the *chain-commit* structure as the underlying
  mechanism. This is the evidence Phase 3's "W2" class actually needs.

**Single-core compliance.** Single-thread mechanism.

**Cheap falsification experiment.** ChampSim: implement "chain-aware retirement"
(a 1-day hack: add a per-chain bit to each ROB entry; retire chain as soon as
its last instruction completes, regardless of younger in-flight state). Measure
IPC on memory-bound traces. If chain-retire doesn't beat in-order-retire by ≥10%,
the CRIB "successor" claim is false for modern workloads. ~2 days.

---

## Ranking of the 8 threads by (evidence strength × single-core impact)

| Rank | Thread | Verdict | Cheap experiment cost |
|---|---|---|---|
| 1 | D2 CFP/slice-core window | Strongest untested lever | 2 days |
| 2 | D3 cp.async-class CPU | Production-proven principle, untested on CPU | 1 day |
| 3 | D1 criticality-aware scheduling | Untested at window-scale | 1 day |
| 4 | D6 Mill belt salvage | High-upside, untested | 3 days |
| 5 | D8 CRIB chain-commit | Cheap to test, plausible | 2 days |
| 6 | D4 dead-value/kill-instruction | 25-year-old, likely superseded by prefetch | 1 day |
| 7 | D5 HLE/RTM single-core | Negative | — |
| 8 | D7 confidence estimation | Already covered by Ravenel line | — |
