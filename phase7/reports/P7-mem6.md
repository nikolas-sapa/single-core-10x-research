# P7-mem6 — Memory: cache-hierarchy TOPOLOGY as a software-visible structure (Apple Silicon + Zen 4)

**Worker:** P7-mem6 (Phase 7, frontier: Memory — worker 6, cache-hierarchy
topology lane). **Date:** 2027-01-01. **Mission:** SLLC slice/hash behavior for
a single core, L1/L2/SLLC capacity interactions on our kernel classes,
cache-to-cache vs DRAM latency sources measured, prefetch-vs-capacity regime
boundaries — which layout/ordering choices exploit the real hierarchy shape.

---

## Deconfliction header

**Inputs read first:** `FINDINGS_MAP.md`, `phase7/RECONCILIATION.md`,
`phase6/NOVELTY_DB.md` (skimmed headings; targeted greps for slice/hash/SLC/
cluster/victim/working-set — Division 3 memory waves and the d5-compiler4
hugepage-allocator entry read in the relevant parts), `phase7/AGENT_LEDGER.md`
(no P7-mem6 row yet), and the five sibling reports P7-mem1 (page walks/TLB),
P7-mem2 (DRAM/controller), P7-mem3 (STLF/MDP/replay), P7-mem4 (replacement/
insertion/hints), P7-mem5 (prefetcher anatomy/reliability).

**Already catalogued — NOT re-logged here (cross-referenced only):**

| Existing entry | Coverage | Relation to this report |
|---|---|---|
| P7M4-5 | Page coloring + **Santambrogio et al., TACO 2017** hash-based-LLC reconstruction (Sandy-Bridge era) as a *partitioning* tool | I cover the *modern, reverse-engineered hash functions themselves* (Skylake→Alder Lake, Zen 3/4) and their **single-core conflict structure** — a different use of the same toolchain |
| P7M4-6 | Generic set-index conflicts (padding to odd strides, conflict-miss tooling) | I add the hash-specific result: at a hashed LLC, power-of-two padding intuitions are the *wrong model*; conflicts move to hash-determined offsets |
| P7M4-8, P7M5-5 | Prefetch cache pollution; fill-buffer reliability semantics (AMD drops / Intel halts; DaMoN'25) | I cover the **capacity axis** of the same boundary — where prefetch stops paying as W crosses L2/SLLC — not detector or pollution mechanics |
| L7 regime law (`phase6/c4-comp.md`) | miss-throughput-bound vs latency-bound axes | I add the *per-level capacity ladder* that decides which regime a working set of a given size is in, per machine |
| C3 law (`phase6/c3-comp.md`) | batch-k multiplies residency requirement; hugepage×batch-32 | My entries explain *which* residency tier (L2/SLLC/SLC) the C3 arithmetic must target per platform |
| Campaign batch-scaling measurements (11.6/13.8/18.2× at 1/4/16 MB) | measured table-size dependence | I flag an unmodeled confounder: on M-series, a 16 MB table is likely **SLC-resident, not DRAM-resident** (P7M6-3) |
| D8-OS-7 walk-share audit; ρ-cycle trap | conflation audits of the 110 ns/hop anchor | The SLC rung is a *third* confounder neither audit lists |
| d5-compiler4 | hugepage-aware TCMalloc plans TLB reach | I extend "plan for the cache the data will live in" from TLB reach to level-fitting (P7M6-6) |

**Nearest UNCOVERED subtopics claimed and covered by this report (grep-verified
absent from phase4/5/6 DBs and P7-mem1..5):** (1) the *reverse-engineered
slice/hash functions of current shipping parts* — Zen 3(+) non-linear slice
function (ZenLeak, DAC'25), Intel's non-power-of-two-slice non-linear hash on
hybrid client parts (Gerlach et al., S&P'24 / '25) — and what a hashed slice
selection *does to a single thread's conflict structure*; (2) Apple's
**exclusive** system-level cache (line lives in L2 XOR SLC, shared with GPU)
and the resulting uncounted capacity rung between "L2" and "DRAM" in every
M-series number the campaign has booked; (3) measured **cache-to-cache vs
DRAM** sources on our two platform classes — including the headline that
Apple's cross-cluster transfer (~145 ns) is *worse than DRAM*, so "another
core's cache" is not a cheap tier there; (4) the **prefetch-vs-capacity regime
boundary** as a per-level ladder (a prefetch schedule is only valid between two
adjacent capacity boundaries); (5) hierarchy-shaped **layout/ordering** rules
(node size = f(target level); radix-join fanout = f(local L2), which differs
~12× between Zen 4 and Apple). The DB's LLC coverage was partitioning/
coloring/pollution — never the topology itself.

**Search log (13 web searches; 3 HTTP 429 rate-limits, each backed off 60–70 s
and retried successfully):**
1. Intel LLC slice hash reverse engineering Skylake→Golden Cove
2. AMD Zen 4 L3 victim cache + slice hash reverse engineering
3. Apple M1/M2 cache hierarchy reverse engineering (Dougall Johnson lineage)
4. Apple M1 cross-cluster L2/E-core/P-core transfer latency
5. chipsandcheese Zen 4 L3 latency / CCX measurement
6. prefetch effectiveness vs working-set crossover (capacity vs bandwidth)
7. Apple L2 slice structure / remote-slice latency
8. Intel Raptor Lake/Golden Cove L3 slice ring latency
9. hash-join cache-resident partitioning on Apple Silicon
10. EXAM: exclusive SLC on M-series (latency/capacity)
11. "Fetch Me If You Can" DaMoN'25 (prefetch reliability on high-latency memory)
12. core-to-core latency measurement tool results (M1/M2, clusters)
13. cache-conscious node sizing 2023–24 (B+-tree/ART, DaMoN'23, TUM)
Primary sources pulled from search results: ZenLeak DAC'25 PDF (yinqian.org),
Gerlach et al. S&P'24 PDF (misc0110) + "Rapid Reversing of Non-Linear CPU
Cache Slice Functions" (misc0110, 2025), EXAM (arXiv:2504.13385, ACM
AsiaCCS'25), Slice+Slice Baby (arXiv:2504.11208), Maurice et al. eprint
2015/690, Yarom et al. eprint 2015/905, chipsandcheese Zen-4 Part 2, Mahling
et al. DaMoN'25 PDF, nviennot/core-to-core-latency README, 7-cpu Apple_M1 page,
DaMoN'23 B+-tree cache optimization (DOI 10.1145/3592980.3595316), TUM
"B-Trees Are Back" PDF.

---

## Entries

### P7M6-1 — The LLC slice/hash functions of our two target classes are now fully reverse-engineered — and both BREAK the power-of-two padding intuition; for a single core the slice game is mostly a NEGATIVE (no headroom), but the L2-set→LLC-slice coupling on Zen is a real, checkable conflict channel

- **Mechanism:** On Zen 3(+) (and by lineage Zen 4), the L3 is 8 slices per
  CCX; the reverse-engineered slice function consumes physical-address bits
  **[8:6]** — i.e., slice selection interleaves at 64-byte granularity, with
  one output bit selecting the CCX and two bits the slice inside it; the L3
  set index uses bits [27:9]; and, critically, **all lines that share an L2
  set are mapped to the same L3 slice** (L2 set index = PA bits [15:6] ∪
  [27:21]). The function is *non-linear* (XOR-folded), so classic 4K-aliasing
  reasoning — "two addresses 2^k apart collide" — simply does not describe
  L3 conflicts. On Intel client parts the same holds *a fortiori*: Alder
  Lake/Golden Cove parts have a **non-power-of-two slice count** (e.g., 10
  slices on i9-12900K), which forces a non-linear hash; generic recovery of
  such functions is now published tooling (Gerlach et al., IEEE S&P 2024;
  "Rapid Reversing of Non-Linear CPU Cache Slice Functions", 2025). Apple's
  hierarchy has no x86-style sliced LLC at all: per-cluster L2 (12 MB per
  4 P-cores on M1, ~16 MB on M2/M3-class) plus an exclusive SLC — slice
  awareness does not apply.
- **Single-core judgment:** a single thread's lines are scattered by the hash
  over all slices; it cannot pin a slice, and on Zen the 64B interleave means
  a sequential stream touches all 8 slices evenly — uniform latency, good
  bank parallelism, nothing for software to exploit (unlike the ring-based
  Intel far-slice penalty, which is also not software-addressable per-line).
  The one software-visible channel is the **coupling**: an L2 set-conflict
  storm (fixable by the P7M4-6 padding tools, but only with the *hashed*
  set function, bits [15:6]∪[27:21]) concentrates victims into one L3 slice;
  padding computed against the *hashed* index — not against 4 KB strides —
  is what fixes it.
- **Novelty:** the DB carries TACO'17 slice-hash *reconstruction for
  partitioning* (P7M4-5) and generic set-conflict padding (P7M4-6), but never
  the modern functions, never the non-linear-hash-on-hybrid-Intel fact, never
  the Zen L2-set→L3-slice determinism, and never the explicit single-core
  negative.
- **Evidence:** [ACADEMIC] ZenLeak, DAC 2025 (https://yinqian.org/papers/dac25b.pdf) — Zen 3(+) slice function bits and non-linearity, timing-verified; Gerlach et al., "Efficient and Generic Microarchitectural Hash-Function Recovery," IEEE S&P 2024 (https://misc0110.net/files/hash_recovery_sp24.pdf) + follow-up "Rapid Reversing of Non-Linear CPU Cache Slice Functions" 2025 (https://misc0110.net/files/nl_caches_sp25.pdf) — non-power-of-two slice counts on Alder Lake, generic non-linear recovery; Maurice et al. eprint 2015/690 and Yarom et al. eprint 2015/905 (linear-hash lineage, Skylake-class); Slice+Slice Baby, arXiv:2504.11208 (eviction sets in milliseconds given modern hashes). Chain both directions: Maurice→TACO'17 (in P7M4-5)→Gerlach'24→Slice+Slice'25 on Intel; chipsandcheese Zen-4 Part 2→ZenLeak on AMD.
- **Band (honest):** 0× for slice-aware placement on a single core (negative result by mechanism: hash scatters, no pinning primitive, uniform Zen slice latency); **0–1.2×** for hashed-index-correct conflict padding, material only when the working set is *at* the SLLC capacity edge (conflict-miss regime); up to more only in adversarial/degenerate mappings. Do not let any portfolio entry book "slice-aware layout" as a single-core lever.
- **Cheapest falsifier (hours, Zen 4 Linux box):** implement the published Zen hash, sweep a padded-vs-unpadded 28–34 MB probe table (straddling 32 MB L3) across offsets 64 B–2 MB, count LLC misses via perf; kill if padded/unpadded miss-rate delta < 1% at every offset — i.e., the hashed-index channel has no single-core payoff on our kernels.

### P7M6-2 — The measured per-level latency ladder on our two platform classes, with its variance sources named — the L2→SLLC step is ~4× on Zen 4 but the rung *below* it is where the campaign's accounting is thin

- **Mechanism / numbers:** Zen 4 (Ryzen 8700GE, measured): L1 ≈ 0.79 ns,
  L2 ≈ 2.61 ns, L3 ≈ 9.79 ns, then 32.6 ns at a 16 MiB set, ~75.7 ns around
  the 32 MiB L3 boundary, ~107 ns deep in DRAM — a clean three-rung ladder
  with the L3/DRAM step ≈ 8–11×. Apple M1 (7-cpu, Firestorm, **pending the
  campaign's 7-cpu retro-audit**): L1 ≈ 3–4 ns, L2 ≈ 10–15 ns, then SLC, then
  DRAM — a *four*-effective-rung ladder whose third rung the campaign has
  never priced (P7M6-3). Variance sources: Zen 4's L3 runs in the uncore/
  Fabric domain and is a **victim cache filled only from L2 evictions, with
  no prefetch into L3** (chipsandcheese Zen-4 Part 2) — so L3 hit *rate* on
  our kernels is a function of what L2 evicted, not what was prefetched;
  Intel client L3 sits on the ring with far-slice penalties and, on Raptor
  Lake, an uncore-clock-dependent latency (chipsandcheese Golden Cove cache
  pieces) — one more reason the campaign's x86-side citations need per-SKU
  care.
- **Single-core judgment:** fully compliant. The ladder says where each
  campaign law applies: the batch-decoupling band (11.6→18.2× across 1/4/16 MB
  tables) is exactly the ladder being climbed rung by rung; any model that
  interpolates "DRAM latency" across a range of working sets is silently
  averaging different rungs.
- **Novelty:** the DB books latencies per-experiment but has no per-platform
  ladder entry with variance sources; mem2 covered the DRAM side, mem1 the
  walk side — the on-chip rungs themselves were never catalogued.
- **Evidence:** [MEASURED, third-party — pending retro-audit per campaign policy]: techbytes/8700GE ladder (https://techbytes.app/posts/exploring-cpu-caches/); chipsandcheese, "AMD's Zen 4, Part 2: Memory Subsystem" (https://chipsandcheese.com/p/amds-zen-4-part-2-memory-subsystem-and-conclusion); 7-cpu Apple M1 (https://www.7-cpu.com/cpu/Apple_M1.html); chipsandcheese Golden Cove caches (https://chipsandcheese.com/p/going-armchair-quarterback-on-golden-coves-caches).
- **Band:** not a lever itself; a *calibration table* — mis-attributing a rung costs 2–10× in any composed estimate (the honest-band rule applied to memory levels).
- **Cheapest falsifier (½ day):** our own latency-plateau sweep (pointer-chase + stride walk, Sattolo-corrected) on one Zen 4 and one M-series machine, sizes 256 KB→64 MB; compare plateaus to the cited ladders; any rung off by >20% downgrades the cited source and re-prices the affected experiments.

### P7M6-3 — Apple's SLC is EXCLUSIVE with L2 and shared with the GPU — the campaign's M-series "DRAM-regime" anchor (110 ns/hop, 16 MB tables) has an uncounted capacity rung between L2 and DRAM

- **Mechanism:** Reverse engineering (EXAM, ACM AsiaCCS 2025 / arXiv:2504.13385;
  SLAC, arXiv:2608.09075) established for M-series: the SLC is shared across
  CPU clusters *and the GPU*, is **not inclusive of the CPU caches — a line
  resides in the L2 XOR the SLC**, moving to the SLC only on L2 eviction.
  SLC capacity scales with SKU (order 24 MB on M1 Pro, 48 MB on M1 Max).
  Consequence: on the M-series machines where every campaign batch/latency
  experiment ran, a 16 MB table sits **at or above the 12–16 MB L2 but well
  inside SLC capacity** — the "DRAM-resident 16 MB" arm of the batch-decoupling
  ladder and parts of the 110 ns/hop anchor may have been sampling SLC hits,
  not DRAM. The same 16 MB table on Zen 4 is L3-resident (32 MB L3, 9.8 ns
  hits). Two machines, same experiment size, different *rungs* — the
  cross-machine comparisons the campaign books are regime-mismatched unless
  the SLC rung is priced.
- **Single-core judgment:** fully single-core-relevant — this is a capacity/
  topology fact, not parallelism. The GPU sharing adds a second hazard: an
  exclusive cache shared with a GPU means GPU traffic can evict a CPU line
  entirely off the CPU-visible hierarchy; tail-latency work on M-series
  inherits this as noise no CPU-side pinning fixes.
- **Novelty:** no DB entry, no ρ-cycle audit, and no walk-share audit lists
  the SLC as a residency rung; mem2 (DRAM side) and mem1 (walk side) both
  stop at "DRAM". This is the third conflation channel in the campaign's
  latency accounting, and the cheapest one to close.
- **Evidence:** [ACADEMIC, RE on production silicon]: EXAM, arXiv:2504.13385 (exclusivity, capacity, measurable SLC-hit thresholds) → SLAC, arXiv:2608.09075 (CPU↔GPU SLC sharing); EXAM ACM DOI 10.1145/3708821.3710844. The ladder/anchor numbers it re-prices are ours [MEASURED]: 11.6/13.8/18.2× at 1/4/16 MB, 14.8× at "true DRAM".
- **Band (honest):** not a speedup — a *correction channel*. If a 16 MB M-series working set is SLC-resident at (unmeasured, plausibly 30–60 ns-class) latency vs 110 ns DRAM, then measured "DRAM-regime" gains on M-series are **understated** by up to ~2× for the true-DRAM band, and composed portfolios must re-price the DRAM-regime CI low end (the rt-c5 caveat) *upward* on M-series and *separately* on Zen 4 (where 16 MB is L3-resident and true DRAM needs >32 MB tables).
- **Cheapest falsifier (½ day, no PMU needed — kperf stays unblocked-irrelevant):** latency-plateau sweep on the campaign's M-series machine at table sizes 8/12/16/24/32/48/64 MB; a distinct plateau between the L2 rung and the ~110 ns rung is the SLC. Kill: plateaus jump straight from L2 to ~DRAM — then the campaign's DRAM anchor stands as booked and this entry becomes a negative.

### P7M6-4 — "Cache-to-cache" is not a cheap tier on Apple: measured cross-cluster transfer (~145 ns) is *worse than DRAM*; the latency source a post-preemption probe pays is topology, not silicon

- **Mechanism:** Measured core-to-core latency on M1/M2 (nviennot
  core-to-core-latency): intra-cluster P↔P ≈ 38–40 ns, E-cluster ≈ 53 ns;
  **cross-cluster ≈ 145 ns** — the same order as, and per the 7-cpu ladder
  above *above*, local DRAM-class latencies. With the SLC exclusive (P7M6-3),
  a line left in the E-cluster's L2 when the scheduler moves our single
  thread to a P-core must be fetched across the fabric at ~145 ns-class cost
  — a **cold miss worse than DRAM-cold**. On Zen 4 the analogous source is
  intra-CCX L3 (all 8 slices reachable by the core; latency ≈ L3 hit) and
  cross-CCX/cross-CCD fabric transfers, which a pinned single-thread process
  only meets via OS noise.
- **Single-core judgment:** the campaign is single-core, but the *OS is not*:
  E-core balancing, App Nap/QoS class, and timer coalescing can silently place
  the thread on the wrong cluster mid-episode, converting an in-cache episode
  into a ~145 ns/hop episode. The layout lever here is not data layout but
  **thread placement policy**: pin to the P-cluster (macOS thread affinity
  API), fix QoS, and the tail of every measured episode changes class.
- **Novelty:** FINDINGS_MAP's OS-noise discussion (D8-OS2 kernel threads
  sharing the core) covers CPU sharing, never the *cross-cluster residency
  cost*; the 145 ns datum and its "worse than DRAM" framing are absent.
- **Evidence:** [MEASURED, third-party tool, public README]: https://github.com/nviennot/core-to-core-latency (M1/M2 cluster table); corroborating hierarchy: EXAM (cluster topology), 7-cpu M1 ladder (pending retro-audit). Zen-side cross-CCX numbers: **not retrieved — dropped rather than estimated**; listed under Dropped.
- **Band:** for a single-threaded measured episode, E↔P migration mid-episode can cost **2–4× on the affected hops** (145 ns vs 40 ns intra / vs warm cache); end-to-end it is a tail/p99 lever and a *measurement-validity* lever (episodes straddling a migration must be discarded or pinned), plausibly ±5–15% on means if migrations land inside measured regions.
- **Cheapest falsifier (hours):** run the W2/T1 harness three ways on the M-series machine — default scheduling, QoS=user-initiated, full P-cluster affinity — n≥5 paired; a mean delta beyond EV-1 noise proves the channel; then audit existing raw CSVs for episodes whose wall-clock step discontinuities match a migration signature.

### P7M6-5 — The prefetch-vs-capacity boundary is a LADDER, not a line: a prefetch/batch schedule is only valid between two adjacent capacity boundaries — and both target platforms moved the boundaries in opposite directions

- **Mechanism:** Software prefetch (and its batch-decoupling generalization)
  buys latency hiding only while prefetched lines survive to use — i.e., while
  the *touched+prefetched footprint* fits the level being filled. Each
  capacity boundary (L2: 1 MB Zen 4 vs 12–16 MB Apple; SLLC: 32 MB Zen 4 vs
  SLC 24–48 MB-class; then DRAM) is a regime edge where the optimal
  distance/depth k re-tunes: below W_L2, prefetch is nearly worthless (hits
  are cheap, 2.6 ns Zen 4); between W_L2 and W_LLC it pays at the L2-miss
  rate; above W_LLC it pays only if the fill rate stays under DRAM bandwidth
  and the reliability semantics hold (P7M5-5: AMD *drops* overflowing
  prefetches, Intel *halts* — so the DRAM-regime schedule is
  reliability-shaped, not just distance-shaped). On Zen 4 the victim-L3/no-
  prefetch-into-L3 structure adds a wrinkle: software prefetch pollutes L2
  (P7M4-8), and its victims *then* populate L3 — so prefetch-side pollution
  management on Zen 4 is L2-sized, not L3-sized. The campaign's own measured
  anchors already trace this ladder (batch decoupling 11.6×→13.8×→18.2× as
  tables cross 1/4/16 MB; Law-2 exception E1's k≥4 peak k=16 on dependent
  streams); what was missing is the statement that **each of those k-optima
  is valid only inside its rung** and must be re-measured at the next
  boundary, on each platform, because the boundaries sit at different sizes.
- **Single-core judgment:** fully. Band honesty: this entry *bounds* others —
  any composed portfolio quoting a batch/prefetch k outside the rung it was
  measured in is in violation of the honest-expected-band rule (no
  multiplying a latency win into a capacity regime that voids it).
- **Novelty:** Lee & Moon TACO'12 (in DB, D3M4/P7M4-8) classified *when
  prefetching works* by pattern; P7M5-5 covered reliability; L7 split
  latency-bound from throughput-bound; the **capacity-ladder formulation with
  per-platform boundary sizes** and its Zen victim-L3 wrinkle is new.
- **Evidence:** [MODEL grounded in MEASURED anchors]: boundary sizes from chipsandcheese Zen-4 Part 2 + 7-cpu/EXAM (Apple); schedule-sensitivity from our own 11.6/13.8/18.2× and E1 measurements; reliability asymmetry from Mahling et al., DaMoN 2025 (https://dl.acm.org/doi/10.1145/3736227.3736231 — up to 2.6–2.8× when reliability matters, 2.5× slowdowns when it is wrong, T0/NTA-only portability recommendation).
- **Band:** predictive rule, 0× standalone; violation cost in composed estimates: up to the full batch multiplier (~14×) being booked in a regime where it measures ~1× (cf. C3's hugepage×batch-32 ~1.2× collapse — the same law seen from the capacity side).
- **Cheapest falsifier (1 day):** take the E1 successor-prefetch schedule (peak k=16) and re-measure it at table sizes 0.5/2/8/32/64 MB on both platforms; kill if the k-optimum is stable across the L2 boundary on either platform (ladder model wrong) — expect instead a monotone shift of optimal k with the boundary.

### P7M6-6 — Hierarchy-shaped layout rules: node size = f(target level), join fanout = f(local L2) — the two platforms differ ~12× in the L2 rung, so "tuned" layouts imported from x86 servers are mistuned by construction on one or the other

- **Mechanism:** The classic cache-conscious result (node size matched to the
  level the structure must fit; pointer-free internal nodes) has a modern,
  measurable form: DaMoN 2023's distribution-aware B+-tree optimization and
  TUM's "B-Trees Are Back" both re-derive node sizing against *current*
  hierarchies (1 MB L2s, 32 MB L3s). On our two platforms the target rung
  differs ~12×: a KV/probe or index structure sized to be L2-resident is
  ~1 MB-class on Zen 4 but 12–16 MB-class on Apple — and the same holds for
  the build side of hash joins: radix-partition fanout should be chosen so
  partitions fit the *local* L2 (1 MB → high fanout, extra partitioning pass;
  12–16 MB → little or no partitioning, so the partitioning pass is pure
  overhead on Apple). Combined with P7M6-3/4, the rule generalizes: **fit the
  hot tier to the rung below the one the data naturally falls into** — L2-fit
  hot sets on Zen 4; L2-fit hot sets plus SLC-aware warm tiers on Apple, where
  the SLC (exclusive, GPU-shared) is a legitimately plan-able warm tier that
  no x86 design has.
- **Single-core judgment:** fully. **Band (honest):** node/fanout re-sizing is a
  constant-factor lever: ~1.1–1.4× on index/probe segments when the default
  (4 KB-page-era) sizing is replaced by rung-sized sizing; the *negative*
  half matters as much — importing x86-server partitioning fanouts to Apple
  wastes a full pass (bounded by the C4/C2 measurements' structure: partition
  cost ≈ one pass ≈ the same order as the join itself at these sizes), i.e.,
  **0.7–1.0× (a regression)** if the fanout is copied instead of re-derived.
- **Novelty:** the DB's layout lane (C5/C4, PreFix, learned-lookup) never
  parameterized structure sizing by target cache level per platform; the
  join-fanout×local-L2 rule is absent (Balkesen et al. VLDB'14-era fanout
  guidance assumes 256 KB–1 MB L2s).
- **Evidence:** [ACADEMIC + MODEL]: Kühn et al., "Towards Data-Based Cache Optimization of B+-Trees," DaMoN 2023, DOI 10.1145/3592980.3595316; Müller et al., "B-Trees Are Back" (TUM, https://www.cs.cit.tum.de/fileadmin/w00cfj/dis/papers/btrees-are-back.pdf); Lomet-era node-size classics (SIGMETRICS 2001 node-size study); fanout-to-L2 mapping is [MODEL] anchored on the campaign's C3 residency law.
- **Cheapest falsifier (1 day):** on both machines, run the C2 KV-probe kernel with node/chunk sizes {256 KB, 1 MB, 4 MB, 12 MB} × the C4 join with fanout sweep {64, 1 K, 4 K, 16 K}; kill the entry if end-to-end deltas stay inside EV-1 noise across sizes on either platform; expect a clear optimum near the local L2 boundary and a regression where an x86-derived fanout runs on Apple.

---

## Dropped (could not verify — disclosed, not logged as entries)

- **Apple SLC hit latency in ns:** no primary source in reach gave a defensible
  number (EXAM uses tick thresholds, not ns; the realworldtech M3 Max thread
  plateau reading was ambiguous between SLC and DRAM). Priced only as "between
  the L2 rung and DRAM" pending our own sweep (P7M6-3 falsifier).
- **Zen 4 L2 set-index bits (vs Zen 3's [15:6]∪[27:21]):** ZenLeak covers Zen
  3(+); no source retrieved confirmed bit-identical functions on Zen 4. Stated
  as lineage, not fact; the falsifier measures our actual Zen 4 part.
- **M2/M3/M4 exact cluster-L2 sizes (12 vs 16 vs 24 MB):** web synthesis gave
  contradictory tables (one claimed "24 MB L2 / 64 KB E-core L2" without a
  primary source); logged only the M1 12 MB figure (Anandtech-lineage, stable)
  and flagged the rest for the 7-cpu retro-audit.
- **Zen 4 cross-CCX/cross-CCD core-to-core latency:** not retrieved; refused
  to estimate. One session of the nviennot tool on our box closes it.
- **A specific Apple "L2 slice hash":** no source established an x86-style
  sliced/hash-indexed L2 inside an Apple cluster; the claim was *not made*.

## Cross-links into the campaign

- **P7M6-3 is the campaign's most consequential finding here:** every
  M-series-measured "DRAM-regime" number (the 110 ns/hop anchor, the 14.8×,
  the 18.2× at 16 MB, rt-c5's DRAM-regime caveat) needs an SLC-rung check
  before Phase-8 composition; it joins D8-OS-7 and the ρ-cycle trap as the
  third audit of our latency accounting.
- **P7M6-5 feeds E-Law2x/E1 directly:** the k=16 peak was measured in one
  regime; the ladder says where it must be re-measured (and that it will
  shift).
- **P7M6-6 feeds C4/C2 portfolio design** (fanout/node-size per platform) and
  the T3 pipeline (layout passes must read `sysctl`/CPUID, not constants).
- **P7M6-1's negative verdict** should be appended to the portfolio's
  do-not-book list alongside AMU-on-DRAM and slice-partitioning-on-one-core.
- **P7M6-4** gives the EV-1 harness a measurement-hygiene rule (affinity +
  migration-signature audit) cheaper than any counter work, kperf-unblocked
  or not.

## TOP-3 ranked findings for the 10×-single-core question

1. **P7M6-3 — The SLC rung: our M-series "DRAM-regime" anchor has an uncounted exclusive cache level between L2 and DRAM (line in L2 XOR SLC, GPU-shared, 24–48 MB-class).** Not a speedup — a correction channel that re-prices the campaign's DRAM-regime CIs, possibly *upward* on M-series and separately on Zen 4 (where 16 MB tables are L3-resident). Half a day, no PMU, kills or confirms the third conflation in our latency accounting. Highest value because every composed 10× claim inherits it.
2. **P7M6-5 — The prefetch/batch schedule is only valid between two adjacent capacity boundaries** (1 MB vs 12–16 MB L2; 32 MB L3 vs 24–48 MB SLC), with reliability semantics (AMD drop / Intel halt) shaping the DRAM-regime schedule. The formal honest-band rule for every batch/prefetch k the campaign has booked; explains C3's measured composition collapse from the capacity side.
3. **P7M6-6 — Rung-fitted layout: node size = f(target level), join fanout = f(local L2), ~12× apart between our platforms** — 1.1–1.4× on index/probe segments, and a measured-regression risk (0.7–1.0×) for x86-derived fanouts on Apple; the cheapest concrete layout lever this lane found, and the first SLC-aware warm-tier design rule.
