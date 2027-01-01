#!/bin/bash
# e_bdl_build.sh — build the BatchedDependentLoad prototype two ways:
#   1. standalone driver statically linked against the BUILT LLVM tree at
#      /Users/nikolassapalidis/p5build/psrc-build (LLVM 18.0.0git, Polygeist
#      build; static libs, no `opt` binary — hence the driver)
#   2. an opt plugin dylib against /opt/homebrew/opt/llvm@18 (18.1.8), run
#      with homebrew `opt -load-pass-plugin` as an independent validation
#      that the pass is a genuine New-PM pass, not driver magic.
# Phase 7 engineering agent E-BDL. No git operations.
set -e
cd "$(dirname "$0")"

PSRC=/Users/nikolassapalidis/p5build/psrc-build
PSRCINC=/Users/nikolassapalidis/p5build/Polygeist/llvm-project/llvm/include
HB=/opt/homebrew/opt/llvm@18

CXX=/usr/bin/clang++
FLAGS="-std=c++17 -fno-rtti -fno-exceptions -O2 -arch arm64 -DNDEBUG"

echo "== [1/2] driver against psrc-build (LLVM 18.0.0git) =="
# Link all LLVM static archives (twice: archive-member order resolution),
# the same dependency set the real `opt` tool links.
ALLLIBS=$(ls $PSRC/lib/libLLVM*.a)
$CXX $FLAGS \
    -I$PSRC/include -I$PSRCINC \
    e_bdl_pass.cpp e_bdl_driver.cpp \
    -o e_bdl_driver \
    $ALLLIBS $ALLLIBS \
    -lncurses -lz -lpthread -lm

echo "== [2/2] opt plugin dylib against homebrew llvm@18 =="
$CXX $FLAGS -shared -fPIC -undefined dynamic_lookup \
    $($HB/bin/llvm-config --cxxflags 2>/dev/null | tr ' ' '\n' | grep '^-I' | tr '\n' ' ') \
    -I$HB/include \
    e_bdl_pass.cpp \
    -o lib_e_bdl.dylib

echo "OK: e_bdl_driver, lib_e_bdl.dylib"
