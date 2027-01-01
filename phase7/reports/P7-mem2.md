# P7-mem2 — Memory: the DRAM-side and memory-controller levers for one core

**Worker:** P7-mem2 (Phase 7 wave 1, frontier: Memory — worker 2, DRAM-side /
memory-controller lane).
**Date:** 2027-01-01.
**Mission:** bank-group/row-buffer-aware layout, refresh-aware scheduling
effects, memory-controller fairness/queueing for a single core, open-page vs
close-page policy effects on pointer-chasing vs streaming, and
software-visible DRAM topology exploitation. Honest single-core bands only.

---

## Deconfliction header

**Inputs read first:** `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (skimmed
headings; read in full: R9–R12, D4S3-01/02/07, D3M3-1/4/6/7/8, D8-OS-7,
D3M2-5), `phase7/RECONCILIATION.md`, and the frontier's worker-1 report
`phase7/reports/P7-mem1.md` (page-walk lane — fully disjoint from this one;
shared harnesses referenced, nothing re-researched).

**Already catalogued — NOT re-logged here (cross-referenced only):**

| Existing entry | Coverage | Relation to this report |
|---|---|---|
| R10 (d3-mem5) | DRAM refresh family; ~2–5% avg, ~350–890 ns tail spikes; claims "**no software lever**", 1.02–1.05× from elimination [MODEL] | P7M2-3 **stresses this claim** with measured refresh-aware co-designs |
| R11 (d3-mem5) | tFAW/tRRD activation-rate ceiling as β(I) candidate; page/bank-bucketed index ordering 1.1–1.2× [MODEL] | P7M2-1 adds the **tCCD_L bank-group term** R11 does not model |
| R12 (d3-mem5) | Row-buffer conflict = third term of per-hop decomposition; hit ~12–15 ns vs miss ~35–45 ns; "quote distributions, never constants" | P7M2-2 prices the **controller page-policy axis** R12 leaves open |
| D4S3-07 (d4-semi3) | MC scheduling for one thread: row-hit-first (FR-FCFS), PADC, writeback drain, 1.05–1.20× | P7M2-4's queueing model explains **when** that band applies; no re-booking |
| D4S3-01/02 | DRAM latency anatomy, 17–55% timing margin, RLDRAM path | Hardware floor; this report is the controller/topology side |
| D3M3-1 (EMC) | Migrating dependent misses into the controller (ISCA'16) | Hardware speculation; P7M2-4 is the software-side queueing image |
| D8-OS-7, D3M2-5, P7M1-* | Walk/TLB lane (worker 1) | Untouched here |
| C3-1 (phase6) | hugepage×batch composition; **fixed physical placement** lesson | P7M2-5 makes "fixed placement" *calibratable* |
| D3M4-1/2/4 | Prefetch-distance theory and production constants | Orthogonal (core-side pacing); P7M2-4 prices the DRAM side of the same window |

**What this report adds (genuinely new, grep-verified absent from phase4/5/6
DBs and P7-mem1):** the bank-group tCCD_S/tCCD_L axis (nothing in the DB
mentions bank groups or tCCD at all), the controller page-policy axis
(open/close/hybrid — absent), the refresh-aware-scheduling literature that
contradicts R10's "no software lever" wording (absent), a single-core
queueing model of the controller as a self-inflicted-load resource (absent),
userspace address-mapping recovery as a benign calibration tool (absent —
only ever cited as a Rowhammer-attack step), and the BPU diagnostic
(absent).

**Search log (12 web searches, all returned):**
1. bank-group-aware memory controller scheduling DDR4 tCCD_S measured
2. close-page vs open-page policy random-access workloads measured
3. refresh-aware scheduling software avoid refresh spikes single core
4. DRAM address-mapping reverse engineering userspace (DRAMDig / DRAMA++)
5. HAPPY hybrid page policy results
6. BankSpreader / flexible interleaving BLP single-core
7. Tang et al. MICRO'16 BLP-for-irregular results
8. DDR5 bank-group utilization / BPU measured study
9. DRAM latency under load, self-interference, MLP queueing
10. bank-group-aware index ordering scatter/gather measured
11. Eyerman–Heirman DRAM bandwidth/latency stacks
12. huge-page physical placement / bank-interleave alignment / page coloring
Plus primary-PDF hits: ASPLOS'17 refresh-aware co-design (jbk5155.github.io),
Tang MICRO'16 (author page), Eyerman'22 (heirman.net), HAPPY (arXiv
1509.03740).

---

## Entries

### P7M2-1 — Bank-group parallelism has a SECOND, faster timing constant (tCCD_S) that software ordering can bank — and the DB has never modeled it

- **Mechanism:** DDR4/DDR5 organize banks into bank groups (DDR4 x8: 4
  groups × 4 banks; DDR5: 8 groups × 4 banks). Back-to-back column commands
  to **different** bank groups pay tCCD_S (~4 clocks); commands to the
  **same** bank group pay tCCD_L (~1–2 clocks more, data-rate-dependent)
  [SPEC-level datasheet class, corroborated by vendor/technical sources]. A
  burst of batched gathers that happens to land k-deep inside one bank group
  is column-throughput-throttled at tCCD_L even though all banks are
  distinct — a self-inflicted slowdown invisible to any bank-level analysis.
  BLP = banks × bank-groups, and the Tang et al. MICRO'16 line
  ("Improving Bank-Level Parallelism for Irregular Applications") shows
  reordering/shaping irregular access streams to raise BLP measurably helps
  real systems: **+46.8% average BLP, −18.3% average execution time** on
  eight irregular programs [ACADEMIC, author-reported, simulator + real
  multicore platform; single-core reading derived]. This **sharpens R11**:
  the activation-rate ceiling (tFAW/tRRD) is not the only burst-time
  constant; the column-rate ceiling has the same software-reachable
  structure, and the two must be ordered around jointly (spread across bank
  groups first, then across banks inside the group).
- **Novelty:** new. "Bank group", "tCCD_S", "tCCD_L" appear nowhere in the
  DB. R11 owns bank-level ordering; this adds the group-level constraint
  R11's ordering recipe would silently violate (page-bucketed indices
  *concentrate* within one bank group if the bucket granularity straddles
  the group bits — the exact anti-pattern).
- **Evidence class:** timing structure [SPEC-level]; the reordering payoff
  [ACADEMIC, author-reported (Tang MICRO'16), not independently verified];
  the software ordering form on shipping x86 [SPECULATIVE — derived].
- **Single-core judgment:** fully compliant — a burst from one core
  self-collides at the column rate exactly as at the activation rate
  (R11's own framing: the ceiling binds one core's MLP harder than 16
  cores').
- **Honest band:** [MODEL, bounded by the same logic as R11's 1.1–1.2×]
  **1.03–1.12×** on DRAM-resident batched gathers/scatters with batch
  k ≥ 8; ~1.0× on unbatched pointer chases (one outstanding access — no
  column-rate collision possible) and ~1.0× in-cache. **Do not compose
  multiplicatively with R11's 1.1–1.2×** — they are the same lever seen at
  two timing constants; book max(), then measure the joint ordering.
- **Cheapest falsifier (1 day, rides R11's already-designed rig):** R11's
  batch-16 gather, four orderings instead of three — program order /
  page-bucketed / bank-strided / **bank-group-interleaved** — at fixed
  physical placement. If group-interleaved ≤ bank-strided by <3%, the
  tCCD_L term is not binding on our silicon's timing config; either way the
  β(I) decomposition gains a term. (Machines with 2-channel DDR5 SO-DIMMs
  are the interesting case: 8 groups, fine interleave bits.)

### P7M2-2 — Open-page vs close-page: the controller's row policy is a per-workload-shape guardrail worth ~1.1–1.3× *if mismatched* — and pointer-chasing is the shape that gets hurt by the default

- **Mechanism:** an open-page controller leaves the activated row open,
  hoping for row hits; a close-page controller precharges after each access.
  Per R12's decomposition, a row hit costs ~12–15 ns vs ~35–45 ns for a
  miss (precharge+activate serialized). On a **streaming/row-reuse** shape,
  open-page converts most accesses to hits; on a **random pointer chase**
  (distinct row per hop, Sattolo-corrected so even revisits are separated in
  time), open-page buys nothing and close-page eliminates the wasted open
  row that blocks the next unrelated access to that bank. Hybrid/adaptive
  policies are established: Intel's Adaptive Open Page (AOP) ships in
  commodity IMCs, and HAPPY (Ghasempour, Jaleel, Garside, Luján,
  arXiv:1509.03740) shows per-row 2-bit counters selecting open/close
  dynamically with **5× (64 GB) to 40× (512 GB) hardware-overhead reduction**
  vs per-row hybrid tracking at maintained-or-better performance
  [ACADEMIC]. The policy is set in firmware/BIOS or adaptively in the IMC —
  **software on one core cannot select it**, but software *does* control
  the row-hit rate that decides which policy is right (placement + ordering
  — R12's owned levers).
- **Novelty:** new axis for the DB. The per-access spread is catalogued
  (R12) but the *policy choice* and its workload-shape dependence are not.
  For a pointer-chasing benchmark on a box with an aggressive open-page
  default, the measured 110 ns/hop anchor carries a policy-mismatch tax
  that no DB entry accounts for.
- **Evidence class:** per-access spread [ACADEMIC/MEASURED-class, already in
  R12]; the hybrid-policy mechanism and overhead figures [ACADEMIC, HAPPY];
  the single-core mismatch tax [MODEL from R12's measured spread].
- **Single-core judgment:** fully compliant — the policy's beneficiary is
  precisely the single-thread random-access stream (close-page) vs the
  single-thread sequential scan (open-page); no sharing anywhere.
- **Honest band:** [MODEL] **1.1–1.3×** average hop-time spread between a
  well-matched and badly-matched policy on the same workload (bounded by
  R12's 2.5–3× hit/miss spread times plausible policy-induced hit-rate
  deltas); on shipping silicon with adaptive policies (AOP-class), expect
  the adaptive controller to already capture most of it — **expected
  residual software-reachable gain ≈1.0×; the value is the guardrail**:
  before quoting hop constants, determine the effective policy (row-hit
  probe: two accesses to the same row 1 µs apart vs 1 ms apart; the
  latency delta reveals open-window length).
- **Cheapest falsifier (½ day, extends R10's histogram rig):** on the 2 GB
  Sattolo chase, run the row-hit probe (same-row × time-separation sweep).
  If the probe shows a large effective open window, re-run the chase with
  allocations permuted to increase same-row reuse distance — a
  placement-side imitation of close-page behavior; <5% end-to-end change
  ⇒ the policy axis is inert on our silicon (AOP already adaptive), log as
  bounded negative.

### P7M2-3 — R10's "no software lever" for refresh is too strong: measured refresh-aware co-designs reach +6.3–16.2%, and the commodity-silicon residue is spike-*phase-aware* scheduling of batches

- **Mechanism:** R10 (d3-mem5) books refresh as controller/firmware policy
  with "~1.02–1.05× available from refresh elimination [MODEL]; 1.0× from
  software" and a 350–890 ns spike train of period ≈ tREFI-aggregate. The
  refresh-aware-scheduling literature it did not survey says the software
  side is real when the *schedule is cooperative*: Kotra, Hahn, etc.
  (ASPLOS'17, "Hardware-Software Co-design to Mitigate DRAM Refresh
  Overheads: A Case for Refresh-Aware Process Scheduling") expose the
  refresh schedule to the OS + allocator and measure **+16.2% over
  all-bank refresh and +6.3% over per-bank refresh on 32 Gb chips** (plus
  +14.6%/+6.1% over prior refresh schemes), on multi-programmed SPEC2006/
  STREAM/NAS workloads [ACADEMIC, in-paper]; Pan & Mueller's Colored
  Refresh / refresh-server line (RTSS'19) reaches schedulability guarantees
  for memory-intensive single tasks by co-scheduling bursts and work
  [ACADEMIC]. For OUR regime — one pinned thread, commodity IMC, no
  co-design contract — the honest extraction is narrower: the spike train
  is **deterministic and phase-recoverable in software** (period locked to
  the refresh timer; amplitude ≈ tRFC), so the batch scheduler of
  D3M4/E-law2x can be made *refresh-aware*: do not straddle a predicted
  spike with the mid-batch dependent-hop sequence; either absorb it
  between batches or overlap it with the prefetch-distance window. Mean
  gain is bounded by refresh's mean share (R10: 2–5%); the tail gain is
  bounded by spike amplitude.
- **Novelty:** new literature entry; a **qualified correction** to R10's
  "no software lever" — the correction is: *no lever without
  co-design/OS cooperation for mean throughput; a speculative phase-avoidance
  lever for tail/variance; and a variance model the EV-1 budget lacks.*
- **Evidence class:** co-design results [ACADEMIC, in-paper, multicore
  baseline]; the 32 Gb-era scaling (spikes worsening as tRFC grows with
  density) [ACADEMIC]; the phase-aware batch pacing on commodity silicon
  [SPECULATIVE].
- **Single-core judgment:** compliant — the co-design papers' single-task
  results (Pan/Mueller) are explicitly single-memory-intensive-task
  analyses; our derivative needs no sharing.
- **Honest band:** mean **1.0–1.02×** [MODEL, capped by R10's 2–5% share];
  tail (p99 hop-time during DRAM-resident phases) **up to ~1.05×
  improvement** [SPECULATIVE]; primary value is variance/tail modeling for
  EV-1 and the interpretation of 110 ns/hop histogram data (a spike train
  the histogram flags as "DRAM jitter" is actually refresh, which is
  predictable).
- **Cheapest falsifier (½ day, extends R10's falsifier):** R10's >64 ms
  latency-histogram of the Sattolo chase, repeated with the batch phase
  aligned vs anti-aligned to the observed spike train across 1 s epochs.
  If spike times are not stable across epochs (phase drifts > half
  period), phase-avoidance is dead on our silicon and R10's
  "no software lever" verdict is confirmed with evidence — the falsifier
  is decisive either way.

### P7M2-4 — Single-core controller queueing: latency under load is a *self-inflicted* M/G/1-style tax, and it is the mechanism behind the measured batch-band saturation — book it as a model, not a lever

- **Mechanism:** for one core, the memory controller is a single-server
  queue whose offered load is exactly the core's own MLP. As outstanding
  misses k rises, per-access latency grows from the service time (R12's
  hit/miss distribution) to service + queueing; at the DRAM-resident end
  the campaign already measured this as the 14.8× (not 18.2×) batch
  ceiling at ~110 ns/hop and R11 booked the residual into β(I). New
  content for the DB: (a) the queueing term is **sensitive to service-time
  variance, not just mean** — a controller facing a mixed
  hit/miss/row-conflict distribution (R12's 2.5–3× spread) accumulates
  queueing *faster* than one facing a uniform service time at the same
  mean, which is a second-order reason batch gains flatten (ordering that
  reduces variance — P7M2-1 — reduces the queueing term itself, not just
  the per-access cost); (b) **fairness is not a single-core concept** —
  ATLAS/TCM-class fairness schedulers are multicore devices (D4S3-07
  already excluded them correctly); the single-core analogue of "fairness"
  is **demand-over-prefetch priority plus write-drain policy**, already
  booked at 1.05–1.20× by D4S3-07 — so this entry claims no additional
  scheduling band; (c) the Eyerman–Heirman bandwidth/latency-stack
  framework (ICCD'22) provides the visualization discipline: attribute
  every stalled cycle to exactly one cause (row miss / bank conflict /
  queueing / refresh) rather than quoting hop constants.
- **Novelty:** new as a *single-core self-queueing model*; the DB's batch
  measurements exist but no entry explains the DRAM-regime saturation
  mechanism at the controller level, and no entry states the
  fairness-is-multicore boundary explicitly.
- **Evidence class:** queueing structure [MODEL anchored on PAR-BS
  (ISCA'08) MLP-aware analysis + Eyerman'22 stacks, both in-paper
  measured/simulated]; the variance-sensitivity claim [MODEL from
  M/G/1-class queueing theory — flag: THEOREM-class for the queue
  formula, MODEL for the DRAM mapping].
- **Single-core judgment:** the whole point — this is the one regime
  (one core's self-load) where queueing is schedulable by the core itself.
- **Honest band:** **0× standalone.** Indirect: it predicts
  (i) P7M2-1's ordering gain should grow with batch k (variance term
  scales with queue occupancy), and (ii) D4S3-07's 1.05–1.20× band
  compresses toward its low end when the core's own MLP is high. Both
  predictions are cheap byproducts of R11's falsifier.
- **Cheapest falsifier (rides R11's rig):** plot batch-k hop-time vs k on
  the three orderings; if the ordering delta is flat in k, the
  queueing/variance mechanism is wrong for this controller and β is
  purely activation-rate — record which.

### P7M2-5 — The DRAM address-mapping function is recoverable in userspace (DRAMDig / DRAMA++ / Drama): bank/group-aware layout moves from vendor lore to a per-machine calibration step

- **Mechanism:** the physical→(channel, rank, bank-group, bank, row)
  mapping on commodity platforms is undocumented but *measurable from
  userspace*: Pessl et al. (USENIX Sec'16, "DRAMA") exploit timing
  side-channels between banks; Wang et al.'s DRAMDig (arXiv:2004.02354)
  uncovers bank/row/column bits **deterministically** with knowledge-
  assisted probing; DRAMA++ (arXiv, 2026) extends to asymmetric and
  hierarchical mappings as sets of per-region functions. The technique
  exists because Rowhammer needs it; the *benign* reuse is exactly the
  campaign's C3-1 lesson made executable: "fixed physical placement"
  requires knowing the placement function, and P7M2-1's group-interleaved
  ordering requires knowing which PA bits select the bank group. One
  calibration run per machine converts both from [MODEL] to [MEASURED].
- **Novelty:** new. The DB cites PreFix/Temeraire/Mosaic placement
  mechanisms but never addresses how software *learns* the DRAM-side
  topology they presuppose. Also the first DB entry to treat a
  Rowhammer-attack primitive as benign infrastructure.
- **Evidence class:** [MEASURED, third-party, published tools with
  per-platform results] for the mapping-recovery methods; the benign
  layout use [SPECULATIVE — derived, never demonstrated as a performance
  tool in any source found].
- **Single-core judgment:** fully compliant — calibration of the one
  core's own memory; no sharing.
- **Honest band:** 0× standalone; **enabler** for P7M2-1's 1.03–1.12× and
  for honest physical placement in the C3-1/C5 re-measures. Calibration
  cost: hours, once per machine.
- **Cheapest falsifier:** run DRAMA++/DRAMDig (both open) on the campaign
  measurement box; verify the recovered mapping predicts the
  bank-group-interleaved ordering delta of P7M2-1's falsifier (mapping
  wrong ⇒ ordering arms indistinguishable). This is the gate for booking
  any bank-aware layout band as [MEASURED] rather than [MODEL].

### P7M2-6 — BPU (bank-parallelism utilization): a one-number diagnostic for the DRAM-resident regime that no phase of the campaign has collected

- **Mechanism:** Ghose et al. (SIGMETRICS'19, "Demystifying Complex
  Workload–DRAM Interactions: An Experimental Study") define **BPU** —
  the average number of banks in use concurrently — and show across a
  broad experimental workload characterization that real workloads
  routinely leave bank parallelism on the table (DDR-era platforms;
  qualitative conclusion from the study; specific per-workload numbers
  not extracted this session). For the campaign, BPU is the missing
  *diagnostic* between two known facts: the batch lever recovers
  11.6–18.2× (measured), and R11's β(I) contends at batch-16
  (~151M ACT/s ≈ tFAW ceiling). BPU measured on the campaign kernels
  would say which regime each phase sits in — latency-bound chase
  (BPU≈MLP), bandwidth-bound stream (BPU≈banks-in-rotation), or
  activation-throttled burst (BPU high but ACT rate capped) — and
  therefore which of P7M2-1/R11/D4S3-07 applies. Measurement needs no
  special access: SoftMC-class control is *not* required; BPU is
  derivable from the same address-map calibration (P7M2-5) plus a
  timestamped access trace.
- **Novelty:** new methodology entry; the DB's L7 regime law
  (miss-throughput vs latency) has no DRAM-side axis companion.
- **Evidence class:** the metric and the underutilization finding
  [ACADEMIC, in-paper experimental study]; applicability to the campaign's
  kernels [SPECULATIVE until measured].
- **Single-core judgment:** fully compliant — BPU of one core's own
  stream.
- **Honest band:** 0× standalone (diagnostic). Value: prevents
  mis-booking — e.g., a phase with BPU ≈ 1 cannot gain from P7M2-1 no
  matter the ordering, so its band must come from elsewhere (algorithm/
  representation lanes).
- **Cheapest falsifier (rides P7M2-5):** compute BPU for the 2 GB chase
  and the C5-style batched gather from the existing traces; if BPU for the
  batched gather is already ≥ 75% of the bank-group count, P7M2-1's band
  must be cut to its low end.

---

## Dropped (could not verify — disclosed, not logged as entries)

1. **HAPPY's headline speedup percentage** (arXiv:1509.03740): the
   per-row-hybrid *mechanism* and the 5×/40× overhead-reduction figures are
   multiply corroborated; a specific geomean speedup number could not be
   retrieved from the primary this session — no speedup quoted, mechanism
   only.
2. **Ghose SIGMETRICS'19 per-workload BPU values**: the study's existence,
   metric, and qualitative underutilization finding are verified; exact
   BPU distributions were not extracted — nothing quantitative quoted.
3. **Cloud-trace bandwidth-utilization figures (90% of servers < 44.5%)**:
   surfaced in search synthesis without a reachable primary; off-mission
   (fleet-scale); dropped.
4. **Colored Huge Pages +33.7%** (IEEE 2024/25): isolation-focused
   hw/sw co-design, different mechanism class (LLC partitioning), not
   reachable at primary level this session; dropped.
5. **Raptor 3D-DRAM accelerator "up to 100 TB/s"**: accelerator-domain,
   not single-core CPU-relevant; dropped.
6. **"BankSpreader" as a named technique**: search surfaced the *name*
   only with no reachable primary; the underlying flexible-interleaving
   result is covered by Tang MICRO'16 (P7M2-1); the name is not claimed.
7. **DDR5-specific tCCD_L absolute cycle counts** per speed grade:
   data-sheet-dependent and part-specific; quoted only as a range
   (tCCD_S ≈ 4 clocks; tCCD_L = tCCD_S + 1–2), flagged [SPEC-level class].

## Cross-links into the campaign

- **R11 (β(I) / tFAW):** P7M2-1 adds the column-rate term and the
  anti-pattern warning (page-bucketing can *hurt* by concentrating bank
  groups); R11's falsifier absorbs P7M2-1/2-4's arms — one session
  closes three entries.
- **R10 (refresh):** P7M2-3 qualifies the "no software lever" verdict —
  mean-throughput claim survives for commodity silicon; tail/variance and
  co-design claims do not.
- **R12 (per-hop decomposition):** gains a fourth accounting axis (policy,
  P7M2-2) alongside walk/refresh/activation, and P7M2-4 gives the queueing
  term a mechanism; the "quote distributions" discipline now has five
  named components.
- **D4S3-07 (single-thread MC scheduling):** unchanged bands; P7M2-4
  explains when its 1.05–1.20× compresses (high own-MLP) — no double-booking.
- **C3-1 (fixed physical placement):** P7M2-5 supplies the calibration step
  that makes "fixed" verifiable; P7M2-6 supplies the diagnostic.
- **EV-1/EV-2:** P7M2-3's spike-phase model and P7M2-2's policy probe
  belong in the variance budget and the delay-injection slack probe
  (E-EV2S) respectively.
- **P7-mem1:** strictly disjoint (walk/TLB lane); the two reports
  decompose the 110 ns/hop anchor from opposite ends — translation stage
  (mem1) and DRAM stage (this one).

---

## TOP-3 ranked findings for the 10×-single-core question

1. **P7M2-1 — Bank-group-interleaved ordering of batched gathers**
   (1.03–1.12× [MODEL] on DRAM-resident batch phases, k ≥ 8). The only
   new *software* multiplier on the campaign's most-measured lever (batch),
   reachable with one extra ordering arm in R11's already-designed
   falsifier, and it guards against a real anti-pattern in R11's own
   recipe. Tang MICRO'16's −18.3% on irregular apps says the BLP-ordering
   class pays; the group-level constant is the unmodeled half.
2. **P7M2-5 + P7M2-6 — Userspace address-map calibration + BPU
   diagnostic.** Zero standalone band, maximum leverage: it converts
   P7M2-1, R11's ordering band, and C3-1's "fixed physical placement"
   from [MODEL] to [MEASURED] with one hours-long calibration, and the
   BPU number tells every future DRAM-resident phase which regime — and
   therefore which lane — it must get its speedup from.
3. **P7M2-2 — The page-policy guardrail (1.1–1.3× mismatch tax [MODEL]).**
   Not a lever (firmware-reachable), but a correctness check the campaign
   needs before trusting any hop constant: a pointer-chasing benchmark on
   an aggressive open-page firmware silently carries a policy tax, and the
   ½-day row-hit probe settles it per machine.

**Bottom line for the single-core thesis:** the DRAM-side levers for one
core are real but *ordering-and-placement-shaped*, not scheduling-shaped:
the controller already does row-hit-first and adaptivity for us
(D4S3-07, AOP), fairness is a multicore import, and refresh means is
unreachable without co-design — what remains for software is to **order
bursts across bank groups (P7M2-1), calibrate the mapping that makes the
ordering precise (P7M2-5), and stop quoting hop constants the policy,
refresh, and queueing terms make into distributions (R12 extended by
P7M2-2/3/4)**. Expected contribution to the composed portfolio: low
single-digit percent per lever, additive with the batch lever only where
the batch is DRAM-resident — the 10× multiplier stays in the
algorithm/representation lanes, exactly as C4/C5 already concluded.
