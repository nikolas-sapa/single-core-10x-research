#!/usr/bin/env python3
"""
ev2s_run.py — driver for E-EV2S, the EV-2 software substitute (delay-injection
slack probe, D11F-3).  Mirrors law2x_run.py's protocol:

  - every measurement is one `taskpolicy -c utility e_ev2s run ...` process
    (2 untimed warm reps + 9 timed reps inside);
  - TWO full sweeps over the 10 primary cells (k=32 × arm × P ∈ {0,2,4,8,16}),
    each sweep in a seeded-shuffled order (two time-separated measurements of
    every cell = built-in drift check);
  - then ONE DIAG sweep (k=16 × arm × P grid, + the DRAM-pad MSHR-pressure
    variant at k ∈ {32,16} × arm) — labeled DIAG, never merged into the
    primary verdict;
  - calibration (cal / calb) in its own pass, its own CSV;
  - loadavg recorded per launch; CPU-time is the primary metric (machine not
    quiet — x3_pinned_rerun.md addendum rule 3);
  - fail-closed: expected sinks come from a fresh `verify` run; any process
    exit != 0 or sink mismatch aborts the sweep (no post-failure data used).

Raw outputs (phase7/raw/):
  e_ev2s_trace.csv        primary k=32 grid
  e_ev2s_diag_trace.csv   k=16 grid + DRAM-pad variant
  e_ev2s_calibration.csv  cal (serial) + calb (batched) pad latency
"""

import csv, os, random, subprocess, sys, time

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
BIN = os.path.join(os.path.dirname(HERE), "benchmarks", "e_ev2s")
RAW = os.path.join(REPO, "phase7", "raw")
TRACE = os.path.join(RAW, "e_ev2s_trace.csv")
DTRACE = os.path.join(RAW, "e_ev2s_diag_trace.csv")
CTRACE = os.path.join(RAW, "e_ev2s_calibration.csv")

KS_PRIMARY = [32]
KS_DIAG = [16]
PS = [0, 2, 4, 8, 16]
ARMS = ["off", "on"]
REPS = 9
SWEEPS = 2
SHUFFLE_SEED = 20270101


def loadavg():
    a = os.getloadavg()
    return "%.2f/%.2f/%.2f" % a


def ts():
    return time.strftime("%Y-%m-%dT%H:%M:%S+00:00", time.gmtime())


def run_verify():
    out = subprocess.run([BIN, "verify"], capture_output=True, text=True)
    if out.returncode != 0 or "VERIFY PASS" not in out.stdout:
        print("VERIFY FAILED:\n" + out.stdout + out.stderr)
        sys.exit(1)
    sinks, padsinks = {}, {}
    dram = {}
    for line in out.stdout.splitlines():
        if line.startswith("oracle k="):
            toks = dict(kv.split("=", 1) for kv in line.split()[1:])
            k = int(toks["k"])
            if "P=" in line:
                key = (k, int(toks["P"]))
                sinks[key] = toks["sink"]
                padsinks[key] = toks["padsink"]
            elif "arm=dram" in line:
                dram[k] = (toks["sink"], toks["padsink"])
    print("verify: PASS; %d pad-grid oracle cells; dram sinks for k=%s"
          % (len(sinks), sorted(dram)))
    return sinks, padsinks, dram


def run_cmd(cmd, expect_pair, label, trace, hdr_check):
    """Run one taskpolicy process; on success append rep rows to trace."""
    full = ["taskpolicy", "-c", "utility"] + cmd
    t0 = time.time()
    out = subprocess.run(full, capture_output=True, text=True)
    dur = time.time() - t0
    la = loadavg()
    if out.returncode != 0 or "sink_ok" not in out.stdout:
        print("CELL FAIL %s rc=%d\n%s%s" % (label, out.returncode, out.stdout, out.stderr))
        return None
    rep_lines = []
    for line in out.stdout.splitlines():
        if line.startswith("rep,"):
            f = line.split(",")
            # rep,<idx>,<ns_cpu>,<ns_wall>,<sink>,<padsink>
            ok = (f[4] == expect_pair[0] and f[5] == expect_pair[1])
            rep_lines.append((int(f[1]), float(f[2]), float(f[3]), ok))
    ok = len(rep_lines) == REPS and all(r[3] for r in rep_lines)
    if not ok:
        print("CELL FAIL %s: rep parse/verification problem" % label)
        return None
    med = sorted(r[1] for r in rep_lines)[len(rep_lines) // 2]
    print("run %-28s med_cpu=%.3f ns/hop  load=%s  wall=%.1fs" % (label, med, la, dur))
    with open(trace, "a", newline="") as f:
        w = csv.writer(f)
        for (ridx, ns_cpu, ns_wall, _sok) in rep_lines:
            w.writerow([ts(), label, REPS, la, "%.4f" % ns_cpu, "%.4f" % ns_wall, 1])
    return med


def init_trace(path, hdr):
    if not os.path.exists(path):
        with open(path, "w", newline="") as f:
            csv.writer(f).writerow(hdr)


def main():
    os.makedirs(RAW, exist_ok=True)
    sinks, padsinks, dram = run_verify()

    init_trace(TRACE, ["ts_utc", "cell", "reps", "loadavg", "ns_hop_cpu", "ns_hop_wall", "sink_ok"])
    init_trace(DTRACE, ["ts_utc", "cell", "reps", "loadavg", "ns_hop_cpu", "ns_hop_wall", "sink_ok"])
    init_trace(CTRACE, ["ts_utc", "mode", "P", "reps", "loadavg", "ns_padhop_cpu", "ns_padhop_wall"])

    # ---- calibration pass (defines the injected-latency axis) ----
    print("=== calibration ===")
    rng = random.Random(SHUFFLE_SEED)
    cal_cells = [("cal", P) for P in PS if P > 0] + [("calb", P) for P in PS if P > 0]
    rng.shuffle(cal_cells)
    for mode, P in cal_cells:
        cmd = [BIN, mode, str(P)] + (["9"] if mode == "cal" else ["32", "65536", "9"])
        out = subprocess.run(["taskpolicy", "-c", "utility"] + cmd,
                             capture_output=True, text=True)
        if out.returncode != 0 or "cal_ok" not in out.stdout:
            print("CAL FAIL %s P=%d\n%s%s" % (mode, P, out.stdout, out.stderr))
            sys.exit(2)
        for line in out.stdout.splitlines():
            if line.startswith("rep,"):
                f = line.split(",")
                with open(CTRACE, "a", newline="") as fo:
                    csv.writer(fo).writerow([ts(), mode, P, REPS, loadavg(), f[2], f[3]])
        meds = sorted(float(l.split(",")[2])
                      for l in out.stdout.splitlines() if l.startswith("rep,"))
        print("cal %-5s P=%-2d med=%.4f ns/padhop" % (mode, P, meds[len(meds) // 2]))

    # ---- primary sweeps: k=32, both arms, P grid ----
    print("=== primary sweeps (k=32) ===")
    for sweep in range(1, SWEEPS + 1):
        cells = [(k, arm, P) for k in KS_PRIMARY for arm in ARMS for P in PS]
        rng.shuffle(cells)
        print("sweep %d order: %s" % (sweep, " ".join("%d:%s:P%d" % c for c in cells)))
        for idx, (k, arm, P) in enumerate(cells):
            expect = (sinks[(k, P)], padsinks[(k, P)])
            med = run_cmd([BIN, "run", str(k), arm, str(P), str(REPS),
                           expect[0], expect[1]],
                          expect, "k=%d:%s:P%d" % (k, arm, P), TRACE, True)
            if med is None:
                print("ABORT: fail-closed, discarding everything after the failed cell")
                sys.exit(2)

    # ---- DIAG sweep: k=16 grid + DRAM-pad variant ----
    print("=== DIAG sweep (k=16 grid + DRAM-pad MSHR-pressure variant) ===")
    diag_cells = [("run", k, arm, P) for k in KS_DIAG for arm in ARMS for P in PS] + \
                 [("drampad", k, arm, None) for k in (32, 16) for arm in ARMS]
    rng.shuffle(diag_cells)
    for (mode, k, arm, P) in diag_cells:
        if mode == "run":
            expect = (sinks[(k, P)], padsinks[(k, P)])
            label = "DIAG k=%d:%s:P%d" % (k, arm, P)
            cmd = [BIN, "run", str(k), arm, str(P), str(REPS), expect[0], expect[1]]
        else:
            expect = dram[k]
            label = "DIAG drampad k=%d:%s" % (k, arm)
            cmd = [BIN, "drampad", str(k), arm, str(REPS), expect[0], expect[1]]
        med = run_cmd(cmd, expect, label, DTRACE, True)
        if med is None:
            print("ABORT: fail-closed in DIAG sweep")
            sys.exit(2)

    print("done -> %s, %s, %s" % (TRACE, DTRACE, CTRACE))


if __name__ == "__main__":
    main()
