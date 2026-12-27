# Proposal 2 — "Aggressive": Novel Execution + Near-Memory Helpers

**Question it answers:** with plausible near-term technology and substantial
redesign, how far can one core go?

## Design (delta vs Conservative)

1. **On-core CGRA/DFG loop engine** (ACADEMIC: TRIPS-lineage, Plasticine-class):
   16–64 ALU spatial array, statically routed per hot loop, mapped by a compiler
   pass; scalar OoO shell orchestrates. Loop bodies bypass fetch/decode/branch
   machinery entirely.
2. **Near-memory helpers**: in-LLC gather/scatter ALUs + memory-side pointer-chase
   assist (ACADEMIC: UPMEM/HBM-PIM/ISCAS evidence), used as one-thread latency
   machinery.
3. **Kilo-instruction window** with decoupled commit (ACADEMIC: HPCA 2004): 1024-entry
   logical window; scalar path retains 640.
4. **On-package HBM3e** (PROVEN tech): ~4× baseline bandwidth, −40% latency class.
5. **ISA extension pack**: vector + gather/scatter + software-managed cache control +
   explicit prefetch-futures hints (mostly PROVEN ingredients, novel packaging).
6. Process/thermal as Conservative.

## Modeled performance [MODEL, needs simulation validation]

| Workload | Conservative | Aggressive delta | Combined |
|---|---|---|---|
| W1 legacy integer | 2.65× | CGRA covers hot loops (say 60% of time) ×3 → | ~4.3× |
| W1 vectorizable | 2.3× | + vector/ISA pack → | ~5.5× |
| W2 irregular | 3.2× | helpers+window ~1.8× on memory term → | ~4.5× |
| W3 numeric | 3.5–5× | CGRA 2× on loops → | ~6–8× |

**Estimated suite geometric mean: ~4–6×** — but with wide error bars until the
CGRA compiler coverage and helper integration are simulated (ChampSim/gem5 tasks E6–E8).

## What it cannot do

- Legacy *unmappable* W1 code (OS kernels, heavy polymorphism) still capped ~2.7–3.2× (legacy portfolio, updated with niche techniques).
- 10× on T2 suite requires either W3-weighted suites or the Radical additions.

## Implementation requirements

- Compiler: loop mapping pass (MLIR/Polly-class), ISA extensions, runtime hints.
- Verification: CGRA timing model in gem5 (SystemC); helper coherence protocol.
- Team shape: ~15–25 architecture+compiler engineers, 4–6 years to RTL-quality model.

## Risks (ranked)

1. **Compiler coverage** — the EDGE lesson: if <50% of suite time maps, gains
   collapse (Amdahl). Mitigation: measure mappable fraction first (task E6) before
   any silicon commitment.
2. CGRA area/power (~+30–50% die) at lower utilization on W1-heavy mixes.
3. Coherence/ISA complexity for helpers.
