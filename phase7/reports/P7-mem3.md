# P7-mem3 — Memory: load-latency tolerance beyond batching — dependency prediction, value-prediction revival, selective replay, and software vs the store-to-load-forwarding stall

**Worker:** phase-7 frontier specialist, frontier "memory", worker 3 of 6.
**Date:** 2027-01-01. **Output:** this file only.

## Deconfliction header

Grep-verified against `phase6/NOVELTY_DB.md` (master, 4,072 lines), `phase5/NOVELTY_DB.md`,
`phase7/RECONCILIATION.md`, and the sibling reports `P7-mem1.md` (page walks) and
`P7-mem2.md` (DRAM/controller). **Already covered at mechanism level — not re-researched:**

- **Runahead** and its deployable variants (filtering, runahead buffer, abort economics):
  D2E2-2; AVD address-delta prediction during runahead: D2E2-1. Bands already booked
  (runahead 1.4–1.8× W2; AVD +10–15% on pointer-chasing segments on top of runahead).
- **Value-prediction revival 2020s:** D2E5-4 (the exclusion-zone audit) already holds the
  post-2015 measured record — GLSVLSI'24 / Integration'25 (decreasing expected IPC), IEEE
  2025 best-case tuning **4.0% avg IPC**, gate-level pipelining VP-speculation 4.5–23%
  (out-of-domain pointer) — plus the boundary class (Apple LVP shipped; LAP, Constable
  stable-load reuse, silent-store bypass, sentinel loads, Ravenel, Revelator all catalogued).
  Saturation verdict already recorded: no post-2015 mechanism beats ~2.4× (DVR class) on
  serial-chain code without algorithm change. I found no 2027 result that overturns this.
- **The classic memory-dependence-prediction lineage:** D2E3-1 (store sets, Chrysos & Emer
  ISCA'98, "the catalogued phrase with no catalogued paper" — now with the paper:
  SIGARCH CAN / DOI 10.1145/279361.279378), D2E3-2 (color sets, patent pole),
  D2E3-3 (Bloom-filtered disambiguation), D2E3-5 (speculative disambiguation shipped since
  Conroe 2006 → ~1.0× classical headroom), D2E3-7 (checkpoint-recovery costs; selective
  vs squash recovery named as a residual, TACO'04).
- **STLF stalls on in-cache RMW chains:** D3M2-3 (4–5 cycles per dependent RMW iteration,
  memory renaming as the rescue, R2 register accumulation as the fix).
- **Kogge-Stone naming (honest disclosure):** "kogge-stone-style dependency prediction" as
  named in my assignment could **not** be pinned to a distinct primary source. The term
  appears only in secondary/web lore, where it collapses onto the store-set family and
  broadcast/prefix-network LSQ designs (Palacharla-class complexity work; Sethumadhavan
  MICRO'03 — both catalogued, D2E3-1/D2E3-3). I treat it as covered and disclose the
  unpinned name rather than invent a citation.

**Nearest UNCOVERED subtopics claimed and covered by this report:**
(1) the measured 2020s STLF failure taxonomy beyond the RMW entry (wide-load and
multi-store failures, per-vendor, with the Apple/x86 inversion);
(2) compiler-created false STLF conflicts (the vectorizer/struct-copy class) — the
software-visible failure mode of the shipped MDP+STLF machinery, with counters;
(3) 4K/1K aliasing false dependencies (absent from the DB — zero grep hits);
(4) the *growing* MDP accuracy gap on modern wide cores (PHAST HPCA'24) and the
compiler→MDP static-analysis channel (arXiv:2403.08056) — post-dating every MDP entry;
(5) selective replay sharpened into a discount rule rather than a lever.

## Entries

### P7M3-1 — The measured STLF failure taxonomy on 2020s silicon: two x86 stall classes, and the forwarding *floor* differs 5× between x86 and Apple ARM
- **Label:** [MEASURED, third-party microbenchmarks, independently reproduced].
- **Mechanism:** store-to-load forwarding fails when the load is wider than the store or
  only partly overlaps it; the load then waits for the store to reach the cache. Lemire
  (Nov 5, 2026) measured the per-op cycle cost across five current parts (store 8/load 8
  same address / store 8-load 4 at +4 / store 4-load 8 / two stores 4 then load 8):
  Xeon Gold 6548N **1 / 5 / 19 / 20** cycles; Xeon 6975P-C **1 / 5 / 19 / 20**;
  EPYC 9R45 **1 / 7 / 14 / 15**; Graviton 5 **5 / 6 / 5 / 5**; Apple M4 Max **5 / 5 / 5 / 8**.
  Commenter Elias reproduced all four rows and made the decomposition explicit:
  **x86 has two stall classes — partial overlap is cheap (+3.7–5.6 cycles) while a wider
  load is expensive (+17.9–19 cycles); on ARM the "failure" rows equal the forwarding
  floor, i.e. the stall is ~zero.** The floor itself is the inversion nobody in the DB
  had: a matched store→load dependent hop costs **1 cycle on x86** (Zen 2/3 measured 1.00
  by Ertl's apparatus) but **~5 cycles on Apple M4/Graviton 5** — the campaign's in-cache
  load-latency constant (1–2 ns) silently assumes the x86 side of that 5× split.
- **Software fix (the cheapest one in this report):** do the read-modify-write in a
  register (load the word, modify, store back) instead of narrow-store-then-wide-reload;
  compilers may then delete the reload entirely. This is D3M2-3's R2 rule generalized
  from RMW chains to any narrow-write/wide-read idiom (Lemire's `reload_byte` →
  `update_byte`).
- **Novelty vs DB:** D3M2-3 covers the RMW case (4–5 cycles/iteration) only. The
  wide-load vs partial-overlap split, the per-vendor 2026 numbers, and the 1c-vs-5c
  forwarding-floor inversion are new; the floor number directly recalibrates the
  campaign's in-cache chain model per platform.
- **Single-core:** fully (store buffer + LSQ are per-core).
- **Honest expected band:** on x86, **2–19 cycles saved per offending store/load pair** —
  a 1.0–1.4× on segments where such pairs sit on the critical path (interpreter
  dispatch, tagged unions, FIFO pops); ~1.0× on ARM for the width class, and the
  band *reverses* for matched store→load chains (Apple pays 5× the floor). Never
  multiplies with unrelated latencies; it deletes cycles from a bounded stall class.
- **Cheapest falsification experiment (hours):** run Lemire's four-row microbenchmark
  (source linked in the post) on the campaign's M3 rig and on any x86 box; also run
  Ertl's B-config with a 4-byte-store→8-byte-load pair added. Predicted: x86 wide-load
  row ≥14 cycles; Apple rows ≈5 cycles flat. A measured Apple wide-load stall >10 cycles
  would falsify the taxonomy.

### P7M3-2 — Compiler-created false STLF conflicts: the vectorizer/struct-copy class, measured (gcc-15, clang-16, Zen 4) — and the counters that expose it
- **Label:** [MEASURED, practitioner primary sources + vendor manuals + compiler PRs].
- **Mechanism:** the shipped MDP/STLF machinery has a software-visible failure mode that
  is *created by code generation*, not by the algorithm: Zen 4's LS unit forwards
  "**when there is an older store that contains all of the load's bytes**" (AMD Zen 4
  SOG, quoted in zeux.io). A 64-bit load sourcing two separate 32-bit stores therefore
  fails to forward and waits for the stores to hit cache — Chips and Cheese measured the
  end-to-end penalty at **~19 cycles**; zeux measured his full decoder loop at
  9.9 → 13.6 cycles/triangle (gcc-14 → gcc-15), i.e. a **~1.4× slowdown of a hot loop
  from a compiler update alone**, recoverable by *software-side* wide-store synthesis:
  gcc-14 paired the two 32-bit halves in SSE and issued one 64-bit store (+10% over
  clang). AMD µProf's STLF-failure counter (`Bad_Status_2_STLI`) showed **~69 STLF
  interlocks per 1,000 instructions** on the bad build vs ~1 for clang-20 — a
  campaign-usable PMU diagnostic (via `perf -e ls_bad_status2.stli_other` on Linux;
  E-EV2S-adjacent). Apple P-cores **do** source a 64-bit load from two 32-bit
  store-buffer entries (Apple Silicon CPU Optimization Guide), which is why the same
  pattern is harmless on M4 — and why x86-tuned assumptions do not port. LLVM has since
  added an STLF-conflict cost model to the SLP vectorizer (PR #199606: penalty
  **10–13 cycles on Zen 4/5**); clang-16's version of this regression was fixed in
  clang-17. The same class hits union/tagged-value copies (narrow field writes, wide
  128-bit copy load) in high-performance interpreters.
- **Novelty vs DB:** absent — the DB has the RMW stall and the shipping-MDP bounding
  entry, but not the compiler-created multi-store→single-load conflict, the STLI
  counter, or the wide-store-synthesis fix. This is the software half of "memory-
  dependence-prediction failures on modern cores."
- **Single-core:** fully.
- **Honest expected band:** **1.0× to ~1.4×** on affected loops (the zeux case); 0
  where codegen already emits matched-width ops. A diagnostic worth booking fleet-wide
  (one counter), a lever only where the counter fires. No interaction with batch:
  this stall class is latency-per-op, and L7 says probe workloads are miss-throughput-
  bound — expect it to matter only on in-cache, store-forwarding-bound segments.
- **Cheapest falsification experiment (~1 day):** `perf -e ls_bad_status2.stli_other`
  over the campaign's T1/T2 kernels compiled with the local default clang vs gcc; if
  STLI/kilo-instruction < ~5 on all kernels, the class is dormant on our code and the
  entry stays a guardrail.

### P7M3-3 — 4K (and 1K) aliasing: the false-dependence penalty that is pure address spacing, fixable by padding
- **Label:** [MEASURED, practitioner + vendor-documented].
- **Mechanism:** the load/store disambiguation check uses only the low address bits, so
  a store and a load whose addresses differ by exactly 4096 bytes (Intel class;
  penalty ~5 cycles, reissue of the load) or by 1024 bytes (Zen 4/5) are *falsely*
  treated as dependent — a measured **50% L1-bandwidth collapse** in the canonical
  Stack Overflow case (accesses differing by 4096+64 bytes). Fix is pure software:
  non-power-of-two strides or buffer-offset padding so paired hot accesses never sit a
  power-of-two apart.
- **Novelty vs DB:** zero grep hits for "4K alias" across phase4/5/6 — genuinely new.
- **Single-core:** fully.
- **Honest expected band:** **1.0–1.15×** on the rare kernels whose hot store/load
  spacing is a power-of-two multiple; otherwise 0. Guardrail, not a lane — listed
  because it is free to check alongside P7M3-2's counter sweep (VTune/µProf have a
  dedicated 4K-aliasing event).
- **Cheapest falsification experiment (minutes, rider on P7M3-2):** same counter run;
  add the dedicated 4K-alias event; if zero hits on all kernels, close as a checklist
  row.

### P7M3-4 — The MDP accuracy gap is *growing* on wide cores (PHAST, HPCA'24): the shipped-predictor tax is now quantified, and a compiler→MDP hint channel exists
- **Label:** [ACADEMIC, HPCA'24 primary + arXiv primary].
- **Mechanism:** Kim et al., "Effective Context-Sensitive Memory Dependence Prediction"
  (HPCA 2024, DOI 10.1109/HPCA57654.2024.00045): on SPEC CPU 2017 the gap between
  state-of-the-art predictors (NoSQ 19 KB, MDP-TAGE 38.6 KB) and an ideal predictor has
  **grown to up to ~6% on modern wide pipelines** (wider windows raise violation cost);
  PHAST (path + store-distance context, **14.5 KB**) recovers **1.29–5.05% average
  speedup** and cuts MDP mispredictions 62.5–70%. Siblings: "Mini-MDP" (Integration,
  2026) re-opens the accuracy-complexity tradeoff with store-distance; Panayi et al.
  (arXiv:2403.08056) show LLVM static analysis can label provably-independent loads to
  **skip MDP lookups entirely**, removing false dependencies at near-zero hardware cost
  — but it needs the ISA/opcode channel (a compiler-to-silicon contract, structurally
  like Elbrus's speculation bits, the ISA affordance the campaign's compiler track
  already prizes).
- **Novelty vs DB:** D2E3-5 books classical MDP headroom as ~1.0× on a modern reference
  core, with residuals only in the ≥2K-window regime. The 2024–2026 results *quantify*
  the residual (≤6% gap, 1.3–5% recoverable) and add a mechanism (path-sensitivity,
  compiler hints) the DB's 2000s-era MDP entries predate. Not a contradiction — a
  measured sharpening of the DB's bounding entry.
- **Single-core:** fully (per-PC tables, one stream).
- **Honest expected band:** **1.01–1.06×** — single-digit by construction. This is the
  number that bounds E9'-class "the predictor can be fixed" hopes: the entire
  un-harvested MDP pie on a modern core is ~6%, and PHAST already takes most of it in
  hardware. The compiler-hint channel is real but requires a new ISA contract; for
  shipping x86/ARM it is 0×.
- **Cheapest falsification experiment (~1 day):** D2E3-5's own design, now sharpened —
  store-after-load microbench, falsely- vs truly-conflicting dependence at high window
  occupancy, replay counters; if a modern core's measured violation cost × violation
  frequency implies <1% total CPI, the 6% bound is unreachable on our workloads and the
  entry demotes to a bound.

### P7M3-5 — Selective replay: the residual D2E3-5 named, sharpened into a discount rule (with the replay-storm failure mode)
- **Label:** [ACADEMIC, primary PDFs; mechanism incumbent on shipping cores].
- **Mechanism:** when speculation fails, the recovery granularity decides the cost:
  squash-everything replay vs **selective replay that reschedules only instructions
  dependent on the replayed load** (Kim & Lipasti, HPCA 2004 + JILP 2005 "Understanding
  Scheduling Replay Schemes"; way-prediction replay minimization, Alves et al.;
  ISCA'15 cost-effective speculative scheduling). Token- and position-based schemes
  bound the blast radius; the persistent failure mode is the **replay storm** — a
  persistent mis-schedule re-squashes the same dependent chain every cycle, which is
  the real-world signature of a memory-dependence-prediction failure (and of Zen-class
  µop replay under STLF misses, P7M3-2). D2E3-5 already lists "recovery granularity
  (selective vs squash — TACO'04)" as a claimable residual; D2E3-7 prices selective
  checkpoints within 7% of ideal.
- **Novelty vs DB:** the residual was named; the selective-replay scheme family,
  the storm failure mode, and their coupling to P7M3-2's counters are new here.
- **Single-core:** fully.
- **Honest expected band:** **not a standalone multiplier** — a recovery-cost discount
  (enabler) inside CD-EDGE's band, and a diagnostic rule: any measured "load-latency
  anomaly" that persists across input regimes should first be checked for replay
  storms (counters, P7M3-2) before being attributed to the cache hierarchy.
- **Cheapest falsification experiment (hours):** the D2E3-5 falsifier doubles as this:
  inject a falsely-conflicting store→load pair into a wide dependent window and measure
  replay counts; storm signature (unbounded replays at constant input) confirms the
  mechanism is live and priceable.

### P7M3-6 — Closure entry: runahead, value prediction, and the "kogge-stone" name — what this frontier's remaining question marks resolve to
- **Label:** [AUDITED against the DB; no new numbers].
- **Mechanism/finding:** (a) *Runahead* is covered at variant level (D2E2-2) with the
  AVD pointer-delta add-on (D2E2-1); nothing in 2020s literature found here overturns
  the band or adds a software-visible runahead beyond those entries. (b) *Value
  prediction revival 2020s* is closed by D2E5-4 with measured single-digit results
  (best case 4.0% avg IPC, IEEE 2025) and Apple LVP already harvesting part of the
  class; my independent searches surfaced no 2027 result outside that envelope — the
  exclusion zone stands, with the caveat the DB itself records: residual-headroom
  estimates on Apple silicon must treat the value/address side as partially harvested.
  (c) *Kogge-Stone-style dependency prediction*: **no distinct primary source exists
  under that name**; it maps onto the store-set family (D2E3-1, now with the paper's
  DOI) and prefix-network LSQ complexity work (D2E3-3). The honest resolution is that
  the assignment's fifth mechanism was a naming ghost. Dropped as unverifiable —
  disclosed rather than cited-to-secondary-lore.
- **Single-core:** n/a (closure).
- **Band:** 0× new; re-affirms D2E5-4's saturation verdict for this frontier's slice.

## Dropped (could not verify — disclosed, not logged as entries)

- The "kogge-stone" memory-dependence predictor as a *distinct* mechanism (no primary
  source found in four searches; web sources collapse it into store sets).
- Any measured end-to-end single-core speedup >~5% from MDP improvements on shipping
  silicon — nothing found; the 6% PHAST gap is the only quantified bound.
- The often-cited "`std::vector::push_back` false-dependency stall" as a specific
  reproducible instance: web discussion exists but no primary measurement pinned
  beyond the generic class; P7M3-2's meshoptimizer case is the verified instance of
  the same class, so the unverified anecdote is dropped.
- Apple's exact STLF mechanism (no performance counters exposed, per zeux.io; the
  Apple-guide quote is the only evidence) — mechanism flagged plausible, not measured.

## Cross-links into the campaign

- **D3M2-3 / R2 / Law-3:** P7M3-1's register-side fix is R2's rule generalized; the
  falsifier (Ertl B/B1 + wide-load row) also yields the campaign's missing
  store-forwarding constant, per platform.
- **L7 regime law:** all four software levers here are in-cache, latency-per-op
  effects; L7 predicts ~0× on DRAM-regime probe workloads — book these as T2-segment
  hygiene, never as latency-lane multipliers.
- **E-EV2S (delay-injection slack probe):** P7M3-2's STLI counter and P7M3-5's replay
  counts ride the same measurement session on Linux; on this Mac they are
  environment-blocked like EV-2.
- **E9' (serial-chain endgame):** P7M3-4 tightens the bounding move — the MDP slice of
  any residual-headroom estimate is now ≤6% and mostly taken (PHAST); with the value
  side already booked harvested (D2E5-4), the serial-chain endgame must find its
  multiplier in the algorithm lane, not in order/value prediction.
- **T3 pipeline (DBT-as-optimizer):** P7M3-2's wide-store synthesis is exactly the
  class of rewrite a binary optimizer can apply without source; a candidate pass for
  the ODeSSy-class list.

## TOP-3 ranked findings for the 10×-single-core question

1. **P7M3-2 — Compiler-created false STLF conflicts, with a counter and a 1-day
   falsifier.** The only finding here that moves a hot loop by a measured ~1.4× via a
   software-visible fix (wide-store synthesis), plus a cheap PMU diagnostic (STLI/1kI)
   that can sweep every campaign kernel. Credible single-core software win — bounded,
   real, and actionable now.
2. **P7M3-1 — The STLF failure taxonomy and the 5× forwarding-floor inversion
   (x86 1c vs Apple ~5c).** Recalibrates the campaign's in-cache chain constant per
   platform and adds the 19-cycle wide-load stall class with a register-side fix;
   hours to verify on our own rig.
3. **P7M3-4 — The MDP residual is quantified at ≤6% and largely taken (PHAST HPCA'24).**
   The decisive negative for this frontier: hardware order-prediction improvement is a
   single-digit pie, the compiler-hint channel needs a new ISA contract, and combined
   with the closed value-prediction zone it confirms the 10× question will not be
   answered by latency-tolerance machinery — consistent with the campaign's algorithm-
   first verdict.

**Frontier verdict:** everything in this frontier's question that could be a software-
visible win is percent-level hygiene (1.0–1.4× on narrow loop classes, 2–3× already
booked for RMW chains via D3M2-3/R2) or a bound (≤6% MDP, single-digit VP). No credible
single-core multi-× lives here; the frontier's value to the 10× question is (a) three
cheap diagnostics that keep false negatives out of the latency lane, and (b) two more
confirmed closure walls around the serial-chain endgame.
