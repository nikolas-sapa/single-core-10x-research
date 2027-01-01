# d8-os4 — Memory-allocation deep dive: superpage-aware allocators, regions for graphs, arena-vs-malloc measured, first-touch macOS vs Linux, transparent compression verdict

**Division:** OS and runtime (Phase 6, wave 2)
**Worker:** d8-os4
**Date:** 2027-01-01
**Repo:** /Users/nikolassapalidis/single-core-10x-research
**Output:** this file only (staged for the phase-6 DB editor). No git, no other files touched.

---

## What I read (mandatory deconfliction inputs, in order)

1. `AGENTS.md` — evidence rules, label taxonomy, single-core purity rule.
2. `FINDINGS_MAP.md` — full graded map (strong/weak/pending + relaunch queue).
3. `phase4/NOVELTY_DB.md` — full (87 lines). OS-relevant: huge pages (compendium
   C6), Post-link heap layout (PreFix/HALO, D4), CXL negative entry.
4. `phase5/NOVELTY_DB.md` — the `f2a` OS/runtime section read in full
   (F2-05.1 Exgen-Malloc, F2-05.2 NextGen-Malloc/SpeedMalloc, F2-05.3 io_uring
   exclusion, F2-05.4 library OS, F2-05.5 pinning); keyword sweep over the
   remainder (malloc/allocator/arena/compress/first-touch/hugepage/slab/zram).
5. `phase6/NOVELTY_DB.md` — full sweep of the merged wave-1/2 DB; the Division-8
   entries read line-by-line: **D8-OS-1** (HawkEye), **D8-OS-2** (mTHP/contpte),
   **D8-OS-3** (MADV_COLLAPSE), **D8-OS-4** (CBMM), **D8-OS-5** (reclaim/
   shootdown noise), **D8-OS-6** (pkeys), **D8-OS-7** (walk-share audit),
   **D8-OS2-1** (XRP), **D8-OS2-3** (THP dark side), **D8-OS2-4**
   (MADV_POPULATE first-touch budget), **D8-OS2-5** (VMFUNC), **D8-OS2-6**
   (UINTR), **D8-OS2-7** (single-hot-thread OS mode); plus the Division-5
   PreFix-successor entries (HeapSiteSplit/ContextHeapID/ColocateAndRecycle,
   including the deferred "region-allocator ABI" P3).
6. **Sibling reports (same division, read to extend not repeat):**
   `phase6/d8-os1.md` (translation/promotion lane), `phase6/d8-os2.md`
   (syscall/OS-mode lane), `phase6/d8-os3.md` (JIT/AOT runtime tax lane —
   including its read-order and deconfliction template, which I follow).
7. Adjacent: `phase6/d5-compiler2.md` region-ABI note, phase-1 compendium
   compression items (BDI-class compressed execution, excluded Optane tiering).

## Method

- 10 web searches (one HTTP-429 backoff, both retried after ≥45 s per the rate
  rule), 8 primary-source fetches (arXiv abstract + full text ×2, Meta-CRAM
  analysis, practitioner fault-policy study, SIGMOD'25 graph-storage PDF,
  Percona benchmark repo context).
- Citation-chain follow-through: searched for works *citing* Exgen-Malloc
  (arXiv:2510.10219) and SpeedMalloc — none found (papers too recent); searched
  forward from Berger OOPSLA 2002 and found the 2026 replication (below).
- One dropped claim, honestly: the mission's "KTQM" acronym. I could not
  resolve it to any publication after three query shapes (exact-match, keyword,
  adjacent-class). I treat it as referring to the zram/zswap/
  software-transparent-compression class and log the class instead. **DROPPED
  as an acronym; the class itself is covered by entry D8-OS4-5.**

## Deconfliction — what is already catalogued (I checked; NOT re-logged)

- **Exgen-Malloc core result** (F2-05.1, phase 5): 1.05× over mimalloc, 1.17×
  over dlmalloc on SPEC CPU2017 [ACADEMIC]. My entry **extends it in place**
  with the full measured table, design internals, weaknesses, and a citation
  audit — no double-counting of the headline.
- **Allocator metadata pollution** (F2-05.2: NextGen-Malloc 4.5%, SpeedMalloc)
  — not re-logged; my Exgen extension's aggregated-metadata design detail is
  the *counterpoint* (same diagnosis, opposite prescription), noted but merged
  into the F2-05.1 extension only.
- **Huge pages as generic TLB lever** (phase-1 compendium), **HawkEye**,
  **mTHP/contpte**, **MADV_COLLAPSE**, **CBMM**, **THP dark side**
  (khugepaged/compaction stalls), **walk-share audit** (D8-OS-7) — all
  translation-promotion levers; my first-touch entry is about the *fault
  policy* (count per byte), which none of them price on the macOS side.
- **MADV_POPULATE first-touch budget** (D8-OS2-4, Linux arithmetic: 25 s /
  100 GB at 4 KiB) — my entry adds the **macOS row** the budget lacks; written
  as an explicit extension of OS2-4.
- **Reclaim/shootdown noise** (D8-OS-5) — different mechanism (background
  kernel interference), not re-litigated.
- **PreFix/HALO + the D5C-1 successor passes** — heap *layout* from a compiler
  pass; my region entry is allocator-level and includes the modern replication
  numbers D5C-1 lacks. Composition note added where they touch.
- **Compressed execution ~2×** (BDI block-decode class) and the
  "search-on-compressed vs decompress-in-loop" distinction (D4 Elias-Fano) —
  both are *in-cache data* compression chosen by the program. My compression
  entry is **OS-transparent swap-tier compression** (zram/zswap/VM
  compressor/CRAM) — a different mechanism with a different bottleneck (fault
  path, not decode). Explicitly deconflicted below.
- **Optane tiering excluded** (phase-4 negative entry) — that was hardware
  tiering; zram-class software compression was never priced anywhere in the
  campaign. This entry is the first.
- **Prefetching / coroutine-prefetch (GastCoCo)** — prefetch class catalogued;
  I use GastCoCo only as a citation-chain signpost, not an entry.
- **CSR representation switch (X2, 5,300×) and F3 (GraphBLAS verdict)** — my
  graph-region entry is bounded *by* these; it books only the residual.

---

## Staged entries

### D8-OS4-1 — Exgen-Malloc, extended: the full measured table, the design internals, and the citation audit

- **Staged by:** d8-os4. **Disposition:** extension of phase-5 F2-05.1 (merge
  in place; do not create a second entry). **Label:** [ACADEMIC].
- **What's new vs the DB:**
  1. **Full geomean table** (paper §5.2, two Intel Xeon platforms): System A —
     1.15× dlmalloc, 1.09× glibc, 1.04× jemalloc, 1.08× tcmalloc, 1.05×
     mimalloc; System B (newer CPU) — 1.20× dlmalloc, 1.12× glibc, (higher
     tail) over mimalloc. Note the jemalloc baseline was compiled
     `lazy_lock` (single-thread mode) — a fair, strong baseline.
  2. **Design internals the DB lacks:** 4 MiB segments (a user-space
     superpage policy — the allocator, not the kernel, decides superpage
     granularity); segments organized into block-size classes with four page
     types (64/8/1 pages per segment); **one single free-block list per page**
     (vs multi-list/sharded free lists everywhere else); **aggregated
     metadata** co-located with payloads (metadata touches arrive cache-warm);
     O(1) bitmap fast paths; deferred commitment — the first segment commits
     pages to the OS on demand.
  3. **Honest weaknesses (absent from F2-05.1):** slightly *slower than
     mimalloc* on the allocation-intensive microbenchmarks sh6bench/sh8bench;
     the 1.93× headline is over dlmalloc on mimalloc-bench, not over mimalloc.
     The honest calibration for our portfolio: **+1–5% vs mimalloc
     (suite-average), +9–12% vs stock glibc** — the glibc delta is the one a
     T3/LD_PRELOAD swap actually collects in the wild.
  4. **Citation audit (the requested "2024–2025 follow-ups"):** as of
     2027-01-01, Semantic Scholar/Google Scholar/arXiv listing searches find
     **zero published follow-up papers citing Exgen-Malloc** (arXiv:2510.10219,
     Oct 2025; IEEE CAL 24(2)) and none extending the single-thread-allocator
     design point. The only adjacent 2025–2026 work is SpeedMalloc
     (arXiv:2508.20253, multicore — already F2-05.2) and PIM-malloc
     (arXiv:2505.13002 — flagged **single-core-non-compliant**, processing-in-
     memory substrate). The lane is genuinely un-mined: one paper, no
     successors, no independent replication.
- **Superpage-aware framing (the mission's term):** Exgen's 4 MiB segments +
  on-demand commitment are exactly "superpage-aware allocation done in user
  space," which **composes with D8-OS-3 (MADV_COLLAPSE)**: Exgen hands out
  4 KiB-committed pages, then the allocator — not khugepaged — collapses hot
  segments. D8-OS-3 predicted this composition superadditive; Exgen is the
  allocator-side half of it. Flag: both touch the fault path (red-team note
  inherited from D8-OS-3).
- **Single-core:** total — the entire design point is one thread.
- **Potential gain (honest band):** +1–5% over mimalloc, +9–12% over glibc on
  allocation-heavy T1/T2 segments; ~0 on allocation-light compute kernels.
- **Implementation cost:** LD_PRELOAD swap (paper ships drop-in); days.
- **Cheapest falsifier:** unchanged from F2-05.1 — mimalloc-bench + 3 SPEC
  memory-heavy benchmarks on our rig, EV-1 paired A/B; **plus a new half-hour
  check the DB didn't have:** run mimalloc with `MIMALLOC_LARGE_OS_PAGES=1`
  (or `madvise`-huge) against Exgen's 4 MiB segments — if superpage-backed
  mimalloc closes the gap, the residual win is pure metadata simplification,
  which bounds the composition value with MADV_COLLAPCE-style policies.

### D8-OS4-2 — Region allocators re-measured 25 years later: the clean-heap win shrank to ≤15%, but the fragmentation-immunity channel is real and uncatalogued

- **Staged by:** d8-os4. **Label:** [ACADEMIC, MEASURED in-paper] — the
  strongest new primary source of this lane.
- **Primary source:** N. Van Kempen & E. D. Berger (UMass Amherst; Berger also
  AWS), *Reconsidering "Reconsidering Custom Memory Allocation"*, arXiv:2605.17119,
  received 2026-05-04 — a full replication of Berger, Zorn & McKinley OOPSLA
  2002 on 2023-era Xeon Gold 6430, Linux 6.8, glibc 2.39 / jemalloc 5.3.0 /
  mimalloc 2.2.5, with the original 5 benchmarks (mudlle, 175.vpr, 176.gcc,
  197.parser + obstack-class uses) plus **Clang and Blender** (LLVM
  BumpPtrAllocator, Blender BLI_mempool hybrid). **All workloads
  single-threaded** (stated in their threats-to-validity — single-core purity
  is explicit, not inferred).
- **Mechanism & results:**
  1. **Clean-heap band collapsed:** the 2002 finding "regions up to 44% over
     Lea" shrinks to **at most 15%** (mudlle 15%, geometry_nodes 14%,
     197.parser 7.1%; 175.vpr and Clang ≈ 0) over **mimalloc** — modern GP
     allocators captured most of the locality win their own per-thread-arena
     design provides. Per-class custom allocation over mimalloc: **+2.3%**
     (boxed-sim) — essentially dead.
  2. **The fragmentation channel survives intact:** with *adversarial
     allocation* (their new methodology: randomized interleaved free patterns
     before measurement — simulating a long-running fragmented heap), naive
     allocation slows **up to 2×** (mudlle, 197.parser on glibc) and still
     **up to 27% on mimalloc** (176.gcc); **region allocators are immune**
     (flat across all adversarial settings) because contiguous placement is
     guaranteed by construction, not by heap state. Partial regions (Clang
     integrates them only in hot functions) recover only part (3.2–9.4%).
  3. **Methodological finding the campaign should adopt:** *clean-state heap
     benchmarks systematically mask region-allocator locality benefits* — our
     own EV-1 harness runs every kernel from a fresh process, so our measured
     allocator numbers are all clean-heap numbers. Same self-limiting shape as
     the ρ-cycle trap: a benchmark-design assumption that hides a real
     mechanism.
- **Novelty vs the DBs:** phase-4 D4 logged PreFix/HALO (post-link layout);
  phase-5 F2-05.x logged allocator choice; phase-6 D5C-1 designed heap
  colocation passes with an honest "mimalloc already gives ~half" caveat and
  *deferred* the region-allocator ABI (P3). **Nobody catalogued the modern
  replication of the arena-vs-malloc question itself, nor the
  fragmentation-resilience channel, nor the clean-heap masking assumption.**
  The 2002 original is also uncatalogued anywhere in the repo.
- **Single-core:** total — one thread, one heap; purity explicit in the source.
  Purity flag: the evaluation *server* is dual-socket (128 GB, 120 MB L3);
  single-thread numbers only; the L3 is shared with an idle socket, so cache
  effects may be slightly flattered vs a truly private LLC.
- **Potential gain (honest band):** T1/T2 clean-heap: **+0–15%** on
  allocation-heavy segments (lifetime-bounded object graphs: parsers,
  interpreters, per-query graph/DB structures) over mimalloc; **+1–2×** under
  fragmentation (long-running T3 services; our short-lived benchmarks won't
  see it). Composes with PreFix-class layout (D5C-1 P1) as *overlapping*
  mechanisms — measure jointly, book max, not sum.
- **Implementation cost:** low where object lifetimes are phase-bounded
  (arena per query/per parse); zero for T3 via jemalloc/tcmalloc arena knobs.
- **Cheapest falsifier (hours):** add an adversarial-allocation prelude to the
  E2f probe: malloc/free a random-interleaved filler set to occupancy 0.3–0.7,
  then run the chained-kernel and hash-join with {glibc, mimalloc} ×
  {naive, bump-arena}. Kill the clean-heap band if <2% median across kernels;
  the fragmentation band is falsified if mimalloc's degradation under the
  prelude is <5%.

### D8-OS4-3 — Region/packed allocators for dynamic graph workloads: mostly subsumed by the CSR switch; the uncatalogued residual is arena *reuse across repeated queries*

- **Staged by:** d8-os4. **Label:** [ACADEMIC] (Teseo/LLAMA/PMA) +
  [SPECULATIVE] (the reuse-residual framing; no end-to-end number found).
- **Mechanism:** dynamic graph stores that must support edge updates
  (LLAMA's multi-version arrays, Teseo's segmented sparse arrays with window
  rebalancing, and the packed-memory-array (PMA) class generally — the
  SIGMOD'25 design-space paper, Gao et al., *Revisiting the Design of
  In-Memory Dynamic Graph Storage*, Proc. VLDB/Data3 2025, surveys this axis)
  are region-allocation problems: pre-allocate a larger block, maintain gaps,
  rebalance locally. Their measured failure modes are locality failure
  (LLAMA: neighbor edges scattered across version arrays → severe
  single-threaded slowdown on out-of-order vertex access) and rebalance cost
  (Teseo's FAT reorganization during updates).
- **Why this is mostly subsumed for OUR campaign:** traversal-only phases
  (BFS/PageRank on a static snapshot) reach their ceiling at CSR — the X2
  measured 5,300× representation switch and F3's GraphBLAS verdict already own
  that number, and no dynamic-graph store recovers CSR's layout while paying
  update support. **The honest residual for a single core is not "use Teseo";
  it is the amortization question:** a benchmark or service that *rebuilds*
  its CSR (or any packed structure) per query/iteration pays the full
  allocation + conversion cost every time, while a region that survives
  across queries pays it once. The SIGMOD'25 paper's finding that the storage
  abstraction itself (not the analytics) dominates dynamic-graph performance
  supports this, but no paper prices "CSR built once, reused N queries" vs
  "rebuilt per query" as an allocator decision.
- **Single-core:** total (layout + allocation policy for one traversal
  thread). Purity flags: Teseo/Sortledton/LLAMA are designed multithreaded —
  only their single-thread runs transfer; GastCoCo (VLDB'24) coroutine
  prefetch is a prefetch-class technique (catalogued) and its co-design
  benefits assume interleaving the prefetcher with traversal — measure before
  believing on one core.
- **Potential gain (honest band):** dormant on T1 kernels where structures
  are already built once (our E2d harness does this). On update-heavy or
  per-query-rebuild segments: the conversion cost is paid 1× instead of N× —
  in the X2 regime the conversion is a small fraction of one traversal, so
  per-iteration amortization is likely **+5–30% on the rebuild share only**,
  i.e., meaningful only where rebuilds are frequent. **SPECULATIVE — needs
  our measurement.**
- **Implementation cost:** low on code we control (hoist the CSR build out of
  the query loop into a reused region); zero external dependency.
- **Cheapest falsifier (½ day):** in the existing E2d BFS harness: arm A
  builds edge-list→CSR once then runs N traversals (current); arm B rebuilds
  the CSR inside every traversal (the naive pattern real services fall
  into). Report the conversion share; if <5% of an iteration, the residual
  dies and the entry is closed as "subsumed by X2."

### D8-OS4-4 — First-touch on macOS vs Linux: the fault *policy*, not the page size, sets the large-heap warm-up tax — and the campaign's budget arithmetic has no macOS row

- **Staged by:** d8-os4. **Disposition:** explicit extension of D8-OS2-4
  (MADV_POPULATE first-touch budget) and D8-OS-7 (walk-share); merge there.
  **Label:** [MEASURED, practitioner-grade, single machine] + [MODEL].
- **Primary source:** Himanshu (himanshuat.com), *"554 million ticks and the
  wrong reason mmap loses"* (Aug 2026, updated Nov 2026): controlled single-
  thread scans (zero-allocation scanner, fresh subprocess per arm, getrusage
  fault counters) on a 24 GB Apple Silicon Mac, 22 GB tick CSV.
- **Measured results:**
  - mmap beats buffered read() **1.2–1.3×** while the working set is below
    ~⅓ of RAM (copy elimination), and **falls to 0.78×** as it approaches RAM;
    the crossover sits between ⅓ and ⅔ of physical RAM. 1.34 M *major* page
    faults on the 22 GB scan; read() incurs ~0 (kernel readahead absorbs
    them).
  - **The macOS-vs-Linux fault-policy asymmetry (the mission's question):**
    on the same cached 725 MB file, **Linux took ~4× FEWER minor faults than
    macOS** — despite Linux's 4 KiB pages vs macOS's 16 KiB — because Linux's
    fault-around maps up to 64 KiB per trap while **Darwin has no
    fault-around for this path: one trap per page, every page**. The
    "Apple's 16 K pages" folk explanation for mmap losses is measured wrong;
    the fault policy governs. (File-backed path; the anonymous-memory
    direction is the author's stated open hypothesis — flagged.)
  - **madvise on macOS is not Linux's madvise:** `MADV_SEQUENTIAL` improved
    total scan time ~15% *without changing fault counts* (replacement priority
    only); **`MADV_WILLNEED` made things worse** (aggressive page-table
    population evicted active memory, doubling major faults) — the inverse of
    its Linux semantics intuition.
  - Per-fault cost on macOS: not measured in the source; the DB's D8-OS2-4
    used ~1 µs/fault [MODEL]. At 16 KiB/page that prices a 100 GB anonymous
    heap first-touch at ~6.25 M faults × ~1 µs ≈ **6 s** vs Linux-4K's
    25 s vs THP-collapsed ~50 ms — i.e., **macOS's 16 K pages claw back most
    of Linux's missing fault-around for *anonymous* heaps**, which is why
    single-core large-heap warm-up is *less* catastrophic on macOS than the
    file-backed result suggests. This reconciliation is [MODEL]; the two
    regimes (file-backed faults vs anonymous first-touch) are different code
    paths and the source's Linux comparison was done only at the small size.
- **Novelty:** D8-OS2-4 priced the Linux first-touch budget; D8-OS-7 flagged
  the M-series walk-share; **nobody logged (a) that Darwin lacks fault-around
  with a measured 4× fault-count delta, (b) the mmap-vs-stream crossover at
  ⅓–⅔ of RAM as a regime boundary for single-core scans, (c) that macOS
  MADV_WILLNEED is a footgun.** All three matter to our rig specifically:
  every campaign benchmark runs on an M-series Mac.
- **Single-core:** total (one thread, its own fault path). Purity clean: the
  parallel-cores arm of the source's benchmark was used only as a parser
  ceiling reference; the mmap-vs-read verdicts are single-thread numbers.
- **Potential gain (honest band):** warm-up-phase only: **+15%** (MADV_
  SEQUENTIAL, measured) on sequential-scan warm-up; avoidance of MADV_
  WILLNEED-class self-inflicted 2× regressions; and a **de-risking**: any
  campaign claim ported from macOS to Linux (or vice versa) that touches a
  large heap inherits a 4× fault-count asymmetry under fragmentation-prone
  file-backed mappings. Not a hot-loop lever.
- **Implementation cost:** zero (advice flags / process structure).
- **Cheapest falsifier (½ hour on our rig):** re-run the campaign's 2 GB
  batch-decoupling harness with `getrusage(RUSAGE_SELF)` minor/major fault
  capture on macOS, then the same binary under Linux (or Rosetta-less ARM
  Linux box) with {THP never, madvise}: verify the ~4× minor-fault
  asymmetry on the *anonymous* path and price per-fault ns directly. If the
  anonymous-path asymmetry is <1.2×, demote the file-backed finding to
  file-backed-only.

### D8-OS4-5 — Transparent memory compression as a single-core lever: verdict NEGATIVE for hot loops, conditional for avoided-loss — with the per-page decomposition that prices it

- **Staged by:** d8-os4. **Label:** [MEASURED, Linux Plumbers 2026
  practitioner-grade] + [MODEL] arithmetic + [SPECULATIVE] (CRAM future).
  The mission's "KTQM" acronym could not be resolved to any source (three
  query shapes; honest effort) — **DROPPED as an acronym**, class covered.
- **Mechanism class:** OS-transparent compressed swap tiers — Linux zram
  (compressed block device in RAM), zswap (compressed page cache),
  the macOS VM compressor (WKdm, µs-class per page [ACADEMIC/practitioner,
  Mac Internals xnu writeups]), and Meta's **CRAM** proposal (Gregory Price,
  Linux Plumbers Conf., Prague, Oct 5 2026): compressed pages *stay mapped*,
  hardware decompresses on ordinary reads — no fault, no decompress-into-
  DRAM copy.
- **The decisive measured decomposition** (shared in the CRAM talk, per-page,
  by Kairui Song): a touched zram-swapped page costs **≈1.92 µs page-fault
  handling + ≈1.04 µs swap bookkeeping + ≈0.32 µs LZO decompression ≈ 3.3 µs
  total**. **Decompression is 10% of the cost; the MM software path is 90%.**
  [MEASURED, per-page, mainline-adjacent kernel]
- **Single-core arithmetic [MODEL from MEASURED components]:** one core pays
  the whole path serially → page-touch ceiling ≈ 4 KiB / 3.3 µs ≈
  **1.2 GB/s per core** for re-touched compressed pages, vs 10–30 GB/s
  DRAM streaming and ~100+ ns random DRAM loads. A hot loop whose working set
  slightly exceeds DRAM and *re-touches* compressed pages falls off a
  **10–25× cliff per touched page** — this is not a gentle slowdown, and the
  campaign's saturation laws say nothing else composes with a fault on the
  hot path. **Verdict for the hot loop: NEGATIVE.**
- **The conditional win (avoided-loss, measured):** when the working set
  *fits once compressed*, the compressed tier is never re-faulted from disk.
  Percona-Lab's zram/zswap DB benchmark (MySQL InnoDB buffer pool oversized
  past RAM): **disk swap costs 13–22% of workload throughput; zram/zswap with
  lz4/zstd show negligible overhead** when the compressed pool holds the
  hot set; with lz4-vs-zstd choices, constrained-VM workloads finish
  ~90 s vs ~110 s [MEASURED, practitioner-grade, multi-workload]. The OS
  compression tier is thus a **capacity lever that protects the hot set's
  DRAM residency**, not a performance lever on its own. Same class as the
  catalogued Optane-tiering exclusion — but that exclusion was priced for
  *hardware* tiering latency; software compression to *stay in DRAM* was
  never priced in this campaign.
- **CRAM (the future lever, not a today lever):** read-only random access at
  **≈98% of full-DRAM throughput** (489 M vs 498 M ops/s uniform; 321 vs 325
  M Zipf 0.99) — but measured **with ordinary DRAM standing in for the
  compression hardware** (isolating the software path only); writes force a
  fault back to normal DRAM (mapped read-only), and even 20%-write runs show
  direct-reclaim stalls (PSI "memory full" 35–37 s). Needs memory devices
  with built-in compression; prototype; no end-user availability.
  [MEASURED in-talk, hardware-SUBSTITUTED — magnitude not bankable]
- **Deconfliction with the DB's compression entries:** compressed execution
  (~2×, BI block-decode) and search-on-compressed (Elias-Fano D4) are
  *application-chosen* compression of data the program owns and decodes
  deliberately, winning by footprint→cache-residency. OS-transparent
  compression is *kernel-chosen*, triggered by pressure, with its cost in the
  fault path. Different mechanism, different bottleneck, no measured overlap.
- **Single-core:** the fault path is fully serial per core (purity clean);
  purity flag: CRAM's NUMA-node/ballooning machinery assumes server memory
  controllers; zram/VM-compressor reclaim activity is background kernel
  work sharing the core (the D8-OS-5 noise channel — double-count warning).
- **Potential gain (honest band):** hot loop: **≤0** (10–25× cliff on
  re-touched compressed pages). Avoided-loss tier: recovers most of a
  13–22% disk-swap penalty, i.e., worth **+13–22%** vs disk-swap-configured
  baselines on oversubscribed-but-compressible working sets. T1/T2
  well-provisioned benchmarks: exactly 0 (nothing swaps).
- **Implementation cost:** config-only on Linux (zram/zswap); zero code.
- **Cheapest falsifier (1 hour):** cgroup-limited run of the E2f hash join
  with RSS capped at 0.7× working set under {disk swap, zswap-lz4, zram-zstd,
  none-with-OOM-kill-risk}; measure end-to-end and major-fault counts. If
  zram-configured runs don't beat disk-swap runs by ≥10% on our kernels, the
  avoided-loss band is demoted.

---

## Composition notes (for the DB editor)

- **D8-OS4-2 (region) × D5C-1 P1 (HeapSiteSplit):** overlapping mechanisms
  (both deliver contiguity); the Van Kempen & Berger mimalloc number is the
  same "residual win over mimalloc" caveat D5C-1 already carries — book the
  max, measure jointly.
- **D8-OS4-1 (Exgen) × D8-OS-3 (MADV_COLLAPSE):** predicted
  superadditive-but-fault-path-shared; the new `MIMALLOC_LARGE_OS_PAGES`
  falsifier cleanly splits the superpage share from the metadata share.
- **D8-OS4-5 (compression tier) × D8-OS-5 (kernel noise):** reclaim-driven
  compression activity *is* the D8-OS-5 interference channel; an
  oversubscribed run measures both. Do not attribute the delta twice.
- **Nothing here stacks with batch/prefetch/SIMD laws:** all five entries
  touch either the fault path, the heap layout, or capacity residency — the
  measured saturation-cancellation law applies to any pairing with the
  latency-hider portfolio.

## Single-core purity ledger

| Entry | Pure? | Flag |
|---|---|---|
| D8-OS4-1 | Yes | none — design point is one thread |
| D8-OS4-2 | Yes | eval server dual-socket; single-thread workloads stated; shared LLC caveat |
| D8-OS4-3 | Yes, with flags | source systems multithreaded; single-thread runs only; GastCoCo co-design adjacent |
| D8-OS4-4 | Yes | parallel arm used only as a reference ceiling |
| D8-OS4-5 | Yes | kernel reclaim work shares the core (D8-OS-5 overlap); CRAM hardware substituted |

## TOP-3 strongest findings

1. **D8-OS4-2 — The 2026 replication of arena-vs-malloc (Van Kempen &
   Berger, arXiv:2605.17119):** the clean-heap arena win over mimalloc has
   collapsed to ≤15% (from 44% in 2002), but region allocators are *immune*
   to heap fragmentation that costs naive allocation up to 2× (27% even on
   mimalloc) — and their adversarial-allocation methodology exposes a
   clean-heap masking assumption our own EV-1 harness shares. Single-
   threaded workloads, explicit purity, cheap hours-scale falsifier on our
   existing harness.
2. **D8-OS4-5 — The transparent-compression verdict, priced:** a re-touched
   zram page costs ≈3.3 µs, of which decompression is only 0.32 µs — the
   serial fault path caps one core at ~1.2 GB/s (10–25× cliff), so the
   class is NEGATIVE as a hot-loop lever and only an avoided-loss lever
   (recovers a measured 13–22% disk-swap penalty when the compressed pool
   holds the hot set). CRAM's read-only ≈98%-of-DRAM result is real but
   hardware-substituted and prototype-gated.
3. **D8-OS4-4 — macOS first-touch asymmetry, measured:** Darwin has no
   fault-around (4× more minor faults than Linux on the same cached file —
   the "16 K page size" explanation is measured wrong), the mmap-vs-stream
   crossover sits at ⅓–⅔ of RAM, MADV_SEQUENTIAL helps +15% while
   MADV_WILLNEED doubles major faults. Extends D8-OS2-4's budget with the
   macOS row and de-risks every macOS-to-Linux port claim in the campaign.
