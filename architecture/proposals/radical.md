# Proposal 3 — "Radical": Hybrid Latency-Tolerant Dataflow Core

**Question it answers:** what core would we design if we accepted 10×-or-nothing on
T1/T2 and maximum achievable on T3, unconstrained by today's conventions?

## Thesis

The three hard ceilings on single-thread performance are (1) control-flow
uncertainty, (2) memory latency, (3) instruction overhead. Each has a validated
partial answer; none of today's cores integrates all three. The Radical core does:

## Architecture (delta vs Aggressive)

1. **Dual-ISA with translation layer** (mechanism PROVEN via Crusoe/Rosetta 2):
   - Legacy ISA runs on the OoO shell through a translation tier (steady-state
     overhead target ≤10%, Crusoe/Rosetta-class).
   - **A latency-tolerant dataflow ISA** for performance code: instructions name
     *consumers*, not a shared PC; loads are asynchronous futures; the fabric
     schedules when operands arrive.
2. **Spatial dataflow fabric scaled up**: 256–1024 ALUs, distributed token stores,
   per-cluster local SRAM (CGRA-to-EDGE evolution; TRIPS-lineage + modern spatial
   compiler stack from MLIR/TVM ecosystems).
3. **Memory system built for the fabric**: LLC with in-cache compute; near-memory
   gather/scatter engines; on-package DRAM; software+hardware co-managed placement.
4. **Value-prediction probe**: an optional predictor feeding only the dataflow
   scheduler's optimistic firing (cheap to disable; re-tests the controversy with
   modern workloads) — [SPECULATIVE], strictly time-boxed research probe.

## Why this can plausibly reach 10× (and where the model says it can't)

| Workload | Path to 10× | Status |
|---|---|---|
| W3 numeric (T1/T2) | vector/CGRA ~5–8× × algorithmic 1.5–2× | modeled 8.7–17×; credible |
| W2 irregular (T1/T2) | async-load dataflow hides latency by construction + near-mem helpers | modeled ~10.8× w/ algo; dataflow-only ~4–6× |
| W1 branchy (T1/T2) | prediction ~2× + window ~1.2× + freq 1.25× + algo ~2× | modeled 10.4× incl. algo; dataflow-only ~3–4× |
| **T3 legacy** | translation + shell improvements only | **~2.0–3.2× — hard ceiling, unless translation can *rewrite* dataflow (open research, task E9)** |

**The honest statement:** the Radical design reaches modeled 10× on T1/T2 with
algorithmic freedom, and modeled ~4–6× on T2 without *wholesale* algorithm rewrites
(compiler mapping of existing code). For T3-legacy the best credible answer remains
~2.0–3.2×, and the *only* candidate for more is automatic dataflow extraction at
translation time — an open research problem we commit to studying, not claiming.

## What is genuinely new here (novelty disclosure)

- Integration of async-future loads with OoO+dataflow hybrid control: no shipping
  design does this; nearest academic ancestors are TRIPS (2004–07) and decoupled
  access-execute (Smith 1982). [THEORETICAL]
- In-cache compute as a *coherent part of the core's pipeline*: no shipping design.
  [ACADEMIC prototypes only]
- Everything else is composition of evidenced components.

## Implementation requirements

- ISA spec + simulator-first development (gem5/ChampSim patch + custom dataflow
  timing model); LLVM/MLIR backend; FPGA prototype of one fabric tile; the
  translation tier (QEMU-class MVP).
- Cost estimate: 8–12 person-years to validated simulation results; RTL is a
  follow-on decision gated by the simulation milestones below.

## Risks (ranked)

1. Compiler/dataflow mapping coverage on real code (EDGE's death).
2. Verification complexity of hybrid control.
3. Area/power of fabric at low utilization.
4. Ecosystem: dual-ISA needs a flagship consumer (a language runtime or framework).

## Milestones (see roadmap/ for the full plan)

- M1: simulator shows ≥3× on W3 loop suite (CGRA-only). 
- M2: simulator shows ≥2× on W2 with async loads, no algorithm change.
- M3: translation tier ≤10% overhead on legacy suite.
- M4: composed model ≥8× geometric mean on T2 suite in simulation.
- Gate: RTL commitment only after M1–M4.
