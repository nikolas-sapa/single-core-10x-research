# Experimental and Novel Architectures

Screening every candidate in brief §4G against the strict single-core requirement,
with workload fit, evidence, and viability. Verdicts feed the proposals in
`architecture/proposals/`.

## Screening table

| Architecture | Single-core compliant? | Best workload fit | Best evidence | Gain evidence | Viability verdict |
|---|---|---|---|---|---|
| **Dataflow / EDGE (TRIPS)** | Yes (one thread) | regular loops, kernels | TRIPS silicon 2007 [SANK-1] | ~2× vs contemporaneous superscalar (their eval) | real but toolchain-dependent; hybridize |
| **WaveScalar dataflow** | Yes | streaming | ISCA 2003, sim only | sim-level | superseded by CGRA evidence |
| **VLIW / EPIC** | Yes | regular, predictable | Itanium [PROVEN failure] | failed vs OoO | reject as primary; ok for inner-loop cores |
| **CGRA / spatial (Plasticine, Plasticine-class)** | Yes (one control thread) | ML kernels, dense linear algebra | Plasticine ISCA 2017; Gemini-class | 10–100× energy vs GPU-class on mapped kernels | strong for W3/T1; needs spatial compiler |
| **Coarse-grain reconfigurable within core (ADRES-class)** | Yes | loops | ADRES (2008→) academic lineage | 2–5× on mapped loops [ACADEMIC] | candidate for Aggressive proposal |
| **Transport-triggered / MOV-only (TTA)** | Yes | special cases | academic (TCE toolchain) | similar to VLIW | niche |
| **Neuromorphic (Loihi class)** | No (different compute model, event-driven) | sparse event streams | Intel Loihi 2 (2021) | domain-specific, not CPU-comparable | out of scope for CPU 10× |
| **Analog in-memory matrix (ReRAM/SRAM CIM)** | Partially (as core-attached unit) | dense GEMV | ISSCC/Nature Elect. demos | 10–100× energy on GEMV (lab) | T1-only; precision/integration unsolved |
| **Optical computing** | No (throughput device) | linear ops | Nature 2017+ demos | narrow | reject for CPU path |
| **In/near-memory compute (UPMEM, HBM-PIM, ISCAS)** | Yes (as helper) | W2 irregular | UPMEM shipping; ISCAS papers | 4–16× on mapped kernels (3rd-party UPMEM studies) | strong W2 ingredient |
| **Binary-translation overlay (Crusoe/Rosetta)** | Yes | compatibility | Crusoe, Rosetta 2 | translation overhead 10–30% steady-state | enabler for Radical ISA proposal |
| **Asynchronous (clockless) logic** | Yes (implementation, not model) | all | academic prototypes | energy, not IPC | implementation risk, no IPC gain |

## Deep dives on the two credible "paradigm" candidates

### A. Hybrid dataflow execution (EDGE/CGRA as an on-core engine)
- **Idea:** keep a conventional OoO scalar core for control/serial code; map hot
  loops to an on-core spatial dataflow fabric (CGRA tiles with static routing,
  software-pipelined, fed by the same caches). The *thread* remains single: the
  fabric executes its loop bodies; the scalar core orchestrates and retires.
- **Why it can be big:** removes front-end, branch, and much scheduling overhead from
  steady-state loops; CGRA evidence shows large energy/perf wins on mapped kernels
  (Plasticine ISCA 2017; ADRES lineage).
- **What it is NOT:** not proven for *general-purpose* code; coverage depends on the
  fraction of time in mappable loops (Amdahl). For W1 desktop code, mappable-loop
  fractions are lower; for W3 and many T1 workloads, near-total.
- **Validation plan:** LLVM pass to identify/map loops → gem5-integrated CGRA timing
  model or SystemC → compare against O3CPU baseline. (See experiments/simulations.)

### B. Core-integrated near-memory compute for irregular work
- **Idea:** put simple ALUs into the LLC (in-cache compute) and into memory-side
  paths for one thread's pointer-chasing work (bulk gather/scatter, graph frontier
  expansion) — the thread issues "accelerated memory ops" and continues.
- **Evidence:** UPMEM (shipping, third-party-verified gains on irregular kernels),
  ISCAS in-cache compute (simulated), Samsung HBM-PIM (prototypes).
- **Single-core boundary:** helper engine serving the one thread = in scope; flag as
  ISA-visible asynchronous execution.

## Rejected after analysis (with reasons recorded)

- **Optical CPU:** physics supports linear ops only; no general-purpose path.
- **Neuromorphic as CPU:** different model; no SPEC-class evidence.
- **Pure VLIW general-purpose:** Itanium; also Mill (two decades, no silicon).
- **Quantum:** category error for this objective.
- **Superconducting RSFQ:** no DRAM coexistence path; ecosystem absent.

## The synthesis insight (for deliverable H)

No single paradigm covers all three workload classes:
- W3 → wide vector/CGRA (proven-ish);
- W2 → near-memory compute + latency-tolerant ISA (academic, shipping in niches);
- W1 → better prediction + very wide/deep OoO (proven, saturating ~2×);
- plus algorithmic restructuring, which multiplies everything on T1/T2 and is the
  only lever that works for *all* classes when software may change.

**The credible 10× is a hybrid:** wide OoO shell + spatial loop engine + near-memory
helpers + latency-tolerant ISA extensions + algorithmic freedom. That hybrid is
proposed as the Radical design in `architecture/proposals/radical.md`.

## References
SANK-1: Sankaralingam et al., "TRIPS prototype," IEEE Micro 2007; Swanson et al.
ISCA 2003; Plasticine ISCA 2017 (Prabhakar et al.); ADRES: Mei et al., 2008;
UPMEM: external analyses (e.g., 2021–2023 published benchmark studies); ISCAS 2020;
Loihi 2 (Intel, 2021).
