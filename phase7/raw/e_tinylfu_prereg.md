# E-TINYLFU — PRE-REGISTRATION (stated before any measurement)

**Runner:** P7-X-TINYLFU (Phase 7 falsifier). **Mission:** test P7-alg2 entry
OA-5's MODEL band 1.5–5× for TinyLFU-class cache admission on the campaign KV
probe class — "hit-rate-mediated throughput vs no-admission baseline at 2+
residency regimes, working-set-boundary, skewed Zipf workload, exact lookup
semantics preserved." OA-5's own kill rule: "kill if <1.3× vs plain LRU at
every cache size."

This file is written BEFORE the harness is built and before any timing number
exists. It fixes the design point and decision rule so the verdict cannot be
fitted post hoc. No parameter is chosen after seeing a timing; any deviation
found necessary after launch is logged as a dated amendment in the report, not
silently absorbed.

## Design point (fixed before measurement)

- **Shape:** KV cache in front of a complete backing KV store (the "DRAM"
  tier), one thread, Apple M3 (16 MB P-core L2). Every accessed key EXISTS in
  the backing store, so lookup semantics are exact and identical in all arms:
  the cache is pure transparency, and arms can differ ONLY in hit rate. The
  sink (sum of returned values) is arm-invariant by construction and gated
  against an independent oracle every rep.
- **Backing store:** open-addressing linear-probe table (campaign C4 fair-
  baseline form), u32 key → u32 value, value = KVAL(k) = k ^ 0x9E3779B9.
  Universe U = 2^22 keys (all present), table 2^23 slots (LF 0.5),
  8 B/slot = 64 MB ⇒ DRAM-regime dependent probes (~13 MB-class above L2, the
  c4 primary regime, one size class up).
- **Workload:** NPROBE = 2^22 accesses, single stream pregenerated per session
  seed and reused read-only. Composition: 70% Zipf(s = 1.0) draws over a hot
  set of H = 2^15 ranks (exact-harmonic CDF, binary-search inversion; hot keys
  are a Fisher-Yates-selected sample of the universe, c4 selection-shuffle
  pattern); 30% one-shot noise — uniform draws over the full universe, i.e.
  keys used ~once and never again (admission poison: each one pollutes an
  LRU/CLOCK cache exactly once). This is the OA-5 falsifier's stated stream
  ("Zipf + one-shot noise").
- **Residency regimes (cache entries C ∈ {2^13, 2^15, 2^17}):** 0.25× hot set
  (below-boundary), 1× hot set (AT the working-set boundary — the regime the
  claim names), 4× hot set (above-boundary, where LRU is already adequate and
  the honest predicted ratio is ~1.0). Cache table = 2C slots (LF 0.5);
  C = 2^15 ⇒ 256 KB cache table (L2-resident) vs 64 MB backing table
  (DRAM) ⇒ natural hit/miss cost ratio on real silicon.
- **Eviction axis (declared substitution):** all arms use the SAME CLOCK
  (second-chance) eviction over the OA cache table — exact LRU list metadata
  is structurally hostile to open addressing (pointer per entry breaks the
  slot-array form). The arm axis is ADMISSION ONLY. Victim = CLOCK hand scan
  clearing reference bits.
- **Arms (three, identical code path except the admission decision on miss):**
  - A `admit_all`  — CLOCK, every miss admitted (the no-admission baseline).
  - B `tinylfu_cm` — CLOCK + TinyLFU Count-Min admission (Einziger/TOS'17
    shape): d = 4 rows × W = max(1024, C/8) saturating u8 counters;
    on every miss the candidate's counters increment, then the candidate is
    admitted iff est(candidate) > est(victim). Aging: all counters halved
    every 4W admission attempts. Sketch recording happens at admission time
    (the production Caffeine convention), NOT per access — a per-access
    update would tax the hit path ~4 loads and is logged as an untested
    variant in the report's caveats.
  - C `cf_doorkeeper` — CLOCK + Cuckoo-filter doorkeeper admission (the
    W-TinyLFU doorkeeper flavor with a cuckoo filter): 2 buckets × 4 slots,
    8-bit fingerprints, NB = 2^18 buckets (sized to hold ~one rep's distinct
    miss volume), standard cuckoo kick (≤500 moves, fallback overwrite).
    Admit iff key already present in the filter (seen ≥1 prior miss); else
    insert fingerprint and reject.
  - Admission logic runs ONLY on misses (amortized against an already-DRAM-
    cost event); the hit path is identical in all three arms.
- **Clock-hand perturbation on rejection (declared):** arm B's victim scan
  clears reference bits before deciding; on rejection the scan is not undone
  (cleared bits persist). Standard CLOCK behavior perturbed; identical across
  B/C where applicable; noted, not corrected.

## AMENDMENT 1 (2027-01-01 13:03 EET, still BEFORE first measurement — pre-build)

The TinyLFU arm splits into TWO variants because the TOS'17 mechanism admits
two legitimate sketch-recording conventions: **B1 `tinylfu_access`** updates
the sketch on EVERY access (paper read-path / Caffeine read-path convention —
taxes the hit path ~4 counter increments) and **B2 `tinylfu_admit`** records
only at admission time (write-path convention — hit path free, resident keys'
counts decay between misses). The claim gets its best fair shot: the report's
TinyLFU verdict uses max(B1, B2); the B1−B2 delta itself measures the
hit-path tax, which is a campaign finding either way. Arms are now A
`admit_all`, B1, B2, C `cf_doorkeeper` (cuckoo filter unchanged). Decision
rule reads "max over {B1,B2,C}". Cuckoo filter sized NB = 2^19 buckets
(2^20 fingerprint slots, 4 MB) across ALL regimes — sized to the distinct
miss volume (~1.26 M one-shots/rep ≈ 63% load), not to C; filter state
persists across reps like cache state (first settle pass establishes it).
No measurement has been made at the time of this amendment.

## AMENDMENT 2 (2027-01-01 13:1x EET, still BEFORE first measurement)

Implementation bugfixes found during smoke testing (no timing data seen, no
design-point or decision-rule change): (1) `cf_alt` alternate-bucket hash was
unmasked and could index outside the filter array — masked; (2) the B-arms'
victim-frequency peek ran during the fill phase, where a nearly-empty CLOCK
table made the victim scan cycle — admission now applies only at full
occupancy (fill-phase inserts unconditional in ALL arms); (3) watchdog guards
(bounded loops, exit 4) added to every probe/victim/filter loop so any
structural pathology fails closed instead of hanging. Official protocol
unchanged.

## AMENDMENT 3 (2027-01-01 13:2x EET, after smoke run, BEFORE official measurement)

Smoke data (NPROBE=2^20, 2 reps, tag=smoke, discarded — not official data)
showed ~23-29 ns/probe end-to-end, far below any DRAM-class miss cost. Cause
identified: the prereg's UNTIMED SETTLE PASS touches exactly the backing lines
the timed pass re-walks (same pregenerated stream), pre-warming them in
L2/SLC and collapsing the measured miss cost to LLC latency — a direct
confound on the hit/miss cost ratio R that the whole OA-5 translation rests
on. Fix, still pre-official-measurement: the settle pass is REMOVED. Per
timed rep: COLD phase = 256 MB scrub then timed pass (primary; matches the
c4 cold convention; backing misses pay true post-scrub latency); WARM phase =
no scrub, back-to-back timed passes (secondary; logical cache state persists
across reps in both phases, so both measure steady-state occupancy; warm's
~98 MB/pass miss working set still exceeds L2+SLC, so misses remain mostly
DRAM-class there too). Decision rule applies to the COLD phase as primary;
warm reported as the R-sensitivity secondary. Arms, workload, sketch/filter
parameters, and thresholds unchanged. Smoke observations logged for
transparency: hit rates at C=2^13 were A 27%, B1 47.5%, B2 46%, C 29%;
B1's hit-path sketch tax ~3 ns/access; one implementation bug fixed
(arm-B victim peek during fill phase cycled an empty CLOCK table — admission
now applies only at full occupancy; cf_alt index mask; watchdog guards added,
exit 4).

## AMENDMENT 4 (2027-01-01 13:3x EET, after diagnostic, BEFORE official measurement)

Diagnostics (separate throwaway binaries in /tmp, not part of the official
data) established the harness's latency-exposure physics on this M3:
random DEPENDENT-chain lookups into the 64 MB backing table cost ~48-135
ns/lookup, but INDEPENDENT random probes cost ~8 ns/lookup warm AND cold —
single-thread memory-level parallelism hides ~85-94% of DRAM latency for
independent probe streams. OA-5's translation arithmetic (R ≈ 10-50) priced
misses at raw DRAM latency, i.e. it implicitly assumes the SERIAL
request-response shape; the C4 harness's independent-probe shape exposes only
the throughput cost. Both shapes are legitimate KV engine shapes, so the
harness gains a MODE axis: `batch` (independent probes, C4-faithful, PRIMARY)
and `serial` (fully synchronous loop: the next probe index carries an
accumulator-masked dependency on the previous lookup's value — same keys,
same stream, same gates, physically serialized). Decision rule updated: the
BAND-SUPPORTED/WEAKENED/KILLED thresholds apply per (mode, C) cell on the
COLD phase; SUPPORTED requires replication in session 2 in the same cell
class; the report scopes exactly which mode/regime fired. Additionally the
structural cap S_max = (1-h_A)/(1-h_B) (miss-fraction ratio; the R→∞ limit)
is computed and reported per (mode, C) cell — a hit-rate delta cannot buy
more than this at ANY cost ratio, which bounds the reachable band honestly.
Warm-phase results are R-sensitivity secondaries.

## Decision rule (fixed before measurement)

Primary metric: CPU time (getrusage) ns/access; wall secondary; per-rep
paired ratios within a (session, regime, rep) cell. Speedup S(arm) =
geomean over reps of cpu(A)/cpu(arm). Sessions: S1 = 9 timed reps (seed
0x5EED1), S2 = 7 timed reps (seed 0xC0FFEE, different ⇒ different hot-set
placement, probe stream, one-shot keys). 95% log-t CI on the log-ratios.

- **BAND-SUPPORTED** iff max over regimes of S ≥ 1.5 with CI excluding 1.0 in
  S1 AND replicated in direction + CI-excluding-1.0 in S2. Then OA-5's MODEL
  band 1.5–5× is measured on its face (a single-regime confirmation does NOT
  claim the whole 1.5–5× span; the report states which regimes fired).
- **WEAKENED** iff max S ∈ [1.3, 1.5) with CI excluding 1.0 somewhere,
  replicated: OA-5 downgrades to a 1.0–1.5× supporting-lane mechanism; the
  MODEL band's lower edge is not met on our silicon.
- **KILLED** iff S < 1.3 at every regime in both sessions (OA-5's own kill
  rule): OA-5 closes at ≤1.3× and the P7-alg2 synthesis downgrades the
  frontier to "supporting lane, no portfolio credit" for this entry too.
- **Mediation check (secondary):** report cache hit rates per arm per regime;
  implied R = (S−1)/Δh reported as a [MODEL] consistency quantity against the
  claimed R ≈ 10–50 translation arithmetic. A throughput win with Δh ≈ 0
  would flag a confound and the win is NOT creditable.
- The above-boundary regime (C = 2^17) acts as the honesty control: a large
  "win" there would indicate an artifact (the mechanism should price ~1.0×
  when LRU is adequate).

## Correctness gates (fail-closed, c1/c2/c4 discipline)

- Build: sentinel-safety — no inserted key may transform to slot-encoding 0
  or any sentinel; verified at build, abort exit(3).
- Build oracle: FULL backing-store verification — every one of the 2^22
  universe keys looked up through the independent OA probe path must return
  KVAL(k); any mismatch aborts before timing.
- Oracle sink: S* = Σ_i KVAL(probe[i]) computed at build from the probe
  stream alone; every arm, every rep, must produce exactly S* and exactly
  NPROBE logical hits (all-present workload); per-arm cache_hits +
  cache_misses == NPROBE. Any violation ⇒ exit(2), rep invalid, fail closed.
- Pre-timing verification pass: all arms × all regimes run once untimed
  against the oracle before the first timed rep.
- Adversarial/sketch-defeating streams are OUT OF SCOPE (OA-5 states ≥1.0× by
  construction there); this test is the benign Zipf+noise stream the claim
  itself specifies.

## Protocol (fixed before measurement)

`taskpolicy -c utility` per process (D8/EV-1 clamp) + QOS class set in-process;
one thread; Apple clang -O2 -arch arm64. Per timed rep: 256 MB scrub, then one
UNTIMED settle pass of the same arm (restores steady-state cache occupancy and
sketch state), then the timed pass — reps measure steady-state hit-rate-
mediated throughput with scrubbed microarch state, i.i.d.-ish across reps.
Arm order rotated per rep (stride coprime with 3). Loadavg recorded per rep;
quiet-machine threshold <12 (c2 convention) — CPU time is primary regardless.
No Sattolo claim is made: probe order is Fisher-Yates placement, no
permutation cycle is walked (c4/e_imv2 convention note). No git commands.
Raw data → phase7/raw/e_tinylfu_s1.csv, e_tinylfu_s2.csv; analysis paired
per-rep log-ratio geomeans + log-t CIs. Report → phase7/reports/P7-X-TINYLFU.md
(the ONLY report file this runner writes).
