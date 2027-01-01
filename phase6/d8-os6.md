# D8-OS6 — Closure Audit: Division 8 (OS & Runtime), Wave 6 (Final Planned Worker)

- **Division:** 8 — OS & runtime
- **Worker:** d8-os6 (wave 6, worker 6 — final planned worker for this division)
- **Date:** 2027-01-01
- **Repo:** /Users/nikolassapalidis/single-core-10x-research
- **Output:** exactly this file (`phase6/d8-os6.md`). No git commands run; no other file modified.
- **Mandate:** closure. Five prior waves covered allocators (W4), TLB/translation (W1), syscalls/I-O (W2), the JIT/AOT runtime tax (W3), and scheduler/QoS/pinning (W5). This worker audits coverage of the division's space, names what was never searched, prices the named gaps (interrupt overhead on a busy single core; timer/coalescing effects — both named in the mission), and closes the division honestly.

---

## 0. What I read (deconfliction inputs, in order)

1. `AGENTS.md` — evidence rules, label taxonomy, T1/T2/T3 discipline, single-core purity rule.
2. `FINDINGS_MAP.md` — full graded map (STRONG/WEAK/PENDING), the phase-6 rows, and the relaunch queue.
3. `phase6/SYNTHESIS.md` — full, including all three addenda (wave-5 falsifiers, E3.0b closure, hypergraph/composition-model status).
4. `phase6/NOVELTY_DB.md` (4,072 lines) — full outline swept; read line-by-line: the complete Division-8 sections of all five waves (D8-OS-1..7 wave 1, D8-OS2-1..10 wave 2, D8-OS3-1..7 wave 3, D8-OS4-1..5 wave 4, D8-OS5-1..7 wave 5), the wave-5 closure-audit exemplars (d6-algo5, d9-hist5, d2-exec5 sections) to match closure format, plus Appendices A/B (deconflicted-out and dropped threads).
5. **All five sibling reports in full:** `d8-os1.md` (promotion/TLB lane), `d8-os2.md` (syscall/IO/OS-mode lane), `d8-os3.md` (JIT/AOT runtime tax), `d8-os4.md` (allocators/first-touch/compression), `d8-os5.md` (scheduler/QoS/uncore).
6. Keyword sweeps for this audit's target topics across the DBs and phase6 reports: `interrupt`, `IRQ`, `timer`, `coalesc`, `slack`, `tick`, `C-state`, `idle`, `seccomp`, `container`, `dirty`, `writeback`, `userfaultfd`, `coroutine`, `fiber`, `AF_XDP`. Result: interrupts appear only as (a) D8-OS-5 shootdown noise, (b) OS-2/§8 (d8-os2) nohz/tick suppression (~0.57 µs/tick, ~1 Hz residual, isolation mode), (c) one unpriced mention of "timer leeway/coalescing" inside D8-OS5-1's five-mechanism list, and (d) D8-OS5-4's Windows-parking tail note. Timer slack/leaving coalescing unpriced, C-state/idle-exit latency, seccomp/container tax, writeback throttling, userfaultfd, and userspace context-switch cost: **zero hits** anywhere in the repo.

**Deconfliction statement.** Everything below is either (a) absent from all catalogues (phase-1 compendium, phase-4/5/6 DBs), or (b) an explicit extension of a catalogued entry, named as such per entry. Nothing already catalogued is re-logged: the syscall-tax table (F2a), io_uring/XRP/VMFUNC/UINTR (OS2-1/5/6), THP/mTHP/MADV family (D8-OS-1..4, OS2-2..4), allocators (OS4), and the QoS/pinning decomposition (OS5-1..7) are not repeated.

## Method

9 web searches, no rate-limit events encountered (no 429s; pacing rule not triggered). Primary sources chased where surfaced: Linux man-pages (PR_SET_TIMERSLACK), Apple's power-efficiency white paper, Boost.Context performance documentation, LKML patch threads (via ratoskr mirror), Northwestern TR (DIP), FAU INTSPECT paper, USENIX/ACM items. Practitioner-grade numbers are labeled as such and banded. No benchmarks were run by this worker (report-only closure audit); all falsifiers are designed, not executed. Unverifiable threads were dropped (§5).

---

## 1. Coverage audit: what the five waves searched vs. the division's full space

The division's space, enumerated as "OS + runtime costs and levers on one core," decomposes into ten lanes. Coverage verdict per lane:

| # | Lane | Wave(s) | Status | Coverage verdict |
|---|---|---|---|---|
| 1 | Translation policy (huge pages, THP/mTHP, promotion, shootdowns, pkeys, walk-share) | W1 (+W2, W4) | 12 entries | **Saturated.** |
| 2 | Syscall/boundary elimination (vDSO, io_uring, XRP, VMFUNC, UINTR, FUSE, passthrough, lib-os) | W2 + phase5 F2a | 8+ entries | **Saturated** (incl. purity-flagged boundary cases). |
| 3 | Fault path / first-touch / prefault (POPULATE, budget arithmetic, macOS asymmetry) | W1, W2, W4 | 4 entries | **Saturated.** |
| 4 | Allocator lane (Exgen, arenas, fragmentation immunity, regions, superpages) | W4 (+phase-5) | 5 entries | **Saturated.** |
| 5 | Managed-runtime / JIT/AOT tax (dispatch, warmup, profiling, deopt, checks, AOT deficit, GC) | W3 (+W2 OS-7) | 7+ entries | **Saturated.** |
| 6 | Scheduler/placement/QoS/frequency/pinning | W5 | 7 entries | **Saturated.** |
| 7 | **Interrupt mechanics on a busy core** (device IRQs, IPIs, softirq, entry/exit cost, poll-vs-interrupt class) | — (only nohz/tick sub-case, d8-os2 §8) | 1 partial | **GAP → closed here (C1)** |
| 8 | **Timer machinery: slack, coalescing, leeway; timer-driven event loops** | mention only (D8-OS5-1, unpriced) | 0 | **GAP → closed here (C2)** |
| 9 | **Idle/frequency transition dynamics: C-state exit, governor ramp** | — | 0 | **GAP → closed here (C3)** |
| 10 | Misc kernel-path taxes: container/seccomp, writeback throttling, userfaultfd, userspace context switch | 0 | **4 small gaps → closed here (C4–C7)** |

Plus one methodology closure (C8: kernel-time attribution of the campaign's own measurements) and one boundary note (network AF_XDP, §5).

**Saturation verdict:** the division's steady-state performance lanes (1–6) are genuinely saturated — no entry this wave changes any steady-state multiplier. The gaps are all in the **temporal/topological margins of the OS tax**: interrupts, timers, idle transitions, and per-event kernel paths. These matter for tail latency, short/bursty segments, T3 deployments, and measurement validity — not for the steady-state hot loops the 10× thesis rests on. That is the honest closure statement.

---

## 2. New entries (STAGED for the DB editor; seven required fields each)

### C1 — Interrupt overhead on a busy single core: direct tax small, indirect cache/TLB pollution and co-tenancy are the real channels

**Mechanism.** An interrupt delivered to the core running the measured thread costs: (a) hardware entry/exit — best case ~200 cycles (ring switch, warm TLB), typical ~1,000 cycles, worst >2,000 cycles with cache/PT misses [ACADEMIC/practitioner bracket: FAU INTSPECT (Herzog et al., SBESC 2018) measured Linux interrupt latencies across ARM/x86 including bottom halves; Stack Overflow/engineering consensus bracket ~200–2,000+ cycles] — plus (b) the handler itself, and (c) the *indirect* cost: evicted L1/L2/TLB state that the interrupted hot loop then re-fills at full miss cost — the same self-pollution shape the campaign prices everywhere else. On a campaign-style busy loop the dominant *periodic* source is the timer tick: already priced in d8-os2 §8 (~0.57 µs/tick, most sub-µs, ~1 Hz residual under nohz_full) — at stock HZ=100–1000 that is a direct mean tax of roughly 0.001–0.1% of wall time. The channels that actually move numbers: (i) device IRQ storms from co-tenants (network/storage) landing on the measured core; (ii) IPIs from kernel housekeeping (reclaim/shootdown — already catalogued as D8-OS-5 noise); (iii) the frequency coupling of D8-OS5-3 (interrupt bursts perturb CLPC/dvfs state).
**Mechanism class found this wave that was missing entirely:** replace interrupts with polling points — **Dispersed Interrupt Polling** (Nagaitsev et al., Northwestern TR NU-CS-2025-36): poll points injected in kernel and user code query a private interrupt controller, "virtually no overhead" under applied interrupt load and up to ~5% *speedup* via software coalescing of interrupts; ~10%-class overhead bound without load. This is the OS-level analogue of the campaign's batch law applied to kernel events, and the only genuinely new mechanism class in this lane.

- **Novelty vs DBs:** the direct interrupt cost was never priced (only the tick sub-case); polling-vs-interrupt as a mechanism class is absent. D8-OS-5/UINTR cover shootdown noise and user-mode notification, not the general interrupt channel.
- **Evidence class:** [MEASURED] for the tick cost (d8-os2) and INTSPECT latencies (peer-reviewed workshop); [ACADEMIC/practitioner] for the 200–2,000-cycle bracket; [MEASURED, in-paper, single preprint] for DIP.
- **Single-core applicability:** total — the cost lands on the one measured core; DIP's poll points execute inline in the same thread. No second processor anywhere.
- **Honest gain band:** mean steady-state on the campaign's T1/T2 harnesses: **0–0.1%** (negligible — closing verdict for the mission's hypothesized gap). Under co-tenant I/O: tail effects of ms-class per burst, unbounded with load (validity gate, not a lever). DIP-class polling on interrupt-heavy segments: **≤5% mean, tail stabilization** — T3-deployment-class.
- **Implementation cost:** DIP: kernel prototype only (research-grade). Practical posture: free (IRQ steering + nohz_full posture already in OS-8).
- **Cheapest falsification (~½ day):** on the Linux rig, run E2f hash-join pinned with `perf stat -e irq_vectors:*,timer:hrtimer_expire_exit` while a network flood runs on the same core vs on a steered-away core vs with `nohz_full`+isolcpus posture. Prediction: mean delta <1% once steered; tail p99 dominates the visible delta.

### C2 — Timer machinery: slack, coalescing, leeway — the OS's own batching of wakeups; priced and closed for single-core compute, live for event-driven segments

**Mechanism.** Linux per-thread **timer slack** (`prctl(PR_SET_TIMERSLACK)`, man-pages primary source; default 50 µs, inherited, settable, not applied to RT policies) lets the kernel delay timer-driven wakeups (nanosleep, poll, futex) to coalesce them; **macOS** coalesces via GCD timer **leeway** (`dispatch_source_set_timer`) and QoS-keyed defaults, with **App Nap/Timer Throttling** adding background throttling (Apple Power Efficiency Guide for OS X, primary vendor doc; Codemia/StackOverflow practitioner confirmations of per-process disable). Windows has the analogous timer-coalescing tier since 8. This is the kernel-level instance of the campaign's own batch law — amortize per-event entry cost across events — applied to wakeups instead of loads. The unpriced mechanism inside D8-OS5-1's QoS list is exactly this: QoS class sets timer leeway, so a background-QoS thread's timers are delayed/coalesced *by policy*, a second scheduling-adjacent channel by which QoS shifts measurements.

**Novelty vs DBs:** zero entries; the QoS-sets-leeway link in D8-OS5-1's list was never priced or sourced.

**Evidence class:** [SPEC-level] man pages and Apple white paper for mechanism; the performance/energy effect direction is [MODEL] from the priced interrupt-entry cost of C1 (each avoided wakeup saves ~200–2,000+ cycles) — no peer-reviewed end-to-end single-core number surfaced this session; none staged beyond mechanism.

**Single-core applicability:** total — per-thread slack/leeway on the one thread; coalescing benefits accrue to the same core.

**Honest gain band:** **~0 for the campaign's busy-loop T1/T2 harnesses** (no timers on the hot path — closing verdict). For event-driven/daemon T3 segments: wake-entry amortization in the tens-of-µs class per avoided wakeup; measurable only as tail/energy, not mean throughput. One **hygiene sub-finding**: App Nap / QoS-keyed leeway can silently delay a benchmark's own timers on macOS — any campaign harness using timers for enforcement should set zero-leeway/high-QoS timers, else the *harness* is QoS-confounded (extends D8-OS5-1's protocol challenge to the timer axis).

**Implementation cost:** zero (APIs exist everywhere).

**Cheapest falsifier (~1 h):** on Linux, a 10 ms-period event loop with PR_SET_TIMERSLACK ∈ {0, 50 µs, 10 ms} under a busy co-tenant on the same core; measure wakeup jitter and cycles in irqentry via bpftrace. Kill if slack >0 shows no entry-count reduction.

### C3 — Idle/frequency transition dynamics: C-state exit and governor ramp are µs-to-100µs-class costs that never entered the cost model

**Mechanism.** A single-threaded workload that alternates bursts with idle pays (a) **C-state exit latency** when the governor entered a deep idle state — measured on Sapphire Rapids-class parts: C1E ≈ 2 µs vs C6 ≈ 150–190 µs (Phoronix/LKML Jan-2026 reporting of the cpuidle `menu`-governor fix thread: a one-line safety-margin change yields a **5× wakeup-latency reduction** on modern Xeons, because the governor was choosing PC6 for sub-millisecond idle windows); (b) **frequency ramp-up latency** under software governors (schedutil/ondemand rate-limit defaults ~ms-class when the driver does not report a transition latency; HW-based intel_pstate/HWP minimizes it) — the Linux analogue of D8-OS5-3's CLPC frequency-lease finding. The campaign's frequency-wall model (thermal+PDN) and D8-OS5's frequency-lease entry both assume a *busy* core; the idle-transition axis — what happens between bursts, and what the first µs of a burst costs — was never modeled.

**Novelty:** zero entries. Adjacent: D8-OS5-3 (CLPC floors; busy-state), D8-OS5-4 (Windows parked-core wake, ~30 ms burst-start — C3 is the C-state counterpart on Linux/Intel silicon).

**Evidence class:** [MEASURED, third-party] for Xeon exit latencies and the 5× wakeup fix (Phoronix/LKML, 2026); [ACADEMIC/kernel-doc] for governor rate-limit structure.

**Single-core applicability:** total — one core's idle-state decisions about the one thread.

**Honest band:** for the campaign's busy-loop T1/T2 protocol: **0** (cores never idle mid-measurement). For bursty T3/event-driven segments: the first burst after idle pays 2–190 µs (platform/state dependent) plus governor ramp; on a 10 µs-granularity latency SLO that is the entire budget. Mean-throughput effect on anything measured by CPU-time: ~0. **Closing verdict:** real, but confined to wake-up segments; matters for T3 tail latency, not for any portfolio multiplier.

**Implementation cost:** config (`/dev/cpu_dma_latency`, `idle=poll` extremes; governor tuning) — free to days.

**Cheapest falsifier (~1 h):** on the Linux rig, cyclictest-class wake latency with `cpupower idle-info` deltas under {default menu, disabled deep states}; verify the 2-vs-150 µs spread on the actual test platform before booking any wake-latency claim.

### C4 — Container/kernel-security per-syscall tax (seccomp-BPF, namespaces): real but small; closed as a de-rating entry

**Mechanism.** Every syscall under a Docker/container default profile traverses a seccomp-BPF program; measured added latency ~0.1 µs/syscall (median, large-scale measurement; practitioner consensus <1% even on syscall-heavy workloads; filter evaluation itself ~5–15 ns for 50–100-instruction filters) on top of the catalogued 50–1,400-cycle syscall cost. Namespace/cgroup entry costs ride the same path.

**Novelty:** zero entries. The campaign prices syscalls (F2a) but never the container wrapper around them — relevant because every "legacy T3" deployment scenario in the portfolio implicitly lives in a container.

**Evidence class:** [MEASURED, practitioner-grade, multi-source] — no peer-reviewed primary found this session; banded accordingly.

**Single-core:** total (per-syscall, same core). **Band:** <1% on syscall-heavy segments; ~0 on compute kernels. **Cost:** zero (config). **Falsifier (~1 h):** syscall-heavy loop with `docker run --security-opt seccomp=unconfined` vs default vs `--privileged`, paired; kill if ≥5% delta (would contradict the band and reopen).

### C5 — Writeback/dirty-page throttling: a hard D-state stall channel on the write path that the cost model lacks

**Mechanism.** A single-threaded writer that crosses `vm.dirty_ratio` stalls *itself* in `balance_dirty_pages()` (TASK_UNINTERRUPTIBLE) until writeback catches up — latency jumps from memory-class to disk-class, with "IO-less" throttling smoothing but not removing the stall. A single writer can also occupy the global dirty pool and stall *others* (multi-tenant hazard).

**Novelty:** zero entries. The OS-tax table covers faults and syscalls, not writeback throttling; d8-os4-5 covered swap-tier compression, not dirty-page stalls.

**Evidence class:** [ACADEMIC/kernel-doc] mechanism (LKMP documentation, IO-less writeback LKML series); magnitudes workload-dependent — [MODEL] pending measurement.

**Single-core:** total (the stall is in the writing thread itself; the flusher kernel thread is background noise per D8-OS-5).

**Band:** 0 on the campaign's read/probe kernels; on write-heavy T3/DB segments, stalls from µs (IO-less smoothing) to ms-class when dirty limits are crossed. **Cost:** config (dirty_* tunables, per-cgroup writeback). **Falsifier (~1 h):** dd/fio single-thread write past `dirty_ratio` with/without tuned `dirty_background_ratio`, watch D-state time via `/proc/vmstat` writeback_throttled — prices the channel on our rig.

### C6 — userfaultfd: the lazy-faulting mechanism that completes the warmup-elimination lane

**Mechanism.** `userfaultfd` (UFFD) moves the page-fault handler into userspace for chosen ranges, enabling *lazy* materialization of snapshots/deserialized heaps: measured restore-time collapses of ~7,140 ms → ~83 ms for a 2 GB snapshot in Cloud Hypervisor's on-demand (UFFD) restore vs eager copy; per-fault round-trip ~40 µs (large — the mechanism's honest cost), reduced up to 512× in fault count by 2 MiB backing pages (composes with D8-OS-1/2 promotion lane). Practitioner grade (Cloud Hypervisor PR #7800 and Firecracker post-copy machinery).

**Novelty:** zero entries. d8-os2-OS-7/RT-2 priced warmup *elimination* via checkpoints/caches for runtimes; UFFD is the kernel-side mechanism for lazy *memory* materialization — the same "defer, then pay only for what is touched" shape the campaign books as Law-3 work-deletion, applied to faults.

**Evidence class:** [MEASURED, practitioner/production-grade] (Cloud Hypervisor, Firecracker); no peer-reviewed end-to-end number surfaced this session.

**Single-core:** compliant for the faulting thread; flags: a userspace fault-handler thread is typically a second thread on the same core (contention — on a single core the handler time is paid from the same budget, so the gain is *deferral*, not deletion, unless faults never occur); flag accordingly.

**Band:** startup/restore segments: order-of-magnitude on the restore segment (measured, VMM context); steady-state: 0 or negative (per-fault ~40 µs ≫ normal ~1 µs fault — the D8-OS-5(CBMM) class of anti-lever if used on truly-touched pages). **Cost:** moderate (UFFD handler; applies to snapshot-style workloads). **Falsifier (~1 day):** campaign KV harness with a snapshot-restore prelude, eager vs UFFD-lazy, same sink; measure restore segment and steady-state separately.

### C7 — Userspace context switches (fibers/coroutines): priced and closed — the mechanism is cheap, so this is not a lever the division is missing

**Mechanism/costing:** measured per-switch costs: Boost.Context fcontext ~9 ns-class, ucontext ~547 ns, Windows fibers ~49 ns, optimized custom switches tens of cycles (Boost performance documentation, vendor-measured; C++ WG paper P0876 corroboration). Against the catalogued 1.3–10 µs kernel context switch and 50–1,400-cycle syscalls, userspace switches are already 2–3 orders cheaper than kernel transitions, and coroutine-shaped runtimes (cf. the catalogue's GastCoCo adjacent entry) pay this only at suspension points.

**Novelty:** never priced anywhere in the repo; staged as a **closure entry (no lever)** — it forecloses "switch the runtime to fibers for a win" re-derivation, the same function d6-algo5-2 serves for in-place stable merge. Gain band: only in scheduling-bound segments with >10⁶ switches/s, where fcontext-vs-ucontext selection is worth ~µs per switch — segment-level, T3-class. Single-core: total. Falsifier: none needed beyond the vendor numbers; kill-on-rederivation note only.

### C8 (methodology closure) — Kernel-time attribution audit of the campaign's own measurements: the cheapest remaining experiment in the division

The division has now priced every OS cost channel except the one question the campaign's own data can answer directly: **how much kernel time did the campaign's measurements actually pay?** Every raw CSV under `phase5/raw/` came from runs whose `getrusage` fields (ru_utime/ru_stime, min_flt/maj_flt, nvcsw/nivcsw, inblock/oublock) were never recorded. One re-run of the flagship harnesses (E2f, c5 portfolio, c2, c3) capturing getrusage + /proc/self/vmstat deltas would (a) verify the division's standing verdict ("OS tax ~1–2% steady-state") on our own silicon, (b) price the walk-share/walk-vs-DRAM conflation flagged by D8-OS-7 from the min_flt/fault counts, and (c) close the division with a measured, not modeled, number. Cost: ~1 hour on the existing rig; no new machinery (works on macOS; `kperf` not required). This is the division's recommended final experiment.

---

## 3. Composition notes

- All seven entries are **floor/tail/segment** levers; none touches the steady-state hot-loop bottlenecks the composition laws govern. Per the saturation law, they compose with the portfolio additively at ~0 for T1/T2 steady state; their value is (a) validity/hygiene (C1 co-tenancy, C2 harness-timer confound, C8 attribution), (b) T3 tail/startup segments (C1/DIP, C3, C5, C6, C4).
- C2 (timer coalescing) is the kernel-side twin of the batch law — log it as a mechanism-class cross-reference, never as a multiplier.
- C6 (UFFD) composes with D8-OS-2/OS2-4 (larger faults amortize UFFD's 40 µs round-trip) and with OS-7/CRaC (same startup segment, different mechanism — max, not sum, per segment).

## 4. Dropped / unverifiable threads (honesty ledger)

- **AF_XDP / network syscall elimination** — symmetric to the catalogued storage lane (XRP/io_uring), but no single-core compute-relevant number surfaced and the campaign's workloads have no network segment; logged as a boundary note only, not staged.
- **Kernel same-page merging (KSM)** — memory-capacity mechanism; dedup scan noise is a D8-OS-5-family confound at most; no single-core performance gain found; dropped.
- **PREEMPT-RT effects on single-thread means** — tail/latency literature only; no mean-throughput number for a busy single thread surfaced; dropped as out of campaign scope (tail-only).
- **"Interrupt overhead ≫ 1 µs always" folklore** — refuted by the priced bracket above (sub-µs direct tax at stock tick rates); the folklore is dropped, the bracket kept.
- **macOS Mach-specific interrupt costs on Apple Silicon** — no primary measurement surfaced (Darwin IRQ path numbers are not publicly measured at cycle level); C1's bracket is x86/Linux-anchored; flagged inside C1 rather than claimed for M-series.
- Exact per-interrupt cache-pollution cost (the indirect channel): mechanism certain, magnitude unmeasured in public sources this session — left as the falsifier's deliverable, not a number.

## 5. Division closure statement

**Division 8 (OS & runtime) is closed.** Six waves produced ~40 catalogued entries across ten lanes. Steady-state verdict, unchanged and now gap-audited: the OS+runtime tax on a well-configured, busy, single hot thread is **~1.05–1.25× vs raw silicon** (managed-runtime floor), recoverable only in segments (warmup, startup, I/O) and tails — no OS/runtime mechanism supplies a T2-wide ≥2× multiplier, and none was missed. The mission's two hypothesized gaps are now priced: **interrupt overhead on a busy single core is a negligible mean tax (≤~0.1%) with real tail/co-tenancy channels** (C1), and **timer coalescing/slack is the kernel's batching law, irrelevant to busy-loop measurements but a hygiene item for timed harnesses** (C2). The residual open items are protocol and attribution work, not discovery: adopt C8's getrusage attribution, the D8-OS5 protocol amendments (default-QoS, load-gating, residency telemetry), and the Linux-rig falsifier set that several entries share. The division's honest contribution to the 10× thesis remains exactly what wave 3 concluded: the runtime tax is a constant-factor substrate cost — the multipliers live in algorithms, representation, and latency decoupling.

---

## TOP-3 findings of this closure audit

1. **C1 — Interrupt overhead priced, and the missing mechanism class found:** direct tax on a busy single core is ~200–2,000+ cycles per interrupt and sub-0.1% at stock tick rates (closing the mission's hypothesized gap as *small*), but the never-catalogued **Dispersed Interrupt Polling** class (Northwestern 2025: "virtually no overhead" under interrupt load, ~5% gains via software coalescing) is the OS-level instance of the campaign's own batch law and the one genuinely new mechanism in the division's space.
2. **C8 — Kernel-time attribution audit of the campaign's own raw data (getrusage + vmstat on the flagship harnesses):** the division's final experiment, ~1 hour, converts the division's standing ~1–2% OS-tax verdict from MODEL to MEASURED on our own silicon and retroactively de-confounds walk-share and co-tenancy questions for every existing CSV.
3. **C3 — The idle/frequency-transition axis was never modeled:** C-state exit latencies of 2 µs (C1E) vs 150–190 µs (C6/PC6) on current Xeons, with a one-line governor fix worth 5× on wakeup latency (2026 LKML), plus ms-class software-governor ramp — the missing third frequency axis alongside thermal (Phase 1) and CLP-lease (d8-os5), confined to wake segments and therefore a T3-tail issue, not a portfolio multiplier.
