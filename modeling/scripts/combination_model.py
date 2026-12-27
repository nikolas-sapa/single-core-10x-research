#!/usr/bin/env python3
"""
combination_model.py -- Interaction-aware composition of optimization techniques,
producing the prioritized opportunity matrix used in
architecture/combination_analysis.md and figures/optimization_comparisons/.

Evidence class of outputs: [MODEL] over literature-sourced factors.

Composition rules (documented in models_notes.md):
1. Techniques addressing DIFFERENT CPI components compose multiplicatively.
2. Techniques addressing the SAME component compose with diminishing returns:
   combined = 1 + sum((s_i - 1) * w) where weights normalize shares of the
   component each technique can actually remove (no double counting of the same
   stall cycles). This is deliberately conservative: overlapping techniques
   (e.g., two prefetchers) yield less than their product.
3. Every technique carries an evidence class; the matrix reports the highest
   gain per evidence class, not an average of hopes.
"""
import itertools, json, os

TECHNIQUES = [
    # name, component, solo gain, evidence, complexity (1-5), source note
    ("TAGE-SC-L branch prediction", "branch", 2.0, "PROVEN", 2,
     "Seznec & Michaud, JILP 2006 / CBP-4 2014; shipped in POWER10, Zen-class"),
    ("8-wide decode front end", "frontend", 1.5, "PROVEN", 3,
     "Apple Firestorm 2020 [DOU-1]; Zen 5 2024 [AMD-2]"),
    ("512+ ROB / kilo-instruction", "base", 1.15, "ACADEMIC", 3,
     "Cristal et al., HPCA 2004; scale-up measured in [DOU-1] cores"),
    ("Runahead execution", "memory", 1.6, "ACADEMIC", 3,
     "Mutlu et al., HPCA 2003; IEEE Micro 2005"),
    ("MLP-aware prefetch (Bingo/Pythia)", "memory", 1.35, "ACADEMIC", 2,
     "Bakhshalipour et al., HPCA 2019; Bera et al., MICRO 2021"),
    ("ISA specialization (vector/dom-specific)", "base", 1.8, "PROVEN", 3,
     "AVX-512/NEON/SVE measured uplifts; see optimization_techniques/hardware.md"),
    ("Compiler: PGO+LTO+Devirt", "base", 1.1, "PROVEN", 1,
     "LLVM/GCC PGO-LTO published gains 5-15%; see optimization_techniques/compiler.md"),
    ("Algorithmic restructuring", "algo", 3.0, "PROVEN", 2,
     "workload-specific; e.g., blocking, sparse formats; see algorithms.md"),
    ("In-cache / near-memory compute", "memory", 1.5, "ACADEMIC", 4,
     "UPMEM/ISCAS prototypes; Seshadri & Mutlu tutorial 2020"),
    ("DFG/EDGE dataflow execution", "base", 2.0, "ACADEMIC", 5,
     "TRIPS ISCA 2004; C-GRA spatial arrays; see experimental_architectures.md"),
]

COMPONENTS = ["base", "branch", "frontend", "memory", "algo"]

def combine_same_component(factors):
    """Diminishing-returns composition for same-component techniques.

    Each successive technique can only remove part of what remains of the
    component: applying factors in descending order, technique i's gain is
    discounted by the headroom left after earlier ones. Returns the composed
    factor. Always <= product of factors; equals product only when one factor.
    """
    total = 1.0
    headroom = 1.0            # fraction of the component not yet addressed
    for f in sorted(factors, reverse=True):
        # each technique attacks at most (f-1)/f of what is left
        removed = headroom * (f - 1) / f
        total /= (1 - removed)
        headroom -= removed
    return total

def combined_speedup(cpi, combo):
    """cpi: dict of component->cycles. combo: list of technique tuples."""
    freq_algo = 1.0
    by_comp = {}
    for name, comp, gain, ev, cx, src in combo:
        if comp in ("algo",):
            freq_algo *= gain
        else:
            by_comp.setdefault(comp, []).append(gain)
    cpi_new = dict(cpi)
    for comp, gains in by_comp.items():
        if len(gains) == 1:
            cpi_new[comp] /= gains[0]
        else:
            cpi_new[comp] /= combine_same_component(gains)
    total = sum(v for k, v in cpi_new.items() if k != "total")
    base_total = sum(v for k, v in cpi.items() if k != "total")
    return (base_total / total) * freq_algo

def load_cpi():
    p = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "results", "cpi_model_output.json"))
    with open(p) as fh:
        data = json.load(fh)
    return data["workloads"]

def main():
    cpi = load_cpi()
    # Build opportunity matrix: solo gains, then best pairs
    rows = []
    for name, comp, gain, ev, cx, src in TECHNIQUES:
        rows.append({"technique": name, "component": comp, "solo_gain": gain,
                     "evidence": ev, "complexity_1to5": cx, "source": src})
    # Best pairs per workload (composition, diminishing returns applied)
    best_pairs = {}
    for wkey, comps in cpi.items():
        wd = {k: v for k, v in comps.items() if k != "total"}
        pairs = []
        for a, b in itertools.combinations(TECHNIQUES, 2):
            pairs.append((combined_speedup(wd, [a, b]), a[0], b[0]))
        pairs.sort(reverse=True)
        best_pairs[wkey] = [{"speedup": round(s, 2), "a": an, "b": bn}
                            for s, an, bn in pairs[:5]]
    out = {"opportunity_matrix": rows, "best_pairs": best_pairs}
    path = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "results", "combination_output.json"))
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as fh:
        json.dump(out, fh, indent=2)

    print("Opportunity matrix (solo gains):")
    for r in sorted(rows, key=lambda r: -r["solo_gain"]):
        print(f"  {r['technique']:42s} {r['component']:9s} {r['solo_gain']:4.1f}x "
              f"[{r['evidence']}] complexity {r['complexity_1to5']}/5")
    for wkey, ps in best_pairs.items():
        print(f"\nBest pairs for {wkey}:")
        for p in ps:
            print(f"  {p['speedup']:5.2f}x  {p['a']}  +  {p['b']}")

if __name__ == "__main__":
    main()
