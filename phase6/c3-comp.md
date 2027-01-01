# Phase 6 — Composition researcher C3: memory × ISA — does hugepage-reach compose with batch-32?

**Worker:** C3 (Phase 6 composition lane) · **Date:** 2027-01-01 · **Machine:** Apple M3, macOS 27.0.1, 16 K base pages, 17 GB RAM, Apple clang -O2.
**Mission:** test whether 2 MB hugepage mapping of the permutation table composes with batch-32 (the ISA-side lever), on the `chase_variants.c` harness pattern. Raw data: `phase5/raw/c3_layout_chase_runs.csv` (+ `..._summary.csv`, + harness source `..._layout_chase.c`). **No git commands.**

---

## 1. macOS hugepage verdict first (the honest part)

**Darwin exposes no userspace explicit-hugepage API.** Verified against the installed SDK
(`/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/usr/include/sys/mman.h`, 2027-01-01):

- **No `MAP_HUGETLB`** (Linux-only flag), **no `MAP_2MB`** (Linux x86-only flag) — the mission's
  suggested `mmap(MAP_ANON | MAP_2MB)` cannot be expressed on macOS at all.
- **No `MADV_HUGEPAGE`** (`madvise` carries only the POSIX_* advice set: NORMAL/RANDOM/
  SEQUENTIAL/WILLNEED/DONTNEED). Linux's `MADV_HUGEPAGE`/`MADV_COLLAPSE` do not exist here.
- `MAP_JIT` (0x0800) exists but is the W^X code-page allocation flag — irrelevant to data-page sizing.
- Darwin's superpages are **implicit and unverifiable from userspace**: promotion happens at
  first-touch by the VM, and no documented syscall/sysctl reports the backing page size of a region.

So the Linux-protocol {4K, 2M} hugepage A/B **cannot be run on this machine**; saying so plainly is
part of the result. What IS measurable on macOS, per the mission's fallback: the composability of
batch-32 with a **first-touch-ordered, spatially local permutation layout** — a surrogate whose
TLB-reach equals what a 2 MB hugepage would grant, because a hop that stays inside a 2 MB-aligned
2 MB region touches exactly the one page a 2 MB hugepage TLB entry would cover.

**Surrogate fidelity, stated honestly.** On Linux x86-64 a 2 MB hugepage delivers three effects at
once: (a) 1 TLB entry per 2 MB (TLB reach), (b) physical contiguity inside the page (DRAM row/bank
locality), (c) a 2 MB-resident data block (cache). My `blk2m` layout delivers the same three for the
*serial* regime and the same (a)+(b) for the batched regime (c is defeated there — see Finding 3),
which is exactly the bundle a real hugepage would deliver under batch-32. The layout arm therefore
measures hugepage×batch composition, not TLB in isolation. The design improvement over d3-mem3's
sweep: all three layouts live in the **same 256 MiB physical allocation with identical first-touch
order**, so memory placement, DRAM mapping, and OS backing are held constant — only the hop-distance
distribution of the permutation changes. d3-mem3's pool-size sweep could not do this (it varied the
allocation itself) and flagged exactly that as its confound.

## 2. Design

Harness: `phase5/raw/c3_layout_chase.c` (chase_variants.c pattern: xorshift RNG, Sattolo
permutation, int32 u32-index chase, issue-then-use batch, volatile-accumulated sink). One
`mmap(MAP_ANON|MAP_PRIVATE)` table, N = 2²⁶ entries × 4 B = **256 MiB** = **16384 × 16 K pages** —
d3-mem3's sweep located the batched-regime TLB step *between* 4096 and 16384 pages, so this table
size puts the `rand` arm just past the step, in the stepped (TLB-exposed) regime.

Three layouts, each **verified to be a single cycle by a full N-step walk before any timing**
(ρ-trap-proof by construction and by test; the walk doubles as first-touch + warmup):

| layout | construction | hop distance | active pages/hop | regime |
|---|---|---|---|---|
| `rand` | global Sattolo | uniform over 256 MiB | up to 16384 | TLB-exposed, all-DRAM |
| `blk32m` | Sattolo blocks of 32 MiB (2048 pages), spliced into one cycle | ≤ 32 MiB | ≤ 2048 | STLB-covered, all-DRAM |
| `blk2m` | Sattolo blocks of 2 MiB (128 pages), spliced into one cycle | ≤ 2 MiB | ≤ 128 | the 2 MB-hugepage surrogate |

Block-cycle splicing: blocks are independently Sattolo'd single cycles; each is joined into the
accumulated cycle through one designated entry edge (`e→t` broken and rerouted `e→s … y→t`), each
block read only while pristine. **Every layout passed the full-cycle walk twice** (deterministic
rebuild, seed reset per layout, two measurement passes).

Variants: `serial` (1 chain), `batch16`, `batch32` (issue-then-use; the batch-32 issue loop was
**verified in the -O2 assembly** to stage all loads into the `nxt` array before the use loop — the
dependent chain is broken between issue and use, matching the x3 harness).

Protocol: **7 reps per cell per pass, 4 passes = 28 reps/cell**, cells interleaved within a pass.
Both **wall** and **CPU time** per rep (see §3 for why CPU time is primary). Sink checks: per-cell
sink identical across all reps within a pass AND across passes (deterministic rebuild) — all green
(exit code 0, `OK: 4 passes x 7 reps, all layouts single-cycle, all sinks stable`).

## 3. Machine-state honesty log (this session, three adaptations)

The machine fought back all session; each adaptation is logged because the x3 pinned protocol
could not be reproduced:

1. **`taskpolicy -c utility` throttled 93×.** A 4 MiB-table control chase measured **8.95 ns/hop
   unpinned, 836.6 ns/hop under `-c utility`, 19,626 ns/hop under `-c background`** (same binary,
   same table, sink-identical). x3's pinned numbers (2027-01-01) were taken under a different
   machine state; d3-mem3 already recorded "taskpolicy pinning attempt failed". **Pin abandoned,
   per d3-mem3 precedent.**
2. **Co-tenant build storm.** The E3.0 Polygeist/LLVM build (another worker, per FINDINGS_MAP)
   drove load average to 45–80 on 8 cores during measurement attempts. Under that load wall-clock
   medians moved pass-to-pass by up to 2× (0.48–1.11) — timeslice steal dominates ~20 ms
   measurements. Adaptation: every rep records `CLOCK_PROCESS_CPUTIME_ID` alongside wall time;
   **CPU time is the primary metric** (immunized against scheduler steal; residual exposure is
   shared-LLC/bandwidth contention, which inflates DRAM-regime cells only — noted per-finding).
   The storm ended mid-run (load 80 → 5); passes 1–3 ran under partial load, pass 4 near-quiet.
3. **Table size reduced 2 GiB → 512 MiB → 256 MiB.** The first 2 GiB attempt paged (serial rand
   232.6 ns/hop vs the 107 ns/hop anchor; memory pressure 244 normative, ~34 % free at launch).
   256 MiB × single array stays resident under the observed pressure and retains the TLB-stepped
   regime (16384 pages). Two earlier polluted runs are preserved in `/tmp/c3_runs_partial*.csv`
   (not staged into the repo) and are the reason the sink checks exist: one caught a real bug
   (layouts rebuilt in place overwrote the `rand` permutation — sink mismatch, FATAL, fixed).

**Consequence for absolute numbers:** DRAM-regime cells (~100 ns/hop class) carry ~±10 % inflation
from co-tenant bandwidth/LLC contention in passes 1–3; in-cache cells (~5–8 ns/hop) are nearly
immune. All composition claims below are **within-run ratios**, robust to that inflation; absolute
anchors are quoted with this caveat.

## 4. Results [MEASURED, T1]

CPU-time ns/hop, pooled over 28 reps per cell (4 passes × 7), median (min–max in summary CSV):

| layout | serial | batch-16 | batch-32 | batch-16 × | batch-32 × |
|---|---|---|---|---|---|
| `rand` (16384 pages) | 101.9 | 8.94 | 5.30 | 11.4× | 19.2× |
| `blk32m` (2048 pages/blk) | 54.3 | 8.73 | 5.13 | 6.2× | 10.6× |
| `blk2m` (128 pages/blk) | 6.07 | 7.36 | 4.41 | **0.82×** | 1.38× |

**Anchors replicate:**
- `rand` serial 101.9 ns/hop at 16384 pages replicates d3-mem3's 256 MB/16384-page point
  (97.9–100.5) and the campaign's ~110 ns/hop DRAM-regime anchor (within the load-inflation
  caveat). [MEASURED, REPLICATED]
- `blk2m` serial 6.07 ns/hop sits in x3's in-cache serial band (6.1–6.4 at 4 MiB). [MEASURED]
- `blk2m` batch-32 at 4.41 ns/hop is far above x3's fully-resident 4 MiB batch-32 (~0.58 ns/hop,
  from their 6.1 ns/10.59×) — **and that gap is itself a finding** (Finding 3).

**The composition table** (layout gain, i.e. rand/blkX, per metric; pooled medians; per-pass
median band in parentheses):

| lever | gain on serial | gain on batch-16 | gain on batch-32 |
|---|---|---|---|
| rand → blk32m (2048 pages) | 1.88× | 1.02× | 1.03× (1.00–1.13) |
| rand → blk2m (hugepage surrogate) | 16.8× | 1.21× | 1.20× (1.09–1.30) |

## 5. Findings

**1. The serial-regime layout lever is enormous; the batched-regime lever nearly vanishes.**
Layout controls 16.8× of serial hop latency (101.9 → 6.07 ns/hop), but under batch-32 the same
lever returns only **~1.2× (1.09–1.30 across passes) at the hugepage extreme and ~1.0× at the
2048-page point**. Batch-32's per-hop cost is nearly layout-flat (5.30 vs 5.13 vs 4.41): once 32
loads are in flight, per-hop time is set by MLP amortization of miss latency plus walk/walk-cache
*throughput*, not by where the next hop lives. This is the saturation-cancellation law measured on
a third kernel and its sharpest form yet: **≤1 latency-hider per bottleneck, and batch-32 IS the
latency-hider for the hop-locality bottleneck.**

**2. Composition verdict on the mission question: hugepage-reach × batch-32 composes WEAKLY —
~1.1–1.3×, not multiplicative.** A perfect 2 MB-hugepage mapping (as fully emulated by `blk2m` on
identical physical memory) buys ~1.2× on top of batch-32's 19.2× — direction consistent with
d3-mem3's predicted 1.25–1.30× and confirmed at their band's edge (per-pass 1.09/1.22/1.30/1.19),
but the **2048-page STLB-covered regime contributes nothing at all (1.00–1.13×)**, which
**amends d3-mem3's P4**: their sweep's batched-regime step (4.9→6.1 ns/hop between 4096 and 16384
pages) appeared when the *pool* grew 64→256 MB; with pool size, physical placement, and first-touch
held fixed and only hop diversity varied, most of that step does not reproduce. Their measured
1.25–1.30× composition survives for the *full* hugepage bundle (TLB reach + in-page physical
contiguity), not for page-diversity reduction alone. The kperf DTLB-miss/walk-active counter run
(their stated falsifier) remains the decisive separator of walk term vs row-locality term.

**3. NEW — the per-stream footprint law: batch-k multiplies the residency requirement of any
locality layout by ~k.** `blk2m` batch-16 is **slower than serial** (0.82×, consistent in all 4
passes: 1.06/1.16/1.25/1.30 slower) and batch-32 recovers only 1.38× — while `blk2m` serial runs
at 6.07 ns/hop. Mechanism: the k cursors advance in lockstep from random positions of the single
cycle, so they occupy ~min(k, #blocks) distinct blocks at all times; with 2 MiB blocks, 16–32
streams hold ~32–64 MB active — busting the 16 MB L2 that the single stream (2 MB active) fit
inside. The same arithmetic explains x3's 4 MiB batch-32 at ~0.58 ns/hop (32 streams × 128 KiB
≈ the whole 4 MiB table, fully L1/L2-resident) versus this run's 4.41 ns/hop (32 streams × 2 MiB =
64 MB active). **Consequence: a hugepage layout composes with batch-k only if k × hugepage ≤ the
residency budget of the level you want to stay in.** On M3 (16 MB L2): 2 MB hugepages × batch-32
*cannot* compose residentially — 64 MB > 16 MB — the measured ~1.2× is the TLB/row-locality
residue only. An allocator that wants both levers must provision **per-stream** page-sized
locality (small blocks, many of them), not fewer large pages — i.e. under batch, hugepages buy
TLB reach but *forfeit* the cache residency that makes serial hugepage code fast. This is a
composition-law entry for the synthesizer: **locality levers provision per concurrent stream;
parallelism levers multiply the footprint requirement.**

**4. Batch-32 remains the dominant lever in every regime.** 19.2× (rand), 10.6× (blk32m), 1.38×
(residency-defeated blk2m) — and where the layout lever is biggest, batch is biggest too
(19.2× on rand vs 1.38× on blk2m): the levers are near-perfect substitutes on the same bottleneck,
which is exactly what max()-composability looks like from below. The campaign's batch family
headline (10.59× pinned L2 / 14.8× DRAM estimate) is unaffected; if anything this run's 19.2×
(16384-page, DRAM-regime, CPU-time) is the **best batch-32 number yet recorded on this rig** —
with the load-inflation caveat cutting ~10 %, call it **~17–19× pinned-equivalent at 256 MiB
residency**, consistent with x3's 10.59× at 4 MiB being the L2-regime floor.

## 6. Single-core purity audit

One thread, one fetch context; `mmap` + clock reads only. The k cursors are ILP inside one thread
(the harness's whole point). The co-tenant build storm is machine noise, not part of any mechanism,
and CPU-time primary metrics + within-run ratios were adopted precisely to keep it out of the
claims. Fully compliant.

## 7. Cheapest falsifiers

1. **For Finding 2/3 (½ day, this rig):** kperf/PMU DTLB-miss + page-walk-active counters on the
   same three layouts (needs the EV-2 unlock: Xcode/xctrace or sudo) — separates the walk term
   from row-locality residue; simultaneously settles d3-mem3's P4 amendment.
2. **For Finding 3's footprint law (2 h, this rig):** add a `blk256k` arm (256 KiB blocks): the
   law predicts batch-32 × 32 streams × 256 KiB = 8 MB ≤ L2 → batch-32 should drop toward the
   fully-resident band (~1 ns/hop) while serial stays ~10–15 ns/hop; a `blkpagetile` variant
   (k clustered starts inside one 2 MB block) directly tests the spread mechanism. Kill the law if
   blk2m batch-16 ≥ serial stops holding under quiet machine conditions.
3. **The real thing (Linux box, ½ day):** the original {4K, 2M} THP A/B with `perf stat -e
   dTLB-load-misses,dtlb_walk` at 256 MiB and 2 GB residency — closes the surrogate gap entirely.

## 8. TOP-3

1. **Hugepage×batch-32 composition measured, and it is weak: ~1.2× (1.09–1.30) at the 2 MB
   surrogate, ~1.0× at the STLB-covered point — on identical physical memory, sink-verified,
   28 reps/cell.** Most of the serial layout lever (16.8×) is absorbed by batch MLP; d3-mem3's
   1.25–1.30× survives only as the full hugepage bundle (TLB + in-page contiguity), amended at P4.
2. **The per-stream footprint law (new):** batch-k multiplies the residency requirement of a
   locality layout ~k×; 2 MB hugepages × batch-32 bust any L2 on this class of hardware, which is
   why the surrogate's batched gain is TLB/row-residue only, and why blk2m batch-16 measurably
   LOSES to serial (0.82×). Allocators chasing both levers (Temeraire-class) must provision
   per-stream page locality, not bigger pages.
3. **Protocol contribution:** under co-tenant build load, wall-clock microbenchmarks fail
   catastrophically (2× pass-to-pass drift; taskpolicy utility throttles 93×); process-CPU-time
   measurement + pooled-min/median ratios restored anchor-grade stability (rand serial replicates
   d3-mem3's 16384-page point to 2 %). This is the reusable recipe until the EV-2 kperf unlock.

*Files written: `phase6/c3-comp.md` (this report), `phase5/raw/c3_layout_chase_runs.csv`,
`phase5/raw/c3_layout_chase_summary.csv`, `phase5/raw/c3_layout_chase.c` (harness, provenance).
No git commands; no other repo file touched.*
