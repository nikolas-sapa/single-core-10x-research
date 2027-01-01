#!/usr/bin/env python3
"""
champ5b.py — Champ-5 SPRT+anchor retrofit (phase-7 experiment E-CH2).

Retrofit of champ5.py per phase6/d11-auto6.md D11F-2 (active learning for
measurement) and phase6/e-champ.md §2.4 (the drift problem: all 5 champ5
sessions aborted on the fixed 10% guard; code-identical cells spread 15.5%).

Three changes, each answering a measured champ5 failure mode:

  1. SPRT early-stopping per cell (replaces the fixed 5 reps/pull contract).
     Wald sequential probability ratio test, judged per PULL (one harness
     process invocation = 2 untimed warm + REPS_BATCH timed reps, judged by
     its median ns/hop).  The pull — not the rep — is the independent
     experimental unit: reps inside one process share the CPU/frequency state
     (measured: within-pull rep spread < 0.1%), so per-rep sequencing would
     overcount information.  Observations are ANCHORED LOG-RATIOS
     (log median ns/hop − log interpolated anchor ns/hop at that pull).
     Thresholds PRE-REGISTERED (written to phase7/raw/e_ch2_sprt_params.json
     before any measurement):
       H0:        cell true mean = incumbent true mean (anchored log space)
       H1_better: cell true mean = incumbent mean + log(1 - DELTA)
       H1_worse:  cell true mean = incumbent mean + log(1 + DELTA)
       DELTA = 0.05   (minimum effect of interest; the measured weather floor
                       of this kernel class is 15.5% on 5-rep medians)
       ALPHA = 0.05 (false-'better' rate), BETA = 0.05 (false-'worse' rate)
       A = (1-BETA)/ALPHA = 19.0    -> accept H1 when LLR >=  LN_A = +2.9444
       B = ALPHA/(1-BETA)  = 0.0526 -> accept H0 when LLR <=  LN_B = -2.9444
       per-cell pull cap MAX_CELL_PULLS = 12 (cap -> verdict 'capped',
       pruned: declared indistinguishable from the incumbent at budget)
       no verdict before MIN_PULLS_VERDICT = 2 pulls (one pull never decides)
       contamination rule: a pull whose anchored log-ratio deviates > 2x from
       the cell's running median is discarded and re-pulled; two consecutive
       deviates are accepted as a real shift (fail-safe)
       between-pull variance: pooled across cells (pull median vs cell mean),
       needs >= 4 dof; before that SIGMA_INIT = 0.05; floor SIGMA_FLOOR=0.02.
     Verdicts: 'better' (challenger wins -> incumbent candidate), 'worse' /
     'not_better' (pruned), 'capped' (pruned, undecided), None (undecided).
     Indifference-zone note: effects inside ±DELTA are intentionally
     unresolved; SPRT may settle them late — bounded by the pull cap, and
     irrelevant to the region-level claims (k-structure effects are ≥ 25%).

  2. Anchor-relative judging (drift cancelation).
     Anchor cell = (k=1, d=0) (dependent baseline).  Anchor re-measured every
     ANCHOR_EVERY budget pulls (ANCHOR_REPS timed reps); the anchor log-level
     is log-linearly interpolated between anchor measurements; every pull is
     judged as log(median) − anchor_log(pull).  ALL decisions (UCB1 rewards,
     SPRT, champion selection) use anchored values ONLY — no stored absolute
     mean is ever used for a decision (the thing that killed champ5).

  3. Confirm-before-abort on drift.
     When a scheduled anchor deviates > DRIFT_CONFIRM from the standing
     anchor level, the session does NOT abort: CONFIRM_PULLS further anchor
     pulls are taken; the event is booked CONFIRMED only if the median of
     deviant + confirms still deviates > DRIFT_CONFIRM from the pre-event
     level (the anchor level then shifts — drift is absorbed by anchoring).
     Abort (fail-closed) only if >= DRIFT_ABORT_COUNT confirmed drifts occur
     within a DRIFT_ABORT_WINDOW pull window (environment unstable), or on a
     sink-gate failure (P3, unchanged).  champ5's old guard (absolute
     incumbent mean drift > OLD_GUARD_ABS) is retained as a COUNTERFACTUAL
     counter at every incumbent audit: counted and logged, never acts.

Everything else inherited from champ5.py: UCB1 (Auer 2002) over the 36-cell
lattice, measured runtime as sole judge, sink gate fail-closed, 2 untimed
warm reps inside the harness (P2), taskpolicy -c utility (P1), load1 as
diagnostic only, single-core purity, no git.

Usage:
  champ5b.py [mode] [budget] [seed] [tag] [--noqos]
    mode: all (default) | bandit | exhaustive
    tag : '' (official) | 's2' | 'stress' ...  -> file suffix _<tag>
    --noqos: drop the taskpolicy QoS clamp (drift stress test only)

Raw (phase7/raw/): e_ch2_trace<tag>.csv, e_ch2_drift_events<tag>.csv,
e_ch2_summary<tag>.json, e_ch2_sprt_params.json (pre-registered).
Report: phase7/reports/E-CH2.md.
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

HERE  = os.path.dirname(os.path.abspath(__file__))
BENCH = os.path.normpath(os.path.join(HERE, "..", "benchmarks"))
SRC   = os.path.join(BENCH, "e_champ.c")
BIN   = os.path.join(BENCH, "e_champ")
REPO  = os.path.normpath(os.path.join(HERE, "..", ".."))
RAW   = os.path.join(REPO, "phase7", "raw")

KS = [1, 2, 4, 8, 16, 32]
DS = [0, 4, 8, 16, 32, 64]
CELLS  = [(k, d) for k in KS for d in DS]        # 36 cells, k-major
ANCHOR = (1, 0)                                  # dependent baseline cell

# ------------------- pre-registered decision constants -------------------
REPS_BATCH     = 2        # timed reps per cell pull
ANCHOR_REPS    = 3        # timed reps per anchor pull
ANCHOR_EVERY   = 5        # scheduled anchor pull every N budget pulls
MAX_CELL_PULLS = 12       # per-cell pull cap -> verdict 'capped' (= 24 reps)
MIN_PULLS_VERDICT = 2     # no SPRT verdict before 2 pulls (one pull never decides)
OUTLIER_LOGRATIO = math.log(2.0)  # pull >2x off cell's running median = contamination:
                                  # discarded and re-pulled; 2 consecutive = real, kept
BUDGET         = 200      # bandit-phase pull budget (ALL pulls count)
ALPHA          = 0.05     # false-'better' rate
BETA           = 0.05     # false-'worse' rate
DELTA          = 0.05     # minimum effect of interest (ratio scale)
LN_A           = math.log((1.0 - BETA) / ALPHA)   # +2.9444 accept H1
LN_B           = math.log(ALPHA / (1.0 - BETA))   # -2.9444 accept H0
SIGMA_INIT     = 0.05     # between-pull log CV until >= 4 pooled dof
SIGMA_FLOOR    = 0.02     # variance floor
DRIFT_CONFIRM  = 0.15     # anchor deviation needing confirmation
CONFIRM_PULLS  = 2        # confirmation anchor pulls per drift event
DRIFT_ABORT_WINDOW = 15   # pulls
DRIFT_ABORT_COUNT  = 3    # confirmed drifts within window -> abort
AUDIT_EVERY    = 30       # incumbent audit every N bandit-phase pulls
OLD_GUARD_ABS  = 0.10     # champ5's abort threshold (counterfactual only)
SEED           = 20270101
QOS = ["taskpolicy", "-c", "utility"]

START_TS = None


def log(msg):
    print(msg, flush=True)


def compile_harness():
    if os.path.exists(BIN) and os.path.getmtime(BIN) >= os.path.getmtime(SRC):
        return
    log("[build] cc -O2 -o e_champ e_champ.c")
    r = subprocess.run(["cc", "-O2", "-o", BIN, SRC], capture_output=True, text=True)
    if r.returncode != 0:
        sys.exit("BUILD FAILED:\n" + r.stderr)


def run_harness(args, qos=True):
    return subprocess.run((QOS if qos else []) + [BIN] + args,
                          capture_output=True, text=True)


def parse_verify(out):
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
    """Append-only raw trace: one row per measurement (bandit/anchor/guard/audit/exhaustive)."""

    FIELDS = ["ts_utc", "phase", "pull", "k", "d", "n_reps", "med_ns",
              "anchored_logratio_med", "anchor_ns", "min_ns", "max_ns",
              "reps_ns", "sink_ok", "incumbent", "load1", "note"]

    def __init__(self, path):
        new = (not os.path.exists(path)) or os.path.getsize(path) == 0
        self.fh = open(path, "a", newline="")
        if new:
            self.fh.write(",".join(self.FIELDS) + "\n")
            self.fh.flush()

    def row(self, phase, pull, k, d, times, sink_ok, anch_log, anchor_ns,
            incumbent, note="", load1=""):
        rec = {
            "ts_utc": datetime.now(timezone.utc).isoformat(timespec="seconds"),
            "phase": phase, "pull": pull, "k": k, "d": d,
            "n_reps": len(times),
            "med_ns": "%.2f" % statistics.median(times) if times else "",
            "anchored_logratio_med": "%.5f" % anch_log if anch_log is not None else "",
            "anchor_ns": "%.2f" % anchor_ns if anchor_ns else "",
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


class Champ2:
    def __init__(self, tracer, sinks, budget=BUDGET, seed=SEED, qos=True):
        self.tr = tracer
        self.sinks = sinks
        self.budget = budget
        self.qos = qos
        self.pull_log = {c: [] for c in CELLS}   # anchored log-ratio per PULL (median)
        self.pull_abs = {c: [] for c in CELLS}   # raw median ns/hop per PULL
        self.anchor_pts = []                     # (pull, log anchor median)
        self.pull = 0                            # ALL pulls (budget currency)
        self.incumbent = None                    # (k, d) argmin mean anchored log
        self.history = []                        # incumbent after each bandit pull
        self.verdicts = {}                       # cell -> verdict dict
        self.rng = random.Random(seed)
        self.init_order = CELLS[:]
        self.rng.shuffle(self.init_order)        # EV-1 order discipline
        self.drift_events = []
        self.confirmed_drift_pulls = []
        self.outliers = []               # discarded contaminated pulls
        self.outlier_discards = {}       # cell -> consecutive discard count
        self.audits = []
        self.old_guard_would_abort = 0
        self.aborted = None
        self.t0 = time.monotonic()

    # ---- anchor timeline ----------------------------------------------------
    def anchor_log_at(self, p):
        pts = self.anchor_pts
        if not pts:
            return 0.0
        if p <= pts[0][0]:
            return pts[0][1]
        if p >= pts[-1][0]:
            return pts[-1][1]
        for (p0, l0), (p1, l1) in zip(pts, pts[1:]):
            if p0 <= p <= p1:
                if p1 == p0:
                    return l1
                w = (p - p0) / (p1 - p0)
                return l0 + (l1 - l0) * w
        return pts[-1][1]

    def anchor_ns_at(self, p):
        return math.exp(self.anchor_log_at(p))

    # ---- the sole oracle ----------------------------------------------------
    def measure(self, cell, reps_want, phase, note=""):
        k, d = cell
        t0 = time.monotonic()
        p = run_harness(["run", str(k), str(d), str(reps_want), str(self.sinks[k])],
                        qos=self.qos)
        wall = time.monotonic() - t0
        load1 = os.getloadavg()[0]
        reps = []
        for ln in p.stdout.splitlines():
            if ln.startswith("rep,"):
                f = ln.split(",")
                reps.append(float(f[2]))          # ns/hop
        sink_ok = (p.returncode == 0 and len(reps) == reps_want)
        if not sink_ok:
            # fail-closed (P3): record, refuse the timing, stop everything
            self.tr.row(phase, self.pull + 1, k, d, reps, 0, None,
                        self.anchor_ns_at(self.pull), self.fmt_inc(),
                        "FAIL:" + (p.stderr.strip()[:80] or "rc=%d" % p.returncode), load1)
            sys.exit("SINK/RUN FAILURE at cell %s rc=%d: %s"
                     % (cell, p.returncode, p.stderr.strip()))
        self.pull += 1
        med = statistics.median(reps)
        anch = math.log(med) - self.anchor_log_at(self.pull)
        self.tr.row(phase, self.pull, k, d, reps, 1, anch, self.anchor_ns_at(self.pull),
                    self.fmt_inc(), note, load1)
        return med, reps, wall

    def measure_anchor(self, phase, note):
        """Anchor pull; returns (med_ns, drift_vs_standing_level)."""
        med, _, _ = self.measure(ANCHOR, ANCHOR_REPS, phase, note)
        if not self.anchor_pts:
            self.anchor_pts.append((0, math.log(med)))   # seed level at pull 0
            return med, 0.0
        pre = self.anchor_log_at(self.pull)
        self.anchor_pts.append((self.pull, math.log(med)))
        return med, abs(math.log(med) - pre)

    def fmt_inc(self):
        return ("%dx%d" % self.incumbent) if self.incumbent else "-"

    # ---- bookkeeping ----------------------------------------------------------
    def record(self, cell, med):
        """Record one pull's median (anchored at the current pull's anchor level).
        Contamination rule (pre-registered): a pull whose anchored log-ratio
        deviates > OUTLIER_LOGRATIO from the cell's running median is discarded
        and re-pulled; two consecutive discards are accepted as a real shift."""
        anch = math.log(med) - self.anchor_log_at(self.pull)
        xs = self.pull_log[cell]
        if len(xs) >= 2:
            ref = statistics.median(xs)
            if abs(anch - ref) > OUTLIER_LOGRATIO:
                self.outlier_discards[cell] = self.outlier_discards.get(cell, 0) + 1
                if self.outlier_discards[cell] < 2:
                    self.outliers.append({
                        "pull": self.pull, "cell": "%dx%d" % cell,
                        "med_ns": round(med, 2),
                        "cell_running_median_ns": round(statistics.median(self.pull_abs[cell]), 2),
                        "anchored_ratio_off": round(math.exp(abs(anch - ref)), 2),
                        "action": "discarded-will-repull",
                    })
                    log("  [outlier] pull %d: k%dx%d med %.2f ns/hop vs cell median %.2f "
                        "(%.1fx off in anchored ratio) -> discarded, will re-pull"
                        % (self.pull, cell[0], cell[1], med,
                           statistics.median(self.pull_abs[cell]),
                           math.exp(abs(anch - ref))))
                    return
        self.outlier_discards[cell] = 0
        self.pull_abs[cell].append(med)
        self.pull_log[cell].append(anch)
        self.incumbent = min((c for c in CELLS if self.pull_log[c]),
                             key=lambda c: statistics.mean(self.pull_log[c]))

    # ---- between-pull variance estimate for SPRT -------------------------------
    def sigma2(self):
        num = 0.0
        den = 0
        for c in CELLS:
            xs = self.pull_log[c]
            if len(xs) >= 2:
                m = statistics.mean(xs)
                for x in xs:
                    num += (x - m) ** 2
                    den += 1
        if den < 4:
            return SIGMA_INIT ** 2, den
        return max(num / den, SIGMA_FLOOR ** 2), den

    # ---- SPRT (per pull) --------------------------------------------------------
    def sprt_scan(self, cell):
        """Sequential scan of the cell's stored anchored pull-medians vs the
        incumbent.  Returns (verdict, n_used, llr_better, llr_worse)."""
        inc = self.incumbent
        if inc is None or inc == cell:
            return (None, 0, 0.0, 0.0)
        xs = self.pull_log[cell]
        y = self.pull_log[inc]
        if not xs or not y:
            return (None, 0, 0.0, 0.0)
        th0 = statistics.mean(y)
        mb = math.log(1.0 - DELTA)      # H1_better offset (negative)
        mw = math.log(1.0 + DELTA)      # H1_worse offset
        var, dof = self.sigma2()
        s = 0.0
        llr_b = llr_w = 0.0
        for n, x in enumerate(xs, 1):
            s += x
            llr_b = mb * (2.0 * s - n * (2.0 * th0 + mb)) / (2.0 * var)
            llr_w = mw * (2.0 * s - n * (2.0 * th0 + mw)) / (2.0 * var)
            if n >= MIN_PULLS_VERDICT:
                if llr_b >= LN_A:
                    return ("better", n, llr_b, llr_w)
                if llr_w >= LN_A:
                    return ("worse", n, llr_b, llr_w)
                if llr_b <= LN_B:
                    return ("not_better", n, llr_b, llr_w)
        if len(xs) >= MAX_CELL_PULLS:
            return ("capped", len(xs), llr_b, llr_w)
        return (None, len(xs), llr_b, llr_w)

    def apply_verdict(self, cell, verdict, pull, n_pulls, llr_b, llr_w):
        self.verdicts[cell] = {"verdict": verdict, "at_pull": pull,
                               "n_pulls": n_pulls, "llr_better": round(llr_b, 3),
                               "llr_worse": round(llr_w, 3)}
        if verdict == "better":
            log("  [sprt] pull %d: cell k%dx%d DECISIVELY BETTER than incumbent %s "
                "(llr_b=%.2f, %d pulls) -> incumbent now %s"
                % (pull, cell[0], cell[1], self.fmt_inc(), llr_b, n_pulls,
                   "%dx%d" % cell))

    # ---- UCB1 over undecided cells ---------------------------------------------
    def ucb_pick(self):
        pool = [c for c in CELLS if self.verdicts.get(c) is None]
        allv = [x for c in CELLS for x in self.pull_log[c]]
        lo, hi = min(allv), max(allv)
        span = max(hi - lo, 1e-9)
        t = max(len(allv), 1)
        best, best_ucb = None, -1.0
        for c in pool:
            xs = self.pull_log[c]
            n = max(len(xs), 1)
            mean_r = statistics.mean(1.0 - (x - lo) / span for x in xs) if xs else 1.0
            ucb = mean_r + math.sqrt(2.0 * math.log(t) / n)
            if ucb > best_ucb:
                best, best_ucb = c, ucb
        return best

    # ---- drift guard: confirm-before-abort ---------------------------------------
    def scheduled_anchor(self):
        pre_level = self.anchor_log_at(self.pull)        # standing level
        med, drift = self.measure_anchor("anchor", "scheduled")
        if drift <= math.log(1.0 + DRIFT_CONFIRM):
            return
        # potential drift event -> CONFIRM BEFORE ANY ABORT
        dev_idx = len(self.anchor_pts) - 1               # the deviant point
        logs = [math.log(med)]
        for i in range(CONFIRM_PULLS):
            if self.pull >= self.budget:
                break
            m2, _ = self.measure_anchor("guard", "drift-confirm-%d" % i)
            logs.append(math.log(m2))
        cmed = statistics.median(logs)
        confirmed = abs(cmed - pre_level) > math.log(1.0 + DRIFT_CONFIRM)
        if confirmed:
            self.confirmed_drift_pulls.append(self.pull)
            window = [d for d in self.confirmed_drift_pulls
                      if d >= self.pull - DRIFT_ABORT_WINDOW]
            note = "CONFIRMED"
            if len(window) >= DRIFT_ABORT_COUNT:
                self.aborted = ("%d confirmed anchor drifts within %d pulls "
                                "(unstable environment) at pull %d"
                                % (len(window), DRIFT_ABORT_WINDOW, self.pull))
        else:
            note = "transient"
            self.anchor_pts.pop(dev_idx)                 # drop the deviant point
        self.drift_events.append({
            "pull": self.pull, "kind": "scheduled-anchor",
            "fresh_med_ns": round(med, 2),
            "standing_level_ns": round(math.exp(pre_level), 2),
            "drift_pct": round((math.exp(drift) - 1) * 100, 1),
            "confirm_meds_ns": [round(math.exp(x), 2) for x in logs[1:]],
            "confirmed": confirmed, "action": note,
            "load1": round(os.getloadavg()[0], 1),
        })
        log("  [drift] pull %d: anchor %.1f ns/hop vs standing %.1f -> %.1f%% -> %s%s"
            % (self.pull, med, math.exp(pre_level), (math.exp(drift) - 1) * 100,
               note, (" (session %s)" % ("ABORTS" if self.aborted else "continues"))))

    def incumbent_audit(self):
        """champ5's old guard, demoted to a counterfactual counter (log-only)."""
        inc = self.incumbent
        if inc is None:
            return
        before_abs = self.pull_abs[inc][:]
        before_anch = self.pull_log[inc][:]
        med, _, _ = self.measure(inc, REPS_BATCH, "audit", "incumbent-audit")
        self.record(inc, med)
        old_abs = statistics.mean(before_abs) if before_abs else med
        abs_drift = abs(med - old_abs) / old_abs
        old_anch = statistics.mean(before_anch) if before_anch else 0.0
        new_anch = self.pull_log[inc][-1]
        anch_drift = abs(new_anch - old_anch)
        if abs_drift > OLD_GUARD_ABS:
            self.old_guard_would_abort += 1
        self.audits.append({
            "pull": self.pull, "cell": "%dx%d" % inc,
            "abs_drift_pct": round(abs_drift * 100, 1),
            "anchored_drift_pct": round((math.exp(anch_drift) - 1) * 100, 1),
            "old_guard_would_abort": abs_drift > OLD_GUARD_ABS,
        })
        log("  [audit] pull %d: incumbent %s abs drift %.1f%% (old guard %s), "
            "anchored drift %.1f%% (no abort by design)"
            % (self.pull, inc, abs_drift * 100,
               "WOULD ABORT" if abs_drift > OLD_GUARD_ABS else "ok",
               (math.exp(anch_drift) - 1) * 100))

    # ---- phases ---------------------------------------------------------------
    def bandit_phase_pulls(self):
        return self.pull     # every pull in the bandit phase counts

    def run_bandit(self):
        log("[bandit] cold start: %d cells, budget %d pulls, %d timed reps/cell pull, "
            "anchor every %d pulls, SPRT cap %d pulls/cell, seed-order shuffled"
            % (len(CELLS), self.budget, REPS_BATCH, ANCHOR_EVERY, MAX_CELL_PULLS))
        self.measure_anchor("anchor", "initial")
        for cell in self.init_order:
            if self.pull >= self.budget:
                break
            med, _, _ = self.measure(cell, REPS_BATCH, "bandit", "init")
            self.record(cell, med)
            v, n, lb, lw = self.sprt_scan(cell)
            if v:
                self.apply_verdict(cell, v, self.pull, n, lb, lw)
            self.history.append(tuple(self.incumbent))
        while self.pull < self.budget and not self.aborted:
            undecided = [c for c in CELLS
                         if c != self.incumbent and self.verdicts.get(c) is None]
            if not undecided:
                log("[bandit] CONVERGED at pull %d: every non-incumbent cell has a verdict"
                    % self.pull)
                break
            if self.bandit_phase_pulls() % ANCHOR_EVERY == 0:
                self.scheduled_anchor()
                if self.aborted or self.pull >= self.budget:
                    break
            if self.bandit_phase_pulls() % AUDIT_EVERY == 17:
                # offset phase (17 mod 30): 17/47/77... are never anchor slots (mod 5 != 0)
                self.incumbent_audit()
                if self.pull >= self.budget:
                    break
            cell = self.ucb_pick()
            med, _, _ = self.measure(cell, REPS_BATCH, "bandit")
            self.record(cell, med)
            v, n, lb, lw = self.sprt_scan(cell)
            if v:
                self.apply_verdict(cell, v, self.pull, n, lb, lw)
            self.history.append(tuple(self.incumbent))

    def run_exhaustive(self):
        log("exhaustive ground truth: %d cells x %d reps = %d timed reps (outside bandit budget)"
            % (len(CELLS), 5, len(CELLS) * 5))
        res = {}
        for cell in CELLS:
            med, _, _ = self.measure(cell, 5, "exhaustive", "ground-truth")
            res[cell] = med
        return res


def region(c):
    return (c[0], "on" if c[1] > 0 else "off")


def analyze(champ, exhaustive, budget, seed, tag, wall_s, trace_path):
    rows = list(csv.DictReader(open(trace_path)))
    band_rows = [r for r in rows if r["phase"] in ("bandit", "anchor", "guard", "audit")]
    bandit_pulls = len(band_rows)
    bandit_reps = sum(int(r["n_reps"]) for r in band_rows)
    by_phase = {}
    for r in band_rows:
        by_phase[r["phase"]] = by_phase.get(r["phase"], 0) + 1

    true_opt = min(exhaustive, key=exhaustive.get) if exhaustive else None
    champ_cell = champ.incumbent

    first_pull_region = None
    if true_opt:
        for i, h in enumerate(champ.history):
            if region(h) == region(true_opt):
                first_pull_region = i + 1
                break
    stable_at = None
    if true_opt and champ.history:
        for i in range(len(champ.history)):
            if all(h == true_opt for h in champ.history[i:]):
                stable_at = i + 1
                break

    # per-cell table
    per_cell = []
    for c in CELLS:
        xs = champ.pull_log[c]
        xa = champ.pull_abs[c]
        vd = champ.verdicts.get(c, {})
        ex = exhaustive.get(c)
        per_cell.append({
            "cell": "k%dx%d" % c,
            "n_pulls": len(xa),
            "n_reps": len(xa) * REPS_BATCH,
            "verdict": vd.get("verdict", "undecided"),
            "verdict_at_pull": vd.get("at_pull"),
            "llr_better": vd.get("llr_better"),
            "llr_worse": vd.get("llr_worse"),
            "bandit_mean_ns": round(statistics.mean(xa), 2) if xa else None,
            "bandit_anchored_log_mean": round(statistics.mean(xs), 4) if xs else None,
            "exhaustive_med_ns": round(ex, 2) if ex else None,
        })

    vhist = {}
    for c, v in champ.verdicts.items():
        vhist[v["verdict"]] = vhist.get(v["verdict"], 0) + 1
    undecided = sum(1 for c in CELLS if champ.verdicts.get(c) is None)

    fixed_reps_matched = 5 * bandit_pulls          # champ5 protocol at the same pull count
    ex_total_reps = sum(int(r["n_reps"]) for r in rows if r["phase"] == "exhaustive")

    ex_by_region = {}
    for cell, v in exhaustive.items():
        ex_by_region.setdefault(region(cell), []).append(v)
    ex_region_best = {rg: min(v) for rg, v in ex_by_region.items()} if ex_by_region else {}
    best_region = min(ex_region_best, key=ex_region_best.get) if ex_region_best else None

    # pulls and reps until the exhaustive-argmin REGION was first measured
    pulls_to_region = reps_to_region = None
    if true_opt:
        seen = 0
        for r in band_rows:
            seen += int(r["n_reps"])
            if region((int(r["k"]), int(r["d"]))) == region(true_opt):
                pulls_to_region = int(r["pull"])
                reps_to_region = seen
                break

    res = {
        "tag": tag, "seed": seed, "budget": budget,
        "completed_without_abort": champ.aborted is None,
        "aborted": champ.aborted,
        "wall_clock_s": round(wall_s, 1),
        "champion_cell": "k%dx%d" % champ_cell if champ_cell else None,
        "champion_bandit_mean_ns": round(statistics.mean(champ.pull_abs[champ_cell]), 2)
                                   if champ_cell else None,
        "exhaustive_argmin_cell": "k%dx%d" % true_opt if true_opt else None,
        "exhaustive_argmin_ns": round(exhaustive[true_opt], 2) if true_opt else None,
        "found_optimum_region": (champ_cell is not None and true_opt is not None
                                 and region(champ_cell) == region(true_opt)),
        "found_optimum_exact_cell": champ_cell == true_opt if true_opt else None,
        "first_pull_in_optimal_region": first_pull_region,
        "pulls_to_optimal_region": pulls_to_region,
        "reps_to_optimal_region": reps_to_region,
        "stable_incumbent_at_argmin_from_pull": stable_at,
        "best_region_by_exhaustive": ("k=%d, d>0" % best_region[0]) if best_region and best_region[1] == "on"
                                     else (("k=%d, d=0" % best_region[0]) if best_region else None),
        "bandit_pulls_total": bandit_pulls,
        "bandit_pulls_by_phase": by_phase,
        "bandit_timed_reps_total": bandit_reps,
        "exhaustive_timed_reps": ex_total_reps,
        "fixed_rep_equivalent_at_same_pulls": fixed_reps_matched,
        "rep_savings_vs_fixed_rep_at_same_pulls_pct":
            round((1 - bandit_reps / fixed_reps_matched) * 100, 1) if fixed_reps_matched else None,
        "verdict_histogram": vhist,
        "cells_undecided_at_end": undecided,
        "n_outlier_discards": len(champ.outliers),
        "outliers": champ.outliers,
        "drift_events": champ.drift_events,
        "n_drift_events": len(champ.drift_events),
        "n_confirmed_drifts": len(champ.confirmed_drift_pulls),
        "n_transient_drifts": sum(1 for e in champ.drift_events if not e["confirmed"]),
        "old_guard_would_abort_count": champ.old_guard_would_abort,
        "audits": champ.audits,
        "anchor_points": len(champ.anchor_pts),
    }
    return res, per_cell


def main():
    global START_TS
    args = [a for a in sys.argv[1:] if a != "--noqos"]
    qos = (len(args) == len(sys.argv) - 1)
    mode = args[0] if len(args) > 0 else "all"
    budget = int(args[1]) if len(args) > 1 else BUDGET
    seed = int(args[2]) if len(args) > 2 else SEED
    tag = args[3] if len(args) > 3 else ""
    suffix = ("_" + tag) if tag else ""
    TRACE_PATH = os.path.join(RAW, "e_ch2_trace%s.csv" % suffix)
    DRIFT_PATH = os.path.join(RAW, "e_ch2_drift_events%s.csv" % suffix)
    SUMMARY_PATH = os.path.join(RAW, "e_ch2_summary%s.json" % suffix)
    PARAMS_PATH = os.path.join(RAW, "e_ch2_sprt_params.json")

    START_TS = datetime.now(timezone.utc)
    os.makedirs(RAW, exist_ok=True)

    params = {
        "pre_registered_before_any_measurement": True,
        "written_utc": START_TS.isoformat(timespec="seconds"),
        "sprt": {
            "test": "Wald SPRT, Gaussian plug-in, per PULL (process invocation, "
                    "median of 2 timed reps), on anchored log-ratios",
            "independence_note": "reps within one process are correlated "
                                 "(<0.1% spread); the pull is the independent unit",
            "H0": "cell mean = incumbent mean (anchored log space)",
            "H1_better": "incumbent mean + log(1-DELTA)",
            "H1_worse": "incumbent mean + log(1+DELTA)",
            "delta": DELTA, "alpha": ALPHA, "beta": BETA,
            "A": (1.0 - BETA) / ALPHA, "B": ALPHA / (1.0 - BETA),
            "ln_A": round(LN_A, 4), "ln_B": round(LN_B, 4),
            "max_cell_pulls": MAX_CELL_PULLS,
            "min_pulls_before_verdict": MIN_PULLS_VERDICT,
            "outlier_rule": "pull >2x off cell running median discarded and re-pulled; "
                            "2 consecutive = real shift, kept",
            "sigma_init": SIGMA_INIT, "sigma_floor": SIGMA_FLOOR,
            "variance": "pooled between-pull variance (pull median vs cell mean) "
                        "across cells, >=4 dof, else SIGMA_INIT",
        },
        "anchor": {"cell": "k1xd0", "reps": ANCHOR_REPS, "every_pulls": ANCHOR_EVERY,
                   "interpolation": "log-linear between anchor measurements"},
        "drift": {"confirm_threshold_pct": DRIFT_CONFIRM * 100,
                  "confirm_pulls": CONFIRM_PULLS,
                  "abort_rule": ">= %d confirmed drifts within %d pulls"
                                % (DRIFT_ABORT_COUNT, DRIFT_ABORT_WINDOW),
                  "old_guard_counterfactual_abs_pct": OLD_GUARD_ABS * 100},
        "budget": budget, "reps_per_cell_pull": REPS_BATCH, "seed": seed,
        "qos_clamped": qos,
    }
    with open(PARAMS_PATH, "w") as f:
        json.dump(params, f, indent=1)
    log("pre-registered thresholds written to %s (before any measurement)" % PARAMS_PATH)

    compile_harness()
    log("== champ5b: SPRT + anchor-relative Champ-5 (E-CH2, phase 7) ==")
    v = run_harness(["verify"], qos=qos)
    checksum, cycle_ok, sinks = parse_verify(v.stdout)
    if v.returncode != 0 or not cycle_ok or len(sinks) != len(KS):
        sys.exit("VERIFY GATE FAILED rc=%d cycle_ok=%s\n%s" % (v.returncode, cycle_ok, v.stdout))
    log("verify gate PASS: single-cycle OK, 12/12 oracle sink checks, checksum=%d" % checksum)

    tracer = Tracer(TRACE_PATH)
    champ = Champ2(tracer, sinks, budget=budget, seed=seed, qos=qos)

    exhaustive = {}
    t_start = time.monotonic()
    if mode in ("bandit", "all"):
        champ.run_bandit()
    if mode in ("exhaustive", "all"):
        exhaustive = champ.run_exhaustive()
    wall_s = time.monotonic() - t_start

    result, per_cell = analyze(champ, exhaustive, budget, seed, tag or "official",
                               wall_s, TRACE_PATH)

    log("")
    log("== RESULT ==")
    for kk, vv in result.items():
        if kk not in ("drift_events", "audits", "outliers"):
            log("  %s: %s" % (kk, vv))

    if exhaustive:
        log("")
        log("Exhaustive surface (median ns/hop; column = d):")
        log("     " + "".join("   d%-4d" % d for d in DS))
        for k in KS:
            line = "k=%-3d" % k
            for d in DS:
                val = exhaustive.get((k, d))
                line += " %7.2f " % val if val is not None else "    n/a  "
            log(line)

    log("")
    log("Per-cell SPRT accounting (bandit phase):")
    log("  cell      pulls  reps  verdict      at_pull  bandit_mean  exhaustive")
    for pc in sorted(per_cell, key=lambda p: p["bandit_mean_ns"] or 1e18):
        log("  %-8s %5d  %4d   %-11s %6s   %8s   %8s"
            % (pc["cell"], pc["n_pulls"], pc["n_reps"], pc["verdict"],
               pc["verdict_at_pull"] or "-",
               ("%.2f" % pc["bandit_mean_ns"]) if pc["bandit_mean_ns"] else "-",
               ("%.2f" % pc["exhaustive_med_ns"]) if pc["exhaustive_med_ns"] else "-"))

    with open(DRIFT_PATH, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=["pull", "kind", "fresh_med_ns",
                                          "standing_level_ns", "drift_pct",
                                          "confirm_meds_ns", "confirmed", "action", "load1"])
        w.writeheader()
        for e in champ.drift_events:
            e = dict(e)
            e["confirm_meds_ns"] = ";".join(str(x) for x in e["confirm_meds_ns"])
            w.writerow(e)

    summary = {
        "machine": "Apple M3 (T8122), macOS 27.0.1, clang -O2, taskpolicy -c utility",
        "harness": "experiments/benchmarks/e_champ.c  N=2^24 HOPS=2^21 Sattolo single-cycle",
        "mission": "phase-7 E-CH2: champ5 SPRT+anchor retrofit (D11F-2)",
        "params": params,
        "perm_checksum": checksum,
        "started_utc": START_TS.isoformat(timespec="seconds"),
        "finished_utc": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "result": result,
        "per_cell": per_cell,
    }
    with open(SUMMARY_PATH, "w") as f:
        json.dump(summary, f, indent=1)
    log("\ntrace: %s\ndrift events: %s\nsummary: %s" % (TRACE_PATH, DRIFT_PATH, SUMMARY_PATH))


if __name__ == "__main__":
    main()
