# Instruction Set Architecture: Levers and Traps

## 1. What the ISA can and cannot do

The ISA is an interface, not an engine — its performance value comes from three
mechanisms:

1. **Information transfer** (telling hardware what the software knows: alignment,
   independence, ranges, precision). Example: AVX-512 masked moves remove branchy
   predication chains; SVE's vector-length-agnostic encoding removes recompiles.
2. **Work compaction** (fusing many operations into one: fused multiply-add,
   complex-number ops, string ops, crypto instructions). Reduces fetch/decode/
   schedule/retire work per unit of useful computation.
3. **Memory semantics change** (non-temporal hints, gather/scatter, explicit caches,
   asynchronous loads / "futures").

What the ISA cannot do: create parallelism the program does not have, or hide
DRAM latency it cannot predict. (Itanium's lesson.)

## 2. Vector/SIMD: the largest *proven* single-core lever

- AVX-512 / SVE / NEON give 4–16× per-instruction work vs scalar on numeric code;
  shipping measurements (Li et al. ISPASS 2021 analysis of AVX-512 throughput on Zen 4
  class; published SPECspeed results) show W3-class gains of 2–8× on compiled code,
  larger with intrinsics.
- **Within single-core scope:** vector units are part of the core pipeline. [PROVEN]
- Limiters: not applicable to branchy/pointer code without vectorization; that is a
  compiler/algorithm problem (see compiler.md), not an ISA problem.

## 3. Domain-specific instructions inside the core

- Crypto (AES-NI: >10× vs software AES [PROVEN, Intel manual]), CRC, SHA, bit
  manipulation (BMI), Galois field (GFNI), matrix (AMX tiles on Xeon; SME on ARM).
- Pattern: **each specialization yields 2–10× on its domain** — the strongest evidence
  in the whole study that T1 (workload-specific 10×) is routinely achievable.
- Trap to flag (brief §4D): the line between "core execution unit" and "accelerator."
  Policy: in scope when the unit is issued-to, retired-through, and coherent with the
  core's pipeline (AMX tiles: yes; an off-core NPU: no).

## 4. Explicit latency tolerance in the ISA (novel, under-explored)

- **Asynchronous loads / futures:** e.g., ARM's MTE-adjacent work, CHERI capability
  prefetch forms, and academic proposals (e.g., "explicit data prefetch" ISAs;
  VLIW DSPs' software-pipelined loads) let software express *I will need this later*,
  converting unpredictable latency into schedulable latency.
- Modern CPUs approximate this with software prefetch (PROVEN, used by every tuned
  W3 kernel), but there is no mainstream *completion-bearing* async-load construct.
  A futures ISA + hardware continuation support is a Radical-proposal ingredient.
  [THEORETICAL]
- **SPM (scratchpad) managed by software:** standard in DSPs/GPUs, absent in CPUs.
  Would remove cache-timing unpredictability for hot data. Requires compiler support;
  pairs with W1/W2 wins in some kernels. [THEORETICAL for general-purpose]

## 5. Encoding and decode economics

- Fixed-length (RISC-V/ARM) vs variable (x86): decode cost is solved by µop caches;
  x86's decoded-µop cache has made the historical decode penalty small [PROVEN].
  ISA switching alone buys ~nothing at 10× scale — reject "rewrite to RISC-V for
  speed" as a *performance* claim (it is a business/licensing claim).
- **Instruction fusion** (µops fusion, big-little dispatch fusion in Apple's design):
  compresses dynamic instruction streams 10–30% [DOU-1 class evidence]. Modest but
  composable.

## 6. RISC vs CISC today

The 1990s debate is settled in practice: x86 decodes to RISC-like µops internally;
ARM/RISC-V are clean encodings with vector/predication advantages. **No 10× is
available from encoding choice.** The interesting ISA question for 10× is §4
(latency-tolerant semantics) and §3 (domain compaction), not RISC-vs-CISC.

## 7. Compatibility strategy for our proposals

- Conservative proposal: existing ISA (x86-64 or AArch64) + compiler work. No ISA
  changes.
- Aggressive: add a vector/domain extension pack (AVX-10-class, matrix tiles,
  scatter/gather, software-managed cache control instructions).
- Radical: *dual-ISA* — legacy ISA for compatibility through binary translation
  (Transmeta-proven mechanism) + a new latency-tolerant dataflow ISA for
  performance-critical code. Translation overhead amortized by the structural win;
  precedent: Crusoe (survived), Apple Rosetta 2 (survived, for transition purposes).

## References
HEN-1 ch.1–2 (ISA role); AGNER-1 (µop cache); ISPASS 2021 AVX-512 analysis (Li et al.);
Intel AES-NI whitepaper (2010); ARM SVE whitepaper (2018); AMX (Intel 2021); Apple
Rosetta 2 engineering notes (2020).
