#!/usr/bin/env python3
"""
discover.py — E-BDL2 auto-discovery loop (SKELETON, P7-C-R3 rung 3).

Pipeline per candidate function/loop, fully fail-closed:

    scan  ->  transform  ->  verify (sink gate)  ->  benchmark (prereg arms)
          ->  KEEP / REJECT verdict  ->  append-only ledger

Verdict classes are the pre-registered ones (phase7/raw/e_bdl2_prereg.md):
WIN / NULL / REJECT-BY-PASS / PATTERN-ABSENT. PATTERN-ABSENT loops are not
failures: the ledger records the routed lever (e.g. BFS -> prefetch, the
measured 1.20x [1.10,1.26] lever from X-BDL-GEN A5).

Fail-closed rules (F3):
  * any sink mismatch on ANY rep -> session HALT, not just the arm;
  * any PATTERN-ABSENT loop labeled BDL-candidate on a reference kernel ->
    mandatory human-review gate flag in the ledger;
  * REJECT binaries are deleted; ledger rows are append-only, never edited.

Benchmark protocol (fixed by prereg): 7 reps x 2 sessions, CPU time primary,
taskpolicy -c utility, QoS clamp in-process, D8 arm-order rotation, one timed
rep per process launch, paired per-rep ratios, WIN = median >= 1.10 AND 95%
log-t CI excludes 1.0.
"""
import csv
import json
import os
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.normpath(os.path.join(HERE, "..", "..", ".."))
DRIVER = os.path.join(HERE, "e_bdl2_driver")
LEDGER = os.path.join(REPO, "phase7", "raw", "e_bdl2_ledger.csv")

LEDGER_FIELDS = [
    "ts", "kernel", "loop", "verdict", "blocker", "K", "guard",
    "median_ratio", "ci_lo", "ci_hi", "sink_ok", "session", "note",
]

# Reference-kernel expectations (prereg P6): a KEEP on bfs is a false keep.
EXPECTED = {"chase": "keep-possible", "hashjoin": "keep-possible",
            "bfs": "reject-or-absent"}


def scan(kernel_ir):
    """Stage 1: classifier. Calls the driver's `scan` mode, which walks
    functions/loops with the e_bdl2_pass detection (findRecurrencePhi) and
    prints one JSON line per loop:
      {fn, loop, verdict: ACCEPT|PATTERN_ABSENT|REJECT_*, blocker}
    Returns the parsed list. A PATTERN_ABSENT on a kernel whose EXPECT says
    keep-possible is legal (miss on this kernel); an ACCEPT on a kernel whose
    EXPECT says reject-or-absent raises the F3 human-review flag."""
    p = subprocess.run([DRIVER, "scan", kernel_ir], capture_output=True,
                       text=True)
    out = []
    for ln in p.stdout.splitlines():
        try:
            out.append(json.loads(ln))
        except json.JSONDecodeError:
            print(f"[scan] unparsable line (bug): {ln!r}", file=sys.stderr)
    return out


def transform(kernel_ir, cell):
    """Stage 2: emit the transformed .ll/binary for one (K, guard) cell."""
    k, guard = cell
    out_ir = f"/tmp/e_bdl2_{os.path.basename(kernel_ir)}_{k}_{guard}.ll"
    p = subprocess.run([DRIVER, "emit", kernel_ir, str(k), guard, out_ir],
                       capture_output=True, text=True)
    return out_ir if p.returncode == 0 else None


def verify(binpath, ref_sink):
    """Stage 3: sink gate, fail-closed. Returns True only on bit-identical."""
    p = subprocess.run([binpath, "oneshot"], capture_output=True, text=True)
    for ln in p.stdout.splitlines():
        f = ln.split()
        if len(f) == 2 and f[0] == "sink":
            return int(f[1]) == ref_sink
    return False


def benchmark(kernel, binpath, ref_sink, session):
    """Stage 4: prereg protocol. SKELETON: returns the per-rep paired table
    placeholder; the real implementation reuses the E-BDL-GEN runner
    (phase7/raw/e_bdlgen_run.sh structure) with D8 rotation and 2 sessions."""
    # TODO(rung 3): 7 reps, rotated arms, CLOCK_PROCESS_CPUTIME_ID,
    # taskpolicy -c utility; paired ratios vs the SAME-SESSION canon control
    # (X-BDL-GEN §6.3: the canonicalization pipeline itself is ~1.15x — the
    # pass verdict NEVER uses the raw naive binary as its comparator).
    raise NotImplementedError("rung 3")


def decide(rows):
    """Pre-registered rule: WIN iff median paired ratio >= 1.10 AND 95% log-t
    CI excludes 1.0; else NULL/REJECT."""
    # TODO(rung 3): log-t CI as in e_bdlgen analysis.
    raise NotImplementedError("rung 3")


def ledger_append(row):
    new = not os.path.exists(LEDGER)
    with open(LEDGER, "a", newline="") as f:
        w = csv.DictWriter(f, fieldnames=LEDGER_FIELDS)
        if new:
            w.writeheader()
        w.writerow(row)


def main():
    print("E-BDL2 discovery loop — SKELETON (stages 1-3 wired, 4-5 pending)")
    for kern in ("chase", "hashjoin", "bfs"):
        print(f"[{kern}] expect={EXPECTED[kern]} — scan/transform/verify are "
              "driver-gated; benchmark+decide land in rung 3")
    return 0


if __name__ == "__main__":
    sys.exit(main())
