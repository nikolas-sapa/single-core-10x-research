# Combination Analysis: What Composes, What Conflicts

Companion to `modeling/scripts/combination_model.py` (run it for the numeric
opportunity matrix and best-pairs tables). The headline: **naive multiplication of
solo gains (~25×) is wrong; bottleneck-aware composition yields ~10.56× (W1), ~10.23×
(W2), ~8.77× (W3) with algorithmic freedom, and ~2.65×/3.2×/1.95× for legacy code
(includes the 5% post-Spectre security tax and the niche latency-tolerance tier).**

## 1. Composition rules used

1. Techniques on *different* CPI components compose multiplicatively.
2. Techniques on the *same* component compose with saturation (each successive
   technique removes only part of what remains of that stall pool).
3. Algorithmic gains multiply everything (they shrink the instruction stream itself)
   — but are only available when software may change (T1/T2).
4. Evidence classes do not blend: a "proven-only" portfolio is reported separately
   from an "everything allowed" portfolio.

## 2. Which combinations pay (from the model output)

Best pairs, all workload classes, dominated by:
- Runahead + algorithmic restructuring (W2: 4.5×) — latency tolerance multiplies
  with doing less work.
- In-cache compute + algorithmic restructuring — the compression/structure pairing.
- ISA specialization + algorithmic restructuring (W3: 4.2×) — vectorization is the
  software face of the ISA lever.

The model's full-portfolio results (all 8–10 techniques, exhaustive search):

| Portfolio | W1 | W2 | W3 |
|---|---|---|---|
| All validated techniques + algorithmic freedom | 10.56× | 10.23× | 8.77× |
| Hardware+compiler only (legacy code) | 2.65× | 3.20× | 1.95× |

Interpretation: **the legacy portfolio is where novel execution architectures must
earn their keep.** The radical proposal's DFG engine and near-memory helpers are
precisely the additions that raise the legacy ceiling — they must be modeled as
*base-component* gains that work without recompilation or they fail T3.

## 3. Conflicts and diminishing returns (per-pair analysis)

| Combination | Conflict | Resolution |
|---|---|---|
| Runahead + aggressive prefetching | both inflate bandwidth demand; contention | feedback-directed control (HPCA 2007); model treats as same-component saturation |
| Very wide core + huge ROB | scheduler wakeup logic grows superlinearly [PAL-1] | clustered design (proven in Apple/Zen5-class) |
| Near-memory compute + compression | data must be decompressed where computed | open research probe; flagged |
| CGRA engine + legacy code | needs compiler mapping | hybrid core keeps scalar path; Amdahl on unmappable fraction |
| Deeper pipeline + branch prediction limits | mispredict penalty grows with depth | shallow-at-iso-IPC trend won (Apple-class); keep depth modest |
| Approximate precision + verification-critical W1 | correctness | per-domain opt-in only |

## 4. Synergies worth engineering around

1. **Big ROB is the enabler** — runahead, MLP lifting, and prefetch returns all
   saturate at small windows. Sequence: window first, then latency machinery.
2. **Prediction quality enables width** — 8-wide front ends starve without strong
   predictors; TAGE-SC-L is a prerequisite, not an accessory.
3. **Algorithmic freedom multiplies the whole stack** — every portfolio should ship
   with a software co-design track, or it caps at ~2–3.2×.
4. **3D memory packaging complements near-memory compute** — stacked memory lowers
   the latency the helpers exploit.

## 5. The three complete proposals (see architecture/proposals/)

- **Conservative** (~1.8–2.5×, low risk): compiler/ISA-mature stack on a Zen5-class
  core with stacked cache + strong predictor. Reaches only the legacy ceiling.
- **Aggressive** (~4–6× on suite, medium-high risk): adds on-core CGRA loop engine,
  near-memory helpers, wider front end, on-package DRAM. Requires new toolchain.
- **Radical** (10× on T1/T2, speculative for T3): hybrid OoO + spatial + PIM +
  latency-tolerant ISA + dual-ISA compatibility via translation. The full research
  program.
