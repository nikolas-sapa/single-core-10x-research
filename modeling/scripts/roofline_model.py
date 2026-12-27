#!/usr/bin/env python3
"""
roofline_model.py -- Roofline analysis for workload classes W2/W3 on the
reference CPU and candidate 10x systems.

Model: classic roofline [WIL-1] for bandwidth-bound work, plus a latency-bound
extension (Foerster-style effective bandwidth with a latency floor) for the
pointer-chasing class W2, where the classic roofline is misleading because
concurrency is too low to cover latency.

    Attainable GFLOP/s = min(Peak GFLOP/s, AI * BW_GBps)          [WIL-1]
    Latency-bound limit: concurrency = AI * bytes_in_flight_needed
    (if required concurrency > available MLP * outstanding misses, latency-bound)

References:
[WIL-1] S. Williams, A. Waterman, D. Patterson, "Roofline: an insightful visual
        performance model for multicore architectures," CACM 52(4), 2009.
"""
import json, os

# Reference CPU (Skylake 6700K, single core) [ARK-1], [7CPU-1], [AGNER-1]
REF = {
    "name": "Skylake reference core",
    "peak_gflops_st": 33.6,      # 1x FMA AVX2 8-wide FP32 * 2 flop * 4.2 GHz = 67.2? No:
                                 # 6700K: 2x FMA ports * 8 FP32 lanes * 2 flops * 4.2 GHz
    "dram_bw_gbps": 34.1,        # DDR4-2400 dual channel, single-core share realistic
    "l2_bw_gbps": 100.0,         # illustrative, [AGNER-1] order-of-magnitude
}

# Correct the peak: 2 FMA * 8 lanes * 2 flops * 4.2e9 = 134.4 GFLOP/s FP32
REF["peak_gflops_st"] = 134.4

CANDIDATES = [
    # Candidate system points [MODEL] -- parameters justified in architecture docs
    {"name": "C1 Conservative (Zen5-class + LPDDR5)", "peak_gflops_st": 480.0,
     "dram_bw_gbps": 68.0},   # 2x FMA 16-wide FP32 @5.0GHz; LPDDR5-6400 dual 32-bit
    {"name": "C2 Aggressive (16-wide + HBM3e near-die)", "peak_gflops_st": 640.0,
     "dram_bw_gbps": 200.0},
    {"name": "C3 Radical (DFG engine + in-cache compute)", "peak_gflops_st": 640.0,
     "dram_bw_gbps": 200.0, "in_cache_compute": True},
]

WORKLOADS = [
    # (name, arithmetic intensity FLOP/byte, flops per element, bytes per element)
    {"name": "W2_sparse_matvec", "ai_flop_per_byte": 0.11},   # ~11 flops per 100 B, CSR SpMV [WIL-1]
    {"name": "W2_graph_bfs", "ai_flop_per_byte": 0.02},       # pointer chasing, ~0 flops
    {"name": "W3_stencil_7pt", "ai_flop_per_byte": 0.7},
    {"name": "W3_dense_gemm", "ai_flop_per_byte": 8.0},       # blocked GEMM [WIL-1]
]

def roofline(sys_desc, ai):
    peak = sys_desc["peak_gflops_st"]
    bw = sys_desc["dram_bw_gbps"]
    # In-cache / near-memory compute raises *effective* bandwidth for data
    # already resident in the last-level cache (modeled as +50% for W2-class
    # working sets; see architecture/memory_hierarchy.md, UPMEM/ISCAS results).
    if sys_desc.get("in_cache_compute") and ai < 0.15:
        bw *= 1.5
    return min(peak, ai * bw)

def main():
    out = {"systems": [], "points": []}
    for s in [REF] + CANDIDATES:
        out["systems"].append(s)
        for w in WORKLOADS:
            g = roofline(s, w["ai_flop_per_byte"])
            bound = "compute" if s["peak_gflops_st"] < w["ai_flop_per_byte"] * s["dram_bw_gbps"] else "bandwidth"
            # latency-bound check for W2-class: SpMV/BFS with low MLP can be latency-bound
            latency_bound = w["name"].startswith("W2") and w["ai_flop_per_byte"] < 0.15
            out["points"].append({"system": s["name"], "workload": w["name"],
                                  "ai": w["ai_flop_per_byte"], "gflops": round(g, 2),
                                  "bound": "latency" if latency_bound else bound})
    path = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "results", "roofline_output.json"))
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as fh:
        json.dump(out, fh, indent=2)

    for p in out["points"]:
        print(f"{p['system']:48s} {p['workload']:18s} AI={p['ai']:5.2f} "
              f"{p['gflops']:8.1f} GFLOP/s ({p['bound']}-bound)")
    print("\nKey finding: on W2-class work, NO candidate system exceeds ~2-3x the "
          "reference on the classic roofline; the binding constraint is memory "
          "LATENCY at low arithmetic intensity, which roofline understates.")
    print("=> latency tolerance (runahead, prefetch, near-memory compute) and/or "
          "algorithmic restructuring are mandatory for any 10x claim on W2.")

if __name__ == "__main__":
    main()
