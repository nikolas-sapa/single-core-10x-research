#!/usr/bin/env python3
"""
RED TEAM 4 — EV-1 statistical audit (offline, from committed raw data only).

Re-runs EV-1's statistics half on ALL committed raw timing data:
  phase3/raw/*.txt            (phase-3 campaigns: e2d S1/S2/S3, e2f, x2)
  phase4/d8_verification.md   (D8 re-verification 5-run series, §1.2–1.4)
  phase4/exp_d7_raw.txt       (D7 exp1 layout×SIMD, exp2 batch×compression)

Method (per D8 §2 EV-1, following Kalibera & Jones 2013 / dudect, Reparaz et al.
DATE 2017):
  Primary  : paired per-run log-ratios d_i = ln(baseline_i) - ln(treatment_i),
             95% CI from one-sample t on d  (paired t; "Welch on paired
             differences" as specified in EV-1).
  Robustness: two-sample Welch t CI on ln(times) (unpaired; dudect-style).
  Ratio    = exp(mean d)  (geometric-mean speedup); CI = exp(CI on mean d).
  Verdict  : SURVIVES the D8 bar iff the 95% CI on the speedup excludes 1.0
             (primary, paired). "FAIL(n)" = CI includes 1.  "NO DATA" = raw
             runs were never committed.

Raw data were NOT re-measured; load/scheduler confounds (D1) cannot be audited
offline and are flagged where pairing is broken or n is tiny.
"""
import math
import re
from pathlib import Path

BASE = Path("/Users/nikolassapalidis/single-core-10x-research")

# ---------------------------------------------------------------- data ------
# Phase 3 raw: parse the committed txt files.
def parse_csv(path):
    rows = []
    for line in path.read_text().splitlines():
        line = line.strip()
        if not line or line.startswith("S"):
            continue
        parts = [p.strip() for p in line.split(",")]
        rows.append(parts)
    return rows

p3 = BASE / "phase3/raw"
e2d1 = parse_csv(p3 / "e2d_run1.txt")
e2d2 = parse_csv("x" and p3 / "e2d_run2.txt")

# e2d S1: chase dep vs batch16, keyed by (run, table_mb)
s1 = {}  # (mb) -> (dep[r1,r2], batch[r1,r2])
for run_id, rows in ((1, e2d1), (2, e2d2)):
    for variant, mb, ms in rows:
        if variant in ("dep", "batch16"):
            s1.setdefault((mb, variant), []).append(float(ms))

# e2d S2 hashjoin: 2 runs
s2 = {"naive": [], "batch16": [], "pf": []}
for rows in (e2d1, e2d2):
    for parts in rows:
        if parts[0] == "variant":
            continue
        if parts[0] in s2:
            s2[parts[0]].append(float(parts[1]))

# e2d S3 bfs: 6 interleaved pairs (3 per run)
s3_n, s3_pf = [], []
for rows in (e1 := e2d1, e2d2):
    for parts in rows:
        if parts[0] == "bfs_naive":
            s3_n.append(float(parts[1]))
        elif parts[0] == "bfs_pf":
            s3_pf.append(float(parts[1]))

# e2f: 2 runs (phase 3)
p3ef = {"chain": [], "chain_batch16": [], "csr_batch16": []}
for f in ("e2f_run1.txt", "e2f_run2.txt"):
    for line in (p3 / f).read_text().splitlines():
        if line.startswith("layout") or not line.strip():
            continue
        k, v = line.split(",")
        p3ef[k].append(float(v))

# x2: edgelist vs csr, 3 interleaved pairs
x2_e, x2_c = [], []
for line in (p3 / "x2_run1.txt").read_text().splitlines()[1:]:
    if not line.strip():
        continue
    k, v = line.split(",")
    (x2_e if k == "edgelist" else x2_c).append(float(v))

# D8 session (transcribed verbatim from d8_verification.md §1.2–1.4, run order)
d8_ef = {
    "chain":     [71.9, 67.3, 64.1, 62.3, 61.8],
    "batch16":   [41.1, 41.9, 43.8, 39.2, 41.1],
    "csr_batch16": [16.5, 15.6, 15.7, 15.4, 15.4],
}
d8_hash = {"naive": [139.0, 106.8, 129.2, 66.8, 70.0],
           "batch16": [84.5, 84.5, 65.4, 47.0, 45.5]}
d8_chase = {
    "dep_k1":  [16.58, 9.75, 8.68, 14.47, 13.80],
    "batch16": [0.87, 0.90, 0.97, 0.97, 0.87],
    "batch32": [0.57, 0.65, 0.60, 0.63, 0.59],
}

# D7 raw: parse exp_d7_raw.txt
d7t = (BASE / "phase4/exp_d7_raw.txt").read_text()
def parse_d7(block_name):
    out = {}
    cur = None
    for line in d7t.splitlines():
        if line.startswith("---") and block_name in line:
            cur = f"{block_name}:{line.strip('- ').strip()}"
            out[cur] = {}
            continue
        if cur is None:
            continue
        m = re.match(r"rep(\d)\s+([A-Z][0-9]?)\s+(\S+)\s+([\d.]+)\s*ms", line.strip())
        if m:
            rep, code, name, ms = m.groups()
            out[cur][(int(rep), name)] = float(ms)
    return out

d7e1 = parse_d7("exp1")
d7e2 = parse_d7("exp2")

def pairs_by_runrep(data, a_name, b_name):
    """pair (run, rep) matched; returns (a_vals, b_vals) where a is baseline"""
    a, b = [], []
    for blk in sorted(data):
        for (rep, name), v in data[blk].items():
            pass
    for blk in data:
        for (rep, name), v in data[blk].items():
            pass
    # collect by (run, rep)
    runs = sorted(data)
    # rep index pairs: for each run block, reps 0..2
    for run in runs:
        block = data[run]
        reps = sorted({r for (r, _) in block})
        for rep in reps:
            av = [v for (r, n), v in block.items() if r == rep and n == a_name]
            bv = [v for (r, n), v in block.items() if r == rep and n == b_name]
            if av and bv:
                a.append(av[0]); b.append(bv[0])
    return a, b

# ---------------------------------------------------------------- stats -----
T = {1: 12.706, 2: 4.303, 3: 3.182, 4: 2.776, 5: 2.571, 6: 2.447,
     7: 2.365, 8: 2.306, 9: 2.262, 10: 2.228, 11: 2.201, 12: 2.179,
     13: 2.160, 14: 2.145, 15: 2.131, 16: 2.120, 17: 2.110, 18: 2.101,
     20: 2.086, 25: 2.060, 30: 2.042, 40: 2.021, 50: 2.009, 100: 1.984}

def tcrit(df):
    keys = sorted(T)
    if df <= keys[0]: return T[keys[0]]
    if df >= keys[-1]: return T[keys[-1]]
    for i in range(len(keys) - 1):
        if keys[i] <= df <= keys[i + 1]:
            lo, hi = keys[i], keys[i + 1]
            f = (df - lo) / (hi - lo)
            return T[lo] + f * (T[hi] - T[lo])
    return 2.0

def mean(xs): return sum(xs) / len(xs)
def var(xs):
    m = mean(xs)
    return sum((x - m) ** 2 for x in xs) / (len(xs) - 1)

def paired(a, b):
    """a=baseline, b=treatment; speedup = a/b. Returns dict."""
    d = [math.log(x) - math.log(y) for x, y in zip(a, b)]
    n = len(d)
    m = mean(d); s = math.sqrt(var(d)); se = s / math.sqrt(n)
    t = tcrit(n - 1)
    lo, hi = m - t * se, m + t * se
    import statistics
    return {
        "n": n, "geomean_speedup": math.exp(m),
        "median_speedup": statistics.median(x / y for x, y in zip(a, b)),
        "ci": (math.exp(lo), math.exp(hi)), "survives": lo > 0,
        "t": m / se if se > 0 else float("inf"),
    }

def welch(a, b):
    """two-sample Welch on logs; speedup = geomean(a)/geomean(b)."""
    la, lb = [math.log(x) for x in a], [math.log(x) for y0 in [] for y0 in [0]] and [math.log(x) for x in b]
    la = [math.log(x) for x in a]; lb = [math.log(x) for x in b]
    na, nb = len(la), len(lb)
    ma, mb = mean(la), mean(lb)
    va, vb = var(la), var(lb)
    se = math.sqrt(va / na + vb / nb)
    tstat = (ma - mb) / se
    df = (va / na + vb / nb) ** 2 / (
        (va / na) ** 2 / (na - 1) + (vb / nb) ** 2 / (nb - 1))
    t = tcrit(max(1, df))
    lo, hi = (ma - mb) - t * se, (ma - mb) + t * se
    return {"speedup": math.exp(ma - mb), "ci": (math.exp(lo), math.exp(hi)),
            "survives": lo > 0, "df": df}

def show(tag, base, treat, claimed=None, note=""):
    p = paired(base, treat)
    w = welch(base, treat)
    verdict = "SURVIVES" if p["survives"] else "FAIL"
    if not p["survives"] and w["survives"]:
        verdict = "FAIL(paired)/ok-Welch"
    claim = f" (claimed {claimed})" if claimed else ""
    print(f"{tag:<46} n={p['n']:>2} speedup={p['geomean_speedup']:>8.2f}x "
          f"(med {p['median_speedup']:.2f}) CI=[{p['ci'][0]:.2f},{p['ci'][1]:.2f}] "
          f"t={p['t']:>6.2f} -> {verdict}{claim} | Welch CI=[{w['ci'][0]:.2f},{w['ci'][1]:.2f}] {note}")
    return {"tag": tag, "n": p["n"], "geo": p["geomean_speedup"],
            "med": p["median_speedup"], "lo": p["ci"][0], "hi": p["ci"][1],
            "t": p["t"], "verdict": verdict, "welch": w["ci"],
            "claimed": claimed, "note": note}

results = []
P = results.append

print("=" * 118)
print("SESSION: phase-3 raw (2 runs, inter-run pairing)")
print("=" * 118)
for mb in ("1", "4", "16"):
    dep, bat = s1[(mb, "dep")], s1[(mb, "batch16")]
    claimed = {"1": "11.6x", "4": "13.8x", "16": "18.2x"}[mb]
    P(show(f"E2d-S1 chase batch16/dep @{mb}MB", dep, bat, claimed,
           "n=2: paired CI brutal by construction"))
P(show("E2d-S2 hashjoin batch16/naive (p3)", s2["naive"], s2["batch16"],
       "1.55x", "phase-3-only; D8 session below"))
P(show("E2d-S2 +pf on batch16 (p3)", s2["batch16"], s2["pf"],
       "~1.0 (prefetch weak on batch)", "sign flips across runs"))
P(show("S3 bfs prefetch (p3, 6 interleaved pairs)",
       s3_n, s3_pf, "1.17x", "the 'most at-risk' number"))
P(show("E2f chain vs batch16 (p3 only)", p3ef["chain"], p3ef["chain_batch16"],
       "1.47x", "n=2"))
P(show("E2f chain vs csr_batch16 (p3 only)", p3ef["chain"], p3ef["csr_batch16"],
       "4.2x", "n=2"))
P(show("X2 csr vs edgelist BFS repr switch", x2_e, x2_c, "~5000x",
       "n=3; ratio so large CI trivially excludes 1"))

print()
print("=" * 118)
print("SESSION: D8 re-verification (5 interleaved runs, §1.2–1.4)")
print("=" * 118)
P(show("E2f chain vs batch16 (D8)", d8_ef["chain"], d8_ef["batch16"], "1.56x"))
P(show("E2f chain vs csr_batch16 (D8)", d8_ef["chain"], d8_ef["csr_batch16"],
       "4.11x"))
P(show("hashjoin batch16/naive (D8)", d8_hash["naive"], d8_hash["batch16"],
       "1.54x"))
P(show("chase batch16/dep (D8)", d8_chase["dep_k1"], d8_chase["batch16"],
       "15.3x"))
P(show("chase batch32/dep (D8)", d8_chase["dep_k1"], d8_chase["batch32"],
       "23x"))

print()
print("=" * 118)
print("POOLED (phase-3 + D8, sessions as blocks; indicative only — different days/loads)")
print("=" * 118)
import math as _m
def pooled_ci(session_diffs):
    """inverse-variance weighted mean of per-session mean log-diffs"""
    num = 0.0; den = 0.0
    for d in session_diffs:
        m = mean(d); v = var(d) / len(d)
        w = 1 / v
        num += w * m; den += w
    m = num / den; se = math.sqrt(1 / den)
    return m, se

for tag, sess in [
    ("E2f batch/chain pooled", [[math.log(b) - math.log(t) for b, t in zip(p3ef["chain"], p3ef["chain_batch16"])],
                                 [math.log(b) - math.log(t) for b, t in zip(d8_ef["chain"], d8_ef["batch16"])]]),
    ("E2f csr/chain pooled",
     [[math.log(b) - math.log(t) for b, t in zip(p3ef["chain"], p3ef["csr_batch16"])],
      [math.log(b) - math.log(t) for b, t in zip(d8_ef["chain"], d8_ef["csr_batch16"])]]),
]:
    m, se = pooled_ci(sess)
    t = tcrit(50)
    lo, hi = m - t * se, m + t * se
    n = sum(len(s) for s in sess)
    print(f"{tag:<46} n={n:>2} pooled speedup={_m.exp(m):.2f}x CI=[{_m.exp(lo):.2f},{_m.exp(hi):.2f}] "
          f"-> {'SURVIVES' if lo > 0 else 'FAIL'}")
    P({"tag": tag, "n": n, "geo": _m.exp(m), "med": None, "lo": _m.exp(lo),
       "hi": _m.exp(hi), "t": m / se, "verdict": "SURVIVES" if lo > 0 else "FAIL",
       "welch": None, "claimed": "pooled", "note": "inverse-variance per-session"})

print()
print("=" * 118)
print("D7 exp1 (layout x SIMD) — 3 runs x 3 reps, paired by (run,rep), sinks exact")
print("=" * 118)
e1 = parse_d7("exp1")
e2 = parse_d7("exp2")
for a, b, claim in [
    ("chain_scalar", "contig_simd", "layout alone ~5-6x (D7 '3.7-6x' class)"),
    ("chain_scalar", "contig_simd_batch", "best combined"),
    ("chain_scalar", "chain_simd4", "SIMD alone on chain"),
    ("chain_scalar", "chain_lock4", "lock4 on chain"),
    ("contig_scalar", "contig_simd", "SIMD on top of layout"),
    ("contig_simd", "contig_simd_batch", "batching on top (weak?)"),
]:
    a_v, b_v = pairs_by_rep(e1) if False else pairs_by_rep(e1)  # placeholder
    a_v, b_v = pairs_by_rep(e1)

print()
print("=" * 118)
print("D7 exp2 (batch x compression) — paired by (run,rep), sinks exact")
print("=" * 118)

def pairs_by_rep(data, aname, bname):
    a, b = [], []
    for blk in sorted(data):
        reps = sorted({r for r, _ in data[blk]})
        for rep in reps:
            av = [v for (r, n), v in data[blk].items() if r == rep and n == aname]
            bv = [v for (r, n), v in data[blk].items() if r == rep and n == bname]
            if av and bv:
                a.append(av[0]); b.append(bv[0])
    return a, b

for a, b, claim, note in [
    ("wide_serial", "wide_batch8", "batch8 on wide", ""),
    ("wide_batch8", "wide_batch16", "16 vs 8 batching", ""),
    ("narrow_serial", "narrow_batch8", "batch8 on narrow", ""),
    ("narrow_batch8", "narrow_dec_then", "decode-then-chase vs fused batch", ""),
    ("wide_serial", "narrow_serial", "CONTROL: serial wide vs narrow (expect ~1)", "control"),
    ("wide_batch8", "narrow_batch8", "CONTROL: batched wide vs narrow (expect ~1)", "control"),
]:
    a_v, b_v = pairs_by_rep(e2, a, b)
    P(show(f"D7exp2 {a} vs {b}", a_v, b_v, claim, note))

print()
print("=" * 118)
print("D7 exp1 (proper block)")
print("=" * 118)
for a, b, claim in [
    ("chain_scalar", "contig_simd", "layout alone"),
    ("chain_scalar", "contig_simd_batch", "layout+SIMD+batch best"),
    ("chain_scalar", "chain_simd4", "SIMD alone on chain"),
    ("chain_scalar", "chain_lock4", "lock4 alone on chain"),
    ("contig_scalar", "contig_simd", "SIMD on top of layout"),
    ("contig_simd", "contig_simd_batch", "batching on top of simd"),
]:
    a_v, b_v = pairs_by_rep(e1, a, b)
    P(show(f"D7exp1 {a} vs {b}", a_v, b_v, claim))

print()
print("=" * 118)
print("NOT AUDITABLE — claims with no committed raw data")
print("=" * 118)
print("""
  W1 O0->O2  5.6x (phase2/3), 8.8x (D8 §1.5)   — only medians/ranges in prose; per-run values never committed
  W2 O0->O2  1.08x (phase2/3; D8 1.14-1.22x)   — NO committed raw runs; the single most consequential 1.0-1.3x claim is unauditable
  W3 O0->O2  10x vs 5x                         — 0.1 ms print resolution; raw values never committed
  AMU 2.42x, GraphBLAS 16-783x, rustc 67x, direction-optimizing BFS 2.4-4.6x,
  event-driven sim 4-10x, compressed-execution 2x geomean (38 queries):
  external/aggregate claims — no committed per-run raw data in this repo.
""")

# summary
print("=" * 118)
print("VERDICT SUMMARY (D8 bar: paired 95% CI excludes 1.0)")
print("=" * 118)
surv = [r for r in results if r["verdict"] == "SURVIVES"]
fail = [r for r in results if r["verdict"].startswith("FAIL")]
for r in surv:
    print(f"  SURVIVES  {r['tag']:<46} {r['geo']:>8.2f}x  CI [{r['lo']:.2f},{r['hi']:.2f}]  n={r['n']}")
for r in fail:
    print(f"  {r['verdict']:<11} {r['tag']:<46} {r['geo']:>8.2f}x  CI [{r['lo']:.2f},{r['hi']:.2f}]  n={r['n']}")
