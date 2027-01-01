# P7-comp4 — Frontier: compilers — compiler↔microarchitecture feedback loops: uop-cache-aware scheduling, alignment engineering, switch lowering, hot/cold splitting (2024–26 measured single-core deltas)

**Worker:** P7-comp4 · **Date:** 2027-01-01 · **Phase:** 7 (compilers frontier, worker 4 of 6)
**Assigned question:** feedback loops between compiler and microarchitecture — scheduling for uop-cache hit rate; code-alignment engineering (loop-alignment pads, measured jitter); jump-table vs branch-tree lowering; hot/cold splitting quality in 2024–26 toolchains. Which alignment/scheduling knobs are worth automating, with honest single-core bands on real programs.

**Method:** 14 web searches (11 successful, 3 rate-limited with backoff; 1 explicit null result disclosed). Primary sources: LLVM issue #89937 + alignment PRs, GCC 2024–25 alignment patch threads (gcc-pipes), LLVM MFS RFC (llvm-dev), Propeller ASPLOS'23 PDF, GCC switch-lowering threads, CPython PR #128718 + independent audit blog, dotnet/runtime alignment PRs, LLVM JumpTableToSwitch pass. No numbers invented; nothing measured on our silicon — everything below is third-party measured or upstream-authored, graded accordingly.

## 0. Deconfliction header — already logged, NOT re-logged here

- **µop-cache hardware side is DB-covered** (D1F2-2 width law, D1F2-4 LSD, D1F3-3 LSD-vs-µop-cache verdict, UC-Check/FURBYS/Alternate-Path/Firestorm census at 82.6% µop-cache residency, µop-cache replacement papers). This report treats those as the *target* the compiler tries to hit and logs only the **compiler-side** lever.
- **PGO/BOLT end-to-end results are P7-comp2's** (CSS-PGO, BOLT-on-AArch64, eqsat). BOLT/Propeller appear here **only** through the alignment/splitting knob lens, not as end-to-end PGO results.
- **Register/prologue/spill scheduling is P7-comp3's**; D11B-11 already prices optimal list scheduling at ≤8%.
- **Scope:** grep-verified, no DB entry prices *compiler-side* alignment-pad engineering (GCC's 2024 tight-loop series, LLVM #89937), the *jump-table↔branch-tree* decision axis, *dispatch-lowering bugs on real interpreters*, or *splitting-quality regressions from linking*. That set is this report's exclusive content.

---

## 1. Entries

### P7C4-1 — Loop-alignment jitter is a *placement lottery*, not a schedulable quantity: measured 12–42% swings on a single loop from address alone

- **Mechanism:** a hot loop's fetch/decode cost depends on where its first byte lands relative to fixed microarchitectural boundaries (32 B fetch/DSB windows, 64 B lines). LLVM's default 16 B loop alignment lets a loop straddle a 32 B boundary; the same code measured at different addresses runs 12% apart on Skylake (2.51 s → 2.19 s) and 42% on Sandy Bridge (4.3 s → 2.5 s) — reported in LLVM issue #89937 ("x86 backend generates unoptimal loop alignment for Skylake and Sandy Bridge"), which remains **open**, i.e. upstream LLVM in 2024–26 still ships the lottery. The GCC 2024–25 "align tight loops to solve cross-cacheline issue" series attacked the same mechanism: new tight/hot-loop alignment on modern Intel cores measured **+0.85% geomean SPECint rate for +1.40% code size**, but **regressed up to ~30% on Cascade-Lake-class cores**, forcing a new `-malign-tight-loops` control knob and retunes per microarchitecture. The root cause is not "alignment good" — it is that *the optimal address is core-specific and layout-coupled* (a pad that fixes one loop can push the next one onto a bad boundary).
- **Novelty:** prior DB entries cover front-end mechanisms (D1F2-*) and one assembly-level fleet census (distant-branch I-misses), but no entry prices the alignment *pad* as a source of measured end-to-end jitter or records that both GCC and LLVM changed/dithered on this in 2024–25.
- **Evidence class:** [MEASURED] (third-party microbenchmarks + GCC upstream measurements on SPECint); the "lottery, not quantity" synthesis is [MODEL].
- **Single-core judgment:** perfect fit (per-core fetch).
- **Honest band:** on alignment-sensitive tight loops 1.1–1.5× (pathological placement vs fixed); **geomean over real programs ≈ 1.00–1.01×** (GCC's own 0.85% on SPECint with 1.4% code-size tax) — with a real tail risk of *negative* returns on cores the heuristic was not tuned for (the −30% CLX case). This is a **variance-removal** knob more than a mean-speed knob: its biggest honest value is deleting run-to-run "compiler luck" from benchmarking.
- **Cheapest falsification experiment:** take 3 hot loops (our BFS inner loop, a hash-probe loop, one PolyBench kernel), compile once, then bisect the `.text` start address by inserting 1-byte paddings so the loop head hits every residue mod 64 B; time each residue on our silicon. If the max/min ratio is <3% on all three, the jitter claim dies here; if ≥10% on any, the knob is worth automating per-target.

### P7C4-2 — µop-cache-aware *compiler* scheduling is a vacuum: the only shipped compiler-side knob is alignment, and the 2016 NOP-for-stability RFC was never landed

- **Mechanism:** all published mechanisms that raise µop-cache (DSB) hit rate — compaction against set-conflict (RAC/PWAC), logical partitioning (UC-Check), relocation (FURBYS, Alternate-Path prefetching, HPCA'25 replacement policies) — act **in silicon, after the compiler has fixed the byte stream**. On the compiler side, the only recorded attempts are (a) the 2016 llvm-dev RFC "Insertion of nops for performance stability" (pad to dodge DSB set conflicts), which was **never landed**, and (b) loop/function alignment (P7C4-1). No LLVM or GCC pass in 2024–26 models the DSB in its cost model: no scheduler scores candidate instruction orders by "does this keep the loop body within one 32 B DSB line-set window". Meanwhile µop-cache residency is the front end's dominant state (Firestorm census: 82.6% of instructions from the µop cache), so the *opportunity* is real but the compiler-side evidence of harvest is absent — and where it is measured (Alternate-Path, hardware), the win is ~1.9–2% avg IPC, i.e. already inside the D1F2 band for hardware-side fixes.
- **Novelty:** new entry class — "the feedback loop that wasn't built": DB covered what hardware does with the DSB; this prices the compiler's side of the loop and finds it empty (grep-verified: nothing between "uop cache" and scheduling in the DB).
- **Evidence class:** [ACADEMIC] for the hardware papers; the compiler-side vacuum is a verified absence ([MEASURED] absence of shipped passes in LLVM/GCC 2024–26 trees).
- **Single-core judgment:** perfect fit (per-core DSB).
- **Honest band:** ≈1.00× today; a DSB-aware list-scheduler *if built* plausibly recovers ≲2% on decode-bound slices (Alternate-Path's hardware-side band as the ceiling proxy) — and that overlaps the alignment knob (P7C4-1), so per composition law 1 the pool is a max, not a sum.
- **Cheapest falsification experiment:** hand-reorder one decode-bound loop (our chained-kernel inner loop) into all-DSB-resident order in assembly, A/B against the compiler's order, and count front-end stalls. If hand-alignment to 32 B (cheap) already recovers the whole hand-scheduling delta, the scheduler is not worth building; if hand-scheduling beats hand-alignment by >1% end-to-end, the vacuum is real and fillable.

### P7C4-3 — Switch lowering is now a *two-directional, profile-driven* decision — and both toolchains changed it in 2024–25, silently

- **Mechanism:** GCC lowers a switch three ways (bitset test, jump table, probability-balanced decision tree) under a fixed cost-benefit ratio (jump table taken when table-size/comparison-count < 8 at -O2, < 2 at -Os) refined by profile probabilities. LLVM's answer runs in the **opposite direction**: the `JumpTableToSwitch` pass converts jump tables *back* into compare-chain switches, and in 2025 gained sample-profile weights for local targets (PR #249567) plus a function-size threshold knob — i.e. LLVM now *de-lowers* jump tables when the indirect branch is unpredictable or the function is cold, using exactly the feedback (mispredict/weight data) the assigned question asks about. Measured in the wild (Hermes JS engine, issue #45): replacing a switch with a jump table made things *worse* — the modern ITTAGE-class indirect predictor makes dense, repetitive dispatch essentially free, so the jump-table default is right only for context-stable dispatch; context-divergent indirects are the loser case, and that is precisely what JumpTableToSwitch targets.
- **Novelty:** the DB's only jump-table mention is Google's fleet census (distant-branch I-misses). No entry records that lowering is profile-driven in both directions in 2024–25 toolchains.
- **Evidence class:** [MEASURED] for the Hermes A/B and GCC ratio documentation; [ACADEMIC] for JumpTableToSwitch's profile-weighting (upstream commit, eval numbers not independently replicated).
- **Single-core judgment:** perfect fit (indirect-branch prediction is core-local).
- **Honest band:** 1.00× in the default-correct case (dense + repetitive); up to ~1.05–1.15× on dispatch-heavy functions where the indirect is context-divergent and de-lowering recovers prediction — never more, because the whole axis is a handful of instructions per dispatch.
- **Cheapest falsification experiment:** on our KV/interpreter-shaped kernels, compile the hottest dispatch site three ways (jump table, computed-goto/switch chain, `llvm-jump-table-to-switch` enabled) and compare wall-clock + `perf` BR_MISP_RETIRED.ALL_BRANCHES. If mispredicts do not move, the profile-driven direction knob is dead weight.

### P7C4-4 — Dispatch-lowering *bugs* on real interpreters: GCC 14 silently merged computed-goto back into a switch; the CPython tail-call interpreter is the measured cure (1–15% on a real program, toolchain-dependent)

- **Mechanism:** computed-goto interpreter dispatch survives only if the compiler *refrains* from merging the dispatch sites. GCC 14 merged them back into one indirect jump — a performance bug class, not a knob (the "HFT" writeup; the cure in CPython is per-opcode `musttail` + `preserve_none` tail-call dispatch, PR #128718). Independently audited (Nelson Elhage, "Performance of the Python 3.14 tail-call interpreter"): **1–5% speedup on most pyperformance benchmarks, ~9% on CPython's own benchmark suite with Clang 19 + ThinLTO, up to ~15%** in the best configuration — and the gain is *smaller than the 20–100% historical claims precisely because modern indirect predictors already handle switch dispatch well*, which is the cleanest real-program measurement available of how much dispatch-lowering structure still matters on 2024–26 cores. The tail-call form additionally keeps each opcode's code in its own block, which helps the I-cache/DSB in ways the merged switch cannot.
- **Novelty:** new — no DB entry covers interpreter dispatch lowering on modern toolchains; it is also the report's only *whole-program, real-user-base* measurement of the lowering axis.
- **Evidence class:** [MEASURED] (CPython PR benchmark data + independent third-party audit).
- **Single-core judgment:** perfect fit.
- **Honest band:** 1.01–1.09× typical, ~1.15× best-case (Clang 19 + ThinLTO), 1.00× or regressions on toolchains without musttail — the *sign flips with the toolchain*, which is the key automation lesson.
- **Cheapest falsification experiment:** already effectively run by CPython/Elhage; the residual question for us is only whether our workloads are dispatch-shaped (they are not — T1/T2 kernels have one dispatch each). Skip.

### P7C4-5 — Hot/cold splitting quality is a *linking* property, not a codegen property: measured MFS wins (0–2% end-to-end) can be silently inverted by bad cold-block placement

- **Mechanism:** LLVM's Machine Function Splitter (MFS, profile-driven, `-fsplit-machine-functions`) measured **>2% on clang bootstrap, ~1% on Google workloads, 1.6% mean on SPEC IntRate 2017, with iTLB misses −16–35% and sTLB −62–67%** at RFC time — the canonical "splitting works" number. But the same axis has a measured failure mode: with x86-64 ELF PGO+LTO, splitting that is not carried into section/link ordering left cold blocks inline and **increased iTLB-load-misses by 16.5–54.7%** in a reported case (PR report; single-source). GCC's parallel history explains why quality is fragile: `-freorder-blocks-and-partition` has been repeatedly bitten by alignment/SEH/asm-goto issues and was **disabled by default without `-fprofile-use`** back in 2015 to avoid empty-section overhead. Propeller's ASPLOS'23 result shows where the quality actually comes from: relinking with per-block layout gets **1–7% on warehouse-scale apps and up to 3% over BOLT**, attributed to layout (hot/cold separation + ordering), with iTLB misses reduced up to 85% — i.e. the splitting *knob that pays is the one at link time with profile data*, and in-compiler splitting without relinking quality control is where regressions live.
- **Novelty:** P7-comp2 covered BOLT/Propeller end-to-end; this entry adds the *quality/failure* axis — the measured inversion via linking and the GCC disablement history — which no DB entry carries.
- **Evidence class:** [MEASURED] for MFS RFC and Propeller figures (author-measured, primary); [ACADEMIC, single-source] for the iTLB-inversion case.
- **Single-core judgment:** perfect fit (I-TLB and I-cache are per-core).
- **Honest band:** 1.00–1.07× from profile-driven splitting+relinking on footprint-heavy binaries; 1.00× on hot-loop kernels already inside one or two pages; the negative tail (1.0−δ) is real and is a *toolchain* defect, not a workload property.
- **Cheapest falsification experiment:** build our BFS + KV binaries with and without `-fsplit-machine-functions` (PGO on), then `perf stat -e iTLB-load-misses,L1-icache-load-misses`. If iTLB misses do not fall ≥10%, splitting quality on our toolchain is not delivering and the knob is not worth automating here.

### P7C4-6 — Synthesis [MODEL]: which feedback-loop knobs are worth automating, ranked by measured-delta-per-risk

| Knob | Measured delta (best source) | Code-size/risk cost | Verdict |
|---|---|---|---|
| PGO block layout + splitting **at relink time** (Propeller-class) | 1–7% fleet, iTLB −85% | low (profile data required) | **Automate first** — largest honest, already-shipped win; the automation exists, adopt/measure |
| Per-target loop-head alignment with size guard (GCC tight-loop series, LLVM #89937) | +0.85% SPECint geomean; deletes 12–42% pathological jitter | +1.4% code size; −30% tail risk on untuned cores | **Automate second**, keyed on measured per-core data, never as a blind global pad |
| Profile-driven switch-lowering *direction* (JumpTableToSwitch + weights) | 1.05–1.15× on divergent dispatch only | none | Automate where dispatch-heavy code exists; else default-correct |
| DSB/uop-cache-aware list scheduling | no compiler-side evidence; hardware ceiling ≈2% | high (new scheduler cost model) | **Not worth automating yet** — hand-alignment falsifier first (P7C4-2) |
| NOP padding for stability (2016 RFC) | never landed; subsumed by alignment knobs | code size | Drop |

Composition-law note: alignment and DSB-awareness pools overlap (both buy the same front-end windows) — combine by max, not sum. Splitting and lowering pools are independent axes and compose, but both are ≤ single-digit percent, so the whole compiler↔microarchitecture feedback lane is a **few-percent lane**, consistent with D11B-11 (optimal scheduling ≤8%) and P7-comp2's stacked ceiling.

**Dropped during verification (per rules):** PostgreSQL-specific `-falign-functions=32` measurements — searched explicitly, no public experiment exists; dropped rather than approximated. Exact commit hashes and default threshold values for LLVM's jump-table logic were not verifiable to primary diffs this session and are not asserted. The iTLB-inversion figure (16.5–54.7%) rests on one PR excerpt and is graded [ACADEMIC, single-source] rather than measured-by-us.

---

## 2. TOP-3 findings for the 10×-single-core question

1. **The compiler↔µarch feedback lane is a few-percent lane, and the biggest piece of it is already automated — the win is adoption, not invention.** Profile-driven layout+splitting at relink time (Propeller-class) is the only knob with fleet-scale measured gains (1–7%, iTLB −85%); everything else in the loop (alignment pads, lowering direction, DSB scheduling) measures ≤2% geomean. For a 10× portfolio this lane is 1.02–1.07× at best and must be accounted as such (law-1: take the max with P7-comp2's PGO/BOLT figure, never the sum).
2. **Alignment is a placement lottery, and that makes it a benchmarking-integrity problem before a speed problem.** The same loop binary runs 12–42% apart on real 2024-era silicon depending on address; both GCC (2024–25 series, −30% tail risk) and LLVM (issue #89937, still open) demonstrate the knob is core-specific and double-edged. Automating *jitter removal* (32 B loop-head alignment with per-target measurement) is worth more to our campaign than automating speed — our own measured results would be reproducible instead of lucky.
3. **Dispatch lowering is a bug-class with a measured real-world cure, not a research frontier.** GCC 14's silent computed-goto merge and CPython's musttail interpreter (1–5%, up to ~15% on a real program, toolchain-dependent sign) show modern indirect predictors have shrunk the jump-table-vs-branch-tree question to single digits — profile-driven de-lowering (JumpTableToSwitch, 2025) is the only remaining automated lever and only pays on context-divergent dispatch.

## Sources

- LLVM issue #89937 (unoptimal loop alignment, Skylake/Sandy Bridge; bazhenov.me "Performance Roulette" measurements): github.com/llvm/llvm-project/issues/89937
- GCC "Align tight loops to solve cross cacheline issue" (May 2024) + `-malign-tight-loops` follow-ups: gcc.gnu.org/pipermail/gcc-patches/2024-May/652976.html and thread
- LLVM MFS RFC (Machine Function Splitter): discourse.llvm.org/t/rfc-machine-function-splitter/56093
- Propeller: Shen et al., ASPLOS'23 (snehasesh.net/assets/pdf/shen-asplos23.pdf)
- GCC switch lowering (three lowerings, ratios, profile balancing): gcc docs + xoranth.net/gcc-switch/; patchwork.sourceware.org (profile-handling patch)
- LLVM JumpTableToSwitch with sample-profile weights (PR #249567) + jump-table section-prefix PR #122215: github.com/llvm/llvm-project
- CPython tail-calling interpreter: PR #128718, issue #128563, faster-cpython/ideas#642; audit: blog.nelhage.com/post/cpython-tail-call/; LWN 1033373
- dotnet/runtime loop-alignment knobs: PR #44370, issue #43227, PR #2249
- Hermes jump-table A/B: github.com/SeanPiedmonte/Hermes issue #45
- LLVM 2016 NOP-for-stability RFC (never landed): lists.llvm.org/pipermail/llvm-dev/2016-November/107223.html
- DSB hardware-side (DB-covered, used as ceiling): UC-Check MICRO'21; FURBYS; Alternate-Path ISCA'24; CLASP MICRO'20; HPCA'25 µop-cache replacement
