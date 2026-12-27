# Semiconductor Technology: What Physics Allows

Question (brief §4C): are higher single-core frequencies viable, and what do device
and packaging technologies actually contribute to a 10× target?

## 1. Where frequency stands, physically

- Shipping single-core boost ceiling: **6.0 GHz** (Core i9-13900KS, 2023; also Raptor
  Lake refresh parts). Air/liquid cooling, silicon, mature FinFET/Intel-7 class
  process. [PROVEN — ARK-2]
- Our alpha-power-law envelope (`modeling/scripts/power_model.py`), calibrated to two
  shipping data points (4.2 GHz @ ~1.2 V; 6.0 GHz @ ~1.45 V), shows:
  - perf/W peaks near today's operating point and *declines* above ~4.5–5 GHz;
  - beyond ~6.2–6.5 GHz at 1.5 V the model cannot sustain f_max at all;
  - a naive 10× by frequency (42 GHz) is off by an order of magnitude — not a plan.
- Historical ceiling evidence: Pentium 4 hit 3.8 GHz in 2004; 20 years later the
  ceiling is 6.0 GHz. **~1.5× in two decades** at the envelope edge. Frequency is a
  minor contributor to any 10×.

## 2. Device technology roadmap (IRDS 2023; vendor announcements)

| Technology | Status (2025) | Credible gain for single-core | Class |
|---|---|---|---|
| GAA nanosheets (TSMC N2, Intel 18A RibbonFET) | HVM 2025 | ~15% perf or ~30% power vs prior node | PROVEN (Intel 18A HVM per Intel; TSMC N2 vendor-claimed) |
| Backside power (PowerVia) | shipping in 18A | ~5% perf (IR drop relief), better density | PROVEN event |
| CFET (stacked complementary FETs) | lab demos, IRDS mid-2030s | ~2× density; ~10–20% perf/power | THEORETICAL |
| 2D channel materials (MoS2 etc.) | lab | none proven at scale | THEORETICAL |
| III-V / high-mobility channels | research | historically promised, never shipped at scale | THEORETICAL |
| Cryogenic CMOS | research (quantum-adjacent) | not a single-core path | SPECULATIVE |
| Superconducting/logic (RSFQ) | research | GHz-class clocking at mW, but no DRAM interface; ecosystem absent | SPECULATIVE |
| Optical interconnect on die | research | bandwidth, not latency, for short hops | SPECULATIVE |

**Conclusion:** device technology provides ~1.15–1.3× per generation this decade —
necessary but able to contribute at most ~1.25–1.4× over our baseline within the
decade. Everything else must come from architecture, software, and algorithms.
This matches the milestone model's `freq` factor of 1.25×.

## 3. Thermal, power delivery, and package

- Power delivery: backside power (PowerVia) reduces IR drop, aiding boost sustain;
  integrated voltage regulators allow per-domain DVFS.
- Thermal: single-core hotspots >100 W/mm² need die-level heat spreading; 3D stacking
  (SoIC/Foveros Direct, Cu-Cu hybrid bonding) improves heat extraction paths but adds
  thermal coupling between stacked tiers — the classic trade.
- **3D integration as an architectural lever (important):** stacking large SRAM (or
  DRAM) directly on the core changes the L3/DRAM latency equation from ~40–300 cycles
  toward ~20–60 cycles for stacked-memory accesses. This is a *packaging* contribution
  worth up to ~1.3–1.6× on W2 [MODEL, from cpi_model sensitivity: halving effective
  DRAM latency ~doubles W2 headroom]. Apple's UltraFusion and AMD X3D (3D V-Cache)
  are the shipping existence proofs of the packaging technology (X3D: up to +15–20%
  gaming single-thread from 64–128 MB stacked L3 [AMD-3]).

## 4. Wire delay and interconnect

- At advanced nodes, wires do not scale with transistors; long wires dominated core
  design since 90 nm (global wires ~constant latency per mm). Consequences:
  - distributed µarchitectures (clustered schedulers, tiled cores) beat monolithic ones;
  - 3D stacking mitigates by shortening critical global wires vertically.
- Any 10× design must be *cluster-distributed* — e.g., two or four execution clusters
  (Apple's dual-cluster Firestorm; Zen 5's dual front end) rather than one giant
  scheduler. [PROVEN design direction]

## 5. New substrates — honest assessment

- **Photonics:** wins are bandwidth/distance, not single-core latency; irrelevant for
  T3 except in I/O-heavy domains.
- **Analog/in-memory matrix compute:** order-of-magnitude energy wins on dense GEMV
  (research: ISSCC/Nature Electronics demos), but precision, programming, and
  integration as a *core-internal unit* are unsolved. Domain-specific T1 contributor
  at best. [ACADEMIC/SIMULATED]
- **Neuromorphic:** different computation model entirely; not a single-core CPU path.
- **Quantum:** not applicable to general-purpose single-core performance.

## Bottom line for the roadmap

Semiconductor technology contributes: ~1.25× frequency/perf at iso-power (GAA+backside
power, one node), ~1.3–1.6× effective memory-latency reduction via 3D-stacked caches,
and enables (does not deliver) the clustered wide-core designs. It is a *multiplier
capped near 1.3–1.5×* — the 10× must be architected.

## References
DEN-1, MILL-1, SAK-1 (physics); IRD-1 (roadmap); ARK-1/ARK-2 (frequency evidence);
AMD-3: AMD 3D V-Cache technical briefings, 2022–2024; Intel newsroom 18A/Panther Lake
(2024–25); Samsung SF3 yield press coverage (2022–24).
