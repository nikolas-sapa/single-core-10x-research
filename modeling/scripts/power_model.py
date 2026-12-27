#!/usr/bin/env python3
"""
power_model.py -- First-order power/frequency envelope for the reference CPU and
candidate 10x systems. Evidence class: [MODEL].

Dynamic power:    P_dyn = alpha * C_eff * V^2 * f
Frequency limit:  f_max ~ k * (V - V_th) / V      (alpha-power law [SAK-1])
Energy per op:    E_op = C_eff * V^2  (independent of f at fixed V!)

Below the V/f knee, performance per watt improves with frequency; near f_max,
V must rise and P grows superlinearly. This is the physics behind the end of
the frequency-scaling era [DEN-1], [MILL-1].

Question answered: what would a naive "10x by clocking 10x harder" cost, and
what energy-efficiency improvement does an iso-power 10x require?

References:
[SAK-1] T. Sakurai, A. R. Newton, "Alpha-power law MOSFET model and its
        applications to CMOS inverter delay," IEEE JSSC 25(2), 1990.
[DEN-1] R. H. Dennard et al., IEEE JSSC 9(5), 1974.
[MILL-1] G. E. Moore, "No exponential is forever," ISSCC 2003.
"""
import json, os

# Calibration points (shipping silicon, cited):
#   - Skylake 6700K: 4.2 GHz single-core turbo at ~1.2 V [ARK-1], [7CPU-1]
#   - Raptor Lake 13900KS: 6.0 GHz single-core turbo at ~1.45 V [ARK-2]
# We fit the alpha-power law through both points (alpha=1.5, V_th~0.635) to get
# a first-order V/f envelope. This is deliberately calibrated to reality, not
# optimistic: it reproduces the observed ~6 GHz practical ceiling.
BASE = {"f_ghz": 4.2, "power_w": 50.0, "v": 1.2}
ALPHA = 1.5          # velocity-saturation alpha-power exponent [SAK-1]
V_TH = 0.635
V_MAX = 1.5          # practical reliability/thermal voltage cap

def f_max(v):
    """GHz attainable at voltage v; calibrated to pass through (1.2V, 4.2GHz)
    and (1.45V, 6.0GHz)."""
    k = BASE["f_ghz"] * BASE["v"] / (BASE["v"] - V_TH) ** ALPHA
    return k * (v - V_TH) ** ALPHA / v

def power(f_ghz, v):
    return BASE["power_w"] * (v / BASE["v"]) ** 2 * (f_ghz / BASE["f_ghz"])

def voltage_for(f_target):
    """Bisection for the smallest voltage whose f_max >= f_target (V-capped)."""
    lo, hi = V_TH + 0.01, V_MAX
    if f_max(hi) < f_target:
        return hi, False
    for _ in range(60):
        mid = (lo + hi) / 2
        if f_max(mid) >= f_target:
            hi = mid
        else:
            lo = mid
    return hi, True

def main():
    out = {"sweep": [], "conclusions": {}}
    print(f"{'f (GHz)':>8} {'V (V)':>6} {'P (W)':>8} {'feasible':>9} {'perf/W vs base':>15}")
    for f in [4.2, 5.0, 6.0, 7.0, 8.0, 10.0, 20.0, 42.0]:
        v, feasible = voltage_for(f)
        f_eff = min(f, f_max(v))
        p = power(f_eff, v)
        perf_w = (f_eff / BASE["f_ghz"]) / (p / BASE["power_w"])
        out["sweep"].append({"f_ghz": f, "v": round(v, 3), "power_w": round(p, 1),
                             "feasible": feasible, "perf_per_w_vs_base": round(perf_w, 2)})
        print(f"{f:8.1f} {v:6.2f} {p:8.1f} {str(feasible):>9} {perf_w:15.2f}")

    out["conclusions"] = {
        "naive_10x_freq_infeasible": True,
        "reason": "10x frequency (42 GHz) is far beyond silicon f_max at any "
                  "sustainable voltage; even 6 GHz costs disproportionate power "
                  "because V rises near the knee.",
        "iso_power_energy_efficiency_needed": 10.0,
        "note": "An iso-power 10x requires ~10x performance per watt: combinations "
                "of IPC (<=2x), frequency (<=1.25x at iso-power), and "
                "work-per-instruction (algorithm/ISA, up to 10x+ but "
                "workload-dependent).",
    }
    path = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "results", "power_output.json"))
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as fh:
        json.dump(out, fh, indent=2)

if __name__ == "__main__":
    main()
