# Model Notes: Assumptions, Limitations, and Findings

All models live in `modeling/scripts/`. Outputs land in `modeling/results/` as JSON.
Evidence class for all model output: **[MODEL]** — analytical, parameterized by
literature-cited values. They are not measurements.

## cpi_model.py — CPI decomposition and milestone analysis

**Structure.** `CPI = base + branch + frontend + memory` per workload class
(W1 branchy-integer, W2 irregular-memory, W3 regular-numeric). Performance =
`(1/CPI) × freq × algo`, where `algo` captures algorithmic/ISA work reduction.
Milestone analysis exhaustively searches subsets of 8 best-validated techniques,
applying each factor only to the CPI component it actually addresses (bottleneck-aware
aggregation — overlapping techniques on the same component do not multiply).

**Key assumptions (each sweepable in the script):**

| Parameter | Value | Basis |
|---|---|---|
| Retire width | 4 µops/cyc | Skylake [AGNER-1] |
| Mispredict penalty | 15 cyc | [INTEL-1] §3.4.1.1 |
| DRAM latency | 70 ns ≈ 294 cyc @ 4.2 GHz | [7CPU-1] |
| W1: branch freq 0.18, mispredict 4.5% | | SPECint-class profiling [HEN-1] |
| W2: L3→DRAM miss rate 0.55, MLP 1.2 | | pointer-chasing workloads [HEN-1], [WUL-1] |
| W3: streaming, MLP 3.0, low miss rates | | SPECfp-class |
| Memory-instruction frequency | 0.25–0.35 | [HEN-1] Ch. 2 |

**Findings (latest run; includes niche latency-tolerance tier — Hashemi MICRO 2016,
Hsieh ICCD 2016 — and a 5% post-Spectre security tax, CleanupSpec-class MICRO 2019):**

1. Baseline CPI: W1 ≈ 1.19, W2 ≈ 3.49, W3 ≈ 0.46. W2 is dominated (>89% of cycles)
   by DRAM-latency stalls — memory, not computation, is the obstacle for irregular code.
2. **T1/T2 scenario (algorithmic freedom allowed):** 10× modeled as reachable on W1
   (10.56×) and W2 (10.23×) with the full validated technique set; W3 (already
   efficient, bandwidth-bound) reaches 8.77× and does NOT reach 10× without
   bandwidth improvements beyond this technique set.
3. **T3 scenario (legacy code, no algorithm change):** best validated combination
   reaches ~2.65× (W1), ~3.2× (W2), ~1.95× (W3). 5× is not reachable with this
   technique set on any class. **A 10× general-purpose target cannot be assembled
   from currently validated techniques alone** — it requires either (a) workload-
   specific algorithmic change (not available for legacy code), or (b) a new
   execution paradigm that raises the extractable-ILP ceiling itself (see
   `architecture/experimental_architectures.md`).
4. The dominant limiter in scenario 3 is the *composition* of memory latency (MLP and
   prefetching gains saturate the memory component but cannot eliminate it) and the
   base CPI floor set by control-flow uncertainty.
5. Change history: the original run (before niche techniques + security tax) gave
   10.4×/10.8×/8.7× domain and 2.3×/2.5×/1.9× legacy. The deep-dive expansion added
   the multipath/wish-branch tier (branch, 1.3×, MICRO 2005-class) and Continuous
   Runahead + IMPICA helpers (memory, 1.4×, MICRO 2016/ICCD 2016), plus the
   documented 5% security tax — net effect: legacy ceilings up ~15–28%, domain
   ceilings roughly unchanged.

**Known limitations:**

- Static parameterization; no cycle-accurate feedback (e.g., wider cores change miss
  concurrency). Cycle-accurate confirmation requires ChampSim/gem5 runs (`experiments/`).
- Technique factors are single-point literature values; the script's sweep facility
  exists but per-technique sensitivity analysis is future work (tracked in `roadmap/`).
- "algo" factor is a coarse aggregate; per-workload algorithmic gains span 1×–1000×
  and are treated qualitatively in `optimization_techniques/algorithms.md`.

## Cross-checks against the deep-dive literature

- **Branch factor sanity (BP-NOT-SOLVED-21):** ISCA 2021 measures that scaling
  TAGE-SC-L 8→64 KB yields only +2.7% IPC best-case, and server workloads waste
  3.6–20% (avg 9.2%) of cycles on mispredictions. Our model's TAGE factor (2.0× on
  the branch component = 0.12 CPI) yields ~+5% end-to-end on W1 — consistent with
  the paper's numbers, so the branch factor is not over-credited.
- **Prefetch calibration warning (Pythia MICRO 2021):** coverage drops from 62.6%
  (Bingo, SPEC2017) to 35.8% (Pythia, Google warehouse traces). Our memory factors
  are set for W2 *kernel* traces; real-application gains will be lower — flagged
  in niche_techniques.md §9 and reflected in the "expected case" vs "best case"
  distinction required by the brief.
- **Single-thread slowdown history (HP-2019):** 52%/yr (1986–2003) → 3.5%/yr (2018)
  matches our power/frequency/IPC ceiling analysis and supports the claim that the
  10× must come from *composed* novel techniques, not the historical rate.

## Pending models

- `combination_model.py` — interaction-aware composition with diminishing-returns
  curves for overlapping techniques (planned; see `roadmap/short_term.md`).
- `roofline_model.py` — arithmetic-intensity roofline for W2/W3 with candidate
  hardware points (planned).
- `power_model.py` — power/perf envelope check for each architectural proposal (planned).
