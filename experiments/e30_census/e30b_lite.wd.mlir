#map = affine_map<()[s0] -> (s0 + 1)>
module attributes {dlti.dl_spec = #dlti.dl_spec<#dlti.dl_entry<!llvm.ptr, dense<64> : vector<4xi32>>, #dlti.dl_entry<i64, dense<64> : vector<2xi32>>, #dlti.dl_entry<i128, dense<128> : vector<2xi32>>, #dlti.dl_entry<f16, dense<16> : vector<2xi32>>, #dlti.dl_entry<f64, dense<64> : vector<2xi32>>, #dlti.dl_entry<f128, dense<128> : vector<2xi32>>, #dlti.dl_entry<i8, dense<8> : vector<2xi32>>, #dlti.dl_entry<i1, dense<8> : vector<2xi32>>, #dlti.dl_entry<i32, dense<32> : vector<2xi32>>, #dlti.dl_entry<i16, dense<16> : vector<2xi32>>, #dlti.dl_entry<"dlti.stack_alignment", 128 : i32>, #dlti.dl_entry<"dlti.endianness", "little">>, llvm.data_layout = "e-m:o-i64:64-i128:128-n32:64-S128", llvm.target_triple = "arm64-apple-macosx18.0.0", "polygeist.target-cpu" = "apple-m1", "polygeist.target-features" = "+aes,+crc,+dotprod,+fp-armv8,+fp16fml,+fullfp16,+lse,+neon,+ras,+rcpc,+rdm,+sha2,+sha3,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a,+zcm,+zcz"} {
  memref.global "private" @rs : memref<1xi64> = dense<88172645463325252>
  llvm.mlir.global internal constant @str6("sink=%u\0A\00") {addr_space = 0 : i32}
  llvm.func @printf(!llvm.ptr, ...) -> i32
  llvm.mlir.global internal constant @str5("unknown kernel\0A\00") {addr_space = 0 : i32}
  llvm.mlir.global internal constant @str4("k4\00") {addr_space = 0 : i32}
  llvm.mlir.global internal constant @str3("k3\00") {addr_space = 0 : i32}
  llvm.mlir.global internal constant @str2("k2\00") {addr_space = 0 : i32}
  llvm.mlir.global internal constant @str1("k1\00") {addr_space = 0 : i32}
  llvm.mlir.global internal constant @str0("usage: %s k1|k2|k3|k4 [reps]\0A\00") {addr_space = 0 : i32}
  llvm.mlir.global external @stderr() {addr_space = 0 : i32} : memref<?x!llvm.struct<()>>
  llvm.func @fprintf(!llvm.ptr, !llvm.ptr, ...) -> i32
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
  func.func @main(%arg0: i32, %arg1: memref<?xmemref<?xi8>>) -> i32 attributes {llvm.linkage = #llvm.linkage<external>} {
    %c-1640531535_i32 = arith.constant -1640531535 : i32
    %c255_i32 = arith.constant 255 : i32
    %c13_i64 = arith.constant 13 : i64
    %c7_i64 = arith.constant 7 : i64
    %c17_i64 = arith.constant 17 : i64
    %c1048576 = arith.constant 1048576 : index
    %c0 = arith.constant 0 : index
    %c1 = arith.constant 1 : index
    %c1048575_i64 = arith.constant 1048575 : i64
    %false = arith.constant false
    %true = arith.constant true
    %c32_i64 = arith.constant 32 : i64
    %c0_i32 = arith.constant 0 : i32
    %c1_i64 = arith.constant 1 : i64
    %c300_i32 = arith.constant 300 : i32
    %c1_i32 = arith.constant 1 : i32
    %c2_i32 = arith.constant 2 : i32
    %0 = llvm.mlir.undef : i32
    %1 = arith.cmpi slt, %arg0, %c2_i32 : i32
    %2 = arith.cmpi sge, %arg0, %c2_i32 : i32
    %3 = arith.select %1, %c1_i32, %0 : i32
    scf.if %1 {
      %6 = llvm.mlir.addressof @stderr : !llvm.ptr
      %7 = llvm.load %6 : !llvm.ptr -> memref<?x!llvm.struct<()>>
      %8 = "polygeist.memref2pointer"(%7) : (memref<?x!llvm.struct<()>>) -> !llvm.ptr
      %9 = llvm.mlir.addressof @str0 : !llvm.ptr
      %10 = llvm.getelementptr %9[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.array<30 x i8>
      %11 = affine.load %arg1[0] : memref<?xmemref<?xi8>>
      %12 = "polygeist.memref2pointer"(%11) : (memref<?xi8>) -> !llvm.ptr
      %13 = llvm.call @fprintf(%8, %10, %12) vararg(!llvm.func<i32 (ptr, ptr, ...)>) : (!llvm.ptr, !llvm.ptr, !llvm.ptr) -> i32
    }
    %4:3 = scf.if %2 -> (i32, i1, i32) {
      %6 = arith.cmpi sgt, %arg0, %c2_i32 : i32
      %7 = scf.if %6 -> (i32) {
        %17 = affine.load %arg1[2] : memref<?xmemref<?xi8>>
        %18 = func.call @atoi(%17) : (memref<?xi8>) -> i32
        scf.yield %18 : i32
      } else {
        scf.yield %c300_i32 : i32
      }
      %alloc = memref.alloc() : memref<1048576xi32>
      affine.for %arg2 = 0 to 1048576 {
        %17 = arith.index_cast %arg2 : index to i64
        %18 = arith.trunci %17 : i64 to i32
        affine.store %18, %alloc[%arg2] : memref<1048576xi32>
      }
      %8 = memref.get_global @rs : memref<1xi64>
      affine.for %arg2 = 1 to 1048576 {
        %17 = arith.subi %c1048576, %arg2 : index
        %18 = arith.index_cast %17 : index to i64
        %19 = affine.load %8[0] : memref<1xi64>
        %20 = arith.shli %19, %c13_i64 : i64
        %21 = arith.xori %19, %20 : i64
        affine.store %21, %8[0] : memref<1xi64>
        %22 = arith.shrui %21, %c7_i64 : i64
        %23 = arith.xori %21, %22 : i64
        affine.store %23, %8[0] : memref<1xi64>
        %24 = arith.shli %23, %c17_i64 : i64
        %25 = arith.xori %23, %24 : i64
        affine.store %25, %8[0] : memref<1xi64>
        %26 = arith.shrui %25, %c32_i64 : i64
        %27 = arith.trunci %26 : i64 to i32
        %28 = arith.extui %27 : i32 to i64
        %29 = arith.addi %18, %c1_i64 : i64
        %30 = arith.remsi %28, %29 : i64
        %31 = affine.load %alloc[-%arg2 + 1048576] : memref<1048576xi32>
        %32 = arith.index_cast %30 : i64 to index
        %33 = memref.load %alloc[%32] : memref<1048576xi32>
        affine.store %33, %alloc[-%arg2 + 1048576] : memref<1048576xi32>
        memref.store %31, %alloc[%32] : memref<1048576xi32>
      }
      %alloc_0 = memref.alloc() : memref<4194304xi32>
      %9 = memref.get_global @rs : memref<1xi64>
      affine.for %arg2 = 0 to 4194304 {
        %17 = affine.load %9[0] : memref<1xi64>
        %18 = arith.shli %17, %c13_i64 : i64
        %19 = arith.xori %17, %18 : i64
        affine.store %19, %9[0] : memref<1xi64>
        %20 = arith.shrui %19, %c7_i64 : i64
        %21 = arith.xori %19, %20 : i64
        affine.store %21, %9[0] : memref<1xi64>
        %22 = arith.shli %21, %c17_i64 : i64
        %23 = arith.xori %21, %22 : i64
        affine.store %23, %9[0] : memref<1xi64>
        %24 = arith.shrui %23, %c32_i64 : i64
        %25 = arith.trunci %24 : i64 to i32
        affine.store %25, %alloc_0[%arg2] : memref<4194304xi32>
      }
      %alloc_1 = memref.alloc() : memref<64xi32>
      %10 = memref.get_global @rs : memref<1xi64>
      affine.for %arg2 = 0 to 64 {
        %17 = affine.load %10[0] : memref<1xi64>
        %18 = arith.shli %17, %c13_i64 : i64
        %19 = arith.xori %17, %18 : i64
        affine.store %19, %10[0] : memref<1xi64>
        %20 = arith.shrui %19, %c7_i64 : i64
        %21 = arith.xori %19, %20 : i64
        affine.store %21, %10[0] : memref<1xi64>
        %22 = arith.shli %21, %c17_i64 : i64
        %23 = arith.xori %21, %22 : i64
        affine.store %23, %10[0] : memref<1xi64>
        %24 = arith.shrui %23, %c32_i64 : i64
        %25 = arith.trunci %24 : i64 to i32
        %26 = arith.extui %25 : i32 to i64
        %27 = arith.andi %26, %c1048575_i64 : i64
        %28 = arith.index_cast %27 : i64 to index
        %29 = memref.load %alloc[%28] : memref<1048576xi32>
        affine.store %29, %alloc_1[%arg2] : memref<64xi32>
      }
      %11 = affine.load %arg1[1] : memref<?xmemref<?xi8>>
      %12 = llvm.mlir.addressof @str1 : !llvm.ptr
      %13 = "polygeist.pointer2memref"(%12) : (!llvm.ptr) -> memref<?xi8>
      %14 = func.call @strcmp(%11, %13) : (memref<?xi8>, memref<?xi8>) -> i32
      %15 = arith.cmpi eq, %14, %c0_i32 : i32
      %16:3 = scf.if %15 -> (i32, i1, i32) {
        %17 = arith.index_cast %7 : i32 to index
        %18 = memref.get_global @rs : memref<1xi64>
        %19 = scf.for %arg2 = %c0 to %17 step %c1 iter_args(%arg3 = %c0_i32) -> (i32) {
          %20 = affine.load %18[0] : memref<1xi64>
          %21 = arith.shli %20, %c13_i64 : i64
          %22 = arith.xori %20, %21 : i64
          affine.store %22, %18[0] : memref<1xi64>
          %23 = arith.shrui %22, %c7_i64 : i64
          %24 = arith.xori %22, %23 : i64
          affine.store %24, %18[0] : memref<1xi64>
          %25 = arith.shli %24, %c17_i64 : i64
          %26 = arith.xori %24, %25 : i64
          affine.store %26, %18[0] : memref<1xi64>
          %27 = arith.shrui %26, %c32_i64 : i64
          %28 = arith.trunci %27 : i64 to i32
          %29 = arith.extui %28 : i32 to i64
          %30 = arith.andi %29, %c1048575_i64 : i64
          %31 = arith.trunci %30 : i64 to i32
          %32 = affine.for %arg4 = 0 to 1048576 iter_args(%arg5 = %31) -> (i32) {
            %34 = arith.index_cast %arg5 : i32 to index
            %35 = memref.load %alloc[%34] : memref<1048576xi32>
            affine.yield %35 : i32
          }
          %33 = arith.addi %arg3, %32 : i32
          scf.yield %33 : i32
        }
        scf.yield %19, %true, %3 : i32, i1, i32
      } else {
        %17 = affine.load %arg1[1] : memref<?xmemref<?xi8>>
        %18 = llvm.mlir.addressof @str2 : !llvm.ptr
        %19 = "polygeist.pointer2memref"(%18) : (!llvm.ptr) -> memref<?xi8>
        %20 = func.call @strcmp(%17, %19) : (memref<?xi8>, memref<?xi8>) -> i32
        %21 = arith.cmpi eq, %20, %c0_i32 : i32
        %22:3 = scf.if %21 -> (i32, i1, i32) {
          %23 = arith.index_cast %7 : i32 to index
          scf.for %arg2 = %c0 to %23 step %c1 {
            affine.for %arg3 = 0 to 1048576 {
              affine.for %arg4 = 0 to 32 {
                %24 = affine.load %alloc_1[%arg4] : memref<64xi32>
                %25 = arith.index_cast %24 : i32 to index
                %26 = memref.load %alloc[%25] : memref<1048576xi32>
                affine.store %26, %alloc_1[%arg4] : memref<64xi32>
              }
            }
          }
          scf.yield %c0_i32, %true, %3 : i32, i1, i32
        } else {
          %23 = affine.load %arg1[1] : memref<?xmemref<?xi8>>
          %24 = llvm.mlir.addressof @str3 : !llvm.ptr
          %25 = "polygeist.pointer2memref"(%24) : (!llvm.ptr) -> memref<?xi8>
          %26 = func.call @strcmp(%23, %25) : (memref<?xi8>, memref<?xi8>) -> i32
          %27 = arith.cmpi eq, %26, %c0_i32 : i32
          %28:3 = scf.if %27 -> (i32, i1, i32) {
            %29 = arith.index_cast %7 : i32 to index
            %30 = affine.for %arg2 = 0 to 4194304 iter_args(%arg3 = %c0_i32) -> (i32) {
              %32 = affine.load %alloc_0[%arg2] : memref<4194304xi32>
              %33 = arith.andi %32, %c255_i32 : i32
              %34 = arith.addi %arg3, %33 : i32
              affine.yield %34 : i32
            }
            %31 = scf.for %arg2 = %c0 to %29 step %c1 iter_args(%arg3 = %c0_i32) -> (i32) {
              %32 = arith.addi %arg3, %30 : i32
              scf.yield %32 : i32
            }
            scf.yield %31, %true, %3 : i32, i1, i32
          } else {
            %29 = affine.load %arg1[1] : memref<?xmemref<?xi8>>
            %30 = llvm.mlir.addressof @str4 : !llvm.ptr
            %31 = "polygeist.pointer2memref"(%30) : (!llvm.ptr) -> memref<?xi8>
            %32 = func.call @strcmp(%29, %31) : (memref<?xi8>, memref<?xi8>) -> i32
            %33 = arith.cmpi eq, %32, %c0_i32 : i32
            %34 = arith.select %33, %3, %c1_i32 : i32
            %35 = scf.if %33 -> (i32) {
              %36 = arith.index_cast %7 : i32 to index
              %37 = memref.get_global @rs : memref<1xi64>
              %38 = scf.for %arg2 = %c0 to %36 step %c1 iter_args(%arg3 = %c0_i32) -> (i32) {
                %39 = affine.load %37[0] : memref<1xi64>
                %40 = arith.shli %39, %c13_i64 : i64
                %41 = arith.xori %39, %40 : i64
                affine.store %41, %37[0] : memref<1xi64>
                %42 = arith.shrui %41, %c7_i64 : i64
                %43 = arith.xori %41, %42 : i64
                affine.store %43, %37[0] : memref<1xi64>
                %44 = arith.shli %43, %c17_i64 : i64
                %45 = arith.xori %43, %44 : i64
                affine.store %45, %37[0] : memref<1xi64>
                %46 = arith.shrui %45, %c32_i64 : i64
                %47 = arith.trunci %46 : i64 to i32
                %48 = arith.extui %47 : i32 to i64
                %49 = arith.andi %48, %c1048575_i64 : i64
                %50 = arith.index_cast %49 : i64 to index
                %51 = memref.load %alloc[%50] : memref<1048576xi32>
                %52 = arith.muli %51, %c-1640531535_i32 : i32
                %53 = scf.while (%arg4 = %52) : (i32) -> i32 {
                  %58 = arith.extsi %arg4 : i32 to i64
                  %59 = arith.andi %58, %c1048575_i64 : i64
                  %60 = arith.index_cast %59 : i64 to index
                  %61 = memref.load %alloc[%60] : memref<1048576xi32>
                  %62 = arith.cmpi ne, %61, %51 : i32
                  scf.condition(%62) %arg4 : i32
                } do {
                ^bb0(%arg4: i32):
                  %58 = arith.addi %arg4, %c1_i32 : i32
                  scf.yield %58 : i32
                }
                %54 = arith.extsi %53 : i32 to i64
                %55 = arith.andi %54, %c1048575_i64 : i64
                %56 = arith.trunci %55 : i64 to i32
                %57 = arith.addi %arg3, %56 : i32
                scf.yield %57 : i32
              }
              scf.yield %38 : i32
            } else {
              %36 = llvm.mlir.addressof @stderr : !llvm.ptr
              %37 = llvm.load %36 : !llvm.ptr -> memref<?x!llvm.struct<()>>
              %38 = "polygeist.memref2pointer"(%37) : (memref<?x!llvm.struct<()>>) -> !llvm.ptr
              %39 = llvm.mlir.addressof @str5 : !llvm.ptr
              %40 = llvm.getelementptr %39[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.array<16 x i8>
              %41 = llvm.call @fprintf(%38, %40) vararg(!llvm.func<i32 (ptr, ptr, ...)>) : (!llvm.ptr, !llvm.ptr) -> i32
              scf.yield %c0_i32 : i32
            }
            scf.yield %35, %33, %34 : i32, i1, i32
          }
          scf.yield %28#0, %28#1, %28#2 : i32, i1, i32
        }
        scf.yield %22#0, %22#1, %22#2 : i32, i1, i32
      }
      scf.yield %16#0, %16#1, %16#2 : i32, i1, i32
    } else {
      scf.yield %0, %false, %3 : i32, i1, i32
    }
    %5 = arith.select %4#1, %c0_i32, %4#2 : i32
    scf.if %4#1 {
      %6 = llvm.mlir.addressof @str6 : !llvm.ptr
      %7 = llvm.getelementptr %6[0, 0] : (!llvm.ptr) -> !llvm.ptr, !llvm.array<9 x i8>
      %8 = llvm.call @printf(%7, %4#0) vararg(!llvm.func<i32 (ptr, ...)>) : (!llvm.ptr, i32) -> i32
    }
    return %5 : i32
  }
  func.func private @atoi(memref<?xi8>) -> i32 attributes {llvm.linkage = #llvm.linkage<external>}
  func.func private @strcmp(memref<?xi8>, memref<?xi8>) -> i32 attributes {llvm.linkage = #llvm.linkage<external>}
}
