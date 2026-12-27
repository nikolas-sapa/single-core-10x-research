# Division 2 — Memory-System Frontier: What Phase 1–3 Missed

Phase 4 "Breakthrough Hunt", Division 2 (memory systems beyond the catalogued list).
Input constraints: `phase3/SYNTHESIS.md` (evidence regime; serial-chain workloads are
the residual wall; ~1.3–2× composed gap left) and `phase4/NOVELTY_DB.md` (taken
techniques: runahead, Bingo/Pythia/Hermes/AMU/IMPICA/PIM, compression, huge pages,
NUCA, dead-block, RRIP/Hawkeye, 3D-stacked cache). Nothing below duplicates that list.
Every discovery carries: mechanism, why missed, strongest evidence, single-core
compliance, cheap falsification experiment, and an evidence label
([MEASURED]/[ACADEMIC]/[SIMULATED]/[THEORETICAL]/[SPECULATIVE]).

---

## D2.1 — Speculative VA→PA translation for pointer-chasing serial chains
**The strongest find of this division.**

- **Mechanism.** A load's physical address is *predicted* (not just prefetched) so the
  data access issues before the page walk completes; the walk runs concurrently as
  verification. This is the same conceptual move as the campaign's E9'/Ravenel
  (speculative dependent-load issue from predicted addresses), but applied one level
  up the stack: the prediction is *of the translation*, not of the data address, so
  it composes with address prediction rather than competing with it. Variant forms:
  hash-based VA→PA (Revelator), offset interpolation (SpOT / Alverti & Karakostas
  SRC'19), allocator-reservation interpolation (SpecTLB).
- **Why Phase 1–3 missed it.** The memory catalogue went TLB → huge pages → IMPICA,
  but "predict the translation and verify later" was never listed; SYNTHESIS §4.5/§6
  treats Ravenel as "the only remaining serial-chain hardware lever," which is
  factually incomplete — translation speculation is a second serial-chain lever with
  *measured single-core* numbers, and the E9' design should absorb it.
- **Strongest evidence.** Revelator: **+15.3% average single-core** speedup from
  hash-guided speculative translation, robust under high memory fragmentation
  (arXiv:2508.02007, 2025) [MEASURED, simulator]. SpecTLB (Pham et al., PACT 2011)
  showed reservation-allocator interpolation can serve speculative translations for
  most TLB misses without touching the page table [ACADEMIC]. SIPT (ISCA 2018)
  shows speculatively-indexed, physically-tagged L1 removes the VIPT-index constraint,
  a prerequisite for deep pipelining at high frequency [ACADEMIC]. Context: TLB miss
  cost on pointer-heavy workloads is measured at tens of % (Basu et al., ISCA'13
  direct segments; Basu PhD thesis, UW–Madison) — the same workloads E9' targets.
- **Single-core compliance.** Perfect: pure per-core latency machinery; no
  parallelism assumption; composes with (does not multiply against) prefetching
  because it removes a *serial dependency* (translation before data), which is
  exactly the wall Phase 3 leaves standing.
- **Cheap falsification.** ChampSim or gem5: pick a pointer-chasing kernel from the
  campaign suite (the 32-chain workload / hash-join probe), add a perfect-prediction
  oracle mode (translation always correct, zero walk stall). Upper bound in one day.
  If oracle-gain < ~5% on the T2 suite's W1/W2 segments, drop the thread.
- **Novelty-DB action:** add *translation speculation* as a new memory entry.

## D2.2 — Direct segments / straight-line base-bounds: kill translation by contract
- **Mechanism.** The OS designates one or two huge (TB-scale) virtual regions with a
  fixed BASE/LIMIT pair; any access in-range is translated by addition, never
  consulting the TLB or page walker. The allocator places large objects inside the
  segment; only stack/code/small objects page normally. This is the compiler-obvious
  endpoint of the assignment's "straight-line + base-bounds segments" hint, and it is
  *shipped-quality literature*, not speculation.
- **Why missed.** NOVELTY_DB lists "huge pages" (a mitigation) but not its stronger
  sibling — *not paging the region at all*. Huge pages still cost walk logic, TLB
  capacity, and page-size tuning; direct segments delete the entire mechanism for the
  bulk of memory.
- **Strongest evidence.** Basu, Hill, Swift: "Efficient Virtual Memory for Big
  Memory Servers" (ISCA 2013) — direct segments eliminate **99% of address-translation
  overhead** on big-memory workloads with ~0.34% DRAM overhead [MEASURED]; follow-up
  MICRO 2014 generalizes to multiple segments; Basu's PhD thesis quantifies TLB miss
  cost up to tens of % on graph/pointer workloads [MEASURED].
- **Single-core compliance.** Pure win: it shrinks the average memory-op critical
  path for one thread; no concurrency needed. It also *unlocks* CHERI-style
  capability-only addressing (D2.3) and simplifies SIPT-class designs.
- **Cheap falsification.** Linux `mmap` one large segment + huge pages, run the
  campaign's graph/hash workloads with `perf stat` TLB-miss counters vs 4K baseline;
  verify the fraction of stalls attributable to translation matches Basu's range
  (if <2% of cycle time on the suite, the class is dead here). Hours.
- **Novelty-DB action:** add *direct segments*.

## D2.3 — Capability-only / virtual-memory-free addressing (CHERI purecap as evidence, not as product)
- **Mechanism.** Replace page-table translation with tagged capabilities
  (base+bounds+permissions) carried in registers: every load's address check is a
  bounds compare, no TLB, no walk, single address space; language safety (Rust-style
  bounds discipline or compartmentalization) makes fine-grained enforcement
  redundant *in the common case*, letting the machine run with TLB-free
  straight-line addressing plus optional capability checks only at object boundaries.
- **Why missed.** The catalogue treats CHERI only as a security tax (correctly, for
  purecap ABI on legacy code); it never evaluates the *inverse* proposition: if the
  ISA's default memory primitive is a base-bounds capability, the address-translation
  subsystem disappears entirely, which is the D2.2 benefit applied to *all* memory,
  including dynamically-allocated pointer-chasing structures that direct segments
  cannot cover.
- **Strongest evidence.** Morello IISWC'25 characterization ("Sweet or Sour CHERI"):
  purecap overhead is workload-dependent, near-zero to negative for some workloads
  (LLaMA.cpp inference +1.3%, matmul +1.29% — i.e., *slightly faster*), ~<10% for
  allocators, up to 1.65× for pointer-dense legacy C, 2× for bytecode interpreters
  [MEASURED]. The key asymmetric datapoint: for *well-structured* numeric/pointer
  code the tax is ≈0 while the architectural benefit (no TLB path, bounds known to
  the core) remains available. Design-space support: Watson et al., CHERI
  (ASPLOS'14 / UCAM-CL-TR-876); single-address-space lineage Opal (Chase et al.,
  SOSP'92) and Mungi showed the protection model works without per-object
  translation [ACADEMIC]. ("CHERIcluster" as named in the assignment brief does not
  exist in literature — closest verifiable anchor is CHERI's compartmentalization
  without multiple address spaces.)
- **Single-core compliance.** Strong: bounds checks sit in the load-use path but are
  comparably cheap to a physical-tag compare; removing the TLB *removes* latency
  rather than adding it for miss-free operation. The honest cost is ISA/codegen
  porting and the purecap ABI tax on legacy code — which Phase 3's T3 lane already
  excludes.
- **Cheap falsification.** On AnyEMU/Morello FVP or a gem5 CHERI model: run the
  hash-join probe with (a) purecap, (b) hybrid, (c) hybrid + disabled TLB
  (perfect-translation oracle). If (c)−(a) shows purecap fails to recover most of the
  translation-stall savings the oracle reveals, the "capability = free translation
  elimination" thesis dies. ~1 week on public tooling.
- **Novelty-DB action:** add *capability-only addressing / VM-free designs*.

## D2.4 — Memory-side L4 caches (the AMD/Intel line the catalogue skipped)
- **Mechanism.** A large victim cache placed on the *memory* side of the
  interconnect (DRAM-side L4), not on the core side: capacity misses that would go to
  DRAM land in a ~128–256 MB 16-way structure with modest hit latency, transparently,
  without consuming core-side L1/L2/L3 occupancy or MSHRs, and it serves *all* request
  classes (including prefetch traffic) without core-side control.
- **Why missed.** NOVELTY_DB has 3D-stacked cache/X3D and NUCA (both *core-side*
  placements); memory-side placement (Intel eDRAM L4 in Gemini Lake/Meteor Lake;
  AMD CDNA4's 256 MB memory-side cache) is absent, and its single-core implication —
  "capacity-miss latency is amortized without stealing L3 capacity from the hot set"
  — was never priced in the hardware portfolio of §3 (≈3.2–5.0×).
- **Strongest evidence.** AMD CDNA4 whitepaper: 256 MB, 16-way memory-side cache
  fanning to 8 HBM stacks, shipped product [MEASURED, product data]. Intel eDRAM L4
  on Broadwell-C/Gemini Lake (shipped, ~128 MB, victim of L3) [MEASURED, product].
  Academic grounding: Loh & Hill (ISCA'11) efficient DRAM caches + Jang et al.
  "Gemini" (HPCA'19) hybrid mappings cut DRAM-cache hit latency materially
  [SIMULATED]. Caveat honestly carried: when L3 hit rate is already high, an L4
  lookup can *add* average latency — placement must be victim/bypass-aware.
- **Single-core compliance.** Good but not free: it is transparent, no core change,
  and it de-risks the "big L3 vs DRAM cliff" on single-thread working sets of
  32–256 MB — exactly the regime the campaign's W2 kernels live in (E2d tables
  4–16 MB, hash joins spilling past L3). Interaction caveat: prefetch × memory-side
  cache must be measured jointly (Phase 3 already learned prefetch×batch composes
  weakly; same discipline applies).
- **Cheap falsification.** ChampSim: add a 256 MB L4 between L3 and DRAM on the
  campaign's hash-join + graph kernels; measure end-to-end with and without L3-size
  reduction. If end-to-end gain <3% at realistic (not oracle) hit latencies, the
  class doesn't pay for itself in the portfolio.
- **Novelty-DB action:** add *memory-side L4*.

## D2.5 — In-DRAM bulk copy/zero (RowClone / Ambit / CROW) as the memcpy-class and init accelerator
- **Mechanism.** Copy a whole DRAM row (or row-pair with Ambit's bitwise ops) inside
  the DRAM chip by back-to-back ACTIVATION of two rows: no data crosses the channel.
  Copy 4 KB in one operation; also bulk zeroing, and CROW adds copy-on-write rows
  doubling as an in-DRAM micro-cache for frequently-activated rows.
- **Why missed.** PIM entries in the catalogue (UPMEM/HBM-PIM, MIMDRAM, ISCAS) are
  *compute* PIM; the bulk *data-movement* primitive (RowClone MICRO'13, Ambit
  ISCA'17, CROW ISCA'19) and its OS/compiler consumers (fork, page zeroing,
  snapshotting, dedup) are not listed.
- **Strongest evidence.** RowClone (Seshadri et al., MICRO 2013): 4 KB copy latency
  **up to 11.6× lower**, energy up to 74.4× lower; bulk zeroing up to 6.0× latency
  / 41.5× energy [MEASURED, DRAM-simulation + prototype-consistent]; CROW (Hassan
  et al., ISCA 2019): 38% lower activation latency for frequently-activated rows,
  +20.0% system performance, −22.3% DRAM energy on memory-intensive workloads
  [SIMULATED]. Memory-controller-only variant: "DRINC"/in-controller RowClone needs
  *no DRAM changes* (arXiv:1805.03502 analysis) — deployable today [ACADEMIC].
- **Single-core compliance.** Strong for the memcpy/zero/init phase of the campaign's
  workload classes: graph *construction* and hash-table *init* are memset/memcpy
  dominated; a 4–11× cheaper init shrinks the phase Phase 3 measured as batch
  recovery cost. Caveat: it accelerates the *non-recurring* phases; it does not
  touch the steady-state W2 probe loop, so portfolio credit must be phase-weighted,
  not multiplied.
- **Cheap falsification.** Instrument the campaign's graph-init and hash-join build
  phases: what fraction of cycle time is memset/memcpy-class? (glibc interposable
  counters, one afternoon). If <5% of T2-suite time is bulk-copy-class, the ceiling
  on this lever is ~1.05× and it dies as a pillar (stays a footnote for fork/VM
  cloning).
- **Novelty-DB action:** add *in-DRAM bulk data movement (RowClone/Ambit/CROW)*.

## D2.6 — MLP-aware OS page placement (physical mapping as a free bandwidth lever)
- **Mechanism.** The OS's page-frame choice is a *latency/bandwidth* decision:
  spreading a page's frames across banks/channels raises bank-level parallelism for
  that page; clustering them raises row-buffer hits. An MLP-aware allocator chooses
  per-page based on the page's MLP class (how many outstanding misses the program
  will have on it), not just first-touch/interleave policy.
- **Why missed.** The catalogue's memory entries are all *hardware* mechanisms; the
  OS-side physical-placement lever (which costs zero hardware) is absent, and it is
  exactly the "free multiplier" hunt Phase 4 wants.
- **Strongest evidence.** Phadke & Narayanasamy, "MLP Aware Heterogeneous Memory
  System" (DATE 2011): page-allocation by MLP class measurably improves performance
  [ACADEMIC/SIMULATED]; "Improving DRAM Bandwidth Utilization with MLP-Aware OS
  Paging" quantifies bank-conflict/row-buffer-hit sensitivity to physical placement
  [SIMULATED]; "Memory Fit" (arXiv:2611.07506, 2026) adds architectural support +
  an MLP class for pages, integrates with Colloid/ALTO MLP ranking [SIMULATED, recent].
- **Single-core compliance.** Excellent: single-thread MLP classes are the easiest
  to profile; no core redesign; composes with the hardware portfolio. Honest scale:
  expect single-digit % — it is a compositional topping, not a pillar.
- **Cheap falsification.** Linux: `numactl --interleave` vs huge-page-clustered
  placement on the hash-join probe, measuring MLP (`perf` outstanding-requests proxy
  via offcore counters). If placement choice moves <2%, kill. Hours.
- **Novelty-DB action:** add *MLP-aware page placement*.

## D2.7 — Anti-cache / oscillation-killing: detect-and-bypass streaming intervals
- **Mechanism.** When a workload interval thrashes (miss-rate oscillation signature:
  every insertion evicts a to-be-reused line), the correct response is not a better
  replacement policy but *no allocation at all* — bypass L2/L3 for the offending
  stream, letting it stream past while protecting the hot set. Detection is a cheap
  counter signature (high miss + low re-reference within N insertions).
- **Why missed.** Catalogue has RRIP/Hawkeye/dead-block (replacement/policy), but
  oscillation *detection + interval bypass* is a distinct mechanism class — and
  non-temporal-store hints (the software half of it) are compiler-lane material that
  never got credit as a memory-side lever.
- **Strongest evidence.** SACAT (IEEE TPDS 2017): dynamic streaming detection +
  fine-grained bypass improves GPGPU caches [SIMULATED]; DCO (arXiv:2512.07312,
  2025): predictive bypass + anti-thrashing policies yield large gains on LLM
  operators [SIMULATED]; industrial patents on adaptive miss-bypass (e.g.,
  CN111382089B) confirm production interest [THEORETICAL/product-adjacent].
  Single-core-specific measured data is thin — this is the weakest-evidence find,
  flagged honestly.
- **Single-core compliance.** Direct: a single thread thrashing its own L3 is the
  canonical case (Phase 3's 16 MB tables fit exactly this signature). The software
  twin (`_mm_stream`-class hints + huge-page streaming regions) is available today
  with zero hardware.
- **Cheap falsification.** Run the hash-join probe with and without streaming-store
  intrinsics for the probe-array fill and with cache-bypass (`#pragma`/MTX
  non-temporal loads) on the streaming side; measured on real silicon in an
  afternoon. If <2% delta, the mechanism doesn't matter at these working-set sizes.
- **Novelty-DB action:** add *oscillation-detecting interval bypass (anti-cache)*.

## D2.8 — RPC-as-memory: coherent fine-grained PIO queues as the on-die RDMA semantic
- **Mechanism.** Implement producer/consumer handoffs (core↔core, core↔accelerator on
  the same die) as cache-line-granular memory writes to coherent hardware queues
  (programmed I/O), rather than DMA or doorbell+polling frameworks; the "RPC" becomes
  stores + a memory-ordering fence, with the coherence protocol providing delivery.
- **Why missed.** The catalogue has no communication-semantics entry at all; for a
  single-core story this matters because *offloading staged pipelines* (the futures
  concept is catalogued, but its transport isn't) needs a near-zero-cost handoff
  primitive; DMA-class latency would kill it, coherent PIO-class latency (~tens of
  ns) does not.
- **Strongest evidence.** "Rethinking Programmed I/O for Fast Devices, Cheap Cores,
  and Coherent Interconnects" (arXiv:2409.08141, 2024): for small frequent
  transactions, coherent memory-mapped queues beat DMA on end-to-end latency;
  quantifies end-system latency as the dominant cost [MEASURED, FPGA/prototype
  + analytical]. FaSST (OSDI'16) established the RPC-as-memory-ops framing at
  network scale [ACADEMIC] — the on-die inversion (same semantics, coherence
  transport) is the uncatalogued move.
- **Single-core compliance.** Partial: it serves the *single-core-with-friends*
  model (core + nearby accelerators), consistent with the campaign's
  "single-thread performance" definition only if offload engines count as part of
  the core's critical path budget. Flag: compositional credit must come from
  Phase-3-style measurement of staged-pipeline workloads, and Phase 3 already showed
  explicit staging is worth ≤1.8× software-side — so this raises the hardware
  ceiling on that class, it does not create a new class.
- **Cheap falsification.** On an 8-core box: compare atomic/queue handoff vs
  coherent-store handoff (liburcu / cross-core CAS latency microbench) for a 1-KB
  message; if handoff overhead >20% of the staged work it enables, dead. Hours.
- **Novelty-DB action:** add *coherent PIO queues (RPC-as-memory)*.

## D2.9 — Snapshot-resume as a memory-side compute-skipping primitive (with the "Res drawback" priced)
- **Mechanism.** Capture a process/heap snapshot at a checkpoint and *resume* into it
  (CRIU/serverless-snapshot class) so exploratory or re-run workloads skip completed
  computation by paying a memory copy instead: cost model = snapshot-size ÷ memory
  bandwidth + page-fault refill, vs full recomputation. In-DRAM bulk copy (D2.5)
  collapses the copy cost further.
- **Why missed.** Incremental/memoization is catalogued as *software* cost tables;
  snapshot-resume is its *memory/OS* dual — and the literature's known drawback
  (restore latency dominated by cumulative page faults, not the restore call:
  arXiv:2509.14292, 2025 — restore API <5 ms but fault-in of the working set
  dominates) was never entered as a falsified/limited technique with its cost model.
- **Strongest evidence.** Serverless snapshot-restore studies: restore latency is
  page-fault-dominated; VM snapshots add scheduling interference [MEASURED];
  record-replay overhead <0.1% (TPC-C) to +25% depending on workload [MEASURED].
- **Single-core compliance.** Conditional: pays only when recompute cost > snapshot
  copy + fault cost — i.e., exploration-heavy workloads (solvers, speculative tree
  search, iterative debugging) not the steady T2 suite. [SPECULATIVE] as a 10×
  contributor; entered mainly to close the "Res drawback" question with a price tag.
- **Cheap falsification.** CRIU-dump/restore a 1–8 GB process on the campaign
  hardware; measure restore wall-time and fault-in time vs recomputation time of
  the equivalent phase. If fault-in > recompute for all suite workloads, dead. Hours.
- **Novelty-DB action:** add *snapshot-resume (with page-fault cost model)*.

## D2.10 — CXL tier as addressable scratchpad: measured, and mostly negative for T2
- **Mechanism (as tested).** Use CXL-attached DRAM as a byte-addressable large
  scratchpad behind one core; OS sees a CPU-less NUMA node.
- **Verdict entered deliberately.** Measured characteristics are adverse for
  single-core: CXL latency 1.5–4× local DRAM (~200–430 ns), NUMA-hop-like penalty
  that single-threaded code cannot hide, and unstable tail latency under load
  (IPDPS'25 CXL characterization; arXiv:2409.14317; arXiv:2405.14209) [MEASURED,
  real hardware]. The scratchpad framing only pays if the resident set would
  otherwise *page out* — i.e., it is a capacity mercy, not a latency lever. Entered
  so no later phase re-litigates it as a speedup pillar.
- **Cheap falsification.** (Already done by the field.) None needed beyond citing
  the above; only revisit when CXL 3.x memory-side latencies approach DRAM.
- **Novelty-DB action:** add *CXL-as-scratchpad (negative-result entry)*.

## Dropped threads (unverifiable, per rules)
- **"StoreCompute"** — no such literature; closest real work (Ambit compute,
  MIMDRAM) already catalogued. Dropped.
- **"StarMemory"** — exists only as AI-agent plugin names on GitHub; no hardware
  literature. Dropped.
- **"Huge-glyph pages"** — no referent found in any literature; not interpretable
  as a known technique. Dropped as garbled; if it meant "huge pages for
  glyph/character-table workloads," that is subsumed by catalogued huge pages.
- **"CHERIcluster"** — no such project found; subsumed into D2.3's honest anchors.

## Cross-division notes for the synthesizer
1. **D2.1 + D2.2 + D2.3 form one coherent "translation-death" portfolio** targeting
   exactly the serial-chain wall Phase 3 left standing; their honest composed
   contribution on T2 is plausibly **+8–20%** on translation-sensitive segments
   (15.3% Revelator single-core anchor is the best single measured number), not a
   new class multiplier — but it *shifts the E9' design point* and should be merged
   into that experiment's spec before it runs.
2. **D2.4/D2.5/D2.6 are capacity/placement levers**: expected contribution is
   small per-lever (1–11.6× only on bulk-copy-dominated phases; single-digit %
   elsewhere) and phase-weighted, consistent with Phase 3's anti-double-counting
   discipline (no multiplying prefetch × batch → likewise no multiplying
   memory-side-L4 × prefetch).
3. **D2.7 is the cheapest real-silicon experiment in this division** (one afternoon,
   streaming hints) and doubles as a software-only lever for the T2.5 position.
4. Negative entries (D2.10) and priced drawbacks (D2.9) are logged deliberately to
   stop rediscovery cycles.

## Evidence-quality summary
| # | Discovery | Label | Single-core measured anchor |
|---|---|---|---|
| D2.1 | Translation speculation | MEASURED (sim) | +15.3% avg single-core (Revelator 2025) |
| D2.2 | Direct segments | MEASURED | 99% of translation overhead eliminated (ISCA'13) |
| D2.3 | Capability-only addressing | MEASURED (workload-dependent) | ≈0 to negative tax on structured code (Morello IISWC'25) |
| D2.4 | Memory-side L4 | MEASURED (product) / SIMULATED (academic) | shipped 256 MB AMD CDNA4; 128 MB Intel eDRAM |
| D2.5 | In-DRAM bulk copy | MEASURED (sim/prototype) | 11.6× copy, 6× zero (RowClone MICRO'13); +20% sys (CROW ISCA'19) |
| D2.6 | MLP-aware page placement | SIMULATED | single-digit % class (DATE'11; Memory Fit 2026) |
| D2.7 | Oscillation-detect bypass | SIMULATED (thin single-core) | GPGPU/LLM evidence only — flagged |
| D2.8 | Coherent PIO queues | MEASURED (prototype) | small-msg latency win vs DMA (arXiv:2409.08141) |
| D2.9 | Snapshot-resume | MEASURED (drawback priced) | page-fault-dominated restore (arXiv:2509.14292) |
| D2.10 | CXL scratchpad | MEASURED (negative) | 1.5–4× latency, unhideable single-thread (IPDPS'25) |
