# P7-os3 — Frontier: OS & legacy software — binary-only optimization without source: DBT-optimizer lineage (Dynamo → ADORE → modern rewiring), the 2024–26 static-rewriter class, library-boundary interposition, and the honest ceiling for T3-class binaries

**Worker:** P7-os3 (Phase 7 wave 2, frontier: OS & legacy software, worker 3/6).
**Date:** 2027-01-01. **Mode:** web research — 11 web searches + 6 primary-source
fetches (Dynamo PLDI'00 PDF full text, ADORE-IV JILP 2004 PDF full text,
e9patch README + e9tool user guide from source, GitHub repo-search API ×2,
FX!32 USENIX-adjacent sources via search synthesis). Single-core purity: every
entry is a single-thread/single-core effect; the one source whose headline is
cross-ISA DBT (LCTES'24) is used for its library-boundary mechanism, and the
28× figure is quarantined as an interpreter-baseline artifact.

---

## Deconfliction header

**Inputs read first:** `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (grep-swept
for DBT / binary translation / rewriting / interposition / preload / Dynamo /
FX!32), `phase7/RECONCILIATION.md`, `phase7/reports/P7-os1.md`, `P7-os2.md`.

**Already catalogued — NOT re-logged here (cross-referenced only):**

| Existing entry | Coverage |
|---|---|
| D5W5-1 + P7OS1-1…5 | Post-link *layout* optimization (BOLT/Propeller/orderfile), the stacked production totals on clang/Chromium/Postgres/CPython/kernel, the 52.1% flag resolution, the `--emit-relocs` relocation tax. **This worker does NOT touch the layout lane; its 1.05–1.25× band is treated as an already-banked layer.** |
| I4 + HIST2-1/2 (P7-hist2) | The DBT cost envelope, amended from "10–30%" to the two-pole "~0% (hardware decode) … 10–30% (software DBT steady-state)"; Crusoe shadow-commit as the T3 speculation affordance. Not re-measured here. |
| D1F-3, D1F4-5, D1F4-6 | The DBT front-end checklist (hints, warm-up BTB coldness, BOSS channel, loop-exit triggers): DBT-*emitted* levers, prices already booked (+5–7% T3 segment). Cross-referenced, not re-researched. |
| D7b-7 | DBT emulation of cache-conscious pointer layout (van Emde Boas re-layout) — the only CO-structure residue. |
| D11-4 | Presage (agent-guided prefetch search, BOLT-rewritten binaries, no source) — already in the DB; the prefetch-insertion-via-rewriting lane is owned there. |
| D8-OS-3 | MADV_COLLAPSE / hugepage LD_PRELOAD shim — the one interposition lever already booked ("the only promotion lever reachable from unmodified legacy binaries"). Extended only by P7OS3-5's *library* boundary, not the THP lane. |
| D8-OS4-1 | Exgen-Malloc allocator table (1.15× dlmalloc / 1.09× glibc / 1.04×–1.08× j/tcm/mimalloc) — quoted as the honest allocator-swap band inside P7OS3-5, not re-logged. |
| phase5 NOVELTY_DB §2.4 | vDSO as a pattern. os2 owns vDSO coverage breadth. |

**Assignment-literal check:** the brief names "GitHub Narwhal-class" static
rewiting tools. **No such tool exists** — verified two ways: GitHub repo-search
API for `narwhal binary rewriting` and `narwhal binary translation` returns
zero results, and a general web search for a "Narwhal binary rewriter" returns
none. The name is treated here as a placeholder for the GitHub static-rewriter
class (e9patch/E9Tool, Multiverse, RetroWrite, Renovate, Egalito, Dyninst);
P7OS3-4 measures what that class can and cannot do. This is disclosed rather
than silently reinterpreted.

**What this report adds (grep-verified absent from the DB):** (1) the *primary-
source exact* measured record of the DBT-optimizer lineage on compiler-optimized
binaries (Dynamo's ~9% average is the number the T3 band leans on and the DB
never captured it); (2) the library-boundary-offload result inside modern DBT
(LCTES 2024); (3) the binary-only SIMD-widening line (Inria DBT vectorization);
(4) the 2024–26 static-rewriter class verdict (instrumentation-grade, not
optimization-grade; absence result for "Narwhal"); (5) the library-swap
interposition ledger (BLAS, zlib-ng) — the only measured multi-× binary-only
channel; (6) the correctness-traded fsync-elimination boundary; (7) the honest
ceiling synthesis with an explicit amendment to the T3 band.

---

## Entries

### P7OS3-1 — The DBT-optimizer lineage's measured record on compiler-optimized binaries: ~9% average, ~2× tail ceiling, twenty-five years standing

- **Staged by:** P7-os3. **Label:** [MEASURED, in-paper, primary PDFs fetched]. **Tier:** T3 calibration anchor.
- **Mechanism:** DBT-as-optimizer takes an already-compiled binary, finds hot traces at runtime, and applies the passes a static compiler could not (runtime-observed control flow, runtime cache behavior, trace-formation layout). Two peak primary sources fix the class's measured envelope.
  - **Dynamo** (Bala, Duesterwald, Banerjia, PLDI 2000; HP Labs; PA-8000; PDF fetched): steady-state DBT overhead **<1.5%** of execution time; on **+O2**-optimized SPECint95 binaries the **average overall speedup is ~9%** (per-program: >22% on li and m88ksim, ~18% perl, ~14% compress — the winners are the stable-working-set programs); on **−O** binaries Dynamo lifts average performance to a level **comparable to −O4-compiled binaries** — the honest proof that the optimizer recovers *optimization-level* slack, not slack a good compiler left; one-third of the gains come from trace selection/fragment-cache code layout (the same mechanism BOLT later moved offline), and ~3% from fragment optimization proper. A bail-out monitor reverts to the original binary when translation cost exceeds gain (go: bails out at ~45 s).
  - **ADORE-IV** (Lu, Chen, Yew, Hsu; JILP vol. 6, 2004; Itanium 2; PDF fetched): phase-based (HPM-sampled at ~400k cycles/sample) runtime data-cache prefetching over production-compiled (ORC −O2/−O3) SPEC2000 binaries: **~half the suite sees 3–57% speedup; the other half −2% to +1%**; code straightening alone ~1% avg. The winning transform is *prefetch insertion into a dependent-load regime* — i.e., the same lever the campaign books as batch/prefetch latency hiding, delivered without source.
- **Evidence:** both papers' own performance sections, quoted above from fetched full texts.
- **Novelty:** the DB carries the DBT *cost* envelope (I4, HIST2) but never the DBT-optimizer lineage's *gain* measurements. Dynamo's ~9%-average / −O→−O4 pairing is the class's honest central datum and bounds every "DBT-as-optimizer" claim in the T3 pipeline.
- **Single-core:** fully compliant (PA-8000 and Itanium 2 single-processor runs; all effects are trace layout, straightening, and prefetch insertion on one core).
- **Honest band:** binary-only DBT optimization of a *modern-compiler-optimized* binary: **geomean ≈ 1.05–1.15×, per-program tail ≈ 1.5–2×** (the 22%+ outliers are stable-working-set SPEC programs, exactly the class our T1 kernel mimics); on a *poorly compiled* (−O-class) legacy binary: **≈ 1.2–1.4× average** (the −O→−O4 recovery). The FX!32 ancestor (USENIX 1997; profile-directed translation: after translation a 500 MHz Alpha ran Win32 apps ≈ as fast as a 200 MHz Pentium Pro — far short of the design goal of 70% of Alpha-native) already showed the same shape: translation overhead dominates; the optimizer recovers toward, not beyond, what a native compiler on the host would do.
- **Cheapest falsifier:** none needed for the two anchors (direct quotes); for transfer, run DynamoRIO's optimizer mode on one of our campaign binaries (1 day) — kill the "DBT layer adds anything over BOLT-class offline layout" hypothesis if the delta over P7OS1's 1.05–1.25× is <5%.

### P7OS3-2 — Inside modern DBT, the multi-× comes from the library boundary, not from code rewriting: mixed-mode DBT (LCTES 2024)

- **Staged by:** P7-os3. **Label:** [MEASURED, academic, 2024]. **Tier:** T3 mechanism pointer.
- **Mechanism:** "Accelerating Shared Library Execution in a DBT" (Univ. of St Andrews; LCTES 2024; implemented in QEMU): instead of translating the guest's library code, redirect calls at the library boundary and execute the **host-native** shared library. Measured average speedups **2.7–6.3×** for standard-C-math / SQLite / OpenSSL workloads over plain QEMU DBT; up to **28×** for x86 legacy apps on an Arm host where the hot spot sat entirely inside translated library code. The 28× is a *full-translation-baseline* number (it deletes the interpreter's cost, it does not beat a native build) and is quarantined accordingly.
- **Evidence:** LCTES 2024 proceedings + St Andrews research portal (paper page fetched).
- **Novelty:** the DB has no entry for library-boundary offload inside DBT; it is the DBT twin of P7OS3-5's interposition — both say the same thing from two directions: **where a binary's hot spot is inside a standard library, the measured multi-× lives at the library boundary, not in instruction-level optimization.**
- **Single-core:** yes (usermode QEMU, single vCPU execution).
- **Honest band:** 2.7–6.3× average **vs a DBT baseline** (i.e., a tax-paying interpreter), not vs native; useful to the T3 question only as evidence of *where* binary-only multipliers live. [MEASURED]
- **Cheapest falsifier:** already structural — the same trick implemented without any DBT is exactly LD_PRELOAD library swapping (P7OS3-5); the interposition numbers bound it from the native side.

### P7OS3-3 — Binary-only SIMD widening via DBT: the largest measured DBT-optimizer class (avg 2.48× on AVX-512 widening, 6.81× max) — real, but confined to polyhedral-extractable hot loops and never shipped

- **Staged by:** P7-os3. **Label:** [ACADEMIC, measured in-paper; lineage 2011–2018, disclosed stale]. **Tier:** T3 upper-tail evidence.
- **Mechanism:** the Inria runtime-vectorization line ("Runtime Vectorization Transformations of Binary Code"; "Automatic Vectorization by Runtime Binary Translation"; the PhD thesis "Runtime Optimization of Binary Through Vectorization Transformations", HAL): a DBT lifts hot loops to a polyhedral IR, applies vectorization/loop transformations, and regenerates code. Measured: speedups "close to the SIMD width" on vectorizable loops — **average 1.51× for NEON→AVX2 widening, 2.48× average for AVX-512 widening, up to 6.81× on real applications**, in line with what a native AVX compiler achieves.
- **Evidence:** HAL/JIPP/Springer paper pages (search-verified figures; the 2.48×/6.81× numbers come from the line's later papers — flagged single-source-lane, not independently reproduced since).
- **Novelty:** the DB's SIMD entries all assume source (data-views, Polygeist, hand-SIMD). This is the only measured *binary-only* SIMD channel, and it directly supports the T3 pipeline's premise that a DBT layer can widen scalar legacy code — at measured averages well below the campaign's T2 representation+SIMD numbers, and only on loops the polyhedral analysis can extract (the binary analogue of the E3.0 census constraint: extraction, not mapping, is the bottleneck).
- **Single-core:** fully compliant (SIMD lanes on one core).
- **Honest band:** on polyhedral-extractable hot loops **1.5–2.5× average, ~7× max**; end-to-end on a general legacy binary this collapses to the fraction of time in such loops × DBT tax — i.e., **~1.1–1.5× end-to-end typical** (no 2024–26 successor tool or shipping system was found; the line stopped ~2018 — disclosed staleness, [ACADEMIC] not [MEASURED-recent]).
- **Cheapest falsifier:** run our T1/T2 kernels' compiled-only (no `-march=native`) binaries through a lifting pipeline (e.g., McSema→LLVM→AVX recompile) and check whether AVX auto-vectorization recovers >30% of the from-source win; if not, the binary-only widening channel is dead for T3 (1–2 days).

### P7OS3-4 — The 2024–26 static-rewriter class is instrumentation-grade, not optimization-grade: no shipped tool measures an end-to-end single-core speedup on arbitrary legacy binaries

- **Staged by:** P7-os3. **Label:** [MEASURED/vendor + verified-absence]. **Tier:** T3 tooling-availability verdict.
- **Mechanism:** the GitHub rewriter class ("Narwhal-class", see assignment-literal check above): E9Patch/E9Tool (scalable trampoline rewriter, browsers >100 MB; its `-O1/-O2/-O3` options optimize the *rewriting process* — coverage, patching speed — not runtime; its docs promise the rewritten binary is a "drop-in replacement … low overheads", and its flagship projects — RedFat, E9AFL, E9Syscall, Hopper — are hardening/instrumentation); Multiverse (superset disassembly, no heuristics, NDSS'18; rewrites everything at the cost of **+11.64% average runtime overhead** with a shadow-stack PoC); RetroWrite (S&P'20, source-pass retrofit for sanitization, requires compiler-identifiable code features); Renovate/GTIRB, Dyninst, Egalito (ASPLOS'20 — layout-agnostic recompilation without relocation info, correctness-first, own overhead). Meanwhile the *optimization* rewriters — BOLT/Propeller — require `--emit-relocs` (relinkable binaries), which true legacy binaries do not have; without relocations the published path is "rewriting without relocation information" (UMD) or Egalito-class recompilation, and none of these carry a measured optimization gain.
- **Evidence:** e9patch README + e9tool user guide (fetched from source); Multiverse NDSS'18 paper figures; BOLT README; Egalito ASPLOS'20; Awesome-Binary-Rewriting index; GitHub API absence check.
- **Novelty:** the DB logs BOLT/Propeller (D5W5-1, P7OS1) but never records the *class boundary*: in 2024–26 the tooling that can rewrite arbitrary stripped legacy binaries reliably cannot speed them up, and the tooling that speeds binaries up requires rebuild-time cooperation (`--emit-relocs`) — i.e., the relocation-model tax is not a detail, it is the dividing line of the whole lane.
- **Single-core:** n/a (tooling-availability entry).
- **Honest band:** binary-only static rewriting of a true legacy binary in 2024–26 tooling: **~0.9–1.0×** (neutral or slightly negative) unless the pass is layout-only *with* relocation information (then see P7OS1's 1.05–1.25×, which requires relinkable binaries and is therefore **not binary-only in the strict sense**).
- **Cheapest falsifier:** none — the absence result is the finding; re-run the GitHub/API sweep at next DB edit to confirm no new optimizer-grade rewriter shipped.

### P7OS3-5 — Library-boundary interposition is the only measured multi-× binary-only channel — and it is real: BLAS swap ≈5–10× single-core on dense linear algebra; zlib-ng ≈22% end-to-end on git; allocator swap ≈1.04–1.15× (the honest ledger)

- **Staged by:** P7-os3. **Label:** [MEASURED, multi-source; per-item honest bands]. **Tier:** T3.
- **Mechanism:** a legacy binary does not embed its library code (dynamically linked case): the hot spot's implementation can be upgraded by ABI-compatible library substitution — Debian `update-alternatives`/`LD_PRELOAD` — with zero rewriting, zero source, zero correctness surface beyond the replacement's ABI fidelity. Measured items, each with its honest scope:
  - **BLAS swap (the ceiling case):** reference Netlib BLAS single-core DGEMM ≈ 7–19.5 GFLOP/s vs OpenBLAS ≈ 67–133.5 GFLOP/s on the same hardware (two independent 2023–24 benchmark sets: Ryzen 9 5900X ~7 vs ~67 GFLOP/s; 256³ problem 19.5 vs 133.5, MKL 149.6) — **≈ 5–10× on dgemm-bound segments**, drop-in via `libblas.so.3` substitution. Every old Fortran/C scientific binary linked against reference BLAS carries this slack, and it is invisible to any instruction-level optimizer because it is an algorithm-implementation gap (blocked kernels + SIMD + cache blocking), not a code-generation gap.
  - **zlib-ng:** drop-in zlib ABI replacement; **git archive 22% less end-to-end time** (Threadripper 1950X, zlib-ng 2.2.5), with the compression sub-operations themselves **2.0× (inflate) / 2.4× (deflate)**; adopted as default in Python 3.14. End-to-end gain scales with the workload's zlib share.
  - **Allocator swap:** cross-ref D8-OS4-1 — modern size-class allocators beat glibc by only ~4–15% honestly (mimalloc's own paper: 1.09× vs glibc on their system); single-thread band **1.04–1.15×**, and the search-surfaced "7–14% on Redis" claims sit inside it. The sensational "2.5×" figures are multicore and quarantined.
  - **Hugepage shim:** D8-OS-3 already books the MADV_COLLAPSE LD_PRELOAD route; unchanged here.
- **Evidence:** gemm-benchmark-2023 repo (dev0x13) and vlang-science issue (BLAS); GitLab "What's new in Git 2.49.0" + zlib-ng issue (zlib-ng); D8-OS4-1 + mimalloc MSR-TR (allocators).
- **Novelty:** the DB books allocator and THP interposition but has **no BLAS or compression library-swap entry** — the largest measured binary-only single-core multipliers in the entire DBT/rewriting/interposition space were never catalogued, because they are not "optimization" in the compiler sense.
- **Single-core:** fully compliant (all cited GFLOPS/timing figures are single-thread columns; multicore claims quarantined).
- **Honest band:** per-library-boundary lever: BLAS **5–10× on dgemm-bound time** (0× where the binary does its own math), zlib-ng **~1.2× end-to-end where zlib-bound, 2.0–2.4× on zlib's own share**, allocator **1.04–1.15×**. These compose only by Law-3/max() accounting — two library swaps attack disjoint time, so a genuinely multi-library legacy binary can stack them additively-over-disjoint-segments; a single-hotspot binary books exactly one.
- **Cheapest falsifier (1 day):** `LD_PRELOAD=libopenblas.so <legacy binary>` with `ltrace`/`perf` confirming dgemm interception and sink-identical numeric output; kill the 5–10× band if measured <2× on a real dgemm-bound legacy workload.

### P7OS3-6 — The correctness-traded boundary: fsync elimination (libeatmydata) delivers 8–16× on fsync-bound segments by deleting required work, not by optimizing it

- **Staged by:** P7-os3. **Label:** [MEASURED, third-party; scope-limited]. **Tier:** T3 boundary marker.
- **Mechanism:** interposing `fsync`/`fdatasync`/`msync` with no-ops (libeatmydata; packaged as `eatmydata`, shipped as a GitHub Action for CI): measured **8–16×** on write-heavy fsync-per-transaction workloads (1000 small-file fsync test; MySQL test-suite 182.97 s → 104.23 s; SQLite nosync-class >10×). This is the only binary-only trick that reliably exceeds 10× single-core — and it exceeds it by *removing the durability guarantee the binary's specification requires*, i.e., it is work-deletion of the illegal kind (Law-3 deletion of redundant work is legitimate; deletion of a contract obligation is a re-specification, not an optimization).
- **Evidence:** libeatmydata repo, lockyer-labs setup-eatmydata, wildwolf.name Docker-build measurements, SQLite's own nosync docs.
- **Novelty:** the DB's work-deletion entries (C2 perfect-hash, Law-3) are all *legitimate* deletion; this entry marks the boundary class so no future worker books fsync-elimination as a speedup.
- **Single-core:** yes.
- **Honest band:** **8–16× only on fsync-bound segments and only where durability is dispensable**; 1.0× elsewhere. Legitimate deployment: test/CI and batch contexts only. [MEASURED]
- **Cheapest falsifier:** none needed (third-party measured); the falsifier is *scope*, and it is the user's durability requirement, not a benchmark.

### P7OS3-7 — The honest ceiling of binary-only optimization, composed: ≈1.15–1.6× typical, ~2–3× tail, >5× only through the library boundary — the T3 "~3.5–4.5×" band is NOT supported by measured binary-only data and must be amended

- **Staged by:** P7-os3. **Label:** [MODEL, built from measured bands above]. **Tier:** T3 verdict.
- **Mechanism (the four channels, each priced):** a binary-only optimizer can (1) fix *layout* (D5W5-1/P7OS1: 1.05–1.25×, and only with relocation info); (2) apply *runtime-observed specialization* (Dynamo/ADORE-IV: 1.05–1.15× geomean, 1.5–2× stable-working-set tail, taxed 1.5–30% steady state per I4/HIST2); (3) *widen ISA usage* (Inria line: 1.5–2.5× on extractable loops → ~1.1–1.5× end-to-end, no shipping tool); (4) *swap library implementations* (P7OS3-5: 5–10× BLAS-class, ~1.2× zlib-class, 1.04–1.15× allocator — bounded by the fraction of time in the replaced library). Channel (4) is the only multi-× channel, and it works because it substitutes an *algorithm-class* upgrade (blocked/SIMD kernels) that instruction-level rewriting structurally cannot synthesize from scalar code — the same reason the campaign's representation wins (X2, C2) came from algorithm-level moves, not code-gen moves.
- **Composed band (honest, max()-with-overlap, DBT tax subtracted):** on a fairly compiled (PGO/LTO-class) T3 baseline: **≈1.15–1.6× end-to-end typical**; on a non-PGO, vectorizable-loop-heavy legacy binary: **≈2–3× tail**; above 5× **only** where the hot spot sits in a slow standard library (BLAS) or a contract may be broken (fsync). Strict-sense binary-only static rewriting alone (P7OS3-4): **~0.9–1.0×**.
- **The amendment:** FINDINGS_MAP §4 books the T3 pipeline (SCRIBE + PreFix + DBT-as-optimizer) at "~3.5–4.5× from legacy binaries." The measured record assembled here supports **≈1.2–2× for the DBT-as-optimizer + interposition components** on single cores. The 3.5–4.5× band survives only if (a) PreFix-class *heap* layout (needs source or source-derived profiles — not binary-only), (b) algorithm-level representation changes (X2/C2-class — source-level), or (c) library-boundary swaps are counted inside "legacy-binary optimization." Recommended wording for the next DB edit: **"T3 pipeline: ~1.2–2× measured binary-only (P7OS3-7); ~3.5–4.5× requires source-access passes; up to ~10× on the BLAS-bound subset via library interposition."**
- **Single-core:** fully compliant; no channel uses parallelism.
- **Cheapest falsifier (2 days, closes the whole report):** take one real legacy binary with a BLAS-bound hot spot (e.g., an old Octave/NumPy-1.x-era numeric tool or a BLAS-linked code) and run the maximal 2026 binary-only stack: LD_PRELOAD OpenBLAS + zlib-ng if applicable + mimalloc + `MADV_COLLAPSE` shim + (if relinkable) BOLT. Measure the composed end-to-end number against the fair baseline; the composition laws predict it lands inside 1.15–1.6× or, on the BLAS-bound subset, 5–10× — never between.

---

## Verdict (the honest ceiling, one paragraph)

Binary-only optimization has a measured record that is remarkably consistent across twenty-five years and three tool classes: the instruction-level channels (DBT specialization, static rewriting, layout) deliver **~1.05–1.5× with a ~2× tail** on compiler-optimized binaries and pay a steady-state tax of 1.5–30% depending on design; the static-rewriter class that can safely touch arbitrary stripped legacy binaries is instrumentation-grade and delivers **~0.9–1.0×**; the only measured multi-× channels live at the **library boundary** (BLAS-class swaps 5–10×, zlib-class ~1.2–2.4× on the library's share, allocator 1.04–1.15×) or across the **correctness boundary** (fsync elimination, 8–16×, illegal as an optimization). The reason is structural and matches the campaign's own strongest result: multi-× wins come from algorithm-class changes, and a binary preserves its algorithms by definition — everything an optimizer can still change is code-gen-class, which the campaign's own ~2× conventional ceiling bounds from above. The T3 band should be amended accordingly.

---

## TOP-3 findings for the 10×-single-core question

1. **P7OS3-5 — Library-boundary interposition is the only measured multi-× binary-only channel: a BLAS swap delivers ≈5–10× single-core on dgemm-bound legacy binaries (7→67, 19.5→133.5 GFLOP/s), zlib-ng ≈1.2× end-to-end, allocator ≈1.04–1.15×, all with zero source access via LD_PRELOAD/alternatives.** It is the only place the 10× question touches legacy binaries without source — and it works only where the binary is bound to a standard library with a faster ABI-compatible replacement. Cheapest falsifier: 1-day LD_PRELOAD + ltrace + sink-check on any BLAS-linked legacy binary.
2. **P7OS3-7 — The honest ceiling of binary-only optimization is ≈1.15–1.6× typical / ~2–3× tail / ~0.9–1.0× for strict static rewriting; the T3 "~3.5–4.5×" band must be amended** — it requires source-access passes (PreFix-class heap layout, representation changes) that "binary-only" was supposed to exclude. This de-risks the T3 lane's expectations before any engineering effort is spent on it.
3. **P7OS3-1 — The DBT-optimizer lineage's measured record (Dynamo ~9% avg, −O→−O4 recovery, <1.5% tax; ADORE-IV 3–57% on half the suite, ~0% on the other half) is the honest prior for any DBT-as-optimizer layer in the T3 pipeline: ~1.05–1.15× geomean on compiler-optimized binaries, with prefetch insertion into dependent-load regimes as the one transform that transfers to the campaign's kernels.** Twenty-five years of the lineage never measured >2× on compiler-optimized single-core code; any T3 plan booking more than that from the DBT layer is booking hope, not measurement.

---

*Sources: Dynamo PLDI'00 (cse.iitm.ac.in PDF, fetched); ADORE-IV JILP v6 2004 (jilp.org PDF, fetched); FX!32 USENIX'97 (Chernoff et al.); LCTES 2024 "Accelerating Shared Library Execution in a DBT" (St Andrews); Inria runtime-vectorization line (HAL tel-01795489, hal-01593216, IJPP 2016); e9patch README + e9tool user guide (GitHub, fetched); Multiverse NDSS'18 (utdallas.edu PDF); Egalito ASPLOS'20; BOLT README (llvm-project); RetroWrite S&P'20; gemm-benchmark-2023 + vlang-science #862 (BLAS single-core GFLOPS); GitLab "What's new in Git 2.49.0" + zlib-ng issue (git archive −22%, inflate 2.0×/deflate 2.4×); mimalloc MSR-TR-2019-18 (cross-ref D8-OS4-1); libeatmydata repo + lockyer-labs setup-eatmydata + wildwolf.name measurements; GitHub API narwhal absence check (two queries, zero results).*
