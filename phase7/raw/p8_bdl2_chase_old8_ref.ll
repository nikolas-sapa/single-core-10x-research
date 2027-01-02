; ModuleID = '/tmp/p8/chase_in.ll'
source_filename = "/Users/nikolassapalidis/single-core-10x-research/phase7/raw/e_bdl_chase.c"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "arm64-apple-macosx27.0.0"

%struct.timespec = type { i64, i64 }

@__stderrp = external global ptr, align 8
@.str = private unnamed_addr constant [19 x i8] c"usage: %s arm rep\0A\00", align 1
@head = internal global [262144 x i32] zeroinitializer, align 4
@val0 = internal global [2097152 x i32] zeroinitializer, align 4
@nxt = internal global [2097152 x i32] zeroinitializer, align 4
@probes_arr = internal global [1048576 x i32] zeroinitializer, align 4
@out = internal global [1048576 x i32] zeroinitializer, align 4
@.str.1 = private unnamed_addr constant [6 x i8] c"naive\00", align 1
@.str.2 = private unnamed_addr constant [5 x i8] c"bdl8\00", align 1
@.str.3 = private unnamed_addr constant [8 x i8] c"manual8\00", align 1
@.str.4 = private unnamed_addr constant [9 x i8] c"manual16\00", align 1
@.str.5 = private unnamed_addr constant [12 x i8] c"bad arm %s\0A\00", align 1
@.str.6 = private unnamed_addr constant [11 x i8] c"sink=%llu\0A\00", align 1
@.str.7 = private unnamed_addr constant [12 x i8] c"%s,%d,%.3f\0A\00", align 1
@rs = internal global i64 88172645463325252, align 8

; Function Attrs: noinline nounwind ssp uwtable(sync)
define i32 @main(i32 noundef %0, ptr noundef %1) #0 {
  %3 = icmp slt i32 %0, 3
  br i1 %3, label %4, label %8

4:                                                ; preds = %2
  %5 = load ptr, ptr @__stderrp, align 8
  %6 = load ptr, ptr %1, align 8
  %7 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %5, ptr noundef nonnull @.str, ptr noundef %6) #5
  br label %69

8:                                                ; preds = %2
  %9 = getelementptr inbounds ptr, ptr %1, i64 1
  %10 = load ptr, ptr %9, align 8
  %11 = getelementptr inbounds ptr, ptr %1, i64 2
  %12 = load ptr, ptr %11, align 8
  %13 = call i32 @atoi(ptr nocapture noundef %12) #5
  %14 = call i32 @pthread_set_qos_class_self_np(i32 noundef 33, i32 noundef 0) #5
  br label %15

15:                                               ; preds = %17, %8
  %.03 = phi i32 [ 0, %8 ], [ %20, %17 ]
  %16 = icmp ult i32 %.03, 262144
  br i1 %16, label %17, label %.preheader7

.preheader7:                                      ; preds = %15
  br label %21

17:                                               ; preds = %15
  %18 = zext i32 %.03 to i64
  %19 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %18
  store i32 -1, ptr %19, align 4
  %20 = add nuw nsw i32 %.03, 1
  br label %15, !llvm.loop !6

21:                                               ; preds = %.preheader7, %23
  %.02 = phi i32 [ %37, %23 ], [ 0, %.preheader7 ]
  %22 = icmp ult i32 %.02, 2097152
  br i1 %22, label %23, label %.preheader

.preheader:                                       ; preds = %21
  br label %38

23:                                               ; preds = %21
  %24 = call i64 @xs()
  %25 = trunc i64 %24 to i32
  %26 = mul i32 %25, 227761
  %27 = and i32 %26, 262143
  %28 = zext i32 %.02 to i64
  %29 = getelementptr inbounds [2097152 x i32], ptr @val0, i64 0, i64 %28
  store i32 1, ptr %29, align 4
  %30 = zext i32 %27 to i64
  %31 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %30
  %32 = load i32, ptr %31, align 4
  %33 = zext i32 %.02 to i64
  %34 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %33
  store i32 %32, ptr %34, align 4
  %35 = zext i32 %27 to i64
  %36 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %35
  store i32 %.02, ptr %36, align 4
  %37 = add nuw nsw i32 %.02, 1
  br label %21, !llvm.loop !8

38:                                               ; preds = %.preheader, %40
  %.01 = phi i32 [ %45, %40 ], [ 0, %.preheader ]
  %39 = icmp ult i32 %.01, 1048576
  br i1 %39, label %40, label %46

40:                                               ; preds = %38
  %41 = call i64 @xs()
  %42 = trunc i64 %41 to i32
  %43 = zext i32 %.01 to i64
  %44 = getelementptr inbounds [1048576 x i32], ptr @probes_arr, i64 0, i64 %43
  store i32 %42, ptr %44, align 4
  %45 = add nuw nsw i32 %.01, 1
  br label %38, !llvm.loop !9

46:                                               ; preds = %38
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(4194304) @out, i8 0, i64 4194304, i1 false)
  %47 = call double @now()
  %48 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %10, ptr noundef nonnull dereferenceable(6) @.str.1) #5
  %.not = icmp eq i32 %48, 0
  br i1 %.not, label %51, label %49

49:                                               ; preds = %46
  %50 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %10, ptr noundef nonnull dereferenceable(5) @.str.2) #5
  %.not4 = icmp eq i32 %50, 0
  br i1 %.not4, label %51, label %52

51:                                               ; preds = %49, %46
  call void @chase_naive(ptr noundef nonnull @probes_arr)
  br label %61

52:                                               ; preds = %49
  %53 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %10, ptr noundef nonnull dereferenceable(8) @.str.3) #5
  %.not5 = icmp eq i32 %53, 0
  br i1 %.not5, label %54, label %55

54:                                               ; preds = %52
  call void @chase_manual(ptr noundef nonnull @probes_arr, i32 noundef 8)
  br label %61

55:                                               ; preds = %52
  %56 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %10, ptr noundef nonnull dereferenceable(9) @.str.4) #5
  %.not6 = icmp eq i32 %56, 0
  br i1 %.not6, label %57, label %58

57:                                               ; preds = %55
  call void @chase_manual(ptr noundef nonnull @probes_arr, i32 noundef 16)
  br label %61

58:                                               ; preds = %55
  %59 = load ptr, ptr @__stderrp, align 8
  %60 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %59, ptr noundef nonnull @.str.5, ptr noundef %10) #5
  br label %69

61:                                               ; preds = %54, %57, %51
  %62 = call double @now()
  %63 = call i64 @sink_of_out()
  %64 = load ptr, ptr @__stderrp, align 8
  %65 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %64, ptr noundef nonnull @.str.6, i64 noundef %63) #5
  %66 = fsub double %62, %47
  %67 = fdiv double %66, 1.000000e+06
  %68 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.7, ptr noundef %10, i32 noundef %13, double noundef %67) #5
  br label %69

69:                                               ; preds = %61, %58, %4
  %.0 = phi i32 [ 2, %4 ], [ 2, %58 ], [ 0, %61 ]
  ret i32 %.0
}

; Function Attrs: nounwind
declare i32 @fprintf(ptr noundef, ptr noundef, ...) #1

declare i32 @atoi(ptr noundef) #2

declare i32 @pthread_set_qos_class_self_np(i32 noundef, i32 noundef) #2

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal i64 @xs() #0 {
  %1 = load i64, ptr @rs, align 8
  %2 = shl i64 %1, 13
  %3 = xor i64 %1, %2
  %4 = lshr i64 %3, 7
  %5 = xor i64 %3, %4
  %6 = shl i64 %5, 17
  %7 = xor i64 %5, %6
  store i64 %7, ptr @rs, align 8
  ret i64 %7
}

; Function Attrs: nocallback nofree nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr nocapture writeonly, i8, i64, i1 immarg) #3

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal double @now() #0 {
  %1 = alloca %struct.timespec, align 8
  %2 = call i32 @clock_gettime(i32 noundef 6, ptr noundef nonnull %1) #5
  %3 = load i64, ptr %1, align 8
  %4 = sitofp i64 %3 to double
  %5 = getelementptr inbounds %struct.timespec, ptr %1, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = sitofp i64 %6 to double
  %8 = call double @llvm.fmuladd.f64(double %4, double 1.000000e+09, double %7)
  ret double %8
}

; Function Attrs: nounwind
declare i32 @strcmp(ptr noundef, ptr noundef) #1

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal void @chase_naive(ptr noundef %0) #0 {
  br label %bdl.o2header

bdl.o2header:                                     ; preds = %1, %bdl.exit
  %bdl.i2 = phi i32 [ 0, %1 ], [ %bdl.i2.next, %bdl.exit ]
  %bdl.iK = add i32 %bdl.i2, 8
  %bdl.canbatch = icmp ule i32 %bdl.iK, 1048576
  br i1 %bdl.canbatch, label %bdl.o2body, label %bdl.o2totail

bdl.o2totail:                                     ; preds = %bdl.o2header
  br label %138

bdl.o2body:                                       ; preds = %bdl.o2header
  %bdl.i0 = add i32 %bdl.i2, 0
  %bdl.i1 = add i32 %bdl.i2, 1
  %bdl.i23 = add i32 %bdl.i2, 2
  %bdl.i3 = add i32 %bdl.i2, 3
  %bdl.i4 = add i32 %bdl.i2, 4
  %bdl.i5 = add i32 %bdl.i2, 5
  %bdl.i6 = add i32 %bdl.i2, 6
  %bdl.i7 = add i32 %bdl.i2, 7
  %2 = zext i32 %bdl.i0 to i64
  %3 = getelementptr inbounds i32, ptr %0, i64 %2
  %4 = load i32, ptr %3, align 4
  %5 = mul i32 %4, 227761
  %6 = and i32 %5, 262143
  %7 = zext i32 %6 to i64
  %8 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %7
  %9 = zext i32 %bdl.i1 to i64
  %10 = getelementptr inbounds i32, ptr %0, i64 %9
  %11 = load i32, ptr %10, align 4
  %12 = mul i32 %11, 227761
  %13 = and i32 %12, 262143
  %14 = zext i32 %13 to i64
  %15 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %14
  %16 = zext i32 %bdl.i23 to i64
  %17 = getelementptr inbounds i32, ptr %0, i64 %16
  %18 = load i32, ptr %17, align 4
  %19 = mul i32 %18, 227761
  %20 = and i32 %19, 262143
  %21 = zext i32 %20 to i64
  %22 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %21
  %23 = zext i32 %bdl.i3 to i64
  %24 = getelementptr inbounds i32, ptr %0, i64 %23
  %25 = load i32, ptr %24, align 4
  %26 = mul i32 %25, 227761
  %27 = and i32 %26, 262143
  %28 = zext i32 %27 to i64
  %29 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %28
  %30 = zext i32 %bdl.i4 to i64
  %31 = getelementptr inbounds i32, ptr %0, i64 %30
  %32 = load i32, ptr %31, align 4
  %33 = mul i32 %32, 227761
  %34 = and i32 %33, 262143
  %35 = zext i32 %34 to i64
  %36 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %35
  %37 = zext i32 %bdl.i5 to i64
  %38 = getelementptr inbounds i32, ptr %0, i64 %37
  %39 = load i32, ptr %38, align 4
  %40 = mul i32 %39, 227761
  %41 = and i32 %40, 262143
  %42 = zext i32 %41 to i64
  %43 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %42
  %44 = zext i32 %bdl.i6 to i64
  %45 = getelementptr inbounds i32, ptr %0, i64 %44
  %46 = load i32, ptr %45, align 4
  %47 = mul i32 %46, 227761
  %48 = and i32 %47, 262143
  %49 = zext i32 %48 to i64
  %50 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %49
  %51 = zext i32 %bdl.i7 to i64
  %52 = getelementptr inbounds i32, ptr %0, i64 %51
  %53 = load i32, ptr %52, align 4
  %54 = mul i32 %53, 227761
  %55 = and i32 %54, 262143
  %56 = zext i32 %55 to i64
  %57 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %56
  br label %bdl.header

bdl.header:                                       ; preds = %bdl.lane7.merge, %bdl.o2body
  %.02.in.l0 = phi ptr [ %8, %bdl.o2body ], [ %.02.in.n0, %bdl.lane7.merge ]
  %.02.in.l1 = phi ptr [ %15, %bdl.o2body ], [ %.02.in.n1, %bdl.lane7.merge ]
  %.02.in.l2 = phi ptr [ %22, %bdl.o2body ], [ %.02.in.n2, %bdl.lane7.merge ]
  %.02.in.l3 = phi ptr [ %29, %bdl.o2body ], [ %.02.in.n3, %bdl.lane7.merge ]
  %.02.in.l4 = phi ptr [ %36, %bdl.o2body ], [ %.02.in.n4, %bdl.lane7.merge ]
  %.02.in.l5 = phi ptr [ %43, %bdl.o2body ], [ %.02.in.n5, %bdl.lane7.merge ]
  %.02.in.l6 = phi ptr [ %50, %bdl.o2body ], [ %.02.in.n6, %bdl.lane7.merge ]
  %.02.in.l7 = phi ptr [ %57, %bdl.o2body ], [ %.02.in.n7, %bdl.lane7.merge ]
  %.0.l0 = phi i32 [ 0, %bdl.o2body ], [ %.0.n0, %bdl.lane7.merge ]
  %.0.l1 = phi i32 [ 0, %bdl.o2body ], [ %.0.n1, %bdl.lane7.merge ]
  %.0.l2 = phi i32 [ 0, %bdl.o2body ], [ %.0.n2, %bdl.lane7.merge ]
  %.0.l3 = phi i32 [ 0, %bdl.o2body ], [ %.0.n3, %bdl.lane7.merge ]
  %.0.l4 = phi i32 [ 0, %bdl.o2body ], [ %.0.n4, %bdl.lane7.merge ]
  %.0.l5 = phi i32 [ 0, %bdl.o2body ], [ %.0.n5, %bdl.lane7.merge ]
  %.0.l6 = phi i32 [ 0, %bdl.o2body ], [ %.0.n6, %bdl.lane7.merge ]
  %.0.l7 = phi i32 [ 0, %bdl.o2body ], [ %.0.n7, %bdl.lane7.merge ]
  br label %bdl.lane0.check

bdl.lane0.check:                                  ; preds = %bdl.header
  %58 = load i32, ptr %.02.in.l0, align 4
  %59 = icmp eq i32 %58, -1
  br i1 %59, label %bdl.lane0.merge, label %bdl.lane0.body

bdl.lane0.body:                                   ; preds = %bdl.lane0.check
  %60 = sext i32 %58 to i64
  %61 = getelementptr inbounds [2097152 x i32], ptr @val0, i64 0, i64 %60
  %62 = load i32, ptr %61, align 4
  %63 = add i32 %.0.l0, %62
  %64 = sext i32 %58 to i64
  %65 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %64
  br label %bdl.lane0.merge

bdl.lane0.merge:                                  ; preds = %bdl.lane0.body, %bdl.lane0.check
  %.02.in.n0 = phi ptr [ %65, %bdl.lane0.body ], [ %.02.in.l0, %bdl.lane0.check ]
  %.0.n0 = phi i32 [ %63, %bdl.lane0.body ], [ %.0.l0, %bdl.lane0.check ]
  br label %bdl.lane1.check

bdl.lane1.check:                                  ; preds = %bdl.lane0.merge
  %66 = load i32, ptr %.02.in.l1, align 4
  %67 = icmp eq i32 %66, -1
  br i1 %67, label %bdl.lane1.merge, label %bdl.lane1.body

bdl.lane1.body:                                   ; preds = %bdl.lane1.check
  %68 = sext i32 %66 to i64
  %69 = getelementptr inbounds [2097152 x i32], ptr @val0, i64 0, i64 %68
  %70 = load i32, ptr %69, align 4
  %71 = add i32 %.0.l1, %70
  %72 = sext i32 %66 to i64
  %73 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %72
  br label %bdl.lane1.merge

bdl.lane1.merge:                                  ; preds = %bdl.lane1.body, %bdl.lane1.check
  %.02.in.n1 = phi ptr [ %73, %bdl.lane1.body ], [ %.02.in.l1, %bdl.lane1.check ]
  %.0.n1 = phi i32 [ %71, %bdl.lane1.body ], [ %.0.l1, %bdl.lane1.check ]
  br label %bdl.lane2.check

bdl.lane2.check:                                  ; preds = %bdl.lane1.merge
  %74 = load i32, ptr %.02.in.l2, align 4
  %75 = icmp eq i32 %74, -1
  br i1 %75, label %bdl.lane2.merge, label %bdl.lane2.body

bdl.lane2.body:                                   ; preds = %bdl.lane2.check
  %76 = sext i32 %74 to i64
  %77 = getelementptr inbounds [2097152 x i32], ptr @val0, i64 0, i64 %76
  %78 = load i32, ptr %77, align 4
  %79 = add i32 %.0.l2, %78
  %80 = sext i32 %74 to i64
  %81 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %80
  br label %bdl.lane2.merge

bdl.lane2.merge:                                  ; preds = %bdl.lane2.body, %bdl.lane2.check
  %.02.in.n2 = phi ptr [ %81, %bdl.lane2.body ], [ %.02.in.l2, %bdl.lane2.check ]
  %.0.n2 = phi i32 [ %79, %bdl.lane2.body ], [ %.0.l2, %bdl.lane2.check ]
  br label %bdl.lane3.check

bdl.lane3.check:                                  ; preds = %bdl.lane2.merge
  %82 = load i32, ptr %.02.in.l3, align 4
  %83 = icmp eq i32 %82, -1
  br i1 %83, label %bdl.lane3.merge, label %bdl.lane3.body

bdl.lane3.body:                                   ; preds = %bdl.lane3.check
  %84 = sext i32 %82 to i64
  %85 = getelementptr inbounds [2097152 x i32], ptr @val0, i64 0, i64 %84
  %86 = load i32, ptr %85, align 4
  %87 = add i32 %.0.l3, %86
  %88 = sext i32 %82 to i64
  %89 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %88
  br label %bdl.lane3.merge

bdl.lane3.merge:                                  ; preds = %bdl.lane3.body, %bdl.lane3.check
  %.02.in.n3 = phi ptr [ %89, %bdl.lane3.body ], [ %.02.in.l3, %bdl.lane3.check ]
  %.0.n3 = phi i32 [ %87, %bdl.lane3.body ], [ %.0.l3, %bdl.lane3.check ]
  br label %bdl.lane4.check

bdl.lane4.check:                                  ; preds = %bdl.lane3.merge
  %90 = load i32, ptr %.02.in.l4, align 4
  %91 = icmp eq i32 %90, -1
  br i1 %91, label %bdl.lane4.merge, label %bdl.lane4.body

bdl.lane4.body:                                   ; preds = %bdl.lane4.check
  %92 = sext i32 %90 to i64
  %93 = getelementptr inbounds [2097152 x i32], ptr @val0, i64 0, i64 %92
  %94 = load i32, ptr %93, align 4
  %95 = add i32 %.0.l4, %94
  %96 = sext i32 %90 to i64
  %97 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %96
  br label %bdl.lane4.merge

bdl.lane4.merge:                                  ; preds = %bdl.lane4.body, %bdl.lane4.check
  %.02.in.n4 = phi ptr [ %97, %bdl.lane4.body ], [ %.02.in.l4, %bdl.lane4.check ]
  %.0.n4 = phi i32 [ %95, %bdl.lane4.body ], [ %.0.l4, %bdl.lane4.check ]
  br label %bdl.lane5.check

bdl.lane5.check:                                  ; preds = %bdl.lane4.merge
  %98 = load i32, ptr %.02.in.l5, align 4
  %99 = icmp eq i32 %98, -1
  br i1 %99, label %bdl.lane5.merge, label %bdl.lane5.body

bdl.lane5.body:                                   ; preds = %bdl.lane5.check
  %100 = sext i32 %98 to i64
  %101 = getelementptr inbounds [2097152 x i32], ptr @val0, i64 0, i64 %100
  %102 = load i32, ptr %101, align 4
  %103 = add i32 %.0.l5, %102
  %104 = sext i32 %98 to i64
  %105 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %104
  br label %bdl.lane5.merge

bdl.lane5.merge:                                  ; preds = %bdl.lane5.body, %bdl.lane5.check
  %.02.in.n5 = phi ptr [ %105, %bdl.lane5.body ], [ %.02.in.l5, %bdl.lane5.check ]
  %.0.n5 = phi i32 [ %103, %bdl.lane5.body ], [ %.0.l5, %bdl.lane5.check ]
  br label %bdl.lane6.check

bdl.lane6.check:                                  ; preds = %bdl.lane5.merge
  %106 = load i32, ptr %.02.in.l6, align 4
  %107 = icmp eq i32 %106, -1
  br i1 %107, label %bdl.lane6.merge, label %bdl.lane6.body

bdl.lane6.body:                                   ; preds = %bdl.lane6.check
  %108 = sext i32 %106 to i64
  %109 = getelementptr inbounds [2097152 x i32], ptr @val0, i64 0, i64 %108
  %110 = load i32, ptr %109, align 4
  %111 = add i32 %.0.l6, %110
  %112 = sext i32 %106 to i64
  %113 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %112
  br label %bdl.lane6.merge

bdl.lane6.merge:                                  ; preds = %bdl.lane6.body, %bdl.lane6.check
  %.02.in.n6 = phi ptr [ %113, %bdl.lane6.body ], [ %.02.in.l6, %bdl.lane6.check ]
  %.0.n6 = phi i32 [ %111, %bdl.lane6.body ], [ %.0.l6, %bdl.lane6.check ]
  br label %bdl.lane7.check

bdl.lane7.check:                                  ; preds = %bdl.lane6.merge
  %114 = load i32, ptr %.02.in.l7, align 4
  %115 = icmp eq i32 %114, -1
  br i1 %115, label %bdl.lane7.merge, label %bdl.lane7.body

bdl.lane7.body:                                   ; preds = %bdl.lane7.check
  %116 = sext i32 %114 to i64
  %117 = getelementptr inbounds [2097152 x i32], ptr @val0, i64 0, i64 %116
  %118 = load i32, ptr %117, align 4
  %119 = add i32 %.0.l7, %118
  %120 = sext i32 %114 to i64
  %121 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %120
  br label %bdl.lane7.merge

bdl.lane7.merge:                                  ; preds = %bdl.lane7.body, %bdl.lane7.check
  %.02.in.n7 = phi ptr [ %121, %bdl.lane7.body ], [ %.02.in.l7, %bdl.lane7.check ]
  %.0.n7 = phi i32 [ %119, %bdl.lane7.body ], [ %.0.l7, %bdl.lane7.check ]
  %bdl.alive0 = xor i1 %59, true
  %bdl.alive1 = xor i1 %67, true
  %bdl.any1 = or i1 %bdl.alive0, %bdl.alive1
  %bdl.alive2 = xor i1 %75, true
  %bdl.any2 = or i1 %bdl.any1, %bdl.alive2
  %bdl.alive3 = xor i1 %83, true
  %bdl.any3 = or i1 %bdl.any2, %bdl.alive3
  %bdl.alive4 = xor i1 %91, true
  %bdl.any4 = or i1 %bdl.any3, %bdl.alive4
  %bdl.alive5 = xor i1 %99, true
  %bdl.any5 = or i1 %bdl.any4, %bdl.alive5
  %bdl.alive6 = xor i1 %107, true
  %bdl.any6 = or i1 %bdl.any5, %bdl.alive6
  %bdl.alive7 = xor i1 %115, true
  %bdl.any7 = or i1 %bdl.any6, %bdl.alive7
  br i1 %bdl.any7, label %bdl.header, label %bdl.exit

bdl.exit:                                         ; preds = %bdl.lane7.merge
  %122 = zext i32 %bdl.i0 to i64
  %123 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %122
  store i32 %.0.n0, ptr %123, align 4
  %124 = zext i32 %bdl.i1 to i64
  %125 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %124
  store i32 %.0.n1, ptr %125, align 4
  %126 = zext i32 %bdl.i23 to i64
  %127 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %126
  store i32 %.0.n2, ptr %127, align 4
  %128 = zext i32 %bdl.i3 to i64
  %129 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %128
  store i32 %.0.n3, ptr %129, align 4
  %130 = zext i32 %bdl.i4 to i64
  %131 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %130
  store i32 %.0.n4, ptr %131, align 4
  %132 = zext i32 %bdl.i5 to i64
  %133 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %132
  store i32 %.0.n5, ptr %133, align 4
  %134 = zext i32 %bdl.i6 to i64
  %135 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %134
  store i32 %.0.n6, ptr %135, align 4
  %136 = zext i32 %bdl.i7 to i64
  %137 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %136
  store i32 %.0.n7, ptr %137, align 4
  %bdl.i2.next = add i32 %bdl.i2, 8
  br label %bdl.o2header

138:                                              ; preds = %bdl.o2totail, %156
  %.01 = phi i32 [ %159, %156 ], [ %bdl.i2, %bdl.o2totail ]
  %139 = icmp ult i32 %.01, 1048576
  br i1 %139, label %140, label %160

140:                                              ; preds = %138
  %141 = zext i32 %.01 to i64
  %142 = getelementptr inbounds i32, ptr %0, i64 %141
  %143 = load i32, ptr %142, align 4
  %144 = mul i32 %143, 227761
  %145 = and i32 %144, 262143
  %146 = zext i32 %145 to i64
  %147 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %146
  br label %148

148:                                              ; preds = %149, %140
  %.02.in = phi ptr [ %147, %140 ], [ %155, %149 ]
  %.0 = phi i32 [ 0, %140 ], [ %153, %149 ]
  %.02 = load i32, ptr %.02.in, align 4
  %.not = icmp eq i32 %.02, -1
  br i1 %.not, label %156, label %149

149:                                              ; preds = %148
  %150 = sext i32 %.02 to i64
  %151 = getelementptr inbounds [2097152 x i32], ptr @val0, i64 0, i64 %150
  %152 = load i32, ptr %151, align 4
  %153 = add i32 %.0, %152
  %154 = sext i32 %.02 to i64
  %155 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %154
  br label %148, !llvm.loop !10

156:                                              ; preds = %148
  %157 = zext i32 %.01 to i64
  %158 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %157
  store i32 %.0, ptr %158, align 4
  %159 = add nuw nsw i32 %.01, 1
  br label %138, !llvm.loop !11

160:                                              ; preds = %138
  ret void
}

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal void @chase_manual(ptr noundef %0, i32 noundef %1) #0 {
  %3 = alloca [16 x i32], align 4
  %4 = alloca [16 x i32], align 4
  %5 = sdiv i32 1048576, %1
  br label %6

6:                                                ; preds = %63, %2
  %.03 = phi i32 [ 0, %2 ], [ %64, %63 ]
  %7 = icmp slt i32 %.03, %5
  br i1 %7, label %.preheader9, label %65

.preheader9:                                      ; preds = %6
  br label %8

8:                                                ; preds = %.preheader9, %10
  %.04 = phi i32 [ %25, %10 ], [ 0, %.preheader9 ]
  %9 = icmp slt i32 %.04, %1
  br i1 %9, label %10, label %.preheader8

.preheader8:                                      ; preds = %8
  br label %26

10:                                               ; preds = %8
  %11 = zext i32 %.04 to i64
  %12 = getelementptr inbounds [16 x i32], ptr %4, i64 0, i64 %11
  store i32 0, ptr %12, align 4
  %13 = mul nsw i32 %.03, %1
  %14 = add nsw i32 %13, %.04
  %15 = sext i32 %14 to i64
  %16 = getelementptr inbounds i32, ptr %0, i64 %15
  %17 = load i32, ptr %16, align 4
  %18 = mul i32 %17, 227761
  %19 = and i32 %18, 262143
  %20 = zext i32 %19 to i64
  %21 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %20
  %22 = load i32, ptr %21, align 4
  %23 = zext i32 %.04 to i64
  %24 = getelementptr inbounds [16 x i32], ptr %3, i64 0, i64 %23
  store i32 %22, ptr %24, align 4
  %25 = add nuw nsw i32 %.04, 1
  br label %8, !llvm.loop !12

.loopexit:                                        ; preds = %27
  br label %26, !llvm.loop !13

26:                                               ; preds = %.preheader8, %.loopexit
  %.02 = phi i32 [ %.1, %.loopexit ], [ %1, %.preheader8 ]
  %.not = icmp eq i32 %.02, 0
  br i1 %.not, label %.preheader7, label %.preheader

.preheader7:                                      ; preds = %26
  br label %52

.preheader:                                       ; preds = %26
  br label %27

27:                                               ; preds = %.preheader, %50
  %.1 = phi i32 [ %.3, %50 ], [ 0, %.preheader ]
  %.01 = phi i32 [ %51, %50 ], [ 0, %.preheader ]
  %28 = icmp slt i32 %.01, %1
  br i1 %28, label %29, label %.loopexit

29:                                               ; preds = %27
  %30 = zext i32 %.01 to i64
  %31 = getelementptr inbounds [16 x i32], ptr %3, i64 0, i64 %30
  %32 = load i32, ptr %31, align 4
  %.not5 = icmp eq i32 %32, -1
  br i1 %.not5, label %50, label %33

33:                                               ; preds = %29
  %34 = sext i32 %32 to i64
  %35 = getelementptr inbounds [2097152 x i32], ptr @val0, i64 0, i64 %34
  %36 = load i32, ptr %35, align 4
  %37 = zext i32 %.01 to i64
  %38 = getelementptr inbounds [16 x i32], ptr %4, i64 0, i64 %37
  %39 = load i32, ptr %38, align 4
  %40 = add i32 %39, %36
  store i32 %40, ptr %38, align 4
  %41 = sext i32 %32 to i64
  %42 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %41
  %43 = load i32, ptr %42, align 4
  %44 = zext i32 %.01 to i64
  %45 = getelementptr inbounds [16 x i32], ptr %3, i64 0, i64 %44
  store i32 %43, ptr %45, align 4
  %46 = zext i32 %.01 to i64
  %47 = getelementptr inbounds [16 x i32], ptr %3, i64 0, i64 %46
  %48 = load i32, ptr %47, align 4
  %.not6 = icmp ne i32 %48, -1
  %49 = zext i1 %.not6 to i32
  %spec.select = add nsw i32 %.1, %49
  br label %50

50:                                               ; preds = %29, %33
  %.3 = phi i32 [ %spec.select, %33 ], [ %.1, %29 ]
  %51 = add nuw nsw i32 %.01, 1
  br label %27, !llvm.loop !14

52:                                               ; preds = %.preheader7, %54
  %.0 = phi i32 [ %62, %54 ], [ 0, %.preheader7 ]
  %53 = icmp slt i32 %.0, %1
  br i1 %53, label %54, label %63

54:                                               ; preds = %52
  %55 = zext i32 %.0 to i64
  %56 = getelementptr inbounds [16 x i32], ptr %4, i64 0, i64 %55
  %57 = load i32, ptr %56, align 4
  %58 = mul nsw i32 %.03, %1
  %59 = add nsw i32 %58, %.0
  %60 = sext i32 %59 to i64
  %61 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %60
  store i32 %57, ptr %61, align 4
  %62 = add nuw nsw i32 %.0, 1
  br label %52, !llvm.loop !15

63:                                               ; preds = %52
  %64 = add nuw nsw i32 %.03, 1
  br label %6, !llvm.loop !16

65:                                               ; preds = %6
  ret void
}

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal i64 @sink_of_out() #0 {
  br label %1

1:                                                ; preds = %3, %0
  %.01 = phi i32 [ 0, %0 ], [ %9, %3 ]
  %.0 = phi i64 [ 0, %0 ], [ %8, %3 ]
  %2 = icmp ult i32 %.01, 1048576
  br i1 %2, label %3, label %10

3:                                                ; preds = %1
  %4 = zext i32 %.01 to i64
  %5 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %4
  %6 = load i32, ptr %5, align 4
  %7 = zext i32 %6 to i64
  %8 = add i64 %.0, %7
  %9 = add nuw nsw i32 %.01, 1
  br label %1, !llvm.loop !17

10:                                               ; preds = %1
  ret i64 %.0
}

declare i32 @printf(ptr noundef, ...) #2

declare i32 @clock_gettime(i32 noundef, ptr noundef) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #4

attributes #0 = { noinline nounwind ssp uwtable(sync) "frame-pointer"="non-leaf" "no-trapping-math"="true" "probe-stack"="__chkstk_darwin" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #1 = { nounwind "frame-pointer"="non-leaf" "no-trapping-math"="true" "probe-stack"="__chkstk_darwin" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #2 = { "frame-pointer"="non-leaf" "no-trapping-math"="true" "probe-stack"="__chkstk_darwin" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #3 = { nocallback nofree nounwind willreturn memory(argmem: write) }
attributes #4 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #5 = { nounwind }

!llvm.module.flags = !{!0, !1, !2, !3, !4}
!llvm.ident = !{!5}

!0 = !{i32 2, !"SDK Version", [2 x i32] [i32 27, i32 0]}
!1 = !{i32 1, !"wchar_size", i32 4}
!2 = !{i32 8, !"PIC Level", i32 2}
!3 = !{i32 7, !"uwtable", i32 1}
!4 = !{i32 7, !"frame-pointer", i32 1}
!5 = !{!"Apple clang version 21.0.0 (clang-2100.3.34.2)"}
!6 = distinct !{!6, !7}
!7 = !{!"llvm.loop.mustprogress"}
!8 = distinct !{!8, !7}
!9 = distinct !{!9, !7}
!10 = distinct !{!10, !7}
!11 = distinct !{!11, !7}
!12 = distinct !{!12, !7}
!13 = distinct !{!13, !7}
!14 = distinct !{!14, !7}
!15 = distinct !{!15, !7}
!16 = distinct !{!16, !7}
!17 = distinct !{!17, !7}
