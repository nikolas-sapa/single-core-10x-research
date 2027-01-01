//===- p8_bdl2_pass.cpp — BatchedDependentLoad 2 (E-BDL2) -----------------===//
// Phase 8 engineering agent E-BDL2. Generalization of the measured E-BDL
// pass: multi-block inner loops (B1 guard synthesis for control flow),
// accumulator classification (B2, OFF), machine-readable verdicts (B3).
// Detection + simple-case emission structurally inherited from
// phase7/raw/e_bdl_pass.cpp (E-BDL, measured 1.90x on the chase).
//===----------------------------------------------------------------------===//

#include "p8_bdl2_pass.h"

#include "llvm/ADT/DenseMap.h"
#include "llvm/ADT/SmallPtrSet.h"
#include "llvm/ADT/SmallVector.h"
#include "llvm/Analysis/LoopInfo.h"
#include "llvm/Analysis/ValueTracking.h"
#include "llvm/IR/BasicBlock.h"
#include "llvm/IR/Constants.h"
#include "llvm/IR/Dominators.h"
#include "llvm/IR/Instructions.h"
#include "llvm/IR/PassManager.h"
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
// Small helpers (verbatim from e_bdl_pass.cpp)
// --------------------------------------------------------------------------

static bool isVolatileish(Instruction &I) {
  if (auto *LI = dyn_cast<LoadInst>(&I))
    return LI->isVolatile() || LI->isAtomic();
  if (auto *SI = dyn_cast<StoreInst>(&I))
    return SI->isVolatile() || SI->isAtomic();
  return isa<AtomicCmpXchgInst>(I) || isa<AtomicRMWInst>(I) ||
         isa<FenceInst>(I);
}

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

// B2 classifier: is this outer-header phi an item-scoped accumulator?
// Preheader incoming = the identity of the latch-side combine (0 for add,
// all-ones for and, 0 for or/xor, 1 for mul), latch incoming defined in the
// merge region. Classification ONLY — transform support is OFF this rung.
static bool isItemScopedAccumulator(PHINode *P, Loop *O,
                                    BasicBlock *OLatch) {
  if (P->getNumIncomingValues() != 2)
    return false;
  if (!P->getType()->isIntegerTy())
    return false;
  Value *Pre = P->getIncomingValueForBlock(O->getLoopPreheader());
  Value *LatchV = P->getIncomingValueForBlock(OLatch);
  auto *PreC = dyn_cast<ConstantInt>(Pre);
  if (!PreC)
    return false; // identity must be a constant (0 / 1 / -1)
  if (!isa<Instruction>(LatchV) ||
      !O->contains(cast<Instruction>(LatchV)->getParent()))
    return false;
  // The merge-region def should combine the phi with something loaded this
  // item; any integer binop whose first operand is the phi itself qualifies
  // as item-scoped under the identity reset above.
  auto *BO = dyn_cast<BinaryOperator>(LatchV);
  if (!BO)
    return false;
  unsigned BitW = P->getType()->getIntegerBitWidth();
  switch (BO->getOpcode()) {
  case Instruction::Add:
  case Instruction::Or:
  case Instruction::Xor:
    return PreC->isZero();
  case Instruction::Mul:
    return PreC->isOne();
  case Instruction::And:
    return PreC->isAllOnesValue() ||
           (BitW <= 64 && PreC->getZExtValue() == (1ULL << BitW) - 1);
  default:
    return false;
  }
}

// Is this header phi transitively advanced by a load? (PATTERN_ABSENT test.)
static bool isLoadFed(PHINode *P, BasicBlock *Latch, Loop *L) {
  Value *V = P->getIncomingValueForBlock(Latch);
  SmallPtrSet<Value *, 32> Seen;
  for (unsigned Depth = 0; V && Depth < 64; ++Depth) {
    if (isa<LoadInst>(V))
      return true;
    auto *I = dyn_cast<Instruction>(V);
    if (!I || !L->contains(I->getParent()))
      return false;
    if (!Seen.insert(V).second)
      return false;
    // Follow the first in-loop operand (phi -> phi, phi -> load, add -> phi).
    Value *Next = nullptr;
    for (Value *Op : I->operands()) {
      auto *OI = dyn_cast<Instruction>(Op);
      if (OI && L->contains(OI->getParent())) {
        Next = Op;
        break;
      }
    }
    V = Next;
  }
  return false;
}

// --------------------------------------------------------------------------
// Detection (generalized: multi-block inner loop)
// --------------------------------------------------------------------------

struct Nest {
  Loop *L, *O;
  BasicBlock *H;    // L header (the only exiting block)
  BasicBlock *Latch;// L latch (unique, != H, unconditional backedge)
  BasicBlock *LPre;
  BasicBlock *LExit;

  BasicBlock *OH, *OLatch, *OExit, *OPre;
  BranchInst *HBr;
  bool BodyEdgeOnFalse;
  BranchInst *OBr;
  ICmpInst *HCond;
  ICmpInst *OCond;
  PHINode *IPhi;
  Instruction *INext;
  Value *IBound;

  SmallVector<PHINode *, 8> HPhis;
  SmallVector<PHINode *, 4> ExitPhis;
  SmallVector<BasicBlock *, 8> StartBlocks;
  SmallVector<Instruction *, 32> StartInstrs;
  SmallVector<Instruction *, 32> MergeInstrs;
  SmallVector<BasicBlock *, 8> LoopBlocks; // L blocks (header + diamond)
};

static bool detect2(Loop *L, DominatorTree &DT, Nest &N, std::string &Why) {
  Why.clear();
  auto reject = [&](const Twine &Msg) -> bool {
    Why = Msg.str();
    return false;
  };

  if (!L->isInnermost())
    return reject("not innermost");
  if (L->getNumBlocks() < 2)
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

  // B1 relaxation: the header must be the ONLY exiting block and there must
  // be exactly ONE exit block (the key-match branch may not leave the loop).
  if (L->getExitingBlock() != N.H)
    return reject("inner loop has an exiting block other than the header");
  N.LExit = L->getExitBlock();
  if (!N.LExit)
    return reject("multiple exit blocks");

  N.Latch = L->getLoopLatch();
  if (!N.Latch)
    return reject("inner loop has no unique latch");
  if (N.Latch == N.H)
    return reject("inner latch is the header");
  auto *LatchBr = dyn_cast<BranchInst>(N.Latch->getTerminator());
  if (!LatchBr || LatchBr->isConditional() ||
      LatchBr->getSuccessor(0) != N.H)
    return reject("latch does not unconditionally branch to the header");

  // Loop block census: header + diamond blocks, diamond in dominator order.
  N.LoopBlocks.clear();
  for (BasicBlock *BB : L->blocks())
    N.LoopBlocks.push_back(BB);
  // Diamond = every loop block except the header; every diamond block must
  // be dominated by the header (LoopInfo guarantees) and every diamond
  // successor must stay inside the loop (single-exit check below covers the
  // header; this covers mid-loop exits).
  for (BasicBlock *BB : N.LoopBlocks) {
    if (BB == N.H)
      continue;
    for (BasicBlock *Succ : successors(BB))
      if (!L->contains(Succ))
        return reject("diamond block exits the inner loop");
  }

  // ---- header: conditional branch to body and exit ----
  auto *HBr = dyn_cast<BranchInst>(N.H->getTerminator());
  if (!HBr || !HBr->isConditional())
    return reject("header terminator is not a conditional branch");
  BasicBlock *Body = nullptr;
  if (HBr->getSuccessor(0) == N.LExit)
    Body = HBr->getSuccessor(1);
  else if (HBr->getSuccessor(1) == N.LExit)
    Body = HBr->getSuccessor(0);
  else
    return reject("header branch has no edge to the exit block");
  if (!L->contains(Body))
    return reject("header body edge leaves the inner loop");
  N.BodyEdgeOnFalse = (HBr->getSuccessor(1) == Body);
  N.HBr = HBr;

  auto *HCond = dyn_cast<ICmpInst>(HBr->getCondition());
  if (!HCond || HCond->getParent() != N.H)
    return reject("exit condition is not an icmp defined in the header");
  N.HCond = HCond;

  // ---- header phis: every one advanced from the latch side ----
  for (Instruction &I : *N.H) {
    auto *P = dyn_cast<PHINode>(&I);
    if (!P)
      continue;
    if (P->getNumIncomingValues() != 2)
      return reject("header phi with != 2 incoming values");
    Value *LatchVal = P->getIncomingValueForBlock(N.Latch);
    if (!isa<Instruction>(LatchVal) ||
        !L->contains(cast<Instruction>(LatchVal)->getParent()))
      return reject("header phi not advanced from inside the loop");
    if (!P->getIncomingValueForBlock(N.LPre))
      return reject("header phi missing preheader incoming");
    N.HPhis.push_back(P);
  }
  if (N.HPhis.empty())
    return reject("no induction phi in header");

  // ---- purity: header + every diamond block ----
  for (Instruction &I : *N.H) {
    if (isa<PHINode>(I) || I.isTerminator())
      continue;
    if (!isCloneablePure(I))
      return reject("impure instruction in header");
    if (touchesFP(I))
      return reject("FP arithmetic in header");
  }
  for (BasicBlock *BB : N.LoopBlocks) {
    if (BB == N.H)
      continue;
    for (Instruction &I : *BB) {
      if (I.isTerminator())
        continue;
      // B1: phis INSIDE the diamond are allowed (the key-match diamond's
      // latch phi merging the payload and skip paths). Their incoming
      // blocks must all be loop blocks (guaranteed for loop-internal
      // blocks; checked for safety).
      if (auto *P = dyn_cast<PHINode>(&I)) {
        for (unsigned i = 0; i < P->getNumIncomingValues(); ++i)
          if (!L->contains(P->getIncomingBlock(i)))
            return reject("diamond phi with an incoming block outside the "
                          "loop");
        continue;
      }
      if (!isCloneablePure(I))
        return reject("store/call/atomic in inner loop");
      if (touchesFP(I))
        return reject("FP arithmetic in inner loop");
    }
  }

  // ---- outer loop structure (unchanged from E-BDL) ----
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

  // Outer induction: exactly one phi (B2: >1 is classified, then rejected —
  // accumulator transform support is OFF this rung), advanced by +1.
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
    B = Br->getSuccessor(0);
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
          continue;
        return reject("unexpected phi in start region");
      }
      if (&I == (Instruction *)N.OCond)
        continue;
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

  // ---- operand provenance scan (generalized to all diamond blocks) ----
  SmallPtrSet<Instruction *, 32> StartSet(N.StartInstrs.begin(),
                                          N.StartInstrs.end());
  SmallPtrSet<Instruction *, 64> DiamondSet;
  for (BasicBlock *BB : N.LoopBlocks)
    for (Instruction &I : *BB)
      if (&I.getParent()->front() != &I || isa<PHINode>(I))
        DiamondSet.insert(&I);
  // NB: the set contains every loop instruction (header incl. phis); the
  // lane state phis re-created by the transform cover the header phis.
  SmallVector<Instruction *, 16> HNonPhi;
  for (Instruction &I : *N.H)
    if (!isa<PHINode>(I) && !I.isTerminator())
      HNonPhi.push_back(&I);
  auto definedOutsideO = [&](Value *V) -> bool {
    auto *I = dyn_cast<Instruction>(V);
    return !I || !O->contains(I->getParent());
  };
  auto checkOperands = [&](ArrayRef<Instruction *> List,
                           const SmallPtrSetImpl<Instruction *> &Internals)
      -> bool {
    for (Instruction *I : List) {
      for (Value *Op : I->operands()) {
        if (!isa<Instruction>(Op))
          continue;
        Instruction *OI = cast<Instruction>(Op);
        if (OI == IPhi)
          continue;
        if (StartSet.count(OI))
          continue;
        if (Internals.count(OI))
          continue;
        if (OI->getParent() == N.H)
          continue; // header phis and header instrs are lane-cloned
        if (isa<PHINode>(OI) && OI->getParent() == N.OLatch)
          continue;
        if (definedOutsideO(Op))
          continue;
        if (getenv("EBDL_DEBUG_OP"))
          errs() << "[bdl2][dbg] bad operand '" << *Op << "' of '" << *I
                 << "'\n";
        return false;
      }
    }
    return true;
  };
  SmallPtrSet<Instruction *, 0> Empty;
  if (!checkOperands(N.StartInstrs, Empty))
    return reject("start region uses an unsupported value");
  if (!checkOperands(HNonPhi, Empty))
    return reject("header computation uses an unsupported value");
  for (BasicBlock *BB : N.LoopBlocks) {
    if (BB == N.H)
      continue;
    SmallVector<Instruction *, 32> DI;
    for (Instruction &I : *BB)
      if (!I.isTerminator())
        DI.push_back(&I);
    if (!checkOperands(DI, DiamondSet))
      return reject("diamond block uses an unsupported value");
  }
  if (!checkOperands(N.MergeInstrs, MergeSetEmpty()))
    return reject("merge region uses an unsupported value");

  // ---- aliasing guard (unchanged) ----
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
  for (BasicBlock *BB : N.LoopBlocks) {
    if (BB == N.H)
      continue;
    SmallVector<Instruction *, 32> DI;
    for (Instruction &I : *BB)
      if (!I.isTerminator())
        DI.push_back(&I);
    addRoots(DI);
  }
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
// Profitability model (aliasing + spill risk). Advisory: recorded on every
// verdict; HIGH spill risk does not reject (champ5b measures K instead) but
// is logged so the K axis can be read against the model.
// --------------------------------------------------------------------------

static const char *spillRisk(const Nest &N, unsigned K) {
  // Live state per lane: header phis (cursor + accumulator) + the per-lane
  // key/start values that must persist across hops (start-region loads the
  // diamond reads back = conservative +2).
  unsigned LivePerLane = (unsigned)N.HPhis.size() + 2;
  unsigned Live = LivePerLane * K;
  // AArch64 GPR budget after fixed registers, per the codegen checks:
  // ~24 usable integer registers at -O2 before pressure forces spills.
  if (Live <= 24)
    return "LOW";
  if (Live <= 48)
    return "MED";
  return "HIGH";
}

// --------------------------------------------------------------------------
// Transform
// --------------------------------------------------------------------------

static bool tryTransform2(const Nest &N, Function &F, unsigned K,
                          BDL2Guard Guard) {
  BasicBlock *OPre = N.OPre, *OH = N.OH;
  Type *ITy = N.IPhi->getType();
  LLVMContext &Ctx = F.getContext();

  auto NewBB = [&](const Twine &Name) {
    return BasicBlock::Create(Ctx, Name, &F, OH);
  };
  BasicBlock *O2H = NewBB("bdl.o2header");
  BasicBlock *O2ToTail = NewBB("bdl.o2totail");
  BasicBlock *O2Body = NewBB("bdl.o2body");
  BasicBlock *BLH = NewBB("bdl.header");
  SmallVector<BasicBlock *, 8> CkB, MgB;
  for (unsigned j = 0; j < K; ++j) {
    CkB.push_back(NewBB("bdl.lane" + Twine(j) + ".check"));
    MgB.push_back(NewBB("bdl.lane" + Twine(j) + ".merge"));
  }
  BasicBlock *BLExit = NewBB("bdl.exit");

  // ---- O2 header: group guard (verbatim from E-BDL) ----
  Value *IInit = N.IPhi->getIncomingValueForBlock(OPre);
  PHINode *I2 = PHINode::Create(ITy, 2, "bdl.i2", O2H);
  I2->addIncoming(IInit, OPre);
  I2->addIncoming(PoisonValue::get(ITy), BLExit);

  ICmpInst::Predicate Pred = N.OCond->getPredicate();
  ICmpInst::Predicate BatchPred = Pred == ICmpInst::ICMP_ULT
                                      ? ICmpInst::ICMP_ULE
                                      : ICmpInst::ICMP_SLE;
  Value *IK = BinaryOperator::CreateAdd(I2, ConstantInt::get(ITy, K), "bdl.iK",
                                        O2H);
  Value *CanBatch =
      new ICmpInst(*O2H, BatchPred, IK, N.IBound, "bdl.canbatch");
  BranchInst::Create(O2Body, O2ToTail, CanBatch, O2H);
  BranchInst::Create(OH, O2ToTail);

  // ---- O2 body: per-lane start computations ----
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
      NP->addIncoming(PoisonValue::get(P->getType()), MgB[K - 1]);
      LanePhis[j][p] = NP;
    }
  }

  // Diamond block clones: block map + instruction map per lane.
  auto cloneDiamond = [&](unsigned j, ValueToValueMapTy &VM,
                          DenseMap<BasicBlock *, BasicBlock *> &BMap,
                          bool FuseSelect) -> BasicBlock * {
    // Phase 1: create the blocks and clone every instruction (operands
    // fixed in phase 2, so cross-block forward references resolve).
    for (BasicBlock *BB : N.LoopBlocks) {
      if (BB == N.H)
        continue;
      BasicBlock *NB = BasicBlock::Create(
          Ctx, "bdl.lane" + Twine(j) + "." + BB->getName(), &F, OH);
      BMap[BB] = NB;
      for (Instruction &I : *BB) {
        if (FuseSelect && I.isTerminator())
          continue; // terminators are re-emitted by the fusion below
        Instruction *C = I.clone();
        if (auto *P = dyn_cast<PHINode>(C))
          P->dropAllReferences(); // phi incoming fixed in phase 2
        C->insertInto(NB, NB->end());
        VM[&I] = C;
      }
    }
    // Phase 2: remap operands, phi incomings, and terminators.
    for (auto &KV : BMap) {
      BasicBlock *Old = KV.first, *NB = KV.second;
      for (Instruction &I : *NB) {
        if (auto *P = dyn_cast<PHINode>(&I)) {
          PHINode *OldP = cast<PHINode>(VM.lookup(
              &Old->front())); // the phi's clone is itself; find via map
          (void)OldP;
          // Rebuild incomings: for each original incoming, map value+block.
          // The cloned phi kept its operand slots; remap in place.
          PHINode *Orig = nullptr;
          for (Instruction &OI : *Old)
            if (auto *OP = dyn_cast<PHINode>(&OI)) {
              if (VM[OP] == P) { Orig = OP; break; }
            }
          assert(Orig && "phi clone lost its original");
          for (unsigned i = 0; i < P->getNumIncomingValues(); ++i) {
            Value *V = Orig->getIncomingValue(i);
            BasicBlock *PB = Orig->getIncomingBlock(i);
            Value *NV = VM.lookup(V);
            P->setIncomingValue(i, NV ? NV : V);
            BasicBlock *NBB = BMap.lookup(PB);
            P->setIncomingBlock(i, NBB ? NBB : PB);
          }
          continue;
        }
        for (auto &Op : I.operands()) {
          auto Found = VM.find(Op.get());
          if (Found != VM.end())
            Op.set(Found->second);
        }
      }
      // Terminator rewiring (skipped entirely in fused-select mode).
      if (FuseSelect)
        continue;
      Instruction *T = NB->getTerminator();
      for (unsigned i = 0; i < T->getNumSuccessors(); ++i) {
        BasicBlock *S = T->getSuccessor(i);
        if (S == N.H) {
          T->setSuccessor(i, MgB[j]); // backedge -> lane merge (advanced)
        } else if (auto *Found = BMap.lookup(S)) {
          T->setSuccessor(i, Found);
        } else if (S == N.LExit) {
          T->setSuccessor(i, MgB[j]); // idle exit -> lane merge
        } else {
          assert(false && "diamond successor outside the loop");
        }
      }
    }
    return nullptr;
  };

  // Fused-select: collapse {body, payload-chain, latch} into one block per
  // lane-hop; the payload load becomes unconditional (speculative) and the
  // accumulate becomes a select. Preconditions checked below; on failure the
  // caller falls back to branchy (recorded in the log).
  auto tryFuseSelect = [&]() -> bool {
    BasicBlock *Body = N.HBr->getSuccessor(N.BodyEdgeOnFalse ? 1 : 0);
    BasicBlock *Ld = N.Latch;
    // Latch preds within the loop:
    SmallVector<BasicBlock *, 4> Preds;
    for (BasicBlock *PB : predecessors(Ld))
      if (N.L->contains(PB))
        Preds.push_back(PB);
    if (Preds.size() != 2)
      return false; // need exactly {body, payload}
    BasicBlock *Payload = nullptr;
    for (BasicBlock *PB : Preds)
      if (PB != Body)
        Payload = PB;
    if (!Payload || Payload == N.H)
      return false;
    auto *BodyBr = dyn_cast<BranchInst>(Body->getTerminator());
    if (!BodyBr || !BodyBr->isConditional())
      return false;
    if (BodyBr->getSuccessor(0) != Payload &&
        BodyBr->getSuccessor(0) != Ld)
      return false;
    if (BodyBr->getSuccessor(1) != Payload &&
        BodyBr->getSuccessor(1) != Ld)
      return false;
    if (Body->getSinglePredecessor() != N.H)
      return false;
    for (Instruction &I : *Body)
      if (isa<PHINode>(I) && &I != &Body->front())
        return false;
    for (Instruction &I : *Payload) {
      if (I.isTerminator())
        continue;
      if (isa<PHINode>(I))
        return false;
    }
    // Latch phis must be fed from Body and/or Payload only.
    for (Instruction &I : *Ld) {
      auto *P = dyn_cast<PHINode>(&I);
      if (!P)
        continue;
      for (unsigned i = 0; i < P->getNumIncomingValues(); ++i) {
        BasicBlock *IB = P->getIncomingBlock(i);
        if (IB != Body && IB != Payload)
          return false;
      }
    }
    return true;
  };

  // guard-mode resolution: partial(M*) consults the miss-rate gate. There
  // is no profile in this rung; the model refuses speculation (fail-closed)
  // and the cell emits the branchy form, recorded in the ledger note.
  bool FuseSelect = false;
  if (Guard == BDL2Guard::Select)
    FuseSelect = true;
  if ((Guard == BDL2Guard::Partial25 || Guard == BDL2Guard::Partial50))
    FuseSelect = false; // gate refused: no profile => conservative branchy
  if (FuseSelect && !tryFuseSelect()) {
    errs() << "[bdl2] select guard structurally inapplicable; emitting "
              "branchy\n";
    FuseSelect = false;
  }

  SmallVector<DenseMap<PHINode *, PHINode *>, 8> MergePhi(K);
  SmallVector<Value *, 8> Conds(K);
  SmallVector<BasicBlock *, 8> AdvPred(K); // advanced-path pred block
  BranchInst::Create(CkB[0], BLH);

  for (unsigned j = 0; j < K; ++j) {
    ValueToValueMapTy VM;
    for (auto KV : *LaneMaps[j])
      VM[KV.first] = KV.second;
    for (unsigned p = 0; p < N.HPhis.size(); ++p)
      VM[N.HPhis[p]] = LanePhis[j][p];

    // check block: clone header non-phi instructions.
    SmallVector<Instruction *, 16> HNonPhi;
    for (Instruction &I : *N.H)
      if (!isa<PHINode>(I) && !I.isTerminator())
        HNonPhi.push_back(&I);
    cloneRange(HNonPhi, VM, CkB[j]);
    Value *CondC = VM.lookup(N.HCond);
    assert(CondC && "exit condition not cloned");

    if (FuseSelect) {
      // Fused hop: Body instrs + Payload instrs + selects + Latch instrs,
      // all in CkB[j]'s successor block? No: fusion merges INTO one block
      // per lane; we append to a dedicated hop block per lane so the check
      // block keeps the exit branch. (The hop block plays the role of the
      // diamond's {body..latch} fused.)
      BasicBlock *Hop = BasicBlock::Create(
          Ctx, "bdl.lane" + Twine(j) + ".hop", &F, OH);
      BasicBlock *Body =
          N.HBr->getSuccessor(N.BodyEdgeOnFalse ? 1 : 0);
      BasicBlock *Ld = N.Latch;
      BasicBlock *Payload = nullptr;
      for (BasicBlock *PB : predecessors(Ld))
        if (N.L->contains(PB) && PB != Body)
          Payload = PB;
      // order: Body instrs, Payload instrs
      SmallVector<Instruction *, 32> BI, PI;
      for (Instruction &I : *Body)
        if (!I.isTerminator())
          BI.push_back(&I);
      for (Instruction &I : *Payload)
        if (!I.isTerminator())
          PI.push_back(&I);
      cloneRange(BI, VM, Hop);
      cloneRange(PI, VM, Hop);
      // Latch phis -> selects over {payload incoming, body incoming}.
      Value *BodyCond = VM.lookup(Body->getTerminator()->getOperand(0));
      for (Instruction &I : *Ld) {
        if (I.isTerminator())
          continue;
        auto *P = dyn_cast<PHINode>(&I);
        if (P) {
          Value *FromPayload = nullptr, *FromBody = nullptr;
          for (unsigned i = 0; i < P->getNumIncomingValues(); ++i) {
            if (P->getIncomingBlock(i) == Payload)
              FromPayload = P->getIncomingValue(i);
            else if (P->getIncomingBlock(i) == Body)
              FromBody = P->getIncomingValue(i);
          }
          if (!FromPayload)
            FromPayload = FromBody;
          Value *FPm = VM.lookup(FromPayload);
          Value *FBm = VM.lookup(FromBody);
          if (!FPm) FPm = FromPayload;
          if (!FBm) FBm = FromBody;
          Value *Sel = SelectInst::Create(BodyCond, FPm, FBm,
                                          "bdl.fused.phi" + Twine(j), Hop);
          VM[P] = Sel;
          continue;
        }
        // Non-phi latch instrs are cloned by cloneRange below.
      }
      SmallVector<Instruction *, 32> LI;
      for (Instruction &I : *Ld)
        if (!I.isTerminator() && !isa<PHINode>(I))
          LI.push_back(&I);
      cloneRange(LI, VM, Hop);
      BranchInst::Create(MgB[j], Hop);
      AdvPred[j] = Hop;
    } else {
      DenseMap<BasicBlock *, BasicBlock *> BMap;
      cloneDiamond(j, VM, BMap, false);
      AdvPred[j] = BMap[N.Latch];
      assert(AdvPred[j] && "latch clone missing");
    }

    // lane merge: one phi per header phi (advanced vs idle-unchanged)
    for (unsigned p = 0; p < N.HPhis.size(); ++p) {
      PHINode *P = N.HPhis[p];
      Value *LatchV = P->getIncomingValueForBlock(N.Latch);
      Value *Upd = VM.lookup(LatchV);
      assert(Upd && "latch-side value not mapped");
      PHINode *MP =
          PHINode::Create(P->getType(), 2, P->getName() + ".n" + Twine(j),
                          MgB[j]);
      MP->addIncoming(Upd, AdvPred[j]);
      MP->addIncoming(LanePhis[j][p], CkB[j]);
      MergePhi[j][P] = MP;
    }
    if (j + 1 < K)
      BranchInst::Create(CkB[j + 1], MgB[j]);
    Conds[j] = CondC;
  }

  // live-or fold (verbatim logic from E-BDL)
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
    for (unsigned p = 0; p < N.HPhis.size(); ++p)
      VM[N.HPhis[p]] = MergePhi[j][N.HPhis[p]];
    cloneRange(N.MergeInstrs, VM, BLExit);
  }
  Value *I2Next = BinaryOperator::CreateAdd(I2, ConstantInt::get(ITy, K),
                                            "bdl.i2.next", BLExit);
  BranchInst::Create(O2H, BLExit);

  I2->setIncomingValue(1, I2Next);
  for (unsigned p = 0; p < N.HPhis.size(); ++p)
    for (unsigned j = 0; j < K; ++j)
      LanePhis[j][p]->setIncomingValue(1, MergePhi[j][N.HPhis[p]]);

  // ---- rewire the original outer loop into the scalar tail ----
  Instruction *OPreTerm = OPre->getTerminator();
  for (unsigned i = 0, e = OPreTerm->getNumSuccessors(); i != e; ++i)
    if (OPreTerm->getSuccessor(i) == OH)
      OPreTerm->setSuccessor(i, O2H);
  int Idx = N.IPhi->getBasicBlockIndex(OPre);
  assert(Idx >= 0 && "outer phi incoming from preheader missing");
  N.IPhi->removeIncomingValue(Idx, false);
  N.IPhi->addIncoming(I2, O2ToTail);

  ++TransformsApplied;
  if (Verbose)
    errs() << "[bdl2] transformed nest: outer='" << OH->getName()
           << "' inner='" << N.H->getName() << "' K=" << K << " guard="
           << (FuseSelect ? "select" : "branchy") << " spill="
           << spillRisk(N, K) << "\n";
  return true;
}

} // namespace

// --------------------------------------------------------------------------
// Pass entry points
// --------------------------------------------------------------------------

namespace llvm {
void scanFunction(Function &F, FunctionAnalysisManager &AM,
                  SmallVectorImpl<BDL2Verdict> &Out, BDL2Guard G) {
  auto &LI = AM.getResult<LoopAnalysis>(F);
  SmallVector<Loop *, 16> Work;
  for (Loop *TL : LI)
    Work.push_back(TL);
  while (!Work.empty()) {
    Loop *Cur = Work.pop_back_val();
    if (Cur->isInnermost()) {
      BDL2Verdict V;
      V.Fn = F.getName().str();
      V.Loop = Cur->getHeader()->getName().str();
      V.Blocks = Cur->getNumBlocks();
      V.Guard = "branchy";
      // load-fed test before structural detect (PATTERN_ABSENT vs REJECT)
      bool AnyLoadFed = false;
      bool AnyAccum = false;
      BasicBlock *Latch = Cur->getLoopLatch();
      if (Latch) {
        for (PHINode &P : Cur->getHeader()->phis()) {
          if (isLoadFed(&P, Latch, Cur))
            AnyLoadFed = true;
          if (Cur->getParentLoop() &&
              isItemScopedAccumulator(&P, Cur->getParentLoop(),
                                      Cur->getParentLoop()->getLoopLatch()))
            AnyAccum = true;
        }
      }
      V.LoadFed = AnyLoadFed;
      V.AccumPhi = AnyAccum;
      Nest N;
      std::string Why;
      if (detect2(Cur, AM.getResult<DominatorTreeAnalysis>(F), N, Why)) {
        V.Cls = BDL2Verdict::ACCEPT;
        V.SpillRisk = spillRisk(N, 8);
      } else {
        V.Cls = AnyLoadFed ? BDL2Verdict::REJECT : BDL2Verdict::PATTERN_ABSENT;
        V.Blocker = Why;
      }
      Out.push_back(V);
      continue;
    }
    for (Loop *Sub : Cur->getSubLoops())
      Work.push_back(Sub);
  }
}

PreservedAnalyses
BatchedDependentLoad2Pass::run(Function &F, FunctionAnalysisManager &AM) {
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
    if (!detect2(L, DT, N, Why)) {
      ++TransformsRejected;
      if (Verbose)
        errs() << "[bdl2] rejected loop '" << L->getHeader()->getName()
               << "' in @" << F.getName() << ": " << Why << "\n";
      continue;
    }
    Changed |= tryTransform2(N, F, BatchK, Guard);
  }
  return Changed ? PreservedAnalyses::none() : PreservedAnalyses::all();
}

} // namespace llvm
