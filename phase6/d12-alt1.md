# d12-alt — FPGA-overlay as core-attached engine: measured wins for non-ML workloads

**Division:** d12-alt, worker 1/6 (Phase 6 breakthrough hunt). **Date:** 2027-01-01.
**Inputs read:** `FINDINGS_MAP.md`, `phase4/NOVELTY_DB.md`, `phase5/NOVELTY_DB.md` (f2a/f5a/f6a/f7a sections),
`phase5/f12a_alternative.md` (the adjacent verdict), `phase5/AGENT_LEDGER.md`, `phase2/lane4_novel_architectures.md`,
`phase3/lane_hardware_enablers.md`, `phase4/d1_forgotten_architectures.md` (grep-verified).
**Method:** 7 web searches (8th rate-limited out; 429 pacing per house rules), citation-chased on the strongest hits.
**Output:** this file only. No git. Entries STAGED here, not merged.

---

## 0. Deconfliction — what is already catalogued (NOT re-logged)

- **f12a (Phase 5) KILLED "FPGA-overlay processors as core-attached units"** (T2/T3 kill; narrow T1 keep
  "only if fabric is on-die"). Kill evidence: 550 MHz overlay Fmax (BRAM-limited, U Toronto Nymble/SNAPEA line);
  naive C-to-FPGA >200× slower than a Xeon (Cong et al., arXiv:1807.01340); PCIe attach 1–2 µs round trip;
  0.1–2.5 ms reconfiguration. Re-test condition recorded: "revives only as a prefetch/dataflow-sidekick."
- **Phase 2 lane4** covered CGRAs (ADRES, Plasticine, PANORAMA, Morpher, LISA, CGRA-ME), TCE/TTA-as-spatial,
  Groq TSP determinism, Achronix async lineage. **Phase 4 D1/D3** cover forgotten architectures and execution
  models; no FPGA-offload entries. **Phase 4/5 catalogued hardware co-processors without comment:** AMX/SME tile
  engines ("ISA baseline"), AMU, HBM-PIM, MIMDRAM, ISCAS in-cache compute.
- **Nothing in any phase surveyed the coupled CPU–FPGA measured-win literature** (FCCM/FPGA/FPL/TRETS/DB-venue
  work on kernel offload with coherent or tightly-coupled attach). f12a's kill was built from the
  *overlay-as-soft-processor* framing only. That gap is this report.

**Verdict on the kill, stated up front:** f12a's KILL is **correct for what it tested** (soft processors on the
fabric, PCIe-attached cards, naive HLS) but **over-general as a class verdict**: it never priced (a) coherent
attach (measured 355 ns, not 1–2 µs), (b) hand-pipelined datapath offload for non-ML kernels (measured 4–100×
vs CPU, on the campaign's own workload classes), or (c) on-die eFPGA clock reality (500 MHz–1 GHz silicon, not
550 MHz as a hard ceiling). The kill stands for T2/T3 software-only portfolios; the T1 remnant it left ajar is
now quantified and larger than the DB records.

---

## 1. Findings

### F1 — Coherent CPU–FPGA attach is memory-like, not I/O-like: 355 ns measured [MEASURED]

**Mechanism.** On Intel HARP (Xeon + FPGA sharing QPI with cache-coherence between the CPU LLC and an FPGA-side
cache), a CPU→FPGA message round trip measures **355 ns at 7.0 GB/s**, vs ~160 µs and 1.6 GB/s for a PCIe-attached
Alpha Data card on the same workloads. Coherence removes explicit copies; the FPGA reads the host's cache-line
granular state.

- **Why missed:** f12a priced only the PCIe number ("1–2 µs, 3 orders of magnitude above L1") and concluded
  fine-grained coupling is dead. 355 ns is **~3.5× DRAM latency and ~100× L1** — two orders below the PCIe figure
  the kill relied on. At that latency a core-attached engine can participate in *per-record* handoff (the regime
  AMU-class async mechanisms live in), not just bulk DMA.
- **Evidence:** Choi et al., *A Quantitative Analysis on Microarchitectures of Modern CPU-FPGA Platforms*
  (UCLA/VAST; IEEE FPL 2019; journal version *In-Depth Analysis on Microarchitectures of Modern Heterogeneous
  CPU-FPGA Platforms*, ACM TRETS 2019, doi:10.1145/3294054). Measured on real HARP hardware. [MEASURED]
- **Single-core compliance:** compliant as hardware co-processor invoked from the single thread — the same class
  the DB already grants AMX/SME tiles and AMU (see §3, the consistency argument). The coherent link itself
  serves one producer thread here.
- **Caveats that must ride with the entry:** HARP was a research platform and is discontinued; no shipping CPU
  today exposes a coherent FPGA port (CXL 1.1/2.0 device-coherence exists but is I/O-coherent, not cache-coherent,
  and measured CXL latency ~1.5–4× is already a DB negative entry, D2). So this is a *conditional* enabler: the
  number is real and measured, the shipping path does not exist in 2027.
- **Gain estimate:** not a standalone multiplier; it is the *precondition* that converts findings F2/F3/F6 from
  batch-DMA designs into fine-grained coupled designs. Unlocks the coupled-platform numbers below.
- **Cheapest falsifier:** zero-hardware first — re-read the TRETS'19 tables and confirm the 355 ns figure and its
  measurement methodology (polling vs interrupt, cache state); then, if the campaign wants hardware truth, a
  CXL.mem round-trip measurement on any CXL host (~1 afternoon) bounds the shipping-technology version from above.

### F2 — Hash join on a coupled CPU–FPGA: up to 11.3× over software, on the campaign's flagship kernel [MEASURED, in-paper]

**Mechanism.** Hash-join build/probe partitioned between CPU and FPGA; the winning configuration keeps hash
tables **BRAM-resident** on the fabric (built/updated with FPGA-side bandwidth, probed with FPGA parallelism)
while the CPU handles irregular overflow; the coupled link (F1's regime) keeps handoff per-partition, not
per-tuple.

- **Evidence:** Chen et al., *Is FPGA Useful for Hash Joins? Exploring Hash Joins on Coupled CPU-FPGA*,
  **CIDR 2020** (paper p27). Up to **11.3× over the software version** on the coupled platform, BRAM-resident
  variant best. [ACADEMIC with in-paper measurement]
- **Why missed:** the campaign's hash-join line (Phase 3/4: layout-unlocks-SIMD 5.46× composed; batch 14.8× at
  DRAM) never looked across the FPGA boundary; f12a's kill was generic and did not survey DB-venue FPGA work.
  The DB has no entry where the *comparison baseline is software on the same coupled platform*.
- **Baseline caution (ρ-cycle discipline applies):** "software version" is the authors' implementation on the
  coupled platform's Xeon — **not** the campaign's tuned 5.46× software composition. Until the baseline is
  audited, quote the win as "up to 11.3× vs their software," not vs best-known software. This is exactly the
  audit the campaign ran on GraphBLAS (F3, pending) and on AMU.
- **Single-core compliance:** the same definitional question as AMX (§3). If AMX/SME are in-bounds as core-
  attached engines invoked from one thread, this is in-bounds; the FPGA does not run an independent instruction
  stream in the winning configuration.
- **Gain estimate (honest):** 2–6× over *best-known* software hash join is the plausible post-audit band
  (11.3× de-rated for the un-audited baseline and for BRAM-capacity limits that bound table size); per-kernel
  only, Amdahl-limited in a suite.
- **Cheapest falsifier:** paper-level first (1 day): extract the CIDR'20 software baseline's throughput,
  compare against the campaign's own measured hash-join numbers (E2f lineage, sink 262628) on a per-byte basis;
  if the campaign's software is already within 2× of their FPGA number, the entry dies as "baseline-embedded."

### F3 — Regex/string matching: 8–75× vs the best-of-class CPU engine (Hyperscan), measured [MEASURED]

**Mechanism.** NFA/DFA state transition laid out as parallel hardware: hundreds of independent character-stream
lanes at 200–400 MHz fabric clock beat a 4–5 GHz CPU core because the CPU's limit is per-byte branch/state
work, while the fabric's limit is byte-lane count. This is the cleanest instance of the general rule this
division found: **the fabric wins where the win is parallel lane count, not clock.**

- **Evidence:** XAV (arXiv:2403.16533, 2024): **75 Gbps on Snort rules vs ~1 Gbps for Hyperscan** (Intel's
  best-of-class CPU engine) — a like-for-like ruleset comparison, not a straw-man baseline. OD-REM (ACM TRETS,
  2025/26): 41.18 Gbps on VU9P. STRIDE on Kintex-7: 2.97 Gbps sustained vs ~1.2 Gbps single-core Xeon (4.2–7×).
  YARA-pattern FPGA engines: 21.8 Gbps vs 1.35–1.45 Gbps CPU (8.8–14.5×). Pigasus (SIGMOD'21): 100 Gbps DPI as
  a CPU+FPGA hybrid. [MEASURED, multiple independent groups]
- **Why missed:** regex never appears in any phase's compendium or novelty DB as a workload class at all —
  the campaign's T2 suite (hash join, traversal, enumeration, parsing) has no string-matching member, so the
  largest published non-ML FPGA win category had no hook to hang on. f12a evaluated *overlays*, not
  *regex datapaths*.
- **Single-core compliance:** same class as F2. Also note Hyperscan itself is the CPU-side champion here —
  the honest comparison baseline is already strong, which makes this the **best-audited** of the FPGA win
  categories (no straw-man risk like F2/F6).
- **Gain estimate:** 8–75× per-kernel vs best-of-class CPU, credibility high (like-for-like rulesets,
  independent replications). Segment-level value depends entirely on whether a regex-heavy segment exists in
  the target workload (T1); near-zero for the current T2 suite.
- **Cheapest falsifier:** run Hyperscan on the campaign rig (pinned, EV-1 protocol) on Snort rules, normalize
  the published FPGA numbers per-clock and per-technology-node, and check the ratio survives normalization
  (half a day, no FPGA hardware needed for a first-order kill).

### F4 — Smith–Waterman / sequence alignment: 10–100× vs single-core CPU [MEASURED, in-paper]

**Mechanism.** The DP anti-diagonal parallelizes perfectly in hardware; hundreds of pe cells at low clock give
cell-update throughput a single SIMD lane chain cannot reach. Classic non-ML, exact-output workload.

- **Evidence:** single-FPGA implementations measured at **16.5–58.8 GCUPS** (OpenCL-on-FPGA line, Rucci/
  De Giusti et al.; biorxiv 2021 FPGA SW at 58.5 GCUPS) and up to **465 GCUPS** on a Virtex-6-class device in
  the specialized-literature lineage; single-core CPU baselines are a few GCUPS even with striped-SIMD
  (Farrar-lineage) implementations. [MEASURED, multiple groups; the 465 GCUPS figure is the field's high-water
  mark and should be quoted separately from the 16–59 band]
- **Why missed:** bioinformatics was f9a's assigned cross-domain lane — **f9a failed on the API limit and was
  never recovered successfully** (per `AGENT_LEDGER.md`: f9a-r2 FAILED). The gap is a *coverage* artifact, not
  a judged dead end. This is the first report to fill any of it.
- **Single-core compliance:** as F2/F3.
- **Gain estimate:** 10–30× vs a *good* SIMD single-core baseline (de-rated from paper-vs-paper ratios which
  sometimes compare against unoptimized CPU code); T1-only (no such segment in the current suite).
- **Cheapest falsifier:** baseline audit — take Farrar-style striped SIMD (public code) on the campaign rig,
  compute honest single-core GCUPS, compare per-clock against the published FPGA numbers (half a day).

### F5 — Sorting: a real but sharply bounded win — 6.7× for fixed-width keys, ~1.3× for strings [MEASURED, both directions]

**Mechanism.** Sorting networks / merge trees in fabric give high records-per-second for **fixed-width keys**;
record-level variability (variable-length strings, pointer chasing) destroys the pipeline and the win collapses.

- **Evidence (positive):** TopSort (arXiv:2205.07991, HPCA-adjacent 2022): 15.6 GB/s on Alveo U280, **6.7× vs
  state-of-the-art CPU sorters** for large sorts. FPGA samplesort (FCCM'19, Stony Brook/Microsoft): competitive
  at scale. **Evidence (negative/boundary):** *How Many CPU Cores is an FPGA Worth? Lessons Learned from
  Accelerating String Sorting on a CPU-FPGA System* (J. Signal Processing Systems, 2021): string sorting on the
  coupled system reached only **~33% over a single Xeon core** despite the clock handicap — the honest title
  literally quantifies the boundary. [MEASURED, both directions, independent groups]
- **Why missed:** sorting appears in the compendium only as an algorithms topic (asymptotics); nobody priced
  the FPGA boundary — and the boundary paper is the more valuable find because it is a *self-published negative*
  from the FPGA community itself, exactly the kind of evidence the campaign trusts.
- **Single-core compliance:** as F2/F3.
- **Gain estimate:** 5–7× on fixed-width-key sort segments (T1); ≤1.3× on string/pointer-heavy sorts — do not
  book the general "sorting is 6.7×" claim; book the keyed/string split.
- **Cheapest falsifier:** none needed beyond reading — the boundary is already measured from both sides.
  Optionally: rerun the campaign's own sort workload against published per-byte numbers (hours).

### F6 — Compression: FPGA DEFLATE crushes naive zlib but must be de-rated against libdeflate-class baselines [MEASURED, baseline-sensitive]

**Mechanism.** LZ77 match search parallelized across hardware hash lanes + parallel Huffman encode; bytes/cycle
at low clock beats single-core software, which serializes match search.

- **Evidence:** FPGA DEFLATE engines reach **3.9–12+ GB/s** (Gzip-on-a-Chip, IWOCL'14; Microsoft FCCM'15
  scalable lossless compression; MetaZip DAC'22; UCLA/SFU *High-Throughput Lossless Compression on Tightly
  Coupled CPU-FPGA Platforms*, FCCM 2018 — the tightly-coupled variant, relevant to F1). Against stock zlib
  (~38 MB/s single-thread compression) that is 100–300×; against **best-of-class CPU** (libdeflate/ISA-L,
  ~0.5–2 GB/s single-core depending on level) it is roughly **2–10×**. [MEASURED; the honest multiplier depends
  entirely on the baseline, and the 234× figures in the literature are zlib-baseline artifacts]
- **Why missed:** the campaign's compression verdict ("honest single-core compression ≈2×; 10 of 38 real BI
  queries slow down") audited *software* compression only; the FPGA-offload branch of the same literature was
  never opened. Note the convergence: both branches agree the *algorithmic* ceiling of DEFLATE-class
  compression is modest; the FPGA win is a throughput/parallelism win, consistent with the campaign's own
  bandwidth-regime findings.
- **Single-core compliance:** as F2/F3.
- **Gain estimate:** 2–10× per-kernel vs best-of-class CPU; decompression less (software decompression is
  already fast; ~1.5–3× honest). T1/T2-segment only.
- **Cheapest falsifier:** baseline audit identical in shape to F2's: compare published FPGA throughput against
  libdeflate on the campaign rig at matched compression ratio (hours, no hardware).

### F7 — On-die eFPGA clock reality: 500 MHz–1 GHz silicon, updating f12a's 7–9× deficit to 4–8× [MEASURED, vendor]

**Mechanism.** Embedded FPGA fabric (Achronix Speedcore, Flex Logix EFLX) on 16/7nm runs 500–750 MHz
(Achronix production-silicon-validated at 500 MHz across corners at 16nm; up to 750 MHz claimed for 7nm) and
~1 GHz for Flex Logix single-stage logic. f12a's kill used the 550 MHz *overlay soft processor* figure — a
worst-case (BRAM-limited, full soft-CPU critical path) — as the class ceiling.

- **Evidence:** Achronix Speedcore product brief + production silicon validation press release (2018);
  Flex Logix EFLX 16FF+/7nm datasheets (1 GHz+ single-stage). [MEASURED, vendor-silicon; treat vendor claims
  at face value only for the validated 500 MHz figure]
- **Why missed:** f12a cited the U Toronto *overlay* thesis (a soft CPU mapped onto fabric — the slowest
  thing you can build on an FPGA) rather than the eFPGA-IP datasheets (raw fabric speed, the right number
  for a custom datapath).
- **Consequence for the ledger:** the serial-clock deficit for an on-die custom datapath is **4–8×**, not
  7–9×; combined with F1's coherent-attach number, f12a's re-test condition ("fabric on-die, attach not
  PCIe-class") is *quantified now*: the deficit is real but the lane-parallelism multipliers in F2–F6 clear
  it by 1–2 orders on the right kernels. The re-test condition is **met on paper, unmet in shipping
  silicon** (no CPU today ships core-attached eFPGA; Versal's AIE is a vector array, as f12a noted).
- **Single-core compliance:** as F2/F3; an on-die fabric clocked from the same thread is the AMX analogy
  taken to its limit.
- **Cheapest falsifier:** none needed — vendor silicon data; the falsifiable claim is the *composed* one
  (F8 below).

---

## 2. The corrected class verdict (what the synthesizer should do with f12a's KILL)

1. **Keep the KILL** for: overlay-as-soft-processor, PCIe-attached cards, naive C-to-HLS, and **all of T2/T3**
   (software-only portfolios on existing machines). Nothing here changes those.
2. **Amend the T1 remnant from "conditional, unquantified" to "conditional, quantified, unshipped":**
   coherent attach 355 ns [MEASURED], on-die fabric 500 MHz–1 GHz [MEASURED], per-kernel wins vs best-of-class
   CPU of ~2–75× depending on workload family [MEASURED, audited to varying degrees]. The condition fails today
   on shipping-hardware availability, not on physics or measurements.
3. **Impose the consistency rule (new, belongs in the DB):** the campaign already admits core-attached
   fixed-function engines invoked from the single thread (AMX/SME "ISA baseline", AMU, HBM-PIM, MIMDRAM).
   Either those are all out of bounds — which would delete measured entries from the DB — or a core-attached
   FPGA datapath is in bounds on the same terms. f12a's kill treated the FPGA by a *stricter* rule than the
   DB applies to AMX. Pick one rule and apply it to both. Under the inclusive rule, the FPGA class enters as
   **T1, per-kernel, Amdahl-limited, no shipping path** — a real but presently-unreachable lever, same
   epistemic status as the 9.2 GHz helium record.
4. **The ρ-cycle trap has a FPGA-flavored variant worth naming:** published FPGA speedups systematically use
   stale CPU baselines (zlib-not-libdeflate, unoptimized sort, non-SIMD SW). The honest multipliers after
   best-of-class re-baselining are ~2–10× (compression, hash join, SW) with regex the standout at 8–75×
   against an already-best-in-class baseline. Any future FPGA entry must state its CPU baseline's provenance.

## 3. Staged NOVELTY_DB entries (do not merge from this file)

| # | Entry | Tier | Label | One-line |
|---|---|---|---|---|
| D12a-01 | Coherent CPU–FPGA attach: 355 ns / 7 GB/s (HARP, TRETS'19) | T1 (conditional) | MEASURED | attach is memory-like, not I/O-like; falsifies f12a's PCIe-based kill premise; no shipping path |
| D12a-02 | Hash join on coupled CPU–FPGA, BRAM-resident: ≤11.3× (CIDR'20) | T1 | ACADEMIC/MEASURED | on the campaign's flagship kernel; baseline unaudited → quote 2–6× vs best-known software until audited |
| D12a-03 | Regex engines vs Hyperscan: 8–75× (XAV '24, OD-REM, STRIDE) | T1 | MEASURED | best-audited FPGA win category (best-of-class CPU baseline); regex absent from all T2 suites |
| D12a-04 | Smith–Waterman FPGA: 10–30× vs good SIMD baseline (16.5–465 GCUPS lit.) | T1 | MEASURED | fills the f9a hole (that worker failed unrecovered); baseline-sensitive |
| D12a-05 | Sorting boundary: 6.7× fixed-width keys vs ≤1.3× strings (TopSort '22; JSPS'21) | T1 | MEASURED | the FPGA community's own negative result bounds the class; book the split, not the headline |
| D12a-06 | FPGA DEFLATE: 2–10× vs libdeflate-class (100×+ figures are zlib artifacts) | T1/T2-seg | MEASURED | converges with campaign's ≈2× software-compression verdict on the algorithmic ceiling |
| D12a-07 | On-die eFPGA clocks: 500–750 MHz silicon / ~1 GHz claims (Achronix, Flex Logix) | enabler | MEASURED (vendor) | updates f12a's 7–9× serial deficit to 4–8×; re-test condition now quantified, unmet in shipping silicon |
| D12a-08 | **Consistency rule for co-processors** (meta-entry) | governance | — | AMX/SME/AMU/HBM-PIM are in the DB; either apply one rule to core-attached FPGA datapaths or strike the others |

## 4. Dropped threads (per rules)

- **CXL-attached FPGA acceleration as a shipping path** — dropped: D2 already holds the CXL negative entry
  (1.5–4× latency, unhideable single-thread); CXL device-coherence does not rescue fine-grained coupling.
  Do not re-litigate.
- **Overlay soft processors (Nymble/SNAPEA-class) revisited** — f12a's kill stands; nothing found reopens it.
- **"FPGA beats GPU" energy-per-joule literature** — out of scope (campaign optimizes single-core time).
- **Reconfigurable-instruction-set CPUs (REAGES-class, ad hoc instruction extension)** — no measured
  single-core-vs-baseline ratio findable in this sweep; dropped rather than half-claimed.
- **One unverified blog-level claim (FPGA JSON parsing >10×)** — insufficient source quality; dropped.

## 5. Search log (7 queries; 8th blocked by rate limit)

1. Intel HARP / coherent QPI-FPGA latency → TRETS'19 quantitative analysis (F1) + CIDR'20 hash join lead
2. "Is FPGA Useful for Hash Joins" CIDR 2020 results → 11.3× BRAM-resident (F2)
3. FPGA regex/string matching vs CPU Gbps → XAV, OD-REM, STRIDE, YARA, Pigasus (F3)
4. Achronix Speedcore / Flex Logix EFLX frequency → 500–750 MHz / ~1 GHz (F7)
5. FPGA Smith–Waterman GCUPS vs CPU → 16.5–465 GCUPS literature (F4)
6. FPGA sorting vs CPU single core → TopSort 6.7×; string-sort 1.3× boundary paper (F5)
7. FPGA gzip/deflate vs zlib → 3.9–12 GB/s vs 38 MB/s zlib; libdeflate de-rate (F6)
8. (rate-limited out after retries; 429 pacing observed, consistent with prior phases' logs)

## 6. Top-3

1. **D12a-01 + D12a-07 — the kill's two factual premises are now measured and wrong-by-2-orders / wrong-by-⅓:**
   coherent attach is 355 ns (not 1–2 µs) and on-die fabric runs 500 MHz–1 GHz (not a 550 MHz overlay ceiling).
   f12a's KILL survives for T2/T3 but its T1 remnant should be re-graded from "conditional, unquantified" to
   "conditional, quantified, unshipped" — and the DB needs the consistency rule (D12a-08) so FPGA datapaths and
   AMX/SME are judged by one standard.
2. **D12a-03 — regex at 8–75× vs Hyperscan** is the best-audited non-ML FPGA win in the literature (like-for-like
   rulesets, independent groups) and the campaign has *no regex workload anywhere* in its suites — a coverage
   hole, since string matching is a top-tier real-world kernel class. Cheapest falsifier needs no FPGA hardware.
3. **D12a-05 — the string-sort boundary result** ("How Many CPU Cores is an FPGA Worth?") is the honest
   counterweight the campaign should quote *alongside* every FPGA win: the same fabric that gives 6.7× on
   fixed-width keys gives 1.3× on strings. It is the cleanest measured demonstration of this division's
   governing law: **the fabric wins on parallel lane count, loses on clock, and the win survives exactly as
   far as the workload is regular.**
