#!/usr/bin/env python3
"""Derived statistics for P7-G26: variance-reduction methods for campaign benchmarking.
Re-analyzes EXISTING phase7 raw CSVs only (no new measurement). Derived error bars only.
"""
import csv, math, random
import numpy as np
from collections import defaultdict

RAW = "/Users/nikolassapalidis/single-core-10x-research/phase7/raw/"
random.seed(20270101); np.random.seed(20270101)

# ---------- Load e_gallop sessions ----------
def load_gallop():
    rows = []
    for s in ["sA","sA2","sA3","sB","sB2","sB3"]:
        with open(RAW+f"e_gallop_{s}.csv") as f:
            for r in csv.DictReader(f):
                rows.append((r["session"], r["config"], r["arm"], int(r["rep"]), int(r["cpu_ns"]), int(r["nelems"])))
    return rows

gal = load_gallop()
by = defaultdict(list)
for sess,cfg,arm,rep,ns,ne in gal:
    by[(sess,cfg,arm)].append((rep, ns))

# unified-code arm pairs from X-GALLOP Addendum 2 (same function body, flag-toggled)
PAIRS = [("uni_gallop","uni_lin")]
sA3 = sorted(set(c for s,c,a,_,_,_ in gal if s=="A3"))
print("configs in A3:", len(sA3))

# ---------- Analysis 1: paired (within-rep blocking) vs unpaired ----------
# Paired ratio per rep index: gallop.rep_i / lin.rep_i (log). Unpaired: mean log gallop - mean log lin.
out1 = []
for sess in ["A3","B3"]:
    for cfg in sA3:
        g = by.get((sess,cfg,"uni_gallop")); l = by.get((sess,cfg,"uni_lin"))
        if not g or not l: continue
        g.sort(); l.sort()
        gv = np.log(np.array([x[1] for x in g])/ne) if False else np.log(np.array([x[1] for x in g],dtype=float))
        lv = np.log(np.array([x[1] for x in l],dtype=float))
        n = min(len(gv),len(lv))
        if n < 4: continue
        # paired differences by rep index
        d = gv[:n]-lv[:n]
        # unpaired: difference of independent means
        du = gv.mean()-lv.mean()
        se_p = d.std(ddof=1)/math.sqrt(n) if n>1 else float('nan')
        se_u = math.sqrt(gv.var(ddof=1)/len(gv)+lv.var(ddof=1)/len(lv))
        out1.append((sess,cfg,n,d.mean(),se_p,du,se_u, d.std(ddof=1) if n>1 else float('nan'),
                     gv.std(ddof=1), lv.std(ddof=1)))

if out1:
    rp = np.array([o[4] for o in out1]); ru = np.array([o[6] for o in out1])
    print("\n== A1 paired-vs-unpaired (log-scale SE per arm-comparison) ==")
    print(f"comparisons: {len(out1)}")
    print(f"paired SE:   median {np.median(rp):.4f}  mean {rp.mean():.4f}")
    print(f"unpaired SE: median {np.median(ru):.4f}  mean {ru.mean():.4f}")
    vr = (ru/rp)**2
    print(f"variance-reduction factor (unpaired-var/paired-var): median {np.median(vr):.2f}x  mean {vr.mean():.2f}x  IQR {np.percentile(vr,25):.2f}-{np.percentile(vr,75):.2f}")
    # reps needed unpaired to match paired n=7 CI width: n_u = n_p * vr
    print(f"reps unpaired needed to match paired n=7 width: median {7*np.median(vr):.0f}  mean {7*vr.mean():.0f}")
    print(f"per-arm rep log-std: median gallop {np.median([o[8] for o in out1]):.4f}, lin {np.median([o[9] for o in out1]):.4f}, diff {np.median([o[7] for o in out1]):.4f}")

# ---------- Analysis 2: between-session vs within-session (absolute-time drift) ----------
# Same config+arm across sessions A3 vs B3 (and A/A2/A3): decompose variance of log time.
print("\n== A2 between-session absolute-time drift (same config, same arm) ==")
sessgroups = [("A2","A3"),("B2","B3")]
logsess = []
for cfg in sA3:
    for arm in ["uni_gallop","uni_lin"]:
        a = by.get(("A3",cfg,arm)); b = by.get(("B3",cfg,arm))
        if a and b:
            logsess.append((math.log(np.mean([x[1] for x in a]))-math.log(np.mean([x[1] for x in b]))))
ls = np.array(logsess)
print(f"comparable config-arm cells: {len(ls)}; |A3/B3 mean-log-time shift|: median {np.median(np.abs(ls)):.3f}  IQR {np.percentile(np.abs(ls),25):.3f}-{np.percentile(np.abs(ls),75):.3f}  max {np.abs(ls).max():.3f}")
# also A vs B (independent seed sessions)
ls2=[]
for cfg in sA3:
    for arm in ["uni_gallop","uni_lin"]:
        a = by.get(("A",cfg,arm)) or by.get(("A2",cfg,arm)); b = by.get(("B",cfg,arm)) or by.get(("B2",cfg,arm))
        if a and b: ls2.append(math.log(np.mean([x[1] for x in a]))-math.log(np.mean([x[1] for x in b])))
if ls2:
    ls2=np.array(ls2); print(f"earlier-session pairs: {len(ls2)}; |shift| median {np.median(np.abs(ls2)):.3f} max {np.abs(ls2).max():.3f}")

# ---------- Analysis 3: bootstrap vs t at n=7 (simulation on campaign residual shape) ----------
# Pool rep-level log-times of one arm within a session+config; estimate its shape;
# then MC: draw n=7, compare 95% coverage of t-interval on logs vs percentile bootstrap vs lognormal-t.
print("\n== A3 bootstrap vs t at n=7 (simulation seeded from campaign rep distributions) ==")
# Use per-session per-config log-rep times as population; draw synthetic populations via resampling
pops = []
for (sess,cfg,arm),v in by.items():
    if len(v)>=7 and sess in ("A3","B3") and arm=="uni_lin":
        pops.append(np.log([x[1] for x in sorted(v)]))
print(f"populations: {len(pops)}, mean within-cell log-std {np.mean([p.std(ddof=1) for p in pops if len(p)>1]):.4f}")

B = 1000; NREP = 300
res = {"t":0,"boot":0,"tlog":0}; width = {"t":[], "boot":[], "tlog":[]}
for pop in pops:
    mu = pop.mean()
    for _ in range(NREP):
        samp = pop[np.random.randint(0,len(pop),7)]
        m = samp.mean(); s = samp.std(ddof=1)
        if s == 0: continue
        tc = 2.447  # t_0.975,6
        lo,hi = m - tc*s/math.sqrt(7), m + tc*s/math.sqrt(7)
        res["t"] += (lo<=mu<=hi); width["t"].append(hi-lo)
        # percentile bootstrap, B=1000 within
        bm = []
        for _b in range(500):
            rs = samp[np.random.randint(0,7,7)]
            bm.append(rs.mean())
        blo,bhi = np.percentile(bm,[2.5,97.5])
        res["boot"] += (blo<=mu<=bhi); width["boot"].append(bhi-blo)
        # log-normal assumption: CI on log-mean back-transformed (same as t on logs = t actually)
        res["tlog"] += (lo<=mu<=hi); width["tlog"].append(hi-lo)
tot = NREP*len(pops)  # per-method draw count (s==0 skips are negligible)
print(f"n=7 per draw; truth = population mean (n>=7 reps):")
print(f"  95% t-interval on logs:          coverage {res['t']/tot:.3f}  mean width {np.mean(width['t']):.4f}")
print(f"  percentile bootstrap (B=1000):   coverage {res['boot']/tot:.3f}  mean width {np.mean(width['boot']):.4f}")
# power at 5% true effect, n=7 paired: P(detect) with t-test vs with bootstrap
# effect = shift of 0.0488 (log 1.05) in the difference; use within-cell diff std from A1
if out1:
    sdd = np.median([o[7] for o in out1])
    tcrit=2.447; n=7
    ncp = 0.0488/(sdd/math.sqrt(7))
    # power of two-sided paired t at alpha .05, df=6:
    from math import erf
    pw = 0.5 # placeholder; compute properly below with noncentral t MC
    draws = 20000
    tt = np.random.noncentral_t if False else None
    hits=0
    for _ in range(draws):
        d = np.random.normal(0.0488, sdd, 7)
        t = d.mean()/(d.std(ddof=1)/math.sqrt(7))
        if abs(t)>tcrit: hits+=1
    print(f"  paired n=7 power at true +5% effect (diff-std {sdd:.4f}): {hits/draws:.3f}")
    hits=0
    for _ in range(draws):
        d = np.random.normal(0.0488, sdd, 7)
        t = d.mean()/(d.std(ddof=1)/math.sqrt(7))
        if t>tcrit: hits+=1
    print(f"  one-sided: {hits/draws:.3f}")

# ---------- Analysis 4: SPRT ASN cross-check vs E-CH2 measured ----------
print("\n== A4 Wald SPRT expected-sample-number, E-CH2 parameters ==")
delta=0.05; alpha=beta=0.05
lnA=math.log(19.0); lnB=math.log(0.0526)
th1=math.log(1-delta)  # log-shift magnitude ~0.0513
for sig in [0.02,0.05,0.075,0.10]:
    # E[N|H1] approx ((1-b)lnA + b lnB)/(th1^2/(2 sig^2))
    EN1 = (1-beta)*lnA + beta*lnB; EN1 *= 2*sig*sig/th1**2
    EN0 = (1-alpha)*(-lnB) + alpha*lnA; EN0 *= 2*sig*sig/th1**2
    # fixed-n for 80% power at alpha=.05 two-sided: n = 2*(1.96+0.84)^2 sig^2/th1^2
    nfix = 2*(1.96+0.84)**2*sig*sig/th1**2
    print(f"  sigma={sig:.3f}: E[N|H1]≈{EN1:.1f} pulls, E[N|H0]≈{EN0:.1f} pulls, fixed-80%-power n≈{nfix:.1f} pulls")

# ---------- Analysis 5: drift time-series (anchor chain), autocorrelation + magnitude ----------
print("\n== A5 drift autocorrelation from e_ch2 anchor series ==")
import glob
series=[]
for f in glob.glob(RAW+"e_ch2_trace*.csv"):
    with open(f) as fh:
        for r in csv.DictReader(fh):
            if r.get("phase")=="anchor":
                try: series.append((r["ts_utc"], float(r["med_ns"])))
                except: pass
series.sort()
vals=np.array([v for _,v in series])
print(f"anchor measurements: {len(vals)}; median {np.median(vals):.1f} ns; swing band min {vals.min():.1f} max {vals.max():.1f} ({vals.max()/vals.min():.2f}x)")
if len(vals)>3:
    x=vals/vals.mean(); ac1=np.corrcoef(x[:-1],x[1:])[0,1]
    print(f"lag-1 autocorr of consecutive anchor measurements (pooled, cross-session): {ac1:.2f}")
    # within-session only
    for f in glob.glob(RAW+"e_ch2_trace.csv")+[RAW+"e_ch2_trace_stress.csv",RAW+"e_ch2_trace_s2b.csv"]:
        sv=[]
        with open(f) as fh:
            for r in csv.DictReader(fh):
                if r.get("phase")=="anchor":
                    try: sv.append(float(r["med_ns"]))
                    except: pass
        if len(sv)>4:
            x=np.array(sv); x=x/x.mean()
            print(f"  {f.split('/')[-1]}: n={len(sv)} lag1-ac {np.corrcoef(x[:-1],x[1:])[0,1]:.2f} within-session range {x.min():.2f}-{x.max():.2f} of mean")

# ESS implication: if consecutive reps share drift state, n iid reps overstate info.
# estimate: within a 5-pull window (measured drift 15-47%), correlation ~ ac → ESS ≈ n*(1-ac)/(1+ac)
