# P7-ua4 — Execution-window scaling alternatives: kilo-instruction processors, slice processors, dependence-based scheduling (2000–2026)

**Worker:** P7-ua4 (Phase 7, frontier-specialist wave, microarchitecture frontier, worker 4 of 6).
**Date:** 2027-01-01.
**Scope:** the execution-window-scaling research lineage — kilo-instruction processors
(KIP/CPR/CFP/SLIQ/D-KIP), slice processors (Zilles–Sohi speculative slices, MSSP),
dependence-based scheduling (Palacharla's complexity wall, dataflow prescheduling) —
why none of it shipped, what shipping silicon did instead, and whether the
window-scaling literature itself leaves any credible 2026 path to 2×+ IPC on
irregular code. Single-core purity maintained: every mechanism is per-core unless
explicitly flagged (one entry is not, and is flagged).

---

## DECONFLICTION HEADER

**Read before writing:** `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (Division-2
sections in full: D2E-1…5, D2E2-1…9, D2E3-1…7, D2E4-1…2, D2E5-4/5, D11C-5,
D3M-1/2, D9H-1…6), `phase7/RECONCILIATION.md`, sibling reports `P7-ua1.md`
(branch prediction), `P7-ua2.md` (front end / width / shipped-silicon
dissections), `P7-ua3.md` (speculation: MDP, value prediction, runahead).

**Already in the DB — NOT re-logged here, only cross-referenced:**

| Existing entry | Content | Relation to this report |
|---|---|---|
| D2E-1 | Trace processors (MICRO 1999) catalogue entry | commit-side prior art; not re-researched |
| D2E-2 | WaveScalar: single-thread ≈1.0× null result | the third independent "OoO absorbs the ILP" confirmation; cited, not re-litigated |
| D2E-3 | CD-EDGE + the kilo-window band (1.5–1.9× latency-hiding, 1.0–1.3× over batched code) | my P7U4-1 supplies the primary limit-study numbers that entry's band was derived from indirectly |
| D2E-4 | TRIPS whole-block flush cost | EDGE pole; not re-researched |
| D2E-5 / D2E3-7 | CPROB lineage; CPR's four priced sensitivities (128-entry scheduling window ≈ ideal; selective checkpoints within 7% of ideal; SQ ≥128; register reclamation) | my P7U4-1/P7U4-2 add what those entries do not have: the *ceiling* numbers (55% limit study; TACO'04 +250%/+50%; ROB-full 72/87%) and the shipping-silicon convergence |
| D2E4-1 | Kilo-window capacity curves (Lebeck WIB 128→2048: 1024 captures most of the value) | my P7U4-2 adds the *conventional-window comparator* (35/140/103%) that entry lacks, and the shipping-ROB timeline |
| D2E4-2 | Profligate: the kilo-window paid for with extra cores | the same death mechanism my P7U4-3 documents for MSSP; cross-referenced |
| D11C-5 | Data-flow prescheduling (HPCA'01) as uncatalogued ancestor, +2–6% band | I add only the access-status disclosure (primary closed) — no new numbers |
| D2E2-5, D2E3-6 | iCFP; Apple's shipping runahead/SLICC-class behavior | the "what actually shipped from this lineage" lane; ua3's U3-entries cover the runahead side |
| D2E3-5, P7U3-1 | MDP shipped value (4–14% by subtraction) | the one window-adjacent mechanism that DID ship; boundary cross-referenced |
| Salverda & Zilles WDDD 2007 entry | lane-scheduler loss ≈30%, modern-µarch-corrected to ~11% | the baseline-sensitivity discount applied to every number in this report |

**Dropped for non-verifiability (per rules):**
1. **Michaud & Seznec, "Data-Flow Prescheduling for Large Instruction Windows"
   (HPCA 2001): the primary PDF is closed-access** (IRISA returns 403; IEEE
   paywall; no open mirror found; Semantic Scholar marks it CLOSED). Only its
   mechanism is confirmable from secondary sources; **no numbers from it are
   booked here** — D11C-5's +2–6% band stands as the DB's existing (unverified
   by me) figure.
2. The search-synthesis claim of an "Apple M1 ~2300-entry ROB" — contradicted
   by the measured value (630, Ertl's robsize measurements, consistent with
   Dougall Johnson's dissection); dropped as a blog-artifact (likely counts all
   pipeline queues, not the retirement window).
3. The search-synthesis claim that there is a "renewed research interest in
   2025–2026 in checkpoint processing / large windows" — every source the search
   engine offered for it was a 2001–2004 paper; the HPCA 2025/2026 programs
   surfaced no CPU-window revival paper in my searches. The "revival" is an
   artifact of search-engine recency bias; dropped. The absence itself is
   recorded as a (weak, disclosed) negative-space datum in P7U4-4.
4. The exact IEEE Micro 2005 KIP paper (Srinivasan et al.) remained behind the
   paywall; its content is triangulated through two primary sources I did read
   (CPR MICRO'03 by the same Intel group; Pericàs et al. HPCA'06, which
   implements and measures KIP's SLIQ design as its baseline). No number is
   attributed to the 2005 paper itself.
5. The search engine's attribution of Lebeck's WIB numbers (20/84/50%) to the
   KIP paper — a conflation; the numbers belong to Lebeck et al., ISCA 2002,
   and are booked from the primary.

**Search log:** 10 successful web searches (3 HTTP-429s, retried after backoff)
+ 7 primary documents fetched and read locally (Pericàs et al. HPCA'06
"D-KIP"; Akkary/Rajwar/Srinivasan CPR MICRO'03 + IEEE Micro'03 summary;
Cristal et al. TACO'04 "Toward Kilo-instruction Processors"; Lebeck et al.
ISCA'02 WIB; Zilles & Sohi ISCA'01 "Execution-based Prediction Using
Speculative Slices"; Zilles & Sohi MICRO'02 "Master/Slave Speculative
Parallelization"; Hasnat/Heirman/Akram IEEE CAL 2025 "MLP Stacks") + Anton
Ertl's measured ROB-size tables (robsize, complang.tuwien.ac.at). All
quantitative claims below come from those primaries or from the DB.

---

## THE PICTURE IN ONE PARAGRAPH

The window-scaling lineage of 2000–2006 was not wrong about the prize — its own
limit studies measured it — and reading those limit studies together is the
finding: **a perfect, free, infinitely-fast kilo-instruction window buys +250% on
SPECfp and only +50% on SPECint at an absurd 1000-cycle memory latency**
(Cristal et al., TACO 2004), **≤55% on SPEC with every mechanism idealized
including perfect memory disambiguation** (Akkary/Rajwar/Srinivasan, MICRO'03),
and **+35% integer / +103% Olden for a conventional 2048-entry window over a
32-entry one** (Lebeck et al., ISCA'02). Every engineering proposal in the
lineage — CPR's checkpointed commit, WIB/SLIQ/SDB holding buffers, D-KIP's
decoupled in-order memory pipe, dataflow prescheduling — converged on the same
shape: **keep the wakeup-select scheduler small (128–256 entries), put the
thousands of waiting instructions in a dumb FIFO, and never throw work away on
a miss**. None shipped as such, for four converging reasons: the power wall
killed the single-thread race (2004–05) exactly when the designs matured; the
big gains lived in FP/regular code where SIMD+prefetch was cheaper; the
integer/pointer-chasing gains were capped near 50% *even idealized*; and the
memory wall was dodged by caches, prefetch engines, and MLP instead. What
shipping silicon actually built is the lineage's weakest possible incarnation —
ROBs grew 224 (Skylake '15) → 512 (Golden Cove '21) → 576 (Lion Cove '24,
Zen 6 '26) → 630 (Firestorm '20) while schedulers stayed small, exactly as CPR
predicted — plus the one window-adjacent mechanism that survived: memory-order
speculation (P7U3-1's 4–14%). The slice-processor branch (Zilles–Sohi) died
differently: its software needed either hand-written slices (doesn't scale) or
extra cores (MSSP: 1.25 harmonic-mean on an 8-processor CMP) — and its modern
descendants are software, where the campaign already measured the strong form
(batching = a hand-written slice: 11.6–18.2×). **The 2026 verdict the literature
itself forces: there is no credible 2×+ IPC path to be had from window hardware
on irregular code — the ceiling is ~1.5× even when the window is free — and the
only residual hardware lever left in this whole literature is the one case all
three limit studies name and no shipping core fixes: not squashing the window on
a mispredict caused by uncached data (checkpointed partial rollback, measured
within 7% of ideal, bounded well under 10% on real code).**

---

## ENTRIES

### P7U4-1 — The three limit studies, read together: a FREE kilo-window buys ~1.5× on integer code and no more, even at 1000-cycle latency

- **Staged by:** P7-ua4. **Label:** [ACADEMIC, primary reads ×3, mutually consistent]. **Tier:** the ceiling that bounds every window-scaling claim in the DB, including CD-EDGE's.
- **Mechanism:** three independent groups measured the same ceiling with three different idealization protocols:
  - **Cristal, Santana, Valero, Martínez, "Toward Kilo-instruction Processors" (TACO 2004):** raising supported in-flight instructions from 128 to 4096 at a 1000-cycle memory latency recovers **+250% (3.5×) on SPECfp** — approaching the perfect-memory configuration — but only **+50% (1.5×) on SPECint**, limited by "hard-to-predict branches and pointer chains." The mechanism of the loss at 128: the ROB is full **72% (int) / 87% (fp)** of the time, blocking fetch. Their full KIP design (selective checkpointing, out-of-order commit, multilevel queues, late-allocate/early-release registers, early LSQ release) then reaches **~2× over a 128-entry baseline that already has an aggressive stride prefetcher at ≥500-cycle latency**, with per-benchmark spread from **0× (172.mgrid) to 10× (189.lucas)** — the spread is the memory-behavior spread, not a general multiplier.
  - **Akkary, Rajwar, Srinivasan, "Checkpoint Processing and Recovery" (MICRO 2003):** idealizing all four blocking mechanisms (scheduling window, store queue, register file, misprediction recovery) **plus perfect memory disambiguation**, windows of 2048 entries yield **up to 55%** over the 128-entry baseline on SPEC2000 — the same ~1.5× integer ceiling, from Intel's own lab.
  - **Lebeck, Koppanalil, Li, Patwardhan, Rotenberg (ISCA 2002):** a conventional 2048-entry window on an 8-wide core gives **+35% (SPECint) / +140% (SPECfp) / +103% (Olden)** over a 32-entry window, ignoring clock effects — and the effect **plateaus at ~2K entries** because "during a 250-cycle memory latency 2000 instructions can be fetched"; beyond that the window is not the binding constraint, the dependence graph is.
- **Why this is the number that answers the assignment:** the kilo-instruction literature's *own best case* — perfect disambiguation, idealized recovery, free silicon, 5–8× worse memory latency than real DRAM — is ~1.5× on irregular/integer code. No amount of 2000s engineering cleverness (checkpointing, slice buffers, decoupling, prescheduling) can exceed the limit its proponents measured; every shipped-gain claim in the lineage (CFP's 1.17× overall, D-KIP's FP wins) sits under it.
- **Novelty vs DB:** D2E4-1 catalogued the capacity *curves* (where 1024 saturates); D2E3-7 the four *sensitivities*. Neither books the **integer-side limit numbers, the ROB-full utilization (72/87%), or the conventional-window comparator (35/140/103%)** — the three numbers that convert the lineage from "interesting failure" into a quantitative ceiling for the campaign's 10× question.
- **Single-core:** exact — every number above is a single-thread OoO core.
- **Honest band:** window-scaling hardware on irregular code: **1.0–1.5×, ceiling included**, at latencies (100–1000 cycles) worse than real DRAM. At real ~110 ns/hop DRAM with modern 630-entry windows, the remaining window headroom is the residual between today's ~600 and the ~2K saturation point — bounded by the same curves, single-digit percent on integer code (Lebeck's curve shape: most of the integer gain is already realized by ~256–512 entries).
- **Cheapest falsification (1 day, ChampSim):** replay the TACO'04 limit protocol on the campaign's three kernels (chained-hash, BFS, hash-join): 128 vs 2048 vs 4096 in-flight, perfect disambiguation, 110 ns DRAM. Kill this entry's generalization if any kernel shows >1.6×; expected: hash/BFS kernels flat (they are miss-throughput-bound per the L7 regime law, not latency-bound), chained-kernel ≤1.5×.

### P7U4-2 — Every proposal converged on the same shape (small smart scheduler + big dumb FIFO + never discard work), and shipping silicon confirms the prediction — by building the weakest version of it

- **Staged by:** P7-ua4. **Label:** [ACADEMIC, primary reads + MEASURED third-party silicon]. **Tier:** the "what replaced them" answer, with the timeline.
- **Mechanism:** five independent designs, three research groups, one shape:
  - **CPR (MICRO'03):** a 128–256-entry *scheduling* window achieves nearly the performance of a 2048-entry scheduling window; "building bigger schedulers is not necessary to fully exploit large instruction windows" — only a small number of instructions in a large window wait on a miss at any instant.
  - **WIB (ISCA'02):** 32-entry issue queue + 2048-entry *Waiting Instruction Buffer* (FIFO-class, banked); dependence chains on a miss are evicted wholesale and reinserted on wakeup; only select logic needed, not wakeup-select, inside the WIB. Captures 20/84/50% of the conventional-window gains (35/140/103%).
  - **KIP's SLIQ (Intel, per HPCA'06 re-implementation):** 64-entry pseudo-ROB + 1024-entry out-of-order Slow-Lane Instruction Queue.
  - **CFP (ASPLOS'04):** Slice Data Buffer — a FIFO holding long-latency-op slices, checkpointed in and out; overall speedup **1.17×** over the base processor (figure as indexed from the primary; the ASPLOS PDF was not retrievable this session — flagged per rules).
  - **D-KIP (HPCA'06):** two 2048-entry FIFO long-latency instruction buffers + an **in-order** memory processor handling ~5% of instructions; matches an aggressive 768-entry-ROB design on SPECfp "with no out-of-order structure larger than 40 entries."
  - The shared insight (D-KIP names it *execution locality*): instructions divide cleanly into short-latency (need OoO scheduling, few of them at any instant) and long-latency (need only buffering, most of them) — so the expensive CAM need never grow.
- **What shipping silicon did (measured, Ertl's robsize table):** ROB entries — Skylake 224 (2015) → Sunny Cove 352 (2019) → Golden Cove 512 (2021) → **Lion Cove 576 (2024)** → Zen 4 320 (2022) → Zen 5 448 (2024) → Zen 6 576 (2026) → **Apple Firestorm 630 (2020, still the leader)**; Zen 6c 640 (2026). A ~2.6× ROB growth in a decade — while **no shipping core has a wakeup-select scheduler remotely near 1000 entries**, exactly as CPR predicted, and none adopted checkpoint-commit, WIBs, or slice buffers. Industry implemented the lineage's *insight* (small scheduler suffices) and refused its *machinery* (novel commit/recovery/buffering structures), buying the rest of the window with a dumb in-order ROB, bigger caches, more MSHRs, and prefetch engines. The one lineage mechanism that did ship inside this envelope is memory-order speculation (P7U3-1: worth 4–14% by subtraction) — a scheduler-resident mechanism, not a window restructuring.
- **Novelty vs DB:** D2E4-1 has the capacity curves; D2E3-7 the sensitivities; neither has the **cross-design convergence statement nor the measured shipping-ROB timeline** (224→630) that turns "what replaced them" from a narrative into data.
- **Single-core:** exact.
- **Honest band:** not a performance entry; a design-law entry. Its actionable content: any future proposal that grows the *scheduling* CAM (rather than the holding buffer) is fighting shipping silicon's 20-year consensus and Palacharla's O(W²) wall simultaneously; any proposal that only grows the holding buffer is competing against $-cheap DRAM-side fixes (bigger caches, prefetch) that already absorbed most of the demand.
- **Cheapest falsifier:** none (synthesis entry); its falsifier is P7U4-1's.

### P7U4-3 — The slice-processor lineage died of a division of labor it could not automate: hand-built slices don't scale, automated ones need cores

- **Staged by:** P7-ua4. **Label:** [ACADEMIC, primary reads ×2]. **Tier:** negative-space entry; absent from the DB entirely (grep-verified: no MSSP/Zilles-slice entry exists).
- **Mechanism:** Zilles & Sohi's slice line attacks the same long-latency problem from the *software* side:
  - **Speculative slices (ISCA 2001):** small code fragments that compute (approximately) the values of "problem instructions" — the few static instructions causing most cache misses and mispredictions — and run as helper threads on an SMT core, prefetching and pre-predicting. Measured: speedups **1%–43%** over an aggressive baseline, with slices hand-constructed per benchmark; slices emit a prefetch or prediction every **2–4 dynamic slice instructions**, and slice-generated branch predictions exceed **99% accuracy**. The restriction to a handful of hand-built slices per benchmark is the method's stated shape — it is a demonstration that the *victim instructions are few and stable*, not a general mechanism.
  - **MSSP (MICRO 2002):** the automation attempt — a "master" runs an *approximate* program (a software value predictor with no correctness obligation) and offloads verification to "slave" cores that validate inductively, task by task. On SPECint2000 with an automated "distiller": speedups **negligible (gzip) to 1.70× (gcc, vortex), harmonic mean 1.25 — on an eight-processor CMP**, with performance explicitly "largely determined by the effectiveness of distillation," which the authors flag as the bottleneck. **Single-core purity: violated by construction** — MSSP pays for the kilo-window's prize with cores (the same move Wisconsin's Profligate made, D2E4-2); flagged, not staged.
- **Why it died (mechanism chain, each step evidenced):** (1) the hand-built version proved the value but not a *product* — per-benchmark hand slicing is exactly the "manual, does-not-scale" cost the industry never accepted; (2) the automated version needed either a compiler that could distill arbitrary code (never achieved — the authors' own stated limitation) or spare cores (denied by the power wall); (3) its hardware twin — runahead execution — achieves the prefetch half with no compiler at all (ua3's lane: shipped nowhere, revived only as prefetch-daemons, max()-redundant with software batching); (4) its true descendants are the software ones: a hand-written batched kernel **is** a speculative slice with a 100%-accurate "prediction" — and the campaign measured that form at **11.6×/13.8×/18.2× (1/4/16 MB tables), 14.8× at true DRAM** [MEASURED], i.e., the slice idea's value migrated entirely into the software lane where the correctness-verification machinery is unnecessary because the approximation was replaced by an exact algorithm.
- **Novelty vs DB:** the only DB trace of this lineage is Salverda & Zilles' WDDD 2007 scheduler study (D2E-lane entry) — the slice papers themselves (ISCA'01, MICRO'02) are absent. This entry closes the gap and connects it to the campaign's core thesis: **the 2000s asked "how much hardware to verify speculative slices"; the 2020s answer is "zero — make the slice exact."**
- **Single-core:** slices-on-SMT is single-core-legal (SMT shares one core's resources); MSSP is not (flagged above).
- **Honest band:** as hardware, 1.0–1.4× on the subset of code with exploitable problem instructions (1–43% measured, hand-built, SMT-context cost included); as software, superseded by the measured batching numbers above — no marginal hardware claim booked.
- **Cheapest falsification (2 days):** hand-write a speculative slice (precompute + prefetch the next hash-bucket pointer chain) for the campaign's chained kernel, run it as an SMT sibling thread on the reference machine, and compare against the software-batched kernel. Expected: slice ≤ batch by an order of magnitude (it only prefetches; batch removes work). Any result where the slice beats batching would falsify the "value migrated to software" claim.

### P7U4-4 — Dependence-based scheduling: one proven wall (Palacharla), one unmeasured ancestor (Michaud–Seznec), and no 2026 revival

- **Staged by:** P7-ua4. **Label:** [ACADEMIC for Palacharla-line; NEGATIVE-SPACE (search-based, weak — disclosed) for the 2026 status]. **Tier:** context for D2E-3/CD-EDGE and D11C-5.
- **Mechanism:** "dependence-based scheduling" in this literature means scheduling by the data-dependence graph rather than by age/CAM-broadcast. Three facts frame it:
  - **The wall (Palacharla, 1990s, cited by every paper above):** wakeup-select is O(W²) in the window width W — the CAM broadcast that must find ready instructions each cycle is the reason a monolithic 4K scheduler was never buildable at 2000s clocks, and the reason every design in P7U4-2 routes *around* the scheduler instead of scaling it. EDGE/TRIPS (direct-target delivery) and CRIB/DiAG (register-lane tags) are the two systematic attempts to delete the CAM; the DB already holds their verdicts (TRIPS 0.6× compiled; DiAG 1.18×; WaveScalar 1.0× single-thread — three independent confirmations that removing the scheduler's cost does not create new ILP on serial code).
  - **The unmeasured ancestor (Michaud & Seznec, HPCA 2001):** preschedule instructions into dataflow order *before* a small issue buffer — the same "small smart + big dumb" shape. Already catalogued as D11C-5's ancestor with a +2–6% band; **its primary is closed-access (403 on IRISA, IEEE paywalled) — I verified the mechanism but booked no numbers**, per the dropped-claims rule.
  - **The 2026 status (weak evidence, disclosed):** targeted searches of HPCA 2025/2026 and recent-program surfaces surfaced **no CPU instruction-window or dependence-scheduling revival paper**; the search engine repeatedly re-surfaced the 2001 paper mislabeled as current. Absence-from-search is weak evidence and this entry claims only that: the academic line is dormant, with the field's scheduling energy having moved to GPUs (GhOST, ISCA'24 — outside this campaign's constraint) and ML schedulers (D11C-5's +2–6% band, D2E2-7 discount applies).
- **Novelty vs DB:** Palacharla is cited inside D2E-3's evidence line but the wall itself, the dormancy status, and the access-status disclosure are not recorded anywhere.
- **Single-core:** exact for the CPU-side claims.
- **Honest band:** no performance claim; the dormant-status datum lowers the prior on any "the literature will hand us a scheduler breakthrough" assumption in Phase-8 planning. CD-EDGE's band (1.5–1.9× latent / 1.0–1.3× over batched code) is unaffected — it never depended on scheduling advances, only on commit/recovery, which P7U4-6 prices.
- **Cheapest falsifier:** a single DBLP/ACM DL query for "instruction window" + 2024–2026 venue filters, archived; if a credible CPU-window revival paper surfaces, upgrade this entry from negative-space to a scan entry.

### P7U4-5 — Why none of it shipped: four independent kill mechanisms, each separately checkable

- **Staged by:** P7-ua4. **Label:** [MODEL, built from [MEASURED]+[ACADEMIC] parts]. **Tier:** the assignment's central "why" question.
- **The four kills, in causal order:**
  1. **Timing (external):** the single-thread performance race — the only market that pays for a 2–4× IPC window — ended in 2004–05 when Dennard scaling broke, precisely as KIP/CFP/WIB matured. Hennessy & Patterson's Turing-lecture account dates the end of the ILP era to 2004–05 and the pivot to multicore [ACADEMIC, well-documented]. A 15–25% die-area/power premium for kilo-window machinery could only be justified by single-thread wins the market had stopped buying; Sun Rock — the one commercial attempt at the adjacent runahead/checkpoint ideas — was cancelled in 2009 (D2E3/ua3 lineage), and Intel's own KIP authors shipped TSX and SMT research instead (Rajwar's publication record, verified this session).
  2. **The gains were where the money wasn't (measured, P7U4-1):** the large wins (+84% to +250%) were SPECfp/regular-loop code — where SIMD, unrolling, and prefetch deliver the same overlap far more cheaply (the campaign's own layout-unlocks-SIMD result is the software form of this). The wins on the code that actually needed help — irregular integer — were capped at ~+50% even with a free 4K window.
  3. **The memory wall was dodged, not fought (measured):** caches grew (L2 1 MB → tens of MB, 3D-stacked caches), prefetch engines proliferated (ua3's lane), MSHR/MLP capacity grew — each attack cheaper than restructuring the core's commit path. The 2000s fear of 1000-cycle latencies was partly an artifact of modeling DRAM latency in *processor cycles at projected clock rates*; real systems bought latency down with cache instead.
  4. **Verification/complexity tax (academic, D2E3-7's four sensitivities + Salverda-Zilles' 30%-correction):** every novel commit/recovery/buffering scheme added new failure modes (checkpoint allocation, store ordering across checkpoints, register-lifetime tracking) to the single most verification-sensitive part of a CPU — against a legacy-ISA market where a bug in commit is a recall. The designs that survived are exactly the ones that add no new correctness state: bigger dumb ROBs, prefetchers, MDP (a small predictor with cheap validation — P7U3-1).
- **Novelty vs DB:** the DB holds the pieces (Rock cancellation, TRIPS post-mortem, Profligate, the sensitivity analyses) but no synthesis of *why the whole family* failed commercially. This entry is that synthesis, with each leg independently falsifiable.
- **Single-core:** exact — the tragedy of this literature is that its mechanisms were single-core-correct and still lost.
- **Honest band:** no performance claim.
- **Cheapest falsifier:** none as a whole; each leg's falsifier is its source entry's.

### P7U4-6 — The 2026 verdict the window literature forces: no 2×+ hardware path on irregular code; one residual lever, bounded under 10% — and it is the campaign's own software answer that the literature points to

- **Staged by:** P7-ua4. **Label:** [MODEL on [ACADEMIC]+[MEASURED] evidence]. **Tier:** the assignment's final question, answered negatively with one bounded exception.
- **The chain of constraints, each measured:**
  1. A free, idealized kilo-window: ≤1.5× on integer/irregular code even at 1000-cycle latency (P7U4-1) — **this alone caps every window-hardware proposal below 2×** on the code class the campaign cares about.
  2. The residual mechanisms that attack the *remaining* dependency chain are dead or max()-redundant: value prediction died on recovery arithmetic (P7U3-2), runahead shipped nowhere and survives only as prefetch (ua3), and per the saturation-cancellation law a kilo-window × software-batching composes at max(), not product (D2E-3's own band: 1.0–1.3× over batched code).
  3. On the campaign's probe-class workloads the L7 regime law says the binding constraint is miss *throughput*, not latency — window size is not even the relevant axis there; MSHR/MLP capacity is, and that is a memory-system spend, not a window spend (MLP-stack methodology, CAL 2025, provides the modern measurement frame for this split).
  4. **The one residual hardware lever with a measured antecedent and no shipping implementation:** the case all three limit studies name as the integer killer — *branch mispredictions that depend on uncached data*, which today squashes the entire (up to 630-entry, ~330-cycle) window (P7U3-1's window-depth datum). CPR's selective checkpointing recovers from mispredicts within **7% of ideal** with ~8 checkpoints — i.e., a partial-rollback mechanism that re-executes only the wrong-path slice instead of the whole window. No shipping core implements selective checkpoint-commit (they all squash). Its value on real code is bounded by misprediction frequency × recovered-window fraction: with modern predictors at single-digit MPKI (ua1's floor results) and our kernels' branch density, the honest expectation is **low single digits of percent — under 10%**, not a multiplier.
- **What the literature instead points to — and this is the striking convergence:** every mechanism the window-scaling school proposed as *hardware* has a strictly better *software* form in the campaign's portfolio: the WIB/SLIQ/SDB holding buffer = software batching (measured 11.6–18.2× vs the hardware designs' simulated 1.2–1.5× on the same problem class); the speculative slice = the exact batched kernel (P7U4-3); the "execution locality" split = the compiler's latency-classification pass (BatchedDependentLoad, designed); the kilo-window's MLP goal = more outstanding software-issued accesses (E-law2x). The window-scaling literature, read to its end, is an argument **for** the campaign's thesis: the window was never the right place to solve irregular-code latency; the instruction stream's *shape* was.
- **Novelty vs DB:** this is the first entry that assembles the window literature's own limit numbers into a direct answer to "is there a 2026 hardware path to 2×+ on irregular code" — the answer the campaign needs before spending any Phase-8 effort on window-shaped hardware proposals (CD-EDGE's T2 band is unaffected; its T3 band survives precisely because it needs no recompilation, not because it beats batched software).
- **Single-core:** exact.
- **Honest band:** window-hardware residual on irregular code in 2026: **1.0× (nothing ships) to 1.1× (selective checkpoint-commit, optimistic)**; the 2×+ multiplier on irregular code exists only in the software/algorithm lanes, where the campaign has already measured it (11.6–18.2× batch; 4.58× work-deletion; 5,300× representation).
- **Cheapest falsification (1 day, rides E-EV2S):** on the reference machine, measure the fraction of stalled cycles attributable to window-flush after *memory-dependent* mispredictions (branch-mispredict-retire events on the campaign kernels, perf counters if the kperf blocker clears, else the delay-injection proxy). If that fraction exceeds ~15% of stalls, the <10% bound is wrong and selective checkpoint-commit earns a design study; expected: <5% on hash/BFS kernels.

---

## TOP-3 RANKED FINDINGS for the 10×-single-core question

1. **The window-scaling literature's own limit studies cap hardware at ~1.5× on irregular code — even a free, idealized, 4096-entry window at 1000-cycle latency.** (P7U4-1: TACO'04 +50% int vs +250% fp; CPR'03 ≤55% with perfect disambiguation; Lebeck'02 +35% int at 2048.) This closes the "bigger window" hardware lane for the 10× question with the proponents' own numbers, and it is the strongest third-party corroboration yet of the campaign's central claim that the 10× on irregular code must come from the algorithm/representation/software lanes — where 11.6–18.2× (batch) and 4.58× (work-deletion) are already measured.

2. **Shipping silicon implemented the lineage's insight and refused its machinery: ROBs grew 224→630 (measured, 2015–2026) while schedulers stayed small, exactly as CPR predicted — and the one lineage mechanism that ships (MDP) is worth only 4–14%.** (P7U4-2 + P7U3-1.) Any Phase-8 hardware proposal that grows the scheduling CAM fights a 20-year consensus and the O(W²) wall simultaneously; any that only grows a holding buffer competes against cheaper memory-side spends. The window-hardware residual for 2026 is 1.0–1.1×, not 2×.

3. **The one unshipped, measured, cheaply-falsifiable hardware residual: selective checkpoint-commit (partial rollback instead of whole-window squash on memory-dependent mispredicts; within 7% of ideal in CPR's own evaluation) — bounded under 10% on our kernel classes, falsifiable in one day on existing harnesses.** (P7U4-6.) And the deepest irony the lineage supplies: every hardware mechanism it proposed has a strictly better software form the campaign already owns — the WIB is software batching, the speculative slice is the exact batched kernel. The 2000s' most expensive unanswered question was answered by making the approximation exact.
