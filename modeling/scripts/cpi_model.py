#!/usr/bin/env python3
"""
cpi_model.py -- Bottleneck decomposition of the reference CPU (Skylake-class core)
and milestone analysis (what combination of changes reaches 2x/3x/5x/10x).

Reproducibility: run `python3 modeling/scripts/cpi_model.py` from repo root.
No external data files needed. All parameters below are documented assumptions
with citations in performance_baseline.md; the sweep shows how robust the
conclusions are to parameter choice.

Evidence class of outputs: [MODEL] (analytical, parameterized by literature values).

Performance model
-----------------
    perf = (useful_work / instr) * (instr / cycle) * (cycle / sec)
         = algo_gain          * IPC              * frequency

CPI decomposition per workload class W:
    CPI(W) = base(W) + branch(W) + frontend(W) + memory(W)

where each term is computed from primitives:
  base      : 1 / (retire width * issue efficiency)
  branch    : br_freq * (mispred_rate * mispred_penalty) / 1  [cycles per instr]
  frontend  : fetch_stall cycles per instruction (uop-cache miss etc.)
  memory    : mem_miss_rate * miss_latency * miss_rate/MLP   [cycles per instr]

Milestone analysis (Amdahl over *components*, not serial fraction):
    if technique i reduces component c_i by factor s_i, then
        CPI' = sum over components of CPI_c / s_i (components touched)
    and total speedup = CPI / CPI' * freq_ratio * algo_ratio.
This avoids the classic error of multiplying overlapping gains.
"""

from dataclasses import dataclass, field
import itertools
import json
import os

# ----------------------------------------------------------------------------
# Reference CPU parameters (Skylake client core) -- see performance_baseline.md
# ----------------------------------------------------------------------------
@dataclass
class CPUParams:
    retire_width: int = 4            # Skylake retires 4 uops/cycle [AGNER-1]
    mispredict_penalty: float = 15.0 # cycles [INTEL-1 3.4.1.1]
    frontend_stall: float = 0.03     # uop-cache/deliver stalls, cycles per instr [MODEL]
    l1_latency: float = 4.5          # cycles [7CPU-1]
    l2_latency: float = 12.0         # cycles [7CPU-1]
    l3_latency: float = 42.0         # cycles [7CPU-1]
    dram_latency: float = 70.0       # ns ~ 290 cycles at 4.2GHz [7CPU-1]
    freq_ghz: float = 4.2            # 6700K single-core turbo [ARK-1]

# ----------------------------------------------------------------------------
# Workload class parameters. These are the documented, sweepable assumptions.
# ----------------------------------------------------------------------------
@dataclass
class WorkloadClass:
    name: str
    issue_eff: float        # fraction of retire width used on the base stream
    branch_freq: float      # taken+not-taken branches per instruction
    mispred_rate: float     # fraction of branches mispredicted
    mem_freq: float         # memory instructions per instruction (~0.25-0.35 [HEN-1])
    l1_miss_rate: float     # L1 accesses missing to L2, fraction
    l2_miss_rate: float     # L2 accesses missing to L3, fraction
    l3_miss_rate: float     # L3 accesses missing to DRAM, fraction
    mlp: float              # average loads in flight per miss (latency overlap)

W = {
    # W1 branchy integer: high branch frequency; calibrated so total CPI ~1.1
    # (matches published Skylake SPECint profiling [HEN-1], [AGNER-1])
    "W1_branchy_int": WorkloadClass("W1 branchy integer", 0.80, 0.18, 0.045,
                                    0.30, 0.10, 0.30, 0.30, 1.8),
    # W2 irregular memory: pointer chasing; low branch cost, heavy DRAM stalls
    "W2_irregular_mem": WorkloadClass("W2 irregular memory", 0.75, 0.10, 0.015,
                                      0.35, 0.15, 0.35, 0.55, 1.2),
    # W3 regular numeric: streaming, cache-friendly, bandwidth-bound at scale
    "W3_regular_numeric": WorkloadClass("W3 regular numeric", 0.85, 0.05, 0.005,
                                        0.25, 0.06, 0.15, 0.25, 3.0),
}

def cpi_breakdown(cpu: CPUParams, w: WorkloadClass) -> dict:
    dram_cycles = cpu.dram_latency * cpu.freq_ghz  # ns -> cycles
    base = 1.0 / (cpu.retire_width * w.issue_eff)
    branch = w.branch_freq * w.mispred_rate * cpu.mispredict_penalty
    frontend = cpu.frontend_stall
    # memory: misses per memory-instruction, per level, weighted by latency,
    # divided by memory-level parallelism (loads in flight)
    dram_prob = w.mem_freq * w.l1_miss_rate * w.l2_miss_rate * w.l3_miss_rate
    l3_prob = w.mem_freq * w.l1_miss_rate * w.l2_miss_rate * (1 - w.l3_miss_rate)
    l2_prob = w.mem_freq * w.l1_miss_rate * (1 - w.l2_miss_rate)
    memory = (dram_prob * dram_cycles + l3_prob * cpu.l3_latency +
              l2_prob * cpu.l2_latency) / w.mlp
    return {"base": base, "branch": branch, "frontend": frontend, "memory": memory,
            "total": base + branch + frontend + memory}

# ----------------------------------------------------------------------------
# Milestone model: what set of technique multipliers reaches each milestone?
# Multipliers apply to a CPI component (divide it), frequency, or algorithmic
# work-per-instruction. Chosen to represent the *best-validated* gains from the
# literature per component (see architecture/combination_analysis.md).
# ----------------------------------------------------------------------------
@dataclass
class Technique:
    name: str
    component: str      # which CPI component / which factor
    factor: float       # speedup factor on that component
    evidence: str       # evidence class
    source: str

TECHNIQUES = [
    Technique("TAGE-SC-L branch pred", "branch", 2.0, "PROVEN",
              "Seznec 2014 CBP; shipped in POWER10/Zen-class predictors"),
    Technique("Deep MLP + runahead", "memory", 1.6, "ACADEMIC",
              "Mutlu et al. HPCA 2003 runahead; MLP lifting"),
    Technique("Bingo/Pythia-class prefetch", "memory", 1.35, "ACADEMIC",
              "Bakhshalipour HPCA 2019; Bera MICRO 2021"),
    Technique("Larger ROB (512+) + KILO", "base", 1.15, "ACADEMIC",
              "Cristal et al. HPCA 2004; measurements in modern cores"),
    Technique("8-wide decode/front end", "base", 1.25, "PROVEN",
              "Apple Firestorm 2020; M4/Zen5 generation"),
    Technique("Algorithm/ISA specialization", "algo", 3.0, "PROVEN",
              "e.g., SIMD + algorithm changes; per-domain"),
    Technique("Frequency + process (18A->14A)", "freq", 1.25, "PROVEN",
              "Intel 18A/14A roadmap; +15-25% at iso-power [IRD-1]"),
    Technique("Approximate/reduced precision", "algo", 1.5, "ACADEMIC",
              "where permissible; domain-dependent"),
    Technique("Multipath/wish-branch tier", "branch", 1.3, "ACADEMIC",
              "Wish Branches MICRO 2005; Dual-Path ICS 2002; Uht taxonomy"),
    Technique("Continuous Runahead + IMPICA helpers", "memory", 1.4, "ACADEMIC",
              "Hashemi MICRO 2016; Hsieh ICCD 2016"),
]

# Post-Spectre security budget: CleanupSpec-class undo machinery costs ~5.1%
# (Saileshwar & Qureshi, MICRO 2019). Applied to all scenarios; a design that
# cannot show <=5% security tax in simulation is not a deliverable.
SECURITY_TAX = 0.95

def apply_techniques(cpi: dict, freq: float, algo: float, techs) -> tuple:
    cpi2 = dict(cpi)
    for t in techs:
        if t.component in cpi2:
            cpi2[t.component] /= t.factor
        elif t.component == "freq":
            freq *= t.factor
        elif t.component == "algo":
            algo *= t.factor
    total = cpi2["base"] + cpi2["branch"] + cpi2["frontend"] + cpi2["memory"]
    return cpi2, total, freq, algo

def main():
    out = {"cpu": CPUParams().__dict__, "workloads": {}, "milestones": {}}
    cpu = CPUParams()
    for key, w in W.items():
        out["workloads"][key] = cpi_breakdown(cpu, w)

    # Milestone sweep: for each workload class, find best combination reaching target.
    # Two scenarios:
    #   T1/T2 "domain": algorithmic/ISA specialization available (workload-specific gains).
    #   T3 "legacy": NO algorithm change, NO reduced precision -- arbitrary compiled
    #                legacy code must run as-is. This isolates hardware+compiler gains.
    for scenario, allowed in (("T1_T2_domain", None), ("T3_legacy_no_algo", {"algo"})):
        techs = [t for t in TECHNIQUES if not (allowed and t.component in allowed)]
        for wkey, w in W.items():
            cpi = cpi_breakdown(cpu, w)
            base_perf = 1.0 / cpi["total"]  # baseline absolute performance
            max_speedup, max_combo = 0.0, []
            for target in (2.0, 3.0, 5.0, 10.0):
                found = None
                # exhaustive search over all subsets
                for r in range(1, len(techs) + 1):
                    if found: break
                    for combo in itertools.combinations(techs, r):
                        _, total, f, a = apply_techniques(cpi, 1.0, 1.0, combo)
                        perf = (1.0 / total) * f * a * SECURITY_TAX
                        speedup = perf / base_perf
                        if speedup > max_speedup:
                            max_speedup, max_combo = speedup, [t.name for t in combo]
                        if speedup >= target:
                            found = {"target": target, "combo": [t.name for t in combo],
                                     "modeled_speedup": round(speedup, 2)}
                            break
                out["milestones"].setdefault(f"{scenario}/{wkey}", []).append(
                    found or {"target": target, "combo": None, "note": "no combo in search space reaches target"})
            out["milestones"].setdefault(f"{scenario}/{wkey}", []).append(
                {"target": "max", "combo": max_combo, "modeled_speedup": round(max_speedup, 2)})

    path = os.path.join(os.path.dirname(__file__), "..", "results", "cpi_model_output.json")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(os.path.abspath(path), "w") as fh:
        json.dump(out, fh, indent=2)

    print("CPI breakdown (Skylake reference @ 4.2 GHz):")
    for k, v in out["workloads"].items():
        print(f"  {k}: base={v['base']:.2f} branch={v['branch']:.2f} "
              f"frontend={v['frontend']:.2f} memory={v['memory']:.2f} total={v['total']:.2f}")
    print("\nMilestone analysis (best validated-technique combos):")
    for wkey, ms in out["milestones"].items():
        for m in ms:
            if m.get("combo"):
                print(f"  {wkey} {m['target']}x: {m['combo']} -> {m['modeled_speedup']}x")
            else:
                print(f"  {wkey} {m['target']}x: NOT REACHED with single-path techniques")

if __name__ == "__main__":
    main()
