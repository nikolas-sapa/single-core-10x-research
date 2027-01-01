//===- p8_bdl2_driver.cpp — driver for the E-BDL2 pass --------------------===//
// Phase 8 engineering agent E-BDL2. Hosts the New-PM pipeline exactly as the
// measured E-BDL driver does (same canonicalization pipeline:
// mem2reg,simplifycfg,instcombine,loop-simplify,lcssa,instcombine), linked
// against the same built LLVM tree (/Users/nikolassapalidis/p5build/psrc-build,
// LLVM 18.0.0git static libs — no `opt` ships there, hence the driver).
//
// usage:
//   p8_bdl2_driver scan in.ll
//       -> one JSON line per innermost loop (B3 verdict taxonomy)
//   p8_bdl2_driver [--no-bdl] [K] [guard] in.ll out.ll
//       guard in {branchy, select, partial25, partial50} (default branchy)
//===----------------------------------------------------------------------===//

#include "llvm/IR/LLVMContext.h"
#include "llvm/IR/Module.h"
#include "llvm/IR/PassManager.h"
#include "llvm/IR/Verifier.h"
#include "llvm/IRReader/IRReader.h"
#include "llvm/Passes/PassBuilder.h"
#include "llvm/Support/MemoryBuffer.h"
#include "llvm/Support/SourceMgr.h"
#include "llvm/Support/raw_ostream.h"

#include "p8_bdl2_pass.h"

#include <cstdlib>
#include <memory>
#include <string>

using namespace llvm;

static llvm::BDL2Guard parseGuard(const std::string &S) {
  if (S == "select")
    return llvm::BDL2Guard::Select;
  if (S == "partial25")
    return llvm::BDL2Guard::Partial25;
  if (S == "partial50")
    return llvm::BDL2Guard::Partial50;
  return llvm::BDL2Guard::Branchy;
}

static std::unique_ptr<Module> loadModule(const std::string &In,
                                          LLVMContext &Ctx) {
  auto BufOrErr = MemoryBuffer::getFile(In);
  if (!BufOrErr) {
    errs() << "p8_bdl2_driver: cannot read " << In << ": "
           << BufOrErr.getError().message() << "\n";
    return nullptr;
  }
  SMDiagnostic Err;
  auto M = getLazyIRModule(std::move(*BufOrErr), Err, Ctx);
  if (!M) {
    Err.print("p8_bdl2_driver", errs());
    return nullptr;
  }
  if (llvm::Error E = M->materializeAll()) {
    errs() << "p8_bdl2_driver: materialize error: " << llvm::toString(std::move(E))
           << "\n";
    return nullptr;
  }
  return M;
}

static void runPipeline(Module &M, bool NoBDL, unsigned K,
                        llvm::BDL2Guard G) {
  PassBuilder PB;
  LoopAnalysisManager LAM;
  FunctionAnalysisManager FAM;
  CGSCCAnalysisManager CAM;
  ModuleAnalysisManager MAM;
  PB.registerModuleAnalyses(MAM);
  PB.registerCGSCCAnalyses(CAM);
  PB.registerFunctionAnalyses(FAM);
  PB.registerLoopAnalyses(LAM);
  PB.crossRegisterProxies(LAM, FAM, CAM, MAM);

  ModulePassManager MPM;
  if (auto E = PB.parsePassPipeline(
          MPM, "function(mem2reg,simplifycfg,instcombine,loop-simplify,lcssa,"
               "instcombine)")) {
    errs() << "p8_bdl2_driver: pipeline parse error: "
           << toString(std::move(E)) << "\n";
    exit(1);
  }
  if (!NoBDL)
    MPM.addPass(createModuleToFunctionPassAdaptor(
        llvm::BatchedDependentLoad2Pass(K, G)));
  MPM.addPass(VerifierPass());
  MPM.run(M, MAM);
}

static int modeScan(const std::string &In) {
  LLVMContext Ctx;
  auto M = loadModule(In, Ctx);
  if (!M)
    return 1;
  PassBuilder PB;
  LoopAnalysisManager LAM;
  FunctionAnalysisManager FAM;
  CGSCCAnalysisManager CAM;
  ModuleAnalysisManager MAM;
  PB.registerModuleAnalyses(MAM);
  PB.registerCGSCCAnalyses(CAM);
  PB.registerFunctionAnalyses(FAM);
  PB.registerLoopAnalyses(LAM);
  PB.crossRegisterProxies(LAM, FAM, CAM, MAM);

  ModulePassManager MPM;
  if (auto E = PB.parsePassPipeline(
          MPM, "function(mem2reg,simplifycfg,instcombine,loop-simplify,lcssa,"
               "instcombine)")) {
    errs() << "p8_bdl2_driver: pipeline parse error: "
           << toString(std::move(E)) << "\n";
    return 1;
  }
  // The scan pass runs on the post-canon IR: a fully cross-registered
  // second manager set computes LoopInfo/DominatorTree over the final IR.
  MPM.run(*M, MAM);

  LoopAnalysisManager LAM2;
  FunctionAnalysisManager Fam2;
  CGSCCAnalysisManager CAM2;
  ModuleAnalysisManager MAM2;
  PB.registerModuleAnalyses(MAM2);
  PB.registerCGSCCAnalyses(CAM2);
  PB.registerFunctionAnalyses(Fam2);
  PB.registerLoopAnalyses(LAM2);
  PB.crossRegisterProxies(LAM2, Fam2, CAM2, MAM2);
  ModulePassManager ScanMPM;
  struct ScanPass : PassInfoMixin<ScanPass> {
    SmallVector<BDL2Verdict, 16> *Out;
    explicit ScanPass(SmallVector<BDL2Verdict, 16> *O) : Out(O) {}
    PreservedAnalyses run(Function &F, FunctionAnalysisManager &AM) {
      if (!F.isDeclaration())
        scanFunction(F, AM, *Out, BDL2Guard::Branchy);
      return PreservedAnalyses::all();
    }
  };
  SmallVector<BDL2Verdict, 16> Vs;
  ScanMPM.addPass(createModuleToFunctionPassAdaptor(ScanPass{&Vs}));
  ScanMPM.run(*M, MAM2);

  for (const BDL2Verdict &V : Vs) {
      const char *Cls = V.Cls == BDL2Verdict::ACCEPT     ? "ACCEPT"
                        : V.Cls == BDL2Verdict::REJECT   ? "REJECT"
                                                         : "PATTERN_ABSENT";
      outs() << "{\"fn\":\"" << V.Fn << "\",\"loop\":\"" << V.Loop
             << "\",\"verdict\":\"" << Cls << "\",\"blocker\":\"" << V.Blocker
             << "\",\"blocks\":" << V.Blocks << ",\"load_fed\":"
             << (V.LoadFed ? "true" : "false") << ",\"accum_phi\":"
             << (V.AccumPhi ? "true" : "false") << ",\"spill_risk\":\""
             << V.SpillRisk << "\",\"guard\":\"" << V.Guard << "\"}\n";
  }
  return 0;
}

int main(int argc, char **argv) {
  bool NoBDL = false;
  unsigned K = 8;
  std::string GuardS = "branchy";
  std::string In, Out;
  bool ScanMode = false;
  for (int i = 1; i < argc; ++i) {
    StringRef A = argv[i];
    if (A == "--no-bdl")
      NoBDL = true;
    else if (A == "scan")
      ScanMode = true;
    else if (In.empty())
      In = A.str();
    else if (Out.empty())
      Out = A.str();
    else if (all_of(A, [](char c) { return isdigit(c); }))
      K = atoi(argv[i]);
    else
      GuardS = A.str();
  }
  (void)ScanMode;
  if (In.empty()) {
    errs() << "usage: p8_bdl2_driver scan in.ll | "
              "[--no-bdl] [K] [guard] in.ll out.ll\n";
    return 2;
  }
  if (ScanMode)
    return modeScan(In);
  (void)ScanMode;

  if (Out.empty()) {
    errs() << "p8_bdl2_driver: emit mode needs in.ll out.ll\n";
    return 2;
  }
  llvm::BDL2Guard G = parseGuard(GuardS);

  LLVMContext Ctx;
  auto M = loadModule(In, Ctx);
  if (!M)
    return 1;
  runPipeline(*M, NoBDL, K, G);

  std::error_code EC;
  raw_fd_ostream OutF(Out, EC);
  if (EC) {
    errs() << "p8_bdl2_driver: cannot write " << Out << ": " << EC.message()
           << "\n";
    return 1;
  }
  M->print(OutF, nullptr);
  return 0;
}
