# Lane 7 — Independent Red Team: Attack on Phase 1 Claims

**Evidence classes used:** [PROVEN] shipping-silicon/published records · [MEASURED] run on real
hardware in this lane (Apple M3, exact commands reproducible) · [ACADEMIC] peer-reviewed result on
*its own* baseline · [MODEL] analytic · [THEORETICAL]/[SPECULATIVE] as labeled.
Every claim carries authors, venue, year, and what was measured on what baseline.
No file outside `phase2/lane7_redteam.md` was modified. No git commands run.

---

## Executive summary

Phase 1's *qualitative* architecture survives audit better than its *numbers*. The ~2×
conventional ceiling is real on SPEC-integer terms, and the negative results (frequency,
ISA-switch, widening-alone) hold. But the flagship composed projections do not survive a
numbers audit, and the repo's only *measured* experiment contains a degenerate kernel.

**Top 3 NEW discoveries that challenge Phase 1:**

1. **The E2 "W2 pointer-chase 2.7×" experiment measured a self-loop at address 0, not a
   pointer chase. [MEASURED, this machine]** The kernel initializes `next[i] = (i·2654435761) & (N-1)`
   with `start = 0`, and since `next[0] = 0`, the "chase" never leaves index 0. Disassembly of the
   shipped `bench_o2` binary confirms the inlined loop loads the *same fixed L1-resident address*
   2²⁰ times. A corrected chase (real runtime-built random permutation, opaque to the compiler)
   measures **O0→O2 speedup of 1.02× (L2-resident) and 1.00× (DRAM-resident)** — and the real
   4 MB chase takes 7.29 ms/op, **24× slower** than the 0.3 ms/op reported in
   `experiments/results/E2_software_ceiling.md`. The experiment's interpretation ("direct empirical
   support for the memory-latency thesis") is unsupported by its own data.

2. **The 10.56×/10.23× composed projections are search-order artifacts resting on an unvalidated
   4.5× algorithm multiplier and a 3.02× multiplicative stack of three non-orthogonal
   memory-latency techniques. [MODEL, corrected]** `cpi_model.py`'s headline numbers are the
   *first* technique subsets crossing each target (the full stacks would print 11.93×/14.39×),
   the memory divisor stacks runahead (Mutlu et al., HPCA 2003: **+22% average IPC** on a
   Pentium 4-class 128-entry-window model) × Bingo-prefetch (Bakhshalipour et al., HPCA 2019, on
   ChampSim) × IMPICA (Hashemi et al., **ICCD** 2016 — the model miscites MICRO: real whole-app
   gains **1.92× linked lists / 1.29× hash tables / 1.18× B-trees**) as if independent. Under
   adversarial-but-defensible corrections the T2 projection falls to **~4.5–5.7×**; reaching 10×
   requires an algorithmic multiplier ≥ 4.4–5.6× even with every hardware claim granted.

3. **The repo's own bottleneck decomposition is internally inconsistent and unanchored by any
   measured profile. [MODEL, verified by rerun]** `performance_baseline.md` §4 says W1 is
   branch-dominated (branch ≈ 0.30 CPI) and W2 total ≈ 1.49; the script it cites computes
   W1 branch = 0.12 (memory-dominated, 0.73) and W2 total = **3.49**. The decomposition that
   decides *which techniques matter* differs by 2–3× between the repo's two artifacts, and
   neither is validated against a VTune/perf measurement. Separately, the "~2× ceiling" is
   suite-dependent: **no shipping core exceeds ~2.1× vs 6700K on SPECspeed2017_int** (M4 = 11.72
   vs 8700K = 6.31, Geekerwan 2024 / Milenković et al. ICPE 2019), but **Geekbench 6 shows
   M4/M4 Max at 2.4–2.8×** vs 6700K — so the ceiling claim flips by ±30–40% with suite choice.

### Verdict table

| # | Phase-1 claim | Verdict | One-line reason |
|---|---|---|---|
| 1 | Conventional ceiling ≈ 2× vs Skylake (H1) | **CONFIRMED with corrections** | SPECint: 1.7–2.1× (understated); GB6: 2.4–2.8× (overstated); no core > 2.5× on SPEC integer |
| 2 | Composed 10.56×/10.23×/8.77× (H8) | **WEAKENED** (numbers refuted, structure salvageable) | Double-counted memory stack, unvalidated 4.5× algo transfer, search-order artifacts; corrected ≈ 4.5–5.7× |
| 3 | E2 W2 2.7× pointer-chase (H6) | **REFUTED as measured; thesis direction CONFIRMED** | Kernel is a degenerate self-loop; real chase gives 1.0× O0→O2 |
| 4 | Power/frequency calibration (H5) | **WEAKENED (direction CONFIRMED)** | Two-point fit uses burst-condition voltage; omits leakage; cpi_model's 1.25× freq contradicts power_model's own sweep |
| 5 | W1/W2/W3 benchmark classification | **WEAKENED** | W2 is defined circularly by its bottleneck; T2 mix asserted, not derived; suite divergence ±30–40% |

---

## Claim 1 — H1: "Conventional architectural improvement caps at ~2× vs Skylake"

### Verdict: CONFIRMED with corrections (the ceiling exists; the quoted band is suite-dependent)

**Numbers computed from published records:**

| CPU | SPECspeed2017_int (ST) | Source / conditions | vs 8700K | vs 6700K (freq-scaled est.) |
|---|---|---|---|---|
| i7-8700K (Skylake-derived) | **6.31** | Milenković et al., ICPE 2019 characterization, GNU compiler [ACADEMIC] | 1.00× | — |
| i7-6700K (reference) | ~5.6 (no official submission; 6.31 × 4.2/4.7 iso-IPC scaling) | derived [MODEL] | 0.89× | 1.00× |
| Apple M4 (2024) | **11.72** | Geekerwan measured, 2024 [PROVEN-quality 3rd-party measurement; Apple does not submit to SPEC] | **1.86×** | **~2.1×** |
| Cortex-X925 (Dimensity 9400) | ~10.8 | Geekerwan measured, 2024 | **1.71×** | ~1.9× |
| Snapdragon 8 Elite (Oryon) | ~10.8 | Geekerwan measured, 2024 | **1.71×** | ~1.9× |
| Ryzen 9 9950X (Zen 5) | ~10.4–11 (est. from AMD's +11% ST integer over 7950X; AnandTech, Aug 2024) | [ACADEMIC→PROVEN mix; exact score not retrieved] | ~1.7× | ~1.9× |

**Geekbench 6 cross-check (same-source ratios, cpu-monkey.com aggregation, 2024–2025):**

| CPU | GB6 single-core | vs 6700K (1,347 per cpu-monkey; community median 1,500–1,700) |
|---|---|---|
| i7-6700K | ~1,347–1,600 | 1.00× |
| Ryzen 9 9950X | ~3,250–3,410 | 2.0–2.5× |
| Core Ultra 9 285K | ~3,400–3,500 | 2.1–2.6× |
| Apple M4 | ~3,750–3,810 | **2.4–2.8×** |
| Apple M4 Max | ~4,060 (Tom's Hardware, Dec 2024: GB6 ST king) | **2.5–3.0×** |

**Findings:**
- On SPEC-CPU-like integer — the repo's own stated headline policy — **no shipping core reaches
  2.5× vs the 6700K reference; the best (M4) is ~2.1×, and vs the faster-clocked 8700K only ~1.9×.**
  Phase 1's claim survives here, and is in fact *conservative*: its "1.7–2.2×" band is correct, and
  the "~2–2.5×" in `final_assessment.md` is only reached on Geekbench.
- On Geekbench 6, M4-class cores **do** reach ~2.5–2.8× vs 6700K. Part of this is non-core:
  6700K's DDR4-2133 (~34 GB/s) vs M4's LPDDR5X (~120 GB/s), larger caches, and GB6's subtest mix
  (crypto/ML kernels) [SPECULATIVE attribution split — no public per-subtest decomposition was
  found for this exact pair].
- Per-frequency IPC multiples are ~5–8% below the raw multiples (M4 ≈ 4.4 GHz vs 6700K 4.2 GHz,
  8700K 4.7 GHz).
- Red-team check for counterexamples (H1 falsification): Cortex-X925, Oryon, Zen 5, Lion Cove,
  M4 Max all fall in the 1.7–2.1× SPEC-int band vs Skylake. **No counterexample found.** IBM
  z17 and Fujitsu A64FX/Monaka are not comparable on these suites (no public SPECspeed2017_int
  at these ratios; A64FX is weak on integer) [SPECULATIVE — excluded, not a counterexample].

**What this means for Phase 1:** the ceiling claim is safe as a *conventional-path* statement, but
Phase 1 should quote it as "1.7–2.1× on SPECspeed2017_int; up to ~2.5× on consumer suites that
reward memory bandwidth," because quoting GB6-class numbers as architecture gains inflates the
headroom Phase 3 must fill.

---

## Claim 2 — H8: The composed 10.56×/10.23×/8.77× projections (`cpi_model.py`)

### Verdict: WEAKENED — the numbers do not survive audit; corrected T2 estimate ≈ 4.5–5.7×

I ran `python3 modeling/scripts/cpi_model.py` (output verified; W1 total 1.19, W2 3.49, W3 0.46)
and recomposed the arithmetic under adversarial assumptions. Five independent defects:

**(a) Search-order artifacts.** The script stops at the *first* subset crossing each target, and
subsets are enumerated in fixed technique order. The headline "10.56×" for W1 and "10.23×" for W2
are arbitrary first-crossing combos; the full-stack optimum would print 11.93× (W1) and 14.39×
(W2) by the same arithmetic [MODEL, verified by recomputation]. Conversely W3's "max" 8.77× is a
genuine full stack. The three headline numbers are therefore not comparable quantities.

**(b) Same-component multiplicative stacking of non-orthogonal techniques (the exact
"classic error" the model's docstring claims to avoid).** The memory component is divided by
runahead (1.6) × Bingo/Pythia prefetch (1.35) × IMPICA (1.4) = **3.024×**. These are three
mechanisms competing for the same missing-load latency:
- Runahead: Mutlu, Stark, Wilkerson, Patt, "Runahead Execution," HPCA 2003 — **+22% average IPC**
  on memory-intensive workloads, measured on a Pentium 4-class model with a 128-entry window and
  weak prefetching. Transfer to a Skylake-class baseline with a modern prefetcher and 224-entry
  ROB is not established; on such baselines runahead's *marginal* gain over prefetch is far
  smaller than its gain over nothing [ACADEMIC-on-2003-baseline → transfer unfair].
- IMPICA: Hashemi et al., **ICCD 2016** (cited as MICRO 2016 in the script — wrong venue):
  whole-application speedups of **1.92× (linked lists), 1.29× (hash tables), 1.18× (B-trees)** —
  i.e., the 1.4× component factor is generous for the *best* case and the technique was measured
  as a standalone accelerator, never stacked on runahead+prefetch [ACADEMIC].
- Bingo (HPCA 2019) and Pythia (MICRO 2021) gains are prefetcher-vs-prefetcher comparisons on
  ChampSim with their own baselines [ACADEMIC].
No study measures these three together. A defensible combined cap is ~2.0× on the memory
component, not 3.02× [MODEL].

**(c) The 10× result is carried by an unvalidated algorithm multiplier.** In the T1/T2 scenario,
algo = 3.0 (labeled PROVEN, "per-domain") × 1.5 (approximate computing, ACADEMIC) = **4.5×
work-per-instruction, applied uniformly to all three workload classes** — including branchy
integer (SPECint-class), where no citation supports 4.5×; SIMD+algorithm work of that size is
demonstrated on numeric kernels and specific domains, not across a suite. The compendium's own
header warns: "Do not transfer numbers across baselines." The model violates its own rule.
With the memory stack corrected to 2.0×, hitting 10× needs algo ≥ **4.65× (W1) / 4.40× (W2) /
5.55× (W3)** [MODEL, computed] — i.e., the 10× claim reduces to "algorithmic freedom," which
Phase 1 elsewhere concedes is workload-specific.

**(d) Frequency term inconsistent with the repo's own power model.** `cpi_model.py` uses freq
1.25× ("PROVEN, Intel 18A/14A"). `power_model.py`'s own sweep shows perf/W = 0.84 at 5 GHz —
iso-power frequency gain is ≈ 1.1×, not 1.25×. The 1.25× is defensible only as a *node-migration*
gain, which the power model (single-node, fixed C_eff) cannot represent. Internal contradiction.

**(e) Repo-internal decomposition inconsistency.** `performance_baseline.md` §4 table: W1 branch
≈ 0.30, memory ≈ 0.45 ("control flow dominates W1"); W2 total ≈ 1.49. The cited script computes
W1 branch = 0.12, memory = 0.73 (memory dominates W1); W2 total = 3.49. The decomposition — which
determines which techniques matter — differs by 2.5× on the W2 total between the repo's two
authoritative artifacts. With the doc's W2 CPI (1.49), even the uncorrected memory stack would
not reach 10× on W2. [MODEL — verified by rerun]

**Corrected numbers [MODEL, adversarial-but-defensible]:**

| Scenario | Phase-1 claim | Corrected (memory stack capped 2.0×, algo 4.5×→ stress A) | Corrected (also algo capped 2.5×, stress A+B) | A+B with iso-power freq 1.1× |
|---|---|---|---|---|
| T2 W1 (branchy int) | 10.56× | 9.68× | 5.38× | 4.73× |
| T2 W2 (irregular) | 10.23× | 10.23× | 5.69× | 5.00× |
| T2 W3 (numeric) | 8.77× | 8.10× | 4.50× | 3.96× |
| T3 W1 | 2.65× | — | ~2.15× | ~1.9× |
| T3 W2 | 3.2× | — | ~2.27× | ~2.0× |
| T3 W3 | 1.95× | — | ~1.7× | ~1.5× |

**Bottom line:** with every hardware claim granted at its literature value and only the
*overlap* corrected, suite-level ~10× barely survives for W2 and fails for W1/W3; correcting the
algorithm transfer as well brings T2 to **~4.5–5.7×**. The claim is not refuted in structure
(component-wise Amdahl is the right frame) — but "10× at the suite level" as a modeled result
should be withdrawn and re-derived with (i) interaction-aware memory modeling, (ii) per-workload
algo multipliers with citations, and (iii) a measured profile anchoring the baseline CPIs.

---

## Claim 3 — H6 / E2: the M3 W2 "2.7× pointer-chase" experiment

### Verdict: REFUTED as measured; thesis direction CONFIRMED by corrected measurement

**The bug [MEASURED, this machine — Apple M3, Apple clang, binaries in `experiments/benchmarks/`]:**
- Source: `next[i] = (i * 2654435761u) & (N-1)`; chase starts at `start = 0`.
- `next[0] = (0 · 2654435761) & (2²⁰−1) = 0`. The permutation maps 0→0. **The chase is a
  self-loop at index 0**; it never touches another element.
- Disassembly of the shipped `bench_o2` confirms: the inlined loop is
  `ldrsw x8, [x20, w8]` with `w8 = 0` set *outside* the loop and never modified — a fixed-address
  L1-resident load repeated 2²⁰ times, plus an accumulate.
- Physics check: 0.3 ms/op at O2 = 0.29 ns/iter ≈ 1.1 cycles/iter at ~4 GHz — *below* the
  serial-dependency floor of any dependent load chain (even L1-only ≈ 4 cycles/iter ⇒ ≥ ~1 ms/op).
  The reported numbers were impossible for a pointer chase before disassembly; they are exactly
  what a fixed-address load loop costs.

**Corrected measurement (same machine, same timing method, `/tmp/rt7/rt_chase.c` — runtime-built
Fisher–Yates permutation behind a `noinline` barrier, random nonzero start):**

| Kernel | -O0 | -O2 -funroll | O0→O2 speedup |
|---|---|---|---|
| Real chase, 4 MB (L2-resident) | 7.43 ms/op (7.08 ns/iter) | 7.29 ms/op (6.95 ns/iter) | **1.02×** |
| Real chase, 256 MB (DRAM) | 6543 ms/op (97.5 ns/iter) | 6626 ms/op (98.7 ns/iter) | **1.00×** (noise) |

- Per-iteration costs are physically sane: ~27 cycles/iter for L2-resident chasing, ~97.5 ns/iter
  for DRAM chasing on M3 — consistent with published Apple L2/DRAM latencies [MEASURED].
- **Implication for H6:** pointer chasing is *more* compiler-immune than E2 claimed (1.0×, not
  2.7×), so the qualitative thesis ("compiler optimization cannot manufacture memory parallelism")
  survives and strengthens. But the E2 result file's headline (2.7×, "smallest as predicted") and
  its "direct empirical support" sentence must be retracted: the 2.7× came from a broken kernel,
  and the correct number is obtained by a different experiment than the one reported.
- Additional confounders E2 missed even for W1/W3: `next[]` initialized in plain sight lets an
  inlining compiler constant-fold any structured permutation; `start = 0` is the single worst
  choice (0 is a fixed point of any `i·k & (N-1)` map); `-ffast-math` changes W3 semantics
  (reassociation), so W3's 4.5× is not a like-for-like speedup. W1's 7.1× is on deliberately
  naive code — the file itself concedes this, but still headlines it.

---

## Claim 4 — H5: the power/frequency wall calibration (`power_model.py`)

### Verdict: WEAKENED — conclusions directionally right, calibration not defensible at quoted precision

The two-point Sakurai–Newton alpha-power fit (Sakurai & Newton, IEEE JSSC 25(2), 1990):
(4.2 GHz, 1.2 V, Skylake 6700K) and (6.0 GHz, 1.45 V, Raptor Lake 13900KS), α = 1.5,
V_th = 0.635. I verified the fit passes through both points and reproduces the sweep (perf/W:
1.00 → 0.84 → 0.69 → infeasible ≥ 7 GHz).

**What it misses / what breaks:**
1. **Burst vs sustained conflation.** The 6.0 GHz @ ~1.45 V point is Intel's Thermal Velocity
   Boost: achieved only below 70 °C on up to two P-cores (Tom's Hardware 13900KS review, Jan
   2023); sustained voltage at high frequency is ~1.29 V on typical silicon. Fitting a
   *sustained* envelope through a *burst* operating point biases the knee. The fitted
   "perf/W peaks near today's operating point" survives qualitatively, but the knee location
   carries roughly ±10–15% frequency error [MODEL critique].
2. **Leakage omitted entirely.** P = C·V²·f only; subthreshold/leakage power grows
   superlinearly with V and temperature. This makes the model *optimistic* at high V (helping
   the "42 GHz fantasy" conclusion) but also shifts the perf/W knee *lower* than modeled —
   the qualitative conclusion survives, the numbers don't [MODEL critique].
3. **Generation-locked C_eff.** Comparing 6700K (Intel 14 nm) and 13900KS (Intel 7) inside one
   fixed-C_eff envelope is invalid: the newer node's capacitance differs; the fit silently
   assumes the 50 W base power is comparable [MODEL critique]. The "50 W at 4.2 GHz single-core"
   base is itself an uncited guess despite the "cited" comment.
4. **Perf is not linear in f.** The sweep converts frequency directly to performance; for W2-class
   code, frequency buys almost nothing (memory-latency-bound), so "1.25× freq" overstates W2/W3
   gains even where power allows it [MODEL critique].
5. **What a two-point fit can't represent:** near-threshold/low-Vdd energy-efficient designs,
   specialized shallow pipelines (the H5 test explicitly asks about these), adaptive clocking,
   binning variation. None of these rescue 42 GHz, but several could move the efficiency knee
   above 5 GHz for a *purpose-built* pipeline; Phase 1's "1.3–1.5× realistic frequency gain"
   should be quoted with the knee's error bars, not as a law [SPECULATIVE].

---

## Claim 5 — Benchmark selection bias in the W1/W2/W3 classification

### Verdict: WEAKENED — the classification bakes conclusions in

1. **W2 is circular.** "Irregular memory" is *defined* by its bottleneck (MLP 1.2, 55% of
   L3-missing loads go to DRAM ⇒ memory = 89% of CPI by construction). Any technique portfolio
   attacking memory then looks decisive on W2; any W2 conclusion is tautological. Real
   "irregular" workloads (GAP suites, mcf, omnetpp) mix branch pressure and MLP > 1 in ways the
   class definition excludes [MODEL critique — verified by inspecting parameter choices in
   `cpi_model.py`].
2. **The T2 mix (50% W1 / 25% W2 / 25% W3) is asserted, never derived.** Because corrected W1/W2
   projections straddle the 10× line (stress A), the suite-level claim is determined by the mix
   choice, which is itself a free parameter of the claim [MODEL critique].
3. **Suite divergence is ±30–40%.** Claim 1 shows M4 = 1.86× (SPEC int) vs 2.4–2.8× (GB6) vs
   Skylake. A campaign whose headline depends on crossing 10× cannot leave a ±30–40% swing in
   the *baseline* side unresolved; the repo's policy ("headline claims in SPEC-CPU-like terms")
   is right but was not followed by `final_assessment.md`'s GB6-flavored "2–2.5×" framing.
4. **No measured anchor.** The only measured artifact (E2) is the broken chase of Claim 3; W1's
   parameters were never checked against a VTune/perf profile of an actual SPECint run on any
   machine. The sweep's "robustness" is robustness to varying guesses, not to data.
5. **W3's CPI 0.46** implies the baseline is already at ~2.2 IPC effective — near Skylake's
   practical peak — so W3's 8.77× is almost entirely algo×freq (correctly excluding most hw
   techniques); this is honest, but it means the W3 "10× NOT REACHED" verdict is hardcoded by the
   class definition, not discovered.

---

## What would change my verdicts

- A ChampSim/gem5 run of runahead + Bingo + IMPICA-style helpers *together* on a Skylake-configured
  baseline showing combined memory-component gain > 2.5× would restore the Phase-2/3 numbers.
- A VTune profile of 620.omnetpp/605.mcf/602.gcc on any Skylake-class machine nailing W1/W2 CPI
  decomposition would resolve defect (e) and anchor the model.
- A re-run of E2 with the corrected kernel (already provided in this lane's method) replaces the
  retracted 2.7× with 1.0× — that number should go into `architecture/memory_hierarchy.md`.
- A SPECspeed2017_int submission or Geekerwan-class measurement of Skylake *at matched memory
  bandwidth* would pin whether M4's GB6 advantage is core or uncore.

## Sources

- Milenković et al., "SPEC CPU2017: Performance, Event, and Energy Characterization on the Core
  i7 8700K," ICPE 2019 — SPECspeed2017_int ≈ 6.31 (GNU) [ACADEMIC].
- Geekerwan M4 / Dimensity 9400 (Cortex-X925) / Snapdragon 8 Elite SPEC 2017 measurements, 2024
  [PROVEN-quality third-party measurement; no Apple official submission exists].
- cpu-monkey.com Geekbench 6 aggregations: i7-6700K ≈ 1,347; M4 ≈ 3,810; 9950X ≈ 3,250–3,410;
  community medians for 6700K 1,500–1,700 [PROVEN records, aggregation quality varies].
- Tom's Hardware, "Intel Core i9-13900KS Review: The World's First 6 GHz 320W CPU," Jan 2023 —
  6 GHz TVB < 70 °C burst; ~1.29 V sustained [PROVEN].
- Mutlu, Stark, Wilkerson, Patt, "Runahead Execution: An Effective Alternative to Large
  Instruction Windows," HPCA 2003 — +22% avg IPC, P4-class model, 128-entry window [ACADEMIC].
- Hashemi, Ghose, Ausavarungnirun, Mutlu, "Accelerating Pointer Chasing in 3D-Stacked Memory,"
  ICCD 2016 — 1.92×/1.29×/1.18× whole-app [ACADEMIC]. (Repo cites MICRO 2016: wrong venue.)
- Bakhshalipour et al., "Bingo Prefiltering," HPCA 2019; Bera et al., "Pythia," MICRO 2021
  [ACADEMIC, own-baseline gains].
- Sakurai & Newton, IEEE JSSC 25(2), 1990 (alpha-power law) [THEORETICAL framework, standard].
- Lane 7 measurements (this document): M3 chase reruns, cpi_model.py/power_model.py reruns,
  recomposition arithmetic — reproducible from the commands quoted above and `/tmp/rt7/rt_chase.c`
  [MEASURED].
