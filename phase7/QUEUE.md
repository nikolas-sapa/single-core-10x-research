# PHASE 7 — NEXT-GENERATION RESEARCH QUEUE (permanent)

**Standing queue.** Derived from P7-C-R7 (priced gap falsifiers, pre-registered
scoring rule), P7-C-R8 (roadmap synthesis, top-10 cheapest decisive experiments,
19-entry repricing register), and P7-C-R4 (coverage audit: saturation STRONG
per-lane / WEAK algorithms-numerical / UNSUPPORTED globally; ~80 undiscovered
classes, range 40–150). This file is the campaign's persistent unanswered-
questions register. Items move to DONE with a pointer when a report/experiment
lands. Nothing here closes the mission.

**Scoring rule (pre-registered, P7-C-R7 §method):** score = [P(band≥2×)·log₂(band-mid)
+ P(closure-grade)·1.0] / worker-days. Score <0.15 does not queue; 0.15–0.4
catalogue-only; ≥0.4 = falsifier run. Bands vs the most adversarial baseline
stated in sources. Never multiply across workloads (iron rule).

---

## TIER 1 — falsifiers to run next (≥0.4, cheapest first)

| # | Item | Days | Band / prediction | Kill condition |
|---|------|------|-------------------|----------------|
| F1 | C-R2 composed-representation 4-arm filtered-aggregate scan (early/late materialization × u64/u16) | 0.5–1 | composed 2.3–3.3×; account-sum ±20% | account-sum deviation >20%, ceiling >3.5×, or L1 control ≠1.15× |
| S1 | Dynamic graph repair (G3/G21 lane): hybrid-threshold vs batch-k on campaign BFS | 1–2 | 4–23× update-heavy / 0.8–1× batch [G21 measured] | <4× at batch ≤6 with correct accounting |
| S2 | Self-adjusting computation / change propagation (G1 lane): incremental BFS distance maintenance, 3 arms | 2 | ≥5× over full recompute at δ≤10⁻⁴ | <2× over full recompute |
| F-E | Champ-5 flag+layout tuner over pass parameters (90-cell lattice, BFS-CSR/probe/KV) | 1–2 | 1.0–1.3× fair | >1.3× over FAIR baseline |
| X5 | E-BDL2 automated engine: guard synthesis for the 3 measured blockers (P7-C-R3 plan; skeleton in experiments/prototypes/e_bdl2/) | 3–5 | 1.25–1.45× hash-join vs canon; NULL on BFS | per prereg P1–P6 |
| G3-f | QMC on our numeric kernels (scrambled Sobol vs PRNG at equal accuracy) | 1 | ≥4× under TC conditions [G3 measured-literature] | <2× at preserved accuracy class |
| SE-3f | Sampling/approximate query processing on T2 analytics (PilotDB-class, error-disclosed) | 1–2 | 10–126× above ~10⁷ rows; 0× below | crossover not reproducible |
| G20-f | RVV batched-vs-dependency A/B on the same core via rvv-rollback-style harness | n/a (needs RVV silicon) | — | blocked on hardware; SIMULATED-only alternative: QEMU-user timing (low confidence) |

## TIER 2 — cluster probes (catalogue-only now, 0.15–0.4)

1. Delta-driven work deletion meta-class (G1+G2+G3+G4 are ONE family — price once, max()-book): dynamic dataflow frameworks (Naiad/timely) single-core vs hand-rolled incremental — crossover at δ≈10⁻³; kill if framework >2× slower than hand-rolled at ALL ratios.
2. Algorithms/numerical lane (audit WEAK): multigrid ladder falsifier (PETSc/FFTW, one day); certified early exit (G30's THEOREM-class 4× iteration ratio); s-step negative stands.
3. History lane: ACS-1 follow-through; Kronos/Elbrus mechanisms in modern DBT; Setun-class negatives closed.
4. Hardware enablers: E-CD1 stage-2 gem5 (commit-side checkpoint-vs-block pricing); ρ-cycle retro-audit; PREFETCHI/AMX-class on our kernels if silicon reachable.
5. Compiler lane: BDL generalization to branchy kernels via X5 guard synthesis; dependence-profile-guided true-dependence handling (P7-comp6's 2.1× prize); SLP control-flow niche (Chen PLDI'22 lineage).
6. Representation lane: Software Carry-Save arithmetic 1.5–3× [G18, only measured unconventional-representation win]; Roaring representational multiplier on set-heavy workloads [G6]; QMC representation [G3].
7. Scheduling/OS: worklist order policy (G29's five 0.5–2-day falsifiers); timer-coalescing protocol gates (P7-os6, standing); cgroup/cpu.weight measurement protocol (standing).
8. Composition: stacks α (BFS grand stack) and β (duplicate-key directory) — preregistered in P7-C-R5; X-ORDER pipeline-order sensitivity (running).
9. Measurement layer: adopt P7-G26's standing upgrades (ABBA pairing, MDE gate, layout-stratified binaries, SPRT) into the campaign protocol — do first, cheapest, improves everything downstream.
10. Overflow/expansion: ~80-class residual by cluster (C-R7's 12 clusters); wave 10+ topics from the audit's UNSUPPORTED global-saturation verdict.

## DONE (pointer)
- Galloping (OA-2): falsified as stated — phase7/reports/P7-X-GALLOP.md
- TinyLFU admission: weakened to 1.0–1.4× — phase7/reports/P7-X-TINYLFU.md
- Radix sort: in-band conditional — phase7/reports/P7-X-RADIX.md
- BMSSP: constant-factor death — phase7/reports/P7-num6.md
- Dataflow hardware mapping (Szafarczyk): no CPU baseline — phase7/reports/P7-SZ23.md
- Regime-router: implemented+measured — phase7/reports/P7-C-R6.md
