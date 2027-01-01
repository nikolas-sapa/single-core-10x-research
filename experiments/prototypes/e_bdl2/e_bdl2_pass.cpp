//===- e_bdl2_pass.cpp — BatchedDependentLoad v2: branchy-kernel extension =//
//
// SKELETON (P7-C-R3, E-BDL2 rung). Deltas vs the measured E-BDL pass
// (phase7/raw/e_bdl_pass.cpp, kept untouched as the simple-case reference):
//
//   Stage 0  simple-case fast path: call through to the E-BDL detect()
//            unmodified (regression gate P3: must still transform the chase).
//   Stage 1  B1: multi-block inner-loop acceptance. The inner loop's CFG is
//            classified into a per-lane cloning plan; legality requires the
//            loop to be a single-exit DAG of pure blocks whose ONLY
//            cross-iteration state is the header phis (load-fed recurrence).
//   Stage 2  B2: accumulator-phi support in the outer header.
//   Stage 3  B3: verdict taxonomy — REJECT with machine-readable blocker
//            codes (EBDL2_DEBUG env prints them; the discovery loop's ledger
//            consumes them verbatim).
//   Stage 4  guard synthesis: GuardMode::{Select,Branchy,Partial}.
//            Branchy/Partial emission is stubbed to contract level; Select
//            delegates to the proven E-BDL emitter after if-conversion.
//
// Evidence contract: every reject path increments the right verdict counter
// and, under EBDL2_VERBOSE, prints "bdl2 verdict=<class> blocker=<code>".
// Verdict classes are exactly the pre-registered ones:
//   WIN / NULL are decided by MEASUREMENT (discover.py), never by the pass;
//   the pass only emits REJECT{B1,B2,B3,B4...} / ACCEPT / PATTERN_ABSENT.
//===----------------------------------------------------------------------===//

#include "e_bdl2_pass.h"

#include "llvm/ADT/SmallPtrSet.h"
#include "llvm/ADT/SmallVector.h"
#include "llvm/Analysis/LoopInfo.h"
#include "llvm/IR/BasicBlock.h"
#include "llvm/IR/Instructions.h"
#include "llvm/IR/PassManager.h"
#include "llvm/Support/raw_ostream.h"

using namespace llvm;

namespace {

enum class Verdict {
  Accept,
  PatternAbsent,        // B3-class: no load-fed address recurrence at all
  RejectSimple,         // simple case would have applied but guards failed
  RejectMultiBlock,     // B1: diamond shape not a supported cloning plan
  RejectAccumulator,    // B2: accumulator phi without per-item re-init
  RejectImpure,         // stores/calls/atomics/FP inside the recurrence chain
  RejectCFG,            // outer-loop structural requirements unmet
};

static const char *verdictCode(Verdict V) {
  switch (V) {
  case Verdict::Accept:           return "ACCEPT";
  case Verdict::PatternAbsent:    return "PATTERN_ABSENT";
  case Verdict::RejectSimple:     return "REJECT_B0_SIMPLE_GUARD";
  case Verdict::RejectMultiBlock: return "REJECT_B1_MULTIBLOCK";
  case Verdict::RejectAccumulator: return "REJECT_B2_ACCUMULATOR";
  case Verdict::RejectImpure:     return "REJECT_B3_IMPURE";
  case Verdict::RejectCFG:        return "REJECT_B4_CFG";
  }
  return "REJECT_UNKNOWN";
}

// --------------------------------------------------------------------------
// Recurrence core (shared by simple and branchy paths)
//
// The load-fed address recurrence is: a header phi P such that P's
// latch-incoming value is produced by a load whose address (transitively)
// depends on P. That predicate — not the 2-block shape — is the technique's
// applicability boundary (X-BDL-GEN §5: it also covers the two-level gather
// col[]->dist[]). Everything below is written against it.
// --------------------------------------------------------------------------

// Returns the header phi advanced by a load-fed recurrence, or nullptr.
static PHINode *findRecurrencePhi(Loop *L) {
  BasicBlock *H = L->getHeader();
  BasicBlock *Latch = L->getLoopLatch();
  if (!H || !Latch)
    return nullptr;
  for (Instruction &I : *H) {
    auto *P = dyn_cast<PHINode>(&I);
    if (!P)
      continue;
    Value *LatchV = P->getIncomingValueForBlock(Latch);
    auto *AdvLoad = dyn_cast_or_null<LoadInst>(LatchV);
    if (!AdvLoad || !L->contains(AdvLoad->getParent()))
      continue;
    // Address must transitively depend on P (walk pure address ops only).
    SmallPtrSet<const Value *, 16> Seen;
    SmallVector<const Value *, 16> Work{AdvLoad->getPointerOperand()};
    bool DependsOnPhi = false;
    while (!Work.empty() && !DependsOnPhi) {
      const Value *V = Work.pop_back_val();
      if (!Seen.insert(V).second)
        continue;
      if (V == P) { DependsOnPhi = true; break; }
      if (const auto *I = dyn_cast<Instruction>(V)) {
        if (isa<LoadInst>(I) && I != AdvLoad) {
          // A second load in the address path: the two-level gather shape
          // (X-BDL-GEN §5). Allowed — it is itself staged by the transform.
          continue;
        }
        if (isa<StoreInst>(I) || isa<CallBase>(I) || I->mayThrow())
          return nullptr; // B3-impure in the address computation
        for (const Value *Op : I->operands())
          Work.push_back(Op);
      }
    }
    if (DependsOnPhi)
      return P;
  }
  return nullptr;
}

// --------------------------------------------------------------------------
// Stage 1 (B1): classify a multi-block inner loop into a lane cloning plan.
//
// A loop qualifies for the Branchy emitter iff, per iteration:
//   - every block from header to latch is pure (no store/call/atomic/FP);
//   - the CFG is a DAG (latch = the only back edge) with a single exit;
//   - the only values carried across iterations are header phis;
//   - the key-match branch's condition is iteration-local (no phi feed).
// The emitted diamond per lane is then a 1:1 clone of the whole loop body
// DAG with header phis replaced by lane state (registers), i.e. the manual
// issue-then-use form (A2) with the branch intact — never a select.
// --------------------------------------------------------------------------
struct LanePlan {
  SmallVector<BasicBlock *, 8> Blocks; // header..latch in dominance order
  PHINode *Rec;                        // the recurrence phi
  bool Feasible;
};

static LanePlan planBranchyLane(Loop *L) {
  LanePlan Plan{ {}, findRecurrencePhi(L), false };
  if (!Plan.Rec)
    return Plan; // PATTERN-ABSENT: caller labels and moves on
  Plan.Blocks = L->getBlocks(); // TODO(E-BDL2 rung 2): dominance order via DT
  Plan.Feasible = true;
  // TODO(E-BDL2 rung 2): purity check per block (isCloneablePure, same as
  // E-BDL), single-exit check, and the iteration-locality check on branch
  // conditions (no phi operand outside {header phis}).
  return Plan;
}

// --------------------------------------------------------------------------
// Stage 2 (B2): accumulator phis in the outer header.
//
// E-BDL required exactly one outer-header phi (the induction). The real
// probe (E2c) has a second: the item-scoped accumulator (probe()'s s1 phi).
// Legal iff: (a) its preheader incoming is the reset value (0/identity),
// and (b) its latch incoming comes from the merge region — i.e. it is
// re-initialized per item, so per-lane copies merged at the batch exit in
// item order reproduce the original reduction EXACTLY (no reassociation:
// each lane accumulates its own item's hops; the exit sums lanes in
// ascending item order, which is the original order).
// --------------------------------------------------------------------------
static bool isItemScopedAccumulator(PHINode *P, Loop *O) {
  // TODO(E-BDL2 rung 2): verify (a) preheader incoming is loop-invariant
  // identity for the op consumed in the merge region, (b) latch incoming
  // defined in O's merge region. Return false otherwise -> RejectAccumulator.
  (void)P; (void)O;
  return false; // skeleton default: B2 support OFF until rung 2 lands
}

// --------------------------------------------------------------------------
// Stage 4: guard synthesis emitters. Contract-complete stubs.
// --------------------------------------------------------------------------

// Select mode: if-convert the lane body to selects, then reuse the proven
// E-BDL simple-case emitter. WARNING (measured, A4): this is the negative
// control — 0.49x alone at 75% miss rate; kept so champ5b can rank it.
static bool emitSelectForm(Loop *L, unsigned K, Function &F) {
  // TODO: simplifycfg-driven if-conversion in a cloned scratch module, then
  // delegate to BatchedDependentLoadPass(K) logic. Refuse (RejectImpure) if
  // any cloned load can trap (unscaled/atomic) — speculation legality.
  (void)L; (void)K; (void)F;
  return false;
}

// Branchy mode: per-lane diamonds cloning the WHOLE loop-body DAG (LanePlan),
// branch preserved; staging = K chain-start loads issued in the group body,
// uses sequenced lane 0..K-1. This is the automation of manual16 (A2).
static bool emitBranchyForm(Loop *L, const LanePlan &Plan, unsigned K,
                            Function &F) {
  // TODO(E-BDL2 rung 2): emission mirrors e_bdl_pass.cpp tryTransform():
  //   1. group guard `i + K <=? N` on the outer header (same O2 blocks);
  //   2. per-lane start clones (i -> i2+j), as E-BDL already does;
  //   3. per-lane diamond = clone of Plan.Blocks with lane phis as state;
  //      the key-match branch stays a branch (two successors per check);
  //   4. live-or backedge over ALL lane exit conditions (not just the
  //      sentinel: a lane is alive while it has taken any body edge);
  //   5. per-lane epilogue via the B2 accumulator merge (ordered);
  //   6. scalar tail for N % K, as E-BDL.
  (void)L; (void)Plan; (void)K; (void)F;
  return false;
}

// Partial mode: hoist ONLY the key load per hop; predicate the payload load
// behind the measured miss gate M*. New hypothesis (F5 kills it if NULL).
static bool emitPartialForm(Loop *L, const LanePlan &Plan, unsigned K,
                            double MStar, Function &F) {
  // TODO(E-BDL2 rung 3): requires a profiled miss-rate estimate for the
  // key-match branch. Gate: if profiled miss rate <= MStar, predicate the
  // payload (select); else fall back to Branchy. The gate parameter is a
  // champ5b lattice axis, so the TUNER — not a human — settles M*.
  (void)L; (void)Plan; (void)K; (void)MStar; (void)F;
  return false;
}

// --------------------------------------------------------------------------
// Pass entry
// --------------------------------------------------------------------------
static unsigned Applied = 0, Rejected = 0, Absent = 0;

PreservedAnalyses llvm::BatchedDependentLoad2Pass::run(
    Function &F, FunctionAnalysisManager &AM) {
  bool Verbose = getenv("EBDL2_VERBOSE") != nullptr;
  auto &LI = AM.getResult<LoopAnalysis>(F);

  SmallVector<Loop *, 16> Work;
  for (Loop *TL : LI)
    Work.push_back(TL);
  bool Changed = false;
  while (!Work.empty()) {
    Loop *L = Work.pop_back_val();
    for (Loop *Sub : L->getSubLoops())
      Work.push_back(Sub);
    if (!L->isInnermost())
      continue;

    // Stage 1: is there anything to batch at all?
    LanePlan Plan = planBranchyLane(L);
    if (!Plan.Rec) {
      ++Absent;
      if (Verbose)
        errs() << "bdl2 verdict=" << verdictCode(Verdict::PatternAbsent)
               << " loop=" << L->getHeader()->getName() << " fn=" << F.getName()
               << "\n";
      continue; // discovery loop routes BFS-class loops to the prefetch lever
    }

    // Stage 0 fast path: simple case (2-block, no internal branch) ->
    // the measured E-BDL emitter is the correct engine; keep it untouched
    // so the chase regression gate (P3) is guaranteed.
    if (L->getNumBlocks() == 2) {
      // TODO: delegate to BatchedDependentLoadPass::run logic (link
      // e_bdl_pass.cpp; it already checks all simple-case legality guards).
      ++Rejected; // skeleton: not linked yet
      continue;
    }

    // Stage 1 continued: branchy feasibility.
    // TODO: purity/single-exit/iteration-locality checks from planBranchyLane
    // notes; on failure -> RejectMultiBlock with the specific block named.

    // Stage 2: outer-loop phis (B2).
    // TODO: classify outer-header phis; unsupported accumulator ->
    // RejectAccumulator.

    // Stage 4: guard synthesis.
    bool Ok = false;
    switch (Mode) {
    case GuardMode::Select:  Ok = emitSelectForm(L, BatchK, F); break;
    case GuardMode::Branchy: Ok = emitBranchyForm(L, Plan, BatchK, F); break;
    case GuardMode::Partial:
      Ok = emitPartialForm(L, Plan, BatchK, MStar, F);
      break;
    }
    if (Ok) {
      ++Applied;
      Changed = true;
    } else {
      ++Rejected;
    }
  }
  (void)Verbose;
  return Changed ? PreservedAnalyses::none() : PreservedAnalyses::all();
}

} // namespace

// Plugin entry: opt -load-pass-plugin ... -passes='bdl2-<K>-<mode>'
// e.g. bdl2-16-branchy
extern "C" LLVM_ATTRIBUTE_WEAK PassPluginLibraryInfo llvmGetPassPluginInfo() {
  return {LLVM_PLUGIN_API_VERSION, "BatchedDependentLoad2",
          "0.1 (phase7 E-BDL2 skeleton)",
          [](PassBuilder &PB) {
            PB.registerPipelineParsingCallback(
                [](StringRef Name, FunctionPassManager &FPM,
                   ArrayRef<PassBuilder::PipelineElement>) {
                  unsigned K = 16;
                  GuardMode G = GuardMode::Branchy;
                  double MStar = 0.25;
                  if (!Name.consume_front("bdl2-"))
                    return false;
                  // parse "<K>-<mode>[-<M*%>]"
                  SmallVector<StringRef, 3> Parts;
                  Name.split(Parts, '-');
                  if (Parts.empty() || Parts[0].getAsInteger(10, K))
                    return false;
                  if (Parts.size() > 1) {
                    if (Parts[1] == "select") G = GuardMode::Select;
                    else if (Parts[1] == "branchy") G = GuardMode::Branchy;
                    else if (Parts[1] == "partial") G = GuardMode::Partial;
                    else return false;
                  }
                  if (Parts.size() > 2) {
                    unsigned Pct = 0;
                    if (Parts[2].getAsInteger(10, Pct))
                      return false;
                    MStar = Pct / 100.0;
                  }
                  FPM.addPass(llvm::BatchedDependentLoad2Pass(K, G, MStar));
                  return true;
                });
          }};
}
