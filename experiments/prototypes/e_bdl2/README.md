# E-BDL2 — automated-engine next iteration (prototype skeleton)

Phase 7 report: `phase7/reports/P7-C-R3.md` (the build plan; this directory is
its code artifact). Pre-registration: `phase7/raw/e_bdl2_prereg.md` — written
BEFORE any measurement; every decision rule, lattice, expected band, and
falsifier in the report traces to it.

## Status: SKELETON — build OPTIONAL, no measurement this session

Nothing here has been compiled or timed. Every number quoted anywhere in this
directory is cited to a prior measured session (E-BDL, P7-X-BDL-GEN, E-CH2)
and is T1 (one machine, one compiler, same-session paired). The iron rule is
in force: no cross-workload or cross-baseline products, ever.

## Files

| File | What | State |
|---|---|---|
| `e_bdl2_pass.h` / `e_bdl2_pass.cpp` | BDL v2 pass: GuardMode axis (select/branchy/partial), B1 multi-block lane plan (`findRecurrencePhi` + `planBranchyLane`), B2 accumulator-phi classification stub, B3 verdict taxonomy with machine-readable blocker codes | detection core written; emitters are contract-complete stubs |
| `champ5b_bdl2.py` | champ5b SPRT adapter: 16-cell lattice (K × guard), anchor = pass-off naive binary, driver protocol, E-CH2 constants reused verbatim | lattice + protocol complete; engine import marked TODO |
| `discover.py` | auto-discovery loop: scan → transform → verify (sink gate, fail-closed) → benchmark → KEEP/REJECT → append-only ledger | stages 1–3 wired; 4–5 (benchmark/decide) marked rung 3 |
| `e_bdl2_driver.cpp` | (to be added at build time) New-PM driver hosting `bdl2-<K>-<mode>`; CLI `run/verify/scan/emit` per `champ5b_bdl2.py` | not yet written — needs a linked LLVM tree (see Build) |

## Build (optional; two proven links, same as E-BDL §1)

1. **Driver, static**: link against the Polygeist built tree
   `/Users/nikolassapalidis/p5build/psrc-build` (LLVM 18.0.0git, no `opt`
   ships there). Known API traps from E-BDL: reduced `IRReader.h`
   (`getLazyIRModule` only), non-movable `ValueMap`, private
   `BasicBlock::getInstList()` (use `Instruction::insertInto`).
2. **opt plugin**: homebrew `/opt/homebrew/opt/llvm@18` (18.1.8),
   `opt -load-pass-plugin ... -passes='bdl2-16-branchy'`.
3. Pass input IR must be emitted with llvm@18's clang (Apple clang emits
   LLVM-21 syntax LLVM-18 tools cannot parse).

```bash
# once the driver exists:
python3 champ5b_bdl2.py          # prints lattice + sink-gate availability
python3 discover.py              # stages 1–3 dry run (no timing)
```

## Staged rungs (each gated; see report §3)

- **R1 (this session):** skeleton + prereg. Gate: none (no build).
- **R2 (~2–3 d):** B1 Branchy emitter + B2 accumulator support; chase
  regression gate (P3: 1.6–1.9x, sink-identical) must pass before any
  branchy-kernel measurement.
- **R3 (~1 d):** champ5b integration over the 16-cell lattice, 4 sessions,
  prereg F2 applies.
- **R4 (~1 d):** discovery loop stages 4–5 on the 3 reference kernels;
  prereg F3/F6 (zero false keeps on BFS) applies.
- **R5 (optional):** Partial guard mode with profiled M* (F5 kill switch).
