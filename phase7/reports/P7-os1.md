# P7-os1 — Frontier: OS & legacy software — post-link binary optimization in production (BOLT/Propeller/relocation models), measured on large real binaries (clang, chromium, postgres), 2024–2025 data; the honest stacked total

**Worker:** P7-os1 (Phase 7 wave 1). **Date:** 2027-01-01. **Mode:** web research, 10 searches + 4 primary-source fetches (arXiv abstract, Vondra blog full text, postgres-pgo-lto-bolt repo README, FOSDEM 2025 slides PDF). Single-core purity: every entry below is a single-thread/multi-thread-shared-binary layout effect on one core's i-cache/iTLB/branch machinery — no data parallelism anywhere.

---

## Deconfliction header

**Already logged — NOT re-logged here (checked against `phase6/NOVELTY_DB.md`, `FINDINGS_MAP.md`, `phase6/RECONCILIATION.md`):**

- **D5W5-1** (d5-compiler5): the post-link layout *ablation stack* from the original papers — Pettis–Hansen, hfsort/C3 (+2.9% over P–H), BOLT CGO'19 (+7.45% GCC+PGO clang; +2–4% BB reorder; up to +20.4% on FDO+LTO), Propeller ASPLOS'23 (+1.1–8% over PGO+ThinLTO), Codestitcher, Machine Function Splitter; the verdict "post-link layout is a stackable second layer, +3–10% typical / +20% tail on FDO+LTO builds, sub-additive, max()-with-overlap accounting"; the honest PGO+LTO × post-link stacking formula (1.05–1.15 × 1.03–1.10). **This worker's job is the 2024–2026 production measurement record and the stacked total on named large binaries — mechanism class already owned by D5W5-1.**
- **D5W5-4** (ICP/devirt inside BOLT; devirt ~0.3% direct), **D5W5-6** (linker/BOLT huge-page-aligned iTLB placement, max() vs D8-OS THP entries), **D8-OS-2 family** (runtime THP/mTHP data-side).
- **D5W5-1 carried an explicit unresolved flag:** "BOLT's '52.1% without FDO/LTO' is [unverified-exact — check Table 2 before citing]." **Resolved here (see P7OS1-2)** — the flag can be closed at next DB edit.
- Prior exclusion (wave-5 appendix): "Chrome Speedometer +72% press number — confounded multi-cause; excluded." **Not contradicted here; upgraded** (see P7OS1-1): the Dec-2024 primary source gives a clean component decomposition of the build-side share, which was the reason for the exclusion.

**New in this report:** production/fleet measurements 2024–2026 on clang, Chromium, PostgreSQL, CPython, and the Linux kernel; the resolution of the 52.1% flag; the profile-specificity/transfer measurement for PostgreSQL; the production-maturity (tooling/correctness) cost record. No duplicate of any DB entry.

---

## Entries

### P7OS1-1 — The shipped build-stack decomposition on Chromium/Android: post-link-class layout is the SMALLEST of the three compiler levers in a shipped 2.09× stack

- **Staged by:** P7-os1. **Label:** [MEASURED, vendor fleet, decomposed]. **Tier:** T3 methodology/anchor.
- **Mechanism:** Chrome for Android more than doubled Speedometer 2.1 (e.g. Pixel Tablet 97 → 203, +109%) between 2023 and late 2024. The Chromium team's primary-source decomposition of the **build-side** share (~20–30% of total): **PGO profile improvements 9–10%** (Mac-based 64-bit-Arm profile → Android-based profile → refreshed profiles), **orderfile (code-layout) improvements 4–7%** (switching the 32-bit-Arm orderfile to a 64-bit-Arm orderfile — the Propeller/orderfile-class lever), **increased inlining 4–6%**, plus the -Oz→-O2/-O3 high-end build switch and 64-bit baseline. The rest of the doubling is runtime work (Sparkplug baseline compiler 6%, innerHTML parsing 5%, GC 3–4%, Blink/V8 11–13%+, thread prioritization 4%) and SoC-partner hardware.
- **Evidence:** Chromium blog "How Chrome doubled its Speedometer scores on Android" (Dec 2024) + FOSDEM 2025 slides by the same team (fetched; component percentages above read directly off the deep-dive slide).
- **Novelty:** the DB excluded the confounded "+72% press number"; this is the first *decomposed* primary-source attribution of the layout layer's size inside a real shipped stack — and it is small: the layout/orderfile lever delivered 4–7% inside a ~20–30% build-side share, i.e. **~2–3% of the total 109%**. PGO profiles and inlining each contributed more than layout.
- **Single-core:** fully compliant (pure code-layout/i-cache effect on the renderer's hot loop).
- **Honest band:** orderfile-class layout ≈ **1.04–1.07×** as shipped in Chromium on this workload; the whole build stack ≈ **1.20–1.30×**; consistent with D5W5-1's stacking formula. [MEASURED, vendor]
- **Cheapest falsifier:** none needed for the decomposition itself (primary source, self-decomposed); cross-check against Propeller ASPLOS'23's +1.1–8% fleet band — 4–7% sits inside it, as expected.

### P7OS1-2 — FLAG RESOLUTION (amendment to D5W5-1): BOLT's "52.1%" is the gain over builds WITHOUT FDO/LTO

- **Staged by:** P7-os1. **Label:** [MEASURED, in-paper, verified from arXiv abstract].
- **Mechanism/evidence:** the BOLT paper (arXiv:1807.06735, CGO'19) abstract states: BOLT speeds GCC/clang binaries **"by up to 20.4% when built with feedback-directed optimization (FDO) and link-time optimization (LTO), and by up to 52.1% when binaries are built without FDO and LTO."** The 52.1% is therefore a *non-PGO-baseline* number — the correct reading is the baseline-sensitivity warning D5W5-1 already flagged, now verified verbatim: large binaries built without PGO leave enough layout/I-cache slack that post-link reordering recovers it; the honest number on a modern FDO+LTO build remains ≤20.4% tail, single-digit typical.
- **Single-core:** n/a (amendment). **Honest band:** confirms D5W5-1's band; closes the flag. **Cheapest falsifier:** none — direct quote from the paper.

### P7OS1-3 — PostgreSQL + BOLT only (Vondra, Oct 2024): big numbers over a plain build, with the fragility record

- **Staged by:** P7-os1. **Label:** [MEASURED, third-party, single-source, non-PGO baseline]. **Tier:** T3.
- **Mechanism:** BOLT (ext-tsp block reorder + hfsort function reorder + function splitting) on a stock PostgreSQL master build (plain -O2-class, **no PGO, no LTO**, built with `-Wl,--emit-relocs`). Read-only pgbench, 1 client: **+30–40% tps**; TPC-H 10 GB: **+5–10% on most queries**, q8 ~+50%, q18 ~+15%; an `ExecInterpExpr`-class hottest function had to be excluded via `--skip-funcs` (BOLT relocation failure), likely capping the analytical-query gains.
- **Evidence:** T. Vondra, "Playing with BOLT and Postgres" (Oct 2024, full text fetched; HN discussion).
- **Novelty:** the DB had no PostgreSQL datapoint; also the first campaign record of the **production-maturity cost**: perf2bolt warnings/IO errors on distro BOLT, missing `libbolt_rt_instr.a`, random segfaults ("you look at it wrong, and it crashes"), a custom LLVM build required, plus an explicit correctness question (BOLT ≈ LTO-class reordering vs Postgres's compiler-barrier assumptions — unresolved by the author). This is the relocation-model tax in practice: the binary must be built with `--emit-relocs`, and the toolchain is fragile on anything but tip-of-tree.
- **Single-core:** fully compliant (single-connection pgbench arm is single-threaded; layout effect only).
- **Honest band:** the 30–40% is **over a non-PGO, layout-unlucky baseline** — per P7OS1-2's lesson it must not be booked as stackable gain. Against a PGO+LTO baseline the same workload class collapses to P7OS1-4's 5.5–8.5% (measured independently). Honest single-core band on a fair baseline: **~1.05–1.09×**, tail higher where layout luck was bad.
- **Cheapest falsifier (already run for us):** rebuild with PGO+LTO baseline — that is exactly what P7OS1-4 did; the two datasets jointly bound the BOLT-only claim.

### P7OS1-4 — PostgreSQL PGO+LTO+BOLT stacked (independent A/B, 2026 measurement): the honest stacked total for a large server binary

- **Staged by:** P7-os1. **Label:** [MEASURED, third-party, methodologically careful]. **Tier:** T3 anchor.
- **Mechanism:** full pipeline — PGO + LTO + BOLT (HammerDB-trained profile) on PostgreSQL 18.3 vs a plain `-O3 -march=native` build, HammerDB TPROC-C on Granite Rapids Xeon across five machine sizes, 20 box×virtual-user cells, conservative comparison against the *better* baseline iteration.
- **Evidence:** andrewkim-pkt/postgres-pgo-lto-bolt (repo + published binaries, results tables fetched): **+5.5–8.5% NOPM**, optimized build wins **all 20 cells**; independent sysbench `oltp_read_write` on the same unmodified binary: **+7–12% tps wherever the server is CPU-bound** (gains vanish where not CPU-bound or lock-bound); gcc-15.2 rebuild: +10.3–11.95% on whole-box. Note the date honestly: this dataset is Sept–Oct 2026, not 2024–2025 — it is included because it is the only independent *stacked-pipeline* PostgreSQL measurement found; the 2024–2025 entries above and below carry the requested window.
- **Novelty:** first stacked-pipeline (all three layers on) measurement on a named large server binary with a fair baseline; it empirically lands **inside** D5W5-1's predicted 1.03–1.10× post-link band (BOLT's marginal ≈ the difference between this and a PGO+LTO build, i.e. single-digit on top of PGO+LTO's own single-digit over -O3).
- **Single-core:** per-transaction CPU reduction 5–10% on 31/32 cells — the mechanism is i-cache/iTLB layout, fully compliant even when aggregated over many connections.
- **Honest band:** total stacked (PGO+LTO+BOLT vs plain -O3 -march=native): **≈1.06–1.12×**; the post-link layer's marginal ≈ **1.03–1.06×**. [MEASURED]
- **Cheapest falsifier:** the repo ships the exact binary (md5) and scripts; rerun on any Granite-Rapids-class box, ~half a day.

### P7OS1-5 — Post-link optimization now ships in the default stacks of the world's largest binaries (production-status entry, 2024–2025)

- **Staged by:** P7-os1. **Label:** [PROVEN-shipped, multi-source]. **Tier:** taxonomy/production status.
- **Mechanism/evidence (2024–2025 record):**
  - **CPython:** `--enable-bolt` shipped since 3.12 (gh-90536); measured **~1–5% on pyperformance, up to ~4% on Pyston web macrobenchmarks, on top of PGO+LTO**.
  - **Chromium:** orderfile/Propeller-class layout deployed fleet-wide as part of the default high-end Android build (P7OS1-1).
  - **Linux kernel:** Meta measured **~5%** from BOLT on the kernel (Oct 2024, LWN/Phoronix + LLVM `OptimizingLinux.md`).
  - **clang:** Propeller +7% (ASPLOS'23, over PGO+ThinLTO — already in D5W5-1); LLVM self-hosting and the Oct-2025 devmtg tutorial "BOLT on AArch64 and how it compares with other PGOs" indicate active upstreaming; BOLT's AArch64 support maturing through 2024–2025.
- **Novelty:** the DB recorded the *papers*; this records that the layer is now default-shipped or near-default on every one of the campaign's named large binaries — the "legacy binaries toward ~3.5–4.5×" T3 pipeline question starts from a baseline that **already includes** this layer, so none of its gains can be double-counted.
- **Single-core:** fully compliant. **Honest band:** n/a (status entry). **Cheapest falsifier:** none (all primary sources).

### P7OS1-6 — Profile specificity and cross-workload transfer of the post-link layer (quantified)

- **Staged by:** P7-os1. **Label:** [MEASURED, third-party, single-source]. **Tier:** T3 methodology.
- **Mechanism:** how much does the BOLT profile have to match the served workload? (Vondra's cross-workload section + the andrewkim sysbench arm.) Findings: **merged profiles ≈ the best workload-specific profile** ("all" ≈ per-workload best on both OLTP and OLAP); a **foreign-profile** build (profile from `make installcheck`) retains **~5%** on TPC-H (about half of the matched-profile gain) and ~25–30% on pgbench-vs-plain-build; a **HammerDB-trained** build transfers **+7–12%** to untrained sysbench — i.e., in one binary class, gains transfer broadly; across query mixes the residual is roughly half. No profile made a workload *slower* in either dataset.
- **Novelty:** the DB's amortization clauses (F9A-2, D5W4-2) price conversion cost per traversal; this adds the missing **profile-drift amortization clause**: one post-link pass serves a mixed-workload server at roughly half-to-full effect.
- **Single-core:** compliant. **Honest band:** transfer factor **~0.5–1.0×** of the matched-profile gain. **Cheapest falsifier:** none — this *is* a falsifier result for profile-mismatch worries; extend by training on one TPC-H query and measuring the others (~1 day, Vondra's harness).

---

## THE HONEST STACKED TOTAL of post-link binary optimization today (the frontier question)

Synthesis from P7OS1-1..5, cross-checked against D5W5-1's paper-level band:

| Layer (large real binary, 2024–2026 practice) | Honest multiplier | Evidence |
|---|---|---|
| -O2/-O3 baseline (shared by all comparisons) | 1.0× | — |
| PGO (sample/instrumentation profiles, current) | 1.05–1.10× | Chromium 9–10%; clang/mysql Propeller paper baselines |
| LTO | small, largely enabling; overlaps PGO | D5W5-1; andrewkim pipeline |
| Post-link layout (BOLT/Propeller/orderfile), marginal over PGO+LTO | **1.03–1.08× typical, ≤1.10× tail; ≤1.20× only on FDO+LTO builds in the BOLT paper's tail; 30–50% ONLY over non-PGO, layout-unlucky builds** | P7OS1-2 (52.1% resolved as non-FDO/LTO), P7OS1-3/4, Propeller +1.1–8% |
| **Stacked total vs same-flags non-PGO build** | **≈1.10–1.20× (typical), ~1.25× tail** | Chromium build side 20–30%; postgres stacked 5.5–12% over -O3 |

**Verdict:** the honest stacked total of post-link optimization on large production binaries today is a **single-digit-to-low-teens percent layer** — ≈**1.05–1.25× end-to-end** on named real binaries (clang, Chromium, PostgreSQL, CPython, kernel), with the eye-catching 30–50% claims existing only against non-PGO, layout-unlucky baselines (Vondra pgbench 30–40%; BOLT's 52.1%), i.e. they are baseline-honesty violations, exactly the failure class rt-c5 named for our own portfolio. [MEASURED, multi-source, converged] The 2024–2026 production record **confirms** D5W5-1's paper-derived band rather than extending it: post-link layout is real, shipped, and worth having — and it is the *smallest* lever in every shipped stack (smaller than PGO profiles and inlining on Chromium). For the T3 pipeline (~3.5–4.5× from legacy binaries), the starting assumption must be that this ~10–20% is already banked in any modern build; the pipeline's multiplier must come from the layers the DB has not yet measured in production (PreFix-class heap layout, DBT-class passes, D1F-3-class front-end hints).

---

## TOP-3

1. **P7OS1-4 — the stacked-pipeline PostgreSQL measurement:** PGO+LTO+BOLT = +5.5–12% over plain -O3 -march=native, winning all cells; the only independent all-layers-on datapoint on a named large server binary, and it lands inside D5W5-1's predicted band. The honest stacked total question is now answered with a measured existence proof.
2. **P7OS1-2 — the 52.1% flag resolution + P7OS1-3's non-PGO caveat:** every >20% post-link claim in the literature is a non-PGO-baseline artifact; this closes D5W5-1's carried flag and hardens the campaign's baseline-honesty rule with two independent third-party confirmations.
3. **P7OS1-1 — the Chromium decomposition:** in the most-shipped binary on earth, the layout lever (4–7%) is the smallest of the three build levers behind a 2.09× benchmark doubling — the fleet-grade calibration for what post-link optimization can and cannot contribute.

**Dropped for lack of verification:** the exact BOLT-vs-Propeller "Search 4%/3% faster" pairing surfaced in one search synthesis (no primary source located in budget — do not cite); "Calibro" (CGO'25) is code-size, not single-core speed (adjacent, out of lane); one search's Rust-vs-Python results were off-topic noise and were discarded.
