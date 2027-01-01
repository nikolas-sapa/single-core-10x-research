# D10-xdom (worker 5/6) — Cross-Domain Transfer V: Cryptography as a Transfer Source + Bio-Pipeline Production Tricks

**Division:** 10 — Cross-domain physics / cross-domain transfer
**Worker id:** d10-xdom5 (wave 5, worker 5)
**Date:** 2027-01-01
**Repo:** /Users/nikolassapalidis/single-core-10x-research
**Output:** this file only (staged for the phase-6 DB editor). No git commands run; no other file touched.

---

## 0. What I read (deconfliction inputs)

- `AGENTS.md` (106 lines) — evidence rules, single-core purity rules.
- `FINDINGS_MAP.md` (101 lines) — all-phase graded map, C5/rt-c5 status, E3.0 census status.
- `phase5/NOVELTY_DB.md` (2,422 lines) — full read of structure; targeted reads of the
  f5a (ISA), f7a (data structures), f8a (compilers), f11a, f12a sections.
- `phase6/NOVELTY_DB.md` (3,046 lines, waves 1–4 merged, 323 entries) — full read of the
  ledger and Division 10 sections (D10-01..05, D10B-1..6, D10C-01..08, D10D-1..5);
  keyword sweep (crypto / bit-slic / SWAR / AES / constant-time / genome / BWA / Galois /
  popcount / CLMUL / vectoriz) across the whole file.
- Sibling reports of my division (read so I extend, not repeat): `d10-xdom1.md`
  (event-driven physics), `d10-xdom2.md` (GPU/DSP/HPC — incl. D10B-1 modulo scheduling,
  D10B-2 packing, D10B-3 occupancy rule, D10B-6 WFA), `d10-xdom3.md` (DB internals),
  `d10-xdom4.md` (DSP/codec/controls — incl. D10D-1 DSPstone, D10D-4 codec ledger,
  D10D-5 bounded-error approximation).
- `optimization_techniques/technique_compendium.md` + `_vol2.md` — keyword sweep.
- `phase4/NOVELTY_DB.md` — keyword sweep (SWAR/branchless parsing class at line 65).

## 0.1 Method

13 web searches issued this session; 11 returned results, 2 returned HTTP 429 and were
retried after 45–60 s backoff (per the pacing rule; no hammering). All quantitative
claims below were traced to a primary source (paper PDF, vendor white paper, or release
notes) or explicitly labeled as unverified and dropped.

## 0.2 Deconfliction — what is already catalogued (NOT re-logged)

I verified by direct read or keyword sweep that the following crypto/bio-adjacent items
are already in the DBs; none of my entries re-states them:

| Already catalogued | Where | Relation to my entries |
|---|---|---|
| Domain ISA units (AES/SHA/CRC/GFNI/AMX), "2–10× per domain, PROVEN" | compendium row E3 | D10E-2 adds the *measured ladder, adoption timeline, and boundary rule* — the fact of AES-NI is known; the lesson was never extracted |
| CRC via CLMUL folding (GF(2) transform) | D6b-6 (wave 2) | D10E-1/-5/-6 cross-reference it; the CLMUL *instruction mechanics* are owned there |
| AES-NI "already absorbed the kernel" (in-SRAM crypto context) | D12d-5 (wave 4) | one sentence; D10E-2 is the full record |
| SWAR/branchless parsing class (simdjson >2.5 GB/s, bytes→bit-lanes) | phase4 NOVELTY_DB line 65 | D10E-1/-5 are adjacent but distinct (see novelty notes); flagged explicitly |
| SWAR-BFS 64-frontiers-per-word | D6b-2 (wave 2) | same family, different target; cross-ref only |
| Montgomery form / magic-number division (crypto, NTT, big-int named) | D6b-5 (wave 2) | I do NOT re-log Montgomery/Solinas/big-int |
| WFA + anti-diagonal wavefront DP (bio, 200–300×) | D10B-6 (wave 2) | bio DP-SIMD is closed; striped SW (Farrar 2007) recorded below as an addendum note only |
| BWA-MEM2 / MONI / Ribbon filter + "shape rule" for bio wins | D7e-1 (wave 4, d7-data4) | D10E-7 extends with *different* mechanism classes (see novelty note there) |
| Hash-function layer lever (rapidhash) | D7D-5 (wave 1) | D10E-6 is a *different* mechanism in that layer; cross-ref |
| HyperANF (HLL sketch for graph metrics) | d11-auto3 / wave-3 entry | D10E-7's sketch class is query-routing, not graph metrics; cross-ref |
| Branchless/dual-path families; vqsort-class networks | phase4 + D6b-3 | D10E-4 stays on the measurement/forcing-function side, not branchless-as-such |

**Verdict on saturation:** the crypto transfer space is *not* saturated — it was never
entered. No DB entry covers (a) constant-time programming as a technique family,
(b) the software→ISA absorption ladder with dates, (c) per-core vectorized-crypto
throughput as a calibration bound, (d) carry-less hashing, (e) the bio
"refuse-the-expensive-semantics" class (pseudoalignment/sketching). What IS saturated:
DP-alignment SIMD (D10B-6), succinct structures (D7e-1), Montgomery/modular arithmetic
(D6b-5), SWAR-for-parsing (phase4). I did not add members to those families.

---

## 1. Staged novelty entries

Entry format: ID · title · staged-by · evidence label · tier · mechanism · novelty ·
evidence · single-core compliance · potential band (honest) · implementation cost ·
cheapest falsifier.

### D10E-1 — Bitsliced constant-time crypto: the "data-indexed table lookup → boolean network" swap (LUT-elimination as a mechanism class)

- **Staged by:** d10-xdom5. **Label:** [MEASURED, in-paper] for the anchor numbers; the
  transfer to non-crypto kernels is [SPECULATIVE] until the falsifier runs. **Tier:** T1/T2
  (segments whose hot path is a data-indexed lookup into a table ≥ L1-resident size).
- **Mechanism:** constant-time cryptography is forbidden from indexing memory by secret
  data (every such lookup both leaks the index through cache state and costs a
  load-use latency that no scheduler can hide across a serial chain). The escape is to
  *replace the memory read with arithmetic*: express the table's function as a boolean
  network and evaluate it **bit-sliced** — 64 independent blocks packed one per bit of a
  64-bit lane, so the whole network runs as pure AND/XOR/ANDN on vector registers with
  **zero data-dependent memory accesses**. This is SWAR, but pointed at a target no
  catalogued SWAR entry aims at: the catalogued family (phase-4 parsing class, D6b-2
  SWAR-BFS) uses bit-lanes to remove *branches* or multiply *throughput*; bitsliced
  crypto uses bit-lanes to **delete memory traffic and its latency entirely** — the
  table itself disappears from the machine.
- **Anchor evidence:** Käsper & Schwabe, *"Faster and Timing-Attack Resistant AES-GCM,"*
  CHES 2009 (eprint 2009/129): bitsliced AES-CTR in **7.59 cycles/byte** on a Core 2
  Q9550 [MEASURED, in-paper] — **faster than the fastest table-based (non-constant-time)
  implementations on that silicon** (paper's table-based GCM numbers: 10.68 c/B
  non-CT vs 21.99 c/B CT at that stage of their work); 64 blocks in flight per
  register file = 64-way interleave on ONE core. Lineage: Bernstein, *"Cache-timing
  attacks on AES,"* 2005 (eprint; the origin document that named both the leak and the
  latency cost of data-indexed lookups) [ACADEMIC]; BearSSL's `ct64` bitsliced
  implementations (Pornin) as the production hardening of the same idea [ACADEMIC,
  vendor docs].
- **Novelty vs the DBs:** the DB has no entry for constant-time programming at all
  (grep-verified across phase4/5/6 + compendium). The mechanism class — *"trade a
  data-indexed memory access for a fixed boolean network"* — is new to the DB. It is
  the third member of a triad the DB has only two members of: CRC-table→CLMUL (D6b-6,
  algebraic transform) and SWAR-parsing (bit-lanes); this is the *lookup-elimination*
  member, and it is the only one whose motivating constraint (constant time) is
  external to performance — which is why performance people never went looking there.
- **Why missed:** crypto's speed literature lives in CHES/ePrint, not in the
  architecture/PL venues every prior wave searched; and post-AES-NI (see D10E-2) the
  motivation vanished for AES itself, burying the transferable pattern with it.
- **Single-core compliance:** exact — bitslicing is a single-core, single-thread
  transform (the 64 "lanes" are bits of one register file on one core). No SMT, no
  GPU, no accelerator. **Purity: clean.**
- **Potential band (honest):** on crypto kernels themselves, ~0× today on AES-NI-class
  hardware (absorbed — D10E-2) but 2–10× on any cipher/crypto primitive *without* a
  dedicated instruction (ChaCha-class was already vector-arithmetic; the wins are on
  S-box/table ciphers and on GF(2) linear layers). The transfer band is the point:
  any hot loop whose inner op is "index a 64 B–64 KB table by data" is a candidate —
  ctype/character-class tables, Boyer-Moore skip tables, small Huffman/code tables,
  base64/base32 alphabets, 8-bit S-box-shaped substitutions in parsers and codecs.
  Honest band on such segments: **1.5–3× where the table was L1-resident, more where
  it was L2-resident** (you delete a load-latency chain, not just work) [SPECULATIVE —
  bounded by D6b-6's measured CRC precedent, where the table→CLMUL swap was worth
  ~an order of magnitude on the CRC segment].
- **Implementation cost:** high per-instance (hand-writing a boolean network), low per-
  instance for *small* tables via the D10E-5 in-register route first; the full
  bit-sliced route only pays when the table function is deep or the table is large.
  No compiler support exists; this is expert-manual territory.
- **Cheapest falsification experiment (1 day):** take one campaign kernel with a hot
  data-indexed table (the E2f probe's metadata byte, or a character-class table in a
  parsing kernel), write the boolean-network equivalent, A/B single-threaded with
  sink verification and the ρ-trap protocol (no pointer-chase claims). Kill: if the
  L1-resident case gains <1.1× (the table was already cheap) — then the mechanism's
  band is confined to L2+ tables, and the entry shrinks accordingly. This is the same
  experiment D6b-6 staged for CRC; run it once on a *non-algebraic* table to test the
  general class.

### D10E-2 — The AES-NI lesson: the measured software→ISA absorption ladder, its adoption timeline, and its boundary rule (with a counter-example)

- **Staged by:** d10-xdom5. **Label:** ladder rungs [MEASURED, in-paper/vendor];
  adoption dates [PROVEN, release notes]; the "literature collapsed" inference
  [ACADEMIC observation, qualitative]; VPCONFLICTD numbers [MEASURED, Agner Fog
  tables]; the generalizable rule [MODEL]. **Tier:** T1 for fixed-function-shaped
  kernels; methodology for the campaign's ISA lane.
- **Mechanism (the lesson, in three parts):**
  1. **The measured ladder.** Software table-based AES: ~15–18 c/B class on 2000s
     x86 [ACADEMIC, e.g. the pre-AES-NI OpenSSL numbers referenced in the same
     literature]; bitsliced constant-time AES: **7.59 c/B** (Käsper–Schwabe, CHES
     2009, Core 2) [MEASURED]; AES-NI (Westmere, shipped 2010): **1.28 / 1.53 / 1.76
     c/B for AES-128/192/256 ECB** on Core i7-980X (Intel AES-NI white paper)
     [MEASURED, vendor]; VAES/AVX-512 (design target ~**0.16 c/B**; "Making AES great
     again," eprint 2018/392) [ACADEMIC projection; shipping parts measure in the
     ~0.5–1 c/B class for GCM — treat the 0.16 as the design bound, not a field
     measurement]. So: the best decade of *algorithm* work bought ~2× (15→7.6);
     the ISA bought another ~5–8× in one step, then ~3× more with vector width.
     **Algorithmic innovation hit its ceiling; the ISA reset the ceiling.**
  2. **The adoption timeline (the part nobody priced).** Westmere ships early 2010 →
     OpenSSL ships AES-NI support in **1.0.1, released 2012-03-14** [PROVEN, release
     notes/LWN] — a **~25-month** library-to-silicon lag even for the most
     security-critical library on earth; measured ecosystem effect shortly after:
     e.g. aes-128-gcm throughput **212 → 1,357 MB/s (~6.4×)** in published
     before/after OpenSSL benchmarks [MEASURED, third-party, calomel.org
     measurements]; disk-encryption-class workloads moved from ~100 MB/s-class to
     ~1 GB/s-class. The full ecosystem (TLS defaults, disk encryption) absorbed it
     over the following ~3–5 years. Lesson for the campaign's ISA lane: **ISA wins
     are real but their delivery vehicle is the software stack, and the stack's
     latency is ~2 years minimum even under maximum pressure.**
  3. **The boundary rule + counter-example.** AES-NI won because AES is
     *fixed-function-shaped*: fixed round count, fixed S-box, no data-dependent
     control flow, tiny state. The counter-example proves the boundary:
     **VPCONFLICTD/Q** (AVX-512, added explicitly for hash-table conflict
     detection — i.e., for OUR data-structures lane) measures **15 / 22 / 37 cycles
     latency at 128/256/512-bit** on Intel cores (Agner Fog instruction tables;
     microcoded on Skylake-X-class) [MEASURED] — slower than the scalar/SWAR software
     idiom it was meant to replace, and the pattern in real code is "use it as a
     check, fall back on any hit." A data-shaped kernel got an ISA extension and the
     extension lost to software. Rule: **fixed-function-shaped kernel + no
     data-dependent memory indexing → ISA wins 2–10× and terminates the algorithm
     literature for it; data-shaped kernel → ISA extensions lose to a good software
     idiom.** The campaign's compendium row E3 asserts the first half (2–10×, PROVEN);
     nobody recorded the second half, and the second half is the one that protects
     the algorithm-first thesis.
- **Also in scope (folded here, not a separate entry):** the same playbook ran twice
  more and confirms the lag: SHA extensions (~2016, Goldmont-class) took SHA-256 from
  a ~11–18 c/B software baseline to the ~2–3.8 c/B class [MEASURED, vendor + community;
  Gueron–Krasnov 2012 give the AVX2 multi-buffer intermediate at ~5.2 c/B], and ARMv8
  shipped crypto extensions at launch with software falling away similarly.
- **Novelty vs the DBs:** compendium E3 lists the units and their per-domain factors;
  D12d-5 mentions AES-NI in one clause. No entry records the ladder as a *sequence*,
  no entry records the adoption lag, and no entry records the VPCONFLICTD
  counter-example. The "ISA-absorption convergence" phrase exists (D12d-5) but was
  never dated, priced, or bounded.
- **Single-core compliance:** all ladder numbers are single-core single-thread
  (multi-buffer AVX2 SHA is 4-lane interleave on one core — still one core, clean).
  **Purity: clean.**
- **Potential band:** not a lever the campaign pulls in software — it is a
  **classification rule + timeline constant** for the portfolio: (a) any T1 kernel
  that is fixed-function-shaped should be checked against "does an ISA extension
  exist / is one plausible in 5 years" before investing software effort (the AES
  fate awaits bitsliced-AES-class work — see D10E-1's band statement);
  (b) the ~2-year stack lag prices "wait for the ISA" vs "write the algorithm."
- **Implementation cost:** zero (decision rule).
- **Cheapest falsification experiment (hours, literature):** pull the eBACS/ SUPERCOP
  measurements for AES on a pre-Westmere vs post-Ice-Lake machine at matched clock;
  if the software-to-ISA ratio is not ≥4× at matched frequency, the ladder's magnitude
  is wrong. The adoption dates are not falsifiable (they are release records).

### D10E-3 — Vectorized crypto throughput as a per-core calibration bound for SIMD-friendly integer workloads

- **Staged by:** d10-xdom5. **Label:** [MEASURED, in-paper/vendor, single-core] for the
  table; the *use* as an upper bound is [MODEL]. **Tier:** methodology / T2 bound.
- **Mechanism:** the cryptographers have spent 15 years hand-optimizing exactly the
  workload shape the campaign's T2 lane cares about — fixed, dependency-regular,
  SIMD-friendly integer transforms over byte streams — under a community that
  benchmarks everything in cycles/byte on named silicon. Their measured results are a
  **free calibration table** for what one core can do on such workloads, and a
  tripwire for baseline-embedded speedup claims (the campaign's recurring disease,
  cf. F3 GraphBLAS, rt-c5):
  - AES-128-ECB, AES-NI: **1.28 c/B** (Westmere, Intel white paper) [MEASURED].
  - AES-GCM, VAES-class: design target **~0.16 c/B**, shipping ~0.5–1 c/B class
    [ACADEMIC projection + vendor-class; treat as range].
  - ChaCha20, AVX2: **1.36–1.43 c/B** (Goll & Gueron, eprint 2013/759, Haswell)
    [MEASURED].
  - SHA-256: software ~11–18 c/B → AVX2 multi-buffer **~5.2 c/B** (Gueron & Krasnov,
    eprint 2012/371) → SHA-NI **~2–3.8 c/B** [MEASURED, vendor + community].
  - BLAKE3: **~3 GB/s single-threaded** (~12× SHA-256, ~4× BLAKE2b; O'Connor et al.
    2020 spec + independent benchmarks) [MEASURED — purity flag: BLAKE3's headline
    uses a tree; its single-thread number still leans on SIMD + wide interleave, both
    single-core-legal, but the *tree* part is a parallelism structure and must not be
    counted in single-core math].
  The binding regularity: a serializable byte-transform on one core lands in
  **~0.2–1.5 cycles/byte**, i.e. **~3–8 GB/s per core** at 4–5 GHz — and the c/B
  improvements across a decade of intense expert effort were ~2–8×, all from
  vector width and interleave, none from algorithm after the cipher was fixed.
- **Use in the campaign:** (a) an *a priori* sanity bound for any "SIMD-friendly
  integer workload" speedup claim in the T2 lane — a claim of >2 GB/s/core on a
  transform-shaped workload needs an algorithm change or it is baseline-embedded;
  (b) a floor for the SIMD tier of the T2 portfolio (the 1.50× SIMD stage in C5):
  crypto says the *reachable* SIMD ceiling on regular integer transforms is several
  ×, not 10×, per stage — consistent with the measured 5.46× layout×SIMD interaction
  being a layout effect, not a raw-SIMD effect.
- **Novelty vs the DBs:** no DB entry uses crypto throughput numbers for anything
  (grep-verified). D10D-4 (codec ledger) is the nearest methodological sibling
  (measured hand-optimization ceilings from another domain); this is the crypto
  sibling with an explicit bound statement.
- **Single-core compliance:** every number cited is single-thread; BLAKE3 flagged
  above. **Purity: clean with one flag.**
- **Potential band:** 0× direct (calibration); its value is preventing over-claims
  and bounding the T2 SIMD stage.
- **Cheapest falsification experiment (hours):** run libsodium/OpenSSL AES-GCM and
  ChaCha20 on the campaign M3 at 1 thread, large buffers; if the M3 lands outside
  0.5–3 c/B on these, the bound's constant is wrong for ARM-class cores and must be
  re-derived from ARM numbers (the table is x86-heavy — honest limitation).

### D10E-4 — Constant-time discipline measured: the security constraint is a near-free forcing function for vector-legal code

- **Staged by:** d10-xdom5. **Label:** [MEASURED, peer-reviewed study] for the overhead
  numbers; the forcing-function interpretation [MODEL/SPECULATIVE]. **Tier:** T2
  methodology; portfolio argument.
- **Mechanism:** constant-time code *must* be branchless on secret data and must not
  index memory by secret data — which is precisely the shape that (a) survives
  mispredicts and cache misses, and (b) is vectorizable. The measured cost of the
  discipline is now known: **"Robust Constant-Time Cryptography"** (arXiv:2311.05831;
  PACMPL 2025) measures the overhead of robust constant-time transformations across a
  wide range of algorithms: **median <5%, most implementations <1–4% at large input
  sizes**, with outliers to 20–40% (some AEAD/KEM) and rare ~400% [MEASURED,
  author-reported]. Combined with D10E-1's anchor (bitsliced AES *faster* than table
  AES on 2009 silicon), the reading is: the discipline that security mandates is
  approximately the discipline the performance campaign wants anyway — the crypto
  community ran a decade-long, adversarially-reviewed natural experiment in
  "branchless + lookup-free" and found it costs ~nothing and sometimes wins.
- **Novelty vs the DBs:** the DB's branchless/dual-path families are catalogued as
  *techniques*; no entry records the *measured cost distribution of enforcing them
  universally*, nor the "constraint as forcing function" frame. It is the missing
  evidence that the layout-unlocks-SIMD law's ordering rule (layout/shape first) can
  be imposed *a priori* by a coding discipline rather than discovered per-kernel.
- **Single-core compliance:** trivially. **Purity: clean.**
- **Potential band:** 0–5% direct (mostly a cost, small); the value is
  enabling/derisking for D10E-1 and the branchless family: adopting the discipline
  fleet-wide costs ≈nothing per the measured distribution, so its payoff is whatever
  the downstream vectorization/layout wins are — a cheap* precondition, not a lever.
  *cheap modulo the outliers, which is exactly what the falsifier screens for.
- **Implementation cost:** low-moderate (discipline + tooling: ctgrind-class
  constant-time checkers exist [ACADEMIC]).
- **Cheapest falsification experiment (1 day):** take two campaign kernels, write
  strict constant-time-style variants (no data-dependent branches, no data-indexed
  loads), measure paired A/B. If the median overhead on OUR kernels is >15% (far above
  the published <5%), the transfer claim ("near-free") fails for our workload class.

### D10E-5 — The in-register lookup table (PSHUFB/VPERMB/VPTERNLOG): table hardening's production descendant — a 16/64-entry table with no memory access at all

- **Staged by:** d10-xdom5. **Label:** [MEASURED, in-paper + production]. **Tier:** T1/T2
  (byte/table-driven segments: parsing, codecs, filters, classification).
- **Mechanism:** the constant-time response to "every data-indexed table lookup leaks
  and stalls" has a *cheap* answer for small tables: keep the table **in vector
  registers** and make the lookup a shuffle. PSHUFB is a 16-entry byte LUT executing
  in one instruction; VPERMB (AVX-512/VBMI) is a 64-entry LUT; two-level PSHUFB
  compositions reach 256 entries (the standard construction; Muła's notes and the
  256-entry construction used in simdjson-class parsers). VPTERNLOG generalizes to
  3-input boolean functions of 2-bit fields. The result: a table lookup with **L1
  hit latency replaced by 1-cycle shuffle throughput, zero cache footprint, and
  constant-time by construction.**
- **Evidence:** Muła & Lemire, *"Faster Base64 Encoding and Decoding Using AVX2
  Instructions"* (arXiv:1704.00605, 2017) — PSHUFB-as-LUT explicitly identified and
  exploited; base64 at multiple GB/s single-core, several-fold over the fastest
  scalar table-based code [MEASURED, in-paper]. Production descendants: simdjson's
  character-class and entity decoding, UTF-8 validation via PSHUFB (the `utf8_range`
  technique), vectorized base64 in gRPC-class stacks [MEASURED, production].
- **Novelty vs the DBs:** the phase-4 SWAR-parsing entry covers *simdjson's headline*
  (bytes→bit-lanes) but the DB nowhere records the **in-register LUT as a mechanism**
  — i.e., "move the table into the register file" as a distinct design point between
  D10E-1 (replace the table with logic) and the catalogued memory-resident tables.
  Log it as a **bounded extension**: it is one ISA mechanism, distinct from both
  neighbors, and it is the *cheap first rung* of D10E-1's ladder (try in-register
  first; go boolean-network only when the table exceeds 64 entries or the function
  is deep). Max()-rule vs the phase-4 parsing entry: on parsing kernels, do not
  double-count.
- **Single-core compliance:** pure. **Purity: clean.**
- **Potential band:** 1.2–4× on segments where a 16–64-entry table lookup is the hot
  op and was previously a memory access [MEASURED in-domain: base64 several-fold;
  transfer to campaign kernels SPECULATIVE]. ~0× where the table was already
  L1-resident and not on the critical chain — same caveat as D10E-1.
- **Implementation cost:** low — the constructions are published and ported widely;
  NEON has TBL/TBX equivalents (128-entry LUTs), so the pattern is portable.
- **Cheapest falsification experiment (½ day):** pick the campaign kernel with the
  hottest small-table lookup (or the parser used in E2f); replace the memory table
  with the two-level PSHUFB construction; A/B with sink verification. Kill if <5% on
  an L1-resident table (then the mechanism's band is "tables that were NOT
  L1-resident," a much smaller, T3-leaning territory).

### D10E-6 — CLHASH: carry-less universal hashing — the GF(2) fast path beats multiply-add hashing on long keys

- **Staged by:** d10-xdom5. **Label:** [MEASURED, peer-reviewed (arXiv:1503.03465;
  published version in J. Cryptographic Engineering / at Crypto-era venues),
  single-core, Haswell]. **Tier:** T2 (hash-compute-bound probe paths, keys ≥ 64 B).
- **Mechanism:** universal hashing in GF(2)[x] with CLMUL: the message becomes a
  polynomial, the key a fixed polynomial, the hash a carry-less product + fold —
  fully pipelined, no dependency chain on the data path (same instruction mechanics
  the DB already owns from D6b-6's CRC entry, aimed at hashing instead of CRC).
- **Evidence:** Lemire, Kaser (et al.), *"Faster 64-bit universal hashing using
  carry-less multiplications"*: **~0.16 c/B on 4 kB inputs** (Haswell), vs VHASH
  0.26, CityHash 0.23, GHASH 0.93 c/B in the same harness; ~60% faster than VHASH,
  ~40% faster than CityHash on long inputs [MEASURED, in-paper]. Up to ~8 input
  bytes/cycle throughput on supporting hardware.
- **Novelty vs the DBs:** D7D-5 (rapidhash) opened the "hash-function layer" shelf
  with a *latency-tuned multiply-add* design; D6b-6 owns the CLMUL instruction for
  CRC. **CLHASH is a different mechanism on the same shelf** — algebraic-domain
  hashing — and it is the only measured entry where a *finite-field* reformulation
  beats both multiply-add and AES-based hashing on the hash-function line itself.
  Cross-referenced, not double-counted: on CRC/checksum work, D6b-6 keeps the claim.
- **Single-core compliance:** pure (all numbers single-core). **Purity: clean.**
- **Potential band:** 1.3–2× on the hash-compute segment for **long keys**; ~1.0× for
  short integer keys (CLHASH's setup overhead dominates — the honest boundary; short
  keys stay with rapidhash-class, D7D-5). Composite effect on hash-join E2E: small
  (hashing is a minor fraction once probes are optimized — consistent with D7D-5's
  0–3% E2E band).
- **Implementation cost:** low-moderate (published reference code exists).
- **Cheapest falsification experiment (½ day):** swap CLHASH into the E2f probe for
  64 B–4 kB keys, single thread, paired A/B + ρ-trap-safe keys. Kill if <1.15× on the
  hash-compute microbench at 4 kB keys (then the in-paper advantage doesn't survive
  an integrated setting).

### D10E-7 — Bio production tricks II: "refuse the expensive semantics" — pseudoalignment, sketch-first queries, and filtered search (extends D7e-1 with new mechanism classes)

- **Staged by:** d10-xdom5. **Label:** [MEASURED, peer-reviewed, author-reported
  numbers on production workloads; multithreaded tools — per-item mechanisms
  single-core]. **Tier:** T1 for the named workload classes (sequence search /
  quantification / similarity); T2 as a class template.
- **Mechanism (three instances of one class):** the bio field's biggest measured
  single-core-class wins of the last decade did not come from faster alignment
  (D10B-6 owns that family) but from **refusing the expensive semantic contract**:
  - **Pseudoalignment (kallisto):** RNA-seq quantification does not need alignments,
    only the *set* of transcripts compatible with each read. kallisto answers that
    with a colored de Bruijn graph lookup — no base-level alignment at all.
    Bray et al., Nature Biotechnology 2016: **~10 minutes vs ~2.25 days** for the
    then-standard pipeline class on the same data — **two orders of magnitude**
    [MEASURED, author-reported; note the baseline is a full pipeline
    (align+quantify), so the honest per-component factor is smaller but still ≫10×].
  - **Sketch-first queries (Mash):** genome distance/ANI from MinHash sketches —
    O(k) hashes per genome, compare sketches. Ondov et al., Genome Biology 2016:
    pairwise ANI in **seconds vs hours** for alignment-based ANI; clustering all
    54,118 RefSeq genomes in **33 CPU-hours** (infeasible exactly) [MEASURED,
    author-reported]. Same family as the catalogued HyperANF (wave 3) but for
    sequence similarity — and, unlike HyperANF, with a production ecosystem
    (sourmash, Mash screen).
  - **Filtered search with measured sensitivity parity (MMseqs2):** k-mer match +
    ungapped extension + banded alignment only on surviving pairs. Steinegger &
    Söding, Nature Biotechnology 2017: **36× faster than BLAST at equal
    sensitivity; >400× at higher sensitivity than PSI-BLAST; up to 10,000× in
    fast modes** (sensitivity traded) [MEASURED, author-reported on server-class
    hardware — purity flag below].
  The class template: *find the cheapest query that preserves the downstream
  decision, and refuse to compute the expensive intermediate.* This is the
  work-deletion shape the campaign measured as Law-3 (C2's perfect-hash probe
  deletion, 4.58× marginal) — the bio record says the same move scales to
  **orders of magnitude** when the refused intermediate is a whole alignment.
- **Relation to D7e-1 (mandatory deconfliction):** d7-data4's entry covers
  *succinct structures* (BWA-MEM2 vectorized FM-index, MONI, Ribbon) and its "shape
  rule" (structure innermost + heavier representation removed + residency effects).
  D10E-7 is a **different mechanism class**: not a faster implementation of the same
  semantics, but a *cheaper semantics* (no alignment / sketch / filter). The two
  compose (D7e-1's structures can implement D10E-7's cheaper queries) and must not
  be summed blindly.
- **Single-core compliance:** all three tools ship multithreaded; **purity flag:**
  the headline numbers are from multithreaded or server runs. The mechanisms are
  per-item (per-read, per-genome-pair, per-query) and in several cases were
  *introduced* as single-machine tools (kallisto's selling point was a laptop);
  MMseqs2's speedups are server-measured and its per-core share is not separable
  from the paper — the honest single-core expectation is the per-item speedup, not
  the headline. **Flag: multithreaded measurements; per-item mechanisms are
  single-core-legal.**
- **Potential band (honest):** 10–100×+ on the named workload classes when the
  refused semantic is truly unneeded [MEASURED, author-reported, pipeline-coupled];
  near 0× when the downstream decision actually needs the alignment (the class's
  failure mode — kallisto cannot produce alignment coordinates; Mash is an
  estimate). For the campaign: the transferable rule is the C2/Law-3 pattern at
  larger grain — look for the expensive intermediate whose *consumer only needs a
  sketch of it*.
- **Implementation cost:** algorithm-level (new pipeline stage), not a tweak.
- **Cheapest falsification experiment (1 day, per instance):** for the campaign's own
  workloads, the analog is: run the exact query vs the sketch/filtered query on one
  core and compare decision-identical outputs. Concretely for MMseqs2-class:
  single-thread MMseqs2 fast mode vs single-thread BLAST on a fixed query set at
  matched sensitivity tier; if the per-core speedup at equal sensitivity is <5×, the
  class's single-core band is overstated. (kallisto/Mash falsifiers require bio
  data pipelines outside the campaign's harness — flagged, not staged as runnable.)

---

## 2. Boundary notes and dropped threads (honesty ledger)

- **DROPPED — "bitsliced AES on AVX2 reaches ~1.9–2.0 c/B":** I could not verify this
  from a primary source in this session (searches returned only the 7.59 c/B Core 2
  anchor and unattributed GitHub claims). Dropped per rule 2. The entry D10E-1 stands
  on the verified 7.59 c/B number.
- **DROPPED — quantitative "software-AES literature collapse post-2010":** the
  qualitative claim (the algorithm-optimization line ended when AES-NI landed) is
  visible in the record (Käsper–Schwabe 2009 is the last big software-AES speed-record
  paper; nothing comparable followed on x86) but I found no bibliometric measurement.
  Recorded inside D10E-2 as [ACADEMIC observation, qualitative] only.
- **BOUNDARY — striped Smith–Waterman (Farrar, Bioinformatics 2007, ~6× over other
  SIMD layouts):** a member of D10B-6's DP-SIMD family (striped vs anti-diagonal
  layout). Logged here as a cross-reference only, NOT a new entry (rule 9).
- **BOUNDARY — constant-time table-replication countermeasures (Brickell, Graunke,
  Ho, Qi ~2004; replicated T-tables across cache lines):** security-motivated,
  performance-negative, no single-core speed content. No entry.
- **BOUNDARY — Montgomery/Solinas/big-int modular arithmetic, fixed/sliding-window
  exponentiation:** D6b-5 already owns the Montgomery/magic-number mechanism; the
  rest is classical crypto-engineering, no new mechanism class. Not logged.
- **BOUNDARY — NTT-based PQC (Kyber/Dilithium AVX2) throughput numbers:** candidate
  extra data points for D10E-3's table, but the numbers I could reach were not from
  primary sources this session; left out rather than mislabeled.
- **KMC3 / signature-partitioned k-mer counting:** a real measured bio win
  (Bioinformatics 2017/2020 line; MSD radix sort + signatures; ~7× class vs
  Jellyfish in the paper's own multi-threaded runs) — but the mechanism is a
  partitioning/sorting engineering package whose headline is multithreaded, and its
  single-core residue overlaps D7e-1's territory. Recorded here as a pointer for the
  d7 lane rather than a staged entry.

## 3. Single-core purity ledger

- D10E-1: clean (bits = lanes in one register file, one core).
- D10E-2: clean (all ladder numbers single-core; multi-buffer AVX2 = lane interleave,
  one core).
- D10E-3: clean with one flag (BLAKE3's tree structure excluded from single-core math).
- D10E-4: clean.
- D10E-5: clean.
- D10E-6: clean.
- D10E-7: **flagged** — headline numbers multithreaded/server; mechanisms per-item;
  single-core band stated separately and honestly.

## 4. TOP-3 strongest findings

1. **D10E-2 — the AES-NI lesson, fully priced:** algorithm work bought ~2× in a
   decade (15→7.6 c/B); the ISA bought 5–8× in one step, with a measured ~25-month
   software-stack adoption lag and a ~6.4× measured ecosystem effect — and the
   counter-example (VPCONFLICTD, 15–37 cycles, slower than the software idiom it
   targeted) fixes the boundary: fixed-function-shaped kernels fall to ISA,
   data-shaped kernels don't. The missing half of compendium row E3, and a direct
   guard for the algorithm-first thesis.
2. **D10E-1 — LUT-elimination via bit-sliced boolean networks:** the DB's SWAR family
   gains its missing member — not bit-lanes-for-branches or bit-lanes-for-throughput,
   but bit-lanes-that-delete-memory-traffic — anchored by a measured result where the
   constant-time version *beat* the fastest table version on its own hardware
   (7.59 c/B, CHES 2009). Transfer band 1.5–3× on data-indexed-table hot paths;
   cheap falsifier staged.
3. **D10E-7 — the bio "refuse the expensive semantics" class:** two orders of
   magnitude (kallisto), seconds-vs-hours (Mash), 36×-at-equal-sensitivity (MMseqs2)
   — all measured, all peer-reviewed, all instances of the Law-3 work-deletion shape
   at algorithm scale, and none overlapping D7e-1's succinct-structure entry.
   Carry the purity flag (multithreaded measurements) into the DB entry.
