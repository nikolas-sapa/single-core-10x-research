# Phase 2 Synthesis: What Changed, What Survived, What's New

Lane 9 output — integrates the five independent lane reports (cross-referenced in
each `lane*.md`), the red-team verdicts, and the corrected experiment. Phase 1 text
is preserved; this file supersedes it where they conflict.

## 1. The five biggest corrections to Phase 1

### C1. The central question was wrongly framed (lane3, [PROVEN])
**"Can software be auto-mapped onto dataflow engines?" is not the binding question.**
DiAG (ASPLOS 2021) built the answer — 512 processing elements, arbitrary control
flow, *runtime* DFG construction, zero static mapping — and measured **1.18× perf /
1.63× energy-efficiency vs an aggressive OoO core** on Rodinia + SPEC CPU2017.
So even a solved mapping buys ~1.2× on general code. The binding uncertainty moves
to: **how much ILP/MLP exists in extractable graphs beyond what OoO already
captures?** (cheap to measure — E3.1 below). Corollary: TRIPS's failure was
*compiler quality* (0.6× Core-2 unmodified SPEC vs ~3× hand-optimized, Gebhart et
al. ASPLOS 2009), not the concept — but the concept's *ceiling* is now measured.

### C2. The E2 experiment was buggy; the thesis got stronger (lane7, [MEASURED])
The original W2 pointer-chase result (2.7×) was a self-loop artifact. Corrected:
**1.08×** (our re-run) / 1.02× (lane 7's independent version). Real pointer
chasing costs ~30 cycles/hop and compilers recover ~nothing — the
memory-latency thesis is now *correctly* measured, and stronger than before.

### C3. The composed 10× projection was optimistic (lane7, [MODEL-corrected])
Phase 1's 10.56×/10.23× transferred literature factors measured on *other*
baselines and stacked three non-orthogonal memory techniques (runahead's +22% avg
is a Pentium-4-era number; IMPICA whole-app gains are 1.2–1.9×, not more; the
43.3% CRE figure is a 4-core weighted speedup). Corrected honest composition:
**T2 ≈ 4.5–5.7×**; 10× requires an algorithmic multiplier of **≥4.4–5.6×** even
granting every hardware claim — which re-positions *algorithms* (lane 6) as the
load-bearing member of any 10× claim, not an optional multiplier.

### C4. The "8–10-wide wall" is a monolithic-scheduler artifact (lane1, [ACADEMIC])
Inria's clustered-issue line (Michaud/Mondelli/Seznec, TACO 2015 + Mondelli thesis
2017) demonstrates **16-wide clustered issue at constant clock**, +25–40% IPC.
The H7 amendment: monolithic 8-wide is the limit; clustered 12–16-wide costs ~2×
scheduling state for ~1.25–1.4× IPC. Phase 1's proposals under-priced width.

### C5. The frequency wall is thermal/power-delivery, not transistor physics
(lanes 1+5/7, [PROVEN event])
Consumer silicon hit **9.2 GHz under liquid helium** (2026 record) — same silicon
that caps at ~6 GHz in normal cooling. Phase 1's frequency *contribution*
(≤1.25–1.6× at iso-power) stands; the wall's *identity* changes, making cooling and
power-delivery impedance (resonant clocking: −8% chip power on z13; PowerVia: −30%
IR drop) the highest-value physical levers. Power-model calibration is weakened
(6 GHz fit point was a sub-70 °C burst; leakage omitted) — flagged for re-fit.

## 2. What survived (and got stronger)

- **Memory latency is the dominant obstacle for irregular code** — now correctly
  measured (E2 correction) and corroborated independently.
- **Async-load futures**: upgraded [THEORETICAL]→[ACADEMIC]. AMU (CARRV 2022 →
  TACO 2024): built RISC-V extension, loads/stores commit without waiting,
  **2.42× avg** on memory-bound workloads. **Hermes** (MICRO 2022): perceptron
  predicts DRAM-bound loads and *bypasses L1/L2/L3 probes* — refutes "only PIM
  can attack the latency term." Zen 5 ships **58 misses in flight/thread** (Glew's
  1998 "MLP yes! ILP no!" fully vindicated). Corrected core-side W2 potential:
  **~2.6–3.6×** (Phase 1 said 2–3×).
- **The hybrid thesis** (OoO shell + spatial engines): now *measured*, not argued —
  a Tenstorrent Tensix core runs general FFT ~2.8× *slower* than one Xeon core
  (arXiv:2506.15437, real silicon), and both Tenstorrent and Groq keep RISC-V
  cores in-tile for branchy code.
- **Control-Flow Decoupling** (MICRO 2012, +43% perf/−41% energy): the strongest
  no-new-ISA control-flow technique, absent from Phase 1's compendium — added.
- **Security tax framing holds** (CleanupSpec −5.1%); InvisiSpec-class hardening
  (−21–80%) is the budget if the threat model is futuristic — now a proposal gate.

## 3. New mechanisms Phase 1 missed (the actual "discoveries")

1. **Hermes hierarchy-bypass prediction** (MICRO 2022, open source) — composes
   with any prefetcher; attacks the ~14-cycle L1-probe + L2/L3 overhead itself.
2. **AMU async-load ISA** (TACO 2024) — the Radical proposal's "futures" ISA
   exists in evaluated form; its 2.42× is the best single-technique W2 number.
3. **Speculative dependent-load issue from predicted addresses** (Bekerman
   ISCA 1999 lineage, never shipped) — lane 2's recommended ChampSim experiment.
4. **Compressed *execution*** (12.8× avg vs HeavyDB on real analytics,
   arXiv:2506.10092) — operate on compressed data end-to-end.
5. **Change-proportional recomputation** (differential dataflow CIDR 2013;
   Adapton PLDI 2014, in production at Meta) — the "never revisit the unchanged
   world" mechanism shared by every >10× algorithmic class.
6. **Hardware function-level memoization** (Intel patents US6553394B1 et al.;
   MCACHE 10.6–22.8% SPEC CPU95) — memoization as a core mechanism, not software.
7. **Reversible/adiabatic CMOS first silicon** (Vaire Ice River, 22 nm, 2025;
   energy-recovery ratio >1.0) — watch item for the energy wall (~2027 datapoint).
8. **Control-Flow Decoupling** (MICRO 2012) — see §2.

## 4. The revised answer (draft, for final revision after experiments)

- **T1 (specific workload):** unchanged — 10×+ routinely achievable.
- **T2 (suite):** honest portfolio ≈ **4.5–5.7×** with every hardware claim
  granted; 10× **requires the algorithmic multiplier ≥4.4–5.6×**, i.e.,
  change-proportional/compressed/specialized software co-design. No purely
  hardware portfolio reaches 10× on a representative suite.
- **T3 (legacy):** ~2.7–3.6× with the corrected W2 stack (up from 2.3–3.2× via
  Hermes/AMU/58-MLP). Still no validated path to 5×.
- **The 10× is therefore an algorithm-first result with a hardware enabler stack** —
  the opposite emphasis from Phase 1.

## 5. Experiment ladder (effort-ranked, from lanes 2/3/7 + E2 correction)

| ID | Experiment | Effort | Falsifies |
|---|---|---|---|
| E3.0 | Coverage census: fraction of real benchmark time in mappable DFGs (Polygeist/MLIR static pass + profiles) | ~1 person-week | kills auto-mapping strategy if <20% |
| E3.1 | Trace-driven ILP ceiling of extracted graphs vs OoO baseline | ~1–2 person-weeks | kills dataflow bet if headroom <1.3–1.5× |
| E2b | W2 kernel variants on M3 (SoA, prefetch distance, batching) | days | updates H6/H2 with real numbers |
| E7' | ChampSim: Hermes-style bypass + AMU-style futures on W2 traces | 2–4 weeks | validates 2.6–3.6× core-side claim |
| E9' | Pointer/address prediction study (Bekerman lineage) | 2–4 weeks | tests the never-shipped mechanism |
| P1' | Control-Flow Decoupling replication in gem5 | 2–4 weeks | prices the strongest no-new-ISA lever |

Full pre-registered versions with expected results and falsification criteria:
`lane3_smallest_experiment.md` (E3.x), and lane reports for the rest.

## 6. Process record

- Cycle 1: 5 independent agents, ~60 searches total, 2,643 lines of lane reports,
  1 refuted experiment (E2, corrected), 2 citation corrections (IMPICA ICCD not
  MICRO; MorphCore −22% ED²S not +22% perf), 1 failed-verification thread dropped
  (BitSlicer) rather than cited.
- Cycle 2 (measured, this machine): **E2b** — software issue/use decoupling
  recovers 10.3× on latent-parallel pointer microbenchmark (0.56 ms vs 5.75 ms
  per 2²⁰ hops, k=32); naive interleaving fails (k-chains monotonically worse).
  **E2c** — the same restructuring on a real hash-join probe yields only
  **1.35×** (62.5→46.7 ms, identical work verified). E3.1-mini: analytical
  graph-ILP ceilings (numeric ~N-wide / branchy ~2–4 / serial chase = 1) explain
  both. **Net effect on the revised answer:** software scheduling recovers
  ~1.3–1.5× on real W2 algorithms; large W2 recoveries need hardware futures
  (AMU-class) or structural algorithm change; the 10× suite claim rests on the
  algorithmic multiplier (≥4.4–5.6×) from structural techniques.
- Next cycle: E2d (prefetch+batch hybrids, wider K), E3.0/E3.1 with LLVM/MLIR
  toolchain build, E7' ChampSim Hermes/AMU validation.
