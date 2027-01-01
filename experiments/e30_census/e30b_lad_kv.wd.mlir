module attributes {dlti.dl_spec = #dlti.dl_spec<#dlti.dl_entry<!llvm.ptr, dense<64> : vector<4xi32>>, #dlti.dl_entry<i64, dense<64> : vector<2xi32>>, #dlti.dl_entry<i128, dense<128> : vector<2xi32>>, #dlti.dl_entry<f16, dense<16> : vector<2xi32>>, #dlti.dl_entry<f64, dense<64> : vector<2xi32>>, #dlti.dl_entry<f128, dense<128> : vector<2xi32>>, #dlti.dl_entry<i8, dense<8> : vector<2xi32>>, #dlti.dl_entry<i1, dense<8> : vector<2xi32>>, #dlti.dl_entry<i32, dense<32> : vector<2xi32>>, #dlti.dl_entry<i16, dense<16> : vector<2xi32>>, #dlti.dl_entry<"dlti.stack_alignment", 128 : i32>, #dlti.dl_entry<"dlti.endianness", "little">>, llvm.data_layout = "e-m:o-i64:64-i128:128-n32:64-S128", llvm.target_triple = "arm64-apple-macosx18.0.0", "polygeist.target-cpu" = "apple-m1", "polygeist.target-features" = "+aes,+crc,+dotprod,+fp-armv8,+fp16fml,+fullfp16,+lse,+neon,+ras,+rcpc,+rdm,+sha2,+sha3,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a,+zcm,+zcz"} {
  llvm.func @__builtin_prefetch(!llvm.ptr, ...)
  memref.global @inskeys : memref<1xmemref<?xi32>> = uninitialized
  memref.global @probes : memref<1xmemref<?xi32>> = uninitialized
  memref.global @sval : memref<1xmemref<?xi32>> = uninitialized
  memref.global @skey : memref<1xmemref<?xi32>> = uninitialized
  memref.global "private" @taos : memref<1xmemref<?x2xi32>> = uninitialized
  memref.global @rs : memref<1xi64> = dense<88172645463325252>
  func.func @xs() -> i64 attributes {llvm.linkage = #llvm.linkage<external>} {
    %c17_i64 = arith.constant 17 : i64
    %c7_i64 = arith.constant 7 : i64
    %c13_i64 = arith.constant 13 : i64
    %0 = memref.get_global @rs : memref<1xi64>
    %1 = affine.load %0[0] : memref<1xi64>
    %2 = arith.shli %1, %c13_i64 : i64
    %3 = arith.xori %1, %2 : i64
    affine.store %3, %0[0] : memref<1xi64>
    %4 = arith.shrui %3, %c7_i64 : i64
    %5 = arith.xori %3, %4 : i64
    affine.store %5, %0[0] : memref<1xi64>
    %6 = arith.shli %5, %c17_i64 : i64
    %7 = arith.xori %5, %6 : i64
    affine.store %7, %0[0] : memref<1xi64>
    return %7 : i64
  }
  func.func @kvhash(%arg0: i32) -> i32 attributes {llvm.linkage = #llvm.linkage<external>} {
    %c10_i32 = arith.constant 10 : i32
    %c-1640531535_i32 = arith.constant -1640531535 : i32
    %0 = arith.muli %arg0, %c-1640531535_i32 : i32
    %1 = arith.shrui %0, %c10_i32 : i32
    return %1 : i32
  }
  func.func @kv_build() attributes {llvm.linkage = #llvm.linkage<external>} {
    %c-1640531535_i32 = arith.constant -1640531535 : i32
    %c10_i32 = arith.constant 10 : i32
    %c13_i64 = arith.constant 13 : i64
    %c7_i64 = arith.constant 7 : i64
    %c17_i64 = arith.constant 17 : i64
    %c4 = arith.constant 4 : index
    %c0 = arith.constant 0 : index
    %c1 = arith.constant 1 : index
    %true = arith.constant true
    %c4194303_i32 = arith.constant 4194303 : i32
    %c2097151_i64 = arith.constant 2097151 : i64
    %c-1640531527_i32 = arith.constant -1640531527 : i32
    %c2097152_i32 = arith.constant 2097152 : i32
    %c1_i32 = arith.constant 1 : i32
    %c0_i32 = arith.constant 0 : i32
    %0 = memref.get_global @taos : memref<1xmemref<?x2xi32>>
    %alloc = memref.alloc() : memref<4194304x2xi32>
    %cast = memref.cast %alloc : memref<4194304x2xi32> to memref<?x2xi32>
    affine.store %cast, %0[0] : memref<1xmemref<?x2xi32>>
    %1 = memref.get_global @skey : memref<1xmemref<?xi32>>
    %alloc_0 = memref.alloc() : memref<4194304xi32>
    %cast_1 = memref.cast %alloc_0 : memref<4194304xi32> to memref<?xi32>
    affine.store %cast_1, %1[0] : memref<1xmemref<?xi32>>
    %2 = memref.get_global @sval : memref<1xmemref<?xi32>>
    %alloc_2 = memref.alloc() : memref<4194304xi32>
    %cast_3 = memref.cast %alloc_2 : memref<4194304xi32> to memref<?xi32>
    affine.store %cast_3, %2[0] : memref<1xmemref<?xi32>>
    affine.for %arg0 = 0 to 4194304 {
      %9 = affine.load %0[0] : memref<1xmemref<?x2xi32>>
      affine.store %c0_i32, %9[%arg0, 0] : memref<?x2xi32>
      %10 = affine.load %1[0] : memref<1xmemref<?xi32>>
      affine.store %c0_i32, %10[%arg0] : memref<?xi32>
    }
    %3 = memref.get_global @rs : memref<1xi64>
    affine.for %arg0 = 0 to 2097152 {
      %9 = affine.load %3[0] : memref<1xi64>
      %10 = arith.shli %9, %c13_i64 : i64
      %11 = arith.xori %9, %10 : i64
      affine.store %11, %3[0] : memref<1xi64>
      %12 = arith.shrui %11, %c7_i64 : i64
      %13 = arith.xori %11, %12 : i64
      affine.store %13, %3[0] : memref<1xi64>
      %14 = arith.shli %13, %c17_i64 : i64
      %15 = arith.xori %13, %14 : i64
      affine.store %15, %3[0] : memref<1xi64>
      %16 = arith.trunci %15 : i64 to i32
      %17 = arith.cmpi eq, %16, %c0_i32 : i32
      %18 = arith.select %17, %c1_i32, %16 : i32
      %19 = arith.xori %18, %c-1640531527_i32 : i32
      %20 = arith.muli %18, %c-1640531535_i32 : i32
      %21 = arith.shrui %20, %c10_i32 : i32
      %22 = affine.load %0[0] : memref<1xmemref<?x2xi32>>
      %23 = scf.while (%arg1 = %21) : (i32) -> i32 {
        %28 = arith.index_cast %arg1 : i32 to index
        %29 = memref.load %22[%28, %c0] : memref<?x2xi32>
        %30 = arith.cmpi ne, %29, %c0_i32 : i32
        scf.condition(%30) %arg1 : i32
      } do {
      ^bb0(%arg1: i32):
        %28 = arith.addi %arg1, %c1_i32 : i32
        %29 = arith.andi %28, %c4194303_i32 : i32
        scf.yield %29 : i32
      }
      %24 = arith.index_cast %23 : i32 to index
      memref.store %18, %22[%24, %c0] : memref<?x2xi32>
      %25 = affine.load %0[0] : memref<1xmemref<?x2xi32>>
      memref.store %19, %25[%24, %c1] : memref<?x2xi32>
      %26 = affine.load %1[0] : memref<1xmemref<?xi32>>
      memref.store %18, %26[%24] : memref<?xi32>
      %27 = affine.load %2[0] : memref<1xmemref<?xi32>>
      memref.store %19, %27[%24] : memref<?xi32>
    }
    %4 = memref.get_global @probes : memref<1xmemref<?xi32>>
    %alloc_4 = memref.alloc() : memref<2097152xi32>
    %cast_5 = memref.cast %alloc_4 : memref<2097152xi32> to memref<?xi32>
    affine.store %cast_5, %4[0] : memref<1xmemref<?xi32>>
    %5 = memref.get_global @inskeys : memref<1xmemref<?xi32>>
    %alloc_6 = memref.alloc() : memref<2097152xi32>
    %cast_7 = memref.cast %alloc_6 : memref<2097152xi32> to memref<?xi32>
    affine.store %cast_7, %5[0] : memref<1xmemref<?xi32>>
    %6:2 = affine.for %arg0 = 0 to 4194304 iter_args(%arg1 = %c0_i32, %arg2 = %true) -> (i32, i1) {
      %9 = arith.cmpi ult, %arg1, %c2097152_i32 : i32
      %10 = arith.andi %arg2, %9 : i1
      %11 = scf.if %10 -> (i32) {
        %12 = affine.load %1[0] : memref<1xmemref<?xi32>>
        %13 = affine.load %12[%arg0] : memref<?xi32>
        %14 = arith.cmpi ne, %13, %c0_i32 : i32
        %15 = scf.if %14 -> (i32) {
          %16 = affine.load %5[0] : memref<1xmemref<?xi32>>
          %17 = arith.addi %arg1, %c1_i32 : i32
          %18 = arith.index_cast %arg1 : i32 to index
          %19 = affine.load %12[%arg0] : memref<?xi32>
          memref.store %19, %16[%18] : memref<?xi32>
          scf.yield %17 : i32
        } else {
          scf.yield %arg1 : i32
        }
        scf.yield %15 : i32
      } else {
        scf.yield %arg1 : i32
      }
      affine.yield %11, %10 : i32, i1
    }
    %7 = memref.get_global @rs : memref<1xi64>
    %8 = memref.get_global @rs : memref<1xi64>
    affine.for %arg0 = 0 to 2097152 {
      %9 = affine.load %4[0] : memref<1xmemref<?xi32>>
      %10 = arith.remsi %arg0, %c4 : index
      %11 = arith.cmpi slt, %10, %c0 : index
      %12 = arith.addi %10, %c4 : index
      %13 = arith.select %11, %12, %10 : index
      %14 = arith.cmpi eq, %13, %c0 : index
      %15 = scf.if %14 -> (i32) {
        %16 = affine.load %5[0] : memref<1xmemref<?xi32>>
        %17 = affine.load %7[0] : memref<1xi64>
        %18 = arith.shli %17, %c13_i64 : i64
        %19 = arith.xori %17, %18 : i64
        affine.store %19, %7[0] : memref<1xi64>
        %20 = arith.shrui %19, %c7_i64 : i64
        %21 = arith.xori %19, %20 : i64
        affine.store %21, %7[0] : memref<1xi64>
        %22 = arith.shli %21, %c17_i64 : i64
        %23 = arith.xori %21, %22 : i64
        affine.store %23, %7[0] : memref<1xi64>
        %24 = arith.andi %23, %c2097151_i64 : i64
        %25 = arith.index_cast %24 : i64 to index
        %26 = memref.load %16[%25] : memref<?xi32>
        scf.yield %26 : i32
      } else {
        %16 = affine.load %8[0] : memref<1xi64>
        %17 = arith.shli %16, %c13_i64 : i64
        %18 = arith.xori %16, %17 : i64
        affine.store %18, %8[0] : memref<1xi64>
        %19 = arith.shrui %18, %c7_i64 : i64
        %20 = arith.xori %18, %19 : i64
        affine.store %20, %8[0] : memref<1xi64>
        %21 = arith.shli %20, %c17_i64 : i64
        %22 = arith.xori %20, %21 : i64
        affine.store %22, %8[0] : memref<1xi64>
        %23 = arith.trunci %22 : i64 to i32
        %24 = arith.ori %23, %c1_i32 : i32
        scf.yield %24 : i32
      }
      affine.store %15, %9[%arg0] : memref<?xi32>
    }
    return
  }
  func.func @kv_a(%arg0: i32) -> i64 attributes {llvm.linkage = #llvm.linkage<external>} {
    %c-1640531535_i32 = arith.constant -1640531535 : i32
    %c10_i32 = arith.constant 10 : i32
    %c0 = arith.constant 0 : index
    %c1 = arith.constant 1 : index
    %true = arith.constant true
    %c4194303_i32 = arith.constant 4194303 : i32
    %c32_i64 = arith.constant 32 : i64
    %c1_i32 = arith.constant 1 : i32
    %c0_i32 = arith.constant 0 : i32
    %c0_i64 = arith.constant 0 : i64
    %0 = memref.get_global @probes : memref<1xmemref<?xi32>>
    %1 = memref.get_global @taos : memref<1xmemref<?x2xi32>>
    %2 = affine.load %0[0] : memref<1xmemref<?xi32>>
    %3:2 = affine.for %arg1 = 0 to 2097152 iter_args(%arg2 = %c0_i64, %arg3 = %arg0) -> (i64, i32) {
      %7 = affine.load %2[%arg1] : memref<?xi32>
      %8 = arith.muli %7, %c-1640531535_i32 : i32
      %9 = arith.shrui %8, %c10_i32 : i32
      %10:3 = scf.while (%arg4 = %9, %arg5 = %arg2, %arg6 = %arg3, %arg7 = %true) : (i32, i64, i32, i1) -> (i64, i32, i32) {
        scf.condition(%arg7) %arg5, %arg6, %arg4 : i64, i32, i32
      } do {
      ^bb0(%arg4: i64, %arg5: i32, %arg6: i32):
        %11 = affine.load %1[0] : memref<1xmemref<?x2xi32>>
        %12 = arith.index_cast %arg6 : i32 to index
        %13 = memref.load %11[%12, %c0] : memref<?x2xi32>
        %14 = arith.cmpi eq, %13, %7 : i32
        %15 = arith.cmpi ne, %13, %7 : i32
        %16:2 = scf.if %14 -> (i64, i32) {
          %20 = memref.load %11[%12, %c1] : memref<?x2xi32>
          %21 = arith.extui %20 : i32 to i64
          %22 = arith.addi %arg4, %21 : i64
          %23 = arith.addi %arg5, %c1_i32 : i32
          scf.yield %22, %23 : i64, i32
        } else {
          scf.yield %arg4, %arg5 : i64, i32
        }
        %17 = arith.cmpi ne, %13, %c0_i32 : i32
        %18 = arith.andi %15, %17 : i1
        %19 = scf.if %18 -> (i32) {
          %20 = arith.addi %arg6, %c1_i32 : i32
          %21 = arith.andi %20, %c4194303_i32 : i32
          scf.yield %21 : i32
        } else {
          scf.yield %arg6 : i32
        }
        scf.yield %19, %16#0, %16#1, %18 : i32, i64, i32, i1
      }
      affine.yield %10#0, %10#1 : i64, i32
    }
    %4 = arith.extui %3#1 : i32 to i64
    %5 = arith.shli %4, %c32_i64 : i64
    %6 = arith.xori %3#0, %5 : i64
    return %6 : i64
  }
  func.func @kv_b(%arg0: i32) -> i64 attributes {llvm.linkage = #llvm.linkage<external>} {
    %c-1640531535_i32 = arith.constant -1640531535 : i32
    %c10_i32 = arith.constant 10 : i32
    %true = arith.constant true
    %c4194303_i32 = arith.constant 4194303 : i32
    %c32_i64 = arith.constant 32 : i64
    %c1_i32 = arith.constant 1 : i32
    %c0_i32 = arith.constant 0 : i32
    %c0_i64 = arith.constant 0 : i64
    %0 = memref.get_global @probes : memref<1xmemref<?xi32>>
    %1 = memref.get_global @skey : memref<1xmemref<?xi32>>
    %2 = memref.get_global @sval : memref<1xmemref<?xi32>>
    %3 = affine.load %0[0] : memref<1xmemref<?xi32>>
    %4:2 = affine.for %arg1 = 0 to 2097152 iter_args(%arg2 = %c0_i64, %arg3 = %arg0) -> (i64, i32) {
      %8 = affine.load %3[%arg1] : memref<?xi32>
      %9 = arith.muli %8, %c-1640531535_i32 : i32
      %10 = arith.shrui %9, %c10_i32 : i32
      %11:3 = scf.while (%arg4 = %10, %arg5 = %arg2, %arg6 = %arg3, %arg7 = %true) : (i32, i64, i32, i1) -> (i64, i32, i32) {
        scf.condition(%arg7) %arg5, %arg6, %arg4 : i64, i32, i32
      } do {
      ^bb0(%arg4: i64, %arg5: i32, %arg6: i32):
        %12 = affine.load %1[0] : memref<1xmemref<?xi32>>
        %13 = arith.index_cast %arg6 : i32 to index
        %14 = memref.load %12[%13] : memref<?xi32>
        %15 = arith.cmpi eq, %14, %8 : i32
        %16 = arith.cmpi ne, %14, %8 : i32
        %17:2 = scf.if %15 -> (i64, i32) {
          %21 = affine.load %2[0] : memref<1xmemref<?xi32>>
          %22 = memref.load %21[%13] : memref<?xi32>
          %23 = arith.extui %22 : i32 to i64
          %24 = arith.addi %arg4, %23 : i64
          %25 = arith.addi %arg5, %c1_i32 : i32
          scf.yield %24, %25 : i64, i32
        } else {
          scf.yield %arg4, %arg5 : i64, i32
        }
        %18 = arith.cmpi ne, %14, %c0_i32 : i32
        %19 = arith.andi %16, %18 : i1
        %20 = scf.if %19 -> (i32) {
          %21 = arith.addi %arg6, %c1_i32 : i32
          %22 = arith.andi %21, %c4194303_i32 : i32
          scf.yield %22 : i32
        } else {
          scf.yield %arg6 : i32
        }
        scf.yield %20, %17#0, %17#1, %19 : i32, i64, i32, i1
      }
      affine.yield %11#0, %11#1 : i64, i32
    }
    %5 = arith.extui %4#1 : i32 to i64
    %6 = arith.shli %5, %c32_i64 : i64
    %7 = arith.xori %4#0, %6 : i64
    return %7 : i64
  }
  func.func @kv_a2(%arg0: i32) -> i64 attributes {llvm.linkage = #llvm.linkage<external>} {
    %c-1640531535_i32 = arith.constant -1640531535 : i32
    %c10_i32 = arith.constant 10 : i32
    %c-4_i32 = arith.constant -4 : i32
    %true = arith.constant true
    %c4194303_i32 = arith.constant 4194303 : i32
    %c32_i64 = arith.constant 32 : i64
    %c1_i32 = arith.constant 1 : i32
    %c0_i32 = arith.constant 0 : i32
    %c0_i64 = arith.constant 0 : i64
    %c1 = arith.constant 1 : index
    %c0 = arith.constant 0 : index
    %alloca = memref.alloca() : memref<4xi32>
    %0 = memref.get_global @probes : memref<1xmemref<?xi32>>
    %1 = memref.get_global @taos : memref<1xmemref<?x2xi32>>
    %2 = llvm.mlir.undef : i64
    %3 = llvm.mlir.undef : i32
    %4:2 = affine.for %arg1 = 4 to 2097153 step 4 iter_args(%arg2 = %c0_i64, %arg3 = %arg0) -> (i64, i32) {
      %8 = arith.index_cast %arg1 : index to i32
      %9 = arith.addi %8, %c-4_i32 : i32
      %10 = affine.load %0[0] : memref<1xmemref<?xi32>>
      affine.for %arg4 = 0 to 4 {
        %13 = affine.load %10[%arg4 + %arg1 - 4] : memref<?xi32>
        %14 = arith.muli %13, %c-1640531535_i32 : i32
        %15 = arith.shrui %14, %c10_i32 : i32
        affine.store %15, %alloca[%arg4] : memref<4xi32>
      }
      %11 = affine.load %0[0] : memref<1xmemref<?xi32>>
      %12:10 = affine.for %arg4 = 0 to 4 iter_args(%arg5 = %c0_i32, %arg6 = %arg2, %arg7 = %arg3, %arg8 = %arg2, %arg9 = %2, %arg10 = %arg3, %arg11 = %3, %arg12 = %c0_i32, %arg13 = %arg2, %arg14 = %arg3) -> (i32, i64, i32, i64, i64, i32, i32, i32, i64, i32) {
        %13 = arith.addi %9, %arg5 : i32
        %14 = arith.index_cast %13 : i32 to index
        %15 = memref.load %11[%14] : memref<?xi32>
        %16 = arith.index_cast %arg5 : i32 to index
        %17 = memref.load %alloca[%16] : memref<4xi32>
        %18:3 = scf.while (%arg15 = %17, %arg16 = %arg6, %arg17 = %arg7, %arg18 = %true) : (i32, i64, i32, i1) -> (i64, i32, i32) {
          scf.condition(%arg18) %arg16, %arg17, %arg15 : i64, i32, i32
        } do {
        ^bb0(%arg15: i64, %arg16: i32, %arg17: i32):
          %20 = affine.load %1[0] : memref<1xmemref<?x2xi32>>
          %21 = arith.index_cast %arg17 : i32 to index
          %22 = memref.load %20[%21, %c0] : memref<?x2xi32>
          %23 = arith.cmpi eq, %22, %15 : i32
          %24 = arith.cmpi ne, %22, %15 : i32
          %25:2 = scf.if %23 -> (i64, i32) {
            %29 = memref.load %20[%21, %c1] : memref<?x2xi32>
            %30 = arith.extui %29 : i32 to i64
            %31 = arith.addi %arg15, %30 : i64
            %32 = arith.addi %arg16, %c1_i32 : i32
            scf.yield %31, %32 : i64, i32
          } else {
            scf.yield %arg15, %arg16 : i64, i32
          }
          %26 = arith.cmpi ne, %22, %c0_i32 : i32
          %27 = arith.andi %24, %26 : i1
          %28 = scf.if %27 -> (i32) {
            %29 = arith.addi %arg17, %c1_i32 : i32
            %30 = arith.andi %29, %c4194303_i32 : i32
            scf.yield %30 : i32
          } else {
            scf.yield %arg17 : i32
          }
          scf.yield %28, %25#0, %25#1, %27 : i32, i64, i32, i1
        }
        %19 = arith.addi %arg5, %c1_i32 : i32
        affine.yield %19, %18#0, %18#1, %18#0, %2, %18#1, %3, %19, %18#0, %18#1 : i32, i64, i32, i64, i64, i32, i32, i32, i64, i32
      }
      affine.yield %12#3, %12#5 : i64, i32
    }
    %5 = arith.extui %4#1 : i32 to i64
    %6 = arith.shli %5, %c32_i64 : i64
    %7 = arith.xori %4#0, %6 : i64
    return %7 : i64
  }
  func.func @kv_resolve_soa(%arg0: i32, %arg1: i32, %arg2: memref<?xi32>) -> i32 attributes {llvm.linkage = #llvm.linkage<external>} {
    %true = arith.constant true
    %c4194303_i32 = arith.constant 4194303 : i32
    %c1_i32 = arith.constant 1 : i32
    %c0_i32 = arith.constant 0 : i32
    %0 = llvm.mlir.undef : i32
    %1 = memref.get_global @skey : memref<1xmemref<?xi32>>
    %2:3 = scf.while (%arg3 = %c0_i32, %arg4 = %arg1, %arg5 = %0, %arg6 = %true) : (i32, i32, i32, i1) -> (i32, i32, i32) {
      scf.condition(%arg6) %arg5, %arg3, %arg4 : i32, i32, i32
    } do {
    ^bb0(%arg3: i32, %arg4: i32, %arg5: i32):
      %3 = affine.load %1[0] : memref<1xmemref<?xi32>>
      %4 = arith.index_cast %arg5 : i32 to index
      %5 = memref.load %3[%4] : memref<?xi32>
      %6 = arith.cmpi eq, %5, %arg0 : i32
      %7 = arith.cmpi ne, %5, %arg0 : i32
      %8:2 = scf.if %6 -> (i32, i32) {
        %15 = memref.get_global @sval : memref<1xmemref<?xi32>>
        %16 = affine.load %15[0] : memref<1xmemref<?xi32>>
        %17 = memref.load %16[%4] : memref<?xi32>
        %18 = arith.addi %arg4, %17 : i32
        %19 = affine.load %arg2[0] : memref<?xi32>
        %20 = arith.addi %19, %c1_i32 : i32
        affine.store %20, %arg2[0] : memref<?xi32>
        scf.yield %18, %18 : i32, i32
      } else {
        scf.yield %arg4, %arg3 : i32, i32
      }
      %9 = arith.cmpi eq, %5, %c0_i32 : i32
      %10 = arith.select %9, %8#0, %8#1 : i32
      %11 = arith.cmpi ne, %5, %c0_i32 : i32
      %12 = arith.andi %7, %11 : i1
      %13 = arith.select %7, %10, %8#1 : i32
      %14 = scf.if %12 -> (i32) {
        %15 = arith.addi %arg5, %c1_i32 : i32
        %16 = arith.andi %15, %c4194303_i32 : i32
        scf.yield %16 : i32
      } else {
        scf.yield %arg5 : i32
      }
      scf.yield %8#0, %14, %13, %12 : i32, i32, i32, i1
    }
    return %2#0 : i32
  }
  func.func @kv_c(%arg0: i32) -> i64 attributes {llvm.linkage = #llvm.linkage<external>} {
    %true = arith.constant true
    %c0_i32 = arith.constant 0 : i32
    %c1_i32 = arith.constant 1 : i32
    %c4194303_i32 = arith.constant 4194303 : i32
    %c-1640531535_i32 = arith.constant -1640531535 : i32
    %c10_i32 = arith.constant 10 : i32
    %c32_i64 = arith.constant 32 : i64
    %c0_i64 = arith.constant 0 : i64
    %alloca = memref.alloca() : memref<i32>
    affine.store %arg0, %alloca[] : memref<i32>
    %0 = memref.get_global @probes : memref<1xmemref<?xi32>>
    %1 = llvm.mlir.undef : i32
    %2 = memref.get_global @skey : memref<1xmemref<?xi32>>
    %3 = affine.load %0[0] : memref<1xmemref<?xi32>>
    %4 = memref.get_global @sval : memref<1xmemref<?xi32>>
    %5 = affine.for %arg1 = 0 to 2097152 iter_args(%arg2 = %c0_i64) -> (i64) {
      %10 = affine.load %3[%arg1] : memref<?xi32>
      %11 = arith.muli %10, %c-1640531535_i32 : i32
      %12 = arith.shrui %11, %c10_i32 : i32
      %13:3 = scf.while (%arg3 = %c0_i32, %arg4 = %12, %arg5 = %1, %arg6 = %true) : (i32, i32, i32, i1) -> (i32, i32, i32) {
        scf.condition(%arg6) %arg5, %arg3, %arg4 : i32, i32, i32
      } do {
      ^bb0(%arg3: i32, %arg4: i32, %arg5: i32):
        %16 = affine.load %2[0] : memref<1xmemref<?xi32>>
        %17 = arith.index_cast %arg5 : i32 to index
        %18 = memref.load %16[%17] : memref<?xi32>
        %19 = arith.cmpi eq, %18, %10 : i32
        %20 = arith.cmpi ne, %18, %10 : i32
        %21:2 = scf.if %19 -> (i32, i32) {
          %28 = affine.load %4[0] : memref<1xmemref<?xi32>>
          %29 = memref.load %28[%17] : memref<?xi32>
          %30 = arith.addi %arg4, %29 : i32
          %31 = affine.load %alloca[] : memref<i32>
          %32 = arith.addi %31, %c1_i32 : i32
          affine.store %32, %alloca[] : memref<i32>
          scf.yield %30, %30 : i32, i32
        } else {
          scf.yield %arg4, %arg3 : i32, i32
        }
        %22 = arith.cmpi eq, %18, %c0_i32 : i32
        %23 = arith.select %22, %21#0, %21#1 : i32
        %24 = arith.cmpi ne, %18, %c0_i32 : i32
        %25 = arith.andi %20, %24 : i1
        %26 = arith.select %20, %23, %21#1 : i32
        %27 = scf.if %25 -> (i32) {
          %28 = arith.addi %arg5, %c1_i32 : i32
          %29 = arith.andi %28, %c4194303_i32 : i32
          scf.yield %29 : i32
        } else {
          scf.yield %arg5 : i32
        }
        scf.yield %21#0, %27, %26, %25 : i32, i32, i32, i1
      }
      %14 = arith.extui %13#0 : i32 to i64
      %15 = arith.addi %arg2, %14 : i64
      affine.yield %15 : i64
    }
    %6 = affine.load %alloca[] : memref<i32>
    %7 = arith.extui %6 : i32 to i64
    %8 = arith.shli %7, %c32_i64 : i64
    %9 = arith.xori %5, %8 : i64
    return %9 : i64
  }
  func.func @kv_d(%arg0: i32) -> i64 attributes {llvm.linkage = #llvm.linkage<external>} {
    %true = arith.constant true
    %c4194303_i32 = arith.constant 4194303 : i32
    %c-1640531535_i32 = arith.constant -1640531535 : i32
    %c10_i32 = arith.constant 10 : i32
    %c4 = arith.constant 4 : index
    %c32_i64 = arith.constant 32 : i64
    %c1_i32 = arith.constant 1 : i32
    %c2097152_i32 = arith.constant 2097152 : i32
    %c0_i32 = arith.constant 0 : i32
    %c32_i32 = arith.constant 32 : i32
    %c0_i64 = arith.constant 0 : i64
    %0 = llvm.mlir.undef : i32
    %alloca = memref.alloca() : memref<32xi32>
    %alloca_0 = memref.alloca() : memref<i32>
    affine.store %arg0, %alloca_0[] : memref<i32>
    %1 = memref.get_global @probes : memref<1xmemref<?xi32>>
    %2 = memref.get_global @skey : memref<1xmemref<?xi32>>
    %3 = memref.get_global @sval : memref<1xmemref<?xi32>>
    %4:3 = affine.for %arg1 = 0 to 2097152 step 32 iter_args(%arg2 = %0, %arg3 = %0, %arg4 = %c0_i64) -> (i32, i32, i64) {
      %9 = arith.index_cast %arg1 : index to i32
      %10 = affine.for %arg5 = 0 to 32 iter_args(%arg6 = %true) -> (i1) {
        %12 = arith.index_cast %arg5 : index to i32
        %13 = arith.addi %9, %12 : i32
        %14 = arith.cmpi ult, %13, %c2097152_i32 : i32
        %15 = arith.andi %arg6, %14 : i1
        scf.if %15 {
          %16 = affine.load %1[0] : memref<1xmemref<?xi32>>
          %17 = affine.load %16[%arg1 + %arg5] : memref<?xi32>
          %18 = arith.muli %17, %c-1640531535_i32 : i32
          %19 = arith.shrui %18, %c10_i32 : i32
          affine.store %19, %alloca[%arg5] : memref<32xi32>
          %20 = affine.load %2[0] : memref<1xmemref<?xi32>>
          %21 = arith.index_cast %19 : i32 to index
          %22 = arith.muli %21, %c4 : index
          %23 = arith.index_cast %22 : index to i64
          %24 = "polygeist.memref2pointer"(%20) : (memref<?xi32>) -> !llvm.ptr
          %25 = llvm.getelementptr %24[%23] : (!llvm.ptr, i64) -> !llvm.ptr, i8
          llvm.call @__builtin_prefetch(%25, %c0_i32, %c1_i32) vararg(!llvm.func<void (ptr, ...)>) : (!llvm.ptr, i32, i32) -> ()
        }
        affine.yield %15 : i1
      }
      %11:5 = scf.while (%arg5 = %arg2, %arg6 = %arg3, %arg7 = %c0_i32, %arg8 = %arg4, %arg9 = %true) : (i32, i32, i32, i64, i1) -> (i32, i32, i32, i64, i32) {
        %12 = arith.cmpi ult, %arg7, %c32_i32 : i32
        %13 = arith.andi %12, %arg9 : i1
        %14 = arith.addi %9, %arg7 : i32
        %15 = arith.cmpi ult, %14, %c2097152_i32 : i32
        %16 = arith.andi %arg9, %15 : i1
        %17 = arith.andi %13, %16 : i1
        %18:4 = scf.if %17 -> (i32, i32, i32, i64) {
          %19 = affine.load %1[0] : memref<1xmemref<?xi32>>
          %20 = arith.index_cast %14 : i32 to index
          %21 = memref.load %19[%20] : memref<?xi32>
          %22 = arith.index_cast %arg7 : i32 to index
          %23 = memref.load %alloca[%22] : memref<32xi32>
          %24:3 = scf.while (%arg10 = %c0_i32, %arg11 = %23, %arg12 = %0, %arg13 = %true) : (i32, i32, i32, i1) -> (i32, i32, i32) {
            scf.condition(%arg13) %arg12, %arg10, %arg11 : i32, i32, i32
          } do {
          ^bb0(%arg10: i32, %arg11: i32, %arg12: i32):
            %28 = affine.load %2[0] : memref<1xmemref<?xi32>>
            %29 = arith.index_cast %arg12 : i32 to index
            %30 = memref.load %28[%29] : memref<?xi32>
            %31 = arith.cmpi eq, %30, %21 : i32
            %32 = arith.cmpi ne, %30, %21 : i32
            %33:2 = scf.if %31 -> (i32, i32) {
              %40 = affine.load %3[0] : memref<1xmemref<?xi32>>
              %41 = memref.load %40[%29] : memref<?xi32>
              %42 = arith.addi %arg11, %41 : i32
              %43 = affine.load %alloca_0[] : memref<i32>
              %44 = arith.addi %43, %c1_i32 : i32
              affine.store %44, %alloca_0[] : memref<i32>
              scf.yield %42, %42 : i32, i32
            } else {
              scf.yield %arg11, %arg10 : i32, i32
            }
            %34 = arith.cmpi eq, %30, %c0_i32 : i32
            %35 = arith.select %34, %33#0, %33#1 : i32
            %36 = arith.cmpi ne, %30, %c0_i32 : i32
            %37 = arith.andi %32, %36 : i1
            %38 = arith.select %32, %35, %33#1 : i32
            %39 = scf.if %37 -> (i32) {
              %40 = arith.addi %arg12, %c1_i32 : i32
              %41 = arith.andi %40, %c4194303_i32 : i32
              scf.yield %41 : i32
            } else {
              scf.yield %arg12 : i32
            }
            scf.yield %33#0, %39, %38, %37 : i32, i32, i32, i1
          }
          %25 = arith.extui %24#0 : i32 to i64
          %26 = arith.addi %arg8, %25 : i64
          %27 = arith.addi %arg7, %c1_i32 : i32
          scf.yield %23, %21, %27, %26 : i32, i32, i32, i64
        } else {
          scf.yield %arg5, %arg6, %arg7, %arg8 : i32, i32, i32, i64
        }
        scf.condition(%13) %18#0, %18#1, %18#2, %18#3, %arg7 : i32, i32, i32, i64, i32
      } do {
      ^bb0(%arg5: i32, %arg6: i32, %arg7: i32, %arg8: i64, %arg9: i32):
        %12 = arith.addi %9, %arg9 : i32
        %13 = arith.cmpi ult, %12, %c2097152_i32 : i32
        %14 = arith.cmpi ult, %arg9, %c32_i32 : i32
        %15 = arith.cmpi uge, %arg9, %c32_i32 : i32
        %16 = arith.andi %14, %13 : i1
        %17 = arith.ori %16, %15 : i1
        scf.yield %arg5, %arg6, %arg7, %arg8, %17 : i32, i32, i32, i64, i1
      }
      affine.yield %11#0, %11#1, %11#3 : i32, i32, i64
    }
    %5 = affine.load %alloca_0[] : memref<i32>
    %6 = arith.extui %5 : i32 to i64
    %7 = arith.shli %6, %c32_i64 : i64
    %8 = arith.xori %4#2, %7 : i64
    return %8 : i64
  }
}
