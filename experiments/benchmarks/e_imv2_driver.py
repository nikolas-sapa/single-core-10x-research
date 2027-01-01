#!/usr/bin/env python3
"""e_imv2 driver — E-IMV2 (Phase 7).

Runs the e_imv2 harness under `taskpolicy -c utility` (D8/EV-1 clamp),
records loadavg per launch, tees all output to a phase7/raw CSV.
Fail-closed: any sink_fail / nonzero harness exit aborts the driver with a
nonzero exit before later runs are launched.

usage: e_imv2_driver.py <out.csv> <spec> [<spec> ...]
  spec = size,reps_warm,reps_cold,seed,label  e.g.  32,9,9,88172645463325252,primary
"""
import subprocess, sys, time, re

REPO = "/Users/nikolassapalidis/single-core-10x-research"
BIN = f"{REPO}/experiments/benchmarks/e_imv2"

def loadavg():
    out = subprocess.run(["sysctl", "-n", "vm.loadavg"], capture_output=True, text=True)
    m = re.findall(r"[\d.]+", out.stdout)
    return " ".join(m[:3])  # 1/5/15 min

def main():
    out_path = sys.argv[1]
    specs = sys.argv[2:]
    log = open(out_path, "a")
    ok_all = True
    for spec in specs:
        size, rw, rc, seed, label = spec.split(",")
        la = loadavg()
        hdr = (f"# launch e_imv2 size={size} rw={rw} rc={rc} seed={seed} "
               f"label={label} date={time.strftime('%Y-%m-%dT%H:%M:%S')} "
               f"loadavg(1/5/15)={la} qos=utility")
        print(hdr)
        log.write(hdr + "\n"); log.flush()
        # verify first for this seed -> expected sink/hits
        v = subprocess.run(["taskpolicy", "-c", "utility", BIN, "verify", size, seed],
                           capture_output=True, text=True)
        log.write(v.stdout); log.flush()
        if v.returncode != 0:
            print(f"VERIFY FAILED rc={v.returncode}"); ok_all = False; break
        es = eh = None
        for line in v.stdout.splitlines():
            if line.startswith("VERIFY PASS"):
                for tok in line.split():
                    if tok.startswith("expected_sink="): es = tok.split("=")[1]
                    if tok.startswith("expected_hits="): eh = tok.split("=")[1]
        if es is None:
            print("no expected sink parsed"); ok_all = False; break
        ks = "1,4,8,16" if size == "32" else "1,8"
        cmd = ["taskpolicy", "-c", "utility", BIN, "run", size, rw, rc,
               es, eh, seed, ks]
        t0 = time.time()
        p = subprocess.run(cmd, capture_output=True, text=True)
        dt = time.time() - t0
        log.write(p.stdout); log.flush()
        if p.returncode != 0:
            print(f"RUN FAILED rc={p.returncode} after {dt:.0f}s")
            print(p.stderr[-2000:])
            log.write(p.stderr); log.flush()
            ok_all = False; break
        la2 = loadavg()
        tail = f"# run done label={label} wall_s={dt:.0f} loadavg_after={la2}"
        print(tail); log.write(tail + "\n"); log.flush()
    log.close()
    sys.exit(0 if ok_all else 1)

if __name__ == "__main__":
    main()
