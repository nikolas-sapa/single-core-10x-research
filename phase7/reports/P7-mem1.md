# P7-mem1 — Memory: the page-walk deep dive

**Worker:** P7-mem1 (Phase 7 wave 1, frontier: Memory — page-walk deep dive).
**Date:** 2027-01-01.
**Mission:** multi-level page-walk costs measured on modern x86/ARM (the walk is
itself a dependent chain), TLB miss-handling pipelines, PCID/ASID effects, and
what software can do about walk latency *beyond hugepages*. 2020+ measured data
prioritized.

---

## Deconfliction header

**Inputs read first:** `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (Division 8
waves 1–5 + Division 3 wave 2), `phase7/RECONCILIATION.md`,
`phase7/AGENT_LEDGER.md` (no P7-mem1 row yet; no collision with
`E-EV2S*`, `RT-ext*`).

**Already catalogued — NOT re-logged here (cross-referenced only):**

| Existing entry | Coverage |
|---|---|
| D8-OS-1/2/3/4 | Huge-page promotion policy (HawkEye, mTHP/contpte, MADV_COLLAPSE, CBMM cost function) |
| D8-OS-5 | TLB shootdown batching/elimination |
| D8-OS-6 | Permission-flip via protection keys |
| D8-OS-7 | Walk-share audit of the 110 ns/hop anchor (conflation question) |
| D8-OS2-3/4 | khugepaged stall tax; MADV_POPULATE pre-faulting |
| D8-OS2-8 | KPTI/PCID ≈5% datum + `mitigations=off` 15–30% recovery (inside the composed OS-isolation policy) |
| D3M2-5 | "TLB is an unclaimed SECOND serial stage" (Basu 51%; Kandiraju TLB prefetching; the not-max()'d-away argument) |
| D5W5-6 | iTLB channel of code layout (+2% huge-page-aware placement) |
| phase4 D2 | Direct segments; speculative VA→PA (E9' family) |
| phase6 ~line 2330 (d5-compiler4) | Hugepage-aware TCMalloc (OSDI '21 Hunter et al.) — allocator plans TLB reach |
| phase-1 compendium | Huge pages as generic TLB lever |

**What this report adds (genuinely new):** the *decomposition of the walk
itself* — per-level latency ladder, paging-structure-cache residence as a
software-controllable variable, the MSHR/walker-count throughput ceiling, the
measured hardware ceiling on walk micro-optimization (Every Walk's a Hit),
PCID/ASID mechanism decomposition beyond the catalogued KPTI datum, pointer
compression as a TLB-reach lever, and the LA57 structural note. No entry here
re-states hugepage promotion policy.

**Search log (10 attempts, 9 returned; one HTTP 429, backed off ~60 s and
retried successfully):**
1. page table walk latency cycles per level measured Intel TLB miss 2022–23
2. paging structure cache / page walk cache measured study x86
3. PCID context-switch overhead measured KPTI
4. "Every Walk's a Hit" ASPLOS 2022 results
5. Apple M1/M2 page-table-walker reverse engineering (Dougall Johnson)
6. TLB/page-table prefetching papers 2021–2023
7. Arm Neoverse TLB-miss latency / walk telemetry
8. software PTE-prefetch trick
9. hugepage-free TLB-pressure levers (allocator/OS papers 2021–22)
10. V8 pointer compression measured impact
Plus primary-source fetches: The MMU Handbook ch. 4 + ch. 17 (secondary
synthesis, used with caution), dougallj/applecpu (Firestorm overview — no TLB
section; M1 PTW claims **dropped**, see Dropped list), jabperf LA57 article
(HTTP 403 — quantitative LA57 claims **dropped**).

---

## Entries

### P7M1-1 — The walk-latency ladder: a walk is 0–4 dependent memory accesses, and software controls the residence of every level

- **Mechanism:** a 4-level x86-64 walk is a serial dependent chain
  (PML4E→PDPTE→PDE→PTE), but it is *not* "4 memory accesses": each level's
  access hits whatever level of the cache hierarchy that page-table line
  currently occupies. Synthesized per-level costs (secondary source, consistent
  with the ASPLOS'22 primary below): ~4 cycles (L1) / ~12 (L2) / ~40 (LLC) /
  ~230 (DRAM) per level, plus a fixed walker overhead of ~14 cycles; a fully
  cold walk on DDR5-class memory is estimated at **720–1,000 cycles**
  [SECONDARY]. Intel's paging-structure caches (PWCs: PML4/PDPDE/PDE caches)
  pin the upper levels, so on real workloads the **average walk is already
  ~1.5 memory accesses** [ACADEMIC, measured in Every Walk's a Hit, ASPLOS'22].
  The decisive point for this campaign: **which levels are resident is a
  function of the page tables' own cache footprint — a variable software
  influences via data layout**, not a hardware constant.
- **Novelty:** the DB has the TLB as a second serial *stage* (D3M2-5) and the
  walk-share *audit* (D8-OS-7), but has never decomposed the walk itself into
  per-level residence or carried the 1.5-accesses/walk measured average. This
  entry converts D8-OS-7's open question into a structured measurement plan.
- **Evidence class:** [ACADEMIC] for the 1.5-accesses/walk average and the
  flattening results (Park et al., ASPLOS 2022, DOI 10.1145/3503222.3507718);
  [SECONDARY, treated as MODEL-grade] for the per-level ladder numbers (The
  MMU Handbook ch. 4/17 — anonymous educational synthesis, internally
  consistent but not peer-reviewed; the *structure* is [SPEC-level] Intel SDM).
- **Single-core judgment:** fully compliant — a per-core walker serving one
  thread's misses; no sharing assumption anywhere.
- **Honest band:** not a standalone lever — it is the **cost model** the other
  entries price against. Headline use: a walk's cost varies ~15× (≈60 cycles
  all-levels-L1 vs ≈940 cycles all-levels-DRAM), so "the TLB-miss penalty" is
  not one number, and any portfolio entry that books a flat walk cost is
  over- or under-counting.
- **Cheapest falsifier (½ day, Linux x86):** pointer-chase harness at 4K/THP=
  never; `perf stat -e dtlb_load_misses,dTLB_walk_duration` (or
  `dtlb_load_misses.walk_duration`) with the page-table pages (a) freshly
  evicted (`_clflush` on the PTE lines between iterations) vs (b) pinned hot.
  If measured walk duration does not move by ≥5× between (a) and (b), the
  ladder model is wrong for our silicon and D8-OS-7's flat-walk assumption
  stands.

### P7M1-2 — PTE-line clustering + software page-table prefetching: the software lever beyond hugepages

- **Mechanism:** two composable software moves that attack the *walk* stage,
  not the DRAM stage. (a) **PTE-line clustering:** a leaf-page-table cache
  line holds 64 consecutive 4 KiB PTEs = 256 KiB of virtual address space; if
  the allocator/layout places concurrently-hot objects so their pages fall in
  few PTE cache lines, a walk's leaf access (the level PWCs cover worst) hits
  cache instead of DRAM — TLB reach gains without any huge-page commitment or
  its fragmentation/defrag costs (the CBMM trap, D8-OS-4, is structurally
  avoided). (b) **Software page-table prefetch:** before a batch of first
  touches to fresh pages, issue data prefetches on the 4 page-table lines per
  target VA (addresses computable in userspace: the walk is a pure function of
  the VA given the PML4 base in /proc/self/pagemap or CR3 via
  `prctl(PR_SET_...)`-class knowledge — practically: prefetch the *leaf* line,
  which covers the next 64 pages anyway). This is the software-extractable
  core of the hardware result below.
- **Novelty:** not in the DB. PreFix/D5C-1 lays out *data* cache lines;
  D3M2-5 notes heap-layout↔TLB interaction but prices no mechanism; nothing
  in any phase treats the page table's own cache-line geometry as a layout
  objective or stages PTE prefetches in userspace.
- **Evidence class:** the enabling hardware result is [ACADEMIC, measured]:
  ATP (Vavouliotis et al., ISCA 2021) — exploiting *page-table locality* for
  TLB prefetching gives geomean +16.2% (Qualcomm workloads) / +11.1% (SPEC) /
  +11.8% (Big-Data 2020+) and cuts page-walk memory references up to −37%,
  beating prior TLB prefetchers by +3.4–8.7% — proof the page-table's own
  locality is a real, exploitable resource on 2020+ evaluated designs
  [SIMULATED: the speedups are simulator-based; the mechanism is not in
  question]. The *software* form of the lever on shipping silicon is
  [SPECULATIVE — derived, not yet measured anywhere we found]; the underlying
  constants (64 PTEs/line, per-level ladder) are [SPEC-level]+[SECONDARY].
- **Single-core judgment:** perfect — layout and prefetch issue on one core,
  one address space; no sharing, no kernel cooperation needed (works under
  THP=never, works on binaries you can relink but not rebuild logic into).
- **Honest band:** [SPECULATIVE] **1.03–1.15×** on out-of-cache, many-fresh-page
  phases (large hash joins, graph traversals at 4 KiB pages); ~1.0× where the
  working set already fits the TLB or where THP 2M pages are in effect (the
  leaf-line trick becomes moot at 2 granularity). Composes with the batch
  lever on a *different stage* (walk vs DRAM) per D3M2-5's not-max()'d-away
  argument — but this composition is predicted, not measured; per the
  saturation-cancellation law, budget it as additive only after measurement.
- **Cheapest falsifier (1 day, extends D8-OS-7's rig):** 2 GB Sattolo-corrected
  pointer chase + hash join, Linux x86, THP=never, `perf` walk-duration
  counters. Arms: (a) baseline; (b) same traversal with one `prefetcht0` per
  64-page PTE line issued one iteration ahead; (c) layout permuted so hot
  nodes' pages share PTE lines (block-align allocations to 256 KiB and pack
  hot set). Kill the lever if max(b,c) gain <3% end-to-end; log the measured
  walk-stage share either way as the resolution of D8-OS-7.

### P7M1-3 — Every Walk's a Hit: the measured hardware ceiling on walk micro-optimization is small — a boundary for E9'-class hopes

- **Mechanism:** Park et al. (ASPLOS 2022) flatten the page table so any walk
  is a single-access cache hit, plus prioritized refills. Measured on real
  workload traces: flattening **alone is worth only +2.3%** because existing
  PWCs already average ~1.5 accesses/walk; the full mechanism reaches +9.2%
  (up to +14.0% virtualized) — most of the gain comes from the
  priority/allocation machinery, not from shortening the walk chain.
- **Novelty:** new to the DB, and it is a **boundary entry**: the residual
  headroom in *walk mechanics themselves* (post-PWC) on real workloads is
  single-digit %, which (a) bounds any E9'-adjacent "make walks cheap" hardware
  speculation, and (b) redirects the translation-tax effort to where the
  measured leverage is: page size (D8-OS-1/2/3) and layout (P7M1-2). Consistent
  with the campaign's repeated finding that the profitable levers are
  representation and policy, not micro-machinery.
- **Evidence class:** [ACADEMIC, peer-reviewed, in-paper measured
  (simulator)]; baseline (conventional 4-level + PWC) is the paper's own
  fair baseline — no strawman flag, but simulator-based.
- **Single-core judgment:** compliant (single-core walker design study).
- **Honest band:** 0× adoptable (no silicon path) — value is the **ceiling
  number**: walk-mechanics headroom ≈ +2–9% class on memory-heavy workloads,
  vs double-digit-% for page-size/layout levers. Feeds the D3M2-7 ceiling
  table as the translation-row anchor.
- **Cheapest falsifier:** none needed beyond a 10-minute check that the
  baseline config includes PWCs (it does, per the paper's own
  1.5-accesses/walk measurement) before the synthesis quotes the +2.3%.

### P7M1-4 — PTW throughput is MSHR/walker-count-bound: a third bottleneck stage for miss-storm phases

- **Mechanism:** concurrent TLB misses are serviced by a bounded pool of
  page-table walkers and walk-MSHRs; misses to the same page coalesce into one
  walk, misses to distinct pages queue when all walker slots are busy.
  Reported capacity: **2 walkers per core (Intel Haswell→Sapphire Rapids),
  4 (AMD Zen 4), 2 (Arm Cortex-A710, AWS Graviton3)** [SECONDARY; consistent
  with vendor docs, not independently verified per-microarch]. A phase that
  first-touches many distinct pages per unit time (large hash-join build,
  fresh-arena sweep) can be **PTW-throughput-bound rather than
  latency-bound** — the TLB-side analogue of the campaign's L7 regime law
  (miss-throughput-bound ≠ latency-bound), which was derived for cache
  misses, never for walks.
- **Novelty:** new. The DB's L7 law and every latency model in D3/D8 treat the
  walk as a latency term; none models walker-slot occupancy as a throughput
  ceiling, and none notes that **coalescing makes the per-page (not per-
  access) miss rate the controlling variable** — one miss per page no matter
  how many of its cache lines are touched (this is also why the ρ-cycle trap
  interacts benignly with TLB: revisit-heavy chains re-hit MSHRs/TLB, not new
  walks).
- **Evidence class:** [SECONDARY→MODEL] mechanism and capacities (MMU Handbook
  ch. 17 synthesis of vendor data; structure is [SPEC-level]); no 2020+
  peer-reviewed per-chip MSHR census found within budget — the per-chip counts
  stay [SECONDARY] until checked against vendor optimization guides.
- **Single-core judgment:** fully compliant — walkers are per-core resources;
  the queueing modeled is single-thread self-contention (its own outstanding
  misses), exactly the regime the campaign measures.
- **Honest band:** not a software lever by itself — a **modeling constraint**:
  batch/prefetch schedules that touch ≥2–3 new pages per outstanding-miss
  latency window may saturate walker slots, capping the batch lever's
  translation-stage benefit earlier than a latency-only model predicts.
  Predicted visible only at 4 KiB pages with THP off; [SPECULATIVE] band:
  caps P7M1-2's upside in miss-storm phases.
- **Cheapest falsifier (½ day, same rig as P7M1-2):** sweep first-touch rate
  (batch size k over fresh pages) at fixed footprint; measure
  walk-duration-vs-throughput crossover. If walk throughput scales linearly
  with k well past the point where DRAM bandwidth saturates, the walker-pool
  ceiling is not binding on our workloads → log as a bounded negative.

### P7M1-5 — PCID/ASID decomposed: for ONE pinned thread the material effect is user-TLB survival across kernel entries, not context switches

- **Mechanism:** PCID (x86, 12-bit) / ASID (ARM, 8/16-bit) tag TLB entries per
  address space so switches need no full flush. Decomposed for the single-core
  campaign: (a) *context switches* — irrelevant for a pinned single-thread
  compute kernel (no switches); the oft-quoted "10–30% context-switch gain"
  [SECONDARY] does not apply. (b) **Kernel entries** — with KPTI and no PCID,
  every syscall/IRQ/timer-tick entry flushes non-global user TLB entries; with
  PCID (kernel on a reserved PCID, CR3 no-flush bit) user translations survive
  the excursion. This converts D8-OS2-8's aggregate "KPTI ≈5% with PCID vs
  15–30% without" into a mechanism: the tax is a **refill wave per kernel
  entry** (warmup 500–2,000 cycles of walks [SECONDARY]), paid once per
  entry, amortized over the following user-phase length — so the *per-IPC*
  cost scales with (kernel entries × refill wave) / (inter-entry work), which
  is why syscall-heavy phases pay 15–30% and compute kernels pay ~0.
  (c) ARM ASID generation rollover forces a periodic full flush — a low-frequency
  tail event, not a steady-state tax [SECONDARY].
- **Novelty:** the KPTI/PCID numbers are already in D8-OS2-8 — **this entry
  adds only the mechanism decomposition and the "kernel entries, not context
  switches, are the single-core-relevant channel" reframing. Flagged:
  do not double-book; D8-OS2-8 keeps the numbers, this keeps the mechanism.**
- **Evidence class:** [SECONDARY/blog-grade] for the mechanism split and the
  100-cycle-class CR3-switch figure; the 15–30%/5% KPTI band is [MEASURED,
  third-party, already catalogued].
- **Single-core judgment:** compliant; the relevant regime (one pinned thread,
  kernel noise on the same core) is exactly the campaign's measurement
  condition.
- **Honest band:** no new ×; it sharpens *where* in the EV-1 variance budget
  the translation noise lives (per-kernel-entry spikes, not steady-state) and
  explains why D8-OS-5's mlock/MADV_POPULATE arm and `isolcpus`-class isolation
  compose: fewer kernel entries → fewer flush events.
- **Cheapest falsifier (hours):** on the pinned probe: `perf stat` with
  `context-switches` + a syscall-storm arm vs a no-syscall arm, PCID on
  (default) vs KPTI-off; if the syscall-starm delta is ≫ the no-syscall delta,
  the per-entry mechanism (not steady-state tax) is confirmed on our silicon.

### P7M1-6 — Pointer compression as a TLB-reach lever: 32-bit offsets shrink the *page footprint*, not just the cache footprint

- **Mechanism:** replacing 64-bit pointers with 32-bit offsets from a base
  (V8-style pointer compression, or index-based data structures generally)
  packs ~2× more objects per page, so the same logical working set touches
  ~half the distinct 4 KiB pages — proportionally less TLB pressure, fewer
  walks, *and* denser cache lines. The DB's compression division (FSST/ALP/
  value compression) compresses **values**; nobody catalogued compressing
  **addresses** as a translation-tax lever. Distinct from D8-OS-2's contpte
  (which stretches one TLB entry over more VA): this shrinks the VA the
  working set actually needs.
- **Novelty:** new mechanism-class entry (grep-verified: "pointer compression"
  absent from phase4/5/6 DBs).
- **Evidence class:** [MEASURED, vendor + community] for the memory effect:
  V8 pointer compression cuts heap 30–43% with broadly neutral-to-positive
  performance (cache/bandwidth gains offset base-pointer arithmetic; some
  production reports of improved tail latency) — but the **TLB-channel
  attribution is [MODEL]**: no source we found isolates dTLB-miss reduction as
  the cause; the honest claim is "footprint halves, all footprint-derived
  costs (cache, TLB, walks) plausibly drop."
- **Single-core judgment:** fully compliant — a data-representation change on
  one core; also aligns with the campaign's representation-first thesis (X2).
- **Honest band:** on out-of-cache pointer-rich structures at 4 KiB pages:
  [MODEL] **1.02–1.10×** from the TLB channel alone (bounded by D3M2-5's
  1.1–1.5× full-TLB band times a ~0.5 footprint factor), plus the (already
  separately-valued) cache-bandwidth gains; ~1.0× in-cache. Interacts with
  P7M1-2: denser pages cluster into fewer PTE lines automatically.
- **Cheapest falsifier (1 day):** take the W2 hash-join/graph kernel, build a
  32-bit-offset variant (already exists in CSR form — X2's representation!),
  measure `dTLB-load-misses` + walk-duration at 4K/THP=never vs the 64-bit
  pointer version at equal logical footprint. If dTLB misses don't fall
  proportionally to distinct-page reduction, the TLB channel is noise → keep
  the entry only as a cache lever (already covered elsewhere) and mark the
  TLB channel DEAD.

### P7M1-7 — Morrigan: the instruction-side walk/prefetch lane exists and pays, mirroring the data-side results

- **Mechanism:** instruction-TLB misses have their own walk cost and their own
  prefetching opportunity; Morrigan (MICRO 2021) is a composite ITLB prefetcher
  (multiple successor targets per page) measuring **7.9→10.3% speedup,
  approaching an 11.1% ideal** on large-footprint server binaries.
- **Novelty:** pointer entry extending D1F (front end) and D5W5-6 (iTLB
  placement): the DB's iTLB entries are layout-side; this is the prefetch-side
  sibling. Logged to prevent re-derivation; not portfolio material by itself.
- **Evidence class:** [ACADEMIC, simulator].
- **Single-core judgment:** compliant. **Honest band:** T3 only, low single
  digits, same trigger condition as D5W5-6 (hot text ≫ L1i-TLB coverage).
- **Cheapest falsifier:** folds into D1F-5's front-end PMU topdown
  (`frontend_retired` iTLB-miss-class events); kill if iTLB-stall share <3%.

### P7M1-8 — LA57 (5-level paging): one more dependent level in the walk chain — a structural caution, not a measured cost

- **Mechanism:** 5-level paging extends the walk to 5 dependent levels
  (worst case 6 memory accesses per walk incl. the data access). On hardware
  without >64 TiB of addressable need it is pure added depth; Linux exposes
  `no5lvl` to stay on 4 levels.
- **Novelty:** absent from the DB; recorded as a **configuration guardrail**
  for any future Linux x86 measurement box (the campaign's D8-OS-7/P7M1-2
  falsifiers run on one).
- **Evidence class:** structure [SPEC-level]; the "measured overhead is small"
  claims found in the search were blog-grade and the one measurement article
  found was unreachable (HTTP 403) — **quantitative LA57 cost claims are
  DROPPED as unverifiable this session**; only the structural point and the
  `no5lvl` knob are asserted.
- **Single-core judgment:** compliant (per-core walker depth).
  **Honest band:** unknown, expected ≪1% with warm PWCs [SPECULATIVE] —
  verify on the measurement rig before any portfolio use.
- **Cheapest falsifier (minutes, rides on any P7M1-2 run):** boot param
  `no5lvl` on/off, same harness, report the delta; first real number into the
  DB either way.

---

## Dropped (could not verify — listed for honesty, not logged as entries)

1. **Apple M1/M2 page-table-walker internals** (walk caches, TLB sizes):
   Dougall Johnson's Firestorm overview contains no TLB/PTW section; the
   widely-cited M1 MMU details could not be reached from a primary source this
   session. All Apple-PTW-specific claims dropped; the campaign's Apple-silicon
   caveat stays with D8-OS-7 (16K pages, no user promotion policy).
2. **The MMU Handbook's "measurements"** (STREAM +21–24% with huge pages; DB
   index-scan 12,500→34,000 q/s): suspiciously round, unsourced, author-
   unknown educational synthesis — treated as illustrative only; nothing
   quoted from it as measurement. Its structural content (pipeline stages,
   PWC roles, walker counts) used only as [SECONDARY] corroboration.
3. **"Cortex-A78 has no PWC"** (handbook claim): unverified against the Arm
   TRM — dropped.
4. **LA57 quantitative overhead**: source unreachable (403) — dropped (see
   P7M1-8).
5. **"Every Walk's a Hit achieves 1.0 accesses/walk"** — verified [ACADEMIC];
   kept. **"Shared Page Walk Cache −19.8% walk misses"** (Springer chapter):
   single source, could not reach the PDF to check the baseline — dropped.
6. **SoftWalker / cuPTW / NB-Walker** (GPU page-walk papers, MICRO'25/'26):
   out of scope (multi-tenant GPU MMUs); noted here only so future workers
   don't re-search them for single-core material.

## Cross-links into the campaign

- **D8-OS-7 (walk-share audit)** gets its measurement design from P7M1-1's
  falsifier; P7M1-2's harness is the same rig — one session can close both.
- **D3M2-5 (TLB as second serial stage)** is upgraded from a two-chain claim
  to a per-stage cost model (P7M1-1) with a throughput ceiling (P7M1-4).
- **L7 regime law** generalizes: miss-throughput-bound vs latency-bound now
  has a translation-side instance (P7M1-4).
- **Saturation-cancellation law:** P7M1-2 × batch is *predicted* additive
  (different stages) but unmeasured — booked as max() until the falsifier
  says otherwise, per the law's discipline.
- **E9' (serial-chain endgame):** P7M1-3 caps walk-side hardware hopes at
  single-digit %; the translation part of E9's headroom should be booked
  through page-size/layout levers (D8-OS-1/2/3, P7M1-2, P7M1-6), not walk
  machinery.

---

## TOP-3

1. **P7M1-2 — PTE-line clustering + software page-table prefetching.** The
   only genuinely new *software* lever found beyond hugepages: treat the page
   tables' own cache lines (64 PTEs = 256 KiB VA each) as a layout objective
   and prefetch them ahead of first touches. Mechanism validated from the
   hardware side (ATP, ISCA'21: page-table locality worth double-digit %,
   walk memory refs −37%); the userspace form is unmeasured — 1-day falsifier
   already specified, shares a rig with D8-OS-7. Honest band 1.03–1.15× on
   out-of-cache fresh-page phases at 4 KiB pages.
2. **P7M1-1 — The walk-latency ladder (0–4 dependent accesses, per-level
   residence software-influenced; measured mean 1.5 accesses/walk).** Converts
   "the TLB-miss penalty" from one number into a 15×-wide distribution that
   layout controls — the cost model every other translation entry should price
   against, and the concrete design for D8-OS-7's walk-share measurement.
3. **P7M1-3 — Every Walk's a Hit as the measured hardware ceiling (+2.3% for
   flattened walks alone; PWCs already at 1.5 accesses/walk).** A boundary
   result that redirects the translation-tax effort from walk micro-machinery
   (E9'-adjacent) to page size and layout — the campaign's recurring
   conclusion, now with a translation-specific measured cap.

**Bottom line for the single-core thesis:** the walk is a real second serial
stage (confirming D3M2-5), but 2020+ measurements say its *residual* cost
after PWCs is small and its *avoidable* cost is governed by page size and
data/page-table layout — software levers, not hardware ones. The one
unexploited software lever is P7M1-2; everything else in this frontier is
measurement design (P7M1-1), modeling discipline (P7M1-4), or configuration
hygiene (P7M1-5, P7M1-8).
