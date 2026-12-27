# Industry Research Landscape

Who is working on single-core-adjacent performance, and what they have published.
Anything here is industry-reported unless flagged; treat vendor numbers as
[PROVEN] only when independently corroborated.

## Semiconductor / process roadmaps

- **TSMC N2 (2025 production):** first TSMC gate-all-around (nanosheet) node; vendor
  claims ~15% speed or ~30% power improvement over N3E at iso-complexity. Independent
  corroboration pending volume silicon; treat as vendor claim [THEORETICAL→PROVEN in 2026].
- **Samsung SF3/SF2 (GAA):** first GAA node in production (June 2022, SF3E); first-gen
  yields reportedly 10–20% initially (industry press; see sources in README-quality
  note) — evidence that GAA transitions carry real yield risk. [PROVEN event, contested numbers]
- **Intel 18A (2025):** RibbonFET GAA + PowerVia backside power delivery; Panther Lake
  risk production 2025, high-volume manufacturing planned at Fab 52 (Intel newsroom).
  Independent analyses expect yield maturation into 2026–27 (Tom's Hardware reporting).
- **Intel 14A (late decade):** vendor claims >15% perf-per-watt step over 18A.
- **IEEE IRDS 2023:** consensus roadmap — CFET (complementary stacked FETs) mid-2030s;
  2D channel materials research-stage; cryo-CMOS remains niche. **Conclusion: no
  device technology on any credible roadmap provides >2× frequency or >3× energy-op
  improvement on its own this decade.** [THEORETICAL, roadmap-consensus]

## CPU vendors' stated single-core strategies

- **Intel:** client roadmap (Lion Cove → Nova Lake) emphasizes wider cores, no SMT on
  P-cores, Foveros packaging; frequency up to 6+ GHz demonstrated.
- **AMD:** Zen 5 dual-cluster 8-wide; stated focus on IPC + AVX-512.
- **Apple:** unverified internal numbers; public evidence (Geekbench/SPEC leaks and
  analyses) shows decade-long strategy of very wide + very deep windows at modest clocks.
- **IBM:** z-series emphasis on huge L2 (Telum II: 270 MB on-chip L2-class cache),
  branch prediction for mainframe transactional work — evidence that giant on-die
  caches are a viable (expensive) answer for W1/W2 mixes in revenue-critical domains.

## Academia→industry transfer pipeline (active 2020s)

| Technique | Origin | Industry adoption status |
|---|---|---|
| TAGE predictors | academic (Seznec) | shipped (POWER10-class, Zen-class) |
| Bingo/RL prefetching | academic (HPCA 2019/MICRO 2021) | evaluated by vendors; AMD Hexagon-class prefetchers in RDNA are adjacent |
| µop/decode caches | academic+industry (Intel, AMD, Apple) | shipped everywhere |
| Near-memory compute | academic + UPMEM | shipping in niche (UPMEM); Samsung HBM-PIM prototypes |
| In-cache compute (ISCAS) | academic | research prototypes only |
| CFET / 2D materials | research consortia | lab-stage |

## Gaps where industry is NOT investing (our opportunity space)

1. **Single-thread latency tolerance beyond SMT** — runahead/kilo-instruction
   architectures have no commercial champion post-2009.
2. **Dataflow execution with modern compilers** — TRIPS lineage dormant; CGRAs
   (spatial) thriving only in ML accelerators, not as core pipelines.
3. **Core-integrated PIM** — all shipping PIM is memory-side, none core-side.
4. **Compiler-managed caching** (software-managed scratchpads in a general-purpose
   core) — GPUs/DSPs do this; CPUs never have.
5. **Speculative value prediction** — consensus negative; low priority but cheap to
   revisit with modern trace data.

These five gaps are where a 10× program can differentiate; each is mapped to a
proposal in `architecture/proposals/`.
