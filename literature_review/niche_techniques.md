# Niche and Lesser-Known Techniques: Deep Dives

Techniques the mainstream never shipped (or shipped only in niches), discovered in
the deep literature search. For each: what it does, why it was abandoned/niched,
what it is worth for our 10× objective, and its single-core compliance. These are
the highest-interest items for an architecture team looking for differentiation.

## 1. Load Slice Core & Forward Slice Core (ISCA 2015; ACM TOCS 2022)

- **Mechanism:** split the instruction stream into *slices* — memory-access
  instructions and their address computations form "load slices" that execute on
  separate, simple queues, bypassing stalled mainstream instructions. The Forward
  Slice Core extends this by steering forward-dependent slices to dedicated queues.
- **Why it matters:** it delivers kilo-instruction-like latency tolerance without a
  monster ROB — the scheduler complexity wall (PAL-1) is dodged rather than scaled.
- **Status:** simulation only (their evals: significant IPC gains on SPEC with
  memory intensity; numbers are theirs on their baseline).
- **Single-core compliance:** yes — one thread's stream, sliced.
- **Our use:** candidate mechanism inside the Radical proposal's window design;
  competes with CPR-style checkpoints (MICRO 2003) and decoupled KILO (HPCA 2006).

## 2. Checkpoint Processing and Recovery (MICRO 2003)

- **Mechanism:** replace the monolithic ROB with periodic checkpoints; on
  mispredict/fault, recover to the nearest checkpoint. Removes the ROB from the
  cycle-critical path and makes very large windows practical.
- **Status:** simulation; never shipped (industry kept growing ROBs instead:
  224→~630 entries over 20 years).
- **Our use:** structural prerequisite for S2/S3-class windows in proposals.

## 3. Continuous Runahead Engine (MICRO 2016, Hashemi, Mutlu, Patt)

- **Mechanism:** a *memory-controller-side* engine that continuously executes the
  load-miss chains (filtered instruction stream) so that prefetches cover the
  chain before the core's own runahead would trigger. Reported 43.3% weighted
  speedup on memory-intensive 4-core workloads (their eval).
- **Status:** simulation/prototype-class.
- **Single-core compliance:** compliant when serving one thread's chains (helper
  machinery, like prefetch). Multi-core sharing is out of our scope.
- **Our use:** strongest known attack on the W2 chain-latency term that does not
  require ISA change. Pairs with IMPICA-class in-memory execution.

## 4. IMPICA — in-memory pointer chasing (ICCD 2016, Hsieh et al.)

- **Mechanism:** a pointer-chase unit inside the 3D-stacked memory logic layer;
  the core issues "chase" requests, memory returns the final node — avoiding
  1-round-trip-per-hop.
- **Status:** prototype-class proposal with measured-style evaluation; the 3D
  memory industry (HBM-PIM lineage) validated the placement concept.
- **Single-core compliance:** yes as a per-thread helper; flagged ISA-visible.
- **Our use:** the W2 radical ingredient; combined with L3 async-futures gives the
  "loads complete where the data lives" model.

## 5. Branch Runahead (Pruett & Patt)

- **Mechanism:** when branches are data-dependent (impossible to predict), stop
  predicting — run ahead past them, checkpoint, and recover on resolution,
  continuing to fetch down one path to keep the pipeline warm.
- **Status:** simulation. Complements B1 (TAGE-SC-L) exactly where B1 is weakest:
  impossible-to-predict branches. ISCA 2021's measurements show those still cost
  3.6–20% of cycles on server workloads.
- **Our use:** W1 tail treatment in the Aggressive/Radical proposals.

## 6. Tiny but Mighty (ISCA 2022, Princeton)

- **Mechanism:** a decoupling API + small hardware queues providing scalable
  latency tolerance *without touching the memory hierarchy or core tiles*.
- **Our use:** evidence that decoupling infrastructures can be retrofitted —
  relevant to the Aggressive proposal's risk profile.

## 7. MorphCore (MICRO 2012)

- **Mechanism:** dynamically morph between big-OoO and in-order-SMT structures
  based on workload phase — paying big-core energy only when ILP exists.
- **Our use:** energy-side design point; supports the perf/W constraint (§5
  baseline) for the Radical design's fabric-idle phases.

## 8. Multiscalar / Speculative Multithreading (ISCA 1995; STAMPede TOCS 2004)

- **Mechanism:** decompose ONE thread into speculative tasks across processing
  elements with hardware dependence checks.
- **Single-core compliance:** the boundary question — it adds execution contexts
  beyond one PC stream. **Our position:** excluded from headline claims (violates
  one-fetch-context rule), but its *dependence-checking and recovery machinery* is
  reusable for slice-based designs (§1) that keep a single fetch context.

## 9. Prefetching's intelligent frontier (2019–2025)

- Bingo (HPCA 2019): 47.8% speedup / 62.6% coverage on SPEC2017 (their eval).
- Pythia (MICRO 2021): +3.4–20.2% over Bingo/MLOP; 35.8% coverage on Google
  warehouse-scale traces (their eval) — note the *big drop from SPEC to real
  workloads*; honest calibration for our expectations.
- Sandbox, Themis (2023–25): safe evaluation and software-defined policies.
- FetchBench (CCS 2023): documents proprietary prefetchers; useful for industry
  reconnaissance, not performance claims.
- LLBP (MICRO 2024): last-level branch prediction for large working sets.

## 10. Front-end micro-detail (from the µop-cache literature)

- Skylake DSB: 1,536 µops (32 sets × 8 ways × 6 µops); LSD locks loops in IDQ.
  Front-end can be the bottleneck exactly when loops don't fit DSB/LSD — a niche
  but real stall source that compaction (SW4, F4) addresses.
- "I See Dead µops" (ISCA 2021) and "Leaky Frontends" (2021): security analyses —
  any 10× front-end design must include these attack models (see cso-adjacent
  note: speculative inter-domain leakage is now a design constraint, not an
  afterthought).

## Summary: which niches survive into our proposals

| Niche technique | Enters | Role |
|---|---|---|
| CPR / Decoupled KILO / Load-Slice | Aggressive + Radical | window structure without ROB wall |
| Continuous Runahead + IMPICA | Aggressive + Radical | W2 chain execution near memory |
| Branch runahead | Aggressive | impossible-branch tail |
| MorphCore morphing | Radical | fabric-idle energy control |
| Pythia/Bingo + feedback control | Conservative+ | prefetch stack |
| Multiscalar | excluded (boundary) | machinery reuse only |
