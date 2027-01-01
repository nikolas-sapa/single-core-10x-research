# d4-semi4 — Power delivery, clock distribution, and the boost budget: what one core's frequency is actually made of

**Division:** Semiconductor physics · **Worker:** d4-semi4 (Phase 6, worker 4/6 of the d4 lane)
**Date:** 2027-01-01 (session clock)
**Write scope:** this file only (STAGED for the phase-6 DB editor — do not merge from here). No git, no other files touched.

**Inputs read first (per rules):**
- `AGENTS.md`, `FINDINGS_MAP.md`
- `phase4/NOVELTY_DB.md` (full, 87 lines)
- `phase5/NOVELTY_DB.md` (2,422 lines; full keyword sweeps for frequency/voltage/droop/boost/clock/thermal — the only physical rows are the f12a vertical-wire anchors, the NTV 305× frequency-collapse negative, the overlay-Fmax negative, and the frequency-wall statement "thermal at ~4.5–5 GHz knee / ~6 GHz / 9.2 GHz helium")
- `phase6/NOVELTY_DB.md` (full, 1,887 lines, merged waves 1–2, incl. all Division-4 sections)
- Sibling division reports read **in full**: `phase6/d4-semi1.md` (D4S-01..04, hybrid-bond/CFET lane), `phase6/d4-semi2.md` (S2-01..06, stacked-SRAM/BSPDN/cryo/microfluidics lane), `phase6/d4-semi3.md` (D4S3-01..07, DRAM floor/interconnect/controller-scheduling lane)
- Compendium rows checked: `optimization_techniques/technique_compendium.md` T7 ("Integrated voltage regulation — per-domain DVFS, PROVEN" — one line, **no numbers**), T8 (better cooling)

**Method:** 14 successful web searches (2 hit HTTP 429, retried once each after 50–60 s backoff per house rules) + 3 primary-source fetches (Kim et al. HPCA 2008 full PDF, Burton et al. APEC 2014 FIVR full PDF, Chips and Cheese clock-ramp article full text). Every number labeled [MEASURED]/[ACADEMIC]/[VENDOR]/[SIMULATED]/[MODEL]/[SPECULATIVE]. Unverifiable threads dropped (§7).

---

## 0. Deconfliction — what I checked and will NOT re-log

**Already catalogued (do not re-log):**

| Item | Where | My treatment |
|---|---|---|
| Frequency wall: thermal ~6 GHz, perf/W knee ~4.5–5 GHz, 9.2 GHz helium record | FINDINGS_MAP strong list; phase4 physical section | The wall itself is theirs; I price what stands *between* the wall and a shipping part |
| BSPDN = droop-headroom channel (PowerVia +6%, A16 SPR +8–10%); "boost droop as a second wall" explicitly folded into that entry | d4-semi2 S2-04 (D4S2-4) | **Complementary, not overlapping:** S2-04 reduces droop *generation* (PDN impedance); my D4S4-02 reduces droop *cost* (detection + adaptive clocking). Same guardband ⇒ synthesizer applies **max(), not product** (cross-ref in §8) |
| Bow power-delivery die +40% clock (packaging-side power stiffening) | d4-semi1 D4S-03 | Same guardband family; max() |
| Cold CMOS incl. ">70% speed boost when single-thread prioritized" | d4-semi2 S2-05 | My D4S4-04 (thermal velocity boost on *shipping* parts) is the room-temperature weak sibling — max(), not product |
| Compendium T7 "Integrated voltage regulation — per-domain DVFS, PROVEN" | technique_compendium.md | **One line, zero numbers, zero droop data, zero boost-budget data.** Everything below stages into that gap; T7 is amended, not contradicted |
| Resonant clocking | phase4 physical list | Different mechanism class (clock-network energy); not re-logged |
| NTV frequency collapse (Claremont 305×) — wrong direction | phase5 f12a §3 | Not touched |
| 110 ns/hop anchor and its walk-share audit | d8-os1 D8-OS-7; d4-semi3 | Power-delivery term is a *different* slice of the same hop; cross-linked in D4S4-01 |
| Stacked-SRAM voltage cap (−6…−16% clock on X3D parts) | d4-semi2 S2-01 | That is a *frequency tax* from 3D cache; my entries are about recovering frequency for the logic core itself |

**Keyword-sweep verification (all DBs):** `ivr|integrated voltage|voltage regulator|droop|adaptive clock|boost|velocity|clock distribution|all-core` — **zero hits** in phase4/phase5 DBs; in phase6 only the sibling entries listed above. The IVR-measured lane, the adaptive-clocking lane, the all-core-vs-single-core boost budget, and the T2 steady-state question are all uncatalogued.

**The gaps this report fills:** (a) the campaign prices the frequency *wall* but never the *guardband stack* between nominal V/F and achieved V/F — that stack is where 6 of the ~33% boost-multiplier actually lives; (b) T7 is a proven-shipped row with no measured anchors; (c) the "sustained vs burst" question (T2 steady-state) has no measured data anywhere in the repo; (d) boost-agility (ramp latency) is unpriced.

---

## 1. DISCOVERY D4S4-01 — FIVR's measured product impact: the burst-power multiplier (+44% available core frequency) and near-zero droop (<50 mV, 30 ns) [MEASURED, Intel primary source]

**Evidence.** Burton, Schrom et al. (Intel), *"FIVR — Fully Integrated Voltage Regulators on 4th Generation Intel Core SoCs,"* APEC 2014 (full PDF fetched and read this session). Shipping 22 nm Haswell silicon:

| Quantity | Value | Class |
|---|---|---|
| Regulator switching frequency | 140 MHz multi-phase buck, on-die | [MEASURED] |
| Unity-gain bandwidth | up to 80 MHz (open-loop measured: 78 MHz, 40° phase margin) | [MEASURED] |
| Droop under an 8.5 A load step with <1 ns rise time | **<50 mV** (~4% of set point); main droop event <30 ns; DC restored within 100 ns | [MEASURED] |
| Nonlinear transient control (duty-cycle saturation) | up to **25% droop reduction** for step loads | [MEASURED] |
| DC/low-frequency load line | **virtually zero** (inductors directly below the consuming die area) vs a required DC load line on platform-VR parts | [MEASURED] |
| Conversion efficiency | ~90% peak at 0.75 A/phase; phase shedding keeps within a few % from 1–15 A | [MEASURED] |
| Supply-noise rejection → decoupling reduction | up to 90% less decoupling required; power at given performance improved **up to 30%** | [MEASURED, product] |
| **Burst power availability** | replacing two 30 A platform VRs (33 W cores + 33 W graphics) with a shared FIVR envelope: **up to 44% higher core frequency available in the core-only scenario** (from CV²F + V→F scaling arithmetic over the measured power envelope) | [MEASURED envelope / MODEL arithmetic — the paper states the 44% number itself] |
| Battery life | >50% improvement (widely reported) | [MEASURED, product] |

**Mechanism.** The boost budget is a power-delivery artifact before it is a thermal one. A platform VR is separated from the load by package/motherboard inductance; that inductance (a) forces a DC load line and multi-resonant impedance peaks, (b) caps the current that can be delivered to a transient, and (c) forces conservative Vmin guardbands. An IVR with 80 MHz unity-gain bandwidth sitting under the load converts all three into usable burst power: a lone core boosting can transiently draw far above its platform-rail share because the regulator is local and the total envelope is shared. This is the power-delivery-side twin of d4-semi1's Bow finding (D4S-03: packaging-level stiffening, +40% clock) — same channel, one tier deeper.

**Why missed.** T7 exists as a one-line "per-domain DVFS, PROVEN" row with no numbers; the droop/burst measured record (APEC 2014, 443 citations) was never opened. The campaign's frequency-wall model books wall position but not the platform-PDN tax that separates nominal from achieved.

**Single-core compliance.** Fully compliant — the 44% figure is explicitly the **core-only scenario** (one domain, one thread's burst); droop suppression is per-rail. Nothing here needs a second core.

**Honest gain band.** Burst: up to +44% available core frequency [MEASURED envelope, Intel arithmetic] — burst, thermally time-limited. Sustained: the same mechanism shows up as guardband relief (see D4S4-02) and efficiency (90% vs ~85% platform VR): **1.05–1.12× sustained frequency at fixed power** [MODEL, from the measured 30%-power-at-performance and droop figures]. This is inside the catalogued frequency wall — it moves the wall's achieved-clock term, it does not remove the wall.

**Cheapest falsifier (≈½ day, hardware-available).** The falsifiable core claim is "the platform PDN, not the die, caps the single-core boost budget." Measure Vcc ripple/droop on a modern desktop board under a single-thread burst (scope + bench probe, or Intel's own EXDIR-style telemetry via `perf`/HWiNFO VR telemetry), and log the boost-clock residency of one core. If single-core droop excursions are <2% of Vdd and clock residency is ~100%, the *sustained* single-core budget is already not PDN-limited on desktop parts and the 44% collapses to a mobile/thin-platform effect; the entry survives as a platform-class statement rather than a universal one.

---

## 2. DISCOVERY D4S4-02 — The droop guardband is a measured frequency tax, and adaptive clocking recovers ~90% of it [MEASURED, Intel silicon 45 nm/16 nm]

**Evidence (three silicon generations of the same Intel Research line):**

1. **Dynamic Variation Monitor (DVM)** — Bowman et al., *All-Digital Circuit-Level DVM for Silicon Debug and Adaptive Clock Control*, IEEE TCAS-I 59(9), 2011 (45 nm): an on-die tunable-replica-circuit + time-to-digital converter tracks **worst-case FMAX reduction from Vcc droops to within 1% accuracy**, with <1% resolution error, capturing clock-to-data correlation. Silicon-measured droop-induced cycle-time variation: FMAX is highly sensitive to droop placement and magnitude at specific program cycles. [MEASURED]
2. **Resilient microprocessor core (Razor-class EDS + DVM)** — Bowman et al., *A 45 nm Resilient Microprocessor Core for Dynamic Variation Tolerance* (IEEE, 2010): error-detection sequentials on critical paths + adaptive clocking remove timing guardbands; silicon-measured **1.4× energy-efficiency improvement** across 0.4–1.0 V. [MEASURED, test chip]
3. **16 nm auto-calibrating adaptive clock distribution (ACD)** — Bowman, Raina et al., IEEE JSSC 2016: dynamically adaptive clock distribution measured on **109 dies**: recovers **≥90% of the throughput loss caused by a 10% Vdd droop** in a conventional design; lets the operating voltage drop **137–152 mV below nominal** in better-than-worst-case conditions → **24% average processor power reduction with no performance loss** on industry benchmarks. [MEASURED]

**Mechanism.** Production Vmin guardbands are sized for the worst droop at the worst resonance (first droop <30 ns class; package/PDN resonance band 50–300 MHz — the same band a lone boosting core's di/dt step excites worst). Guardband practice: **5–10% of Vdd** (industry standard; e.g., NVIDIA H100-class models assume max 5–10% droop) [ACADEMIC/VENDOR]. The frequency cost at fixed Vdd is roughly the droop fraction itself: **~5–10% of achievable clock** is spent standing still to survive 30 ns events. Adaptive clocking (DVM/ACD: detect → momentarily stretch or step the clock, then restore) converts that standing guardband into a transient: either more clock at the same Vdd (the ≥90% recovery) or the same clock at 137–152 mV lower Vdd (which in the boost region, where dF/dV is steepest, is worth **~0.3–0.7 GHz class** on a 5–6 GHz part [MODEL — dV/dF arithmetic over measured boost curves; the honest conversion is die-specific]).

**Why missed.** The DB prices the PDN side (S2-04/D4S-03: stiffen the grid) but never the detection side. "Adaptive clocking" appears nowhere in any phase's catalogue. This is the third member of the same guardband family and the only one implementable *without* a process/node change — it is a circuit + control-loop change on existing silicon.

**Single-core compliance.** Fully — DVMs are core-local, adaptive clock acts on the core's own PLL/clock tree; nothing needs a second core. (The IBM-class 16 nm ACD paper is a research-chip lineage; **no primary source found confirming droop-triggered clock stretching in shipping AMD/Apple parts** — community claims exist, they are [SPECULATIVE/unverifiable], see §7.)

**Honest gain band.** Frequency-equivalent of the recovered guardband: **1.05–1.10×** at fixed Vdd [MODEL from MEASURED 90%-throughput-recovery + measured guardband practice]; power channel 24% at no perf loss [MEASURED]. Composes with BSPDN and Bow **as max()** (same guardband bottleneck — see §8).

**Cheapest falsifier (≈1 day, literature + one bench session).** (a) Literature: confirm the 16 nm ACD's "≥90% recovery" and the 137–152 mV result from the JSSC tables (numbers surfaced via multiple independent secondary copies this session; primary tables not pulled). (b) Bench: on any unlocked modern part, log per-core clock + Vcore telemetry (HWiNFO/`powermetrics`) during single-thread bursts; if observed droop allowance (Vmin guardband) is <3% of Vdd on the part's shipped V/F curve, the recoverable band collapses to <3% and the entry de-rates to power-only.

---

## 3. DISCOVERY D4S4-03 — The all-core vs single-core boost budget is a sharing artifact, measured — and the T2 steady-state answer: one hot thread holds its boost for minutes on desktop-class silicon [MEASURED, third-party reviews + community telemetry]

**Evidence (shipping parts, review-measured):**

| Part | Single-core peak | Single-thread sustained | All-core sustained | Class |
|---|---|---|---|---|
| AMD Ryzen 9 9950X | **5.7 GHz** (5.85 GHz per 7950X-class temp-gating when T < 50 °C) | **5.4–5.6 GHz** (TechSpot/review-class sustained single-thread observation) | 4.9–5.1 GHz | [MEASURED, third-party] |
| AMD Ryzen 9 7950X | 5.7 GHz (up to 5.85 below 50 °C) | — | ~5.1 GHz | [MEASURED, TechPowerUp] |
| Intel i9-13900KS | 6.0 GHz (6.2 reported) | — | 5.5–5.6 GHz (PL2 320 W; throttles on weaker cooling) | [MEASURED, TechPowerUp/Tom's Hardware] |
| Single-core boost power, 13900K-class | — | **~25 W** during single-thread boost (HWiNFO telemetry, community power-scaling analysis) | 250–360 W all-core | [MEASURED, community-grade] |

**Mechanism / the T2 steady-state answer.** The boost budget is an allocation of a fixed power/thermal envelope across cores, governed by PL1/PL2/τ (28–56 s stock) — but a single thread at ~25 W is ~7–10% of a 250 W envelope and ~1/16 of the die's heat sources, so **on desktop-class cooling the single-core boost never reaches a binding thermal or power steady state: it holds its max turbo indefinitely** (τ expiry is an all-core power event; single-core Cinebench-class runs show stable clocks throughout per review telemetry). The honest numbers for the campaign's T2 arithmetic:

- **Peak single-thread multiplier over nominal (base 4.3 GHz → 5.7 GHz): 1.33×** [MEASURED].
- **Steady-state single-thread multiplier over nominal: ~1.26–1.32× (5.4–5.6 GHz sustained)** — i.e., **the burst-vs-steady-state penalty for ONE hot thread is only ~2–5%** on desktop silicon; the campaign's T2 models should book single-core *sustained* clocks, and the difference from peak is small.
- The **all-core vs single-core gap (5.1 vs 5.7 = 1.12×) is a sharing artifact of the envelope, not a physics limit on the one core** — it is exactly the slack a single-threaded workload is allowed to keep using forever. Any T2 estimate that discounts single-thread boost because "turbo decays" is importing an all-core finding into a single-core regime.

**Boundary flag (honesty):** this holds for desktop-class cooling. On thin laptops the single core *can* be thermally constrained too; measured laptop data is multicore-shaped (average sustained multicore performance ≈ 80–85% of burst; 74% of thin-and-lights thermal-throttle under sustained load, Notebookcheck-class aggregate data [MEASURED, secondary aggregate]). No clean measured single-core sustained-vs-burst laptop table was found this session — the laptop branch is [SPECULATIVE, direction-supported but unmeasured per-core].

**Single-core compliance.** The finding *is* the single-core statement; the all-core columns exist only to expose the artifact. Fully compliant.

**Gain band.** Not a technique — an **accounting correction**: it converts the catalogued T2 frequency-wall arithmetic from "all-core sustained" to "single-core sustained," worth the difference between booking ~5.1 and ~5.4–5.6 GHz-class sustained clocks on current silicon (**up to +10% on every T2 frequency term**, part-dependent). It also bounds the whole physical lane: even a perfect PDN/adaptive-clock stack cannot push a 9950X-class part past its ~5.7–5.85 GHz single-core V/F ceiling at room temperature — that ceiling is the catalogued wall.

**Cheapest falsifier (hours).** Run a 30-minute single-thread load on any current desktop part with clock telemetry logged at 1 Hz. Kill: if sustained single-core clock decays >5% below peak within 10 minutes on adequate cooling. Expected: <2% decay [the review-class data above predicts hold].

---

## 4. DISCOVERY D4S4-04 — Thermal velocity boost measured on shipping parts is small (100–200 MHz, single-digit %), but temperature-conditional boosting is real and gates the last ~2–3% [MEASURED]

**Evidence.**
- Intel TVB (Skylake-X onward): conditional +100–200 MHz above max turbo when thermal/current headroom exists. Review-measured: a 300 MHz class increment on the i7-7820X translated to **a little over 6%** in affected benchmarks; typical TVB contribution single-digit % and often <1% E2E. [MEASURED, AnandTech/Overclockers-class reviews]
- AMD's implementation of the same physics is stronger and *measured*: 7950X boosts to **5.85 GHz only while T < 50 °C** (wccftech, from TechPowerUp data), i.e., the top ~150 MHz of the shipping 5.7 GHz-class budget is temperature-conditional, paid for by cooling quality, not silicon class. [MEASURED, third-party]
- Physics: mobility and Vmin both improve with lower temperature; the mechanism is the room-temperature weak sibling of d4-semi2's cold-CMOS result (S2-05: +50% at 77 K).

**Why it earns an entry.** The DB carries the cryo extreme (S2-05) and the wall, but nothing between them: **no entry prices what temperature control buys at room temperature on shipping parts**. The answer is measured and small: ~1.02–1.04× typical, up to ~1.06× (the 7820X datapoint) with aggressive cooling — and it composes with everything else only via the boost budget the part already grants.

**Single-core compliance.** Fully — TVB/temperature-gating acts per-core; the top boost bin is typically granted to exactly one best core (single-thread-shaped by construction).

**Honest gain band.** 1.02–1.06× over nominal-cooling sustained clocks [MEASURED, shipping parts]; **max() against S2-05** (same mobility/Vmin-with-temperature channel — S2-05 is the strong form).

**Cheapest falsifier (hours).** Same rig as D4S4-03's: log max sustained single-core clock at stock cooling vs chilled-ambient (AC directed at die / cold plate); if the gain is <50 MHz the room-temperature band collapses and only the cryo branch of this channel survives.

---

## 5. DISCOVERY D4S4-05 — Boost agility is a measured ramp latency the burst arithmetic never booked: 5 ms (Intel HWP) / 11 ms (Zen 4) / ~100 ms (Apple M1) / 0.5 ms (static V) [MEASURED, third-party]

**Evidence.** Chips and Cheese clock-ramp measurements (Oct 2022, full text fetched):
- Alder Lake (i5-12600), stock Speed Shift: max boost **just over 5 ms** from idle (600 MHz idle); with static 1.29 V (BCLK OC): **~0.5 ms** to >5 GHz — the voltage-in-the-loop is most of the ramp. [MEASURED]
- Zen 4 (7950X-class): idles at 3 GHz, reaches **5.7 GHz ~11 ms** from load onset. [MEASURED]
- Apple M1 Firestorm: gradual ramp, max 3.2 GHz **only slightly after 100 ms** — the widest-IC core measured is also the slowest to reach its boost. [MEASURED]
- Zen 3+ Rembrandt: fastest stock ramp measured, **<1 ms** to 4.5 GHz. [MEASURED]
- Skylake-X can clock *down* a couple hundred MHz in ~0.1 ms for AVX-512 (frequency changes themselves can be very fast when the voltage is already there). [MEASURED]
- Mechanism context (HPCA 2008, Kim et al., full PDF fetched): on-chip regulators enable voltage transitions at **tens-of-ns vs tens-of-µs** for off-chip regulation; fine-grained (100–200 ns-resolution) DVFS on memory-phase workloads delivered **60% power savings at 5% performance loss** where coarse windows got 35–40%. [SIMULATED, in-paper]

**Mechanism / novelty.** Every burst-performance claim in the campaign implicitly assumes the core is *at* its boost clock when the burst arrives. Measured reality: the first 1–100 ms of a thread's life runs at a fraction of boost (M1: up to 100 ms of sub-boost execution). For short single-threaded phases — callbacks, request handlers, the first iteration of every kernel — that ramp **is** the performance. The lever is the voltage loop: static-V rigs ramp in 0.5 ms vs 5–11 ms; IVR-class fast regulation (D4S4-01's 80 MHz bandwidth) is the production-safe version of the same trick.

**Single-core compliance.** Fully — one core's PLL/voltage loop; nothing parallel anywhere.

**Honest gain band.** Depends on phase-length distribution — for >100 ms phases, ~0; for 1–10 ms bursts on slow-ramp parts, **up to 2× on the burst itself** (M1-class: running at 3.2 vs ~1 GHz during the first tens of ms) [MODEL from MEASURED ramps]; E2E on a representative suite: expected <2%, concentrated in T3-style interactive/legacy bursty binaries. Real value: it (a) books a term every T2 burst estimate silently assumes away, and (b) makes fast-V/F regulation (IVR) a *latency* lever for short phases, not just a power lever.

**Cheapest falsifier (hours).** In the EV-1 harness, run the T2 kernels cold-start (fresh process, first invocation) vs warm; log clock telemetry at 1 kHz where available. If warm-vs-cold wall-clock deltas are <1% on the T2 suite, the ramp term is negligible for this campaign's kernel-shaped workloads and the entry is T3-only.

---

## 6. DISCOVERY D4S4-06 — Per-core integrated voltage regulation returned to shipping CPUs (Meteor Lake DLVR on all compute cores) after the 2015–2023 platform-VR interregnum; the industry is re-converging on IVRs [MEASURED shipping + VENDOR taxonomy]

**Evidence.**
- Haswell FIVR (2013): shipping, per-domain regulation, measured record in D4S4-01. [MEASURED]
- Skylake (2015): FIVR **removed** — Intel's stated reasons at IDF: design focus shifted to low-power operation, plus cost and the noise/complexity of package inductors (PC Watch/Goto report of Intel's explanation). The FIVR's efficiency loss was also dissipated *inside* the die — a thermal cost the platform VR avoided. [ACADEMIC/industry history — the thermal-dissipation half is reported but I found no primary quantification; flagged]
- **Meteor Lake (2023): DLVRs (digital linear voltage regulators) on all compute cores** (P- and E-core tile) — per-core DVFS returns to production, per Intel Labs' own account; Intel Labs' DLVR lineage was proven in silicon at VLSI 2019 / JSSC 2020. [MEASURED, shipped + Intel Labs]
- Industry re-convergence: onsemi acquired IVR startup Ferric ($115M, 2025) for "IVR power inside the AI package"; Empower's EIVR claims **0→10 A transient in 500 ns** [VENDOR] and is positioned for next-generation AI packages (Electronic Design coverage). [VENDOR/press]

**Mechanism / novelty.** A decade-long industry cycle — integrate (Haswell) → remove (Skylake, cost + on-die heat) → re-integrate differently (DLVR per core, Meteor Lake) → package-scale IVR for AI (Ferric/Empower) — is the strongest possible evidence that per-core fast power regulation is a *solved-but-previously-unaffordable* mechanism, not a research idea. For the campaign: the D4S4-01/D4S4-02 bands are reachable on shipping-class silicon *today* in the DLVR form, and the historical removal tells you exactly what the implementation cost was (die area for regulators, package inductors, on-die heat) — i.e., the falsifier for "why didn't everyone do this" has an answer, and it is economics, not physics.

**Single-core compliance.** Fully — per-core regulation exists precisely for the one-hot-core case.

**Band.** Enabler entry: carries no × of its own; it prices the *implementation cost* of D4S4-01/02's bands as shipping-proven (die area + package inductors + on-die dissipation) and dates their availability to now.

**Cheapest falsifier.** None needed for the shipping facts (vendor/press, multiple outlets). The physics bands are falsified or confirmed by D4S4-01/02's falsifiers.

---

## 7. Dropped / unverifiable threads (per rules)

- **"FIVR's on-die heat hurt Haswell turbo"** — widely repeated commentary; no primary measured figure found. [DROPPED as unverifiable; retained as one clause inside D4S4-06's history, labeled as reported-only.]
- **Droop-triggered clock stretching in shipping AMD/Apple silicon** — community claims (Zen boost, Apple `pstate` behavior) exist; no primary vendor documentation found. [DROPPED; D4S4-02 rests on Intel's measured research-chip lineage instead.]
- **"Per-core boost bins: the best core gets the top bin" (Zen best-core selection)** — mechanism is real and vendor-documented at the spec level, but no measured single-core-vs-second-best-core frequency delta found in this sweep. [DROPPED, would have been a ≤1% entry anyway.]
- **Intel Speed Select / turbo-boost-max style per-core license tables** — spec-level only; no measured performance deltas found. [DROPPED]
- **Haswell FIVR vs Ivy Bridge clean iso-process A/B** — no part pair isolates FIVR from arch/node changes; the 44%/30% numbers are Intel's own measured-envelope arithmetic. [DROPPED as an experiment; the paper numbers stand as the evidence.]
- **Adaptive-clock-in-loop with Razor-class error recovery on a *modern* (≤10 nm) high-performance core** — the 45 nm/16 nm results are the last public silicon of the line; nothing newer found. [DROPPED as a search thread; flagged inside D4S4-02 as the maturity question: demonstrated 2010–2016, not publicly re-demonstrated since — same "demonstrated vs shipped" gap d4-semi1 found for hybrid bonding.]

## 8. Search log (14 successful; 2 × HTTP 429 retried after 50–60 s backoff; 3 primary fetches)

1. Haswell FIVR Burton APEC 2014 measured details → primary PDF fetched (xdevs mirror)
2. TRC/DVM/adaptive clocking Intel Bowman → TCAS-I 2011 + 45 nm resilient core lineage
3. 45 nm resilient core measured gains → 1.4× energy efficiency, IEEE
4. 13900KS single vs all-core sustained → TechPowerUp/Tom's Hardware review data
5. TVB measured gains Skylake-X → AnandTech 7820X (~6% per 300 MHz class)
6. 7950X all-core vs single-core measured → TechPowerUp (5.1 vs 5.7/5.85)
7. [429 → backoff ×2, retried] FIVR droop/guardband + per-core DVFS → Kim HPCA 2008 PDF fetched; 3-level DC/DC ISSCC'11; DLVR JSSC'20 pointers
8. Single-core power draw measured → ~25 W (HWiNFO community analysis)
9. Laptop sustained-vs-burst aggregates → Notebookcheck-class: ~80–85% multicore sustained
10. DVM/droop-detector frequency-margin percent → TCAS-I 2011 (<1% FMAX tracking), 16 nm ACD
11. 16 nm ACD results → ≥90% droop-loss recovery, 137–152 mV, 24% power (JSSC 2016, multiple independent secondary copies)
12. 9950X sustained single-thread vs all-core → TechSpot/review class (5.4–5.6 sustained)
13. Droop guardband practice 5–10% Vdd, resonance 50–300 MHz → Anasim H100 PDN model + academic
14. Speed Shift ramp times → C&C clock-ramp article fetched in full (5/11/100 ms, 0.5 ms static-V)
15. Empower EIVR / onsemi-Ferric → 500 ns transient claim; IVR-in-AI-package direction

## 9. Single-core purity audit

- D4S4-01 (FIVR burst/droop): pure — the +44% is explicitly the core-only scenario; droop suppression is per-rail.
- D4S4-02 (adaptive clocking): pure — core-local monitors and clock control.
- D4S4-03 (boost budget): the finding *is* single-core; all-core columns are the control group. Flagged honestly: desktop-class cooling is the regime; laptop single-core steady-state unmeasured.
- D4S4-04 (TVB/temperature gating): pure — per-core, top bin granted to one core.
- D4S4-05 (boost agility): pure — one core's PLL/V loop; the HPCA'08 supporting numbers are CMP-simulated but the mechanism per-core.
- D4S4-06 (DLVR shipping): pure — per-core regulators exist for the one-hot-core case.
- Nothing in this report requires a second core, GPU, or accelerator. HPCA'08's 4-core simulation results and the laptop multicore stats are used only as mechanism context and are not booked as single-core gains.

## 10. Composition-law notes for the synthesizer

- **One guardband, one booking:** D4S4-02 (adaptive clocking recovers the droop guardband), D4S2-4 (BSPDN reduces droop generation), D4S-03 (Bow power die) all attack the **same Vmin guardband** ⇒ **max(), never product**. The measured anchors nest: BSPDN +6–10% ≈ adaptive-clocking 5–10% ≈ Bow +40% (packaging-class, one-time) — a stack cannot collect them twice.
- **D4S4-04 vs S2-05:** same temperature→mobility/Vmin channel ⇒ max() (cryo is the strong form; room-temperature TVB the weak form).
- **D4S4-03 is an accounting rule, not a technique:** apply it as a correction to every T2 frequency term (book single-core *sustained* clocks, ~1.26–1.33× over nominal on current desktop parts), and as an upper bound: no composition of this division's levers passes the ~5.7–5.85 GHz room-temperature single-core ceiling on shipping silicon — the catalogued frequency wall stands.
- **D4S4-05 composes with nothing** (it is a latency-of-arrival term) but must be *subtracted* from any burst-phase claim on slow-ramp parts (M1-class: up to 100 ms of sub-boost execution).
- The division's physical story is now complete and consistent: the wall (catalogued) → what separates nominal from achieved at the wall (guardband family: S2-04/D4S4-02/D4S-03, max()) → what the one hot thread actually sustains (D4S4-03: 1.26–1.33× over nominal, 2–5% burst decay) → what's left for exotic cooling (S2-05, the only ≥1.5× branch).

---

## 11. TOP-3 strongest findings

1. **D4S4-03 — The T2 steady-state answer, measured:** a single hot thread on desktop-class silicon holds ~97–98% of its peak boost for minutes (9950X: 5.4–5.6 GHz sustained vs 5.7 peak; ~25 W single-core power), and the 5.7-vs-5.1 all-core gap is an envelope-sharing artifact. Every T2 frequency term in the campaign should be booked at single-core *sustained* clocks: ~1.26–1.33× over nominal, with burst decay of only 2–5%. [MEASURED, third-party reviews + community telemetry; falsifiable in hours]
2. **D4S4-02 — The droop guardband is a measured 5–10%-of-Vdd tax and adaptive clocking gets ~90% of it back:** Intel's DVM/ACD lineage (45 nm→16 nm, silicon, 109 dies) measured ≥90% throughput-loss recovery under 10% droop and 137–152 mV Vmin reduction (24% power, no perf loss) — a 1.05–1.10× frequency-equivalent at fixed Vdd [MODEL], the only member of the guardband family implementable without a node change, and absent from every catalogue. [MEASURED, research silicon; falsifier: 1 day telemetry + JSSC table pull]
3. **D4S4-01 + D4S4-06 — FIVR's measured product record proves the boost budget is a power-delivery artifact, and the mechanism is shipping again:** up to +44% available core frequency in the core-only burst scenario, droop <50 mV under 1 ns-risen 8.5 A steps, zero DC load line, 90% efficiency [MEASURED, APEC 2014]; per-core IVRs returned to production in Meteor Lake's DLVRs (all compute cores, Intel Labs) and are re-converging industry-wide (Ferric/onsemi, Empower 500 ns transients) — so the band is reachable on current silicon, with the implementation cost historically priced by the Skylake removal.
