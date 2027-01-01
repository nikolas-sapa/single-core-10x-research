# P7-alt3 — Analog / in-memory / optical computing 2024–26 vs the single-core-general-purpose bar: what ships, what collapses, is there any sequential path

**Worker:** P7-alt3 (Phase 7, frontier: alternative execution models). **Date:** 2027-01-01.
**Mission:** compute-in-memory (RRAM/SRAM CIM) chips *shipping* 2024–26, photonic accelerators,
and thermodynamic computing — evaluated against the SINGLE-CORE-GENERAL-PURPOSE bar. Which
claims collapse under end-to-end / precision / baseline scrutiny, and does ANY lane have a
credible sequential-general-purpose path.

## Deconfliction header

Read before writing: `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (Division 12 sections),
`phase7/RECONCILIATION.md`, `phase7/reports/P7-alt1.md`, `phase7/reports/P7-alt2.md`.
**Not re-logged here (already in the DB):**

- **d12-alt2 (Phase 6)** owns the measured single-unit behavior of the previous generation:
  UPMEM single-DPU constants (350–466 MHz, 470 MB/s, 0.33/0.12 GB/s host walls, µs dispatch —
  F1), Samsung HBM-PIM single-bank taxonomy (F2), the analog-CIM precision wall — ~4-bit device
  states, ADCs 60–80% of area/energy, analog-vs-digital-CIM latency crossover (F4), the
  optical-interconnect latency negative (TeraPHY ~10 ns vs UCIe <2 ns; F5), the 1995–2002
  single-processor-per-bank history capped at DIVA's 3.3× (F6), and NeuroPilot, the one
  search-shaped CIM macro, with its hard 32×32 mimetic boundary (F3).
- **phase5 F12a-01** owns the ISSCC SRAM-CIM macro census (MAC/GEMV engines: 6.6 ns 8b-MAC
  burst, 192.3 TFLOPS/W transpose, etc.) and the standard-interface PIM family entries
  (LPDDR5X-PIM 3.01×, GDDR6-AiM ~16× — batch-shaped by construction).
- **P7-alt1 / P7-alt2** own the CGRA/spatial landscape and the commercial-survival pattern
  (Samsung SRP retired for a Cortex-A5; mapping unsolved by the field's own 2026 verdict).
- **D12a-08** (co-processor consistency rule): any core-attached engine is in bounds only on
  the same terms as AMX/SME — one thread commands it, T1-only, Amdahl-limited. All entries
  below adopt that rule.
- **D4S3-x** owns optical *interconnect* latency constants and the "no further optical-for-latency
  search budget" amendment.

**Nearest UNCOVERED subtopics claimed by this report (all grep-verified absent from the DB
and from every phase-7 sibling):** (1) the **2024–26 shipping/product census** — the chips and
companies that actually reached customers in the window (d-Matrix, Axelera, Mythic, Weebit/
GlobalFoundries, Lightmatter, Q.ANT) versus the macro/PIM units the DB already prices;
(2) **thermodynamic computing** — Extropic and Normal Computing appear *nowhere* in the repo;
(3) the **end-to-end-audit literature on photonic accelerators** (the field's own falsification
criteria); (4) the **revealed-preference synthesis**: where each company's *own money moved*.

**Method / search log:** 12 successful web searches; 2 queries hit HTTP 429 and were retried
after a 60 s backoff (no hammering). Primary sources were pulled where obtainable (Lightmatter
press release page, Q.ANT datasheets, Extropic essays, Nature Communications paper, arXiv
critique papers). **Many product figures exist only as vendor marketing or secondary aggregator
reporting; every such figure is labeled [VENDOR] or [SECONDARY] below, and the ones that could
not be verified against any primary source are DROPPED (§"Dropped claims"), not softened.**

---

## The verdict up front

**Nothing shipping in 2024–26 changes the single-core-general-purpose picture, and the window's
newest evidence is a coordinated commercial retreat from the claim itself.** The three lanes
resolve as follows:

1. **CIM:** what actually shipped is either *digital* (d-Matrix Corsair, Axelera Metis — SRAM
   MAC arrays, i.e., NPU-class throughput devices) or *analog at the edge* (Mythic — flash
   cells, accuracy-fuzziness classes, µW-power niches). RRAM CIM as a *product* did not ship in
   the window (Weebit/GlobalFoundries: NVM shipping, CIM sampling, production ~2027). Every
   shipping CIM device is a batch-throughput co-processor under D12a-08; none addresses exact,
   sequential, control-flow code. **Band on the campaign's workloads: 1.0×.**
2. **Photonics:** the compute products collapsed *commercially* — Lightmatter, the field's
   best-funded compute play, pivoted its $400M Series D to the **Passage interconnect**, and
   the critique literature shows the compute claims never had an end-to-end accounting at all.
   The survivors are bandwidth products — which is precisely the campaign's own lever (batch
   decoupling 14.8×), not a compute model. **Band: 1.0× for compute; interconnect already
   priced as a negative for the single hop (d12-alt2 F5, D4S3-x).**
3. **Thermodynamic:** two real programs (Extropic X0/XTR-0; Normal Computing SPU/CN101), both
   2025-tape-out/prototype stage, both sampling-workload-only, both headline claims simulation-
   or concurrency-derived. **Band: no honest single-core number bookable; 1.0× on exact code.**

**Sequential-general-purpose path: none exists in any lane.** The nearest credible shapes remain
the ones the DB already prices (NeuroPilot-style mimetic search macros, T1-only; error-bounded
filter leaves, T1-only). The one genuinely new fact of 2024–26 is *confirmatory by market
behavior*: every well-funded alternative-compute company that survived repositioned into the
bandwidth/interconnect layer.

---

## Entries

### E1 — The shipping-CIM census 2024–26: what reached customers, and its uniform shape

- **Mechanism:** a product-level census (as opposed to the DB's ISSCC-macro and PIM-unit
  censuses) of the window. Four shipping/qualifying datapoints:
  - **d-Matrix Corsair** — *digital* in-memory compute (MAC-in-SRAM banks) for transformer
    decode; presented at Hot Chips 2025 [PRIMARY]; volume shipping reported June 2026
    [SECONDARY]. Vendor figures: dual-card 4,800 TFLOPS (MXINT8) / 19,200 TFLOPS (MXINT4);
    4 GB on-chip "Performance Memory" at a claimed 300 TB/s on-chip bandwidth; all comparisons
    vs NVIDIA H100. Entry E2 dissects it.
  - **Axelera AI Metis** — *digital* SRAM-CIM RISC-V vision AIPU, shipping since 2024/25 at
    4–8 W for edge vision. Vendor-claimed up to 5× vs "competitive accelerators" and 15×
    throughput/W vs embedded GPUs — with the vendor's own benchmark post titled "Hint: Software
    Matters," i.e., the comparison is SDK-to-SDK [VENDOR].
  - **Mythic** — *analog* flash CIM, the only analog lane with real shipped units; edge-vision
    positioning, published accuracy/fuzziness-mitigation work (on-chip self-test, software
    recalibration), M1103-class parts in the ~mW–low-W class; "Vanguard" (2027, 120 TOPS/W
    claim) unmeasured [VENDOR/SECONDARY].
  - **Weebit Nano + GlobalFoundries 22FDX** — *RRAM*: the embedded NVM qualified and demoed
    (2023–24), CIM arrays (256×256, multi-level cells) at R&D/sampling stage; first commercial
    CIM products reported targeted ~2027 [SECONDARY]. **RRAM CIM did not ship in 2024–26.**
- **The uniform shape:** every shipping device is (a) digital, or analog confined to
  error-tolerant edge vision; (b) a throughput co-processor with a host interface (D12a-08
  applies); (c) benchmarked only on dense neural-network work vs GPU/NPU baselines — never on
  pointer, control-flow, or exact-integer work; (d) pitched with an energy or efficiency figure,
  almost never a single-thread latency figure.
- **Novelty vs DB:** F12a-01/d12-alt2 price the *macro* and *unit* behavior; the product-census
  fact — which mechanisms survived to shipping, and that the shipping set is exactly the digital
  subset — is new.
- **Evidence class:** [VENDOR + SECONDARY, with one PRIMARY anchor per product (Hot Chips 2025
  for Corsair; vendor benchmark pages for Metis); qualification of Weebit is a proven event].
- **Single-core judgment / honest band:** T1 co-processors at best; on the campaign's T1/T2
  workloads (hash probes, BFS, pointer chases, parsing) the honest band is **1.0×** — no shipping
  CIM product claims a single-thread latency win on non-neural work, and the host-dispatch wall
  priced on UPMEM (µs-class, d12-alt2 F1) applies to all of them.
- **Cheapest falsification:** one afternoon on an Axelera Metis PCIe card (its SDK is public and
  it accepts arbitrary ONNX): run the campaign's T1 hash-join kernel. Prediction: the SDK either
  cannot express the workload's control flow or the dispatch wall erases the gain; either outcome
  is a recordable negative.

### E2 — d-Matrix Corsair: the one CIM product aimed at a *latency* problem — and the win is still the bandwidth channel

- **Mechanism:** Corsair's pitch is that LLM *decode* is memory-bandwidth-bound (one token =
  one pass over weights), so putting the MACs inside large SRAM banks (claimed 150–300 TB/s
  on-card, vs 3.35 TB/s HBM3 on an H100) removes the HBM wall. The reported latency result
  (Gimlet Labs, March 2026: a disaggregated GPU-prefill + Corsair-decode stack cut a
  representative LLM response from ~24 s to <2 s) is real-shaped but is a *system
  composition* — the decode gain comes from the bandwidth channel, and the workload is a
  token stream, i.e., embarrassingly parallel across requests.
- **Honest reading (campaign lens):** this is the **batch-decoupling mechanism measured on our
  own silicon (11.6–18.2×, max() rule) re-invented in silicon** — buy bandwidth to recover
  memory-bound throughput. It validates the campaign's diagnosis of where the wall is (bandwidth,
  not FLOPs) while contributing nothing to the sequential-question: no single sequential stream
  is faster; *more streams* are served faster. The H100 baseline is also the campaign's known
  stale-baseline shape (D12c-2 pattern): H100 is a FLOPs-optimized part, and a bandwidth-bound
  workload run on it is a strawman-by-design.
- **Novelty vs DB:** absent (F12a-01's digital-CIM entries are ISSCC macros, not products; the
  "decode = bandwidth channel" identification for a shipping CIM part is new).
- **Evidence class:** [VENDOR + SECONDARY; Hot Chips 2025 primary for the architecture; the
  Gimlet Labs and shipping-date figures are secondary reports — flagged].
- **Single-core judgment / honest band:** T1-only, D12a-08. For general sequential code:
  **1.0×.** For the bandwidth-bound segment it targets, the honest framing is d12-alt2-class:
  a bandwidth substitution with an Amdahl cap, not a compute-model change. Do not book any
  per-thread number from the vendor TFLOPS figures.
- **Cheapest falsification:** the vendor's own docs: if Corsair's published latency claims are
  per-*request-batch* (they are, in every secondary report), the single-stream claim is already
  dead; one ServeTheHome/Hot-Chips transcript read settles it.

### E3 — Photonic accelerators 2024–26: the claims collapse under the field's own end-to-end gate, and the market already agreed

- **Mechanism:** analog photonic accelerators compute MVM by interference (Mach–Zehnder meshes,
  tunable absorbers); every input needs E/O modulation and every output O/E detection + ADC —
  the same conversion wall d12-alt2 F4 priced for analog CIM, here with laser, thermal control
  and packaging on top. The 2024–26 audit literature states the collapse explicitly:
  - "There is nowhere an end-to-end model that accounts for conversion overhead, memory I/O,
    and packaging"; published orders-of-magnitude TOPS/W claims are component-level and do not
    survive system-level accounting (Roadmap on Neuromorphic Photonics, arXiv:2501.07917, which
    sets the field's own falsification gate — **if an electrical-in/electrical-out system
    measurement fails to beat a leading digital accelerator by ≥10× in energy per MAC at the
    same task and precision, the practical-advantage promise is falsified** — and no 2024–26
    system meets it); and the microarchitecture-level case study arXiv:2511.00186, which finds
    photonic processors still at the component-design stage with the electronic-periphery
    integration unsolved [ACADEMIC].
  - **The commercial verdict is the sharper one:** Lightmatter — the best-funded photonic
    *compute* company — pivoted. Its October 2024 $400M Series D ($4.4B post-money) was raised
    to scale the **Passage optical interconnect**; the Envise compute accelerator was sidelined
    to research. The M1000 (March 2025) is sold as an interconnect: 114 Tbps optical bandwidth,
    4,000 mm² photonic interposer, 34 chiplets, 1,024 SerDes lanes [VENDOR — press-release
    figures]. The company that had the compute chip chose to sell bandwidth.
  - **Q.ANT** (Stuttgart), the "world's first commercially available photonic analog processor":
    NPU Gen-2 claims up to 30× energy efficiency vs digital processors [VENDOR], with secondary
    reporting putting the realistic figure at **4–5×** and deployments still pilot-stage
    (Jülich/LRZ pilots) [SECONDARY]. Even the vendor pitches it as a co-processor for nonlinear
    math — a CPU *replacement* claim is not made.
- **Novelty vs DB:** d12-alt2 F5 killed optical *for latency* with interconnect constants;
  this entry adds the compute-side audit literature, the field's own falsification gate, and the
  revealed-preference pivot — three things absent from the DB.
- **Evidence class:** [ACADEMIC (arXiv critiques) + VENDOR (Lightmatter/Q.ANT primary pages) +
  SECONDARY (pivot characterization, Q.ANT 4–5× de-rating — flagged as secondary)].
- **Single-core judgment / honest band:** for a single core's compute: **1.0×** — no photonic
  compute product claims, let alone measures, a sequential-general-purpose latency win; the E/O
  conversion wall and the analog precision ceiling (d12-alt2 F4) apply identically. For the
  interconnect products: already priced — optical loses to UCIe-class copper at every distance a
  single core cares about (D12b-05). The bandwidth win is real *at data-center distance*, which
  is off-campaign.
- **Cheapest falsification:** the field's own gate, arithmetic-only: take any published photonic
  accelerator's reported energy/MAC and add the published periphery costs (modulator + detector +
  ADC ≈ majority of system energy per the critiques); if the sum is <10× better than ~0.1–1
  pJ/MAC digital CMOS at matched precision, the promise is falsified — as of 2026, every
  published system fails this arithmetic.

### E4 — Thermodynamic computing: Extropic and Normal Computing — the newest lane, and both claims are sampling-only and prototype-scale

- **Mechanism:** compute by letting a physical system *sample* a target distribution (noise as
  the computational resource; p-bits / stochastic CMOS cells). Two programs reached hardware in
  the window:
  - **Extropic:** X0 chip (Q1 2025) with "a handful" (dozens) of p-bits; XTR-0 platform (Q3
    2025) = an FPGA plus two X0 chips, explicitly a research platform. The headline claim —
    Denoising Thermodynamic Models on TSUs are **~10,000× more energy-efficient** than standard
    generative algorithms on GPUs — is **simulation-derived**, validated only against hardware
    energy *models* of the prototype scale [VENDOR, simulation-based; secondary observers
    (independent commentary) flag the scale gap explicitly].
  - **Normal Computing:** the SPU — eight coupled analog cells on a PCB — demonstrated Gaussian
    sampling and matrix inversion, published in Nature Communications 2025 ("Thermodynamic
    computing system for AI applications") [PRIMARY, PEER-REVIEWED]. **CN101**, taped out July
    2025: the first *digital* thermodynamic computing chip in standard CMOS — 4 tiles, each a
    64×64 stochastic matrix multiplier (16,384 MAC cells, 256 accumulators), ~500 MHz,
    independent per-tile clocks; demonstrated MNIST generation on one chip and CIFAR-10 across
    six [arXiv preprint 2608.00754; PRIMARY arXiv].
- **The collapse, priced:** (a) **Scale:** a sampling chip with dozens of p-bits (Extropic) is
  10³–10⁵ short of the hardware any claim would need; the 10,000× figure is a model extrapolation.
  (b) **Concurrency-shaped claims:** CN101's "62× concurrent over sequential execution" is a
  parallelism claim *by construction* — tiles running concurrently — the multicore shape the
  campaign flags, not a single-thread gain. (c) **Workload class:** both systems target sampling
  (MCMC/Ising/generative) — the error-bounded class d12-alt2 F4 already fenced; stochastic
  hardware cannot produce exact pointers or control flow. (d) **The field's own critique**
  (Phys. Rev. Applied 2025, connectivity/slowdown result; arXiv:2601.04358 energy-time-accuracy
  tradeoff survey): dense thermodynamic connectivity causes severe frequency slowdown; no
  theoretical resource-cost characterization exists yet; current machines match small 1990s-
  class digital networks [ACADEMIC].
- **Novelty vs DB:** "thermodynamic" appears in the repo only as an unrelated Monte-Carlo aside
  (D10-03). Extropic, Normal Computing, p-bit hardware, and the critique literature are entirely
  new — the DB's first entries for the lane.
- **Evidence class:** [PRIMARY for the SPU (peer-reviewed) and CN101 (preprint); VENDOR/
  simulation for the 10,000× claim — carried only as a *reported claim*, not a band].
- **Single-core judgment / honest band:** T1-only, error-bounded class (same fence as analog
  CIM). On exact sequential-general-purpose code: **1.0×**, and the equilibrium-settling/
  connectivity critique suggests <1× is plausible for anything requiring deterministic timing.
  The most favorable honest niche is the DB's existing one: a sampling/MCMC leaf behind a
  filter-then-verify harness (D6 shape) — **no number bookable until real hardware with ≥10⁴
  p-bits exists.**
- **Cheapest falsification:** arithmetic, no hardware: p-bit count on the prototype (dozens)
  ÷ p-bit count required for the claimed workload class (≥10⁴ for competitive Ising/MCMC
  problem sizes) → the prototype is ~3 orders of magnitude short; the 10,000× claim cannot be
  hardware-grounded at current scale. One afternoon; falsifies the marketing reading, not the
  physics.

### E5 — The precision/exactness bar as the unifying collapse mechanism — and why the *surviving* subset is the digital subset

- **Mechanism:** the three lanes collapse at the same fence the campaign already built, from
  opposite directions:
  - **Analog CIM:** ~4-bit device states; ADCs 60–80% of area/energy; a 4-bit-noisy pointer is
    a segfault (d12-alt2 F4 — cited, not re-logged).
  - **Photonic:** same wall one domain up — E/O/O/E conversion + detection + ADC dominates the
    system (E3); precision is bought back only by bit-slicing, which spends the lane-parallelism
    advantage (the D12c-8 lane-count-vs-clock law in optical clothing).
  - **Thermodynamic:** stochastic *by design*; exactness is out of scope (E4).
  - General-purpose sequential code needs exact, address-generating, control-flow-capable
    compute. **Every analog/thermodynamic device is an error-bounded value engine** — usable
    only behind a verify stage, at T1, Amdahl-limited.
- **The corollary the census proves:** every CIM device that *shipped* in 2024–26 is digital
  (Corsair, Metis; Mythic's analog only at µW-edge scale with published fuzziness classes).
  But a *digital* CIM bank is just an SRAM MAC array — a throughput device governed by the
  campaign's existing laws (lane count vs clock; batch; max()). **The alternative-computing
  subset that survives precision scrutiny is not alternative.** It is the conventional
  spatial-throughput model in a different package, priced already by the CGRA/eFPGA lanes
  (~1.0–1.2× vs OoO on general code).
- **Novelty vs DB:** the DB holds each fence separately (F12a-03, d12-alt2 F4, the optical
  rejection); the unification — "the shipping set is exactly the digital subset, therefore the
  alternative-computing thesis reduces to the priced spatial thesis" — is new and is the
  division-level answer to the mission question.
- **Evidence class:** [MODEL synthesized from MEASURED/PRIMARY components: shipping census (E1)
  + precision measurements (d12-alt2 F4) + photonic audit literature (E3) + thermodynamic
  workload class (E4)].
- **Single-core judgment / honest band:** **1.0×** on general code for the whole analog/
  optical/thermodynamic family; the digital-CIM subset inherits the spatial band (~1.0–1.2×
  honest vs-OoO ceiling on general code, D12c-2), and both are T1 co-processors under D12a-08.
- **Cheapest falsification:** find one 2024–26 shipping analog/optical/thermodynamic device
  executing exact integer/pointer work end-to-end with a measured single-thread latency win.
  Search was targeted for exactly this; none exists. One counterexample overturns the entry.

### E6 — Revealed preference 2024–26: the surviving alternative-compute companies became bandwidth companies — independent corroboration of the campaign's lever

- **Mechanism:** follow the money, not the papers:
  - **Lightmatter:** Envise (photonic compute) sidelined; $400M Series D committed to Passage
    (optical *interconnect*). [SECONDARY reporting + VENDOR product pages]
  - **Samsung (via P7-alt2 E1):** shipped CGRA retired for a Cortex-A5.
  - **d-Matrix/Axelera:** survived by *de-claiming* compute-model novelty — their own posts
    attribute wins to the memory system and the software stack ("Hint: Software Matters").
  - The pattern across all: the durable product in every "alternative compute" company of the
    window is the **memory-bandwidth/interconnect layer**, and the abandoned product is the
    compute model. This is the market independently discovering the campaign's own measured
    hierarchy: the binding constraint is the memory hop (batch-decoupling 11.6–18.2×, DRAM
    regime 14.8×, L7 law), not the execution model.
- **Novelty vs DB:** alt2 logged SRP's replacement as the first commercial-survival datapoint
  in reconfigurable computing; this entry generalizes it to the alternative-computing frontier
  as a *class* and connects it to the campaign's bandwidth channel — absent from the DB.
- **Evidence class:** [VENDOR + SECONDARY + PROVEN-event (funding/product decisions); the
  corroboration reading is MODEL].
- **Single-core judgment / honest band:** not a mechanism — a prior-weight adjustment. It
  lowers the posterior for any future "alternative compute replaces the core" claim and raises
  it for memory-hop levers. No band.
- **Cheapest falsification:** check 2027–28 shipments: if any of these companies ships a
  general-purpose *compute* product beating a same-class CPU part on the campaign's T1/T2
  harnesses, the pattern breaks. (Ubitium, from P7-alt1 E7, remains the cheapest single
  hardware test.)

---

## Dropped claims (per rules — disclosed, not softened)

- **"1.2 petaFLOPS/watt, 45× vs traditional electronic processors, 89% training-time reduction,
  78% less power than H100 clusters"** — circulating in low-quality secondary aggregators about
  Lightmatter; **not found in any primary Lightmatter source.** Dropped entirely.
- **Q.ANT's "50× performance"** headline — vendor datasheet claim with no published benchmark
  methodology; carried only inside the 30×-vs-4–5× de-rating discussion, never as a band.
- **Extropic's "10,000×"** — simulation-derived on a dozens-of-p-bits prototype; carried as a
  reported claim in E4, explicitly not bookable.
- **Corsair "volume shipping June 2026" and the Gimlet Labs 24 s→<2 s figure** — secondary
  reporting only; used with [SECONDARY] flags; the entry's verdict does not depend on them.
- **Axelera "5× vs competitive accelerators"** — vendor benchmark with SDK-dependence disclosed
  in the vendor's own title; never quoted as a CPU-relative band.
- **UPMEM ~14 ns/MRAM-access secondhand figure** — already dropped by d12-alt2 F1; not revived.

## Search log

12 successful queries: (1) Lightmatter Passage M1000 benchmarks; (2) Extropic TSU claims/scrutiny;
(3) Envise independent-benchmark criticism; (4) Normal Computing thermodynamic chip; (5) RRAM CIM
shipping (Weebit/GlobalFoundries/Infineon); (6) Q.ANT NPU claims; (7) d-Matrix Corsair; (8) Axelera
Metis; (9) photonic end-to-end critique literature; (10) Lightmatter pivot; (11) Mythic status;
(12) Extropic paper details + (13) thermodynamic-computing critique + (14) arXiv:2511.00186
details. 2 queries hit HTTP 429; retried once after 60 s backoff; all eventually successful.

---

## TOP-3 for the 10×-single-core question

1. **No lane has a sequential-general-purpose path, and the 2024–26 shipping record proves the
   field agrees:** every device that shipped is a digital throughput co-processor (D12a-08,
   T1-only), every analog lane dies on the precision fence (4-bit states / ADC dominance /
   stochastic-by-design), and the honest band on exact general code is **1.0× for the entire
   analog/in-memory/optical/thermodynamic family** (E5, E1). The campaign's ~1.0–1.2×-vs-OoO
   spatial ceiling absorbs the only surviving subset (E5 corollary).
2. **The collapse is now commercial, not just academic: Lightmatter's Envise→Passage pivot (E3/E6)
   is the Samsung-SRP pattern repeated by the best-funded photonic company — the durable product
   in alternative-compute firms is the bandwidth/interconnect layer.** That independently
   corroborates the campaign's own strongest mechanism (memory-hop bandwidth, batch-decoupling
   14.8×) and re-ranks the 10× search toward the memory lane, away from exotic compute models.
3. **Thermodynamic computing is the newest claim-sharpest lane and the emptiest at hardware
   scale (E4):** a peer-reviewed 8-cell sampler and a 2025 CMOS tape-out with dozens-scale
   p-bits versus 10,000×-class claims derived in simulation — the cheapest falsifier in this
   whole report is p-bit arithmetic (one afternoon, no hardware). Watch one number: the first
   chip with ≥10⁴ p-bits; until it exists, the lane books nothing.
