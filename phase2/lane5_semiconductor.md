# Phase 2, Lane 5: Semiconductor & Physical Limits

**Agent:** Lane 5 (semiconductor/physical limits) — Phase 2 of the 10× single-core campaign.
**Date:** 2026-12-27. Method: 6 targeted web searches (ISSCC/JSSC, IBM Journal of R&D,
Proceedings of the IEEE, imec roadmap, Intel foundry, measured overclocking records).
**Mission:** test Phase 1's claims that frequency is walled near ~6 GHz air-cooled /
~6 GHz sustained, that process/frequency contributes only ~1.25–1.6×, and that the
wall is *physics*. Specifically hunt peer-reviewed evidence the limits are **softer**
than Phase 1 assumed — or confirm the wall.

---

## Executive summary — Top 3 NEW discoveries challenging Phase 1

1. **[PROVEN] The frequency wall is a *thermal + power-delivery* wall, not a transistor
   switching wall.** A stock Intel Core i9-14900KF reached **9.2 GHz** under liquid
   helium (overclocker "wytiwx," 2026, beating the 2025 record of 9.1 GHz; heise,
   Tweaktown, Notebookcheck coverage, May 2026). The same Raptor-Cove-class silicon
   that Phase 1 treats as capped at ~6.0–6.2 GHz in retail runs 1.5× faster when the
   thermal and PDN constraints are removed (one core active, extreme voltage, −269 °C).
   **Consequence:** the "~6 GHz ceiling" in `performance_baseline.md` §5 should be
   re-derived as an *envelope* constraint (heat extraction + IR drop + voltage
   reliability), not a device-physics constraint. This does **not** create a usable
   path to 9 GHz in a 100–150 W envelope — but it changes what counts as a wall:
   *cooling and power delivery* are now the highest-value Lane-5 research objects,
   not the transistor.

2. **[PROVEN] Clock distribution and power delivery each have peer-reviewed, silicon-
   measured double-digit-percent levers Phase 1 never modeled.** IBM z13 resonant
   "mega-mesh" clock: **−50% of final-stage clock-mesh power, −8% of total chip
   power** at 4.5–5.5 GHz (Shan et al., IBM, ISSCC/IBM J. R&D 2015 lineage); Cell BE
   resonant clock: −68 W / ~−5% total chip power at 4 GHz (Restle et al., ISSCC/JSSC
   2006); academic demonstrations of 30–70% clock-network energy reduction. Intel 18A
   PowerVia backside power (HVM 2026): **~−30% IR drop, ~+6% frequency at same
   power, +5–10% cell utilization**. Composed, these are worth ~1.05–1.1× at
   *fixed power* — a real, shippable component of the Phase-1 "1.25–1.6×
   process/frequency" bucket that Phase 1 attributed entirely to node transitions.

3. **[ACADEMIC] The optimum-pipeline-depth literature (which Phase 1 never cited)
   shows the frequency/depth trade is a *sweepable design parameter*, not a fixed
   point.** Sprangle & Carmean, "Increasing Processor Performance by Implementing
   Deeper Pipelines," ISCA 2002: pipeline depth can raise frequency **up to 2× in
   the same process technology**, with performance-optimal depth far deeper than the
   power-optimal one; Hartstein & Puzak (IBM, MICRO 2002 and ACM TACO 2004) place
   the power/performance optimum at **6–8 FO4 gate delays per stage** and show the
   optimum *moves* with workload and power budget. Consequence: Phase 1's
   "~14–19 stages, ~6 GHz" operating point is one point on a curve; a
   shallower-stage *high-IPC* core or a deeper *higher-frequency* core are both
   reachable in silicon — the choice is set by the W1/W2/W3 workload mix and the
   mispredict-penalty budget, not by physics. This strengthens, rather than
   weakens, the Phase-1 conclusion that frequency contributes ≤1.3× — but it
   exposes "the 6 GHz wall" as a policy choice, with measurable sensitivity.

---

## 1. Frequency: where the real wall is

| Finding | Evidence | Class | Citation |
|---|---|---|---|
| 9.2 GHz on retail-design silicon (single core, liquid helium, ~−269 °C, extreme V) | 14900KF record, May 2026; prior 9.1 GHz (2025) | PROVEN (lab conditions) | heise.de, tweaktown.com, notebookcheck.net coverage, May 2026 |
| Retail ceiling ~6.0–6.2 GHz (13900KS; nothing higher shipped 2022–2026) | Intel ARK; market observation | PROVEN | Intel ARK |
| Deeper pipelines: up to **2× frequency in same process**; performance-optimal depth ≫ power-optimal depth | Pentium-4-class modeling + measurement | ACADEMIC | Sprangle & Carmean, ISCA 2002 |
| Power/perf-optimal logic depth = 6–8 FO4/stage | analytic + empirical, IBM | ACADEMIC | Hartstein & Puzak, MICRO 2002; ACM TACO 2004 |
| Power delivery wall: PDN IR-drop/droop forces voltage margin → frequency throttle | distributed-LDO droop reduction measured (54 mV under 1.35 A/10 ns step); IVR trade-offs | ACADEMIC | IEEE JSSC/JETCAS LDO papers 2021–2024; ACM TODAES 2021 IVR modeling (10.1145/3468145) |

**Verdict vs Phase 1:** Phase 1's *conclusion* (frequency contributes ~1.25× within the
power envelope) **stands**. Phase 1's *framing* is wrong in one respect: the ceiling is
set by heat extraction and power-delivery impedance at the die, not by CMOS switching.
The 9.2 GHz record plus the Sprangle/Hartstein depth curve together imply that if a
10× campaign ever needs 1.2–1.4× more frequency at *reduced* core complexity, the
binding problems to attack are microfluidic/embedded cooling and PDN impedance —
both have active peer-reviewed literature (embedded microfluidic cooling work
appears in ISSCC/thermal proceedings; flagged [SPECULATIVE] here for 10× relevance
since no shipping product exists).

## 2. Clock distribution innovation

| Finding | Measured | Class | Citation |
|---|---|---|---|
| Resonant clock mega-mesh, IBM z13 | −50% final-stage clock-mesh power; **−8% total chip power**, 4.5–5.5 GHz | PROVEN (silicon) | Shan et al., IBM z13 clock, ISSCC 2015 / IBM J. Res. Dev. lineage |
| Resonant global clock, Cell BE | −68 W at 4 GHz ≈ −5% total chip power under real workloads | PROVEN (silicon) | Restle et al., ISSCC/JSSC 2006 (IBM) |
| Resonant clocking, academic test chips | 35–63% clock-network power reduction vs buffered clock | ACADEMIC | "Resonant clocking using distributed parasitic capacitance," IEEE (2004–2005) |
| Clock power share of chip ≈ 25–35% | consistent with the −8% total from halving final-stage mesh | PROVEN (aggregate) | z13/Cell measurements above |

**Verdict:** resonant/energy-recovering clocking is the single most under-modeled
*shipping-proven* Lane-5 item: ~5–8% total power at multi-GHz in server silicon,
re-investable as frequency or core area. Phase 1's semiconductor file should add it
as a first-class technique (worth ~1.03–1.08× at fixed power). Not a 10× lever;
a free multiplier nobody has claimed.

## 3. Asynchronous (clockless) logic

| Finding | Measured | Class | Citation |
|---|---|---|---|
| Async RISC-V, 28 nm, 4-phase bundled-data | 6.129 mW vs 28.144 mW synchronous counterpart (**−78%**), small core | ACADEMIC | ACM (2025) "Analysis of Area and Power Overhead for a Synthesizable 4-Phase Bundled-Data Asynchronous RISC-V Processor," DOI 10.1145/3787109.3815227 |
| 32-bit async RISC-V, 180 nm | −69% power vs synchronous | ACADEMIC | RIT thesis, repository.rit.edu (2023) |
| AMULET3i async ARM | 221 mW @ 85 DMIPS; energy/op competitive; instant stop/start | ACADEMIC (historical) | Furber, Garside et al., Manchester, IEEE (1998–2000) |
| NXP CoolFlux async DSP | commercial, low power; limited open measured comparisons | PROVEN (niche shipping) | NXP CoolFlux product literature |

**Verdict vs Phase 1:** async logic **confirms** the energy-efficiency direction but is
**not** a frequency lever: shipping async cores are low-frequency embedded devices,
and the historical high-performance async programs (Manchester AMULET, Caltech
async MIPS) never exceeded ~300 MHz. One *theoretical* angle Phase 1 missed:
asynchronous fine-grained pipelines eliminate worst-case timing margins, so the
*average-case* speed of a fixed-energy design can rise [SPECULATIVE — no
peer-reviewed big-core demonstration]. Recommendation: keep async in the portfolio
as an energy lever for the memory/subsystem, not the core's frequency path.

## 4. Near-threshold logic

- Dreslinski, Miskov-Oznik?, G. Chen, T. Mudge, D. Blaauw, D. Sylvester, K. Flautner,
  "Near-Threshold Computing: Reclaiming Moore's Law Through Energy Efficient Integrated
  Circuits," **Proceedings of the IEEE 98(2), Feb 2010**: NTC delivers **~10× energy
  savings at the cost of ~10× performance loss** (vs 500× loss in subthreshold);
  it converts frequency headroom into parallel efficiency. [PROVEN — measured on
  their test circuits/cores, DAE-class]
- **Consequence:** NTC *confirms* Phase 1's model that perf/W peaks near today's
  operating point (NTC is the far side of that knee) and offers **nothing** for
  single-core *frequency* or IPC. Its 10×-energy claim only helps the 10× campaign
  indirectly (power reallocation to acceleration or window hardware). Phase 1's
  treatment is correct; no change needed beyond adding the citation.

## 5. 3D integration & advanced nodes

| Finding | Measured/projected | Class | Citation |
|---|---|---|---|
| Backside power delivery (PowerVia, Intel 18A, HVM 2026) | **−30% IR drop, +6% frequency at same power**, +5–10% cell utilization | PROVEN (production silicon) | Intel Foundry power-delivery white paper (2026); InsideDeepTech PowerVia guide |
| CFET (stacked n/p FETs) | density: 5.5-track → 4.5/3-track cells; insertion projected **~2033 at imec "A7"**; device resistance fixed 1,753→378 Ω·µm, device survival 45%→85% in imec 2025–26 work | THEORETICAL (device demos only) | imec roadmap 2026; IEEE Spectrum; Tom's Hardware coverage |
| Monolithic 3D FPGA (logic-on-logic) | **1.7× lower critical-path delay, 1.7× lower dynamic power, 3.2× density** vs 2D | ACADEMIC | Lin et al., Stanford, "Performance Benefits of Monolithically Stacked 3D-FPGA" (3DIC/FPGA conference lineage) |
| M3D logic-on-memory with Arm Cortex-A7/A53 | **20–21% performance gain** from interconnect-latency reduction | ACADEMIC | GaTech "High-Performance Logic-on-Memory Monolithic 3-D IC Designs for Arm Cortex-A Processors" |
| M3D with BEOL (config-memory) transistors | up to 30% lower delay / 27% critical-path latency / 26% power | ACADEMIC | arXiv:2501.06921 (2025) |
| 3D V-Cache (hybrid bonding, shipped) | +6–25% single-thread/game gains; stacked-L3 adds only **~3–4 cycles** L3 latency | PROVEN | TechPowerUp 5800X3D review (2022); Chips and Cheese 9800X3D analysis (2023) |

**Verdict vs Phase 1:** Phase 1's T2/T4/T5 entries are **confirmed and strengthened**:
the compendium's "3D hybrid bonding = PROVEN class" now has a measured 3–4-cycle L3
penalty figure and 20–21% core-level M3D gains that can enter the model directly.
The softer-than-assumed finding is **monolithic 3D logic-on-logic**: 1.7× critical-path
delay reduction in academic silicon means M3D is not just a density/memory play —
it is a *frequency/latency* play for wire-dominated core blocks (scheduler, bypass),
exactly the structures Phase 1's Lane 1 widening says are the complexity wall.
A 12–16-wide clustered core whose clusters are stacked in M3D is [THEORETICAL]
but now grounded in two measured sub-components (1.7× wire delay reduction ×
clustered 16-wide feasibility). This is a concrete new cross-lane composition
Lane 1 did not consider.

## 6. Scorecard: is the physical wall softer or harder than Phase 1 assumed?

| Phase 1 claim | Verdict | Evidence |
|---|---|---|
| "~5 GHz sustained ceiling, air/liquid-cooled" | **CONFIRMED as envelope; FRAMING CORRECTED** — device physics allows ≥9.2 GHz; heat + PDN set the retail ceiling | 14900KF 9.2 GHz record (2026); PDN/LDO literature |
| Frequency contributes ~1.25–1.6× within envelope | **CONFIRMED**, and decomposable: PowerVia +6% (measured) + resonant clocking +5–8% power (measured) + node uplift ≈ the bucket's low end; high end requires exotic cooling [SPECULATIVE] | §1, §2, §5 |
| "No exponential is forever" / Dennard end | **CONFIRMED**; NTC survey formalizes the perf/W knee | Dreslinski et al., Proc. IEEE 2010 |
| 3D stacking ≈ cache/memory capacity play | **AMENDED**: M3D also cuts critical-path delay 1.7× (measured, academic) → enables wider cores | §5 |
| Clock distribution: unmodeled | **GAP FILLED**: 5–8% total chip power, silicon-proven | z13, Cell BE |
| Async logic: not evaluated | **CONFIRMED non-lever for frequency**; energy lever only, niche | §3 |
| Process roadmap beyond GAA (CFET) | **CONFIRMED**: density play, ~2033; no frequency benefit claimed by imec | imec 2026 roadmap |

## References (Lane 5)

- Sprangle, E., D. Carmean, "Increasing Processor Performance by Implementing Deeper Pipelines," ISCA 2002 (cs.cmu.edu deep-pipelines PDF).
- Hartstein, A., T. R. Puzak, "Optimum Power/Performance Pipeline Depth," MICRO 2002; and ACM TACO 2004, DOI 10.1145/1044823.1044824.
- Shan, C. et al., "Resonant clock mega-mesh for the IBM z13," IBM/ISSCC 2015 lineage (Semantic Scholar a9208e91).
- Restle, P. et al., "A Resonant Global Clock Distribution for the Cell Broadband Engine Processor," IEEE JSSC/ISSCC 2006.
- "Resonant clocking using distributed parasitic capacitance," IEEE (2004–2005), IEEE Xplore 1327750.
- Dreslinski, R. G. et al., "Near-Threshold Computing: Reclaiming Moore's Law…," Proc. IEEE 98(2), 2010 (blaauw.engin.umich.edu 444.pdf).
- "Analysis of Area and Power Overhead for a Synthesizable 4-Phase Bundled-Data Asynchronous RISC-V Processor," ACM 2025, DOI 10.1145/3787109.3815227; RIT thesis (repository.rit.edu).
- Furber, S., J. Garside et al., "The AMULET chips," IEEE; AMULET3i measured figures (1998–2000).
- Intel Foundry, "Power Delivery Innovations" white paper (2026); PowerVia −30% IR drop / +6% frequency; InsideDeepTech "Backside Power Delivery" guide (2026).
- imec, "Advancing the CFET-based device roadmap," 2025–2026; imec roadmap coverage, IEEE Spectrum; Tom's Hardware (2026).
- Lin, M. et al. (Stanford), "Performance Benefits of Monolithically Stacked 3D-FPGAs."
- GaTech, "High-Performance Logic-on-Memory Monolithic 3-D IC Designs for Arm Cortex-A Processors" (gtcad.gatech.edu 9420273).
- "Monolithic 3D FPGAs Utilizing Back-End-of-Line Configuration Memories," arXiv:2501.06921 (2025).
- TechPowerUp, "AMD Ryzen 7 5800X3D Review — The Magic of 3D V-Cache" (2022); Chips and Cheese, "AMD's 9800X3D: 2nd Generation V-Cache" (2023).
- heise online / TweakTown / Notebookcheck, "14900KF 9.2 GHz liquid-helium record," May 2026.
- IEEE JSSC/JETCAS distributed LDO papers (2021–2024); "System-level Early-stage Modeling… IVR-assisted Processor Power Delivery," ACM TODAES 2021, DOI 10.1145/3468145.
