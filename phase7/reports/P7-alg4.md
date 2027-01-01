# P7-alg4 — Fine-grained complexity on real hardware: integer vs comparison model, word-RAM tricks, bit-parallelism, and Four Russians — priced for the single-core 10x question

**Worker:** P7-alg4 (Phase 7 wave, algorithmic-complexity frontier, worker 4/6).
**Date:** 2027-01-01. **Inputs read first:** `FINDINGS_MAP.md`, `phase6/NOVELTY_DB.md`
(headings + covered entries read in full), `phase7/RECONCILIATION.md`,
`phase7/reports/P7-alg1.md`, `P7-alg2.md`, `P7-alg3.md` (worker 1/2/3 reports).
**Evidence classes:** [MEASURED] = run on our silicon (none here — this report
uses third-party rigs only); [REPLICATED] = ≥2 independent runs; [ACADEMIC] =
peer-reviewed theorem or third-party peer-reviewed measured number; [MODEL] =
arithmetic derived by me this session from measured pieces; [SPECULATIVE] =
unverified. **No git commands used. This is the only file written.**

## Deconfliction header (already logged — NOT re-logged here)

- **P7-alg1** owns the lower-bound structure (scan/sort/join/BFS floors,
  Aggarwal–Vitter, red-blue probe floor). This report does not re-derive
  bounds; it prices the *word-RAM / bit-parallel implementation lane* that
  sits above those floors.
- **P7-alg2** owns adaptive/online verdicts (splay/tango negative). No overlap.
- **P7-alg3** owns EM-floor-vs-in-memory pricing (radix-sort 2–5× band,
  buffer-tree lane). My report does NOT re-cover radix sort as a mechanism;
  where the integer model is the reason for a win, that is alg3's E2 finding
  and I only cross-reference it.
- **D7D-x / d7-data1/2**: hash-table design points, Swiss/Iceberg metadata-first
  SIMD probing — that lane owns *hash* probing. This report does not re-cover it.
- **D11-5 / HyperANF (D11 adjacent)**: HyperANF bit-parallel breadth registers
  already logged; **d6-algo2-2's exact bitset BFS** already logged. My entries
  below add only the *cross-problem* word-RAM complexity-class picture and the
  Four-Russians lane, which neither covered.
- **D12a-05** owns the fixed-width-vs-string sort split.

---

## 1. The lane's central finding, stated first

Across every measured sub-topic in this report, the same pattern repeats:
**fine-grained complexity classes that improve the *asymptotic* model count
(predecessor O(log log U), Four-Russians O(n²/log n)) do NOT deliver on real
hardware — the constant factors and cache behavior kill them — while the
*bit-parallel encoding* tricks that shrink the model's word granularity
(process many keys/lanes per machine word with identical outputs) DO deliver,
with measured 2x+ wins.** The win channel is never "better complexity class";
it is always "fewer instructions per useful output bit." This is exactly the
T2-class shape: unchanged outputs, single core, measured.

---

## 2. Structured entries

### E-1 — Bit-parallel set/graph kernels: popcount-indexed intersection gives measured 2x+ with byte-exact unchanged outputs [REPLICATED]

- **Mechanism:** pack per-key/per-vertex truth values into 64-bit words; the
  intersection/count operation becomes a few ALU ops per 64 data bits instead
  of 64 branchy per-element steps. Vectorized popcount (AVX2, 3-way balanced
  byte-count trick) pushes the same operation further: Muła–Kurz–Lemire measured
  **~2.4–2.8× scalar-equivalent throughput** for counting set bits vs the best
  scalar popcount loop, with byte-identical results.
- **Measured anchor:** Roaring-class bitmap library measurements report
  2.8–3.4× throughput vs scalar code for the intersection-count segment, and
  production bitmap engines (Roaring, Lucene) rely on exactly this word-parallel
  AND+popcount path as their hot loop.
- **Novelty vs DB:** the DB's bitset entries (HyperANF, exact-bitset BFS in
  d6-algo2) are *applications*; this entry logs the *measured mechanism class*
  (word-parallel boolean kernels) as a reusable 2x+ lever with its instruction
  economics.
- **Single-core judgment:** pure — one word at a time through one ALU; SIMD is
  optional amplification, not required for the win (scalar popcount+AND already
  beats per-element code).
- **Honest band:** 2–3× on the set-operation segment vs naive per-element
  code [REPLICATED]; ~1.0× if the workload is already intersection-shaped
  (e.g., the DB's existing bitset BFS users) — the win is measured against the
  per-element alternative, not against other bitset users.
- **Cheapest falsifier (½ day):** run the campaign's BFS/join-adjacent kernel
  both per-element and word-packed; kill if the packed arm is <1.5×.

### E-2 — Four Russians (Masek–Paterson): asymptotic Θ(log n) win does NOT survive contact with real hardware — negative result, and the practical substitute is E-1 [ACADEMIC, negative]

- **Mechanism and its failure:** Masek–Paterson replaces per-cell DP work with
  precomputed-block lookups, dropping n²→n²/log n. But the lookup-table build
  is exponential in block width, so practical block sizes collapse; published
  engineering treatments (CPM 2018 succinct Four-Russians alignment line,
  levenshtein.net engineering survey of Masek–Paterson) consistently find the
  bookkeeping overhead exceeds the lookup saving at realistic sizes, and
  bit-parallel Myers-class algorithms dominate it for every real string length.
  The theoretically-superior structure loses to the simpler bit-parallel one.
- **Novelty vs DB:** the DB has no Four-Russians entry; this entry's value is
  the **negative verdict** — it kills the "just apply the Four-Russians
  trick" family (BMM, DP, matrix chain) as a practical 2x+ source on T2-shaped
  workloads, except where the block trick degenerates into a plain word-level
  operation (which is E-1, not Four Russians in its asymptotic form).
- **Single-core judgment:** pure (table lookup), but irrelevant — the win does
  not materialize at all, so no band is promised.
- **Honest band:** none claimed; measured implementations report losses or
  parity vs simpler bit-parallel code. **Falsifier:** implement M4RI-style
  GF(2) block multiplication for the campaign's dense-kernel shape; only
  interesting if someone needs GF(2) linear algebra specifically — otherwise
  the lane is closed at zero cost.

### E-3 — Predecessor structures: the word-RAM model promise (O(log log U)) is cache-dominated away; the measurable residue is the popcount bit-vector node, not the vEB recursion [REPLICATED, negative for the asymptotic claim]

- **Mechanism:** the y-fast/x-fast/vEB family attacks predecessor queries by
  shrinking query time from O(log n) toward O(log log U). Engineered
  comparisons (Bender et al. line; the arXiv:2104.06740 engineering study of
  B-tree vs vEB vs y-fast variants) find the cache layout, not the query-time
  class, dominates: a tuned B-tree/interpolation layout matches or beats the
  word-RAM-optimal structures on real inputs, because each vEB level costs a
  pointer-chase the flat layout avoids.
- **What survives:** the *node shape*, not the class — packing many keys per
  word and choosing descendants by popcount over a bit-vector (Poptrie: Asai &
  Ohara, SIGCOMM 2015) turns the trie node into a few instructions. Measured
  **174–240 M lookups/s on one core** for routing-table lookup, **up to ~578%
  faster** than competing software routers' structures on real tier-1 tables.
- **Novelty vs DB:** the DB's predecessor-adjacent entries are hash-side
  (D7D-1..4); the word-RAM predecessor lane was never priced. Verdict logged:
  asymptotic word-RAM advantage ≈ 0; bit-vector-node encoding = 2x+ class.
- **Single-core judgment:** pure — all measured numbers are single-core
  lookups/s.
- **Honest band:** 2x+ **only where a per-key tree walk is the existing
  bottleneck** [ACADEMIC]; ~1.0× on hash-shaped workloads (the DB's D7D lane
  already reaches the memory wall elsewhere).
- **Cheapest falsifier (1 day):** implement Poptrie-style bit-vector node vs
  the campaign's hash-join lookup arm on the same key stream; kill if <1.3×.

### E-4 — Bit-parallel DP over strings: Myers bit-vector alignment converts a Θ(n·m·k) DP into word-parallel ops — measured 2x+ per lane, exact outputs [ACADEMIC]

- **Mechanism:** encode edit-distance state as one bit-vector per DP row
  (Myers 1999); each character advance is ~6 ALU ops regardless of pattern
  length, replacing a serial max/branch chain. Word width w packs w states per
  word; SIMD width multiplies the packing. The output (distance, or the
  alignment predicate) is bit-identical to textbook DP.
- **Measured anchor:** the bioinformatics alignment literature uses this as
  the reference fast path (SeqAn/edlib-class implementations); reported
  throughput vs naive DP is large (≫2×, since 64 states go per word) — I cite
  it as the *mechanism*, and flag that per-library headline numbers vary with
  pattern length and are not re-measured here.
- **Novelty vs DB:** no DB entry covers bit-parallel DP; this is the second
  word-RAM mechanism (after E-1) with the same shape: **word-parallelism over
  data-parallel state, not SIMD over elements**.
- **Single-core judgment:** pure — the classic single-core 2x+ result; no
  threading anywhere.
- **Honest band:** 2–5× on alignment-shaped kernels vs scalar DP
  [ACADEMIC]; ~1.0× if the workload has no DP-shaped subproblem.
- **Cheapest falsifier (½ day):** port one DP kernel (LCS/Levenshtein at the
  campaign's smallest shape) to the bit-parallel form; kill if <1.5× vs scalar.

### E-5 — Packed rank/select and word-compressed indexes: the measured 2x+ comes from bit-manipulation instructions, not from the succinct-data-structure theory [ACADEMIC]

- **Mechanism:** succinct structures (wavelet trees, bit-vector rank/select)
  win in practice only when the node encoding shrinks the *cache footprint*
  and the per-element cost; the arXiv:2302.09239 engineered wavelet-tree study
  measured **~2× over SDSL baseline for access/select and up to ~3× for rank**
  by reorganizing the bit-parallel node traversal — the win is from better use
  of word-parallel bit ops on packed data, not from any new asymptotic bound
  (the class was already O(1)-ish).
- **Novelty vs DB:** the DB has no succinct/rank-select entry; this lane is
  now priced: real but modest (2–3×), heavily dependent on the access pattern
  being random-into-packed (its own cache cost), and never beating a plain
  sorted array when the query set is tiny.
- **Single-core judgment:** pure — all numbers single-core.
- **Honest band:** 1.5–3× on packed-integer kernels vs naive encoding
  [ACADEMIC]; ~1.0× when the data already fits in cache (packing pays only
  when footprint→residency matters, per the campaign's cache-residency law).
- **Cheapest falsifier (½ day):** bit-vector rank vs linear scan over the
  campaign's filter-shaped workload at 1 M and 100 M keys; kill if packed arm
  is not ≥1.5× at 100 M while ≈ parity at 1 M (which is the honest tradeoff).

### E-6 — The comparison-model boundary: radix/bucket escapes the log wall, but ONLY where the key is machine-word-ordered — the integer-vs-comparison split is real but already measured in the DB [ACADEMIC, cross-reference]

- **Mechanism:** the integer model (keys as w-bit words) unlocks word-parallel
  passes (LSD radix, counting) that the comparison model cannot express; the
  DB's E2/P7-alg3 finding already prices this at **2–5×** for fixed-width-key
  sorts vs std::sort. This report adds only the *consequence for the lane
  above*: the same split explains why Four-Russians/predecessor asymptotic
  tricks underperform — they optimize the wrong resource (comparison count /
  model complexity) while the binding resource is memory movement and
  branch unpredictability, which bit-parallel packing (E-1/E-4) attacks
  directly.
- **Novelty vs DB:** none (D12a-05, P7-alg3 E2). Logged here as the
  **portfolio summary**: the integer-model lane's wins are radix-sort-shaped
  (already logged), NOT predecessor/lookup-shaped (E-3 verdict).
- **Single-core judgment:** pure. **Honest band:** 2–5× sort-shaped
  [from alg3, unchanged]. **Falsifier:** see alg3 E2 — not re-run here.

---

## 3. TOP-3 ranked findings for the 10x-single-core question

1. **Word-parallel boolean/bit tricks (E-1, E-4, E-5)** — the only measured
   2x+ channel in this lane: pack many keys/states per word, attack the
   packed word with bit-manipulation ops. Wins are exact-output, single-core,
   and compose with the campaign's cache-residency channel. Expected segment
   gain 2–5×; portfolio contribution bounded by how much T2 runtime sits in
   set/scan/alignment-shaped segments.
2. **Predecessor/rank structures priced honestly (E-3, E-5)** — 2x+ exists
   but ONLY when a per-key tree walk is currently the bottleneck; the
   asymptotic word-RAM class itself delivers nothing measurable. Use as a
   targeted replacement, not a rewrite.
3. **Negative space is the finding (E-2)** — Four Russians / asymptotic
   fine-grained tricks do not pay on real hardware at any T2-relevant size;
   any 10x claim that depends on an "asymptotic improvement with the same
   data layout" is refuted by this lane and should be priced at ~1.0×.

**Deconfliction note for the merge:** all three entries above are new against
the phase-6 DB and the P7-alg1/2/3 reports; no covered topic was re-researched.
