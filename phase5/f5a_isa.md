# F5 — ISA Specialist A: Deferred Operations & Explicit Data Motion

Phase 5 frontier specialist report. Sources of truth read first: `phase4/SYNTHESIS.md`,
`phase4/NOVELTY_DB.md`. **`phase5/NOVELTY_DB.md` did not exist at time of writing** —
all entries below are STAGED here, not merged into any DB.

Scope: micro-threads in ISA, split-phase transactions, register-less accumulators
(belt salvage beyond the Mill negative), zero-architectural-register ISAs, implicit
destination encodings, instruction-level fire-and-forget stores (post-commit store
queues at ISA level), capability/fat-pointer ISAs for alias elimination (CHERI
codegen perf data).

**Already catalogued — do not re-log:** cp.async-class deferred-copy ISA for CPU (D3),
CHERI-picking prefetch oracle (D1), futures concept (ISA), Continual Flow Pipelines /
divided loads (D3), CRIB (baseline), AMX/SME tiles (ISA baseline), MTA/XMT (negative),
Rekursiv (negative), VLIW/EPIC (excluded), TTA standalone (excluded), HLE/RTM single-core
(negative).

Method: 10 web searches, citations chased both directions where the thread was
live; unverifiable threads dropped (see §7).

---

## 1. Distance-based, register-renaming-free ISA: STRAIGHT / TURBULENCE / Freeway — T2 [ACADEMIC]

**Discovery.** A published, toolchain-complete, RTL-evaluated instantiation of
"belt salvage beyond Mill": instructions name operands by *inter-instruction
distance* into a circular value buffer instead of architectural register numbers.
No register renaming exists because false-name dependencies cannot be encoded.
Irie et al., "STRAIGHT: Hazardless Processor Architecture Without Register
Renaming," **MICRO 2018** (Tohoku); follow-on scheduling work in the same lineage
(TURBULENCE, Freeway) is reported by SIGARCH as **up to 17.6% performance
improvement without increasing energy, within 7% of full out-of-order execution**.
Full compiler/assembler/linker toolchain and cycle-accurate + RTL evaluation.

- **Mechanism.** The value buffer is an explicit data-motion structure in the ISA:
  each result is pushed, each operand names a distance back. Renaming — a
  front-end serial-chain stage the campaign has never priced (phase 4's serial-chain
  levers are translate / pick / shred) — is deleted *architecturally* rather than
  microarchitecturally. Hazardlessness also means scheduler wake-up logic shrinks,
  which is a window-scaling lever: the same transistor budget buys a larger window,
  compounding with the campaign's existing window levers.
- **Why missed.** The novelty DB logs Mill's belt only as a *negative* entry
  (Rekursiv-class, no perf evidence) and never surveyed the distance-encoding
  literature; "implicit destination encodings" lane searched for accumulator
  designs, not distance encodings. STRAIGHT is neither Mill (no static belt
  rotation semantics, no conference presentations) nor TTA (operands are
  implicit but the *control flow* is conventional).
- **Strongest evidence.** MICRO'18 PDF (cmu.edu mirror), SIGARCH blog writeup
  ("Distance-Based ISA for Efficient Register Management"), Imperial College MEng
  replication ("Better than registers", 2022) independently re-deriving the
  design on RISC-V. [ACADEMIC] — simulator/RTL, no silicon.
- **Single-core compliance.** Fully compliant: it is a single-thread execution
  model; multi-core irrelevant.
- **Cheap falsifier (≈1 day).** LLVM pass that rewrites names into
  distance-consumption form on the E2f probe IR, count/measure false-dependency
  stall cycles recovered on Apple silicon via the kperf harness (EV-2 protocol,
  paired A/B + Welch per D8). If recovered cycles < 2% on the W2 kernels, kill.
  Note the ρ-cycle trap does not apply (no memory-latency claim being tested —
  this is a front-end/window claim).

## 2. Shipping ISA-level fire-and-forget posted stores: Intel MOVDIRI/MOVDIR64B and Arm FEAT_LS64 (ST64B) — T2/T3 [MEASURED, shipping]

**Discovery.** Every shipping CPU now contains the ISA counterpart of the
campaign's D3 cp.async finding, and the campaign never priced it: **posted
("fire-and-forget") stores that complete outside the normal store-ordering
domain**. Intel MOVDIRI (direct store, 8/16B) and **MOVDIR64B (atomic 64-byte
posted write to an arbitrary enqueue address)** — SDM-documented as unordered
with respect to other stores, completing without a normal-store retirement
footprint (Alder Lake+/Tremont+). Arm **FEAT_LS64** (Armv8.6+, e.g. Neoverse)
adds ST64B/ST64BV/ST64BV0 posted 64-byte stores. Production users: DPDK/SPDK
data-plane queues use MOVDIR64B to ring doorbells.

- **Mechanism.** The store bypasses the store-buffer→coherence-ordering pipeline
  (the "post-commit store queue at ISA level" the brief asks for): the
  instruction retires when the posted write is *accepted*, not when it is
  globally ordered. For enqueue-shaped kernels (ring buffers, command queues,
  work-stealing deques) this removes the fence/locked-CAS serial chain that sits
  on every submission hot path — precisely a serial-chain lever of the kind
  phase 4 counts (it would be a fourth, after translate/pick/shred).
- **Why missed.** D3 logged cp.async from the GPU literature and asked for a
  *new* CPU ISA mechanism, without checking whether CPUs already shipped
  posted-store forms (device-queue oriented, marketed for I/O, invisible to the
  compute-ISA survey). No compendium entry mentions MOVDIR64B or FEAT_LS64.
- **Strongest evidence.** Intel SDM instruction reference (MOVDIR64B);
  Arm ARM (FEAT_LS64); DPDK docs and driver code adopting MOVDIR64B
  [MEASURED, shipping silicon]. Microbenchmark-level ×-data is scarce in
  academic literature — flag: this is an engineering-census find, not a
  paper find.
- **Single-core compliance.** Compliant: single-core benefit (retirement-bandwidth
  and store-buffer-pressure relief; fence removal on producer paths). Coherence
  traffic still exists but is not multi-core dependence.
- **Cheap falsifier (≈1 day).** On any Alder Lake+ x86 or Armv8.6 machine:
  ring-buffer enqueue kernel, locked CAS vs `movdir64b` (or ST64B), paired A/B +
  Welch at EV-1/EV-2 standards, sinks verified. Expect effect only when the
  submission path is the bottleneck; if the W2 kernels show <2%, log as
  workload-bounded (T3 device/queue kernels only).

### 2a. Supporting microarchitecture datum: Fire-and-Forget scheduling (MICRO 2006) — T2 [ACADEMIC]

Subramaniam & Loh, "Fire-and-Forget: Load/Store Scheduling with No Store Queue
at All," MICRO 2006: eliminates the store queue entirely — stores issue from
reservation stations and forward via predicted load-queue indices, with a
low-overhead pre-commit re-execution safety net. Not an ISA change (staged
separately from §2) but the microarchitectural proof that the store queue is
*removable*: it converts store scheduling from associative CAM to indexed
prediction. Relevant to the campaign as a window/front-end simplification that
composes with §2's posted stores (posted stores need no forwarding at all).
Why missed: store-queue cost was never in the compendium's cost model.

## 3. CHERI/fat-pointer codegen performance data — constraint entry correcting D1's CHERI-picking credit — T2 [MEASURED, silicon]

**Discovery.** The campaign credits CHERI-picking at up to 3× on traversals
(PLOS 2023) but never priced the codegen cost channel of capability ISAs.
New measured data: **"Sweet or Sour CHERI: Performance Characterization of the
Arm Morello Platform," IISWC 2025** (Glasgow et al.): CHERI overheads on real
Morello silicon range from **negligible to 1.65×** across SPECint-class and real
applications (SQLite, llama.cpp); a dominant component is **PCC (code-pointer
capability) bounds stalls in the front end**, ~10.7% average for bounds
forwarding. **"Safe Speculation for CHERI," ICCD 2024** (Cambridge CTSRD)
reduces that specific component to **3.43%** by using legacy integer jumps to
cut bounds dependencies. A CHERI bytecode-interpreter study (arXiv:2308.05076)
shows large per-dispatch wins when capabilities substitute for software bounds
checks — the *positive* codegen channel.

- **Mechanism (both directions).** Negative: 128-bit capabilities double pointer
  footprint and PCC bounds serialize the fetch/branch chain — new serial-chain
  hazards. Positive: capability bounds make provenance compiler-visible, letting
  alias analysis *delete* software checks and reorder across object boundaries —
  the alias-elimination dividend the brief asks about, measured only in the
  bytecode/interpreter setting so far.
- **Why missed.** CHERI entered the DB via the prefetch-oracle angle (D1) with
  no codegen accounting; "CHERI codegen perf" is a measurement lane, not a
  technique lane, so it fell between divisions.
- **Strongest evidence.** IISWC'25 on shipping Morello silicon [MEASURED];
  ICCD'24 [MEASURED, prototype]; arXiv:2308.05076 [MEASURED, prototype].
- **Single-core compliance.** Fully compliant — all effects are single-core
  front-end/codegen effects.
- **Portfolio consequence.** CHERI-picking's 3× must be quoted net of codegen
  cost (−3.4 to −10.7% baseline, more on pointer-dense kernels), and the ρ-cycle
  trap applies to any traversal claim → re-measure with single-cycle
  permutations before the 3× enters portfolio math. This is the first
  *de-rating* entry in the DB; it changes the T2 arithmetic, not just adds to it.
- **Cheap falsifier (≈2 days).** Compile the W2 hash-join and one traversal
  kernel with CHERI-clang (purecap) vs plain clang under the D8 harness; the
  net sign decides whether CHERI-picking stays in the portfolio.

## 4. PCOMMIT deprecation — abandoned deferred-store ISA semantics — T3 [MEASURED, vendor doc, minor]

Intel officially deprecated **PCOMMIT** (the persistent-memory commit
instruction announced with 3D XPoint DIMMs) because platform-level ADR made it
redundant; CLWB+SFENCE suffices (Intel developer note, 2017). **Lesson for the
ISA lane:** deferred-commit semantics historically migrate off the ISA and into
the platform (ADR, cache line write-back), so ISA-level deferred-operations
proposals face a structural risk of being undercut by uncore changes — a
pattern the campaign's cp.async-for-CPU proposal (D3) should acknowledge as its
main threat model. No direct ×. Do not re-litigate persistence.

## 5. Microgrid / microthreaded ISA (Jesshope lineage) — borderline against the MTA/XMT negative — T2 [ACADEMIC, simulation-only]

**Discovery candidate with an honesty flag.** The Jesshope microthreading line
("Micro-threading: a new approach to future RISC," Jesshope 2004-2009; Uddin,
Bernard, Hicks et al., "Microgrid — the microthreaded many-core architecture,"
arXiv:1309.5507, 2013) defines an ISA where the compiler **creates families of
micro-threads with explicit create/sync instructions** (allocate/setlim/purge
class) and memory uses **I-structure split-phase semantics inside a
load/store ISA** — the only mainstream-adjacent design found that puts both
"micro-threads in ISA" *and* "split-phase transactions" into one conventional
control-flow ISA, with dynamic synchronization on single words.

- **Mechanism.** In-order single-issue pipeline interleaved at operand
  granularity across hardware micro-threads; blocking loads suspend the
  micro-thread, not the pipeline. Claims one-instruction-per-cycle throughput
  under memory latency without OoO machinery.
- **Why it might be new.** Different from the catalogued MTA/XMT negative
  entry: thread families are *ISA-level, compiler-created, dynamically sized*
  (the ISA operation names a loop iteration range), and I-structure
  read/write-with-suspend is exposed in a load-store ISA rather than a
  tagged-token machine.
- **Why it probably fails the bar.** Evidence is high-level simulation only;
  the mechanism is still fine-grained TLP on one pipeline — the DB's MTA/XMT
  negative entry ("pure TLP") plausibly covers it; no silicon, no single-core
  measured ratio, and the saturating-cancellation law (D7) suggests interleaving
  and the measured batch levers fight over the same latency bottleneck.
- **Verdict.** Stage as **borderline/negative-adjacent**: worth one line in the
  DB, priced at 1.0× until falsified.
- **Cheap falsifier (≈2 days).** Emulate family-interleaving (round-robin
  instruction interleaving of N static copies of the E2f loop body with blocking
  loads) in the E2f probe. If the measured gain ≤ batch-16's gain under the
  saturation law, it adds nothing → negative entry confirmed.

## 6. Lane conclusions (covered / adjacent — do not stage as new)

- **Implicit destination encodings via accumulate-in-place MMA:** NVIDIA PTX
  `mma` (D = A·B + C) and IBM Power10 MMA implicit accumulator (ACC) registers
  are real, but they are adjacent to the catalogued AMX/SME tile entries
  (ISA baseline) — same mechanism class (tile accumulators). Do not double-count.
- **Zero-architectural-register ISAs in general:** pure stack machines
  (Forth/JVM-class) and zero-register gimmicks add nothing the STRAIGHT entry
  doesn't cover better; the Imperial College RISC-V replication (§1) is the
  modern evidence base. One-address/accumulator machines: no modern measured
  result found → dropped, not staged.
- **Split-phase transactions beyond I-structures/CFP:** CFP divided loads
  (catalogued D3) + Microgrid I-structures (§5) exhaust the live literature
  found; Swarm-style split-phase task transactions reduce to the catalogued
  ordered-shred lineage. Nothing new staged.
- **Dropped as unverifiable:** "DRAFT: A Dense and Efficient Instruction Set
  Architecture Encoding" (arXiv:2510.04158) — surfaced in search only; abstract
  level of detail insufficient to characterize the mechanism. Re-check if it
  gains a peer-reviewed venue.

---

## 7. Search log (10 queries)

1. micro-threading ISA / Rupnow interleaved → surfaced Jesshope microthreading (§5)
2. split-phase memory ops / I-structures ISA → Microgrid (§5), CFP overlap confirmed
3. zero-register / queue / belt machines → STRAIGHT lineage (§1)
4. Intel PCOMMIT / CLWB → deprecation note (§4)
5. fire-and-forget stores / non-temporal / commit groups → MOVDIR64B, FEAT_LS64, FnF MICRO'06 (§2, §2a)
6. CHERI codegen / Morello / bounds elimination → IISWC'25, ICCD'24, arXiv:2308.05076 (§3)
7. (rate-limited retry) implicit destination / mma accumulate → §6
8. (rate-limited retry) queue machine performance → STRAIGHT follow-ups, Imperial replication (§1)
9. FnF MICRO'06 authorship → Subramaniam & Loh (§2a)
10. Microgrid measured results → simulation-only confirmation (§5)

## 8. Suggested novelty DB entries (STAGED — not merged)

| # | Entry | Tier | Label | One-line |
|---|---|---|---|---|
| N1 | STRAIGHT distance-encoding ISA (no renaming, hazardless) | T2 | ACADEMIC | +17.6% vs renamed in-order, within 7% of OoO (MICRO'18); window-scaling lever; kill via LLVM distance-rewrite falsifier |
| N2 | Shipping posted-store ISA forms: MOVDIR64B / FEAT_LS64 | T2/T3 | MEASURED (silicon) | fire-and-forget stores already in shipping CPUs; unpriced serial-chain lever on enqueue paths |
| N2a | Fire-and-Forget store-queue elimination (MICRO'06) | T2 | ACADEMIC | store queue is removable via predicted forwarding + pre-commit re-execution |
| N3 | CHERI codegen cost channel (Morello IISWC'25) | T2 | MEASURED | **de-rates** CHERI-picking: up to 1.65× overhead, PCC stalls 10.7%→3.43% (ICCD'24) |
| N4 | PCOMMIT deprecation pattern | T3 | MEASURED (vendor) | deferred-commit ISA semantics get undercut by uncore; threat model for D3 cp.async proposal |
| N5 | Microgrid microthreaded ISA + I-structure split-phase | T2 | ACADEMIC (borderline) | negative-adjacent vs MTA/XMT; simulation-only; price at 1.0× until E2f emulation says otherwise |
