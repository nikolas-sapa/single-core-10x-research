# D8-OS (1/6) — Page-Table Walk Elimination at OS Level: Huge-Page Promotion Policies, Measured End-to-End

Worker: Phase 6, division d8-os, worker 1 of 6.
Inputs read first: `FINDINGS_MAP.md`, `phase5/NOVELTY_DB.md` (full, 2,423 lines),
`phase4/NOVELTY_DB.md`. Method: 8 web searches, primary sources chased where the
tooling allowed, unverifiable threads dropped (§6). Entries are **staged here,
not merged** into any DB. No git; this output file only.

---

## 0. Dedup check — what is already catalogued (NOT re-logged)

- **Huge pages as a hardware/TLB lever** (Phase 1 compendium, "Memory:" line) — the
  generic mechanism, no OS promotion-policy pricing.
- **Direct segments** (Basu/Hill/Swift, ISCA'13) — phase 4 D2; hardware base-bounds.
- **Speculative VA→PA translation** (Revelator, arXiv:2508.02007) — phase 4 D2;
  hardware address prediction. My entries are the *OS-policy* complement, not a dupe.
- **Maple Tree** (phase 5 F7a-D6) — VMA lookup structure, not page-table walk cost.
- **F2a's OS tax ledger** (phase 5) — syscalls, allocator, hybrid scheduler;
  explicitly does *not* cover page-table policy, shootdowns, or promotion.

**Verdict:** the entire OS-side translation-tax lane — promotion policies, their
costs, shootdown elimination, and the userspace promotion interfaces (2024–25
kernel work) — is absent from every catalogue in the repo. It is genuinely
unscouted. Everything below is new relative to the DBs.

---

## 1. The measured stakes (context anchor)

- Production database profiling: **20–35% of total CPU cycles in
  `dtlb_load_misses.walk_duration`** before THP; enabling huge pages cut TLB
  misses **60–70% (up to ~6×)** and gave **15–35% throughput** on large-table
  scans [MEASURED, production/blog-grade: Alexandr Nikitin's THP impact
  measurements + Meta-class profiling write-ups]. This is the same bottleneck
  family as the campaign's batch-decoupling law (14.8× at ~110 ns/hop): a
  page-table walk is a *pointer chase through 4–5 levels of pinned memory* —
  exactly the serial-chain shape the campaign says is compiler-immune.
- The cost side is real too: a huge-page allocation + zero costs **~10⁶ cycles**
  (CBMM, USENIX ATC 2022) and Linux's distributed THP implementation has
  exhibited **page-fault latencies in the 100s of ms** under fragmentation
  [MEASURED, ATC'22; Panwar's thesis]. "Promote everything" is not a policy;
  promotion policy is a real optimization axis with a real price.

Campaign framing: the DB prices translation only through *hardware* levers
(direct segments, speculative walk). The OS controls the same cost through
*what the page tables contain* — and nobody priced that axis end-to-end.

---

## 2. Discoveries

### D8-OS-1 — Fine-grained promotion policies measurably beat Linux THP itself: HawkEye

**Label:** [ACADEMIC, in-paper measured] · **T-class:** T2 (T1 for memory-heavy suites)

- **Mechanism.** Linux THP promotes at 2 MB / fault-time / all-or-nothing and
  demotes only under memory pressure. HawkEye (Panwar, Bansal, Gopinath,
  ASPLOS 2019, IISc) manages huge pages at *similarity-grouped sub-page
  granularity*: contiguously-accessed 4 KB sub-regions are grouped, and
  promotion/demotion decisions are made asynchronously per group on *access
  similarity*, not on fault events. Decoupling policy from the fault path
  removes the huge-page fault-latency spikes and the bloat that makes THP
  net-negative on fragmented systems.
- **Numbers.** Up to **2× speedup over Linux THP, geomean 1.3×, TLB miss rate
  down 2.9× average** (paper's own end-to-end runs).
- **Why missed.** The compendium's "huge pages" entry is a capacity/TLB-reach
  line item; the promotion-*policy* literature (HawkEye → Remix → CBMM) was
  never surveyed, and phase 4's memory division read this literature only
  through the hardware lens (D2).
- **Single-core compliance.** Total — kernel policy for one thread's address
  space; no parallelism anywhere.
- **Gain estimate (honest).** Vs *untuned* Linux THP: 1.3× geomean (paper).
  Vs tuned `madvise`-mode THP on a clean system: expect much less — stage at
  **+5–15%** on the campaign's DRAM-bound kernels.
- **Cheapest falsifier (½ day).** Linux arm64 box (or M-series under
  Asahi/Linux VM): run the campaign hash-join probe with {THP never / always /
  madvise} × {khugepaged on/off}; `perf stat -e dTLB-load-misses,dtlb_walk`;
  EV-1 paired A/B. If tuned madvise already captures ≥90% of HawkEye's delta,
  the lever reduces to "turn THP on properly" (still a real finding — see D8-OS-7).

### D8-OS-2 — mTHP + arm64 contpte (2024–25): the middle sizes the campaign never knew shipped

**Label:** [MEASURED, kernel-tree/vendor benchmarks] · **T-class:** T2, T1 on arm64

- **Mechanism.** Linux 6.8 merged **multi-size THP (mTHP)** (Ryan Roberts, Arm):
  anonymous large folios at 16K–1M between 4K and 2M. Linux 6.9 merged
  **contpte**: 16 adjacent 4K PTEs marked contiguous set one TLB entry per
  64 KB on arm64 — **16× TLB reach from 4K-granularity allocation**, without
  2M commitment or its fragmentation/bloat cost. Promotion then happens
  naturally at allocation granularity instead of by khugepaged sweep.
- **Numbers.** Kernel build on Ampere Altra with mTHP+contpte: **−4.6% wall /
  −38% kernel time** (Roberts; John Hubbard, Nvidia, reported up to 5.4%/38%);
  **−33% page faults with 64K mTHP** on arm64 [MEASURED, LWN 954094/955575/
  974826; LPC 2024 benchmark deck]. David Hildenbrand's caveat: not yet safe
  as automatic default (fragmentation, COW splitting) — opt-in.
- **Why missed.** Post-catalogue kernel work (2024–25); it lives in LWN/kernel
  trees, not in the paper venues the campaign's divisions scan. It is also the
  *practical* version of the campaign's D8-OS-1 entry: shipping, tunable today.
- **Single-core compliance.** Total.
- **Gain estimate.** **+5–15% end-to-end** on out-of-cache working sets at 4K
  page granularity; on Apple silicon (16K native pages) the 4K-linux tax it
  removes partially doesn't exist — see D8-OS-7's portability warning.
- **Cheapest falsifier (½ day).** Same rig as D8-OS-1, add {mTHP anon=64K} ×
  {contpte on/off}; count faults + dTLB events. Kill if <2% on the probe.

### D8-OS-3 — Userspace-directed promotion: MADV_COLLAPSE moves promotion policy into the allocator

**Label:** [MEASURED, vendor + kernel] · **T-class:** T2, **T3 via LD_PRELOAD**

- **Mechanism.** MADV_COLLAPSE (Linux 6.1; Zach O'Keefe, Google) lets the
  *process* synchronously collapse a 4K-backed range into a THP on demand,
  bypassing khugepaged's heuristics and even THP=madvise/never settings. The
  party that *knows* which region is hot — the allocator, the JIT, the
  workload itself — owns the promotion policy, instead of the kernel guessing
  from access-bit samples.
- **Numbers.** Motivating Google production case: **~20% of CPU cycles in
  dTLB stalls** on a service before collapse; a KVM post-migration first-read
  went **~1084 ms → ~432 ms** with collapse on the pulled chunks
  [MEASURED, kernel commit/LWN 887753/897115].
- **Why missed.** Phase 5 F2a priced the allocator as kernel-traffic source
  and layout producer, but never saw the allocator as the **promotion-policy
  controller**. The natural composition — Exgen-Malloc's deferred-OS-commit
  (F2-05.1) hands out 4K pages, then calls MADV_COLLAPSE on the arena when it
  turns hot — combines both findings and was visible to neither worker.
- **Single-core compliance.** Total.
- **Gain estimate.** On the campaign's GB-scale kernels under THP=madvise with
  a non-cooperating allocator: **+10–20%** (bounded above by the 20–35%
  dTLB-stall share of DB-class workloads; the campaign's kernels are
  pointer-heavy in the same regime). Under THP=always pre-collapsed: ~0.
- **Cheapest falsifier (1 day).** LD_PRELOAD shim: `madvise(MADV_HUGEPAGE)` +
  periodic `MADV_COLLAPSE` over the probe's hot arena after warmup; paired A/B
  under EV-1 on the Linux rig. Sink-identical output. Kill if <3%.
- **T3 note.** This is the only promotion lever reachable from *unmodified
  legacy binaries* (LD_PRELOAD allocator shim) — the T3 portfolio currently
  books nothing from the translation axis; this adds a small real term.

### D8-OS-4 — The promotion-policy cost function: when promotion is worse than nothing (CBMM)

**Label:** [ACADEMIC, measured] · **T-class:** constraint on D8-OS-1/2/3

- **Mechanism.** CBMM ("Cost-Benefit Memory Management," USENIX ATC 2022)
  prices promotion per-event: huge-page allocation+zeroing ≈ **10⁶ cycles**,
  fault latencies in the 100s of ms under fragmentation; its cost-benefit
  scheduler cuts the most expensive soft-fault costs **2–3 orders of
  magnitude** vs Linux and HawkEye and runs **~35% faster than Linux** on
  fragmented systems.
- **Why missed.** The campaign's composition laws (saturation, max()-rule)
  have no *negative-cost* memory-management entry at all; every catalogued
  technique is assumed non-regressive. THP=always on a fragmented host is the
  standing counterexample: it can *slow down* the exact kernels it is meant to
  speed up, and the DB has no line saying so.
- **Single-core compliance.** Total (it is a policy-economics entry).
- **Gain estimate.** Not a gain — a **guardrail**: portfolio math must carry a
  "promotion is defrag-conditional" clause, and the falsifiers in D8-OS-1/2/3
  must include a fragmented-memory arm, or their numbers are flattered.
- **Cheapest falsifier (included in D8-OS-1's run).** Run the fragmented arm
  (fill/fragment memory before the probe). If madvise-mode never regresses,
  the guardrail is cheap to keep; if THP=always regresses vs never, the DB
  gets its first measured negative-cost entry.

### D8-OS-5 — Shootdown elimination/batching: the kernel's own translation noise, now priced and reducible

**Label:** [ACADEMIC/MEASURED] · **T-class:** T2 tail/measurement-hygiene

- **Mechanism & evidence.** Three independent lines:
  1. **Amit & Tai, "Don't Shoot Down TLB Shootdowns!", EuroSys 2020**
     (VMware Research): replace strict shootdowns with deferred, batched,
     recoverable invalidations (userspace-safe batching); removes the
     shootdown serial path from memory-management operations.
  2. **Hydra (USENIX ATC 2024, Gao et al.)**: precise *page-table sharer*
     knowledge so invalidations go only to actual sharers; reported slowdown
     reductions up to **40×** in shootdown-heavy operations [ACADEMIC —
     magnitude secondhand via search synthesis; verify against the PDF before
     banking the number; mechanism solid].
  3. **Linux mainline, 2024–25**: arm64 batched/deferred shootdown for
     reclamation/migration (LWN 928643); folio-migration batching cutting
     TLB/interrupt traffic **>90%** with **>5% runtime improvement**
     (LWN 970197).
- **Why missed.** Shootdowns were assumed irrelevant to a single-core campaign.
  They are not: a *pinned single-threaded* process still eats shootdown IPIs
  and local flushes from kswapd reclaim, page migration, khugepaged, and its
  own mprotect/fork/CoW — background kernel threads share the core and evict
  the working set. On the campaign's latency-critical kernels (IQR 54%
  load-fragile per phase 4 D8), this is tail-noise the EV-1 harness has been
  quietly absorbing.
- **Single-core compliance.** Total — batching reduces interrupts to the one
  core; no second core needed.
- **Gain estimate.** Mean: **0–5%**. Tail: larger, and *measurement-hygiene
  relevant* — it tightens the campaign's own variance.
- **Cheapest falsifier (hours).** On the Linux rig: probe with working set
  fully faulted in and `MADV_POPULATE_READ`+mlock'd (≈ zero shootdowns) vs
  reclaim-pressured; compare p99 and mean. The delta prices the kernel's
  translation noise on one core.

### D8-OS-6 — Permission-flip elimination via protection keys: mprotect's TLB shootdown, deleted

**Label:** [MEASURED] · **T-class:** T2 (JIT/sandbox segments), T3-adjacent

- **Mechanism.** `mprotect()` writes PTEs → TLB shootdown → µs-class stall
  per flip. Intel MPK (pkey_mprotect) moves per-page permissions into a
  per-thread register (PKRU) — **one WRPKRU instruction, no PTE write, no
  shootdown**. libmpk (Park, Lee, Xu, Moon, Kim, USENIX ATC 2019, Georgia
  Tech — ATC, *not* OSDI) adds key virtualization + lazy inter-thread sync,
  making pkeys a drop-in mprotect replacement: **up to 8.1× over
  mprotect-based secure equivalents** (OpenSSL, JS-JIT guards, Memcached)
  [MEASURED].
- **Campaign translation.** Every campaign idea that flips page permissions at
  runtime — check-free fast-loop cloning with guard pages (ODeSSy-style guard
  synthesis, F8a), W^X JIT tiers, heap-region quarantine — pays mprotect's
  serial shootdown chain unless it uses pkeys. The DB prices mprotect nowhere.
- **Single-core compliance.** Total (a register write on one core).
- **Caveat.** Apple silicon has no pkeys; arm64's equivalent (FEAT_S1POE,
  permission overlays) is only reaching new server cores (2025+) — flag
  as platform-conditional, x86-linux-first.
- **Gain estimate.** Only on flip-heavy segments: up to the libmpk 8.1× on
  those segments; ~0 on the campaign's compute kernels unless guard-flipping
  is in the hot loop. Stage at segment-level, not suite-level.
- **Cheapest falsifier (½ day).** Microbench: flip a guard page 10⁶×/s via
  mprotect vs pkey_mprotect, single thread, Linux x86; verify the µs→ns
  transition; then decide if any campaign kernel flips permissions in-loop.

### D8-OS-7 — Cross-cut: the campaign's own DRAM-regime numbers carry an unpriced TLB-walk term, and its direction differs by host

**Label:** [SPECULATIVE → ½-day checkable] · **T-class:** methodology (extends D8/EV-2)

- **Mechanism.** All campaign batch-decoupling measurements (14.8× at ~110 ns/
  hop) ran on Apple M-series (16K pages, no user-controllable promotion policy,
  no THP equivalent exposed). The same experiment on Linux x86-64 with 4K pages
  and THP=never would add a page-walk term to every hop — so the *ported*
  ratio is not the *measured* ratio until promotion policy is set. Conversely,
  part of the measured "DRAM latency" on M-series may itself be dTLB-refill
  walk time, not DRAM CAS latency — those two are conflated in the current
  accounting and kperf's DTLB-miss counters can split them.
- **Why missed.** Phase 4's ρ-cycle retro-audit covered cache self-pollution;
  nobody audited TLB-walk self-pollution, which has the same shape (a random
  mapping self-caches TLB entries) and the same power to distort the
  ~110 ns/hop anchor that the batch law is calibrated to.
- **Single-core compliance.** Total.
- **Gain estimate.** Not a technique — a **de-risking of the campaign's most-
  cited constant**. If walks are ≥20% of the 110 ns, the batch-lever ceiling
  at true DRAM is higher than reported (good news); if <5%, the anchor stands.
- **Cheapest falsifier (½ day).** Re-run the 2 GB batch-decoupling harness
  under `kperf` with DTLB_MISS / page-walk counters (EV-2 protocol); on Linux,
  same harness with {THP never, madvise+collapsed}. Report walk-share of the
  hop latency. This also retro-audits published latency numbers (IMPICA, 7-cpu)
  for the same conflation — add it to the pending retro-audit's checklist.

---

## 3. Composition notes (against the phase-4 laws)

- **D8-OS-1/2/3 attack the same bottleneck as batch decoupling** (miss latency
  at DRAM) → per the saturation law, portfolio math is **max(), not sum**, with
  batch-16: promotion shrinks the *number* of walks; batching *hides* them.
  Re-measure after each composition step; predicted combined effect ≤ max(),
  but promotion is nearly free to configure, so it should always be ON in any
  measured portfolio (it changes the constant the other levers are priced
  against).
- **D8-OS-3 × F2-05.1 (Exgen-Malloc):** predicted **superadditive or clean-
  multiplicative** — the allocator supplies deferred commitment; collapse
  supplies promotion timing; disjoint mechanisms, disjoint times (setup vs
  steady state). Flag for the red team: both touch the same fault path.
- **D8-OS-5/6 × everything:** kernel-noise and permission-flip elimination are
  *floor-lowering* levers — they don't add a multiplier, they remove variance
  and serial kernel entries that every other measurement pays. Model as an
  additive constant + tail improvement, not a product term.
- **vs D2 (speculative VA→PA, direct segments):** OS promotion policies and
  hardware prediction are *complementary layers* on one cost; direct segments
  remain the hardware ceiling, promotion policy the shipping-today software
  version. Do not sum.

## 4. T1/T2/T3 summary

| Discovery | T1 | T2 | T3 |
|---|---|---|---|
| D8-OS-1 HawkEye-class policy | yes (memory-heavy) | +5–15% est. | no |
| D8-OS-2 mTHP+contpte | yes (arm64) | +5–15% est. | no |
| D8-OS-3 MADV_COLLAPSE | yes | +10–20% est. | **yes (LD_PRELOAD)** |
| D8-OS-4 CBMM cost function | guardrail | guardrail | guardrail |
| D8-OS-5 shootdown batching | tail | 0–5% + hygiene | tail |
| D8-OS-6 pkeys | segment (JIT/sandbox) | segment | hard (pkeys need OS ABI) |
| D8-OS-7 walk-share audit | methodology | methodology | methodology |

## 5. Staged NOVELTY_DB entries (do not merge from here)

```
### D8-OS (page-table walk elimination at OS level — huge-page promotion policies)
- D8-OS-1 Fine-grained promotion policy (HawkEye, Panwar/Bansal/Gopinath ASPLOS'19):
  similarity-grouped sub-page promotion, async, off the fault path; up to 2x / geomean
  1.3x over Linux THP, TLB misses -2.9x [ACADEMIC, in-paper]. T2. Falsifier: THP-mode
  sweep on Linux arm64, 1/2 day.
- D8-OS-2 mTHP + contpte (Linux 6.8/6.9, Roberts/Arm): 16K-1M anon folios + arm64
  contiguous-PTE 64KB TLB entries; kernel build -4.6% wall / -38% kernel time, faults
  -33% @64K [MEASURED, kernel-tree/LWN 954094/955575/974826; LPC'24]. Opt-in (Hildenbrand
  caveat). T2. Falsifier: add mTHP/contpte arms to the same sweep, 1/2 day.
- D8-OS-3 Userspace promotion (MADV_COLLAPSE, Linux 6.1, O'Keefe/Google): allocator/JIT-
  directed synchronous collapse; Google motivation ~20% cycles in dTLB stalls; 1084->432ms
  post-migration first read [MEASURED, LWN 887753/897115]. T2 + T3 via LD_PRELOAD — only
  translation-axis lever legacy binaries can reach. Falsifier: preload shim + collapse on
  hot arena, 1 day.
- D8-OS-4 Promotion cost function (CBMM, ATC'22): alloc+zero ~10^6 cycles, 100s-of-ms
  faults under fragmentation; cost-aware policy 2-3 orders cheaper on the worst faults,
  ~35% > Linux fragmented [ACADEMIC]. First NEGATIVE-COST guardrail entry: THP=always can
  regress; falsifiers must include a fragmented arm.
- D8-OS-5 Shootdown elimination/batching: Amit & Tai EuroSys'20 (deferred recoverable
  invalidation); Hydra ATC'24 (sharer-precise invalidation, up to 40x fewer — magnitude
  secondhand, verify PDF); Linux 2024-25 arm64 deferred batched shootdown + folio
  migration batching (>90% interrupts, >5% runtime, LWN 928643/970197). Single-core
  relevance: background-kernel-thread shootdown noise on the pinned core; mean 0-5%,
  tail + measurement hygiene.
- D8-OS-6 Permission-flip elimination (libmpk, Park et al. ATC'19): pkey register write
  replaces mprotect's PTE+shootdown path; up to 8.1x on flip-heavy segments [MEASURED].
  Platform-conditional (no pkeys on Apple; arm64 POE 2025+). Segment-level only.
- D8-OS-7 Walk-share audit [SPECULATIVE->checkable]: campaign's 110ns/hop anchor conflates
  DRAM latency with dTLB-walk time; same self-cache shape as the rho-cycle trap, unpriced.
  Falsifier: kperf DTLB counters on the batch harness (EV-2), 1/2 day; add walk-share to
  the pending published-latency retro-audit checklist.
```

## 6. Dropped / unverifiable threads

- **Remix / "Making Huge Pages Actually Useful" (ASPLOS'18, Panwar, Bhattacharjee
  lineage)** — the shared/file-backed huge-page remixing line; search could not
  pin its end-to-end numbers this session (ATC'22 result tables not retrievable);
  its mechanism is partially covered by D8-OS-1's policy family. Dropped rather
  than half-claimed; re-check the ASPLOS'18 PDF directly before staging.
- **Hydra's 40× figure** — single secondhand synthesis hit; mechanism retained
  in D8-OS-5, magnitude flagged, do not bank until the ATC'24 PDF is read.
- **xHeap (ACM, huge-page optimizations for memory offloading)** — offloading
  context, not single-core steady-state; no clean single-core number surfaced.
- **Various blog THP claims (e.g. "10× from mTHP", Nvidia anecdote)** — kept
  only the sourced LWN/LPC figures (5.4%/38%/33%); the 10× anecdote dropped.

## 7. Search log (8)

1. HawkEye ASPLOS'19 speedup over THP → confirmed 2×/1.3×/−2.9×
2. Remix / OS-forgotten huge pages ATC'22 → numbers unretrievable; CBMM surfaced instead
3. mTHP 6.8 measured performance → LWN 954094/955575/974826, LPC'24 deck
4. TLB shootdown elimination/batching 2023–25 → Amit&Tai EuroSys'20, Hydra ATC'24, LWN 928643/970197
5. libmpk / pkeys / mprotect shootdown → ATC'19 (venue corrected from assumed OSDI), 8.1×
6. MADV_COLLAPSE / process_madvise measured → LWN 887753/897115, Google 20%-cycles motivation
7. LWN two-talks mTHP performance session → Hildenbrand/Weiner caveats, 4.6%/38% figures
8. Production THP/khugepaged tuning → 20–35% cycles in dTLB stalls, 60–70% miss reduction, madvise-mode consensus
