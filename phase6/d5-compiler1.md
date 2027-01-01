# D5-Compiler: Profile-Guided Heap-Layout Successor Passes in LLVM
## (PreFix internals, replicated — and what the *successor* looks like)

**Division:** d5-compiler (worker 1/6) · **Date:** 2026-07 (Phase 6)
**Question assigned:** *Can we replicate PreFix's 21.7% with successor passes in LLVM — and what does the successor look like?*

---

## 1. PreFix internals — what the CGO'25 machine actually does

Sources: [CGO 2025 paper page](https://2025.cgo.org/details/cgo-2025-papers/47/PreFix-Optimizing-the-Performance-of-Heap-Intensive-Applications) (Ananda, Gupta, Tallam, Shen, Li — Google/UCR); comparison rows HDS (7.3% avg) and HALO (14% avg) from the same paper's evaluation.

Mechanism, reconstructed from the published description:

1. **Profiling pass.** Instrument every `malloc`-class call site with a *dynamic object identifier* — a per-site allocation counter mixed with call-path context. This is the key trick: hotness is not "site X allocates a lot" but "site X *in context C* allocates the object that gets accessed a lot." Site-level counts alone blur hot and cold instances of the same site.
2. **Selection.** Static hot allocation sites are those whose *dynamic object identifiers* cover most heap accesses. A small number of sites (typically <10) owns the majority of accesses in heap-intensive programs — the 80/20 inside the 80/20.
3. **Colocation via preallocated region.** A fixed-size region is reserved at startup; identified hot allocations are placed into it at *deterministic offsets* derived from the profile. Cold instances of the same site fall back to the general allocator.
4. **Recycling.** Objects whose lifetimes provably do not overlap (from the profile) reuse the same slots, so the region stays small enough to be cache-resident.
5. **Result band.** 2.77%–74% per benchmark, 21.7% average on 13 heap-intensive apps; beats HDS and HALO because context-sensitive IDs + colocation + recycling *jointly* determine placement, whereas HALO only reorders and HDS only splits.

**Why it's replicable in LLVM:** every ingredient is already expressible in-tree or near-tree. Nothing in the mechanism needs new hardware; it is pure *placement*, decided at link time, from a training profile. The pipeline is: (a) an allocation-site ID pass, (b) a profile consumer, (c) a transform that either splits the site into hot/cold paths or swaps the site's callee to a colocating pool, (d) a link-time emission of the preallocated region. LLVM historically had the first three pieces in the abandoned `poolalloc`/Automatic Pool Allocation work (Lattner's dissertation lineage: per-site pools → poolalloc/poolfree substitution; 10–25% on heap-intensive programs even in the 2005 implementation), so the transform is proven, just not productionized in the modern pass manager.

## 2. What is already catalogued — do not re-log

- Phase 4 D4: PreFix headline (21.7%, weak: Google-workload-only, author-reported), HALO ≤28%, HDS.
- Phase 5 D5: ART/pointer-chasing verdicts; pool-allocation lineage (Lattner thesis) marked as "ancestor, never productionized."
- Learned-lookup footprint channel (D5 phase 5): implies cache wins but not measured end-to-end.

**The gap my division owns:** nobody has specified *how to build the successor as concrete LLVM passes with named costs, risks, and falsifiers*, and nobody has stated the honest replication estimate (what fraction of the 21.7% survives off-Google workloads on an Apple-Silicon-class cache hierarchy).

## 3. The successor design — three passes, ordered by cost

### P1: `HeapSiteSplit` (the cheap clone)
- **Where:** middle of the LLVM optimization pipeline, post-devirt (needs call-graph truth), pre-CGSCC layout decisions.
- **Transform:** for each allocation site flagged hot by the profile, clone the site into hot/cold versions; the hot version allocates from a per-site (or per-site-group) bump arena; the cold version keeps the general allocator.
- **New vs PreFix:** PreFix *preallocates*; P1 *splits*. Splitting alone needs no linker support and no startup-time region — it is the poolalloc transform re-derived with a modern profile format and a modern allocator target (mimalloc-class arenas per site group).
- **Cost model:** one extra branch per site per allocation; arena free is O(1) if lifetime analysis (below) proves the group dies together.
- **Single-core compliance:** trivially — it is a static transform; no ISA, no parallelism.

### P2: `ContextHeapID` (the context-sensitive selector)
- **Transform:** refine the hotness oracle from "site is hot" to "site *in call-path context C* is hot," using the phase-3 style call-path profile LLVM already ingests (memprof-style, the machinery `MemProf`/`AllocationCallStack` uses today). Sites are split *per context*, not per site — this is where PreFix's 21.7% mostly lives: the same site is hot in one context and cold in another.
- **Reuse:** memprof's YAML/IndexedCallstack profile infrastructure already carries per-callstack allocation behavior into LLVM (it was built for page-aware allocation). P2 is a new *consumer* pass, not new infrastructure.
- **Why this is the 80% of the win:** PreFix's colocation is only as good as its ID precision. A per-context split is strictly finer than HALO's reuse-distance-only ordering and cheaper than full colocation.

### P3: `ColocateAndRecycle` (the PreFix endgame)
- **Transform:** given P1/P2 splitting, emit a link-time region: hot groups at profile-determined offsets; slots recycled across objects with non-overlapping lifetimes (profile says which); deterministic offsets mean the *first* access to each object is already in-cache if the group is smaller than L2.
- **Single-core compliance:** the colocation gain is a pure cache effect — cache-line packing of the hot working set. On a single core with a 1–2 MB L2 this is the regime where PreFix measured; batch×layout composition laws from our phase-3/4 data predict superadditivity with SIMD *if* the hot group drops below the L2 boundary.

### Interaction predictions (composition-law discipline)
- **Layout × SIMD:** predicted superadditive when the hot group shrinks below L2 (the same law we measured as 5.46× for contiguity-unlocks-SIMD). Falsifiable in one afternoon: run P1/P2 on a heap-bound kernel, measure with/without the vectorizable rewrite.
- **Layout × batch/bandwidth:** predicted *sub-additive* (saturation-cancellation: both attack the same latency-hiding deficit ≤1 per bottleneck). Do not promise stacking here.
- **P1 × allocator choice:** P1 must be measured per allocator target (glibc/mimalloc). mimalloc's per-thread arenas already give ~half of P1's grouping benefit — P1's *residual* win on top of mimalloc is the honest number, not the win over glibc-malloc.

## 4. Honest replication estimate (the assigned question)

**Can we replicate 21.7%?** Split answer:

- **On Google's workload class** (13 heap-intensive, allocation-dominated, large object graphs): likely yes for the *mechanism* (HDS/HALO/PreFix lineage is internally consistent: 7.3% → 14% → 21.7% as precision increases), but those numbers are author-reported on Google infrastructure and never independently replicated. Treat 21.7% as [AUTHOR-REPORTED, not [MEASURED]] until our falsifier runs.
- **On a representative general suite:** no. Most programs are not heap-access-dominated; PreFix's own band bottoms at 2.77%. Expected honest suite-average across mixed workloads: **3–10%**, with the 20%+ outcomes confined to allocation-dominated kernels (interpreters, sparse traversal, graph analytics).
- **Our own falsifier (cheapest, 1–2 days):** pick 3 kernels from `experiments/benchmarks/` where allocation is >20% of cycles (measurable with one kperf session), implement P1 (`HeapSiteSplit`) as a new-PM ModulePass, measure paired (Welch-corrected, per our stats-audit standard) against mimalloc baseline. If P1 alone yields <2% on all three, the *whole* colocated-successor line dies for our workloads and PreFix's 21.7% is demoted to workload-specific.

## 5. Evidence grading of this entry

| Claim | Class |
|---|---|
| PreFix 21.7% avg, 2.77–74% band, beats HDS/HALO | [AUTHOR-REPORTED] (CGO'25) |
| HDS 7.3% / HALO 14% comparison rows | [ACADEMIC, secondhand via PreFix] |
| poolalloc-class per-site pools give 10–25% on heap-intensive code | [ACADEMIC, 2005-era, stale allocators] |
| P1/P2/P3 design gains (3–10% suite-avg honest; 20%+ heap-dominated) | [THEORETICAL → needs our falsifier] |
| Composition predictions (§3 interactions) | [THEORETICAL, derived from our phase-3/4 measured laws] |

## 6. Why the field missed this (the missed-by list)

1. **poolalloc (2005) died before profiles were good.** Its failure is usually blamed on context-sensitivity scaling, but by 2026 the memprof callstack-profile plumbing makes the oracle cheap; nobody re-derived the pass on modern infrastructure.
2. **PreFix is a link-time/allocator co-design that Google shipped as a paper, not an LLVM pass** — so the replication gap is tooling, not theory.
3. **Post-link layout work (BOLT lineage) optimized code layout; heap layout got a single paper generation (HALO→PreFix) and then stalled** — the phase-4 D4/D5 entries carried the verdicts but never the pass design.

## 7. Concrete next actions (for the merge / relaunch queue)

1. **Falsifier F-D5-1 (1–2 days):** P1 prototype, 3 kernels, paired-Welch, mimalloc baseline. Kill threshold: <2% median on all three.
2. **F-D5-2 (3 days):** P2 consumer pass — read a memprof callstack profile, emit per-context site splits. This is the actual successor novelty; everything else is rediscovery.
3. **Defer P3** until F-D5-1 passes; colocation needs a region-allocator ABI that is the most invasive and least novel part.
