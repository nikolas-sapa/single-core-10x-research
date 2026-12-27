# Phase 2: Deep Research Campaign — Breaking the 10× Barrier

**Rule: Phase 1 findings are hypotheses, not facts.** Every important claim gets
independent verification. Nothing is overwritten — this directory records new
cycles; provenance is preserved via git history.

## Lanes and ownership

| Lane | Focus | Owner | Output |
|---|---|---|---|
| 1 | Microarchitecture breakthroughs | agent `lane1-uarch` | lane1_microarchitecture.md |
| 2 | Memory & pointer-chasing | agent `lane2-memory` | lane2_memory.md |
| 3 | Compiler & code generation (CENTRAL QUESTION) | agent `lane3-compiler` | lane3_compiler_mapping.md, lane3_smallest_experiment.md |
| 4 | Novel computing architectures | agent `lane4-novel` | lane4_novel_architectures.md |
| 5 | Semiconductor & physical limits | agent `lane1-uarch` | lane5_semiconductor.md |
| 6 | Algorithmic breakthroughs | agent `lane4-novel` | lane6_algorithms.md |
| 7 | Independent verification / red team | agent `lane7-redteam` | lane7_redteam.md |
| 8 | Experimental engineering | lane2/lane3 agents + main | lane8_experiments.md |
| 9 | Synthesis & architecture | main agent | SYNTHESIS.md |

## Central question (Lane 3, priority)

**Can real-world software be automatically mapped onto on-core dataflow or
reconfigurable execution engines while preserving general-purpose usability?**
Phase 1's verdict (10× depends on it) rests on this being open. Phase 2 attacks it
from: compiler IRs, dynamic/static/runtime mapping, co-design, branch/irregular
handling, DFG extraction, hybrid OoO/dataflow, benchmark compatibility — and seeks
the smallest experiment that can prove it viable or kill it. Also: alternatives
that make dataflow mapping unnecessary.

## Cycle log

- **Cycle 1 (this phase):** parallel lane investigation → cross-criticism →
  targeted experiments → synthesis → revised proposals/roadmap.
