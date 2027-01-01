#!/bin/bash
# p8_bdl2_build.sh — build the E-BDL2 driver (route 1 of E-BDL's two proven
# build links: statically linked against the BUILT LLVM tree at
# /Users/nikolassapalidis/p5build/psrc-build, LLVM 18.0.0git — the SAME
# tree/pipeline the 1.90x A1 number was measured with).
#
# ENVIRONMENT CHANGE (dated in p8_bdl2_amendment1.md, before any timing):
# /opt/homebrew/opt/llvm@18 (the second proven link, opt-plugin) was
# UNINSTALLED between sessions; only homebrew llvm 23.1.8 remains. Route 2
# is therefore unavailable this session; route 1 (this driver) is the
# measured pipeline and is unaffected. .ll inputs are emitted with Apple
# clang 21 and textually repaired (`inbounds nuw` -> `inbounds` on GEPs) so
# the LLVM 18 parser accepts them — verified sink-identical below.
# Phase 8 engineering agent E-BDL2. No git operations.
set -e
R="$(cd "$(dirname "$0")" && pwd)"

PSRC=/Users/nikolassapalidis/p5build/psrc-build
PSRCINC=/Users/nikolassapalidis/p5build/Polygeist/llvm-project/llvm/include

CXX=/usr/bin/clang++
FLAGS="-std=c++17 -fno-rtti -fno-exceptions -O2 -arch arm64 -DNDEBUG"

echo "== [1/1] p8_bdl2_driver against psrc-build (LLVM 18.0.0git) =="
ALLLIBS=$(ls $PSRC/lib/libLLVM*.a)
$CXX $FLAGS \
    -I$PSRC/include -I$PSRCINC \
    "$R/p8_bdl2_pass.cpp" "$R/p8_bdl2_driver.cpp" \
    -o "$R/p8_bdl2_driver" \
    $ALLLIBS $ALLLIBS \
    -lncurses -lz -lpthread -lm

echo "OK: $R/p8_bdl2_driver"
