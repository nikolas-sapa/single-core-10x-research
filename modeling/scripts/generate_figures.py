#!/usr/bin/env python3
"""
generate_figures.py -- Reproduces every chart in figures/ from the model outputs
in modeling/results/ plus the cited constant data documented in
performance_baseline.md. Single source of truth for chart data.

Run from repo root: python3 modeling/scripts/generate_figures.py
"""
import json, os
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
RES = os.path.join(ROOT, "modeling", "results")
FIG = os.path.join(ROOT, "figures")

def load(name):
    with open(os.path.join(RES, name)) as fh:
        return json.load(fh)

def save(fig, subdir, name):
    d = os.path.join(FIG, subdir)
    os.makedirs(d, exist_ok=True)
    fig.savefig(os.path.join(d, name), dpi=160, bbox_inches="tight")
    plt.close(fig)
    print("wrote", subdir + "/" + name)

# ---------------------------------------------------------------- 1. CPI breakdown
def fig_cpi_breakdown():
    data = load("cpi_model_output.json")["workloads"]
    comps = ["base", "branch", "frontend", "memory"]
    labels = {"base": "Base execution", "branch": "Branch mispredicts",
              "frontend": "Front-end", "memory": "Memory stalls"}
    colors = ["#4c72b0", "#dd8452", "#55a868", "#c44e52"]
    names = list(data.keys())
    vals = np.array([[data[n][c] for c in comps] for n in names])
    fig, ax = plt.subplots(figsize=(8, 4.5))
    bottom = np.zeros(len(names))
    for i, c in enumerate(comps):
        ax.barh(names, vals[:, i], left=bottom, color=colors[i], label=labels[c])
        bottom += vals[:, i]
    for i, n in enumerate(names):
        ax.text(bottom[i] + 0.04, i, f"{bottom[i]:.2f} CPI", va="center")
    ax.set_xlabel("Cycles per instruction (Skylake reference, 4.2 GHz)")
    ax.set_title("Where cycles go: CPI decomposition by workload class\n"
                 "[MODEL] - analytical, parameters cited in performance_baseline.md")
    ax.legend(loc="lower right")
    save(fig, "bottleneck_analysis", "cpi_breakdown_by_workload.png")

# ---------------------------------------------------------------- 2. memory wall
def fig_memory_hierarchy():
    levels = ["L1 (32KB)", "L2 (256KB)", "L3 (8MB)", "DRAM"]
    cycles = [4.5, 12, 42, 294]
    fig, ax = plt.subplots(figsize=(7, 4))
    bars = ax.bar(levels, cycles, color=["#4c72b0"]*3 + ["#c44e52"])
    for b, c in zip(bars, cycles):
        ax.text(b.get_x() + b.get_width()/2, c * 1.05, f"{c:.0f} cyc", ha="center")
    ax.set_yscale("log")
    ax.set_ylabel("Latency (cycles, log scale)")
    ax.set_title("Memory hierarchy latency, Skylake reference core\n"
                 "measured values [7CPU-1]; DRAM ~70 ns @ 4.2 GHz")
    save(fig, "bottleneck_analysis", "memory_hierarchy_latency.png")

# ---------------------------------------------------------------- 3. roofline
def fig_roofline():
    data = load("roofline_output.json")
    fig, ax = plt.subplots(figsize=(8, 5))
    for s in data["systems"]:
        ais = [p["ai"] for p in data["points"] if p["system"] == s["name"]]
        gfs = [p["gflops"] for p in data["points"] if p["system"] == s["name"]]
        ax.plot(ais, gfs, "o-", label=s["name"])
    ax.set_xscale("log"); ax.set_yscale("log")
    ax.set_xlabel("Arithmetic intensity (FLOP/byte)")
    ax.set_ylabel("Attainable GFLOP/s (single core)")
    ax.set_title("Roofline: reference vs candidate systems [MODEL]\n"
                 "W2-class points are latency-bound; classic roofline understates them")
    ax.legend(fontsize=8)
    ax.grid(True, which="both", alpha=0.3)
    save(fig, "performance_charts", "roofline_candidates.png")

# ---------------------------------------------------------------- 4. freq vs perf/W
def fig_freq_power():
    data = load("power_output.json")["sweep"]
    f = [d["f_ghz"] for d in data]
    pw = [d["perf_per_w_vs_base"] for d in data]
    feas = [d["feasible"] for d in data]
    fig, ax = plt.subplots(figsize=(7, 4.2))
    ax.plot(f, pw, "o-")
    ax.axvline(4.2, ls="--", c="gray"); ax.text(4.25, 0.9, "baseline 4.2 GHz")
    ax.axvline(6.0, ls=":", c="gray"); ax.text(6.05, 0.75, "shipping ceiling 6.0 GHz\n(13900KS) [ARK-2]")
    for x, y, ok in zip(f, pw, feas):
        if not ok:
            ax.annotate("V-capped (infeasible)", (x, y), fontsize=8, rotation=45)
    ax.set_xlabel("Frequency (GHz)")
    ax.set_ylabel("Performance/W relative to baseline")
    ax.set_title("Frequency scaling hits an energy wall [MODEL]\n"
                 "alpha-power-law envelope calibrated to 4.2GHz/1.2V and 6.0GHz/1.45V shipping data")
    ax.grid(alpha=0.3)
    save(fig, "performance_charts", "frequency_vs_perf_per_watt.png")

# ---------------------------------------------------------------- 5. technique gains
def fig_technique_gains():
    data = load("combination_output.json")["opportunity_matrix"]
    ev_color = {"PROVEN": "#4c72b0", "ACADEMIC": "#55a868"}
    data = sorted(data, key=lambda r: r["solo_gain"])
    fig, ax = plt.subplots(figsize=(9, 5))
    ys = np.arange(len(data))
    ax.barh(ys, [r["solo_gain"] for r in data],
            color=[ev_color.get(r["evidence"], "#ccb974") for r in data])
    ax.set_yticks(ys)
    ax.set_yticklabels([f"{r['technique']}  [{r['evidence']}]" for r in data], fontsize=8)
    ax.axvline(1.0, c="k", lw=0.8)
    ax.set_xlabel("Estimated solo gain on attacked component (x)")
    ax.set_title("Optimization techniques: best-validated solo gains\n"
                 "blue=proven, green=academic, olive=other (see technique files)")
    save(fig, "optimization_comparisons", "technique_gains_by_evidence.png")

# ---------------------------------------------------------------- 6. milestone ladder
def fig_milestones():
    data = load("cpi_model_output.json")["milestones"]
    scenarios = [("T1_T2_domain", "with algorithmic freedom"),
                 ("T3_legacy_no_algo", "legacy code (hw/sw-transparent only)")]
    workloads = [("W1_branchy_int", "W1 branchy int"),
                 ("W2_irregular_mem", "W2 irregular mem"),
                 ("W3_regular_numeric", "W3 regular numeric")]
    # max modeled speedup = the entry with target == "max"
    fig, ax = plt.subplots(figsize=(8, 4.8))
    width = 0.36
    for si, (scen, label) in enumerate(scenarios):
        vals = []
        for wkey, _ in workloads:
            entry = next(m for m in data[f"{scen}/{wkey}"] if m["target"] == "max")
            vals.append(entry["modeled_speedup"])
        xs = np.arange(len(workloads)) + (si - 0.5) * width
        bars = ax.bar(xs, vals, width=width, label=label)
        for b, v in zip(bars, vals):
            ax.text(b.get_x() + b.get_width()/2, v + 0.15, f"{v:.1f}x", ha="center", fontsize=9)
    ax.axhline(10, ls="--", c="#c44e52")
    ax.text(-0.4, 10.25, "10x target", color="#c44e52", fontsize=9)
    ax.axhline(2, ls=":", c="gray")
    ax.text(-0.4, 2.2, "2x", color="gray", fontsize=9)
    ax.set_xticks(np.arange(len(workloads)))
    ax.set_xticklabels([w[1] for w in workloads])
    ax.set_ylabel("Max modeled speedup, best validated techniques")
    ax.set_title("Ceiling of currently-validated techniques [MODEL]\n"
                 "with vs without algorithmic freedom (exhaustive combo search)")
    ax.legend(fontsize=9)
    save(fig, "optimization_comparisons", "milestone_ladder.png")

# ---------------------------------------------------------------- 7. pipeline diagram
def fig_pipeline_diagram():
    fig, ax = plt.subplots(figsize=(11, 4.5))
    ax.axis("off")

    def box(x, y, w, h, label, color="#d9e7f5", fs=8):
        r = plt.Rectangle((x, y), w, h, fc=color, ec="#333")
        ax.add_patch(r)
        ax.text(x + w/2, y + h/2, label, ha="center", va="center", fontsize=fs)

    # baseline
    ax.text(0.5, 5.2, "Baseline (Skylake-class): 4-5 wide, 224-entry ROB", fontsize=10, weight="bold")
    y0 = 4.4
    for i, (x, w, l) in enumerate([(0.5, 2.2, "Fetch + branch pred\n(4-wide)"),
                                   (3.0, 1.6, "Decode + uop cache"),
                                   (4.9, 2.4, "Rename + sched\n(224 ROB)"),
                                   (7.6, 2.0, "Exec: 4-5 ports"),
                                   (9.9, 1.6, "Mem: 72L/56S")]):
        box(x, y0, w, 0.7, l)

    # proposed
    ax.text(0.5, 3.2, "Proposed 10x hybrid (Radical): wide OoO shell + spatial loop engine + near-memory helpers",
            fontsize=10, weight="bold")
    y1 = 2.3
    box(0.5, y1, 2.2, 0.7, "Fetch + TAGE-SC-L\n(8-10 wide)", "#f5dddc")
    box(3.0, y1, 1.6, 0.7, "Decode + fuse", "#f5dddc")
    box(4.9, y1, 2.4, 0.7, "Rename + sched\n(600-1000 ROB)", "#f5dddc")
    box(7.6, y1, 2.0, 0.7, "Exec clusters\n(scalar+vector)", "#f5dddc")
    box(9.9, y1, 1.6, 0.7, "LLC + in-cache\ncompute", "#f5dddc")
    box(3.0, 1.2, 2.4, 0.7, "CGRA/DFG loop engine\n(hot loops)", "#e8f5dd")
    box(7.6, 1.2, 2.0, 0.7, "Near-mem helpers\n(gather/scatter)", "#e8f5dd")
    box(11.7, 1.2, 1.6, 0.7, "On-package DRAM\n(+PIM)", "#fff2cc")
    ax.annotate("", xy=(4.2, 1.9), xytext=(3.8, 2.3), arrowprops=dict(arrowstyle="->"))
    ax.annotate("", xy=(8.6, 1.9), xytext=(8.6, 2.3), arrowprops=dict(arrowstyle="->"))
    ax.annotate("", xy=(11.9, 1.9), xytext=(10.9, 1.2), arrowprops=dict(arrowstyle="->"))
    ax.set_xlim(0, 13.5); ax.set_ylim(0.8, 5.6)
    save(fig, "architecture_diagrams", "baseline_vs_proposed.png")

# ---------------------------------------------------------------- 8. roadmap gantt-ish
def fig_roadmap():
    phases = [
        ("Software ceiling study (E1-E5)", 0, 2, "PROVEN-method"),
        ("ChampSim/gem5 validation of core-side W2 gains", 1, 4, "SIMULATED"),
        ("CGRA/DFG loop-engine prototype (FPGA/RTL)", 3, 9, "ACADEMIC"),
        ("Near-memory helper study + PIM integration plan", 2, 6, "ACADEMIC"),
        ("Latency-tolerant ISA extension design + LLVM", 4, 10, "THEORETICAL"),
        ("Full hybrid proposal RTL + floorplan", 8, 14, "MODEL"),
    ]
    fig, ax = plt.subplots(figsize=(9, 4))
    colors = {"PROVEN-method": "#4c72b0", "SIMULATED": "#55a868",
              "ACADEMIC": "#dd8452", "THEORETICAL": "#c44e52", "MODEL": "#8172b2"}
    for i, (name, start, end, cls) in enumerate(phases):
        ax.barh(i, end - start, left=start, color=colors[cls], label=cls)
        ax.text(end + 0.1, i, name, va="center", fontsize=8)
    ax.set_yticks([]); ax.set_xlabel("Quarters from project start (indicative)")
    ax.set_title("Indicative research roadmap toward 10x (see roadmap/)")
    handles, labels = ax.get_legend_handles_labels()
    uniq = dict(zip(labels, handles))
    ax.legend(uniq.values(), uniq.keys(), fontsize=8, loc="lower right")
    ax.set_xlim(0, 22)
    save(fig, "performance_charts", "roadmap_overview.png")

# ---------------------------------------------------------------- 9. dependency diagram
def fig_dependencies():
    fig, ax = plt.subplots(figsize=(8, 5.5))
    ax.axis("off")
    nodes = {
        "TAGE-SC-L BP": (2, 4.2), "8-10 wide front end": (5, 4.2),
        "600-1000 ROB": (8, 4.2), "Runahead": (2, 2.8),
        "RL prefetch": (5, 2.8), "Near-mem helpers": (8, 2.8),
        "On-core CGRA": (5, 1.4), "ISA ext pack": (2, 1.4),
        "3D-stacked mem": (8, 1.4), "10x target": (5, 0.3),
    }
    edges = [("TAGE-SC-L BP", "8-10 wide front end"), ("8-10 wide front end", "600-1000 ROB"),
             ("600-1000 ROB", "Runahead"), ("Runahead", "RL prefetch"),
             ("RL prefetch", "Near-mem helpers"), ("8-10 wide front end", "On-core CGRA"),
             ("ISA ext pack", "On-core CGRA"), ("Near-mem helpers", "3D-stacked mem")]
    for a, b in edges:
        ax.annotate("", xy=nodes[b], xytext=nodes[a],
                    arrowprops=dict(arrowstyle="->", color="#888"))
    for name, (x, y) in nodes.items():
        color = "#c44e52" if name == "10x target" else "#d9e7f5"
        ax.add_patch(plt.Rectangle((x-1.3, y-0.25), 2.6, 0.5, fc=color, ec="#333"))
        ax.text(x, y, name, ha="center", va="center", fontsize=8)
    ax.set_xlim(0, 10); ax.set_ylim(0, 5)
    ax.set_title("Optimization dependency graph: prerequisites flow downward [MODEL]")
    save(fig, "architecture_diagrams", "optimization_dependencies.png")

if __name__ == "__main__":
    fig_cpi_breakdown()
    fig_memory_hierarchy()
    fig_roofline()
    fig_freq_power()
    fig_technique_gains()
    fig_milestones()
    fig_pipeline_diagram()
    fig_roadmap()
    fig_dependencies()
    print("all figures generated")
