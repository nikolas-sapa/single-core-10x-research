# P7-ua5 — Microarchitecture: the LSU/queueing lane — store-buffer capacity stalls, LSQ/MOB sizing on Firestorm/Zen4/Golden Cove, memory-ordering costs on Apple, and what software can schedule around in 2026

**Worker:** P7-ua5 (Phase 7, frontier-specialist wave, worker 5 of 6, microarchitecture frontier).
**Date:** 2027-01-01. **Output:** this file only (no git, no other files).

## DECONFLICATION HEADER

Read before merging: `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (D2E3-1…7, D2E5-4/5, D3M2-3, D4S4-5), `phase7/RECONCILIATION.md`, and sibling reports `P7-ua1/2/3.md` (ua4 not committed at writing time — flagged below).

**Already covered at mechanism level — NOT re-researched here, only cross-referenced:**

| Existing entry | Content | Relation to this report |
|---|---|---|
| D2E3-1…D2E3-5 | Store sets, color sets, Bloom-filtered LSQ, hierarchical STQ, shipped-MDP bounding | Hardware disambiguation *mechanisms*; this report stays on measured capacity/cost effects and software responses |
| D2E5-5 | Firestorm 3-cycle load→load forwarding | Treated as the reference-silicon baseline throughout |
| D3M2-3 + P7M3-1/2/3 (P7-mem3, wave 4) | STLF per-pair costs: RMW chains 4–5c; Zen-4 STLI/19-cycle multi-store failures; 4K aliasing; x86-vs-Apple 1c/5c forwarding floor | The memory-frontier worker owns **pairwise STLF costs**; this lane is **queue capacity and ordering** (buffer-full stalls, queue sizing, memory-order restarts, scheduling patterns). U5-6 states the partition explicitly. |
| P7M3-4/5 (P7-mem3) | PHAST MDP-accuracy tax; selective replay | Hardware-predictor-accuracy lane — not re-litigated |
| P7-ua3 (U3 lane) | Speculation/recovery costs, MDP isolation | Recovery arithmetic covered there; this report adds Apple's measured memory-ordering silicon behavior, which the store-set lineage entries never measured |

**Flag:** P7-ua4 was not present in `reports/` at writing time (wave-5 sibling, per AGENT_LEDGER launched in parallel); no deconfliction against it was possible. The claimed sub-lane — LSU queue *capacity* and software scheduling — is grep-verified absent from every committed report and from the master DB.

**Nearest UNCOVERED subtopics claimed here:** (1) shipped queue capacities and the stores-are-scarce asymmetry across Firestorm/Zen4/Golden Cove; (2) store-buffer-full stalls as a two-trigger stall class with quantified exposure; (3) the per-vendor diagnostic-counter map for LSU stalls; (4) Firestorm's memory-ordering speculation behavior incl. the stack-register anomaly; (5) the 2024–26 hardware direction coupling SB size ↔ STLF latency; (6) 2025–26 production software-scheduling patterns beyond STLF hygiene.

---

## Entries

### U5-1 — The 2026 LSU capacity map: stores are the scarce resource on every reference core, and Firestorm allocates/releases LSQ entries unusually
**Label:** [MEASURED, third-party microbenchmark; primary source read in full]

**Mechanism/finding.** Queue capacities measured by timing-fill experiments (Henry Wong's ROB method; Dougall Johnson for Apple):

| Core | Load side | Store side | Notes |
|---|---|---|---|
| Apple Firestorm (M1 P-core) | LQ 130 | SQ 60 | LS scheduler 48 entries + 10-entry dispatch queue; LSQ entries allocated at *issue* (late) and released once non-speculative, **in memory order**, before retirement; ~330 ops between FP chains hit the retire/coalescing (ROB) limit, not LSQ |
| AMD Zen 4 | ~136 loads in flight achievable | 64-entry STQ | load-execution vs load-validation separation (Chips and Cheese — *secondary source, flagged*) |
| Intel Golden Cove (Alder Lake P) | LDQ 192 | STQ 114 | ROB 512; Intel SB grew 56 (SKL) → 114 (ADL) per the TUS paper |

Three structural facts survive the vendor spread:

- **Asymmetry law:** every reference core gives loads ~1.7–2× more queue entries than stores (130/60, ~136/64, 192/114). Stores, not loads, are the scarce LSU resource. Software should therefore minimize **store lifetime in the queue**, not store count.
- **Firestorm's late allocation / early in-order release** means effective LSQ capacity depends on when ops become non-speculative (branch/dependency structure) — Dougall's 58-entry gap between resource-based and FP-chain-based measurements — not on static counts.
- A memory op occupies its entry until it completes: a missing load holds a load-queue slot for the full miss latency; a store holds an SB entry until it commits to L1. Capacity stalls and latency stalls are the same mechanism seen from two sides.

**Novelty vs DB:** the DB's LSQ entries are design papers (hierarchical STQ, Bloom filtering) plus the 3-cycle forwarding anchor; no entry catalogues shipped per-core queue capacities or the asymmetry law.

**Single-core:** fully (all per-core structures).
**Band:** context-setting, not a lever itself; bands are booked at U5-2/U5-6. Never multiplied.
**Cheapest falsifier (hours):** run Dougall's public LSQ harness on the campaign Apple rig and a fill-count microbench on the Zen 4 box; prediction ≈130/60 and ≈64-STQ respectively.

### U5-2 — Store-buffer-full stalls are a two-trigger stall class with quantified software exposure
**Label:** [MEASURED, primary paper (PDF read in full) + practitioner measurements]

**Mechanism/finding.** The store buffer holds committed-but-not-yet-written stores. On x86-TSO, a store that misses L1 parks an SB entry until write permission arrives; sustained store bursts outpace the drain. The MICRO 2024 "Temporarily Unauthorized Stores" (TUS) paper (Cebrian, Jahre, Ros) quantifies both triggers on a 114-entry-SB baseline: **long store misses leave 9.6% on the table for mcf; long store bursts leave 26.2% for gcc; up to 26% (3.2% avg) on SB-bound benchmarks**. Industry responded by overprovisioning (Intel SB 56→114), which the same paper shows is the wrong fix: the SB is an associatively searched CAM, so size sits on the critical path, inflates STL forwarding latency, and inflates every serializing event that flushes the SB (fences). Practitioner measurements corroborate the cliff: Kobzol's hardware-effects store-buffer-capacity benchmark shows minimal stalls at 56 stores and a large jump at 57 on Intel SKL-class silicon (the Travis-Downs-lineage capacity-step method).

**Mapping to our kernel classes.** The two triggers are exactly (a) *evicting writes* — hash-table resize/rebuild, bulk copy, spill-heavy interpreter loops, where stores miss L1 and park for a full miss latency; and (b) *streaming bursts* — memset/memcpy phases and bulk-insert commit points. The campaign's serial pointer-chase phases generate few stores and are not SB-bound; exposure concentrates in the rebuild/copy phases of the table portfolio.

**Novelty vs DB:** absent. D2E3-6 prices STQ ≥128 for giant windows *in simulation*; no entry records measured stall exposure or the burst-vs-miss trigger split.

**Single-core:** fully.
**Honest band:** avoiding SB-full phases via scheduling (U5-6) is worth **~1.0–1.3× on affected rebuild/copy phases only, x86**; ~1.0 elsewhere; not established for Apple (Firestorm's 60-entry SQ + LPDDR exit path unmeasured — disclosed gap). Never compound with mem3's pair-level STLF gains: where both apply, the stalls occupy the same cycles — take the max, not the product.
**Cheapest falsifier (half a day, Zen 4 box):** run the campaign's table-resize kernel with vs without store-burst/dependent-read phase separation, sampling `store_queue_rsrc_stall` (U5-3); predicted ≥5% phase-time delta; <1% falsifies the exposure claim for our kernels.

### U5-3 — The per-vendor diagnostic counter map for LSU stalls is complete in 2026: the lane is measurable on two of our three reference platforms
**Label:** [SPEC — vendor-documented events; MEASURED availability on Linux]

**Mechanism/finding.** Every stall class in this report now has a shipping PMU event, which is what makes the lane actionable rather than anecdotal:

| Vendor | Stall class | Counter |
|---|---|---|
| Intel | SB-full dispatch stall | `resource_stalls.sb` (cycles with no free store buffers); head-of-queue STLF blockers via `ld_head` STLBm-class events |
| AMD Zen 2–4 | store-queue-full dispatch stall | `store_queue_rsrc_stall` (dispatch-stall token family, e.g. `de_dispatch` part1 token; documented in illumos/tribblix `amd_f19h_zen4_events(3CPC)` man pages; Zen-6 event tables already appearing in perf trees, Jan 2026). Per-op attribution via IBS. |
| Apple | memory-order speculation failure | `MEMORY_ORDER_VIOLATION`, vendor-described as "Incorrect speculation between store and dependent load" (as cited by Dougall Johnson); extended SME-class violation events in the reverse-engineered apple-pmu dumps (e.g. LD_SME_MEM_ORDER_VIOLATION events, event code 0x52f family) |

Campaign constraint (carried from RECONCILIATION §3 / E-EV2S): macOS exposes no public PMU API, so the Apple row is documented-but-inaccessible on the campaign rig; the E-EV2S-style software-substitute (delay-injection slack probes) is the fallback there. The AMD and Intel counters are usable from Linux `perf` on campaign boxes.

**Novelty vs DB:** P7M3-2 introduced one STLF counter (`ls_bad_status2.stli_other`). The three-vendor LSU-stall counter map and the which-counter-answers-which-question routing is new, and it is the enabler for the U5-2/U5-6 falsifiers.

**Cheapest falsifier:** none needed (instrumentation infrastructure); validation = run all three counter classes on one known store-bound and one load-bound campaign kernel and confirm discrimination.

### U5-4 — Firestorm does speculate loads past stores — and conservatively serializes stack-register-based accesses (single source; partial reproduction failure disclosed)
**Label:** [MEASURED, single source; one sub-result failed reproduction by its own author — flagged, not booked as a stable number]

**Mechanism/finding.** The DB's MDP lineage (D2E3-1…5) is x86/simulated; whether Apple Firestorm speculates loads before unresolved stores was open. Dougall Johnson's measurements answer it: Apple ships a `MEMORY_ORDER_VIOLATION` counter ("Incorrect speculation between store and dependent load"), so Firestorm **does** speculate loads past stores and pays restarts — Firestorm is not "in-order in the memory system," as some pointer-chasing literature assumes. The same experiments found a software-visible anomaly: using X29 (frame pointer) or SP as the base register changed the measured store-queue capacity from 60 to 107; Johnson hypothesizes a memory-dependence-prediction special case that conservatively resolves aliasing against stack-register-based stores beyond ~60 in flight. **Honesty flag:** Johnson's 2022 update states he could not reproduce the X29/SP result on an M1 Max, and no independent replication exists. The 130/60 capacities are the reproduced core of the source; the stack anomaly is booked as a hypothesis with a named falsifier. No public measurement of the cycle cost of a memory-order violation on Apple silicon exists — gap disclosed; do not quote a number.

**Software consequence (if real):** stack-slot traffic (interpreter evaluation stacks — a campaign kernel class) would pay conservative store→load serialization on Apple that the same code avoids on x86. The 2026-safe rule costs nothing regardless: keep hot interpreter stack traffic in registers, and don't place store→load pairs across call boundaries on stack slots.

**Single-core:** fully.
**Band:** 0 on x86; on Apple unknown until replicated, bounded above by the pair-cost class (≤ ~5 cycles/pair exposure) ⇒ at most low single digits on interpreter dispatch. Never multiplied.
**Cheapest falsifier (half a day, campaign M-series rig):** run Johnson's public gist with X29 vs X3 bases on current Apple silicon; identical capacities ⇒ anomaly dead on modern revisions and the rule collapses into mem3's ordinary STLF hygiene.

### U5-5 — Hardware direction 2024–26 closes the capacity problem from below: assume the ISA-visible forwarding rules are durable, queue capacity is not a software asset
**Label:** [ACADEMIC, primary paper (PDF read in full)]

**Mechanism/finding.** TUS (MICRO 2024) removes SB-full stalls by restructuring rather than growing: write-combining buffers + L1 are extended into a logically-larger, x86-TSO-correct SB (writes land in L1 immediately but stay invisible until write permission — no speculation, no rollback). With only **32 SB entries, TUS beats a 114-entry-SB baseline by 2%**, halves SB search energy, cuts SB area 21%, and **cuts store-to-load forwarding latency from 5 to 3 cycles** — shrinking the CAM *improves* forwarding, the opposite of the overprovision trend Intel followed (SB 56→114 SKL→ADL; TUS shows that trend also leaves mcf/gcc-class headroom unharvested). This is hardware-side confirmation of the campaign's structure-over-capacity premise (D2E3-6/CD-EDGE): store-queue capacity can be purchased with structure instead of entries. For software, the durable 2026 contract is the ISA-visible forwarding/visibility rule set (mem3's lane: containment, width matching, alias spacing), while raw queue capacity is a moving microarchitectural target that this research direction is actively compressing. Consequence for the 10× question: do not book software gains that presume hardware will relieve store-queue pressure by getting bigger.

**Single-core:** fully (per-core SB mechanism; the consistency argument is reused, not relied upon).
**Band:** none for software (law/context entry).

### U5-6 — Software scheduling in 2025–26 practice: burst-shaping and commit-then-read ordering, beyond STLF hygiene

**Label:** [MEASURED, engineering practice (primary PRs); MODEL for the campaign band]

**Boundary note:** STLF *pair* hygiene (narrow-store/wide-reload, alias padding, wide-store synthesis, 4K-alias padding) is mem3's lane (P7M3-1..3) — not re-logged. The uncovered remainder is queue-level scheduling: shaping the order and grouping of stores and dependent reads so the structural limits of U5-1/U5-2 are never the binding constraint. Verified 2025–26 production practice:

- **Burst-shaping on read/write paths:** ScyllaDB's merged "avoid store-forwarding stalls on read and write paths" rework (PR #33414) restructures hot paths so reads do not queue behind in-flight stores — the commit-then-read separation U5-2 predicts for rebuild phases.
- **Interpreter evaluation-stack scheduling:** the alloy EVM interpreter's "avoid store-forwarding stalls on the stack" fix (PR #657) — exactly our interpreter kernel class — keeps stack traffic in registers and away from store→reload pairs; consistent with both mem3's R2 rule and U5-4's Apple caution.
- **Copy/streaming loops:** interleave loads and stores rather than store-all-then-read; non-temporal stores for pure streaming phases drain asynchronously (no L1 allocation, no STLF) — but never forward, so NT stores are only correct across phase boundaries, never before a same-line dependent read.
- **Campaign transposition (MODEL): group-then-commit-then-probe.** In hash-table insert/resize, defer reading back anything just written until the store burst has retired (two-pass: fill, then probe). Against a 64-entry STQ (Zen 4) / 60 (Firestorm), this keeps dependent probes out of the shadow of a full store buffer and bounds exposure to the U5-2 trigger class.

**Honest band:** 1.0–1.3× on store-heavy rebuild/copy phases (bounded by U5-2's measured 9.6–26% SB-bound exposure; these phases are a minority of our runtime ⇒ end-to-end low single digits); ~1.0 on serial-chase phases. Composes additively with mem3's pair fixes only across disjoint regions; where both apply, take the max, not the product.

**Cheapest falsifier (1 day, Zen 4 box):** A/B the chained-table resize kernel against a two-pass commit-then-probe variant, sampling `store_queue_rsrc_stall` (+ Intel `resource_stalls.sb` equivalent); predicted ≥5% phase-level delta; <1% falsifies the exposure claim for the portfolio.

## Dropped / unverifiable (disclosed, not logged as entries)

- **Cycle cost of a memory-order violation on Apple silicon** — no public measurement exists; any number would be invented.
- **Zen 4 "136 in-flight loads" / load-validation-queue structure** — single secondary source (Chips and Cheese); flagged in U5-1, would need the primary article to upgrade.
- **M3/M4-generation Apple queue sizes** — not publicly measured; only M1-class numbers exist. No extrapolation booked.
- **Apple's own guide's store-buffer figure** — P7-mem3 cites the Apple Silicon CPU Optimization Guide; I did not independently verify that document's figure this session, so it is not re-quoted here.
- **Cebrian et al., "Boosting Store Buffer Efficiency with Store-Prefetch Bursts" (IEEE 2020)** — located; PDF not read this session; pointer only, no numbers booked.

## Cross-links

- **P7-mem3 (P7M3-1..3)**: pairwise STLF costs. Partition: mem3 owns per-pair latencies and codegen-caused conflicts; this report owns capacity, ordering, and scheduling. Joint-gain rule: max, not product.
- **D2E3-6 / CD-EDGE / E-CD1**: TUS (U5-5) is independent 2024 hardware-side evidence for the "structure over capacity" premise behind hierarchical store queues and checkpoint windows.
- **E-EV2S / RECONCILIATION §3**: Apple PMU inaccessibility; U5-3's Apple row inherits the software-substitute requirement.
- **D3M2-3 (RMW chains)**: the pair-cost part is mem3's; the fence/serialization-drain aspect of atomics belongs to U5-2's SB-flush cost note.
- **D2E5-5 (Firestorm 3-cycle load→load forwarding)**: consistent with U5-5's finding that shrinking the forwarding structure improves forwarding latency.

## TOP-3 FINDINGS FOR THE 10× SINGLE-CORE QUESTION

1. **Stores, not loads, are the scarce LSU resource on every reference core (SQ/LDQ = 60/130 Firestorm, 64/~136 Zen 4, 114/192 Golden Cove), and the software-visible consequence is store *lifetime*, not store count. Stalls come from stores parked in the buffer during misses and bursts (measured 9.6% on mcf, 26.2% on gcc), so commit-then-read / burst-shaping scheduling — already shipping in production (ScyllaDB, EVM interpreters) — is the one durable software lever here: ≤1.3× on store-heavy rebuild/copy phases, ~1.0 on the serial-chase phases that dominate our portfolio.**

2. **The capacity problem is being absorbed below the ISA: TUS (MICRO 2024) beats a 114-entry SB with 32 entries by restructuring WCBs+L1 into the SB, simultaneously cutting STLF from 5 to 3 cycles. Software should therefore treat the ISA-visible forwarding/visibility rules (mem3's lane) as the durable contract and must not bank any speedup on hardware queues getting roomier — the trend is the opposite: tighter and faster.

3. **The lane is now fully diagnosable on x86/AMD (`resource_stalls.sb`, `store_queue_rsrc_stall`, IBS, STLI-class events) but blind on Apple in practice (no public PMU API — the E-EV2S constraint). The cheapest open experiment in this entire lane is also the most interesting: re-run Dougall Johnson's stack-register (X29/SP) memory-dependence anomaly on our M-series rig — half a day, public gist — because if real it silently taxes interpreter evaluation-stack code on Apple only, and if dead it cleans a single-source claim out of the literature we rely on.

---

## Sources

- ● Dougall Johnson, "Apple M1: Load and Store Queue Measurements" (fetched and read in full this session; 2021, updated 2022-07-22). https://dougallj.wordpress.com/2021/04/08/apple-m1-load-and-store-queue-measurements/ — LQ 130 / SQ 60; scheduler 48 + dispatch 10; late-allocation/early-release; MEMORY_ORDER_VIOLATION counter description; X29/SP anomaly + 2022 reproduction failure.
- ● J. M. Cebrian, M. Jahre, A. Ros, "Temporarily Unauthorized Stores: Write First, Ask Permission Later," MICRO 2024 (PDF fetched and read in full). https://webs.um.es/aros/papers/pdfs/jcebrian-micro24.pdf — mcf 9.6% / gcc 26.2% headroom; SB 56→114 SKL→ADL; 32-entry TUS beats 114-entry baseline; STLF 5→3 cycles; SB as CAM, fence-flush costs.
- Kobzol, hardware-effects `store-buffer-capacity` (56/57-store cliff, Intel). https://github.com/Kobzol/hardware-effects/blob/master/store-buffer-capacity/README.md
- Chips and Cheese, "AMD's Zen 4, Part 2: Memory Subsystem and Conclusion" (secondary; 64-entry STQ, ~136 in-flight loads — flagged). https://www.chipsandcheese.com/p/amds-zen-4-memory-subsystem-and-conclusion
- WikiChip Fuse, "Intel Details Golden Cove" (LDQ 192 / STQ 114 / ROB 512). https://fuse.wikichip.org/news/6111/intel-details-golden-cove-next-generation-big-core/
- illumos/tribblix `amd_f19h_zen4_events(3CPC)` man pages (store-queue stall dispatch tokens, Zen 2–4); LKML perf vendor-events Zen-6 patches (Jan 2026).
- apple-pmu reverse-engineered PMU event dumps (github.com/jiegec/apple-pmu), incl. memory-order-violation event family.
- Production practice 2025–26: scylladb/scylladb PR #33414 ("avoid store-forwarding stalls on read/write paths"); alloy-rs/evm2 PR #657 ("avoid store-forwarding stalls on the interpreter stack").
- H. Wong, "Measuring reorder buffer capacity" (method origin, via Johnson).
- Campaign internal: FINDINGS_MAP.md; phase6/NOVELTY_DB.md (D2E3-1…7, D2E5-5, D3M2-3, D4S4-5); phase7/RECONCILIATION.md; P7-mem3.md (lane partition); P7-ua1/2/3.md; AGENT_LEDGER.md.
