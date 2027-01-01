#!/usr/bin/env python3
# P7-X-ORDER analyzer — paired per-rep geomean ratios, 95% log-t CI,
# preregistered marginal lattice + kill rule (phase7/raw/p7ord_prereg.md).
# CPU time PRIMARY. Booking gate: load1 <= 4.0 on every timed rep, wall/cpu <= 1.1.
import csv, math, sys, os

RAW = os.path.join(os.path.dirname(__file__), "../../phase7/raw")
T6, T13 = 2.447, 2.160  # t_{0.975, df=6}, t_{0.975, df=13}

ARMS = ["A_oa_scalar", "L_csr_scalar", "S_oa_vec4", "B_oa_batch16",
        "LS_csr_simd", "LB_csr_batch16", "P_portfolio_csr_simd_batch16",
        "PH_ph_direct", "PB_ph_batch32pf", "PN_ph_batch16nopf"]

def load(path):
    d = {}  # (arm, cache) -> {rep: cpu}, plus gates
    with open(path) as f:
        for row in csv.reader(f):
            if not row or row[0].startswith("#") or row[0] == "arm": continue
            arm, cache, rep, cpu, wall, l1 = row[0], row[1], int(row[2]), float(row[3]), float(row[4]), float(row[5])
            d.setdefault((arm, cache), {})[rep] = (cpu, wall, l1)
    return d

def gate(d, tag):
    bad = []
    for (arm, cache), reps in d.items():
        for r, (cpu, wall, l1) in reps.items():
            if l1 > 4.0: bad.append(f"{tag} {arm}/{cache}/r{r} load1={l1}")
            if wall > 1.1 * cpu: bad.append(f"{tag} {arm}/{cache}/r{r} wall/cpu={wall/cpu:.2f}")
    return bad

def gci(ratios):
    n = len(ratios); lg = [math.log(x) for x in ratios]
    m = sum(lg) / n
    if n < 2: return math.exp(m), 0.0, float("inf"), n
    v = sum((x - m) ** 2 for x in lg) / (n - 1)
    t = T6 if n <= 7 else T13
    se = t * math.sqrt(v / n)
    return math.exp(m), math.exp(m - se), math.exp(m + se), n

def paired(a, b, d):
    # ratio a/b per rep (both measured in same rep, same cache state)
    reps = sorted(set(d[(a, "warm")]) & set(d[(b, "warm")]))
    return {c: [d[(a, c)][r][0] / d[(b, c)][r][0] for r in reps] for c in ("warm", "cold")}

def fmt(name, ratios_by_cache, by_session):
    out = [f"  {name}"]
    for cache in ("warm", "cold"):
        g, lo, hi, n = gci(ratios_by_cache[cache])
        out.append(f"    {cache}: {g:.3f} [{lo:.3f},{hi:.3f}] n={n}")
    return "\n".join(out)

def main():
    files = {
        ("32mb", 1): "p7ord_runs_32mb_s1.csv", ("32mb", 2): "p7ord_runs_32mb_s2.csv",
        ("dram", 1): "p7ord_runs_dram_s1.csv", ("dram", 2): "p7ord_runs_dram_s2.csv",
    }
    data = {}
    viol = []
    for (reg, s), fn in files.items():
        p = os.path.join(RAW, fn)
        if not os.path.exists(p):
            print(f"MISSING {p}"); continue
        d = load(p)
        viol += gate(d, f"{fn}")
        data[(reg, s)] = d
    if viol:
        print("BOOKING GATE VIOLATIONS:")
        for v in viol: print(" ", v)
    else:
        print("BOOKING GATE: all sessions quiet (load1<=4.0, wall/cpu<=1.1)")

    print("\n=== ORDER FINALS (per-regime, pooled over 2 sessions) ===")
    # C-R1 final = PH. Alternative finals: O5/O6 = per-rep best of PB,PN.
    for reg in ("32mb", "dram"):
        ds = [data[(reg, s)] for s in (1, 2) if (reg, s) in data]
        print(f"[{reg}] C-R1 final (O1-O4) = PH (identical code across O1-O4; ratio 1.000 by construction)")
        # alt final vs PH, pooled
        for cache in ("warm", "cold"):
            r = []
            for d in ds:
                for rep in sorted(d[("PH_ph_direct", cache)]):
                    alt = min(d[("PB_ph_batch32pf", cache)][rep][0], d[("PN_ph_batch16nopf", cache)][rep][0])
                    r.append(alt / d[("PH_ph_direct", cache)][rep][0])
            g, lo, hi, n = gci(r)
            # Kill condition (prereg): alt final BEATS C-R1 final by >15% <=> g < 1/1.15 = 0.8696
            #   (alt faster) with CI excluding 1.0 from above. Validate: alt loses by <=5% <=> g >= 0.9524.
            if g < 0.8696 and hi < 1.0:
                verdict = "ALT BEATS C-R1 >15% (KILL)"
            elif g >= 0.9524:
                verdict = "alt <=5% worse -> VALIDATED"
            else:
                verdict = "GREY (5-15%)"
            print(f"  O5/O6 final (best-faith batch-after-D) / PH, {cache}: {g:.3f} [{lo:.3f},{hi:.3f}] n={n} -> {verdict}")
        # PB and PN separately vs PH
        for arm in ("PB_ph_batch32pf", "PN_ph_batch16nopf"):
            for cache in ("warm", "cold"):
                r = []
                for d in ds: r += paired(arm, "PH_ph_direct", d)[cache]
                g, lo, hi, n = gci(r)
                print(f"    {arm}/PH {cache}: {g:.3f} [{lo:.3f},{hi:.3f}] n={n}")

    print("\n=== HE13 MARGINAL LATTICE (pooled 2 sessions) ===")
    latt = [
        ("L on {}", "L_csr_scalar", "A_oa_scalar"),
        ("L on {S}", "LS_csr_simd", "S_oa_vec4"),
        ("L on {B}", "LB_csr_batch16", "B_oa_batch16"),
        ("S on {}", "S_oa_vec4", "A_oa_scalar"),
        ("S on {L}", "LS_csr_simd", "L_csr_scalar"),
        ("S on {LB}", "P_portfolio_csr_simd_batch16", "LB_csr_batch16"),
        ("B on {}", "B_oa_batch16", "A_oa_scalar"),
        ("B on {L}", "LB_csr_batch16", "L_csr_scalar"),
        ("B on {LS}", "P_portfolio_csr_simd_batch16", "LS_csr_simd"),
        ("B on {D}", "B_after_D", "PH_ph_direct"),  # special: per-rep best(PB,PN)
        ("D on {}", "PH_ph_direct", "A_oa_scalar"),
        ("D on {LSB}", "PH_ph_direct", "P_portfolio_csr_simd_batch16"),
    ]
    for reg in ("32mb", "dram"):
        ds = [data[(reg, s)] for s in (1, 2) if (reg, s) in data]
        print(f"[{reg}]")
        for name, num, den in latt:
            for cache in ("warm", "cold"):
                r = []
                for d in ds:
                    if num == "B_after_D":
                        for rep in sorted(d[(den, cache)]):
                            r.append(min(d[("PB_ph_batch32pf", cache)][rep][0],
                                         d[("PN_ph_batch16nopf", cache)][rep][0]) / d[(den, cache)][rep][0])
                    else:
                        r += paired(num, den, d)[cache]
                g, lo, hi, n = gci(r)
                print(f"  {name} ({num}/{den}) {cache}: {g:.3f} [{lo:.3f},{hi:.3f}] n={n}")

    print("\n=== ABSOLUTE MEDIANS (cpu_ms, per session) ===")
    for (reg, s), d in sorted(data.items()):
        for arm in ARMS:
            for cache in ("warm", "cold"):
                v = sorted(x[0] for x in d[(arm, cache)].values())
                print(f"[{reg} s{s}] {arm} {cache} median {v[len(v)//2]:.3f} ms")

if __name__ == "__main__":
    main()
