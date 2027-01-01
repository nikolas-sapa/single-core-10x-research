//===- e_bdl_pass.h — BatchedDependentLoad prototype pass -----------------===//
// Phase 7 engineering agent E-BDL. Simple-case only: see e_bdl_pass.cpp.
#ifndef E_BDL_PASS_H
#define E_BDL_PASS_H

#include "llvm/IR/PassManager.h"

namespace llvm {

/// BatchedDependentLoad (BDL) — first rung of the d5-compiler1/2 design.
///
/// Recognizes a two-level loop nest whose inner loop carries a load-fed
/// address recurrence (the x = A[x] pattern: a pointer/int induction phi
/// advanced by a load) and rewrites it into a software-pipelined batch form:
/// the outer loop steps K items at a time and the inner loop is executed as
/// K interleaved, predicated lane copies ("stage K cursors, then use"), so K
/// dependent-load chains are in flight at once instead of 1. This is the
/// automation of the campaign's manual E2f batch transform (1.70x at K=16)
/// that d5-compiler2 falsified as unrecoverable by any shipped pass.
///
/// SIMPLE-CASE restrictions (all checked; the pass bails out otherwise):
///   - inner loop L: exactly {header, body}, body == latch, one exit block,
///     exit edge from header, straight-line body (no internal branches);
///   - legality guard: NO stores anywhere in L (stronger than the design's
///     "no stores to A"), no calls, no volatile/atomics, no FP arithmetic;
///   - header: phis + pure address/load/compare computation only;
///   - outer loop O: single-header/latch, induction step of exactly 1,
///     guard `icmp (s|u)lt i, Bound` with invariant Bound, and L.exit ==
///     O.latch so the per-item merge code is one straight-line block;
///   - merge stores must be object-disjoint from every array loaded in the
///     loop or its start computation (else the lane reordering is illegal).
/// The original nest is kept as a scalar tail loop for N % K items.
class BatchedDependentLoadPass
    : public PassInfoMixin<BatchedDependentLoadPass> {
public:
  explicit BatchedDependentLoadPass(unsigned K = 8) : BatchK(K) {}
  PreservedAnalyses run(Function &F, FunctionAnalysisManager &AM);
  static bool isRequired() { return true; }

private:
  unsigned BatchK;
};

} // namespace llvm

#endif // E_BDL_PASS_H
