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
