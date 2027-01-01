# P7-mem5 — Memory: hardware prefetcher anatomy on modern cores and its software-exploitable structure

**Worker:** phase-7 frontier specialist, frontier "memory", worker 5 of 6.
**Date:** 2027-01-01. **Output:** this file only.
**Mission:** stride/region/streaming detector anatomy on Firestorm/Zen 4 (primary
dissections), prefetcher-thrashing patterns in pointer-chasing code, timing-based
prefetcher probing/tuning, and software prefetch placement research 2020–2026
(including amortized/batched prefetch insertion). Decisive question: what
*measured single-core wins* do prefetcher-aware software transforms give beyond
the already-measured batch+prefetch results?

---

## Deconfliction header

Inputs read first: `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md` (headings skimmed;
Division 3 waves 2/3/4 read in the relevant parts, D11-4, d11-auto3
prefetcher block, D3M2-4), `phase7/RECONCILIATION.md`, `phase7/AGENT_LEDGER.md`
(no P7-mem5 row yet), and sibling reports `P7-mem1` (page walks), `P7-mem2`
(DRAM/controller), `P7-mem3` (load-latency tolerance/MDP), `P7-mem4`
(replacement/insertion policies — which appeared mid-session; my pollution-side
content is handed to its P7M4-8 and not re-logged).

**Already catalogued — NOT re-logged here (cross-referenced only):**

| Existing entry | Coverage | Relation |
|---|---|---|
| D3M4-1/2/3/4/5 | Prefetch-distance theory (Chen/Ailamaki group+pipelined prefetching = the amortized-insertion classics), TACO'12 distance taxonomy, production constants (DuckDB 64; ClickHouse 4×L2 gate + adaptive controller), 2D sweep protocol | This report adds the *detector anatomy* and *reliability* dimensions D3M4 never models; no distance-sweep re-research |
| D3M2-4 | Ainsworth–Jones scheduled prefetch (TOCS'19) + the "downgrade BatchedDependentLoad" simplification | Lineage for P7M5-6; not re-searched |
| D11-4 | Presage (arXiv:2609.22636): agent-guided search over software-prefetch placement | The 2026 endpoint of the placement lane; not re-searched |
| d11-auto3 (~line 2600–2630) | Simulated hardware prefetcher classes: RL/context-based, PPF/IPCP/Voyager, DTAP/Prodigy, GHB lineage | Academic *designs*; this report covers *shipping, reverse-engineered* anatomy — disjoint |
| D1F-1/2/3/4, Morrigan (P7M1-7) | Instruction-side prefetch/prediction | Untouched here |
| Law-2 exception E1 (`phase6/e-law2x.md`) | successor-prefetch × batch on dependent streams (k≥4, peak k=16) | The measured baseline this report's question is posed against |
| P7M4-8 | Software-prefetch cache pollution priced (−55.9% libquantum, Lee TACO'12) | I cover *detector* thrash, not cache pollution; cross-linked, no double-booking |
| P7M2-5/6 | Userspace DRAM address-map calibration + BPU diagnostic | My P7M5-4 is the prefetcher-side twin of the same calibration pattern |

**Nearest UNCOVERED subtopics claimed and covered by this report (grep-verified
absent from phase4/5/6 DBs and P7-mem1..4):** (1) the reverse-engineered
anatomy of *shipping* prefetcher detectors (Intel L2 streamer constants,
AMD Zen cross-page stride prefetcher internals, Apple DMP limits) — the DB has
simulated designs, never the production structures; (2) the Apple DMP's
*measured benign speedup* (3–8× on array-of-pointers) and its exact shape
limits — decisive for interpreting every Apple-silicon number the campaign
books; (3) detector-side thrash mechanisms in pointer chases (page-edge false
triggers, stream-table capacity), distinct from cache pollution; (4)
prefetch-reliability semantics (fill-buffer drop vs halt) as a first-class
placement parameter — discovered 2024–25, absent everywhere; (5) timing-probe
prefetcher census as per-machine calibration infrastructure (the benign reuse
of the side-channel tooling); (6) measured production placement wins
2024–2026 beyond the catalogued ClickHouse PR #102444.

**Search log (21 web searches; 5 rate-limited HTTP 429s, backed off 60–75 s and
retried successfully):** Intel L2 streamer reverse engineering (Perais/Rohan/
Didier lineage); Apple M1 DMP/Augury; Zen 4 prefetcher SOG; Lagan linker-assisted
prefetching; prefetcher thrashing/pollution on irregular workloads; timing-probe
prefetcher-state inference 2023–24; Dougall Firestorm doc prefetch coverage;
GoFetch M3 DMP conditions; amortized/batched compiler prefetch 2022–24;
arXiv:2505.21669; ISPASS'19 prefetcher characterization details; Guzenfeld HFT
patterns reproduction; hash-join prefetch ADMS/VLDB 2020–22; FetchBench;
disable-prefetcher GUPS/MSR 0x1A4; ClickHouse PR #135959; DMP benign benefit;
"prefetch inducing instructions"; Chips-and-Cheese Zen 4 memory subsystem;
Apple prefetcher linked-list lore; prefetcher-friendly layout 2021–23.
**Primary fetches:** CacheObserver SBAC-PAD'22 PDF (hal-03798500, full text
read); Augury S&P'22 PDF (prefetchers.info, full text read); DaMoN'24
Dortmund software-prefetching paper PDF (read); DaMoN'25 "Fetch Me If You
Can" PDF (read); ZenFetch HPCA'27 artifact README (github.com/THU-HAS/ZenFetch,
read); dougallj/applecpu Firestorm page (grep-verified: **contains no
prefetcher section at all** — an honest negative, see Dropped).

---

## Entries

### P7M5-1 — Shipping prefetcher anatomy, reverse-engineered: the detector structures are small, page-local, confidence-gated — and every constant is software-reachable information

- **Label:** [MEASURED, third-party microbenchmarks + published artifacts; multiple independent groups].
- **Mechanism (the anatomy, per family):**
  - **Intel L2 streamer (Kaby→Whiskey Lake class, CacheObserver SBAC-PAD'22, on
    top of Rohan et al.'s original dissection):** tracks up to **32 streams =
    16 pages × 2 directions**, keyed to **4 KiB pages — it never crosses a page
    boundary even when a 2 MiB huge page is mapped underneath**; degree ≈ **2
    lines per trigger** (first access in lines {0,1,62,63} of a page triggers a
    special burst up to line 6/57); a **confidence state** gates issue and is
    updated even when prefetches are suppressed; a **prefetch gap**
    (L+23…L+31) exists on Whiskey Lake; prefetches land in L2 (and by
    inclusivity L3), *sometimes only L3* — the detector, not the core,
    decides L2 vs L3 residency. The L1 DCU/DCU-IP prefetchers are IP-indexed
    stride detectors — per load-site, which is why interleaved loop bodies
    train separate stride entries.
  - **AMD Zen 3/4/5 (ZenFetch, HPCA 2027 artifact):** the L2 prefetcher is a
    **physical-address-indexed cross-page stride prefetcher** — trigger
    threshold **TR = 4** same-stride accesses, table organized **32 sets ×
    3-way LRU**, indexed by a **12-bit XOR hash of the inverted physical
    address** (recovered unprivileged via RDPRU timing). L2 is the **last
    prefetching level** (L3 is a victim cache and never prefetches).
  - **Apple Firestorm/Avalanche (Augury, IEEE S&P 2022):** a **separate
    classical stride prefetcher** (prefetches into L1) **plus a 1-Level
    Pointer-Chasing DMP** that recognizes a stride through an array of
    pointers and *dereferences* the pointers, prefetching their targets; its
    reach is bounded by **max-prefetch-distance = max stride × depth**. Dougall
    Johnson's Firestorm census document — the campaign's primary anatomy source
    — contains **no prefetcher section whatsoever** (verified by fetch+grep):
    Apple prefetcher knowledge rests entirely on the security literature.
  - **Fleet-wide census (FetchBench, CCS 2023):** across **19 ARM and x86-64
    CPUs**, most ship **1–3 data prefetchers**; the survey found a
    previously-unknown *replay-based* prefetcher on Cortex-A72 and an
    SMS-class spatial detector — the anatomy is not uniform even within a
    vendor's lineup.
- **Why this is software-exploitable structure:** every one of these constants
  is a *design input* for software: TR=4 means software must emit ≥4
  same-stride accesses before AMD hardware lifts a finger; page-locality means
  stream training resets every 4 KiB; 16-page/32-set capacity means a k-way
  interleaved stream set with k>~16 thrashes the detector state; IP-indexing
  means hoisting vs splitting load sites changes which L1 stride entries get
  trained. The DB's prefetch entries are all *policies* (what to prefetch);
  this entry is the *interface* (what the detectors can even see).
- **Single-core judgment:** compliant — all listed structures are per-core;
  SMT state-sharing findings (covert channels) are excluded as out of regime.
- **Honest band:** 0× standalone (anatomy); it is the cost model for P7M5-2/3/4.
- **Cheapest falsifier (½ day, on any campaign measurement box):** the
  CacheObserver/ZenFetch trigger scripts are published; run them on the box,
  confirm degree/threshold/page-locality, and store the census next to the
  DRAM-map calibration (P7M2-5). If the detectors' observed behavior disagrees
  with the cited constants on that box, all derived bands below die with it.

### P7M5-2 — The Apple DMP measured *benign*: 3–8× on array-of-pointer traversal — hardware already runs the batch+successor-prefetch lever, and it does NOT run on pointer-to-pointer chains

- **Label:** [MEASURED, third-party, primary PDF read (Augury Fig. 4); limits from Augury + GoFetch].
- **Mechanism:** Augury's authors measured — as a *control for their attack* —
  that M1 pointer-chasing code over an **array of pointers (AoP)** runs
  **3–8× faster** than a computed-address baseline on medium-to-large AoPs
  (Firestorm-class), with the speedup appearing in three regimes: zero at
  short training lengths, converging at medium, and *decaying at very large
  NUM_PTRS* (prefetch depth exhausted / DRAM contention). The mechanism is the
  1-level DMP: it dereferences pointer-array entries ahead of demand and
  prefetches the targets. **GoFetch (USENIX Sec'24) extends the anatomy:** on
  M2/M3 the DMP activates on *all* tested patterns; on M3 Apple shipped the
  **DIT (Data-Independent Timing) bit** which disables the DMP — a per-process
  software switch that exists on M3-class only (M1/M2: no off switch).
- **Why this matters more than the headline:** the DMP accelerates **AoP — an
  indirection array with unit stride — and nothing deeper**. Augury explicitly
  distinguishes pointer-chasing DMPs from the hypothetical 2-level
  indirection prefetcher; a linked list or tree descent (pointer-to-pointer)
  gets **zero**. Consequences for the campaign, all derived from measured
  structure:
  1. **Every Apple-silicon number the campaign books for CSR/index-based
     kernels already includes free DMP prefetching.** The measured X2/CSR and
     batch+prefetch bands on the M-rig ride hardware that a user-space batch
     pass partially duplicates — the saturation-cancellation law predicts
     max(), not product, and the DMP is the reason the *baseline* is already
     fast. The rt-c5 "prefetch targeted already-resident lines" finding is the
     software-side image of this.
  2. **The prefetcher-aware software transform that reaches the DMP's win is
     representation, not prefetch insertion:** convert pointer-to-pointer
     chains into an index/pointer *array* (CSR is literally an AoP over
     neighbors) — which the campaign already measures as X2. The DMP result is
     independent third-party confirmation that the AoP shape is the one
     Apple silicon pays for.
  3. **The campaign's serial-chase regime (true pointer-to-pointer, the
     110 ns/hop anchor) is DMP-immune by mechanism** — no hardware rescue
     exists there on M-series, reinforcing that the serial-chain endgame is
     untouched by prefetcher anatomy.
- **Single-core judgment:** fully compliant (per-core prefetcher).
- **Honest band:** not a new *software* multiplier — it is the **attribution
  correction**: on Apple silicon, expect the unaided HW to deliver
  batch-class gains on AoP-shaped code (measured 3–8× on the AoP microbench),
  so software prefetch/batch bands measured on Apple must be quoted *as
  marginal over the DMP*, which the campaign's within-lab numbers already
  are. On x86/AMD server-class: no shipping DMP — the batch lever keeps its
  full measured band there.
- **Cheapest falsifier (1 day, M-series rig):** run the W2 hash-join CSR
  gather loop with the M3 DIT bit off vs on (Apple documents the switch;
  userspace-settable via the DIT MSR/thread flag) — if DIT-on/off moves the
  CSR loop by >5%, the "our Apple numbers already include the DMP" attribution
  is confirmed and must be stamped into every Apple-quoted band; if it
  doesn't, the DMP was not being triggered by the campaign's access stream
  (also informative — it bounds the DMP's real-world activation).

### P7M5-3 — Detector-side prefetcher thrash in pointer-chasing code: false triggers from page-edge placement and stream-table overflow — placement bugs, not prefetcher failures

- **Label:** [MEASURED for the trigger mechanics (CacheObserver); [MODEL] for the placement consequences; [SECONDARY/practitioner] for the disable-wins numbers].
- **Mechanism (three named thrash modes, none previously catalogued as such):**
  1. **Page-edge false triggers:** CacheObserver measured that a *first*
     access to lines {0,1,62,63} of a 4 KiB page fires the L2 streamer's
     special burst (up to 6 lines). A random pointer chase touches arbitrary
     page offsets — every chase landing near a page edge (≈6/64 ≈ 9% of
     first-page-accesses in a random stream) drags in up to 6 useless lines.
     With 4 KiB pages and a ~2 MiB chase footprint that is a steady drain of
     L2/L3 fill bandwidth into lines the algorithm never reads. This is
     **placement-driven**: aligning hot-node lines away from page edges
     (e.g., 128 B inter-node padding that never lands on offsets 0–1/62–63 for
     the training access) is the avoid-move — unmeasured, [MODEL], bounded by
     the ~9% trigger probability × the useless-fetch share of bandwidth.
  2. **Stream-table capacity thrash:** 16 pages × 2 directions (Intel) /
     32×3 entries (AMD) is the detector's whole memory. A batched gather
     touching >16 distinct pages per training window evicts stream state
     faster than software can train it — the detector-side reading of
     TACO'12's "software prefetches train/derail hardware prefetchers"
     (D3M4-3): the derailment is not mystical, it is **capacity**: batch-k
     software prefetch streams *are* additional concurrent streams. The
     E-law2x peak at k=16 is consistent with a 16-entry-class stream
     structure — flagged as a hypothesis the E-law2x rig can test by adding
     an arm at k=32: if the E1 composition degrades *non-monotonically*
     past ~16, detector capacity is the mechanism.
  3. **Confidence-state pollution:** the streamer's confidence updates on
     suppressed prefetches (CacheObserver): a pointer chase interleaved with
     one real stream *lowers the real stream's confidence*, converting
     would-be prefetches into demand misses. Software ordering that
     **separates the chase phase from the streaming phase in time** (the
     batch lever's whole thesis) also protects the streamer — an unpriced
     synergy already implicit in the campaign's batch results.
- **Disable-wins datum (honest, practitioner-grade):** disabling the four
  Intel prefetchers (MSR 0x1A4 bits 0–3) is reported to help random-access /
  pointer-heavy workloads by ~5% class on community rigs (abertschi's Coffee
  Lake experiments; Stack Overflow lore) — [SECONDARY, single-session, not
  reproduced in peer review; never booked as a band]. The correct campaign
  use: prefetcher toggling (where MSR access exists) as a *measurement
  guardrail* — run every DRAM-regime baseline twice (prefetchers on/off);
  a >3% delta means the baseline's number is a prefetcher-policy artifact.
- **Single-core judgment:** compliant (SMT state-sharing excluded).
- **Honest band:** guardrail; expected software-reachable recovery **1.00–1.05×**
  on chase kernels via placement/ordering (bounded by the false-trigger share),
  ~1.0× on clean streams.
- **Cheapest falsifier (1 day):** Sattolo-corrected chase at 2 GB, three arms:
  (a) nodes at natural offsets, (b) nodes 128 B-padded off page edges, (c)
  prefetchers disabled via MSR where permitted. If (b)−(a) <1% and (c)−(a) <3%,
  detector-side thrash is dead on our silicon and the entry closes as a
  guardrail — either way the E-law2x k=32 arm prices mode 2.

### P7M5-4 — Timing-based prefetcher census: the side-channel machinery is a reusable, unprivileged, per-machine calibration tool for prefetcher-aware software

- **Label:** [MEASURED primitives, published artifacts; the benign calibration use [SPECULATIVE — derived]].
- **Mechanism:** the security literature built exactly the instrument the
  campaign's prefetcher-aware software needs and discarded it after use:
  - **Flush+Flush** (CacheObserver): times `clflush` itself to detect
    prefetcher-inserted lines *without a memory access* — critical because
    Flush+Reload's probe loads *trigger the prefetcher under study*
    (self-instrumentation error; the same class of bug as the campaign's
    ρ-cycle trap: the measuring device changes the measured system).
  - **PageSweep / Invalidate+Probe with RDPRU timing** (ZenFetch, HPCA'27):
    unprivileged AMD primitives that recover the trigger threshold, the PA
    hash, and table organization — i.e., a complete prefetcher fingerprint in
    user space, no MSR access needed.
  - **FetchBench (CCS'23):** the systematic pattern library for identifying
    unknown detectors across 19 CPUs.
  Assembled as a **prefetcher census**: a hours-long, once-per-machine run
  (same session as the DRAM-map calibration, P7M2-5) that outputs the box's
  detector list, trigger thresholds, degrees, page-locality, and capacity —
  which then (a) selects the software prefetch distance/count budget
  (D3M4-2's production constants are one-size-fits-all; the census makes them
  per-machine), (b) flags DMP presence (P7M5-2 attribution), (c) drives the
  P7M5-3 guardrails. This mirrors exactly the campaign's accepted pattern of
  converting attack primitives into calibration infrastructure (P7M2-5).
- **Novelty:** new; the DB cites prefetcher side channels only as hazards,
  never as instrumentation.
- **Single-core judgment:** compliant — calibration of the one core's own
  prefetchers; note the security-mandated caveat that hyperthread-shared
  prefetcher state (CVE-2023-33936 class) makes SMT-on runs invalid
  measurement environments — pinning SMT-off is a precondition.
- **Honest band:** 0× standalone (enabler); converts D3M4-2's bracket [4, 64]
  from a cross-machine compromise into a per-machine measured optimum.
- **Cheapest falsifier (½ day, rides P7M5-1's script run):** census output vs
  an independent PMU check (`l2_rqsts.pf_hit` / `pf_miss` class events) on the
  batch-16 kernel: if the census-predicted prefetch behavior disagrees with
  PMU counts, the timing primitives misread this box — discard.

### P7M5-5 — The reliability axis (2024–25 discovery): when fill buffers are full, AMD *drops* software prefetches and Intel *halts* — an amortized prefetch scheme must be reliability-shaped or it can lose 2.5×

- **Label:** [MEASURED, primary PDFs read (DaMoN'24 Dortmund; DaMoN'25 HPI)].
- **Mechanism:** "How to Be Fast and Not Furious" (Mühlig & Teubner, DaMoN'24)
  measures software prefetch under the hood on Cascade Lake vs Cortex-A76:
  gains up to ~5× on a random-line microbench, with the fill-buffer (LFB)
  as the binding resource — per Intel's documentation, an L1 data prefetch
  miss either waits for an LFB slot or, once full, **new prefetch requests
  are dropped**; AMD's EPYC SOG documents the drop behavior, Intel's Xeon
  family stalls. "Fetch Me If You Can" (Mahling et al., DaMoN'25) prices the
  distinction on seven systems across memory technologies: prefetching
  B+-tree/binary-search lookups gains **up to 2.6×/2.8× on high-latency
  memory**, but split by prefetching *reliability*: **weak-reliability cores
  (AMD EPYC, Grace) gain 1.1–2×; strong-reliability cores (Intel Xeon)
  gain 0.4–1× — i.e., prefetching with 8 KiB nodes *slowed Xeon lookups by
  up to 2.5×*** because strong reliability makes demand work wait behind a
  full prefetch queue. The Dortmund line also measures that **prefetcht1
  (L2-target) beats prefetcht0 for short-distance gathers** and confirms
  Mowry's `ceil(L/c)` distance rule on 2023 silicon (Emerald Rapids gather
  loop: 1.07–3.7× depending on per-element work).
- **Novelty:** the DB's entire prefetch machinery (D3M4-*) treats the
  software prefetch stream as costless hints. The 2024–25 measurements
  introduce a **sign-flipping parameter** — on strong-reliability cores an
  over-issued prefetch schedule is a *slowdown*, and the failure is not
  pollution (P7M4-8's axis, cache-side) but **fill-buffer occupancy**
  (pipeline-side). Neither the BatchedDependentLoad design (E-BDL) nor the
  ClickHouse adaptive controller (D3M4-2) models this.
- **Design consequence for the campaign's amortized/batched insertion:** the
  batch pass must (a) cap in-flight software prefetches per iteration ≈ the
  LFB size (not merely the memory-level parallelism envelope), (b) prefer
  L2-targeted hints for short distances, and (c) treat reliability as a
  machine parameter from the census (P7M5-4) — drop-shaped cores tolerate
  over-issue; halt-shaped cores do not.
- **Single-core judgment:** fully compliant — the LFB is per-core; the cited
  numbers are single-lookup/single-core microbenchmarks.
- **Honest band:** **0.4×–2.8× spread on identical source code across the
  reliability axis** at high miss latency; on in-cache workloads ~1.0×. For
  the campaign's composed portfolio: this is loss-avoidance — its value is
  keeping the already-measured batch+prefetch band from silently halving on
  strong-reliability cores, worth up to ~2.5× *relative to a mis-shaped
  variant*, never additive with it.
- **Cheapest falsifier (1 day, rides the E-law2x rig):** batch-16 kernel with
  software prefetch count swept across {8, 16, 32, 64} in-flight at DRAM
  residency; if the gain curve is flat well past LFB-size on the box used,
  reliability shaping is unnecessary at our constants; if it turns over,
  measure the turnover point — that number replaces D3M4-2's flat bracket.

### P7M5-6 — Software prefetch placement 2020–2026, measured: percent-level in production, ~1.4% geomean from the hardware-assisted pointer-chase class — the honest answer to the mission question

- **Label:** [MEASURED, production PRs + peer-reviewed papers].
- **Mechanism (the evidence ladder, newest first):**
  - **ClickHouse PR #135959 (2025)** — second-generation probe prefetch
    ("cycling over rows, prefetching each next collision-chain cell"):
    probe time **−11–31%**, whole query **−3–13%** on tables >L2; on EPYC/
    Graviton4 the crossover is a ~4 MiB flags array; **at 96 threads
    prefetching *costs* 5–12% at 1–4 MiB** — a thread-count interaction the
    single-core booking must flag (the single-thread share of these
    production numbers is not isolated; the earlier PR #102444 numbers are
    already catalogued at D3M4-2).
  - **Linkey (arXiv:2505.21669, 2025)** — the most recent academic pointer-
    chase prefetcher, a hybrid HW/SW scheme over linked structures: geomean
    **+1.4% IPC** (max +12.1%) on applicable benchmarks, miss-rate −13%
    geomean — percent-level even with new hardware support; the pointer-chase
    prefetch pie is thin on top of 2020s defaults.
  - **Presage (arXiv:2609.22636, 2026, catalogued D11-4)** — the agent-search
    endpoint of placement; band still bounded by the batch class (max()).
  - **Lagan lineage (Ainsworth & Jones, CGO 2017 → TOCS'19, catalogued
    D3M2-4):** 1.3× Haswell / 2.1× A53 automated indirect-access prefetch —
    the pre-2020 anchor that the 2020s work did not exceed.
- **Synthesis (the answer to "what measured single-core wins do
  prefetcher-aware software transforms give beyond the already-measured
  batch+prefetch results?"):** every measured instance found in 2020–2026 —
  production (ClickHouse: ≤1.2× probe-side), academic compiler passes
  (Linkey: ≤1.12× loop-side), coroutine-based schemes (Dortmund; AMAC,
  already catalogued), and agent search (Presage) — lands **inside or
  marginally above the campaign's already-measured batch+prefetch envelope**
  (E-law2x's +35% dependent-stream exception remains the best software
  number). The genuinely *new* value found is defensive/structural, not
  multiplicative: the reliability axis (P7M5-5), the attribution correction
  on Apple silicon (P7M5-2), and the thrash guardrails (P7M5-3). **No
  prefetcher-aware software transform measured post-2020 produces an
  independent multiplier beyond ~1.2× on top of a competent batch
  schedule** — consistent with the saturation-cancellation law, now
  confirmed from the production and 2020s-literature side rather than only
  from the campaign's own kernels.
- **Single-core judgment:** compliant (with the ClickHouse multi-thread
  caveat noted per number).
- **Honest band:** **1.00–1.2× marginal** over a competent batch schedule on
  pointer-chasing segments; **1.0×** where batch is already applied
  (saturation); the only >1.2× number in this report's evidence that
  software can steer is the *avoided loss* on strong-reliability cores
  (P7M5-5).
- **Cheapest falsifier (½ day):** port ClickHouse's cycling-prefetch scheme
  to the W2 hash-join probe kernel (single-threaded) and run it as arm "+cyc"
  on top of the existing batch-16 ladder; if "+cyc over batch-16" ≤ +2%
  (predicted), the production evidence transfers as saturation and the entry
  closes; if it exceeds the E-law2x envelope, the campaign's batch schedule
  was leaving the collision-chain case unmeasured.

## Dropped (could not verify — disclosed, not logged as entries)

1. **"Apple M1/M2 DMP prefetches linked lists / random pointer chases"** —
   web synthesis overclaims this; Augury's own anatomy says the DMP is a
   *1-level AoP* prefetcher and pointer-to-pointer chases are not covered.
   Dropped as contradicting the primary.
2. **Augury's 3–8× as a "production workload" number** — it is a controlled
   AoP microbench (Fig. 4) with per-access timing; quoted only with that
   caveat. No production-workload DMP speedup exists in any source found.
3. **Zen 4 prefetcher constants from Chips-and-Cheese** (degree/depth values
   beyond the SOG's qualitative statements): plausible but not verifiable at
   primary level this session; ZenFetch's artifact constants (TR=4, 32×3,
   12-bit XOR IPA hash) *are* verified at artifact level and used instead.
4. **"Intel IAA prefetches address translations"** — surfaced in search
   synthesis, no primary reached; dropped.
5. **MSR 0x1A4 ~5% disable-win as a band** — community single-session
   reports; kept only as a measurement guardrail (P7M5-3), never booked.
6. **prefetcht1 > prefetcht0 "by 1.5×"** — one practitioner benchmark
   (notes.elimelt); kept as qualitative claim inside P7M5-5, number dropped.
7. **PostgreSQL index-prefetch "10×/500% slowdown"** (pgsql-hackers, Munro):
   real thread, but the mechanism is OS readahead + async I/O, not CPU
   prefetcher structure; out of this frontier's lane — left for the OS
   division if anyone claims it.
8. **Dougall Johnson's Firestorm prefetcher section** — verified ABSENT
   (fetch+grep); any future citation of "Dougall documents the M1
   prefetchers" is wrong and should be corrected at merge time.

## Cross-links into the campaign

- **Saturation-cancellation law:** P7M5-6 is the law's first external,
  2020–2026-literature confirmation for the prefetch-placement lane
  (D3M2-4 confirmed it for scheduled prefetch; this confirms it for
  production and hybrid-HW/SW schemes).
- **E-law2x (successor-prefetch × batch):** gains a candidate mechanism for
  its non-monotone k=16 peak (stream-table capacity, P7M5-3 mode 2) and a
  ready-made k=32 falsifier arm.
- **C5/rt-c5:** the "prefetch targeted already-resident lines" correction now
  has a structural explanation on Apple silicon (P7M5-2: the DMP was there
  first) — worth one sentence in the next C5 re-measure writeup.
- **D3M4-2 (production distance constants):** P7M5-4/P7M5-5 convert its flat
  [4, 64] bracket into per-machine outputs of a census and a reliability cap.
- **P7M2-5/P7M2-6:** the prefetcher census completes the same calibration
  session (DRAM map + BPU + prefetcher anatomy) — one rig day prices all
  three model-classes at once.
- **P7M4-8 (prefetch pollution):** this report adds the detector-side twin
  (thrash) and keeps the pollution side untouched — booking note: pollution
  = cache-insertion harm (mem4's axis), thrash = detector-state harm (this
  report's axis); they need different fixes (hints vs placement/ordering).
- **E9' (serial-chain endgame):** P7M5-2 adds the strongest hardware-side
  closure yet for the chase regime: the only shipping hardware that chases
  pointers (the DMP) structurally cannot touch pointer-to-pointer chains —
  the serial-chain endgame has *zero* shipping-hardware escape on any vendor.

---

## TOP-3 ranked findings for the 10×-single-core question

1. **P7M5-2 — The Apple DMP attribution correction (3–8× measured on AoP;
   nothing on pointer-to-pointer).** Every Apple-silicon band the campaign
   books for index/CSR-shaped code silently includes hardware batch+prefetch;
   every serial-chase band is DMP-immune by structure. This is one day of
   DIT on/off measurement away from being stamped [MEASURED] on our own rig,
   and it is the cheapest way to stop mis-attributing composed-portfolio
   gains on the campaign's reference machine.
2. **P7M5-5 — The reliability axis: identical prefetch schedules gain 2× on
   AMD-class cores and lose up to 2.5× on Intel-class cores at high miss
   latency (DaMoN'25, 7 systems).** A sign-flipping machine parameter the
   DB's entire prefetch machinery lacks; it must be folded into
   BatchedDependentLoad and the E-law2x schedule as an LFB-capped in-flight
   prefetch budget, or the measured batch band is not portable across the
   fleet. One-day falsifier already specified.
3. **P7M5-1+P7M5-4 — Reverse-engineered detector anatomy + a per-machine
   timing-based prefetcher census (CacheObserver Flush+Flush; ZenFetch
   PageSweep/RDPRU; FetchBench patterns).** TR=4 trigger, 32-stream/32×3
   capacities, page-local streams, IP-indexed L1 entries — all
   software-reachable constants, recoverable unprivileged in hours, making
   D3M4's distance bracket and the thrash guardrails per-machine instead of
   folklore. Zero standalone band; maximum instrument value.

**Frontier verdict for the 10× question:** the 2020–2026 record shows
prefetcher-*aware* software (as opposed to the batch lever itself) is worth
percent-level to ~1.2× marginal over a competent batch schedule — every
measured instance (ClickHouse, Linkey, Presage, Lagan-class passes) lands
inside the campaign's already-measured envelope, confirming the
saturation-cancellation law from outside. What the anatomy contributes is
*defensive*: attribution honesty on Apple silicon (the DMP), a
portability-critical reliability cap (LFB drop-vs-halt), thrash guardrails,
and a one-day per-machine census that converts prefetch-distance folklore
into measured constants. The serial-chain regime — where the 10× question
actually lives — is now shown to be unreachable by *shipping* hardware
prefetchers on all three vendors: no prefetcher-aware transform crosses it;
only representation and algorithm moves (X2-class) do.
