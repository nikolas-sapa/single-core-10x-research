# Autopsy of Failed Ideas: What Died, Why, and What It Teaches

The brief requires failed approaches and negative results. Each entry: the idea,
the promise, the death certificate (with cause), and the salvageable lesson.

## 1. Itanium / EPIC (Intel + HP, 2001–2021 retirement)
- **Promise:** compilers statically expose ILP; hardware simpler than OoO.
- **Death:** dynamic memory behavior (cache misses, pointer aliasing) defeated
  static scheduling; x86 OoO improved faster than the compiler could. Also: huge
  code bloat from nop-padding, brutal toolchain cost.
- **Lesson:** any statically-scheduled performance story must *measure* its
  residual uncertainty penalty; schedule only what is provably cache-resident
  (which is why our Radical design uses dataflow with *dynamic* firing, not static
  issue slots).

## 2. Pentium 4 / NetBurst deep pipelines (2000–2004)
- **Promise:** frequency ≫ IPC; scale pipeline depth to 30+ stages.
- **Death:** end of Dennard scaling; 20–31 stages amplified mispredict penalties;
  power density unreachable; abandoned within one generation (Core, 2006).
- **Lesson:** frequency is capped (our power model); depth amplifies uncertainty
  cost. Our proposals keep depth modest and windows wide — the opposite bet.

## 3. Transmeta Crusoe / Efficeon (2000–2005)
- **Promise:** binary translation makes x86 run on a simple VLIW.
- **Death:** translation overhead (10–30%) against a *moving* native baseline;
  native OoO kept improving; the structural advantage never covered the tax.
- **Lesson:** translation is viable (Rosetta 2 proved it) only when the target ISA
  has a large standing advantage or when switching ecosystems wholesale. Our
  Radical dual-ISA plan requires the translated code path to be ≥3× before the
  ~10–30% tax is tolerable — that gate is explicit.

## 4. Value prediction (1996–2003 controversy → dormancy)
- **Promise:** predict computation results, execute speculatively past dataflow
  limits ("exceeding the dataflow limit", MICRO 1996).
- **Death:** once simulators used realistic baselines (strong BP, good caches),
  value-coverage collapsed; verification cost ≫ benefit; consensus negative by
  mid-2000s.
- **Lesson + our stance:** keep as time-boxed probe only (long-term roadmap L2,
  kill criterion <5% end-to-end), never as a portfolio pillar. Honest
  classification: [SPECULATIVE].

## 5. Mill CPU (2003–present)
- **Promise:** belt machine + statically exposed architecture + aggressive
  speculative loads.
- **Status:** no shipping silicon after two decades of development.
- **Lesson:** radical ISA transitions die of *ecosystem* causes before technical
  ones. Any 10× proposal must name its first consumer (roadmap L3).

## 6. 5 GHz race (2003–2005, and again 2019–2023)
- Both episodes ended at the same wall: perf/W peaks near 4.5–5.5 GHz and degrades
  (our power model reproduces this with shipping calibration points).
- **Lesson:** frequency is a ~1.25–1.45× ingredient, never the plan.

## 7. SMT as a single-thread answer
- SMT improves *aggregate* throughput; a single thread gains little (its own ILP
  is what it uses). Our scope excludes it — and the exclusion is principled, not
  arbitrary: MorphCore (MICRO 2012) shows the energy case for in-order-SMT is in
  TLP, not ILP.

## 8. Optical / neuromorphic / quantum "CPU replacements"
- Optics: linear ops only; interconnect wins, not core wins.
- Neuromorphic: different computation model; no SPEC-class evidence.
- Quantum: category error for general-purpose serial code.
- Each excluded with reasons in experimental_architectures.md.

## 9. In-order "simple core + huge caches" revival attempts
- Periodically proposed (esp. embedded); fails on W1 (dependency stalls) and W2
  (latency) — the reason Apple's efficiency cores are in-order but *paired* with
  huge OoO performance cores. Lesson: simplicity trades against exactly the
  bottlenecks (control + memory) that dominate our target workloads.

## Meta-lesson (used in final_assessment.md)

Every failure above died of one of four causes: **(1) physics** (power/frequency),
**(2) uncertainty** (static scheduling vs dynamic behavior), **(3) ecosystem**
(toolchain/ISA adoption), or **(4) mismatched overhead** (translation tax vs
moving baseline). Our proposals are constructed to survive all four: physics
(landscape-compliant power targets), uncertainty (dynamic dataflow firing +
checkpoint recovery), ecosystem (dual-ISA + named first consumer), overhead
(explicit ≥3× gates before compatibility layers).
