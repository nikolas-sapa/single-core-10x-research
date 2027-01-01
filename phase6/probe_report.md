# Phase 6 Probe: Speculative Load Address Prediction (2025)

Load Address Prediction (LAP) speculatively predicts the addresses of upcoming loads from observed patterns, letting the core execute past dependent instructions; mispredicts roll back.

Confirmed so far only in Apple Silicon (A15/M2 and later); no confirmed LAP/LVP mechanism in Intel, AMD, Qualcomm, or Ampere cores.

The SLAP attack (with FLOP) exploits LAP on Apple Silicon to leak data across security boundaries — speculative-address techniques carry real side-channel cost.

Revelator (IEEE 2025) reports ~15.3% average speedup for hash-guided speculative address translation under high memory fragmentation in data-intensive workloads.

Prefetcher-side covert channels (Covert Caches: Prefetcher Edition) show address-prediction-adjacent hardware also leaks cross-core information.

Implication for single-core 10x goal: address/value prediction offers mid-teens gains on predictable memory streams, not order-of-magnitude; pairing with software-guided translation (Revelator-style) is the strongest 2025 signal.

Key sources: predictors.fail (SLAP/FLOP), eclecticlight.co (2025-02-25), IEEE 11617816 (Revelator).
