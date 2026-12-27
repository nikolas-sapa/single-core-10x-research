# Final Technical Assessment: The Most Credible Path to 10× Single-Core Performance

**Deliverable H.** This is the direct answer to the central question, built on the
models, literature, and measured experiments in this repository.

---

## 1. The answer in one paragraph

A 10× improvement in single-core performance over a Skylake-class reference is
**achievable for workload-specific and suite-level targets (T1/T2), and not
achievable for arbitrary legacy code (T3) with any combination of currently validated
techniques.** The most credible path composes four families of techniques, each
attacking a different bottleneck, because the model shows no single family can exceed
~2–2.5×: (1) work-per-instruction — algorithmic restructuring, vector/domain ISA
extensions, reduced precision (2–5×, proven, but requires software freedom); (2)
memory-latency tolerance — kilo-instruction windows, runahead, ML/spatial prefetch,
near-memory compute (2–3× combined, academic); (3) execution density — 8–10-wide
clustered front ends, hybrid on-core dataflow/CGRA engines for hot loops (1.5–4×,
proven for width, academic for dataflow); (4) process/frequency — GAA nodes, backside
power, 3D-stacked memory (~1.25–1.6×, proven). Composed with bottleneck-aware
arithmetic (`modeling/scripts/cpi_model.py`), these reach modeled speedups of
10.56× (branchy integer), 10.23× (irregular memory), and 8.77× (regular numeric) — i.e.,
**10× at the suite level is at the edge of what the validated-evidence portfolio can
deliver, and requires algorithmic freedom.** (These figures include a 5% post-Spectre
security tax, CleanupSpec-class [MICRO 2019], and the niche latency-tolerance tier
from the deep-dive literature.) For legacy binaries, the same portfolio
tops out at ~2.65× (W1) / 3.2× (W2) / 1.95× (W3), and closing that gap requires automatic dataflow extraction
from compiled code — the single most important open research question (task E9).

## 2. Why not simpler paths (the negative results that shape the answer)

- **Frequency:** the power model shows perf/W peaks near today's operating point;
  42 GHz is fantasy, and 6→7 GHz is already past the efficiency knee. Contributes
  ~1.25× at best. [MODEL over PROVEN data points]
- **Widening alone:** base CPI is a minority term on W1/W2; widening buys ~1.5×.
  Apple/Zen5-class shipping cores prove the ~2× aggregate ceiling of this path. [PROVEN]
- **ISA switch (RISC-V/ARM-for-speed):** encoding is not a bottleneck post-µop-cache;
  buys ~nothing measurable. [PROVEN analysis]
- **Value prediction:** consensus-negative once baseline quality is high. [ACADEMIC]
- **VLIW/EPIC, optical, neuromorphic, quantum:** documented failures or category
  errors for this objective. [PROVEN failure / out of scope]

## 3. The recommended path, concretely

**Phase 1 (proven, ship-grade, ~2–2.5×):** Zen5/M4-class core + 3D-stacked cache +
GAA node + full vector ISA + modern compiler stack. This is the Conservative
proposal; it is where any real program starts, and it validates our models (E0).

**Phase 2 (academic-grade, ~4–6× suite):** add the Aggressive proposal's three
novelties, each gated on its own simulation milestone:
- on-core CGRA/DFG loop engine with MLIR-based mapping (gate: ≥60% suite coverage);
- near-memory helpers for pointer-chasing (gate: ≥1.5× W2 in gem5);
- kilo-instruction window with decoupled commit (gate: ≥1.3× W2 with helpers).

**Phase 3 (research-grade, toward 10×):** the Radical proposal — latency-tolerant
dataflow ISA (async-load futures, consumer-named operations) running beside a legacy
ISA through a translation tier; in-cache compute integrated into the core pipeline;
algorithm co-design as a first-class deliverable. Its 10× claim on T1/T2 is a
*modeled* result (10.2–10.6×) built from components with individual evidence, not a
proven end-to-end result, and its T3-legacy answer (~2.0–3.2×) is the honest limit
unless E9 (automatic dataflow extraction) succeeds.

## 4. What we would tell an engineering team to do Monday morning

1. Run E0 (calibrate models against a modern core) — one week, de-risks everything.
2. Run the software-ceiling suite on every available machine (E2/E3/E4/E5) — the
   cheapest real gains live here and they are measured, not modeled.
3. Stand up ChampSim+Bingo+runahead (E7/E8) — 1–2 engineers, 1–2 months — converting
   the memory-tolerance claims from academic-on-their-baseline to validated-on-ours.
4. Start the MLIR loop-mapping feasibility study (E6/E9) — this decides whether the
   Radical path lives or dies. No hardware money before this.
5. Keep the portfolio's evidence discipline: nothing enters the model without a
   citation or a measurement.

## 5. Confidence statement

| Claim | Class | Confidence |
|---|---|---|
| T1 10× per-workload achievable (with algorithmic freedom) | PROVEN-by-precedent | High |
| T2 suite-level ~10× achievable with composed novel techniques | MODEL (needs sim validation) | Medium |
| T3 legacy 10× achievable with any known technique set | MODEL negative (best portfolio: 2.65×/3.2×/1.95×) | High confidence that it is NOT achievable today |
| Phase-1 ~2–2.5× | PROVEN trend + MODEL | High |
| Phase-2 ~4–6× | MODEL over ACADEMIC | Medium |
| Phase-3 T1/T2 10× | MODEL over ACADEMIC+THEORETICAL | Medium-low, gated on E6/E9 |

The single largest uncertainty is **compiler/dataflow coverage on real code** — the
same uncertainty that ended EDGE in 2009. The entire long-term plan is structured to
resolve that question cheaply, in simulation and compiler prototyping, before
committing hardware resources.

---

*Supporting evidence: `modeling/results/*.json` (regenerable via
`modeling/scripts/`), measured results in `experiments/results/`, per-domain
analysis in `architecture/` and `optimization_techniques/`, citation verification
status in `references/citation_index.md`.*
