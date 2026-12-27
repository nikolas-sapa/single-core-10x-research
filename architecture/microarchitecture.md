# Microarchitecture: Techniques, Evidence, and Headroom

Every entry follows the methodology template. Gains are relative to our Skylake-class
baseline unless stated. Cross-reference: `figures/architecture_diagrams/`,
`modeling/scripts/cpi_model.py`.

---

## 1. Wider out-of-order execution (8–10-wide)

- **Why it helps:** raises the base CPI ceiling. Baseline retires 4/cycle; W3 work can
  feed ~0.85 issue efficiency; an 8-wide core with the same efficiency halves base CPI.
- **Principle:** superscalar issue of independent µops; the limit is dependence-check
  logic growing ~O(n²) with width [PAL-1].
- **Prior work:** Apple Firestorm 8-wide (2020) [DOU-1]; Zen 5 8-wide dispatch [AMD-2];
  Wall's ILP limits (ASPLOS 1991); complexity-effective superscalar (ISCA 1997).
- **Validation:** [PROVEN] shipping silicon, measured.
- **Expected gain:** 1.15–1.35× general-purpose; up to 1.6× on W3 (windows already
  large enough to hide L1/L2 latencies). Apple's 4→8-wide step bought the bulk of its
  ~1.75× IPC over Skylake-era cores.
- **Complexity:** high (scheduler, renaming, checkpointing all scale).
- **Power/area:** ~1.5–2× execution-area cost; scheduling energy grows superlinearly.
- **Composability:** composes with everything that does not increase base issue rate.
  Diminishing with the base component of cpi_model (base is only ~0.3 of W1 CPI).
- **Limiters:** for W1/W2, base CPI is a minor term — widening alone cannot exceed
  ~1.3× on W1; memory and branches dominate (see cpi_model output).
- **Test:** gem5 O3CPU width sweep (4/6/8/10) on W1/W2/W3 traces; ChampSim cross-check.

## 2. Deeper/larger OoO windows (512–1024+ entries)

- **Why:** a 224-entry ROB cannot cover a DRAM miss (~294 cycles) plus dependent work;
  a 1000+ entry window can. Directly attacks the W2 stall component.
- **Principle:** MLP+window size bound latency tolerance; too-small windows serialize
  misses.
- **Prior work:** kilo-instruction/out-of-order-commit processors (Cristal et al.,
  HPCA 2004); Apple's ~630-entry ROB [DOU-1].
- **Validation:** [ACADEMIC] (simulation + Apple's shipped mid-scale implementation).
- **Expected gain:** 1.1–1.5× on W2-class when combined with MLP lifting; ~1.05–1.15×
  general-purpose.
- **Complexity:** high without out-of-order commit (checkpointing cost grows).
- **Composability:** *prerequisite* for runahead/prefetch gains to translate to IPC on
  W2: without window capacity, MLP improvements stall out at the retire interface.
- **Limiters:** physical register file and renaming bandwidth; scheduler wakeups.
- **Test:** ChampSim with window-size sweep on mcf/omnetpp-class traces (available
  in public ChampSim trace sets; DPC/IPC prefetching competition traces).

## 3. Runahead / pre-execution / speculative memory threads

- **Why:** converts memory *latency* into memory *bandwidth* by continuing to execute
  past a blocking miss and issuing independent loads (in-cache prefetching effect).
- **Prior work:** runahead (Mutlu et al., HPCA 2003; IEEE Micro 2005);
  continued-flow/runahead variants; pre-computation threads (e.g., Kim et al.).
- **Validation:** [ACADEMIC] — large simulated gains on memory-bound SPECint in the
  original papers (their baselines); Apple-class cores implement related checkpointed
  fetch redirect. Not shipped under the name "runahead" by x86 vendors.
- **Expected gain:** 1.4–1.8× on W2 with modest windows; overlaps with (but does not
  replace) a big window. In cpi_model we take 1.6×.
- **Complexity:** medium — checkpoint state, null-hippo style invalidation handling;
  no correctness risk (speculative only).
- **Power:** wasteful re-execution energy (typically re-executes 100–1000 instrs per
  blocking miss); acceptable trade for latency-bound phases.
- **Composability:** partial overlap with large windows (both expand MLP); model
  treats them as same-component (memory) with diminishing returns.
- **Limiters:** dependence chains of loads (pointer chasing *through* dependent loads
  is only parallelized by pre-execution of the *chain*, which runahead handles
  partially); bandwidth amplification.
- **Test:** gem5 with runahead patches or ChampSim runahead patch; measure on W2.

## 4. Branch prediction beyond TAGE-SC-L

- **Why:** W1 mispredicts cost 0.12 CPI (baseline model); halving that is ~10% on W1;
  but *enabling wider/deeper pipelines* is the bigger payoff — mispredicts are the
  reason deep windows are hard to fill.
- **Prior work:** TAGE (JILP 2006), TAGE-SC-L CBP-4/5 wins (2014/2016), perceptron
  hybrids (HPCA 2001; Google patent family 2017+), path-based neural hybrids.
- **Validation:** [PROVEN] shipping in IBM POWER10-era, Zen-class, Apple-class cores.
- **Expected gain:** misprediction-rate reduction ~1.5–2× on hard-branch benchmarks
  (CBP competition data); end-to-end 1.03–1.10× on W1, *but enables* the 512+ window
  and 8-wide cases.
- **Complexity:** medium; multi-KB to 64+ KB predictors, power cost at each fetch.
- **Limiters:** irreducible uncertainty in data-dependent branches (omnetpp-style
  polymorphic dispatch); indirect branches.
- **Test:** ChampSim (paper-faithful TAGE-SC-L is integrated in recent ChampSim) on
  W1 traces; compare against gshare baseline.
- **Frontier [SPECULATIVE]:** value-prediction-assisted branch resolution and
  "branch-free" compilation via predication-heavy ISAs; evidence mixed (see
  academic_papers.md §E controversy note).

## 5. Instruction supply: µop cache, decode fusion, big BTB

- **Why:** decode bandwidth and energy; µop cache hits skip decode entirely (Intel
  since SandyBridge; ~1.5–3K µop caches, larger in Apple-class).
- **Validation:** [PROVEN].
- **Expected gain:** 1.03–1.08× standalone; energy reduction 10–20% of front-end.
- **Frontier:** "trace cache renaissance" — modern front ends effectively are trace
  caches; further gains need better exploitation of loop bodies (EDGE, §D).

## 6. Dataflow/EDGE execution (summary here; details in experimental_architectures.md)

- Converts control flow to data flow for loop bodies; eliminates front-end and
  branch-prediction dependence for steady-state inner loops.
- [ACADEMIC] (TRIPS silicon 2007; C-GRA silicon in ML accelerators). Expected 2–4× on
  regular code; limited on irregular unless hybrid.

## 7. What we deliberately deprioritize (documented negatives)

- **Value prediction** as a primary 10× ingredient: consensus-negative evidence once
  baseline quality is high (Sazeides et al.); keep as research probe only.
- **SMT beyond 1 thread:** violates single-core-thread scope (SMT shares one core
  between threads; our target is one thread's performance; SMT does not help a single
  thread beyond its own ILP).
- **Clocked-gating tricks, cluster migration:** energy wins, small perf wins.

## Summary table (inputs to combination_model.py)

| Technique | Component | Solo gain | Evidence | Complexity |
|---|---|---|---|---|
| 8-wide decode | frontend | 1.5× | PROVEN | 3/5 |
| 512+ ROB | base | 1.15× | ACADEMIC | 3/5 |
| Runahead | memory | 1.6× | ACADEMIC | 3/5 |
| TAGE-SC-L | branch | 2.0× | PROVEN | 2/5 |
| µop cache/fusion | frontend | 1.06× | PROVEN | 1/5 |
| DFG/EDGE (hybrid) | base | 2.0× | ACADEMIC | 5/5 |
