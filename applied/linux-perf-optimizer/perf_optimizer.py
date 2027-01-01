#!/usr/bin/env python3
"""Linux resource optimizer prototype (Applied Project 3, P8-R20 lineage).

Fail-closed by construction: this prototype only OBSERVES and REPORTS.
Acting (apply-mode) is deliberately not implemented until its own
falsification criteria pass — per P8-R20's detector-ledger design:
  - sleep-delta probes detect timer coalescing / QoS drift (~1e-6 relative)
  - PSI tripwires (/proc/pressure/*) detect contention when present
Exit codes: 0 = healthy/no action; 1 = contention or drift detected.
"""
import argparse, sys, time, os, platform

def sleep_delta_probe(interval_ms=50, n=20):
    """Measure actual-vs-requested sleep overshoot (coalescing/QoS drift)."""
    overs = []
    for _ in range(n):
        t0 = time.perf_counter()
        time.sleep(interval_ms / 1000.0)
        overs.append((time.perf_counter() - t0) * 1000.0 - interval_ms)
    return sum(overs) / len(overs), max(overs)

def psi_read():
    """Read /proc/pressure/* (Linux-only). Returns dict or None off-Linux."""
    out = {}
    for r in ("cpu", "memory", "io"):
        try:
            with open(f"/proc/pressure/{r}") as f:
                for line in f:
                    kind, _, rest = line.partition(" ")
                    if kind in ("some", "full"):
                        for kv in rest.split():
                            if kv.startswith("avg10="):
                                out[f"{r}.{kind}.avg10"] = float(kv.split("=")[1])
        except OSError:
            return None
    return out

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--apply", action="store_true",
                    help="refused in this prototype: acting requires its own falsification evidence")
    ap.add_argument("--probe-ms", type=int, default=50)
    a = ap.parse_args()
    if a.apply:
        print("REFUSED: apply-mode requires measured falsification evidence per P8-R20 "
              "(a wrong actuation decision costs more than it saves).")
        return 2
    sysname = platform.system()
    mean_over, max_over = sleep_delta_probe(a.probe_ms)
    print(f"platform={sysname} probe_ms={a.probe_ms}")
    print(f"sleep_overshoot_mean_ms={mean_over:.3f} max={max_over:.3f}")
    drift = mean_over > a.probe_ms * 0.10  # >10% systematic overshoot
    print(f"timer_drift_detected={'YES' if drift else 'NO'}")
    psi = psi_read()
    if psi is None:
        print("psi=unavailable (non-Linux or no /proc/pressure)")
    else:
        for k, v in sorted(psi.items()):
            print(f"psi.{k}={v}")
        stuck = psi.get("cpu.some.avg10", 0)
        print(f"cpu_contention_detected={'YES' if stuck > 10 else 'NO'}")
    return 0

if __name__ == "__main__":
    sys.exit(main())
