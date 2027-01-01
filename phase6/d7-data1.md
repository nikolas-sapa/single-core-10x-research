# d7-data (worker 1/6) — Hashing beyond Swiss/F14: measured designs 2024–26

**Phase 6 division worker report.** Inputs read first: `FINDINGS_MAP.md`,
`phase5/NOVELTY_DB.md` (incl. the f7a data-structures section), `phase4/NOVELTY_DB.md`.
Method: 7 successful web searches (2 rate-limited retries); citation chase both
directions where live; unverifiable threads dropped per rules. No git; this file
is the only output.

---

## 0. Deconfliction — already catalogued (NOT re-logged)

From `phase5/NOVELTY_DB.md` (f7a section) and `phase4/NOVELTY_DB.md`:

- **Metadata-first SIMD hash-table design class** (SwissTable/F14/VF14, Abseil,
  Folly, hashbrown) + the 2025 fine-grained theory anchor (Nicaud & Rotondo,
  arXiv:2610.02385) — catalogued as f7a-D1.
- **Iceberg / IcebergHT** (stabilizing hash, 4-slot fingerprint buckets; SEA'22 /
  JEA'23 / SIGMOD'23) — catalogued as f7a-D2.
- Vectorized hash joins (Polychroniou SIGMOD'15/PVLDB'23), AMAC, DuckDB probing —
  phase3 lane report.
- Learned lookup — killed as standalone class (phase3).
- ρ-cycle trap, saturation-cancellation law, layout-unlocks-SIMD (phase4 D7/D8) —
  used below as constraints only.

Everything below is **new relative to all three DBs**. All five candidate
threads target the same canonical kernel the campaign uses for T2 (hash join),
so each entry ends with the same integration note: under the saturation law,
a faster table attacks the *miss-latency/cache-touch* bottleneck and therefore
composes with value-path batched dependent loads (AMAC) multiplicatively, but
only as max() against each other and against Swiss/F14 itself.

---

## D1 — Unchained hash tables for join processing (TUM/HyPer, DaMoN 2024)

**[MEASURED]** — the strongest new find.

- **Source:** Altan Birler, Tobias Schmidt, Philipp Fent, Thomas Neumann,
  *"Simple, Efficient, and Robust Hash Tables for Join Processing,"*
  **DaMoN 2024** (SIGMOD workshop), ACM DOI 10.1145/3662010.3663442. PDF:
  db.in.tum.de/~birler/papers/hashtable.pdf. Baseline: open addressing and
  chaining, on HyPer-class relational + graph workloads.
- **Mechanism.** Delete the chain *and* the open-addressed slot array's coupling:
  keys live in a dense insertion-ordered array, values in a parallel array, and
  the table keeps only a per-bucket **head index + count** (adjacency-array
  encoding of the collision list). A probe is one cache line of the dense key
  segment scan + one metadata line; duplicate-heavy and skewed data degrade
  gracefully because each bucket's keys are contiguous. Bloom-filter and
  CRC-based hash integrate into the probe path. Crucially the *dense key array*
  makes the layout SIMD-legal on the value path — this is the campaign's
  layout-unlocks-SIMD law (phase4 D7) rediscovered from the join side.
- **Measured result:** unchained beats open addressing **2× on average** on
  relational queries and beats chaining **up to 20×** on graph-processing
  queries; robust under skew and duplicates where open addressing collapses.
- **Why missed.** DaMoN is a workshop outside the phase-3 "vectorized joins"
  citation trail (which stopped at Polychroniou/AMAC), and the design's
  headline is join *robustness*, which reads as a DB-engineering result, not a
  hashing primitive. It is in fact a third point in the design space neither
  Swiss (metadata-first open addressing) nor Iceberg (bucketed fingerprint)
  covers: **dense-key adjacency encoding**.
- **Single-core compliance.** Fully — single-threaded probe is the paper's hot
  path; build parallelism is optional and ignorable.
- **Gain estimate.** Probe/lookup segment ≥2× over open addressing on skewed
  real data (author-reported, [MEASURED]); on our hash-join probe predicted
  ~1.3–2× [SIMULATED] since our keys are permutation-clean (no skew advantage)
  — the win there is cache-touch reduction only.
- **Cheapest falsifier (1 day).** In the E2f hash-join harness: replace the
  current table with a head+count dense-key table; single-cycle-permutation
  keys (ρ-trap-safe), load factor sweep 0.5→0.9; paired A/B + Welch per EV-1;
  sink bytes verified. Kill if <1.05× at load 0.7 on clean keys.

## D2 — MultiTable: Swiss-class throughput at load factor up to 1.0 (arXiv 2026)

**[MEASURED, author-reported; single-source — flag for red team]**

- **Source:** *"MultiTable: A Faster Hash Table at any Physical Load Factor up
  to and Including One,"* **arXiv:2609.39233** (2026). Baseline: hashbrown
  (Rust's SwissTable) and Abseil-class tables.
- **Mechanism.** Bucketed layout with SIMD-scanned **8-bit byte filters** (uses
  all 8 bits Swiss wastes on the occupancy bit), lookups probe at most one
  bucket per level with slowly-growing level count → **no performance cliff
  near full load**; exact requested capacity at physical load 0.9999.
  SwissTable must resize at ~0.78 slot load (hashbrown) to avoid the cliff.
- **Measured result:** **2.1×** mean throughput vs hashbrown at equal raw-byte
  hashing (1.9× vs hashbrown's best case, native-integer keys); **3.2×** on
  negative lookups; 18% smaller plain / 12% smaller filtered at equal mixed
  throughput; **66% less space** when sized to load 0.97 vs hashbrown at 75%
  saturation (hashbrown has already doubled its memory there).
- **Why missed.** Post-dates every phase that touched hashing; surfaces in
  search only, no venue yet.
- **Single-core compliance.** Fully.
- **Gain estimate.** 1.9–2.1× lookup segment vs Swiss [MEASURED, author];
  the space saving is the second channel: 18–66% smaller table ⇒ more of the
  working set in cache ⇒ composes with the campaign's footprint→cache-residency
  channel (the learned-lookup 83× footprint mechanism, WEAK) rather than with
  SIMD directly.
- **Cheapest falsifier (2 days).** Port MultiTable's bucket+byte-filter layout
  into the E2f probe, sweep load 0.7→0.99, compare vs a Swiss-style table
  under EV-1; the 2.1× claim should survive on negative lookups and at high
  load or the entry dies. Also retro-audit for the ρ-trap (probe sequences
  self-cache): require single-cycle-permutation keys.

## D3 — Tiny Pointer Hash Tables: succinct metadata, SIMD-fast (arXiv 2026)

**[ACADEMIC — numbers not yet extracted; mechanism verified]**

- **Source:** Xilin Tang, Yuqi Mai, William Kuszmaul, Alex Conway, *"Succinct
  and Fast Tiny Pointer Hash Tables,"* **arXiv:2607.28892** (2026); built on
  *Tiny Pointers* (Bender, Conway, Farach-Colton et al., SODA 2023). Same
  lineage as Iceberg (Conway/Farach-Colton co-authorship).
- **Mechanism.** Store per-key location metadata in **O(1) bits (a "tiny
  pointer", 2–3 bits/slot regime)** instead of Swiss's full byte/slot, then
  SIMD-scan fingerprints exactly like the metadata-first class. The
  theoretical contribution is that displacement metadata can be compressed
  below one byte without losing the one-cache-line probe property.
- **Why missed.** Tiny pointers were catalogued nowhere in the campaign; the
  SODA'23 theory paper has no performance headline, and this 2026 practical
  follow-up is arXiv-fresh.
- **Single-core compliance.** Fully.
- **Gain estimate.** Unknown until numbers are pulled from the paper — price
  at 1.0× for portfolio math; the *space* channel (metadata footprint down)
  is the likely measurable effect, same second channel as D2.
  **[SIMULATED expectation only]**
- **Cheapest falsifier (half a day, literature first).** Read the paper's
  measured section; if it benchmarks vs hashbrown/abseil single-threaded,
  extract the numbers and re-grade [MEASURED]. If simulation-only, drop to a
  one-line pointer entry.

## D4 — Funnel & elastic hashing: Yao's conjecture disproved, and it matters for *high-load* tables (Jan 2025)

**[THEORETICAL core + community-measured implementations]**

- **Source:** Martín Farach-Colton, Andrew Krapivin, William Kuszmaul,
  *"Optimal Bounds for Open Addressing Without Reordering,"*
  **arXiv:2501.02305** (Jan 2025). Widely covered (CACM "Speeding Up Hash
  Tables", 2025). Open-source implementations: KarpelesLab/elastichash (Go,
  with benchmarks vs Go map), open-elastic-hash (PyPI).
- **Mechanism.** Table split into geometrically decreasing levels; insertions
  cascade down levels; probe distance snaps back instead of running long.
  Result: greedy funnel hashing gets O((log(1/δ))²) worst-case expected
  probes; *non-greedy* elastic hashing gets O(1) amortized / O(log(1/δ))
  worst-case at load 1−δ — **disproving Yao's 1985 conjecture that uniform
  hashing is optimal without reordering**. First new probe-sequence design
  space in 40 years.
- **Why missed.** It is a theory paper with no CPU-vendor numbers; the
  campaign's hashing entries came from systems venues. But the *practical*
  consequence is unpriced: at load factors ≥0.9 (where Swiss-class tables
  resize and waste 25%+ memory), funnel levels are geometrically decreasing ⇒
  the early levels are **small and cache-resident**, which is a
  ρ-trap-friendly property (self-caching probe prefix, bounded tail) the
  campaign's own measurement law would *reward*.
- **Single-core compliance.** Fully — it is a serial probe-sequence redesign.
- **Gain estimate.** No rigorous vs-Swiss measurement exists on production
  silicon; community Go benchmarks beat Go's map but that baseline is weak.
  Price at 1.0× until measured; upside concentrated at load ≥0.9.
  **[THEORETICAL + SIMULATED]**
- **Cheapest falsifier (1 day).** KarpelesLab/elastichash's FunnelHash ported
  to the E2f probe; load sweep 0.85→0.95 vs Swiss-style table; paired A/B.
  Kill if no win in the high-load band — the theory pays only there.

## D5 — Hash-function layer refresh: rapidhash (2025)

**[MEASURED, community-benchmark-grade rigor]**

- **Source:** *rapidhash* (2025, wyhash-lineage rewrite), 71 GB/s on Apple M4,
  measured faster than XXH3 and wyhash on large inputs in community benches
  (HN threads 43981971 / 44012871, May 2025). Small (1-line) layer entry.
- **Mechanism.** Fewer multiplies per 64-byte chunk, latency-optimized final
  avalanche; relevant only because metadata-first tables reduced everything
  else, so the hash function is a growing fraction of probe cost at in-cache
  table sizes.
- **Why missed / single-core compliance / falsifier.** No DB entry covers the
  hash-function layer at all (Swiss theory anchor discusses fingerprints, not
  the function). Fully compliant. Falsifier is trivial: swap the hash in the
  E2f probe, single-threaded, mimalloc-bench-style key mix; kill if <2% on
  the probe hot path. Gain: 0–3% E2E, only in-cache regimes. [MEASURED,
  ±30% honesty band; not peer-reviewed]

---

## Dropped threads (per rules)

- **"Turbine" hash table** — no such systems paper exists; the name resolves
  to a distributed dataflow engine (ANL). Dead.
- **VarFun** — search traces to Thorup's multiply-shift lecture notes
  (arXiv:1504.06804, 2015-2020 vintage): not a 2024–26 design. Dead.
- **Turbine/SIGMOD-2024 hash table misattribution** — the real 2024 find was
  D1 (Birler et al.), catalogued above instead.
- **Anything concurrent/PMEM-flavored from 2024–26** (Dash follow-ups, Alleviate
  class) — concurrent-first framing; single-core probe wins already captured by
  the catalogued IcebergHT entry's max()-class. No new single-core mechanism
  isolated. Dropped.

## Staged NOVELTY_DB entries (do not merge from here)

| # | Entry | Tier | Label | One-line |
|---|---|---|---|---|
| D7-data-1 | Unchained dense-key hash table (Birler, Schmidt, Fent, Neumann, DaMoN 2024) | T2 | [MEASURED] | third design point beyond Swiss/Iceberg: head+count adjacency over dense key array; 2× avg vs open addressing, ≤20× vs chaining on skewed/graph data; 1-day E2f falsifier |
| D7-data-2 | MultiTable (arXiv:2609.39233, 2026) | T2 | [MEASURED, author-reported] | 8-bit SIMD filters + bucketed levels; 2.1× vs hashbrown, 3.2× negative lookups, no cliff at load 1.0, 18–66% space saving; red-team for single-source |
| D7-data-3 | Tiny Pointer Hash Tables (Tang, Mai, Kuszmaul, Conway; arXiv:2607.28892, 2026) | T2 | [ACADEMIC] | O(1)-bit per-key location metadata keeps the one-line SIMD probe; price at 1.0× until numbers extracted |
| D7-data-4 | Funnel/elastic hashing (Farach-Colton, Krapivin, Kuszmaul; arXiv:2501.02305, 2025) | T2 | [THEORETICAL] | Yao's conjecture disproved; geometric-level probing cache-resident at high load; upside band load ≥0.9; falsifier via elastichash port |
| D7-data-5 | rapidhash (2025, wyhash lineage) | T2 minor | [MEASURED, community] | hash-function layer lever, 71 GB/s M4; 0–3% E2E; half-day falsifier |

**Composition note for the synthesizer:** all five attack the probe
cache-touch/miss-latency bottleneck ⇒ **max() against the catalogued
Swiss/F14 entry (f7a-D1) and Iceberg (f7a-D2), not sum**; the *space-saving*
channels (D2, D3) are the only separable second term, via the
footprint→cache-residency channel. The realistic portfolio addition from this
lane is therefore **~2× on the probe segment** (D1 or D2, whichever survives
falsification) plus footprint headroom — not 2× on the suite.

---

## Top-3

1. **D1 — TUM unchained hash tables (DaMoN 2024):** a genuinely third design
   point (dense-key adjacency) that the Swiss/F14 and Iceberg entries both
   miss, with the strongest measurement of the sweep (2× avg vs open
   addressing; ≤20× vs chaining under skew), from the HyPer group, with a
   1-day E2f falsifier.
2. **D2 — MultiTable (2026):** 2.1× throughput and 3.2× negative-lookup
   throughput vs the exact catalogued baseline (hashbrown/SwissTable), with a
   no-cliff load-1.0 design whose space savings open the footprint→cache
   channel; single-source flag attached.
3. **D4 — Funnel hashing (2025):** the first new probe-sequence design space
   since 1985, with a structural property (geometric, cache-resident levels)
   that interacts positively with the campaign's own ρ-cycle measurement law —
   a theory→practice bridge worth exactly one falsification day at high load.
