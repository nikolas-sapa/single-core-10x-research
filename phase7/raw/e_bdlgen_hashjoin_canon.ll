; ModuleID = '/tmp/e_bdlgen/hashjoin_raw.ll'
source_filename = "/Users/nikolassapalidis/single-core-10x-research/experiments/benchmarks/e_bdlgen_hashjoin.c"
target datalayout = "e-m:o-i64:64-i128:128-n32:64-S128"
target triple = "arm64-apple-macosx18.0.0"

%struct.timespec = type { i64, i64 }

@__stderrp = external global ptr, align 8
@.str = private unnamed_addr constant [19 x i8] c"usage: %s arm rep\0A\00", align 1
@head = internal global [262144 x i32] zeroinitializer, align 4
@key = internal global [2097152 x i32] zeroinitializer, align 4
@.str.1 = private unnamed_addr constant [6 x i8] c"naive\00", align 1
@.str.2 = private unnamed_addr constant [4 x i8] c"sel\00", align 1
@.str.3 = private unnamed_addr constant [8 x i8] c"manual8\00", align 1
@.str.4 = private unnamed_addr constant [9 x i8] c"manual16\00", align 1
@.str.5 = private unnamed_addr constant [12 x i8] c"bad arm %s\0A\00", align 1
@out = internal global [1048576 x i32] zeroinitializer, align 4
@.str.6 = private unnamed_addr constant [11 x i8] c"sink=%llu\0A\00", align 1
@.str.7 = private unnamed_addr constant [17 x i8] c"%s,%d,%.3f,%.3f\0A\00", align 1
@used = internal global i32 0, align 4
@val = internal global [2097152 x i32] zeroinitializer, align 4
@nxt = internal global [2097152 x i32] zeroinitializer, align 4
@rs = internal global i64 88172645463325252, align 8

; Function Attrs: noinline nounwind ssp uwtable(sync)
define i32 @main(i32 noundef %0, ptr noundef %1) #0 {
  %3 = icmp slt i32 %0, 3
  br i1 %3, label %4, label %8

4:                                                ; preds = %2
  %5 = load ptr, ptr @__stderrp, align 8
  %6 = load ptr, ptr %1, align 8
  %7 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %5, ptr noundef nonnull @.str, ptr noundef %6) #4
  br label %84

8:                                                ; preds = %2
  %9 = getelementptr inbounds ptr, ptr %1, i64 1
  %10 = load ptr, ptr %9, align 8
  %11 = getelementptr inbounds ptr, ptr %1, i64 2
  %12 = load ptr, ptr %11, align 8
  %13 = call i32 @atoi(ptr nocapture noundef %12) #4
  %14 = call i32 @pthread_set_qos_class_self_np(i32 noundef 33, i32 noundef 0) #4
  br label %15

15:                                               ; preds = %17, %8
  %.05 = phi i32 [ 0, %8 ], [ %20, %17 ]
  %16 = icmp ult i32 %.05, 262144
  br i1 %16, label %17, label %.preheader

.preheader:                                       ; preds = %15
  br label %21

17:                                               ; preds = %15
  %18 = zext i32 %.05 to i64
  %19 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %18
  store i32 -1, ptr %19, align 4
  %20 = add nuw nsw i32 %.05, 1
  br label %15, !llvm.loop !5

21:                                               ; preds = %.preheader, %23
  %.04 = phi i32 [ %26, %23 ], [ 0, %.preheader ]
  %22 = icmp ult i32 %.04, 2097152
  br i1 %22, label %23, label %27

23:                                               ; preds = %21
  %24 = call i64 @xs()
  %25 = trunc i64 %24 to i32
  call void @insert_key(i32 noundef %25, i32 noundef 1)
  %26 = add nuw nsw i32 %.04, 1
  br label %21, !llvm.loop !7

27:                                               ; preds = %21
  %28 = call dereferenceable_or_null(4194304) ptr @malloc(i64 noundef 4194304) #5
  br label %29

29:                                               ; preds = %42, %27
  %.03 = phi i32 [ 0, %27 ], [ %46, %42 ]
  %30 = icmp ult i32 %.03, 1048576
  br i1 %30, label %31, label %47

31:                                               ; preds = %29
  %32 = and i32 %.03, 3
  %33 = icmp eq i32 %32, 0
  br i1 %33, label %34, label %39

34:                                               ; preds = %31
  %35 = call i64 @xs()
  %36 = and i64 %35, 2097151
  %37 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %36
  %38 = load i32, ptr %37, align 4
  br label %42

39:                                               ; preds = %31
  %40 = call i64 @xs()
  %41 = trunc i64 %40 to i32
  br label %42

42:                                               ; preds = %39, %34
  %43 = phi i32 [ %38, %34 ], [ %41, %39 ]
  %44 = zext i32 %.03 to i64
  %45 = getelementptr inbounds i32, ptr %28, i64 %44
  store i32 %43, ptr %45, align 4
  %46 = add nuw nsw i32 %.03, 1
  br label %29, !llvm.loop !8

47:                                               ; preds = %29
  %48 = call double @cpu_now()
  %49 = call double @now()
  %50 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %10, ptr noundef nonnull dereferenceable(6) @.str.1) #4
  %.not = icmp eq i32 %50, 0
  br i1 %.not, label %51, label %52

51:                                               ; preds = %47
  call void @probe_naive(ptr noundef %28)
  br label %64

52:                                               ; preds = %47
  %53 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %10, ptr noundef nonnull dereferenceable(4) @.str.2) #4
  %.not6 = icmp eq i32 %53, 0
  br i1 %.not6, label %54, label %55

54:                                               ; preds = %52
  call void @probe_sel(ptr noundef %28)
  br label %64

55:                                               ; preds = %52
  %56 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %10, ptr noundef nonnull dereferenceable(8) @.str.3) #4
  %.not7 = icmp eq i32 %56, 0
  br i1 %.not7, label %57, label %58

57:                                               ; preds = %55
  call void @probe_manual(ptr noundef %28, i32 noundef 8)
  br label %64

58:                                               ; preds = %55
  %59 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %10, ptr noundef nonnull dereferenceable(9) @.str.4) #4
  %.not8 = icmp eq i32 %59, 0
  br i1 %.not8, label %60, label %61

60:                                               ; preds = %58
  call void @probe_manual(ptr noundef %28, i32 noundef 16)
  br label %64

61:                                               ; preds = %58
  %62 = load ptr, ptr @__stderrp, align 8
  %63 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %62, ptr noundef nonnull @.str.5, ptr noundef %10) #4
  br label %84

64:                                               ; preds = %54, %60, %57, %51
  %65 = call double @cpu_now()
  %66 = call double @now()
  br label %67

67:                                               ; preds = %69, %64
  %.02 = phi i64 [ 0, %64 ], [ %74, %69 ]
  %.01 = phi i32 [ 0, %64 ], [ %75, %69 ]
  %68 = icmp ult i32 %.01, 1048576
  br i1 %68, label %69, label %76

69:                                               ; preds = %67
  %70 = zext i32 %.01 to i64
  %71 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %70
  %72 = load i32, ptr %71, align 4
  %73 = zext i32 %72 to i64
  %74 = add i64 %.02, %73
  %75 = add nuw nsw i32 %.01, 1
  br label %67, !llvm.loop !9

76:                                               ; preds = %67
  %77 = load ptr, ptr @__stderrp, align 8
  %78 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %77, ptr noundef nonnull @.str.6, i64 noundef %.02) #4
  %79 = fsub double %65, %48
  %80 = fdiv double %79, 1.000000e+06
  %81 = fsub double %66, %49
  %82 = fdiv double %81, 1.000000e+06
  %83 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.7, ptr noundef %10, i32 noundef %13, double noundef %80, double noundef %82) #4
  br label %84

84:                                               ; preds = %76, %61, %4
  %.0 = phi i32 [ 2, %4 ], [ 2, %61 ], [ 0, %76 ]
  ret i32 %.0
}

declare i32 @fprintf(ptr noundef, ptr noundef, ...) #1

declare i32 @atoi(ptr noundef) #1

declare i32 @pthread_set_qos_class_self_np(i32 noundef, i32 noundef) #1

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal void @insert_key(i32 noundef %0, i32 noundef %1) #0 {
  %3 = mul i32 %0, 227761
  %4 = and i32 %3, 262143
  %5 = load i32, ptr @used, align 4
  %6 = sext i32 %5 to i64
  %7 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %6
  store i32 %0, ptr %7, align 4
  %8 = sext i32 %5 to i64
  %9 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %8
  store i32 %1, ptr %9, align 4
  %10 = zext i32 %4 to i64
  %11 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %10
  %12 = load i32, ptr %11, align 4
  %13 = load i32, ptr @used, align 4
  %14 = sext i32 %13 to i64
  %15 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %14
  store i32 %12, ptr %15, align 4
  %16 = zext i32 %4 to i64
  %17 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %16
  store i32 %13, ptr %17, align 4
  %18 = load i32, ptr @used, align 4
  %19 = add nsw i32 %18, 1
  store i32 %19, ptr @used, align 4
  ret void
}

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

; Function Attrs: allocsize(0)
declare ptr @malloc(i64 noundef) #2

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal double @cpu_now() #0 {
  %1 = alloca %struct.timespec, align 8
  %2 = call i32 @clock_gettime(i32 noundef 12, ptr noundef nonnull %1) #4
  %3 = load i64, ptr %1, align 8
  %4 = sitofp i64 %3 to double
  %5 = getelementptr inbounds %struct.timespec, ptr %1, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = sitofp i64 %6 to double
  %8 = call double @llvm.fmuladd.f64(double %4, double 1.000000e+09, double %7)
  ret double %8
}

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal double @now() #0 {
  %1 = alloca %struct.timespec, align 8
  %2 = call i32 @clock_gettime(i32 noundef 6, ptr noundef nonnull %1) #4
  %3 = load i64, ptr %1, align 8
  %4 = sitofp i64 %3 to double
  %5 = getelementptr inbounds %struct.timespec, ptr %1, i64 0, i32 1
  %6 = load i64, ptr %5, align 8
  %7 = sitofp i64 %6 to double
  %8 = call double @llvm.fmuladd.f64(double %4, double 1.000000e+09, double %7)
  ret double %8
}

declare i32 @strcmp(ptr noundef, ptr noundef) #1

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal void @probe_naive(ptr noundef %0) #0 {
  br label %2

2:                                                ; preds = %26, %1
  %.0 = phi i32 [ 0, %1 ], [ %29, %26 ]
  %3 = icmp ult i32 %.0, 1048576
  br i1 %3, label %4, label %30

4:                                                ; preds = %2
  %5 = zext i32 %.0 to i64
  %6 = getelementptr inbounds i32, ptr %0, i64 %5
  %7 = load i32, ptr %6, align 4
  %8 = mul i32 %7, 227761
  %9 = and i32 %8, 262143
  %10 = zext i32 %9 to i64
  %11 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %10
  br label %12

12:                                               ; preds = %23, %4
  %.02 = phi i32 [ 0, %4 ], [ %.1, %23 ]
  %.01.in = phi ptr [ %11, %4 ], [ %25, %23 ]
  %.01 = load i32, ptr %.01.in, align 4
  %.not = icmp eq i32 %.01, -1
  br i1 %.not, label %26, label %13

13:                                               ; preds = %12
  %14 = sext i32 %.01 to i64
  %15 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %14
  %16 = load i32, ptr %15, align 4
  %17 = icmp eq i32 %16, %7
  br i1 %17, label %18, label %23

18:                                               ; preds = %13
  %19 = sext i32 %.01 to i64
  %20 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %19
  %21 = load i32, ptr %20, align 4
  %22 = add i32 %.02, %21
  br label %23

23:                                               ; preds = %18, %13
  %.1 = phi i32 [ %22, %18 ], [ %.02, %13 ]
  %24 = sext i32 %.01 to i64
  %25 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %24
  br label %12, !llvm.loop !10

26:                                               ; preds = %12
  %27 = zext i32 %.0 to i64
  %28 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %27
  store i32 %.02, ptr %28, align 4
  %29 = add nuw nsw i32 %.0, 1
  br label %2, !llvm.loop !11

30:                                               ; preds = %2
  ret void
}

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal void @probe_sel(ptr noundef %0) #0 {
  br label %2

2:                                                ; preds = %27, %1
  %.0 = phi i32 [ 0, %1 ], [ %30, %27 ]
  %3 = icmp ult i32 %.0, 1048576
  br i1 %3, label %4, label %31

4:                                                ; preds = %2
  %5 = zext i32 %.0 to i64
  %6 = getelementptr inbounds i32, ptr %0, i64 %5
  %7 = load i32, ptr %6, align 4
  %8 = mul i32 %7, 227761
  %9 = and i32 %8, 262143
  %10 = zext i32 %9 to i64
  %11 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %10
  br label %12

12:                                               ; preds = %22, %4
  %.02 = phi i32 [ 0, %4 ], [ %24, %22 ]
  %.01.in = phi ptr [ %11, %4 ], [ %26, %22 ]
  %.01 = load i32, ptr %.01.in, align 4
  %.not = icmp eq i32 %.01, -1
  br i1 %.not, label %27, label %13

13:                                               ; preds = %12
  %14 = sext i32 %.01 to i64
  %15 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %14
  %16 = load i32, ptr %15, align 4
  %17 = icmp eq i32 %16, %7
  br i1 %17, label %18, label %22

18:                                               ; preds = %13
  %19 = sext i32 %.01 to i64
  %20 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %19
  %21 = load i32, ptr %20, align 4
  br label %22

22:                                               ; preds = %13, %18
  %23 = phi i32 [ %21, %18 ], [ 0, %13 ]
  %24 = add i32 %.02, %23
  %25 = sext i32 %.01 to i64
  %26 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %25
  br label %12, !llvm.loop !12

27:                                               ; preds = %12
  %28 = zext i32 %.0 to i64
  %29 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %28
  store i32 %.02, ptr %29, align 4
  %30 = add nuw nsw i32 %.0, 1
  br label %2, !llvm.loop !13

31:                                               ; preds = %2
  ret void
}

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal void @probe_manual(ptr noundef %0, i32 noundef %1) #0 {
  %3 = alloca [16 x i32], align 4
  %4 = alloca [16 x i32], align 4
  %5 = sdiv i32 1048576, %1
  br label %6

6:                                                ; preds = %75, %2
  %.08 = phi i32 [ 0, %2 ], [ %76, %75 ]
  %7 = icmp slt i32 %.08, %5
  br i1 %7, label %.preheader14, label %77

.preheader14:                                     ; preds = %6
  br label %8

8:                                                ; preds = %.preheader14, %10
  %.07 = phi i32 [ %25, %10 ], [ 0, %.preheader14 ]
  %9 = icmp slt i32 %.07, %1
  br i1 %9, label %10, label %.preheader13

.preheader13:                                     ; preds = %8
  br label %26

10:                                               ; preds = %8
  %11 = mul nsw i32 %.08, %1
  %12 = add nsw i32 %11, %.07
  %13 = sext i32 %12 to i64
  %14 = getelementptr inbounds i32, ptr %0, i64 %13
  %15 = load i32, ptr %14, align 4
  %16 = mul i32 %15, 227761
  %17 = and i32 %16, 262143
  %18 = zext i32 %17 to i64
  %19 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %18
  %20 = load i32, ptr %19, align 4
  %21 = zext i32 %.07 to i64
  %22 = getelementptr inbounds [16 x i32], ptr %4, i64 0, i64 %21
  store i32 %20, ptr %22, align 4
  %23 = zext i32 %.07 to i64
  %24 = getelementptr inbounds [16 x i32], ptr %3, i64 0, i64 %23
  store i32 0, ptr %24, align 4
  %25 = add nuw nsw i32 %.07, 1
  br label %8, !llvm.loop !14

.loopexit:                                        ; preds = %27
  br label %26, !llvm.loop !15

26:                                               ; preds = %.preheader13, %.loopexit
  %.05 = phi i32 [ %.16, %.loopexit ], [ %1, %.preheader13 ]
  %.not9 = icmp eq i32 %.05, 0
  br i1 %.not9, label %.preheader12, label %.preheader

.preheader12:                                     ; preds = %26
  br label %64

.preheader:                                       ; preds = %26
  br label %27

27:                                               ; preds = %.preheader, %62
  %.16 = phi i32 [ %.3, %62 ], [ 0, %.preheader ]
  %.04 = phi i32 [ %63, %62 ], [ 0, %.preheader ]
  %28 = icmp slt i32 %.04, %1
  br i1 %28, label %29, label %.loopexit

29:                                               ; preds = %27
  %30 = zext i32 %.04 to i64
  %31 = getelementptr inbounds [16 x i32], ptr %4, i64 0, i64 %30
  %32 = load i32, ptr %31, align 4
  %.not10 = icmp eq i32 %32, -1
  br i1 %.not10, label %62, label %33

33:                                               ; preds = %29
  %34 = mul nsw i32 %.08, %1
  %35 = add nsw i32 %34, %.04
  %36 = sext i32 %35 to i64
  %37 = getelementptr inbounds i32, ptr %0, i64 %36
  %38 = load i32, ptr %37, align 4
  %39 = sext i32 %32 to i64
  %40 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %39
  %41 = load i32, ptr %40, align 4
  %42 = icmp eq i32 %41, %38
  br i1 %42, label %43, label %47

43:                                               ; preds = %33
  %44 = sext i32 %32 to i64
  %45 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %44
  %46 = load i32, ptr %45, align 4
  br label %47

47:                                               ; preds = %33, %43
  %48 = phi i32 [ %46, %43 ], [ 0, %33 ]
  %49 = zext i32 %.04 to i64
  %50 = getelementptr inbounds [16 x i32], ptr %3, i64 0, i64 %49
  %51 = load i32, ptr %50, align 4
  %52 = add i32 %51, %48
  store i32 %52, ptr %50, align 4
  %53 = sext i32 %32 to i64
  %54 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %53
  %55 = load i32, ptr %54, align 4
  %56 = zext i32 %.04 to i64
  %57 = getelementptr inbounds [16 x i32], ptr %4, i64 0, i64 %56
  store i32 %55, ptr %57, align 4
  %58 = zext i32 %.04 to i64
  %59 = getelementptr inbounds [16 x i32], ptr %4, i64 0, i64 %58
  %60 = load i32, ptr %59, align 4
  %.not11 = icmp ne i32 %60, -1
  %61 = zext i1 %.not11 to i32
  %spec.select = add nsw i32 %.16, %61
  br label %62

62:                                               ; preds = %29, %47
  %.3 = phi i32 [ %spec.select, %47 ], [ %.16, %29 ]
  %63 = add nuw nsw i32 %.04, 1
  br label %27, !llvm.loop !16

64:                                               ; preds = %.preheader12, %66
  %.01 = phi i32 [ %74, %66 ], [ 0, %.preheader12 ]
  %65 = icmp slt i32 %.01, %1
  br i1 %65, label %66, label %75

66:                                               ; preds = %64
  %67 = zext i32 %.01 to i64
  %68 = getelementptr inbounds [16 x i32], ptr %3, i64 0, i64 %67
  %69 = load i32, ptr %68, align 4
  %70 = mul nsw i32 %.08, %1
  %71 = add nsw i32 %70, %.01
  %72 = sext i32 %71 to i64
  %73 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %72
  store i32 %69, ptr %73, align 4
  %74 = add nuw nsw i32 %.01, 1
  br label %64, !llvm.loop !17

75:                                               ; preds = %64
  %76 = add nuw nsw i32 %.08, 1
  br label %6, !llvm.loop !18

77:                                               ; preds = %6
  %78 = mul nsw i32 %5, %1
  br label %79

79:                                               ; preds = %103, %77
  %.0 = phi i32 [ %78, %77 ], [ %106, %103 ]
  %80 = icmp slt i32 %.0, 1048576
  br i1 %80, label %81, label %107

81:                                               ; preds = %79
  %82 = sext i32 %.0 to i64
  %83 = getelementptr inbounds i32, ptr %0, i64 %82
  %84 = load i32, ptr %83, align 4
  %85 = mul i32 %84, 227761
  %86 = and i32 %85, 262143
  %87 = zext i32 %86 to i64
  %88 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %87
  br label %89

89:                                               ; preds = %100, %81
  %.03.in = phi ptr [ %88, %81 ], [ %102, %100 ]
  %.02 = phi i32 [ 0, %81 ], [ %.1, %100 ]
  %.03 = load i32, ptr %.03.in, align 4
  %.not = icmp eq i32 %.03, -1
  br i1 %.not, label %103, label %90

90:                                               ; preds = %89
  %91 = sext i32 %.03 to i64
  %92 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %91
  %93 = load i32, ptr %92, align 4
  %94 = icmp eq i32 %93, %84
  br i1 %94, label %95, label %100

95:                                               ; preds = %90
  %96 = sext i32 %.03 to i64
  %97 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %96
  %98 = load i32, ptr %97, align 4
  %99 = add i32 %.02, %98
  br label %100

100:                                              ; preds = %95, %90
  %.1 = phi i32 [ %99, %95 ], [ %.02, %90 ]
  %101 = sext i32 %.03 to i64
  %102 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %101
  br label %89, !llvm.loop !10

103:                                              ; preds = %89
  %104 = sext i32 %.0 to i64
  %105 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %104
  store i32 %.02, ptr %105, align 4
  %106 = add nsw i32 %.0, 1
  br label %79, !llvm.loop !19

107:                                              ; preds = %79
  ret void
}

declare i32 @printf(ptr noundef, ...) #1

declare i32 @clock_gettime(i32 noundef, ptr noundef) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #3

attributes #0 = { noinline nounwind ssp uwtable(sync) "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+complxnum,+crc,+dotprod,+fp-armv8,+fp16fml,+fullfp16,+jsconv,+lse,+neon,+pauth,+ras,+rcpc,+rdm,+sha2,+sha3,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a,+zcm,+zcz" }
attributes #1 = { "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+complxnum,+crc,+dotprod,+fp-armv8,+fp16fml,+fullfp16,+jsconv,+lse,+neon,+pauth,+ras,+rcpc,+rdm,+sha2,+sha3,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a,+zcm,+zcz" }
attributes #2 = { allocsize(0) "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+complxnum,+crc,+dotprod,+fp-armv8,+fp16fml,+fullfp16,+jsconv,+lse,+neon,+pauth,+ras,+rcpc,+rdm,+sha2,+sha3,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a,+zcm,+zcz" }
attributes #3 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nounwind }
attributes #5 = { nounwind allocsize(0) }

!llvm.module.flags = !{!0, !1, !2, !3}
!llvm.ident = !{!4}

!0 = !{i32 1, !"wchar_size", i32 4}
!1 = !{i32 8, !"PIC Level", i32 2}
!2 = !{i32 7, !"uwtable", i32 1}
!3 = !{i32 7, !"frame-pointer", i32 1}
!4 = !{!"Homebrew clang version 18.1.8"}
!5 = distinct !{!5, !6}
!6 = !{!"llvm.loop.mustprogress"}
!7 = distinct !{!7, !6}
!8 = distinct !{!8, !6}
!9 = distinct !{!9, !6}
!10 = distinct !{!10, !6}
!11 = distinct !{!11, !6}
!12 = distinct !{!12, !6}
!13 = distinct !{!13, !6}
!14 = distinct !{!14, !6}
!15 = distinct !{!15, !6}
!16 = distinct !{!16, !6}
!17 = distinct !{!17, !6}
!18 = distinct !{!18, !6}
!19 = distinct !{!19, !6}
