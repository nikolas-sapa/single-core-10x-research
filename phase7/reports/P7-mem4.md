# P7-mem4 — Memory: cache-replacement and insertion policies as SOFTWARE-VISIBLE levers — hints, eviction primitives, partitioning, and what software actually controls

**Worker:** phase-7 frontier specialist, frontier "memory", worker 4 of 6.
**Date:** 2027-01-01. **Output:** this file only.

## Deconfliction header

Grep-verified against `phase6/NOVELTY_DB.md` (master), `phase4/NOVELTY_DB.md`,
`phase4/d2_memory_frontier.md`, `phase5/f3a_memory.md`,
`phase7/RECONCILIATION.md`, and the sibling reports `P7-mem1.md` (page walks),
`P7-mem2.md` (DRAM/controller), `P7-mem3.md` (load-latency tolerance).
**Already covered at mechanism level — not re-researched:**

- **Hardware replacement/insertion policies as policies:** RRIP, Hawkeye, SHiP,
  dead-block are catalogued hardware entries (named in the Phase-4 taken-techniques
  list, `phase4/d2_memory_frontier.md` header); TRRIP is the I-side variant
  (D1F-4). This report does NOT re-log hardware policies.
- **Hardware/semi-hardware bypass + anti-pollution:** the catalogue already holds
  the streaming-oscillation detection + interval-bypass class (SACAT TPDS'17, DCO
  arXiv:2512.07312, adaptive miss-bypass patents — `phase4/d2_memory_frontier.md`
  D2.x), with non-temporal-store hints *named* as the "software half" but never
  priced. I price exactly that half; I do not re-log the bypass hardware.
- **Occupancy as a cache design rule** (S streams × footprint ≤ capacity, D10B-3):
  I consume it as an axiom; entry P7M4-1 extends it to policy selection, not re-derives it.
- **Prefetch machinery** (hardware prefetchers, successor-prefetch × batch, Law-2
  exception E1): catalogued; I only touch the *pollution side* of software prefetch.

**Nearest UNCOVERED subtopics claimed and covered by this report:**
(1) the regime decomposition of where RRIP/DRRIP-class policies can and cannot pay
**on our campaign's measured workload classes** (zero policy headroom on pure
chase/probe kernels — an anti-research guardrail);
(2) the shipped **insertion-priority hints** (x86 non-temporal stores/prefetchNTA,
Arm PRFM STRM vs KEEP) as software's *direct* RRIP-equivalent, with measured
bands (A64FX write-allocate elimination: ~1/3 traffic / up to ~1.5×);
(3) explicit **eviction primitives** (CLFLUSHOPT/CLWB, DC CIVAC) and the new
**PREFETCHIT0/1** code-prefetch channel (Granite Rapids/Zen 5) — software can
evict and can prefetch, but *cannot pin* on any shipping core (line pinning
exists only in research: Stream Floating DLP, SSP);
(4) **way partitioning on a single core** (Intel CAT / AMD L3 QoS / Arm MPAM via
resctrl): what it buys a single thread (interference recovery, not raw speed),
availability guardrails, and the unmeasured *phase-switched self-partitioning* pattern;
(5) **software way-partitioning without CAT** — page coloring, including the
2026 Colored-Huge-Pages co-design (+33.7%) and the hash-based-LLC reconstruction work;
(6) **set-index conflict control** by padding/alignment — the software-controllable
half of placement that no DB entry carries;
(7) the **application-owned eviction lane** (S3-FIFO: −14% mean miss ratio vs LRU)
as the transferable lesson for the campaign's batch/admission machinery;
(8) **software prefetch pollution priced as the workload's own anti-policy**
(−55.9% libquantum) — the negative-space entry.

9 web searches (several retried on rate limits), all primary or
practitioner-primary sources, citation chains followed to the papers.

## Entries

### P7M4-1 — Where the policy lane can pay: RRIP/DRRIP-class headroom is ≈ 0× on pure chase/probe kernels, and only mixed hot-set+stream regimes carry the catalogued 2.6–8.4%
- **Label:** [MODEL over MEASURED parts] — the hardware bands are [MEASURED, in-paper]; the workload-class decomposition is [MODEL] grounded in the campaign's own measured regimes.
- **Mechanism:** A replacement policy can only change outcomes when a cache is *over capacity with exploitable reuse skew* — it reallocates a scarce resource; it cannot create misses-free reuse that the access stream lacks. Decompose the campaign's kernel classes: (a) **random pointer chase / ρ-cycle kernels** (Sattolo-corrected chains, footprint ≥ cache): every line is distinct per episode, zero re-reference → *all* misses are compulsory-given-capacity; LRU = RRIP = Hawkeye = optimal, policy lane ≈ **1.00×** by construction. (b) **Open-addressed probe workloads under the L7 regime law** (`phase6/c4-comp.md`: 9.2 ns/probe at ~1.25 overlapped accesses, miss-throughput-bound): same — the probe sequence visits near-distinct lines; policy lane ≈ **1.00×**. (c) **Streaming phases** (dense scan, layout-transformed arrays): footprint > cache, no re-reference within the phase → policy lane ≈ **1.00×**, and *bad* policies (e.g., prefetch-allocate-everything LRU with a polluted history) are the only hazard. (d) **Mixed regimes** — a hot working set co-resident with a cold stream whose footprint slightly exceeds capacity: this is the ONLY class where insertion/replacement policy bites; hardware policy papers measure exactly here.
- **Why it matters:** the catalogued hardware-policy wins are the *ceiling* software cannot bank: Hawkeye **+8.4% over LRU single-core / +15.0% multicore**; the prior state-of-the-art (SHiP/RRIP class) **+6.2% single-core** (Jain, Lin et al., ISCA 2016 / CRC'17 review copy, cs.utexas.edu/~lin/papers/crc17.pdf). And those bands were measured on workloads with policy-sensitive reuse — they do NOT transfer to our chase/probe classes. Conversely, in class (d) the software-visible fraction of the same mechanism is real and is entry P7M4-2.
- **Single-core:** compliant — this is a scoping verdict, not a lever.
- **Honest expected band:** **1.00×** (no gain, by mechanism) on our T1 chase/probe/BFS kernel classes; **up to the catalogued +8.4%-class ceiling** only on mixed hot+stream phases — and never multiply it with unrelated speedups (Law-1 max(), not product).
- **Cheapest falsification experiment:** one afternoon with the existing harness: run the campaign's OA-probe and Sattolo-chain kernels at footprint 1.0–1.5× L2 with an instrumented replay that compares demand-only vs STRM-hint insertion (P7M4-2's mechanism) — if hint vs no-hint differs <1% on chase/probe, the 1.00× scoping is confirmed at our regime constants.

### P7M4-2 — The shipped insertion-priority hints are software's RRIP: non-temporal stores/prefetchNTA (x86) and PRFM STRM vs KEEP (Arm), with measured bands
- **Label:** [MEASURED, third-party, practitioner + paper].
- **Mechanism:** These are the *only* shipping, universally enumerable software controls that feed the insertion policy directly. x86: `MOVNTDQ`/`MOVNTPD`/NT stores write through to memory bypassing write-allocate in the LLC — the line simply never enters the cache, i.e., software-selected *no-insert*; `PREFETCHNTA` fetches with evict-first/NTA priority (the RRIP "distant re-reference" insertion state, in ISA form). Arm A64: `PRFM <prfop>`'s policy field — **KEEP** (temporal, normal insertion) vs **STRM** (streaming, evict-sooner) at each level (`PLDL2KEEP`/`PLDL3STRM` etc., Arm ARM, developer.arm.com PRFM pages) — is a per-access two-state insertion-priority channel with no x86 equivalent at load granularity. Deconflict note: `phase4/d2_memory_frontier.md` named NT stores as "the software half" of its bypass class but never priced them; this is the pricing.
- **Evidence, measured:** **A64FX write-allocate elimination** (Fujitsu; ACM ICS-class paper DOI 10.1145/3636480.3637283 + Hager's FAU benchmarking blog): NT stores save **~1/3 of memory traffic on STREAM Copy** (the write-allocate RFO read is deleted) → **up to ~1.5× where bandwidth-bound**. On x86 the same class of result holds for large streaming writes (vgatherps "Optimizing Cache Usage With Nontemporal Accesses", practitioner measurements: NT wins for large buffers, **a per-instruction throughput penalty that does not accumulate**, and NT *loses* on small/reused buffers where locality is real). Arm: `PLDL3STRM`-style streaming hints are the documented intent for one-pass streams (Arm ARM; Arm C/C++ compiler guide) — measured workload-level deltas are workload-dependent and I found no published single-core STRM-vs-KEEP sweep to cite a number: **the transfer band below is bounded by the A64FX/x86 analogues, not by an Arm-hint measurement — disclosed.**
- **Single-core:** perfect — per-instruction, no kernel, no counters, portable to the campaign's target silicon classes (x86 everywhere; Apple A/M-series honors STRM-class hints in the Swift-architecture cache hierarchy).
- **Honest expected band:** streaming-write-dominated kernels (large-matrix outputs, batch-32 flushed state, the campaign's layout-transform write phases): **1.2–1.5×** traffic-bound portion, i.e., suite-level **+0–15%**; mixed hot+stream pollution control: **+0–8%** (bounded by the hardware-policy ceiling of P7M4-1 — software cannot beat the optimal policy, only approximate it); **negative** on small/reused buffers (NT round-trips to memory: potentially −30%+ if applied blindly to reused lines). Never multiply with layout wins on the same phase — the traffic saved is the same traffic layout already removed (Law-1).
- **Cheapest falsification experiment:** half a day: add a compile flag to the campaign's batched-32 kernel that emits NT stores for its state writes and `PREFETCHNTA` for its streamed operand loads; paired-Welch vs the current build at 1/4/16 MB tables (already-built harness). Kill if median <2% on all sizes.

### P7M4-3 — Software can EVICT and can PREFETCH CODE, but cannot PIN: CLFLUSHOPT/CLWB/DC CIVAC, PREFETCHIT0/1 on Granite Rapids & Zen 5, and the research-only pinning primitives
- **Label:** [MEASURED, third-party, for the shipped parts]; [SPECULATIVE] for pinning.
- **Mechanism (evict):** x86 `CLFLUSH`/`CLFLUSHOPT`/`CLWB` and Arm `DC CVAP/CVADP/CIVAC` give software the *complement* of the insertion lever: explicit demotion/removal of a line. In a self-managed kernel this is a manual "belady hint from the algorithm": the code knows a phase boundary (e.g., a hash table's index is done) before the hardware's recency counter does, and can flush the dead region to protect the next phase's working set — a software analog of dead-block prediction, driven by algorithm knowledge instead of hardware counters.
- **Mechanism (prefetch code):** **PREFETCHIT0/T1** (CPUID.07H.01H:EDX[14]) are the first *shipped* software code-prefetch instructions — T0 to all levels, T1 to all-but-L1I, RIP-relative, hint-only (no faults), enumerated on **Intel Granite Rapids and AMD Zen 5** (Intel ISA extensions programming reference; x86-64.net insn pages; GCC/LLVM support patches 2022–2023, `_m_prefetchit0/1`). Google's **Propeller** post-link optimizer now inserts code prefetches automatically on GNR/Turin (Phoronix, 2026).
- **Evidence:** the *neighboring* measured band is software DATA prefetch: HdrHistogram's AVX2 percentile-scan gained **+7.7% (gcc) / +5.7% (clang)** on Granite Rapids from inserted T0 data prefetches (HdrHistogram_c PR #139). The PREFETCHI-specific application-level speedup is **not publicly measured** (Google reports internal-workload gains only) — I explicitly drop any numeric PREFETCHI band rather than invent one; the mechanism channel is [MEASURED-shipped], the payoff is unmeasured. Pinning: **no shipping core exposes a pin primitive.** Research-only: **Stream Floating (HPCA 2021, UCLA)** Dynamic Line Protection preserves valuable lines under stream pressure; **Stream-based Memory Access Specialization (ISCA 2019, UCLA)** adds a decoupled-stream ISA with compiler-directed bypass policies (both measured in simulation, [SIMULATED]). The i-cache side got a TACO 2025 analysis ("Second-level Caches: Not for Instructions", DOI 10.1145/3769080).
- **Single-core:** perfect for evict/code-prefetch (per-instruction); pinning requires silicon that does not exist in the fleet we target.
- **Honest expected band:** explicit eviction of known-dead regions between phases: **+0–5%** (only where a dead region ≥ ~25% of LLC survives a phase boundary and would otherwise pollute the next phase's warm-up); code prefetch via PREFETCHIT0/1 or Propeller: **0–8%** on front-end-stalled indirect-heavy kernels, ~1.0× elsewhere; pinning: **0.0× (unavailable)** — recorded as a boundary ruling, not a promise.
- **Cheapest falsification experiment:** insert `CLFLUSHOPT` sweeps over the campaign hash table's index segment at the measured phase boundary in the C2/C4 KV kernel; measure next-phase warm-up misses by wall-clock; kill if the sweep cost exceeds the warm-up saving (expected verdict: cost > saving at 64 B granularity — the lever only pays at page-scale boundaries, if at all).

### P7M4-4 — Way partitioning on a single core: CAT/MPAM buys a single thread protection, not speed — and the partitioned party must exist
- **Label:** [MEASURED, third-party] for the interference class; [SPECULATIVE] for phase-switched self-partitioning.
- **Mechanism:** Intel **CAT** (L3, and L2 on parts that expose it; per-COS way bitmasks via MSR + Linux `resctrl`), AMD **L3 QoS enforcement** (EPYC 9004/9005 per-CCX way masks + CDP, same resctrl interface; AMD PQOS white paper, AMD64 Platform QoS Extensions doc 56375), Arm **MPAM** (Armv8.4+, Neoverse; partial Linux support). On a **single core with one pinned thread**, partitioning cannot create reuse — its only mechanism is *denying someone else ways*. The someone must exist: kernel daemons, an SMT sibling (unprotectable — CAT never partitions the shared L1/L2 on the same physical core), co-tenants, or the app's own background threads.
- **Evidence, measured:** **PerfIso (USENIX ATC 2018)**: a mildly CPU-intensive neighbor raises a latency-sensitive service's **tail latency up to +42%**; CAT + MBA isolation recovers it (and OSDI'23-era follow-ups built on the same primitives). Intel's CAT white paper: preserving hot lines for the priority workload cut **max PCIe read latency ~12%**. These are isolation/recovery numbers, not speedups over an otherwise-quiet machine — on a quiet pinned core the honest band is **1.00×**. The genuinely novel software pattern nobody has measured: an application that **moves its own thread between COSes per phase** (write own PID to a second resctrl group's `tasks` file at a phase boundary) — hot phase = few exclusive ways, streaming phase = all ways. This is "software QBSM" (QBSM, Qureshi & Patt ISCA 2006, was hardware); no published measurement of the userspace-driven version exists — [SPECULATIVE], and it requires resctrl privilege the target machine may not have.
- **Availability guardrail (the honest headline):** CAT/QoS/MPAM are **Xeon/EPYC/Neoverse-class features**. On consumer client parts (Raptor Lake, Zen desktop, Apple M-series — the campaign's actual reference silicon) **no way-partitioning interface is exposed to software at all**. The lever exists only for the server-regime deployments of our kernels.
- **Honest expected band:** quiet single-threaded core: **1.00×**. With an unavoidable noisy neighbor: **recovery of up to ~1.2–1.4× tail/median** (bounded above by PerfIso's +42% interference, which is the size of the wound, not the gain). Phase-switched self-partitioning: unmeasured; expected **+0–5%** if phase working sets differ ≥ 4× in size — never to be stacked with anything.
- **Cheapest falsification experiment:** on any resctrl-capable Xeon/EPYC: run the campaign's KV kernel pinned, with (a) nothing else, (b) a spinning 25%-CPU daemon; measure (b)−(a) without CAT, then with CAT fence; the (b)-recovery delta is the whole lever. Half a day.

### P7M4-5 — Software way-partitioning WITHOUT CAT: page coloring survives in two niches — Colored Huge Pages (DATE 2026, +33.7%) and hash-based-LLC reconstruction (TACO 2017)
- **Label:** [ACADEMIC + MEASURED in-paper].
- **Mechanism:** page coloring is the classic software way-partitioning: the physical-page chooser picks the LLC set-index bits, so the OS/allocator — not the cache — decides which ways a region may use. Modern LLCs broke it with hashed slice/set indices and huge pages; two lines of work repaired it: (a) **A Software Cache Partitioning System for Hash-Based Caches** (Santambrogio et al., ACM TACO 2017, DOI 10.1145/3018113): reconstruct the Intel Sandy-Bridge slice-hash from black-box probing, redefine colors on the hashed index, and enforce partitions in Linux — demonstrated working isolation on real hashed-LLC parts; (b) **Colored Huge Pages** (DATE 2026, Karakos et al., Univ. of Athens): virtually-contiguous 2 MB pages sharded into physically non-contiguous colored base pages, keeping huge-page TLB economics *and* coloring; measured **+33.7% over 4 KB pages without LLC partitioning** under contention, negligible page-fault overhead vs THP.
- **Why it earns a DB entry:** the campaign has way-partitioning only as a *hardware/OS-feature* item (CAT) — the pure-software mechanism (allocator+kernel cooperation, no ISA support) was never catalogued, and it is the only way-partitioning path that can even theoretically touch consumer silicon (where CAT is absent, P7M4-4).
- **Single-core:** compliant in the isolation sense (same wound/heal economics as P7M4-4: it pays when *something else* shares the cache — a daemon, a JIT, the kernel); needs kernel cooperation (allocator hooks) that a campaign deliverable cannot assume.
- **Honest expected band:** **1.00×** on a quiet core; contention-recovery up to the DATE'26 class (+33% under adversarial co-residency); requires upstream kernel work — not a one-day port. Tertiary for the 10× question.
- **Cheapest falsification experiment:** none worth running — a classification entry; falsified only if the hash-reconstruction probe fails on current part families (the 2017 method's black-box probing is published and has been re-run since).

### P7M4-6 — Set-index conflicts: the software-controllable half of placement that the DB never carried (padding to odd strides; conflict-miss simulation tooling)
- **Label:** [ACADEMIC + MEASURED third-party].
- **Mechanism:** Way partitioning and replacement policy both act on the *victim-selection* side; the *mapping* side — which sets a region occupies — is fixed by physical address bits that software often controls via allocation order, alignment, and padding. Power-of-two strides make distinct hot lines collide on one set (a 16-way cache behaves 1-way for that stride family), producing conflict misses **with working sets far below capacity**. Remedies are pure source-level: pad leading array dimensions to odd multiples of the line size, force allocation alignment, reorder struct-of-array vs array-of-struct (the DB's layout lane already owns the AoS/SoA half — this entry adds the *set-index* half it lacks).
- **Evidence:** Hong, Bao, Rountev, Srinivasan et al., "Effective Padding of Multidimensional Arrays to Avoid Cache Conflict Misses" (PLDI-class, DOI 10.1145/2980983.2908123 / LSU+OSU repository) — padding algorithms for arbitrary tile sizes, measured conflict-miss elimination; **C2Sim** (Sato et al., Euro-Par 2017, DOI 10.1007/978-3-319-64203-1_9) — an accurate cache-line-conflict simulator that localizes *why* capacity-class misses are actually conflicts, validated against real hardware; Manjikian & Abdelrahman's array-layout work (older primary).
- **Single-core:** perfect — source-level, no kernel, no counters.
- **Honest expected band:** **0–10%** on array/tile kernels with power-of-two leading dimensions (the literature's conflict-dominated cases show larger, but those are pre-2017 tile kernels; on the campaign's already-layout-optimized kernels the residue is small — the CSR/OA rewrites already killed the stride pathologies). Cheap and additive with nothing else here (different mechanism than P7M4-2's — mapping vs insertion — so Law-1 max() applies, not product).
- **Cheapest falsification experiment:** extend the existing layout harness: sweep a padded leading-dimension variant of the one campaign kernel with a 2^k stride (the 16 MB-table batch kernel), n≥5 paired runs. Half a day; kill if <1% median.

### P7M4-7 — When software OWNS the cache, insertion policies are free: S3-FIFO (−14% mean miss ratio vs LRU) and the admission-policy lesson for the campaign's batch machinery
- **Label:** [MEASURED, third-party, at production scale] + [MODEL] for the transfer.
- **Mechanism:** S3-FIFO (Zhang, Berger et al., SOSP 2023, DOI 10.1145/3600006.3613147): a FIFO-based, quick/demote/main structure — thrash-resistant *insertion policy* (admission by frequency-1 quick queue) that beats LRU and TinyLFU-class schemes on 6,594 production traces: **mean miss-ratio reduction ~14% on large caches, >32% on the worst 10% of traces**, at O(1) per-op cost with no recency metadata. The point for a hardware-cache campaign: the *exact* mechanism RRIP/Hawkeye implement in silicon (belady-ish admission, demote-on-first-touch) is implementable in software **whenever software owns a reuse boundary** — buffer pools, JIT code caches, arena recycling, the campaign's batch decoupling (process k accesses per fetched line = an admission policy over cache lines; the catalogued occupancy rule D10B-3 is its sizing law).
- **Why it earns an entry:** the DB's insertion-policy entries are all hardware; this is the first catalogued *software-executable* insertion policy with production-scale measured bands, and it is the legitimate way software "does replacement policy" on cores where P7M4-4's partitions and P7M4-3's pins don't exist.
- **Single-core:** perfect.
- **Honest expected band:** not a CPU-cache multiplier — **1.00×** on hardware caches; **up to ~1.1–1.3× on application-managed reuse boundaries** (buffer-pool miss-rate arithmetic from the S3-FIFO bands, [MODEL] transfer, no direct CPU-side measurement — disclosed). It ranks because it redirects effort from the impossible (software policy control in silicon) to the free (policy control at software-owned boundaries).
- **Cheapest falsification experiment:** add an S3-FIFO-style quick/main split to the campaign's own entry recycling in the C2 perfect-hash kernel (one afternoon), paired-Welch vs current recycling. Kill if <1%.

### P7M4-8 — The negative entry: software prefetch is the workload's own anti-RRIP — pollution priced at −55.9%, and our C5 correction was the mechanism in miniature
- **Label:** [MEASURED, third-party + campaign].
- **Mechanism:** Every prefetched line is an insertion *without* a re-reference contract — software prefetching en-masse is a policy attack on the cache worse than any hardware policy it hopes to fix. Lee et al., "When Prefetching Works, When It Doesn't, and Why" (ACM TACO 2012): software/hardware prefetching **degrades performance −55.9% (libquantum) and −22.5% (milc)** on the offending cases — pollution-driven. The campaign already met the mechanism from the other side: the C5 red-team found the "prefetch was negative" story unsupported *because the prefetch targeted already-resident lines* (`phase6/rt-c5.md`) — i.e., the observed neutrality was luck of residency, not policy safety.
- **Single-core:** perfect.
- **Honest expected band:** the entry's value is a **guardrail**: prefetch throttling/distance tuning (software's decision) is worth **0 to +10%** on pollution-afflicted phases and is *already implicitly included* in the catalogued batch bands — do not re-claim it. The −55.9% number is the cost of ignoring it.
- **Cheapest falsification experiment:** already effectively run — rt-c5's residency check. No new experiment needed; logged to make the guardrail greppable.

## Dropped (could not verify — disclosed, not logged as entries)

- **PREFETCHIT0/1 application-level speedup percentages:** Google reports internal-workload gains only; no public benchmark with numbers found (Phoronix coverage, LLVM RFC — no figures). Dropped as unverifiable; the shipped-mechanism claim stands without a band.
- **"prefetch-with-evict" as a named x86 primitive:** no x86 instruction combines prefetch with an eviction hint beyond NTA's insertion priority (checked Intel ISA extensions reference, x86-64.net). Arm's STRM field is the only shipping per-load eviction-priority hint. The assignment's phrase is honored by P7M4-2/P7M4-3, but no x86 "prefetch-evict" encoding exists — disclosed rather than cited from lore.
- **A measured Arm STRM-vs-KEEP workload sweep:** none found in the searched literature; the Arm-hint transfer band in P7M4-2 is explicitly bounded by x86/A64FX analogues instead.
- **Phase-switched self-partitioning measurements:** no published userspace COS-flipping benchmark found; kept [SPECULATIVE] with a designed falsifier rather than promoted on a number.
- ** Johnny Cache (OSDI'23) DRAM-cache-conflict page-allocation lever (up to 5× vs HeMem):** real and measured, but its mechanism is *DRAM-LLC set conflicts in tiered memory*, a different cache from the CPU hierarchy this frontier owns — out of scope here; left for the OS/NUMA frontier if unscovered.

## Cross-links into the campaign

- **P7M4-1 × L7 regime law + ρ-cycle trap:** closes the "should we research replacement policies for our kernels?" question with a mechanism argument — the answer is no for chase/probe, yes only for mixed phases. Saves future workers from the Hawkeye-band transfer fallacy.
- **P7M4-2 × phase4 d2 bypass class + C3 batch-k residency law:** NT/STRM hints are the software-executable subset of the catalogued bypass hardware; the batch-32 streaming state writes are exactly the A64FX-shaped write stream where the ~1.5× traffic band applies — and Law-1 caps the composition.
- **P7M4-3 × D1F-1/D1F-4 (front-end):** PREFETCHIT0/1 is the shipping software channel into the I-side replacement/prefetch lane the DB catalogued as hardware-only.
- **P7M4-4/5 × phase4 D8 (OS division) + D8-OS-7 walk-share audit:** the server-regime-only availability guardrail mirrors the campaign's existing pattern of OS-feature reality checks.
- **P7M4-7 × D10B-3 occupancy rule + C2:** S3-FIFO supplies a named, measured, software-executable admission policy for exactly the boundary D10B-3 sized.
- **P7M4-8 × rt-c5:** converts the C5 residency accident into a standing guardrail.

## TOP-3 ranked findings for the 10×-single-core question

1. **P7M4-2 — the shipped insertion-priority hints (NT stores / prefetchNTA / Arm STRM) are the only universal software lever into the replacement policy, with a real measured band (A64FX: ~1/3 traffic saved on streaming writes → up to ~1.5× bandwidth-bound portion).** It applies to the campaign's batch-k write-flush phases at zero infrastructure cost, composes under Law-1, and is falsifiable in half a day on the existing harness. This is the one entry that converts a catalogued hardware-policy mechanism into bankable software today.
2. **P7M4-1 — the regime scoping verdict: policy headroom is 1.00× on our chase/probe/BFS classes by mechanism, and the catalogued +8.4% Hawkeye-class ceiling never transfers to them.** Ranks second because a true negative with a mechanism argument redirects real effort (nobody should spend a falsifier budget on RRIP for the OA-probe kernel), and it bounds what P7M4-2 can ever pay.
3. **P7M4-4 — the way-partitioning availability ruling: CAT/QoS/MPAM exist only on server silicon, buy a single quiet thread 1.00×, and their entire value is interference recovery (PerfIso: up to +42% tail wound, healed by partitioning).** The phase-switched self-partitioning pattern is the one genuinely novel, unmeasured lever found here — [SPECULATIVE], +0–5% class, and the cheapest experiment on this page (a resctrl fence around a spinning daemon, half a day).
