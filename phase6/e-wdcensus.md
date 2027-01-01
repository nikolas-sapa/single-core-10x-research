# e-wdcensus — Work-Deletion Census (F9D-05 gate) [MEASURED — structure; time-weighted where the campaign has measurements]

**Phase 6, ranked open item 4. Date:** 2027-01-01. Runner: e-wdcensus.
**Tooling:** `experiments/e30_census/wd_census.py` (+ `wd_desugar.py`, driver `run_wd_census.py`), Polygeist `cgeist` (pinned submodule 26eb428) at `/Users/nikolassapalidis/psrc-build` → `/Users/nikolassapalidis/p5build/psrc-build/bin/cgeist`. Raw data: `experiments/e30_census/wd_census_raw.json` (per-program and per-function).

**Question (F9D-05):** what fraction of representative workload time is enumerate/probe/recompute-shaped — the class where work-deletion algorithms ("compute only the promising") apply? Gate: >20% ⇒ F9D-01/02 enter the composed portfolio; <5% ⇒ class is T1-only.

---

## 1. Method

Extended the E3.0 loop census (which classified 30 PolyBench kernels and found 85.6% of loops DFG-extractable). Three new detectors, all static, on Polygeist-raised MLIR:

- **Probe shapes**: `scf.while` loops (data-dependent exit = the probe/search shape), with a check that the exit is comparison-driven; plus decision density (`scf.if` inside loops) and the binary-search signature (arithmetic shift inside a loop).
- **Recompute candidates**: (a) mul/div ops re-executed inside loops whose operands are defined outside the innermost loop (loop-re-executed invariant work — measured at `-O2`, i.e. *after* the compiler already hoisted what it could, so a lower bound); (b) **triangular nests** — inner loop bound referencing an outer IV — the canonical prefix/window-recompute shape; (c) carried-outer + inner-sweep nests (incremental-maintenance *absent*).
- **Per-function split**, so kernel loops can be separated from init/timer utility loops (the E3.0 census counted globally).

Corpus: (1) PolyBench EXTRALARGE ×30 (shipped MLIR; totals reproduce E3.0 exactly: 155/0/10/16, 181 loops — the new tool splits `scf.for` 7 plain + 3 carried); (2) our kernels: `experiments/e30_lite/kernels.c` (4 regimes) + the campaign benchmark kernels `hashjoin_variants.c`, `chase_variants.c`, `e2f_layout.c`; (3) real-world open-source C.

**Workaround needed (toolchain finding):** cgeist 26eb428 segfaults (SIGSEGV in `MLIRScanner` loop-condition lowering) on any `while`/`for` whose condition contains a top-level `&&`, and crashes (SIGSEGV/SIGILL, zero clang errors) on several real-world programs. `wd_desugar.py` rewrites `while (A && B) …` → `while (A) { if (!(B)) break; … }` — semantics-preserving (differential-tested), loop structure preserved. Stubs for SDK headers were required for the real-world corpus.

## 2. Results

### Per-corpus loop classes (static counts)

| Corpus | programs | affine DFG | carried (affine+scf) | scf-for plain | while (probe) | probe share of loops |
|---|---|---|---|---|---|---|
| PolyBench EXTRALARGE | 30 | 155 | 3 | 7 | 16 | 8.8% of loops — **all in init/timer utility**, kernel loops 0% |
| Our kernels (e30_lite, 4 regimes) | 1 file, 4 kernels | 3 | 2 | 0 | 1 | 17% of loops, **time-dominant** (measured, see §3) |
| Campaign benchmark kernels | 3 files | 18 | 13 (+3 scf-carried) | 4 | 4 | 4/45 loops ≈ 9%; probes in hash-join and layout kernels |
| jsmn (real, JSON parser, MIT) | 1 | 0 | 4 | 0 | 4 | **100%** of loops are probe/scan-shaped (53 decision-ifs in loops) |
| sha256 (real, B-Con BSD) | 1 | 6 | 0 | 0 | 2 | whiles = padding utility only; hot 64-round transform is fixed-work DFG |
| md5 (real, BSD) | 1 | 5 | 0 | 0 | 0 | 0% — pure fixed-work |

Recompute shapes (static candidates at `-O2`, lower bound): polybench ≈ 0 (1 invariant mul-div in 2mm init); hashjoin 1 invariant mul + 2 carried-sweep nests; chase 3 sweep nests; e2f_layout 1 + 3; jsmn/sha256/md5 ≈ 0 (their inner work is data- or round-dependent, not invariant). Triangular nests: 0 everywhere in the corpus — no naive prefix-recompute shape occurs in these workloads.

### What each shape means for work deletion

- **Probe (`while`)**: the loop *is* the deleted-work decision procedure — the iterate until found/correct shape that lazy/bound-certified algorithms restructure. Present and hot in hash join, JSON parsing, string scanning.
- **Carried (reduction/chase)**: serial residue; not work-deletion (no work to delete), the E2/E2b latency-wall class.
- **Affine DFG**: fixed-work streaming; work-deletion does not apply (every output is already minimal work).
- **Recompute (triangular/sweep/invariant)**: the D6-algo3-5 lever (incremental maintenance replacing recompute). Rare *as a static loop shape* at `-O2` — compilers already hoist the easy cases; algorithmic recompute (recomputing a window/prefix per step) appears in the corpus only via carried-sweep nests (5 across the suite).

## 3. From structure to time (honest weighting)

Static loop counts are not time. Three anchors, in decreasing trustworthiness:

1. **Measured (our suite, M3, from phase-2/4 records):** the E2/E2b hash-join workload's timed region *is* the probe loop (2×10⁶ probes) — 100% of that workload's time is probe-shaped by construction. The chase kernels' timed regions are carried dependent-load loops (serial class, not work-deletion). So within the campaign's own representative pointer/data-structure suite, the probe+carried classes cover essentially all timed time, and the probe (deletion-eligible) class is the fraction that E2b measured as having the large batch ceiling.
2. **Structural with known hot path (real world):** jsmn's `jsmn_parse`/`parse_string`/`parse_primitive` are the only hot functions and all their loops are probe/scan-shaped → ~100% of its loop time is work-deletion-shaped *structurally* (unprofiled). sha256/md5 hot loops are fixed-work DFG → ~0%.
3. **Structural only (polybench)**: kernel loops are 0% probe; the 16 whiles are init/timer utility → work-deletion share of kernel time ≈ 0%.

## 4. F9D-05 gate verdict

**The class share is bimodal, and the bimodality is the result:**

- **Dense-numeric suites (polybench-like): ≈0% — decisively below the 5% line.** For batch numeric kernels the F9D class is **T1-only**: bound-certified lazy generation has no purchase on fixed-work affine loops. Booked: F9D-05's T2 transfer claim is **negative for the numeric lane** of the suite.
- **Data-structured / search workloads (hash join, JSON parse, string scan — the W2 lane): structurally ~100% of hot loops are probe-shaped, and where measured (E2b hash join) the probe loop is the whole timed region.** This is far above the 20% gate.

**Gate verdict: PASS, conditionally — for the data-structured lane only.** F9D-01/02 (iterative price-feedback and retroactive-tightening) belong in the composed portfolio as a *predicate-scoped* entry: portfolio rule = "apply work-deletion levers iff the segment's hot loops are probe-shaped (data-dependent exits), never to affine-DFG segments." This makes F9D the third workload-predicate entry alongside D10-05 and F9A-2, sharing this census as the one-instrument/three-columns artifact (exact-artifact = affine DFG; statistic/control = carried; enumerate-decide = probe + recompute shapes).

Recompute shares are too small to book D6-algo3-5 (incremental maintenance) as suite-wide on this corpus: 5 sweep-nest candidates across the suite, 0 triangular nests at `-O2`. That is a lower bound (post-hoisting residue; static not profiled), but it is far from the >20% regime; the D6-algo3 recompute lever stays T1/conditional-pattern, matching d6-algo3.md's own caveat.

## 5. Honest limits

1. **Static, not profile-weighted.** Loop/shapes counts, not measured time, except where the campaign's own measurements anchor the hot loop (E2b hash join, chase kernels). The polybench "0% of kernel time" claim is structural: kernel loops are all affine-DFG and every while sits in init/timer functions (per-function data in the raw JSON).
2. **Recompute candidates are a lower bound** (measured at `-O2` after compiler hoisting; algorithmic recompute shapes not expressible as loop-invariance are missed).
3. **Corpus coverage is partial.** cgeist crashes blocked: sqlite3 amalgamation 3.45.1 (SIGILL in lowering, zero clang errors, reproduces without the affine pass), sqlite shell.c, cJSON, inih, tinyexpr (SIGSEGV in `MLIRScanner`), base64/aes (invalid MLIR: `arith.addi`/`xori` type mismatch), and our c1_ladder/e_imv (crash on `arm_neon.h`). Three real-world programs (jsmn, sha256, md5) were raised and censused; the blocked large programs (sqlite) are precisely the probe-heavy database class, so the data-structure-lane verdict would likely strengthen, not weaken, with them — but that is expectation, not measurement. Recorded as toolchain debt (same MLIRASTConsumer/MLIRScanner class as E3.0 noted).
4. **Polybench MLIR is the shipped old-dialect set** (x86-linux provenance, kernel loops inlined into timer functions); structure is platform-independent and totals reproduce E3.0 exactly.
5. Probe-shape ≠ work-deletable per se: a probe loop is the *decision machinery* the F9D class restructures; whether deletion pays depends on the bound/tournament structure of the specific algorithm. This census measures the prevalence of the shape, not the speedup.

## 6. Raw data

`experiments/e30_census/wd_census_raw.json` (168 KB): meta + honest limits, per-corpus per-program totals, per-function loop classes/probe/recompute, real-world provenance and the blocked-attempts register. Tooling: `wd_census.py`, `wd_desugar.py`, `run_wd_census.py`, `raise_all.py` (in `/tmp/wdcensus`), reproducible from the pinned Polygeist build.

**Gate disposition: F9D-05 → PASS (conditional, data-structure lane only); numeric lane T1-only. One instrument, three columns, shared with D6-algo3-5 and D6-algo3-8 as agreed in d6-algo3.md §Novelty.**
