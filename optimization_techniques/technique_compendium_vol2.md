# Technique Compendium, Volume II: Multipath Execution, Security Costs,
# Practitioner Dark Matter, Emerging Devices

Continuation of `technique_compendium.md` (§1–12). New sections 13–17. Same legend:
gains are in the cited study's context unless marked "(ours)".

---

## 13. Branch-misprediction tolerance: the multipath family

The complement to prediction: when you *cannot* predict, execute both paths.
Uht's multipath-execution taxonomy is the definitive survey of this family.

| # | Technique | Mechanism | Best validated result | Class | Citation |
|---|---|---|---|---|---|
| MP1 | Full eager execution | execute both paths of every branch | prohibitive bandwidth cost | PROVEN (historical: Stretch "lookahead") | Smotherman's eager-execution history |
| MP2 | Disjoint Eager Execution | select disjoint path pairs to maximize benefit | Uht's formalization; simulation | ACADEMIC | Uht et al. |
| MP3 | Limited Dual Path Execution | dual-path only for low-confidence branches | beats aggressive predictors on hard branches | ACADEMIC | Tyson, Lick, Farrens (U. Michigan TR-346, 1997) |
| MP4 | Dual Path Instruction Processing (DPIP) | process both paths with unified queue | mispredict-bubble removal on hard branches | ACADEMIC | Aragón et al., ICS 2002 |
| MP5 | Wish Branches | predication for hard branches, prediction for easy ones; compiler+h | converts mispredicts to predicated ops | ACADEMIC | Kim, Mutlu, Patt, MICRO 2005 |
| MP6 | Branch runahead (cross-ref niche_techniques §5) | run past impossible branches | removes bubbles for data-dependent control | ACADEMIC | Pruett & Patt |

**Integration note (ours):** the family attacks the same component as B1 (branch),
so the composition model applies diminishing returns; we add MP5/MP6 as a single
"multipath/wish-branch tier" factor of 1.3× on the branch component in
`cpi_model.py` — conservative relative to the literature's per-benchmark claims.

## 14. Security as a first-class design constraint (post-Spectre)

A 10× speculative machine must budget its security tax. Measured costs:

| # | Technique | Performance cost | Storage | Class | Citation |
|---|---|---|---|---|---|
| X1 | Fence-based defense (software) | −74% (TSO) to −900% worst cases | — | PROVEN | InvisiSpec paper's baselines |
| X2 | InvisiSpec (invisible speculative loads) | −21% (Spectre-class) to −80% (futuristic threat model) | moderate | ACADEMIC | Yan et al., MICRO 2018 |
| X3 | CleanupSpec (undo-based) | **−5.1% average**, <1 KB/core | minimal | ACADEMIC | Saileshwar & Qureshi, MICRO 2019 |
| X4 | SpecASan (speculative address sanitization) | −1.8–2.6% | SW-assist | ACADEMIC | ISCA 2025 |
| X5 | Predictor isolation (secure BP) | small; prevents cross-context BP leakage | small | ACADEMIC | 2020-class papers |

**Integration note (ours):** our models now apply a flat **5% security tax**
(CleanupSpec-class budget) to all milestone scenarios. This is the honest,
documented choice: an insecure 10× design is not a deliverable. Design requirement
added to proposals: security tax ≤5% must be shown in simulation before RTL.

## 15. Practitioner "dark matter" — micro-optimization knowledge not in papers

Real, measured, shipping-relevant micro-effects known from engineering practice
(Agner Fog's instruction tables; Intel Optimization Manual; the 2013 Haswell DSB
anomaly saga). Individually small; collectively 1.5–3× on hot loops.

| # | Effect | Mechanism | Typical cost | Class | Source |
|---|---|---|---|---|---|
| D1 | Denormal FP operands | microcode assist per denormal | 10–100× slowdown per op | PROVEN | INTEL-1; FTZ/DAZ flags fix |
| D2 | 4K aliasing | store/load overlap across 4K boundary | ~5–12 cycle penalty per hit | PROVEN | AGNER-1 |
| D3 | Store-forwarding failure | store size/alignment mismatch | ~12–15 cycle stall | PROVEN | AGNER-1 |
| D4 | DSB aliasing / fence-lock anomalies | µop-cache pathological patterns | large loop-specific hits (Haswell 2013) | PROVEN | Fog's microarchitecture doc; public saga |
| D5 | Port contention (Skylake 8 ports) | scheduler pressure on specific ports | up to ~2× loop slowdown in worst cases | PROVEN | port-pressure microbenches |
| D6 | ERMSB / rep movsb tuning | fast-string microcode conditions | memcpy ~2× when conditions met | PROVEN | INTEL-1 |
| D7 | Cache-line splitting | unaligned struct spans 2 lines | extra access per hit | PROVEN | compilers/padding |
| D8 | False sharing | cross-core line ping-pong | unbounded (multithread; noted for context) | PROVEN | — |
| D9 | Branch-aliasing in BTB (same-set collisions) | limited BTB associativity | few-% on branch-dense code | PROVEN | BP literature |
| D10 | JCC erratum-style decode quirks | prefix/decode boundary effects | few-% | PROVEN | Intel advisories |

**Why this section exists:** a "holy book" of CPU optimization that omits the
practitioner layer would impress academics and fail engineers. These effects are
where a large fraction of *actual* single-thread wins on shipping CPUs live.
Validation harness: our `experiments/benchmarks/bench.c` pattern, extended per
effect (roadmap P1).

## 16. Emerging device-adjacent memory techniques

| # | Technique | Mechanism | Status | Class | Citation |
|---|---|---|---|---|---|
| Y1 | STT-MRAM / MRAM LLC | non-volatile, dense last-level cache | researched for >15 years; foundry support (embedded MRAM, e.g., GlobalFoundries/Samsung eMRAM) but no high-tier LLC shipping | ACADEMIC | foundry eMRAM docs |
| Y2 | FeRAM/PCM-adjacent tiers | non-volatile memory tiers | niche products | ACADEMIC | Intel Optane (discontinued 2022 — a *failure datum*: persistence tiering did not sustain a market) |
| Y3 | Cryogenic DRAM operation | lower latency at low temp | research | SPECULATIVE | IRDS |
| Y4 | Processing-using-memory (bulk bitwise) | DRAM-array-wide AND/OR (RowClone/Ambit class) | strong academic prototypes | ACADEMIC | Seshadri & Mutlu, 2016–2020 lineage |

**Y2 lesson recorded as a negative result:** Optane (2022 cancellation) — novel
memory tiers need a killer market; single-core latency is sold by DRAM vendors as
bandwidth, not tiering.

## 17. Packaging / die-to-die (complements §12 T4)

| # | Technique | Mechanism | Status | Class |
|---|---|---|---|---|
| Z1 | UCIe / EMIB / Foveros D2D | chiplet interconnect at 2–10 pJ/bit class | shipping ecosystem (UCIe spec, 2022+) | PROVEN |
| Z2 | Silicon interposers with HBM stacks | bandwidth aggregation | shipping (GPUs; entering CPUs) | PROVEN |
| Z3 | Co-packaged optics | bandwidth at distance | early | ACADEMIC |

Relevance to single-core: D2D lets a 10× core be assembled from multiple dies
(logic die + cache die + I/O die) at near-monolithic latency — an enabler for the
Aggressive/Radical proposals' area budgets, not a performance technique itself.

## Updated coverage statement

With §13–17 the compendium covers **~105 techniques**. Sections 13–15 are
integrated into the quantitative model (`cpi_model.py` TECHNIQUES, security tax);
16–17 are feasibility-layer facts for the proposals' implementation sections.
