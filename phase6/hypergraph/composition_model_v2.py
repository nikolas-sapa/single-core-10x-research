#!/usr/bin/env python3
"""Composition model v2 — honest composed-portfolio bounds from MEASURED,
per-workload component values only.

IRON RULE (learned in phase 3/6): never multiply speedups measured on different
workloads or baselines. Every component value below is either measured ON that
workload class (with source) or 1.0 = NOT MEASURED (never borrowed).

Usage: composition_model_v2.py [--profile NAME]
"""
import json, argparse, os

HERE = os.path.dirname(os.path.abspath(__file__))

# Per-profile MEASURED components. Each entry: (value, source, status).
# status: MEASURED (on this workload class) | NOT_MEASURED (→ 1.0)
PROFILES = {
    # Each profile: measured portfolio vs FAIR baseline (one number, already
    # includes whatever the underlying experiment stacked), plus INDEPENDENT
    # components measured on top. "transferred" = measured on a sibling
    # workload, shown separately, never silently multiplied in.
    "hashjoin_chained_dram": {
        "_portfolio_fair": (0.38, "C4 quiet pinned: c5 portfolio (CSR+SIMD+batch16) vs fair OA on semi-join shape, DRAM arm; "
                                   "0.77-0.80 at 32MB. SUPERSEDES rt-c5's loaded-session 3.3-5.9x for this shape "
                                   "(sign flip under quiet CPU-time-primary protocol; rt-c5 number flagged for re-measurement)", "MEASURED"),
        "_on_top": {
            "work_deletion_probe_del": (5.42, "C4 ON CLASS: perfect-hash marginal on the portfolio, warm 32MB "
                                              "(6.29 cold; 6.45/6.50 DRAM control) — C2's T1 second-workload caveat satisfied", "MEASURED"),
        },
        "_transferred": {
            "work_deletion_probe_del_kv_total": (4.27, "C2 on KV: perfect-hash total on same portfolio shape", "TRANSFERRED (superseded by C4 on-class measurement)"),
        },
        "_pending": ["EV-2 attribution", "duplicate-key (directory) variant", "rt-c5 S0b-vs-S3 quiet re-measurement"],
    },
    "kv_probe_LF05": {
        "_portfolio_fair": (1.0, "C2: layout+SIMD+batch vs A ~0.93-1.07x at LF0.5", "MEASURED"),
        "_on_top": {
            "work_deletion_probe_del": (4.27, "C2: perfect-hash total A->E (measured on THIS workload)", "MEASURED"),
        },
        "_pending": ["TLB bundle on KV"],
    },
    "serial_chain_dram": {
        "_portfolio_fair": (18.1, "X3 DRAM pinned batch-32 (REPLICATED); the chase IS the workload", "MEASURED"),
        "_on_top": {
            "tlb_bundle": (1.2, "C3/d3-mem3 measured on this class", "MEASURED"),
            "e1_successor_prefetch": (1.25, "e-law2x E1 marginal at k=8..16 (non-monotone)", "MEASURED"),
        },
        "_pending": ["EV-2 mechanism attribution"],
    },
    "dense_numeric": {
        "_portfolio_fair": (1.5, "E3.0b: 32.7% of time SIMD-able (relaxed)", "MEASURED"),
        "_on_top": {},
        "_pending": ["profile-weighted SIMD census at L1 precision"],
    },
    "t3_legacy_binary": {
        "_portfolio_fair": (1.48, "TLB 1.2 x freq 1.15 x post-link 1.07 (all MEASURED)", "MEASURED"),
        "_on_top": {},
        "_transferred": {
            "batch_via_cdedge": (1.9, "CD-EDGE MODEL band upper", "MODEL (not measured)"),
        },
        "_pending": ["batch end-to-end on T3", "CD-EDGE stage-1 probe"],
    },
}

def compose(name):
    p = PROFILES[name]
    total, log = 1.0, []
    v, src, st = p["_portfolio_fair"]
    total *= v
    log.append(f"  portfolio vs FAIR baseline x{v:<5.2f} [{st}: {src}]")
    for k, (v, src, st) in p.get("_on_top", {}).items():
        total *= v
        log.append(f"  + {k:26s} x{v:<5.2f} [{st}: {src}]")
    transferred = 1.0
    for k, (v, src, st) in p.get("_transferred", {}).items():
        transferred *= v
        log.append(f"  ~ {k:26s} x{v:<5.2f} [{st}: {src}]")
    for k in p.get("_pending", []):
        log.append(f"  ? {k}")
    return total, transferred, log

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--profile", default=None)
    a = ap.parse_args()
    names = [a.profile] if a.profile else list(PROFILES)
    for n in names:
        t, tr, log = compose(n)
        print(f"\n== {n} ==")
        print("\n".join(log))
        print(f"  MEASURED-ONLY BOUND: {t:.2f}x")
        if tr > 1: print(f"  IF TRANSFERS HOLD:   {t*tr:.2f}x  (transferred components NOT measured on this workload)")
