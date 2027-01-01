# D1-front (worker 1/6) — The Fetch Bandwidth Wall: Measured State + Cures Beyond Loop Caches

**Worker:** d1-front, Phase 6, worker 1/6.
**Inputs read first (per rules):** `FINDINGS_MAP.md`, `phase5/NOVELTY_DB.md`, `phase4/NOVELTY_DB.md`.
**Method:** 7 web searches (2 rate-limited retries absorbed by waiting); citations chased to primary sources where surfaced.
**Novelty entries are STAGED here, not merged into any DB.** No git; output file only.

---

## 0. Deconfliction — already catalogued, NOT re-logged

Checked against phase4 DB + phase5 DB + phase1 compendium headers:

- **Loop caches / instruction buffering:** µop cache, LSD, trace cache, loop caches — **skipped per assignment**.
- **Branch prediction accuracy:** TAGE-SC-L, perceptrons, LLBP (phase4 + MICRO'24), multipath/dual-path/wish branches, branch runahead, predication. Note: LLBP is *catalogued*, so its MICRO'24 publication is a confirmation, not a discovery.
- **Code layout software cures:** PGO/LTO/BOLT/Propeller-class, function reordering (hfsort), hot/cold splitting, Codestitcher-class inter-procedural layout — all inside the catalogued "PGO/LTO/BOLT/Propeller-class" entry. Measured magnitudes (BOLT 3–25% on large apps, hfsort ~2% + large-page interaction) are baseline context only.
- **Huge pages / ITTLB management** (memory section), **Control-Flow Decoupling MICRO'12** (hardware-enabler evidence), **excluded/negative**: value prediction, VLIW/EPIC, TTA.

**Critical lane status:** the phase-5 front-end division `f1a` ("front-end/beyond-TAGE") **failed and never ran** (API spending limit). The instruction-fetch wall has therefore never been scouted by this campaign. Everything below is new relative to all catalogues.

---

## 1. The measured wall: how big is instruction-fetch stall on real code?

**[MEASURED, third-party, the anchor number for this lane]** Kanev et al., *Profiling a Warehouse-Scale Computer*, ISCA 2015 (Google fleet, top-down slots on production jobs):

- **Front-end stalls occupy 15–30% of all pipeline slots** across fleet workloads; many jobs show **5–10% of cycles completely starved** with no instructions delivered.
- **Instruction footprints of key Google workloads grow ~30%/year** — outpacing i-cache growth. The wall gets *worse* every year on real code.
- Front-end stalls are a major component of the "datacenter tax" (near 30% of cycles fleet-wide across all stall sources); data misses are the single largest (50–60%), fetch is the second front.

**The regime contrast [MEASURED, third-party]:** on SPEC CPU2017, L1I MPKI sits in a **0–11 range with a low geomean** (Song et al., *Wait of a Decade: Did SPEC CPU 2017 Broaden the Performance Horizon?*, HPCA 2021). So the wall is **real-code-shaped, not SPEC-shaped**: synthetic suites understate it, which is exactly why a campaign built on SPEC-class kernels (ours) has never priced it. The campaign's T1/T2 kernels (hash join, traversals, enumerations) sit closer to the SPEC end; **T3 legacy binaries sit closer to the datacenter end.**

**Decode economics at 8-wide [MEASURED (historical) + blog-grade]:** the wall is not only i-cache MPKI. Variable-length x86 decode cost grows super-linearly with decode width (Michigan CSE-TR-440-01, *The Effects of the x86 ISA on the Front End*, 2001 — decode as the x86 bottleneck; modern community measurements put x86 decoders at ~3–10% of core power). At 8-wide fetch the constraint decomposes into three separately-priced sub-walls: **(a) fetch bandwidth** (BTB misses, iTLB, I$), **(b) decode bandwidth** (complex decode, µop-cache coverage), **(c) branch accuracy** (catalogued). Cures below target (a) and (b) — (c) was f1a's failed lane and stays open.

**Portfolio consequence:** a front-end stall fraction *f* of cycles caps every core-side lever at (1−f) of its potential — e.g. a 20% front-end stall fraction means the composed 10× portfolio can never see more than 1.25× from anything the fetch path gates. **This must enter the composition-law accounting (D7) as a serial fraction, like the serial-chain wall.**

---

## 2. Discoveries (cures nobody catalogued — loop caches excluded per assignment)

### N-FRONT-1. The BTB is the uncatalogued serial-chain structure: prefetching + organization of the BTB itself

**[MEASURED, simulator on server-class traces]** Asheim et al. (NTNU), *BTB-X: A Storage-Effective BTB Organization for Servers*, HPCA 2023 (arXiv:2301.03899):

- Coupled to an FDIP baseline (the front-end every modern wide core effectively has — Reinman/Calder/Jouppi ISCA'99 lineage, implicitly inside the catalogued "branch runahead" entry but never priced as a structure), BTB-X + BTB prefetching delivers a **geomean 39% speedup on server workloads** (up to 83% on server_032) at a *fixed* storage budget, vs 32% for conventional BTB organizations.
- **Mechanism:** decouples BTB capacity from fetch timing by splitting the BTB into a small first-level structure sized for the fetch loop plus a larger prefetched second level; the predictor runs on the small BTB and misses are absorbed asynchronously. The win is **fetch bubbles from BTB misses**, which no accuracy improvement (TAGE-class) can touch — wrong-path work shrinks *and* fetch keeps streaming during lookups.
- **Why missed:** every branch entry in the DB is an *accuracy* entry (TAGE-SC-L, perceptrons, LLBP, multipath). The DB has no entry for **BTB capacity/latency as a fetch-bandwidth limiter**; "branch runahead" was logged as a technique without noting its industrial form (FDIP + BTB prefetch) had a 2023 refresh with double-digit measured gains.
- **Single-core compliance:** perfect — pure front-end structure, no second core, no ISA change.
- **Gain estimate for the campaign:** large on T3/datacenter-shaped binaries (30–40% of the measured class if footprints are large); near-zero on our tight T1/T2 kernels whose BTB working set fits trivially. Price as **T3-concentrated, ~1.0× on T1/T2**.
- **Cheapest falsifier (≈half day):** EV-2 kperf topdown on our own kernels + one large legacy binary: `frontend_retired.l1i_miss`-class and BTB-miss-class events. If total front-end bound <5% on the T2 suite, the whole fetch lane is bounded there and concentrates in T3 — a decisive, cheap bound either way.

### N-FRONT-2. Priority-directed instruction prefetching (PDIP): confidence-ranked front-end prefetch

**[MEASURED, simulator + real server workloads]** Godala et al. (Princeton/CMU), *PDIP: Priority Directed Instruction Prefetching*, ASPLOS 2024:

- Over an FDIP baseline at a 43.5 KB budget: **+3.2% IPC geomean across 16 server workloads, up to +5.1% (Cassandra)**.
- **Mechanism:** plain FDIP prefetches every predicted path; PDIP ranks prefetch candidates by branch-prediction confidence + branch density, so a scarce prefetch queue is spent on paths that will actually be fetched. It is the *priority* insight, not a new prefetcher — prefetch-slot allocation is treated as a scheduling problem.
- **Why missed:** "branch runahead" is catalogued as a binary concept; the 2023–24 literature that makes FDIP actually work at realistic budgets (priority, storage-effective BTB, ITTLB coordination) was never surveyed.
- **Single-core compliance:** perfect.
- **Gain estimate:** T3 secondary to N-FRONT-1 (they compose: BTB-X fixes the lookup, PDIP fixes the queue allocation); ~+3% class on datacenter-shaped binaries. **T1/T2: ~1.0×.**

### N-FRONT-3. Software–hardware cooperative instruction prefetch (Hierarchical Prefetching): the software cure that is NOT code layout

**[MEASURED, simulator, 11 server workloads]** *Hierarchical Prefetching: A Software-Hardware Instruction Prefetcher for Server Applications*, ASPLOS 2025:

- **+6.6% average over FDIP** on 11 popular server workloads; misses covered by combining software-inserted hints (compiler emits prefetch/prioritization metadata along cold→hot transitions) with hardware prefetching at the L1I/L2I levels.
- **Why missed:** the DB's only *software* front-end cures are layout techniques (BOLT/Propeller-class — moving code to improve locality). This is a different mechanism: **software knows the control flow ahead of hardware and hands it over as hints**, the front-end analogue of the campaign's "algorithm gives structure to hardware" thesis. It is uncatalogued as a class.
- **Single-core compliance:** perfect.
- **Gain estimate:** the strongest software-side fetch lever found: +6.6% avg on the measured class, and it is the only one that composes with the T3 pipeline (compiler/hints can be added in the DBT pass). T3: +5–7% segment gain; T1/T2: ~1.0×.

### N-FRONT-4. Instruction-cache *replacement policy* is a separately exploitable lever: TRRIP

**[ACADEMIC, arXiv-level]** *A TRRIP Down Memory Lane: Temperature-Based Re-Reference Interval Prediction for Instruction Caching* (arXiv:2509.14041, 2025):

- **Mechanism:** RRIP-style recency replaced by per-line *temperature* (hot/cold classification driven by fetch behavior) for i-cache insertion/replacement; targets exactly the "footprint exceeds L2I" regime the 30%/yr footprint growth creates. Sits in the same family as the catalogued data-side RRIP/Hawkeye — the DB never carried the *instruction-side* variant.
- **Honesty flag:** I did not chase this to final venue/numbers within the search budget; stage as **[ACADEMIC]** with venue unconfirmed, falsifier = same PMU topdown as N-FRONT-1 (kill if L2I miss-bound fraction <3%). Expected gain on the measured class: low single digits, T3-only.
- Single-core compliance: perfect.

### N-FRONT-5 (adjacent, one line each — accuracy side, f1a's failed lane)

- **Bullseye predictor** (arXiv:2506.06773, 2025): 28 KB subsystem targeting hard-to-predict branches on top of 159 KB TAGE-SC-L — the "beyond-TAGE" lane f1a was assigned to scout; staged only as a pointer for the relaunch of f1a, not priced here. **[ACADEMIC]**
- **IP-CaT** (ISCA 2026, arXiv:2605.12433): orchestration of I$+TLB management around L1I prefetching, +1.8%; confirms the prefetch class of N-FRONT-1/2 but is not independently portfolio-material. **[ACADEMIC]**

---

## 3. Why the campaign missed all of this (structural reason)

The DB treats the front end as two catalogued blocks — *branch prediction accuracy* and *instruction buffering* (µop cache/LSD/trace cache/loop caches) — and the measured laws treat only the memory wall and the serial-chain wall. The **fetch-bandwidth wall (BTB misses + i-cache/iTLB misses + fetch bubbles) is a third wall with its own measured 15–30% slot fraction on real code**, its own 2023–25 cure literature (BTB-X, PDIP, Hierarchical Prefetching), and zero entries anywhere in five phases. It was additionally masked by the campaign's kernel choice: SPEC-class tight loops have negligible fetch MPKI, so no measurement ever tripped it. The failed f1a worker would have covered the accuracy side; the *bandwidth* side was in nobody's assignment until now.

## 4. Composition-law integration (D7)

- Fetch-bandwidth levers are **front-end-serial levers**: under the saturation law they do not fight the memory/batch levers (different bottleneck), so they compose as a multiplicative (1 + f) term where f is the front-end stall fraction of the workload — but only where f is large.
- **Add the front-end fraction to the serial-fraction accounting:** for T1/T2 kernels measure it (expected small); for T3 binaries expect 10–30% → the T3 pipeline (PreFix + DBT) gains a new composable member: hierarchical-prefetch hints inserted by the DBT pass (N-FRONT-3), with BTB-class gains (N-FRONT-1) applying to any large-footprint binary.
- No double-count risk found with any catalogued entry (checked BOLT/Propeller, runahead, huge pages, CFD MICRO'12).

## 5. Staged NOVELTY_DB entries (do not merge from here)

| # | Entry | Tier | Label | One-line |
|---|---|---|---|---|
| N-FRONT-1 | BTB-X: storage-effective BTB organization + BTB prefetching (HPCA'23) | T3 | MEASURED (sim) | geomean 39% over FDIP on server workloads (83% max); the BTB as fetch-bandwidth limiter was never catalogued |
| N-FRONT-2 | PDIP: priority-directed instruction prefetching (ASPLOS'24) | T3 | MEASURED (sim) | +3.2% geomean / +5.1% over FDIP at 43.5 KB; prefetch-slot allocation as scheduling |
| N-FRONT-3 | Hierarchical Prefetching: SW–HW cooperative I-prefetch (ASPLOS'25) | T3 | MEASURED (sim) | +6.6% avg over FDIP on 11 server workloads; software flow-knowledge hints ≠ code layout |
| N-FRONT-4 | TRRIP: temperature-based i-cache replacement (arXiv:2509.14041) | T3 | ACADEMIC | instruction-side RRIP analog; venue unconfirmed; PMU-gated |
| N-FRONT-5 | Measured front-end wall: 15–30% pipeline slots (Kanev ISCA'15) + SPEC17 L1I MPKI 0–11 (HPCA'21) | methodology | MEASURED (third-party) | the fetch wall is real-code-shaped and grows 30%/yr; add front-end fraction to D7 serial accounting |
| N-FRONT-6 | Bullseye / BranchNet-class beyond-TAGE accuracy (arXiv:2506.06773; MICRO'20) | T2 | ACADEMIC | pointer entry for the failed f1a lane relaunch; not priced |

**Dropped threads (unverifiable within budget):** decode-width scaling proposals with no measured ratio beyond historical (post-2001) data — recorded as framing only; "42%" figure for BTB methods found in one secondary source was superseded by the paper's own 39%/83% numbers.

## 6. Cheapest decisive experiment for the whole lane

**Half a day, EV-2 protocol:** kperf topdown accounting (frontend-bound slots, L1I/L2I miss MPKI, iTLB MPKI, BTB-miss-class events) on (a) our T2 kernels, (b) one large legacy binary under the T3 pipeline. Sets the front-end fraction f per tier; kills or prices every entry above in one run. The ρ-cycle trap does not apply (no memory-latency claims); the hybrid-scheduler pinning rule (F2-05.5) does.

---

## Top-3

1. **N-FRONT-1 (BTB-X, HPCA'23): 39% geomean over FDIP on server workloads** — the branch-target buffer as a *capacity/latency* fetch limiter (prefetched, storage-effective) is a whole cure class with double-digit measured gains that five phases of branch entries (all accuracy-side) never touched. T3-concentrated; kills via a half-day PMU topdown.
2. **N-FRONT-3 (Hierarchical Prefetching, ASPLOS'25): +6.6% avg from *software* flow hints** — the first uncatalogued software-side fetch cure that is not code layout; it drops into the T3 DBT pass as a new composable member.
3. **N-FRONT-5 (the measured wall itself): front-end stalls = 15–30% of pipeline slots on real code, footprints +30%/yr, but SPEC17 L1I MPKI ~0–11** — a third wall with its own serial-fraction term for D7 composition accounting, invisible to the campaign because its kernels are SPEC-shaped. Measuring f per tier is the cheapest experiment in Phase 6 so far.
