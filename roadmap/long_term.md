# Roadmap: Long Term (2–6+ years)

## L1. Radical proposal RTL (gated on medium-term milestones)

- One CGRA tile in SystemVerilog on FPGA (validate timing model against sim).
- Async-future load unit prototype at RTL level.
- Floorplan study: fabric area/power envelope; 3D-stacked memory interface.

## L2. Hardware research bets (parallel, small teams)

- In-cache compute integration (ISCAS-lineage) coherence story.
- Value-prediction probe with modern workloads (time-boxed, kill criterion: <5%
  end-to-end on suite after 2 quarters).
- Compression + near-compute placement research.

## L3. Ecosystem prerequisites for a dual-ISA product

- A flagship consumer: language runtime, framework, or domain stack committed to
  the dataflow ISA (the historical failure mode of novel ISAs is ecosystem death —
  Itanium, Mill; the success mode is a captive stack — Apple).
- Long-term: compiler coverage targets ≥70% of suite time before tapeout.

## L4. Re-assessment triggers

Re-run the full assessment (final_assessment.md) when any of:
- GAA→CFET node transition lands (process factor changes),
- shipping PIM/core-integration products appear (helper evidence class changes),
- simulation milestones M1–M4 land or fail.

## The honest long-term position

- Conservative path ships ~2–2.5× with proven tech — likely matches industry anyway.
- Aggressive path plausibly reaches ~4–6× suite-level; validated by simulation.
- Radical path's 10× depends on compiler/dataflow coverage on real code — the
  single most important open question in this entire research program (E9).
- If E9 fails, the most credible 10× remains T1/T2 with algorithmic freedom, and
  the deliverable-H answer shifts accordingly.
