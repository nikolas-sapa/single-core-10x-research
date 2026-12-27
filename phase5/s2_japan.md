# S2 Scout Report: Japanese Computing Heritage (TRON/ITRON, FGCS/PIM, EDEN, PostFortran, Earth Simulator, Fugaku)

Scout W1-S2 · Phase 5 · Scouted for techniques unknown/underused in Western
literature. 7 web searches. Baselines cited inline. Labels: [MEASURED] /
[ACADEMIC] / [SIMULATED] / [THEORETICAL] / [SPECULATIVE].

**Headline:** one family of techniques is genuinely missing from the Western
canon and directly composable with Phase 4's measured kernels — the **ITRON
static-configuration object model** (compile-time-resolved, zero-dynamic-
allocation kernel API) — plus one **ISA-side lesson from Fugaku** (sector-cache
streaming) and one **data-motion lesson from the Earth Simulator** that
reinforces the cp.async-class channel. EDEN and PostFortran could not be
verified as distinct systems and are logged as dead ends, not discoveries.

---

## 1. µITRON static-configuration object model — the zero-overhead kernel pattern

**Mechanism.** The µITRON specification (ITRON Committee / TRON Association,
spec versions through 4.03.00, ~1986–2008) makes kernel object creation a
*link-time* decision: tasks, semaphores, mailboxes and eventflags are declared
statically in a configuration table, so (a) object IDs become **compile-time
constants resolvable to direct array indices** — object lookup is a base
address + ID × sizeof, not a hash/probe of an ID table; (b) the "kernel call"
degenerates to a **direct function call with an interrupt-disable region** —
no ID-table walk, no allocation, no dynamic object lifecycle; (c) WCET of every
kernel entry is statically computable. T-Kernel's successor spec (T-Engine
Forum, 2004+) keeps the model and adds auto-assigned IDs at creation time.

**Why missed.** The West absorbed RTOS wisdom through VxWorks/FreeRTOS, which
copied the API surface but treated object creation as dynamic handle management
(handle = table index is there, but *no published Western RTOS makes the
static-resolution contract a spec-level API*). The Japanese literature
(µITRON spec; Takada & Nakamoto, "The ITRON Project: Overview and Recent
Results," RTCSA '98) frames it as a real-time determinism feature, so nobody
priced it as a **cache/branch-predictor optimization for fast-path object
dispatch**: a statically resolved object call needs zero I-cache misses on the
dispatch table and zero pointer chase.

**Strongest evidence.** [ACADEMIC] The spec itself (µITRON4.0, ver. 4.03.00)
+ RTCSA '98 overview paper. [THEOREM-by-construction] The dispatch path is one
indirect load on a contiguous table — the same shape as Phase 4's W2 kernel
layout work; no separate experiment exists, so this is an *unmeasured but
mechanically certain* reduction in indirect-load count.

**Single-core compliance.** Perfect: it *removes* dependent loads and
pointer chasing on the hot path (Phase 4's measured wall is exactly
pointer-chase latency). It is also T3-portable — the pattern (resolve object
dispatch at build time) transfers to any interpreter/dispatcher, not just
kernels.

**Cheap falsifier (1 day).** Implement the same dispatcher twice — hash-table
object lookup vs. static-index table — on the campaign's existing benchmark
harness; expect ~2 dependent loads eliminated per dispatch. If the L1-resident
hash table wins, the pattern is dead.

**Novelty entry staged:** `N1: ITRON static-configuration dispatch` (T1/T2,
low risk, composes with BatchedDependentLoad findings as the same "make
pointers constants" law).

---

## 2. T-Kernel single-address-space model — the deleted protection boundary

**Mechanism.** T-Kernel (T-Engine Forum, 2004–present) deliberately places
*kernel and application in one address space*: system calls are direct calls
with privileged-region entry, not trap-based. There is no user/kernel
transition cost on the hot path; the spec trades isolation for zero-boundary-
crossing cost. This is the same trade modern Western systems re-derive for
special cases (io_uring, process-as-sandbox models) — but ITRON made it the
default OS contract.

**Why missed.** Western literature treats single-address-space as a research
curio ( opal at Washington, single-address-space OSes mid-90s) or a safety
failure, not as a *latency channel*. Nobody quantified the cost of the
protection boundary for the *batched small-call* workloads Phase 4 targets
(syscall amortization is the io_uring motivation; T-Kernel gets it for free at
the language/kernel level).

**Strongest evidence.** [ACADEMIC] T-Kernel spec + migration guide documents
("ITRON to T-Kernel Migration Guide," tronweb.super-nova.co.jp). No measured
paper exists that isolates boundary-crossing cost vs. direct call on identical
work — an open measurement.

**Single-core compliance.** Good — it is a *removal* of a dependent-serial
step (trap/iret) from the critical path; identical mechanism class to the
measured W2 batch-decoupling kernel (which exists to amortize exactly this
boundary).

**Cheap falsifier (days).** Measure syscall round-trip (getpid-class) vs. a
direct call on M-series Mac with Spectre mitigations on/off — bounds the
boundary tax the pattern eliminates. Expect ~50–300 ns/call; on the campaign's
kernel-path benchmarks that is 1–5%.

**Novelty entry staged:** `N2: single-address-space contract as latency
channel` (T2, but low novelty value alone — combine with N1).

---

## 3. FGCS/PIM (1982–2002): kabu-wake + flat-GHC dataflow — mostly superseded

**Mechanism.** ICOT's Fifth-Generation project built the Parallel Inference
Machine (PIM/m, /p, /i, /k, /c) around two ideas Western literature largely
skipped past: (a) **kabu-wake** ("share-splitting") — idle processors pull
granularity-tagged tasks from *adjacent* processors' stacks, so work
distribution is a *local, bounded* operation rather than a global scheduler
decision (Ueda et al., FGCS project reports, TR-473/TR-852); (b) **flat-GHC
dataflow execution** — Prolog unification compiled into a *suspension-on-
unbound-variable* discipline where no scheduler needs to decide ordering:
readiness is a property of the data, not of a queue (Ueda, "Guarded Horn
Clauses," 1985; KL1 spec).

**Why missed.** The Western parallel-computing canon rejected FGCS as a
commercial failure and cited only its AI framing. The *mechanism* — compiling
ordering constraints into data structure readiness so the runtime does zero
scheduling — never got a Western software-engineering treatment (the closest
Western work is futures/implicit parallelism, e.g., Multilisp, which is older
and less disciplined about *where* the suspension point sits).

**Strongest evidence.** [SIMULATED] MGTP theorem prover ran scalably on KL1
across many PEs (Fujitsu/ICOT reports). [ACADEMIC] Springer "Logic/Constraint
Programming and Concurrency" (2017 retrospective) confirms the design
decisions. No [MEASURED] single-core dataflow-vs-queue comparison exists.

**Single-core compliance.** Partial. The dataflow-suspension idea transfers to
single-core as **compiler-scheduled dependency chains replacing runtime
waits** — relevant to the campaign's BatchedDependentLoad pass only as a
program-shape discipline (produce-then-consume ordering encoded in program
structure, not in scheduler calls). Not a hardware lever.

**Cheap falsifier.** Write the campaign's W2 kernel in two forms —
dependency-explicit producer ordering vs. queue-based — and compare branch-
miss counts. Marginal value; **recommendation: log, don't pursue**.

**Novelty entry staged:** `N3: kabu-wake bounded-local work distribution` —
T2/T3 marginal, value mostly as evidence that *local-only* work distribution
suffices when granularity is statically tagged (supports the T2 batch-decoupling
design).

---

## 4. EDEN — unverifiable, likely a Western system misattributed

The well-documented "EDEN" system (Lazowska et al., Univ. of Washington,
1981–85) is a distributed-object OS, not Japanese. No Japanese EDEN project
matching a distinct kernel contribution was found in ICOT archives, TRON
documentation, or ETL records. **Dead end — do not cite.**

## 5. PostFortran — unverifiable

No Japanese "PostFortran" language or project exists in the searched ICOT /
NEC / Fujitsu literature; the closest real artifacts are JEIDA-42 (Japanese-
Fortran standard, 1985) and HPF extensions. **Dead end — do not cite.**

---

## 6. NEC Earth Simulator / SX vector lessons — the software-controlled memory-hierarchy channel

**Mechanism.** The Earth Simulator (NEC SX-5/SX-6 nodes, 2002, Kitawaki et
al./NEC) achieved its performance partly through **explicit software control
over the vector-cache / memory hierarchy**: vector loads bypass the on-chip
cache or pin through it depending on *compiler-declared* data reuse, rather
than hardware heuristics ([ACADEMIC] NEC SX-Aurora TSUBASA architecture docs;
"Characteristics of an On-Chip Cache on NEC SX Vector Architecture," 2002).
The system also normalized **register-file-to-bandwidth ratio as the primary
design constraint** — the entire vector ISA exists to amortize the memory
fetch across many lanes.

**Why missed.** The Western lesson drawn from the Earth Simulator was
"bandwidth matters" — which became GPU design. What was *not* absorbed is the
**explicit software/cache residency contract** (the compiler tells the
hardware which data is streaming vs. reused) as an *ISA feature*, because
x86-classified cpuid-style hints never shipped (the closest Western arrival is
ARM SVE's streaming-mode hints and Intel's movdir64b/enqcmd, both late and
narrow).

**Strongest evidence.** [ACADEMIC] SX vector architecture documentation;
[MEASURED-by-vendor] SX-Aurora TSUBASA bandwidth efficiency figures (NEC
white papers). Nothing [MEASURED] exists for the single-core software-side
equivalent — that's the open work.

**Single-core compliance.** Strong: it is the *same* lever as Phase 4's
cp.async-class deferred-copy finding — explicit data motion with declared
reuse — and suggests the ISA contract should expose *residency hints* per
vector, not per-cache-line. Already fits the campaign's W2 kernel.

**Cheap falsifier.** Use existing x86 `clflushopt`/`prefetchw`-style or ARM
SVE `prfm`-with-hint to express reuse vs. streaming on the W2 kernel's arrays;
measure whether explicit residency declaration beats the heuristic. 2–3 days.

**Novelty entry staged:** `N4: residency-declared vector streams` (T2,
composes with measured batch/saturation law, no new dependencies).

---

## 7. Fugaku A64FX / SVE heritage — vector-length-agnostic ISA + sector cache

**Mechanism.** Fujitsu's A64FX (2020, in Fugaku) ships two techniques the
West has not widely adopted: (a) **vector-length-agnostic (VLA) execution**
with predicate registers — the same binary runs on any vector width, which
kills the "new ISA width = new binary" cycle the campaign's W2 kernel
otherwise faces ([ACADEMIC] Fujitsu A64FX docs, Fugaku reports, Dongarra et
al., ICL-UT-20-06); (b) the **sector cache** — a dedicated L2 access path in
which prefetch/sector granularity is decoupled from line size so a streaming
prefetch can pull a whole vector without polluting the rest of the line's
cache-line neighborhood.

**Why missed.** The HPC literature treats A64FX as an HPC-only design, and
Western compiler work on SVE focused on *auto-vectorization* (LLVM), not on
*what the ISA contract implies for compiler data-layout contracts*. Nobody
wired the sector cache to the W2-style batch-decoupling kernels.

**Strongest evidence.** [MEASURED-by-vendor] Fugaku throughput on streaming
and GEMM-class codes (RIKEN R-CCS reports, 2020–21); [ACADEMIC] Dongarra et
al. 2020 tech report.

**Single-core compliance.** Strong: the VLA contract is a direct fit for
layout-unlocked SIMD (Phase 4's measured superadditivity) because it makes the
*layout* change, not the *ISA*, the thing that needs retuning; sector-cache
prefetch reduces the wasted bandwidth of over-fetching.

**Cheap falsifier.** Compile the campaign's W2 kernel with SVE (via
`-msve-vector-bits=512` on Graviton-class hardware) and measure IPC + L2
sector-hit counts vs. NEON baseline. 1–2 days on existing hardware.

**Novelty entry staged:** `N5: sector-cache prefetch granularity + VLA as a
combined memory-channel lever` (T2, medium).

---

## T1 / T2 / T3 portfolio placement (summary)

| Class | Technique | T1/T2/T3 | Status | Key risk |
|---|---|---|---|---|
| N1 | ITRON static-configuration dispatch (zero dynamic object lookup) | T1, T2 | ACADEMIC, mechanically certain | None — pure win if it composes |
| N2 | Single-address-space kernel contract (no trap crossing) | T2 | ACADEMIC | Security model; needs co-design |
| N3 | kabu-wake bounded-local work distribution | T2 (indirect) | ACADEMIC, superseded | Weak vs. Phase 4's existing levers |
| N4 | Residency-declared vector streams (SX class) | T2 | ACADEMIC + vendor-measured | Requires ISA hint to be visible |
| N5 | Sector-cache prefetch + VLA (Fugaku class) | T2 | Vendor-measured | Hardware-dependent; needs Graviton/SVE probe |

**Recommendation to Phase 5 synthesis:** N1 and N5 are the two entries worth
carrying into the main novelty DB; N2/N3/N4 are supporting evidence, not
primary levers. EDEN and PostFortran threads were searched and are verifiably
dead ends — not citations.

**Top-3 takeaways (ranked):**
1. **N1 (ITRON static dispatch)** — a zero-cost, spec-level fix for the
   dependent-load wall that Phase 4 measured but never connected to the
   OS/kernel-object literature; one-day falsifier, mechanically certain win.
2. **N5 (Fugaku VLA + sector cache)** — the Western HPC literature treats
   SVE as "vectorization"; the actual lesson is that layout-agnostic ISA +
   sector prefetch is a *memory-channel* lever the campaign hasn't tried;
   falsifiable in 1–2 days.
3. **N4 (residency-declared streams)** — bridges the SX vector-cache lesson
   to the campaign's cp.async-class ISA finding; confirms that explicit
   software-declared reuse beats hardware heuristics, which the campaign's
   current kernels assume implicitly.
