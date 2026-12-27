# Phase 5 Synthesis (INTERIM — wave 1 of 4)

**Capacity truth:** 16 of 64 planned workers launched; **10 completed with
reports** (2,422 lines of novelty entries merged into NOVELTY_DB.md); 6 failed —
external API spending limit (resets 2027-01-01) blocks waves 2–4 this session.
Coordinator continues solo: experiments, synthesis, novelty merging. Nothing
fabricated; see AGENT_LEDGER.md for the worker-by-worker record.

## Wave-1 discoveries by frontier (details in each report)

| Frontier | New mechanisms (top items) | Class |
|---|---|---|
| F2 OS/runtime | Exgen-Malloc (single-thread-specialized allocator, 1.05× over mimalloc, LD_PRELOAD-able → T3-usable); OS tax measured ~1–2% (segment lever only); P/E-hybrid pin-or-variance rule | ACADEMIC/MEASURED |
| F5 ISA | Deferred-fault explicit speculation (Elbrus E2K: the shipped EPIC-descendant; *dual* of speculative-VA→PA; missing affordance for BatchedDependentLoad); wide hardware loop mode (E2K, ~5–15% on loop-heavy segments) | PROVEN-shipped |
| F6 mathematics | Complexity-reduction class was unpriced: CMG/LAMG near-linear Laplacian solvers (orders-of-magnitude vs UMFPACK on Laplacian class); FINUFFT (≥2× over every rival NUFFT, single-threaded); CP/Tucker weight rank-reduction (4–8.5× CPU) | MEASURED in-paper |
| F7 data structures | 2024–26 rank/select wave (Pasta Flat 3.5% overhead; ESA'26 up to 8×) — bitmap/zone-map legs silently used 2012-era design points; metadata-first SIMD hash tables get a *measured-theory anchor* (cache-line layout, not collisions — our layout law rediscovered by all vendors); **search-on-compressed ≠ decompress-in-loop** (PEF/SIMD-EF decoders escape the saturation law's 1.007 verdict — a named carve-out) | MEASURED/ACADEMIC |
| F8 compilers | **ODeSSy super-analysis** (online SMT-proof-gated check deletion + guard-synthesized fast-loop cloning; 1.44–4.01× author-reported) — a *fourth software-side serial-chain lever*; UJOpt (ICS'25) automated the unroll-and-jam half of our E2f flagship transform; SCRIBE (2026) decompile→repair→recompile closes the T3 middle; proof-guided optimization (Lean-verified speedups) as deployable-aggression oracle | ACADEMIC (2025–26) |
| F11 auto-discovery | MLGO production anchor (+1.5%) = learned-heuristic *ceiling* (polish, not mechanism); ComPilot (PACT'25, 2.94× vs Pluto) = automated composition search; SuperCoder (COLM'26, 1.46× vs gcc -O3 at 95%) reverses "superoptimization = toy"; GranLte-class learned cost models as the batch-pass oracle | ACADEMIC |
| F12 alternative | (report written; strict rulings inside) | — |
| S2 Japan | (report written; TRON/FGCS/PIM entries inside) | — |
| S3 Elbrus | E2K deferred-fault + loop mode above; Elbrus-8C 2.62–3.15× behind dual Xeon Gold — hardest datum on wide static scheduling in production silicon | PROVEN-shipped |
| S4 supercomputers | **Monsoon ETS**: dependence matching in memory with presence bits — unbounded window evidence; Cray X-MP **element-granular vector chaining** (register readiness as counter — no modern ISA exposes it); CDC 6600 FU-dependency matrix (hazard state O(FUs)); HEP register-resident full/empty bits; CYBER 205 streams as cp.async prior art (1981!) | PROVEN-shipped (historical) |

## The wave-1 thematic finding

**The biggest misses were software-side and scheduling-side, not memory-side:**
proof-gated aggressive optimization (ODeSSy/proof-guided), automatic batching
(UJOpt/the designed pass), and *ISA affordances for speculation without windows*
(E2K deferred faults; Monsoon ETS; Cray element chaining). Three of these are
2025–26-published and none were in the 105-technique compendium. The serial-chain
wall now has **four** software/ISA levers (was: zero) + three hardware levers.

## Composition implications (to be measured, not assumed)

- Search-on-compressed carve-out (F7) means the saturation law needs a
  representation-aware formulation: the law holds for *latency-hiders at the
  same interface*, but compressed representations that *are* the scan escape it.
- Portfolio sketch (to re-measure): layout+SIMD 5.46× (hash-join class) ×
  ODeSSy-class check elimination (~1.5–4× author-reported, unverified) ×
  allocator/layout stack (~1.2×) — composition-law-compliant T2 estimate rises
  toward **6–9×**, still short of 10× without a demonstrated composed program.

## X2 (measured during wave-1 close)

**Representation switch on BFS: ~5,300×** (edge-list 4,267 ms → CSR 0.8 ms, same
traversal, sink-verified). The largest single-mechanism number of the entire
5-phase campaign. It grounds the algorithmic-multiplier requirement in measured
reality: real code often sits astronomically far from representation-optimal.

## Next cycle (coordinator solo until API limit resets)

1. X2: 4-arm ladder on KV/BFS (tests law transfer beyond hash join).
2. X3: paired-Welch statistics over all raw data (retires medians-only).
3. ODeSSy/UJOpt falsifiers on our kernels (cheap; validates or kills 1.44–4×).
4. E3.0 when the LLVM build completes.
5. Waves 2–4 relaunch after 2027-01-01 (48 workers pending in ledger).
