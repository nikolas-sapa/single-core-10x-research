# Phase 6 — Division d3-mem, worker 2/6: Dependent-load acceleration (pointer/chase prediction, software-managed latency × hardware, TLB pressure, memory-side address generation)

**Division:** Memory systems (d3-mem) · **Worker:** d3-mem2 · **Date:** 2027-01-01
**Mission:** pointer/chase prediction literature (ABP, CPROB, perceptron-based prefetch, D-AI); software-managed latency (batching+prefetch) interactions with hardware; TLB pressure for pointer-rich structures (hugepages/mTHP); memory-side address generation; quantify the in-principle-predictable fraction of DRAM-latency stalls.

## What I read (deconfliction inputs, in order)

1. `AGENTS.md` (rules, evidence classes, single-core purity).
2. `FINDINGS_MAP.md` (graded state; pending queue; note my lane borders the pending E9' item).
3. `phase4/NOVELTY_DB.md` (full) — adjacent catalogued: Bingo/Pythia/MLOP prefetching, runahead, AMU, IMPICA, Hermes, speculative VA→PA (Revelator), direct segments (ISCA'13), hugepages (baseline), CHERI-picking, BatchedDependentLoad pass (D4), value prediction (negative), AMAC/queued batching (phase3), batch×prefetch ≤1.0 saturation law (D7), ρ-cycle trap (D7).
4. `phase5/NOVELTY_DB.md` (full, 2,423 lines) — no chase-prediction, TLB-prefetch, or memory-side-address-generation entries exist. PreFix/heap-layout (D4/f7a) and hash-table metadata layout (f7a D1) are the closest neighbors; not duplicated below.
5. `phase6/d3-mem1.md` — sibling worker covered **in-flight duplicate-load merging / Constable (ISCA'24)**. Disjoint from my lane; I reuse its 34.2%-stable-load census as a constraint on my quantification, and add nothing to it.
6. `phase6/probe_report.md` (grep) — covers speculative load **address prediction as shipped (LAP/SLAP, Apple) + Revelator + SLAP/FLOP side channels**. My lane treats these as the *shipped-silicon endpoint* of the chase-prediction literature I catalog; no re-log, one cross-link.
7. `phase6/d2-exec1.md` (grep) — kilo-window × prefetch composition (Pajuelo 2006). Not re-logged; cited once as composition context.

## Method

- 14 successful web searches, 2 rate-limited (HTTP 429) and re-run after ≥60 s pacing; no hammering.
- Citation chains chased: DGP → push prefetching (TACO); Luk–Mowry → jump pointers (Roth–Sohi ISCA'98); Karlsson–Dahlgren → content-based prefetching; Ainsworth → Cambridge TR-923 dissertation; Hashemi → delta-vocabulary statistics; patents via Google Patents records.
- All numbers quoted with authors/venue/year and the baseline they were measured on. ρ-cycle-trap exposure flagged on every traversal-based number.

---

## 0. Unresolvable-assignment acronyms (dropped per rules — documented effort)

- **"ABP"** — 4 targeted searches (prefetching, pointer chasing, Ravenel HPCA'25 related work, address prediction). No primary source defines an "ABP" prefetching/address-prediction technique. Closest *verified* referent: value-prediction literature's "address-based prediction" comparison class (Ravenel et al., HPCA 2025 — the search synthesis itself hedged "likely references"). **Dropped as an acronym**; the mechanism class it plausibly names (predict a load's address from history and prefetch — no correctness dependence) is fully covered by entries M2/M3/M4 below, which are the primary literature.
- **"D-AI"** — 2 targeted searches. No such paper found. Closest real referents: Annavaram's DGP confidence machinery (CPROB, ISCA'01) and the decoupled-access/execute line (Smith'82 → DAE; the latter is catalogued in the compendium). **Dropped as an acronym**; the mechanism is covered by M2 and M6.
- **"SLW" (speculative load widening)** — surfaced twice in synthesis but no primary record verified this session; **not cited**. Dropped.
- One search-synthesis result attributed "learning-based prefetching with perceptrons" to *Srinivasan, Mutlu, Wenisch (2019)* — this author attribution **could not be verified in any primary source and is almost certainly a search-engine artifact**. Not used. The verified perceptron/neural-prefetcher anchors are Peled–Weiser (ACM TECS 2019) and Hashemi et al. (ISCA 2018).

---

## 1. Findings

### M1 (evidence-update, no new entry needed): The shipped-silicon endpoint of chase prediction already exists in the probe report — but the *literature century-line* behind it was never priced

`phase6/probe_report.md` records LAP/SLAP on Apple silicon (A15/M2+) and Revelator (+15.3%). What no phase recorded: these are the *endpoints* of a continuous 1996–2025 literature on dependent-load acceleration that the campaign skipped entirely on its way from "AMU/IMPICA" (Phase 1) to "Ravenel/E9'" (Phase 4). The campaign's E9' spec (FINDINGS_MAP pending item) cites only the 2025 endpoints. The lineage below is what E9' should be scoped against — it supplies the honest gain band and the failure modes. All entries below are staged; none exist in any DB.

### M2 — The jump-pointer / precomputation lineage (ASPLOS'96 → ISCA'01 → TACO'05): measured stall reduction of 55–83%, speedups 15–30% — the honest historical band for pure chase prediction

- **Mechanism.** Break the serial chase by giving the mechanism *lookahead into chain shape*: (a) **jump pointers** — embed a non-adjacent pointer in each node so the predictor/prefetcher can jump 2–4 hops ahead (Luk & Mowry, *Compiler-Based Prefetching for Recursive Data Structures*, ASPLOS 1996: natural/artificial jump pointers + greedy/half-predicated schedules, up to ~45%–2× on some workloads); (b) **hardware jump-pointer prefetching** — detect pointer-like values in flight, follow them speculatively, prefetch on confidence (Roth & Sohi, *Effective Jump-Pointer Prefetching for Linked Data Structures*, ISCA 1998: **memory-stall time reduced 72% (software) / 83% (cooperative) / 55% (hardware); speedups 15% / 20% / 22%** over a baseline with no prefetching); (c) **dependence-graph precomputation (DGP)** — run the address-generating *slice* of the chase speculatively in an idle thread context, gated by a computed completion probability (**CPROB** — the confidence-probability machinery the mission names; Annavaram, Patel & Davidson, ISCA 2001: **+7% over tagged next-line prefetching, +13% over no-prefetch baseline** on pointer-intensive workloads, on an SMT-capable core but for single-threaded applications); (d) **push prefetching** — prefetch engines at each hierarchy level that push data up on pointer-walk completion (TACO 2005, doi 10.1145/1044823.1044827); (e) **speculative precomputation of delinquent loads** (Collins et al., ISCA 2001, "long-range prefetching of delinquent loads") and DDMT (Roth & Sohi, HPCA 2000).
- **Why missed.** The DB's memory section jumps from runahead/Bingo/Pythia (stream/RL prefetchers) to AMU/IMPICA (accelerators) to Revelator (2025). The 1996–2005 *chase-specific* literature — which already measured, on pre-ρ-trap-vulnerable methodology, exactly the quantity Phase 6 asks about (stall-time reducible by chase prediction) — was never catalogued. Its numbers are the calibration E9' needs.
- **Evidence class.** [ACADEMIC] throughout; numbers are simulator-based, 1996–2005 hardware baselines (SMT/Itanium-era), and **predate the ρ-cycle-trap methodology fix — treat stall-reduction percentages as upper-biased**; the *ratios among software/cooperative/hardware* variants (Roth–Sohi) are internally consistent and survive.
- **Single-core compliance.** (a),(b),(e): fully. (c) DGP: uses idle SMT thread contexts — **flag: the mechanism as published needs a second hardware thread context**; single-thread translation is the campaign's BatchedDependentLoad/SLW-style software slice (already staged D4) or the probe's signal-guarded hoisting (S3 N-1 falsifier). (d) push prefetching: single-core-compliant (hierarchy-local engines, no second core).
- **Honest gain band (single core, modern silicon):** pure chase prediction adds **~1.1–1.3× on pointer-chase segments** [MODEL, extrapolated from Roth–Sohi 15–22% speedup on era baselines, discounted ~20% for methodology bias]; composes with the campaign's batch lever as **max(), not product** (same latency bottleneck — Phase 4 D7 law predicts the product is illegal; Ainsworth & Jones' hardware evidence, M5, agrees).
- **Cheapest falsification experiment.** In the E2f probe (Sattolo-corrected chain), add two chain-shaped jump pointers at data-structure build time (software variant of Roth–Sohi's "software" column) and measure vs the measured batch-16 baseline. Kill criterion: jump-pointer gain ≤5% of the batch gain, i.e., the mechanism is strictly dominated → E9' should spend its hardware budget on address prediction, not chase-following.

### M3 — Pointer-load identification patents: "chase prediction" reached issued-silicon claims, unpriced by the campaign

- **Mechanism.** Identify *pointer loads* (loads whose result values look like addresses — TLB-range match or fill-contents analysis) and prefetch from them (US7093077B2, Intel, 2006 — "next-line prefetching from a predicted memory address"; US20030105940A1, 2003 — "reinforcing a prefetch chain" via TLB-matched pointer detection); UIUC's US5694568A (1995) covers speculative prefetch over indirect/linear traversal mixtures.
- **Why it matters.** Proof that vendor microarchitecture teams considered data-content-derived pointer prediction buildable. It is also the *safety-relevant* ancestor of Apple's LAP/SLAP: every mechanism that speculatively follows pointer-shaped values creates the same speculative-address surface the SLAP/FLOP attacks exploit. Any E9' variant must budget the side-channel cost.
- **Evidence class.** [MEASURED-shipping-claim-grade? no] — **[ACADEMIC/patent]**: issued claims, not measured results. No × claimed.
- **Single-core compliance.** Fully.
- **Cheapest falsification experiment.** None needed — this is a provenance/lineage entry: cite it in the E9' spec's related-work and threat-model sections. Zero-day cost.

### M4 — Perceptron/neural prefetchers: 50% of future misses are coverable with a ~5,000-delta vocabulary; the boundary with the value-prediction negative must be drawn precisely

- **Mechanism.** Learn next-miss deltas from history: (a) **Hashemi, Ghodsi, Mutlu, Moscibroda, "Learning Memory Access Patterns", ISCA 2018** (arXiv:1803.02329): LSTM over miss deltas beats stream and GHB PC/DC prefetchers in precision/recall; key statistic: **50% of future misses are covered by ~4,613 unique deltas (omnetpp) / 5,186 (Google websearch)** — the memory stream has a learnable low-entropy core even for irregular workloads; (b) **Peled, Mannor, Weiser, "A Neural Network Prefetcher for Arbitrary Memory Access Patterns", ACM TECS 2019** — network learned in-silicon-adjacent form; (c) survey anchor: arXiv:2606.09955 ("Toward Intelligent Prefetching", 2026); (d) arXiv-only outlier: Srivastava & Navalakha, *Pointer-Chase Prefetcher for Linked Data Structures*, arXiv:1801.08088 (never peer-reviewed): up to 30% IPC, 20–25% miss-rate reduction, 7% area, but **energy ≈60% of processor** — an honest data point that chase-following hardware is expensive.
- **Why missed.** Pythia/Bingo (catalogued) are reward-driven/correlation prefetchers; the *learned-delta-vocabulary* statistics (Hashemi's coverage numbers) — the only direct measurement in the literature of "how much of the miss stream is predictable in principle" — were never pulled into the DB.
- **Boundary note (important).** The DB logs value prediction as a *negative* (probe-only). Address/delta prediction for **prefetch** is not that: a wrong prediction only wastes bandwidth; correctness never depends on it. The negative entry must not be read as covering this class. Conversely, Ravenel-class address prediction that *feeds the datapath* IS value-prediction-adjacent and inherits its verification burden.
- **Evidence class.** [ACADEMIC] (ISCA'18/TECS'19 measured in simulation); arXiv-only entry labeled [ACADEMIC, arXiv-only, not peer-reviewed].
- **Single-core compliance.** Fully — all are single-core data-supply mechanisms.
- **Honest gain band.** Prefetch coverage ≠ stall removal: with ρ-trap-corrected chains, the predictable-delta core overlaps the campaign's software batch lever → portfolio **max()**; standalone on unbatched pointer-heavy code **~1.1–1.4×** [MODEL, from 20–30% IPC-class results].
- **Cheapest falsification experiment.** 1 day: instrument the campaign's hash-join/E2f kernels' miss streams (kperf EV-2), count the unique-delta vocabulary at which 50% of misses are covered; if the 50%-coverage vocabulary exceeds ~10⁴ for OUR kernels (vs ~5×10³ in Hashemi's suites), the learned-prefetch lever is weaker here than in the literature — log the number either way. This simultaneously supplies the M8 quantification for our own workloads.

### M5 — Software-managed latency × hardware: the Cambridge line independently confirms the saturation law, and adds a *programmable prefetcher* data point

- **Mechanism / evidence.** Sam Ainsworth & Timothy Jones (Cambridge): (a) *Software Prefetching for Indirect Memory Accesses: An Application to Sparse Matrix-Vector Multiplication*, ACM TOCS 2019 — compiler-inserted prefetch scheduling for indirect/dependent loads, measured **1.3× on Intel Haswell, 2.1× on Arm Cortex-A53, 2.7× on Xeon Phi** (author-measured, per-architecture baselines); (b) *An Event-Triggered Programmable Prefetcher for Irregular Workloads*, ASPLOS 2018 — configurable prefetch engine snooping cache activity; (c) *Graph Prefetching Using Data Structure Knowledge*, ICS 2016; (d) the PhD dissertation **UCAM-CL-TR-923, "Prefetching for Complex Memory Access Patterns"** — the whole line in one primary document.
- **Why it matters to the campaign specifically.** Two things, neither in any DB:
  1. **Independent external confirmation of the saturation law.** The TOCS'19 paper's core finding — software prefetches for indirect accesses must be scheduled against *hardware prefetcher occupancy and MSHR limits*, and naive composition of software and hardware prefetching wastes both — is the literature-side mirror of our measured batch×prefetch ≤1.0× (Phase 4 D7). Phase 4's law now has an external [ACADEMIC] corroboration; the D7 entry should cite it.
  2. **The E2f software-batch result (1.35–1.6× hash join, 14.8× microbench) sits *inside* Ainsworth's measured band** (1.3–2.7×) — our numbers are not anomalous; the microbench tail is what Ainsworth's scheduling headroom explains. This de-risks, not re-rates, the batch portfolio line.
- **Evidence class.** [MEASURED] (author-reported on real x86/Arm/KNC hardware — the only *real-hardware* dependent-load measurements in this whole report) with [ACADEMIC] framing.
- **Single-core compliance.** Fully (prefetcher is core-attached; event-triggered engine serves one core).
- **Honest gain band.** 1.3–2.7× on the indirect-access segments on the paper's own hardware; on our suite, expectation ≈ our measured batch result, minus overlap → portfolio max().
- **Cheapest falsification experiment.** 2 days: port Ainsworth's TOCS'19 prefetch-scheduling rule (distance = f(chain depth), event-triggered on prior completion) into the E2f probe and test against the manual batch transform's 4.11×. If the scheduled-prefetch version recovers ≥80% of the batch transform's gain at far lower engineering cost, the BatchedDependentLoad pass should be *downgraded* to "schedule prefetches + unroll" — a major simplification of the flagship plan.

### M6 — TLB pressure is the co-bottleneck of every pointer-chase segment, and the OS-side follow-ups (hugepages→mTHP) are an unpriced single-core software lever

- **Mechanism / evidence.**
  - Basu (Wisconsin PhD, `arka_basu_phd.pdf`; ISCA'12/"Revisiting Virtual Memory" line): **TLB misses consume up to 51% of execution cycles** on big-memory/pointer-rich workloads (Sandy Bridge-class measurement) — each pointer hop on a 4 KiB mapping can pay a page-table walk *before* paying DRAM latency; the chase is a two-serial-chain problem, not one.
  - **Direct segments** for the radical fix are already catalogued (phase4 D2) — not re-logged.
  - **TLB prefetching for pointer-rich access:** Kandiraju & Sivasubramaniam, *Going the Distance for TLB Prefetching: An Application-Driven Study*, ISCA 2002 — FlexPointer/GTB-class TLB prefetching: **14% average improvement over a 4 KiB-page baseline, up to 2.8× best case; TLB miss rate reduced 6–77%** [ACADEMIC, simulator].
  - **The 2024–26 OS follow-up:** Linux 6.8 **multi-size THP (mTHP)** — 16K–1 MiB allocations between base and PMD pages; third-party measurements report TLB-miss reductions of up to ~6× on pointer-heavy random access; traditional 2 MiB THP over-commits memory on fragmented heaps (the classic THP bloat objection that made pointer-rich workloads disable THP entirely).
- **Why missed.** The DB's only translation entries are hardware/compiler-flavored (speculative VA→PA, direct segments). The *software-tunable* lever (page size × structure layout) — which interacts with the campaign's heap-layout law (PreFix/Exgen-Malloc: node co-location determines how many hops stay within one TLB entry) — was never priced. For a chase of hop latency H_dram on 4 KiB pages, effective hop latency is H_dram + P_walk where P_walk is typically 20–100+ ns on a walk; killing the walk term with 2 MiB/mTHP mappings is a direct multiplier on the measured 14.8×-at-110ns/hop figure.
- **Evidence class.** [MEASURED] (Basu; kernel docs; third-party benchmarks) + [ACADEMIC] (Kandiraju).
- **Single-core compliance.** Fully — page size is per-address-space; no parallelism implied. (Flag: mTHP reduces TLB pressure for *one* address space; nothing here needs multicore.)
- **Honest gain band.** On pointer-chase segments with working sets > L2 at 4 KiB pages: **~1.1–1.5×** from walk elimination [MODEL, composed from the 51%-of-cycles ceiling, discounted for our kernels' smaller footprints]; on in-cache segments ~1.0×. Cheap, composes with batch (different bottleneck stage: walk latency vs DRAM latency — the saturation law's one-latency-hider-per-bottleneck rule applies *per stage*, and this one is unclaimed).
- **Cheapest falsification experiment.** Hours: run the E2f probe and hash join at 2 GB working set under {4 KiB explicit madvise-nohugepage, THP=2 MiB, mTHP=64K/256K} on the M-series rig (Linux box needed for mTHP), EV-1 paired A/B. Kill criterion: <3% end-to-end delta across sizes → walk latency is not material on our kernels; log the number as the TLB term of our latency model.

### M7 — Memory-side address generation: DX100 (ISCA'25) and the buffer-chip class — flagged, narrow keep

- **Mechanism.** **DX100: A Programmable Data Access Accelerator for Indirection, ISCA 2025** (arXiv:2505.23073): a programmable accelerator that, given a window of indices, performs `A[B[i]]`-class indirect accesses *at the memory side* — reordering, coalescing, and interleaving DRAM accesses, injecting results without polluting the core cache. Related: **SmartDIMM (HPCA 2024)** — DIMM-buffer-device compute with CPU-controller-managed address space, OS-transparent.
- **Why missed.** The DB's near-memory entries (IMPICA, UPMEM/HBM-PIM, MIMDRAM, ISCAS) predate DX100's *programmable-indirection* formulation, which is the closest thing in the 2025 literature to "the memory system executes the chase."
- **Evidence class.** [ACADEMIC] (author-reported simulation).
- **Single-core compliance — FLAG.** DX100 as-published is a **shared accelerator** (multi-core resource). A single-core-deployment variant (core-private indirection unit at the controller) is plausible and would be compliant, but is not what was measured — **staged at reduced confidence**. Per the d12-alt finding, PIM-class mechanisms reduce to the software batch law's silicon embodiment: for a *serial* chase the per-hop interface latency remains; only batched/interleaved indirection wins. Expect the same max()-redundancy with the campaign's batch lever that F12a-01 recorded.
- **Honest gain band.** On batched indirect accesses (hash-join probe-side, SpMV): the paper's class competes with the software batch lever → portfolio max(); on serial chases: ~1.0×.
- **Cheapest falsification experiment.** In the D7 batch harness (2 GB pool), model the DX100 mechanism as "issue-time reordering of the index array + direct DRAM injection" in software (sort/cluster indices before the gather loop) and measure vs plain batch-16. If software reordering recovers most of DX100's DRAM-side benefit (row-buffer locality), the *mechanism* is software-extractable — which is the single-core-compliant version of the finding. 1 day.

### M8 — Quantification: what fraction of DRAM-latency stalls is predictable in principle? [MODEL composed from MEASURED parts]

Assembled from the primary numbers gathered this session, on one core, single thread:

| Regime | Predictable/recoverable fraction of DRAM-stall time | Anchor evidence |
|---|---|---|
| Chain shape known to software (batching, full structure) | **~100% of the *chain* latency subject to the MLP envelope** — measured 14.8× microbench at 110 ns/hop; but only 1.35–1.6× on real hash join | [MEASURED, campaign] |
| Chain shape learnable from history (deltas) | **~50% of future misses within a ~5×10³-delta vocabulary**; learned predictors beat stream/GHB | [ACADEMIC, MEASURED-sim, Hashemi ISCA'18] |
| Lookahead via jump pointers / precomputation | **55–83% of memory-stall time** reachable by mechanism class | [ACADEMIC-sim, Roth–Sohi ISCA'98; DGP ISCA'01 +13%] |
| Software prefetch scheduling on real hardware | **1.3–2.7× on indirect-access kernels** (≈ 30–60% of stall time) | [MEASURED, Ainsworth-Jones TOCS'19] |
| Batched dependent lookups, software state machines | **up to 2.3×** (AMAC) | [MEASURED, Kocberber PVLDB'15; catalogued baseline] |
| Load-value/execution side (caps double-counting) | 34.2% of loads global-stable; 33–67% redundant at -O3 | [ACADEMIC, IISWC'25/IISWC'19, via d3-mem1] |
| Adversarial/data-dependent chains (ρ-trap regime) | **<10%** — no mechanism without chain-shape knowledge beats latency | [MODEL; campaign ρ-cycle finding] |

**Honest band:** for pointer-rich single-core phases whose chain shape is data-independent or learnable, **~40–70% of DRAM-latency stall cycles are predictable/recoverable in principle** by mechanisms already published (software batching + scheduled prefetch + TLB-walk elimination). Near-100% recoverability exists **only** where the software already knows the whole chain (the campaign's measured microbench tail), and <10% for adversarial, structure-hiding chains. Composition across these mechanisms is **max()-capped per the saturation law** — they all attack the same stall budget; the 40–70% is the *union ceiling*, not a product. This band is the number E9' should be scoped against: hardware chase prediction competes inside a ceiling the software already largely reaches on structure-known workloads, and the residual hardware value concentrates on (a) structure-*hidden* chains and (b) real kernels where software batching only reached 1.35–1.6×.

---

## 2. Staged NOVELTY_DB entries (for the phase-6 merge editor — not merged by this worker)

```
### d3-mem2 (dependent-load acceleration)
- Chase-prediction lineage 1996-2005 (jump pointers Luk-Mowry ASPLOS'96; Roth-Sohi ISCA'98:
  stall time -72%/-83%/-55%, speedup +15/+20/+22% SW/coop/HW; DGP+CPROB Annavaram ISCA'01
  +7% over NLP/+13% over baseline, SMT-context flag; Collins ISCA'01 delinquent-load
  precomputation; push prefetching TACO'05): the honest historical band for pure chase
  prediction is 1.1-1.3x on modern silicon [MODEL from ACADEMIC-sim, rho-biased];
  E9' scope anchor; falsifier = Sattolo-corrected jump-pointer variant vs measured
  batch-16 in E2f, 1-2 days. Single-core: yes (DGP variant needs 2nd thread context — flagged).
- Pointer-load patents (Intel US7093077B2 '06; US20030105940A1 '03; UIUC US5694568A '95):
  chase prediction reached issued-claims; also the safety ancestor of Apple LAP/SLAP —
  E9' must budget the speculative-address side-channel cost. [PATENT] No x.
- Learned-delta prefetch statistics (Hashemi et al. ISCA'18: 50% of future misses covered by
  ~5k unique deltas omnetpp/websearch; beats stream/GHB; Peled-Weiser ACM TECS'19; survey
  arXiv:2606.09955; Pointer-Chase Prefetcher arXiv:1801.08088 [arXiv-only, 30% IPC, energy
  ~60% of processor]): boundary note — prefetch-side address prediction is NOT the
  value-prediction negative (no correctness dependence); datapath-feeding variants are.
  Portfolio max() with batch. Falsifier: unique-delta 50%-coverage census on our kernels
  via kperf, 1 day — also yields the M8 quantification for our workloads.
- Ainsworth-Jones software-prefetch line (TOCS'19 1.3x/2.1x/2.7x Haswell/A53/KNC;
  event-triggered programmable prefetcher ASPLOS'18; ICS'16 graph prefetching; dissertation
  UCAM-CL-TR-923): external ACADEMIC confirmation of the batch×prefetch ≤1.0 saturation law;
  our batch result sits inside their band; D7 entry should cite TOCS'19. EVIDENCE-UPDATE +
  potential simplification: scheduled prefetch may recover ~80% of the batch transform —
  falsifier 2 days vs the 4.11x manual transform.
- TLB as the chase co-bottleneck (Basu: up to 51% of cycles on pointer-rich workloads;
  Kandiraju-Sivasubramaniam ISCA'02 TLB prefetching 14% avg/2.8x max/6-77% miss reduction;
  Linux 6.8 mTHP third-party TLB-miss reductions up to ~6x): software-tunable single-core
  lever composing with heap-layout law (per-bottleneck-stage rule — walk latency is an
  UNCLAIMED second serial stage); gain ~1.1-1.5x on out-of-cache chases [MODEL];
  falsifier = page-size sweep {4K, mTHP 64K/256K, 2M} on E2f/hash-join, hours.
- Memory-side address generation, programmable indirection (DX100 ISCA'25 arXiv:2505.23073;
  SmartDIMM HPCA'24): shared-accelerator FLAG — single-core value only as core-private
  variant [SPECULATIVE]; predicted max()-redundant with batch lever per F12a-01 precedent;
  software-extractable mechanism test (index reordering before gather) 1 day.
- Quantification entry [MODEL from MEASURED/ACADEMIC parts]: 40-70% of DRAM-stall cycles
  predictable in principle on structure-known-or-learnable pointer-rich single-core phases
  (union ceiling under the saturation law); ~100% only when software owns the chain shape
  (14.8x microbench); <10% on adversarial rho-regime chains. Scope E9' inside this ceiling.
- Dropped (documented): "ABP" and "D-AI" acronyms — no primary source found in 6 combined
  searches; mechanisms covered by the verified lineage above. "SLW" unverified. One
  search-synthesis author attribution (Srinivasan/Mutlu/Wenisch 2019 perceptron prefetch)
  rejected as unverifiable artifact.
```

---

## 3. Top-3 strongest findings

1. **The TLB is an unclaimed second serial chain on every pointer-chase segment (M6)** — up to 51% of cycles on pointer-rich workloads are TLB-walk/TLB-miss cost (Basu [MEASURED]); TLB prefetching reached 2.8× best-case in 2002 [ACADEMIC]; mTHP makes this a software-tunable, single-core-compliant lever that composes with the campaign's batch and heap-layout laws (different bottleneck *stage* than DRAM latency, so the saturation law does not max() it away). Hours to falsify on the campaign's own kernels.
2. **The chase-prediction ceiling is 40–70% of DRAM-stall cycles, and hardware chase prediction (E9') competes inside a ceiling software batching already reaches on structure-known workloads (M8 + M2)** — the 1996–2005 lineage (Roth–Sohi: 55–83% stall reduction, 15–22% speedup; DGP/CPROB: +13%) supplies the calibration the E9' spec lacks, with the honest corollary that its residual hardware value concentrates on structure-hidden chains and the real-kernel 1.35–1.6× regime the software batch left on the table.
3. **Ainsworth–Jones (TOCS'19, real-hardware 1.3–2.7×) externally confirms the saturation law and may simplify the flagship BatchedDependentLoad plan (M5)** — if scheduled software prefetch recovers ~80% of the manual batch transform's 4.11× at a fraction of the engineering cost (2-day falsifier), the campaign's highest-leverage compiler contribution should be re-scoped from "batching pass" to "prefetch scheduling + unroll."

*Report ends. One file written per rules; no git; no other files touched.*
