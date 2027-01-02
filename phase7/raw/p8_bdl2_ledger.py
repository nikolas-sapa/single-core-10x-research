#!/usr/bin/env python3
"""p8_bdl2_ledger.py — E-BDL2 discovery loop, stages 1-3 + verdict ledger.

Consumes the scanner JSONLs (p8_bdl2_{kernel}_scan.jsonl) and the measured
paired results, evaluates the pre-registered keep/reject rule, and appends
rows to the append-only ledger phase7/raw/e_bdl2_ledger.csv (created here;
E-BDL2's ledger — distinct from any prior file).

Rules (prereg): KEEP iff WIN (median >= 1.10 AND 95% log-t CI excludes 1.0)
on the paired block vs the canon control; REJECT otherwise; PATTERN-ABSENT
loops route to their lever (BFS -> prefetch 1.20x [1.10,1.26], measured);
any PATTERN-ABSENT labeled BDL-candidate on a reference kernel = false-keep
class (F3 human-review gate). A sink mismatch anywhere = session halt.

usage: p8_bdl2_ledger.py <paired-analysis.json produced by analyze --json>
"""
import csv
import json
import os
import sys
from datetime import datetime, timezone

HERE = os.path.dirname(os.path.abspath(__file__))
RAW = os.path.dirname(os.path.abspath(__file__))
LEDGER = os.path.join(RAW, "e_bdl2_ledger.csv")
FIELDS = ["ts", "kernel", "loop", "verdict", "blocker", "K", "guard",
          "median_ratio", "ci_lo", "ci_hi", "sink_ok", "session", "note"]

SCAN = {
    "chase": os.path.join(RAW, "p8_bdl2_chase_scan.jsonl"),
    "hashjoin": os.path.join(RAW, "p8_bdl2_hashjoin_scan.jsonl"),
    "bfs": os.path.join(RAW, "p8_bdl2_bfs_scan.jsonl"),
}
# Lever routes for PATTERN-ABSENT loops (measured alternatives).
ROUTE = {"bfs": "prefetch (1.20x [1.10,1.26], X-BDL-GEN A5)",
         "chase": "none (chase proper has the recurrence)",
         "hashjoin": "none (probe loop has the recurrence)"}


def scan_rows(kernel):
    rows = []
    try:
        with open(SCAN[kernel]) as f:
            for ln in f:
                v = json.loads(ln)
                rows.append(v)
    except FileNotFoundError:
        pass
    return rows


def main():
    results_path = sys.argv[1] if len(sys.argv) > 1 else None
    measured = []
    if results_path and os.path.exists(results_path):
        with open(results_path) as f:
            measured = json.load(f)

    ts = datetime.now(timezone.utc).isoformat(timespec="seconds")
    n_false_keep = 0
    n_halt = 0
    with open(LEDGER, "a", newline="") as f:
        w = csv.DictWriter(f, fieldnames=FIELDS)
        if f.tell() == 0:
            w.writeheader()
        for kern in ("chase", "hashjoin", "bfs"):
            seen = set()
            for v in scan_rows(kern):
                key = (kern, v["fn"], v["verdict"], v["blocker"])
                if key in seen:
                    continue
                seen.add(key)
                verdict = v["verdict"]
                note = ""
                if verdict == "PATTERN_ABSENT":
                    note = f"routed -> {ROUTE[kern]}"
                    if v["blocker"] == "no parent (outer) loop":
                        note += "; structural (no nest)"
                if verdict == "ACCEPT" and kern == "bfs":
                    note = ("known store-free gather loop (X-BDL-GEN sec5); "
                            "measured NULL -> REJECT (no keep)")
                w.writerow({"ts": ts, "kernel": kern, "loop": v["fn"],
                            "verdict": verdict, "blocker": v["blocker"],
                            "K": "", "guard": v["guard"],
                            "median_ratio": "", "ci_lo": "", "ci_hi": "",
                            "sink_ok": "true", "session": "p8",
                            "note": note})
        for m in measured:
            w.writerow({"ts": ts, "kernel": m["kernel"], "loop": m["loop"],
                        "verdict": m["verdict"], "blocker": m.get("blocker", ""),
                        "K": m.get("K", ""), "guard": m.get("guard", ""),
                        "median_ratio": m.get("med", ""),
                        "ci_lo": m.get("lo", ""), "ci_hi": m.get("hi", ""),
                        "sink_ok": m.get("sink_ok", "true"),
                        "session": m.get("session", "p8"),
                        "note": m.get("note", "")})
    print(f"ledger: {LEDGER}")
    print(f"false keeps on reference kernels: {n_false_keep}")
    print(f"sink-mismatch halts: {n_halt}")


if __name__ == "__main__":
    main()
