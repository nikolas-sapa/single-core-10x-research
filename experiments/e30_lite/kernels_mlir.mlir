#map = affine_map<()[s0] -> (s0 + 1)>
module attributes {dlti.dl_spec = #dlti.dl_spec<#dlti.dl_entry<!llvm.ptr, dense<64> : vector<4xi32>>, #dlti.dl_entry<i64, dense<64> : vector<2xi32>>, #dlti.dl_entry<i128, dense<128> : vector<2xi32>>, #dlti.dl_entry<f16, dense<16> : vector<2xi32>>, #dlti.dl_entry<f64, dense<64> : vector<2xi32>>, #dlti.dl_entry<f128, dense<128> : vector<2xi32>>, #dlti.dl_entry<i8, dense<8> : vector<2xi32>>, #dlti.dl_entry<i1, dense<8> : vector<2xi32>>, #dlti.dl_entry<i32, dense<32> : vector<2xi32>>, #dlti.dl_entry<i16, dense<16> : vector<2xi32>>, #dlti.dl_entry<"dlti.stack_alignment", 128 : i32>, #dlti.dl_entry<"dlti.endianness", "little">>, llvm.data_layout = "e-m:o-i64:64-i128:128-n32:64-S128", llvm.target_triple = "arm64-apple-macosx18.0.0", "polygeist.target-cpu" = "apple-m1", "polygeist.target-features" = "+aes,+crc,+dotprod,+fp-armv8,+fp16fml,+fullfp16,+lse,+neon,+ras,+rcpc,+rdm,+sha2,+sha3,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a,+zcm,+zcz"} {
  func.func @k1_chase(%arg0: memref<?xi32>, %arg1: i64, %arg2: i32) -> i32 attributes {llvm.linkage = #llvm.linkage<external>} {
    %0 = arith.index_cast %arg1 : i64 to index
    %1 = affine.for %arg3 = 0 to %0 iter_args(%arg4 = %arg2) -> (i32) {
      %2 = arith.index_cast %arg4 : i32 to index
      %3 = memref.load %arg0[%2] : memref<?xi32>
      affine.yield %3 : i32
    }
    return %1 : i32
  }
  func.func @k2_batch(%arg0: memref<?xi32>, %arg1: i64, %arg2: memref<?xi32>, %arg3: i64) attributes {llvm.linkage = #llvm.linkage<external>} {
    %0 = arith.index_cast %arg3 : i64 to index
    %1 = arith.index_cast %arg1 : i64 to index
    affine.for %arg4 = 32 to #map()[%0] step 32 {
      affine.for %arg5 = 0 to %1 {
        affine.for %arg6 = 0 to 32 {
          %2 = affine.load %arg2[%arg6 + %arg4 - 32] : memref<?xi32>
          %3 = arith.index_cast %2 : i32 to index
          %4 = memref.load %arg0[%3] : memref<?xi32>
          affine.store %4, %arg2[%arg6 + %arg4 - 32] : memref<?xi32>
        }
      }
    }
    return
  }
  func.func @k3_sum(%arg0: memref<?xi32>, %arg1: i64) -> i32 attributes {llvm.linkage = #llvm.linkage<external>} {
    %c255_i32 = arith.constant 255 : i32
    %c0_i32 = arith.constant 0 : i32
    %0 = arith.index_cast %arg1 : i64 to index
    %1 = affine.for %arg2 = 0 to %0 iter_args(%arg3 = %c0_i32) -> (i32) {
      %2 = affine.load %arg0[%arg2] : memref<?xi32>
      %3 = arith.andi %2, %c255_i32 : i32
      %4 = arith.addi %arg3, %3 : i32
      affine.yield %4 : i32
    }
    return %1 : i32
  }
  func.func @k4_probe(%arg0: memref<?xi32>, %arg1: i64, %arg2: i32) -> i32 attributes {llvm.linkage = #llvm.linkage<external>} {
    %c1_i32 = arith.constant 1 : i32
    %c-1640531535_i32 = arith.constant -1640531535 : i32
    %0 = arith.muli %arg2, %c-1640531535_i32 : i32
    %1 = scf.while (%arg3 = %0) : (i32) -> i32 {
      %5 = arith.extsi %arg3 : i32 to i64
      %6 = arith.andi %5, %arg1 : i64
      %7 = arith.index_cast %6 : i64 to index
      %8 = memref.load %arg0[%7] : memref<?xi32>
      %9 = arith.cmpi ne, %8, %arg2 : i32
      scf.condition(%9) %arg3 : i32
    } do {
    ^bb0(%arg3: i32):
      %5 = arith.addi %arg3, %c1_i32 : i32
      scf.yield %5 : i32
    }
    %2 = arith.extsi %1 : i32 to i64
    %3 = arith.andi %2, %arg1 : i64
    %4 = arith.trunci %3 : i64 to i32
    return %4 : i32
  }
}
