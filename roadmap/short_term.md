# Roadmap: Short Term (0–6 months)

Everything here is executable with current tools and no new hardware.

## P0. Calibrate the models against shipping reality (highest priority)

- E0: run SPECint2017 (or closest available suite) + our bench.c on the best
  available shipping core (M3/M4/Zen5) and compare measured vs modeled speedup vs
  Skylake. Tolerance ±15%. **This validates or corrects every model factor.**
- Deliverable: calibration report in experiments/results/.

## P1. Software ceiling study (E1–E5)

- E2 (done, one machine): -O0 vs -O2 measured on M3 — W1 7.1×, W2 2.7×, W3 4.5×.
- E2b: replicate on x86-64 (requires hardware access).
- E3: PGO+LTO+BOLT on top of -O2 (expect 1.1–1.2× aggregate per published deltas).
- E4: layout (SoA) + explicit prefetch variants of W2 kernels (expect 1.5–3×).
- E5: mixed-suite geometric mean of the full software stack — the honest T3-adjacent
  software ceiling (hypothesis: 1.5–2.5×).

## P2. Simulator infrastructure (prerequisite for everything novel)

- Build ChampSim with Bingo + runahead patches (E7, E8).
- gem5 full-system W2 kernel runs (BFS, SpMV).
- Acquire/record W1/W2/W3 traces (PIN/QEMU-plugin; requires x86 machine access).

## P3. Decision gates

- If E0 calibration fails (models off >25%), re-fit factors before any proposal work.
- Choose between Aggressive and Radical tracks based on E6/E9 early signals.

## Explicitly not in short term

- No RTL, no ISA proposals, no silicon decisions — gated by simulation results.
