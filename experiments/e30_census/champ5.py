#!/usr/bin/env python3
"""
champ5.py — Champ-5 prototype driver ("e-champ", phase-6 ranked item 6).

Smallest automated combination-space search: a UCB1 bandit over the 36-cell
lattice  CELL = (k, d)  with  k in {1,2,4,8,16,32} (batch width, issue-then-use)
and d in {0,4,8,16,32,64} (nominal prefetch distance; d=0 = off), on the
Sattolo DRAM chase harness experiments/benchmarks/e_champ.c (N = 2^24).

Rules implemented (mission spec + d11-auto4 pitfall triad):
  * measured single-thread runtime is the SOLE judge (no model ever decides);
  * UCB1 (Auer et al. 2002) on rewards normalized to [0,1] by the running
    observed cost range (minimization via 1 - normalized cost);
  * budget: ~200 measurements total (guards included);
  * 5 timed warm reps per measured pull (2 untimed warm reps inside the
    harness first — pitfall P2, cache-wash discipline);
  * taskpolicy -c utility pinning on every measurement (P1);
  * sink gate, fail-closed (P3): every rep must reproduce the oracle sink
    from verify mode; any mismatch aborts the whole session, no timing used;
  * QoS-drift guard: every 20 pulls the incumbent is re-measured and compared
    to its stored mean; drift > 10% aborts the session (spec'd);
  * load1 (os.getloadavg) recorded per row as a DIAGNOSTIC only — never a judge.

Modes:
  verify    harness verification once (single-cycle + oracle sinks)
  bandit    cold-start UCB1 search (budget arg, default 200)
  exhaustive  all 36 cells, one 5-rep pull each = 180 measurements, same
            session/protocol — ground truth for the bandit comparison
  all       verify + bandit + exhaustive (default)

Raw trace appended to phase5/raw/e_champ_trace.csv (one row per measurement);
summary JSON to phase5/raw/e_champ_summary.json; human summary to stdout.

Single-core purity: one harness process at a time, single-threaded harness,
QoS+affinity clamped via taskpolicy. No git. Python stdlib only.
"""

import csv
import json
import math
import os
import random
import statistics
import subprocess
import sys
import time
from datetime import datetime, timezone

HERE    = os.path.dirname(os.path.abspath(__file__))
BENCH   = os.path.normpath(os.path.join(HERE, "..", "benchmarks"))
SRC     = os.path.join(BENCH, "e_champ.c")
BIN     = os.path.join(BENCH, "e_champ")
REPO    = os.path.normpath(os.path.join(HERE, "..", ".."))
RAW     = os.path.join(REPO, "phase5", "raw")
TRACE   = os.path.join(RAW, "e_champ_trace.csv")
SUMMARY = os.path.join(RAW, "e_champ_summary.json")

KS = [1, 2, 4, 8, 16, 32]
DS = [0, 4, 8, 16, 32, 64]
CELLS = [(k, d) for k in KS for d in DS]      # 36 cells, k-major

REPS       = 5                                 # timed warm reps per pull
BUDGET     = 200                               # total measurements (guards included)
GUARD_EVERY = 20                               # re-measure incumbent every N pulls
DRIFT_ABORT = 0.10                             # abort if incumbent drifts > 10%
SEED = 20270101
QOS = ["taskpolicy", "-c", "utility"]
START_TS = None          # campaign-pinned QoS+affinity


def log(msg):
    print(msg, flush=True)


def compile_harness():
    if os.path.exists(BIN) and os.path.getmtime(BIN) >= os.path.getmtime(SRC):
        return
    log("[build] cc -O2 -o e_champ e_champ.c")
    r = subprocess.run(["cc", "-O2", "-o", BIN, SRC], capture_output=True, text=True)
    if r.returncode != 0:
        sys.exit("BUILD FAILED:\n" + r.stderr)


def run_harness(args):
    return subprocess.run(QOS + [BIN] + args, capture_output=True, text=True)


def parse_verify(out):
    """verify-mode output -> (checksum, cycle_ok, {k: expected_sink})."""
    checksum, cycle_ok, sinks = None, False, {}
    for ln in out.splitlines():
        if ln.startswith("#") and "perm_checksum=" in ln:
            checksum = int(ln.split("perm_checksum=")[1].split()[0])
        elif ln.startswith("cycle "):
            cycle_ok = ln.strip().endswith("PASS")
        elif ln.startswith("ref_sink "):
            parts = dict(p.split("=") for p in ln.split()[1:])
            sinks[int(parts["k"])] = int(parts["sink"])
    return checksum, cycle_ok, sinks


class Tracer:
    """Append-only raw trace: one row per measurement (bandit/guard/exhaustive)."""

    FIELDS = ["ts_utc", "phase", "pull", "k", "d", "n_reps", "med_ns", "min_ns",
              "max_ns", "reps_ns", "sink_ok", "incumbent", "load1", "note"]

    def __init__(self, path):
        new = (not os.path.exists(path)) or os.path.getsize(path) == 0
        self.fh = open(path, "a", newline="")
        if new:
            self.fh.write(",".join(self.FIELDS) + "\n")
            self.fh.flush()

    def row(self, phase, pull, k, d, times, sink_ok, incumbent, note="", load1=""):
        rec = {
            "ts_utc": datetime.now(timezone.utc).isoformat(timespec="seconds"),
            "phase": phase, "pull": pull, "k": k, "d": d,
            "n_reps": len(times),
            "med_ns": "%.2f" % statistics.median(times) if times else "",
            "min_ns": "%.2f" % min(times) if times else "",
            "max_ns": "%.2f" % max(times) if times else "",
            "reps_ns": ";".join("%.2f" % t for t in times),
            "sink_ok": int(sink_ok),
            "incumbent": incumbent,
            "load1": ("" if load1 == "" else "%.1f" % load1),
            "note": note,
        }
        self.fh.write(",".join(str(rec[f]) for f in self.FIELDS) + "\n")
        self.fh.flush()


class Champ:
    def __init__(self, tracer, sinks, budget=BUDGET):
        self.tr = tracer
        self.sinks = sinks              # k -> oracle sink
        self.budget = budget
        self.costs = {c: [] for c in CELLS}   # per-cell list of pull medians (ns/hop)
        self.rng = random.Random(SEED)
        self.pull = 0                   # all measurements consumed
        self.bandit_pulls = 0
        self.incumbent = None           # (k, d) of best-mean cell so far
        self.history = []               # incumbent after each bandit-phase pull
        self.guards = []
        self.aborted = None
        self.init_order = CELLS[:]
        self.rng.shuffle(self.init_order)   # rotated init (EV-1 order discipline)

    # ---- the sole oracle ---------------------------------------------------
    def measure(self, cell, phase, note=""):
        k, d = cell
        t0 = time.monotonic()
        p = run_harness(["run", str(k), str(d), str(REPS), str(self.sinks[k])])
        wall = time.monotonic() - t0
        load1 = os.getloadavg()[0]
        reps = []
        for ln in p.stdout.splitlines():
            if ln.startswith("rep,"):
                f = ln.split(",")
                reps.append(float(f[2]))          # ns/hop
        sink_ok = (p.returncode == 0 and len(reps) == REPS)
        if not sink_ok:
            # fail-closed: record, refuse the timing, stop everything
            self.tr.row(phase, self.pull + 1, k, d, reps, 0,
                        self.fmt_inc(), "FAIL:" + (p.stderr.strip()[:80] or "rc=%d" % p.returncode),
                        load1)
            sys.exit("SINK/RUN FAILURE at cell %s rc=%d: %s" % (cell, p.returncode, p.stderr.strip()))
        self.pull += 1
        if phase != "exhaustive":
            self.bandit_pulls += 1
        med = statistics.median(reps)
        self.tr.row(phase, self.pull, k, d, reps, 1,
                    self.fmt_inc() if self.incumbent else "-", note, load1)
        return med, wall

    def fmt_inc(self):
        return ("%dx%d" % self.incumbent) if self.incumbent else "-"

    # ---- bandit machinery ----------------------------------------------------
    def record(self, cell, cost):
        self.costs[cell].append(cost)
        self.incumbent = min(self.cells_with_data(), key=lambda c: statistics.mean(self.costs[c]))

    def cells_with_data(self):
        return [c for c in CELLS if self.costs[c]]

    def mean(self, c):
        return statistics.mean(self.costs[c])

    def ucb_pick(self):
        """UCB1 on rewards normalized to [0,1] by the running observed cost range."""
        data = self.cells_with_data()
        allc = [x for c in data for x in self.costs[c]]
        lo, hi = min(allc), max(allc)
        span = max(hi - lo, 1e-9)
        t = len(allc)
        best, best_ucb = None, -1.0
        for c in data:
            n = len(self.costs[c])
            mean_r = statistics.mean(1.0 - (x - lo) / span for x in self.costs[c])
            ucb = mean_r + math.sqrt(2.0 * math.log(t) / n)
            if ucb > best_ucb:
                best, best_ucb = c, ucb
        return best

    def guard_check(self):
        """QoS/thermal drift guard: re-measure incumbent, compare to stored mean."""
        inc = self.incumbent
        med, _ = self.measure(inc, phase="guard", note="drift-guard")
        stored = self.mean(inc)
        drift = abs(med - stored) / stored
        self.record(inc, med)
        self.guards.append({"pull": self.pull, "cell": list(inc),
                            "stored_ns": stored, "fresh_ns": med, "drift": drift})
        log("  [guard] pull %d: incumbent %s fresh %.2f ns/hop vs stored %.2f -> drift %.1f%% (load %.1f)"
            % (self.pull, inc, med, stored, drift * 100, os.getloadavg()[0]))
        if drift > DRIFT_ABORT:
            self.aborted = ("drift %.1f%% > %d%% on incumbent %s at pull %d"
                            % (drift * 100, DRIFT_ABORT * 100, inc, self.pull))
            return False
        return True

    def run_bandit(self):
        log("[bandit] cold start: %d cells, budget %d measurements, %d warm reps/pull, seed %d"
            % (len(CELLS), self.budget, REPS, SEED))
        for cell in self.init_order:
            if self.pull >= self.budget:
                break
            med, _ = self.measure(cell, phase="bandit", note="init")
            self.record(cell, med)
            self.history.append(tuple(self.incumbent))
        while self.pull < self.budget and not self.aborted:
            if self.bandit_pulls % GUARD_EVERY == 0:
                if not self.guard_check():
                    break
                self.history.append(tuple(self.incumbent))
                if self.pull >= self.budget:
                    break
            cell = self.ucb_pick()
            med, _ = self.measure(cell, "bandit")
            self.record(cell, med)
            self.history.append(tuple(self.incumbent))

    def run_exhaustive(self):
        log("exhaustive: %d cells x %d reps = %d measurements (ground truth, outside bandit budget)"
            % (len(CELLS), REPS, len(CELLS) * REPS))
        res = {}
        for cell in CELLS:
            med, _ = self.measure(cell, phase="exhaustive", note="ground-truth")
            res[cell] = med
        return res


def welch(a, b):
    """(t, p_two_sided, df) pure stdlib, Satterthwaite df, normal approx."""
    if len(a) < 2 or len(b) < 2:
        return None
    ma, mb = statistics.mean(a), statistics.mean(b)
    va = statistics.variance(a) / len(a)
    vb = statistics.variance(b) / len(b)
    se = math.sqrt(va + vb)
    if se == 0:
        return (float("inf"), 0.0, float("inf"))
    t = (ma - mb) / se
    df = (va + vb) ** 2 / (va ** 2 / (len(a) - 1) + vb ** 2 / (len(b) - 1))
    p = math.erfc(abs(t) / math.sqrt(2))
    return (t, p, df)


def analyze(champ, exhaustive):
    rows = list(csv.DictReader(open(TRACE)))
    band_rows = [r for r in rows if r["phase"] in ("bandit", "guard")]
    base_pulls = [statistics.median([float(x) for x in r["reps_ns"].split(";")])
                  for r in band_rows if (int(r["k"]), int(r["d"])) == (1, 0)]
    dep = statistics.mean(base_pulls) if base_pulls else None

    per_cell = []
    for c in CELLS:
        xs = champ.costs[c]
        ex = exhaustive.get(c)
        if not xs and ex is None:
            continue
        per_cell.append({
            "cell": "k%dxd%d" % c,
            "bandit_pulls": len(xs),
            "bandit_mean_ns": statistics.mean(xs) if xs else None,
            "bandit_med_ns": statistics.median(xs) if xs else None,
            "exhaustive_med_ns": ex,
            "speedup_vs_dependent": (dep / ex) if (dep and ex) else None,
        })

    true_opt = min(exhaustive, key=exhaustive.get) if exhaustive else None
    champ_cell = min(champ.costs, key=lambda c: statistics.mean(champ.costs[c])) \
        if any(champ.costs.values()) else None

    first_pull_opt = None
    if true_opt:
        for r in band_rows:
            if (int(r["k"]), int(r["d"])) == true_opt:
                first_pull_opt = int(r["pull"])
                break
    stable_at = None
    if true_opt and champ.history:
        for i in range(len(champ.history)):
            if all(h == true_opt for h in champ.history[i:]):
                stable_at = i + 1  # 1-based pull number
                break

    # region-level verdict: the d>0 cells at fixed k are code-identical, so the
    # meaningful claim is about (k, d>0 vs 0) regions, not nominal d values.
    def region(c):
        return (c[0], "on" if c[1] > 0 else "off")

    ex_by_region = {}
    for cell, v in exhaustive.items():
        ex_by_region.setdefault(region(cell), []).append(v)
    ex_region_best = {rg: min(v) for rg, v in ex_by_region.items()}
    best_region = min(ex_region_best, key=ex_region_best.get) if ex_region_best else None

    res = {
        "champion_cell": champ_cell and "k%dxd%d" % champ_cell,
        "champion_bandit_mean_ns": statistics.mean(champ.costs[champ_cell]) if champ_cell else None,
        "exhaustive_argmin_cell": "k%dxd%d" % true_opt if true_opt else None,
        "exhaustive_argmin_ns": exhaustive.get(true_opt) if true_opt else None,
        "bandit_found_exhaustive_argmin_cell": (champ_cell == true_opt) if true_opt else None,
        "bandit_in_best_region": (champ_cell is not None and best_region is not None
                                  and region(champ_cell) == best_region),
        "best_region_by_exhaustive": ("k=%d, d>0" % best_region[0]) if best_region and best_region[1] == "on"
                                     else (("k=%d, d=0" % best_region[0]) if best_region else None),
        "dependent_k1d0_ns_per_hop": dep,
        "speedup_champion_vs_dependent_exhaustive": (dep / exhaustive[champ_cell]) if (dep and champ_cell and champ_cell in exhaustive) else None,
        "first_pull_measuring_exhaustive_argmin": first_pull_opt,
        "stable_incumbent_at_opt_from_pull": stable_at,
        "bandit_pulls": champ.bandit_pulls,
        "guard_pulls": len(champ.guards),
        "total_measurements_incl_exhaustive": champ.pull,
        "aborted": champ.aborted,
        "guards": champ.guards,
    }
    return res, per_cell


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else "all"
    budget = int(sys.argv[2]) if len(sys.argv) > 2 else BUDGET
    global START_TS
    START_TS = datetime.now(timezone.utc)
    os.makedirs(RAW, exist_ok=True)
    compile_harness()

    log("== Champ-5 e-champ: UCB1 bandit over the (batch k) x (prefetch d) lattice ==")
    v = run_harness(["verify"])
    checksum, cycle_ok, sinks = parse_verify(v.stdout)
    if v.returncode != 0 or not cycle_ok or len(sinks) != len(KS):
        sys.exit("VERIFY GATE FAILED rc=%d cycle_ok=%s\n%s" % (v.returncode, cycle_ok, v.stdout))
    log("verify gate PASS: single-cycle OK, 12/12 oracle sink checks, checksum=%d" % checksum)

    tracer = Tracer(TRACE)
    champ = Champ(tracer, sinks, budget=budget)

    exhaustive = {}
    if mode in ("bandit", "all"):
        champ.run_bandit()
    if mode in ("exhaustive", "all"):
        exhaustive = champ.run_exhaustive()

    result, per_cell = analyze(champ, exhaustive)

    log("")
    log("== RESULT ==")
    for kk, vv in result.items():
        if kk != "guards":
            log("  %s: %s" % (kk, vv))

    if exhaustive:
        print()
        log("Exhaustive surface (median ns/hop; column = d):")
        hdr = "     " + "".join("   d%-4d" % d for d in DS)
        log(hdr)
        for k in KS:
            line = "k=%-3d" % k
            for d in DS:
                v = exhaustive.get((k, d))
                line += " %7.2f " % v if v is not None else "    n/a  "
            log(line)

    log("\nTop 6 cells by bandit mean ns/hop:")
    ranked = sorted([p for p in per_cell if p["bandit_mean_ns"]], key=lambda p: p["bandit_mean_ns"])
    for p in ranked[:6]:
        log("  %-7s bandit_mean=%.2f ns/hop (n=%d)  exhaustive=%.2f  speedup=%.1fx"
            % (p["cell"], p["bandit_mean_ns"], p["bandit_pulls"],
               p["exhaustive_med_ns"] or float("nan"), p["speedup_vs_dependent"] or float("nan")))

    summary = {
        "machine": "Apple M3 (T8122), macOS 27.0.1, clang -O2, taskpolicy -c utility",
        "harness": "experiments/benchmarks/e_champ.c  N=2^24 HOPS=2^21 Sattolo single-cycle",
        "mission": "phase-6 ranked item 6 (e-champ): smallest automated combination-space search",
        "perm_checksum": checksum,
        "seed": SEED, "budget": budget, "reps_per_pull": REPS,
        "guard_every": GUARD_EVERY, "drift_abort": DRIFT_ABORT,
        "n_cells": len(CELLS),
        "started_utc": START_TS.isoformat(timespec="seconds"),
        "result": result,
        "per_cell": per_cell,
        "finished_utc": datetime.now(timezone.utc).isoformat(timespec="seconds"),
    }
    with open(SUMMARY, "w") as f:
        json.dump(summary, f, indent=1)
    log("\ntrace: %s\nsummary: %s" % (TRACE, SUMMARY))


if __name__ == "__main__":
    main()
