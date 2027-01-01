# P7-C-R6 pre-registration — the three-predicate regime-router grid falsifier

**Written:** 2027-01-01, BEFORE any timing of the p7cr6 grid existed (the only
prior timing data used to fill the router table is published campaign data from
C1/C2/C4/C5 and literature numbers cited in P7-auto6 — the table is a
prediction from those, and this run is its falsifier).
**Implementer:** P7-C-R6 (composition/audit lane). Program:
`experiments/benchmarks/p7cr6_router.c` (to be written immediately after this
file; no run before both files exist). Raw output: `phase7/raw/p7cr6_runs.csv`,
`p7cr6_features.csv`, `p7cr6_sinks.txt`.

## 1. What is being tested

P7-auto6 §A6/A7 predicts: a three-predicate lookup table (no learning) over
(footprint F, dependency-depth D, regime R) routes each input to the
law-legal arm bundle and captures ~80–90% of the per-input oracle arm-choice
value, at ≤2% feature-extraction overhead, on the campaign's arm portfolio
(batch / prefetch / layout / deletion) across the harness suite
(BFS, hash-join, KV, scan).

## 2. Fixed arms (per workload; bundle classes from P7-auto6 A7 stage 2)

| Bundle | hj (chained hash-join probe) | kv (OA point lookup) | bfs | scan |
|---|---|---|---|---|
| BASE | chain | aos | linked | aos |
| L (layout) | csr | soa | csr | soa |
| LS (layout+SIMD) | csr_simd | soa_simd | csr_simd | soa_simd |
| LSB (+batch) | csr_simd_batch16 | — (not built) | — (not built) | — (streaming no-op) |
| LSP (+prefetch only) | csr_simd_pref16 | — | — | — |
| LSBP (+batch+pf staging) | — | soa_simd_batch32_pf | csr_simd_batch32_pf | — |
| DEL (deletion) | ph direct index (dense cells only) | ph direct index (dense cells only) | N/A | N/A |

Unbuilt bundle×workload cells are marked N/A and excluded from every arm
comparison; the router never routes to an N/A arm (preregistered guard:
routing to an N/A arm = program abort, not silent fallback).

## 3. Fixed grid (22 cells)

- **F (footprint predicate):** S = working set sized to fit the 16 MB P-core
  L2 with headroom; L = working set ≥ ~48 MB (DRAM regime, warm reps — the
  c4-named SLC+DRAM partial-regime confound is inherited and named, cold
  scrub runs are a follow-up).
- **D (dependency-depth predicate):** hj: chain length ~1 (NBUCK=POOL) vs ~8
  (NBUCK=POOL/8); kv: load factor 0.30 (shallow probes) vs 0.85 (deep probes);
  bfs: degree 2 vs 16; scan: streaming, D=0 in both cells (axis degenerate —
  recorded as such).
- **R (regime predicate: deletion-eligibility):** dense domain [0,2^(b+1))
  (DEL buildable) vs full-range u32 keys (DEL impossible). bfs/scan: no keys
  → R=NA in both cells.
- Cells: hj 2×2×2=8, kv 2×2×2=8, bfs 2×2=4, scan 2 (F only). Total 22.

Sizing (fixed here): hj S POOL=2^19 NPROBE=2^19; hj L POOL=2^23 NPROBE=2^20.
kv S NKEYS=2^18 NPROBE=2^19; kv L NKEYS=2^20 NPROBE=2^20 (slots=NKEYS/LF).
bfs S NV=2^17; bfs L NV=2^20; edges = NV×DEG. scan S n=2^18 records; scan L
n=2^22 records (16 B each). Sink = value-sum ^ hitcount<<32 (hj/kv),
acc+reached+levels (bfs), sum (scan); identical across arms; exit 1 on drift;
warm-up pass verifies, every rep re-verifies.

## 4. Fixed router predicates and features (implemented in the program, priced)

- **f1 footprint (static, free):** measured working-set bytes vs L2 size
  queried via sysctl `hw.perflevel0.l2cachesize`. F = S if WS ≤ L2, else L.
- **f2 depth (sampled, µs):** walk the actual resolution structure for a
  1,024-probe sample; mean hops. D = deep if mean hops > 2 (preregistered
  threshold). bfs: D from degree (static); scan: D = 0.
- **f3 regime (sampled, µs):** 1,024-probe max-key range test: dense-eligible
  if sample max < 2^24 (preregistered threshold). bfs/scan: R = NA.
- Overhead = wall time of f2+f3, measured as median over 200 iterations
  (ns precision via repetition), reported absolute and as % of the smallest
  timed kernel in each cell.

## 5. Fixed router table v1 (the prediction under test)

Derived ONLY from published prior measurements (C1/C2/C4/C5, e-law2x bounds,
P7-auto6 A6) — no cell of this grid has been timed yet:

| Condition | Routed bundle | Prior basis |
|---|---|---|
| R=dense AND workload has DEL (any F, D) | DEL | C2 4.58×, C4 5.42× marginals; batch subsumed (0.98×) after deletion |
| else hj: F=S | LS | C5 S2 best arm at 16 MB (S3 batch only 1.06×, S4 prefetch 0.85×) |
| else hj: F=L, D=deep | LSB | C5 batch 1.06× + C5 §4 prediction that max() moves toward batch at DRAM |
| else hj: F=L, D=shallow | LSP | C5 §4 prediction that prefetch may win at DRAM on shallow buckets — **the table's explicit gamble** |
| else kv: F=S | LS | L7 regime law (throughput-bound probes) → no hiders predicted |
| else kv: F=L | LSBP | C1 KV-D (batch32+pf dominant at DRAM) |
| else bfs: F=S | LS | c1 DRAM data + E-BDL prefetch 1.20× only at DRAM scale |
| else bfs: F=L | LSBP | same |
| else scan: any F | LS | streaming; hiders predicted ~1.0 |
| feature failure / unclassifiable | BASE | SATzilla backup-solver guardrail |

Per-workload bundle→arm mapping fixed in §2 table. E1 (successor-prefetch on
dependent streams) is NOT implemented — recorded as a follow-up, so the table
never routes to a prefetch-on-dependent-chain form.

## 6. Comparators and metrics (fixed before the run)

- **Static default (DEFAULT):** LS in every cell — the "reasonable static arm"
  a non-adaptive deploy would ship.
- **SBS-global:** per workload, the single arm minimizing summed median time
  across that workload's cells (computed from data; definition fixed now).
- **Oracle:** best arm per cell (min median).
- **Router:** table output + measured features; router cell time = chosen
  arm's median + feature cost.
- Reported per workload: value vs DEFAULT (t_DEF/t_RTR) and vs SBS-global;
  gap closed = (t_SBS − t_RTR)/(t_SBS − t_ORACLE) per cell and aggregated
  (median over cells); misselection count and worst router/oracle ratio.
- Protocol: 1 untimed warm-up + 5 recorded reps per arm per cell, arms
  interleaved per rep with rotated order (D8 drift rule), `taskpolicy -c
  utility`, CPU time (getrusage) primary + wall secondary, load1 recorded per
  rep. No speedup arithmetic crosses workloads or baselines (iron rule).
  All bands stated per workload; nothing multiplied across different baselines.

## 7. Pre-registered kill conditions (from P7-auto6 A7, made exact)

- **K1 (overhead):** feature extraction > 2% of the smallest selected-arm
  kernel time in any cell → router too expensive at that granularity; the
  ~100 µs amortization floor from P7-auto6 A7 is the measured boundary.
- **K2 (no selector needed):** any single static arm within 10% of oracle on
  ≥90% of cells → the negative finding "no router needed for this suite";
  kills the per-input-selection thesis for this arm portfolio.
- **K3 (fragmentation):** router closes < 60% of the aggregate (SBS−oracle)
  gap → regimes fragment beyond three predicates; a learned model gets its
  chance (recorded, not built here).
- **K4 (misselection cliff guard):** router must not exceed 1.25× oracle time
  on any cell; violations counted and reported (a router that occasionally
  eats a 2× cliff is worse than DEFAULT even if its mean wins).
- Separation precondition: the logged feature values (f1/f2/f3 per cell) must
  separate the grid axes as labeled; any cell whose measured f2/f3 disagrees
  with its intended axis label is reported as a predicate-resolution failure
  (and excluded from kill-condition K3 arithmetic only if the label itself
  was wrong — disclosed either way).

## 8. Dated pre-measurement amendments (2027-01-01, before the program was written)

- **A1 (kv D knob):** load factors {0.30, 0.85} are unreachable under power-of-two
  slot masking (0.85 → rounds to LF 0.48). Amended to **LF 0.25 (shallow) /
  0.5 (deep)**. Consequence, disclosed: the f2 separation is weaker than the
  original intent — predicted mean probe hops ≈1.55 (shallow) vs ≈2.5 (deep)
  against the unchanged f2 threshold of 2. kv deep LF 0.5 is exactly C1's
  measured configuration; kv S nkeys=2^17, kv L nkeys=2^20 (slots = 4×nkeys
  shallow / 2×nkeys deep).
- **A2 (bfs deep degree):** 16, not 8 — degree 8 (2^20×8 = 8M edges; linked
  adjacency 64 MB). Degree 16 would need 128 MB of edge nodes for no
  additional regime information.
- **A3 (sizing corrections from WS arithmetic):** hj S POOL=2^18 NPROBE=2^18
  (working set ≈4.4 MB ✓ fits L2; 2^19 would have been ~19 MB — not
  L2-resident); kv S NPROBE=2^18; kv L working set ≈44 MB (amended from
  "≥48 MB" to "≥40 MB"); f1 footprint DEFINED as the bytes actually touched
  during the timed probe phase (max over arms), not total allocated.
- **A4:** scan L n=2^22 records (64 MB AoS / 128 MB SoA touched) ✓.

## 9. Disclosures fixed in advance

- Warm-only (no cold-scrub cells this run) — named confound, follow-up.
- hj L dense PH table spans 2^24 entries (64 MB) — build cost untimed,
  recorded to stderr (c1/c2/c4 convention).
- Single run session on one machine (Apple M3, shared load — named confound);
  if load1 during any rep exceeds 5.0, the session is re-run before booking.
- No git commands; this prereg + report + raw CSVs are the only artifacts.
