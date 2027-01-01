//===- e_bdl_pass.cpp — BatchedDependentLoad prototype (simple case) ------===//
// Phase 7 engineering agent E-BDL. Design source: phase6/d5-compiler1.md
// (HeapSiteSplit/BatchedDependentLoad successor-pass design) and
// phase6/d5-compiler2.md §1 (executed falsifier: no shipped pass recovers
// more than ~6% of the 1.70x manual batch gap on the chained-probe workload).
//
// See e_bdl_pass.h for the SIMPLE-CASE contract. Emitted form, in C terms:
//
//   prologue: e_j = head[HASH(p[i0+j])]  for j = 0..K-1   (K independent
//             chain starts; the start computation is cloned per lane)
//   loop:     for each lane j:                            (fully unrolled)
//               if (e_j != SENTINEL) { use(e_j); e_j = A[e_j]; }
//             backedge while (any lane took a step)       (live-or test)
//   merge:    out[i0+j] = sum_j                            (per-lane epilogue)
//   tail:     the original scalar nest, entered for the remaining N % K items
//
// Legality guards (mission: "no stores to A in the loop" + simple case):
//   - zero stores/calls/volatile/atomics/FP anywhere in the inner loop;
//   - merge stores object-disjoint from every array the loop or its start
//     computation loads (the transform reorders per-item chain walks against
//     per-item merge stores, so any overlap would change results).
//
// LLVM New PM, LLVM 18-era APIs (works against both 18.0.0git from the built
// tree and the 18.1.8 release headers).
//===----------------------------------------------------------------------===//

#include "e_bdl_pass.h"

#include "llvm/ADT/DenseMap.h"
#include "llvm/ADT/SmallPtrSet.h"
#include "llvm/ADT/SmallVector.h"
#include "llvm/Analysis/LoopInfo.h"
#include "llvm/IR/BasicBlock.h"
#include "llvm/IR/Constants.h"
#include "llvm/IR/Dominators.h"
#include "llvm/IR/Instructions.h"
#include "llvm/IR/PassManager.h"
#include "llvm/Passes/PassBuilder.h"
#include "llvm/Passes/PassPlugin.h"
#include "llvm/Support/raw_ostream.h"
#include "llvm/Transforms/Utils/Cloning.h"
#include "llvm/Transforms/Utils/ValueMapper.h"

#include <string>

using namespace llvm;

namespace {

static bool Verbose = false;
static unsigned TransformsApplied = 0;
static unsigned TransformsRejected = 0;

// --------------------------------------------------------------------------
// Small helpers
// --------------------------------------------------------------------------

static bool isVolatileish(Instruction &I) {
  if (auto *LI = dyn_cast<LoadInst>(&I))
    return LI->isVolatile() || LI->isAtomic();
  if (auto *SI = dyn_cast<StoreInst>(&I))
    return SI->isVolatile() || SI->isAtomic();
  return isa<AtomicCmpXchgInst>(I) || isa<AtomicRMWInst>(I) ||
         isa<FenceInst>(I);
}

// Instructions permitted inside cloned pure regions.
static bool isCloneablePure(Instruction &I) {
  if (isVolatileish(I))
    return false;
  if (isa<StoreInst>(I) || isa<CallBase>(I) || isa<AllocaInst>(I) ||
      isa<VAArgInst>(I) || isa<LandingPadInst>(I) || isa<ResumeInst>(I) ||
      isa<InvokeInst>(I) || isa<FuncletPadInst>(I))
    return false;
  return !I.mayThrow();
}

static bool touchesFP(Instruction &I) {
  if (I.getType()->isFPOrFPVectorTy())
    return true;
  for (Value *Op : I.operands())
    if (Op && Op->getType()->isFPOrFPVectorTy())
      return true;
  return false;
}

// Root object of a pointer value: strip casts, then GEPs. A phi (or any
// non-GEP producer) terminates the walk and is returned as-is.
static const Value *rootPointer(const Value *P) {
  const Value *V = P->stripPointerCasts();
  while (auto *G = dyn_cast<GEPOperator>(V))
    V = G->getOperand(0)->stripPointerCasts();
  return V;
}

static void cloneRange(ArrayRef<Instruction *> List, ValueToValueMapTy &VMap,
                       BasicBlock *To) {
  for (Instruction *I : List) {
    Instruction *C = I->clone();
    C->insertInto(To, To->end());
    VMap[I] = C;
    for (auto &Op : C->operands()) {
      auto Found = VMap.find(Op.get());
      if (Found != VMap.end())
        Op.set(Found->second);
    }
  }
}

// --------------------------------------------------------------------------
// Detection
// --------------------------------------------------------------------------

struct Nest {
  Loop *L, *O;
  BasicBlock *H;     // L header (exiting block)
  BasicBlock *Body;  // L body == latch
  BasicBlock *LPre;  // L preheader
  BasicBlock *LExit;

  BasicBlock *OH;    // O header (guard block)
  BasicBlock *OLatch;
  BasicBlock *OExit;
  BasicBlock *OPre;  // O preheader (outside O)

  BranchInst *HBr;   // L header branch
  bool BodyEdgeOnFalse;
  BranchInst *OBr;   // O guard branch (required: true -> in-loop)
  ICmpInst *HCond;   // L exit condition (header-local)
  ICmpInst *OCond;   // O guard condition
  PHINode *IPhi;     // O induction (%i)
  Instruction *INext;// %i.next = add %i, 1  (lives in OLatch)
  Value *IBound;     // O guard bound (invariant before O)

  SmallVector<PHINode *, 8> HPhis;    // L header phis
  SmallVector<PHINode *, 4> ExitPhis; // phis in OLatch fed from L header
  SmallVector<BasicBlock *, 8> StartBlocks;
  SmallVector<Instruction *, 32> StartInstrs; // OH(excl guard/term) .. LPre
  SmallVector<Instruction *, 32> MergeInstrs; // OLatch excl phi/i.next/term
};

static bool detect(Loop *L, DominatorTree &DT, Nest &N, std::string &Why) {
  Why.clear();
  auto reject = [&](const Twine &Msg) -> bool {
    Why = Msg.str();
    return false;
  };

  if (!L->isInnermost())
    return reject("not innermost");
  if (L->getNumBlocks() != 2)
    return reject("inner loop is not {header, body}");

  N.L = L;
  N.O = L->getParentLoop();
  if (!N.O)
    return reject("no parent (outer) loop");
  Loop *O = N.O;
  if (O->getSubLoopsVector().size() != 1)
    return reject("outer loop has other subloops");

  N.H = L->getHeader();
  N.LPre = L->getLoopPreheader();
  if (!N.LPre)
    return reject("inner loop has no dedicated preheader");
  N.LExit = L->getExitBlock();
  if (!N.LExit)
    return reject("multiple exit blocks");

  // ---- header: conditional branch to body and exit ----
  auto *HBr = dyn_cast<BranchInst>(N.H->getTerminator());
  if (!HBr || !HBr->isConditional())
    return reject("header terminator is not a conditional branch");
  if (HBr->getSuccessor(0) == N.LExit)
    N.Body = HBr->getSuccessor(1);
  else if (HBr->getSuccessor(1) == N.LExit)
    N.Body = HBr->getSuccessor(0);
  else
    return reject("header branch has no edge to the exit block");
  N.BodyEdgeOnFalse = (HBr->getSuccessor(1) == N.Body);
  if (L->getLoopLatch() != N.Body)
    return reject("body is not the single latch");
  N.HBr = HBr;

  auto *HCond = dyn_cast<ICmpInst>(HBr->getCondition());
  if (!HCond || HCond->getParent() != N.H)
    return reject("exit condition is not an icmp defined in the header");
  N.HCond = HCond;

  // ---- header phis: every one advanced by a body-defined value ----
  for (Instruction &I : *N.H) {
    auto *P = dyn_cast<PHINode>(&I);
    if (!P)
      continue;
    if (P->getNumIncomingValues() != 2)
      return reject("header phi with != 2 incoming values");
    Value *LatchVal = P->getIncomingValueForBlock(N.Body);
    if (!isa<Instruction>(LatchVal) ||
        cast<Instruction>(LatchVal)->getParent() != N.Body)
      return reject("header phi not advanced from the body block");
    if (!P->getIncomingValueForBlock(N.LPre))
      return reject("header phi missing preheader incoming");
    N.HPhis.push_back(P);
  }
  if (N.HPhis.empty())
    return reject("no induction phi in header");

  // ---- header non-phi instructions: pure address/load/cmp computation ----
  for (Instruction &I : *N.H) {
    if (isa<PHINode>(I) || I.isTerminator())
      continue;
    if (!isCloneablePure(I))
      return reject("impure instruction in header");
    if (touchesFP(I))
      return reject("FP arithmetic in header");
  }

  // ---- body: straight-line, store-free (the legality guard) ----
  if (!N.Body->phis().empty())
    return reject("phi in body block");
  for (Instruction &I : *N.Body) {
    if (I.isTerminator())
      continue;
    if (!isCloneablePure(I))
      return reject("store/call/atomic in inner loop");
    if (touchesFP(I))
      return reject("FP arithmetic in inner loop");
  }

  // ---- outer loop structure ----
  N.OH = O->getHeader();
  N.OLatch = O->getLoopLatch();
  N.OExit = O->getExitBlock();
  if (!N.OLatch || !N.OExit)
    return reject("outer loop lacks a single latch/exit");
  if (N.LExit != N.OLatch)
    return reject("inner exit block is not the outer latch");
  N.OPre = O->getLoopPreheader();
  if (!N.OPre)
    return reject("outer loop has no dedicated preheader");

  auto *OBr = dyn_cast<BranchInst>(N.OH->getTerminator());
  if (!OBr || !OBr->isConditional())
    return reject("outer header terminator is not conditional");
  if (OBr->getSuccessor(0) == N.OExit)
    return reject("outer guard must branch into the loop on the true edge");
  N.OBr = OBr;
  auto *OCond = dyn_cast<ICmpInst>(OBr->getCondition());
  if (!OCond || OCond->getParent() != N.OH)
    return reject("outer guard is not an icmp defined in the outer header");
  N.OCond = OCond;

  // Outer induction: exactly one phi, advanced by +1 in the latch.
  PHINode *IPhi = nullptr;
  for (Instruction &I : *N.OH)
    if (auto *P = dyn_cast<PHINode>(&I)) {
      if (IPhi)
        return reject("outer header has multiple phis");
      IPhi = P;
    }
  if (!IPhi)
    return reject("outer header has no induction phi");
  N.IPhi = IPhi;
  Value *LatchInc = IPhi->getIncomingValueForBlock(N.OLatch);
  auto *Add = dyn_cast<BinaryOperator>(LatchInc);
  if (!Add || Add->getOpcode() != Instruction::Add)
    return reject("outer induction not advanced by an add in the latch");
  if (Add->getOperand(0) != (Value *)IPhi)
    return reject("outer induction add has unexpected form");
  auto *StepC = dyn_cast<ConstantInt>(Add->getOperand(1));
  if (!StepC || !StepC->isOne())
    return reject("outer induction step is not +1");
  N.INext = Add;

  // Guard: icmp on %i against a bound defined outside O.
  if (N.OCond->getOperand(0) != (Value *)IPhi)
    return reject("outer guard does not test the induction variable");
  N.IBound = N.OCond->getOperand(1);
  ICmpInst::Predicate Pred = N.OCond->getPredicate();
  if (Pred != ICmpInst::ICMP_ULT && Pred != ICmpInst::ICMP_SLT)
    return reject("outer guard predicate must be ult or slt");
  if (auto *BI = dyn_cast<Instruction>(N.IBound))
    if (O->contains(BI->getParent()) || !DT.dominates(BI->getParent(), N.OPre))
      return reject("guard bound is not defined before the outer loop");

  // ---- start chain: OH -> ... -> LPre, pure, single-successor ----
  N.StartBlocks.clear();
  BasicBlock *B = N.OH;
  while (B != N.LPre) {
    auto *Br = dyn_cast<BranchInst>(B->getTerminator());
    if (!Br)
      return reject("start chain block does not end in a branch");
    if (B != N.OH) {
      if (Br->isConditional())
        return reject("start chain block is not a straight-line branch");
      if (!B->phis().empty())
        return reject("phi in start chain block");
    }
    N.StartBlocks.push_back(B);
    B = Br->getSuccessor(0); // OH: the guard's in-loop edge
    if (!O->contains(B))
      return reject("start chain leaves the outer loop");
    if (N.StartBlocks.size() > 32)
      return reject("start chain too deep");
  }
  N.StartBlocks.push_back(N.LPre);

  N.StartInstrs.clear();
  for (BasicBlock *SB : N.StartBlocks) {
    for (Instruction &I : *SB) {
      if (I.isTerminator())
        continue;
      if (isa<PHINode>(I)) {
        if (SB == N.OH && &I == (Instruction *)IPhi)
          continue; // the induction phi is re-created per group
        return reject("unexpected phi in start region");
      }
      if (&I == (Instruction *)N.OCond)
        continue; // the guard condition stays in the original header
      if (!isCloneablePure(I))
        return reject("impure instruction in start region");
      if (touchesFP(I))
        return reject("FP arithmetic in start region");
      N.StartInstrs.push_back(&I);
    }
  }

  // ---- merge region: OLatch (= LExit) ----
  N.MergeInstrs.clear();
  for (Instruction &I : *N.OLatch) {
    if (I.isTerminator() || &I == N.INext)
      continue;
    if (auto *P = dyn_cast<PHINode>(&I)) {
      if (P->getNumIncomingValues() != 1)
        return reject("latch phi with != 1 incoming (LCSSA form required)");
      if (P->getIncomingBlock(0) != N.H)
        return reject("latch phi not fed from the inner header");
      Value *V = P->getIncomingValue(0);
      if (!isa<PHINode>(V) || cast<PHINode>(V)->getParent() != N.H)
        return reject("latch phi fed by a non-header value");
      N.ExitPhis.push_back(P);
      continue;
    }
    if (isa<CallBase>(I) || touchesFP(I) || isVolatileish(I))
      return reject("call/FP/volatile in merge region");
    if (auto *SI = dyn_cast<StoreInst>(&I)) {
      if (SI->isVolatile() || SI->isAtomic())
        return reject("volatile/atomic store in merge region");
    } else if (!isCloneablePure(I)) {
      return reject("impure instruction in merge region");
    }
    N.MergeInstrs.push_back(&I);
  }

  // ---- operand provenance scan ----
  // Every operand must be: a non-instruction (constant/global/argument),
  // the outer induction phi, a start-region instruction, a header
  // instruction (start/body regions only — the merge region must go through
  // LCSSA phis), a latch phi (merge region only), another merge instruction
  // (merge region only), or a value defined outside O.
  SmallPtrSet<Instruction *, 32> StartSet(N.StartInstrs.begin(),
                                          N.StartInstrs.end());
  SmallPtrSet<Instruction *, 32> MergeSet(N.MergeInstrs.begin(),
                                          N.MergeInstrs.end());
  SmallVector<Instruction *, 16> HNonPhi;
  for (Instruction &I : *N.H)
    if (!isa<PHINode>(I) && !I.isTerminator())
      HNonPhi.push_back(&I);
  SmallVector<Instruction *, 16> BodyInstrs;
  for (Instruction &I : *N.Body)
    if (!I.isTerminator())
      BodyInstrs.push_back(&I);
  SmallPtrSet<Instruction *, 16> BodySet(BodyInstrs.begin(),
                                         BodyInstrs.end());
  auto definedOutsideO = [&](Value *V) -> bool {
    auto *I = dyn_cast<Instruction>(V);
    return !I || !O->contains(I->getParent());
  };
  auto checkOperands = [&](ArrayRef<Instruction *> List, bool AllowHInstrs,
                           const SmallPtrSetImpl<Instruction *> &Internals)
      -> bool {
    for (Instruction *I : List) {
      for (Value *Op : I->operands()) {
        if (!isa<Instruction>(Op))
          continue; // constants, globals, arguments
        Instruction *OI = cast<Instruction>(Op);
        if (OI == IPhi)
          continue;
        if (StartSet.count(OI))
          continue;
        if (Internals.count(OI))
          continue;
        if (AllowHInstrs && OI->getParent() == N.H)
          continue;
        if (!AllowHInstrs && isa<PHINode>(OI) && OI->getParent() == N.H)
          continue; // merge may reference header phis directly (bypassed LCSSA)
        if (isa<PHINode>(OI) && OI->getParent() == N.OLatch)
          continue;
        if (definedOutsideO(Op))
          continue;
        if (getenv("EBDL_DEBUG_OP"))
          errs() << "[bdl][dbg] bad operand '" << *Op << "' of '"
                 << *I << "'\n";
        return false;
      }
    }
    return true;
  };
  SmallPtrSet<Instruction *, 0> Empty;
  if (!checkOperands(N.StartInstrs, false, Empty))
    return reject("start region uses an unsupported value");
  if (!checkOperands(HNonPhi, true, Empty))
    return reject("header computation uses an unsupported value");
  if (!checkOperands(BodyInstrs, true, BodySet))
    return reject("body uses an unsupported value");
  if (!checkOperands(N.MergeInstrs, false, MergeSet))
    return reject("merge region uses an unsupported value");

  // ---- aliasing guard: merge stores must not touch any array the loop or
  // its start computation loads. The transform reorders per-item chain walks
  // against per-item merge stores, so any overlap would change results.
  SmallPtrSet<const Value *, 16> LoadRoots;
  auto addRoots = [&](ArrayRef<Instruction *> List) {
    for (Instruction *I : List)
      for (Value *Op : I->operands()) {
        if (!Op || !Op->getType()->isPointerTy())
          continue;
        const Value *R = rootPointer(Op);
        if (!isa<PHINode>(R))
          LoadRoots.insert(R);
      }
  };
  addRoots(N.StartInstrs);
  addRoots(HNonPhi);
  addRoots(BodyInstrs);
  for (Instruction *I : N.MergeInstrs)
    if (auto *SI = dyn_cast<StoreInst>(I)) {
      const Value *R = rootPointer(SI->getPointerOperand());
      if (!isa<GlobalValue>(R))
        return reject("merge store base is not a global object");
      if (LoadRoots.count(R))
        return reject("merge store aliases an array loaded by the loop");
    }

  return true;
}

// --------------------------------------------------------------------------
// Transform
// --------------------------------------------------------------------------

static bool tryTransform(const Nest &N, Function &F, unsigned K) {
  BasicBlock *OPre = N.OPre, *OH = N.OH;
  Type *ITy = N.IPhi->getType();
  LLVMContext &Ctx = F.getContext();

  // ---- create blocks, laid out before the original outer header ----
  auto NewBB = [&](const Twine &Name) {
    return BasicBlock::Create(Ctx, Name, &F, OH);
  };
  BasicBlock *O2H = NewBB("bdl.o2header");
  BasicBlock *O2ToTail = NewBB("bdl.o2totail");
  BasicBlock *O2Body = NewBB("bdl.o2body");
  BasicBlock *BLH = NewBB("bdl.header");
  SmallVector<BasicBlock *, 8> CkB, BdB, MgB;
  for (unsigned j = 0; j < K; ++j) {
    CkB.push_back(NewBB("bdl.lane" + Twine(j) + ".check"));
    BdB.push_back(NewBB("bdl.lane" + Twine(j) + ".body"));
    MgB.push_back(NewBB("bdl.lane" + Twine(j) + ".merge"));
  }
  BasicBlock *BLExit = NewBB("bdl.exit");

  // ---- O2 header: group guard ----
  Value *IInit = N.IPhi->getIncomingValueForBlock(OPre);
  PHINode *I2 = PHINode::Create(ITy, 2, "bdl.i2", O2H);
  I2->addIncoming(IInit, OPre);
  I2->addIncoming(PoisonValue::get(ITy), BLExit); // patched below

  ICmpInst::Predicate Pred = N.OCond->getPredicate();
  ICmpInst::Predicate BatchPred = Pred == ICmpInst::ICMP_ULT
                                      ? ICmpInst::ICMP_ULE
                                      : ICmpInst::ICMP_SLE;
  Value *IK = BinaryOperator::CreateAdd(I2, ConstantInt::get(ITy, K), "bdl.iK",
                                        O2H);
  Value *CanBatch =
      new ICmpInst(*O2H, BatchPred, IK, N.IBound, "bdl.canbatch");
  BranchInst::Create(O2Body, O2ToTail, CanBatch, O2H);

  // ---- tail path ----
  BranchInst::Create(OH, O2ToTail);

  // ---- O2 body: per-lane start computations (cloned with i -> i2+j) ----
  // NB: ValueMap is non-movable, so the per-lane maps live behind unique_ptr.
  SmallVector<std::unique_ptr<ValueToValueMapTy>, 8> LaneMaps;
  SmallVector<Value *, 8> IJs;
  for (unsigned j = 0; j < K; ++j)
    IJs.push_back(BinaryOperator::CreateAdd(I2, ConstantInt::get(ITy, j),
                                            "bdl.i" + Twine(j), O2Body));
  for (unsigned j = 0; j < K; ++j) {
    LaneMaps.push_back(std::make_unique<ValueToValueMapTy>());
    ValueToValueMapTy &VM = *LaneMaps[j];
    VM[N.IPhi] = IJs[j];
    cloneRange(N.StartInstrs, VM, O2Body);
  }
  BranchInst::Create(BLH, O2Body);

  // ---- batch loop ----
  // Header phis per lane (init = lane-j start clone; backedge patched).
  SmallVector<SmallVector<PHINode *, 8>, 8> LanePhis(K);
  for (unsigned j = 0; j < K; ++j)
    LanePhis[j].resize(N.HPhis.size());
  for (unsigned p = 0; p < N.HPhis.size(); ++p) {
    PHINode *P = N.HPhis[p];
    for (unsigned j = 0; j < K; ++j) {
      PHINode *NP = PHINode::Create(P->getType(), 2,
                                    P->getName() + ".l" + Twine(j), BLH);
      Value *InitV = P->getIncomingValueForBlock(N.LPre);
      Value *InitM = InitV;
      if (isa<Instruction>(InitV)) {
        auto Found = (*LaneMaps[j]).find(InitV);
        if (Found != (*LaneMaps[j]).end())
          InitM = Found->second;
      }
      NP->addIncoming(InitM, O2Body);
      NP->addIncoming(PoisonValue::get(P->getType()), MgB[K - 1]); // patched
      LanePhis[j][p] = NP;
    }
  }

  SmallVector<DenseMap<PHINode *, PHINode *>, 8> MergePhi(K);
  SmallVector<Value *, 8> Conds(K);
  BranchInst::Create(CkB[0], BLH); // after the header phis
  for (unsigned j = 0; j < K; ++j) {
    ValueToValueMapTy VM;
    for (auto KV : *LaneMaps[j])
      VM[KV.first] = KV.second;
    for (unsigned p = 0; p < N.HPhis.size(); ++p)
      VM[N.HPhis[p]] = LanePhis[j][p];

    // check block: clone every header non-phi instruction
    SmallVector<Instruction *, 16> HNonPhi;
    for (Instruction &I : *N.H)
      if (!isa<PHINode>(I) && !I.isTerminator())
        HNonPhi.push_back(&I);
    cloneRange(HNonPhi, VM, CkB[j]);
    Value *CondC = VM.lookup(N.HCond);
    assert(CondC && "exit condition not cloned");

    // branch: cond -> merge (idle), !cond -> body; original: cond -> LExit,
    // !cond -> Body. The idle path joins the merge directly (the merge phi's
    // idle incoming is the unchanged lane state), so no idle block is needed.
    if (N.BodyEdgeOnFalse)
      BranchInst::Create(MgB[j], BdB[j], CondC, CkB[j]);
    else
      BranchInst::Create(BdB[j], MgB[j], CondC, CkB[j]);

    // body block: clone body non-terminator instructions
    SmallVector<Instruction *, 16> BodyI;
    for (Instruction &I : *N.Body)
      if (!I.isTerminator())
        BodyI.push_back(&I);
    cloneRange(BodyI, VM, BdB[j]);
    BranchInst::Create(MgB[j], BdB[j]);

    // merge block: one phi per header phi (advanced vs idle-unchanged)
    for (unsigned p = 0; p < N.HPhis.size(); ++p) {
      PHINode *P = N.HPhis[p];
      Value *LatchV = P->getIncomingValueForBlock(N.Body);
      Value *Upd = VM.lookup(LatchV);
      assert(Upd && "body value not mapped");
      PHINode *MP =
          PHINode::Create(P->getType(), 2, P->getName() + ".n" + Twine(j),
                          MgB[j]);
      MP->addIncoming(Upd, BdB[j]);
      MP->addIncoming(LanePhis[j][p], CkB[j]);
      MergePhi[j][P] = MP;
    }
    if (j + 1 < K)
      BranchInst::Create(CkB[j + 1], MgB[j]);

    // Record this lane's check condition; the live-or fold happens below in
    // the backedge source block. A lane takes its body edge when cond is
    // false (BodyEdgeOnFalse) or true.
    Conds[j] = CondC;
  }
  // Fold the live-or test in the last merge block (the backedge source).
  // A round makes progress iff at least one lane took its body edge; if no
  // lane did, every state is frozen and the loop exits — exactly the
  // original drain semantics.
  auto laneAlive = [&](unsigned j) -> Value * {
    if (N.BodyEdgeOnFalse)
      return BinaryOperator::CreateNot(Conds[j], "bdl.alive" + Twine(j),
                                       MgB[K - 1]);
    return Conds[j];
  };
  Value *Any = laneAlive(0);
  for (unsigned j = 1; j < K; ++j)
    Any = BinaryOperator::Create(Instruction::Or, Any, laneAlive(j),
                                 "bdl.any" + Twine(j), MgB[K - 1]);
  BranchInst::Create(BLH, BLExit, Any, MgB[K - 1]);

  // ---- BLExit: per-lane merge clones + group step ----
  for (unsigned j = 0; j < K; ++j) {
    ValueToValueMapTy VM;
    for (auto KV : *LaneMaps[j])
      VM[KV.first] = KV.second;
    for (PHINode *Q : N.ExitPhis) {
      auto *V = cast<PHINode>(Q->getIncomingValue(0));
      auto Found = MergePhi[j].find(V);
      assert(Found != MergePhi[j].end() && "exit phi tracks unknown phi");
      VM[Q] = Found->second;
    }
    // Direct (LCSSA-bypassing) header-phi references in the merge region map
    // to the lane's final (merge-block) values.
    for (unsigned p = 0; p < N.HPhis.size(); ++p)
      VM[N.HPhis[p]] = MergePhi[j][N.HPhis[p]];
    cloneRange(N.MergeInstrs, VM, BLExit);
  }
  Value *I2Next = BinaryOperator::CreateAdd(I2, ConstantInt::get(ITy, K),
                                            "bdl.i2.next", BLExit);
  BranchInst::Create(O2H, BLExit);

  // Patch phi backedges now that the values exist.
  I2->setIncomingValue(1, I2Next); // the BLExit incoming
  for (unsigned p = 0; p < N.HPhis.size(); ++p)
    for (unsigned j = 0; j < K; ++j)
      LanePhis[j][p]->setIncomingValue(1, MergePhi[j][N.HPhis[p]]);

  // ---- rewire the original outer loop into the scalar tail ----
  // OPre now feeds O2 instead of the original outer header.
  Instruction *OPreTerm = OPre->getTerminator();
  for (unsigned i = 0, e = OPreTerm->getNumSuccessors(); i != e; ++i)
    if (OPreTerm->getSuccessor(i) == OH)
      OPreTerm->setSuccessor(i, O2H);
  // The outer induction phi loses the OPre edge and gains the O2 exit edge.
  int Idx = N.IPhi->getBasicBlockIndex(OPre);
  assert(Idx >= 0 && "outer phi incoming from preheader missing");
  N.IPhi->removeIncomingValue(Idx, false);
  N.IPhi->addIncoming(I2, O2ToTail);

  ++TransformsApplied;
  if (Verbose)
    errs() << "[bdl] transformed nest: outer='" << OH->getName()
           << "' inner='" << N.H->getName() << "' K=" << K << "\n";
  return true;
}

} // namespace

// --------------------------------------------------------------------------
// Pass entry point
// --------------------------------------------------------------------------

PreservedAnalyses
llvm::BatchedDependentLoadPass::run(Function &F, FunctionAnalysisManager &AM) {
  Verbose = getenv("EBDL_VERBOSE") != nullptr;

  auto &LI = AM.getResult<LoopAnalysis>(F);
  auto &DT = AM.getResult<DominatorTreeAnalysis>(F);

  SmallVector<Loop *, 16> Candidates;
  SmallVector<Loop *, 16> Work;
  for (Loop *TL : LI)
    Work.push_back(TL);
  while (!Work.empty()) {
    Loop *Cur = Work.pop_back_val();
    if (Cur->isInnermost())
      Candidates.push_back(Cur);
    for (Loop *Sub : Cur->getSubLoops())
      Work.push_back(Sub);
  }

  bool Changed = false;
  std::string Why;
  for (Loop *L : Candidates) {
    Nest N;
    if (!detect(L, DT, N, Why)) {
      ++TransformsRejected;
      if (Verbose)
        errs() << "[bdl] rejected loop '" << L->getHeader()->getName()
               << "' in @" << F.getName() << ": " << Why << "\n";
      continue;
    }
    Changed |= tryTransform(N, F, BatchK);
  }
  return Changed ? PreservedAnalyses::none() : PreservedAnalyses::all();
}

// Plugin entry point: usable as `opt -load-pass-plugin ... -passes='...,bdl'`.
extern "C" LLVM_ATTRIBUTE_WEAK PassPluginLibraryInfo llvmGetPassPluginInfo() {
  return {LLVM_PLUGIN_API_VERSION, "BatchedDependentLoad",
          "0.1 (phase7 E-BDL prototype)",
          [](PassBuilder &PB) {
            PB.registerPipelineParsingCallback(
                [](StringRef Name, FunctionPassManager &FPM,
                   ArrayRef<PassBuilder::PipelineElement>) {
                  if (Name != "bdl" && Name != "bdl8")
                    return false;
                  FPM.addPass(llvm::BatchedDependentLoadPass(8));
                  return true;
                });
          }};
}
