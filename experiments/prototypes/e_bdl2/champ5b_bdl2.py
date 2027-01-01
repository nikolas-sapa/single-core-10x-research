#!/usr/bin/env python3
"""
champ5b_bdl2.py — champ5b SPRT tuning over E-BDL2 pass parameters (K, guard).

SKELETON (P7-C-R3, E-BDL2 rung). Statistics machinery is REUSED from the
measured E-CH2 retrofit (experiments/e30_census/champ5b.py) — SPRT constants
are that pre-registration's measured constants of this machine class, NOT
re-tuned here (phase7/raw/e_bdl2_prereg.md, Decision rules):

    DELTA=0.05  ALPHA=BETA=0.05  LN_A=+2.9444  LN_B=-2.9444
    MAX_CELL_PULLS=12  MIN_PULLS_VERDICT=2  REPS_BATCH=2
    ANCHOR_EVERY=5  ANCHOR_REPS=3  DRIFT_CONFIRM=0.15
    DRIFT_ABORT_WINDOW=15  contamination rule (log 2x, fail-safe 2 consecutive)
    UCB1 selection, anchored log-ratios only, confirm-before-abort, sink
    gate fail-closed.

What changes vs E-CH2 is the LATTICE and the HARNESS:

    cells : K in {4, 8, 16, 32}  x  guard in {branchy, select, partial-25, partial-50}
            -> 16 cells  (anchor cell = pass-off naive binary, constant level)
    harness: experiments/prototypes/e_bdl2/e_bdl2_driver (CLI below)
        run    <kernel> <K> <guard> <reps> <ref_sink>   -> per-rep "ns <t>" lines
        verify <kernel>                                 -> "sink <n>" line
    judge : CPU time per item (CLOCK_PROCESS_CPUTIME_ID), median of the
    pull's reps; anchored log-ratio = log(median) - anchor_log(pull).

SKELETON SCOPE: lattice + driver protocol + pre-registered constants are
complete; the champ5b engine (UCB1/SPRT/anchor classes) is imported from
e30_census.champ5b with the cell space and run_harness swapped. If the import
proves brittle, vendor the three classes verbatim (they are ~300 lines) and
change ONLY what is marked CHANGE below — never the statistics.
"""
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.normpath(os.path.join(HERE, "..", "..", ".."))
sys.path.insert(0, os.path.join(REPO, "experiments", "e30_census"))

DRIVER = os.path.join(HERE, "e_bdl2_driver")           # built per README
RAW = os.path.join(REPO, "phase7", "raw")

# --- CHANGE (vs champ5b.py): the lattice -----------------------------------
KERNELS = ["chase", "hashjoin", "bfs"]                 # prereg arms 1-3
KS = [4, 8, 16, 32]
GUARDS = ["branchy", "select", "partial-25", "partial-50"]
CELLS = [(k, g) for k in KS for g in GUARDS]           # 16 cells, K-major
ANCHOR_CELL = None  # anchor is the pass-off naive binary, measured via
                    # `run <kernel> 0 none ...`; level interpolated as E-CH2.

# --- CHANGE (vs champ5b.py): the harness invocation -------------------------


def run_pull(kernel, k, guard, reps_want, ref_sink, qos=True):
    """One PULL = one driver process = the independent experimental unit."""
    cmd = [DRIVER, "run", kernel, str(k), guard, str(reps_want), str(ref_sink)]
    if qos:
        cmd = ["taskpolicy", "-c", "utility"] + cmd
    p = subprocess.run(cmd, capture_output=True, text=True)
    reps = []
    for ln in p.stdout.splitlines():
        f = ln.split()
        if len(f) == 2 and f[0] == "ns":
            reps.append(float(f[1]))  # CPU ns per item
    sink_ok = p.returncode == 0 and len(reps) == reps_want
    return sink_ok, reps  # champ5b consumes (sink_ok, median(reps))


def ref_sink(kernel):
    """Fail-closed sink reference, taken from `verify` on the naive build.
    Raises SystemExit if the sink line is absent/ambiguous (fail-closed);
    FileNotFoundError propagates when the driver is not built yet — the
    skeleton smoke test catches it and reports 'driver not built'."""
    if not os.path.exists(DRIVER):
        raise FileNotFoundError(f"driver not built: {DRIVER}")
    p = subprocess.run([DRIVER, "verify", kernel], capture_output=True,
                       text=True)
    for ln in p.stdout.splitlines():
        f = ln.split()
        if len(f) == 2 and f[0] == "sink":
            return int(f[1])
    raise SystemExit(f"sink gate: no reference sink for {kernel} — FAIL CLOSED")


# --- unchanged: everything statistical lives in champ5b.py -----------------
# from champ5b import SPRT, Anchor, UCB1   # TODO(E-BDL2 rung 2): thin import
# or vendored-verbatim copy with ONLY cells/run_harness swapped. The SPRT
# params file (phase7/raw/e_bdl2_sprt_params.json) is dumped from the
# constants above BEFORE the first pull, as E-CH2 did (pre-registration).
#
# Per-kernel session: 4 sessions >= 15 min apart, D8 cell-order rotation,
# champion-vs-baseline confirm block: n>=5 paired Welch (E-CH2 §5 note),
# verdict classes WIN/NULL per the prereg rules; champion region must be
# K>=8 x {branchy, partial} else F2 fires.


def main():
    # Skeleton entry: prints the resolved lattice + driver protocol check.
    print("E-BDL2 champ5b adapter — SKELETON (no measurement in this session)")
    print(f"cells ({len(CELLS)}):", CELLS)
    print("SPRT constants: REUSED from E-CH2 (see module docstring)")
    for kern in KERNELS:
        print(f"  {kern}: ref_sink gate = ", end="")
        try:
            print(ref_sink(kern))
        except (SystemExit, FileNotFoundError) as e:
            print(f"UNAVAILABLE ({type(e).__name__}) — driver not built yet; "
                  "expected for this skeleton")
    return 0


if __name__ == "__main__":
    sys.exit(main())
