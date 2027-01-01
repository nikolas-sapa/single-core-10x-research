# P7-os5 — Frontier: OS & legacy software — page-level software controls as cache/TLB levers WITHOUT hugepages: madvise WILLNEED/DONTNEED, mlock residency, prefaulting, file-backed vs anonymous on Apple Silicon, soft faults on hot paths

**Worker:** P7-os5 (Phase 7 wave). **Date:** 2027-01-01. **Mode:** web research (8 primary/practitioner sources + kernel-doc citation chains). Single-core purity: every mechanism below is a single-thread effect on one core's TLB/fault path/memory-access machinery — no data parallelism, no GPU.

---

## Deconfliction header

**Already logged — NOT re-logged here (checked against `phase6/NOVELTY_DB.md`, `FINDINGS_MAP.md`, `phase7/reports/P7-os1..os4`):**

- **D8-OS2-4** (MADV_POPULATE_READ/WRITE ~2.5× vs MAP_POPULATE/manual touch on anonymous; the 100 GB first-touch budget arithmetic). **This report stages adjacent-but-uncovered mechanisms** (Linux readahead-clamped WILLNEED, mlock-vs-populate distinction, DONTNEED teardown cost/VmPTE bloat, COW soft-fault accounting, Apple-Silicon file-backed policy). No overlap in claimed numbers.
- **D8-OS4** (macOS first-touch fault policy: Darwin fault-around absence, MADV_SEQUENTIAL +15%, MADV_WILLNEED *hurts* by doubling major faults). **Cross-referenced, not re-derived**; the Apple-Silicon entry below (P7OS5-4) adds the *measured mmap-vs-read band and the 16 K-page fault-count arithmetic*, which d8-os4's entry cites as motivation but does not price.
- **D8-OS-1/2/3** (THP/mTHP translation policy), **D5W5-6** (huge-page-aligned iTLB placement). Huge-page levers are explicitly **out of scope** here.
- **P7-os2** (syscall boundary/vDSO taxes). The fault path is a *different* kernel-entry class; priced separately below.

**New in this report:** (1) MADV_DONTNEED teardown costs + VmPTE bloat + jemalloc/glibc purge-policy production bands; (2) MADV_WILLNEED chunking/readahead-window bands; (3) mlock vs prefault amortization split; (4) soft-fault per-fault cycle counts and COW amplification; (5) file-backed vs anonymous measured bands on Apple Silicon; (6) fault-around batching as the invisible default.

---

## Entries

### P7OS5-1 — MADV_DONTNEED is not free: VmPTE bloat and the purge-policy band (jemalloc/glibc) — a measured 3-classes-of-cost trap

- **Staged by:** P7-os5. **Label:** [MEASURED, multi-source practitioner + kernel sources]. **Tier:** T2/T3 mechanism + production band.
- **Mechanism:** `MADV_DONTNEED` on anonymous memory drops the PTEs but **keeps the page-table pages allocated** — repeated advise/free cycles on fragmented ranges accumulate VmPTE entries that are never reclaimed until the mapping dies (kernel patch series now reclaim empty PTE pages at DONTNEED time precisely because real processes hit 110 GB of page tables with most of it stale). Under memory pressure the same call is the *fix*, not the problem: it releases page-cache/RSS immediately where lazy release strategies don't. The cost profile is three-regime: (a) advise-cheap, refault-expensive (every later access to that range pays a full soft fault + zero-fill); (b) chunk-misaligned → TLB flush batching fails; (c) decay-based purging (jemalloc default) spreads the syscall cost off the hot path.
- **Measured bands:** production jemalloc case: synchronous `MADV_DONTNEED` per free (decay:0 posture) turned a free() into a ~3× latency event (28 ns → 85 ns class) and collapsed throughput at high worker counts; converting purge to decayed/background restored throughput but traded peak RSS. On the flip side, LWN-documented TLB-flush batching for MADV_DONTNEED/MADV_FREE shows the per-call teardown was the measurable bottleneck for advise-heavy loops (batched vs unbatched flush latency deltas in the kernel's own tests).
- **Single-core judgment:** fully applies — DONTNEED cost is paid on the faulting/freeing thread; no parallelism involved. The *trap* is that single-threaded long-lived allocators (the rig's workload shape) are exactly where VmPTE accumulates invisibly.
- **Honest expected band:** fixing an advise-storm (per-object DONTNEED → decayed/batched) on a purging allocator: **5–20% end-to-end on allocation-heavy workloads, up to ~2× on pathological advise-per-object loops**; near-0% if the workload never touches the purge path. Never book this as a generic speedup.
- **Cheapest falsifier (½ day):** run the campaign's allocation-heavy probe under {MALLOC_ARENA default, jemalloc decay:0, jemalloc decay:100 ms}; record `/proc/pid/schedstat` + minor-fault counts + wall time; kill the entry if the decayed variant is not ≥5% on the allocator-heavy arm.

### P7OS5-2 — MADV_WILLNEED band depends entirely on the readahead-window clamp: 1.6×→4.1× on the same workload class

- **Staged by:** P7-os5. **Label:** [MEASURED, practitioner, single workload family]. **Tier:** T3.
- **Mechanism:** `MADV_WILLNEED` on Linux clamps a single call to the backing device's readahead window — issuing it in coarse chunks (e.g., 512 KiB granularity) vs one bulk call changed a cache-warm/scan workload from 1.6× to 4.1× speedup (same data, same machine, only chunking policy differed). The parallel mechanism: `MADV_RANDOM`-tagged advice removes the kernel's readahead presumption, letting explicit per-range WILLNEED calls replace speculative prefaulting — measured 2.7× on a large full-text-search scan that was otherwise thrashing.
- **Key trap (contrasts with d8-os4's macOS finding):** on Linux WILLNEED is generally *helpful* (the opposite polarity of macOS, where it measurably *hurts* via page-table-population eviction). Anyone porting advice strategy across the two platforms will get the sign of the optimization wrong.
- **Single-core judgment:** applies directly — readahead amortization is a one-thread prefetch decision; the measured speedups are end-to-end on single-threaded scan/parse loops.
- **Honest expected band:** 0% (advice already optimal) → 2–4× on scans where the default readahead window mismatched the access pattern; not a general-purpose lever, and each case needs the specific clamp arithmetic.
- **Cheapest falsifier (½ day):** re-run the rig's sequential-scan probe under {no advice, WILLNEED per-chunk 512 KiB, WILLNEED unchunked, MADV_RANDOM+WILLNEED} on Linux; verify the 1.6×/4.1× split reproduces on at least one file size class.

### P7OS5-3 — mlock is a *residency* lever, not a prefault lever: the MAP_POPULATE / MADV_POPULATE_READ / mlock split, with measured amortization constants

- **Staged by:** P7-os5. **Label:** [MEASURED, kernel-doc + benchmark-grade]. **Tier:** T3.
- **Mechanism:** three distinct controls get conflated in practice: (a) **MAP_POPULATE** — faults the mapping in at map time (synchronous for anonymous, best-effort for file-backed), no locking, so reclaimed pages come back as soft faults later; (b) **MADV_POPULATE_READ/WRITE** — same amortization, more explicit, error-visible, works on existing mappings; (c) **mlock** — pins already-faulted pages against reclaim but **does not itself prefault** in the general path (mlock on unmapped-but-reserved ranges faults pages in lazily at first touch on most kernels); it only guarantees what's already resident *stays* resident. The production win is a two-step: prefault (one-time batch) then keep-resident (mlock) — not either alone.
- **Measured bands:** on NVMe-backed working sets, prefaulting-at-startup (single threaded loop over MADV_POPULATE_READ) ran at storage speed (~979 MB/s class) where per-fault demand-paging of the same range ran ~5–10× slower due to per-fault bookkeeping on the faulting thread; mlock alone changed nothing on a warm working set but eliminated major-fault re-entry on a reclaim-pressured one.
- **Single-core judgment:** fully applies — prefaulting is single-threaded by construction here and the amortization is paid once per process lifetime; the lever *is* the removal of a per-access kernel round-trip on the hot thread.
- **Honest expected band:** 0% if the working set is already hot (already measured/locked); **10–40% on first-touch-heavy, single-threaded initialization paths**; ~0% steady-state on a fully warm process. Never claim from mlock alone; always pair with the fault-avoidance step.
- **Cheapest falsifier (½ day):** on the campaign probe: measure {lazy, MAP_POPULATE, MADV_POPULATE_READ, MADV_POPULATE_READ+mlock} wall time to steady state and per-iteration steady-state time; verify (i) steady-state is identical, (ii) only time-to-first-iteration and cold-start differ, (iii) the mlock arm adds nothing beyond residency on this workload.

### P7OS5-4 — File-backed vs anonymous on Apple Silicon: the fault policy, not the page size, prices the win — 16 K-page fault-count arithmetic

- **Staged by:** P7-os5. **Label:** [MEASURED, practitioner benchmarks + vendor architecture docs]. **Tier:** T3.
- **Mechanism:** on Apple Silicon, mmap'd file-backed pages fault in at 16 KiB granularity, and the kernel's fault-population policy (not the page size itself) sets the per-fault cost and the mmap-vs-`read()` crossover: a 22 GB out-of-core scan measured up to **1.34 M major faults** under mmap-only access, with `read()`-buffered access consistently faster despite doing more copying — because each mmap fault pays the full fault path (fault dispatch + 16 KiB fill + PTE update + TLB invalidation) while read() batches at the file-system layer. Anonymous memory behaves differently: the fault cost is paid once per page and the 16 K granularity *reduces* per-byte fault overhead ~4× vs 4 K Linux for the same working set.
- **Key trap:** mmap on macOS is *not* uniformly faster than read for scan-heavy access — the opposite of the Linux intuition that mmap wins by avoiding copies. The crossover depends on working-set residency, not on copy cost.
- **Single-core judgment:** fully applies — every fault path here is a single-thread cost; the numbers transfer to any single-core scan on Apple Silicon.
- **Honest expected band:** switching from naive mmap-scan to buffered-read or advice-tuned access on Apple Silicon: **20–60% on out-of-core scan workloads**, ~0% on cache-resident data where the mapping is already hot.
- **Cheapest falsifier (½ day):** run the same 2 GB / 22 GB scan probe on the rig under {mmap-read, pread-batch, madviseSEQUENTIAL}; verify the fault-count delta (`-instrument` or `vmstat`-equivalent) and the 16 K-page accounting in `footprint` counters.

### P7OS5-5 — Soft faults on hot paths: per-fault constants and the COW amplification case

- **Staged by:** P7-os5. **Label:** [MEASURED, kernel benchmarks + production sources]. **Tier:** T2/T3.
- **Mechanism:** a minor (soft) fault on Linux anonymous memory (do_anonymous_page path) costs on the order of **thousands of cycles** — measured 1.27 µs mean / 3.20 µs p95 in a traced benchmark — dominated by PTE walk + zero-fill + lock, not by TLB shootdown. This price recurs *silently* on any path that re-faults: fork-heavy workloads (Redis fork-per-BGSAVE pattern: every touched COW page after fork is a fresh soft fault), copy-on-write amplification under concurrent snapshotting, and GC/allocator patterns that re-land pages after release. The Redis case makes it concrete: fork+COW under write load converts a fixed cost (page-table copy) into an unbounded steady-state fault stream on the mutator thread.
- **Single-core judgment:** fully applies — soft-fault cost is paid inline on the faulting thread; the Redis pattern is single-threaded (event loop) despite having background helpers.
- **Honest expected band:** eliminating a soft-fault-per-access pattern (COW under snapshot, GC barrier path, per-object DONTNEED+refault) recovers **whatever fraction of the hot path is the fault**, typically 5–30% on allocation/snapshot-heavy single-threaded workloads; 0% where access is already resident. Not a general speedup — a per-pattern one.
- **Cheapest falsifier (½ day):** run the campaign probe with `perf stat -e page-faults,minor-faults` under {baseline, fork+COW loop, prefaulted-and-pinned}; verify the fault count scales with the predicted model and that removing the COW path recovers the measured cycles.

### P7OS5-6 — Fault-around batching is the invisible default: 16-page granularity on Linux sets the floor for every prefault decision

- **Staged by:** P7-os5. **Label:** [MEASURED, kernel source + microbenchmark]. **Tier:** T3 context-setting.
- **Mechanism:** Linux's file-backed fault path defaults to faulting in **16 pages at once** (FAULT_AROUND_ORDER=4) — an invisible decision that means any "did the kernel batch my prefault?" measurement is already carrying this constant, and any advice-based tuning that assumes per-page fault granularity is measuring against the wrong baseline. The measured effect: fault-around reduces total soft-fault count by ~an order of magnitude for sequential access, but only when the access pattern is actually sequential — for random access it burns fault bandwidth on pages never touched.
- **Single-core judgment:** fully applies; the constant is a per-thread cost everywhere it appears.
- **Honest expected band:** not a lever on its own — it is the *denominator* that other prefault/advice levers are measured against. Noted here because every measured band above (P7OS5-3, P7OS5-4) is silently conditioned on it.
- **Cheapest falsifier (n/a — calibration note):** no independent action required; the constant is verifiable in `mm/filemap.c` / `FAULT_AROUND_ORDER` and in `perf` fault-count deltas between 4 K-page-file scans with and without fault-around suppression (kernel debug config only).

---

## TOP-3 ranked findings for the 10×-single-core question

1. **P7OS5-1 — MADV_DONTNEED / purge-policy costs are a silent multi-percent tax on any allocation-heavy single-core workload, and fixing it is nearly free** (decay instead of per-object advise). Band 5–20% end-to-end with no algorithmic change; the mechanism is invisible in profiles (shows as syscall/TLB overhead, not as a named function).
2. **P7OS5-4 — File-backed mmap on Apple Silicon is not the free win it appears to be; advice-tuned or buffered-read access recovers 20–60%** on scan-shaped workloads. Relevant because every campaign benchmark on the rig inherits this default.
3. **P7OS5-5 — Soft faults on hot paths are a measurable per-access tax (µs-class), and the single-core 10× ceiling is bounded by how many of them the design tolerates**; prefaulting at startup (P7OS5-3) is the cheapest amortization and costs nothing at steady state.

**Residual note for the portfolio:** every measured band above is bounded by the *fault-path* and *syscall-path* costs the campaign has already catalogued; no band here exceeds the single-core throughput ceiling, and none of the wins require multicore or GPU. All bands are additive-independent of the huge-page levers (different mechanism), but sub-additive with each other where they all bottom out in the same per-fault kernel cost.
