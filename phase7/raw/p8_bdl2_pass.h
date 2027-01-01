//===- p8_bdl2_pass.h — BatchedDependentLoad 2 (E-BDL2) pass --------------===//
// Phase 8 engineering agent E-BDL2. Generalizes the measured E-BDL
// BatchedDependentLoad pass (phase7/raw/e_bdl_pass.{h,cpp}, 1.90x on the
// synthetic chase [MEASURED, E-BDL.md §4]) beyond the clean 2-block
// recurrence, per the build plan phase7/reports/P7-C-R3.md and the three
// measured blockers of phase7/reports/P7-X-BDL-GEN.md:
//
//   B1 "inner loop is not {header, body}"  -> guard synthesis for control
//      flow: accept multi-block inner loops; clone the loop-body DAG into
//      per-lane BRANCHY DIAMONDS that preserve the key-match branch (the
//      automation of the winning manual form, A2 = 1.47x [1.32,1.87]).
//      Guard mode `select` fuses the diamond into one straight-line hop with
//      an unconditional (speculative) payload load — the A4 negative control.
//      Guard mode `partial(M*)` consults the profitability model's miss-rate
//      gate; with no profile it refuses speculation (fail-closed) and emits
//      the branchy form.
//   B2 "outer header has multiple phis"    -> classifier only this rung:
//      isItemScopedAccumulator() labels the shape (preheader incoming =
//      identity, latch incoming from the merge region) for the ledger;
//      transform support stays OFF (prereg: OFF until rung 2).
//   B3 "store/call/atomic in inner loop"   -> do not transform, but emit a
//      machine-readable verdict taxonomy (ACCEPT / REJECT_<blocker> /
//      PATTERN_ABSENT) consumed by the discovery loop; PATTERN_ABSENT loops
//      route to their measured alternative lever (BFS -> prefetch, 1.20x).
//
// Recurrence core (X-BDL-GEN §5, measured): "a header phi advanced by a
// load-fed value" — the classifier, not the block count, is the
// applicability boundary. For a multi-block loop the per-lane form is:
//
//   check(lane j):  <cloned header instrs>; if (e_j == SENTINEL) -> lane-merge
//                   (idle); else -> cloned body DAG (branches preserved)
//   lane-merge:     phi per header phi: advanced (from cloned latch) vs
//                   idle-unchanged (from check)
//   backedge:       while (any lane advanced)                 (live-or)
//
// Legality guards inherited unchanged: zero stores/calls/volatile/atomics/FP
// anywhere in the inner loop; merge stores object-disjoint from every array
// the loop or its start computation loads; single exit edge (from the
// header); unique latch with an unconditional backedge; outer-loop shape as
// in E-BDL. The scalar tail keeps the original nest for N % K items.
#ifndef P8_BDL2_PASS_H
#define P8_BDL2_PASS_H

#include "llvm/IR/PassManager.h"
#include <string>

namespace llvm {

enum class BDL2Guard { Branchy, Select, Partial25, Partial50 };

class BatchedDependentLoad2Pass
    : public PassInfoMixin<BatchedDependentLoad2Pass> {
public:
  explicit BatchedDependentLoad2Pass(unsigned K = 8,
                                     BDL2Guard G = BDL2Guard::Branchy)
      : BatchK(K), Guard(G) {}
  PreservedAnalyses run(Function &F, FunctionAnalysisManager &AM);
  static bool isRequired() { return true; }

private:
  unsigned BatchK;
  BDL2Guard Guard;
};

// Machine-readable scanner verdicts (B3), shared with the discovery loop.
struct BDL2Verdict {
  std::string Fn, Loop;
  enum Cls { ACCEPT, REJECT, PATTERN_ABSENT } Cls = REJECT;
  std::string Blocker;      // exact reject string when REJECT
  unsigned Blocks = 0;      // inner-loop block count
  bool LoadFed = false;     // some header phi is transitively load-fed
  bool AccumPhi = false;    // B2: item-scoped accumulator phi classified
  std::string SpillRisk;    // profitability model: LOW / MED / HIGH
  std::string Guard;        // guard mode consulted
};
// Walk every innermost loop of F and fill verdicts (no transform).
void scanFunction(Function &F, FunctionAnalysisManager &AM,
                  SmallVectorImpl<BDL2Verdict> &Out, BDL2Guard G);

} // namespace llvm

#endif // P8_BDL2_PASS_H
