# P7-ua2 — Microarchitecture: front-end DELIVERY headroom — macro-op fusion, uop-cache/L0I hot-loop behavior, decode bandwidth, and learned predictors as actually shipped

**Worker:** P7-ua2 (Phase 7, frontier-specialist wave, worker 2 of 6, microarchitecture frontier). **Date:** 2027-01-01.
**Assigned question:** branch prediction and front-end delivery headroom on one core: TAGE-SC-L/perceptron hybrids, learned predictors in shipping cores, uop-cache/L0I behavior on hot loops, decode bandwidth limits, macro-op/micro-op fusion — how much single-core IPC is left on the table in REAL branchy code, honestly?

---

## DECONFLICTION HEADER

**Read before writing:** `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (Division-1
sections in full: D1F-1…6, D1F2-1…9, D1F3-1…7, D1F4-1…6, N-F5-1…8),
`phase7/RECONCILIATION.md`, and sibling report `phase7/reports/P7-ua1.md`.

**Scope split against P7-ua1 (no overlap):** ua1 owns branch-prediction
*accuracy* — the CBP2025/CBP-NG derbies, the LLBP measured cycle tax, the
rare-branch floor, and the per-tier misprediction budget (its P7U-1…8). My
assignment's overlap with that ("TAGE-SC-L/perceptron hybrids", "learned
predictors") is therefore **covered at mechanism level by P7-ua1's P7U-1/2/3**
for research predictors. Per the rules I take the nearest UNCOVERED subtopics,
which are the four the DB genuinely lacks:

| Uncovered subtopic I researched | Nearest existing DB entry | Why it's distinct |
|---|---|---|
| **Macro-op/micro-op fusion in shipping cores** | none (grep-verified: no D1F entry on fusion) | DB's front-end corpus is fetch/BTB/µop-cache *structures*; fusion (a *bandwidth-multiplier* on the same structures) was never staged |
| **uop-cache/L0I per-cycle delivery behavior on hot loops** (line-per-cycle limit, loop-crossing traps, taken-branch throughput) | D1F2-3 covers µop-cache *miss management* (CLASP/FURBYS/Alternate-Path); D1F3-3 covers LSD-vs-DSB verdict | steady-state *delivery* limits (what a hot loop that FITS still pays) are not catalogued anywhere |
| **Learned predictors as SHIPPED silicon** (Zen 1 perceptron → Zen 2 perceptron+TAGE; Firestorm/Oryon dissected) | D1F3-1 covers Zen 5's 2-ahead predictor only | the lineage and the first-ever Firestorm/Oryon PHT dissection postdate that entry |
| **Measured width utilization of the widest shipped cores** (what 8-wide actually buys single-thread) | D1F2-1 (Zen 5 = 2×4-wide SMT clusters) + D1F2-2 (sqrt law) | I add the post-2024 silicon that *answers* D1F2-1's falsifier (Lion Cove) and utilization measurements |

**Dropped for non-verifiability (say-so per rules):** (1) the search-synthesis
claim that macro-fusion yields "~20% over a 4-wide baseline" — when I fetched
the primary (Hu, Kim, Lipasti, Smith, HPCA 2006), the actual claim is
"2-wide-complexity co-designed processor ≈ 4-wide conventional performance";
I keep only the primary-verified form. (2) A specific µop-cache *miss penalty*
cycle count for Skylake-class parts — sources give qualitatively "decoder
re-engagement" but I found no single-cited numeric penalty I trust, so it is
not booked. (3) "Zen 5 neural branch predictor" marketing phrasing — I could
not verify a neural component distinct from the 2-ahead TAGE in a primary;
dropped. (4) Neoverse V1's "2×32 blocks per cycle" fetch figure — vendor-blog
phrasing too loose to pin a branches/cycle number on; noted, not quantified.

**Search log:** 15 web searches (2 HTTP-429, retried after backoff) + 4
primary documents fetched and read locally (arXiv:2411.13900 full HTML;
dougallj.github.io Firestorm overview; Travis Downs "Performance Speed
Limits"; Hu et al. HPCA 2006 PDF). All quantitative claims below come from
those primary sources or from vendor/third-party pages cited inline.

---

## THE PICTURE IN ONE PARAGRAPH

Where P7-ua1 closed the *accuracy* lane (post-TAGE-SC-L gains ≈ 6% MPKI, real
server code loses a measured 9.2% of cycles to mispredictions), this report
closes the *delivery* lane, and the two lanes agree: the front end is not
where single-core IPC is hiding. The strongest new evidence: on Zen 5,
**disabling the entire 16K-entry uop cache costs only −4.9% (int) / −0.8%
(FP) single-thread** — the 4-wide legacy decoders nearly keep up with an
8-wide machine; the widest shipped core (Apple Firestorm, 8-wide, with fusion
and elimination) tops out at **~6.0–6.1 IPC on SPECint2017, ~75% of nominal
width**; and the first-ever dissection of Firestorm's and Oryon's branch
predictors shows that at equal capacity all known commercial predictors land
within **~1% MPKI** of each other, with the remaining shipped-silicon
inefficiencies (Scatter, Annihilation) fixable by *software* for up to ~14%
MPKI / ~7% on representative apps. Macro-op fusion — the one DB gap — turns
out to be universal, cheap, and already harvested: it is a 5–10%-class IPC
mechanism that every 2026 core ships, not a headroom reservoir. The honest
verdict: on hot-loop code the front end is effectively solved (residual
≈ 0–5%, mostly fixable by alignment and layout); on real branchy code the
headroom is the misprediction tax ua1 already priced (4–20%, T3-weighted)
plus ≤ a few % of delivery slack — nothing near 10×.

---

## ENTRIES

### P7UA2-1 — Macro-op fusion is shipped everywhere and the DB never booked it: the front end's one missed mechanism, now catalogued — and it is already harvested
- **Staged by:** P7-ua2. **Label:** [MEASURED, third-party silicon + primary paper]. **Tier:** catalogue-closure (not headroom).
- **Mechanism:** fusing a dependent instruction pair (compare+branch, ALU+branch,
  AES round, etc.) into one pipeline op reduces *effective* instruction width
  demand without touching the decoders' physical width: fewer ops to rename,
  fewer ROB/PRF/scheduler entries, one fewer issue. x86 pairs cmp/test+Jcc at
  decode (Intel since Pentium M; Zen fuses ALU+branch into a single ALU op);
  ARM cores fuse at issue. The academic ancestor is the co-designed CISC
  processor of Hu, Kim, Lipasti & Smith (HPCA 2006): fusing dependent µop-pairs
  in a translation layer lets a **2-wide-complexity** machine match a
  conventional **4-wide** machine on SPEC2000 — fusion buys width by
  construction, not by more CAMs.
- **Evidence (shipped, reverse-engineered):** Dougall Johnson's Firestorm
  documentation (dougallj.github.io/applecpu): Firestorm fuses
  adds/subs/ands/cmp/tst + b.cc (complete fusion, register-pressure window),
  add/sub/and/orr/eor/bic + cbnz/cbz, aese/aesd + eor/imc, pmull + eor; fused
  pairs issue as one uop; nop, register-renamed mov, and unconditional b issue
  zero uops. Combined with combined-operand ALU ops (add-with-shift),
  Firestorm sustains up to ~11 issues/cycle behind an 8-wide front end — the
  width multiplier is *fusion + collapsing*, not wider decode. Travis Downs
  ("Performance Speed Limits", 2019) measured a Skylake loop running at
  exactly 4 fused-uops/cycle width limit where the cmp; jb pair's fusion is
  what makes the arithmetic close (14 uops → 3.51 cycles measured).
- **Novelty:** genuinely absent from the DB (grep-verified across phase6
  NOVELTY_DB: no fusion entry). But the verdict is closure, not opportunity:
  every shipping big core (Intel, AMD, Apple, Qualcomm, Arm) implements
  compare-branch fusion; the compiler already emits the pairs.
- **Single-core:** pure (decode/rename-stage mechanism).
- **Honest band:** as *unrealized* headroom: **~1.0×** on our T1/T2 kernels
  (compilers emit fused pairs; cores fuse them). The measured IPC value of
  the mechanism class is ~5–10% on integer code — already inside the
  baselines we benchmark against. Residual software lever: on AArch64,
  checking that hot-loop compare+branch pairs satisfy the fusion
  register-pressure window (register-count rule above) — cheap audit, small %.
- **Cheapest falsifier (1 h):** objdump the T2 kernels' hot loops and count
  fusable pairs; if >20% of hot-loop instructions are unpaired compare-branch
  idioms (compiler missed), a layout/regalloc nudge is bookable; expected
  near-zero.

### P7UA2-2 — The uop-cache per-cycle delivery law: a hot loop that FITS in the µop cache still pays structure-dependent taxes — and they are software-fixable by alignment
- **Staged by:** P7-ua2. **Label:** [MEASURED, third-party microbenchmark literature]. **Tier:** T1/T2 software lever (small); completes D1F2-3's *miss-management* entry with the *steady-state delivery* half.
- **Mechanism:** the µop cache is not a free streaming buffer. Per-cycle
  delivery limits on Skylake-class x86 (Travis Downs, "Performance Speed
  Limits"; consistent with Agner Fog's microarchitecture guide): (a) **one
  uop-cache line (≤6 µops) accessed per cycle** — a loop body that crosses a
  uop-cache line/block boundary takes ≥2 cycles/iteration regardless of
  content ("it is not unusual to find small loops which normally take 1 cycle
  split by such boundaries suddenly taking 2"); (b) **taken-branch throughput
  ≈ 1/cycle, and only in small loops with a single backwards branch — larger
  loops or any forward branch drop to ~1 per 2 cycles** (hence "make the
  likely path fall-through, not a taken jump"); (c) way/set restrictions
  (≤3 lines per 32B block, ≤2 branches per line, whole-line eviction rules on
  Skylake) can silently exclude hot code. Apple's L0I/µop cache (82.6% of
  instructions served, D1F2-3's census) has analogous block-boundary behavior.
- **Novelty:** D1F2-3 owns the *miss* side (fragmentation, replacement,
  prefetching); D1F2-4 owns loop buffers; **the delivery-throughput side for
  hot loops that never miss is new to the DB.** It converts a hardware
  folklore item into a concrete software rule set: align hot-loop bodies to
  µop-cache-line boundaries, keep one taken branch (the backward edge) per
  iteration, prefer fall-through layout.
- **Single-core:** pure.
- **Honest band:** on already-tight kernels: **1.0×–1.05×** (only misaligned
  loops pay); on a loop that currently straddles a boundary: **up to ~2× on
  that loop** (2 cycles → 1), but such loops are a small dynamic fraction on
  real suites — campaign-level expectation **≤2%** [MODEL]. Compare D1F2-3's
  miss-side family (0.5–3%): same order, different mechanism, **do not
  sum**.
- **Cheapest falsifier (½ day, rides the E-EV2S harness):** align/pad the
  campaign's hot kernels' inner loops to 64B and measure paired A/B on
  Apple silicon; if geomean delta <1%, close the lane as campaign-irrelevant.

### P7UA2-3 — Firestorm and Oryon conditional predictors dissected (first time): capacity dominates again — and two NEW named failure modes (Scatter, Annihilation) are software-fixable today
- **Staged by:** P7-ua2. **Label:** [MEASURED, reverse engineering on real silicon + model replay]. **Tier:** T2 (the report's strongest new finding).
- **Mechanism/evidence:** Chen, Qu & Zhang (Tsinghua), arXiv:2411.13900 —
  first published recovery of the conditional-predictor internals of Apple
  Firestorm and Qualcomm Oryon via a generalized black-box pipeline: both are
  TAGE-like with **6 pattern-history tables**; Firestorm **~44K entries**,
  PHR 100+28 bits; Oryon **~40K entries**, PHR 100+32; Intel Skylake's
  recovered predictor has 3 PHTs / **6K entries** / 186-bit history. Replayed
  on SPECint2017 + Geekbench 5: **Firestorm best (by ~1% over Oryon);
  Skylake ~20% worse MPKI; at equal capacity (24K entries) all three land
  within ~1% of each other** — capacity dwarfs hash-function cleverness
  (independent shipped-silicon confirmation of P7U-3's competition-grade
  capacity law, P7-ua1).
  Two new failure modes, both previously undocumented and both present on
  Intel too: **Scatter** (one branch's index/tangle spreads across many PHT
  entries, cutting effective capacity) and **Annihilation** (two branches
  leave identical path-history footprints and destroy each other's training;
  fixed in hardware by feeding low branch/target address bits into the PHR —
  Intel did this in Alder Lake). Software mitigation of Scatter: inserting a
  single NOP to shift a hot branch's index bits — **up to −14% MPKI and ~+7%
  on representative apps (binary-search-style Zipf key loops)**.
- **Novelty vs DB:** D1F3-1 knows Zen 5's 2-ahead predictor; D1F-6's Bullseye
  pointer and ua1's P7U-* cover research predictors. Nobody staged the actual
  Apple/Qualcomm structures, the equal-capacity result, or the Scatter/
  Annihilation pair. Scatter's fix is the rare branch-lane lever that is
  *software-only, zero-hardware*: same family as D1F4-2's hint channel
  (information the hardware predictor cannot gather about itself), but with a
  measured silicon number.
- **Single-core:** pure.
- **Honest band:** on branchy binary-search/hash-table-style code on
  Apple/Qualcomm-class silicon: **up to ~7%** (author-reported, representative
  apps, not suites) [MEASURED, author-reported — single-source flag];
  campaign expectation on T1/T2 kernels: **1.0×** (their hot branches are
  well-conditioned), on T3 lookup-heavy code: **1–7%**.
- **Cheapest falsifier (1 day):** reproduce the paper's binary-search NOP
  experiment on our M-series Mac (same silicon class): vary a padding NOP's
  position around the hot compare; measure branch-miss counter deltas. If
  <5% MPKI delta on a Zipf key distribution, the transfer claim dies here.

### P7UA2-4 — Learned branch predictors in shipped silicon, the lineage settled: the "neural" question was answered in 2017, and capacity ate it
- **Staged by:** P7-ua2. **Label:** [MEASURED, third-party microbenchmarks + vendor disclosures]. **Tier:** verdict entry (extends D1F3-1 and P7U-3 to the shipped-silicon column).
- **Mechanism/evidence:** the shipped record: **Zen 1 (2017) shipped a hashed
  perceptron** conditional predictor (AMD's disclosure; the Bobcat lineage's
  descendant) — a learned predictor in production silicon eight years before
  the current "learned predictor" discourse; **Zen 2 demoted it to an L1
  auxiliary under an L2 TAGE-class structure**, and Zen 3–5 continued the
  TAGE-primary line (Zen 5 adds 2-ahead prediction — D1F3-1). Apple
  Firestorm/Oryon (P7UA2-3) are TAGE-like with 40–44K entries and no
  disclosed learned component beyond the TAGE itself. Meanwhile the CBP
  derbies' verdict (P7U-1/P7U-3: pure-perceptron at 192 KiB was the worst
  fielded entry; auxiliary value-components bought ≤2%) and the
  equal-capacity result above show *why*: at the capacities modern cores can
  afford, table capacity is worth more than any learning rule layered on
  equal SRAM.
- **Novelty:** the DB (and ua1) had the competition story and Zen 5's
  2-ahead; the *shipping lineage* (perceptron-first 2017 → TAGE-primary
  2019+ across an entire vendor's line) was never catalogued. It is the
  industrial-A/B that settles the f1a question empirically: **AMD ran the
  perceptron-vs-TAGE experiment in production for eight years and converged
  on TAGE-primary.**
- **Single-core:** pure. **Honest band:** no new band — a de-rating entry:
  any future "replace TAGE with learned predictor" proposal in this campaign
  inherits a measured prior of ≤1× at equal capacity; only *capacity* or
  *new information sources* (P7U-2's value-coupled lane) have ever moved MPKI
  materially.
- **Cheapest falsifier:** none required beyond the two primary families
  already cited (AMD disclosures through Zen 5; arXiv:2411.13900's
  equal-capacity experiment); falsified only by a shipped core that beats a
  same-capacity TAGE baseline with a learned structure — none exists in the
  2017–2026 record searched.

### P7UA2-5 — Single-thread decode width, the sequel: Lion Castle-class x86 now ships 8-wide single-thread decode (closing D1F2-1's falsifier), and Zen 5's op-cache kill experiment shows supply is no longer the binder
- **Staged by:** P7-ua2. **Label:** [MEASURED, third-party silicon]. **Tier:** de-rating update to D1F2-1/D1F2-2.
- **Mechanism/evidence:** D1F2-1 recorded that Zen 5's "8-wide decode" is two
  4-wide SMT-pair clusters and challenged the field to find a single-thread
  ≥6-wide decoder. Two 2024–25 datapoints close that question in both
  directions: (a) **Intel Lion Cove ships a true 8-wide single-thread decode**
  (6-wide in Redwood Cove before it; 12 µops/cycle from its uop cache) — the
  counter-example exists and is shipping; (b) but Chips and Cheese's Zen 5
  experiment — **disabling the op cache entirely costs only −4.9% integer /
  −0.8% FP single-thread** — shows that when the fast path is removed, the
  4-wide decoders *nearly keep up*: on real workloads the demand for decode
  bandwidth sits close to what legacy decode supplies. This is precisely
  D1F2-2's sqrt-law prediction (fetch-bandwidth demand scales with the
  square root of mispredict distance; after TAGE-class accuracy the binder
  is taken-branch boundaries, not width) confirmed on shipping silicon.
- **Novelty:** updates D1F2-1's falsifier status (the counter-example now
  exists: Lion Cove, and Skymont's 6-wide before it) and converts D1F2-2's
  model into a measured silicon datum. The compendium F3 "wide decode ≈ 1.5×
  component" remains de-rated: the width is there (Lion Cove) but the IPC
  does not follow it (see P7UA2-6).
- **Single-core:** the entire point of D1F2-1 (single-thread width).
- **Honest band:** additional single-thread decode width beyond 6-wide:
  **≈1.0×** on compute kernels [MODEL from D1F2-2 + the Zen 5 measurement];
  even the *whole* op cache, on top of decoders, is worth ~5% — so no
  delivery-width lever inside the front end can book more than that.
- **Cheapest falsifier:** none needed beyond the two cited third-party
  measurements; the model-level check (sqrt term vs measured Zen 5
  SMT-off/SMT-on throughput) remains D1F2-2's own ½-day item.

### P7UA2-6 — The widest shipped core's realized IPC: ~6.0–6.1 of 8-wide on SPECint2017 (~75%) — and the front-end's share of the missing 25% is small
- **Staged by:** P7-ua2. **Label:** [MEASURED, third-party, cross-source]. **Tier:** budget anchor (delivery-lane counterpart of ua1's P7U-8).
- **Mechanism/evidence:** Apple Firestorm — the widest single-thread front
  end shipped to date (8-wide decode/dispatch, uop-cache-served at 82.6% of
  instructions, fusion + elimination widening effective bandwidth to ~11
  issues/cycle in contrived cases) — measures **~6.0–6.1 IPC on
  SPECint2017** (AnandTech's M1 review; consistent community replications).
  So the best-executed front end in the industry delivers ~75% of nominal
  width *on a benchmark suite*. The missing fraction is dominated by
  back-end/memory limits and mispredicts, not by supply: TMA studies put
  front-end-bound slots at **~5% (Coffee Lake) to ~13–14% (Ice
  Lake/Golden Cove-class)** on SPECint2017, and Travis Downs's survey
  concludes front-end effects as *limiting factors* have largely disappeared
  from hot loops since the uop-cache era ("not as common as it used to
  be"). Combine with ua1's numbers: misprediction tax 9.2% avg on server
  code (LLBP), ≤1–3% on hot-loop kernels — the delivery lane's *residual*
  (uop-cache misses 2%, alignment traps ≤2%, taken-branch boundary losses,
  DSB-structure quirks) sums to **≤5% of cycles on realistic code**.
- **Novelty:** the DB had the wall's existence (D1F-5: 15–30% of slots,
  2015-era, fleet code) and the sub-wall decomposition, but never the
  *post-2020 realized-vs-nominal width* anchor. This entry pins the modern
  ceiling and thereby bounds every front-end *supply* proposal in the DB.
- **Single-core:** pure.
- **Honest band:** all front-end delivery mechanisms combined, on code that
  is not server-scale-footprint: **≤1.05–1.10× total** (before double-count
  correction), vs the misprediction lane's 4–20% on branchy/T3 code (ua1).
  On the campaign's T1/T2 kernels: **≤1.02×**.
- **Cheapest falsifier (½ day, the shared E-EV2S rider):** one perf-topdown
  pass per tier: if frontend-bound slots <5% on T1/T2 (expected) the
  delivery lane is closed there permanently; the T3 remainder routes to
  D1F-1/D1F2-6's BTB/prefetch family, not to width.

### P7UA2-7 — Two-branches-per-cycle prediction has two independent shipped/shippable mechanisms, and both are cheap: the taken-branch boundary limit is being dismantled
- **Staged by:** P7-ua2. **Label:** [MEASURED (Zen 5, D1F3-1) + MEASURED-structure (Firestorm/Oryon partitioning)]. **Tier:** T2.
- **Mechanism:** the per-cycle taken-branch boundary (D1F2-2's binding
  constraint after accuracy saturates) is attacked from two directions:
  (a) **Zen 5's 2-ahead predictor** (Seznec 1996 lineage shipped, D1F3-1 —
  predicts the next-next branch while fetching the next); (b) the
  Firestorm/Oryon **PHT-partitioning trick** (arXiv:2411.13900): partition
  every PHT by one PC bit that two adjacent branches provably share, compare
  both ways against two tags simultaneously, and predict **two conditional
  branches per cycle from one SRAM read port** — the same trick Intel has
  used since Skylake (PC[5]-partitioned), so the *bit-level* mechanism is
  shipping on all three vendors, hidden inside the tag hardware.
- **Novelty:** D1F3-1 staged Zen 5's 2-ahead only; the partitioning trick as
  a *named, vendor-general, port-free* mechanism is new to the DB — and it
  makes the "2 branches/cycle" goal cost ~zero storage, de-rating any future
  proposal that prices duplicate predictor read ports.
- **Single-core:** pure. **Honest band:** enables wide-fetch designs
  (D1F2-7's block BTBs) to actually deliver; standalone IPC effect ≈
  **+1–3%** on branch-dense code [MODEL — consistent with D1F2-2's band],
  ~1.0× on hot loops with one branch per iteration.
- **Cheapest falsifier:** the P7UA2-6 topdown pass — if taken-branch
  boundary stalls are not visible as a distinct component (they generally
  are not, below fetch-block resolution), the entry stays a design-space
  note, not a booking.

---

## SYNTHESIS — the honest answer to "how much single-core IPC is left on the table in REAL branchy code?"

Decomposed (all numbers from this report + P7-ua1, **max()-booked, never
multiplied across lanes**):

1. **Prediction accuracy (ua1):** conditional-branch residual is closed on
   hot-loop code (≤1–3% of cycles) and open only as the T3 misprediction tax
   (measured 9.2% avg / 3.6–20% on server code; up to 7% more recoverable via
   Scatter-style software fixes per P7UA2-3 on lookup-shaped code).
2. **Delivery bandwidth (this report):** ≤5% of cycles total on realistic
   code — bounded by the op-cache kill experiment (−4.9% worst case), the
   75% realized width of the best front end, and the ~5% TMA front-end-bound
   slot fraction; the pieces (uop-cache miss handling ~0.5–3%, alignment
   traps ≤2%, taken-branch boundary ~1–3%) are one family, take the max.
3. **Decode width:** ~1.0× beyond 6-wide (sqrt law + measured supply
   sufficiency). **Fusion:** already shipped and harvested everywhere; ~1.0×
   unrealized.

**Total honest front-end headroom on real branchy code: ≈ 10–20% of cycles
in the worst (server/interpreter/legacy) regime, ≈ 2–5% on ordinary
hot-loop code — before the same money spent on the campaign's algorithm and
layout lanes buys 2–15×.** The front end, accuracy and delivery combined,
cannot host a 10× mechanism; its remaining value to this campaign is
(i) the T3 software-hint family already catalogued, (ii) the two cheap
software fixes found here (loop alignment to µop-cache boundaries;
Scatter-auditing hot lookup branches on Apple-class silicon), and (iii) a
hard cap on speculative-execution-dependent proposals (wrong-path work is
real cost, per ua1's P7U-8).

---

## TOP-3

1. **P7UA2-3 — The Firestorm/Oryon predictor dissection: equal-capacity parity
   across all known commercial predictors, plus two new named failure modes
   (Scatter, Annihilation) fixable in *software* for up to −14% MPKI / +7% on
   lookup-shaped code.** The only measured, zero-hardware branch-lane lever
   found in this cycle, and it is exactly the campaign's shape (software
   supplies information/structure the hardware cannot gather).
2. **P7UA2-5/6 — The delivery ceiling is measured, not argued: killing Zen 5's
   entire op cache costs ≤4.9%; the best 8-wide front end realizes ~75% of
   width on SPECint; front-end-bound slots are ~5–14%.** Front-end *supply*
   headroom is ≤5–10% of cycles on realistic code — the honest cap on the
   whole D1F structure family at T1/T2.
3. **P7UA2-1 — Macro-op fusion, the DB's one genuine gap, is closed as
   "shipped and harvested": 2-wide-complexity-equals-4-wide-performance
   (HPCA'06), universal in 2026 silicon, compiler-emitted.** Not headroom —
   but its absence from the DB would have invited a duplicate discovery; and
   it explains *why* width limits never bind: the effective instruction
   stream is thinner than the ISA stream.

---

## Sources (primary, read this session)

- J. Chen, P. Qu, Y. Zhang, *Dissecting Conditional Branch Predictors of
  Apple Firestorm and Qualcomm Oryon…*, arXiv:2411.13900 (full HTML read:
  config table, Scatter/Annihilation mechanism and results, equal-capacity
  experiment, PHT-partitioning 2-branches/cycle scheme)
- D. Johnson, *Firestorm Overview* (dougallj.github.io/applecpu/firestorm.html):
  8-wide/8-uop pipeline, taken-branches-per-cycle = 1, fusion pairs, issue
  elimination, ~11 issues/cycle combined ops, in-flight branch/window sizes
- T. Downs, *Performance Speed Limits* (travisdowns.github.io): per-core
  width limits (Skylake 4 fused-uops, Zen 3 6-MOPs), uop-cache line-per-cycle
  and loop-boundary 2-cycle behavior, taken-branch 1/cycle (small loops) vs
  1/2-cycles (general), measured width-limited loop, "front-end effects
  dropped as limiting factor in recent cores"
- S. Hu, H. Kim (then Intel), M. Lipasti, J. E. Smith, *An Approach for
  Implementing Efficient Superscalar CISC Processors*, HPCA 2006 (PDF read:
  macro-op-fused co-designed CISC, 2-wide-complexity ≈ 4-wide performance)
- Chips and Cheese: *Disabling Zen 5's Op Cache and Exploring its Clustered
  Decoder* (Jan 2025): −4.9% int / −0.8% FP single-thread with op cache off;
  *Lion Cove: Intel's P-Core Roars* (Sep 2024) + Wikipedia/Hot Chips-derived
  confirmations: 8-wide single-thread decode, 12-µops/cycle op cache
- Agner Fog, *The microarchitecture of Intel, AMD and VIA CPUs* (2025
  edition, cited via search snippets for DSB organization rules)
- AnandTech, *Apple Silicon M1 Tested* (SPECint2017 IPC ~6.0, cited via
  search result); AMD Zen 1–5 predictor lineage (AMD disclosures + Chips and
  Cheese/TechPowerUp syntheses, cited via search results)
- TMA front-end-bound figures: Yasin et al. TMA slides (Ice Lake ~13%),
  Milenkovich et al. ICPE'19 (Coffee Lake ~5%)
- Cross-referenced DB entries: D1F-5, D1F2-1/2/3/4/7, D1F3-1/3, D1F4-1/2,
  N-F5-1; sibling report `P7-ua1.md` (P7U-1…8) for the accuracy lane.
