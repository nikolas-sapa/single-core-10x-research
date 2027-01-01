# Phase 6 — Division d3-mem, worker 1/6: In-flight duplicate-load merging ("load reuse" buffers)

Worker: d3-mem1. Assignment: *in-flight duplicate-load merging (CoRT? "load reuse" buffers, state of the art 2020–26)*.
Deconflicted against `FINDINGS_MAP.md`, `phase4/NOVELTY_DB.md`, `phase5/NOVELTY_DB.md`, `phase6/probe_report.md`, and the
technique compendium. Searches: 7 successful (log at bottom). Wrote only this file; no git.

---

## 0. Verdict up front

The mechanism class is **real and NOT catalogued anywhere in the campaign** — but the state of the art
(2020–26) already exists, is measured, and its gain class is **single-digit percent, not 10×**.
The division's output is therefore: **two staged novelty entries (one evidence-update, one minor),
one honesty cross-link to existing STRONG findings, and one dropped thread (the "CoRT" acronym is
unresolvable — no such paper found).**

The genuinely *missed* part is not the mechanism but its **audit value**: duplicate-load frequency
caps how much "load-bound time" our serial-chain levers (E9', batch, Ravenel-class) can claim.
That is the piece worth staging.

---

## 1. What the state of the art actually is (2020–26)

### 1.1 Constable — ISCA 2024 [ACADEMIC, author-reported simulation]

- **Constable: Improving Performance and Power Efficiency by Safely Eliminating Load Instruction
  Execution** — R. Bera, A. Ranganathan, J. Rakshit, S. Mahto, A. V. Nori, J. Gaur, A. Olgun,
  K. Kanellopoulos, M. Sadrosadati, S. Subramoney, O. Mutlu. ISCA 2024 (Intel + ETH/IISc/KAUST/Bilkent).
  arXiv:2406.18786; DOI 10.1109/ISCA59077.2024.00017.
- **Mechanism:** a Stable Load Detector (SLD) builds confidence (increment on address+value match,
  halve otherwise, threshold 30) that a PC's load always returns the same value from the same address;
  once confident, subsequent dynamic instances of that load are **never executed** — the result is
  forwarded from a tracked copy until a write to the source register or a store/snoop to the address
  invalidates it. Correctness is preserved *architecturally*, not by prediction: it is reuse, not
  speculation, so it sidesteps the value-prediction class the DB logs as a **negative entry**
  (phase4: "value prediction (probe-only)") — a mechanistically important distinction.
- **Evidence:** 5.1% average speedup over 90 workloads; **8.8% under 2-way SMT**; decomposed:
  PC-relative 1.1%, stack-relative 2.6%, register-relative 1.8%.
- **Baseline:** conventional OoO core with standard LDQ/MSHR; gate-level correctness via
  invalidation on any source-register write or matching store/snoop.

### 1.2 The frequency evidence — why the mechanism has headroom at all [ACADEMIC]

- **"The Curious Case of Global Stable Loads"** (IISWC 2025): on average **34.2% of dynamic
  loads** are global-stable (same address, same value, program-lifetime) in x86 code.
- **LoadSpy — "Redundant Loads: A Software Inefficiency Indicator"** — Su, Wen, Yang, Chabbi,
  Liu, IISWC 2019 (arXiv:1902.05462): **1/3 to 2/3 of loads redundant** in real x86 software
  *even at -O3* — the compiler can't remove them because aliasing proofs fail through opaque
  pointers and calls; only dynamic (runtime address) knowledge can.

### 1.3 Adjacent, already-catalogued or out-of-division work (do NOT re-log)

| Work | Relationship to assignment |
|---|---|
| MSHR miss-coalescing (standard) | Merges in-flight duplicates **only on misses to the same line**; same-address *hits* still fully execute (AGU, LQ entry, port, replay machinery). The assignment's gap is exactly the hits. |
| Value prediction (DB negative entry) | Speculative, not reuse-based. Constable is its safe cousin; do not fold into the negative entry. |
| Superfluous Load Queue — Ros & Kaxiras, MICRO 2018 | Eliminates the LQ entirely (Lockdown Table + line states); enabling context, not duplicate-load merging. |
| Apple LVP (M3/A17 Pro+, SLAP/FLOP, USENIX Sec'25) | Shipping proof vendors build value-side load reuse; `phase6/probe_report.md` already logs it as a security surface, not as a performance lever — evidence-update below. |
| Speculative VA→PA (Revelator 2025) / Ravenel HPCA'25 | Address-*translation* and address-*prediction* lanes; catalogued (D2, E9'). Different mechanism. |
| "Rebasing and Optimizing Cache Miss Handling: Fetching Beyond MSHR Capacity" (IIT Bombay, MICRO'26-listed) | Miss-side only; adjacent, catalogued-adjacent. |

### 1.4 The "CoRT" acronym — DROPPED (unverifiable)

Four searches for "CoRT" as a load-reuse/coalescing table (HPCA/MICRO/ISCA 2020–26, arXiv, IEEE)
found **no such paper**. Closest real acronym in the space is the Load Slice Core's IST (ISCA 2015).
Treated as assignment shorthand for a hypothesized "coalescing/reuse table." Per the rules the
thread is dropped rather than attributed.

---

## 2. The two distinct mechanisms inside the assignment (and which is the missed one)

1. **Cross-time elimination** (Constable): a load is eliminated because a *previous* instance of it
   already fetched the value. Keyed by PC + confidence. → exists, measured, ISCA 2024.
2. **Same-window in-flight merging**: two loads to the same address are simultaneously in the
   instruction window; merge the second onto the first *regardless of PC or history* — catches
   unrolled loops, vectorized tails, and different-PC aliases through pointers, including
   **first-ever** duplicates where Constable's confidence has not yet built (confidence threshold 30
   means the first ~30 dynamic instances of a stable load still execute fully — and on
   ρ-cycle-prone pointer-chasing kernels with short-lived phases, confidence may *never* build).
   → **No 2020–26 CPU paper found doing this at window scope for hits.** GPU memory coalescing does
   it by construction; MSHRs do it for misses only. This residual gap is real but its gain is
   bounded by the overlap window and by how much of the 34.2% GSL fraction is *simultaneously
   in flight* — typically a small tail of the 34.2%.

---

## 3. Per-discovery staging (required format)

### Discovery d3-mem1-A — Constable-class load-execution elimination is the 2020–26 state of the art the campaign never logged

- **Mechanism:** confidence-keyed (PC) safe reuse of stable load results; eliminated loads
  release LDQ entries, AGU/port work, and replay machinery; invalidation-on-write/snoop keeps it
  architecturally exact.
- **Why missed:** the campaign catalogued value prediction as a *negative* (speculative) entry and
  MSHR coalescing as standard; the safe-reuse middle ground materialized only in 2024 and nobody
  was assigned "load execution elimination" as a lane. Phase 6 probe (d3-mem0) covered address
  *prediction* (SLAP/LAP), which is a different structure.
- **Evidence:** ISCA 2024; 90-workload evaluation; 5.1% avg / 8.8% SMT [ACADEMIC, author-reported
  simulation; not measured on our silicon]. Frequency corroboration: IISWC 2025 GSL census (34.2%),
  LoadSpy IISWC 2019 (33–67% redundant at -O3).
- **Single-core compliance:** perfect — it is a single-core core-local mechanism; needs no SMT,
  SIMD, or threads (the 8.8% SMT figure is upside, not a requirement); composes with every
  software lever because it acts on loads the *compiler already failed to remove*.
- **Gain estimate:** 1.05–1.09× standalone on general code [ACADEMIC]; after composition with our
  existing levers (Amdahl on the shared load-bound time budget): **~1.02–1.05×** [SPECULATIVE].
  Not a 10× lever. Its portfolio value is (a) energy, (b) LQ-pressure relief that *slightly*
  extends the effective window for window-scaling levers (D3 Continual-Flow line), and
  (c) an honest cap on load-bound claims.
- **Cheapest falsifier:** 1-day census on OUR kernels: perf/LDQ-instrumented count of dynamic
  loads whose address+value match a previous instance (Sattolo-corrected chains included).
  Expected-GSL-fraction × Constable per-class gain < 2% ⇒ drop from every portfolio; > 5% ⇒
  stage as a T2 candidate next to AMU-class techniques.

### Discovery d3-mem1-B (MINOR) — Same-window in-flight duplicate-load *merging* (hits, PC-agnostic) remains an open CPU gap, but a narrow one

- **Mechanism:** merge a load onto an earlier same-address in-flight load inside the LDQ
  (extend miss-only MSHR coalescing to hits); no prediction, no table, exact by construction.
- **Why missed:** literature treats it as solved-by-MSHR (misses) or solved-by-Constable
  (history); the intersection (hits, no history, same window) is nobody's paper.
- **Evidence:** none for CPU gains — only the structural argument + the IISWC'25/IISWC'19
  frequency headroom [THEORETICAL]; the mechanism ships on GPUs by construction [ACADEMIC].
- **Single-core compliance:** perfect; pure LSU change.
- **Gain estimate:** ≤ Constable's, likely a fraction of it — window-scope duplicates are the
  tail of the 34.2% [SPECULATIVE, likely ≤1.02× on our suite].
- **Cheapest falsifier:** in the d3-mem1-A census, additionally count same-address loads
  *co-resident in the window* (needs replay-window timestamps, e.g. via Intel/in-house simulator
  or chr-ler's open OoO models); if <1% of loads, close the thread permanently.

### Honesty cross-link (not a new entry — constraint on existing STRONG findings)

- Duplicate-load frequency is the **upper bound on double-counting** in our serial-chain
  estimates: E9'/Ravenel-style gains measured on pointer-chasing kernels partially bank the
  same latency multiple times when the same address is re-loaded within one chain. Our
  Sattolo correction (phase5/audit_rho.md) fixed the *permutation* trap; it does **not**
  deduplicate value-identical re-loads. Before X3 statistics: subtract the d3-mem1-A census
  fraction from claimed load-bound time. [MEASURED-capable, not yet run]

### Evidence-update (append to existing entries)

- **probe_report.md / Apple LVP:** add the performance-lever reading — Apple's LVP (M3/A17 Pro+)
  is shipped evidence that *value-side load reuse is in production silicon*, not just an attack
  surface; FLOP (USENIX Sec'25) doubles as its measured mispredict rate oracle. Constraint for
  any Constable-class proposal: shipped LVP already absorbs part of the GSL fraction on Apple
  cores, so gains there are *smaller than ISCA'24 reports on non-Apple baselines*.

---

## 4. Staged NOVELTY_DB entries (for the merge editor — not edited into any DB by this worker)

```
### d3-mem1 (memory/exec boundary — load reuse)
- Constable-class load-execution elimination (Bera et al., ISCA 2024; Intel+acad):
  confidence-keyed SAFE reuse of stable loads (not value prediction — no speculation);
  5.1% avg / 8.8% SMT over 90 workloads [ACADEMIC, author-reported]; headroom evidence:
  34.2% of dynamic loads are global-stable (IISWC 2025), 33-67% redundant at -O3 (LoadSpy,
  Su et al., IISWC 2019). Portfolio role: energy + LQ-pressure relief + HONESTY CAP on
  serial-chain load-bound time claims (deduplicate before X3). Falsifier: 1-day census,
  drop if expected gain <2% on our suite.
- Open micro-gap (minor, likely closed): same-window in-flight duplicate-load merging for
  HITS, PC-agnostic (extends miss-only MSHR coalescing); no CPU paper 2020-26; gain bound
  << Constable's [THEORETICAL/SPECULATIVE]. Close via the same census.
- Dropped: "CoRT" acronym — no such paper found (4 searches); negative evidence logged.
```

## 5. Search log (7 successful, 2 rate-limited retries)

1. CoRT load reuse table HPCA/MICRO — no such paper.
2. In-flight duplicate load merging / load queue coalescing — surfaced Superfluous Load Queue.
3. Superfluous Load Queue details (Ros & Kaxiras, MICRO 2018) — LQ elimination, not reuse.
4. "Load reuse" tables 2020–23 HPCA/ISCA — none; closest = cache-reuse management, runahead.
5. Duplicate-load elimination 2024–25 — **Constable found** (arXiv 2406.18786).
6. Constable details — ISCA 2024, 5.1%/8.8%, SLD mechanism, full author list.
7. Duplicate-load frequency — **GSL census IISWC 2025** (34.2%), LoadSpy, two-level LSQ.
8. Constable scope + MSHR hit-gap + MICRO'26 MSHR paper.
9. LoadSpy bibliographic verification — Su, Wen, Yang, Chabbi, Liu, IISWC 2019.

## 6. Dropped / unverifiable threads

- "CoRT" as a named structure — dropped (see 1.4).
- In-flight-merging gains for hits — kept as minor entry with [THEORETICAL] label only; no
  quantitative evidence exists to grade higher.
- Constable-on-Apple-silicon interaction estimates — unverifiable without the census; folded
  into the falsifier instead of asserted.
