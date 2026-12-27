# AGENTS.md — Entry Point for AI Agents

If you are an AI agent (or a human acting as one) pointed at this repository,
start here. This file tells you what exists, what to trust, how to verify, and
where the open questions are.

## What this repo is

An evidence-driven research campaign: **every known path to 10× single-core CPU
performance**, built as a falsifiable research program (not an essay). Three
phases so far; each phase *attacked* the previous one's conclusions.

- **Origin:** the question came from [this X post](https://x.com/AniC_dev/status/2136991992500687068) by @AniC_dev.
- **Owner:** Nikolas Sapalidis (@nikolas-sapa). All commits are his.

## Reading order (shortest path to current truth)

0. `FINDINGS_MAP.md` — graded map of every finding (strong/weak/pending), the
   unfinished-worker relaunch queue, and what's left.
1. `final_assessment.md` — headline answer + Phase 2 revision banner (read the
   banner; it lists every correction).
2. `phase2/SYNTHESIS.md` — the current standing answer after independent
   verification: revised numbers, what survived, what was refuted.
3. `phase3/lane_experiments.md` — the newest *measured* results.
4. `optimization_techniques/technique_compendium.md` (+ `_vol2.md`) — the ~105
   technique catalog with citations and evidence classes.
5. `performance_baseline.md` — the reference CPU and workload definitions.
6. `phase2/HYPOTHESES.md` — statused hypothesis register (OPEN/CONFIRMED/WEAKENED/REFUTED).

## Current standing conclusions (verify, don't trust)

- Conventional single-core progress caps at ~2× vs a Skylake reference
  (suite-dependent: ≤2.1× SPEC int, up to ~2.8× Geekbench).
- No hardware-only portfolio reaches 10× on a representative suite; the honest
  composed estimate is ~4.5–5.7× [MODEL, red-team-corrected].
- The 10× claim is **algorithm-first**: needs an algorithmic multiplier ≥4.4–5.6×
  (structural: compressed execution, change-proportional recomputation,
  domain specialization), enabled by hardware (AMU-style futures loads, Hermes
  hierarchy bypass, 16-wide clustered issue, near-memory traversal).
- Central reframing (Phase 2): "can compilers map code to dataflow engines?" is
  NOT the binding question — DiAG (ASPLOS 2021) solved mapping in hardware and
  still measured only ~1.18× on general code. The binding question is
  **graph-ILP beyond OoO, i.e., dependency-graph shape = algorithms**.

## Measured results you can re-run yourself

All in `experiments/benchmarks/` (Apple clang, `-O2`, single thread):

```bash
cd experiments/benchmarks
cc -O2 -o bench bench.c && ./bench                 # E1/E2: software ceiling (O0 vs O2)
cc -O2 -o chase_variants chase_variants.c && ./chase_variants   # E2b: batch decoupling
cc -O2 -o hashjoin_variants hashjoin_variants.c && ./hashjoin_variants  # E2c: real workload
cc -O2 -o e2d_sweeps e2d_sweeps.c && ./e2d_sweeps  # E2d: residency/prefetch/BFS sweeps
```

Key measured numbers (M3; ratios, not absolutes): serial pointer chase is
compiler-immune (1.08×); batch issue/use decoupling recovers 10–18× on
latent-parallel microbenchmarks but 1.35–1.6× on a real hash join; prefetch
composes weakly with batch (~0 additional).

## Evidence rules (enforced here — follow them)

- Label every claim: MEASURED / REPLICATED / ACADEMIC / SIMULATED / MODEL /
  THEORETICAL / SPECULATIVE.
- Never invent benchmark numbers. Quote external numbers with authors/venue/year
  and the baseline they were measured on.
- Keep T1 (one workload) / T2 (suite) / T3 (legacy) separate; never multiply
  paper speedups measured on different baselines.
- Never overwrite prior conclusions — append dated amendments; git history is
  the provenance record.
- Single-core purity: one fetch context, one thread. Flag anything that sneaks
  in extra processors.

## Where to contribute (open questions, ranked by value)

1. **E3.0/E3.1** (`phase2/lane3_smallest_experiment.md`): build LLVM/MLIR +
   Polygeist, census what fraction of real programs' time is covered by
   extractable dataflow graphs, and measure graph ILP beyond OoO. This is the
   cheapest decisive experiment left.
2. **E2d→E2f** (`phase3/lane_experiments.md`): engineer batch forms that remove
   the per-node overhead limiting the hash-join result (1.35×); test on BFS,
   graph analytics, KV stores.
3. **Compressed execution audit** (`phase3/`): reproduce/audit the 12.8×
   analytics claim on fair end-to-end baselines.
4. **Hermes/AMU validation in ChampSim** (`phase2/lane2_memory.md`): public
   sources exist; the composed W2 number (2.6–3.6×) needs simulation evidence.
5. **Red team** (`phase2/lane7_redteam.md` is the exemplar): every claim above
   is a target. The repo's value comes from refutations, not agreement.

## Repo map

    final_assessment.md        headline answer (+ Phase 2 banner)
    performance_baseline.md    reference CPU, workloads, physical envelope
    phase2/                    campaign: lanes, hypotheses, synthesis
    phase3/                    current cycle: measured experiments, lane reports
    architecture/              domain deep-dives + 3 proposals (conservative/
                               aggressive/radical) + combination analysis
    optimization_techniques/   the compendiums + compiler/software/algorithms
    modeling/                  quantitative models (CPI/roofline/power/combination)
                               — every number regenerable: python3 modeling/scripts/*.py
    experiments/               runnable benchmarks + results + simulation plans
    figures/                   generated charts (source: modeling/scripts/generate_figures.py)
    literature_review/         papers, patents, prior work, niche techniques,
                               failed ideas, industry research
    references/                bibliography.bib + citation_index.md (verification statuses)
