# Prior Work: Has Anyone Attacked "How Far Can Single-Core Go?"

Survey of prior analyses, projections, and attempts to answer the question this
project attacks — and where our contribution sits relative to them.

## 1. The empirical trajectory literature

- **Hennessy & Patterson, Turing Lecture 2018 / "A New Golden Age for Computer
  Architecture," CACM 62(2), 2019.** The canonical statement of the problem:
  single-thread performance grew ~52%/year mid-1980s to 2003-era, then fell to
  ~3.5%/year by 2018; end of Dennard scaling + memory wall; conclusion: pivot to
  domain-specific architectures. **Our relation:** they declare the general-purpose
  road "ended"; we quantify what a *composed* portfolio could still extract from a
  single core, including domain techniques *inside* one core's pipeline.
- **CPU DB: Recording Microprocessor History — Danowitz et al., ACM Queue 10(4) /
  CACM, 2012.** Open database of 40 years of processors; the data behind the
  single-thread slowdown charts. Used as trajectory evidence.
- **Karl Rupp, "40/45 Years of Microprocessor Trend Data" (2015–2023 updates).**
  Open-data trend charts (transistors, frequency, power, cores, perf/clock).
  Corroborates the 2003–2005 inflection.
- **Daniel Etiemble, "45-year CPU evolution: one law and two equations," arXiv
  1803.00254, 2018.** First-principles argument that frequency scaling stopped and
  IPC scaling is bounded; useful independent check on our power/IPC ceilings.
- **H. Sutter, "The Free Lunch Is Over," 2005.** The practitioner's warning that
  started the industry pivot; cited for historical framing, not evidence.
- **MIT Technology Review, "Why CPUs Aren't Getting Any Faster," 2010** — secondary
  press framing of the same wall.

**Synthesis of the trajectory literature:** everyone agrees *why* single-core
stalled (power, memory, ILP limits). **What none of these provide:** a bottleneck-
aware composition of *all* mitigations into an integrated answer with per-workload
milestones. That integrated composition is this project's core contribution.

## 2. Prior architectural attempts at the same goal

| Attempt | Year(s) | Mechanism | Outcome | Lesson for us |
|---|---|---|---|---|
| Multiscalar / TLS (Sohi et al., ISCA 1995; STAMPede TOCS 2004) | 1995–2005 | split one thread across processing elements speculatively | prototypes only | TLS is *single-thread* parallelism in hardware — but violates our one-fetch-context rule unless reinterpreted as slice execution |
| Checkpoint Processing & Recovery (Akkary, Rajwar, Srinivasan, MICRO 2003) | 2003 | ROB-free large windows via checkpoints | simulation | the structural fix for windows; unadopted by industry |
| Decoupled KILO-instruction (Pericaş, Jiménez et al., HPCA 2006) | 2006 | decouple long-latency loads into slice engines | simulation | directly relevant to Radical proposal's window design |
| Load Slice Core (Carlson, Heirman, Eeckhout, ISCA 2015) / Forward Slice Core (TOCS 2022) | 2015–22 | bypass stalled instrs; steer forward slices to dedicated queues | simulation | scalable latency tolerance without monster ROBs |
| TRIPS EDGE (Burger et al., 2004–07) | 2004–09 | spatial dataflow, polymorphic ISA | prototype chip, cancelled | dataflow control works; toolchain killed it |
| MorphCore (Khubaib, Suleman, Hashemi, Wilkerson, Patt, MICRO 2012) | 2012 | dynamic OoO↔in-order-SMT morphing | simulation | adaptive structure sizing; energy angle |
| Continuous Runahead Engine (Hashemi, Mutlu, Patt, MICRO 2016) | 2016 | memory-controller runahead of load chains | 43.3% weighted speedup (their eval) | memory-side execution is real; single-core-compliant as a helper |
| IMPICA (Hsieh et al., ICCD 2016) | 2016 | in-3D-memory pointer chasing | prototype-class proposal | pointer chasing can execute *where the pointers are* |

## 3. Prior "survey of everything" attempts

- Prefetching: multiple taxonomies (Chen & Baer 1995; Mittal's surveys 2016–2019;
  the 2024–25 intelligent-prefetching survey on arXiv 2606.09955; FetchBench CCS
  2023 for proprietary prefetchers). We inherit these taxonomies in
  `optimization_techniques/technique_compendium.md` but bind them to our CPI model.
- Branch prediction: "Branch Prediction Is Not A Solved Problem" (Lin, Tarsa,
  Iqbal, Sanchez, Mutlu?, ISCA 2021; arXiv:1906.08170) — the key measurement paper:
  64KB TAGE-SC-L yields only +2.7% IPC over 8KB in the best case; server workloads
  waste 3.6–20% of cycles (avg 9.2%) on mispredictions. **Direct input to our
  branch-gain caps** and to the argument that prediction alone cannot carry 10×.
- Whole-system technique catalogs: textbook-level (HEN-1) — comprehensive but not
  composed into a quantified portfolio for a 10× objective.

**Gap we occupy:** per our search, no public work combines (a) full technique
taxonomy, (b) bottleneck-aware quantitative composition, (c) per-workload-class
milestone ladders, and (d) three risk-tiered proposals — for the single-core
question. Our differentiation is that composition, plus the honest T3 ceiling.

## 4. What the community currently believes (and where we push back)

- Consensus: single-core progress = IPC ~5%/yr + node gains ~10–15%/gen; DSAs are
  the real lever. (H&P 2019; IRDS 2023.)
- Our push-back: the *measured* W2-class stall share (~89% of cycles in our model;
  corroborated by the ISCA 2021 branch paper's server numbers and by impica-lineage
  motivation) means latency-tolerant execution — not DSA offload — is the largest
  untouched reservoir for general-purpose code, and it is single-core-compliant.
