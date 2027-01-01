# P7-X-GALLOP — Galloping falsifier: sorted-set intersection and natural-run merge (OA-2 verdict)

**Runner:** P7-X-GALLOP (Phase 7 falsifier run). **Date:** 2027-01-01.
**Falsifies:** P7-alg2 / OA-2 ("galloping: 1.3–2× on sorted-intersection and
natural-run-merge segments with skewed gap distributions; ~1.0–1.1× on uniform
random; insurance premiums ~0").
**Preregistration:** `phase7/raw/e_gallop_prereg.md` — decision rule written
BEFORE the harness was built, with two pre-measurement addenda (Addendum 1:
attribution controls after the smoke run exposed a codegen confound; Addendum 2:
unified same-code arms, the final decision rule). Both addenda were appended
before any measurement of the arms they introduce.
**Source:** `experiments/benchmarks/e_gallop.cpp` (+ `e_gallop_analyze.py`,
`e_gallop_micro.cpp` for the codegen isolation). **Raw:** `phase7/raw/
e_gallop_s{A,B,sA2,sB2,sA3,sB3}.csv` (6 sessions, 7 timed reps each).
**Environment:** Apple M3, macOS 26.x (25A build 26A434), Apple clang 21.0.0
-O2 -std=c++17, `taskpolicy -c utility`, one thread, CPU time
(CLOCK_PROCESS_CPUTIME_ID) primary, loadavg 3.4–4.8 at all launches (quiet-bar
<12 met). Every rep of every arm exact-verified (memcmp) against a hand-written
linear oracle plus std:: cross-check; mismatch ⇒ exit 2. One harness bug
(uninitialized buffer tail included in a memcmp) was caught by the fail-closed
gate during smoke and fixed before any recorded session.
**Evidence classes:** [MEASURED] on our silicon; [REPLICATED] = both independent
seed sessions agree in direction+significance; [MODEL] = my arithmetic;
[SPECULATIVE] = flagged.

---

## Verdict: OA-2 FALSIFIED AS STATED — the insurance clause and the
intersection bar both fail; a narrower merge-regime win survives, cleanly
attributed, and the methodology finding (codegen artifact ≥ effect size) is
arguably more valuable than the original claim.

Per Addendum 2's rule, FALSIFIED fires on the insurance condition:
**uni_gallop is 18–23% SLOWER than the identical-code linear merge on
`m_nat_r8`** (dense random 1:8 subset merge) — A3: 1.217 [1.174, 1.261],
B3: 1.176 [1.120, 1.234], both 95% log-t CIs excluding 1.0 [MEASURED,
REPLICATED]. OA-2's "insurance premiums are ~0" premise is dead as a general
claim. Independently, the intersection bar (≥1.3× on a skewed shape) is never
reached: the best codegen-independent intersection result is **1.19–1.27× on
the extreme 64:1 sparse shape**, below the 1.3× bar [MEASURED, REPLICATED
direction; B3 CIs exclude 1.0, A3's wider CIs do not].

What survives (all codegen-independent, unified-arm pairs):

| config (mechanism driver) | uni_gallop vs uni_lin, sA3 / sB3 | verdict |
|---|---|---|
| m_k64 (streak gap 63) | **0.391 [0.276,0.556] / 0.374 [0.360,0.389]** | 2.7× win [REPLICATED] |
| m_cluster_r64 (clustered run) | 0.356 / 0.241 | 2.8–4.2× win [REPLICATED] |
| m_nat_r64 (Poisson gap 64) | 0.472 / 0.611 | 1.6–2.1× win [REPLICATED] |
| m_k32 (gap 31) | 0.653 / 0.696 | 1.4–1.5× win [REPLICATED] |
| m_k16 / m_k8 (gap 15 / 7) | 0.92–1.08 | wash (crossover zone) |
| m_nat_r8 (Poisson gap 8) | 1.217 / 1.176 | **18–23% LOSS** [REPLICATED] |
| m_alt (streaks impossible) | 1.013 / 1.028 | clean control ✓ |
| x_skew_{p0.001,p0.1}_r64 (64:1) | 0.80–0.84 (hyb), 0.79–0.90 (naive) | 1.19–1.27× win, < 1.3× bar |
| x_unif_r1, x_ovl_p{0.001–0.5} | 0.96–1.13 | no crossover anywhere |

## The five findings

**G1 — The insurance is NOT ~0; it is large exactly where data is dense
random [MEASURED, REPLICATED].** Timsort-mode galloping (MIN_GALLOP=7, fixed
threshold) on a random 1:8 subset merge loses 18–23% to the identical-code
linear merge; naive (no-hysteresis) galloping on uniform 1:1 intersection
loses up to 9.5% (significant in session A3). The mechanism pays a
streak-accumulation + probe-overhead tax on every miss-side advance; when
streaks die at 1–2 (Poisson-small gaps), the tax is pure loss. This kills
OA-2's "insurance ~0" bargain and its 1.3–2×-with-no-premium framing: the
premium is real and shape-dependent, so galloping must be threshold-adaptive
(Timsort's dynamic minGallop) to be shippable — a fixed-7 gallop is not.

**G2 — The merge-side win is real, large, and cleanly attributed — but
regime-narrow [MEASURED, REPLICATED].** With the only variable being the
runtime gallop flag in one shared function body, galloping wins 2.7× at streak
gap 63 (m_k64), 2.8–4.2× on clustered runs, 1.6–2.1× at Poisson gap 64 — all
with CIs excluding 1.0 in both sessions. Crossover measured at streak gap
≈16–32: below it, wash; above it, win grows with gap. This CONFIRMS the
mechanism in its native Timsort habitat (near-sorted runs, wide gaps) at the
claimed 2×-class magnitude — but it is Timsort's own internal optimization
already banked under D6-algo5-1's sort lane, not a new portfolio multiplier.

**G3 — The intersection claim dies: hit-gap density is the WRONG variable
[MEASURED, REPLICATED].** OA-2's mechanism story predicts galloping wins when
the gap between HITS grows. The sweep (hit-gap 2 → 636 units, i.e. overlap
50% → 0.1%) shows NO crossover at all: every 1:1 intersection config lands at
0.96–1.13, wins or loses regardless of hit sparseness. The reason [MODEL]:
cursor advancement is driven by the SMALL LIST's value spacing, not by hits —
at 1:1 the cursor advances ~1 element per probe element, the 8-step linear
prefix absorbs it, and galloping never fires even at hit-gap 636. The real
driver is the list-LENGTH RATIO; at 64:1 galloping wins only 1.19–1.27×
(codegen-independent), below the preregistered 1.3× bar. SvS-galloping's
literature wins (Barby/JEA'09, Lemire arXiv:1401.6399) do not transfer to
Apple clang -O2 / M3 at these sizes vs a modern linear two-pointer scan.

**G4 — Binary-search intersection (SvS-style fixed probing) is catastrophically
bad at 1:1 [MEASURED, REPLICATED].** 50ms vs 7–9ms for everything else
(5–7× worse than std::set_intersection) at 1:1 — 20 dependent-cache-miss
probes per element. It only becomes competitive at 64:1. The claim it was
meant to test (gallop ≥1.3× over binary search at ratio 64) technically holds
(3.4–3.9×), but the baseline is so weak it carries no information; noted for
completeness, not counted as evidence for OA-2.

**G5 — METHODOLOGY HAZARD, campaign-wide: same-algorithm codegen swings of
±2.5× on Apple clang -O2, larger than the claimed effect [MEASURED,
REPLICATED].** The gallop-merge arm beat every independent baseline on
`m_alt` — a config where gallop provably never fires (win streaks capped at
2, verified by instrumentation: 0 firings) — by 2.4×. The identical source,
compiled standalone, shows all loop shapes equal (~3.2ms). Clang specializes
the linear path differently depending on whether gallop branches exist in the
function body. Consequence: ANY arm-based micro-benchmark comparing
algorithmically-different hand-written loops on this compiler can attribute
code-layout luck to the algorithm. The defense is the unified-arm pair (one
function body, volatile-selected path), which is why Addendum 2 moved the
verdict onto it. Three of this experiment's own earlier tables (sA/sB, sA2/sB2)
are retained as worked examples of the artifact: e.g. "gallop" merge vs
std::merge shows 2.3–10× across configs, most of which is codegen, not
mechanism [MEASURED].

## Pre-registered prediction scorecard (predictions stated before measurement)

1. Intersection crossover at hit-gap 16–64: **FALSIFIED** — no crossover in
   the hit-gap sweep (G3).
2. Gallop beats fixed-binary ≥1.3× at ratio 64:1: **CONFIRMED** (3.4–3.9×)
   but uninformative (weak baseline, G4).
3. Insurance <10% on uniform random: **BORDERLINE** — naive form 9.5%
   (significant in one session), hybrid ~0–9% (n.s.); "~0" claim not supported
   at the strict bar (G1).
4. Merge win grows with gap; natural merges within insurance: **HALF** —
   growth confirmed (wash@8–16 → 1.4×@32 → 2.7×@64); natural-merge insurance
   REFUTED (−18–22% on m_nat_r8) (G1/G2).

## Reconciliation with the campaign record

- **OA-2 (P7-alg2)** downgrades: segment band 1.3–2× → **merge-mode only,
  1.5–2.7× at streak gaps ≳32, insurance −20%..+0 elsewhere** [MEASURED].
  The intersection lane closes at ~1.0–1.25× (≤ bar) [MEASURED]. Suite-level
  credit for the adaptive-sort frontier is unchanged (Timsort already ships
  this; D6-algo5-1 owns it).
- **Falsifier-cost accounting:** the OA-2 falsifier was budgeted ½ day and
  cost ~1 hour of rig time; the codegen hazard (G5) was found only because
  the prereg mandated a no-fire control config (m_alt) — the control that
  "should" have been boring caught a benchmark-methodology bug that would
  otherwise have certified a fake 2.4× win. Control configs that structurally
  cannot fire the mechanism are now a standing requirement for adaptive-
  algorithm falsifiers in this campaign.
- **max()-not-product:** even the surviving merge win does not stack with
  D6-algo5-1 (same segments, same mechanism family).

## Dropped claims (stated explicitly)

- Any suite-level multiplier from galloping: not measured here, and with the
  segment-level numbers above, none can exceed ~1.05× suite-level [MODEL].
- The Lemire "2×" SIMD-galloping transfer to this platform: untested here
  (no SIMD arm); OA-2's SIMD-composition note remains [SPECULATIVE].
- Session A3 absolute times ran ~2× slower on some configs than B3 (transient
  machine state, loadavg within bar); all verdicts use paired ratios, which
  agree across both sessions. Absolute ms values are reported from B3.

## TOP-3 (highest campaign value)

1. **G5 — the codegen confound: ±2.5× algorithm-attributed noise from loop
   shape alone on Apple clang -O2, larger than every claimed effect this
   experiment tested.** Campaign-wide benchmark discipline update: adaptive-
   algorithm falsifiers require same-body flag-toggled arms plus a
   structurally-cannot-fire control; all previous hand-loop vs hand-loop
   comparisons inherit this hazard until re-audited.
2. **G1+G3 — OA-2's headline claim dies on its own preregistered terms:**
   intersection galloping never reaches 1.3× (max 1.19–1.27× at 64:1; no
   crossover in hit-gap density — hit-gap was the wrong variable), and the
   "insurance ~0" premise is falsified by a measured 18–23% loss on
   dense-random merges. The adaptive-bargain story is quantitatively wrong in
   both directions; only the gap-conditioned merge regime survives.
3. **G2 — the surviving win, cleanly attributed: 2.7× (gap 63), 1.6–2.1×
   (Poisson 64), crossover at streak gap ≈16–32, loss below it.** This is the
   measured justification for Timsort's *dynamic* minGallop tuning (fixed-7
   is unsafe), and the precise activation condition any future
   intersection/join gallop would have to meet.
