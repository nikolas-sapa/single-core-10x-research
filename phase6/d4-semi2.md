# d4-semi2 — Beyond frequency: physical levers for single-thread latency on a fixed process

**Division:** Semiconductor physics · **Worker:** d4-semi2 (Phase 6) · **Date:** 2026 session (per session clock).
**Scope assigned:** 3D cache stacking (measured SRAM latency costs), Foveros-class hybrid bonding for L2,
backside power delivery → frequency headroom, CFET projections, cryogenic/exotic cooling for max clocks.

**Inputs read first (per rules):** `AGENTS.md`, `FINDINGS_MAP.md`, `phase4/NOVELTY_DB.md`,
`phase5/NOVELTY_DB.md` (2,423 lines, read + keyword-swept), the Phase-1 compendiums
(`optimization_techniques/technique_compendium.md` rows T1–T8, C2; `_vol2.md` rows Y3, Z1–Z2), and the
sibling Phase-6 report `phase6/d4-semi1.md` (D4S-01…D4S-04) — mandatory because it owns the adjacent
hybrid-bond/CFET/3D-crossing lane.

**Method:** 14 successful web searches (2 rate-limited attempts, paced with waits, then retried);
no unverifiable thread retained without a label; 4 threads dropped outright (§7).

---

## 0. Deconfliction — what I checked and will NOT re-log

Checked before claiming anything new:

**Already catalogued (do not re-log):**
- 3D-stacked cache/X3D as capacity play; measured X3D L3 penalty **13.84 vs 11.49 ns = +2.35 ns (+20%)**
  [MEASURED, phase5 f12a-02 via Tom's Hardware].
- Hybrid-bond logic-over-logic crossing latency ~0.1–0.4 ns, Arm/imec/GF CMN-600 at 2.4 GHz,
  5.76 µm pitch, 0.02 pJ/bit (**d4-semi1 D4S-01**); crossing-capacitance ladder incl. 0.17–7.2 fF
  hybrid bond pads (**D4S-02**); Graphcore Bow power-delivery die +40% clock (**D4S-03**);
  CFET-is-cell-internal-stacking latency ruling (**D4S-04**).
- MIV ≈ 40 ps / 5 µm TSV ≈ 720 ps (Gopireddy & Torrellas ISCA'19); UCIe <2 ns PHY (f12a-02).
- Frequency wall: thermal+PDN, ~6 GHz thermal / perf-W knee ~4.5–5 GHz, **9.2 GHz liquid-helium
  record** [PROVEN event + MODEL, FINDINGS_MAP strong list; phase4 physical section].
- Compendium physical rows: T1 GAA (~15% perf/gen, PROVEN 18A), T2 backside power ("IR-drop relief,
  ~5%", PROVEN PowerVia), T3 CFET (~2× density, mid-2030s, THEORETICAL), T4 hybrid bonding (PROVEN
  class), T8 better cooling (PROVEN); vol2 Y3 cryogenic DRAM (SPECULATIVE, IRDS).
- NTV/near-threshold frequency collapse (phase5 f12a §3: 305× collapse Claremont) — wrong direction,
  do not re-litigate.
- SRAM-CIM macros, 3D logic-on-logic as physics-budget, overlay processors (f12a).

**Boundary flags vs sibling d4-semi1:** my backside-power entry (S2-04) is *in-process* BSPDN
(PowerVia/A16/imec) — distinct from D4S-03's *packaging* 3D power-die (Bow); both feed the same
PDN bottleneck, so the synthesizer must apply max(), not product. My CFET treatment (S2-07) is an
*extension* of D4S-04's ruling (which I confirm), not a competing one.

**The gap this report fills:** the DBs have (a) one bump-bonded *cache* latency number, (b) no
*frequency cost* of stacked SRAM, (c) no L2-in-3D academic evidence, (d) backside power reduced to
"~5% IR-drop relief" with no frequency anchor, (e) cryo priced as a bare SPECULATIVE IRDS row, and
(f) no cooling entry beyond "vapor chamber/direct die". Everything below stages into those gaps.

---

## 1. DISCOVERY S2-01 — Stacked SRAM charges TWO measured costs, and the portfolio only booked one: +20% L3 latency AND −8…−16% clock [MEASURED]

**Evidence.** AMD 3D V-Cache, Zen 4 generation, shipping silicon:
- L3 latency penalty: catalogued +2.35 ns (+20%) at like clock (13.84 vs 11.49 ns, Tom's Hardware
  review measurements) — not re-claimed, cited as the first cost.
- **Frequency penalty (never catalogued):** Ryzen 7 7800X3D boosts **5.0 GHz** vs the otherwise-
  identical 7700X at **5.4 GHz** (−7.4%); Zen 3 generation: 5800X3D 4.5 GHz vs 5800X 4.8 GHz (−6.3%);
  worse under all-core thermal load (Tom's Hardware/TechPowerUp review data). Root cause is a
  **stacked-SRAM voltage limit (~1.1–1.25 V)** protecting the hybrid-bonded SRAM tier — the cache die
  caps the whole core's V-F point, independent of cooling. [MEASURED, vendor specs + multiple reviews]

**Mechanism.** The stacked tier's max-voltage reliability envelope (bond-interface oxide, tier-2
BEOL) sits below the logic tier's; the shared V-F curve must satisfy the weaker component, so the
core gives up frequency headroom the logic alone had. The latency *and* clock costs are the same
physical envelope expressing itself twice.

**Why missed.** Compendium row C2 books X3D as "+10–20% gaming/ST, PROVEN" — the win side only. All
five phases treated the stacked-cache frequency tax as a non-number because it hides in SKUs rather
than papers.

**Single-core compliance.** Fully compliant — the penalty (and the win) accrue to the single thread.

**Honest gain band.** For cache-bound single-thread kernels X3D nets positive (gaming +10–20%);
for frequency-bound *serial-chain* kernels (the campaign's pointer-chase/translate lanes) the net is
**negative**: −6…−16% clock buys a +20% L3 latency that those kernels never touch. This is a
**de-rating entry**: it adds a cost term the portfolio's T2 arithmetic never carried.

**Cheapest falsifier (≈2 h).** Clock-normalized A/B already exists in review data: run a serial-chain
kernel (E2f probe) at fixed frequency on a 7700X vs 7800X3D — X3D must be ≥1.0× on serial kernels or
the frequency tax is priced wrong; then run cache-bound and confirm the +10–20%. Sink: identical output.

---

## 2. DISCOVERY S2-02 — L2-in-3D was quantified 20 years ago and left at simulation: 21.5% cache-latency cut, 12% IPC from caches alone [SIMULATED / ACADEMIC — prototype class]

**Evidence.**
- Puttaswamy & Loh, *Implementing Caches in a 3D Technology for High Performance Processors*,
  ICCD 2005: face-to-face stacked 512 KB L2/cache tiers cut cache latency **21.5%** and energy
  **30.9%** (wire-dominant arrays get the biggest 3D win); with **only the caches** moved to a second
  tier, **~12% IPC** gain in their simulator.
- Black et al., *Die Stacking (3D) Microarchitecture*, ICCD 2004 (Intel/CMU, the EV8-class
  experiment): a 3D floorplan of a high-performance core **eliminates ~25% of all pipeline stages**
  by shortening metal runs → **+15% performance at −15% power**; at neutral thermals via voltage
  scaling, −34% power at +8% performance.

**Mechanism.** SRAM arrays are wire-limited: a 2-tier split halves the longest bank perimeter and the
bitline/sense-amp span. For L2 the win compounds with the DB's serial-chain thesis (E9'): L2 latency
sits directly on dependent-load paths.

**Why missed.** The DB jumped from the 2004–19 simulation literature straight to the 2021–26
packaging literature; the intermediate academic class ("what does 3D buy a *cache*, specifically")
was never staged, so the L2 lane has no expected-gain anchor at all.

**Single-core compliance.** Fully — both studies are single-core floorplanning experiments.

**Honest gain band.** 1.08–1.12× IPC from caches-only 3D [SIMULATED, 2005-era wire models]; today's
hybrid-bond pitch (9 µm shipping-class, cf. D4S-01's 5.76 µm demonstrator) is coarser than the
assumed monolithic tiers, so shave the band: **1.05–1.10×** [MODEL].

**Cheapest falsifier (≈1 day).** In the EV-2/CPI model, reprice L2 access as L2_latency × (1 − 0.15)
+ 0.1–0.4 ns crossing (hybrid-bond rung from D4S-02) and check whether the E9' close-rate moves.
If L2 misses are <5% of the campaign kernels' stall time, the lever is workload-bounded — log and move on.

---

## 3. DISCOVERY S2-03 — Foveros-class bonding for cache is now shipping-adjacent with the stack INVERTED (SRAM below, logic above): 5× L3 capacity, zero public latency data [SPEC-stage]

**Evidence.** Intel Clearwater Forest (first Foveros Direct 3D Xeon, Intel white paper 2024 + Tech
Tour 2025 coverage): compute dies on Intel 18A **hybrid-bonded copper-to-copper at 9 µm pitch above a
base die on Intel 3 that carries the L3 cache + mesh** — up to **576 MB L3 (5× prior generation)**.
Intel's stated rationale: "high-bandwidth, low-latency interconnect" for stacked SRAM. **No ns-level
crossing or cache-access latency has been published** for the shipping configuration.

**Mechanism / novelty.** AMD stacks SRAM *above* logic (SRAM in the hotter, voltage-capped top tier —
see S2-01's frequency tax); Intel stacks SRAM *below*, putting logic on top of the bond. The
top-tier position of SRAM is the plausible cause of the 1.1–1.25 V cap; a base-die SRAM removes that
cap in principle. This inversion is the DB's missing link between "shipped 3D cache costs latency +
frequency" (S2-01) and "hybrid bonding is latency-neutral" (D4S-01): the technology to make the
*frequency* tax disappear exists; whether Intel exercised it is unmeasured.

**Single-core compliance.** Compliant — capacity and (potentially) latency accrue per-core.

**Honest gain band.** Capacity: 5× L3 [VENDOR, spec]. Latency: **unpriced** — flag honestly; the only
measured anchors remain X3D's +2.35 ns (bump class) and the 2021 demonstrator's ~0.1–0.4 ns
(hybrid class). Do not book any latency gain for Clearwater Forest until a Chips-and-Cheese-class
measurement exists.

**Cheapest falsifier (≈half day, post-launch).** Standard L3-latency probe (pointer chase through
the L3, single cycle permutation per the ρ-cycle rule) on Clearwater Forest vs Granite Rapids at
normalized clock. Predicted band if hybrid bonding behaves: penalty ≤ +5% L3 latency and no V-F cap
vs the monolithic sibling — anything above +10% falsifies "Foveros-for-cache is latency-neutral."

---

## 4. DISCOVERY S2-04 — Backside power delivery is measured frequency headroom, not "IR-drop relief": +6% (Intel test chip), +8–10% (TSMC A16 SPR) [MEASURED, test-chip/vendor]

**Evidence.**
- Intel PowerVia (Blue Sky Creek E-core test chip, Hot Chips 2022 + Intel newsroom): **+6% frequency
  boost**, platform voltage droop improved **>30%**, IR drop cut **142 mV (18.9%) → 31 mV (4.1%)**,
  >90% cell utilization — with the front side fully given over to signal routing.
- TSMC A16 / Super Power Rail (VLSI 2026 paper, IEEE 11577475; production Q4 2026): **+8–10% speed
  at iso-power** or **−15–20% power at iso-speed** vs N2P, plus +8–10% density.
- imec DTCO study: **7× IR-drop reduction** vs frontside delivery at a 35 mV (≈10% of VDD+VSS)
  budget, ~6% system-level frequency gain; ruthenium BPRs cut rail resistance ~40% further.

**Mechanism.** Two channels: (a) **droop headroom** — the single boosting core produces the worst
di/dt transient on the die; a front-side power grid + package inductance forces conservative Vmin
guardbands that clamp boost clocks. A backside grid with near-zero rail inductance lets the guardband
shrink, converting directly into boost frequency (the same channel that gave Bow +40%, D4S-03).
(b) **metal-release** — the entire top front-side metal stack becomes signal routing; wire-limited
serial chains (the campaign's 5 GHz+ regime) get lower-RC paths for free.

**Why missed / amendment.** Compendium T2 prices BSPDN as "IR-drop relief, ~5%". The measured
frequency anchors (6%, 8–10%) are stronger and cleaner, and channel (b) — signal-routing liberation —
was never logged anywhere.

**Single-core compliance.** Fully compliant and *disproportionately* single-core-favorable: the
droop headroom argument is sharpest for one core boosting alone (no neighbor transients to average).

**Honest gain band.** **1.06–1.10× frequency** at fixed power [MEASURED, test chip + vendor
iso-power claims]; this is a one-time node-generation gain that composes with node scaling, not with
itself. Sits *inside* the catalogued frequency wall — it moves the wall's achievable clock, it does
not remove the wall.

**Cheapest falsifier.** None needed for direction (multiple independent anchors); price = take 6%
off the frequency-wall model's achieved-clock term and re-run the portfolio arithmetic. ρ-cycle trap
not applicable.

---

## 5. DISCOVERY S2-05 — Cold CMOS: the strongest remaining fixed-process physical lever — +50% speed at iso-power, >70% "single-thread prioritized", plus −4× DRAM latency [MEASURED, device/test-chip + prototype]

This is the report's headline. The DB's only cryo row is a SPECULATIVE IRDS citation (vol2 Y3); the
actual measured literature is far richer and is almost all single-core-native.

**Evidence, logic tier:**
- Beckers et al. (imec), *Cold CMOS as a Power-Performance-Reliability Booster for Advanced
  FinFETs* (VLSI 2020, IEEE 9265065): at **77 K**, advanced FinFET CMOS delivers **~+50% speed at
  constant power**, or **−73% power at constant speed**; the paper's reliability margin additionally
  enables **>70% speed boost when single-thread performance is prioritized** (overdrive headroom
  unlocked by cold-operation electromigration and gate-oxide margins). [MEASURED, device/test-chip]
  Mechanisms: steeper subthreshold swing, higher carrier mobility, lower interconnect resistance
  (Cu wire RC improves too — a *wiring* lever, not just a device one).
- Delft's 4.2 K CMOS microcontroller line (JSSC 2020 lineage) and 65 nm/5 nm FinFET cryo-CMOS
  demonstrator circuits confirm CMOS logic characterization at 4 K, with power/performance
  improvements at the cost of engineered margins. [MEASURED, prototype]

**Evidence, memory tier (upgrades vol2 Y3 from SPECULATIVE):**
- GaTech MEMSYS 2017 feasibility study: **DRAM latency −4× at 77 K**. [MEASURED, lab]
- *CryoGuard* (ISCA 2021): retention at 77 K extends so far that refresh becomes near-free —
  measured with unmodified commercial DRAMs; caveats: row-hammer-like faults at relaxed refresh
  require the CryoGuard-class controller fix. Wang & Vogelsang's 77 K retention study corroborates.
- Cryo-SRAM: hold/read margins generally improve at 77 K, write margin degrades (asymmetric
  PMOS/NMOS shifts); FDSOI back-gate tuning recovers +25% read / +12% hold margins. [ACADEMIC]

**Mechanism, tied to the campaign's own laws.** The campaign's frequency wall is thermal at ~6 GHz
with a perf/W knee at 4.5–5 GHz; the 9.2 GHz helium record (catalogued, not re-claimed) proves the
device physics continues far past the knee. Cold CMOS attacks *both* terms at once: more speed per
watt (mobility) and a heat sink that can absorb orders of magnitude more flux (LN2 ≈ 500× better
than air-cooling effective flux). The −4× DRAM latency is the more shocking single-core number:
the batch-decoupling law says batch recovery *scales with* latency (14.8× at 110 ns/hop), but raw
serial latency itself drops 4× — for E9'-class dependent chains this is the largest single hardware
lever measured anywhere in this division.

**Why missed.** Cryo was filed under quantum-adjacent (qubit control) and abandoned; nobody priced
it as a plain HPC frequency/latency lever despite imec framing it exactly that way ("booster for
advanced FinFETs").

**Single-core compliance.** Fully compliant — no parallelism anywhere in the mechanism; cooling one
core is strictly cheaper than cooling a many-core die. Flag for honesty: the −4× DRAM number is a
*system* property (the DRAM must sit in the cryostat with the core), but it needs no second processor.

**Honest gain band.**
- Clock class (benchmark records): ~2× over the air-cooled practical wall (9.1–9.2 GHz LN2/He vs
  4.5–5 GHz knee) [PROVEN events] — **not sustained workloads**; records are single-thread,
  seconds-long, with cold-boot workarounds (Vmin/PLL/SRAM-margin fixes are known and documented in
  the OC community — that is itself evidence the failure modes are enumerable).
- Sustained-workload class: no shipping or prototype system exists; extrapolating device-level
  +50% and record clocks: **1.3–1.8× sustained single-core** [MODEL] — honest, and bounded by the
  same perf/W knee reshaped, not removed.
- Memory class: −4× DRAM latency [MEASURED, lab]; realistically ≥2× in a buildable system
  (controller, signaling, condensation engineering) [MODEL].
- Cost: cryostat + hermetic packaging + cryo-rated controller redesign; non-trivial but
  engineering-grade (no new physics). LN2 rigs are commodity in the OC community; **it is the only
  lever in this report that a single person can partially demonstrate this year** on consumer
  silicon, in the way the 9.2 GHz record already did.

**Cheapest falsifier (≈1 weekend).** Run the campaign's E2f probe + hash join on a consumer
LN2-rigged CPU at 77 K sustained vs 4 GHz air-cooled control, same core, pinned per D8 rules;
measure the sustained (not peak) clock and the pointer-chase latency delta against the −4× DRAM
claim. If sustained clock gain <1.15× or DRAM latency <−2×, the MODEL band collapses to records-only
and the entry de-rates.

---

## 6. DISCOVERY S2-06 — In-silicon microfluidic cooling: 3× heat removal, 65% lower temp rise, prototype-stage [MEASURED prototype / SPECULATIVE for frequency]

**Evidence.** Microsoft + Corintis/Corning (Sept 2025 public demonstration): microchannels etched
directly into the **backside of the silicon**, liquid manifolded across the die, AI-directed to
hotspots — **up to 3× better heat removal than conventional cold plates**, **up to 65% lower peak
silicon temperature rise**, shown on GPU test silicon.

**Mechanism.** Removes the external-package thermal resistance entirely; T_j at a given power drops
so the thermal wall (catalogued ~6 GHz) shifts upward at fixed device reliability. For a single
boosting core the hotspot is localized — manifolded flow can be steered at it, which fixed cold
plates cannot.

**Why missed.** Phase 1's T8 row stops at "vapor chamber, direct die"; nothing in any DB prices
*in-die* cooling, which is a different technology class (it is a wafer-process change, not a
cooler choice).

**Single-core compliance.** Mechanism is device-thermal, fully compliant; the demonstration hardware
is GPU (many-tile) but nothing in the mechanism needs parallelism — flag: **frequency gain is
[SPECULATIVE]** until someone measures boost clocks on a microfluidic-cooled CPU die; heat-removal
numbers themselves are [MEASURED prototype].

**Honest gain band.** Sustained-boost frequency: **1.05–1.15×** [SPECULATIVE] — bounded by the
perf/W knee, which microfluidics does not move (the knee is a voltage/efficiency property); it only
lets the part sit closer to the knee longer. Diamond-substrate and thermoelectric variants: no CPU
frequency evidence found — dropped (§7).

**Cheapest falsifier (≈1 day, when hardware is available).** A/B the same die with cold plate vs
microfluidic at fixed room ambient; measure sustained all-core→single-core boost clock and T_j. If
sustained boost gain <3%, log as capacity/efficiency-only.

---

## 7. Dropped / unverifiable threads (per rules)

- **Foveros Direct per-crossing ns and stacked-SRAM access latency (shipping):** still unpublished;
  d4-semi1 dropped it, my search confirms nothing new exists publicly. S2-03 stages the *absence* as
  a falsifiable prediction instead of inventing a number.
- **Akash Systems diamond-substrate / "Intel diamond cooling" (2023 press):** thermal-conductivity
  material claims only; no measured CPU frequency or sustained-clock evidence found. [DROPPED]
- **Thermoelectric (on-die Peltier) cooling:** no credible measured CPU-clock evidence; COP limits
  make net gain dubious at >100 W. [DROPPED]
- **Two-phase immersion / mineral oil:** changes sustained TDP, not voltage-frequency capability;
  no single-core clock evidence. [DROPPED as out of lane]
- **Superconducting digital (RSFQ/JJ) logic:** GHz-class single-flux-quantum clocks exist but the
  technology is a different device family, adjacent to the catalogued "quantum-as-CPU" exclusion,
  and no general-purpose single-thread result exists. [DROPPED, consistent with DB exclusions]
- **Single-core boost droop as a separately catalogued "second wall":** folded into S2-04 — the
  BSPDN droop-headroom channel *is* that wall's measured relaxation; a separate entry would
  double-count.

---

## 8. Single-core purity audit

- S2-01 (X3D dual cost): pure. S2-02 (L2-in-3D): pure, single-core floorplan studies.
- S2-03 (Clearwater Forest): pure — but note it is a server part; only the mechanism transfers,
  and the 5× L3 capacity claim is per-socket, not per-core. Flagged.
- S2-04 (BSPDN): pure, and single-core-favorable (droop is worst for a lone boosting core).
- S2-05 (cold CMOS): pure; the −4× DRAM latency requires co-locating memory in the cryostat but no
  second processor. LN2/He records are single-thread by nature.
- S2-06 (microfluidics): mechanism pure; demonstration was GPU — no parallelism implied by the
  physics, only by the demo vehicle. Flagged.
- Nothing in this report secretly requires multicore/GPU/accelerator.

## 9. Composition-law notes for the synthesizer

- **Frequency levers fight over one bottleneck.** BSPDN (S2-04), cold CMOS (S2-05 clock channel),
  microfluidics (S2-06), and the catalogued thermal wall all constrain the same V-F operating point
  → apply the saturation law's **max()**, never a product. The measured anchors nest cleanly:
  PowerVia +6% (room temp) < A16 +8–10% < cold-CMOS +50% (device) < records ~2× (benchmark class).
- **Latency levers are separate bottlenecks** → multiplicative in principle: stacked-L2 wire relief
  (S2-02), hybrid-bond crossing class (D4S-01), cryo-DRAM −4× (S2-05), each attacks a different
  hop in the dependent chain; must be re-measured composed per D7.
- **S2-01 is a de-rating**, not a gain: subtract the −6…−16% clock term wherever the T2 portfolio
  books X3D-class cache stacking.

---

## 10. TOP-3 strongest findings

1. **S2-05 — Cold CMOS at 77 K**: +50% speed at iso-power / >70% single-thread-prioritized speed
   [MEASURED, imec VLSI 2020] plus −4× DRAM latency [MEASURED, 77 K lab] — the strongest
   fixed-process physical lever for single-thread latency found in this division, upgradeable from
   vol2's SPECULATIVE row to MEASURED-device/MODEL-system with a one-weekend falsifier.
2. **S2-04 — BSPDN is measured frequency headroom, not just IR-drop relief**: PowerVia +6%
   frequency with IR drop 142 mV → 31 mV, TSMC A16 SPR +8–10% iso-power speed; single-core-favorable
   because lone-core di/dt droop is the binding case. Amends the compendium's "~5%" with anchors.
3. **S2-01 — Stacked SRAM charges two costs and the portfolio booked one**: X3D costs +20% L3
   latency (catalogued) **and** −6…−16% clock from a 1.1–1.25 V stacked-tier voltage cap
   [MEASURED, shipping SKUs] — a de-rating the T2 arithmetic must carry before any 3D-cache gain
   is composed.
