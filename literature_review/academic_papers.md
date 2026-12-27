# Academic Papers: Core Literature for 10× Single-Core Performance

Organized by research question. Each entry: authors, title, venue, year, key finding,
and relevance to our objective. Venues/dates verified via publisher pages or author
copies where possible; entries marked *(date not independently verified)* should be
re-checked before external publication.

## A. Instruction-level parallelism limits and superscalar design

1. **D. W. Wall, "Limits of Instruction-Level Parallelism," ASPLOS 1991.**
   Early upper-bound study: with perfect branch prediction and infinite windows,
   parallelism beyond ~7–15 IPC on integer code. Relevance: bounds how far widening
   OoO machinery alone can go. [ACADEMIC]
2. **S. Palacharla, N. P. Jouppi, J. E. Smith, "Complexity-Effective Superscalar
   Processors," ISCA 1997.**
   Showed dependence-check logic grows ~quadratically with issue width; 8-wide with
   smart dependence prediction is near the practical complexity limit. Relevance:
   justifies why "widen the core" saturates; motivates alternative control (dataflow).
3. **A. Sodani, G. Sohi, "Dynamic Instruction Reuse," ISCA 1997.** Reuse of prior
   computation results; limited practical adoption (value prediction family). [ACADEMIC]
4. **E. Sprangle, D. Carmean, "Increasing Processor Performance by Implementing Deeper
   Pipelines," ISCA 2002.** Pentium 4 rationale: perf ∝ depth × frequency trade;
   deep pipelines won on frequency, lost on mispredicts and power. Relevance: the
   frequency/IPC trade that ended with Pentium 4's retreat. [PROVEN, historical]

## B. Branch prediction

5. **S. McFarling, "Combining Branch Predictors," WRL TN-36, 1993.** Foundation of
   hybrid predictors. [PROVEN]
6. **A. Seznec, P. Michaud, "A case for (partially) TAgged GEometric history length
   branch prediction," JILP 8, 2006.** TAGE: state-of-the-art accuracy basis.
7. **A. Seznec, "A 64-Kbytes ITTAGE indirect branch predictor," JWAC-2 2011**;
   TAGE-SC-L won Championship Branch Prediction CBP-4 (2014) and CBP-5 (2016).
   Relevance: best-known predictor class; shipped in POWER10-era and Zen-class cores.
   Mispredict rates on SPECint drop ~40% vs gshare-class on hard benchmarks like
   omnetpp/mcf (CBP competition data). [PROVEN/ACADEMIC]
8. **D. A. Jiménez, C. Lin, "Dynamic Branch Prediction with Perceptrons," HPCA 2001.**
   Long-history learning; revived as Tarsa/ TAGE-Perceptron hybrids in 2018+ research.
9. **Branch prediction is (mostly) solved for W3, hard for W1:** see CBP-5 results;
   residual misprediction rates of 3–10 per 1000 instructions remain for irregular
   control flow. [ACADEMIC]

## C. Memory latency tolerance and prefetching

10. **T.-F. Chen, J.-L. Baer, "Effective Hardware-Based Data Prefetching for
    High-Performance Processors," IEEE TOC 44(5), 1995.** Foundational taxonomy.
11. **O. Mutlu et al., "Runahead Execution: An Alternative to Very Large Instruction
    Windows for Out-of-Order Processors," HPCA 2003.** Unblocking the window on a
    miss; large gains on memory-bound SPECint (mcf, twolf class). [ACADEMIC]
12. **A. Cristal et al., "Out-of-Order Commit Processors," HPCA 2004** (and the
    kilo-instruction follow-ons, SIGARCH CAN 32(3), 2004). Very large windows become
    viable when commit is decoupled. [ACADEMIC]
13. **M. Bakhshalipour et al., "Bingo Spatial Data Prefetcher," HPCA 2019.**
    ~60% improvement over no-prefetcher baseline in their eval; best-in-class spatial
    accuracy. [ACADEMIC]
14. **R. Bera et al., "Pythia: A Customizable Hardware Prefetching Framework Using
    Online Reinforcement Learning," MICRO 2021.** RL-driven prefetching; reports
    ~26–45% speedup class on memory-intensive traces vs best prior (numbers are
    theirs, on their simulator — do not transfer naively to our baseline).
15. **S. Sethumurugan et al., "Voulti," HPCA 2023** — cache line reuse distinctions to
    avoid bandwidth waste. *(date not independently verified)* [ACADEMIC]
16. **W. A. Wulf, S. A. McKee, "Hitting the Memory Wall," SIGARCH CAN 23(1), 1995.**
    The latency-gap trend that makes W2 the hardest class. [PROVEN trend]
17. **S. Srinath et al., "Feedback Directed Prefetching," HPCA 2007.** Accuracy/
    coverage/thresholds; practical prefetch control. [ACADEMIC]

## D. Dataflow, spatial, and EDGE architectures

18. **D. Burger et al., "Scaling to the End of Silicon with EDGE Architectures,"
    IEEE Computer 37(7), 2004**; **K. Sankaralingam et al., "The TRIPS Prototype,"
    IEEE Micro 2007.** Explicit Data Graph Execution: compile-time dataflow, ~2–4×
    claimed IPC gains on regular code; hardware was built (TRIPS prototype chip,
    2007) but the program ended without commercialization. Key negative result:
    polymorphic ISA complexity and compiler immaturity. [ACADEMIC/PROVEN-prototype]
19. **S. Swanson et al., "The WaveScalar Architecture," ISCA 2003 / TOCS 2007.**
    Decentralized dataflow; simulation-only. [ACADEMIC]
20. **S. Pasricha / CGRA line:** Prabhakar et al., "Plasticine," ISCA 2017;
    spatial compilers (Prabhakar et al., PLDI 2016). Modern CGRA evidence:
    order-of-magnitude energy efficiency gains on ML kernels vs CPU. [ACADEMIC]
21. **Graphcore/Cerebras-style spatial compute** (industry, not single-core) — cited
    only as evidence for dataflow-style efficiency, excluded by our single-core rule.

## E. Value prediction and dependence-breaking speculation

22. **M. Lipasti, J. Shen, "Exceeding the Dataflow Limit via Value Prediction,"
    MICRO 1996.** Theoretical gateway past dataflow limits. [ACADEMIC]
23. **F. Gabbay, A. Mendelson, "Using Value Prediction to Increase the Power of
    Speculation," HPCA 1998**; later skeptical studies (Sazeides, MICRO 2003+) found
    benefit collapses once confident branch prediction and good caches are assumed.
    **This is a documented research controversy**: early simulators under-predicted
    baseline quality. Our position: treat value prediction as [SPECULATIVE] for
    general-purpose gains. (Cited in full in bibliography.)

## F. Algorithmic / software foundations

24. **G. M. Amdahl, "Validity of the Single Processor Approach...," AFIPS 1967.**
25. **S. Williams, A. Waterman, D. Patterson, "Roofline," CACM 52(4), 2009.**
26. **C. Lattner, V. Adve, "LLVM: A Compilation Framework for Lifelong Program
    Analysis & Transformation," CGO 2004.** Toolchain foundation. [PROVEN]
27. **D. F. Bacon et al., "Compiler Support for Sparse Matrix Computations," PLDI 1994**;
    and the polyhedral line (Feautrier 1988–1992; Pouchet et al. PLDI 2011, Polly).
28. **Vaswani et al., "Attention Is All You Need," NeurIPS 2017** — cited only as the
    origin of the numerically-reducible attention reformulations exploited by recent
    single-thread inference gains (FlashAttention-style tiling, Dao et al. 2022).

## G. Physics, devices, and technology

29. **R. H. Dennard et al., IEEE JSSC 9(5), 1974.** MOSFET scaling.
30. **G. E. Moore, "No exponential is forever," ISSCC 2003.** End-of-scaling era.
31. **T. Sakurai, A. R. Newton, "Alpha-power law MOSFET model," IEEE JSSC 25(2), 1990.**
32. **IEEE IRDS, "More Moore" / "Beyond CMOS" chapters, 2023.** GAA/CFET/2D-material
    roadmap; backside power; cryogenic computing status. [THEORETICAL for 10× claims]
33. **Horowitz, "Computing's Energy Problem (and what we can do about it)," ISSCC 2014.**
    Energy-per-op floor of ~kT·ln(2) ≈ 3 zJ vs ~aJ-class CMOS reality: ~100× energy
    headroom exists *in physics*, but not on today's substrates. Key motivational cite.

## H. Classic negative results (why techniques failed)

34. **Itanium/EPIC (HP/Intel, 2001):** VLIW statically exposed parallelism; compilers
    could not predict dynamic memory behavior; code-size and toolchain costs ended the
    line. Lesson: compiler-scheduled parallelism is brittle against cache misses.
    [PROVEN failure]
35. **Pentium 4 (2000–2004):** frequency-first design; NetBurst's 20–31-stage pipeline
    was abandoned within 4 years as power/thermal scaling broke (Dennard end).
36. **Transmeta Crusoe (2000):** binary translation + VLIW; competitive software-
    interpreted x86 for a while, then overwhelmed by native OoO progress. Lesson:
    translation overhead must be amortized against a moving native baseline.
37. **Mill CPU (2005–present, ongoing):** belt machine, statically exposed
    architecture; no silicon shipping after ~two decades of development — evidence
    that radical ISA transitions face brutal ecosystem barriers, independent of
    technical merit.
