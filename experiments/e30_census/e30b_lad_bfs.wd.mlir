module attributes {dlti.dl_spec = #dlti.dl_spec<#dlti.dl_entry<f16, dense<16> : vector<2xi32>>, #dlti.dl_entry<f64, dense<64> : vector<2xi32>>, #dlti.dl_entry<f128, dense<128> : vector<2xi32>>, #dlti.dl_entry<i8, dense<8> : vector<2xi32>>, #dlti.dl_entry<i1, dense<8> : vector<2xi32>>, #dlti.dl_entry<i32, dense<32> : vector<2xi32>>, #dlti.dl_entry<i16, dense<16> : vector<2xi32>>, #dlti.dl_entry<!llvm.ptr, dense<64> : vector<4xi32>>, #dlti.dl_entry<i64, dense<64> : vector<2xi32>>, #dlti.dl_entry<i128, dense<128> : vector<2xi32>>, #dlti.dl_entry<"dlti.endianness", "little">, #dlti.dl_entry<"dlti.stack_alignment", 128 : i32>>, llvm.data_layout = "e-m:o-i64:64-i128:128-n32:64-S128", llvm.target_triple = "arm64-apple-macosx18.0.0", "polygeist.target-cpu" = "apple-m1", "polygeist.target-features" = "+aes,+crc,+dotprod,+fp-armv8,+fp16fml,+fullfp16,+lse,+neon,+ras,+rcpc,+rdm,+sha2,+sha3,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a,+zcm,+zcz"} {
  memref.global "private" @rs : memref<1xi64> = dense<88172645463325252>
  memref.global "private" @fnxt : memref<1xmemref<?xi32>> = uninitialized
  memref.global "private" @dist : memref<1xmemref<?xi32>> = uninitialized
  memref.global "private" @fcur : memref<1xmemref<?xi32>> = uninitialized
  memref.global "private" @bfs_src : memref<1xi32> = uninitialized
  memref.global "private" @col : memref<1xmemref<?xi32>> = uninitialized
  memref.global "private" @row : memref<1xmemref<?xi32>> = uninitialized
  memref.global "private" @lhead : memref<1xmemref<?xi32>> = uninitialized
  memref.global "private" @ledges : memref<1xmemref<?x2xi32>> = uninitialized
  func.func @bfs_build() attributes {llvm.linkage = #llvm.linkage<external>} {
    %c13_i64 = arith.constant 13 : i64
    %c7_i64 = arith.constant 7 : i64
    %c17_i64 = arith.constant 17 : i64
    %true = arith.constant true
    %false = arith.constant false
    %c1048575_i64 = arith.constant 1048575 : i64
    %c-1_i32 = arith.constant -1 : i32
    %c0_i32 = arith.constant 0 : i32
    %c1_i32 = arith.constant 1 : i32
    %alloc = memref.alloc() : memref<4194304xi32>
    %0 = memref.get_global @ledges : memref<1xmemref<?x2xi32>>
    %alloc_0 = memref.alloc() : memref<4194304x2xi32>
    %cast = memref.cast %alloc_0 : memref<4194304x2xi32> to memref<?x2xi32>
    affine.store %cast, %0[0] : memref<1xmemref<?x2xi32>>
    %1 = memref.get_global @lhead : memref<1xmemref<?xi32>>
    %alloc_1 = memref.alloc() : memref<1048576xi32>
    %cast_2 = memref.cast %alloc_1 : memref<1048576xi32> to memref<?xi32>
    affine.store %cast_2, %1[0] : memref<1xmemref<?xi32>>
    %2 = memref.get_global @row : memref<1xmemref<?xi32>>
    %alloc_3 = memref.alloc() : memref<1048577xi32>
    %cast_4 = memref.cast %alloc_3 : memref<1048577xi32> to memref<?xi32>
    affine.store %cast_4, %2[0] : memref<1xmemref<?xi32>>
    %3 = memref.get_global @col : memref<1xmemref<?xi32>>
    %alloc_5 = memref.alloc() : memref<4194304xi32>
    %cast_6 = memref.cast %alloc_5 : memref<4194304xi32> to memref<?xi32>
    affine.store %cast_6, %3[0] : memref<1xmemref<?xi32>>
    affine.for %arg0 = 0 to 1048576 {
      %8 = affine.load %1[0] : memref<1xmemref<?xi32>>
      affine.store %c-1_i32, %8[%arg0] : memref<?xi32>
    }
    %4 = memref.get_global @rs : memref<1xi64>
    affine.for %arg0 = 0 to 4194304 {
      %8 = arith.index_cast %arg0 : index to i32
      %9 = affine.load %4[0] : memref<1xi64>
      %10 = arith.shli %9, %c13_i64 : i64
      %11 = arith.xori %9, %10 : i64
      affine.store %11, %4[0] : memref<1xi64>
      %12 = arith.shrui %11, %c7_i64 : i64
      %13 = arith.xori %11, %12 : i64
      affine.store %13, %4[0] : memref<1xi64>
      %14 = arith.shli %13, %c17_i64 : i64
      %15 = arith.xori %13, %14 : i64
      affine.store %15, %4[0] : memref<1xi64>
      %16 = arith.andi %15, %c1048575_i64 : i64
      %17 = arith.trunci %16 : i64 to i32
      %18 = arith.shli %15, %c13_i64 : i64
      %19 = arith.xori %15, %18 : i64
      affine.store %19, %4[0] : memref<1xi64>
      %20 = arith.shrui %19, %c7_i64 : i64
      %21 = arith.xori %19, %20 : i64
      affine.store %21, %4[0] : memref<1xi64>
      %22 = arith.shli %21, %c17_i64 : i64
      %23 = arith.xori %21, %22 : i64
      affine.store %23, %4[0] : memref<1xi64>
      %24 = arith.andi %23, %c1048575_i64 : i64
      %25 = arith.trunci %24 : i64 to i32
      %26 = affine.load %0[0] : memref<1xmemref<?x2xi32>>
      affine.store %25, %26[%arg0, 0] : memref<?x2xi32>
      %27 = affine.load %0[0] : memref<1xmemref<?x2xi32>>
      %28 = affine.load %1[0] : memref<1xmemref<?xi32>>
      %29 = arith.index_cast %17 : i32 to index
      %30 = memref.load %28[%29] : memref<?xi32>
      affine.store %30, %27[%arg0, 1] : memref<?x2xi32>
      %31 = affine.load %1[0] : memref<1xmemref<?xi32>>
      memref.store %8, %31[%29] : memref<?xi32>
      affine.store %17, %alloc[%arg0] : memref<4194304xi32>
      %32 = affine.load %3[0] : memref<1xmemref<?xi32>>
      affine.store %25, %32[%arg0] : memref<?xi32>
    }
    affine.for %arg0 = 0 to 1048577 {
      %8 = affine.load %2[0] : memref<1xmemref<?xi32>>
      affine.store %c0_i32, %8[%arg0] : memref<?xi32>
    }
    affine.for %arg0 = 0 to 4194304 {
      %8 = affine.load %2[0] : memref<1xmemref<?xi32>>
      %9 = affine.load %alloc[%arg0] : memref<4194304xi32>
      %10 = arith.addi %9, %c1_i32 : i32
      %11 = arith.index_cast %10 : i32 to index
      %12 = memref.load %8[%11] : memref<?xi32>
      %13 = arith.addi %12, %c1_i32 : i32
      memref.store %13, %8[%11] : memref<?xi32>
    }
    affine.for %arg0 = 0 to 1048576 {
      %8 = affine.load %2[0] : memref<1xmemref<?xi32>>
      %9 = affine.load %8[%arg0] : memref<?xi32>
      %10 = affine.load %8[%arg0 + 1] : memref<?xi32>
      %11 = arith.addi %10, %9 : i32
      affine.store %11, %8[%arg0 + 1] : memref<?xi32>
    }
    %alloc_7 = memref.alloc() : memref<1048576xi32>
    %5 = affine.load %2[0] : memref<1xmemref<?xi32>>
    affine.for %arg0 = 0 to 1048576 {
      %8 = affine.load %5[%arg0] : memref<?xi32>
      affine.store %8, %alloc_7[%arg0] : memref<1048576xi32>
    }
    affine.for %arg0 = 0 to 4194304 {
      %8 = affine.load %3[0] : memref<1xmemref<?xi32>>
      %9 = affine.load %alloc[%arg0] : memref<4194304xi32>
      %10 = arith.index_cast %9 : i32 to index
      %11 = memref.load %alloc_7[%10] : memref<1048576xi32>
      %12 = arith.addi %11, %c1_i32 : i32
      memref.store %12, %alloc_7[%10] : memref<1048576xi32>
      %13 = arith.index_cast %11 : i32 to index
      %14 = affine.load %0[0] : memref<1xmemref<?x2xi32>>
      %15 = affine.load %14[%arg0, 0] : memref<?x2xi32>
      memref.store %15, %8[%13] : memref<?xi32>
    }
    memref.dealloc %alloc : memref<4194304xi32>
    memref.dealloc %alloc_7 : memref<1048576xi32>
    %6 = memref.get_global @bfs_src : memref<1xi32>
    affine.store %c-1_i32, %6[0] : memref<1xi32>
    %7 = affine.for %arg0 = 0 to 1048576 iter_args(%arg1 = %true) -> (i1) {
      %8 = scf.if %arg1 -> (i1) {
        %9 = arith.index_cast %arg0 : index to i32
        %10 = affine.load %6[0] : memref<1xi32>
        %11 = arith.cmpi slt, %10, %c0_i32 : i32
        scf.if %11 {
          %12 = affine.load %1[0] : memref<1xmemref<?xi32>>
          %13 = affine.load %12[%arg0] : memref<?xi32>
          %14 = arith.cmpi ne, %13, %c-1_i32 : i32
          scf.if %14 {
            affine.store %9, %6[0] : memref<1xi32>
          }
        }
        scf.yield %11 : i1
      } else {
        scf.yield %false : i1
      }
      affine.yield %8 : i1
    }
    return
  }
  func.func @bfs_a(%arg0: memref<?xi64>, %arg1: memref<?xi32>) -> i64 attributes {llvm.linkage = #llvm.linkage<external>} {
    %c1_i32 = arith.constant 1 : i32
    %c0 = arith.constant 0 : index
    %c-1640531535_i32 = arith.constant -1640531535 : i32
    %c1_i64 = arith.constant 1 : i64
    %c-1_i32 = arith.constant -1 : i32
    %c0_i32 = arith.constant 0 : i32
    %c0_i64 = arith.constant 0 : i64
    %c1 = arith.constant 1 : index
    %0 = memref.get_global @fcur : memref<1xmemref<?xi32>>
    %1 = affine.load %0[0] : memref<1xmemref<?xi32>>
    %2 = memref.get_global @bfs_src : memref<1xi32>
    %3 = affine.load %2[0] : memref<1xi32>
    affine.store %3, %1[0] : memref<?xi32>
    %4 = memref.get_global @dist : memref<1xmemref<?xi32>>
    %5 = affine.load %4[0] : memref<1xmemref<?xi32>>
    %6 = affine.load %2[0] : memref<1xi32>
    %7 = arith.index_cast %6 : i32 to index
    affine.store %c0_i32, %5[symbol(%7)] : memref<?xi32>
    %8 = memref.get_global @fnxt : memref<1xmemref<?xi32>>
    %9 = memref.get_global @lhead : memref<1xmemref<?xi32>>
    %10 = memref.get_global @ledges : memref<1xmemref<?x2xi32>>
    %11:4 = scf.while (%arg2 = %c0_i64, %arg3 = %c0_i32, %arg4 = %c1_i32, %arg5 = %c0_i64) : (i64, i32, i32, i64) -> (i64, i32, i64, i32) {
      %12 = arith.cmpi ne, %arg4, %c0_i32 : i32
      scf.condition(%12) %arg2, %arg3, %arg5, %arg4 : i64, i32, i64, i32
    } do {
    ^bb0(%arg2: i64, %arg3: i32, %arg4: i64, %arg5: i32):
      %12 = arith.addi %arg3, %c1_i32 : i32
      %13 = arith.index_cast %arg5 : i32 to index
      %14:3 = scf.for %arg6 = %c0 to %13 step %c1 iter_args(%arg7 = %arg2, %arg8 = %c0_i32, %arg9 = %arg4) -> (i64, i32, i64) {
        %17 = affine.load %0[0] : memref<1xmemref<?xi32>>
        %18 = memref.load %17[%arg6] : memref<?xi32>
        %19 = affine.load %9[0] : memref<1xmemref<?xi32>>
        %20 = arith.index_cast %18 : i32 to index
        %21 = memref.load %19[%20] : memref<?xi32>
        %22:4 = scf.while (%arg10 = %21, %arg11 = %arg7, %arg12 = %arg8, %arg13 = %arg9) : (i32, i64, i32, i64) -> (i64, i32, i64, i32) {
          %23 = arith.cmpi ne, %arg10, %c-1_i32 : i32
          scf.condition(%23) %arg11, %arg12, %arg13, %arg10 : i64, i32, i64, i32
        } do {
        ^bb0(%arg10: i64, %arg11: i32, %arg12: i64, %arg13: i32):
          %23 = affine.load %10[0] : memref<1xmemref<?x2xi32>>
          %24 = arith.index_cast %arg13 : i32 to index
          %25 = memref.load %23[%24, %c0] : memref<?x2xi32>
          %26 = affine.load %4[0] : memref<1xmemref<?xi32>>
          %27 = arith.index_cast %25 : i32 to index
          %28 = memref.load %26[%27] : memref<?xi32>
          %29 = arith.cmpi eq, %28, %c-1_i32 : i32
          %30:3 = scf.if %29 -> (i64, i32, i64) {
            memref.store %12, %26[%27] : memref<?xi32>
            %33 = affine.load %8[0] : memref<1xmemref<?xi32>>
            %34 = arith.addi %arg11, %c1_i32 : i32
            %35 = arith.index_cast %arg11 : i32 to index
            memref.store %25, %33[%35] : memref<?xi32>
            %36 = arith.addi %arg10, %c1_i64 : i64
            %37 = arith.muli %25, %c-1640531535_i32 : i32
            %38 = arith.addi %37, %12 : i32
            %39 = arith.extui %38 : i32 to i64
            %40 = arith.addi %arg12, %39 : i64
            scf.yield %36, %34, %40 : i64, i32, i64
          } else {
            scf.yield %arg10, %arg11, %arg12 : i64, i32, i64
          }
          %31 = affine.load %10[0] : memref<1xmemref<?x2xi32>>
          %32 = memref.load %31[%24, %c1] : memref<?x2xi32>
          scf.yield %32, %30#0, %30#1, %30#2 : i32, i64, i32, i64
        }
        scf.yield %22#0, %22#1, %22#2 : i64, i32, i64
      }
      %15 = affine.load %0[0] : memref<1xmemref<?xi32>>
      %16 = affine.load %8[0] : memref<1xmemref<?xi32>>
      affine.store %16, %0[0] : memref<1xmemref<?xi32>>
      affine.store %15, %8[0] : memref<1xmemref<?xi32>>
      scf.yield %14#0, %12, %14#1, %14#2 : i64, i32, i32, i64
    }
    affine.store %11#1, %arg1[0] : memref<?xi32>
    affine.store %11#0, %arg0[0] : memref<?xi64>
    return %11#2 : i64
  }
  func.func @bfs_a2(%arg0: memref<?xi64>, %arg1: memref<?xi32>) -> i64 attributes {llvm.linkage = #llvm.linkage<external>} {
    %c-3_i32 = arith.constant -3 : i32
    %c-2_i32 = arith.constant -2 : i32
    %c-4_i32 = arith.constant -4 : i32
    %c1_i32 = arith.constant 1 : i32
    %c0 = arith.constant 0 : index
    %false = arith.constant false
    %true = arith.constant true
    %c1_i64 = arith.constant 1 : i64
    %c-1640531535_i32 = arith.constant -1640531535 : i32
    %c-1_i32 = arith.constant -1 : i32
    %c4_i32 = arith.constant 4 : i32
    %c0_i32 = arith.constant 0 : i32
    %c0_i64 = arith.constant 0 : i64
    %c1 = arith.constant 1 : index
    %alloca = memref.alloca() : memref<4xi32>
    %0 = memref.get_global @fcur : memref<1xmemref<?xi32>>
    %1 = affine.load %0[0] : memref<1xmemref<?xi32>>
    %2 = memref.get_global @bfs_src : memref<1xi32>
    %3 = affine.load %2[0] : memref<1xi32>
    affine.store %3, %1[0] : memref<?xi32>
    %4 = memref.get_global @dist : memref<1xmemref<?xi32>>
    %5 = affine.load %4[0] : memref<1xmemref<?xi32>>
    %6 = affine.load %2[0] : memref<1xi32>
    %7 = arith.index_cast %6 : i32 to index
    affine.store %c0_i32, %5[symbol(%7)] : memref<?xi32>
    %8 = memref.get_global @lhead : memref<1xmemref<?xi32>>
    %9 = memref.get_global @fnxt : memref<1xmemref<?xi32>>
    %10 = memref.get_global @ledges : memref<1xmemref<?x2xi32>>
    %11:4 = scf.while (%arg2 = %c0_i64, %arg3 = %c0_i32, %arg4 = %c1_i32, %arg5 = %c0_i64) : (i64, i32, i32, i64) -> (i64, i32, i64, i32) {
      %12 = arith.cmpi ne, %arg4, %c0_i32 : i32
      scf.condition(%12) %arg2, %arg3, %arg5, %arg4 : i64, i32, i64, i32
    } do {
    ^bb0(%arg2: i64, %arg3: i32, %arg4: i64, %arg5: i32):
      %12 = arith.addi %arg3, %c1_i32 : i32
      %13:4 = scf.while (%arg6 = %c4_i32, %arg7 = %c0_i32, %arg8 = %arg4) : (i32, i32, i64) -> (i32, i32, i64, i32) {
        %19 = arith.addi %arg6, %c-4_i32 : i32
        %20 = arith.cmpi sle, %arg6, %arg5 : i32
        scf.condition(%20) %19, %arg7, %arg8, %arg6 : i32, i32, i64, i32
      } do {
      ^bb0(%arg6: i32, %arg7: i32, %arg8: i64, %arg9: i32):
        %19 = arith.addi %arg9, %c-4_i32 : i32
        %20 = affine.load %8[0] : memref<1xmemref<?xi32>>
        %21 = affine.load %0[0] : memref<1xmemref<?xi32>>
        %22 = arith.index_cast %19 : i32 to index
        %23 = memref.load %21[%22] : memref<?xi32>
        %24 = arith.index_cast %23 : i32 to index
        %25 = memref.load %20[%24] : memref<?xi32>
        %26 = arith.addi %arg9, %c-3_i32 : i32
        %27 = arith.index_cast %26 : i32 to index
        %28 = memref.load %21[%27] : memref<?xi32>
        %29 = arith.index_cast %28 : i32 to index
        %30 = memref.load %20[%29] : memref<?xi32>
        %31 = arith.addi %arg9, %c-2_i32 : i32
        %32 = arith.index_cast %31 : i32 to index
        %33 = memref.load %21[%32] : memref<?xi32>
        %34 = arith.index_cast %33 : i32 to index
        %35 = memref.load %20[%34] : memref<?xi32>
        %36 = arith.addi %arg9, %c-1_i32 : i32
        %37 = arith.index_cast %36 : i32 to index
        %38 = memref.load %21[%37] : memref<?xi32>
        %39 = arith.index_cast %38 : i32 to index
        %40 = memref.load %20[%39] : memref<?xi32>
        %41 = arith.cmpi ne, %25, %c-1_i32 : i32
        %42 = scf.if %41 -> (i1) {
          scf.yield %true : i1
        } else {
          %48 = arith.cmpi ne, %30, %c-1_i32 : i32
          scf.yield %48 : i1
        }
        %43 = scf.if %42 -> (i1) {
          scf.yield %true : i1
        } else {
          %48 = arith.cmpi ne, %35, %c-1_i32 : i32
          scf.yield %48 : i1
        }
        %44 = scf.if %43 -> (i1) {
          scf.yield %true : i1
        } else {
          %48 = arith.cmpi ne, %40, %c-1_i32 : i32
          scf.yield %48 : i1
        }
        %45 = arith.extsi %44 : i1 to i32
        %46:9 = scf.while (%arg10 = %45, %arg11 = %25, %arg12 = %30, %arg13 = %35, %arg14 = %40, %arg15 = %arg7, %arg16 = %arg8) : (i32, i32, i32, i32, i32, i32, i64) -> (i32, i32, i32, i32, i32, i32, i64, i32, i64) {
          %48 = arith.cmpi ne, %arg10, %c0_i32 : i32
          %49:9 = scf.if %48 -> (i32, i32, i32, i32, i32, i32, i64, i32, i64) {
            %50 = arith.cmpi ne, %arg11, %c-1_i32 : i32
            %51 = scf.if %50 -> (i32) {
              %74 = affine.load %10[0] : memref<1xmemref<?x2xi32>>
              %75 = arith.index_cast %arg11 : i32 to index
              %76 = memref.load %74[%75, %c0] : memref<?x2xi32>
              scf.yield %76 : i32
            } else {
              scf.yield %c-1_i32 : i32
            }
            %52 = arith.cmpi ne, %arg12, %c-1_i32 : i32
            %53 = scf.if %52 -> (i32) {
              %74 = affine.load %10[0] : memref<1xmemref<?x2xi32>>
              %75 = arith.index_cast %arg12 : i32 to index
              %76 = memref.load %74[%75, %c0] : memref<?x2xi32>
              scf.yield %76 : i32
            } else {
              scf.yield %c-1_i32 : i32
            }
            %54 = arith.cmpi ne, %arg13, %c-1_i32 : i32
            %55 = scf.if %54 -> (i32) {
              %74 = affine.load %10[0] : memref<1xmemref<?x2xi32>>
              %75 = arith.index_cast %arg13 : i32 to index
              %76 = memref.load %74[%75, %c0] : memref<?x2xi32>
              scf.yield %76 : i32
            } else {
              scf.yield %c-1_i32 : i32
            }
            %56 = arith.cmpi ne, %arg14, %c-1_i32 : i32
            %57 = scf.if %56 -> (i32) {
              %74 = affine.load %10[0] : memref<1xmemref<?x2xi32>>
              %75 = arith.index_cast %arg14 : i32 to index
              %76 = memref.load %74[%75, %c0] : memref<?x2xi32>
              scf.yield %76 : i32
            } else {
              scf.yield %c-1_i32 : i32
            }
            affine.store %51, %alloca[0] : memref<4xi32>
            affine.store %53, %alloca[1] : memref<4xi32>
            affine.store %55, %alloca[2] : memref<4xi32>
            affine.store %57, %alloca[3] : memref<4xi32>
            %58:2 = affine.for %arg17 = 0 to 4 iter_args(%arg18 = %arg15, %arg19 = %arg16) -> (i32, i64) {
              %74 = affine.load %alloca[%arg17] : memref<4xi32>
              %75 = arith.cmpi ne, %74, %c-1_i32 : i32
              %76:2 = scf.if %75 -> (i32, i64) {
                %77 = affine.load %4[0] : memref<1xmemref<?xi32>>
                %78 = arith.index_cast %74 : i32 to index
                %79 = memref.load %77[%78] : memref<?xi32>
                %80 = arith.cmpi eq, %79, %c-1_i32 : i32
                %81:2 = scf.if %80 -> (i32, i64) {
                  memref.store %12, %77[%78] : memref<?xi32>
                  %82 = affine.load %9[0] : memref<1xmemref<?xi32>>
                  %83 = arith.addi %arg18, %c1_i32 : i32
                  %84 = arith.index_cast %arg18 : i32 to index
                  memref.store %74, %82[%84] : memref<?xi32>
                  %85 = arith.muli %74, %c-1640531535_i32 : i32
                  %86 = arith.addi %85, %12 : i32
                  %87 = arith.extui %86 : i32 to i64
                  %88 = arith.addi %arg19, %87 : i64
                  scf.yield %83, %88 : i32, i64
                } else {
                  scf.yield %arg18, %arg19 : i32, i64
                }
                scf.yield %81#0, %81#1 : i32, i64
              } else {
                scf.yield %arg18, %arg19 : i32, i64
              }
              affine.yield %76#0, %76#1 : i32, i64
            }
            %59:3 = scf.if %50 -> (i32, i1, i1) {
              %74 = affine.load %10[0] : memref<1xmemref<?x2xi32>>
              %75 = arith.index_cast %arg11 : i32 to index
              %76 = memref.load %74[%75, %c1] : memref<?x2xi32>
              %77 = arith.cmpi ne, %76, %c-1_i32 : i32
              %78 = arith.cmpi eq, %76, %c-1_i32 : i32
              scf.yield %76, %77, %78 : i32, i1, i1
            } else {
              scf.yield %c-1_i32, %false, %true : i32, i1, i1
            }
            %60:2 = scf.if %52 -> (i32, i1) {
              %74 = affine.load %10[0] : memref<1xmemref<?x2xi32>>
              %75 = arith.index_cast %arg12 : i32 to index
              %76 = memref.load %74[%75, %c1] : memref<?x2xi32>
              %77 = arith.cmpi ne, %76, %c-1_i32 : i32
              scf.yield %76, %77 : i32, i1
            } else {
              scf.yield %c-1_i32, %false : i32, i1
            }
            %61:2 = scf.if %54 -> (i32, i1) {
              %74 = affine.load %10[0] : memref<1xmemref<?x2xi32>>
              %75 = arith.index_cast %arg13 : i32 to index
              %76 = memref.load %74[%75, %c1] : memref<?x2xi32>
              %77 = arith.cmpi ne, %76, %c-1_i32 : i32
              scf.yield %76, %77 : i32, i1
            } else {
              scf.yield %c-1_i32, %false : i32, i1
            }
            %62:2 = scf.if %56 -> (i32, i1) {
              %74 = affine.load %10[0] : memref<1xmemref<?x2xi32>>
              %75 = arith.index_cast %arg14 : i32 to index
              %76 = memref.load %74[%75, %c1] : memref<?x2xi32>
              %77 = arith.cmpi ne, %76, %c-1_i32 : i32
              scf.yield %76, %77 : i32, i1
            } else {
              scf.yield %c-1_i32, %false : i32, i1
            }
            %63 = arith.andi %59#2, %60#1 : i1
            %64 = arith.ori %59#1, %63 : i1
            %65 = arith.xori %64, %true : i1
            %66 = arith.andi %65, %61#1 : i1
            %67 = arith.ori %64, %66 : i1
            %68 = arith.xori %67, %true : i1
            %69 = arith.andi %68, %62#1 : i1
            %70 = arith.ori %67, %69 : i1
            %71 = arith.extsi %70 : i1 to i32
            %72 = llvm.mlir.undef : i32
            %73 = llvm.mlir.undef : i64
            scf.yield %71, %59#0, %60#0, %61#0, %62#0, %58#0, %58#1, %72, %73 : i32, i32, i32, i32, i32, i32, i64, i32, i64
          } else {
            scf.yield %arg10, %arg11, %arg12, %arg13, %arg14, %arg15, %arg16, %arg15, %arg16 : i32, i32, i32, i32, i32, i32, i64, i32, i64
          }
          scf.condition(%48) %49#0, %49#1, %49#2, %49#3, %49#4, %49#5, %49#6, %49#7, %49#8 : i32, i32, i32, i32, i32, i32, i64, i32, i64
        } do {
        ^bb0(%arg10: i32, %arg11: i32, %arg12: i32, %arg13: i32, %arg14: i32, %arg15: i32, %arg16: i64, %arg17: i32, %arg18: i64):
          scf.yield %arg10, %arg11, %arg12, %arg13, %arg14, %arg15, %arg16 : i32, i32, i32, i32, i32, i32, i64
        }
        %47 = arith.addi %arg9, %c4_i32 : i32
        scf.yield %47, %46#7, %46#8 : i32, i32, i64
      }
      %14 = arith.index_cast %arg5 : i32 to index
      %15 = arith.index_cast %13#0 : i32 to index
      %16:3 = scf.for %arg6 = %15 to %14 step %c1 iter_args(%arg7 = %arg2, %arg8 = %13#1, %arg9 = %13#2) -> (i64, i32, i64) {
        %19 = affine.load %0[0] : memref<1xmemref<?xi32>>
        %20 = memref.load %19[%arg6] : memref<?xi32>
        %21 = affine.load %8[0] : memref<1xmemref<?xi32>>
        %22 = arith.index_cast %20 : i32 to index
        %23 = memref.load %21[%22] : memref<?xi32>
        %24:4 = scf.while (%arg10 = %23, %arg11 = %arg7, %arg12 = %arg8, %arg13 = %arg9) : (i32, i64, i32, i64) -> (i64, i32, i64, i32) {
          %25 = arith.cmpi ne, %arg10, %c-1_i32 : i32
          scf.condition(%25) %arg11, %arg12, %arg13, %arg10 : i64, i32, i64, i32
        } do {
        ^bb0(%arg10: i64, %arg11: i32, %arg12: i64, %arg13: i32):
          %25 = affine.load %10[0] : memref<1xmemref<?x2xi32>>
          %26 = arith.index_cast %arg13 : i32 to index
          %27 = memref.load %25[%26, %c0] : memref<?x2xi32>
          %28 = affine.load %4[0] : memref<1xmemref<?xi32>>
          %29 = arith.index_cast %27 : i32 to index
          %30 = memref.load %28[%29] : memref<?xi32>
          %31 = arith.cmpi eq, %30, %c-1_i32 : i32
          %32:3 = scf.if %31 -> (i64, i32, i64) {
            memref.store %12, %28[%29] : memref<?xi32>
            %35 = affine.load %9[0] : memref<1xmemref<?xi32>>
            %36 = arith.addi %arg11, %c1_i32 : i32
            %37 = arith.index_cast %arg11 : i32 to index
            memref.store %27, %35[%37] : memref<?xi32>
            %38 = arith.addi %arg10, %c1_i64 : i64
            %39 = arith.muli %27, %c-1640531535_i32 : i32
            %40 = arith.addi %39, %12 : i32
            %41 = arith.extui %40 : i32 to i64
            %42 = arith.addi %arg12, %41 : i64
            scf.yield %38, %36, %42 : i64, i32, i64
          } else {
            scf.yield %arg10, %arg11, %arg12 : i64, i32, i64
          }
          %33 = affine.load %10[0] : memref<1xmemref<?x2xi32>>
          %34 = memref.load %33[%26, %c1] : memref<?x2xi32>
          scf.yield %34, %32#0, %32#1, %32#2 : i32, i64, i32, i64
        }
        scf.yield %24#0, %24#1, %24#2 : i64, i32, i64
      }
      %17 = affine.load %0[0] : memref<1xmemref<?xi32>>
      %18 = affine.load %9[0] : memref<1xmemref<?xi32>>
      affine.store %18, %0[0] : memref<1xmemref<?xi32>>
      affine.store %17, %9[0] : memref<1xmemref<?xi32>>
      scf.yield %16#0, %12, %16#1, %16#2 : i64, i32, i32, i64
    }
    affine.store %11#1, %arg1[0] : memref<?xi32>
    affine.store %11#0, %arg0[0] : memref<?xi64>
    return %11#2 : i64
  }
  func.func @bfs_b(%arg0: memref<?xi64>, %arg1: memref<?xi32>) -> i64 attributes {llvm.linkage = #llvm.linkage<external>} {
    %c0 = arith.constant 0 : index
    %c1 = arith.constant 1 : index
    %c1_i32 = arith.constant 1 : i32
    %c-1640531535_i32 = arith.constant -1640531535 : i32
    %c1_i64 = arith.constant 1 : i64
    %c-1_i32 = arith.constant -1 : i32
    %c0_i32 = arith.constant 0 : i32
    %c0_i64 = arith.constant 0 : i64
    %0 = memref.get_global @fcur : memref<1xmemref<?xi32>>
    %1 = affine.load %0[0] : memref<1xmemref<?xi32>>
    %2 = memref.get_global @bfs_src : memref<1xi32>
    %3 = affine.load %2[0] : memref<1xi32>
    affine.store %3, %1[0] : memref<?xi32>
    %4 = memref.get_global @dist : memref<1xmemref<?xi32>>
    %5 = affine.load %4[0] : memref<1xmemref<?xi32>>
    %6 = affine.load %2[0] : memref<1xi32>
    %7 = arith.index_cast %6 : i32 to index
    affine.store %c0_i32, %5[symbol(%7)] : memref<?xi32>
    %8 = memref.get_global @fnxt : memref<1xmemref<?xi32>>
    %9 = memref.get_global @row : memref<1xmemref<?xi32>>
    %10 = memref.get_global @col : memref<1xmemref<?xi32>>
    %11:4 = scf.while (%arg2 = %c0_i64, %arg3 = %c0_i32, %arg4 = %c1_i32, %arg5 = %c0_i64) : (i64, i32, i32, i64) -> (i64, i32, i64, i32) {
      %12 = arith.cmpi ne, %arg4, %c0_i32 : i32
      scf.condition(%12) %arg2, %arg3, %arg5, %arg4 : i64, i32, i64, i32
    } do {
    ^bb0(%arg2: i64, %arg3: i32, %arg4: i64, %arg5: i32):
      %12 = arith.addi %arg3, %c1_i32 : i32
      %13 = arith.index_cast %arg5 : i32 to index
      %14:3 = scf.for %arg6 = %c0 to %13 step %c1 iter_args(%arg7 = %arg2, %arg8 = %c0_i32, %arg9 = %arg4) -> (i64, i32, i64) {
        %17 = affine.load %0[0] : memref<1xmemref<?xi32>>
        %18 = memref.load %17[%arg6] : memref<?xi32>
        %19 = affine.load %9[0] : memref<1xmemref<?xi32>>
        %20 = arith.index_cast %18 : i32 to index
        %21 = memref.load %19[%20] : memref<?xi32>
        %22 = arith.addi %18, %c1_i32 : i32
        %23 = arith.index_cast %22 : i32 to index
        %24:4 = scf.while (%arg10 = %21, %arg11 = %arg7, %arg12 = %arg8, %arg13 = %arg9) : (i32, i64, i32, i64) -> (i64, i32, i64, i32) {
          %25 = affine.load %9[0] : memref<1xmemref<?xi32>>
          %26 = memref.load %25[%23] : memref<?xi32>
          %27 = arith.cmpi slt, %arg10, %26 : i32
          scf.condition(%27) %arg11, %arg12, %arg13, %arg10 : i64, i32, i64, i32
        } do {
        ^bb0(%arg10: i64, %arg11: i32, %arg12: i64, %arg13: i32):
          %25 = affine.load %10[0] : memref<1xmemref<?xi32>>
          %26 = arith.index_cast %arg13 : i32 to index
          %27 = memref.load %25[%26] : memref<?xi32>
          %28 = affine.load %4[0] : memref<1xmemref<?xi32>>
          %29 = arith.index_cast %27 : i32 to index
          %30 = memref.load %28[%29] : memref<?xi32>
          %31 = arith.cmpi eq, %30, %c-1_i32 : i32
          %32:3 = scf.if %31 -> (i64, i32, i64) {
            memref.store %12, %28[%29] : memref<?xi32>
            %34 = affine.load %8[0] : memref<1xmemref<?xi32>>
            %35 = arith.addi %arg11, %c1_i32 : i32
            %36 = arith.index_cast %arg11 : i32 to index
            memref.store %27, %34[%36] : memref<?xi32>
            %37 = arith.addi %arg10, %c1_i64 : i64
            %38 = arith.muli %27, %c-1640531535_i32 : i32
            %39 = arith.addi %38, %12 : i32
            %40 = arith.extui %39 : i32 to i64
            %41 = arith.addi %arg12, %40 : i64
            scf.yield %37, %35, %41 : i64, i32, i64
          } else {
            scf.yield %arg10, %arg11, %arg12 : i64, i32, i64
          }
          %33 = arith.addi %arg13, %c1_i32 : i32
          scf.yield %33, %32#0, %32#1, %32#2 : i32, i64, i32, i64
        }
        scf.yield %24#0, %24#1, %24#2 : i64, i32, i64
      }
      %15 = affine.load %0[0] : memref<1xmemref<?xi32>>
      %16 = affine.load %8[0] : memref<1xmemref<?xi32>>
      affine.store %16, %0[0] : memref<1xmemref<?xi32>>
      affine.store %15, %8[0] : memref<1xmemref<?xi32>>
      scf.yield %14#0, %12, %14#1, %14#2 : i64, i32, i32, i64
    }
    affine.store %11#1, %arg1[0] : memref<?xi32>
    affine.store %11#0, %arg0[0] : memref<?xi64>
    return %11#2 : i64
  }
  func.func @bfs_c(%arg0: memref<?xi64>, %arg1: memref<?xi32>) -> i64 attributes {llvm.linkage = #llvm.linkage<external>} {
    %c0 = arith.constant 0 : index
    %c1 = arith.constant 1 : index
    %c1_i32 = arith.constant 1 : i32
    %c-1640531535_i32 = arith.constant -1640531535 : i32
    %c1_i64 = arith.constant 1 : i64
    %c-1_i32 = arith.constant -1 : i32
    %c0_i32 = arith.constant 0 : i32
    %c0_i64 = arith.constant 0 : i64
    %0 = memref.get_global @fcur : memref<1xmemref<?xi32>>
    %1 = affine.load %0[0] : memref<1xmemref<?xi32>>
    %2 = memref.get_global @bfs_src : memref<1xi32>
    %3 = affine.load %2[0] : memref<1xi32>
    affine.store %3, %1[0] : memref<?xi32>
    %4 = memref.get_global @dist : memref<1xmemref<?xi32>>
    %5 = affine.load %4[0] : memref<1xmemref<?xi32>>
    %6 = affine.load %2[0] : memref<1xi32>
    %7 = arith.index_cast %6 : i32 to index
    affine.store %c0_i32, %5[symbol(%7)] : memref<?xi32>
    %8 = memref.get_global @fnxt : memref<1xmemref<?xi32>>
    %9 = memref.get_global @row : memref<1xmemref<?xi32>>
    %10 = memref.get_global @col : memref<1xmemref<?xi32>>
    %11:4 = scf.while (%arg2 = %c0_i64, %arg3 = %c0_i32, %arg4 = %c1_i32, %arg5 = %c0_i64) : (i64, i32, i32, i64) -> (i64, i32, i64, i32) {
      %12 = arith.cmpi ne, %arg4, %c0_i32 : i32
      scf.condition(%12) %arg2, %arg3, %arg5, %arg4 : i64, i32, i64, i32
    } do {
    ^bb0(%arg2: i64, %arg3: i32, %arg4: i64, %arg5: i32):
      %12 = arith.addi %arg3, %c1_i32 : i32
      %13 = arith.index_cast %arg5 : i32 to index
      %14:3 = scf.for %arg6 = %c0 to %13 step %c1 iter_args(%arg7 = %arg2, %arg8 = %c0_i32, %arg9 = %arg4) -> (i64, i32, i64) {
        %17 = affine.load %0[0] : memref<1xmemref<?xi32>>
        %18 = memref.load %17[%arg6] : memref<?xi32>
        %19 = affine.load %9[0] : memref<1xmemref<?xi32>>
        %20 = arith.index_cast %18 : i32 to index
        %21 = memref.load %19[%20] : memref<?xi32>
        %22 = arith.addi %18, %c1_i32 : i32
        %23 = arith.index_cast %22 : i32 to index
        %24 = memref.load %19[%23] : memref<?xi32>
        %25 = arith.index_cast %24 : i32 to index
        %26 = arith.index_cast %21 : i32 to index
        %27:3 = scf.for %arg10 = %26 to %25 step %c1 iter_args(%arg11 = %arg7, %arg12 = %arg8, %arg13 = %arg9) -> (i64, i32, i64) {
          %28 = affine.load %10[0] : memref<1xmemref<?xi32>>
          %29 = memref.load %28[%arg10] : memref<?xi32>
          %30 = affine.load %4[0] : memref<1xmemref<?xi32>>
          %31 = arith.index_cast %29 : i32 to index
          %32 = memref.load %30[%31] : memref<?xi32>
          %33 = arith.cmpi eq, %32, %c-1_i32 : i32
          %34:3 = scf.if %33 -> (i64, i32, i64) {
            memref.store %12, %30[%31] : memref<?xi32>
            %35 = affine.load %8[0] : memref<1xmemref<?xi32>>
            %36 = arith.addi %arg12, %c1_i32 : i32
            %37 = arith.index_cast %arg12 : i32 to index
            memref.store %29, %35[%37] : memref<?xi32>
            %38 = arith.addi %arg11, %c1_i64 : i64
            %39 = arith.muli %29, %c-1640531535_i32 : i32
            %40 = arith.addi %39, %12 : i32
            %41 = arith.extui %40 : i32 to i64
            %42 = arith.addi %arg13, %41 : i64
            scf.yield %38, %36, %42 : i64, i32, i64
          } else {
            scf.yield %arg11, %arg12, %arg13 : i64, i32, i64
          }
          scf.yield %34#0, %34#1, %34#2 : i64, i32, i64
        }
        scf.yield %27#0, %27#1, %27#2 : i64, i32, i64
      }
      %15 = affine.load %0[0] : memref<1xmemref<?xi32>>
      %16 = affine.load %8[0] : memref<1xmemref<?xi32>>
      affine.store %16, %0[0] : memref<1xmemref<?xi32>>
      affine.store %15, %8[0] : memref<1xmemref<?xi32>>
      scf.yield %14#0, %12, %14#1, %14#2 : i64, i32, i32, i64
    }
    affine.store %11#1, %arg1[0] : memref<?xi32>
    affine.store %11#0, %arg0[0] : memref<?xi64>
    return %11#2 : i64
  }
  func.func @bfs_d(%arg0: memref<?xi64>, %arg1: memref<?xi32>) -> i64 attributes {llvm.linkage = #llvm.linkage<external>} {
    %c0 = arith.constant 0 : index
    %c32 = arith.constant 32 : index
    %c1 = arith.constant 1 : index
    %c1_i32 = arith.constant 1 : i32
    %c-1640531535_i32 = arith.constant -1640531535 : i32
    %c1_i64 = arith.constant 1 : i64
    %c-1_i32 = arith.constant -1 : i32
    %c32_i32 = arith.constant 32 : i32
    %c0_i32 = arith.constant 0 : i32
    %c0_i64 = arith.constant 0 : i64
    %0 = memref.get_global @fcur : memref<1xmemref<?xi32>>
    %1 = affine.load %0[0] : memref<1xmemref<?xi32>>
    %2 = memref.get_global @bfs_src : memref<1xi32>
    %3 = affine.load %2[0] : memref<1xi32>
    affine.store %3, %1[0] : memref<?xi32>
    %4 = memref.get_global @dist : memref<1xmemref<?xi32>>
    %5 = affine.load %4[0] : memref<1xmemref<?xi32>>
    %6 = affine.load %2[0] : memref<1xi32>
    %7 = arith.index_cast %6 : i32 to index
    affine.store %c0_i32, %5[symbol(%7)] : memref<?xi32>
    %8 = memref.get_global @fnxt : memref<1xmemref<?xi32>>
    %9 = memref.get_global @row : memref<1xmemref<?xi32>>
    %10 = memref.get_global @col : memref<1xmemref<?xi32>>
    %11:4 = scf.while (%arg2 = %c0_i64, %arg3 = %c0_i32, %arg4 = %c1_i32, %arg5 = %c0_i64) : (i64, i32, i32, i64) -> (i64, i32, i64, i32) {
      %12 = arith.cmpi ne, %arg4, %c0_i32 : i32
      scf.condition(%12) %arg2, %arg3, %arg5, %arg4 : i64, i32, i64, i32
    } do {
    ^bb0(%arg2: i64, %arg3: i32, %arg4: i64, %arg5: i32):
      %12 = arith.addi %arg3, %c1_i32 : i32
      %13 = arith.index_cast %arg5 : i32 to index
      %14:3 = scf.for %arg6 = %c0 to %13 step %c32 iter_args(%arg7 = %arg2, %arg8 = %c0_i32, %arg9 = %arg4) -> (i64, i32, i64) {
        %17 = arith.index_cast %arg6 : index to i32
        %18 = arith.addi %17, %c32_i32 : i32
        %19 = arith.cmpi slt, %18, %arg5 : i32
        %20 = arith.select %19, %18, %arg5 : i32
        %21 = arith.index_cast %20 : i32 to index
        %22:3 = scf.for %arg10 = %arg6 to %21 step %c1 iter_args(%arg11 = %arg7, %arg12 = %arg8, %arg13 = %arg9) -> (i64, i32, i64) {
          %23:3 = scf.for %arg14 = %arg6 to %21 step %c1 iter_args(%arg15 = %arg11, %arg16 = %arg12, %arg17 = %arg13) -> (i64, i32, i64) {
            %24 = affine.load %0[0] : memref<1xmemref<?xi32>>
            %25 = memref.load %24[%arg14] : memref<?xi32>
            %26 = affine.load %9[0] : memref<1xmemref<?xi32>>
            %27 = arith.index_cast %25 : i32 to index
            %28 = memref.load %26[%27] : memref<?xi32>
            %29 = arith.addi %25, %c1_i32 : i32
            %30 = arith.index_cast %29 : i32 to index
            %31 = memref.load %26[%30] : memref<?xi32>
            %32 = arith.index_cast %31 : i32 to index
            %33 = arith.index_cast %28 : i32 to index
            %34:3 = scf.for %arg18 = %33 to %32 step %c1 iter_args(%arg19 = %arg15, %arg20 = %arg16, %arg21 = %arg17) -> (i64, i32, i64) {
              %35 = affine.load %10[0] : memref<1xmemref<?xi32>>
              %36 = memref.load %35[%arg18] : memref<?xi32>
              %37 = affine.load %4[0] : memref<1xmemref<?xi32>>
              %38 = arith.index_cast %36 : i32 to index
              %39 = memref.load %37[%38] : memref<?xi32>
              %40 = arith.cmpi eq, %39, %c-1_i32 : i32
              %41:3 = scf.if %40 -> (i64, i32, i64) {
                memref.store %12, %37[%38] : memref<?xi32>
                %42 = affine.load %8[0] : memref<1xmemref<?xi32>>
                %43 = arith.addi %arg20, %c1_i32 : i32
                %44 = arith.index_cast %arg20 : i32 to index
                memref.store %36, %42[%44] : memref<?xi32>
                %45 = arith.addi %arg19, %c1_i64 : i64
                %46 = arith.muli %36, %c-1640531535_i32 : i32
                %47 = arith.addi %46, %12 : i32
                %48 = arith.extui %47 : i32 to i64
                %49 = arith.addi %arg21, %48 : i64
                scf.yield %45, %43, %49 : i64, i32, i64
              } else {
                scf.yield %arg19, %arg20, %arg21 : i64, i32, i64
              }
              scf.yield %41#0, %41#1, %41#2 : i64, i32, i64
            }
            scf.yield %34#0, %34#1, %34#2 : i64, i32, i64
          }
          scf.yield %23#0, %23#1, %23#2 : i64, i32, i64
        }
        scf.yield %22#0, %22#1, %22#2 : i64, i32, i64
      }
      %15 = affine.load %0[0] : memref<1xmemref<?xi32>>
      %16 = affine.load %8[0] : memref<1xmemref<?xi32>>
      affine.store %16, %0[0] : memref<1xmemref<?xi32>>
      affine.store %15, %8[0] : memref<1xmemref<?xi32>>
      scf.yield %14#0, %12, %14#1, %14#2 : i64, i32, i32, i64
    }
    affine.store %11#1, %arg1[0] : memref<?xi32>
    affine.store %11#0, %arg0[0] : memref<?xi64>
    return %11#2 : i64
  }
}
