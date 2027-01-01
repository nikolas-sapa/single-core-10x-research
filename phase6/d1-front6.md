# D1-front6 — FINAL CLOSURE AUDIT: CPU front-end division (waves 1–5 + this wave)

- **Division:** CPU front-end (d1)
- **Worker:** d1-front6 — wave 6, the final planned worker of the division
- **Date:** 2027-01-01
- **Output:** this file only. No git commands, no other files touched. Entries staged here are *closure verdicts*, not merge requests (everything below is either already in the DB or is a new small audit entry explicitly marked for the editor).

---

## 0. What I read (rule 1), method, and deconfliction

**Read before searching, in order:**

1. `AGENTS.md` — evidence-label rules, T1/T2/T3 discipline, single-core purity, never-invent rule.
2. `FINDINGS_MAP.md` (full) — all-phase graded map; confirms phase-5 worker `f1a` (beyond-TAGE accuracy) failed and was absorbed by wave-4 (D1F4-1); confirms the shared EV-2 falsifier is still BLOCKED (no kperf/Xcode/sudo on this machine).
3. `phase6/NOVELTY_DB.md` (4,072 lines, waves 1–5 merged; 414 entries) — all five Division-1 sections read in full or in verified part: wave-1 `D1F-1…6` (line 613), wave-2 `D1F2-1…9` (line 1390), wave-3 `N-F3-1…7` (line 2198), wave-4 `D1F4-1…6` (line 2672), wave-5 `N-F5-1…8` (line 3304). Merge ledger verified: all 46 front-end entries from the five waves are merged unchanged (ledger lines 320–325, 409–416 and per-wave headers).
4. `phase6/SYNTHESIS.md` (full, incl. all three addenda) — division-level verdicts already recorded: "front-end ≈ 1.0× for T1/T2, decode-width ~1.1–1.2×, perfect-indirect ceiling 10.8%".
5. All five sibling reports **read in full**: `d1-front1.md` (fetch bandwidth/BTB), `d1-front2.md` (µop-cache/decode/wide-supply/L2I), `d1-front3.md` (supply/redirect/LSD/JIT-I-cache/compressed fetch), `d1-front4.md` (indirect/return/loop-exit/DBT-front-end/BTM-warming), `d1-front5.md` (bytecode-dispatch/decompression-point/predictor persistence).
6. `FINDINGS_MAP.md` cross-check of the phase-4/5 catalogue status of front-end rows (F1–F8, D4/D9/D10 of vol-2) — used as the baseline for the coverage table.

**Method.** 3 targeted web searches (no 429s hit; no backoff needed), each chased toward primary sources; everything else is a closure audit of material already verified by the five sibling workers and merged into the DB. Per rule 2, no number below is invented; the two new audit entries carry their own evidence classes and honest flags, including one place where the search synthesis was imprecise and I state only the well-documented part.

**Deconfliction — what I checked and will NOT re-log (state of the DB after 5 waves):**

- **W1 (d1-front1):** BTB-X, PDIP, Hierarchical Prefetching, TRRIP, the measured front-end wall (Kanev ISCA'15 15–30% of slots; Song HPCA'21 SPEC17 L1I MPKI 0–11), Bullseye/IP-CaT pointers.
- **W2 (d1-front2):** Zen-5 SMT-pair decode correction, Michaud–Seznec–Jourdan sqrt law, µop-cache management family (UC-Check/CLASP/FURBYS/alternate-path), SMT-off loop buffer, predecode negative, Boomerang, PDede + BTB-organizations, AsmDB, EMISSARY/L2I-bypass, FTB lineage.
- **W3 (d1-front3):** Zen-5 2-ahead prediction, FDIP re-baselining (ISPASS'21/Twig/Entangling/miss-regions), LSD-vs-µop-cache verdict, memory-side predecode negative, JIT-code I-cache lane, compressed fetch (RVC/SonicBOOM/HAT), redirect latency (banked-BTB patents, Apple-M2 reverse-eng, APF).
- **W4 (d1-front4):** indirect-prediction 10.8% ceiling + ITTAGE successors, BOSS software-injected prediction, RAS/return prediction, loop-exit prediction (LTB/IMLI/patents), BTM warming + mode-keyed BTB, the priced DBT front-end requirements checklist.
- **W5 (d1-front5):** bytecode-dispatch metadata+lookahead (N5-1), HOT tables (N5-2), Jazelle post-mortem (N5-3), decompression-point placement (N5-4), Zcmt double-fetch (N5-5), Thumb-2 correction (N5-6), serverless cold-front-end / Ignite / Jukebox (N5-7), per-context predictor save/restore (N5-8).

I also checked the two mandate-named candidate gaps against every DB section and every sibling's dropped-threads list: **"fetch bandwidth for 512-bit vectors"** and **"instruction fusion rates as a front-end resource"** appear in NO wave's searched space, dropped threads, or staged entries (fusion is catalogued only as a decode *structure*, compendium F4; vector-width front-end demand appears nowhere). Those two are probed and closed below. Everything else in this report is audit, not discovery.

---

## 1. Coverage audit: what five waves actually covered

| # | Sub-lane | Covered by (DB entries) | Verdict |
|---|---|---|---|
| 1 | The front-end wall itself (size, regime, tier-shape) | D1F-5 (Kanev ISCA'15; Song HPCA'21) | **Closed** — real-code wall 15–30% slots; ≈0 on SPEC-shaped T1/T2 |
| 2 | BTB capacity/organization/prefetch | D1F-1/2, D1F2-6/7/8 (Boomerang→BTB-X→PDede→BTB-Org'23→Twig) | **Saturated** — family envelope ~1.3–1.4× on large-footprint T3; max() rule recorded |
| 3 | I-cache/L2I policy + SW/HW instruction prefetch | D1F-3/4, D1F2-8, D1F2-9 | Saturated for T3; small bands (+3–9%) |
| 4 | Decode width, purity, sizing law | D1F2-1/2 | **Closed** — Zen-5 "8-wide" is SMT-pair-wide; sqrt law caps single-thread gains at ~1.1–1.2× |
| 5 | µop-cache management/miss path | D1F2-3 (+UC-Check) | Saturated; +0.5–3% IPC class |
| 6 | Loop buffers / LSD | D1F2-4, D1F3-3 | **Closed** — industry retreat (Zen 4/5); power-only |
| 7 | Predecode (CPU-side and memory-side) | D1F2-5, N-F3-4 | **Closed** — scoped negative, both sides |
| 8 | Redirect latency / multi-block-ahead / alternate-path | N-F3-1, N-F3-7 | Saturated small (~5% class) |
| 9 | FDIP methodology / pre-2019 baseline discount | N-F3-2 | Closed (DB-wide discounting rule) |
| 10 | Compressed fetch / decompression placement | N-F3-6, N5-4/5/6 | Saturated; 1.0× on shipping ISAs, design-space value only |
| 11 | JIT-code I-cache/layout | N-F3-5 | T3-only, closed |
| 12 | Indirect-target prediction | D1F4-1 | **Closed** — 10.8% perfect-prediction ceiling, mostly harvested |
| 13 | Return prediction (RAS) | D1F4-3 | Closed — bounded ≤1–2% general, >5% deep-recursion segment |
| 14 | Loop-exit prediction | D1F4-4 | Closed — ≤1% general, 3–5% nested-loop segments |
| 15 | Software-injected prediction (BOSS; DBT outcome hints) | D1F4-2 | **Open-small** — DBT-emission variant remains [SPECULATIVE], falsifier specified, never run |
| 16 | DBT front-end requirements (guest-PC lookup, return bridging, invalidation, tagging) | D1F4-6 | Closed — priced checklist; verdict: DBT-as-optimizer, not standing DBT |
| 17 | BTM warming / predictor-aliasing for emitted code | D1F4-5 | Closed (small; warm-up-phase +2–5%) |
| 18 | Bytecode-dispatch path (tier-0 delivery) | N5-1/2/3 | Closed for modern cores (+3.2% class); mechanism-class insight recorded |
| 19 | **Predictor/front-end state persistence across short-lived processes** | N5-7/8 | **OPEN — the one unsaturated lane** (peer-reviewed 31–114% CPI cold, +43% restore; zero campaign-side measurement; composition with d8-os2 CRaC unpriced) |
| 20 | **Fetch demand of 512-bit/wide-vector code** | — never searched by waves 1–5 | **Probed this wave → closes at ~1.0× (CL-1 below)** |
| 21 | **Instruction-fusion *rates* as a front-end resource** | F4 (structure only); rates never priced | **Probed this wave → closes at ≤1.05× (CL-2 below)** |
| 22 | Microcode/rep-string fetch path; fetch-alignment muxing details | never searched | Named, judged negligible — folded under N2-5/N3 negatives and UC-Check's µcode accounting; no primary literature surfaced in any wave's searches; not worth a worker |

**Saturation verdict:** of the 22 sub-lanes in the division's space, **19 are closed or saturated**, 2 were never searched and now close at ~1.0× with this audit (CL-1, CL-2), and **exactly one lane remains genuinely open** (19: front-end/predictor state persistence — and it is open because it was only discovered in wave 5 and never tested on campaign workloads, not because the literature is thin). The division is closure-ready.

---

## 2. The two mandate-named gaps, probed and closed

### CL-1 — Fetch/decode demand of 512-bit-wide vector code [closes at ~1.0× for front-end bandwidth; one design-space caveat]

- **Mechanism/finding.** The wave-2 sqrt law (D1F2-2) prices fetch bandwidth per *instruction*; wide vectors change the *per-flop* economics in the direction opposite to the gap-hypothesis: wide vector ISAs reduce front-end pressure per operation because fewer, wider instructions deliver the same work. The measured shipping datapoint: on Zen 4, an AVX-512 instruction remains **a single µop through the entire front end and out-of-order machinery and is cracked into two 256-bit µops only at dispatch to the (256-bit) execution units** — so the front end needs 2 instructions/cycle, not 4, to saturate the vector units, and op-cache/rename/ROB hold one entry per instruction [MEASURED, third-party reverse-engineering: Chips and Cheese, "AMD's Zen 4 Part 1: Frontend and Execution Engine," 2022 — no vendor confirmation].
- **Intel side (honest flag).** Intel's documented behavior is the counterpoint: 512-bit uops are cracked into 2 µops and the µop-cache/DSB has documented restrictions on 512-bit delivery (Skylake-X era notoriously disabled DSB delivery for AVX-512 streams; vendor optimization-manual documentation records µop-cache/512-bit restrictions through Ice Lake/Golden Cove). My search surfaced the Intel optimization-manual change documents and the Chips-and-Cheese Golden Cove analysis, but the exact per-generation DSB/512-bit rule text was **not re-verified to manual line level within this worker's budget** — I therefore state only the vendor-documented class fact (cracking + DSB restrictions for 512-bit on Intel) as [SPEC, vendor-documented], and decline to quote a per-generation numeric penalty.
- **Novelty vs DB:** zero prior entries on vector-width ↔ front-end interaction; the DB's vector content is all back-end (SIMD lanes, FUs).
- **Single-core purity:** exact — per-core fetch path.
- **Honest gain band:** ~1.0× as a front-end *bandwidth* lever on Zen-class designs (wide vectors *reduce* front-end demand); the residual vector-front-end issue is **µop-cache capacity and code density** (EVEX length vs. µop-cache entries on Intel), which is already covered by D1F2-3's µop-cache family — the 512-bit datapoint is an *annotation* to that family, not a new lever. For the campaign's T1/T2 kernels: 1.0×. For the hypothetical-design space (architecture/proposals): a wide-vector ISA is front-end-*friendly*, one line of design guidance.
- **Implementation cost:** none (audit entry + one-line annotation to D1F2-3).
- **Cheapest falsifier:** fold into the shared EV-2 run: run one AVX-512/Zen-class vector kernel and one x86-64 Intel-512 kernel with front-end topdown; if front-end-bound slots <2% on both, closed permanently. ~1 hour as a rider.

### CL-2 — Instruction-fusion *rates* as a front-end resource [closes at ≤1.05× effective-supply term]

- **Mechanism/finding.** Fusion (macro: cmp/test+jcc; micro: load+op) was catalogued only as a decode *structure* (compendium F4). Never priced as a *front-end bandwidth resource* — i.e., as a multiplier on effective instruction supply that interacts with the sqrt sizing law. Measured rates from the literature: micro-fusion covers **~4–21% of µops in real programs** (e.g. 4% in sphinx3, 21% in leslie3D — measured census, J. Phys. Conf. Ser. 1740:012053, 2021 [ACADEMIC]); macro-fusable compare-and-branch idioms reach **~25% of the dynamic instruction mix** in branch-heavy code [ACADEMIC/secondary; consistent with Agner Fog's microarchitecture guide and Intel's optimization manual, which document macro-fusion as saving bandwidth "from decode to retirement"]; branch-frequency baseline ~10–15% of instructions. Together: fusion effectively raises front-end/decode supply by roughly 10–30% in µop-count terms on branchy code, less on tight numeric loops.
- **Novelty vs DB:** the *rate* dimension was never booked; only the mechanism (F4). The gap is real but small.
- **Evidence classes:** [ACADEMIC] (J. Phys. Conf. Ser. 2021 measured census), [VENDOR-grade] (Agner Fog microarchitecture.pdf; Intel SDM/optimization manual behavior; EasyPerl/EasyPef analyses are blog-grade and used only as corroboration).
- **Single-core purity:** exact (decode-stage mechanism, one thread).
- **Honest gain band:** **not a portfolio lever** — it is an accounting term: fusion is already active on every shipping core, so it is *inside every measured baseline*; booking it separately would double-count. Its only legitimate use is in the sqrt-law model (D1F2-2): fusion effectively raises instructions-per-fetch-block on branchy T3 code, slightly relaxing the taken-boundary constraint. Net portfolio effect if modeled explicitly: ≤1.05× on T3 models, 1.0× on T1/T2. **Verdict: close as an accounting annotation, never as a speedup line.**
- **Implementation cost:** zero (one sentence in the modeling notes).
- **Cheapest falsifier:** none needed beyond the existing shared EV-2 run; if desired, a fusion-aware µop-count census on one T3 binary (~2 h).

### Named-but-not-staged residuals (judged negligible, recorded so nobody re-pays the search)
- **Microcode/rep-string fetch path** (rep movs/stos escape the µop cache into MSROM): motivational material already inside UC-Check (D1F2-3); no modern primary literature surfaced in any wave; expected effect on our kernels ≈ 0. Not staged.
- **Fetch-alignment muxing / decode-mux details:** subsumed by the BTB-organization family (D1F2-7) and the predecode negative (D1F2-5). Not staged.
- **LCP (length-changing prefix) stalls:** x86-era pathology, subsumed by the D1F2-5 predecode negative and front3's N5-6 correction (variable-length *does* scale); no modern measurements surfaced; not staged.

---

## 3. Division-closing honest summary

**What the division established, in one paragraph.** The front-end lane is **real-shaped but tier-concentrated**: a measured 15–30% front-end-stall fraction exists on large-footprint real code (Kanev'15, AsmDB'19) and ≈0 on the campaign's kernels; every cure found in five waves (BTB organization/prefetch family, µop-cache management, I-cache policy, indirect/return/loop-exit prediction, compressed fetch, bytecode dispatch) is T3-concentrated with single-digit-to-~1.4× bands, with three structural corrections shipped to the DB (Zen-5 decode purity, the sqrt sizing law, the FDIP baseline-discount rule). The single largest residual in the whole division is **not a technique but an absence of measurement**: the division-wide shared falsifier (the EV-2 PMU top-down on our own kernels + one large binary) has never run because it is environment-blocked, so every band in the 46 DB entries rests on third-party simulation and literature anchors.

**Where the division's value lands in the campaign model.** In the composition accounting, the front end contributes: **f ≈ 0 (T1/T2) / 10–30% (T3) as a serial fraction** — a *cap* on other levers, not a multiplier — plus one composable T3 family (joint I$/BTB prefetch + software hints, max ~1.3–1.4×) and one open mechanism class (predictor-state persistence, +43% on its measured regime). This is consistent with, and now fully audited against, the Phase-6 SYNTHESIS front-end lines.

---

## 4. Residual-risk list (what would change the division's verdict, ranked)

1. **The shared EV-2 PMU top-down falsifier has never run (environment-blocked).** Every band in the division — including the load-bearing "f ≈ 0 at T1/T2" claim — rests on third-party simulation/literature, zero first-party counters. One unlock (Xcode/sudo/Linux perf rerun) prices or kills ~20 DB entries in one run. *This is the division's single decisive experiment and it is still pending.*
2. **Lane 19 (predictor/front-end-state persistence) is open and unmeasured on campaign workloads.** +43% / 31–114% CPI bands are gem5 [ACADEMIC]; the N5-7/N5-8 falsifier (perf cold-vs-warm on a short-lived process) has never run; its composition with d8-os2's CRaC checkpoint-restore is unpriced. If the campaign's T3/serverless segment matters, this is the only front-end lane that can still move a portfolio number by double digits.
3. **Single-source anchors with red-team flags still open:** the 3× cold-vs-warm BTB figure (arXiv 2408.12592, single study, flagged by front4); N5-1's +3.2% (arXiv 2026, author-reported sim, venue unconfirmed); Zen-5 2-ahead and Zen-4 single-µop-512 datapoints rest on one reverse-engineering outlet without vendor confirmation (they are, however, mutually consistent with Seznec ASPLOS'96 and vendor ISA docs respectively).
4. **Cross-family composition inside the front end is unmeasured** (accuracy × bandwidth × decode-bypass × persistence): the max() rule within families is recorded, but the across-family composition is assumed, never measured anywhere. Front-end levers are capped by (1−f) anyway, so the exposure is bounded.
5. **The DB-wide FDIP discount rule (N-F3-2) was recorded but never audited entry-by-entry** against the compendium's pre-2019 fetch numbers; any future portfolio assembly using old I-prefetch numbers should apply it mechanically.
6. **The Intel 512-bit/DSB per-generation behavior** was not verified to manual line level here (stated honestly in CL-1); if a design-space proposal leans on Intel 512-bit front-end behavior, verify against the optimization manual text first.
7. **BOSS-style DBT-emitted outcome hints (D1F4-2) remain [SPECULATIVE]** — the only mechanism class whose staged form has never been prototyped even at falsifier scale; its falsifier is a one-day DBT-pass experiment.

**Dropped in this audit (rule 2):** no claims invented; the imprecise phrasing in the Intel-512 search synthesis was *not* quoted as a measurement; no per-generation Intel DSB penalty numbers are recorded; no "instruction-fusion speedup" number is booked anywhere (it would be double-counting).

---

## Final coverage table (division d1 — closed)

| Sub-lane | Entries | Best measured/anchored band | Tier | Status |
|---|---|---|---|---|
| Wall size | D1F-5 | 15–30% slots real code; ~0 on T1/T2 | methodology | closed |
| BTB organization/prefetch | D1F-1/2, D1F2-6/7/8 | ≤ ~1.4× envelope (max-rule) | T3 | saturated |
| I$ policy/prefetch | D1F-3/4, D1F2-8/9 | +3–9% | T3 | saturated |
| Decode width/sizing | D1F2-1/2 | ≤1.1–1.2× (sqrt law) | correction/model | closed |
| µop-cache mgmt | D1F2-3 | +0.5–3% IPC | T2/T3 | saturated |
| Loop buffers/LSD | D1F2-4, D1F3-3 | 1.0× IPC; power-only | T2 | closed |
| Predecode (CPU+mem) | D1F2-5, N3-4 | 1.0× (negative) | — | closed |
| Redirect latency / 2-ahead / APF | N3-1, N3-7 | ~5% class | T3 | saturated |
| FDIP methodology | N3-2 | discount rule | methodology | closed |
| Compressed fetch | N3-6, N5-4/5/6 | 1.0× shipping ISAs | design-space | saturated |
| JIT I$ layout | N3-5 | 5–15% on managed T3 | T3 | closed |
| Indirect prediction | D1F4-1 | 10.8% ceiling; 1–3% residual | T2/T3 | closed |
| Return prediction | D1F4-3 | ≤1–2% general | T2 | closed |
| Loop-exit prediction | D1F4-4 | ≤1% general | T2 | closed |
| Software-injected prediction | D1F4-2 | 1–5% (SPECULATIVE DBT form) | T3 | open-small |
| DBT front-end requirements | D1F4-6 | 10% DBT tax, enumerated | T3 | closed |
| BTM warming | D1F4-5 | +2–5% warm-up phase | T3 | closed |
| Bytecode dispatch | N5-1/2/3 | +3.2% IPC (tier-0) | T3 | closed |
| Predictor-state persistence | N5-7/8 | +43% (serverless regime) | T3/serverless | **OPEN** |
| 512-bit vector fetch demand | CL-1 (this audit) | ~1.0× (reduces pressure) | audit | closed |
| Fusion rates as resource | CL-2 (this audit) | ≤1.05× accounting term | audit | closed |

**Division verdict: CLOSED.** 20 of 22 sub-lanes closed or saturated; one open-small (D1F4-2); one genuinely open (N5-7/8, pending one falsifier run). No un-searched space with expected portfolio value remains in the division.

---

## TOP-3

1. **The division's decisive remaining act is one shared measurement, not a technique:** the EV2 PMU top-down run (front-end-bound slots, I$-miss/BTB/µop-cache/indirect/return-mispredict counters on our T2 kernels + one large legacy binary) has never run (environment-blocked) and prices-or-kills ~20 DB entries including the load-bearing "f ≈ 0 on T1/T2" claim. Until it runs, every front-end band in the DB is literature-grade, and the division should be quoted as *closed-modulo-EV2*.
2. **The one genuinely open lane is predictor/front-end-state persistence (N-F5-7/8)**: +43% avg / 31–114% CPI cold-state bands from peer-reviewed ISCA'23/MICRO'23 primaries, discovered only in wave 5, never tested on campaign workloads, and unpriced in composition with d8-OS2's CRaC checkpoint-restore — the only front-end mechanism that could still move a portfolio number by double digits, and its falsifier is a one-run perf experiment.
3. **The two mandate-named gaps both close at ~1.0×, with one reframing value:** (CL-1) wide (512-bit) vectors *reduce* front-end pressure — Zen 4 keeps AVX-512 as a single µop through the entire front end (cracked only at dispatch), so "fetch bandwidth for vectors" is a design-space note, not a wall; (CL-2) instruction-fusion rates (4–21% µop-level, up to ~25% compare-and-branch mix) are already active inside every shipping baseline and must be booked as a ≤1.05× accounting annotation, never as a speedup — booking them separately would double-count.

— d1-front6, division d1 closed.
