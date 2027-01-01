//===- e_bdl_driver.cpp — standalone driver for the BDL prototype ---------===//
// Phase 7 engineering agent E-BDL. The built LLVM tree at
// /Users/nikolassapalidis/p5build/psrc-build (LLVM 18.0.0git, Polygeist
// build) ships static LLVM libraries but no `opt` binary, so this minimal
// driver hosts the New-PM pipeline:
//
//   function(mem2reg,simplifycfg,instcombine,loop-simplify,lcssa,instcombine)
//   -> BatchedDependentLoad(K)  (unless --no-bdl)
//   -> verifier
//
// usage: e_bdl_driver [--no-bdl] [K] in.ll out.ll
//===----------------------------------------------------------------------===//

#include "llvm/IR/LLVMContext.h"
#include "llvm/IR/Module.h"
#include "llvm/IR/PassManager.h"
#include "llvm/IR/Verifier.h"
#include "llvm/IRReader/IRReader.h"
#include "llvm/Passes/PassBuilder.h"
#include "llvm/Support/CommandLine.h"
#include "llvm/Support/MemoryBuffer.h"
#include "llvm/Support/SourceMgr.h"
#include "llvm/Support/raw_ostream.h"

#include "e_bdl_pass.h"

#include <cstdlib>
#include <memory>
#include <string>

using namespace llvm;

int main(int argc, char **argv) {
  bool NoBDL = false;
  unsigned K = 8;
  std::string In, Out;
  for (int i = 1; i < argc; ++i) {
    StringRef A = argv[i];
    if (A == "--no-bdl")
      NoBDL = true;
    else if (In.empty())
      In = A.str();
    else if (Out.empty())
      Out = A.str();
    else
      K = atoi(argv[i]);
  }
  if (In.empty() || Out.empty()) {
    errs() << "usage: e_bdl_driver [--no-bdl] [K] in.ll out.ll\n";
    return 2;
  }

  LLVMContext Ctx;
  SMDiagnostic Err;
  // NB: this 18.0.0git tree's IRReader.h exposes only getLazyIRModule
  // (no parseAssemblyFile), so buffer + parse manually.
  auto BufOrErr = MemoryBuffer::getFile(In);
  if (!BufOrErr) {
    errs() << "e_bdl_driver: cannot read " << In << ": "
           << BufOrErr.getError().message() << "\n";
    return 1;
  }
  auto M = getLazyIRModule(std::move(*BufOrErr), Err, Ctx);
  if (!M) {
    Err.print("e_bdl_driver", errs());
    return 1;
  }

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
    errs() << "e_bdl_driver: pipeline parse error: " << toString(std::move(E))
           << "\n";
    return 1;
  }
  if (!NoBDL)
    MPM.addPass(createModuleToFunctionPassAdaptor(
        llvm::BatchedDependentLoadPass(K)));
  MPM.addPass(VerifierPass());

  MPM.run(*M, MAM);

  std::error_code EC;
  raw_fd_ostream OutF(Out, EC);
  if (EC) {
    errs() << "e_bdl_driver: cannot write " << Out << ": " << EC.message()
           << "\n";
    return 1;
  }
  M->print(OutF, nullptr);
  return 0;
}
