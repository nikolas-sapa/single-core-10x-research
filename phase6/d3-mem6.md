# Phase 6 — Division d3 (Memory systems), worker 6/6 — CLOSURE AUDIT

**Division:** Memory systems (d3) · **Worker:** d3-mem6 (wave 6, FINAL planned worker) · **Date:** 2027-01-01
**Mission:** Closure audit. Five waves covered prefetch/chase/TLB/near-memory/scatter-add/refresh/row-buffer. Audit coverage, name gaps (e.g., ECC overhead on single-thread latency, memory-controller QoS for one stream), close the division.

---

## 0. What I read (deconfliction inputs, in order)

1. `AGENTS.md` — evidence classes, single-core purity, T1/T2/T3 discipline, one-file/no-git rules.
2. `FINDINGS_MAP.md` (full) — graded state, C5/rt-c5, pending queue.
3. `phase6/SYNTHESIS.md` (full, all three addenda) — laws 4–6, the E3.0/E3.0b closure of the dataflow question, the executable composition model and its measured-only bounds.
4. `phase6/NOVELTY_DB.md` — division-relevant sections read in full: wave-1 D3M-1/2 (load reuse), wave-2 D3M2-1..7 (chase lineage, learned deltas, Ainsworth–Jones, TLB co-bottleneck, DX100, 40–70% quantification), wave-3 D3M3-1..8 (EMC, Node Tracker, IMPICA lineage, MEASURED TLB×batch composition, Linkey, Temeraire, Mosaic, serialized-latency methodology), wave-4 D3M4-1..5 (distance theory, production constants, distance taxonomy, adaptive controllers, (k,d) sweep protocol) plus the C3-1 amendment (hugepage×batch, per-stream footprint law), and wave-5 R1–R12 (scatter/privatization/RMW/refresh/tFAW/row-buffer). Headers of all other divisions scanned for boundary claims (D4S3-01..07 DRAM timing/scheduling, D8-OS-1..7, D10B-3 occupancy rule, D11D-2 measurement-pitfall triad).
5. All five sibling reports read in full: `d3-mem1.md` (load reuse), `d3-mem2.md` (chase/TLB/prediction), `d3-mem3.md` (near-memory + measured TLB×batch), `d3-mem4.md` (prefetch distance + 2D sweep protocol), `d3-mem5.md` (scatter/RMW/refresh/tFAW).
6. Keyword deconfliction greps over `phase4/`, `phase5/`, `phase6/` NOVELTY_DBs for every candidate gap below (exact terms logged per entry).

**Deconfliction verdicts.** Every entry below is absent from all three DBs; greps: `ECC`/`error-correct` (only false hits: "ECCV" conference in phase5), `scrub`, `encrypt*` (zero), `SEV/TME` (substring noise only), `QoS` (only the *measurement-protocol* QoS-drift entries D11D-2/d8-os5 — not memory-controller QoS), `sub-channel`/`tWTR`/`turnaround`/`power-down`/`self-refresh` (zero), `non-temporal` (zero). Overlap avoided: D4S3-07 (d-semi3, wave 3) already owns MC **self**-interference scheduling (PADC, writeback drain) — my QoS entry covers **external co-tenants**, a different mechanism, and explicitly does not touch D4S3-07's numbers. R10 (mem5) owns refresh; the ECC entry's scrubbing term is cross-referenced, not duplicated. R9 owns store-forwarding; the non-temporal-store entry is the write-allocation (RFO) axis, not the forwarding axis. No sibling's entries are re-staged; I extend R12's per-hop decomposition (adding a fourth, write-side term) and the D11D-2 protocol triad (adding one uncontrolled-noise axis).

**Method.** 10 successful web searches, no rate-limit events, no hammering. Primary sources preferred; the low-grade results (patsnap auto-report on DDR5 ODECC, forum threads on Apple LPDDR ECC) are **dropped or labeled** rather than used. All external numbers carry authors/venue and baseline. One qualitative check: every entry graded against the campaign's composition laws and the single-core purity rule.

---

## 1. Coverage audit: what the five waves actually covered

| Topic | Wave/worker | Entries | Verdict |
|---|---|---|---|
| In-flight load reuse / duplicate-load elimination | W1 mem1 | D3M-1/2 | Saturated (Constable ISCA'24 anchor + census cap; minor gap self-closed) |
| Chase prediction + pre-execution lineage 1996–2025 | W2 mem2, W3 mem3 | D3M2-1..4, D3M3-1..3 | Saturated; calibrated 1.1–1.3× (prediction) vs 4–18.8× (Node Tracker pre-execution); 40–70% union ceiling quantified |
| Software prefetch scheduling + distance tuning | W2/W4 | D3M2-5, D3M4-1..5 | Saturated; production constants verified at source; 2D (k,d) sweep protocol pre-registered |
| Translation/TLB (hugepages, mTHP, Mosaic, Temeraire, walk composition) | W2/W3 (+D8-OS) | D3M2-6, D3M3-4/6/7 | Saturated; TLB×batch composition **measured** (1.25–1.30×) |
| Near-memory / memory-side compute | W2/W3 | D3M2-6, D3M3-1..3, D4S3-03/05 | Saturated; single-core de-rate recorded, CXL negative inherited |
| Scatter side of irregularity (histograms, privatization, RMW, push-pull) | W5 mem5 | R1–R9 | Opened and covered in one wave; falsifiers staged |
| DRAM timing limits: refresh, tFAW/tRRD, row conflicts | W5 mem5 (+D4S3-01..03) | R10–R12, D4S3-01/02 | Covered; three-term decomposition of the 110 ns/hop constant established |

**Saturation judgment on the read-latency space:** the division's core territory (how one core's *read* stream can hide or delete DRAM/TLB/row latency) is genuinely saturated — five waves, 45 merged entries, three measured composition-law contributions from this division alone (D3M3-4 TLB×batch, D3M4 protocol, R11's β-candidate). No further general searches are warranted in that space; the remaining items there are falsifiers already registered by mem2–mem5 (kperf walk-share, 2D sweep, ordering experiment), not unsearched topics.

**Gaps never searched (this wave's mandate).** Six topics have zero DB presence. Judged below; four are staged, two are closed as immaterial.

---

## 2. Findings (staged entries)

### G1 — ECC on single-thread latency: the mission-named gap closes as a guardrail, not a lever

- **Mechanism.** Three distinct ECC cost channels for a single stream: (a) **Bus/critical-path**: sideband SECDEC is computed in parallel with the data path — no added read latency in the correct-data common case; the latency that *is* real is module-level: RDIMMs add one command-path clock for the register, and server ECC conventions force narrower channel population; (b) **On-die ECC (DDR5 ODECC / LPDDR5 array ECC)**: corrects intra-die errors inside the DRAM die by design with **no bus penalty** — the corrections never leave the die; (c) **Background scrubbing (patrol/demand)**: consumes memory bandwidth as a second, system-initiated stream into the MC — a *co-tenant* mechanism in the same class as refresh (R10), not a per-access term.
- **Evidence.** (a) RDIMM +1 command cycle and the ECC-vs-UDIMM latency ordering: vendor documentation (Kingston server-memory technical guides) — [SPEC/vendor]; the "~2% throughput" figure circulating in buyer blogs is **dropped** (no primary). (b) DDR5 ODECC structure: JEDEC DDR5/Micron DDR5 white paper (on-die correction, no bus traffic) [SPEC]; the "2–4 ns / 3–5%" numbers found in search come from an auto-generated patent-analytics report and **fail verification — dropped**. (c) Patrol-scrub bandwidth: 0.057% (daily) to ~1.4% (hourly) of memory bandwidth, sub-0.5% at 12 h intervals [ACADEMIC/vendor, RAMPART (HPCA-adjacent, ACM 2024) context and server-fleet practice]. Apple-silicon LPDDR ECC state: forum-grade only — **dropped; flagged unmeasurable on the campaign rig.**
- **Novelty vs DBs:** zero hits for ECC/error-correction anywhere (verified by grep; only "ECCV" conference false-positives).
- **Single-core applicability:** the problem is visible to one core (a scrub burst or a correction is a real latency event in a serial chain), but **no software lever exists at this layer** — same structure as R10's refresh verdict: platform/firmware policy only. The one single-core-relevant consequence: the campaign's DRAM-regime latency distributions (the 110 ns/hop anchor and its R10–R12 decomposition) can absorb scrub traffic as an additional tail term on ECC platforms; our M3 rig's ECC state is not publicly documentable, so this is a bounds note, not a correction.
- **Honest gain band:** ~1.00–1.02× available in theory on a non-ECC vs ECC comparison; **no software lever — book as 1.0 with a tail-variance note.** Guardrail entry.
- **Implementation cost:** none (knowledge/guardrail).
- **Cheapest falsification:** shared with R10's latency-histogram falsifier: a 64 ms+ latency histogram of the 2 GB Sattolo chase; scrub-induced spikes are distinguishable from refresh spikes only on a platform with ECC exposed (Linux EDAC + patrol-rate tuning). Expected outcome on our rig: no separable term. If no separable term anywhere: permanently closed.

### G2 — Memory-controller QoS for one stream: the gap is not the core's own stream — it is the other tenants

- **Mechanism.** D4S3-07 (d4-semi3) catalogued MC scheduling for one thread's *own* interference (PADC, FR-FCFS, writeback drain). The unsearched half: a single core on a modern SoC does not own the memory system — integrated GPUs, media engines, ANE/NPUs, display controllers, and DMA engines share the uncore and DRAM with no performance counter or software knob that lets one thread defend its stream. QoS-aware MC designs (dynamic CPU/GPU bandwidth balancing) exist in the literature precisely because static policies fail one side.
- **Evidence.** ETH/IBM **QoS-aware MC for CPU–GPU bandwidth balancing** (Usui, Chang, Subramanian, Mutlu et al., DAC 2012) — dynamic schemes recover most of the degradation static policies suffer on mixed CPU/GPU memory traffic [ACADEMIC, sim]. **SiGAMMA** (RTNS'17, Unimore) — server-class iGPU arbitration mechanism, motivated by measured CPU-side memory latency inflation under iGPU load [ACADEMIC]. Mixed-criticality characterization lines (Unimore RTCSA-family work) measure CPU memory-latency inflation under iGPU/DMA contention on real heterogeneous SoCs; search-synthesis figures of "up to 3–5× CPU-side delay inflation" for cache-exceeding working sets are **secondary-grade — quoted as the class of effect, not as a number** [MEASURED, third-party, multicore/SoC context, not single-core-published].
- **Why missed:** every memory-division worker (including this reviewer's siblings) framed the MC as serving *one stream plus its own prefetches*. The campaign's pinned-protocol literature (D11D-2, d8-os5: QoS drift, uncore clock uncontrolled) never named **uncore co-tenants** as a noise axis — yet the campaign's primary rig is an M3 whose LPDRAM is shared with an iGPU, media engines, and the ANE.
- **Single-core applicability:** purity flag, stated honestly: the *interference* is system-level, but the *victim* is a single thread, and the campaign-relevant consequence is a **measurement-protocol amendment**, not a lever: `taskpolicy`/QoS pinning controls CPU scheduling only; no macOS-exposed mechanism pins iGPU/media/ANE activity or MC arbitration. On Linux, partial control exists (GPU scheduling, `igfx`/DMA throttling per driver), none portable. No performance lever for a single thread.
- **Honest band:** 1.0 as a lever; as a measurement hazard, unquantified on our rig — bounded by the same drift family already measured for QoS placement (~30% class shifts, D11D-2).
- **Implementation cost:** zero (protocol amendment).
- **Cheapest falsification (1 day, harness exists):** re-run one DRAM-regime Sattolo chase cell with the iGPU deliberately idle (headless/`-batch` SSH session, no WindowServer client) vs the normal desktop session, n≥5, Welch. Delta ≈ 0 ⇒ co-tenant noise is absorbed below noise floor for latency-bound single streams on this rig — close; delta > 5% ⇒ add "co-tenant quiet" to the pinned protocol next to taskpolicy and re-check the DRAM-regime claims.

### G3 — Inline memory encryption (TME / SEV-SNP / TDX): a per-access DRAM tax the campaign never priced

- **Mechanism.** Confidential-computing memory encryption encrypts every cache-line fill/eviction (AES-CTR in/next to the MC, with integrity-tree traffic for SNP/TDX), adding an AES latency and extra integrity-check reads on the DRAM path — a per-access cost exactly analogous to a fourth term in the R12 hop decomposition, paid only when the feature is on.
- **Evidence:** empirical CVM study, TUM (SIGMETRICS 2025, "Confidential VMs explained / empirical analysis of SEV-SNP and TDX"): ~7% memory-suite overhead for SEV-SNP-class encryption, ~2.9% memory-bandwidth overhead in other empirical measurements, larger tails under hardware-prefetch-heavy zero-copy traffic (a GitHub svsm issue reports up to ~40% on a prefetch-stressing operation — **secondary/anecdotal, flagged, not booked**). [MEASURED, author-reported, third-party, whole-system baselines]
- **Novelty:** "encryption" zero hits across all three DBs.
- **Single-core applicability:** the tax is per-access and thread-agnostic — a single thread inside a CVM pays it fully on every DRAM hop. **No software lever** (feature is on/off platform-wide); the campaign-relevant use is **honesty about baselines**: any future measurement taken inside a CVM, or any comparison to cloud CVM baselines, carries this term and must be labeled.
- **Band:** 1.0 (a cost, not a lever); baseline-hygiene note: ~5–10% on memory-bound phases when enabled [MEASURED, third-party].
- **Cheapest falsification:** none needed beyond the citation; decisive check if ever relevant: pointer-chase A/B on one machine with TME toggled in firmware.

### G4 — The write side of the DRAM bus: turnaround, DDR5 sub-channels, and the missing fourth term in the per-hop decomposition

- **Mechanism.** R12 decomposed the per-hop constant into walk + refresh + activation/row terms — all *read-path*. For phases that mix reads and writes (RMW chains at DRAM residency, scatter passes, writeback drain during a chase), the bus-direction turnaround (tWTR/tRTW-class, ~20 ns-class bus-turnaround penalty on DDR5-class parts) and the write-drain policy interpose a fourth term: a write burst arriving between read batches stretches the next read's effective latency. DDR5's two 32-bit sub-channels (BL16 = one 64 B line per sub-channel burst) double the concurrency of cache-line-sized transfers but also make turnaround and per-sub-channel scheduling more frequent events. The controller-level fix family is bank-parallel write episodes.
- **Evidence.** DDR5 sub-channel architecture and per-sub-channel WTR timing: Micron DDR5 white paper + JEDEC-class parameter docs [SPEC]; a 2026 standardization study of single-sub-channel DDR5 DIMMs (arXiv:2605.08725) gives the architecture/performance-bound treatment [ACADEMIC]. **BARD** (arXiv:2512.18300, Georgia Tech, Vittal et al., 2025): cache-replacement policy that spreads dirty-line writebacks across more banks to shorten write episodes — geomean ~4.3% system speedup on DDR5-class systems (up to ~11.7%), from reduced write-to-write serialization: direct evidence that write-episode structure is a first-order DDR5 term [ACADEMIC, simulation]. Complements D4S3-07's DRAM-aware writeback drain (+7.1%, single-core) on the controller side.
- **Why missed:** waves 1–5 optimized the *read* chain and the *software* write path (R2–R4 privatization/partitioning) but never priced the bus-level cost of interleaving reads with the writes those transforms still emit.
- **Novelty:** `tWTR`/`turnaround`/`sub-channel` zero hits across all DBs.
- **Single-core applicability:** fully — the write drain of one thread's dirty lines competes with that same thread's next reads; no second agent required.
- **Honest gain band:** the term matters only where write traffic interleaves DRAM-resident reads: on scatter-partition pass-1 + merge phases (R4) and during writeback of RMW-heavy segments [MODEL: ~1.02–1.07 on mixed phases; ~1.0 for pure read chains — the 110 ns anchor is a read-chain constant and is unaffected]. Software lever: issue-scoping — keep write bursts out of the dependent-read phase (software write-combine, complete pass-1 before pass-2), which the radix-partition harness already almost does; the residual lever is small by design.
- **Implementation cost:** zero for the decomposition note; low (scheduling discipline) for the software lever.
- **Cheapest falsification (1 day, existing harness):** on the R4 histogram falsifier's 2 GB arm, run the scalar scatter vs partitioned arms with a forced write-drain barrier (full `sfence`/cache-line flush per N updates in the scalar arm vs deferred in the partitioned arm) — if the partitioned arm's advantage grows beyond its locality-only prediction, the turnaround/write-drain term is real and quantifiable; if not, R4's gain is purely locality and the fourth term is immaterial on this rig.

### G5 (negative entry) — Non-temporal / streaming stores on a single core: the classic recommendation is measured *backwards* for one thread

- **Mechanism.** NT stores bypass RFO and write-combine to DRAM. The folklore ("avoid RFO, win bandwidth") is a *shared-machine* argument: on a single core the RFO traffic that NT stores avoid is usually prefetched and overlapped anyway, while NT stores lose cache residency and add fencing/compression costs.
- **Evidence (real-hardware, single-thread):** Hager's measured STREAM-class comparison: on one core, non-temporal stores on Triad *lose* to regular stores+prefetcher (~10 GB/s vs ~12–14 GB/s, Xeon E5-class); NT wins only when the store stream is huge, write-once, and would otherwise evict the whole cache. This matches the vendor guidance that NT stores require large contiguous write-only regions to pay.
- **Novelty:** `non-temporal` zero hits across DBs (the compendium's write rows cover scatter/gather legality, not NT-store economics).
- **Single-core applicability:** exactly the point — the lever's sign flips between single-core and shared-machine regimes; worth staging as a **negative/boundary entry** so no future portfolio books NT stores for single-core DRAM-heavy phases where the prefetcher + RFO overlap already wins.
- **Band:** ~1.0; locally ~0.75–0.9× if misapplied to streaming writes on a single core [MEASURED, third-party, single-thread]. The one legitimate niche on one core: huge write-once arrays whose eviction would wipe a hot working set — i.e., R4's partition buffers only if they exceed L2 per-partition (they are sized not to).
- **Cheapest falsification:** covered by R4's harness (a non-temporal vs regular store arm on the partition-append pass, ½ day, kill if NT ≥ 1.0× on M3/ARM-equivalent path it is moot — note x86-only mechanism).

### Closed without staging (judged immaterial — recorded to prevent re-searching)

- **DRAM power-down/self-refresh exit latency** (PDE/SR): exit latencies of ~tens of ns (PDE) up to hundreds of ns (self-refresh, DLL re-lock) exist [ACADEMIC/SIM — gem5 power-down study, arXiv:1803.07613], but a single busy thread never enters self-refresh, and controller PDE policies keep exit off the critical path of a continuously-issuing stream; only idle-gap-heavy phases see it, and those are not latency-bound phases by definition. Band ≤1.01. **Immaterial for T1/T2; not staged.**
- **Channel/rank interleaving configuration:** firmware-set; the software-extractable content (index ordering and placement) is already owned by R11's ordering experiment and C3-1's placement lesson. No residual single-core lever.
- **Rowhammer/TRR:** security surface, no single-core performance content; out of division scope (consistent with how probe_report treats Apple SLAP/FLOP as security, not perf).
- **NUMA/pooling/CXL:** already closed as negatives at phase 4–6 (D4S3-03); no residual.
- **MC QoS *within* one core's stream (self-interference):** owned by D4S3-07 + d3-mem4's β-envelope; no residual.

---

## 3. Coverage table for the division (final state)

| Sub-space | Status | Entries | Residual open items |
|---|---|---|---|
| Read-latency hiding (prefetch/chase/batch) | **Saturated** | D3M2-1..4, D3M4-*, + phase-4 catalog | 2D (k,d) sweep falsifier (pre-registered); Law-2/E1 falsifier (cross-division) |
| Translation/TLB | **Saturated (measured composition law)** | D3M3-4/6/7, D8-OS-1..7 | kperf walk-share split (½ day) |
| Near-memory / PIM | Saturated with single-core de-rate | D3M3-1..3, D12b-* | none in scope |
| Load reuse / execution elimination | Saturated | D3M-1/2 | duplicate-load census (1 day, d3-mem1) |
| Write/scatter path (software) | Covered in one wave | R1–R9 | histogram arms + push/pull falsifiers (1 day each) |
| DRAM physics (refresh/activation/row) | Covered, decomposition proposed | R10–R12, D4S3-01/02 | latency-histogram + 3-ordering falsifiers |
| **ECC / reliability machinery** | **Closed this wave (guardrail, no lever)** | G1 | shared latency-histogram falsifier |
| **MC QoS vs external co-tenants** | **Closed as protocol hazard + guardrail** | G2 | 1-day headless-vs-desktop A/B |
| **Memory encryption tax** | **Closed as baseline-hygiene note** | G3 | none |
| **Bus write-side / turnaround term** | **Staged; likely minor; falsifier attached** | G4 | barrier-arm variant of R4's falsifier |
| **NT stores (single-core sign flip)** | **Negative entry** | G5 | ½-day arm in R4 harness |

**Division verdict.** The memory division is **closed**. The read-latency space that the campaign's composed portfolio actually books against is saturated with measured anchors (batch envelope, TLB×batch composition, 40–70% predictable-stall ceiling, Node Tracker upper anchor). The six gaps this audit found are all *honesty* items — guardrails, protocol amendments, and negative entries — not multipliers: none of G1–G5 changes any composed portfolio number by more than a few percent, and none opens a new >1.1× lever for a single core. The division's pending value lives entirely in its registered falsifiers (§3 residual column), all of which reuse existing harnesses and total roughly four days of measurement.

---

## TOP-3 strongest findings of this closure audit

1. **The campaign's DRAM-regime measurements have one uncontrolled noise axis left — uncore co-tenants (G2).** The pinned protocol controls CPU QoS and (per d8-os5) knows the uncore clock is uncontrolled, but the M3's iGPU/media/ANE share LPDRAM with the measured thread with no exposure or knob; the literature (DAC'12 QoS-aware MC, SiGAMMA RTNS'17) shows exactly this contention class measurably inflates CPU memory latency. The 1-day headless-vs-desktop A/B on the existing Sattolo harness either clears every DRAM-regime number of this confound or adds one line to the pinned protocol — the last cheap honesty upgrade the division can buy.
2. **The per-hop 110 ns decomposition has a fourth, write-side term (G4): bus turnaround and write-drain interleaving on DDR5-class parts, with BARD's ~4% geomean (up to 11.7%) as direct evidence that write-episode structure is first-order on DDR5.** It does not touch the read-chain anchor but prices a real inefficiency in the R4/scatter-partition phases the algorithm lane now depends on — falsifiable in 1 day as a barrier-arm variant of R4's histogram experiment.
3. **The mission-named ECC gap closes as an honest negative with structure (G1):** no per-access latency penalty exists in the common case (sideband/ODECC by design; the circulating "3–5%" figure fails verification and was dropped), the only real single-core-visible effects are background-scrub co-tenant traffic (0.06–1.4% of bandwidth, same class as refresh) and RDIMM command-path registration — no software lever, ~1.00–1.02× bound, shared falsifier with R10. Logging it prevents any future worker from re-deriving an "ECC latency" lever that does not exist.

*Report ends. Exactly one file written (`phase6/d3-mem6.md`); no git commands; no other file modified.*
