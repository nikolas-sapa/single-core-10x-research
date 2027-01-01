# FAILED APPROACHES — consolidated negative-results index

*The campaign's negative results are assets: each entry below either failed a
falsifier, was refuted by measurement, or died under fair-baseline audit.
Full details in the linked sources; the NOVELTY_DB appendices carry ~120
further dropped/unverifiable threads.*

## Measured negatives (our own experiments)

| Result | Result | Source |
|---|---|---|
| On-core dataflow / DFG execution as a speedup mechanism | CLOSED: extraction feasible (86% of loops) but 0–18% of TIME extractable; payoff bounded 0.93–1.18× (DiAG/CG-OoO) | phase6/e30_census.md, phase6/e-e30b.md |
| GraphBLAS as a fast single-core BFS engine | 4.34× SLOWER than tuned CSR (sink-verified, 6 runs) | phase5/EXPERIMENTS.md F3 |
| ODeSSy/UJOpt-style check-deletion on C kernels | Not applicable (no safety checks to delete) — honest negative | phase5/EXPERIMENTS.md X4 |
| -O3 auto-vectorization unlocking the layout law | Does NOT (explicit SIMD required) | phase5/EXPERIMENTS.md X1 |
| batch+prefetch composition (Law 2) | ≤1.0× in all tested configurations | phase4 + phase6/e-imv.md |
| prefetch × SIMD-probing (IMV composition claim) | 0.93–0.95 — REJECTED at 32 MB | phase6/e-imv.md |
| e-champ's "+35% monotone" prefetch×batch envelope | Not replicated; corrected to non-monotone peak k=16 | phase6/e-law2x.md |
| Composed portfolio ≥10× vs FAIR baselines | 2.4–4.9× measured on hash-join class (portfolio arm negative vs fair OA) | phase6/c4-comp.md, phase6/rt-c5.md |
| Batch after work-deletion | Subsumed/negative (0.53–0.98×) | phase6/c2-comp.md, phase6/c4-comp.md |
| kchain round-robin interleave at high k | Loses to issue-then-use (7.2 vs 18.1 at k=32) | phase5/x3_pinned_rerun.md |
| 12.8× compressed-execution pillar | GPU-only composite; honest single-core 2–4× | phase3/SYNTHESIS.md |
| AMU 2.42× transferred to DRAM latency | Cannot (µs-regime measurement) | phase3 |
| 12-phase-2 Polygeist-on-brew-LLVM builds | 4 API-mismatch failures; from-source pinned build succeeded | /tmp logs + phase6/e30_census.md toolchain note |

## Literature-level negatives (multi-source, catalogued)

- Universal/reconfigurable fabric as universal accelerator: thrice-refuted
  (1999 PRISC line, 2016 CG-OoO 0.93×, 2021 DiAG) — phase6/d12-alt3.md.
- Value prediction: excluded class; post-2015 record 4–23%; Apple LVP already
  ships the harvestable part — phase6/d2-exec5.md.
- Async/wave-pipelining/TTA as CPU IPC mechanisms: saturated at ~1.0× —
  phase6/d2-exec5.md.
- Learned indexes vs tuned B-trees: negative wave 2022–2025 (one surviving
  positive) — phase6/d7-data2.md.
- Adaptive BSTs (splay/tango/multi-splay): theory never converted to
  wall-clock — phase6/d7-data2.md.
- Standard-algorithm canon: no remaining ≥2× suite-wide mechanism for BFS/
  sort/scan/grep — phase6/d6-algo5.md.
- Quantum/reversible/adiabatic for single-core latency: excluded/priced out —
  phase6/d12-alt6.md.
- Slipstream, CRIB, transputer, iWarp, TTA: dead lines with measured reasons —
  phase6/d2-exec6.md, phase6/d9-hist*.md.
- Historical law: arithmetic deaths stay dead; packaging deaths re-price at
  ≤1.3× — phase6/d9-hist6.md absorption continuum.
