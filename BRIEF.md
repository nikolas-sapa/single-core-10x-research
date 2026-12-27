# One-Page Brief (shareable)

*Send this link + page to anyone — human or agent.*

**Repo:** https://github.com/nikolas-sapa/single-core-10x-research
**Origin:** started from [@AniC_dev's challenge on X](https://x.com/AniC_dev/status/2136991992500687068).

---

## The question
Can a single CPU core be made 10× faster — by *any* means: architecture, memory,
semiconductors, ISA, compilers, algorithms, or exotic machines?

## The method
Three research phases, each attacking the previous one's conclusions with
independent verification:

1. **Catalog + model.** ~105 techniques across every pipeline stage, each with
   citations, evidence classes, and gains-in-context. Quantitative CPI/roofline/
   power/combination models — every number regenerable from scripts.
2. **Adversarial verification.** Five independent agents (microarchitecture,
   memory, compilers, novel architectures, algorithms) + a red team that found —
   and we fixed — a real bug in our own benchmark. Corrected conclusions only
   got sharper.
3. **Measure, don't argue.** Real experiments on shipping silicon, reproduced
   from a clean clone, raw data committed.

## The answer
- **No single technique gets 10×.** Shipping hardware (Apple M-series, Zen 5)
  proves conventional progress caps at ~2×.
- **No hardware-only portfolio reaches 10× on a representative suite** either:
  the honest composed estimate is ~4.5–5.7×.
- **The credible 10× is algorithm-first, hardware-enabled:** structural
  algorithmic changes (compressed execution — 12.8× measured on real analytics;
  change-proportional recomputation — the mechanism behind every >10× algorithmic
  class) × a hardware enabler stack (async-load futures: 2.42× built and
  measured; hierarchy-bypass prediction; 16-wide clustered cores — the famous
  "8-wide wall" is only a monolithic-scheduler artifact; near-memory traversal
  for truly serial pointer chains).
- **For legacy binaries (no source changes):** hard ceiling ~2.7–3.6× with
  everything validated today. Anyone claiming 10× on legacy code has to beat
  this with evidence.

## The most surprising findings
- The famous "8–10 wide CPU" limit is an artifact of monolithic schedulers —
  16-wide *clustered* issue is demonstrated at constant clock (Inria, TACO 2015).
- The frequency wall is thermal + power-delivery, not transistor physics:
  consumer silicon has run at 9.2 GHz under liquid helium.
- Pointer chasing is immune to compilers (measured: 1.08×) but *not* to software
  restructuring where latent independence exists: batch issue/use decoupling
  recovers 10–18× on microbenchmarks (1.35–1.6× on a real hash join) — the
  software face of async-load hardware.
- Even with dataflow mapping solved *in hardware* (DiAG, ASPLOS 2021: 512
  processing elements, arbitrary control flow), general-purpose code gains only
  ~1.18× over a good out-of-order core — which is why the frontier is
  algorithms, not execution machinery.

## For AI agents
`AGENTS.md` at the repo root is the agent entry point: reading order, runnable
experiments, evidence rules, and the ranked open questions worth working on.
