# RT-ext3 — External red-team review of the dataflow-closure result

**Reviewer:** RT-ext3 (external; did not produce this research). **Date:** 2027-01-01.
**Target:** `phase6/e30_census.md` (E3.0 loop-count census) + `phase6/e-e30b.md`
(E3.0b time-weighted census). **Claim under attack:** "the dataflow-extraction
question is settled — extraction is not the bottleneck; graph-ILP is, bounded
above by DiAG/CG-OoO/Multiflow evidence at ~1.0–1.5×" and "time-weighting
inverts the 86% headline — pure DFG-extractable time is ~0% (L1) to 18% (L0)".

**VERDICT: WEAKENED** (not REFUTED, not SURVIVES).

The *measurements* are real and I reproduced the headline numbers from the raw
artifacts. The *conclusion* ("settled", "extraction not the bottleneck",
"~1.0–1.5× ceiling") is over-licensed on four independent grounds: (1) the
ceiling rests on two citations, one of which is miscategorized; (2) the
PolyBench WHILE row is a stale-toolchain misclassification that the verdict doc
presents as fact; (3) the time-weighted half was measured on three
self-selected pointer-heavy programs and never on the corpus where the 86%
lives; (4) post-2023 literature contains >1.5× claims for dataflow/spatial
execution of general code, contesting the fixed-ceiling framing.

---

## What I verified (so the attack is fair)

- **Counts reproduce.** `experiments/e30_census/polybench_census_raw.json`
  sums to exactly the reported 155 / 0 / 10 / 16 over 30 kernels = 181 loops.
  `e30b_results.json` reproduces every per-program row of the e-e30b table
  (k1 2179 samples 0%; k2 3446 samples L0 100% / L1 0%; k3 2921 0/100-RELAXED;
  k4 2670 0%; chase64 5067 → 7.8% L0; c1_ladder 5075 → 0% L0, 4.4% RELAXED).
  Combined L0 = 17.98% checks arithmetically (≈ k2's 3446 + chase_batch's
  ~395 recovered memmove samples over 21,358).
- **DiAG citation is accurate.** DiAG, ASPLOS 2021
  (dl.acm.org/doi/10.1145/3445814.3446703): 1.18× performance, 1.63× energy
  vs an aggressive OoO CPU at 512 PEs on Rodinia + SPEC CPU2017. The
  campaign's "~1.18× on general code, mapping handled" is a fair reading.
- **The k2_batch L0/L1 split is genuine and a good catch** (raw MLIR shows
  `affine.load → index_cast → memref.load`): the iter_args-only criterion
  really does misclassify an indirect gather as extractable. This refines the
  tooling in the campaign's favor.
- **Pointer-heavy workloads really are serial-dominated.** Whatever its
  selection bias (§4), the sampled evidence that chases/probes/KV-store loops
  carry ~all the time is internally consistent and plausible.

## Attack 1 — Counts and samples are not speedup bounds (STRONG HIT)

The E3.0 verdict sentence "the dataflow-extraction question is settled …
bounded above by DiAG/CG-OoO/Multiflow evidence at ~1.0–1.5×" is a chain of
three links, none of which the census itself provides:

1. **The census contains zero speedup data.** Loop counts (E3.0) and leaf
   sample classes (E3.0b) measure *extractable structure coverage*, not what
   any extractor yields. "Extraction coverage is not the constraint" is
   licensed for the dense corpus; the speedup ceiling is not.
2. **CG-OoO is miscategorized.** CG-OoO (Mohammadi & Aamodt, ACM TACO 14(4),
   2017; dl.acm.org/doi/10.1145/3151034; arXiv 1606.01607) is an
   **energy-proportional OoO design** — "near in-order energy with near
   out-of-order performance." Its headline result is closing 64% of the
   in-order↔out-of-order *energy* gap at OoO-level performance. It is a
   block-level OoO execution model, not a dataflow-graph-extraction result,
   and its ~0.93×-of-OoO performance figure says "we matched the baseline,"
   not "dataflow extraction caps at 0.93×." Using it as an upper bound on
   dataflow payoff is a category error. It cannot bound what a dataflow
   extractor achieves because dataflow extraction is not what it measures.
3. **The actual bound-holder is unmeasured.** E3.0 itself defers the real
   analysis to E3.1 ("the ILP inside them (E3.1) is the bound"), i.e., the
   ceiling is asserted from two external data points (one miscategorized,
   plus an unexplained "Multiflow evidence" pointer to a 1980s VLIW compiler
   company) while the campaign's own ILP analysis is open. Two datapoints,
   one misread, generalize into a "settled ~1.0–1.5×" claim — that is the
   definition of over-licensing. Note also DiAG's 1.18× is against a
   2019-era aggressive OoO at 512 PEs; the relevant bound for a 2027 single
   core is not shown to transfer.

**What survives attack 1:** the *coverage* half of the conclusion
("dense graphs are extractable; pointer code inverts") is supported. The
*ceiling* half ("~1.0–1.5×, so 10× cannot come from dataflow") is asserted,
not measured, and one of its two pillars does not support it.

## Attack 2 — Stale machine-generated PolyBench MLIR (STRONG HIT on one row; soft hit on the 86%)

Confirmed provenance: the census read
`p5build/Polygeist/tools/polymer/example/polybench/EXTRALARGE/*/​*.mlir` —
shipped, old-dialect, x86_64-linux artifacts from the Polymer example tree,
generated by an older Polygeist. The campaign's own runner
(`run_wd_census.py`, known_toolchain_issue / honest_limits) admits:
*"while-detection via scf.while: for-loops that cgeist lowers to while in the
old shipped MLIR (init_array loops) count as while."*

Independent verification of the damage: in the shipped 2mm MLIR,
`init_array`'s 7 ordinary bounded `for` loops are lowered to `scf.while`
(per-function census in `wd_census_raw.json`). PolyBench kernels contain no
data-dependent-exit loops. Therefore:

- The E3.0 headline row **"WHILE (data-dep exit) 16 (8.8%)" is false as
  stated.** Those loops are overwhelmingly init/utility `for` loops reshaped
  by the old lowering (plus polybench.c timer/IO utility loops — census.py
  counts globally, and the runner notes "probe counts include utility loops
  in polybench (init/timer)"). e30_census.md asserts "(data-dep exit)" as
  fact while the campaign's later tooling internally retracts it. The
  verdict doc was never corrected.
- **The 85.6% denominator is polluted.** census.py counts loops file-wide:
  2mm reports 16 loops for a kernel with ~5. Some affine_dfg loops are also
  harness loops. The kernel-only slice in `wd_census_raw.json` classified
  just 4 kernel-function loops in total across 30 kernels — the per-function
  split that would certify "kernel loops are DFG" was not actually computed.
- **The cross-check claim is weaker than stated.** run_wd_census.py claims
  "same corpus and numbers as E3.0 — cross-checked: 2mm reproduces 6/0/1/9",
  but aggregate wd_census totals are 178 loops (155/0/7/16) vs E3.0's 181
  (155/0/10/16). One kernel reproduced; the aggregate did not.
- **cgeist cannot re-verify on this host** (SIGSEGV in MLIRASTConsumer on the
  polybench.h macro layer), so nothing on the current toolchain ever
  reproduced the shipped artifact end-to-end. The staleness risk is real and
  uncontrolled.

**What survives attack 2:** the *kernel* loops of PolyBench are size- and
platform-independent dense SCoPs, and their affine-DFG classification is very
likely unchanged under a current toolchain — so ~86%-extractable-by-count on
PolyBench kernel code is probably roughly right. But the table's secondary
rows (WHILE, and implicitly the "0% carried / 10% scf" split) are
toolchain artifacts, and the doc presents them as findings.

## Attack 3 — Independent post-2023 literature (MIXED; contests the fixed ceiling, no clean on-core counterexample)

Ten productive searches (DiAG, CG-OoO, CGRA/MLIR 2025, Dynamatic line,
Sonic/GPU dataflow, spatial compilers 2024–25, ST-Flow, Polymath, dataflow
processors 2024–25, REVAMP, Graphiti/Survival-of-the-Fastest). Findings:

- **Post-2023 claims >1.5× for dataflow/spatial execution of general code
  exist, with automated mapping:** Szafarczyk, Nabi & Vanderbauwhede 2023
  (Compiler-Discovered Dynamic Scheduling of Irregular Code in HLS;
  eprints.gla.ac.uk/303044) reports up to ~3–3.7× vs CPU/HLS baselines on
  *irregular, control-flow-heavy* code; companion TRETS 2023 paper and FPT
  2023 (arXiv 2311.08198) report up to 8.05× (histogram) from inter-block
  scheduling. Graphiti (dl.acm.org/doi/pdf/10.1145/3779212.3790166) reports
  2.1× over in-order HLS via verified OoO dataflow. Survival of the Fastest
  (FPGA '24, dl.acm.org/doi/10.1145/3626202.3637556) shows in-graph
  scheduling was still an open, improving problem in 2024 — directly
  contesting "ILP inside the graph is a fixed, known bound." ST-Flow (PACT
  2026, dl.acm.org/doi/10.1145/3838684.3846865) automates spatial-temporal
  dataflow mapping and reports 23.11× aggregate latency speedup on FPGA
  streaming accelerators. An MLIR CGRA control-flow framework (arXiv
  2508.02167, 2025) reports up to 2.1× over prior CGRA compilation on
  PolyBench/MiBench *including control flow*. LOOPer (arXiv 2403.11522)
  achieves 1.84× geomean over autoschedulers on PolyBench, compiler-only.
- **Caveats that cut back toward the campaign:** most of these are FPGA /
  accelerator (off-core) results; several baselines are other HLS tools or
  other CGRA compilers rather than a modern OoO CPU; and none is a clean
  on-core, general-code dataflow processor beating 1.5×. DiAG's 1.18×
  remains the best on-core general-code datapoint I could find — the
  campaign's on-core reading is *not* refuted by my searches.
- **But the qualitative claim is contested where it matters most:** the
  2023–2026 irregular-code dataflow line (Szafarczyk et al., Dynamatic
  successors, Graphiti) extracts parallelism *across* control-flow blocks
  and in pointer-following loops speculatively — exactly the class the
  census labels WHILE/CARRIED and declares un-extractable. The census's
  L0/L1 criteria measure affine-loop extractability; they do not model
  speculative/inter-block extraction, so "extraction coverage is not the
  constraint" is only true for the campaign's narrower definition of
  extraction.

## Attack 4 — The 0–18% number is a selection artifact (STRONG HIT)

- The three time-censused programs are the repo's own latency/pointer
  vehicles (pointer chase variants, hash probe, KV ladder), and e-e30b
  admits it: "Program selection is repo-local and pointer-heavy by
  construction." Selecting programs on the very property the conclusion
  attributes to them makes the 0–18% figure a property of the sample, not of
  "real single-core time."
- **The two halves of the argument never meet on one corpus.** The 85.6%
  count census is on PolyBench (dense) with no profile; the time census is
  on 3 pointer-heavy programs with no count-census equivalent reported for a
  dense corpus. The headline "time-weighting inverts the 86% headline"
  therefore compares a dense-corpus count against a pointer-corpus time —
  incompatible corpora. On PolyBench the inversion was *not* measured ("not
  measured (no runnable profile); E3.0 limitation", "queued" — and still
  queued in this document).
- The combined 17.98% is a raw sample-pool average over a hand-picked set
  with no sampling frame; per the campaign's own numbers, moving one program
  (k2, 16% of samples) between classes swings the headline by ~2×, and the
  L0/L1/RELAXED choice alone spans 0% → 18% → 33% for the same samples.
- The honest scope is: "on pointer-latency workloads of this repo's choosing,
  DFG-extractable time is ~0–18%." That is a real and useful finding — for
  hash-join/pointer-chase targets. It does not license "the constraint is
  that real single-core time is not in dense graphs" as a general statement.

## Reconciliation and what would restore the claim

The dataflow-closure result survives in weakened form:

- **Survives:** dense numeric kernels are ~all affine-DFG by structure
  (though the 86% denominator is polluted and re-derivable); pointer-heavy
  workloads are serial-dominated in time (selection-biased but real); the
  k2_batch L1 refinement is a genuine methodological improvement; DiAG's
  1.18× on-core datapoint is correctly cited.
- **Does not survive as stated:** the "~1.0–1.5× settled ceiling" (one
  citation miscategorized, E3.1 open, post-2023 literature shows active
  >1.5× results for general-code dataflow on accelerators and improving
  in-graph scheduling); the "WHILE = data-dep exit 8.8%" row (stale-MLIR
  misclassification, internally retracted but never corrected in the verdict
  doc); "time-weighting inverts the 86% headline" as a general claim
  (corpus mismatch + selection bias); the word "settled".

**Minimum repairs:** (1) rewrite the ceiling sentence as "two on-core
datapoints (DiAG 1.18×; CG-OoO performance-neutral) are consistent with
~1.0–1.5×, pending E3.1" and drop CG-OoO as a *bound*; (2) correct the WHILE
row to "old-dialect init/utility loops, not data-dependent exits" and either
re-raise PolyBench from source on a fixed cgeist or restrict all
PolyBench-derived percentages to `kernel_*` functions; (3) time-census one
dense corpus (PolyBench built locally) so count and time meet on the same
programs; (4) state the L1 result's scope as pointer-latency workloads, and
add the speculative/inter-block extraction literature (Szafarczyk et al.
2023, Graphiti 2025) to the related-work the closure must address.

## Sources

- DiAG: ASPLOS 2021 — https://dl.acm.org/doi/10.1145/3445814.3446703
- CG-OoO: ACM TACO 14(4), 2017 — https://dl.acm.org/doi/10.1145/3151034 ;
  https://arxiv.org/html/1606.01607
- Szafarczyk et al. 2023, dynamic scheduling of irregular code in HLS —
  https://eprints.gla.ac.uk/303044/2/303044.pdf ;
  TRETS 2023 https://doi.org/10.1145/3599973 ;
  FPT 2023 https://arxiv.org/pdf/2311.08198
- Survival of the Fastest, FPGA '24 — https://dl.acm.org/doi/10.1145/3626202.3637556
- Graphiti (verified OoO dataflow) — https://dl.acm.org/doi/pdf/10.1145/3779212.3790166
- MLIR CGRA control-flow framework, 2025 — https://arxiv.org/abs/2508.02167
- ST-Flow, PACT 2026 — https://dl.acm.org/doi/10.1145/3838684.3846865
- LOOPer, 2024 — https://arxiv.org/pdf/2403.11522
- REVAMP, ASPLOS 2022 — https://dl.acm.org/doi/10.1145/3503222.3507772
- Local artifacts inspected: `experiments/e30_census/{census.py,
  run_wd_census.py, polybench_census_raw.json, e30b_results.json,
  wd_census_raw.json}`,
  `p5build/Polygeist/tools/polymer/example/polybench/{EXTRALARGE,SMALL}`,
  per-function 2mm census (init_array: 7 scf.while from plain for-loops).
