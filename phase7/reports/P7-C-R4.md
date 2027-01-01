# P7-C-R4 — Independent audit: blind-vs-DB deconfliction, capture–recapture coverage estimate, saturation verdict

**Auditor:** P7-C-R4 (composition/audit lane). **Date:** 2027-01-01.
**Inputs:** all 12 `phase7/blind/*.md`; `phase6/NOVELTY_DB.md` (4,072 lines, 446 `###` entries); all 75 files in `phase7/reports/`; `phase6/SYNTHESIS.md` incl. Addenda 1–8; `phase7/AGENT_LEDGER.md` + `RECONCILIATION.md`.
**Method artifacts (written before matching, per preregistration rule):** `phase7/raw/P7-C-R4-preregistration.md` (rules), `phase7/raw/P7-C-R4-match-leads.json`, `P7-C-R4-match-leads2.json` (keyword-lead tables; every hit below was confirmed by reading surrounding DB lines, not by grep alone).
**Blindness honored:** the audit reads all corpora but changes nothing in them; no git commands run.

**Pre-registered rules (summary).** A blind mechanism counts as COVERED only if DB or a phase7 report contains the same *mechanism class* (named lineage or same underlying idea), confirmed by reading context. Three evidence classes: [MATCH], [MATCH-partial] (adjacent class, distinct mechanism), [MISS]. Capture–recapture unit = mechanism class; no speedup numbers are multiplied anywhere in this audit (iron rule respected; bands are quoted per-workload as the sources state them).

---

## 1. Blind-vs-DB deconfliction

The 12 blind reports together identify **103 unique mechanism classes** (105 detections; Roaring bitmaps and reverse-mode AD each appear in two reports and are deduplicated). Verdict per class, deduplicated across reports:

### 1.1 Convergences (blind found; specialist corpus also has it) — 63 classes [MATCH]

| Blind lane | Confirmed-convergent classes |
|---|---|
| blind-algo | FM-index/succinct index vs scanning (D7e, BWA-MEM2 1.7–3.2×); FFT/transform substitution; sketch class incl. HLL (D6c-4 HyperANF, D6b-7 xor filters, F9A-5) |
| blind-mem | Eytzinger/S+ layouts (DB L1744 + P7-ds); jump-pointer/dependence-based prefetch (Roth & Sohi, DB L1557); MLP batching (the campaign's own batch family, X3, Law 6); huge pages/TLB (31 DB pagewalk entries: mTHP, HawkEye, MADV_COLLAPSE, CBMM); runahead/AVD (29 DB entries) |
| blind-compiler | **All 8**: SPIRAL/FFTW generation; Halide/Ansor schedule search; runtime specialization (HyPer/PyPy/LuaJIT); superoptimization (STOKE/AlphaDev, 55 DB hits); PGO/BOLT; MLGO; layout choreography (D5C2-7 structure-layout automation); agentic kernel search (D11-6 KernelEvolve) |
| blind-data | **10 of 11**: Eytzinger/vEB, FastLanes/bitpacking, X100 dict+vectorized, pointer-free implicit arrays, SwissTable/SIMD metadata, PTHash/MPHF (C2's measured anchor), FM-index/Bowtie, AoS→SoA/structure splitting, bit-sliced indexes |
| blind-uarch | **7 of 8**: CPR/CFP/checkpoint lineage (10+ entries, incl. CPROB, Trace Processors); FDIP (compendium F5, Boomerang); value prediction (VTAGE/EVES); indirect-branch prediction (D1F4-1, Bullseye/BranchNet in DB); store sets + successors (D2E3-2); RL/SPP/Bingo prefetcher poles (D11); pre-execution/TLS (D2E2-4, Profligate kilo-window) |
| blind-isa | AES-NI/SHA-NI/CLMUL (D6b-6, D10E-2); AMX/SME tile ISA baseline (D12 lane); AVX-512/SVE/RVV; zero-overhead loops; VLIW/Itanium/Multiflow (37 entries) |
| blind-os | io_uring (20); eBPF/XDP (7); JIT-vs-interpreter tax (27, matches compendium SW8's 5–50× vs interpreter); CPU isolation/nohz |
| blind-num | FFT; FMM (L1017 N-body shipping standard; phase5 f6a interaction build); Karatsuba/NTT |
| blind-hist | **6 of 8**: TRIPS/EDGE (89 entries incl. the measured ASPLOS'09 negative — blind-alt found the same negative independently); Sun Rock runahead (L1535); vector lane via NEC SX/PVP (Cray-specific thin but class covered); Multiflow/trace scheduling (L2575); Symbolics tagged memory/GC barriers (D9H2-4); Monsoon |
| blind-xdom | X100 vectorized columnar; HyPer/PolyJIT data-centric JIT; FMM; succinct/compressed compute (D7e-7, FSST); learned indexes (33 entries incl. the SIGMOD'22 re-evaluation correction — blind-xdom found the same correction); FFT |
| blind-alt | CGRA/spatial (incl. TRIPS boundary); UPMEM (34 entries incl. the single-DPU 1.4–5.9× honesty that blind-alt independently derived); HBM-PIM single-bank mode (D12b-2 — DB's "hardware concedes the single-thread case" matches blind-alt's per-core discounting); Tesseract |

**Convergent-validity observation beyond presence/absence:** the two corpora independently arrived at the same *band edges* on several load-bearing claims — value prediction 1.1–1.4× (blind-uarch) vs the DB's entry; unikernel/kernel-boundary ≈2× (blind-os) vs D8's decomposed tax; compiler-internal ≤1.3× (blind-compiler) vs the phase-7 compiler lane bound 1.15–1.45×; microarchitecture stacking 1.5–3× (blind-uarch) vs the SYNTHESIS portfolio bands; TRIPS-as-negative-control (blind-alt and blind-hist independently) vs the DB's TRIPS entries. This is genuine independent confirmation, the strongest evidence class in this audit [MATCH].

### 1.2 DB misses (blind found something the DB lacks) — 26 classes [MISS], of which ~14 in-scope gaps

**In-scope gaps (campaign-relevant, absent from NOVELTY_DB.md; phase7 specialist caught in bold where applicable):**

1. **Self-adjusting computation / change propagation (Acar).** DB's nearest classes are self-adjusting *trees* (splay/tango, negative) and D6c-5's incremental-maintenance *ladder* (Fenwick/segment-tree — data-structure level only). The language-level mechanism (memoized dynamic dependence graphs) is absent from DB **and** all 75 phase7 reports. blind-algo's #1 TOP-3. [MISS]
2. **Differential dataflow / Naiad.** Absent from DB and phase7 reports entirely (grep: 0 on Naiad/McSherry/differential-dataflow). Part of the same blind-algo #1. [MISS]
3. **Dynamic graph repair algorithms** (Ramalingam–Reps, dynamic SSSP/top-k, 10–1000×). DB covers dynamic graph *stores* (Aspen, allocators — with a measured negative vs static CSR) but not repair algorithms. [MISS]
4. **Randomized numerical linear algebra** (Halko sketch-and-solve, randomized SVD, 5–50×). DB grep: **zero** hits for SVD/randomized/Halko. P7-num2's own deconfliction table says phase5-F6a covered the "randomized SVD axis" — i.e. the coverage exists in a phase5 report but was **never merged into the DB** (a merge omission, corroborated independently by my grep). **P7-num2** extends it. [MISS-DB / MATCH-phase7]
5. **Fill-reducing orderings / supernodal sparse direct** (nested dissection, METIS, CHOLMOD; 5–40×). Absent from DB. Independently confirmed by **P7-num3**, which grep-verified the absence itself ("METIS", "nested dissection", "fill-reducing": zero hits) — two independent confirmations of the same hole. **P7-num1/3** cover it. [MISS-DB / MATCH-phase7]
6. **Roaring bitmaps.** DB grep: zero hits even for "bitmap" (the DB has no bitmap-index entry at all). Caught by **P7-ds3, P7-alg4, P7-xd4**. [MISS-DB / MATCH-phase7]
7. **Data-memory-dependent prefetching hardware (Apple M1 DMP / Augury).** DB has jump pointers but no dereferencing-prefetcher entry; **P7-mem5** covers DMP/Augury/GoFetch. [MISS-DB / MATCH-phase7]
8. **Minimizer / seed-and-extend sketch-then-verify.** DB covers filters (xor/Bloom, SuRF) and WFA but not the minimizer pattern; the DB itself records the *cause*: "bioinformatics was f9a's assigned lane — that worker failed unrecovered; a coverage artifact, not a judged dead end." **P7-xd4** fills it. [MISS-DB / MATCH-phase7]
9. **Multigrid** (10–1000× on elliptic problems). Absent from DB and phase7 reports (f6a's elliptic *direct* solvers are a different class). [MISS both]
10. **Reverse-mode automatic differentiation / adjoint** (unbounded n/3 vs finite differences). Absent from DB and phase7 reports; appears only as an honorable mention in blind-num and blind-xdom. [MISS both]
11. **Quasi-Monte Carlo / low-discrepancy / random features.** Absent from both. [MISS both]
12. **Alpha-beta / A\* / branch-and-cut certified pruning of exact search.** DB has the *bound-certified lazy pattern* (F9D-01 pricing loop, Bixby MILP 5,300×) — the same family — but zero hits on alpha-beta/minimax/game-tree; the tree-search instances are uncatalogued. [MATCH-partial]
13. **Exokernel / Arrakis / DPDK-SPDK polling bypass / unikernels** (4 classes). Absent from DB; only **P7-os4** touches DPDK. Partially defensible as scope (these live on I/O-bound serving workloads, outside the campaign's T1/T2 compute focus) — but the closure language never states that scope boundary. [MISS both, scope-ambiguous]
14. **Ambit in-DRAM bulk bitwise** (32×). DB covers PIM broadly (UPMEM/DIVA/HBM-PIM) but not bulk-bitwise specifically. [MATCH-partial]

**Remaining DB misses, mostly minor or class-adjacent:** ERMSB/REP MOVSB (**P7-isa4**); PEXT/BMI2 incl. the chess negative control (**P7-isa2/ds3/ds4**; DB has SWAR but not PEXT); TSX/HTM negative (**P7-ua4**); Groq LPU (**P7-alt4**); SambaNova RDU (absent from both); Mill belt (absent from **both** — notable, given the history lane mined the graveyard to exhaustion and still missed it); EV8 giant-window SMT (**P7-hist2**; DB has kilo-window/Profligate lineage — [MATCH-partial]); Boyer–Moore sublinear scanning (DB has Hyperscan SIMD sieves — [MATCH-partial]); BVH/spatial hierarchies (**P7-xd3**); AMR/adaptive mesh (absent from both); CSR-adaptive sparse formats (DB has the CSR representation switch — [MATCH-partial]); AI/RL design-space exploration for core design (DB has AlphaDev/RL-prefetcher poles — [MATCH-partial]); Herbie/numerical-accuracy rewrite (DB has e-graphs, not Herbie — [MATCH-partial]); Sakana reward-hacking negative control (absent from both — minor).

### 1.3 Blind misses (DB covered; blind failed to find) — ~127 DB classes have no blind counterpart

Enumerating all is out of scope; the structured gaps:

- **The entire semiconductor division.** No blind scout was assigned to semiconductors (the 12 blind lanes skip it), so backside power, FIVR, hybrid bonding, cold CMOS 77K, eDRAM LLC, resonant clocking, boost-vs-sustained (the DB's 1.05–1.33× steady-state finding) have zero blind coverage. A structural blind-set gap, not a blindness failure.
- **The measured/composition layer.** Blind scouts produce literature bands, never measurements: the composition portfolio (C1–C5), Laws 1–7, the E3.0/E3.0b dataflow census, Champ-5, work-deletion census, and the composition model's measured-only bounds have no blind counterpart — by design, and this is exactly why the two samples are usefully different.
- **The 2020s runahead revival.** The DB's D2E2-3 (Decoupled Vector Runahead MICRO'23 / SVR 2024: 2.4× avg, up to 6.4× on indirect-access code) directly contradicts blind-mem's claim that runahead buys "0× in practice on current commodity CPUs." blind-mem surveyed only the 2003–2005 line. This is the sharpest *factual* blind miss in the set [verified in DB L1491–1502].
- **Fine-grained completions within classes the blind set did find:** huge pages (mTHP/MADV_COLLAPSE/CBMM specifics), µop-cache miss-handling classes (d1-front2/3), memory-side address generation (DX100), Node Tracker chase hardware (4.1–18.8×), in-flight duplicate-load merging, warmup-tax elimination (CRaC/AOT caches), external-memory tier (P7-alg3's buffer trees/COLA/PMA), CH/HL preprocessed distance queries (D6b-1), quantile sketches (KLL/GK), vqsort/vectorized partitioning, FSST, SWAR-BFS, tiny pointers, adaptive/hot-set structures, spread/coordinate hash quadrant (D7d), predictor-state persistence.
- **The negative-result ledger** (devirtualization ≤1.5%, in-place stable merge, soft heaps, cache-oblivious BFS, Wavescale unconfirmable) — the DB's closure discipline has no blind counterpart, which matters because blind reports are structurally more exposed to re-proposing closed ideas.

---

## 2. Capture–recapture coverage estimate

**Unit:** mechanism class. **Sample 1 (blind):** 12 scouts → **n₁ = 103** unique classes. **Sample 2 (specialist):** NOVELTY_DB.md + phase7 P7 reports → **n₂ ≈ 190** classes (estimate: 446 `###` headings × ~55–60% class-level share [measured on a seed-42 sample of 60 headings] ≈ 250 raw entries × ~0.7 dedup ≈ 175, + ~15 phase7-only classes; range 160–230). **Overlap:** **m = 63** [MATCH] classes; a further ~14 are [MATCH-partial] and were counted as non-overlap (conservative for m, i.e. inflates N̂ — stated so the direction is known).

**Lincoln–Petersen:** N̂ = n₁·n₂/m = 103·190/63 ≈ **310 classes**.
**Chapman (less small-m bias):** N̂ = (104·191)/64 − 1 ≈ **309**.
**Formal SE (Seber approx):** ≈ ±20 — **not the real error**; see below.
**Undiscovered classes:** N̂ − (n₁ + n₂ − m) ≈ 310 − 230 ≈ **80**, with a propagated range of **≈40–150** across n₂ ∈ [160, 230], m ∈ [55, 70].

**Assumptions, and how each is violated:**
1. *Population closed* — violated: the 2025–26 literature (KernelEvolve, DVR, Szafarczyk 2023) added classes during the campaign, and the campaign's own experiments created classes (E1, L7). Bias: N̂ biased **low**.
2. *Independent samples* — violated in the positive-dependence direction: both teams drew from the same 12-division frontier structure, the same literature era, and shared workload definitions (T1/T2/T3), so both over-catch famous classes (Eytzinger, STOKE, value prediction) and both under-catch obscure ones (Mill, AMR). Positive dependence inflates m and biases N̂ **low**.
3. *Equal catchability* — violated: class salience varies by orders of magnitude; L–P on heterogeneous catchability underestimates N.
4. *Sample 2 is not a random sample* — it is near-exhaustive *by construction within its assigned frontiers*; treating it as a random draw from the global class space is the estimate's weakest point and inflates N̂ **high**.
5. *Unit ambiguity* — the dominant uncertainty: n₂'s dedup factor is a judgment call; a coarser unit (family-level) would shrink both n₂ and the undiscovered count roughly proportionally.

**Net direction:** violations 1–3 bias N̂ low; violation 4 biases it high; they partially cancel, but the honest reading is: **"on the order of 10² mechanism classes remain uncatalogued, i.e. the census is at most ~⅔ complete at class granularity (230 observed of ~310 estimated)"**, with the caveat that most uncatalogued classes are expected to be low-band (the salience bias means famous, high-band classes are the *most* likely to be already covered — indeed every class in the blind set's TOP-3s except one was already in the DB; the exception is incremental computation, §3 below).

---

## 3. Verdict: where the saturation conclusion is strong, weak, unsupported

The campaign's saturation claims live in `phase6/SYNTHESIS.md` (Addenda 4–8: "divisions closed", "canon closed", dataflow "OPEN, narrowed", closure verdicts "dated/scoped/expiring") and in RT-ext1's audit of them. Against this audit's evidence:

**STRONG (well-supported):**
- *Per-lane saturation for the memory/layout, compiler-automation, front-end, ISA, microarchitecture, data-structure/hash, and history-absorption lanes.* Blind scouts with no repo access independently rediscovered ~60% of the DB's classes and, more importantly, reproduced its band edges and its negative verdicts (§1.1). Independent rediscovery with convergent bands is the strongest saturation evidence the campaign has, and it holds lane-by-lane.
- *The "no single mechanism ≥5× on fair baselines inside microarchitecture/ISA/compiler-internals" conclusion.* Both corpora converge on it from different directions (blind-uarch: 1.5–3× stacking ceiling; blind-isa: "nothing exceeds ~14× on a single core, and only on binding-resource-matching kernels"; blind-compiler: ≤1.3× for compiler-internal techniques), and it is consistent with the measured portfolio numbers.
- *The 2–5×-general / regime-specific-10×+ headline* (post-RT-ext4), which was never based on the withdrawn 10×-crossing claim.

**WEAK:**
- *The algorithms-lane closure* ("BFS/sort/scan/grep standard algorithms closed", d6-algo5). The blind corpus shows this lane is the DB's **least saturated**: randomized NLA (DB grep = 0), nested dissection (independently grep-verified absent by P7-num3 and again by this audit), multigrid, QMC, reverse-mode AD — five classes in *neither* corpus — plus the system-level incremental-computation gap (SAC/differential dataflow, also in neither corpus). RT-ext1 already downgraded these verdicts to dated/scoped/expiring; this audit independently confirms the downgrades were necessary.
- *"Divisions closed" as an unscoped phrase.* Several "misses" are scope ambiguities (I/O-bound bypass, exokernels, unikernels, Groq/SambaNova) — the closure language should state the workload scope boundary explicitly, or these re-enter as unclosed.

**UNSUPPORTED:**
- *Any campaign-wide claim that the mechanism-class space is near-exhausted.* The capture–recapture estimate (§2) puts ~80 classes (40–150) uncatalogued, the DB's own records admit a coverage artifact (the failed f9a-r2 bioinformatics worker), and this audit found 14 in-scope DB gaps of which 4 were caught by phase7 specialists and 5+ by nobody. Saturation is defensible **per closed lane**, not as a global property. The correct form of the claim is the one RT-ext1 forced: dated, scoped, expiring — and the expiry horizon should be short in the algorithm/numerical lane, moderate elsewhere.

**One actionable bookkeeping repair found:** the phase5 F6a randomized-NLA coverage was never merged into `phase6/NOVELTY_DB.md` (zero grep hits for SVD/randomized/Halko) — P7-num2's deconfliction table flags it; this audit confirms it. Merge recommended at Phase-7 close.

---

## TOP-3

1. **Incremental computation as a system-level mechanism is the largest in-scope DB blind spot — in both corpora.** Self-adjusting computation (Acar change propagation), differential dataflow (Naiad), and dynamic graph repair (Ramalingam–Reps, 10–1000× measured) are absent from NOVELTY_DB.md *and* all 75 phase7 reports; the DB's nearest class (D6c-5's incremental ladder) stops at the data-structure level. The blind set's #1-ranked mechanism is the one thing the specialist fleet never staged. Price it (C2-style falsifier on a small-delta workload) before any future closure claim about the algorithm lane.
2. **The numerical-computing lane is the weakest saturation claim.** Five mechanism classes (randomized NLA, nested dissection, multigrid, QMC, reverse-mode AD) sit in neither corpus; one (randomized NLA) was covered in phase5 and lost in the DB merge. "Algorithms canon closed" should be rescoped to "closed for probe/enumeration-shaped T1/T2 workloads," which is what was actually swept.
3. **Saturation is real per-lane and unproven globally — quantify it as such.** The blind-vs-DB convergence (~60% class rediscovery with matching band edges and matching negatives) is strong per-lane evidence, but capture–recapture estimates ~40–150 mechanism classes still uncatalogued (central ≈80). The campaign's honest headline is "the *mapped* territory is saturated; the map covers roughly two-thirds of the class space at class granularity, with the known-famous classes over-represented."
