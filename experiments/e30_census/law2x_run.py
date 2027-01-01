#!/usr/bin/env python3
"""
law2x_run.py — driver for the e-law2x independent Law-2-exception re-test.

Protocol (x3_pinned_rerun.md addendum + d11-auto4 P3):
  - every measurement is one `taskpolicy -c utility e_law2x run <k> <arm> 9 <sink>`
    process (2 untimed warm reps + 9 timed reps inside);
  - TWO full sweeps over the 10 cells, each sweep in a seeded-shuffled order,
    so every cell is measured at two separated times (built-in drift check);
  - loadavg recorded per launch; CPU-time is the primary metric because the
    machine is not guaranteed quiet (x3 addendum rule 3);
  - fail-closed: expected sinks come from a fresh `verify` run; any process
    exit != 0 or sink_ok mismatch aborts the sweep and marks the cell failed
    (no post-failure data is used).
"""

import csv, os, random, subprocess, sys, time

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
BIN = os.path.join(os.path.dirname(HERE), "benchmarks", "e_law2x")
TRACE = os.path.join(REPO, "phase5", "raw", "e_law2x_trace.csv")

KS = [1, 4, 8, 16, 32]
ARMS = ["off", "on"]
REPS = 9
SWEEPS = 2
SHUFFLE_SEED = 20270102


def loadavg():
    a = os.getloadavg()
    return "%.2f/%.2f/%.2f" % a


def run_verify():
    out = subprocess.run([BIN, "verify"], capture_output=True, text=True)
    if out.returncode != 0 or "VERIFY PASS" not in out.stdout:
        print("VERIFY FAILED:\n" + out.stdout + out.stderr)
        sys.exit(1)
    sinks = {}
    for line in out.stdout.splitlines():
        if line.startswith("oracle "):
            toks = dict(kv.split("=", 1) for kv in line.split()[1:])
            sinks[(int(toks["k"]), "both")] = toks["sink"]
    print("verify: PASS; oracle sinks:",
          {k: v for (k, _), v in sorted(sinks.items())})
    return sinks


def run_cell(k, arm, expect_sink):
    cmd = ["taskpolicy", "-c", "utility", BIN, "run", str(k), arm, str(REPS), expect_sink]
    t0 = time.time()
    out = subprocess.run(cmd, capture_output=True, text=True)
    dur = time.time() - t0
    la = loadavg()
    if out.returncode != 0 or "sink_ok" not in out.stdout:
        print("CELL FAIL k=%d arm=%s rc=%d\n%s%s" % (k, arm, out.returncode, out.stdout, out.stderr))
        return None
    rep_lines = []
    for line in out.stdout.splitlines():
        if line.startswith("rep,"):
            _, idx, ns_cpu, ns_wall, sink = line.split(",")
            rep_lines.append((int(idx), float(ns_cpu), float(ns_wall), sink == expect_sink))
    ok = len(rep_lines) == REPS and all(r[3] for r in rep_lines)
    if not ok:
        print("CELL FAIL k=%d arm=%s: rep parse/verification problem" % (k, arm))
        return None
    print("sweep-run k=%-3d arm=%-3s med_cpu=%.2f ns/hop  load=%s  wall=%.1fs"
          % (k, arm, sorted(r[1] for r in rep_lines)[len(rep_lines)//2], la, dur))
    return la, rep_lines


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else "main"
    sinks = run_verify()
    rows = []
    hdr = ["ts_utc", "sweep", "cell_idx", "k", "arm", "reps", "loadavg",
           "ns_hop_cpu", "ns_hop_wall", "sink_ok"]
    if not os.path.exists(TRACE):
        with open(TRACE, "w", newline="") as f:
            csv.writer(f).writerow(hdr)
    rng = random.Random(SHUFFLE_SEED)
    if mode == "diag":
        sweep_start, sweeps = SWEEPS + 1, SWEEPS + 1
        arms = ["t-off", "t-on", "f1-off"]
    else:
        sweep_start, sweeps = 1, SWEEPS
        arms = ARMS
    for sweep in range(sweep_start, sweeps + 1):
        cells = [(k, arm) for k in KS for arm in arms]
        rng.shuffle(cells)
        print("sweep %d order: %s" % (sweep, " ".join("%d:%s" % c for c in cells)))
        for idx, (k, arm) in enumerate(cells):
            expect = sinks[(k, "both")]
            res = run_cell(k, arm, expect)
            if res is None:
                print("ABORT: fail-closed, discarding everything after the failed cell")
                sys.exit(2)
            la, reps = res
            with open(TRACE, "a", newline="") as f:
                w = csv.writer(f)
                for (ridx, ns_cpu, ns_wall, sok) in reps:
                    w.writerow([time.strftime("%Y-%m-%dT%H:%M:%S+00:00", time.gmtime()),
                                sweep, idx, k, arm, REPS, la,
                                "%.3f" % ns_cpu, "%.3f" % ns_wall, int(sok)])
    print("done -> %s" % TRACE)


if __name__ == "__main__":
    main()
