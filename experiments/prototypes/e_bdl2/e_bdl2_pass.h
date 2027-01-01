//===- e_bdl2_pass.h — BatchedDependentLoad v2 (branchy kernels) ----------===//
//
// Phase 7 E-BDL2 prototype skeleton (report P7-C-R3). Extends the measured
// E-BDL simple-case pass (phase7/raw/e_bdl_pass.*, 1.90x [1.50,2.21] on the
// synthetic chase) toward the BRANCHY kernels where the manual form wins
// (1.47x [1.32,1.87] on the real hash-join probe) but the simple-case pass
// is structurally BLOCKED (P7-X-BDL-GEN §2). The three blockers it
// documented, and the E-BDL2 answer to each:
//
//   B1 "inner loop is not {header, body}"
//      -> guard synthesis FOR CONTROL FLOW: accept multi-block inner loops
//         and emit per-lane branchy diamonds that PRESERVE the key-match
//         branch (no speculative payload loads). This automates the measured
//         winning manual form. GuardMode::Branchy.
//   B2 "outer header has multiple phis" (register accumulator, L1)
//      -> classify outer-header phis: induction vs item-scoped accumulator
//         (re-initialized per item in the start region). Accumulators get
//         per-lane copies merged at the batch exit in original item order.
//   B3 "store/call/atomic in inner loop" (BFS frontier shape)
//      -> NOT solved by batching; BFS has no load-fed address recurrence
//         (PATTERN-ABSENT, A6). The scanner must LABEL it, not transform it.
//         E-BDL2 keeps the reject, but emits a machine-readable verdict so
//         the discovery loop can route BFS-class loops to the prefetch lever.
//
// Guard modes (champ5b lattice axis, pre-registered in
// phase7/raw/e_bdl2_prereg.md):
//   Select   — E-BDL-GEN's hand form (unconditional load + select). Negative
//              control: measured 0.49x alone at 75% miss rate (A4).
//   Branchy  — lane diamonds, branch preserved. The A2-winning form.
//   Partial  — hoist the key load, predicate ONLY the payload load behind a
//              miss-rate gate M* (the new hypothesis; F5 kills it if NULL).
//
// SKELETON: detection extensions are written out; emission for Branchy and
// Partial is staged (emitBranchyDiamonds/emitPartial are contract-complete
// stubs that call the measured E-BDL simple-case emitter as fallback).
// Build is OPTIONAL for this report (P7-C-R3 is a plan; see README.md).
//===----------------------------------------------------------------------===//
#ifndef E_BDL2_PASS_H
#define E_BDL2_PASS_H

#include "llvm/IR/PassManager.h"

namespace llvm {

enum class GuardMode : unsigned {
  Select  = 0, // E-BDL-GEN hand form (negative control)
  Branchy = 1, // multi-block lane diamonds, branch preserved (A2 form)
  Partial = 2, // hoist key load, predicate payload behind miss gate M*
};

class BatchedDependentLoad2Pass
    : public PassInfoMixin<BatchedDependentLoad2Pass> {
public:
  BatchedDependentLoad2Pass(unsigned K, GuardMode G, double MissGate)
      : BatchK(K), Mode(G), MStar(MissGate) {}
  PreservedAnalyses run(Function &F, FunctionAnalysisManager &AM);
  static bool isRequired() { return true; }

private:
  unsigned BatchK;   // lanes per group
  GuardMode Mode;    // guard-synthesis mode (lattice axis 2)
  double MStar;      // Partial: payload-predication miss-rate gate
};

} // namespace llvm
#endif // E_BDL2_PASS_H
