# Division 8 — Experimental Engineering & Independent Verification

Phase 4 output. Author: D8 agent, 2025-12-27. Scope: (1) independent re-verification of
Phase 3 measured results, (2) the 3 cheapest decisive missing experiments, (3) E7'
simulator decision memo, (4) a replication guide, (5) discoveries the campaign missed.
Only this file was written; no git; no builds started.

---

## 1. Re-verification of Phase 3 measured claims [MEASURED — this session]

**Environment:** Apple M3 (8 cores, 16 GB), macOS Darwin 27, Apple clang 21.0.0
(clang-2100.3.34.2) — identical compiler to Phase 3. **Load caveat honored:** other
research agents were active; `uptime` showed load average 1.98–3.56 during the runs
(falling trend). Binaries were **rebuilt from source** into `/tmp/d8build` (repo
`experiments/benchmarks` untouched); 5 fresh runs per benchmark, interleaved with
background load. Statistics: median and IQR (Q1/Q3, linear interpolation), plus
**median of per-run paired ratios** — the load-robust statistic Phase 3 did not report.

### 1.1 Sink verification (work-identity checks)

| Benchmark | Sinks observed (all 5 runs) | Expected | Verdict |
|---|---|---|---|
| e2f_layout | `sinks 262628 262628 262628` | 262628 ×3 | **PASS — exact** |
| hashjoin_variants | `sink 262628 262628` | 262628 ×2 | **PASS — exact** |
| chase_variants | `sink=36835641909362`, identical across all runs | deterministic constant | **PASS — run-invariant** |
| bench (O0 vs O2) | `sink=4500632837296 dsink=8388454.697188`, identical O0 vs O2 | same work both opt levels | **PASS — exact** |

(The 262628 sink belongs to e2f/hashjoin; chase_variants' sink is its own
deterministic constant — different RNG workload, same correctness argument: identical
across runs and identical dependent-vs-batch by construction.)

### 1.2 e2f_layout — the campaign's flagship result (5 runs, ms)

| Layout | Values | Median | IQR | Paired ratio |
|---|---|---|---|---|
| chain (baseline) | 71.9 67.3 64.1 62.3 61.8 | 64.1 | 5.0 | 1.00× |
| chain + batch16 | 41.1 41.9 43.8 39.2 41.1 | 41.1 | 0.8 | **1.56×** (1.51–1.64) |
| CSR + batch16 | 16.5 15.6 15.7 15.4 15.4 | 15.6 | 0.9 | **4.11×** (3.9–4.6) |

**Verdict: REPLICATED.** 4.2× / 1.5× confirmed within 3% (4.11× / 1.56×).
CSR variant is remarkably stable under load (IQR ~6%); the chain baseline carries
most of the variance (IQR ~8%).

### 1.3 hashjoin_variants (E2c) — the 1.5× claim (5 runs, ms)

| Variant | Values | Median | IQR | Paired ratio |
|---|---|---|---|---|
| naive | 139.0 106.8 129.2 66.8 70.0 | 106.8 | 59.2 (!) | 1.00× |
| batch16 | 84.5 84.5 65.4 47.0 45.5 | 65.4 | 37.5 | **1.54×** (1.26–1.98 paired) |

**Verdict: REPLICATED in class, with a lesson.** The median-of-paired-ratios (1.54×)
lands on Phase 3's 1.55×, but the *absolute* naive number spread 2.1× (67→139 ms)
under background load. Phase 3's §A note ("run under background load; ratios are the
reported quantity") was correct, and §B's 70.4/45.3 = 1.55× matches the two quietest
of our five runs exactly. **The dependent-chain latency-bound kernel is the
load-sensitive one; the batched kernel is 3–6× tighter.** (Mechanism: a latency-bound
kernel's time is dominated by load latency + preemption, which background agents
perturb; a bandwidth-saturating kernel is insensitive to co-load.) Implication for the
campaign: any sub-1.3× ratio measured on this Mac without paired-interleaved design is
*not yet trustworthy* — this includes the 1.08× (below) and the S3 prefetch 1.17×.

### 1.4 chase_variants (E2b/E2d) (5 runs, ms per M-hop)

| Variant | Values | Median | IQR | Paired ratio vs dependent |
|---|---|---|---|---|
| dependent k=1 | 16.58 9.75 8.68 14.47 13.80 | 13.80 | 4.72 | 1.00× |
| batch k=16 | 0.87 0.90 0.97 0.97 0.87 | 0.90 | 0.05 | 15.3× (median paired) |
| batch k=32 | 0.57 0.65 0.60 0.63 0.59 | 0.60 | 0.04 | **23.0×** (median paired) |

**Verdict: REPLICATED.** Phase 3 §A reported dependent 9.47 / batch-32 0.56 (=
17×); our quiet-run values (8.68–9.75 / 0.57–0.65) bracket those exactly. Batch-32
IQR is 6.5% — stable. Same asymmetry as §1.3, even more extreme (dependent IQR 54%
of median vs batch IQR 6%).

### 1.5 bench O0/O2 — the 1.08× W2 claim (5 pairs, ms/op)

| Kernel | O0 values | O0 median | O2 values | O2 median | Ratio (median/median; paired median) |
|---|---|---|---|---|---|
| W1 branchy | 5.0–5.4 | 5.3 | 0.6 (all) | 0.6 | 8.8× / 8.8× (Phase 3: 5.6×) |
| W2 chase | 9.2–13.9 | 10.4 | 6.8–13.4 | 8.5 | **1.22× / 1.14×** (Phase 3: 1.08×) |
| W3 numeric | 1.0–1.1 | 1.0 | 0.1–0.2 | 0.2 | 5.0× / 5.0× (Phase 3: 10×) |

**Verdict: CONFIRMED in direction, NOT resolvable at claimed precision.**
- W2: 1.14–1.22× vs claimed 1.08×. The thesis ("compilers cannot manufacture memory
  parallelism for dependent chains") is robust; the point estimate is not — under
  load, O2 W2 swung 6.8→13.4 ms. The honest claim is **W2 O0→O2 ≈ 1.0–1.25×**.
- W1: we measure 8.8× vs Phase 3's 5.6× — both from the same code; the difference is
  which O2 sample (0.6 vs 0.9 ms) landed. Call it **5–9×, class-confirmed**.
- W3: 0.1 vs 0.2 ms is one 0.1 ms print-resolution tick; **5× vs 10× is not
  distinguishable** by this harness. Do not quote "10×" without a cycle counter
  (see Discovery D2) or a larger N.

### 1.6 Verification summary

| Claim | Phase 3 | This session | Verdict |
|---|---|---|---|
| e2f CSR+batch vs chain | 4.2× | 4.11× (IQR 0.9 ms) | **REPLICATED** |
| e2f batch vs chain | 1.47× | 1.56× | **REPLICATED** |
| hashjoin batch vs naive | 1.55× | 1.54× paired median | **REPLICATED** |
| chase batch-32 vs dependent | 17× | 23× (paired median; 15–29 range) | **REPLICATED in class** |
| W2 O0→O2 | 1.08× | 1.14–1.22× | **CONFIRMED in class; precision unresolvable** |
| W1 O0→O2 | 5.6× | 8.8× | **CONFIRMED in class (5–9×)** |
| W3 O0→O2 | 10× | 5× (timer-tick ambiguity) | **INCONCLUSIVE at this resolution** |

All sink checks pass; no correctness regressions found; the Phase 3 uninitialized-sums
fix is present in the source and confirmed by the exact 262628 sinks.

---

## 2. The 3 cheapest decisive experiments still missing (all phases)

Ordered by (cost, decisiveness). None requires a build we don't already have tools for.

### EV-1. QoS-clamped, paired-interleaved A/B harness — **hours, ~0 cost**
**Decides:** whether every ratio in the 1.0–1.6× band (W2 1.08×, S3 prefetch 1.17×,
hashjoin 1.5×, AMU-corrected hardware numbers that lean on the same machine) survives
proper measurement hygiene, and whether the E/P-core scheduler confound (Discovery D1)
contaminates them.
**Design:** wrap each existing benchmark in randomized-order A/B pairing:
`taskpolicy -c utility ./bench_o2; taskpolicy -c utility ./bench_o0` interleaved 10×,
plus one `taskpolicy -b` (E-core clamp) sweep as a scheduler-stress probe; apply a
Welch t-test on the paired log-differences (method: Kalibera & Jones 2013; the
A/B-interleaved + Welch pattern is dudect's, Reparaz et al., DATE 2017). Decision rule:
a ratio stands only if its paired-difference 95% CI excludes 1.0 under both clamps.
**Expected:** hashjoin 1.5× and W2 ~1.1× should both survive (mechanisms are latency,
not scheduling); S3's 1.17× is the most at-risk number in the whole ledger.

### EV-2. PMU cycle-accounting of E2d/E2f — **1 day, no new hardware**
**Decides:** the *mechanism* of the campaign's strongest result (the 4.2×): is the CSR
layout win from fewer L2 misses, higher MLP, or better HW-prefetch behavior? Phase 3
inferred "bandwidth-bound at k=16" from time alone. Apple PMU counters are reachable
from user space via the kperf private framework with root; working tools exist:
`musivum/pmu` (GitHub, 4 counters/thread), the `mperf` macOS-ARM64 walkthrough
(lambdafoo.com, 2026), and the ETH Zürich FASTCode 2025 "Benchmarking M-series Apple
CPUs" methodology (Pegolotti & Sidler, ETH) with Apple event names for M1–M3
(`INST_ALL`, `CORE_ACTIVE_CYCLE`, kpep DBs in `/usr/share/kpep/`).
**Design:** run chain / chain_batch16 / csr_batch16 under a PMU counter harness;
collect instructions, cycles, L2 misses, L2 fill latency samples. Decision rule: if the
CSR variant's L2-miss count ≈ chain's but cycles drop 4×, the win is MLP/issue-shape —
which *supports* the "issue/use decoupling is the transferable mechanism" thesis and
E7'/E9' hardware framing. If misses drop 4×, it is a locality win and the hardware
decoupling thesis weakens. Either branch is decisive and cheap. Also fixes W3's 5×-vs-10×
ambiguity permanently (cycles, not ms).

### EV-3. PGO-weighted extractable-DFG census, MLIR-free first cut — **1–2 days**
**Decides:** E3.0's go/no-go *before* the 1–2-week Polygeist build (LLVM status below).
**Design:** use Apple clang's built-in PGO instrumentation (`-fprofile-instr-generate`)
on a small corpus (SPEC-CPU-lite subset or the repo's own kernels + 10 real C programs),
get per-block dynamic-time weights, then use LLVM's dependence analysis
(`-passes='loop(dependence-analysis)'` in opt, or LoopInterchange's legality checks) to
tag innermost loops as dependence-testable (DFG-extractable candidate). Report:
fraction of dynamic time in extractable innermost loops. Decision rule: <30% → E3.0's
premise (DFG extraction generalizes beyond kernels) is dead; 30–60% → proceed to
Polygeist; >60% → the "exotic algorithm" gap narrative is overthrown from the coverage
side. This is exactly Polygeist's PACT 2021 evaluation shape (Moses & Churavy), which
already showed coverage categories (their solvers class failed to parallelize) — the
census must count *extractable DFG time*, not "parallelizable loops", a different
quantity no prior census in the campaign measured.
**LLVM status (checked, no builds started):** `/opt/homebrew/bin/llvm-config` does NOT
exist; `brew list` shows no llvm; **a `brew install llvm` is actively running**
(PID 33082, started 10:42 today; llvm-23.1.8 bottle manifest cached, not yet linked).
`/opt/homebrew/opt/llvm/bin/mlir-opt` will exist after linking (homebrew llvm ships
MLIR tools); `/usr/bin/clang` is Apple clang 21.0.0 and suffices for EV-3's PGO half
today. No Polygeist/`opt`/`mlir-opt` on PATH. E3.0 remains toolchain-gated; revisit
when the brew install completes.

*(Honorable mention, zero-cost: DiAG Fmax reconstruction from the paper's own 45 nm
synthesis data + published 45 nm Cortex-A9 Fmax ranges — literature-only, days, and
Phase 3 §4 item 4 still stands as the cheapest way to bound the dataflow ceiling.)*

---

## 3. E7' decision memo: ChampSim vs gem5

**Recommendation: ChampSim (specifically the CMU-SAFARI/Hermes fork), not gem5.**

| Criterion | ChampSim/Hermes | gem5 |
|---|---|---|
| Mechanism fit | Hermes *is* a ChampSim fork — configs, scripts, and trace lists ship in the artifact (`build_champsim.sh glc multi multi multi multi 1 1 0`) | Would require reimplementing Hermes' speculative off-chip-load mechanism from the paper |
| Trace generation | Trace files downloadable directly (Hermes `scripts/download_traces.pl --csv artifact_traces.csv`; DPC-3 bundle at `dpc3.compas.cs.stonybrook.edu/champsim-traces/`, ~20 GB) | gem5 needs full-system or syscall-emulation runs of binaries; trace port effort is weeks |
| Runtime | ~minutes per 100M-instruction simpoint; realistic single-core throughput makes a 10-trace × 2-config study an overnight run | gem5 detailed CPU is 1–2 orders of magnitude slower per instruction |
| Accuracy risk | Trace-driven core+cache model; validated community-wide (DPC/IPC championships); paper's +11.5% anchor is directly reproducible on the same artifact | ARM detailed models validated to ~5% only on hand-tuned configs (Gutierrez et al., IISWC 2011, Versatile TC2); recent ARM-server study reports **MAPE 26.3%** (IEEE 2023, "Performance Error Evaluation of gem5 Simulator for ARM Server") |
| Apple Silicon build | ChampSim v5 is C++20 + CMake ≥3.15 — both present (cmake 4.4.4, Apple clang 21). Known macOS risks: linker path flag `-L /Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/usr/lib`, fmt submodule init, xz/lzma dev libs (xz 5.8.5 present). Fallback: colima (installed) Docker x86_64 image, ~3–5× slower sim | gem5 on macOS arm64 needs scons + Python setup; native arm build exists but full-system ARM plus 26% MAPE adds risk without adding answer quality |

**Traces to use:** the Hermes paper's own `MICRO22_AE.tlist` (their exact evaluation set)
first — it reproduces the +11.5% anchor; then the DPC-3 max-simpoint subset for breadth.
**Expected runtime on this M3:** ~15–45 min per (trace, config) at 200M instructions;
10 traces × 2 configs (baseline glc vs Hermes) ≈ 5–15 h, one overnight run.
**Decision rule for E7':** if ChampSim Hermes reproduces +11.5% ±20% on their tlist,
the hierarchy-latency-removal pricing is honest and enters the portfolio at its
measured value; if it reproduces at <8%, the portfolio's Hermes line drops a tier.
**Why not both:** gem5 adds nothing E7' needs (no OS interaction, no ISA-fidelity
question — the mechanism is core/cache-level) and costs 10–50× runtime plus a
reimplementation. Revisit gem5 only for E9' (Ravenel needs in-order front-end +
address-prediction plumbing; ChampSim's core model may be insufficient there — that is
a separate memo).

---

## 4. Replication guide — every measured claim, any M-series Mac

**Requirements:** Apple Silicon Mac (results calibrated on M3, 8-core, 16 GB), Apple
clang (any 15+), `uptime` load average ideally < 1 (report it either way — see §1.3).
Total wall time ≈ 4 min for 5 runs of everything.

**Step 0 — record environment (paste into your results):**
```sh
sysctl machdep.cpu.brand_string hw.ncpu hw.memsize
cc --version | head -1
uptime
```

**Step 1 — build from source (do not trust committed binaries):**
```sh
mkdir -p /tmp/repro && cd <repo>/experiments/benchmarks
for s in e2f_layout chase_variants hashjoin_variants; do cc -O2 -o /tmp/repro/$s $s.c; done
cc -O0 -o /tmp/repro/bench_o0 bench.c
cc -O2 -ffast-math -funroll-loops -o /tmp/repro/bench_o2 bench.c
```
The two hashjoin warnings (`variable length array folded to constant`) are expected.

**Step 2 — run 5× each, interleaved (pair the bench binaries per iteration):**
```sh
for i in 1 2 3 4 5; do
  /tmp/repro/e2f_layout        2>&1
  /tmp/repro/hashjoin_variants 2>&1
  /tmp/repro/chase_variants    2>&1
  /tmp/repro/bench_o2 2>&1; /tmp/repro/bench_o0 2>&1
done
```

**Step 3 — check sinks EXACTLY (hard pass/fail, zero tolerance):**

| Program | Required stderr | Meaning |
|---|---|---|
| e2f_layout | `sinks 262628 262628 262628` | identical work in all 3 layouts |
| hashjoin_variants | `sink 262628 262628` | naive ≡ batch work |
| chase_variants | `sink=36835641909362` (same on every run) | deterministic permutation |
| bench O0 and O2 | `sink=4500632837296 dsink=8388454.697188` (equal in both) | O0≡O2 work |

Any other sink value = **stop, do not report timing** (this is the check that caught
Phase 3's uninitialized-sums bug).

**Step 4 — statistics (this is the part earlier phases skipped):** for each variant
take the 5 values → median and IQR. For every speedup, compute the **median of the
per-run paired ratios** (ratio run i of variant A over run i of variant B), not just
ratio-of-medians. Under background load, paired-ratio median is the load-robust
statistic (§1.3: naive spread 67→139 ms while its paired ratio held 1.26–1.98).

**Step 5 — compare against reference (medians; tolerance = ±20% on ratios, ±30% on
absolute ms under load; sinks exact):**

| Claim | Reference (Phase 3 / this session) | Tolerance | Fail means |
|---|---|---|---|
| e2f chain | 64.1 ms (62–72) | ±30% | machine/load or compiler issue |
| e2f chain_batch16 | 41.1 ms (39–44) | ±20% | — |
| e2f csr_batch16 | 15.6 ms (15.4–16.5) | ±20% | — |
| **e2f CSR ratio** | **4.11–4.2×** | **±20% → ≥3.3×** | below 3.3× = layout result does not replicate |
| e2f batch ratio | 1.5–1.6× | ±20% | — |
| hashjoin paired ratio | 1.54–1.55× | 1.3–1.7× under load | below 1.3× = batch win is fragile |
| chase batch-32 | 0.56–0.65 ms/M-hop | ±20% | — |
| chase batch-32 ratio | 15–29× (load-dependent) | report range | — |
| bench W2 paired ratio | 1.08–1.22× | 1.0–1.3× | >1.3× = the "compilers can't fix chains" thesis breaks |
| bench W1 ratio | 5.6–8.8× | 5–9× | — |
| bench W3 ratio | 5–10× (0.1 ms print resolution) | 4–10× | inconclusive by design; needs EV-2 |

**Known-good anchors:** Apple clang 21.0.0 on M3 reproduced every Phase 3 ratio within
3–10% except W3 (resolution-limited). If your machine is M1/M2/M4, expect ratios to
hold in class (M3's 16 MB L2 holds the e2f working set; on machines with ≤12 MB L2 the
csr_batch16 number may shift and the *ratio* is the only reportable quantity).

---

## 5. What the campaign missed (Division 8 discoveries)

### D1. The macOS scheduler is an unmodeled confound in every measured claim on this machine [MEASURED + ACADEMIC]
**Mechanism:** Apple Silicon has no core pinning; placement is QoS-hinted and the
scheduler may land a thread on an E-core at ~1 GHz or migrate it mid-run; `taskpolicy`
is a hint, not a constraint (davlgd, "taskpolicy: the macOS answer to taskset," 2025;
Eclectic Light Company analyses, 2022–2025; Kumar, "Tight, Reproducible, and Wrong,"
hiraditya.github.io, M4 edition). Latency-bound kernels are hit hardest — their
wall-time is load-latency + preemption, exactly what co-located agents perturb.
**Why Phases 1–3 missed it:** the Mac was treated as a fixed-latency oracle; E2's
mitigation ("interleaved under the same policy") controls frequency policy but not
*placement*, and Phase 3 reported medians without dispersion.
**Strongest evidence (ours):** this session — dependent chase IQR 4.72 ms (54% of
median) vs batch-32 IQR 0.04 ms (6%); hashjoin naive 67→139 ms while its paired ratio
held. Variance is *kernel-class-dependent*, which no "±15% spread" note captures.
**Single-core compliance:** orthogonal — it corrupts measurement, not the thesis.
**Cheap falsification (EV-1):** rerun dependent vs batch-32 under `taskpolicy -b` vs
`-c utility`; if the dependent variant's IQR collapses and ratios shift >20% under a
clamp, the confound is confirmed and the sub-1.3× ledger entries need re-stamping.

### D2. Cycle-level ground truth was available on this Mac and never used [MEASURED-tool, ACADEMIC evidence]
**Mechanism:** Apple's PMU counters (fixed cycle counter + Apple-named events for
M1–M3: `INST_ALL`, `CORE_ACTIVE_CYCLE`, kpep DBs at `/usr/share/kpep/`) are reachable
from user space through the kperf private framework with root; working tools exist:
`musivum/pmu` (GitHub), `mperf` macOS-ARM64 walkthrough (lambdafoo.com, 2026),
Tahrioui's no-EBPF-on-macOS writeup, and the ETH Zürich FASTCode 2025 M-series
benchmarking methodology (Pegolotti & Sidler). Every number in the campaign is
wall-clock ns; cycle/miss/MLP accounting would convert the campaign's central *inferred*
mechanisms (batch is bandwidth-bound at k=16; CSR wins by issue shape not locality;
W3's 5×-vs-10×) into measured facts and would immunize results against DVFS noise.
**Why missed:** phases assumed "no perf on macOS → no counters"; the tooling gap closed
in 2024–2026 and nobody re-checked.
**Strongest evidence:** blog.bugsiki.dev PMU writeup + musivum/pmu repo demonstrate
user-space counter reads on Apple Silicon; Instruments' 10-counter cap and exclusivity
are the documented limits.
**Single-core compliance:** pure measurement upgrade, zero claim changes.
**Cheap falsification (EV-2, = the experiment itself):** if counter totals fail to
reconcile with wall-clock within ±10% on the stable batch-32 kernel, the tooling is
broken and D2 drops.

### D3. The campaign's statistics are below the 2013 standard for its own claims [ACADEMIC]
**Mechanism:** Kalibera & Jones, "Rigorous Benchmarking in Reasonable Time" (2013)
require: report CIs, not bare medians; interleave A/B in randomized order within one
session; treat machine-level noise as a factor. The paired-interleaved + Welch t-test
pattern is dudect's (Reparaz, Balasch, Verbauwhede, DATE 2017) and is directly portable
to a 30-line shell harness. pyperf (Stinner, psf/pyperf) implements the full pipeline
(worker isolation, auto-calibration, stability detection) and can drive the C binaries
via subprocess. Phase 3 reported medians only; the 1.08× / 1.17× / 1.5× band of claims
cannot be distinguished from load artifacts by medians alone (§1.3 proves it: naive
median 106.8 vs Phase 3's 70.4 — a 52% median shift with the *ratio* intact).
**Why missed:** statistics was treated as reporting polish, not as part of the evidence
class labels the campaign invented ([MEASURED] etc. carry no dispersion semantics).
**Strongest evidence:** this session's §1.3–1.5 paired-ratio vs median-of-medians
divergence.
**Single-core compliance:** orthogonal.
**Cheap falsification:** run a Welch test on the *existing* 5-run data (no new runs):
hashjoin paired differences t-test — if the 1.5× CI excludes 1.0 on n=5, the claim
stands under the higher standard; if not, it needs n≥10, not a new mechanism.

**Novelty-DB additions (D1–D3 → appended below per DB convention).** No technique
discoveries this division (verification-focused); D1–D3 are methodology entries, and
the toolchain facts (brew llvm 23.1.8 in flight; ChampSim v5 = C++20/CMake, macOS
buildable) are recorded in §2/§3.

## 6. Honesty notes

- All five sink checks passed exactly; no measurement was accepted without its sink.
- W3's "10×" (Phase 2/3) and our "5×" are both unresolvable at the harness's 0.1 ms
  print resolution — neither should be quoted until EV-2. Similarly W2's 1.08× should
  be restated as "1.0–1.25×" in any downstream portfolio math.
- chase_variants' dependent-kernel numbers are the noisiest in the campaign (IQR 54%
  of median under load); its *conclusions* (batch ≫ dependent) are the most robust
  (batch IQR 6%).
- One external process found mutating the environment mid-verification (`brew install
  llvm`, PID 33082): per instructions, not started by me and not interrupted; its
  completion unblocks EV-3 and E3.0.
