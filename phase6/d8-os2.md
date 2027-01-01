# Phase 6 — Division: OS and Runtime — Worker d8-os2

**Worker:** d8-os2 (Phase 6, single-core-10x-research campaign)
**Date:** 2027-01-01
**Repo:** /Users/nikolassapalidis/single-core-10x-research
**Output:** this file only (staged for the phase-6 DB editor). No git, no other files touched.

---

## What I read (mandatory deconfliction inputs, in order)

1. `AGENTS.md` — evidence rules, label taxonomy, single-core purity rule.
2. `FINDINGS_MAP.md` — all-phase graded map; Phase 5 = 64-worker swarm, wave-1 merged.
3. `phase4/NOVELTY_DB.md` (full, 87 lines).
4. `phase5/NOVELTY_DB.md` (full, 2,423 lines — all sections read, incl. f2a_os_runtime,
   f5a_isa, f6a_math, f7a_datastructures, f8a_compilers, f11a_autodiscovery, f12a_alternative,
   s3_elbrus, s4_supercomputers).
5. Keyword deconfliction sweep over `optimization_techniques/{technique_compendium,software,memory,compiler}.md`
   and `phase2/`, `phase3/` lane reports (grep for io_uring / page fault / hugepage / allocator /
   JIT / warmup / nohz / syscall) — the compendium carries only three generic OS/runtime lines:
   "huge pages 2–15% (TLB-heavy) [PROVEN]", "syscall/ioctl elimination: vDSO, io_uring-style
   batching, ~100s of cycles", "page-fault avoidance: pre-faulting, MAP_POPULATE, huge pages".

## Deconfliction — what is already catalogued (I checked; NOT re-logged)

My mission's named items are **largely already in the phase-5 DB** (section `f2a_os_runtime`):

- **Exgen-Malloc** single-thread allocator (F2-05.1, IEEE CAL 2025 / arXiv:2510.10219,
  1.05× over mimalloc) — catalogued. I add nothing to it.
- **Allocator metadata I-cache/dTLB pollution** (F2-05.2, NextGen-Malloc HotOS'23,
  SpeedMalloc) — catalogued, incl. the single-core-compliant software translation.
- **io_uring single-issuer (non-SQPOLL)** (F2-05.3, arXiv:2512.04859, 3–5× vs libaio on
  4 KiB random reads single-threaded; SQPOLL flagged non-compliant) — catalogued.
- **Library-OS / UKL / Unikraft substrate swap for T3** (F2-05.4) — catalogued.
- **Hybrid-scheduler pin-or-accept-variance** (F2-05.5) — catalogued.
- **OS-tax table** (syscall 50–100 ns / 700–1,400 cyc mitigated; page fault 1–2 µs;
  context switch 1.3–10 µs; vDSO 157 cyc) and **managed-runtime floors** (V8 tier ladder,
  JVM C2 ~1.1–1.6× of C, GraalVM Native Image) — catalogued.
- **mimalloc/jemalloc single-thread knobs** (narenas:1, background_thread:false,
  per-thread-cache limits): config-only, marginal; covered in spirit by F2-05.1's
  "delete the multi-core tax" finding. **No entry** — nothing measurable to add.
- **Huge pages (generic)** — compendium C6, 2–15% TLB-heavy [PROVEN]. My mTHP/contpte
  entries below are the *2024–26 specifics* the generic line does not cover.
- **Maple tree** (f7a D6) — kernel VMA structure; adjacent, not re-logged.
- **PreFix/HALO post-link heap layout** (phase4 D4) — not re-logged.

Everything below is **new relative to all four catalogues** (I state the closest
catalogued neighbor for each entry).

## Method

**12 web searches attempted; 10 returned results, 2 rate-limited (429) and retried
later successfully; no search abandoned.** Pace: 30–60 s spacing after the first 429s.
Citation chasing: followed primary sources (USENIX/ACM/LKML/Patchew/JEP/V8 blog)
rather than summaries wherever the search surfaced them; every number below is
quoted with source and baseline. No benchmark was run by this worker (report-only
phase); all falsifiers are designed, not executed.

---

## Entries (STAGED — do not merge from here)

### OS-1 — XRP: in-kernel storage functions with eBPF (kernel-internal syscall/function elimination) — T1 [ACADEMIC, MEASURED in-paper]

- **Mechanism.** XRP (Zhong et al., "XRP: In-Kernel Storage Functions with eBPF,"
  OSDI **2022**, USENIX; Columbia/UPM) lets a user program register an eBPF hook
  that executes **inside the NVMe driver's completion path**: a logical index
  lookup (e.g., B+tree internal-node reads) is chained back into the driver as
  it completes, never returning to userspace and never re-entering the block
  layer, VFS, or syscall boundary. It bypasses most of the Linux storage stack,
  which the paper shows nearly *doubles* NVMe access latency at microsecond
  device times. Measured: **up to 49% latency reduction / up to 2.5× throughput**
  for small-read index workloads vs the normal kernel path.
- **Novelty.** Closest catalogued: F2-05.3 (io_uring, arXiv:2512.04859) removes
  syscalls from the *submission* path but still executes the full block/VFS stack
  per I/O; F2-05.4 (Unikraft/UKL) removes the boundary wholesale at substrate
  cost. XRP is a third, cheaper mechanism: **keep the kernel, move the loop body
  into it** — function placement, not boundary removal. Not in any DB.
- **Evidence class:** [ACADEMIC] with in-paper [MEASURED] numbers (peer-reviewed
  OSDI'22; open-source implementation).
- **Single-core applicability:** compliant — the hook runs in the same core's
  softirq/interrupt context; no second processor required. (Flag: under
  interrupt-steering configurations the completion may land on a housekeeping
  core; pin IRQs to the hot core to stay pure.)
- **Potential gain (honest band):** on storage-resident T1 workloads with
  I/O-shaped critical paths, 1.3–2.5× on the I/O segment [MEASURED band from
  paper]. ~0 for in-cache compute kernels. Does not move the 10× endgame.
- **Implementation cost:** moderate — requires eBPF-annotated data structure
  (XRP targets B+tree lookups in their RocksDB/wiscbench integrations); Linux
  support exists (NVMe + XRP patch series).
- **Cheapest falsification experiment (~1 day):** run a single-threaded
  B+tree-point-lookup-over-NVMe microbenchmark three ways — read() loop,
  io_uring single-issuer, XRP — under the EV-1 paired A/B + Welch protocol
  (phase4 D8); sink-verify returned bytes. Kill if XRP < 1.1× over io_uring.

### OS-2 — mTHP + arm64 contpte: the 2024–26 anonymous-memory fault/TLB amortization wave — T2 [MEASURED, kernel; ACADEMIC analysis]

- **Mechanism.** Multi-size THP (mTHP, merged Linux 6.8, Ryan Roberts/ARM;
  LWN 954094/953716; Patchew v8 series) lets anonymous faults allocate **order-1
  to order-4 folios (16 KiB–1 MiB on 4K-base)** instead of only 4 KiB or 2 MiB:
  (a) **page faults amortized** — one fault installs up to 256 pages with batched
  PTE and rmap manipulation; (b) **arm64 contiguous-PTE (contpte, 6.9)** marks 16
  adjacent PTEs so hardware coalesces them into **one TLB entry** (64 KiB reach
  per entry on 4K-base). Enabled per-size via
  `/sys/kernel/mm/transparent_hugepage/hugepage-XXkb/enabled`; opt-in.
- **Measured:** kernel-compilation improvements **up to ~10%** (largest on
  high-core ARM64, per Roberts' patch cover letters and the LPC 2024 benchmark
  deck "Multi-sized THP Performance Benchmarks and Analysis on ARM64"); memory
  −1% to +2%. On the campaign's reading, the *single-thread* share of those
  numbers (fault amortization + TLB reach) is the part that transfers; the
  multicore tail of the benchmark rigs inflates the headline.
- **Novelty.** Compendium's huge-page entry (C6, "2–15% TLB-heavy [PROVEN]") is
  generic and pre-mTHP; no DB entry covers mTHP, contpte, or folio-granularity
  fault batching. New.
- **Evidence class:** [MEASURED] (kernel-tree benchmarks, LWN/LPC primary
  sources); single-thread-specific numbers are [MODEL] until re-measured.
- **Single-core applicability:** the two mechanisms (fewer faults, larger TLB
  reach) are pure single-thread wins; contpte is a hardware TLB affordance used
  by one thread. No multicore dependency in the mechanism.
- **Potential gain (honest band):** 3–10% on large-heap pointer-heavy T2
  segments [MEASURED class]; up to the 2–15% TLB-heavy band where working sets
  exceed L2 TLB reach. Composes with the layout law (fewer, larger contiguous
  extents strengthen allocator-address-order locality).
- **Implementation cost:** near zero on 6.8+ (sysfs enable + allocator alignment);
  requires Linux test rig (campaign's M-series box needs a Linux ARM partition
  for contpte).
- **Cheapest falsification experiment (~half day):** hash-join with a 2–8 GB heap
  under {4K pages, mTHP 64K, THP 2M} on Linux/arm64, kperf/PMU counting dTLB
  misses + fault counts, EV-1 paired A/B. Kill if dTLB-miss reduction <1% of
  cycles.

### OS-3 — The THP dark side: khugepaged stalls and synchronous compaction as a *hidden single-thread tax* — T2 (de-rating entry) [MEASURED, practitioner-grade]

- **Mechanism.** THP `always` mode makes every anonymous fault attempt a 2 MiB
  allocation; on failure it can run **synchronous memory compaction in the
  faulting process's context** (ms-class stalls), and the background
  **khugepaged** scanner (collapse 512×4K → 2M) runs on the same cores and holds
  locks. Practitioner measurements across DB stacks (Redis/PostgreSQL/MongoDB
  guidance; e.g., Alexandr Nikitin's measured THP writeup; vendor DB docs) report
  p99 regressions with THP-on and **~60% p99 latency reduction from THP=never**
  in the worst reported cases; counters `compact_stall`, `thp_fault_alloc`,
  `thp_collapse_alloc` expose it. Panwar et al., "Making Huge Pages Actually
  Useful" (**ASPLOS 2018**, Illuminator) is the academic anchor: fragmentation +
  unmovable pages make huge-page promotion expensive, and they redesign promotion
  to fix it.
- **Novelty.** The DBs log huge pages only as a win (C6). The *anti-lever* —
  that the same mechanism, unmanaged, is a 10–30%+ tail/stall tax on large-heap
  single-thread workloads, and that `madvise`-mode + explicit promotion is the
  correct OS posture — is uncatalogued. This is a **de-rating/correctness entry**
  protecting the portfolio from a silent confound (same spirit as D8's scheduler
  confound).
- **Evidence class:** [MEASURED, practitioner/blog-grade for the p99 numbers;
  ACADEMIC for the mechanism (ASPLOS'18)].
- **Single-core applicability:** total — compaction and khugepaged work execute
  on the hot thread's core; nothing here needs a second core (in fact isolation
  from housekeeping is impossible on a truly single-core host, which strengthens
  the madvise-mode recommendation).
- **Potential gain:** 0 (preventive). Removes ms-class stalls and a 1–30% tail
  tax from T2 large-heap runs.
- **Cheapest falsification experiment (~1 hour):** run the E2f probe with a 4 GB
  heap under THP {always, madvise, never}, reading `compact_stall` deltas;
  paired A/B. If stall-free on our rig under `always`, demote to T3/legacy-only
  concern.

### OS-4 — MADV_POPULATE_READ/WRITE + the large-heap first-touch budget — T2 evidence-update [MEASURED, LKML] + [MODEL] composition

- **Mechanism.** `MADV_POPULATE_READ`/`MADV_POPULATE_WRITE` (Linux 5.14,
  Hildenbrand/Red Hat) prefault a range with fault-batching inside the kernel:
  measured **~2.5× faster than MAP_POPULATE / manual touching** (0.064 vs
  0.159/0.167 ms per 2 MiB anonymous mapping; LKML patch benchmarks).
  Compendium's "page-fault avoidance: pre-faulting, MAP_POPULATE" line predates
  these flags and carries no numbers.
- **The large-heap budget (MODEL from catalogued per-fault cost).** A 100 GB heap
  first-touched at 4 KiB = ~25 M faults × ~1 µs (F2-05's measured cost) ≈
  **25 s of pure fault tax**; at 2 MiB THP it is ~50 k faults ≈ 50 ms; prefaulted
  with POPULATE+THP it is amortized kernel time near the 0.064 ms/2 MiB line ≈
  3 s. Any single-thread T1 workload with a large heap pays one of these; the
  campaign's cost model has no line item for it.
- **Novelty:** evidence-update to a catalogued line (new flags + first numbers
  + the budget arithmetic); staged as an update, not a new class.
- **Evidence class:** [MEASURED, kernel-mailing-list grade] for the flags; [MODEL]
  for the 100 GB arithmetic (composable from measured per-fault costs).
- **Single-core applicability:** total; single-threaded prefault.
- **Potential gain:** removes up to tens of seconds of setup tax on large heaps;
  steady-state gain ~0.
- **Cheapest falsification experiment (~1 hour):** allocate + touch a 64 GB heap
  via {manual touch, MAP_POPULATE, MADV_POPULATE_WRITE} × {4K, THP}; wall-clock
  the prefault phase; verify the 2.5× and the fault counts in /proc/vmstat.

### OS-5 — VMFUNC/EPTP-switching as a 134-cycle system-call-class transition — T2 (niche) [MEASURED mechanism, SPECULATIVE as OS feature]

- **Mechanism.** Intel VMFUNC(0) EPTP switching changes the active EPT from ring 3
  in **~122–134 cycles** (measured on Skylake i7-6700K: 134 cyc EPTP switch vs
  301 cyc VM exit; LKML KVM patch-measurement ~122 cyc) — versus the catalogued
  700–1,400 cycles for a syscall with KPTI-era mitigations. Lineage: Dune
  (OSDI'12, faults-as-syscalls in user space), SkyBridge (EuroSys'19, VMFUNC-based
  IPC for microkernels). An OS could map a read-only "kernel-lite" EPT (vDSO-like
  fast paths, per-thread stats pages, safe string ops) behind a VMFUNC and turn a
  class of syscalls into 134-cycle user-mode calls with a hypervisor-enforced
  boundary.
- **Novelty.** The vDSO pattern is catalogued; EPT-switch-as-syscall with a
  measured cycle price is not. Adjacent to F2-05.4 (library OS) but requires no
  substrate swap — the kernel stays.
- **Evidence class:** [MEASURED] for the transition cost; [SPECULATIVE] for the
  OS-feature design (no shipping kernel does this; Telekinesis-class papers
  exist but I could not re-verify their exact numbers this session — dropped
  rather than half-claimed).
- **Single-core applicability:** compliant — pure transition-cost reduction, one
  thread. Flag: requires VT-x + hypervisor cooperation; on bare metal it is a
  kernel change.
- **Potential gain (honest band):** bounded by the syscall share of runtime —
  <1–2% for T1/T2 compute kernels (per F2-05's OS-tax verdict), up to 10–30% for
  syscall-heavy segments (transition count × ~1,000 cycles saved).
- **Cheapest falsification experiment (~1 day):** on any KVM host, build a
  toy EPT-switch pair (two EPTs, one VMFUNC) and measure ring-3 round trips vs
  `getppid` with/without mitigations under EV-1; kill if the saving <3× per
  transition or if setup exceeds the compute-kernel syscall budget.

### OS-6 — UINTR (user interrupts): kernel-free notifications, with a purity flag — T2 (niche) [MEASURED]

- **Mechanism.** Intel UINTR (Ice Lake+) delivers interrupts to user-mode
  handlers without kernel mediation; measured (SIGMETRICS'25 "Understanding
  Intel User Interrupts"; LWN 871113): **~9× faster than eventfd, ~16× faster
  than signals, up to 6× faster than `sigprocmask`-class calls** for
  notification-shaped transitions.
- **Novelty:** nothing in the DBs covers user-mode interrupt delivery.
- **Evidence class:** [MEASURED] (peer-reviewed SIGMETRICS/POMACS'25 + LWN).
- **Single-core applicability: FLAGGED.** UINTR's headline use is cross-thread
  notification (needs another execution context — multi-core by definition).
  The single-thread use is narrow: a timer-armed user interrupt to the same
  thread can replace sleep/poll/futex-wait syscalls in single-thread event
  loops. Log as niche with the flag; do not book into portfolio math.
- **Potential gain:** up to the syscall-tax share of event-loop wait paths
  (<2% typically); near-zero for compute kernels.
- **Cheapest falsification experiment (~half day):** single-thread timer loop:
  `clock_nanosleep` vs UINTR timer-delivered wake on an Ice Lake+ box, EV-1
  paired A/B.

### OS-7 — Warmup-tax elimination for tiered runtimes: checkpoint/restore, code caches, AOT caches — T1/T3 [MEASURED, vendor]

- **Mechanism.** The catalogued tier-ladder floors (F2a §3) price *steady-state*;
  the **warmup tax** (interpreter/baseline-tier execution + compilation cycles
  stolen from the single measured core) was never priced as an *eliminable*
  cost. Four measured eliminations exist:
  - **CRaC / OpenJDK checkpoint-restore:** restore from a warmed snapshot —
    **53 ms vs 4,352 ms cold start** (crac.org published figures); AWS Lambda
    SnapStart (built on CRaC) reports up to ~10× faster Java startup [VENDOR
    MEASURED].
  - **JEP 483 AOT cache (Java 24, Project Leyden):** pre-loaded+linked class
    cache from a training run — **42% faster startup** (Spring PetClinic
    4.486 s → 2.604 s) [VENDOR MEASURED, JEP].
  - **V8 code cache:** 20–40% parse/compile-time reduction, ~80% hit rate on
    cacheable scripts [VENDOR MEASURED, v8.dev].
  - **GraalVM PGO native images** (already catalogued in F2a's floor section as
    "PGO-instrumented native images close most of the AOT gap") — the ceiling
    side of the same class.
- **Novelty.** The DBs have the tier ladder and the AOT-vs-JIT trade, but no
  entry treats *warmup itself* as a removable cost with measured mechanisms.
  New as a class.
- **Evidence class:** [MEASURED, vendor/production-grade]. All numbers are
  startup/warmup, not steady-state throughput — honest band accordingly.
- **Single-core applicability:** compliant — the tax is inherently single-core
  (background JIT compile threads steal the measured core's cycles; snapshot/
  restore and caches remove the compile work entirely). Flag: snapshot/restore
  needs a prior warmed execution (amortized elsewhere, fine) and caches need a
  training run (same).
- **Potential gain (honest band):** for **short-lived single-thread T1 runs**
  (CLI tools, per-request fork/exec, CI jobs, batch-of-many-small-runs), 2–10×
  on the warmup segment [MEASURED band]; steady-state ~0. For long T2 runs,
  negligible.
- **Implementation cost:** low for code caches (flags), moderate for CRaC
  (fd/state hygiene), zero for JEP 483 (JDK 24 default tooling).
- **Cheapest falsification experiment (~1 hour):** take a managed-runtime
  harness (e.g., a JVM microbench), measure cold-start, warmed steady-state,
  and CRaC-restored run under EV-1; verify the warmup share of total runtime
  exceeds 30% before crediting the class for any T1 portfolio.

### OS-8 — The single-hot-thread OS mode: composed isolation policy — T2 (composition entry, [MODEL] over [MEASURED] parts) 

- **Mechanism.** What an OS could change *today, config-only*, to give one hot
  thread more, assembled from measured components:
  1. **Tick suppression + isolation:** `nohz_full` + `isolcpus` + `rcu_nocbs` +
     IRQ steering reduces on-core interference from 11.5 ms-class interruptions
     to **2.5–15 µs**; timer tick costs ~0.57 µs and (contrary to folklore) most
     ticks are sub-µs and under-measured (kernel docs; HFT tuning literature;
     multikernel.io 2026 analysis). A ~1 Hz residual tick is irreducible.
  2. **Mitigation posture:** with mitigations on, syscall-heavy single-thread
     workloads carry a **5–30%** overhead (KPTI worst; PCID/hardware-fixed ≈5%);
     `mitigations=off` recovers 15–30% on such segments [MEASURED, NSA
     guidance + practitioner benchmarks; consistent with F2-05's 1,428-vs-157
     cycle clock_gettime split].
  3. **Cache/TLB shield:** Intel RDT/CAT way-partitioning can shield the hot
     thread's LLC ways from kernel threads/housekeeping — but measured evidence
     says isolation is **incomplete** (shared data, memory-bandwidth side
     effects; "A Closer Look at Intel RDT," RTNS'22) and near-worthless on an
     otherwise idle core. **Negative-leaning sub-entry:** book it only for
     co-tenanted deployments.
  4. **Pinning** (F2-05.5, catalogued): affinity as a precondition, not an
     optimization.
- **Purity flag (honest):** `nohz_full` requires ≥1 housekeeping core — the
  *measured thread* stays single-threaded, but strict single-CPU isolation is
  impossible; state as "one hot thread, OS-supported by a background core" in
  any portfolio claim.
- **Novelty.** The pieces exist scattered (F2-05.5 covers pinning; D8 covers the
  confound); the composed policy + jitter arithmetic + mitigation-portion band
  is new. This is the phase-6 answer to the mission's "what could an OS change."
- **Evidence class:** parts [MEASURED]; composition [MODEL].
- **Potential gain (honest band):** throughput +1–3% on an idle dedicated
  machine (tick + housekeeping removal); +15–30% on syscall-heavy segments with
  mitigations off; latency-tail (not mean) improvements of 2–3 orders of
  magnitude under load. Composes with everything else because it touches no
  measured bottleneck (saturation-law-legal).
- **Cheapest falsification experiment (~half day):** E2f probe under {default,
  full isolation mode, isolation+mitigations=off} on a Linux x86 box, paired
  A/B; decompose via EV-2 counters.

### OS-9 — FUSE over io_uring (Linux 6.14): per-core shared-memory rings for user-space filesystems — T1 (niche) [MEASURED]

- **Mechanism.** FUSE-over-io_uring (merged 6.14; LWN 997400/1004358) replaces
  the FUSE /dev/fuse context-switch+copy channel with per-CPU shared-memory
  request/response rings; measured **2.42× single-job direct-I/O read
  throughput** (up to 2.83× at 2 jobs), ~50% latency reduction at depth.
- **Novelty:** adjacent to F2-05.3 (io_uring) but a distinct kernel mechanism
  (in-kernel ring handoff to a user-space filesystem daemon); not catalogued.
- **Evidence class:** [MEASURED, kernel-tree + LWN].
- **Single-core applicability:** single-job numbers exist (2.42×); daemon may
  want its own core — flag; on a single CPU the daemon and the FS client share
  the core and the win shrinks toward the context-switch-elimination share.
- **Potential gain:** only for FUSE-backed T1 workloads (network FS, custom
  FS); band 1.2–2.4× on the FUSE segment.
- **Cheapest falsification experiment (~half day):** FUSE passthrough FS,
  /dev/fuse loop vs 6.14 fuse-over-io_uring, single job, EV-1.

### OS-10 — io_uring passthrough (IORING_OP_URING_CMD): bypassing VFS+block for NVMe — T1/T2 extension [MEASURED, blog-grade rigor]

- **Mechanism.** Raw NVMe command submission through io_uring passthrough
  bypasses VFS and the block layer; reported **~20% throughput gains / reduced
  per-I/O CPU cost** and sub-10 µs single-thread read latencies in DBMS-class
  setups. Logged as an **extension** to catalogued F2-05.3 (same submission
  machinery, deeper bypass); blog/vendor-grade sources only (the arXiv DBMS
  paper behind F2-05.3 discusses but does not headline passthrough numbers).
- **Single-core applicability:** compliant (single submitter thread).
- **Cheapest falsification experiment (~1 day):** fio `io_uring_cmd` vs
  `io_uring` engine, 4 KiB random reads, single job, QD1 and QD8; kill if
  <5% at QD1.

---

## Dropped / unverifiable threads (honesty ledger)

- **Telekinesis (VMFUNC-based user/kernel fast calls, 2019):** surfaced only as
  citation fragments; exact measured numbers not re-verified this session →
  mechanism carried in OS-5 via the verified 122–134-cycle VMFUNC measurements;
  the paper's own numbers dropped.
- **Generic "batched page-fault syscall" research proposals:** searched for a
  primary source (fault batching beyond mTHP/POPULATE); nothing primary found →
  dropped rather than inventing. mTHP's in-kernel batched PTE work (OS-2)
  covers the mechanism that actually shipped.
- **per-VMA lock (6.4):** reduces mmap_lock *contention* — a multi-core win by
  construction; excluded on purity grounds, not logged.
- **io_uring SQPOLL:** already catalogued as single-core-non-compliant (F2-05.3);
  not re-litigated.
- **"Making Huge Pages Actually Useful" as a technique:** it is an academic
  promotion redesign; folded into OS-3 as the mechanism anchor rather than a
  separate entry.
- **mimalloc/jemalloc single-thread config knobs:** no new measured result
  found; covered in spirit by catalogued F2-05.1. No entry.

## Single-core purity audit of my own entries

| Entry | Purity | Note |
|---|---|---|
| OS-1 XRP | compliant | hook runs on the hot core's IRQ context; pin IRQs |
| OS-2 mTHP/contpte | compliant | mechanism is per-thread faults/TLB |
| OS-3 THP dark side | compliant | stalls execute on the hot core |
| OS-4 POPULATE | compliant | single-threaded prefault |
| OS-5 VMFUNC | compliant | one thread, hardware transition |
| OS-6 UINTR | **FLAGGED** | headline use is cross-thread; single-thread use narrow |
| OS-7 warmup elim. | compliant | tax is inherently single-core |
| OS-8 OS mode | **FLAGGED** | needs ≥1 housekeeping core; hot thread itself single |
| OS-9 FUSE io_uring | partial | daemon may want a second core |
| OS-10 passthrough | compliant | single submitter |

## Portfolio integration note (for the DB editor)

This division's honest ceiling remains the phase-5 verdict: the OS tax is
~1–2% for steady-state compute kernels and this cycle's finds do not move the
10× endgame. The *deltas* that matter: (a) OS-2/OS-3/OS-4 make large-heap
**setup and TLB costs** a first-class line item in the cost model (up to
seconds–tens of seconds + 3–10% steady state); (b) OS-1/OS-9/OS-10 upgrade the
I/O segment from io_uring's 3–5× toward kernel-bypass-class behavior *inside*
the kernel; (c) OS-7 gives short-lived managed-runtime T1 runs a 2–10×
warmup-segment lever; (d) OS-3 and OS-8 are confound-removal entries protecting
every other measurement in the campaign.

---

## TOP-3 strongest findings

1. **OS-2 + OS-4 — the mTHP/contpte/POPULATE wave (2024–26):** anonymous-memory
   fault and TLB costs on large heaps, the exact "page-fault costs for large
   heaps" the mission named, now have measured, shipped, config-only answers:
   64K-class folios (one fault per 64 KiB, one contpte TLB entry per 64 KiB,
   ~3–10% steady state, up to ~10% on kernel-build-class workloads) plus
   ~2.5× faster prefaulting — and the honest budget arithmetic (25 s of fault
   tax per 100 GB at 4K) that makes it mandatory for any large-heap T1 run.
   Half-day falsifier with PMU counters.
2. **OS-1 — XRP (OSDI'22):** the third syscall-elimination mechanism the
   campaign lacked — not removing the boundary (library OS) nor batching
   submissions (io_uring) but *moving the loop body into the kernel's driver
   completion path* (up to 2.5×/49% on small-read index workloads, eBPF-hooked,
   single-core compliant). Extends the I/O-segment portfolio beyond io_uring.
3. **OS-7 — warmup-tax elimination as a class (CRaC 53 ms vs 4,352 ms; JEP 483
   42% faster startup; V8 code cache 20–40%):** tiered-runtime warmup is the
   one managed-runtime cost that is *removable* rather than amortizable, it
   matters exactly for short-lived single-thread workloads, and every
   mechanism is measured and in production today. The catalogued tier ladder
   (F2a) prices the floor; this entry prices the door.
