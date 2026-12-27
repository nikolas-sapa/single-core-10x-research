# Simulation Plan (E6–E9)

Status: **planned, not executed.** Nothing in this file is a result. Each task names
its tool, inputs, and the claim it tests — per brief §7 (every major claim needs a
corresponding experiment or credible source).

| ID | Claim tested | Tool | Inputs | Method | Success criterion |
|---|---|---|---|---|---|
| E6 | CGRA/DFG loop engine ≥3× on W3 loops | gem5 + SystemC CGRA timing model or ChampSim custom uop | W3 loop traces (from bench.c numeric + SPECfp-style) | model loop bodies as pre-scheduled DFG ops; compare CPI | ≥3× CPI improvement on mapped loops |
| E7 | Runahead ≥1.4× on W2 | ChampSim + runahead patch | public ChampSim traces (mcf-class) | enable/disable runahead; measure IPC | gain within ±25% of cpi_model's 1.6× factor |
| E8 | RL-prefetch ≥1.3× on W2 | ChampSim with Bingo (open source) | same traces | Bingo vs none vs next-line | ≥1.3× on memory-bound traces |
| E9 | Legacy→dataflow auto-extraction | MLIR/LLVM prototype | C/C++ W1 kernels | measure mappable-loop time fraction + extraction quality | coverage report; go/no-go for Radical M-milestones |

## Trace acquisition

- ChampSim public trace set (https://github.com/ChampSim/ChampSim) — documented
  publicly available traces; we do not fabricate traces.
- Our own W1/W2/W3 traces via Intel PIN or QEMU plugin on an x86-64 machine —
  **requires hardware not present in the current environment**; listed as an open
  requirement for the engineering team.

## Simulator choices (mapped per research_methodology.md §5)

- ChampSim: prefetching/window experiments (paper-faithful models, standard in the
  prefetching literature).
- gem5: full-system, ISA flexibility, CGRA integration via SystemC.
- Neither: our analytical models remain the fast-iteration tool; simulators are for
  confirmation before any hardware decision.
