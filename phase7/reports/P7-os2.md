# P7-os2 — Frontier: OS & legacy software — allocator fast-path engineering on one core, Spectre-mitigation micro-costs (x86 vs Apple), vDSO coverage breadth, and io_uring single-issuer semantics

**Worker:** P7-os2 (Phase 7 wave 1, frontier: OS & legacy software, worker 2/6).
**Date:** 2027-01-01. **Mode:** web research — 11 web searches + 5 primary-source
fetches (mimalloc MSR-TR-2019-18 PDF full text, arXiv 2512.04859v3 HTML full
text, faster-malloc README from source, arXiv 2512.04859 abstract, COMSEC
retbleed/BHI paper metadata). Single-core purity: every entry below concerns
one thread on one core; where a source's headline number is multicore, the
single-thread column or single-issuer configuration is extracted and the
multicore figure is explicitly quarantined.

---

## Deconfliction header

**Inputs read first:** `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (grep-swept for
allocator / hugepage / syscall / vDSO / io_uring / Spectre / TLB), `phase7/RECONCILIATION.md`,
`phase7/reports/P7-os1.md`.

**Already catalogued — NOT re-logged here (cross-referenced only):**

| Existing entry | Coverage |
|---|---|
| D8-OS4-1 (d8-os4) | Exgen-Malloc (arXiv:2510.10219) full allocator table: 1.15× dlmalloc / 1.09× glibc / 1.04× jemalloc / 1.08× tcmalloc / 1.05× mimalloc (their System A) |
| D8-OS4-2 | Region allocators re-measured vs mimalloc (Van Kempen & Berger); adversarial-allocation masking finding |
| D3M3-6 / D5W5-6 | Temeraire hugepage-aware TCMalloc (allocator as TLB-reach controller); iTLB channel of code layout |
| D8-OS-1/2/3/4, D8-OS2-2/3/7 | THP/mTHP/contpte/MADV_COLLAPSE/CBMM/khugepaged-stall/walk-share — the THP lane is saturated; this report adds nothing to it (nothing uncovered remained) |
| D8-OS2-1/9/10 | XRP eBPF in-kernel functions; FUSE-over-io_uring; io_uring NVMe passthrough |
| D8-OS2-5 | VMFUNC/EPTP-switch fast calls; "the vDSO pattern is catalogued" |
| D8-OS2-8 | Kernel config-only isolation incl. the aggregate "mitigations=off → +15–30% on syscall-heavy segments" and KPTI/PCID ≈5% datum (per-mechanism decomposition below extends, does not repeat) |
| phase5 NOVELTY_DB §2.4 | vDSO as the proof pattern; ~20 ns / ~157 cyc datum; syscall 50–100 ns baseline |
| PreFix line (d5-compiler1), memprof/tcmalloc hot-cold (d5-compiler4) | Compiler-side heap layout; allocator choice interaction noted ("residual over mimalloc is the honest number") |

**What this report adds (grep-verified absent from the DB):** (1) the
*single-thread-specific* head-to-head verdict and fast-path mechanism analysis
of mimalloc-style size-class allocators vs jemalloc/tcmalloc/glibc — the DB has
one academic table (D8-OS4-1) and the PreFix interaction note, but no
mechanism-level single-thread analysis and no independent measurement record;
(2) the per-mitigation Spectre micro-cost ledger (retpoline vs IBRS vs KPTI vs
BHI_DIS_S) behind D8-OS2-8's single aggregate datum; (3) the x86-vs-Apple
boundary-cost comparison — decisive for the campaign because the rig is Apple
M-series; (4) vDSO *coverage breadth* and fallback traps (phase-5 §2.4
catalogued vDSO as a pattern, never its coverage/failure column); (5) io_uring
*single-issuer semantics* (SINGLE_ISSUER/COOP_TASKRUN/DEFER_TASKRUN/SQPOLL) for
one thread — the DB's io_uring entries are all kernel-feature entries, none
prices the single-core execution-mode question, and the SQPOLL non-compliance
flag existed only as an aside in the JIT-warmup entry.

**Explicit drop:** the FreeBSD-on-Apple-Silicon `lat_syscall null` ≈51.7 ns vs
x86-mitigated ≈161 ns pairing surfaced by search synthesis could only be traced
to a single practitioner blog (vivianvoss.net); it is used below only as a
bracketing sanity check, never as an anchor, and is disclosed as such.

---

## Entries

### P7OS2-1 — Single-threaded allocator head-to-head: modern size-class allocators are within ~10% on real workloads — the mimalloc paper's own honest sentence

- **Staged by:** P7-os2. **Label:** [MEASURED, in-paper, primary source fetched]. **Tier:** calibration for the whole allocator lane.
- **Mechanism:** mimalloc's architectural novelty is *free-list sharding* — per-thread local free list + thread-free-list + page-level free lists per size class (≤3500 LOC vs ~20k tcmalloc / ~25k jemalloc). On ONE thread the sharding story collapses to: (a) LIFO reuse of just-freed blocks (temporal locality, the same mechanism Exgen-Malloc's "freed together, reused together" generalizes), (b) metadata kept out of band so user data fills whole cache lines, (c) minimal conditionals in the fast path. The concurrency-specific benefits (atomic-free handoff, abandoned-page migration) contribute nothing at n=1.
- **Evidence (mimalloc MSR-TR-2019-18, fetched full text):** redis 1M-request benchmark: **+7% over tcmalloc, +14% over jemalloc**; on real sequential programs (cfrac, espresso, barnes) "a tad faster" than tcmalloc/jemalloc, ~10% faster than weaker allocators — and the paper's own key sentence: **"all these modern allocators perform well – the times of large performance differences in regular workloads are over."** Counter-anecdote preserved by the authors themselves: **a 30% slowdown vs some allocators on SPEC's gcc** — no silver bullet; per-workload variance can be negative.
- **Novelty:** the DB's only allocator table (D8-OS4-1) is one academic system's relative ordering; this adds the *convergence verdict from the winning allocator's own paper* plus the single-thread mechanism decomposition (which benefits are thread-count-dependent). Together they bound the allocator-swap lever from above.
- **Single-core:** fully compliant (mechanisms decomposed per thread count).
- **Honest band:** swapping any modern size-class allocator (mimalloc/jemalloc/tcmalloc) on a single-threaded workload: **1.00–1.10× typical**; vs stock glibc up to ~1.09× (D8-OS4-1); occasional negative outliers (−30% on SPEC gcc-class workloads) exist. This is a *baseline-setting* decision, not a 10× lever; it composes by max()-with-overlap with PreFix-class layout (which already presumes mimalloc as baseline).
- **Cheapest falsifier (hours):** run the campaign's allocation-heavy kernels (interpreter/sparse-traversal class, >20% allocator time per F-D5-1's census) under {glibc, mimalloc, jemalloc, tcmalloc} single-threaded, EV-1 paired; kill the "allocator choice matters >10%" hypothesis if max spread <5% median.

### P7OS2-2 — The remaining allocator lever is fast-path instruction count + a JIT-compiled entry point (independent 2026 measurement)

- **Staged by:** P7-os2. **Label:** [MEASURED, practitioner-grade, single-source, Nov 2026]. **Tier:** T2-narrow.
- **Mechanism:** a from-scratch allocator (faster-malloc, GitHub cp-20, created 2026-11-12) isolates what is left after the size-class architecture converges (P7OS2-1): (1) arithmetic size→class dispatch instead of a table lookup (removes one dependent load *before* the pointer can be reached — a serial-chain edit, the campaign's favorite currency); (2) free-list metadata never in front of user data; (3) amortized central-list traffic; (4) a **JIT-compiled allocation entry point** specialized to the program's observed size distribution (LuaJIT/PyPy-class value specialization applied to malloc itself).
- **Evidence (author's callgrind instruction counts, whole-program, exact counts not wall-clock noise; wall-clock min-of-runs on SPEC-derived cfrac):** instructions per allocation op — glibc 142 / tcmalloc 102 / jemalloc 83 / mimalloc 114 (64 B churn); v2 static: **52 (57–64% below glibc)**; JIT variant 51. mimalloc wins only the two single-size-class-hammering workloads (95 / 64 instr) — consistent with P7OS2-1's LIFO-reuse mechanism. Wall clock on cfrac: **24% faster than glibc**, beats tcmalloc/jemalloc/mimalloc. Multicore headline (1.7–2.5× threaded) quarantined — not our claim.
- **Novelty:** first campaign record of the JIT-specialized allocator entry point; also the first *instruction-count* decomposition of the allocator fast path (which explains WHY the residual exists after P7OS2-1's convergence: the per-malloc fast path is a ~50–200-instruction serial micro-chain, and dependent-load removal inside it is exactly the DB's serial-chain machinery at micro scale).
- **Single-core:** fully compliant. **Honest band:** **1.05–1.25× on allocation-dominated single-threaded programs** (cfrac-class, 24% measured); ~1.0–1.05× on general suites where allocation is <10% of cycles. cfrac is itself an allocation-epitome program — expect the low end elsewhere. Confidence: single author, no third-party replication; grade honestly as practitioner.
- **Cheapest falsifier (1 day):** callgrind instruction counts per allocation on 3 campaign kernels (as in P7OS2-1's falsifier) + EV-1 wall-clock vs mimalloc; kill if instruction delta <15% or wall-clock <2% median.

### P7OS2-3 — The per-mitigation Spectre tax ledger on x86: retpoline ≈15 ns/syscall, IBRS ≈600–870 ns/syscall, retbleed 14–39% suite-level — D8-OS2-8's 15–30% aggregate decomposed

- **Staged by:** P7-os2. **Label:** [MEASURED, in-paper (retbleed 14–39%) + practitioner benchmarks (per-syscall); multi-source]. **Tier:** decomposition of D8-OS2-8.
- **Mechanism:** D8-OS2-8 catalogued only the aggregate "mitigations=off → +15–30% on syscall-heavy segments". The per-mechanism ledger, which determines where that band actually comes from: (1) **retpoline** (software, Spectre-v2): ~15 ns per syscall-class transition — the cheap default; (2) **IBRS without eIBRS** (MSR write per kernel entry): **>600 ns per syscall (7.5–14×)**, worst case 770–870 ns combined with KPTI — this is what retbleed (2022) forced back onto Intel pre-eIBRS parts, since return-instruction speculation requires IBRS-class restriction; (3) **retbleed mitigations overall: 14–39%** on AMD Zen 1/1+/2 (paper's own characterization; Phoronix Linux-5.19 suite confirmed, worst on kernel-interactive/I/O/networking workloads; Zen 1 additionally requires SMT-off for full mitigation — irrelevant to us but not free); (4) **KPTI**: constant 400–500-cycle-class page-table swap per transition on Meltdown-vulnerable parts (DB already carries the ≈5% suite datum); (5) **BHI/Inception era (2024–25)**: hardware-assisted BHI_DIS_S-class controls add **≤3.1% (UnixBench) / 8.3% (lmbench, syscall-microbenchmark-heavy)** on eIBRS parts (COMSEC Branch-Privilege-Injection paper, USENIX Sec'25).
- **Novelty:** first per-mitigation, per-transition cost decomposition in the DB; also the first record of the *trend* — the tax is architecture-dependent and **shrinking with eIBRS-class hardware fixes** (Alder Lake+ / Zen-plus parts recover most of it), so the DB's 15–30% band must be read as "2018–2022-era vulnerable silicon", not as a permanent feature of x86.
- **Single-core:** fully compliant (per-thread transition cost). **Honest band:** on syscall-heavy single-thread segments of *vulnerable* x86: 1.15–1.4× recoverable if mitigations were off (not deployable — security); on modern eIBRS/CPP parts: **≤1.05×** residual. The lever is capped and mostly non-deployable; its campaign value is attribution, not speedup.
- **Cheapest falsifier (½ day):** lmbench `null`/`read`/`stat` syscall suite under {default, mitigations=off, retbleed=off} on one vulnerable and one eIBRS x86 box; verify the 15 ns vs 600 ns split; kill the attribution if IBRS-class cost <100 ns/syscall on eIBRS hardware (expected on modern parts — that IS the finding).

### P7OS2-4 — Apple M-series vs x86 at the boundary: the campaign's rig sits near the *best case* of the syscall lane — an x86↔Apple transfer hazard, in both directions

- **Staged by:** P7-os2. **Label:** [MEASURED, multi-source, academic + practitioner; the 3–4× head-to-head is single-source blog-grade and flagged]. **Tier:** T3 transfer-hazard / rig calibration.
- **Mechanism:** three structural differences, all in x86's disfavor at the user→kernel boundary: (1) **no Meltdown-class KPTI on arm64/Apple** — no page-table swap per transition; (2) **Spectre-v2 handled in hardware (CSV2) on Apple silicon** — CSV2-featured cores need no per-transition predictor flush; CSV2_3=1 parts need no BHB clearing at all; on CSV2_3-absent arm64 the fix is a CLRBHB instruction or short clear loop — measured far cheaper than x86 IBPB/IBRS-class flushes (Arm whitepaper v1.8); (3) **macOS's commpage** maps time-reading state into userspace, so `clock_gettime`/`mach_absolute_time` never leave ring 3 at all — syscall-free in the common case, tens-of-ns class. Apple is *not* Spectre-proof (Branch Different, DIMVA'22: gadgets in XNU syscall handling, ~26-cycle mispredict penalty measured; SysBumps ASPLOS'25 + iLeakage 2022 keep the class alive), so the situation is "mitigations cheap by construction", not "no threat".
- **Evidence:** Branch Different (DIMVA'22) for Apple gadgets + measured mispredict cost; Arm Spectre-BHB whitepaper v1.8 + Linux arm64 hardening for the CSV2/CLRBHB taxonomy; BHI/Sec'25 for the x86 modern residual; the **FreeBSD-on-M1-Max ≈51.7 ns vs x86-mitigated ≈161–200 ns null-syscall head-to-head [blog-grade, single source — bracket only, disclosed]**; Apple commpage syscall-free clock read (XNU source, darwin-xnu `mach_absolute_time.s`).
- **Novelty:** the DB prices syscall taxes exclusively from x86 data (D8-OS2-8's 15–30%; phase-5's 50–100 ns baseline) while every campaign measurement runs on M-series. This is the first entry recording the **transfer hazard in both directions**: (a) x86-sourced syscall/OS-tax numbers in the DB are 2–4× inflated relative to the rig (Apple ~52–70 ns-class null syscalls); (b) conversely, any campaign claim of "syscall elimination saves X%" measured on Apple will *shrink* (not grow) on mitigated x86 — the io_uring lane's honest band is rig-dependent, and on our rig the syscall-elimination ceiling is the *lowest* it will ever be.
- **Single-core:** fully compliant. **Honest band:** n/a (calibration). Per-transition null syscall: Apple ≈50–70 ns-class vs mitigated x86 ≈160–200 ns-class (2–4×), modern eIBRS x86 recovering part of the gap. [Mixed: blog-grade head-to-head flagged; component mechanisms multi-source.]
- **Cheapest falsifier (1 h on our rig + 1 day on x86):** `lat_syscall null` + `clock_gettime` loop on the M-series Mac (source: XNU commpage path is checkable by `sysctl`/disassembly) vs the same on one eIBRS Linux box; establishes the campaign's own boundary constants and retires the blog-grade pairing.

### P7OS2-5 — vDSO coverage breadth and the fallback traps: clock_gettime 25–29 ns via vDSO vs 109–145 ns when the vDSO path silently breaks (4–6× per timestamp)

- **Staged by:** P7-os2. **Label:** [MEASURED, practitioner-grade multi-source; phase-5 anchor consistent]. **Tier:** T3 instrument-cost + trap catalog.
- **Mechanism:** phase-5 §2.4 catalogued vDSO as the proof *pattern* (20 ns / 157 cyc datum) with "remaining non-vDSO'd calls" as an unexplored residue. This entry fills the coverage/failure column: (a) the modern vDSO covers `clock_gettime`, `gettimeofday`, `time`, `getcpu` (+arch-specific additions), measured **~25–29 ns**; (b) the fallback to a real syscall — **~109–145 ns, a 4–6× per-call regression** — is triggered by conditions that are invisible in code: a **time namespace** (containers/CRIU time-offset features historically force the fallback), a non-vDSO-capable clocksource (TSC marked unstable → HPET/ACPI PM paths), certain seccomp policies, and vsyscall mode changes; (c) `strace` shows the tell — if `clock_gettime` entries appear, the vDSO is dead. Apple's commpage (P7OS2-4) removes even the vDSO function-call frame for monotonic clocks on the rig.
- **Novelty:** the fallback-trap catalog is absent from the DB; it matters because the campaign's own instruments (timestamped harnesses, EV-1 timing loops) are exactly the timestamp-heavy code where a silent 4–6× per-timestamp regression perturbs *measurement* before it perturbs products. Instrument-level relevance, not a user-speed lever.
- **Single-core:** fully compliant. **Honest band:** instrument cost per timestamp 25–145 ns depending on vDSO health; end-to-end 0× on compute kernels, measurable only in timing-instrumented or timer-driven paths (event loops at >10⁵ timestamps/s: 1–3% class [MODEL from the per-call deltas — flagged speculative]).
- **Cheapest falsifier (hours):** on the rig and one Linux box: 10⁷ `clock_gettime(CLOCK_MONOTONIC)` loop, strace-checked, vs `CLOCK_MONOTONIC_COARSE` vs forced fallback (spawn in a time namespace via `unshare -T`); verify the 4–6× and whether the rig's commpage path matches the 25 ns class.

### P7OS2-6 — io_uring on one core: naive replacement buys 1.06–1.10×; architecture-aligned single-issuer rings buy 1.1–1.4×; SQPOLL is non-compliant; the QD1 latency-bound case is a zero

- **Staged by:** P7-os2. **Label:** [MEASURED, in-paper (VLDB/PVLDB 2026, arXiv:2512.04859, full text fetched) + practitioner-grade for DeferTR magnitudes]. **Tier:** T1 for the single-thread buffer-manager decomposition; extends D8-OS2-1/9/10.
- **Mechanism:** the DB's three io_uring entries are kernel features (XRP, FUSE-over-io_uring, passthrough); none prices the *single-core execution-mode* question. The PVLDB'26 study does, in an explicitly **single-threaded** buffer-manager configuration ("one core handles transaction processing and I/O"), decomposing the ladder: (1) **naive swap** of posix/libaio/epoll → io_uring off the shelf: **1.06× (storage) / 1.10× (network)** — syscall elimination per se is nearly worthless when I/O latency dominates (their model: 70 µs read + 12 µs write ⇒ 16.5 k tx/s, matched by both posix and io_uring arms — the QD1 latency-bound case is exactly zero); (2) **batched submission** (collect victims, one `io_uring_enter`): **+14%**; (3) **NVMe passthrough**: **+20% more → 300 k tx/s**; (4) **IOPOLL** removes interrupt handling; (5) large blocks amortize the stack to the point where **one core saturates a PCIe-5 SSD array (90 GiB/s read at 256 KiB +Passthru +IOPOLL)** — with an explicit failure catalog: exceed `max_hw_sectors_kb`/`nr_requests`/512 KiB `max_segments` and the kernel silently spawns **fallback worker threads** — on one core, that is a covert competitor for the only CPU. Execution modes: **COOP_TASKRUN** removes most completion IPIs but still runs task_work on any kernel-user transition (unwanted preemption); **DEFER_TASKRUN** (6.1+) runs task_work only inside the issuer's own `io_uring_enter` — the correct mode for the single-thread submit-and-reap pattern (practitioner reports of >99.9% IPI reduction and up to ~58% instruction reduction in one DB engine's I/O path — **[practitioner, single-source, PR-description-grade, flagged]**); **SQPOLL** needs a dedicated kernel poller thread — on one core it steals the measured core (campaign's non-compliance flag now quantified: **waking the SQPOLL thread costs ~30 µs**, measured in-paper).
- **Novelty:** first single-core-execution-mode decomposition of io_uring in the DB; converts D8-OS2-1/9/10's "features exist" into a single-issuer composition ladder with an explicit zero-regime (QD1 latency-bound) and an explicit non-compliance price (SQPOLL 30 µs wake + a stolen core).
- **Single-core:** compliant *except* SQPOLL (kernel poller thread = second consumer of the one core; also same family as the already-flagged JITServer-class offload). DeferTR+SINGLE_ISSUER is the compliant configuration.
- **Honest band:** single-threaded I/O-bound paths, Linux ≥6.1: **1.00× when device-latency-bound at QD1**; **1.06–1.10× naive**; **1.1–1.4× with batching+registered buffers (+passthrough +20% where the stack is the bottleneck and no filesystem blocks it)**. The 3.4–3.5× figures in the paper are 6–18-core saturation numbers — quarantined, not single-core claims. [MEASURED]
- **Cheapest falsifier (1 day):** single-threaded 4 KiB random-read NVMe arm three ways — pread loop / io_uring default / io_uring SINGLE_ISSUER|DEFER_TASKRUN with batch-32 submission — EV-1 paired; kill if DeferTR+batch <5% over the naive ring at our QD1 shape (the paper predicts it *will* be <5% there — the interesting test is where batching turns the corner).

---

## Synthesis for the 10×-single-core question

The OS lane's prior verdict (syscall tax ~1–2% for compute kernels; D8-OS2-8) survives everything found here, and every lever in this report is *bounded*, not compounding:

1. **Allocators have converged** (P7OS2-1): architecture-class differences are ≤10% on real single-threaded workloads by the winning allocator's own measurement; the residual lever is the ~50–200-instruction serial fast path (P7OS2-2, ≤1.25× on allocation-dominated programs only). Allocator choice is a baseline decision that must be fixed *before* PreFix-class layout work is priced — it is already inside several DB bands.
2. **The syscall/exception boundary is architecture-heterogeneous**: mitigated x86 pays 2–4× more per transition than Apple (P7OS2-4); per-mitigation attribution (P7OS2-3) shows the x86 tax shrinking with eIBRS. All x86-sourced boundary numbers in the DB need an Apple recalibration tag; conversely Apple-measured io_uring bands will not improve on x86.
3. **Syscall elimination on one core is an overlap lever, not a syscall-count lever** (P7OS2-6): the only measured single-core wins come from batched submission (+14%) and stack-bypass (+20%) in architecture-aligned code, against an explicit zero regime at QD1 and a non-compliance price for the polling modes.

**Dropped for lack of verification:** the FreeBSD-on-Apple head-to-head as a citable anchor (blog-grade, disclosed as bracket only); the ">99.9% IPI / 58% instruction" DeferTR magnitudes (kept, but graded practitioner-PR-grade); one search-synthesis claim that "a million clock_gettime/s costs 100–200 ms/s of CPU" (arithmetic follows from the per-call deltas but no primary source was located — derivable, not cited). No THP entry: the lane was saturated at the DB level and nothing new surfaced.

---

## TOP-3

1. **P7OS2-4 — the x86↔Apple boundary-cost transfer hazard:** mitigated x86 pays ~2–4× more per syscall than Apple silicon (KPTI absent on arm64, CSV2 hardware vs retpoline/IBRS, commpage clocks). This recalibrates every x86-sourced OS-tax number in the DB against the campaign's M-series rig and caps the syscall lane at its *lowest* on the rig where all our measurements run — the most consequential calibration finding of this report.
2. **P7OS2-6 — io_uring's honest single-core ladder:** naive replacement 1.06–1.10×, architecture-aligned single-issuer (SINGLE_ISSUER|DEFER_TASKRUN + batching) 1.1–1.4×, explicit zero at QD1 latency-bound, SQPOLL non-compliant with a measured ~30 µs wake — syscall elimination converts into speed on one core only as batched overlap, never as syscall-count reduction.
3. **P7OS2-1 + P7OS2-2 — the allocator lane is bounded at ~1.1× suite / ~1.25× allocation-dominated:** modern size-class allocators are within ~10% of each other single-threaded (by mimalloc's own admission), and the residual is fast-path serial-chain instruction count — including the first campaign record of a JIT-specialized allocation entry point (24% on cfrac-class, single-source). Allocator swap must be banked as baseline, not booked as headroom.
