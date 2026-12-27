# Phase 5 Novelty DB — merged wave-1 entries

Merged from staged sections of the 10 completed wave-1 worker reports (f1a/f3a/f4a/f9a/f10a/s1 failed: API spending limit). Prior catalogues: phase4/NOVELTY_DB.md + Phase 1 compendiums.


---
## From f2a_os_runtime

# F2a — OS/Runtime: Allocators, Syscall Elimination, Managed-Runtime Floors, Core-Local vs Thread-Local, and the OS Tax

**Worker:** W1-F2a (Phase 5, Wave 1). **Date:** 2026 (Phase 5 launch window).
**Inputs read:** `phase4/SYNTHESIS.md`, `phase4/NOVELTY_DB.md`. `phase5/NOVELTY_DB.md`
did **not exist** at time of work (checked twice; only `AGENT_LEDGER.md` present) —
so the only catalogue in force is Phase 4's. Novelty entries are **staged here,
not merged** into any DB, per instructions. No git, output file only.

**Dedup check against Phase 4 DB:** the entire OS/runtime substrate — allocators,
syscalls, runtimes, scheduler interactions — is *absent* from Phase 4's catalogue
(its D-sections cover µarch, memory, execution, compiler, algorithms, cross-domain,
composition, statistics; the only adjacent entries are PreFix heap layout [D4] and
the macOS scheduler confound [D8]). This lane was genuinely unscouted. Everything
below is new relative to the DB; items 1–5 stage as formal novelty entries.

---

## 0. Headline answer: what is the OS tax on a modern single-core workload?

Assembled from measurements cited below (each tagged):

| Event | Cost (modern x86-64 / arm64) | Source tag |
|---|---|---|
| Syscall entry/exit (e.g. `getppid`) | ~50–100 ns; ~700–1,400 cycles with KPTI-era mitigations (measured `clock_gettime` syscall: 1,428 cyc vs 157 cyc vDSO, −89%) | [MEASURED, blog-level rigor] |
| vDSO call (`clock_gettime`) | ~20 ns, ~157 cycles | [MEASURED] |
| Context switch, same address space | ~1.3–1.6 µs direct | [MEASURED] |
| Context switch, cross address space | ~3–10 µs direct + **indirect** TLB-refill/cache-pollution often 10–100 µs at large working sets | [MEASURED] |
| Page fault | ~1–2 µs | [MEASURED, widely reproduced] |
| P↔E-core thread migration (hybrid) | L2 refetch + clock-domain change + QoS re-evaluation; manifests as p99 outliers, not mean slowdown | [MEASURED, vendor-independent benchmarks] |

**Verdict:** for a *steady-state, compute/memory-bound* single-core workload (the
campaign's T1/T2 kernels: hash join, traversals, enumeration), the OS tax is
**~0.5–2% of cycles** — timer ticks, occasional TLB shootdowns, scheduler bookkeeping.
**Three exceptions where it becomes 10–30%+:**
1. **Allocator churn with kernel backing:** `mmap`/`munmap`/`brk` storms, page
   faults on first-touch, `MADV_DONTNEED` callbacks — allocator *policy* leaks the
   OS into the hot path (this is the bridge between the two halves of my lane).
2. **I/O in the critical path** — where io_uring-class elimination pays (§3).
3. **Hybrid-silicon placement** — macOS/Windows 11 scheduling can silently run the
   hot thread on an E-core or migrate it mid-kernel (Phase 4's D8 confound, now
   quantified from outside; §5).

Strategic reading for the campaign: **"eliminate the kernel" is a weak headline
lever for T1/T2 compute kernels (<2% ceiling) but a strong *enabling* lever
through the allocator**, which sits in the middle of every allocation-heavy
kernel and controls heap layout — the campaign's own highest-leverage axis.

---

## 1. Allocators: the single-thread frontier re-opened (2025)

### 1.1 Background: what mimalloc actually won (context, not a discovery)

Leijen & Zorn, *Mimalloc: Free List Sharding in Action* (Microsoft Research
TR-2019-18; APLAS 2019). Design wins: (a) free lists sharded **per page**
(64 KiB arenas), so allocation order ≈ address order → temporal locality
translates into spatial locality; (b) a **local bound**: every free list is
confined to one page, so free/bump decisions never walk far; (c) three
shards per page (local, thread-optional, delayed-free) so the single-thread
fast path is two pointer ops with zero atomics. The paper's own attribution:
"the good performance of mimalloc comes in a large part from the improved
allocation locality." **Key insight for us: mimalloc is fastest precisely
where it makes the allocator an implicit *heap-layout engine*** — the same
axis Phase 4 found via PreFix (CGO'25, 21.7% avg post-link heap layout). The
allocator is the *producer* of the layout PreFix later fixes.

### 1.2 DISCOVERY F2-05.1 — Single-thread-specialized allocators beat all modern ones

**[ACADEMIC, with published numbers]** Li et al., *Old is Gold: Optimizing
Single-Threaded Applications with Exgen-Malloc*, IEEE Computer Architecture
Letters 24(2), 2025; arXiv:2510.10219 (UT Austin, Oct 2025).

- **Result:** geomean **1.05× over mimalloc, ~1.17× over dlmalloc** on SPEC
  CPU2017, plus redis-benchmark and mimalloc-bench wins, with *lower* memory use.
- **Mechanism:** every allocator shipped since ~2000 pays a **multi-core tax** in
  single-threaded programs: per-thread heaps, size-class sharding, deferred-free
  queues, cross-thread epoch machinery. Exgen-Malloc deletes all of it: one
  centralized heap, **one free list per page**, deferred OS commitment of the
  first segment, and a one-segment cache per page class to avoid `mmap`/`munmap`
  round-trips. Smaller metadata + simpler control flow = fewer I-cache and dTLB
  misses in the allocator itself (independently confirmed as the win mechanism
  by NextGen-Malloc, §1.3).
- **Why the campaign missed it:** allocator research since Hoard (2000) framed
  every problem as *scalability*; the single-core axis was abandoned with
  dlmalloc and nobody re-opened it until this paper. Phase 4's only allocator
  entry was post-link layout (PreFix); runtime allocation was assumed solved.
- **Interaction with the campaign's laws:** the free-list discipline *is* a
  layout policy. Exgen's monotone per-page list strengthens the
  layout-unlocks-SIMD precondition (Phase 4's 1.45× interaction coefficient)
  at zero cost; and its deferred OS commitment removes the
  allocator→kernel→page-fault chain that is the largest single-core OS tax
  (§0, exception 1).
- **Single-core compliance:** perfect — pure user-space, no second core, no ISA.
- **Cheap falsifier:** one day — run `mimalloc-bench` + 3 SPEC CPU memory-heavy
  workloads (deepsjeng, leela, xalancbmk) with LD_PRELOAD across
  {dlmalloc, glibc, mimalloc, Exgen-Malloc} on the M-series rig under EV-1
  paired A/B; the paper claims it survives, we verify ≥1.03× vs mimalloc.
- **T-classes:** **T2** (small but free, ~1–5% on allocation-heavy segments);
  **T3** (LD_PRELOAD-able → legacy binaries get it *without recompilation*,
  composable with PreFix).

### 1.3 DISCOVERY F2-05.2 — Allocator metadata as I-cache/dTLB pollution: "give it its own room," single-core edition

**[ACADEMIC]** Li, Zhao et al., *NextGen-Malloc: Giving Memory Allocator Its Own
Room in the House*, HotOS 2023 (and SIGARCH blog) + **SpeedMalloc**
(arXiv:2508.20253, 2025, hardware version).

- **Mechanism:** allocator metadata (size classes, radix trees, free lists) is
  *cold relative to the application's hot data* but interleaved with it in the
  same cache sets and TLB pages. NextGen-Malloc measured that isolating
  allocator state on a separate core improves throughput ~**4.5% over
  mimalloc**, attributing it to dTLB-miss and I-cache-pollution reduction;
  SpeedMalloc (dedicated lightweight "support core" + hardware message queues
  + new ISA extensions) reports 1.15× over mimalloc multi-threaded.
- **Why missed:** both papers sell the *dedicated-core* solution; the campaign's
  single-core constraint makes the headline unusable, so the finding looked
  irrelevant — but the **diagnosis transfers**: on one core, allocator metadata
  competes with application data for the same L1I/L1D/TLB, and there is no
  second core to hide it.
- **Single-core-compliant translation (proposed, [SPECULATIVE] until measured):**
  software-only metadata stratification — (a) header-free small allocations
  (size class derived from address, as in slab layouts), (b) metadata packed
  one-line-per-64 KiB-page so a page-touch never faulted its metadata in from a
  different TLB region, (c) "metadata pages are cold" partitioning via explicit
  `MADV_NOHUGEPAGE`/alignment so metadata never shares a 2 MB page with hot
  data. This is essentially *heap-layout law applied inside the allocator*.
- **Cheap falsifier:** PMU counters (`l1i miss`, `dtlb_load_miss`) on
  mimalloc-bench with mimalloc vs a stripped header-free build; if metadata
  contributes <0.5% of misses, the lever is dead. ~half a day.
- **T-classes:** **T2**; **T3** (via LD_PRELOAD allocator swap).

### 1.4 Dropped threads (allocator lane)

- **SpeedMalloc as-built** — violates single-core (dedicated core + ISA
  extensions). Recorded as diagnosis-only (above). **[DROPPED as technique]**
- **LWMalloc (2025, embedded)** — targets IoT flash/RAM budgets; out of scope
  for throughput workloads. **[DROPPED]**
- **Mesh (ASPLOS'19) / Halde compaction** — memory-footprint lever, not
  throughput; campaign optimizes speed, footprint only counts when it buys
  cache residency (Mesh's random placement *hurts* locality). **[DROPPED]**

---

## 2. Syscall elimination: reality check

### 2.1 The measured floor

Baseline syscall ≈ 50–100 ns (hundreds of cycles); with KPTI/Spectre
mitigations up to ~400+ cycles (measured `clock_gettime` syscall 1,428 cyc vs
157 cyc vDSO — a 9× ratio *within one call type*). Context switches cost
1.3–1.6 µs (same process) to 3–10 µs + unbounded indirect costs (cross-AS).
**[MEASURED, multiple independent 2023–25 write-ups; precision ±2×, direction
unambiguous]** Implication: a kernel that issues <10⁵ syscalls/sec pays <1–3%;
the tax becomes material only above ~10⁶ syscalls/sec or with faults/traps.

### 2.2 DISCOVERY F2-05.3 — io_uring on the single-thread critical path: real, but conditional

**[ACADEMIC, measured]** *io_uring for High-Performance DBMSs: When and How to
Use It*, arXiv:2512.04859 (Dec 2025): single-threaded 4 KiB random-read
throughput **3–5× over libaio**, approaching SPDK (kernel-bypass) numbers;
tail-latency reductions ~44% p99 in daemon-class workloads; SQPOLL +
completion-polling removes syscalls from the submission path entirely.

- **Why missed:** Phase 4 treated I/O as out of scope for its compute kernels;
  but the T2 suite's *staging* (reading inputs, writing sinks) is I/O, and the
  campaign's own sink-verification discipline (identical output bytes) makes
  I/O a correctness-adjacent cost.
- **Single-core compliance caveat (important):** **SQPOLL is NOT single-core
  compliant** — it burns a second core in a kernel polling loop. The compliant
  configuration is **interrupt/`IORING_SETUP_SINGLE_ISSUER` + completion
  polling from the same thread**: syscall count still collapses (batched
  submission), no second core. Native `O_DIRECT` + pre-registered
  buffers/files removes copy + fd-lookup overheads too.
- **Where it fits the portfolio:** T2 end-to-end runs with disk-resident inputs;
  negligible for in-cache compute kernels. **T1** (I/O-bound variants) up to
  the 3–5× measured on the I/O segment; **T3** requires app changes
  (non-starter for unmodified legacy binaries — see §2.3 instead).
- **Cheap falsifier:** dd/fio A/B on the M-series rig, buffered vs
  io_uring-single-issuer, one afternoon; verify sink bytes identical.

### 2.3 DISCOVERY F2-05.4 — Library OS as the T3 syscall-elimination route

**[ACADEMIC]** *Unikraft: Fast, Specialized Unikernels the Easy Way*, EuroSys'21
(Kuenzer et al.): syscalls become direct in-address-space function calls —
measured **2–3× faster than Linux** per call (worse for Linux when mitigations
on); UDP in-memory KV **+44–50% GET/SET** over Linux 5.14. Lineage: Drawbridge
(ASPLOS'11) → Graphene → Unikraft; the near-term pragmatic variant is
**UKL/Linux-as-library** (Boston University, arXiv:2206.00789): application and
kernel in one address space, no syscall boundary, standard Linux ABI preserved.

- **Why missed:** Phase 4's T3 lever list (DBT-as-optimizer + PreFix) never
  considered the *OS substrate* under the binary — yet for a legacy binary,
  swapping the substrate is as non-invasive as DBT and cheaper to reason about.
- **Single-core compliance:** yes — it removes transitions rather than adding
  hardware. Caveats: engineering cost high; wins concentrate in syscall-heavy
  binaries (web/db/bench harnesses), near-zero for pure compute.
- **Cheap falsifier:** run the campaign's own E2f probe or hash-join harness
  under Unikraft on a Linux box vs bare Linux; measure per-run wall time. One
  day using Unikraft's standard toolchain.
- **T-class:** **T3** (secondary to PreFix; composes: layout fixes cache,
  library-OS fixes transitions — disjoint costs, product likely legal under
  the saturation law since they touch different bottlenecks).

### 2.4 vDSO as the pattern (minor, catalogued-adjacent)

The vDSO is the *proof pattern* that "kernel API but executed in user space"
is a general and accepted mechanism (clock_gettime 1,428→157 cyc). Modern
extension worth one line: **time namespaces + TSC-based fast paths** now cover
most common calls; remaining non-vDSO'd calls (stat, getcwd) are candidates
for io_uring passthrough (`IORING_OP_...`). **[MEASURED for vDSO; the
passthrough extension is [SPECULATIVE]]**

---

## 3. Managed-runtime floors (JVM / JS engines on modern silicon)

Synthesis from current sources; no single new technique, but the campaign
needs the floor numbers to price "runtime elimination" (F2c's lane):

- **V8 tier ladder (2024–25 state):** Ignition → Sparkplug (baseline JIT,
  ~10 µs/function compile) → **Maglev** (mid-tier: ~2× Sparkplug speed at
  compile cost ~10× lower than TurboFan; default-on in current Node/Chrome) →
  TurboFan (~1 ms/function). Consequence: *hot* JS code now reaches within
  roughly 2–3× of C on tight numeric loops; *cold/short-lived* code runs on
  baseline tiers at 5–50×. **[ACADEMIC/VENDOR, measured at V8-project level]**
- **JVM floor:** HotSpot C2 on Apple Silicon remains ~1.1–1.6× of C on steady
  numeric kernels for the *best* cases (array math), but pays GC barriers,
  headers (~12–16 B/object), and bounds checks everywhere else. **GraalVM
  Native Image** (AOT + closed-world): **90–98% RSS reduction vs JVM** and
  ms-scale startup, at some peak-throughput cost vs the JIT (classic
  AOT-vs-JIT trade); PGO-instrumented native images close most of it.
  **[ACADEMIC/VENDOR, mixed-rigor numbers; treat ±30%]**
- **Campaign-relevant decomposition of the managed tax** (what F2c must
  eliminate, in order of measured cost): (1) GC pauses + write barriers —
  dominant and workload-dependent; (2) object headers/layout indirection —
  directly anti-correlated with the campaign's layout law (every object is a
  pointer chase); (3) runtime metadata cache pressure — same mechanism as
  §1.3, scaled up; (4) JIT compilation *cycles stolen from the single
  measured core* — the reason tiering exists; AOT trades peak for silence.
- **Verdict:** the managed floor on 2025 silicon is **~1.1–1.5× of C for hot
  numeric loops, 2–10× for pointer-chasing/OO code**. "Managed" is therefore
  a *portable-implementation* tax, not a hardware law — T1/T2 portfolios built
  in managed languages should either drop to native for the kernel or budget
  the tax explicitly. **[ACADEMIC, synthesized]**

---

## 4. Thread-locals vs core-locals on P/E hybrid

### 4.1 Mechanism baseline

- **TLS access (arm64):** `mrs xN, tpidr_el0` + load — one extra instruction
  vs a global; a microbench on Cortex-A53 measured ~1.4× loop time for
  thread-local array access vs global (0.71 s vs 0.51 s / 10⁸ iterations —
  single unreviewed measurement, treat as [UNVERIFIED] magnitude). x86 `fs:`/
  `gs:`-relative is effectively free (addressing-mode base). **[MEASURED,
  microbench-grade]**
- **Per-CPU (core-local) data** is a *kernel* construct (`this_cpu` ops,
  TPIDR_EL1 / `gs`-relative, preemption-protected). For a single-threaded
  user-space workload there is nothing else on the core, so **thread-locals
  are strictly sufficient — core-locals buy nothing at user level.** The
  question that actually matters is the opposite one:

### 4.2 DISCOVERY F2-05.5 — Hybrid silicon makes "core-local" the wrong abstraction for single-thread code

**[MEASURED, vendor-independent benchmarks + campaign's own D8 confound]**

- On Intel 12th-gen+ (Thread Director) and Apple M-series (QoS classes),
  the OS may (a) place the single hot thread on an E-core or (b) migrate it
  P↔E mid-run. Measured consequences: p99 frame/loop-time outliers and
  multi-× instantaneous IPC/clk swings; thread pinning to P-cores reliably
  beats the default scheduler in latency-sensitive benchmarks; Windows 11's
  Thread Director and macOS QoS both make *mistakes the workload cannot see
  or veto*. Cache-side cost of migration: full L1/L2 refetch of the working
  set (E-core L2 is 2–4 MB and separate from P-core L2), i.e. effectively a
  context-switch-class indirect cost on every migration.
- **Why missed:** Phase 4 logged the macOS QoS confound as a *measurement
  hygiene* item (D8, EV-1 clamps it). Nobody priced it as a *runtime design
  constraint*: any single-core runtime that assumes "core identity is stable"
  (per-core buffering, per-core arenas, spin-yields) is wrong on hybrid.
- **Design consequences staged:**
  1. **Allocator arena sizing keyed to QoS class, not core count** — when the
     thread demotes to an E-core, its working set per unit time shrinks; a
     fixed-size thread cache over-commits cache under preemption and
     under-allocates under demotion. [SPECULATIVE]
  2. **Affinity-or-nothing rule:** on hybrid hosts, single-core benchmarks and
     deployments must either pin (Linux `sched_setaffinity`, Apple
     thread policy QoS-class) or accept multi-× p99 variance — never "hope."
     This should be a standing campaign methodology rule, extending D8.
     [MEASURED]
  3. For T3 legacy binaries that cannot be pinned from inside: DBT/runtime
     wrapper (the campaign already prices DBT at 5–10% overhead) can set
     affinity from outside — a free-ish 0–30% tail win on hybrid hosts.
     [SIMULATED extrapolation from the pinning benchmarks]
- **Cheap falsifier:** run the E2f probe on any hybrid machine with
  {default, P-pinned, E-pinned} × {QoS default, QoS user-initiated}; the
  variance spread directly measures the scheduler tax. One hour.
- **T-classes:** **T1/T2** (measurement discipline + deployment gains),
  **T3** (wrapper-set affinity).

---

## 5. Integration with the campaign's composition laws

- **Allocator (F2-05.1/05.2) × layout law (Phase 4 D6):** expected
  *superadditive or at least clean-multiplicative* — the allocator sets the
  initial heap layout that SIMD/scan kernels then consume; both attack the
  same "layout" bottleneck stage but at different times (setup vs steady
  state), so the saturation law's max()-rule applies *within* steady state
  only. Must be re-measured per the laws.
- **Allocator × PreFix (D4):** overlapping mechanism (both shape heap
  layout). Predict **sub-additive**: Exgen's list discipline and PreFix's
  post-link reordering both reduce the same pointer-chase misses. Flag for
  the red team (W2-R2) rather than double-counting.
- **io_uring / library OS × everything:** touches a bottleneck (system
  transitions) no measured campaign kernel currently saturates → legal
  product term, but tiny (≤1–3%) unless the workload is I/O-bound.
- **OS-tax summary for the portfolio:** add **1–2% (steady-state compute)**,
  **+1–5% (allocation-heavy segments, via Exgen-class allocator)**,
  **+3–5× on I/O segments (io_uring, non-SQPOLL)**, **+0–30% tail on hybrid
  hosts (pinning)**. This lane changes the T2 ceiling marginally (~+3–7% E2E)
  and T3's floor moderately (substrate swap is unbounded upward only for
  syscall-heavy binaries) — it does **not** move the 10× endgame; its value
  is that it removes two silent confounds (allocator policy, scheduler
  placement) that could otherwise mis-measure every other technique.

## 6. Staged NOVELTY_DB entries (do not merge from here)

- **F2-05.1** Single-thread-specialized allocator (Exgen-Malloc, IEEE CAL 2025
  / arXiv:2510.10219): 1.05× over mimalloc, 1.17× over dlmalloc, SPEC CPU2017;
  deletes the multi-core tax (per-thread heaps, sharding, deferred queues).
  T2/T3; LD_PRELOAD-able; falsifier = mimalloc-bench A/B day. [ACADEMIC]
- **F2-05.2** Allocator-metadata I-cache/dTLB pollution (NextGen-Malloc HotOS'23;
  SpeedMalloc arXiv:2508.20253): 4.5% over mimalloc from isolation; software-only
  single-core translation (header-free, page-packed metadata) proposed
  [SPECULATIVE]; PMU-counter falsifier half-day. T2. [ACADEMIC + SIMULATED]
- **F2-05.3** io_uring single-issuer (non-SQPOLL) as the single-core-compliant
  syscall-elimination config (arXiv:2512.04859, Dec 2025): 3–5× vs libaio on
  4 KiB random reads single-threaded; SQPOLL flagged non-compliant. T1/T2.
  [ACADEMIC]
- **F2-05.4** Library-OS/UKL substrate swap for T3 syscall elimination
  (Unikraft EuroSys'21; UKL arXiv:2206.00789): syscalls 2–3× faster than
  Linux; +44–50% on KV microbench. T3. [ACADEMIC]
- **F2-05.5** Hybrid-scheduler placement as a runtime constraint: pin-or-accept-
  variance rule (extends D8); QoS-keyed allocator sizing [SPECULATIVE]; DBT-
  wrapper-set affinity for T3 [SIMULATED]. T1/T2/T3. [MEASURED cores]

## 7. Top-3

1. **Exgen-Malloc (F2-05.1)** — the first post-dlmalloc allocator built *for*
   single-threaded code beats every modern allocator (1.05× over mimalloc,
   published 2025); free, LD_PRELOAD-able, interacts positively with the
   campaign's layout law, and its deferred-OS-commit design also removes the
   largest OS tax (page-fault/mmap churn). One-day falsifier.
2. **The OS tax is ~1–2%, not 10%** — syscall elimination (io_uring, unikernels)
   is a niche/segment lever, not a headline: the campaign should stop pricing
   "kernel overhead" as a T1/T2 axis and instead price *allocator-induced*
   kernel traffic + hybrid-scheduler placement as the real OS costs
   (those can reach 10–30%).
3. **Pin-or-accept-variance (F2-05.5)** — hybrid P/E silicon makes core-locals
   useless and thread-locals insufficient: single-core measurements and
   deployments must pin to a core class or report multi-× p99 variance. This
   hardens every measurement the campaign has made on M-series hardware and
   is implementable for T3 legacy binaries through the DBT wrapper.

---
## From f5a_isa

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

---
## From f6a_math

# F6a — Transforms & Low-Rank Beyond Catalogued (Phase 5, Wave 1)

Agent: W1-F6a · Division F6 (Mathematics), specialist A.
Scope assigned: spectral graph methods (Laplacian solvers — Spielman-Teng lineage,
practical status), randomized NLA (HMT: end-to-end CPU evidence), butterfly/folded
transforms, Chebyshev/FMM hybrids, tensor decomposition for kernels (CP/Tucker),
multipole/panel clustering, butterfly matrices.

Method: 9 web searches; both-direction citation chase on the strongest hits;
known 429 rate limit absorbed by waiting. Verified against phase4/NOVELTY_DB.md,
phase4/SYNTHESIS.md, phase5/AGENT_LEDGER.md (no phase5/NOVELTY_DB.md exists yet —
entries below are staged for it, not written into it).

## Catalogued exclusions (checked, not re-logged)

- FMM/hierarchical matrices generally (D6: 2–11× single-threaded, exact —
  Gumerov & Duraiswami JCP 2008). Everything below must be a *mechanism*
  the D6 entry does not cover, not another FMM data point.
- Tensor-network linear algebra (~1.3×, dropped). Sketching (generic).
- Sparse formats, asymptotics, mixed precision, ZDD enumeration, SWAR.
- Graph processing SOTA is W4-F7d's lane; indexing is W3-F7c's; Winograd/
  algebraic conv tricks are W3-F9c's. Boundary flags marked inline.

---

## Discovery summary

| # | Discovery | Label | T-lane | Headline evidence |
|---|---|---|---|---|
| N1 | CMG/LAMG: the Spielman-Teng lineage actually works in practice | [MEASURED] (in-paper, third-party benchmarked) | T1/T2 | CMG beats UMFPACK/MATLAB by orders of magnitude on Laplacian-class systems; LAMG SIAM J. Sci. Comput. 2012 head-to-head |
| N2 | NUFFT (FINUFFT) — the missing fast transform for irregular samples | [MEASURED] | T1 | FINUFFT SISC 2019: ≥2× faster than every other NUFFT single-threaded; ~10–100× vs direct DFT |
| N3 | HIF-DE/HIF-IE: near-linear *direct* solvers (not matvec) for elliptic operators | [MEASURED] | T1 | Ho & Ying CPAM 2016: linear (2D)/quasilinear (3D) complexity, beats multifrontal, growing margin with N |
| N4 | Butterfly factorization + Monarch: structured O(N log N) dense-matrix replacement | [ACADEMIC] | T1 | Li, Yang, Ying SIMUOD 2015 (CPU, O(N log N) verified); Dao et al. ICML 2020/2022 (headline numbers GPU-era) |
| N5 | Randomized truncated SVD as *end-to-end measured* production NLA | [MEASURED] | T2 | RSVDPACK SISC 2016 single-core benchmarks; scikit-learn default; Murray et al. 2023 software perspective |
| N6 | CP/Tucker decomposition of conv kernels (≠ dropped tensor-network LA) | [MEASURED] | T1 | Lebedev & Lempitsky ECCV 2016: 8.5× CPU layer speedup; Kim et al. ICLR 2016: 4× AlexNet whole-model |
| N7 | Black-box FMM (Chebyshev-kernel-independent FMM): generalizes D6's FMM class to arbitrary kernels | [ACADEMIC] | T1 | Fong & Darve JCP 2009 |
| N8 | Spectral sparsification in practice (inGRASS, VLDB lineage) | [MEASURED] | T1 | inGRASS NSF/par 2024: up to 200× runtime on incremental sparsification — ⚠ boundary flag vs W4-F7d |

---

## Novelty entries (STAGED — do not merge into NOVELTY_DB.md from this file alone)

### N1 — CMG / LAMG: the Spielman-Teng Laplacian lineage is *practically* fast

- **Mechanism.** SDD/Laplacian systems Ax=b are solved by multilevel graph
  elimination/sparsification producing a preconditioner for conjugate gradient,
  giving ~O(m) time with small constants instead of O(n^3) dense or O(n^3/3)
  sparse Cholesky/LU. The solver also returns *low-stretch spanning tree
  structure* usable as a preconditioner for broader SDD systems (Koutis,
  "Combinatorial preconditioners and multilevel solvers for problems in
  computer vision," CVIU 2011).
- **Why missed.** The campaign catalogued FMM/h-matrices (D6) and graph
  processing via GraphBLAS/CSR, but the single most famous "theory→practice
  happened anyway" story in numerical algorithms — Spielman-Teng
  (STOC'04/FoCM'07) → Koutis-Miller-Peng (FOCS'11) → CMG implementation →
  LAMG (Livne & Brandt, SIAM J. Sci. Comput. 34(4), 2012) — was never priced.
  That matters because the answer to "did near-linear Laplacian solvers ever
  get fast constants?" is *yes*: LAMG 2012 measured CMG faster on average than
  LAMG and both far ahead of UMFPACK/MATLAB backslash on Laplacian-class
  systems, with LAMG the robustness winner (CMG has occasional outliers).
  Koutis' own SDD-solver slides (FOCS'12 RandNLA workshop) state
  empirically-linear time in practice.
- **Strongest evidence.** Livne & Brandt, "Lean Algebraic Multigrid (LAMG),"
  SIAM J. Sci. Comput. 2012 (arXiv:1108.1310): head-to-head vs UMFPACK and CMG
  across graph families — LAMG robust, CMG fastest on average; both dominate
  direct solvers by large factors on large Laplacians. Koutis-Miller CVIU 2011
  applies combinatorial preconditioners to vision (Poisson-image-editing-class
  systems) with order-of-magnitude gains over direct MATLAB solving.
  Recent continuation: "Robust and Practical Solution of Laplacian Equations
  by Approximate Elimination" (arXiv:2303.00709, 2023) — the lineage is still
  being pushed in 2023–24, i.e., not dead literature.
- **Single-core compliance.** Fully. Serial algorithm, near-linear memory,
  no parallelism assumption; constants are small enough that single-threaded
  wins are the *published default* configuration of the era.
- **T-lane.** T1: any workload reducing to SDD systems (diffusion, image
  editing/graph cuts, resistor/flow networks, spectral embeddings, Gaussian
  random fields on meshes). T2: as a solver-swap inside a representative
  suite, contributes only on the subset with Laplacian structure — not a
  suite-wide multiplier. T3: no (needs source-level algorithm swap).
- **Cheap falsifier.** ≤1 day: build a Laplacian from the campaign's own
  workload (e.g., the W2 kernel's graph structure or a mesh Laplacian at
  10^6 dofs); run CMG (`cmg-py` pip package, Koutis' reference build) vs
  CHOLMOD/UMFPACK single-threaded; OMP_NUM_THREADS=1; paired A/B per EV-1.
  Kill criterion: <3× vs CHOLMOD on the actual system.

### N2 — NUFFT / FINUFFT: the fast transform the campaign never priced

- **Mechanism.** Uniform-sample FFT is catalogued implicitly under
  "asymptotics," but the transform family for *irregularly sampled* or
  *non-equispaced* data — NUFFT — replaces the O(N·M) direct Fourier sum with
  an FFT plus spreading/interpolation, O(N log N + M). FINUFFT
  (Barnett, Magland, af Klinteberg, "A parallel non-uniform fast Fourier
  transform library based on an 'exponential of semicircle' kernel," SIAM J.
  Sci. Comput. 41(5), 2019) uses an exponential-of-semicircle kernel that
  beats prior NUFFT codes while keeping the FFT core.
- **Why missed.** The compendium has FFT-class asymptotics but no entry for
  the nonuniform family, despite it being the standard tool wherever the data
  is not on a grid: MRI/spectroscopy reconstruction, radar/sonar, orbital and
  molecular simulation force tables, spherical-harmonic and fast-Legendre
  transforms (same family), audio rate conversion, kernel-density estimation
  in the frequency domain. It is a *representation switch* (uniform-grid
  embedding) exactly like the campaign's other T1 winners.
- **Strongest evidence.** FINUFFT SISC 2019 benchmark tables
  (arXiv:1808.06736): single-threaded, ≥2× faster than any other NUFFT
  implementation at matched accuracy (2–5× vs CMCL, 4–8× vs NFFT), and orders
  of magnitude over direct evaluation at large N. This is a single-core claim
  in the paper's own tables, not extrapolated from a GPU paper.
- **Single-core compliance.** Fully. The reported ≥2× over rival NUFFTs is
  explicitly single-threaded; the FFT core is cache-blocked. O(N log N) memory
  traffic, contiguous inner loops.
- **T-lane.** T1: strong on any nonuniform-frequency workload. T2: only if the
  suite contains one (flag for the workload census). T3: no.
- **Cheap falsifier.** ≤2 hours: `pip install finufft`; take the workload's
  (or a synthetic log-spaced) sampling pattern, compare FINUFFT types 1/2
  against a direct DFT at 10^7 points, 1e-9 accuracy, single thread.
  Kill criterion: <5× vs direct at the accuracy the workload tolerates.

### N3 — Hierarchical Interpolative Factorization: near-linear *direct* solvers

- **Mechanism.** HIF-DE/HIF-IE (Ho & Ying, "Hierarchical Interpolative
  Factorization for Elliptic Operators," Comm. Pure Appl. Math. 69, 2016;
  arXiv:1307.2895) composes skeletonization (interpolative/ID compression of
  separators) with multifrontal elimination: the fill-in that kills direct
  solvers is compressed at every level, yielding linear complexity in 2D and
  quasilinear in 3D. Solves the *factorized* system — one factorization, many
  right-hand sides, no Krylov iterations, no convergence risk.
- **Why missed.** D6 catalogued FMM as the "replace direct interaction" class
  (a matvec-speed technique); nobody priced the *direct-solver* sibling that
  removes both the matvec-iteration cost and the multifrontal O(N^1.5–2)
  factorization. For workloads with many RHS or ill-conditioned systems where
  CG stalls, this is strictly the better class and it was invisible.
- **Strongest evidence.** Ho & Ying CPAM 2016 numerical section: wall-clock
  and storage vs multifrontal, margins *growing* with N on 2D/3D Poisson and
  variable-coefficient operators; HIF-DE single-core timings in the paper's
  tables (the code, `HIF-DE`, is public, MIT-adjacent licensing; Ho's page
  klho.github.io hosts the PDFs).
- **Single-core compliance.** Fully. Published experiments predate the
  GPU-ification of the field; the algorithm is tree-structured serial with
  BLAS-3 leaves.
- **T-lane.** T1: PDE/diffusion-heavy segments with multiple RHS. T2: narrow.
  T3: no.
- **Cheap falsifier.** ~1 day: HIF-DE vs CHOLMOD on 2D Poisson at 10^6 dofs,
  5 RHS, single thread. Kill criterion: no win at 10^6 dofs.

### N4 — Butterfly factorization and Monarch matrices

- **Mechanism.** A matrix with the *complementary low-rank property*
  (off-diagonal blocks low-rank at every level, alternating orientations —
  characteristic of oscillatory/Fourier-integral and many learned matrices)
  factors into O(log N) block-diagonal layers: matvec cost O(N log N) with
  O(N log N)-ish parameters. Li, Yang, Ying, "Butterfly Factorization,"
  Multiscale Model. Simul. 13(2), 2015 (arXiv:1502.01379) builds it from
  sampled entries with smaller prefactors than Chebyshev-interpolated
  butterflies; multidimensional extension (Chen, Li, Ying, 2021,
  yingzhouli.com/pubs/mbf.pdf). Dao et al. ("Kaleidoscope matrices," ICML
  2020; "Monarch: Expressive Structured Matrices," ICML 2022,
  arXiv:2204.00595) show the same structure learned/substituted for dense
  weights.
- **Why missed.** Tensor-network LA was tried and dropped at ~1.3×, and that
  verdict apparently generalized to "structured matrices don't pay on CPU."
  Butterfly/monarch is a different family: its kernels are *many small
  block-diagonal GEMMs*, i.e., batched-in-one-core BLAS-3 with contiguous
  layout — precisely the shape that benefits from the campaign's
  layout-unlocks-SIMD law. The 2015 paper verifies O(N log N) application
  with CPU tables; the ML-era papers report 2× vs dense matmul and 1.7–2×
  end-to-end, but on tensor cores — so the *learned-weight substitution*
  claim is NOT yet single-core-measured.
- **Strongest evidence.** Li-Yang-Ying 2015 SIMUOD computational section
  (CPU, application complexity verified, small prefactors) — [ACADEMIC] with
  in-paper [MEASURED] tables. Monarch ICML 2022: 2× vs dense matmul, 2×
  training/1.7× fine-tuning speedups — GPU [MEASURED], CPU [SPECULATIVE].
  Stanford DAWN "Butterflies Are All You Need" (2020) demonstrated butterfly
  matvec beating dense on CPU for comparable accuracy.
- **Single-core compliance.** Matvec/factorization: yes. The headline
  ML-substitution numbers: not established on CPU — flag as open.
- **T-lane.** T1: oscillatory transforms, spectral integrals, any
  complementary-low-rank operator (incl. some attention-style maps).
  T2: no general entry. T3: no.
- **Cheap falsifier.** ≤1 day: NumPy single-thread, express a 2^20-point
  Fourier-integral-type matvec (or the workload's dense N×N transform, if
  any) as butterfly layers via block-diagonal einsum; compare vs dense GEMM
  under OMP_NUM_THREADS=1. Kill criterion: butterfly not ≥3× at 1e-6.

### N5 — Randomized truncated SVD: end-to-end CPU evidence exists and is old

- **Mechanism.** Halko-Martinsson-Tropp ("Finding Structure with Randomness,"
  SIAM Review 53(2), 2011, arXiv:0909.4061): random test matrix → subspace
  capture in a tall-skinny Q → project → small dense SVD. With 1–2 power
  iterations, cost ~O(mn k) instead of O(mn min(m,n)); the heavy steps are
  large contiguous GEMMs, which is exactly the regime where the campaign's
  measured batch/layout levers apply.
- **Why missed.** "Sketching" is catalogued as a generic entry, but the
  end-to-end single-core CPU *measurements* were never pulled: the campaign
  has no number for "randomized partial SVD vs LAPACK gesdd on a real
  covariance/problem." The claim catalogued is unmeasured; this lane's
  evidence is measured.
- **Strongest evidence.** RSVDPACK (Voronin & Martinsson, "Subroutines for
  computing partial singular value decompositions via randomized sampling on
  single core, multi core and GPU architectures," SISC 2016,
  arXiv:1502.05366): single-core timings where randomized partial SVD beats
  LAPACK's full SVD by large factors for k ≪ min(m,n) at controlled accuracy.
  Murray, Demmel, Mahoney et al., "Randomized Numerical Linear Algebra: A
  Perspective on the Field With an Eye to Software" (arXiv:2302.11474, 2023)
  consolidates software practice (RandBLAS/RandLAPACK) — the field treats the
  single-core win as settled, the campaign's DB does not. Also
  Martinsson-Tropp, Acta Numerica 2020, for the consolidated algorithm
  recipes and numerical experiments.
- **Single-core compliance.** Fully: all heavy steps are GEMM-shaped; no
  parallelism needed to win (RSVDPACK single-core columns prove it).
- **T-lane.** T2: whenever a suite kernel computes a truncated factorization
  (PCA, QR-based least squares, low-rank kernel approximations, LS problems
  at rank k≪n). Not a suite-wide multiplier. T1: yes for such workloads.
  T3: no.
- **Cheap falsifier.** ≤2 hours: sklearn `randomized_svd(n_iter=2)` vs
  `scipy.linalg.svd(full_matrices=False)` on the workload's (or a 20k×2k)
  matrix, OMP_NUM_THREADS=1, EV-1 paired protocol. Kill criterion: <2× at
  rank k = 100.

### N6 — CP/Tucker decomposition of conv kernels (distinct from the dropped tensor-network entry)

- **Mechanism.** A rank-R CP decomposition of a 4D conv weight tensor
  (out×in×kh×kw) becomes a sequence of small convs: 1×1 (channel reduce) →
  spatial R-branch → 1×1 (channel mix). Tucker-2 adds an even cheaper spatial
  core (Kim, Park, Choo et al., "Compression of Deep Convolutional Neural
  Networks for Fast and Low Power Mobile Applications," ICLR 2016: Tucker on
  spatial dims + CP on the core + fine-tuning). Rank-reduction of *weights*
  is an offline, one-time transformation; runtime is a fixed chain of small
  dense ops — batch-friendly, cache-resident.
- **Why missed.** The Phase 4 D5 negative entry "tensor-network LA (~1.3×)"
  covers tensor *trains* applied to linear-algebra operators. Kernel
  decomposition is a different mechanism on a different object (weight tensor
  rank, not operator structure), and it carries single-core CPU measurements
  an order of magnitude larger.
- **Strongest evidence.** Lebedev & Lempitsky, "Speeding-up Convolutional
  Neural Networks Using Fine-tuned CP-Decomposition," ECCV 2016
  (arXiv:1412.6553): **8.5× CPU speedup** on one layer of a 36-class character
  classification CNN (with fine-tuning to recover accuracy). Kim et al. ICLR
  2016: **4× whole-model AlexNet** speedup with 1.9% top-5 error increase.
  Both report CPU numbers.
- **Single-core compliance.** Yes — the measured speedups are CPU-based and
  the resulting op chain is standard small convs/GEMMs; no GPU required.
- **T-lane.** T1: conv-heavy workloads (graphics, vision, audio frontends).
  T2: only if the suite includes a conv kernel (census question; D5's
  "compressed execution ~2×" verdict did not test this class). T3: no
  (weights must be re-derived offline).
- **Cheap falsifier.** ~2 days: VBMF-Tucker-decompose one conv layer from a
  campaign kernel, fine-tune briefly, measure layer time single-threaded.
  Kill criterion: <2× layer speedup at acceptable accuracy.
- **⚠ Boundary flag.** W3-F9c (Winograd-class algebra on CPU workloads) must
  not double-log this: Winograd = algebraic reassociation at fixed rank;
  CP/Tucker = *rank reduction with accuracy budget*. Different mechanisms,
  composable in principle (decompose, then Winograd each small conv).

### N7 — Black-box FMM (Chebyshev-interpolated, kernel-independent) — an *extension* to the D6 FMM entry

- **Mechanism.** Fong & Darve, "The black-box fast multipole method," JCP
  2009: Chebyshev interpolation of the far field makes FMM kernel-independent
  — any smooth kernel works from kernel samples alone; an SVD compresses the
  M2L operator (the dominant cost). Complexity → O(N)/O(N log N), accuracy
  controlled by Chebyshev order.
- **Why missed / why logged as extension.** D6's FMM entry cites analytic
  expansions (Gumerov-Duraiswami). The black-box variant is what makes the
  class usable on *arbitrary* kernels without mathematics on each new kernel
  — i.e., it converts FMM from a per-problem technique into a drop-in for any
  translation-invariant interaction (incl. weird learned/empirical kernels).
  Logged as an extension of the catalogued entry, not a new class, to respect
  the dedup rule.
- **Strongest evidence.** Fong & Darve JCP 2009: near-linear scaling and
  accuracy tables on CPU; the paper's own timings are CPU-era. (GPU
  follow-ups report 30–70× vs single CPU — that ratio is cross-device, not a
  single-core claim.)
- **Single-core compliance.** Yes (CPU-era measurements; serial tree
  traversal, BLAS leaves).
- **T-lane.** T1 only, same as catalogued FMM. T2/T3: no.
- **Cheap falsifier.** Use existing bbFMM/PBBFMM3D code vs direct
  summation on the workload's actual kernel; kill criterion: no O(N)-to-O(N²)
  crossover advantage at 10^5 sources.

### N8 — Spectral sparsification in practice (⚠ BOUNDARY: overlaps W4-F7d)

- **Mechanism.** Sample edges by effective resistance (Spielman-Srivastava,
  STOC 2008 / SICOMP 2011) to get a sparse subgraph preserving all quadratic
  forms of the Laplacian; solve/iterate on the sparsifier. Practical line:
  inGRASS ("Incremental Graph Spectral Sparsification via Low-Resistance-
  Diameter Decomposition," 2024): >200× runtime speedup on incremental
  sparsification workloads; VLDB 2024 "Demystifying Graph Sparsification"
  benchmarks the family head-to-head.
- **Why it earns a slot.** This is the practical payoff of the same
  theory-tree as N1 (Spielman-Teng), applied not to solving systems but to
  *any algorithm whose cost scales with graph size while its output depends
  on spectral quantities* — flows, cuts, PageRank-class iterates.
- **Boundary flag.** W4-F7d owns "graph processing SOTA single-core."
  Recommendation: F6a contributes the spectral-sparsification mechanism; F7d
  contributes the data-structure side. Do not let C5 compose this twice.
- **Label.** [MEASURED] (VLDB 2024 benchmark tables; inGRASS runtime
  measurements).
- **Cheap falsifier.** Compare effective-resistance-sampled sparsifier (ε=0.1)
  vs full graph on a PageRank/cut workload at fixed output tolerance.

---

## Cross-cutting observations for the composition laws

1. **Interaction with D7's measured laws.** N5 and N6 are *GEMM-shaped* after
   transformation — they sit in the batch/layout-friendly regime, so the
   layout-unlocks-SIMD coefficient (1.45×) and batch decoupling (14.8× @ DRAM)
   plausibly compose multiplicatively *if* the bottleneck is bandwidth, per
   the saturation law. N1/N2/N3 are *latency/pointer-light, compute-light*
   solvers: expect them to hit the serial-chain wall instead — their
   speedups are algorithmic (complexity), which the saturation law does not
   cap, but their *constant-factor* headroom is small.
2. **The missed class-level claim.** The campaign has no measurement of ANY
   "complexity-reduction" technique (solver-swap, transform-swap) against its
   own workloads — the F6 verdicts so far (tensor networks 1.3×, cache-
   oblivious mixed) tested constant-factor techniques. N1/N2/N3 are a
   different species: they change the exponent. A T2 suite with one
   Laplacian-structured or nonuniform-transform kernel would flip one suite
   segment from ~1× to ~10×+.
3. **T3 note.** None of these apply to legacy binaries without source —
   consistent with Phase 4's T3 ceiling; the T3 portfolio should NOT book any
   F6a credit.

## Dropped / unverifiable threads (per rules)

- **Monarch/butterfly learned-weight substitution on CPU** — headline numbers
  are tensor-core-era; kept in N4 only as [SPECULATIVE] with a falsifier.
- **"Folded transforms"** as a named separate family — literature resolves
  into butterfly/monarch block structures; folded FFT variants add no
  independent single-core evidence. No entry.
- **Krylov recycling / deflation** — real literature but evidence for
  single-core end-to-end wins vs strong baselines was not findable in this
  sweep; dropped rather than half-claimed.
- **Fast multipole *panel clustering* as a separate mechanism (Rokhlin 1985
  lineage)** — subsumed by D6 FMM + N3 skeletonization; no independent
  entry.
- **RandNLA "sketch-and-solve" for least squares beyond RSVD** —
  approximation-heavy, accuracy-risky, and Murray et al. 2023 themselves
  demote it relative to sketch-then-factorize; folded into N5.

## Top-3 for the synthesizer

1. **N1 — CMG/LAMG Laplacian solvers (practical Spielman-Teng):** the flagship
   near-linear theory actually shipped with good constants, beats direct
   solvers by orders of magnitude, is single-core-native, and costs ~1 day to
   falsify against a real workload Laplacian.
2. **N2 — NUFFT/FINUFFT:** a whole fast-transform family absent from the
   compendium; single-core-measured ≥2× over the best rival NUFFT and
   orders-of-magnitude over direct evaluation; drop-in via pip.
3. **N6 — CP/Tucker conv-kernel decomposition:** 8.5× CPU layer speedup / 4×
   whole-model [MEASURED], mechanism distinct from the dropped tensor-network
   entry, composes with Winograd and layout/SIMD laws.

---
## From f7a_datastructures

# F7a — Data Structures: Discoveries Missed by All Prior Phases

Specialist W1-F7a · Phase 5 · date: 2026 session
Input basis: `phase4/SYNTHESIS.md`, `phase4/NOVELTY_DB.md` (phase5/NOVELTY_DB.md does
not exist yet — staged entries below are for its first build), plus the compendium.

## 0. Deconfliction — what is already catalogued (NOT re-logged)

Checked before claiming anything:

- **Succinct class generically**: Jacobson rank/select, FM-index/BWT, r-index,
  QuadRank, 25–45% saving bit-vector layouts, PFP-FM (phase2 `lane6_algorithms.md`
  §4). The *class* is catalogued; the **2024–26 measurement wave is not** (see D3).
- **Vectorized hash joins**: Polychroniou et al. SIGMOD'15 / PVLDB'23 analysis,
  AMAC/DuckDB probing (phase3 `lane_algorithm_discovery.md` §7/appendix).
  The **metadata-first SIMD hash-table design class** (Swiss/F14/Iceberg) is not.
- **Learned lookup**: killed as standalone class (phase3 rebuttal). Qd-tree below
  is a *layout* technique, argued separately (D8).
- **Post-link heap layout / Chilimbi lineage**: PreFix/HALO/MaPHeA (phase4 D4).
  What phase4 logged is the *automation pipeline*; the **pointer-structure theory
  completion and pointer-free tree variants are not logged** (D6, D9).
- **Zone maps, learned-index rebuttal, layout-unlocks-SIMD, ρ-cycle trap** (D7
  measured laws): used below as constraints, never re-claimed.
- **Fractional cascading / cache-oblivious**: dropped with negative verdicts in
  phase4 D5. D6 below adds the *missing measured completion* of that verdict.

Method: 8 successful web searches (2 rate-limited and re-run), primary sources
chased (arXiv HTML/PDF, TUM/VMware/Dagstuhl PDFs), citations checked both
directions where the tooling allowed. Unverifiable threads dropped (none major;
Sierra Trees could not be re-verified via search — flagged inline).

---

## T1/T2/T3 map (summary)

| Discovery | T1 (specific workload) | T2 (suite) | T3 (legacy binary) |
|---|---|---|---|
| D1 SIMD hash-table design class | yes | yes | no (source needed) |
| D2 Iceberg probing primitive | yes | yes | no |
| D3 Modern rank/select wave | yes | partial | no |
| D4 Elias-Fano decoding as scan primitive | yes | yes | no |
| D5 ART practical wins | yes | partial | no |
| D6 Maple-tree struct-of-ranges | yes | partial | no |
| D7 FAST-class bit-packed B-trees | yes | partial | no |
| D8 Adaptive per-node B-tree re-layout ("B-Trees Are Back") | yes | yes | no |
| D9 Qd-tree learned data layout | yes | partial | no |
| D10 Chilimbi theory completion (Yotov 2007; CSB+-tree) | constraint | constraint | constraint |

T3 verdict (honest): **representation changes need source**. The only T3-angle is
indirect — these structures define the *upper bound* a DBT-as-optimizer or heap
re-layout can approach (phase4 D4), and IcebergHT's space claims (17% vs 2–3×)
matter when T3 memory footprints decide cache residency. No new T3 lever found.

---

## D1. The metadata-first SIMD hash-table design class (Swiss/F14) has a 2025 measured-theory anchor the campaign never priced

**Mechanism.** Store one byte of metadata per slot (1-bit occupancy + 7-bit H1
fingerprint; H2 folded into probe position) in a contiguous, SIMD-probeable
control array. A probe = one SIMD compare of 14–16 fingerprints → find/empty
mask in a few cycles, no branches on the value path. Collision handling becomes
almost irrelevant: the win is *layout* (metadata contiguous → SIMD legal),
which is exactly the campaign's measured D7 law re-discovered by the hash-table
world independently.

**Strongest evidence.**
- Nicaud & Rotondo, "Fine-Grained Analysis of SIMD-Based Hash Table
  Implementations," arXiv:2610.02385 (2025): first formal treatment; headline
  finding: modern hash-table performance is **dominated by cache locality, not
  collision counts**; experimentally quadratic probing ≈ random probing;
  builds on Kuszmaul & Xi's proof that quadratic probing is constant-time at
  small constant load factors. [ACADEMIC + MEASURED microbenchmarks]
- Production learnings (Google Abseil SwissTable; Meta F14/VF14, Bronson &
  Shi 2017 talk): ~2× lookups vs classic chained/branchy tables, F14 ≈ 60%
  the memory of `std::unordered_map`; Rust, Go, Swift all converged on the
  same design — a rare all-vendor consensus. [MEASURED, production]
- The fine-grained analysis quantifies *why the campaign's ρ-cycle trap would
  distort old hash-table benchmarks*: probe sequences self-cache, so literature
  comparisons of "probe counts" overstate differences; metadata-first designs
  win because they reduce *cache-line touches*, not hops. Ties directly into
  the campaign's retro-audit mandate. [ACADEMIC]

**Why missed.** Phase 3 catalogued *vectorized joins* (SIMD on the value path)
and AMAC (batched dependent loads) but treated the hash table itself as
solved. Nobody logged that the table's *control plane layout* is the SIMD
enabler — it is the same mechanism as layout-unlocks-SIMD (D7) hiding inside
an ABEL (Abstract: Abseil, Folly, Rust, Go, Swift) engineering consensus.

**Single-core compliance.** Trivially yes; it is a single-thread lookup
primitive. Note per the saturation law: composes with batch decoupling only as
max() if both target the miss-latency bottleneck; composes multiplicatively
with the *value-path* batched dependent loads (disjoint: control plane vs
value plane).

**Cheap falsifier (1 day).** In the phase-3 E2f hash-join probe, swap the
chained table for a 16-wide metadata-first Swiss-style table: predicted ≥1.5×
probe-side alone [SIMULATED prediction]; if <1.05× on a pre-shuffled
in-cache working set, the class is only a memory-bound lever and the
interaction coefficient with layout should be recorded as ~1.

---

## D2. Iceberg hashing: the stable-fingerprint probe — 50%–3× insert, 20%–2× lookup, 17% space

**Mechanism.** Iceberg (Bender, Berry, Johnson, Kuszmaul, Patro et al., SEA
2022 / ACM JEA 2023, arXiv:2109.04548) uses a *stabilizing* hash (two-choice
→ settle) so each key's bucket is deterministic, then a bucket of ≤4 slots
with a SIMD-wide fingerprint bitmask. Probing is branchless, associativity is
low, and the fingerprint bitmask means one cache line answers "is it here"
for 4+ keys. IcebergHT (Pandey et al., SIGMOD 2023; VMware Research) measured
insertions 50%–3× faster and queries 20%–2× faster than Dash and CLHT at 17%
space overhead (vs 2–3× for alternatives).

**Strongest evidence.** Iceberg arXiv:2109.04548 (theory + microbench);
IcebergHT SIGMOD 2023 (full evaluation, open source). [MEASURED]

**Why missed.** The paper family is framed as *concurrent/PMEM* (crash
safety, linear scaling) — the campaign's single-core filter skimmed past it.
The probe primitive and the 4-lane fingerprint check are single-thread wins.

**Single-core compliance.** Yes. Per D1's caveat: same bottleneck class as
Swiss probing → portfolio math is max(), not sum, against D1.

**Cheap falsifier (1–2 days).** Load-factor sweep 0.5→0.9, single thread,
single-cycle-permutation keys (ρ-trap-safe), Iceberg-style 4-wide bucket vs
Swiss 16-wide metadata: establishes where the crossover is (predicted: Swiss
wins in-cache, Iceberg wins at low associativity under adversarial keys).
[MEASURED falsifier, designed]

---

## D3. The 2024–26 rank/select measurement wave: rank became effectively free, and nobody logged it

**Mechanism.** Modern rank/select bit-vectors replace the 1998–2012 design
points (RRR, sparse blocks) with SIMD-reconstructed cumulative counts and
permuted-block layouts.

**Strongest evidence.**
- Laws, "SPIDER: Improved Succinct Rank and Select Performance," SEA 2024
  (LIPIcs vol. 301): SIMD-aided layouts, measured wins over Poppy/CSDS-RRR
  baselines. [ACADEMIC, MEASURED]
- "Theory Meets Practice for Bit Vectors Supporting Rank and Select,"
  arXiv:2509.17819 (2025): **Pasta Flat — fastest non-constant-time
  rank/select, 3.5% space overhead**, consistent wins over Poppy. [MEASURED]
- ESA 2026 line ("Practical Bit Vectors Supporting Constant Time Rank and
  Select in Optimal Space"): up to **8× over previous best implementations**
  on hard inputs at **0.78% overhead**, worst-case constant time. [MEASURED]
  (Secondhand via search synthesis; treat exact factor as needing
  re-verification against the LIPIcs paper.)

**Why missed.** Phase 2 catalogued the *class* with 1989–2024 citations
(Jacobson → QuadRank) and correctly identified the locality mechanism, but
the entry predates the 2025–26 wave. The campaign's bitmap-scan, zone-map,
wavelet, and bloom-filter legs all silently use stale design points.

**Single-core compliance.** Yes — pure single-thread decode economics. The
8×/0.78% numbers *are* the locality story: smaller footprint → resident →
compute-bound, exactly the phase-2 argument, now with sharper implementations.

**Cheap falsifier (hours).** Swap `poppy`/`sdsl` rank-select for Pasta Flat
inside the D7 zone-map or bitmap-kernel probe; expected ≥2× on the rank-heavy
segment, 0 semantic change (bit-identical outputs).

---

## D4. Elias-Fano practical completion: the monotone-ID decoder is a scan primitive, not a compression footnote

**Mechanism.** Plain Elias-Fano is a baseline; the practical wins come from
(1) *partitioning* — PEF (Pibiri & Venturini, TOIS 2017) clusters chunks with
per-block parameters, ~2× better compression at equal speed; (2) *slicing* —
"On Slicing Sorted Integer Sequences" (arXiv:1907.01032); (3) *SIMD decode* —
the S4-BP128-D4 class (Lemire/Boytsov lineage) reaches ~0.7 cycles per
decoded integer; (4) *recursive prefix coding* (Pibiri & Trani, SIGIR 2024)
beats EF on clustered sequences in both space and speed; (5) SIMD set
intersection through recursive universe partitioning (Pibiri, DCC 2021).

**Strongest evidence.** PEF TOIS 2017 + DCC 2021 + SIGIR 2024 primary PDFs
(jermp.github.io). [MEASURED, academic implementations]

**Why missed.** Two compounding reasons: (a) phase 4 D6 *dropped* FM-index
joins with "baseline-embedded" — correct for BWT joins, but it silently took
the whole compressed-sorted-sequence family with it; (b) D7's measured "batch
× compression = 1.007 neutral" was measured for *block-decode-then-use* (BDI
class), not for *query-on-compressed* decoders where the decode IS the scan.
The distinction — decompress-in-loop vs search-in-compressed — was never
stated anywhere in the repo.

**Single-core compliance.** Yes. Composition warning per saturation law: on
the same miss-latency bottleneck as batch decoupling, use max().

**Cheap falsifier (1–2 days).** W2 join key-referenced-ID set: Roaring
bitmap vs SIMD-EF/PEF intersection, sorted random inputs 10⁷–10⁹. Predicted:
EF-class wins on dense monotone ranges, Roaring wins on sparse — the
crossover point is the actual discovery. [MEASURED falsifier, designed]

---

## D5. ART/PATRICIA: the point-lookup baseline the algorithm lanes forgot

**Mechanism.** Adaptive Radix Tree (Leis, Kemper, Neumann, ICDE 2013):
node-span adaptivity (4/16/48/256), path compression; ~8.1 bytes/key
measured, point lookups beat B-trees in main memory. Lineage: PATRICIA
(Morrison, JACM 1968), HP (pre-2010 ✓).

**Strongest evidence.** ART paper (TUM, db.in.tum.de/~leis/papers/ART.pdf)
[MEASURED]; production adoption in DuckDB (primary-key/unique indexes) and
Tableau Hyper. [MEASURED, production]

**Why missed.** Phase 3's algorithm lane framed index work as
"learned-vs-B-tree" (and killed the learned side); ART was never entered as
the *third* baseline. It matters for the campaign because ART's fixed-shape
leaf/node arrays are SIMD-searchable (node-internal vectorized search exists
in Hyper lineage), i.e. it is another instance of D7's layout law, and
because it pairs with Iceberg/Swiss: hash for existence, ART for ordered
range predicates — a split the suite has never measured.

**Single-core compliance.** Yes.

**Cheap falsifier (1 day).** W2 key-value workload: sorted-vector + Swiss
(probe-only) vs ART (ordered) vs B-tree; measure the ordered-range segment
ART wins. If <1.2× over a tuned B-tree on the suite's ranges, demote D5 to
T1-only. [MEASURED falsifier, designed]

---

## D6. Maple Tree: "struct-of-ranges" proven in production, invisible in the literature

**Mechanism.** Linux kernel Maple Tree (Liam Howlett, Oracle; merged 6.1,
2022; design essays "The Maple Tree: Storing Ranges and Dumping the Tree,"
Oracle blogs) replaced the rbtree + per-VMA cached-node lookup with a
B-tree-like structure whose nodes store **pivot ranges, not object pointers**,
with a dense 16-slot node layout and a separate pivot array — a "struct of
ranges" in the assignment's sense. Lookups read one cache line of pivots;
memory for VMAs dropped ~20% with faster lookups. [MEASURED, production
kernel]

**Why missed.** No paper — kernel engineering only, plus the search term
"struct of ranges" maps to interval trees in the literature, burying it. The
generalizable mechanism — *represent any sparse-ID/dynamic-interval map as a
range-node B-tree with SIMD pivot search, no pointer indirection per element*
— is a portability claim the campaign can falsify in userspace.

**Single-core compliance.** Yes (upstream numbers are single-CPU-context
lookup paths).

**Cheap falsifier (2–3 days).** Userspace reimplementation of the rbtree+
cache pattern vs range-node layout on 10⁵–10⁷ dynamic intervals (memory-map
analog of VMA churn): predicted ≥1.5× on lookup-heavy, ≥1.3× on churn. If the
win vanishes without the kernel's RCU batching, the discovery shrinks to
"batched amortization," which the campaign already owns (incremental class).
[MEASURED falsifier, designed]

---

## D7. FAST-class bit-packed B-trees: the 6× lookup result never entered the DB

**Mechanism.** FAST (Kim, Chhugani, Satish et al., ICDE 2010) and FAST+
(PVLDB 2013): bit-pack keys and child references into fixed cache-line
geometry, group-compare with SIMD, prefix packing across levels. Measured up
to ~6× lookup over uncompressed in-memory index search for large keys; 5–6×
consistent across 1M–64M records. Complementary pre-2010 lineage: CSB+-tree
(Rao & Ross, SIGMOD 1999/2000) — eliminate child pointers, binary-search the
node array, ~1.5–2× on in-memory tree lookups.

**Strongest evidence.** ICDE 2010 + PVLDB 2013 papers (Semantic Scholar
records confirmed). [MEASURED]

**Why missed.** Pre-2010-flagged literature (✓) that simply never got an
entry; the compendium's B-tree row stops at "B-tree vs linear scan."

**Single-core compliance.** Yes. Same caveat as D1/D2: competes on the same
miss-latency bottleneck as learned-lookup class → max() in portfolio math;
the phase-3 learned-index rebuttal ("optimized B-trees close the gap") gains
teeth here — the optimized B-tree IS FAST-class.

**Cheap falsifier (1–2 days).** Bit-pack the E2f B-tree probe's keys to
cache-line geometry with SIMD group-compare: predicted ≥2× on out-of-cache
working sets, ~1.1× in-cache. [MEASURED falsifier, designed]

---

## D8. "B-Trees Are Back" (SIGMOD 2025): the first honest adaptive re-layout structure, and it names six composable node layouts

**Mechanism.** Müller, Umarov, Leis (TUM), SIGMOD 2025: per-leaf **runtime
layout selection** from six known node-layout optimizations (dense-slot/
PDX-style variants among them), maintaining pageability (buffer-pool safe).
Closes the measured gap between pageable B-trees and pure in-memory
structures. This is the assignment's "adaptive re-layout structure" as a
shipped, measured artifact.

**Strongest evidence.** SIGMOD 2025 paper (dl.acm.org/10.1145/3709664;
cs.cit.tum.de PDF): adaptive layout selection recovers most of the gap vs
in-memory structures across mixed workloads. [MEASURED]

**Why missed.** Post-catalog date (2025) and it sits between the campaign's
"algorithm substitution" and "layout" categories — same blind-spot shape as
PreFix in phase 4 D4.

**Single-core compliance.** Yes.

**Cheap falsifier (2 days).** Port the dense-leaf layout to the E2f B-tree
probe; predicted ≥1.5× on the point/range mix, with the adaptive-selector
overhead measured separately. [MEASURED falsifier, designed]

---

## D9. Qd-tree: learned *data layout* is not the killed learned-index class

**Mechanism.** Qd-tree (Yang et al., SIGMOD 2020, Berkeley/Microsoft):
a learned decision tree *partitions data into zones* (a zone-map composer),
not a lookup predictor. No correctness risk, no baseline-embedding problem.
Measured >10× physical speedup on the claimed regime (analytics over S3-like
stored data); most of the gain within the first 10 minutes of adaptation.
[MEASURED, vendor/academic]

**Why missed.** The phase-3 learned-index rebuttal killed RMI-class *lookup
prediction*; Qd-tree's partitioner composes with the already-catalogued zone
maps (phase4 D6) and with succinct/index-free scans. It is the missing
"which zone map" optimizer, and its >10× number is the only one in this
report that exceeds the campaign's T1 bar *on its own claimed regime* — with
the usual caveat that the regime is selective-scan-heavy.

**Single-core compliance.** Yes (layout is per-zone; evaluation was
single-node). Composition: with batch decoupling, additive on distinct
bottlenecks only — zones reduce *work*, batching hides *latency*: passes the
saturation test by construction.

**Cheap falsifier (2 days).** Build a 2-level Qd-tree partitioner over the
W2 scan workload and compose with zone maps: if zone maps already capture
>80% of the benefit (both prune), log it as a duplicate and close the thread.
[MEASURED falsifier, designed]

---

## D10. The Chilimbi lineage is *theory-complete*, and the completion says something the campaign must not forget

**Mechanism.** Two closing results the repo lacks:
1. **Yotov et al., SPAA 2007** ("An Experimental Comparison of Cache-Oblivious
   and Cache-Conscious Programs"): even tuned cache-oblivious programs lose to
   cache-conscious ones across platforms (matmul, transpose, FFT) — the
   phase-4 D5 "cache-oblivious: mixed, dropped" verdict now has a measured
   precedent to cite instead of standing as folklore. [MEASURED]
2. Chilimbi & Hill PLDI 1999's core claim — **layout beats prefetching on
   pointer structures** — is the single-core ancestor of D7's layout-unlocks-
   SIMD law. The phase-4 D4 entry credits the lineage for *heap automation*;
   the missing half is that the theory predicts the failure mode of every
   pointer-based structure in D1–D9: any structure whose nodes chase
   pointers after a miss cannot be fixed by prefetching, only by co-location.
   [ACADEMIC]

**Why this matters now.** It is the ranking rule for this report's entries:
prefer D3/D4 (few cache lines per operation) over D5/D6 (per-node chasing)
when both apply; and it warns that ρ-cycle-trapped historical measurements
of pointer structures (D5/D6 lineage) are likely optimistic — the retro-audit
(phase 4 §1.3) should include Leis' ART and Maple-tree timing methodology.

**Cheap falsifier.** None needed — citation-completion entry, no new claim.
[ACADEMIC]

---

## Staged novelty-DB entries (for first phase5/NOVELTY_DB.md build; NOT edited into it by this agent)

```
### F7a (data structures — beyond catalogued)
- Metadata-first SIMD hash tables (Swiss/F14 class): cache-locality-dominated, collision theory
  retired; Nicaud & Rotondo arXiv:2610.02385 (2025); all-vendor consensus (Abseil/Rust/Go/Swift/Folly).
  ~2x lookups [MEASURED]; same bottleneck as batch decoupling -> max() rule.
- Iceberg hashing / IcebergHT: stabilizing hash + 4-lane fingerprint buckets; 50%-3x insert,
  20%-2x lookup, 17% space (Bender SEA'22/JEA'23; Pandey SIGMOD'23) [MEASURED]; misfiled as PMEM-only.
- Modern rank/select wave: SPIDER (SEA'24), Pasta Flat 3.5% overhead fastest, ESA'26 8x at 0.78%,
  constant time [MEASURED] — phase2 lane6's class entry predates this wave.
- Elias-Fano practical completion: PEF (TOIS'17), sliced EF (arXiv:1907.01032), SIMD decode ~0.7
  cycles/int (S4-BP128 class), recursive prefix coding (SIGIR'24), DCC'21 SIMD intersection
  [MEASURED]; search-on-compressed vs decompress-in-loop distinction now explicit (saturation-law
  carve-out).
- ART as the missing third baseline (Leis ICDE'13, 8.1 bytes/key; DuckDB/Hyper production)
  [MEASURED]; pairs Swiss (existence) + ART (order); SIMD node search = layout-law instance.
- Maple Tree struct-of-ranges (Linux 6.1, Howlett/Oracle): range-nodes not pointers, one-line
  pivot reads, ~20% less VMA memory [MEASURED, production]; no paper; userspace falsifier designed.
- FAST-class bit-packed B-trees (Kim ICDE'10, FAST+ PVLDB'13; CSB+-tree SIGMOD'99/2000): up to 6x
  lookup, bit-packing + SIMD group-compare [MEASURED]; pre-2010 gap never logged.
- "B-Trees Are Back" (Müller/Umarov/Leis SIGMOD'25): per-leaf adaptive layout selection from six
  node layouts, closes gap to in-memory structures, pageable [MEASURED].
- Qd-tree learned data layout (SIGMOD'20): learned zone partitioning, NOT the killed learned-lookup
  class; >10x on its regime [MEASURED]; duplicate-check against zone maps required.
- Chilimbi theory completion: Yotov SPAA'07 (cache-conscious > cache-oblivious, measured) + layout-
  beats-prefetch as ranking rule for pointer structures; retro-audit should cover ART/Maple timing
  methodology [ACADEMIC].
```

## Verification notes / honesty ledger

- All venue/year/author strings taken from primary pages or publisher records
  surfaced by search; the ESA 2026 8× figure is secondhand synthesis and is
  flagged for direct re-check of the LIPIcs paper.
- Sierra Trees (SIGMOD 2020) exists in my prior knowledge as an adaptive
  B-tree layout paper but could **not** be re-verified by search this session
  → dropped from staged entries per the drop-unverifiable rule.
- IcebergHT is SIGMOD 2023, not 2024 (search initially suggested 2024;
  corrected against VMware Research page).
- No source-code experiments were run (report-only phase); all falsifiers are
  designed, not executed.

---
## From f8a_compilers

# Phase 5 — F8 Compilers, Specialist A: Synthesis & Algorithm Substitution

Worker: W1-F8a | Date: 2026-12-27 | Searches: 13 (rate-limit pause mid-sweep)
Inputs read: `phase4/SYNTHESIS.md`, `phase4/NOVELTY_DB.md` (phase5/NOVELTY_DB.md did not
exist at start — entries staged here, §5). Overlap check: grepped
`optimization_techniques/technique_compendium.md`, `compiler.md`, `software.md` — the only
superoptimization line is SW9 ("Souper/STOKE, 5–30% fragments, ACADEMIC"); nothing on
ODeSSy, Hydra, Minotaur, UJOpt, SCRIBE, verified-opt, or eqsat-runtime. No duplicates logged.

**Mission framing:** the Phase 4 verdict was "the BatchedDependentLoad pass is the
highest-leverage compiler contribution; everything in it exists in literature, nobody
composed them." This sweep answers: has *anyone* composed them since — and what else
in the synthesis/algorithm-substitution space did all prior phases miss?

---

## T1/T2/T3 key at a glance

| Thread | Tier | Verdict |
|---|---|---|
| ODeSSy super-analysis (online SMT-proven check removal + guard synthesis) | T2 primary, T3 source-only | **NEW — strongest find** |
| UJOpt: automatic unroll-and-jam for non-vectorizable dependent loops | T2 primary | **NEW — direct successor to the E2f manual transform** |
| Proof-guided optimization (Lean-verified machine code) | T2/T3 | NEW |
| Semantic binary patching via decompile→recompile (SCRIBE) | T3 primary | NEW |
| Souper lineage: Hydra, Minotaur, Iago, SuperCoder | T2 fragments | NEW (mostly incremental; Minotaur ties to D7 law) |
| Equality saturation post-Tensat, 2023–26 runtime | T1/T2 conditional | NEW (question answered; modest) |
| Data-structure auto-selection (profile-guided replacement) | T2/T3 | THIN — logged as negative-leaning |

---

## 1. ODeSSy / "super-analysis" — the missing middle between -O3 and superoptimization [MEASURED]

**What:** Amirali E1380 (first author, GitHub `AmiraliE1380/ODeSSy`), *"Super-Analysis for
Aggressive yet Scalable Compiler Optimization"*, arXiv:2611.17737, Nov 2026. An **online LLVM
pass** that sits between conventional optimization and Souper/STOKE-class
superoptimization: instead of *synthesizing* replacement code, it uses **on-demand SMT
proofs at bounded latency** to (a) prove sanitizer traps and native safety checks
redundant given the program's own guards/contracts/invariants and delete them, and
(b) **guard synthesis** — synthesize cheap invariant checks so a *check-free fast loop
can be cloned* for inputs satisfying the guard (loop versioning by proof, not by profile).

**Numbers (author-reported, not yet campaign-verified):** 3.78× on a Julia GEMM,
4.01× on a Julia LZ77 compressor, 1.44× on a Swift Base64 encoder vs the compiler
baseline; removes more safety checks than Souper in substantially less time —
Souper's fatal compile-time cost is what killed its placement in SW9 (5–30%, ACADEMIC).

**Why missed:** every prior phase catalogued superoptimization as *compile-time,
fragment-scoped, 5–30%* (SW9) and never revisited it; the novelty DB has the
BatchedDependentLoad pass but nothing on **safety-check elimination as a single-core
speedup class**. For pointer-chasing/branchy kernels, bounds/sanitizer/null checks
are exactly the serial-chain overhead the residual wall analysis says is left — this
is a *new serial-chain lever in software*, the same family as the three Phase 4 levers.

**Single-core compliance:** perfect — pure scalar ILP and branch elimination on one
core, no parallelism claimed.

**Cheap falsifier (~1 day):** run the ODeSSy pass on the campaign's W2 hash-join and
e2f probe kernels; measure sink-verified A/B per the EV-1 harness. Prediction: ≥1.2×
on the branchy segments; a null result on our kernels bounds the class honestly.

**Composition note (D7 interaction):** check removal is a *branch/serial* lever, so
it composes multiplicatively with the batch (latency) lever — but it may *raise*
the value of the BatchedDependentLoad pass by unguarding the loads it wants to
reorder. Re-measure after each composition step per the saturation law.

## 2. UJOpt — the automatic successor to the manual E2f transform [MEASURED]

**What:** Thazhuthaveetil & Govindarajan (IISc HPCRL), *"UJOpt: Heuristic Approach for
Applying Unroll-and-Jam Optimization and Loop Order Selection"*, ICS'25 (39th ACM
ICS, DOI 10.1145/3721145.3725778). Automatically decides **when and how to apply
unroll-and-jam + loop-order selection**, specifically targeting innermost loops
that *cannot be vectorized due to dependencies* — i.e., pointer chasing and
dependent-load loops. Evaluated on five such benchmarks; outperforms competing
methods on all five (exact ratios behind the ACM paywall; the public PDF is at
hpcrl.github.io/ICS2025-webpage/program/Proceedings_ICS25/ics25-38.pdf).

**Why missed:** Phase 4's D4 entry cites Pai MICRO'99 unroll-and-jam as a
*component* of the never-built BatchedDependentLoad pass and concludes "nobody
ever composed them." UJOpt **is** a 2025 automatic composition for the
unroll-and-jam half — it changes the "nobody ever" premise and de-risks the
pass: a 2025 peer-reviewed heuristic already fires the transform on the exact
loop shape the campaign's 4.11–4.8× measured transform targets. The BatchedDependentLoad
pass is still open (UJOpt does not batch *dependent indirect loads across
iterations* the way E2f does — it jams unrelated iterations for MLP), but the
"falsifier" is now mostly done by someone else.

**Single-core compliance:** yes — MLP for one core, no threads.

**Cheap falsifier (~1 day):** build UJOpt's heuristic (paper gives the
conditions) into the e2f probe and compare against the manual transform's
4.11×; the delta prices what remains un-automated.

**Adjacent find (one notch weaker):** `llvm-indirect-prefetch` (Saif Raza J.,
GitHub, pass under development) inserts prefetches for indirect accesses
(`table[indices[i]]`) in innermost loops. Per the D7 saturation law
(batch×prefetch ≤1.0×), this is the *cheaper but weaker sibling* of the
batched-load pass — it hides latency without delivering the full MLP window.
Log as: the prefetch flavor of the same target already exists as a tool; use it
as the baseline the batched pass must beat, and as a free partial falsifier.

## 3. Proof-guided optimization: Lean-verified machine-code rewriting [MEASURED]

**What — three independent 2025–26 proof-guided lines:**
- **verified-opt** (ANRGUSC, GitHub `ANRGUSC/verified-opt`): searches for faster
  RV32IM machine code, retaining **only candidates whose exact assembled bytes
  are proven correct in Lean 4** (machine-checked refinement proofs). ACADemIC.
- **Tacit Research** (2026, blog/engineering practice, AI-agent-driven): proof-guided
  rewrites of compiler-optimized machine code, Lean proves assembled-binary
  equivalence; **avg 1.33× across tested programs, including beating hand-written
  cryptographic code** [MEASURED, self-reported, no peer review — treat as signal
  not evidence].
- **kim-em blog, 2026-12-22, "Optimizing C libraries using Lean"**: proved
  specifications + aggressive AI optimization produced a Lean-based DEFLATE
  library **faster than the Rust reference** [ACADEMIC, anecdote-grade].
- Supporting (compile-time, not runtime): Fiat Cryptography's verified
  rewriting engine (arXiv:2205.00862 / J. Automated Reasoning 2024) — 10–1000×
  proof-pipeline speedups; relevant only as proof that verified-rewrite
  engineering at scale is tractable.

**Why missed:** the novelty DB has dual-ISA translation, proof-carrying ideas
implicitly in CompCert-class work, but never *proof-guided optimization as a
speedup search filter* — i.e., use the proof checker as the *correctness
oracle that lets search be aggressive* (the STOKE idea, minus STOKE's
test-suite trust, plus deployability). This matters for the campaign because
it is the safety mechanism that would let an auto-batching pass reorder
*possibly-aliasing* dependent loads: the pass emits, Lean/proof layer disposes.

**Single-core compliance:** yes; targets scalar machine code on one core.

**Cheap falsifier (~1 day):** hand-proof one BatchedDependentLoad-transformed
kernel in Lean/Coq at the LLVM-IR level (memory-model axiomatization of the
E2f probe's address-independence invariant); if the proof is ≥100 lines and
mechanizes in a day, the "proof-guided batching" pipeline is real engineering,
not vapor.

## 4. Semantic binary patching: SCRIBE closes the T3 bridge [ACADEMIC → falsifiable]

**What:** *"SCRIBE: Practical Static Binary Patching via Binary-Aware
Recompilation of Decompiled Code"*, arXiv:2605.02121 (2026). Lifts a stripped
binary to decompiled code, repairs the decompiler's semantic gaps using
data from the original binary, **recompiles at full optimization, and patches
the result back** — practical enough for real binaries. Companion infrastructure:
incremental CFG patching (ASPLOS'21, Meng et al.) keeps rewrite overhead tractable.

**Why missed:** the T3 story (Phase 4 §D4) has BOLT/PreFix (layout-level) and
Dynamo-class DBT-as-optimizer (interpreter-level, 10–25%), but the *middle*
— semantic recompilation that lets you apply **source-level passes** (O3 +
batched dependent loads + ODeSSy) to a legacy binary — was absent. SCRIBE +
PreFix is a pipeline where every stage is now open/published. This directly
attacks the T3 ceiling that Phase 4 revised to ~3.5–4.5×: the compiler
portfolio (currently T2-only) becomes partially available to T3.

**Single-core compliance:** yes; it is an enabling stage, not a speedup itself.

**Cheap falsifier (~2 days):** take the campaign's reference binary, run
SCRIBE-class decompile→recompile with `-O3` and the manual E2f batching on the
hottest kernel, A/B on the same machine. Success criterion: sink-identical
output and ≥1.3× on the targeted kernel. Risk (honest): decompiler semantic
repair on our binaries may fail; that failure itself calibrates the T3 gap.

## 5. Souper lineage 2024–26: Hydra, Minotaur, Iago, SuperCoder [MEASURED, mostly incremental]

- **Hydra** (Regehr group, OOPSLA'24, `users.cs.utah.edu/~regehr/generalization-oopsla24.pdf`):
  generalizes Souper-discovered peephole optimizations via program synthesis;
  generalized rules fire far more often than the raw mined ones. *Fleet effect*:
  one expensive offline synthesis run amortizes across all programs — the
  first credible deployment story for Souper-class tech.
- **Minotaur** (Regehr group, OOPSLA'24, `minotaur-oopsla24.pdf`): **SIMD-targeted
  synthesizing superoptimizer** for LLVM; up to **1.64× on libYUV** [MEASURED,
  author-reported]. Direct tie to D7's layout-unlocks-SIMD law: Minotaur
  synthesizes SIMD *where the vectorization is legal and profitable*, the
  piece auto-vectorizers leave dead. Prediction to test: Minotaur on the
  layout-transformed (contiguous) W2 kernel should find wins the baseline
  build cannot — a second, independent falsifier of the 1.45× interaction
  coefficient.
- **Iago** (Mukherjee, LLVM Developers' Meeting Oct 2025, slides on llvm.org):
  AI-driven superoptimizer positioned as a drop-in Souper replacement. [ACADEMIC,
  talk-grade; no paper numbers found — verify before banking.]
- **SuperCoder** (arXiv:2505.11480, May 2025): LLM+RL assembly superoptimization
  targeting *end-to-end runtime* over compiler-optimized code. [ACADEMIC,
  author-reported; RL-superoptimization correctness story is test-suite-grade —
  the value-prediction trap the compendium already excluded applies here too.]

**Why missed:** SW9 froze Souper/STOKE at "5–30% fragments, ACADEMIC" and
nobody revisited. The genuinely new fact is **Hydra's amortization model**
(offline synthesis → online firing), which changes the economics that made
SW9 marginal, and **Minotaur's SIMD focus**, which is the compiler-side twin
of the campaign's measured layout→SIMD law.

## 6. Equality saturation after Tensat: runtime successes 2023–26 exist, in ML compilers [MEASURED, conditional]

Answers the assignment's explicit question: yes, there are runtime successes
beyond Tensat, but they are **ML/tensor-compiler** successes, not general-purpose:

- **"Mind the Abstraction Gap: Bringing Equality Saturation to Real-World ML
  Compilers"** (PACMPL, 2025, DOI 10.1145/3763062): integrates eqsat into
  production-style ML compilers *without replacing them* (the Tensat mistake),
  preserving operator-level optimizations. [MEASURED per paper; tournament
  numbers in paper.]
- **eqsat MLIR dialect** (arXiv:2505.09363, 2025): e-graphs as a native,
  non-destructive MLIR dialect — eqsat becomes a *persistent* abstraction
  across the whole pipeline rather than a one-off pass (see also "E-Graphs as
  a Persistent Compiler Abstraction", arXiv:2602.16707, 2026).
- **DialEgg** (CGO'25, DOI 10.1145/3696443.3708957): dialect-agnostic MLIR
  optimizer on egglog; runtime improvements shown across dialects.
- **SEER** (CC'24, DOI 10.1145/3620665.3640392): e-graph superoptimization
  explorer for HLS built on MLIR.
- **eqsat + MCTS for tensor graphs** (DOI 10.1145/3656019.3689611): +11%
  ResNeXt-50, +8.5% NASNet-A over strong baselines; separate report of 2.34×
  with saturation capped at 5 iterations.

**Why missed:** the DB logs "e-graphs (compile-time)" only. The 2023–26 delta
is that eqsat moved *inside* the host compiler as a dialect/persistent
abstraction with bounded iteration counts — the overhead objection that
justified the compile-time-only classification is now dated.

**Single-core compliance:** conditional — the measured wins are tensor
kernels; on CPU targets these are single-core kernel speedups, on GPU targets
out of scope. For the campaign: relevant as the **extraction/cost-model layer
for a BatchedDependentLoad search space** (enumerate batched/unrolled variants
as an e-graph, extract under the saturation law's cost model) rather than as
an independent speedup.

**Cheap falsifier (~1 day):** encode the 3–4 E2f batching variants as egglog
rewrites over the e2f probe IR and check the extractor picks the measured-best
variant. If egglog's extraction beats the hand choice, the pass's search
problem is solved with existing tools.

## 7. Data-structure auto-selection: thin, memory-side only [THIN — logged as negative-leaning]

Makor, Leopoldseder et al. (Oracle Labs / Johannes Kepler U.), *"Automated
Profile-Guided Replacement of Data Structures to Reduce Memory Allocation"*,
The Art, Science and Engineering of Programming 2025 / arXiv:2502.20536:
fully-automated profile→replace pipeline for Java collections; up to 26.65%
allocation reduction in peaks, but ~1.6–2.9% average memory — **no speed
story**. The 2024 "MEMORY" compiler-modeling line (GraalVM-adjacent) is the
same family. No successor to Skopje-class *synthesis-based* auto-selection
with runtime wins surfaced 2023–26. **Verdict:** the algorithm-substitution
via data-structure auto-selection thread remains open, and the one live
instance delivers memory, not cycles. Do not spend campaign budget here;
the Phase 4 D5 entry (error-bounded learned lookup) already covers the
profitable corner of this space.

---

## 8. Dropped / unverifiable threads

- **"Iago" runtime numbers** — talk slides only; kept in §5 as a pointer, no numbers banked.
- **Bandit-style binary superoptimizers** — searched; found only unrelated
  BanditRepair (Java runtime patches, arXiv:1603.07631). The remembered
  x86-64 binary-level supervised superoptimizer could not be verified this
  session; dropped per rules.
- **RISC-V "29.57× patching speedup" (AIPR, Applied Sciences 2026)** — that is
  patching-*tooling* throughput, not application speedup; misleading hit, dropped.
- **ODeSSy/SCRIBE/verified-opt numbers** are author-reported; none re-measured
  by this campaign — all carry the standard caveat until EV-1.

## 9. Staged novelty entries (for phase5/NOVELTY_DB.md merge — not committed by this worker)

### F8a (compiler synthesis & algorithm substitution)
- **ODeSSy / super-analysis** (arXiv:2611.17737, 2026): online bounded-SMT LLVM pass; proof-deletes redundant safety checks + synthesizes guards to clone check-free fast loops; author-reported 1.44–4.01× on real apps; new *software* serial-chain lever; falsify on W2/e2f kernels in 1 day.
- **UJOpt** (ICS'25, Thazhuthaveetil & Govindarajan): automatic unroll-and-jam + loop-order selection for dependency-blocked innermost loops; wins on all 5 pointer-chasing-class benchmarks; supersedes Phase 4's "nobody composed them" premise for the unroll-and-jam component; batched-dependent-load pass still open.
- **Proof-guided optimization**: verified-opt (Lean 4 refinement proofs gate RV32IM speedup search); Tacit 1.33× avg incl. crypto [self-reported]; kim-em Lean DEFLATE > Rust [blog]; role in campaign = correctness oracle enabling aggressive load reordering (proof-guided batching).
- **SCRIBE** (arXiv:2605.02121, 2026): decompile→repair→recompile→patch for stripped binaries; with PreFix forms a full T3 pipeline exposing source-level passes (batching, ODeSSy) to legacy binaries; falsifier 2 days.
- **Hydra** (OOPSLA'24): offline-mined Souper results generalized by synthesis, fire fleet-wide — the amortization model that revives SW9.
- **Minotaur** (OOPSLA'24): SIMD synthesizing superoptimizer, ≤1.64× libYUV; compiler-side twin of the measured layout→SIMD law; predicted to find nothing on chained layout (testable prediction of D7).
- **eqsat-in-host-compiler, 2023–26**: eqsat MLIR dialect (arXiv:2505.09363), DialEgg (CGO'25), Mind-the-Abstraction-Gap (PACMPL'25), SEER (CC'24) — runtime successes real but ML-compiler-scoped; reclassify "e-graphs (compile-time)" → "eqsat as persistent in-compiler abstraction; extraction layer for batching search spaces".
- **Negative/thin**: profile-guided data-structure replacement (Programming'25, arXiv:2502.20536) = memory-only, ~2-3% avg; no runtime-successor to Skopje-class synthesis selection; do not re-litigate.
- **llvm-indirect-prefetch** (GitHub, in-progress): tool-level prefetch flavor of the dependent-load target; saturation law predicts ≤1.0× vs batching — use as baseline, not as the pass.

## 10. Top-3 (mandated)

1. **ODeSSy super-analysis** — a new optimization paradigm (proof-gated check
   removal + guard-synthesized loop cloning) that is *online*, measured at
   1.4–4× on real programs, and squarely a single-core serial-chain lever;
   composes with, and de-risks, the BatchedDependentLoad plan. One-day
   falsifier on the campaign's own kernels.
2. **UJOpt (ICS'25)** — the field has already automated the unroll-and-jam
   half of the campaign's flagship manual transform on exactly the
   dependency-blocked loop shape it targets; re-baseline the
   "nobody-ever-composed" claim and steal UJOpt's applicability heuristic
   for the real pass.
3. **SCRIBE + PreFix as the T3 pipeline** — semantic decompile→recompile
   patching finally gives legacy binaries access to the source-level
   compiler portfolio; the revised T3 ceiling (~3.5–4.5×) is now reachable
   by *measured-stage* components end to end.

---
## From f11a_autodiscovery

# F11A — Auto-Discovery: ML-Guided Optimization 2023–26 (Specialist A)

Lane: learned cost models for scheduling/selection, neural superoptimization,
bandit autotuning, compiler-as-agent systems, predicted-ILP models.
Mandate: discoveries MISSED by phases 2–4; production vs papers separated;
real wins only. Method: 10 web searches (2 rate-limit failures), bidirectional
citation checks on the four strongest hits, 2 unverifiable threads dropped.

## 0. Catalogue check (what was already covered — not re-logged)

Phase 2–4 already catalogued: PGO/LTO/BOLT/Propeller-class, AutoFDO (10.5%),
superoptimization (classical/STOKE-frame), e-graphs, auto-vectorization,
polyhedral/Polly, learned *indexes* (PGM/ALEX, error-bounded lookup), JIT
specialization. **Nothing in the DB covers ML-guided compiler heuristics
(MLGO), neural/LLM superoptimizers, bandit/RL autotuning, compiler-as-agent
systems, or learned throughput/ILP cost models.** All entries below are new.

**Headline verdict for the campaign:** ML-guided optimization in 2023–26 is a
**polish layer (~1–9% over tuned baselines) in production and in most papers** —
it is NOT a 10× mechanism. Its two genuinely valuable roles for this campaign
are: (a) **automated search over the composition space** the campaign currently
walks by hand (ComPilot/WarmTuner-class), and (b) **learned cost models as cheap
surrogates for kperf/PMU measurement** inside the BatchedDependentLoad pass and
EV-2 accounting (GranLte-class). One outlier class — LLM assembly
superoptimization — reports ~1.46× end-to-end vs gcc -O3 and is falsifiable in a
day on campaign kernels.

---

## 1. T1-relevant discoveries (specific workload, hot loops)

### 1.1 LLM assembly superoptimization crossed the end-to-end-runtime line
**SuperCoder** (arXiv:2505.11480, COLM 2026; authors-measured):
- Fine-tuned Qwen2.5-Coder-7B + RL: **95.0% correctness, 1.46× avg speedup
  over gcc -O3** on assembly programs (end-to-end runtime, not instruction
  count) [ACADEMIC, authors-measured].
- Zero-shot frontier baseline: Claude-opus-4 reaches **1.43× at only 51.5%
  correctness** — the raw capability is already there without training.
- Baseline: starts FROM gcc -O3 output and improves it — the same "post--O3"
  positioning as BOLT, but at instruction-selection/dependency level.

- **Mechanism:** LLM proposes rewrite of an optimized basic block/loop;
  input–output test cases gate correctness; RL reward = measured speedup ×
  correctness. This is exactly STOKE's search problem with a learned proposal
  distribution replacing MCMC.
- **Why missed:** phase 2–4 catalogued superoptimization in its pre-2023 frame
  (STOKE = too slow, toy workloads, exponential search). The LLM lineage
  collapsed search cost so hard that per-loop optimization inside a build is
  now plausible; nobody re-checked the assumption.
- **Strongest evidence:** 1.46×/95% averaged across a benchmark suite vs a
  tuned compiler — not a cherry-picked demo. Corroborated by independent
  zero-shot frontier-model results (1.43×) — the effect doesn't depend on the
  authors' model.
- **Single-core compliance:** perfect — it optimizes scalar sequential
  assembly; no parallelism involved.
- **Cheap falsifier (1 day):** take the campaign's e2f / hash-join inner loops
  at clang -O3, run a frontier model with SuperCoder's harness recipe
  (test-case gating + D8 paired A/B/Welch measurement), measure. If geomean
  gain < 5% on these kernels, the class is dead for T1 and stays logged as
  negative.
- **Caveat:** 95% ≠ 100% correctness — needs a verification wrapper (differential
  testing vs -O3 output) before it can enter a portfolio; that cost is exactly
  what the "verify" half of filter-then-verify handles.
- **Dropped thread:** "Vine"/eBPF LLM superoptimizer lineage — couldn't verify
  primary numbers within search budget; left out per drop-unverifiable rule.

### 1.2 Compiler-LLM agent schedule search (the automated composition searcher)
**ComPilot / "Agentic Auto-Scheduling"** (PACT 2025, arXiv:2511.00592,
peer-reviewed): LLM agent proposes loop-schedule transformations (tiling,
interchange, unroll, vectorization pragmas), compiler executes and feeds
measured results back, agent iterates.
- **2.66× geomean single-run / 3.54× best-of-5 vs original code; 2.94× vs
  Pluto polyhedral** on PolyBench [ACADEMIC, authors-measured]; some kernels
  >100× on catastrophic original schedules.
- Corroborated by **o4-llvm** (github.com/Marckheil/o4-llvm): an LLM agent
  tuning LLVM pass pipelines with measurement discipline explicitly "strict
  enough to tell real wins from noise" reports **1.24× / 1.17× on PolyBench on
  Apple M2** [ACADEMIC/indie, small-scale]. Same measurement philosophy as the
  campaign's D8 harness.

- **Mechanism:** treats optimization choice selection as a closed-loop search
  with real measurements as the oracle — i.e., automation of exactly the
  "compose under the three composition laws and re-measure after every step"
  procedure Phase 4 §4 mandates.
- **Why missed:** D4's compiler lane was LLVM-pass-ordering centric;
  loop-schedule agents live in the HPC/PACT literature and never entered the
  campaign's citation graph.
- **Strongest evidence:** peer-reviewed PACT 2025 venue + independent small
  replication (o4-llvm) + wins over a strong non-LLM baseline (Pluto), not
  just vs unoptimized code.
- **Single-core compliance:** good — loop schedules, no parallel execution
  claimed; measurement targets single-core speedup.
- **Caveats:** (a) headline 2.66× is vs ORIGINAL code, not vs -O3 — the vs
  -O3-relevant number is the Pluto comparison; (b) PolyBench is
  memory-bound-loop territory where the campaign's ρ-cycle self-cache trap
  applies — retro-audit needed before trusting absolute ratios; (c) wins may
  overlap the campaign's layout/batch levers → saturation law caps composition.
- **Cheap falsifier (1 day):** hand-run a ComPilot-style feedback loop on the
  W2 hash-join; key question is whether agent-discovered schedules compose
  additively with measured layout (predict: no, per the saturation law — which
  would itself be a valuable confirmation).

### 1.3 Offline-to-online warm-started autotuning collapses tuning time
**Compiler-R1** (NeurIPS 2025): agentic RL compiler autotuning — matches
OpenTuner/GA/CompTuner quality at **26 s vs 200 s per program** (~8× less
tuning compute). **WarmTuner** (arXiv:2607.25831): offline-to-online RL gives
program-specific warm starts; **1.732× avg over GCC -O3** (PolyBench,
authors-measured) [ACADEMIC]. HHOTuner (ICPP 2025): metaheuristic tuner, 1.85×
faster tuning than OpenTuner [ACADEMIC].
- **Mechanism:** transfer of tuning experience across programs makes
  per-program, per-build autotuning cheap enough to run inside a normal build —
  the OpenTuner-era objection ("200 s per program") is obsolete.
- **Why missed:** autotuning entered the pre-2023 catalogue as OpenTuner-class
  (2014) and was archived; the 2025 offline-to-online warm-start shift and the
  8× tuning-cost collapse were never re-examined.
- **Strongest evidence:** NeurIPS 2025 peer review for Compiler-R1; WarmTuner's
  1.73× is authors-measured vs a tuned baseline and needs independent
  replication (largest unreplicated number in this report).
- **Single-core compliance:** yes; tuning objective is single-thread runtime.
- **Campaign use (higher value than its raw ×):** bandit/RL tuning is the
  natural engine for the campaign's OWN composition search (layout × batch ×
  SIMD × prefetch × heap-layout configs) — replaces hand-derived max() rules
  with measured search that automatically enforces the saturation law.
- **Cheap falsifier (½ day):** run Compiler-R1's recipe (or plain UCB1 bandit)
  over the campaign's 5-lever config space on W2; verify it finds the 5.46×
  measured composition without human guidance.
- **T1/T2 note:** WarmTuner's 1.73× belongs to T1-class loop kernels; expect
  heavy overlap with layout/batch levers (saturation law).

---

## 2. T2-relevant discoveries (representative suite)

### 2.1 MLGO: the production ceiling of learned compiler heuristics is ~1.5%
**MLGO** (Google, shipped in LLVM mainline; hooks for inlining + register
allocation since ~LLVM 16/17; RFC 2024–25 adds IR2Vec embeddings to the MLGO
inliner):
- Inlining-for-size: **6.3% size reduction on Fuchsia C++ TUs; up to ~7% vs
  -Oz** [PRODUCTION, MEASURED].
- RL register allocation: **up to +1.5% QPS on large-scale datacenter
  workloads, sustained over months** [PRODUCTION, MEASURED].
- IR2Vec-enhanced inliner: further ~3.8–4.2% size [ACADEMIC, pre-production].

- **Mechanism:** "policy proposes, verifier enforces" — learned model decides
  spill/inline choices, classical allocator/verifier guarantees correctness.
- **Why missed:** the campaign priced the PGO line as a ceiling (AutoFDO 10.5%)
  but never examined the ML-heuristic layer above it; MLGO is the only
  ML-for-codegen system shipped in a mainstream compiler and its runtime number
  is the honest production bound.
- **Single-core compliance:** yes — codegen-level, sequential code.
- **Assessment (logged as a NEGATIVE datapoint):** the entire
  ML-guided-heuristic production effort delivers ~1.5% QPS / ~7% size. Learned
  *heuristics* are polish, not mechanisms. For T2's remaining 1.4–2× gap this
  contributes ≈ nothing; it does confirm that no free ~10% is lying around in
  LLVM's heuristic choices. Do not spend campaign time here beyond the
  one-line falsifier: build with MLGO regalloc model on a kernel and measure
  (expect ≈1.0–1.02×).

### 2.2 RL pass ordering: a real but ~9% class
Cluster: **AutoPhase** (up to 35% on subsets), **MA-HRL** (+8.7% avg over clang
-O3, 41.2% dynamic-instruction reduction vs -O0), **IRCompass** (arXiv:2612.32574,
**1.091×/1.085× geomean over -O3** on x86-64/ARM64 across 70 programs),
**MileStone** (arXiv:2605.23435, up to 1.51× on selected kernels) [ACADEMIC,
authors-measured, mixed rigor].
- **Mechanism:** search/tune the pass-sequence space per program family;
  hierarchical agents + IR reanalysis (IRCompass).
- **Why missed:** same as MLGO — the "compiler heuristic" layer was assumed
  exhausted; 2024–26 work shows a consistent ~9% geomean is extractable from
  pass-ordering alone.
- **Assessment:** consistent ~1.09× geomean, but several papers lack D8-grade
  statistics (medians, no paired testing — the exact failure mode D8 bans).
  Sub-1.3× claims need paired A/B + Welch before belief. Not a 10× lever; log
  as a T2 polish component with a mandatory re-measurement gate.
- **Cheap falsifier (1 day):** reproduce IRCompass's best sequence on 3
  campaign kernels under the D8 harness.

### 2.3 Learned IR-level throughput cost models (predicted-ILP surrogates)
**Ithemal → Granite → GranLte** lineage; plus **ML-driven hardware cost model
for MLIR** (ICLR 2023, arXiv:2302.11405) [ACADEMIC]:
- GNN predicts basic-block **throughput from LLVM IR without lowering to
  x86**; Ithemal already achieved <½ the error of llvm-mca; GranLte lifts the
  idea to IR level (portable across ISAs); the MLIR variant predicts
  latency/utilization/register pressure from dataflow graphs.
- **Mechanism:** learned surrogate replaces analytical/PMU measurement for
  "is this basic block latency-bound or throughput-bound" queries inside a
  compiler pass.
- **Why missed:** phase 3's cost tables were about incremental-computation
  bookkeeping, not learned performance models; the campaign's EV-2 plan assumes
  measurement (kperf) is the only ground truth — a validated surrogate would
  make the BatchedDependentLoad pass's cost model cheap and automatable.
- **Strongest evidence:** Ithemal's llvm-mca comparison is well-replicated;
  GranLte is newer/less replicated [ACADEMIC + SIMULATED territory].
- **Single-core compliance:** yes — these models predict single-core
  sequential throughput by construction.
- **Campaign use:** candidate cost model for the BatchedDependentLoad pass —
  decide where to batch dependent loads using predicted-MLP instead of
  per-block PMU runs.
- **Cheap falsifier (1–2 days):** run pretrained Granite/GranLte on the
  campaign's kernels; compare predicted vs kperf-measured throughput on the
  same blocks. If Spearman ρ > 0.8 vs measured, adopt as the pass's cost
  oracle; else log negative.

---

## 3. T3-relevant discoveries (legacy binaries)

### 3.1 LLM superoptimizer as post-link optimizer on disassembly [SPECULATIVE]
SuperCoder operates on assembly text; a legacy binary's hot loops can be
disassembled, optimized by the same recipe, patched back. This is the only
2023–26 ML technique plausibly applicable to T3 without source.
- **Why speculative:** correctness (95% test-passing), relocation/re-entry
  hazards, no published binary-level pipeline; nobody has measured it.
- **Cheap falsifier (1 day):** pick one stripped legacy binary's hottest inner
  loop (e.g., the campaign's T3 exemplars), run the SuperCoder recipe on its
  disassembly, patch, A/B under D8. Even one clean win re-rates the T3 ceiling
  (~3.5–4.5×) upward at the margin.
- **Alternative T3 note:** MLGO/RL pass-ordering require recompilation →
  NOT T3-eligible; this is the only lane-A entry that is.

### 3.2 Rejected for T3
Bandit autotuning (needs rebuild), ComPilot (source-level loop transforms),
MLGO (needs recompile with LLVM hooks). No change to Phase 4's T3 ceiling from
lane A beyond 3.1.

---

## 4. Dropped / out-of-scope threads (integrity log)

- **Supersonic (ML instruction selection, attributed to ETH Zurich)** — could
  not verify existence/venue/numbers in 2 searches; dropped as unverifiable.
- **"Up to 3× over -O3" RL pass-ordering claims** (IJAM 2025, low-venue,
  methodology unclear) — dropped as unverifiable/low-credibility.
- **NVIDIA AVO20 / cuDNN-beating agents, >100× outlier schedules** — GPU or
  broken-baseline artifacts; outside single-core scope.
- **AutoPhase's "35%"** — subset cherry-pick vs -O3 on unnormalized harness;
  kept only as cluster context in 2.2, not as a claim.
- **Vine/eBPF LLM superoptimization follow-ups** — search budget exhausted
  before primary verification; noted in 1.1 as dropped.

## 5. Staged novelty entries (for NOVELTY_DB merge — NOT edited into DB)

1. **LLM-assembly-superoptimization class** (SuperCoder, COLM'26): 1.46×/95%
   vs gcc -O3 end-to-end; STOKE search with learned proposals. T1. Status:
   ACADEMIC/authors-measured; falsifier = campaign-kernel rerun, 1 day.
2. **Compiler-LLM agent schedule search** (ComPilot, PACT'25; o4-llvm): closed
   loop over schedule/pass space with real measurement as oracle; 2.94× vs
   Pluto; automates Phase 4's composition-search mandate. T1/T2. Falsifier: W2
   rerun + saturation-law composition test, 1 day.
3. **Warm-started agentic autotuning** (Compiler-R1 NeurIPS'25, WarmTuner,
   HHOTuner ICPP'25): 8× tuning-time collapse makes per-build autotuning
   viable; 1.73× over GCC -O3 (unreplicated). T1/T2; also engine for the
   campaign's own config search. Falsifier: bandit over 5-lever space, ½ day.
4. **MLGO production bound** (NEGATIVE datapoint): learned heuristics ceiling
   = +1.5% QPS / 6–7% size in LLVM mainline production. Closes the
   "free heuristic gains" question for T2.
5. **RL pass-ordering class** (IRCompass, MA-HRL, MileStone): ~1.09× geomean
   over -O3, recompile-only, statistics below D8 bar in most papers. T2 polish.
6. **Learned IR throughput cost models** (Ithemal/Granite/GranLte; MLIR cost
   model ICLR'23): GNN basic-block throughput prediction without lowering;
   candidate cost oracle for BatchedDependentLoad + EV-2 surrogate. T1/T2
   tooling. Falsifier: ρ vs kperf, 1–2 days.
7. **Post-link LLM superoptimization on disassembly** [SPECULATIVE]: T3-only
   lane-A lever; falsifier = one patched hot loop, 1 day.

---

## Top-3 for the synthesizer

1. **ComPilot (PACT'25) + o4-llvm: the automated composition searcher.** The
   campaign's #2 ranked next step (BatchedDependentLoad) and its composition
   mandate (§4: "compose measured techniques under the three laws with
   re-measurement after every step") now have a published, peer-reviewed
   automation pattern with 2.94×-vs-Pluto evidence — and its wins must be
   tested against the saturation law, which predicts overlap with layout/batch.
   Highest leverage because it attacks the campaign's own process cost.
2. **SuperCoder-class LLM superoptimization (1.46×/95% vs gcc -O3):** the first
   end-to-end-runtime neural-superoptimization result over a tuned compiler;
   1-day falsifier on campaign kernels decides whether the "superoptimization
   = toy" catalogued assumption stays dead or gets reversed.
3. **GranLte-class learned throughput cost models as the BatchedDependentLoad
   pass's oracle** — a validated IR-level surrogate (Ithemal precedent: <½
   llvm-mca error) makes the campaign's highest-value compiler contribution
   automatable without per-block PMU measurement; 1–2 day falsifier via
   Spearman ρ against kperf.

And one negative to carry into T2 math: **MLGO's +1.5% production QPS** is the
measured ceiling of learned compiler heuristics — the ML layer buys polish, not
mechanisms; the lane's value is automation and surrogates.

---
## From f12a_alternative

# F12a — Alternative Computing: Strict Single-Core Rulings (W1-F12a)

Specialist A, Phase 5. Mission: kill or keep, **with numbers**, five alternative-computing
families as candidates for a single instruction stream chasing 10×. All prior catalogued
items excluded by design: UPMEM/HBM-PIM, MIMDRAM (PUD HPCA'24), ISCAS in-cache compute,
3D-stacked cache/X3D-as-capacity, hybrid bonding, analog/neuromorphic/quantum-as-CPU
(Phase 4 DB exclusions). `phase5/NOVELTY_DB.md` did not exist at start of this run;
novelty entries are staged in §6 below, not merged.

Method: 11 web searches (2 rate-limited retries excluded), citations both directions,
vendor demos + ISSCC/ISCA/arXiv. Every number labeled [MEASURED]/[ACADEMIC]/
[SIMULATED]/[THEORETICAL]/[SPECULATIVE].

---

## 0. Rulings table (TL;DR)

| # | Family | Verdict | Decisive number |
|---|---|---|---|
| 1 | FPGA-overlay processors as core-attached units | **KILL** (T2/T3), narrow T1 keep only if fabric is on-die | 550 MHz overlay Fmax vs 4–5 GHz CPU core = 7–9× serial-clock deficit [MEASURED] |
| 2 | In-SRAM digital CIM 2024–26 (Samsung/SK) | **KEEP (T1 only)** as host-attachable channel; KILL for serial chains | 6.6 ns/MAC-burst SRAM CIM [MEASURED]; LPDDR5X-PIM 3.01× decode [MEASURED]; GDDR6-AiM ~16× / ~6 TB/s effective GEMV BW [VENDOR] |
| 3 | Subthreshold/near-threshold cores | **KILL** (all tiers; new negative entry) | 280 mV → 3 MHz vs 1.2 V → 915 MHz = **305×** slowdown [MEASURED] |
| 4 | 3D logic-on-logic TSV latencies | **KEEP as physics-budget discovery** (not shippable) | MIV 40 ps vs 5 µm TSV ≈ 720 ps (18×) [SIMULATED/ACADEMIC]; shipped X3D penalty +2.35 ns L3 [MEASURED] |
| 5 | UCIe chiplet-local interconnect | **KILL as technique; KEEP as attach-budget evidence** | D2D round-trip <2 ns PHY [VENDOR]; protocol-stack realistic ~5–15 ns [SPECULATIVE] |

Score: 3 kills, 1 narrow keep, 1 evidence-keep. Net discovery value concentrated in
rulings 2 and 4.

---

## 1. FPGA-overlay processors as core-attached units — KILL

**Mechanism claimed by the field:** an FPGA fabric configured as a soft/overlay
processor (Nymble-, SNAPEA-, Ng&Leong-overlay-class) attached to a hard core could
execute a hot loop in dataflow-style pipelines with deterministic per-iteration
latency, sidestepping the OoO window entirely.

**The numbers that kill it:**
- Best-in-class overlay soft processor frequency: **550 MHz Fmax, BRAM-limited**
  (SNAPEA-class high-speed soft processor, U Toronto). The host CPU core it would be
  "attached" to runs 4–5 GHz → any **serial/dependent work is 7–9× slower per
  instruction** [MEASURED].
- Naive C-to-FPGA overlay generation is **>200× slower than a Xeon core** even with
  reasonable pragmas (Cong et al., "Best-Effort FPGA Programming," arXiv:1807.01340,
  2018) [MEASURED].
- Overlay's only win channel is II=1 pipelining of long data-parallel loops — a
  throughput mechanism. T2's canonical kernel (dependent-load chains, hash-join
  probing) is latency-bound; the saturation-cancellation law (Phase 4 D7) predicts
  no same-bottleneck help.
- Reconfiguration amortization: partial-reconfig through ICAP-class paths is
  ~0.4–0.9 GB/s; a 100 KB–1 MB region = **0.1–2.5 ms per swap** [MEASURED, vendor
  docs class]. T2 kernels change phase faster than that amortizes.
- Attach path: board-level FPGA access via PCIe ≈ 1–2 µs round trip — **3 orders of
  magnitude above L1**. On-die eFPGA (Achronix/Flex Logix class) exists but is not
  core-attached in any shipping CPU; Versal's AIE is a vector array, not an overlay
  processor, and is already just "another DSP-like unit," nothing new for this DB.

**Why missed:** the DB excluded "TTA standalone" and never priced overlays; the field
reports throughput wins (F1-class cluster numbers), which masked that every reported
speedup is data-parallel and none shortens a serial chain.

**Single-core compliance:** fabric serves one thread — compliant in *form*, but the
clock deficit means it is strictly negative for latency-bound segments.

**Cheap falsifier (1 day):** on the E2f probe, cap the dependent chain's issue at
1/8 rate (550/4400 emulation) on the W2 kernel and on a serial pointer-chase.
Prediction: serial ≥8× regression, hash-join ≈1.0×. If hash-join instead degrades
<0.5×, the overlay thesis revives only as a prefetch/dataflow-sidekick — re-test then.

**T1:** narrow keep *only* if the workload is a long data-parallel loop **and** the
fabric is on-die — at which point it reduces to catalogued in-cache/3D compute.
**T2:** KILL. **T3:** KILL (requires re-synthesis; legacy binaries unreachable).

---

## 2. In-SRAM digital CIM 2024–26 — KEEP (T1 channel), KILL (serial chains)

**Mechanism:** perform MAC/compare/bitwise logic inside the storage array, so an
operator's operands never cross an interface. The genuinely *new* element of the
2024–26 vendor wave vs the catalogued UPMEM/HBM-PIM/MIMDRAM entries is
**JEDEC-standard host-attachability** — CIM that a stock single core can adopt with
zero interface redesign.

**Numbers:**
- SRAM digital CIM macro: **6.6 ns** 8b-MAC burst latency, 1241 GOPS, 37.01 TOPS/W,
  28 nm 1 Mb time-domain 6T-SRAM CIM (ISSCC 2024; survey arXiv:2411.06079v2) —
  comparable to one L1 access [MEASURED]. Companion 2025 ISSCC macro: 192.3
  TFLOPS/W dual-mode transpose 6T-SRAM CIM [MEASURED, efficiency only].
- **Samsung LPDDR5X-PIM, measured on real silicon demo:** Llama 3.1 8B decode
  **81.3 vs 27 tokens/s = 3.01× throughput, 2.28× task-time** reduction (12.3 s →
  5.4 s), same JEDEC package (Hot Chips 2026 demo; hwbusters/Gear Live coverage)
  [MEASURED].
- **SK hynix GDDR6-AiM:** up to **16×** throughput on offloaded compute, ~80% power
  cut; optimized tiling yields **~6 TB/s effective GEMV bandwidth vs ~1 TB/s**
  baseline GDDR6 (Kwon, Hot Chips 2023; FMS 2025; Tom's Hardware) [VENDOR].
- But note: the shipping demos are **DRAM-side PIM**, not core-attached SRAM-CIM;
  6.6 ns SRAM-CIM macros exist only as ISSCC macros (1–4 Mb scale), not products.

**Why missed:** Phase 4 catalogued UPMEM/HBM-PIM (custom-interface era) and closed
the "CXL-as-scratchpad" question, but the 2024–26 drop-in-compatible family changes
the *applicability precondition* (a single-core host can adopt it), which is a
different novelty claim — channel, not mechanism.

**Single-core compliance:** compliant only in the offload sense — the single core
issues, the memory side computes concurrently. For a *serial* chain, every dependent
hop still crosses the host interface (tens of ns class); CIM does nothing for
pointer chasing. The 3.01×/16× numbers are all batched-vector segments — i.e., this
is the silicon embodiment of the campaign's **batch-decoupling law** (14.8× at
~110 ns/hop is the software shadow of GDDR6-AiM's ~6 TB/s effective bandwidth).

**Strongest evidence:** the LPDDR5X-PIM 3.01× on real silicon — first standard-
interface PIM with a published end-to-end measured number.

**Cheap falsifier (1 day):** in the D7 batch-decoupling harness on the 2 GB pool,
remove the data-movement term (host multiply folded into a "controller-side" step)
and verify the recovered bandwidth matches the 14.8×→model delta; predicts ~2× of
DRAM-bound term recoverable, no more.

**T1:** KEEP — memory-bound vector/GEMV/enumeration-verify segments where offload
latency amortizes. **T2:** KILL for serial-chain segments; the memory-bound slices
are already served by measured batch-decoupling (max() under the saturation law).
**T3:** KILL (requires kernel rewrite + PIM-aware library).

---

## 3. Subthreshold / near-threshold cores — KILL (new negative entry)

**Mechanism claimed:** operating at/below Vth buys an order of magnitude in energy
per operation; if power (thermal) is the binding constraint, an NTV core could
"afford" more of everything else.

**The numbers that kill it:**
- Intel Claremont (Kaul et al., 2011/JETC archival): **280 mV → 3 MHz** vs
  **1.2 V → 915 MHz**. That is a **305× single-thread frequency collapse** for a
  ~2–4× energy/op improvement [MEASURED].
- Near-threshold (0.4–0.5 V) designs land at **5–10× frequency loss for ~2×
  energy/op** [MEASURED, class-level]; every demonstrated "recovery" of lost
  frequency uses parallelism (PULP clusters, heterogenous manycore NTV), which
  violates the single-core constraint by construction.
- The campaign's frequency wall is thermal at ~4.5–5 GHz (perf/W knee) / ~6 GHz
  hard limit — NTV moves the *wrong direction* on that axis: it is a tool for
  energy-constrained throughput (many cores), not for one faster thread.

**Why missed:** never explicitly excluded in the Phase 4 DB (analog-as-CPU was, NTV
was not); the literature sells NTV via energy, and energy claims do not survive a
latency-first audit.

**Cheap falsifier:** none needed beyond the above — 305× is dispositive. Log as
negative entry and stop paying search cost on it.

**T1/T2/T3:** KILL all three.

---

## 4. 3D logic-on-logic TSV latencies — KEEP as physics-budget discovery

**Mechanism:** at 5 GHz+, dependent chains are wire-delay-dominated. Vertical
wires can replace horizontal inter-tier/long wires: a monolithic inter-tier via
(MIV) is a **40 ps** hop vs **~720 ps** for a 5 µm TSV (18× worse), and
wire-elimination yields **up to 2× processor frequency** in vertical-processor
designs (Gopireddy & Torrellas, "Designing Vertical Processors in Monolithic 3D,"
ISCA 2019; M3D-Het-2X) [SIMULATED/ACADEMIC].

**Shipping reality check (bump-bonded TSV, cache-on-logic):** AMD X3D measured L3
latency **13.84 ns vs 11.49 ns** for the same-die 5800X — **+2.35 ns (+20%)** for
3× capacity (Tom's Hardware review measurements) [MEASURED]. So the *shipped* form
of 3D costs ~2–3 ns per crossing; only monolithic 3D (MIV-class) makes logic-on-
logic hops ~free. That is exactly why catalogued X3D is a capacity play and the
latency play must wait for M3D.

**Why missed:** Phase 4 catalogued cache-on-logic as capacity; nobody priced the
*per-hop* vertical wire numbers that decide whether a future core-attached 3D unit
(e.g., an SRAM-CIM die on top of the core) would add or remove serial-chain
latency. The three anchor numbers (40 ps MIV / ~720 ps TSV / +2.35 ns shipped)
price every future core-attached 3D proposal in one line.

**Maturity gap:** logic-on-logic is not shipping anywhere (Foveros is
logic-on-base-logic); ~5–10 years out. Keep as budget, not as portfolio.

**Cheap falsifier:** in the EV-2 cycle-accounting model, charge +40 ps vs +2.35 ns
per dependent inter-tier hop and compute how much of the T2 gap (~1.4–2×) a
monolithic-3D vertical SRAM-CIM tier could close if compute hops were 40 ps;
if the answer is <1.2×, drop the thread permanently.

**T1/T2/T3:** not actionable now in any tier; flagged for future-casting only.

---

## 5. UCIe chiplet-local interconnect — KILL as technique, KEEP as attach budget

**Numbers:**
- UCIe die-to-die PHY round-trip: **<2 ns** (standard and advanced packaging);
  on-package memory targets **<1 ns** (UCIe consortium, Hot Interconnects 2025
  "On-Package Memory with UCIe"; IEEE Toronto SRI talk 2022) [VENDOR].
- Energy per bit: **0.25–0.3 pJ/bit** (2.5D), **0.05–0.01 pJ/bit** (hybrid
  bonding) [VENDOR].
- NVLink-C2C: ~900 GB/s coherent, latency in the low **tens of ns** class
  (NVIDIA, partially disclosed) [VENDOR/PARTIAL].
- Honesty note: <2 ns is the **PHY** figure; a full protocol stack (link layer,
  credit flow control, coherence) realistically lands at **~5–15 ns** per
  crossing [SPECULATIVE]. Still 100×+ below PCIe (~1–2 µs).

**Ruling:** a chiplet-local link is an *integration* story, not a latency technique
for the serial chain — each dependent crossing pays the link anyway. Its real value
to this campaign is that it defines the **attach budget**: any future core-attached
unit (ruling 2's CIM die, an eFPGA, a CIM-cached L1) that lives within UCIe distance
starts at last-level-cache-like latency instead of PCIe latency. That number upgrades
ruling 2's keep from "T1 only if on-die" to "T1 feasible with chiplet-local attach."

**Cheap falsifier:** none needed — these are reference numbers to adopt as constants
in the attach model.

**T1:** enabling-evidence keep. **T2/T3:** nothing.

---

## 6. Staged novelty entries (for merge review — NOVELTY_DB not edited)

```
### F12a-01 (KEEP, T1): Host-attachable CIM over standard memory interfaces
  Mechanism: MAC/compute inside DRAM die reachable over JEDEC-standard LPDDR5X/GDDR6
    interfaces — zero platform change for a single-core host; distinct from catalogued
    UPMEM/HBM-PIM (custom interfaces) and ISCAS in-cache compute (core-local SRAM).
  Why missed: Phase 4 closed the custom-interface PIM era; the drop-in family postdates it.
  Strongest evidence: Samsung LPDDR5X-PIM 3.01× decode throughput / 2.28× task time on
    real silicon (Llama 3.1 8B, 2025-26 demo) [MEASURED]; SK GDDR6-AiM ~16×/~6 TB/s
    effective GEMV BW [VENDOR].
  Single-core: compliant as offload (batch-decoupling law in silicon); NOT a serial-chain
    lever. Kill for T2 serial segments.
  Cheap falsifier: strip data-movement term in D7 batch harness; predict ~2× recoverable
    of DRAM-bound term, no more.
  Labels: silicon demo [MEASURED]; mechanism [SIMULATED→validated by analogy].

### F12a-02 (KEEP, physics budget): Vertical-wire latency anchors for logic-on-logic
  Numbers: MIV 40 ps; 5 µm TSV ≈ 720 ps (18×); up-to-2× frequency from wire elimination
    (Gopireddy & Torrellas ISCA'19) [ACADEMIC/SIMULATED]; shipped X3D +2.35 ns L3
    (13.84 vs 11.49 ns, Tom's Hardware) [MEASURED]; UCIe D2D <2 ns PHY / 0.05–0.3 pJ/bit
    [VENDOR].
  Why missed: X3D catalogued as capacity only; per-hop vertical-wire pricing never done,
    yet it prices every future core-attached 3D/compute-die proposal.
  Single-core: the only F12 mechanism that directly shortens dependent chains (wire-delay
    dominated at 5 GHz+) — but 5–10 year maturity gap; no action this cycle.
  Cheap falsifier: EV-2 model, +40 ps vs +2.35 ns per hop; drop thread if <1.2× of T2 gap.

### F12a-03 (NEGATIVE entry): Subthreshold/near-threshold cores
  305× single-thread frequency collapse (Claremont 280 mV/3 MHz vs 1.2 V/915 MHz)
    [MEASURED]; frequency "recovery" always via parallelism (single-core-violating).
    Do not re-litigate; wrong direction on the thermal-frequency wall.

### F12a-04 (NEGATIVE entry): FPGA-overlay processors as core-attached units
  550 MHz overlay Fmax vs 4–5 GHz host = 7–9× serial deficit [MEASURED]; naive C-to-
    FPGA >200× slower (Cong 2018) [MEASURED]; 0.1–2.5 ms reconfig swaps; PCIe attach
    ~3 orders over L1. Only data-parallel loops win — reduces to catalogued in-cache
    compute once the fabric is on-die. Re-test ONLY if hash-join falsifier result
    <0.5× (§1).
```

---

## 7. T1 / T2 / T3 scoring summary

| Tier | New portfolio contribution | Ruling |
|---|---|---|
| **T1** (specific workload) | +F12a-01: memory-bound offload channel (3.01× measured decode; ~16× vendor GEMV) — composes under batch-decoupling, max() rule with the 14.8× software batch lever (measure after composing; likely same-bottleneck → mostly redundant, keep as hardware proof) | KEEP, low priority |
| **T2** (representative suite) | nothing (all five families either serial-negative or redundant with measured levers) | KILL |
| **T3** (legacy binaries) | nothing (all require recompilation/re-synthesis) | KILL |
| Physics budget | +F12a-02 anchors (40 ps / 720 ps / +2.35 ns / <2 ns) — prices every future core-attached unit proposal in one line | KEEP as constants |

**Bottom line:** alternative computing contributes **zero new single-core speed
techniques** for T2/T3 this cycle. The one live keep (standard-interface CIM) is the
hardware twin of an already-measured software law, valuable as independent
confirmation of the saturation/batch physics, not as a new multiplier. The durable
exports from F12a are the five latency constants in F12a-02 — the attach budget for
any future core-attached hardware the campaign prices.

## 8. Search log (11 successful, 2 rate-limited retries)

1. FPGA overlay soft-processor vs core-attached latency → Ng/Leong arXiv:1606.06483; Cong arXiv:1807.01340
2. SRAM digital CIM ISSCC 2024/25 → arXiv:2411.06079v2 (6.6 ns / 1241 GOPS / 37 TOPS/W)
3. 3D logic-on-logic / M3D → ISCA'19 Gopireddy & Torrellas
4. UCIe vs NVLink-C2C latency → SRI/UCIe slides
5. Samsung LPDDR5X-PIM + SK GDDR6-AiM → Hot Chips 2023/2026 coverage, hwbusters, Tom's Hardware
6. Near-threshold cores → Claremont 280 mV/3 MHz (JETC/OSTI)
7. CIM for pointer chasing → survey results (no concrete new entry; Tesseract-class 8.4× is 3D-stacked PIM, already catalogued territory)
8. Nymble/SNAPEA overlay frequency → U Toronto thesis (550 MHz BRAM-limited)
9. M3D MIV delay 40 ps → ISCA'19 confirmation
10. X3D measured L3 latency → Tom's Hardware (13.84 vs 11.49 ns)
11. UCIe whitepaper latency/energy → Hot Interconnects 2025 UCIe on-package-memory slides

---
## From s3_elbrus

# S3 Scout Report — Soviet/Russian Computing: Elbrus E2K, BESM/BK Heritage, Setun

Phase 5 scout • Scout: Soviet/Russian computing lineage
Dedupe baseline: `phase4/SYNTHESIS.md` + `phase4/NOVELTY_DB.md` (`phase5/NOVELTY_DB.md` not yet present at scout time — first writer will merge).
Method: 8 web searches + full-text pulls of DeMone's RWT teardown (pp. 1–6) and Babayan's own E2K article (elbrus2k.wikidot.com mirror). Nothing here is catalogued in the Phase 4 DB except where explicitly cross-referenced.

---

## 1. The verdict up front

Elbrus E2K is the **only EPIC-family architecture that (a) still ships silicon today and (b) pairs a statically-scheduled wide core with production x86 binary translation**. The campaign excluded "VLIW/EPIC" as a class and used Denver as the translation-ceiling evidence. Both exclusions are slightly wrong at the edge, and the edge is where the value is:

1. E2K is not textbook EPIC/VLIW — it is a **"VLI-CISC" hybrid** (DeMone's term): variable-length wide instructions with per-syllable *explicit speculation flags* and *hardware deferred-fault checking*, which is the statically-scheduled answer to exactly the problem Phase 4's D2/D3 entries attack (how do you hoist/speculate without an OoO window?).
2. E2K is a **second, production-shipped data point on the DBT ceiling** — one that *confirms* Denver but with harder numbers (a full SPEC CPU 2017 comparison).
3. Everything else (BESM-6, BK, Setun) is heritage/curiosity with one historical gem: **Elbrus-1 (1979) claims superscalar RISC + OoO + speculative execution + register renaming + capability security — a decade before Western OoO chips**.

---

## 2. Elbrus E2K: what the machine actually does

### 2.1 Variable-length wide instructions ("syllables") — [ACADEMIC] + [MEASURED-by-teardown]

Mechanism. An E2K instruction is 2–16 32-bit "syllables". The **first syllable is a header that self-describes the length and which optional syllable classes follow** (up to 6 ALU, 3 prepare-to-branch, 2 extended-ALU chain, 4 load-from-prefetch-buffer, 4 immediates, 3 predicate-logic, 3 predicate/unit mask — max possible 26 > max 16, so the encoding is non-orthogonal). The compiler explicitly controls every hardware resource ("ELBRUS = Explicit Basic Resource Utilization Scheduling"). Decode therefore requires partial CISC-style sequential analysis before length/composition is known, and field positions move instruction-to-instruction — DeMone argues this forces a dedicated scatter pipeline stage and defeats the usual VLIW justification (fixed-position decode).

- Why missed: Phase 4's "VLIW/EPIC" exclusion covered fixed-format EPIC (IA-64) and embedded VLIW (C62xx). Self-describing variable-length wide packets were not examined as a front-end/codesize lever.
- Strongest evidence: DeMone, "From Russia, With Skepticism", Real World Tech, Aug 13 2000, p.3 (full instruction-format anatomy); Babayan, "E2K Technology and Implementation", Springer LNCS (ICCS 2001).
- Single-core compliance: total (it is a single-core ILP machine).
- Cheap falsifier: none needed for the format itself — the measured shipped chips (§2.4) already show the cost side: variable decode bought little and hurt frequency (never above ~2 GHz in 20 years of shipping).
- **Verdict: log as an evidence note on the VLIW exclusion, not a new lever.** The interesting child is the *speculation* mechanism, below.

### 2.2 Explicit speculation + hardware deferred-fault checking — the statically-scheduled OoO substitute — [ACADEMIC]

Mechanism. **Every 32-bit syllable carries a per-operation speculation flag** set by the compiler. Speculatively-executed operations (hoisted loads especially) that would fault *do not trap*; faults are recorded and resolved at the architecture's commit/check point with precise register context. Combined with: 32 predicate registers (4 predicates per packet, true or inverted), "prepare to branch" split-branch ops (target address + instruction prefetch issued early; up to 3 outstanding; mispredict bubble 8→4 cycles), icache pre-load, "unzipping" (removing control-transfer conditions from the critical path), and output-dependence elimination. The claim: a **short-pipeline, statically scheduled, in-order core achieves OoO-class ILP** because the compiler does the scheduling the reorder buffer otherwise would, and the hardware only does checking.

This is the *dual* of two Phase 4 serial-chain levers and the missing bridge between them:
- D2's speculative VA→PA (Revelator 2025) predicts *addresses* in hardware; E2K instead makes *faults* deferrable in hardware and lets software do the prediction. Same goal (hoist loads past branches/barriers), opposite division of labor.
- D4's BatchedDependentLoad pass needs exactly this ISA affordance to hoist dependent/possibly-faulting loads without correctness risk.

- Why missed: the campaign's ISA section catalogued SVE/RVV, AMX/SME, scatter/gather — i.e. vector ISAs — and excluded EPIC wholesale, so the one shipped CPU where *check-deferred scalar speculation is the core mechanism* was never priced.
- Strongest evidence: Babayan ICCS 2001 (mechanism, vendor); DeMone RWT 2000 p.2 ("Each syllable … has a special flag bit which is explicitly set to invoke speculative execution"; predication/register-window/pipeline anatomy); lineage claim that the mechanism runs in *every shipped Elbrus chip from Elbrus-1 (1979) to Elbrus-16C* [VENDOR, consistent across the MCST literature].
- Single-core compliance: pure ILP; no TLP crutch.
- Cheap falsifier (1–2 days, E2f probe): software-emulate deferred faults — compile the probe kernel with loads hoisted across branches using LLVM's `!nontemporal`/recoverable-load trick or `sigsetjmp`-guarded batched loads, compare against the measured BatchedDependentLoad baseline. If hoisted-speculative ≈ batched-dependent results hold, the ISA affordance is priced.
- **Verdict: STAGE as novelty entry N-1 (high value).**

### 2.3 Register windows with hardware hidden spill/fill stack — [ACADEMIC] + [VENDOR]

Mechanism. Circular register windowing in the AMD-29K style (not SPARC overlapping windows): an extra pipeline stage translates logical→physical register numbers by base+offset; procedure entry/exit auto-adjusts the window and an **autonomous hardware spill/fill engine moves data to a separate hidden stack** (IA-64 RSE analog), removing saves/restores from the executed instruction stream. Babayan's feature list: "increased number of registers in a single procedure context window with variable size", "HW implemented spill/fill mechanism (in separate hidden stack)", three register files (int/FP, predicates, plus per-window sizing), scoreboarded issue.

- Why missed: register windows are pre-catalogued as *abandoned history*; nobody re-examined them as a **spill-elimination lever for deep software pipelining** — which is precisely what a statically scheduled wide machine needs (unrolled loops + hoisting consume registers fast).
- Strongest evidence: DeMone RWT 2000 p.2 (AMD-29K-style circular windowing, extra pipeline stage, RSE-like autonomous fill/overflow). Counter-evidence is equally strong: IA-64's RSE became a latency/complexity liability and windowed ISAs lost the market; E2K pays a pipeline stage for it forever.
- Single-core compliance: yes, but it is an ISA change — not reachable from software on shipping x86/ARM.
- Cheap falsifier: emulate the *effect* in software: leaf-function aggregation (physically inlining call chains into one giant window) + aggressive register allocation to defer spills; measure on the E2f probe. If call-overhead elimination is <2–3% on the T2 suite, the lever is dead for software-only work.
- **Verdict: STAGE as a minor entry N-3 (low expected value, cheap to kill).**

### 2.4 Loop support: hardware loop mode with recurrence "shift-register" — [VENDOR] (mechanism), [ACADEMIC] (anatomy)

Mechanism. E2K's loop-support block: loop overlapping, based register/predicate references (loop-invariant register remapping), automatic array-element address forwarding, array prefetch buffer, unroll support, and **"recurrent loop support (shift-register)"** — i.e. the hardware loop mode captures a loop body once (loop buffer) and re-executes it with loop control, induction variables, and recurrences handled by dedicated hardware. Later-document claims of up to ~23 operations/cycle issue inside loop mode [VENDOR, unverified].

- Why missed: the front-end list has µop cache / LSD / trace cache — which capture *instruction bytes/uops* — but not a loop mode that also owns **loop control, induction variables, and recurrences in hardware at VLIW width**. Closest Western analog is Blackfin/Xtensa zero-overhead loops, which are narrow, single-level, recurrence-free.
- Strongest evidence: Babayan's own feature list (elbrus2k.wikidot.com "Elbrus 2000"); DeMone's pipeline anatomy. The 23-ops figure is vendor-only — treat as ceiling not datum.
- Single-core compliance: total.
- Cheap falsifier (E2f probe, hours): pin the loop body in the icache, precompute induction registers in a custom schedule, and see how much of the claimed loop-mode gain survives without hardware support. If a plain unroll+pin schedule recovers ≥80% of it, no ISA needed.
- **Verdict: STAGE as novelty entry N-2 (medium value; unifies with the measured loop-heavy T2 kernels).**

### 2.5 Tagged data / hardware dynamic type checking — cross-reference, not new

E2K keeps Elbrus-1's hardware-checked pointers/dynamic typing as its security story (Babayan: "full, strong and efficient dynamic control of pointer handling"). Phase 4 D1 already has tagged-memory resurrection (Arm MTE, arXiv:2601.11786) and CHERI-picking. **No new entry** — but note the heritage datum: Elbrus-1 shipped hardware-checked pointers in 1979; E2K is the longest-running deployment of that idea, useful as adoption evidence in any future write-up of the D1 entries.

### 2.6 The measured numbers — the campaign's honesty anchors

| Datum | Value | Label |
|---|---|---|
| 1999 paper design claims | 135 SPECint95 / 350 SPECfp95 @ 1.2 GHz, 0.18 µm, 126 mm², 28 M transistors, 35 W | [VENDOR — never validated; DeMone's independent area estimate ~235 mm², clock "remote"] [ACADEMIC] |
| Shipped silicon | Elbrus-2C+ 500 MHz dual-core; Elbrus-4C ~800 MHz; Elbrus-8C 1.2 GHz 8-core 28 nm; Elbrus-16C 2.0 GHz 16-core 16 nm (taped out 2020; samples/limited supply trickling 2025–2026) | [MEASURED (product specs)] |
| **SPEC CPU 2017, quad-chip Elbrus-8C vs dual Xeon Gold 6230** | Elbrus **2.62× (base) – 3.15× (peak) slower** — testers expected 20–30× | [MEASURED, 2021, third-party] |
| Sberbank platform trial | Rejected: insufficient memory bandwidth, low frequency, weak integration | [MEASURED (customer trial), 2021] |
| x86 DBT | MCST-era claims 85–90% of native for translator [VENDOR, unverified]; real-world 8S x86-class throughput ~old-Core-Duo tier | [MEASURED (informal), 2020s] |
| Load-use latency | 2 cycles from 8 KB direct-mapped split L1 halves | [ACADEMIC (DeMone teardown of spec)] |

Reading for the campaign: the one hard head-to-head shows a wide statically-scheduled 8-core at 1.2 GHz landing within ~3× of a modern 20-core Xeon *system* — i.e. per-core it is far behind, and the failure modes Sberbank named (bandwidth, frequency) are the campaign's own composition-law territory: static scheduling bought nothing where the memory subsystem was the bottleneck. This is confirmatory, not contrary, evidence.

### 2.7 DBT data point — strengthen D4/Denver, don't duplicate

Phase 4 holds "Denver (translation ceiling evidence)" and "DBT-as-optimizer for T3 (Dynamo faster-than-native 10–25%)". Elbrus adds a **third, production-shipped, harder data point**: 20 years of continuous x86-translation engineering on a statically scheduled target, still materially below native (informal measurements) and never hitting the 85–90% vendor claim in visible third-party testing. **Action for merger:** append to the existing Denver entry as corroborating evidence; do not create a new entry. E2K's *hardware* DBT supports (two virtual spaces, call/return cache, self-modifying-code detection, LOCK prefix, precise-interrupt register context) are a neat enumerated checklist of "what a translator needs the ISA to provide" — worth citing when the T3 DBT-as-optimizer plan is written.

---

## 3. Heritage: BESM-6 and the Elbrus lineage

### 3.1 BESM-6 (Lebedev, ITM&VT, 1967) — [HISTORICAL→[MEASURED]]

- "Water pipe" principle: up to **14 instructions simultaneously in flight across separate control and arithmetic pipelines**; ~1 MIPS at 10 MHz on 48-bit words; **16-word buffer store for data — an explicit operand cache in 1967**; separate I-stream/operand paths; ferrite core 32→128 K words, 7 parallel I/O buses.
- Value to the campaign: a one-paragraph priority note — data buffering *ahead of the ALU* was understood in 1967; the 16-word buffer is the spiritual ancestor of the prefetch-buffer syllables E2K still carries. No lever, no entry.

### 3.2 BK-0010/BK-0011 (PDP-11 clone home computers, 1984+) — curiosity ruling

16-bit PDP-11-compatible home machines; no architecture novelty beyond the clone itself. **Ruling: curiosity, no entry.** (Sole footnote: the BK line is why "Elbrus" shares DNA with LSI-11-compatible SM EVM machines — the Soviet ecosystem had both a cloned PDP-11 track and an indigenous Elbrus track, which explains the dual "compatibility + native ISA" obsession in MCST's later design.)

### 3.3 Elbrus-1/2/3 lineage — [VENDOR, historically significant]

Babayan/MCST's own claim: **Elbrus-1 (1979): "a superscalar RISC processor with out-of-order execution, speculative execution and register renaming. Capability-based security with dynamic type checking."** Elbrus-2 (1984, 10-CPU SMP); Elbrus-3 (1991, EPIC VLIW, 16-CPU SMP) — the direct ancestor of E2K. If even partially accurate, Elbrus-1 is a decade-ahead OoO+capability machine built in TTL. Only one independent-ish scholarly treatment exists (Smirnov's Sorucom papers cover BESM; Elbrus-1 details remain largely vendor-attested) — label the whole claim [VENDOR] and treat as heritage context. **No novelty entry; feeds the §2.5 cross-reference.**

---

## 4. Setun — curiosity ruling

**Setun (MSU, Brusentsov & Sobolev, 1958): the only mass-produced balanced-ternary computer** (digits −1/0/+1, ~50 units built; Setun-70 followed in 1970 as a stack machine).

- Claims worth recording: ~63% digit-count of binary (log₃2 ≈ 0.63); negative numbers free by symmetry; vendor-era claims of ~1/7 the component count of contemporary binary machines and exceptional reliability (ran "without debugging" after assembly); 2.5× cheaper than the binary machine that replaced it at MSU; ~27,500 rubles/unit; magnetic elements at 3.5 rubles.
- **Ruling: curiosity, no novelty entry.** The information-density argument is a red herring at the gate level — binary two-input devices dominate because a trit needs ~1.58 bits of state reliability, and every "fewer wires" claim was measured against 1958 ferrite-diode economics, not transistors. Knuth's famous aside (balanced ternary as "the prettiest number system") is aesthetic, not a single-core lever. If the campaign ever needs a one-liner: *Setun proves economics, not arithmetic, pick the radix.*

---

## 5. T1 / T2 / T3 separation

- **T1 (specific workload, measured-portfolio >10×):** E2K adds nothing measured; §2.4's loop-mode emulation test could matter if the T1 workload is loop-dominated. Minor.
- **T2 (representative suite, ~5–7× measured portfolio):** N-1 (deferred-fault speculation) is the relevant one — it is the ISA-level enabler for the BatchedDependentLoad pass and the speculative-VA→PA lever; N-2 (loop mode) plausibly worth 5–15% on loop-heavy T2 segments *if* the falsifier shows the hardware does something a schedule cannot. Both cheap to test; neither yet measured.
- **T3 (legacy binaries, ~3.5–4.5× revised ceiling):** E2K is confirmatory on both sides — DBT works for compatibility (shipping 20 years) but the ceiling is real (2.62–3.15× system-level deficit against a modern Xeon is mostly clock/core-count/memory, *not* translation overhead; the translation-specific overhead remains unquantified in public data — flag as an open measurement). Merger action: append to Denver/D4 DBT entries.

---

## 6. Novelty entries staged (DO NOT merge — for the phase-5 DB editor)

### N-1 — Deferred-fault explicit speculation (E2K-class): statically-scheduled OoO substitute
- **Mechanism:** per-syllable speculation flag set by the compiler; hardware records faults of speculative ops and resolves them at commit with precise register context; combined with 32 predicate regs and split prepare-to-branch. Lets an in-order short-pipeline wide core hoist loads/ops past control flow without an OoO window or fault-squashing machinery.
- **Why missed:** Phase 4 excluded "VLIW/EPIC" as a class; E2K is the one shipped EPIC-descendant where *scalar check-deferred speculation is the central mechanism*, and it is still deployed in 2025/2026 silicon.
- **Strongest evidence:** Babayan, "E2K Technology and Implementation", Springer LNCS 2001 (mechanism [VENDOR]); DeMone, Real World Tech, 2000 (independent instruction/pipeline anatomy [ACADEMIC]); Elbrus-1 (1979) lineage claim [VENDOR]. No third-party IPC measurements exist — the performance claim itself is [SPECULATIVE] until someone runs one.
- **Single-core compliance:** total.
- **Relation to existing entries:** dual of D2 speculative VA→PA (predict address in HW vs defer faults in HW); prerequisite affordance for D4 BatchedDependentLoad. Cross-link, don't double-count.
- **Cheap falsifier:** 1–2 days in the E2f probe — hoisted loads + deferred fault handling (recoverable loads / signal-guarded batch) vs the measured 4.2× batched baseline.

### N-2 — Wide hardware loop mode with induction/recurrence support (E2K loop buffer + "shift-register")
- **Mechanism:** loop body captured once in a loop buffer and re-executed at full width with hardware loop control, based-register/predicate remapping, automatic array-address forwarding, and hardware recurrence shift-registers. Claims up to ~23 ops/cycle in loop mode [VENDOR, unverified].
- **Why missed:** front-end catalogued LSD/µop-cache/trace-cache (instruction capture) but not loop-*execution* capture with induction and recurrences owned by hardware at VLIW width.
- **Strongest evidence:** Babayan's own architecture feature list (elbrus2k mirror) [VENDOR]; mechanism consistent with DeMone's pipeline description [ACADEMIC]. Zero independent measurements.
- **Single-core compliance:** total.
- **Cheap falsifier:** hours in E2f probe — unroll + icache-pinned loop + precomputed induction regs; if ≥80% of the conceptual gain is recovered by scheduling alone, the hardware is unnecessary.
- **Expected value:** 5–15% on loop-heavy T2 segments, *conditional on the falsifier*.

### N-3 — Register windows with autonomous hidden spill/fill stack (29K-style circular windows)
- **Mechanism:** circular windowing + base-offset logical→physical register translation stage + hardware spill/fill engine to a hidden stack, removing call/return save-restore from the executed stream.
- **Why missed:** treated as abandoned history; not re-examined as the spill-relief lever that deep software pipelining requires.
- **Strongest evidence:** DeMone RWT 2000 p.2 [ACADEMIC]; counter-evidence: IA-64 RSE latency/complexity; windowed ISAs extinct in mainstream.
- **Single-core compliance:** yes, but ISA-level — software can only emulate the effect (call-chain inlining + deferred spills).
- **Cheap falsifier:** leaf-aggregation experiment, ~1 day; kill threshold <2–3% on T2 suite.
- **Expected value:** low. Stage for completeness; expect to mark dead.

### Evidence-updates (append to existing entries, no new entries)
- **Denver translation-ceiling (D1/excluded):** append Elbrus as a second, production-shipped, 20-year data point; note the 85–90% translator claim [VENDOR] vs informal measured reality.
- **D4 DBT-as-optimizer for T3:** append the enumerated E2K hardware-DBT support list (two virtual spaces, call/return cache, SMC detection, LOCK prefix, precise-interrupt context) as the "what the ISA must provide" checklist.
- **D1 tagged memory/CHERI-picking:** append Elbrus-1 (1979) + E2K as the longest-running hardware-checked-pointer deployment.

### Dropped threads
- Setun ternary (radix choice is economics-bound, no single-core lever). BESM-6 (priority footnote only). BK-0010 (clone, nothing). Self-resetting/differential circuit logic (25–30% clock-frequency claim is 1990s board-era design, unverifiable, not an architecture lever).

---

## 7. Sources

1. B. Babayan, *E2K Technology and Implementation*, Springer LNCS (ICCS 2001) — mechanism, feature lists (mirror: elbrus2k.wikidot.com "Elbrus 2000", Babayan's own text).
2. P. DeMone, *From Russia, With Skepticism*, Real World Tech, Aug 13 2000 (pp. 1–6) — independent anatomy, area/power critique, "VLI-CISC" framing.
3. K. Diefendorff, *The Russians Are Coming*, Microprocessor Report, Feb 15 1999 — original claims (135/350 SPEC95).
4. Tom's Hardware (2021): Elbrus-8C SPEC CPU 2017 quad-chip vs dual Xeon Gold 6230 (2.62–3.15×); Sberbank trial ("completely unacceptable platform"); gaming benchmarks (RX 580, ~2010-era titles).
5. Wikipedia: Elbrus-8S, BESM-6, Setun, Register window (shipping-spec cross-check).
6. A. Smirnov, *Some Hardware Aspects of the BESM-6 Design*, Sorucom 2006 (HAL hal-01568415) — BESM-6 "water pipe", 16-word buffer.
7. Brusentsov & Malinovsky, *Ternary Computers: The Setun and the Setun 70* (HAL hal-01568401) — Setun economics/claims.
8. MCST/TAdviser 2025–2026 news lines — Elbrus-16C samples, Elbrus-2C3/4C production status (low confidence, conflicting reports; treat as [SPECULATIVE] status, not performance).

---
## From s4_supercomputers
(no staged novelty section found — see report directly)