#set = affine_set<()[s0] : (s0 - 1 >= 0)>
module attributes {dlti.dl_spec = #dlti.dl_spec<#dlti.dl_entry<f16, dense<16> : vector<2xi32>>, #dlti.dl_entry<f64, dense<64> : vector<2xi32>>, #dlti.dl_entry<f128, dense<128> : vector<2xi32>>, #dlti.dl_entry<i8, dense<8> : vector<2xi32>>, #dlti.dl_entry<i1, dense<8> : vector<2xi32>>, #dlti.dl_entry<i32, dense<32> : vector<2xi32>>, #dlti.dl_entry<i16, dense<16> : vector<2xi32>>, #dlti.dl_entry<!llvm.ptr, dense<64> : vector<4xi32>>, #dlti.dl_entry<i64, dense<64> : vector<2xi32>>, #dlti.dl_entry<i128, dense<128> : vector<2xi32>>, #dlti.dl_entry<"dlti.endianness", "little">, #dlti.dl_entry<"dlti.stack_alignment", 128 : i32>>, llvm.data_layout = "e-m:o-i64:64-i128:128-n32:64-S128", llvm.target_triple = "arm64-apple-macosx18.0.0", "polygeist.target-cpu" = "apple-m1", "polygeist.target-features" = "+aes,+crc,+dotprod,+fp-armv8,+fp16fml,+fullfp16,+lse,+neon,+ras,+rcpc,+rdm,+sha2,+sha3,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a,+zcm,+zcz"} {
  memref.global "private" @perm : memref<1xmemref<?xi32>> = uninitialized
  func.func @chase_dep(%arg0: i32) -> i64 attributes {llvm.linkage = #llvm.linkage<external>} {
    %c0_i64 = arith.constant 0 : i64
    %0 = memref.get_global @perm : memref<1xmemref<?xi32>>
    %1 = affine.load %0[0] : memref<1xmemref<?xi32>>
    %2:2 = affine.for %arg1 = 0 to 67108864 iter_args(%arg2 = %arg0, %arg3 = %c0_i64) -> (i32, i64) {
      %3 = arith.index_cast %arg2 : i32 to index
      %4 = memref.load %1[%3] : memref<?xi32>
      %5 = arith.extsi %4 : i32 to i64
      %6 = arith.addi %arg3, %5 : i64
      affine.yield %4, %6 : i32, i64
    }
    return %2#1 : i64
  }
  func.func @chase_kchains(%arg0: memref<?xi32>, %arg1: i32) -> i64 attributes {llvm.linkage = #llvm.linkage<external>} {
    %c0_i64 = arith.constant 0 : i64
    %alloca = memref.alloca() : memref<64xi32>
    %0 = arith.index_cast %arg1 : i32 to index
    affine.for %arg2 = 0 to %0 {
      %3 = affine.load %arg0[%arg2] : memref<?xi32>
      affine.store %3, %alloca[%arg2] : memref<64xi32>
    }
    %1 = memref.get_global @perm : memref<1xmemref<?xi32>>
    %2 = affine.for %arg2 = 0 to 67108864 iter_args(%arg3 = %c0_i64) -> (i64) {
      %3 = affine.if #set()[%0] -> i64 {
        %4 = affine.load %1[0] : memref<1xmemref<?xi32>>
        %5 = affine.for %arg4 = 0 to %0 iter_args(%arg5 = %arg3) -> (i64) {
          %6 = affine.load %alloca[%arg4] : memref<64xi32>
          %7 = arith.index_cast %6 : i32 to index
          %8 = memref.load %4[%7] : memref<?xi32>
          affine.store %8, %alloca[%arg4] : memref<64xi32>
          %9 = arith.extsi %8 : i32 to i64
          %10 = arith.addi %arg5, %9 : i64
          affine.yield %10 : i64
        }
        affine.yield %5 : i64
      } else {
        affine.yield %arg3 : i64
      }
      affine.yield %3 : i64
    }
    return %2 : i64
  }
  func.func @chase_batch(%arg0: memref<?xi32>, %arg1: i32) -> i64 attributes {llvm.linkage = #llvm.linkage<external>} {
    %c67108864_i32 = arith.constant 67108864 : i32
    %c0_i64 = arith.constant 0 : i64
    %alloca = memref.alloca() : memref<64xi32>
    %alloca_0 = memref.alloca() : memref<64xi32>
    %0 = arith.index_cast %arg1 : i32 to index
    affine.for %arg2 = 0 to %0 {
      %5 = affine.load %arg0[%arg2] : memref<?xi32>
      affine.store %5, %alloca_0[%arg2] : memref<64xi32>
    }
    %1 = arith.divsi %c67108864_i32, %arg1 : i32
    %2 = arith.index_cast %1 : i32 to index
    %3 = memref.get_global @perm : memref<1xmemref<?xi32>>
    %4 = affine.for %arg2 = 0 to %2 iter_args(%arg3 = %c0_i64) -> (i64) {
      affine.if #set()[%0] {
        %6 = affine.load %3[0] : memref<1xmemref<?xi32>>
        affine.for %arg4 = 0 to %0 {
          %7 = affine.load %alloca_0[%arg4] : memref<64xi32>
          %8 = arith.index_cast %7 : i32 to index
          %9 = memref.load %6[%8] : memref<?xi32>
          affine.store %9, %alloca[%arg4] : memref<64xi32>
        }
      }
      %5 = affine.for %arg4 = 0 to %0 iter_args(%arg5 = %arg3) -> (i64) {
        %6 = affine.load %alloca[%arg4] : memref<64xi32>
        affine.store %6, %alloca_0[%arg4] : memref<64xi32>
        %7 = arith.extsi %6 : i32 to i64
        %8 = arith.addi %arg5, %7 : i64
        affine.yield %8 : i64
      }
      affine.yield %5 : i64
    }
    return %4 : i64
  }
}
