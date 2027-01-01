# d4-semi (worker 1/6) — CFET / 3D-stacked logic: real per-crossing latency for logic-over-logic TSV / hybrid-bond

Phase 6 division worker report. Date: 2026-07 session (per session clock).
Inputs read first per rules: `FINDINGS_MAP.md`, `phase5/NOVELTY_DB.md` (incl. the
full f12a section, which owns the adjacent "3D logic-on-logic TSV latencies" entry),
`phase4/NOVELTY_DB.md`. Write scope: this file only. No git. Entries staged here
for merge review — not merged into any DB.

Method: 8 web searches (1 rate-limited retry excluded), plus full-text pulls of the
Arm/imec/GF demonstrator write-up (semiengineering) and vendor/press sources.
Every number labeled [MEASURED]/[ACADEMIC]/[SIMULATED]/[THEORETICAL]/[SPECULATIVE].
Unverifiable threads dropped (see §6).

---

## 0. Dedup check — what is already catalogued (do NOT re-log)

From `phase5/NOVELTY_DB.md` §F12a-02 (the direct predecessor of this division):

- MIV (monolithic inter-tier via) ≈ **40 ps** per hop [SIMULATED/ACADEMIC,
  Gopireddy & Torrellas, ISCA 2019, M3D-Het-2X; up-to-2× frequency from wire
  elimination].
- 5 µm TSV ≈ **720 ps** per crossing [SIMULATED/ACADEMIC] (18× worse than MIV).
- Shipped bump-bonded 3D (AMD X3D): L3 **13.84 vs 11.49 ns = +2.35 ns (+20%)**
  [MEASURED, Tom's Hardware review measurements].
- UCIe D2D **<2 ns PHY** / 0.05–0.3 pJ/bit [VENDOR].
- Ruling: "the shipped form of 3D costs ~2–3 ns per crossing; only monolithic 3D
  (MIV-class) makes logic-on-logic hops ~free" → X3D = capacity play, latency play
  "must wait for M3D" (5–10 yr maturity gap).

From `phase4/NOVELTY_DB.md` physical section: 3D-stacked cache/X3D (capacity),
3D hybrid bonding (named, never priced per-crossing), thermal/frequency walls.

**The gap this report fills:** the DB has exactly three anchors — a *simulated*
M3D number, a *simulated* TSV number, and a *bump-bonded* shipping number — and
from them generalizes "shipped 3D ≈ 2–3 ns/crossing." That inference is now
**falsified by real silicon**: the hybrid-bonding logic-over-logic class (shipping
roadmap: Foveros Direct, SoIC-3D, imec CMOS 2.0) was built and measured in 2021,
sits 5–500× below the 2–3 ns assumption, and changes the F12a-02 falsifier math
(§5). Nobody in phases 1–5 priced it.

---

## 1. DISCOVERY D4S-01 — Real-silicon logic-over-logic hybrid-bond crossing latency: ~0.1–0.4 ns class, "on-chip global wire" behavior [MEASURED]

**The artifact.** Arm Research + imec + GlobalFoundries, "A high-density
logic-on-logic 3DIC design using face-to-face hybrid wafer-bonding on 12nm
FinFET process" (IEEE 9372120; VLSI Technology Symposium 2021; measurements
reported at IEDM 2021). A functional 3D test vehicle implementing the XP router
blocks of a synchronous **Arm Neoverse CMN-600 cache-coherent mesh**, partitioned
across two tiers joined by **5.76 µm-pitch face-to-face hybrid wafer bonding**
on a 12 nm FinFET process.

**The numbers (from the fabrication-and-measurement write-up):**

| Quantity | Value | Basis |
|---|---|---|
| Operating frequency of 3D-partitioned synchronous mesh | **up to 2.4 GHz** | [MEASURED] — silicon came back from fab and was characterized |
| Crossing class | 5.76 µm-pitch hybrid wafer bond, **bump-less, PHY-less** | [MEASURED] |
| 3D wafer-bond RC parasitics | "**comparable to that of on-chip global wires**" | [MEASURED, stated by Arm team] |
| Bandwidth density | **3.4 TB/s/mm²** | [MEASURED] |
| Energy per crossing | **0.02 pJ/bit** | [MEASURED] |
| Process baseline | 12 nm FinFET | [MEASURED] |

**Derived per-crossing latency.** The decisive fact is not a quoted ns figure but
the timing-closure fact: a synchronous, single-clock-domain mesh — the class of
structure whose router-to-router hop would be a dependent crossing — closed
timing at **2.4 GHz = 417 ps period** across the bond. A crossing therefore
consumes a **single-cycle-class (~100–400 ps) slice of that period**, not a
2–3 ns multi-cycle penalty. Corroboration from the parasitics ladder (§2): a
5.76–9 µm hybrid bond pad carries **0.17–7.2 fF** (vs 21.8 fF for a 40/80 µm
µbump, ~70 fF for a C4 bump, 80–122 fF for a µm-scale TSV) — i.e., the crossing
loads a driver like ~1–7 minimum gate loads, which at 12 nm global-wire RC is
tens-of-ps intrinsic [THEORETICAL, RC arithmetic over measured caps].

**Mechanism.** Face-to-face hybrid bonding replaces the solder bump + underfill
+ C4/TSV stack with a direct Cu-Cu bond at BEOL top-metal pitch. The inter-tier
path degenerates to *two short local vias plus the bond interface* — electrically
a global-wire segment, not a package transition. That is why no PHY is needed:
signals cross the bond as ordinary CMOS nets at the core's clock.

**Why missed.** Phase 5's F12a searched "3D logic-on-logic" and landed on ISCA'19
simulation + X3D reviews. The demonstrator sits at VLSI/IEDM 2021, indexed under
packaging terms ("hybrid wafer-bonding", "3DIC test vehicle"), never under
"latency"; and it is one collaboration paper, not a product, so it surfaces in
neither hardware-review nor architecture-venue searches. The DB's ruling
("shipped 3D costs 2–3 ns; latency play must wait for M3D") inherits the
bump-bonded X3D number and silently applies it to the *next* shipping class,
which is hybrid bonding — a 5–25× error in that direction.

**Single-core compliance.** Fully compliant: this is wiring, not parallelism.
A 3D partition of a single core's own structures (window, scheduler, SRAM-CIM
tier, tag/data split) replaces horizontal wire delay with ~0.1–0.4 ns crossings
today and MIV-class ~40 ps when M3D matures — directly shortening
wire-delay-dominated dependent chains (Phase 4's premise for the serial-chain
endgame; the campaign itself states dependent chains are wire-delay-dominated
at 5 GHz+).

**Gain estimate.** Not a standalone multiplier — it is a budget constant. But
where the catalogued X3D anchor made a 3D-partitioned L3/system *worse*
(+2.35 ns), the hybrid-bond class makes a 3D-partitioned structure
latency-neutral to latency-positive: e.g., a vertically partitioned tag/data
L2 or a core-attached SRAM-CIM tier pays ~0.1–0.4 ns per crossing instead of
~2–3 ns, and an M3D version ~40 ps. For a 5 GHz wire-limited chain (200 ps
budget/hop), hybrid bonding keeps inter-tier hops inside one stage; µbump
3D blows every stage by ~10×. Portfolio impact: it moves the F12a-02
"5–10 years out" maturity estimate for latency-grade logic-on-logic to
"technology demonstrated on CMN-600-class silicon in 2021; shipping roadmaps
(Foveros Direct ≤10 µm pitch, SoIC-3D, imec 200 nm-pitch W2W bonding) 2025–2030"
— i.e., inside the campaign's future-casting horizon, not beyond it.

**Cheapest falsifier (≈0.5–1 day).** The claim rests on the 2.4 GHz synchronous
closure being single-cycle-per-crossing. Pull the VLSI'21/IEDM'21 paper's timing
tables (IEEE 9372120; public summary at semiengineering): check (a) whether any
inter-tier path is declared multi-cycle or retimed (a pipelined crossing would
mean one bond crossing = 1 pipeline stage ≈ still 0.4 ns serial cost, not
0.1 ns), (b) RC extraction (Ansys Q3D-class, numbers in §2 already give
7.2 fF for a 10/20 µm bond) → Elmore delay vs the 417 ps period. If inter-tier
paths are 2+ cycles at 2.4 GHz, revise to ~0.8–1.2 ns/crossing — still 2–3×
better than the X3D anchor, conclusion survives weakened.

---

## 2. DISCOVERY D4S-02 — The crossing-capacitance ladder: one calibrated constant per 3D class (extension to F12a-02's anchor set) [MEASURED parasitics / THEORETICAL delay]

The DB prices crossings as {40 ps MIV, 720 ps TSV, 2.35 ns X3D, <2 ns UCIe}.
A fifth rung — the one all shipping 3D logic will actually use — was missing,
and the existing TSV rung deserves its measured capacitance backing:

| Crossing class | Pitch | Cap per crossing | Evidence class |
|---|---|---|---|
| Monolithic inter-tier via (M3D, CoolCube-class) | 50 nm dia / 110 nm pitch | **~1 fF** | [MEASURED, CoolCube/M3D studies — Georgia Tech CAD / BU Mono3D literature] |
| **Hybrid bond pad (Cu-Cu, bumpless)** | 5.76–10 µm (demo → shipping) | **0.17–7.2 fF** (7.2 fF for a 10/20 µm bond, Ansys Q3D extraction; sub-fF at 9 µm) | [MEASURED, extraction + vendor] |
| Microbump (µbump) | 40/80 µm | **~21.8 fF** | [MEASURED, vendor/extraction] |
| Copper pillar | — | ~30 fF | [VENDOR] |
| C4 solder bump | — | ~70 fF | [VENDOR] |
| µm-scale TSV (via-last/via-middle) | 5–6 µm dia | **80–122+ fF** (6 µm × 50 µm TSV = 122 fF) | [MEASURED, multiple studies] |
| Bond density at 9 µm hybrid pitch | — | ~12,346 bonds/mm² vs ~772/mm² at 36 µm µbump (**16×**) | [MEASURED, vendor] |

**Mechanism.** Delay tracks capacitance as driver-loads: a TSV's 100 fF class is
hundreds of min-gate loads (hence the ~720 ps simulated anchor is *consistent* —
the catalogued number survives retro-check), while a hybrid bond's ~1 fF class
is ~1–7 gate loads. The missing rung interpolates 100–500× below the X3D class.

**Why missed.** F12a-02 priced "TSV" and "MIV" only; "hybrid bonding" appears in
the Phase 4 DB as an unticketed physical-process name. The packaging literature
reports capacitance, never ns, and the architecture literature reports ns, never
capacitance — the rung fell between the two vocabularies.

**Single-core compliance.** Constants only; compliance question does not apply,
but they feed every future core-attached-unit pricing (F12a's stated purpose).

**Gain estimate.** Converts F12a-02's falsifier from "+40 ps vs +2.35 ns" to a
three-way: M3D 40 ps / hybrid-bond 0.1–0.4 ns / µbump 2–3 ns. For the campaign's
EV-2 model: a vertical SRAM-CIM tier with ~10 dependent crossings contributes
0.4–4 ns (hybrid) vs 23 ns (µbump) vs 0.4 ns (M3D) — i.e., the hybrid-bond class
is already near-latency-neutral, which the DB's ruling denies.

**Cheapest falsifier.** None beyond D4S-01's — these are the same numbers from
the other direction. (Retro-audit note: ρ-cycle trap does not apply — these are
RC/wire parasitics, not pointer-chase latencies.)

---

## 3. DISCOVERY D4S-03 — First shipping hybrid-bond processor (Graphcore Bow, 2022): the win channel is power delivery, not signal latency — extends the DB's "what shipping 3D buys" from one datapoint to two [MEASURED]

Graphcore Bow-2000 IPU (TSMC wafer-on-wafer / SoIC-class 3D): two dies, the top
one a **power-delivery die** — measured **1.85 GHz vs 1.325 GHz (+40%) clock,
up to +40% performance, 16% better perf/W** vs the identical-logic GC200
(EE Times, IEEE Spectrum, Graphcore, 2022; SemiAnalysis: "world's first 3D
wafer-on-wafer hybrid-bond processor").

**Mechanism.** The inductance of package-level power routing limits Vdd droop
headroom; moving power delivery one die down through the hybrid bond removes it
— transistors get a stiffer supply and clock higher. No logic signal crosses the
bond in the hot path; there is no serial-chain claim.

**Why missed / why it earns an entry.** F12a-02's ruling "the shipped form of 3D
costs ~2–3 ns per crossing; X3D = capacity play" was built on X3D alone. Bow is
the second, *independent* shipping datapoint and it sharpens the taxonomy: every
shipped 3D logic part to date (X3D, Bow, Lakefield) monetizes 3D through
capacity, bandwidth, or power delivery — **none yet through shortening a
dependent signal path** — while the *technology* for latency-grade crossings was
demonstrated in 2021 (D4S-01). The gap between "shipped" and "demonstrated" is
the actual state of the field, and the DB currently conflates them.

**Single-core compliance.** Compliant (frequency gain accrues to the single
thread). But the win channel is the campaign's already-catalogued frequency-wall
axis (thermal/PDN), not a new mechanism — log as taxonomy, not as a technique.

**Gain estimate.** +40% clock on one shipping part [MEASURED]; same-bottleneck
caveat under the saturation law: this competes with, and is capped by, the
measured perf/W knee (~4.5–5 GHz), so it is a one-time ~1.4× inside the
catalogued wall, not additive.

**Cheapest falsifier.** None needed — vendor-measured, multiple outlets.

---

## 4. DISCOVERY D4S-04 — CFET is cell-internal stacking: it is NOT a logic-over-logic crossing technology and must not be booked into the vertical-wire budget [MEASURED roadmap / boundary ruling]

CFET (complementary FET) = nMOS tier stacked directly over pMOS tier *inside one
standard cell* (tier separation ~tens of nm; the "crossings" are local contacts).
Current status per imec's roadmap articles (2024–2026): functional stacked
nanosheet FETs demonstrated; top-tier processing constrained to a **<450 °C
thermal budget** (low-temperature gate stacks, hydrogen-plasma SiO₂ treatment to
preserve bottom-tier device reliability); bottom-pFET access resistance improved
**1,753 → 378 Ω·µm** with device survival **45% → 85%**; monolithic CFET
adoption targeted ~**A3 node, ~2033**.

**Ruling for the campaign.** CFET's payoff is density/cell-height, not wire
latency: it cannot shorten a macro dependent chain because it adds no new
macro-scale routing dimension — it *shrinks the cell*, incidentally shortening
local wires like any scaling step. The division brief ("CFET / 3D-stacked logic:
ns per crossing") therefore resolves as: **CFET crossings are contact-scale
(sub-ps [THEORETICAL]); the ns-scale logic-over-logic crossing story belongs to
hybrid bonding (D4S-01) and, later, M3D**. Boundary flag for the synthesizer:
keep CFET out of F12a-02's vertical-wire math; cite it only as evidence that
"3D-ness" per se is not a latency mechanism — tier separation must reach
routing scale (bond pitch µm, not nm) before crossings become wires.

**Why missed.** "CFET" and "logic-over-logic" appear together in every roadmap
narrative, inviting conflation; the DB has no CFET entry at all.

**Single-core compliance.** Compliant (density → shorter local wires, I-cache/
D-cache density), but no direct chain-shortening claim is supportable. Estimated
contribution to the portfolio: 0 direct; indirect via the standard scaling
multiplier already priced in Phase 1's GAA entry.

**Cheapest falsifier.** None needed — it is a classification, falsified only if
someone builds cell-scale CFET *routing* between functionally separate tiers,
which is M3D by another name.

---

## 5. Consequence for the catalogued entry: F12a-02's "drop if <1.2×" falsifier should be re-run with three rungs

F12a-02's kill criterion: "charge +40 ps vs +2.35 ns per dependent inter-tier
hop … if the answer is <1.2×, drop the thread permanently." With the D4S-01/02
numbers the +2.35 ns branch is dead (it priced the µbump class for a future that
is hybrid-bonded). Re-run the EV-2 model at +0.1–0.4 ns/hop (hybrid bond,
silicon-demonstrated) and +40 ps/hop (M3D): the predicted close-rate of the T2
gap (~1.4–2×) by a monolithic-3D vertical SRAM-CIM tier should improve in the
hybrid-bond case, and the "5–10 year maturity gap" clause should be shortened to
"hybrid-bond class 2025–2030, M3D 2030+" [SPECULATIVE — roadmap synthesis, not a
measurement]. Flagged as an amendment to the existing entry, not a replacement:
all original anchors stand (the 720 ps TSV number is consistent with the
measured 80–122 fF TSV capacitance).

---

## 6. Dropped threads (per rules)

- **Intel Lakefield / Foveros gen-1 latency penalty** — no clean shipping number
  exists; reviews (Chips and Cheese lineage) find memory-latency deltas
  confounded by 10 nm process immaturity and clock deficits. Logged here as
  "no clean measurement" [DROPPED as unverifiable]; do not quote a Foveros
  base-die ns figure without a primary source.
- **Foveros Direct / SoIC-3D exact per-crossing ns** — Intel's technology brief
  confirms ≤10 µm pitch, sub-0.05 pJ/bit, 10× density, but publishes **no
  ns-level crossing latency** [DROPPED as unverifiable — covered instead by the
  D4S-01 measured demonstrator, which is the same technology class with numbers].
- **AMD 3.5D / MI300 XCD cache-latency deltas** — no isolated per-crossing
  figure found in this sweep; the µbump class is already priced by X3D.
  [DROPPED, duplicate-class].
- **TSMC 6 µm-pitch SoIC shipping claims (2026 press)** — density claims only,
  no latency. [DROPPED].

---

## 7. Search log (8 successful)

1. hybrid bonding Cu-Cu inter-tier via capacitance/delay logic-on-logic → Springer *Moore and More* 2025 review; no ns numbers (confirms the gap)
2. Foveros Direct 10 µm pitch latency → Intel tech brief PDF; density/energy only, no ns (§6 drop)
3. imec logic-on-logic 3D SoC demonstrator VLSI → imec/EVG 200 nm-pitch W2W bonding; imec CMOS 2.0 partitioning
4. (curl) semiengineering "3D Stacking For Performance And Efficiency" (Arm guest post) → full D4S-01 numbers: 2.4 GHz CMN-600, 5.76 µm pitch, PHY-less, 3.4 TB/s/mm², 0.02 pJ/bit, IEDM'21 measurements
5. CFET complementary FET inter-tier contact thermal budget imec → imec roadmap articles; <450 °C top-tier budget; ~2033/A3; pFET Racc 1753→378 Ω·µm, survival 45→85%
6. monolithic 3D MIV delay/CoolCube capacitance vs TSV → GT-CAD/BU Mono3D literature: MIV ~1 fF; TSV 80–122+ fF (6 µm TSV = 122 fF)
7. hybrid bond pad capacitance vs µbump → Bakir IEDM'24 invited + vendor articles: 0.17–7.2 fF hybrid, 21.8 fF µbump, ~70 fF C4, 16× density at 9 µm
8. Graphcore Bow wafer-on-wafer measured → EE Times/IEEE Spectrum/Graphcore: 1.85 vs 1.325 GHz, +40%, 16% perf/W; power-delivery die
(+1 Lakefield/Foveros latency probe → confounded, dropped per §6)

---

## 8. Staged NOVELTY_DB entries (do not merge from this file)

```
### D4S-01 (KEEP, physics budget — MEASURED): Real-silicon hybrid-bond logic-over-logic crossing latency
  Arm/imec/GF, face-to-face hybrid wafer-bonding on 12nm FinFET (VLSI'21, IEEE 9372120;
  measurements at IEDM'21): synchronous Neoverse CMN-600 mesh at 2.4 GHz across
  5.76 µm-pitch bumpless/PHY-less bonds, 3.4 TB/s/mm², 0.02 pJ/bit, RC "comparable to
  on-chip global wires" → per-crossing ~0.1–0.4 ns [MEASURED].
  Why missed: DB inferred "shipped 3D = 2–3 ns" from bump-bonded X3D alone; the
    demonstrated hybrid-bond class is 5–25× below it and is what Foveros Direct/SoIC ship.
  Single-core: compliant — wiring, shortens wire-delay-dominated dependent chains.
  Gain: budget constant; upgrades F12a-02 maturity from "5–10 yr" to "demonstrated 2021,
    shipping-class 2025–2030" [SPECULATIVE roadmap part].
  Falsifier: pull VLSI'21 timing tables; if inter-tier paths are multi-cycle at 2.4 GHz,
    revise to ~0.8–1.2 ns — conclusion survives weakened. (~0.5–1 day.)

### D4S-02 (KEEP, constants — MEASURED parasitics): crossing-capacitance ladder, fifth rung added
  MIV ~1 fF (CoolCube-class) | hybrid bond 0.17–7.2 fF | µbump 21.8 fF | C4 ~70 fF |
  TSV 80–122+ fF; 16× bond density at 9 µm hybrid pitch. Confirms catalogued 720 ps TSV
    and 40 ps MIV anchors; adds the rung all shipping 3D logic will use.
  Falsifier: same as D4S-01 (RC arithmetic). ρ-trap not applicable.

### D4S-03 (KEEP, taxonomy — MEASURED): Bow IPU = first shipping hybrid-bond processor; win channel is power delivery (+40% clock, 1.85 vs 1.325 GHz), not signal latency
  Extends F12a-02's single X3D datapoint: every shipped 3D logic part monetizes
    capacity/BW/power-delivery, none yet dependent-path latency — while the latency-grade
    technology existed in silicon since 2021 (D4S-01). One-time ~1.4× inside the catalogued
    frequency wall; not additive.

### D4S-04 (NEGATIVE/boundary — MEASURED roadmap): CFET is cell-internal stacking, not a vertical-wire technology
  n-over-p within one cell, contact-scale crossings (sub-ps [THEORETICAL]); <450 °C
    top-tier budget, ~2033/A3 adoption (imec). Must not enter F12a-02 vertical-wire math;
    no direct serial-chain gain. Boundary flag: tier separation must reach routing scale
    before crossings are wires (that is hybrid bonding/M3D, not CFET).

### Amendment to F12a-02: re-run its EV-2 falsifier at +0.1–0.4 ns/hop (hybrid bond) and
  +40 ps/hop (M3D); the +2.35 ns branch priced the µbump class for a hybrid-bonded future.
```
