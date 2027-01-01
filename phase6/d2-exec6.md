# PHASE 6 — DIVISION 2 (EXECUTION ARCHITECTURE), WORKER d2-exec6 — WAVE 6 (CLOSURE AUDIT)

**Worker:** d2-exec6. **Date:** 2027-01-01 (session wall-clock).
**Division:** Execution architecture. **Wave 6, worker 6/6 — the division's closure audit.**

**Mission:** five waves covered OoO windows / dataflow / runahead / CD-EDGE / MDP /
store-sets / wave-pipelining / async / VP-audit. Audit coverage, name the gaps
(commit-width limits, ROB partitioning, retirement filtering were named by the
orchestrator as candidate misses), close the division honestly.

---

## 0. WHAT I READ (rule 1, stated per rule 6)

1. `AGENTS.md` — evidence classes, T1/T2/T3 discipline, single-core purity, no-git rule.
2. `FINDINGS_MAP.md` — full graded map, C5/rt-c5 amendment, relaunch queue.
3. `phase6/SYNTHESIS.md` — all three addenda (laws 4–6, E3.0/E3.0b closure, hypergraph model).
4. `phase6/NOVELTY_DB.md` (4,072 lines) — heading structure swept; **Division 2's five
   merged sections in full** (D2E-1…5 at lines 663–706; D2E2-1…9 at 1470–1545;
   D2E3-1…7 at 2251–2290; D2E4-1…8 at 2694–2720; D2E5-1…5 at 3365–3406), plus the
   deconfliction appendices and the D3M-1/D9H2-6 amendment blocks.
5. **All five sibling reports read in full** (`d2-exec1` … `d2-exec5`, 2,301 lines):
   CD-EDGE design + Trace Processors + WaveScalar + CPROB; AVD + runahead variants +
   DVR/SVR + DCE + iCFP + speculative scheduling + SLAP/LAP + Rock scout + WDDD'07;
   store sets + color sets + Bloom LSQ + CRIB null + CD-EDGE hardware bill +
   checkpoint-recovery pricing; window capacity curves + power-share anchors + slice
   family power tables + DMT + TLS upper bounds + Profligate negative; TTA + wave-
   pipelining + Surfing + AMULET record + VP exclusion-zone audit + 3c load→load datum.
6. Targeted repo-wide greps for the candidate gap terms:
   - `commit width|retirement width|retire width` → **zero hits anywhere in the repo.**
   - `ROB partition|reorder buffer partition|partitioned (ROB|window)` → **zero hits.**
   - `slipstream` → **zero hits** (confirming the family below is uncatalogued).
   - `reuse buffer|instruction reuse` → hits exist (Sodani & Sohi ISCA'97 in
     `literature_review/academic_papers.md`; US5845103A dynamic-instruction-reuse and
     memoization patents in `phase2/lane4`/`lane6`, `phase3/lane_incremental`) —
     **catalogued; not re-logged.**
   - `clustered OoO|multicluster` → catalogued (`phase2/lane1` §5/§7: Michaud, Mondelli,
     Seznec, "Revisiting Clustered Microarchitecture…", TACO 2015 + Mondelli thesis —
     16-wide clustered issue, 25–40% IPC class) — **catalogued; not re-logged.**

**Method:** 4 web-search queries (no 429 events; no hammering) + 3 primary-source
fetches read directly (Alipour/Carlson/Kaxiras CF'17 full PDF via pdftotext; TEMPO
arXiv 2609.22743v4 abstract; Sundaramoorthy/Purser/Rotenberg ISCA 2000 PDF via
pdftotext) + 1 venue-record check (Petit Validation-Buffer line, IEEE TOC). No git
commands; this file is the only file touched.

---

## 1. DECONFLICTION STATEMENT — what the five waves already covered

Everything below is anchored to a sibling or a catalogue entry; none of it is re-logged:

- **OoO windows / kilo-instruction:** Cristal HPCA'04, Martinez TACO'04, Pajuelo 2006
  (phase2/lane1, d2-exec1); capacity + energy curves (d2-exec4 D2E4-1/2/3/4).
- **Dataflow:** EDGE/TRIPS post-mortem, CRIB + follow-up null, DiAG, WaveScalar,
  CFP/SLICC, slice cores, Freeway, CFD, **CD-EDGE (D2E-3)** + its complete priced
  hardware bill (d2-exec3 D2E3-6/7) and 2025 window/energy budget (d2-exec4 D2E4-8).
- **Runahead:** HPCA'03 + Continuous Runahead (catalogued), AVD, variant family,
  DVR/SVR, front-end DCE, iCFP, Rock scout (d2-exec2).
- **MDP / store sets:** Chrysos & Emer ISCA'98, color sets, Bloom-filtered LSQ,
  shipping-MDP harvest bound (d2-exec3 D2E3-1…5); Apple LAP (d2-exec2 D2E2-8);
  shipped LVP net-out rule (d2-exec5 D2E5-4 amendment).
- **Scheduling honesty:** WDDD'07 baseline fragility, schedule shifting (d2-exec2).
- **Out-of-order commit specifically:** the *kilo-instruction* half of the OOC family
  (Martinez/Cristal/Pajuelo) is catalogued, and lane1's reference list even carries the
  Uppsala thesis "Exploring the Performance Limits of Out-of-order Commit" — but it was
  **cited once as a string and never read, staged, or priced.** The wave-2 mission list
  ("kilo-instruction windows (CPR/ADL follow-ups)") therefore closed the *checkpoint*
  half of the commit question and left the *retirement-microarchitecture* half open.
- **Wave-pipelining / async / TTA / VP exclusion:** d2-exec5, three quadrants closed.
- **Clustered OoO / wide issue:** phase2/lane1 §5/§7 (TACO 2015) — the "ROB/scheduler
  partitioning for width" question is answered there for the *issue* side.
- **Disjoint Eager Execution, MAPLE, MorphCore, Wish Branches, dynamic instruction
  reuse, memoization:** catalogued (phase2/lane1 refs, lane4/lane6, academic_papers).
- **Value prediction:** exclusion zone, closed twice (phase-4 header + d2-exec5 audit).

---

## 2. COVERAGE AUDIT — the division's space, wave by wave

| # | Subtopic of the execution-architecture space | Covered by | Grade |
|---|---|---|---|
| 1 | OoO window scaling (capacity, energy, mechanism) | w1+ w4 | **saturated** |
| 2 | Dataflow firing / EDGE family + hybrids | w1 (+p2/p4) | **saturated** (CD-EDGE designed, priced, falsifier staged) |
| 3 | Runahead + variant family | w2 | **saturated** |
| 4 | Memory-dependence prediction / store sets + shipping harvest | w3 (+w5) | **saturated** |
| 5 | Slice execution / in-window compaction (CFP, SLICC, LSC, FSC) | w2+ w4 | **saturated** |
| 6 | Window compaction / renaming-free (STRAIGHT, DMT trace buffer) | w4 (+p5 N1) | **saturated** |
| 7 | Wave-pipelining / circuit timing disciplines | w5 | **closed** (low-yield, honest cap 1.0–1.1×) |
| 8 | Asynchronous CPUs | w5 (+p2) | **closed** (IPC parity, self-terminated) |
| 9 | Value-prediction exclusion zone | w5 (+p4) | **closed** (porous boundary fully catalogued) |
| 10 | SMT-slot-as-window (DMT, TLS, slipstream-class) | w4 (DMT/TLS) | **one member missed** → Gap C below |
| 11 | **Commit bandwidth / retirement-stage microarchitecture** | — | **never searched** → Gap A below |
| 12 | **ROB partitioning at the commit side (vs the catalogued issue-side clustering)** | — | **never searched** → Gap A below |
| 13 | **Retirement filtering / commit-time work reduction** | — | **never searched** → Gap A below |
| 14 | Register-file ports / bypass network as the *other* frequency wall | partially (d2-exec4 priced the scheduler CAM share; Palacharla's wall catalogued) | **thin** → Gap D below |
| 15 | Clustered OoO for width | p2/lane1 §7 | **catalogued** (16-wide feasible; folded into the frequency-wall story) |

**Verdict of the audit:** 11 of the division's 15 named subtopics are saturated or
closed by waves 1–5. Three genuinely unsearched gaps exist, all in the same place —
the **retirement/commit end of the pipeline** (rows 11–13, one connected gap) — plus
one thin pricing gap (row 14). This is a real miss pattern: the division spent five
waves on everything *up to* the window and treated commit as already-solved, when
commit is exactly where the window-scaling levers cash out.

---

## 3. THE NAMED GAPS, RESearched AND CLOSED

### Gap A — Commit bandwidth, ROB partitioning at the commit side, retirement filtering

**This is the audit's real find: an entire post-2004 literature on the retirement
stage exists, is uncatalogued, and it directly re-prices two portfolio levers
(CD-EDGE and the T3 lane).**

#### D2E6-1 — The out-of-order-commit limits study: commit width is NOT the
binding constraint on real code — until the window is large and memory is slow
[ACADEMIC, primary PDF read]

- **Source:** Alipour, Carlson, Kaxiras, "Exploring the Performance Limits of
  Out-of-order Commit," ACM CF 2017 (Uppsala; DOI 10.1145/3075564.3075581; primary
  PDF fetched and read this session from Carlson's NUS mirror). Companion taxonomy:
  "Maximizing Limited Resources: a Limit-Based Study and Taxonomy of Out-of-Order
  Commit," J. Signal Processing Systems (Springer, 2018).
- **Mechanism:** in-order commit holds ROB/LSQ/register resources until program
  order releases them; OOC releases them out of order under the Bell–Lipasti safety
  conditions. The paper measures the *potential* of every OOC condition (loads,
  stores, branches) separately and composed, for safe (no rollback) and oracle
  (unsafe, no-recovery-cost) variants, across three microarchitectures (SLM/NHM/HSW).
- **Measured (primary PDF, SPEC CPU2006, gem5):**
  - **The commit-bandwidth datum:** a 4-wide-commit Haswell model retires the full
    4 instructions/cycle **on average less than 20% of the time**, with many
    zero-commit cycles — i.e., on SPEC-class code, commit width is rarely the
    limiter; commit *stalls* (head-of-ROB blocking) are.
  - Safe reluctant OOC: **+20% avg (SLM), +7–8% (NHM/HSW)**; safe aggressive OOC
    with larger commit depths: up to +59–72% class per benchmark family;
    oracle Unsafe OOC up to **+129% (HSW)** — the oracle ceiling of the whole
    retirement-liberation space, never achievable without recovery machinery.
  - **Composition datum:** OOC and hardware prefetching are **nearly additive**
    — OOC+prefetch reaches 77–84% of the ideal (summed) improvement, and the
    paper frames OOC as "an alternative to prefetching."
  - **Regime datum:** benefits **increase with memory latency** — same direction
    as the campaign's DRAM-regime focus.
- **Novelty vs DBs:** zero commit-bandwidth content anywhere in the repo (grep
  verified); the Uppsala lineage was referenced but never read. The Haswell
  <20% datum is a **baseline-honesty cap** of the same kind as D2E5-5's 3c
  load→load datum: any "widen commit" line in the portfolio is dead on arrival
  for T1/T2 code at IPC ≤ 4; the claimable band exists only in the
  resource-exhaustion regime (large windows + high latency) — i.e., **inside
  CD-EDGE's booking, not next to it.** D2E-3's wave-refill commit is a
  checkpoint-granular form of OOC; CF'17's commit-depth result (large cores need
  depth ≥ 8, deeper is better) is a new design constant for it.
- **Single-core applicability:** exact (single stream; OOC is a per-core mechanism).
- **Honest gain band:** ~1.0× standalone on a modern core at T1/T2 (commit width
  not binding; safe-OOC +7–8% is the honest upper end on general code);
  1.2–2.3× **oracle-class** at large windows × high memory latency [MODEL from
  MEASURED oracle], which is the number CD-EDGE's 1.5–1.9× band must not exceed
  on the same bottleneck (max()-booking, per D2E-3's rule).
- **Implementation cost:** n/a for the cap; OOC machinery = the checkpoint/
  recovery structures already priced in D2E3-6/7.
- **Cheapest falsification:** none needed for the cap (<20% figure is from the
  primary PDF); the claimable half rides CD-EDGE's staged falsifier — add a
  config (v) = checkpointed 2K window with *conventional* in-order commit to
  d2-exec1's §3.6.2 campaign; if (v) ≈ (ii'), commit granularity adds nothing
  beyond resource early-release and CD-EDGE's differentiator narrows again.

#### D2E6-2 — The Validation-Buffer line: ROB replacement by FIFO retirement —
the retirement-side ROB partitioning the mission named [ACADEMIC]

- **Sources:** Petit et al. (UPV), "A Complexity-Effective Out-of-Order Retirement
  Microarchitecture," IEEE Trans. Computers (PDF at disca.upv.es/spetit — venue
  confirmed); "The Validation Buffer Out-of-Order Retirement Microarchitecture"
  (search-confirmed, ResearchGate record); ICAD-class descendant "Out-of-order
  retirement of instructions in sequentially consistent multiprocessors" (ICCD 2010).
- **Mechanism:** replace the ROB with a FIFO **Validation Buffer** that retires an
  instruction as soon as it is provably non-speculative (operands validated,
  traps resolved) — out of program order — with a separate register-reclamation
  mechanism and precise exceptions. Effectively: **partition the ROB's two jobs**
  (correctness tracking vs resource tracking) instead of partitioning the ROB
  spatially; commit-order bookkeeping is decoupled from resource release.
- **Measured:** 3–20% retirement/throughput gains depending on ROB size (author-
  reported; primary numbers from the TOC paper's tables not re-verified this
  session — flagged). Note the *search-result-synthesized* claim that the main
  bottleneck they identify is **register-file size, not ROB width** — consistent
  with D2E6-5 below; treat that claim as [SECONDARY, unverified] until the TOC
  PDF is read in full.
- **Novelty vs DBs:** uncatalogued; it is the *conventional-ISA* sibling of
  CD-EDGE's checkpoint-granular commit (both decouple resource release from
  program order) and of phase5 N1's renaming-free window (both delete a CAM-era
  structure). It answers the mission's "ROB partitioning" hint: the literature
  partitioned the ROB *functionally* (validation vs reclamation), not
  *spatially* — and the spatial form is already covered by phase2/lane1's
  clustered line and d2-exec4's firing-view/holding-window split.
- **Evidence class:** [ACADEMIC] (simulated; venue-confirmed; numbers author-reported).
- **Single-core applicability:** exact.
- **Honest gain band:** +3–20% on constrained-window designs; ~1.0× as a
  standalone portfolio lever; enabler-class for CD-EDGE (alternative to the
  rename-map checkpoint stack for the resource-release half of the design).
- **Implementation cost:** medium (VB replaces ROB; reclamation logic new).
- **Cheapest falsification:** fold into the same shared sim campaign
  (d2-exec1 §3.6.2 + D2E6-1's config (v)); kill if VB-style release captures
  ≥80% of checkpoint-commit's resource-release benefit — then CD-EDGE's commit
  half should be VB, not checkpoints, and the design should be amended.

#### D2E6-3 — TEMPO: retirement-time ordering serialization is measured, live,
and T3-shaped [ACADEMIC, 2026]

- **Source:** Kumar, Gera, Kim, Park, Kim, "TEMPO: A Tag-Based Framework for
  Efficient Memory Ordering," arXiv 2609.22743 (v4, Nov 2026; abstract read from
  arXiv primary this session; full PDF not fetched — flag).
- **Mechanism:** ordering instructions (fences, consistency-model constraints)
  are enforced via lightweight per-instruction ordering tags decomposed into
  **retirement-time predicates + completion-time store ordering** — deleting the
  conservative "drain the pipeline" retirement stall and the speculative-load
  squash/replay that over-enforcement causes. **262 bytes per core.**
- **Measured (abstract):** −7.9% normalized execution cycles on native
  **four-thread** workloads; **+15.9% geometric-mean IPC on an x86-on-Arm DBT
  proxy** (SPEC2017) — the second figure is the single-core-relevant one.
- **Novelty vs DBs:** uncatalogued; it is the *shipping-ISA-relevant* member of
  the retirement-filtering space the mission named, and the only one of the
  three Gap-A entries whose headline regime is **T3 (dynamic binary
  translation)** — x86 code on an Arm-ISA core pays memory-model over-enforcement
  that TEMPO deletes at retirement time.
- **Single-core applicability:** the DBT-proxy figure is a single-context
  mechanism (per-core tags); the native figure is four-thread — **book only the
  DBT-proxy band.**
- **Honest gain band:** ~1.05–1.16× on T3/DBT-class workloads [ACADEMIC,
  author-reported, one figure]; ~1.0× for natively-compiled single-thread code
  on a matching ISA.
- **Implementation cost:** trivial (262 B/core of tags — the cheapest entry in
  the division's entire DB).
- **Cheapest falsification:** the campaign's T3 harness (DBT-as-optimizer lane,
  phase3/FINDINGS_MAP item 6) can measure fence-drain stalls with PMU-class
  counters once EV-2 unblocks; until then treat as [ACADEMIC, unreplicated].

### Gap C — the slipstream family: the redundant-stream member of the
window/runahead space, never catalogued [ACADEMIC, primary PDF read]

#### D2E6-4 — Slipstream processors (ISCA 2000): measured at 7% average —
lower than every sibling mechanism, purity-flagged, honestly closed

- **Source:** Sundaramoorthy, Purser, Rotenberg, "Slipstream Processors: Improving
  both Performance and Fault Tolerance," ISCA 2000 (primary PDF fetched and read
  from the Toronto mirror). Family continuation: A-Slipstream (MICRO 2001;
  "A Study of Slipstream Processors," MICRO-33, Rotenberg's own record).
- **Mechanism:** run the program twice on one machine: a reduced **A-stream**
  (slice-removed: dead results, always-true comparisons, predicted branches
  deleted, fetched from an IR-predictor) runs ahead and warms caches/predictors
  for the full **R-stream** behind it; the R-stream validates via a delay buffer.
  Same mechanism class as runahead (d2-exec2's family) but *redundant-stream*
  rather than pre-execution, and it doubles as transient-fault recovery.
- **Measured (primary PDF):** **average improvement 7% on SPEC95 integer** — far
  below runahead's 1.4–1.8× band and DVR's 2.4×; the machine model in the paper
  is **two processor contexts (CMP or SMT)** — "an SMT processor could be used
  instead." Later forms (A-Slipstream MICRO'01; slipstream-on-SMT literature
  10–20%) improve it but never escape the two-context requirement.
- **Novelty vs DBs:** zero repo hits; it is the one member of the
  latency-tolerance family whose exclusion was never *recorded* — the division
  purity-flagged helper-thread pre-execution (d2-exec3 §8) and DMT/TLS
  (flagged-compliant) but never logged slipstream at all.
- **Purity ruling (binding):** two instruction streams on one core = the same
  class the campaign flagged for DMT: **flagged-compliant only under the
  core-private-speculation reading**; the original paper's CMP option violates
  it outright. Unlike DMT (which contains the trace-buffer compaction
  mechanism CD-EDGE needs), slipstream contains no mechanism a single-context
  core can salvage at its measured 7% — **log as a negative/boundary entry to
  prevent re-hunting, not as a lever.**
- **Evidence class:** [ACADEMIC, primary PDF].
- **Honest gain band:** 1.07× measured on 1995-era SPEC95 int; ≤1.2× family
  ceiling [ACADEMIC]. **Not a portfolio lever.**
- **Cheapest falsification:** none needed; the entry's function is closure.

### Gap D — register-file ports / bypass network: the other frequency wall,
thinly covered [ACADEMIC — enabler pricing only]

#### D2E6-5 — The port/bypass line completes the division's frequency-wall
story — and bounds what EDGE firing does NOT delete [ACADEMIC]

- **Sources (venue-confirmed; numbers from abstracts/search records only —
  [SECONDARY, unverified] until PDFs read):** Shioya et al., "Register Cache
  System not for Latency Reduction Purpose," MICRO 2010 (Tokyo PDF available);
  "Register Write Specialization / Register Read Specialization" (PACT 2004-class);
  "Reducing Register Ports for Higher Speed and Lower Energy" (Purdue 2002);
  "Demand-Only Broadcast: Reducing Register File and Bypass Power" (UT Austin 2004).
- **Mechanism class:** port-reduction and bypass-traffic reduction for wide issue
  (specialized write/read ports, register caches, demand-driven broadcast).
- **Novelty vs DBs:** the repo prices the *scheduler CAM* share (d2-exec4 D2E4-2:
  18.8–30%) and catalogues Palacharla's dependence-check wall, but never logged
  the **port/bypass** axis — the second half of the width-scaling wall. Its one
  campaign-relevant function is a **boundary on CD-EDGE's energy claim: EDGE
  firing deletes the wakeup/select CAM but NOT the bypass/delivery network's
  port pressure** — d2-exec4's +3–8% delivery-fabric term is this gap's
  down-payment, and the port literature says the term scales with width.
- **Evidence class:** [ACADEMIC, secondary-graded numbers].
- **Single-core applicability:** exact.
- **Honest gain band:** enabler only; no standalone ×.
- **Cheapest falsification:** CACTI-7 port-count sweep folded into d2-exec4's
  staged CACTI check — one extra axis (ports 8→16→32).

---

## 4. COMPOSITION-LAW INTERACTIONS (new for the hypergraph)

- **D2E6-1's OOC × prefetch near-additivity (77–84% of ideal sum) is a candidate
  Law-2 exception datum** [ACADEMIC, different simulator/baseline]. Law 2's
  exception list currently holds one admitted member (E1, e-law2x). OOC is not
  batch (it releases resources rather than issuing ahead), but both feed the same
  latency-hiding bottleneck class — the exception should be **flagged, not
  booked**, pending the same treatment E1 got (an independent falsifier on our
  harness). Do not let the portfolio multiply OOC-class gains with batch.
- **All three Gap-A entries book inside CD-EDGE's band (max(), never product):**
  OOC/VB/TEMPO mechanisms and CD-EDGE's wave-refill commit are the same
  bottleneck (commit-time resource release and ordering). The portfolio math in
  `hypergraph/composition_model_v2.py` should carry CD-EDGE's 1.5–1.9× as the
  class value with these as supporting mechanisms, not as stacked entries.
- **TEMPO's DBT band is the only Gap-A number that books outside CD-EDGE**
  (different class: ISA-mismatch ordering tax, T3) — but only after replication.

---

## 5. DROPPED / UNVERIFIABLE THREADS (rule 2)

- **"Register-file size, not commit width, is the main OOC bottleneck" claim**
  (search-summary synthesis attributed to the VB/limit studies): plausible,
  consistent with D-KIP's banked-RF pricing, but the specific attribution could
  not be verified from a primary PDF this session. **[POINTER — verify against
  Petit's IEEE TOC tables before citing.]**
- **Petit VB measured tables:** venue and mechanism confirmed; headline "3–20%"
  from search-record syntheses of two papers; the primary PDFs exist but were
  not fully read within budget. **[Numbers author-reported/secondary-graded.]**
- **JSPS 2018 OOC taxonomy paper:** found and cited as companion to CF'17; PDF
  paywalled; no independent numbers taken. **[Pointer only.]**
- **"Early retirement" beyond DMT/CFP** (commit-time filtering of dead stores
  at the microarchitecture level): the search returned no *measured* CPU
  mechanism beyond store-buffer coalescing (shipping, unquantified) — the
  campaign's work-deletion lane (C2, F9D) covers the software side. **[No
  entry; the retirement-filtering gap is closed by D2E6-1/2/3 + this null.]**
- **SMT-slipstream variants (10–20% claims):** secondary sources only; subsumed
  by D2E6-4's primary 7% and the purity ruling. **[Dropped.]**

---

## 6. DIVISION CLOSURE VERDICT

**The division is closed.** The honest statement, for the synthesis:

1. **Saturated:** window scaling, dataflow (with CD-EDGE as the surviving
   design question, fully priced and falsifier-staged), runahead, MDP/store
   sets, slice execution, compaction, wave-pipelining, async, VP exclusion.
2. **The one real hole — the retirement stage — is now named, researched, and
   bounded:** commit width is measurably NOT the limiter on modern cores at
   real IPC (<20% of cycles retire 4-wide, CF'17 primary); the OOC/VB/TEMPO
   literature's honest standalone bands are 1.07–1.2×, and its oracle ceiling
   (~2.3× at large-window × high-latency) is exactly what CD-EDGE's 1.5–1.9×
   band must not exceed — one more max()-booking, not a new lever.
3. **One candidate Law-2 exception datum recorded** (OOC × prefetch
   near-additivity), flagged not booked.
4. **No ≥2× uncatalogued mechanism remains in the division's space.** The
   division's five-wave yield (CD-EDGE + its priced bill; DVR 2.4×; LAP/LVP
   shipping-silicon caps; the 3c load→load datum; the VP-audit) stands; wave 6
   adds the retirement-stage closure and two design constants (commit-depth
   ≥8 for large cores; 262 B TEMPO tags as the cheapest T3 ordering lever).

**DB-editor actions:** (i) merge D2E6-1/2/3 as Division 2 wave-6 entries;
(ii) append D2E6-4 as a negative/boundary entry (prevents re-hunting);
(iii) append D2E6-5 as an enabler note cross-referencing D2E4-2/D2E4-8;
(iv) flag the OOC×prefetch additivity datum against Law 2 in the hypergraph
(candidates only, per the E1 precedent).

---

## 7. TOP-3

1. **D2E6-1 — the commit-bandwidth closure with its baseline-honesty cap:** a
   4-wide-commit Haswell retires 4/cycle <20% of the time (primary PDF) — commit
   width is not the binding constraint at real IPC, and the entire OOC literature's
   honest gain (safe +7–20%; oracle ≤2.3× only at large-window × high-latency)
   books *inside* CD-EDGE's band, not next to it. This closes the orchestrator's
   "commit-width limits" and "ROB partitioning" hints with a measured cap and
   adds one design constant (commit-depth ≥8 for big cores) to the CD-EDGE design.
2. **D2E6-3 — TEMPO (+15.9% IPC on the x86-on-Arm DBT proxy at 262 B/core):** the
   cheapest measured retirement-side lever in the division, and the only one
   shaped for the T3 lane (ISA-mismatch memory-model over-enforcement — a class
   of stall the campaign's T3 pipeline never named). Unreplicated; one-day check
   once EV-2 unblocks.
3. **The audit verdict itself:** three unsearched gaps existed in the division
   after five waves, all clustered at the retirement/commit end (the stage every
   window lever cashes out through), plus the never-recorded slipstream negative
   (7% measured, purity-flagged) — the division is now closed with a 15-row
   coverage table, one candidate Law-2 exception datum (OOC×prefetch
   near-additivity, flagged not booked), and no remaining ≥2× uncatalogued
   mechanism in the execution-architecture space.

*Staged only — nothing merged into any NOVELTY_DB; no git operations performed;
this file is the only file touched.*
