# Roadmap: Medium Term (6–24 months)

Goal: convert the two novel pillars from academic concepts to validated simulation
results, and decide the Radical track's fate.

## M1. CGRA/DFG loop engine in simulation (E6)

- gem5/SystemC timing model of a 16–64 ALU tile; MLIR-based mapping pass for
  W3 loops and selected W1 inner loops.
- Gate: ≥3× CPI on mapped loops, ≥60% coverage on a W3-heavy suite.

## M2. Near-memory helper simulation (E7-adjacent)

- Model in-LLC gather/scatter + pointer-chase assist in gem5; coherence-free design
  (helper reads only, writes returned to core) to sidestep verification cost.
- Gate: ≥1.5× W2 kernel gain in simulation.

## M3. Latency-tolerant ISA design study

- Draft ISA: async-load futures, consumer-named ops, predicated speculation.
- LLVM backend prototype; measure codegen quality on W2/W3 kernels.
- Gate: futures ISA shows ≥1.3× over software-prefetch-only on W2 kernels in gem5.

## M4. Translation tier feasibility (T3 bridge)

- QEMU-based dynamic binary translation MVP; overhead measurement on legacy suite.
- Gate: ≤10–15% steady-state overhead (Crusoe/Rosetta-class feasibility).

## M5. Composed model refresh

- Update cpi_model/combination_model with simulation-calibrated factors; re-run
  milestone analysis; produce go/no-go for RTL on the Radical proposal
  (gates M1–M4 from proposals/radical.md).

## Team/instrument needs (engineering-reality)

- 2 simulator engineers, 2 compiler engineers (MLIR/LLVM), 1 architect,
  access to an x86 measurement machine and CI for simulations.
