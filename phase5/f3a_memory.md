# F3a — MEMORY: The Translation Substrate Beyond Predict-or-Eliminate

Phase 5 frontier specialist report (F3, specialist A).
Inputs read first: `phase4/SYNTHESIS.md`, `phase4/NOVELTY_DB.md`, `phase5/NOVELTY_DB.md`
(merged wave-1: f2a/f5a/f6a/f7a/f8a/f11a/f12a/s3). `phase5/NOVELTY_DB.md` contains **no
memory-division entries yet** — this lane is unclaimed. Novelty entries below are
**STAGED here, not merged** into any DB. No git; output file only.

## 0. Deconfliction — already catalogued (NOT re-logged)

Checked against Phase 4's DB (D1/D2/D3/D7/D8) and wave-1 Phase 5 entries:

- **Speculative VA→PA translation** (Revelator, arXiv:2508.02007, D2) — the *predict*
  endpoint. Not re-logged; §N1's lane is the middle ground (make the walk itself cheap).
- **Direct segments / base-bounds** (ISCA'13, D2) — the *eliminate* endpoint. Not re-logged.
- **Huge pages** as a one-word catalogue item (D2 "memory" list) — §N5 shows the
  catalogue never priced the *allocator→TLB-reach* pipeline, only the page size.
- **IMPICA, runahead, Bingo/Pythia/MLOP prefetching, 3D-stacked cache, compression**
  (D2) — data-side, not translation-side. Boundary noted where prefetching overlaps
  (§N3).
- **Allocator-metadata dTLB pollution** (F2-05.2, wave-1) — allocator's metadata
  competing for TLB capacity. Distinct from §N5, which is about *growing TLB reach*
  through allocation policy. Complementary, flagged once for the merger.
- **macOS QoS confound** (D8/F2-05.5) — measurement hygiene only; §N4 adds a new
  *paging-config* confound in the same family.
- Negative entries respected: CXL-scratchpad, HLE/RTM, Optane tiering — not re-litigated.

Method: 10 web searches, citations chased both directions on live threads; 1 thread
dropped as unverifiable (§8). Everything below survives the dedup check.

---

## 1. The lane in one paragraph

Phase 4's translation story has two endpoints: **predict the translation**
(Revelator, +15.3% [MEASURED]) or **abolish it** (direct segments, 99% of
overhead [ACADEMIC]). The entire middle of the space — the walk hardware, the
walk caches, the page-table data structure, the ISA paging mode itself, the
allocator that decides TLB reach, and the L1 cache design the translation
constraint silently caps — is absent from the catalogue. None of it was priced,
and at least one item is **shipping production silicon/software in 2024-25**
(mTHP + ARM64 contpte folding). This report stages six entries; the
single-core constraint does more work in this lane than any other: several
famous techniques in it (dedicated MMU cores, virtualized EPT acceleration)
are non-compliant and were filtered out on sight.

---

## 2. Discoveries

### N1 — Page-walk co-design: Speedy ("Every Walk's a Hit") — T2 [ACADEMIC]

**Discovery.** Park et al., *"Every Walk's a Hit: Making Page Walks
Single-Access Cache Hits,"* ASPLOS 2022 (UT Austin; Park, Wang, Ayers et al.,
diva-portal postprint; author slides ASPLOS22-FlattenPrioritize). Two combined
mechanisms: (a) **flatten** the page table into a structure where every walk
component lives in one access to the data cache (reusing the existing D-cache
instead of dedicated walk caches); (b) **prioritize** which translations get
cached so that TLB-miss-destined addresses dominate the walk-cache contents.

- **Mechanism.** The page walk is a serial pointer-chase of 2-4 memory
  accesses (4-level x86) — a serial-chain lever exactly of the class Phase 4
  counts (translate/pick/shred; this would be a fourth). Speedy converts the
  walk from a multi-access dependent chain into a single cache access.
- **The honest headline number (important):** flattening *alone* is only
  **+2.3%**, because modern page-walk caches (PWCs) already reduce the average
  walk to **~1.5 accesses** — the field's own baseline is closer to fixed than
  the paper's framing suggests. The gain comes from co-design: **+9.2% native,
  +14.0% virtualized** with prioritized caching on top of flattening
  [ACADEMIC, simulation].
- **Why missed.** The DB logged predict (Revelator) and eliminate (direct
  segments) but never surveyed the walk-optimization literature at all;
  "page walk" appears nowhere in Phase 2-4 reports. Speedy is also frequently
  miscited as an OS paper (it is an MMU/hardware co-design), which hides it
  from software-lane surveys.
- **Strongest evidence.** ASPLOS'22 paper + author slides with the PWC-baseline
  sensitivity analysis (the +2.3% vs +9.2% decomposition is itself the best
  evidence — it prices the incumbent, which the campaign's compositional
  arithmetic needs). Simulation-only; no silicon. [ACADEMIC]
- **Single-core compliance.** Fully compliant — MMU-internal reorganization,
  no second core, no new parallelism assumption.
- **Interaction with the campaign's laws.** Speedy attacks the *walk*
  bottleneck; batch decoupling (14.8× @ DRAM) attacks the *load* bottleneck.
  On a single core both compete for the same memory-level parallelism →
  the saturation law (D7) predicts max()-not-product, must be re-measured
  after composition (see §N3, same caveat).
- **Cheap falsifier (~1 day).** On an x86 Linux box with perf: `perf stat -e
  dtlb_load_misses.miss_causes_a_walk,dtlb_load_misses.walk_completed`
  (or `dtlb_load_misses.walk_active_cycles`) on the E2f probe at 4K pages vs
  THP; compute walk cycles as a fraction of the measured per-hop latency
  (110 ns/hop DRAM regime, D7). If walk-active cycles < 3% of the kernel's
  stall time, the whole walk-optimization lane is dead for T1/T2 workloads
  and this entry drops to T3/virtualization-only. The D7 pool benchmarks are
  the harness.
- **T-lane.** T2 (translation-heavy large-footprint segments of the suite);
  T1 if the workload's working set overflows dTLB (hash join at 2 GB pool
  does); T3 no (hardware).

### N2 — MMU caches / translation caches: skip-don't-walk — T2 [ACADEMIC]

**Discovery.** Bhattacharjee et al., *"Large-Reach Memory Management Unit
Caches,"* MICRO 2013 (Rutgers; dl.acm.org/10.1145/2540708.2540741) — the
design-space paper for walk-side caches beyond the standard PWC: **translation
caches** storing *partial* translations (final translation + partial walk
paths) so the walker skips one or more levels without a full PWC entry.
Earlier lineage: Fang et al., *"Translation Caching: Skip, Don't Walk (the
Page Table),"* ACM SIGARCH CAN 38(3), 2010 (published alongside ISCA'10).
Later shipping-adjacent forms: AMD/Ryzen and Intel commodity cores ship
multi-level walk caches (PWC4/PWC3) + second-level TLBs — the *concept* is in
silicon, the *design space* (partial-translation caching vs fixed PWC) is not.

- **Mechanism.** A TLB miss costs 4 memory accesses only if every level
  misses. Caching level-skipping entries (e.g., "PMD entry X's PTE region
  resolves to leaf table Y") turns a walk into 1-2 accesses. This is the
  *production* mechanism the +2.3%-vs-PWC baseline in §N1 is measured against —
  i.e., the incumbent lever the campaign has never heard of.
- **Why missed.** Same as N1, with one addition: MMU caches are invisible in
  performance work because they are hit-rate-tuned by the vendor, undocumented
  in PMU counters on many cores (x86 exposes walk events, not per-PWC hit
  rates), and ARM remains opaque. Nobody prices what they cannot count.
- **Strongest evidence.** MICRO'13 in-paper simulations across big-data
  workloads (translation caches beat PWCs on 2M-heavy and mixed regimes);
  CAN'10 for the original skip idea. [ACADEMIC, simulation]
- **Single-core compliance.** Fully compliant (walk-side caching).
- **Cheap falsifier.** Same harness as N1, plus one extra condition:
  compare 4K vs 2M vs 1G mappings — walk-cycle fraction should fall steeply
  with page size if PWCs/TLB2 are doing the work; if walk-active cycles are
  already <3% at 4K, dead. ~1 day combined with N1.
- **T-lane.** T2/T1 same as N1. T3 no.

### N3 — TLB prefetching: a 23-year-old class, a 2021-25 state of the art, never priced — T2 [ACADEMIC]

**Discovery.** The campaign catalogues data prefetching in detail (Bingo,
Pythia, MLOP, Sandbox — D2) but never once the *translation stream* as a
prefetch target. The class exists, is old, and is currently active:

- **Kandiraju & Sivasubramaniam,** *"Going the Distance for TLB Prefetching:
  An Application-Driven Study,"* ISCA 2002 (Penn State; cse.psu.edu PDF):
  distance/Markov/recency TLB prefetching across SPEC CPU2000 — distance
  prefetching wins; establishes TLB streams are as predictable as data
  streams. [ACADEMIC, simulation]
- **Vavouliotis, Alvarez, Grot, Jiménez, Casas,** *"Exploiting Page Table
  Locality for Agile TLB Prefetching,"* ISCA 2021 (TAMU/ETH/BSC; isca21_dist
  PDF): consecutive PTEs of a page table are naturally contiguous — walk the
  page table *as the prefetch index*; composite with sequential coverage.
  Follow-ups: **Morrigan** (composite instruction-TLB prefetcher, MICRO 2021,
  HiPEAC best-paper award), *"To Cross, or Not to Cross Pages for
  Prefetching?"* (HPCA 2025) — the line is alive in 2025. [ACADEMIC]
- **Trail** (temporal TLB prefetching via page-table-embedded deltas, ISCA
  2020; arXiv:2610.08483 continuation): stores translation-delta history
  *inside dead page-table space* — zero dedicated storage. [ACADEMIC]

- **Mechanism.** TLB misses trigger the serial walk chain (§N1). Prefetching
  translations overlaps that chain with useful work, i.e., it is the
  *translation-side counterpart of the campaign's strongest measured lever*
  (batch decoupling = software shadow of MLP-hiding).
- **Why missed.** Two independent reasons: (1) the prefetching survey in the
  compendium covers data/TLB? — no, it covers data prefetchers only; "TLB"
  in the DB always means dTLB *capacity* management, never its fill policy;
  (2) most TLB-prefetch papers since 2010 are multi-core-flavored (L2 TLB
  sharing), so the single-core constraint filtered the lane out by keyword.
  Kandiraju-Sivasubramaniam and Vavouliotis's ISCA'21 core results are
  single-core-valid.
- **Strongest evidence.** ISCA'02 (the class exists, application-driven),
  ISCA'21 (page-table locality = cheap indexing; the paper's key claim —
  translations are *more* predictable than data because page tables are
  contiguous — is exactly the contiguity argument §N5 ships in 2024).
  All simulation. [ACADEMIC]
- **Single-core compliance.** Compliant in its single-core configurations
  (prefetch into the local TLB on miss/fault paths). **Interaction warning:**
  batch decoupling (D7) and TLB prefetch both spend memory-level parallelism;
  saturation law ⇒ expect batch×TLB-prefetch ≤ 1.0× on the same kernel;
  TLB prefetch only wins where the walk, not the load, dominates (large
  working sets, 4K pages). This is a *conditional* entry, priced 1.0× until
  the N1 falsifier isolates walk-stall fraction.
- **Cheap falsifier (~half day, same rig).** From N1's perf counters: if
  walk-active cycles ≥ 10% of stalls on the 4K-page E2f variant, a software
  analog exists **today** — `madvise(MADV_WILLNEED)` on translation-heavy
  regions warms *both* pages and (via faults) TLB entries; A/B it. If walk
  fraction <3%, drop the entry. Hardware claims otherwise wait for a
  simulator the campaign doesn't have — mark hardware variant as
  unfalsifiable-in-house and keep at 1.0×.
- **T-lane.** T1 (large-footprint traversals with 4K pages); T2 conditional;
  T3 no (hardware). Software shadow (madvise/fault-batching): T3-adjacent —
  a legacy binary under a THP-enabled kernel gets translation prefetching
  for free (see §N5).

### N4 — The LA57 era: a default-on walk-depth increase nobody priced — T2/T3 [MEASURED, shipping]

**Discovery.** Intel 5-level paging (LA57, Ice Lake+; AMD Genoa+) extends
VA space 48→57 bits by adding a fifth walk level (PML5), worst-case walk
4→5 memory accesses. **Shipping distributions enable LA57 by default on
capable CPUs regardless of memory size** — Wikipedia/vendor docs; Linux
needs `no5lvl` to opt out. Measured/field data: JabPerf's latency-sensitive
trading-workload analysis finds the TLB-miss rate often "infinitesimal" for
their class of workloads but documents the P4D-level locking/shootdown-path
latency shift and recommends disabling when RAM < 64 TB; kernel-side
walks gain one dependent access each; huge-page users are unaffected only
if mappings reach the higher levels.

- **Mechanism.** Every TLB miss on a 4K-page access pays one extra
  dependent memory access — the same serial-chain mechanism as §N1, but
  *default-on in the deployment environment*. For the campaign's 2 GB/4 GB
  DRAM-regime pool benchmarks (D7: 110 ns/hop) on an LA57 machine, a
  fraction of hops silently pay +1 walk access. This is a **confound entry**
  in the D8 family: any cross-machine comparison (e.g., an Ice Lake host vs
  the M-series rig) carries a paging-mode delta.
- **Why missed.** The campaign's silicon is Apple M-series (16K pages, 2-level
  walk — LA57 never applies), so the confound was invisible in-house; and
  "5-level paging" reads as a capacity feature, not a latency feature, so it
  never entered a *performance* survey.
- **Strongest evidence.** Intel SDM / vendor enablement docs [MEASURED,
  shipping]; JabPerf field analysis [MEASURED, blog-grade, directionally
  solid]; kernel `no5lvl` documentation. Precise per-workload × on x86 is
  **not** in public literature — that gap is the point.
- **Single-core compliance.** Compliant — it is a configuration/measurement
  hygiene lever (choosing 4-level), not a parallelism claim.
- **Cheap falsifier (~half day).** Any Ice Lake+/Genoa+ Linux box: boot
  `no5lvl` vs default, run the E2f probe 4K-page variant under EV-1 paired
  A/B with sink verification. If delta < 1% on latency-bound kernels, log as
  workload-bounded; if ≥3%, it is a free T3 deployment lever (boot flag —
  **works on unmodified legacy binaries**, kernel-side).
- **T-lane.** T2 (measurement discipline, extends D8); T3 (a free boot-flag
  lever for legacy binaries on x86 hosts).

### N5 — Contiguity-aware allocation feeding the TLB: mTHP + contpte folding is SHIPPED, and it is the lane's T3 lever — T2/T3 [MEASURED, shipping]

**Discovery.** Linux 6.8 (Jan 2024) shipped **multi-size THP (mTHP)**:
anonymous memory allocated in physically-contiguous intermediate folios
(16K-1M). On **ARM64**, the kernel's `contpte` layer (6.9+) folds **16
contiguous PTEs into ONE TLB entry** via the architecture contiguous bit
(`contpte_try_fold/unfold`); AMD has PTE-coalescing equivalents; **Intel
does not below 2M** (kernel docs + LPC 2024 mTHP benchmark deck). This is
the mechanism class the campaign's one-line "huge pages" catalogue entry
never opened: **the allocator is the producer of TLB reach** — contiguity
policy, not page size, determines reach, and it is now a sysfs knob.

Adjacent measured point: **Perforated Page** (Park, Cha, Huh et al.,
ISCA 2020, KAIST): "punching" 4K holes in a 2M mapping keeps large-page
TLB behavior under fragmentation — **2.0-11.5% over fragmented-memory
systems, 93.2-99.9% of ideal non-fragmented** [ACADEMIC, simulation] —
i.e., the fragmentation tax on huge pages (the reason the campaign
discounts them) is fixable, in both directions.

- **Mechanism.** TLB reach = entries × page size, but under PTE-folding:
  reach = entries × (page size × contiguity factor). A 64K folio = 16×
  reach at same TLB occupancy, no 2M fragmentation cliff, and — critically
  on ARM64 — **no fault-on-first-touch latency spike of 2M huge pages**.
  The allocator decision (contiguous vs scattered) is upstream of every
  D7 measurement: the pool experiments' "random-mapping" layouts are the
  *worst case* of this axis.
- **Why missed.** (1) The DB's "huge pages" entry predates mTHP by 20+
  years of catalogue age and was priced as "2M or nothing"; (2) the
  allocator lane (F2a wave-1, Exgen-Malloc) priced *latency and layout for
  SIMD*, not *TLB reach* — the two allocator papers are complementary and
  neither connects to the other's axis; (3) it is a Linux/kernel-memory
  feature, invisible to arch surveys.
- **Strongest evidence.** Kernel documentation (transhuge, mTHP per-size
  sysfs) [MEASURED, shipping]; LPC 2024 mTHP-on-ARM64 benchmark deck
  [MEASURED, vendor-adjacent]; contpte folding measured in 6.9+ [MEASURED,
  shipping]; Perforated Page ISCA'20 [ACADEMIC]. Boundary honesty: mTHP's
  headline wins are kernel-overhead and TLB-pressure reductions on
  server workloads; the single-thread compute-kernel number must be
  measured by us (that is the falsifier).
- **Single-core compliance.** Fully compliant — kernel policy on the one
  core's TLB; no parallelism. This is the rare memory lever that is both
  T2-measurable and **T3-transparent** (no binary changes).
- **Interaction with the campaign's laws.** Two: (a) with §N6 — larger
  effective page offsets relax the VIPT L1 constraint (below); (b) with
  D7 — the pool benchmarks' ρ-cycle trap fix (single-cycle permutations)
  and this lever both change the *same* per-hop TLB behavior, so prior
  pool measurements may shift under mTHP-class layouts — re-measure per
  the composition laws.
- **Cheap falsifier (~half day).** Linux ARM64 box (or the x86 fallback:
  THP 2M vs 4K): run the hash-join / pointer-chase E2f probes under
  {THP=never, THP=2M madvise, mTHP 64K} × {4K, 2M} with EV-1 paired A/B,
  sinks verified. Kill criterion: ≤1% on the suite's kernels at 64K on
  ARM64 — then the lane collapses to "THP=2M, known."
- **T-lane.** T2 (suite kernels with >dTLB working sets); **T3** (kernel-
  side, unmodified binaries: sysfs/boot flag = the cheapest T3 memory
  lever the campaign has ever found — cheaper than PreFix's recompilation-
  free post-link pass and orthogonal to it); T1 for allocation-heavy
  specific workloads.

### N6 — The VIPT L1 design space, revisited: the page-size tie-in — T2 [ACADEMIC]

**Discovery.** The VIPT constraint — L1D way-size ≤ page size, else
synonyms alias — caps single-core L1D at ~32-48 KB on 4K-page ISAs and is
why L1s stopped growing in 1995. The campaign's cache levers (prefetching,
replacement, bypass, dead-block) all *assume* the L1 shape; nobody priced
the constraint itself. The literature that breaks it:

- **SIPT — Speculatively Indexed, Physically Tagged** (Zheng, ... Erez,
  HPCA 2018, UT Austin; utexas.edu PDF): index with bits *above* the page
  offset, verify late with the physical tag; recovers large-L1 VIPT
  benefits without synonym traps. [ACADEMIC, simulation]
- **Virtual L1 with Dynamic Synonym Remapping** (*"Revisiting Virtual L1
  Caches: A Practical Design Using Dynamic Synonym Remapping,"* HPCA 2016,
  Wisconsin; TR1826): full virtual L1 with software-hardware co-managed
  synonym resolution. [ACADEMIC, simulation]
- **The tie-in that earns the entry:** under §N5's contpte/mTHP world,
  *software* raises the effective page granularity to 64K-2M — which
  restores the VIPT constraint's freedom (64K pages ⇒ 512KB 8-way VIPT
  L1 with zero synonym risk). Software allocator policy and L1 geometry
  are the same design variable on different timescales. [SPECULATIVE as
  a composition; each component ACADEMIC]

- **Mechanism.** L1 latency/size is the strongest fixed term in the
  serial-chain model for cache-resident kernels (the campaign's T1
  enumeration segments run out of L1 at ~10⁵ working-set elements); the
  VIPT cap is a *paging-API* artifact, removable three ways (bigger
  pages, speculative index, synonym remap).
- **Why missed.** VIPT-vs-PIPT is a 1990s debate, settled-in-practice by
  stagnation; hardware surveys catalogue L1 as fixed. The campaign
  prices L2/LLC levers extensively but the L1 geometry question appears
  in no division report.
- **Strongest evidence.** HPCA'16/HPCA'18 papers with cycle-level
  simulation on SPEC; no silicon, ever — flag honestly as
  never-manufactured. [ACADEMIC, simulation]
- **Single-core compliance.** Fully compliant — private L1 effects only.
- **Cheap falsifier (~2 hours, honest).** This is a hardware proposal;
  the campaign cannot falsify it directly. The *cheapest kill test* is
  scope: measure what fraction of suite-kernel time is L1-miss-sensitive
  (kperf L1D-miss counters, D8 harness). If kernels are latency-bound
  on L2/DRAM (D7's findings say they are, at pool scale), the entry's
  ceiling is small and it prices at ~1.0× — log as dormant until an
  L1-resident T1 workload shows L1-capacity stalls >10%.
- **T-lane.** T2 dormant / T1 conditional. No T3.

---

## 3. Staged NOVELTY_DB entries (STAGED — do not merge from this file alone)

| # | Entry | Tier | Label | One-line |
|---|---|---|---|---|
| N1 | Page-walk co-design: Speedy flatten+prioritize (ASPLOS'22) | T2 | ACADEMIC (sim) | walks → single cache access; flattening alone only +2.3% vs PWC baseline (incumbent priced!), +9.2%/+14.0% with prioritized caching; falsify via walk-active-cycle counters ~1 day |
| N2 | MMU translation caches — skip-don't-walk (MICRO'13; CAN'10) | T2 | ACADEMIC (sim) | partial-translation caching beats PWCs; the shipping incumbent never named in the DB; falsifier shared with N1 |
| N3 | TLB prefetching class (ISCA'02 → ISCA'21/MICRO'21/ISCA'20) | T1/T2 | ACADEMIC (sim) | translation streams are prefetchable; page-table locality as free index; saturation-law conditional vs batch; software shadow = madvise/fault-batching |
| N4 | LA57 default-on walk-depth increase (Ice Lake+/Genoa+) | T2/T3 | MEASURED (shipping) | default deployments pay +1 walk access; `no5lvl` boot flag = free T3 lever + D8-family confound; falsifier half-day |
| N5 | Contiguity-aware allocation → TLB reach: mTHP + ARM64 contpte folding (Linux 6.8/6.9, SHIPPED) | T2/**T3** | MEASURED (shipping) | 16 PTEs fold into 1 TLB entry; allocator policy = TLB-reach policy; Perforated Pages (ISCA'20) fixes the 2M fragmentation tax 2.0-11.5%; falsifier half-day |
| N6 | VIPT L1 constraint removal: SIPT (HPCA'18), Virtual-L1 DSR (HPCA'16) + mTHP page-size tie-in | T2 dormant | ACADEMIC (sim) + SPECULATIVE (composition) | L1 geometry is a paging-API artifact; prices ~1.0× unless L1-stall census says otherwise |

De-rating/boundary notes for the merger:
- N3 × batch decoupling (D7): same MLP budget ⇒ max() rule, re-measure.
- N1/N2's real contribution is the **PWC-baseline pricing** (+2.3% vs +9.2%):
  quote both numbers or the entry overstates.
- N5 supersedes nothing in D2 ("huge pages" stays, gains a mechanism column).
- N4 extends D8's confound list with a *paging-config* axis.

## 4. Dropped / unverifiable threads (integrity log)

- **Dedicated MMU "support core" class** (SpeedMalloc-adjacent MMU offload,
  and X-mmu/IDP-style smart-DMA translation): violates single-core; dropped
  on sight, not staged. The *diagnosis* portions survive only inside N2.
- **"Trail" precise venue/year**: ISCA 2020 attribution rests on the search
  synthesis + a 2025/26 arXiv continuation (arXiv:2610.08483); I could not
  independently confirm the ISCA'20 venue from a second source in this
  sweep — keep the entry but tag the venue as [PARTIALLY VERIFIED].
- **Nested Elastic Cuckoo Page Tables** (ASPLOS'22): virtualization-only
  win; the campaign has no virtualization lane. Recorded under §N7-equivalent
  boundary (see below) — folded into the ECPT line, not staged separately.
- **Elastic Cuckoo Page Tables (ASPLOS'20, +41% walk speedup, 3-18% app) /
  Phantom (OSDI'21) / Attache (MICRO'19)** — page-table *structure* redesigns
  for parallel walks. **Not staged as an independent entry**: they require
  page-table format changes (OS/VM rewrites = recompilation-class T3 cost,
  worse than mTHP) and their win overlaps N1's mechanism class (serial-walk
  → parallel/flat). Staged instead as a *boundary note under N1*: if the
  merger wants a page-table-structure family entry, ECPT is the anchor
  (Skarlatos, Kokolis, Xu, Torrellas, ASPLOS 2020, UIUC, iacoma.cs.uiuc.edu
  PDF) with Phantom/Attache as siblings. Logged here so the search wasn't
  wasted; flagged for the red team against double-counting with N1.
- **"Cache-only page tables"/inverted-PTW GPU papers**: out-of-scope
  platform (GPU translation), same reason as MTA/XMT filtering.
- **JabPerf's P4D-spinlock mechanism detail**: single-source blog claim;
  kept only as corroboration in N4, not as a mechanism.

## 5. Search log (10 queries)

1. Speedy page walk co-design ASPLOS'22 → "Every Walk's a Hit" (N1)
2. MMU cache / translation caching Bhattacharjee → MICRO'13 + CAN'10 (N2)
3. LA57 performance cost → Intel 5-level paging docs, JabPerf (N4)
4. TLB prefetching Kandiraju → ISCA'02 PDF (N3)
5. mTHP / Colloid contiguity → Linux 6.8 mTHP, contpte, LPC'24 deck (N5)
6. VIPT design space → SIPT HPCA'18, DSR HPCA'16 (N6)
7. translation prefetching DSPatch/Trail → Trail, spatial/temporal/hybrid taxonomy (N3)
8. elastic cuckoo / Attache / Phantom → ECPT ASPLOS'20 + nested ASPLOS'22 (dropped→N1 boundary note)
9. "Every Walk's a Hit" mechanism/results → +2.3% vs +9.2%/+14.0% decomposition (N1)
10. jabperf measured + Perforated Pages ISCA'20 → N4 field data, N5 adjacent measured point

## 6. Interaction summary for the synthesizer

- **The lane's single number that matters:** walk-stall fraction of the
  suite's kernels, measurable in one day (N1/N2 falsifier). Everything
  staged here is conditional on it being ≥ ~5-10% in the 4K-page
  configuration. If it is, this lane contributes a compounding
  measurement-hygiene fix (N4), a free T3 lever (N5), and a priced
  hardware portfolio (N1/N2/N3). If not, the lane collapses to N5 +
  N4's confound note and everything else prices 1.0×.
- **Composition-law flags:** N3 × batch = same-bottleneck (max rule);
  N5 changes D7 pool measurements' substrate (re-measure); N6 dormant
  pending L1-stall census.
- **T3 note:** N4 (boot flag) and N5 (sysfs) are the first two
  **zero-recompilation memory levers** the campaign has found for legacy
  binaries — they compose with PreFix/DBT (different bottlenecks: TLB
  reach vs cache layout vs transitions).

## 7. Top-3 (mandated)

1. **N5 — mTHP + contpte folding [MEASURED, shipping]:** the allocator→TLB-reach
   pipeline is a 2024-shipped, sysfs-configurable, single-core-compliant lever
   that is also the cheapest T3 memory lever in the campaign's history
   (kernel-side, unmodified binaries). Half-day falsifier on any ARM64 Linux
   box; interacts with D7 (re-measure pools).
2. **N1/N2 — page-walk co-design with honest incumbent pricing
   [ACADEMIC]:** Speedy + translation caches, *with* the +2.3%-vs-PWC
   decomposition — the entry that finally prices the walk as a serial-chain
   lever; one-day falsifier decides the whole lane via walk-active-cycle
   counters.
3. **N4 — LA57 default-on confound + `no5lvl` boot flag [MEASURED,
   shipping]:** a D8-family measurement-hygiene rule (never compare across
   paging modes) *and* a free x86 T3 lever; half-day falsifier, zero code.
