; ModuleID = '/tmp/e_bdlgen/bfs_raw.ll'
source_filename = "/Users/nikolassapalidis/single-core-10x-research/experiments/benchmarks/e_bdlgen_bfs.c"
target datalayout = "e-m:o-i64:64-i128:128-n32:64-S128"
target triple = "arm64-apple-macosx18.0.0"

%struct.timespec = type { i64, i64 }

@__stderrp = external global ptr, align 8
@.str = private unnamed_addr constant [19 x i8] c"usage: %s arm rep\0A\00", align 1
@.str.1 = private unnamed_addr constant [6 x i8] c"naive\00", align 1
@.str.2 = private unnamed_addr constant [3 x i8] c"pf\00", align 1
@.str.3 = private unnamed_addr constant [7 x i8] c"batch8\00", align 1
@.str.4 = private unnamed_addr constant [8 x i8] c"batch16\00", align 1
@.str.5 = private unnamed_addr constant [8 x i8] c"gather8\00", align 1
@.str.6 = private unnamed_addr constant [9 x i8] c"gather16\00", align 1
@.str.7 = private unnamed_addr constant [12 x i8] c"bad arm %s\0A\00", align 1
@.str.8 = private unnamed_addr constant [11 x i8] c"sink=%lld\0A\00", align 1
@.str.9 = private unnamed_addr constant [17 x i8] c"%s,%d,%.3f,%.3f\0A\00", align 1
@col = internal global [1048576 x i32] zeroinitializer, align 4
@row = internal global [262145 x i32] zeroinitializer, align 4
@rs = internal global i64 88172645463325252, align 8

; Function Attrs: noinline nounwind ssp uwtable(sync)
define i32 @main(i32 noundef %0, ptr noundef %1) #0 {
  %3 = icmp slt i32 %0, 3
  br i1 %3, label %4, label %8

4:                                                ; preds = %2
  %5 = load ptr, ptr @__stderrp, align 8
  %6 = load ptr, ptr %1, align 8
  %7 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %5, ptr noundef nonnull @.str, ptr noundef %6) #5
  br label %66

8:                                                ; preds = %2
  %9 = getelementptr inbounds ptr, ptr %1, i64 1
  %10 = load ptr, ptr %9, align 8
  %11 = getelementptr inbounds ptr, ptr %1, i64 2
  %12 = load ptr, ptr %11, align 8
  %13 = call i32 @atoi(ptr nocapture noundef %12) #5
  %14 = call i32 @pthread_set_qos_class_self_np(i32 noundef 33, i32 noundef 0) #5
  call void @build_graph()
  %15 = call dereferenceable_or_null(1048576) ptr @malloc(i64 noundef 1048576) #6
  %16 = call double @cpu_now()
  %17 = call double @now()
  %18 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %10, ptr noundef nonnull dereferenceable(6) @.str.1) #5
  %.not = icmp eq i32 %18, 0
  br i1 %.not, label %19, label %21

19:                                               ; preds = %8
  %20 = call i64 @bfs_naive(i32 noundef 0, ptr noundef %15)
  br label %44

21:                                               ; preds = %8
  %22 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %10, ptr noundef nonnull dereferenceable(3) @.str.2) #5
  %.not4 = icmp eq i32 %22, 0
  br i1 %.not4, label %23, label %25

23:                                               ; preds = %21
  %24 = call i64 @bfs_pf(i32 noundef 0, ptr noundef %15)
  br label %44

25:                                               ; preds = %21
  %26 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %10, ptr noundef nonnull dereferenceable(7) @.str.3) #5
  %.not5 = icmp eq i32 %26, 0
  br i1 %.not5, label %27, label %29

27:                                               ; preds = %25
  %28 = call i64 @bfs_batch(i32 noundef 0, ptr noundef %15, i32 noundef 8)
  br label %44

29:                                               ; preds = %25
  %30 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %10, ptr noundef nonnull dereferenceable(8) @.str.4) #5
  %.not6 = icmp eq i32 %30, 0
  br i1 %.not6, label %31, label %33

31:                                               ; preds = %29
  %32 = call i64 @bfs_batch(i32 noundef 0, ptr noundef %15, i32 noundef 16)
  br label %44

33:                                               ; preds = %29
  %34 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %10, ptr noundef nonnull dereferenceable(8) @.str.5) #5
  %.not7 = icmp eq i32 %34, 0
  br i1 %.not7, label %35, label %37

35:                                               ; preds = %33
  %36 = call i64 @bfs_gather(i32 noundef 0, ptr noundef %15, i32 noundef 8)
  br label %44

37:                                               ; preds = %33
  %38 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %10, ptr noundef nonnull dereferenceable(9) @.str.6) #5
  %.not8 = icmp eq i32 %38, 0
  br i1 %.not8, label %39, label %41

39:                                               ; preds = %37
  %40 = call i64 @bfs_gather(i32 noundef 0, ptr noundef %15, i32 noundef 16)
  br label %44

41:                                               ; preds = %37
  %42 = load ptr, ptr @__stderrp, align 8
  %43 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %42, ptr noundef nonnull @.str.7, ptr noundef %10) #5
  br label %66

44:                                               ; preds = %23, %31, %39, %35, %27, %19
  %.4 = phi i64 [ %20, %19 ], [ %24, %23 ], [ %28, %27 ], [ %32, %31 ], [ %40, %39 ], [ %36, %35 ]
  %45 = call double @cpu_now()
  %46 = call double @now()
  br label %47

47:                                               ; preds = %49, %44
  %.02 = phi i64 [ 0, %44 ], [ %55, %49 ]
  %.01 = phi i32 [ 0, %44 ], [ %56, %49 ]
  %48 = icmp ult i32 %.01, 262144
  br i1 %48, label %49, label %57

49:                                               ; preds = %47
  %50 = zext i32 %.01 to i64
  %51 = getelementptr inbounds i32, ptr %15, i64 %50
  %52 = load i32, ptr %51, align 4
  %53 = add nsw i32 %52, 1
  %54 = sext i32 %53 to i64
  %55 = add nsw i64 %.02, %54
  %56 = add nuw nsw i32 %.01, 1
  br label %47, !llvm.loop !5

57:                                               ; preds = %47
  %58 = load ptr, ptr @__stderrp, align 8
  %59 = add nsw i64 %.4, %.02
  %60 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %58, ptr noundef nonnull @.str.8, i64 noundef %59) #5
  %61 = fsub double %45, %16
  %62 = fdiv double %61, 1.000000e+06
  %63 = fsub double %46, %17
  %64 = fdiv double %63, 1.000000e+06
  %65 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.9, ptr noundef %10, i32 noundef %13, double noundef %62, double noundef %64) #5
  br label %66

66:                                               ; preds = %57, %41, %4
  %.0 = phi i32 [ 2, %4 ], [ 2, %41 ], [ 0, %57 ]
  ret i32 %.0
}

declare i32 @fprintf(ptr noundef, ptr noundef, ...) #1

declare i32 @atoi(ptr noundef) #1

declare i32 @pthread_set_qos_class_self_np(i32 noundef, i32 noundef) #1

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal void @build_graph() #0 {
  br label %1

1:                                                ; preds = %14, %0
  %.0 = phi i32 [ 0, %0 ], [ %15, %14 ]
  %2 = icmp ult i32 %.0, 262144
  br i1 %2, label %.preheader3, label %.preheader

.preheader3:                                      ; preds = %1
  br label %3

.preheader:                                       ; preds = %1
  br label %16

3:                                                ; preds = %.preheader3, %5
  %.01 = phi i32 [ %13, %5 ], [ 0, %.preheader3 ]
  %4 = icmp ult i32 %.01, 4
  br i1 %4, label %5, label %14

5:                                                ; preds = %3
  %6 = call i64 @xs()
  %7 = trunc i64 %6 to i32
  %8 = and i32 %7, 262143
  %9 = shl nsw i32 %.0, 2
  %10 = add nuw nsw i32 %9, %.01
  %11 = zext i32 %10 to i64
  %12 = getelementptr inbounds [1048576 x i32], ptr @col, i64 0, i64 %11
  store i32 %8, ptr %12, align 4
  %13 = add nuw nsw i32 %.01, 1
  br label %3, !llvm.loop !7

14:                                               ; preds = %3
  %15 = add nuw nsw i32 %.0, 1
  br label %1, !llvm.loop !8

16:                                               ; preds = %.preheader, %18
  %.02 = phi i32 [ %22, %18 ], [ 0, %.preheader ]
  %17 = icmp ult i32 %.02, 262145
  br i1 %17, label %18, label %23

18:                                               ; preds = %16
  %19 = shl nsw i32 %.02, 2
  %20 = zext i32 %.02 to i64
  %21 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %20
  store i32 %19, ptr %21, align 4
  %22 = add nuw nsw i32 %.02, 1
  br label %16, !llvm.loop !9

23:                                               ; preds = %16
  ret void
}

; Function Attrs: allocsize(0)
declare ptr @malloc(i64 noundef) #2

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal double @cpu_now() #0 {
  %1 = alloca %struct.timespec, align 8
  %2 = call i32 @clock_gettime(i32 noundef 12, ptr noundef nonnull %1) #5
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
  %2 = call i32 @clock_gettime(i32 noundef 6, ptr noundef nonnull %1) #5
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
define internal i64 @bfs_naive(i32 noundef %0, ptr noundef %1) #0 {
  br label %3

3:                                                ; preds = %5, %2
  %.03 = phi i32 [ 0, %2 ], [ %8, %5 ]
  %4 = icmp ult i32 %.03, 262144
  br i1 %4, label %5, label %9

5:                                                ; preds = %3
  %6 = zext i32 %.03 to i64
  %7 = getelementptr inbounds i32, ptr %1, i64 %6
  store i32 -1, ptr %7, align 4
  %8 = add nuw nsw i32 %.03, 1
  br label %3, !llvm.loop !10

9:                                                ; preds = %3
  %10 = call dereferenceable_or_null(1048576) ptr @malloc(i64 noundef 1048576) #6
  %11 = call dereferenceable_or_null(1048576) ptr @malloc(i64 noundef 1048576) #6
  store i32 %0, ptr %10, align 4
  %12 = sext i32 %0 to i64
  %13 = getelementptr inbounds i32, ptr %1, i64 %12
  store i32 0, ptr %13, align 4
  br label %14

.loopexit:                                        ; preds = %17
  br label %14, !llvm.loop !11

14:                                               ; preds = %.loopexit, %9
  %.010 = phi i32 [ 0, %9 ], [ %16, %.loopexit ]
  %.06 = phi i32 [ 1, %9 ], [ %.07, %.loopexit ]
  %.05 = phi ptr [ %11, %9 ], [ %.04, %.loopexit ]
  %.04 = phi ptr [ %10, %9 ], [ %.05, %.loopexit ]
  %.02 = phi i64 [ 0, %9 ], [ %.1, %.loopexit ]
  %.not = icmp eq i32 %.06, 0
  br i1 %.not, label %52, label %15

15:                                               ; preds = %14
  %16 = add nuw nsw i32 %.010, 1
  br label %17

17:                                               ; preds = %50, %15
  %.07 = phi i32 [ 0, %15 ], [ %.18, %50 ]
  %.1 = phi i64 [ %.02, %15 ], [ %.2, %50 ]
  %.01 = phi i32 [ 0, %15 ], [ %51, %50 ]
  %18 = icmp slt i32 %.01, %.06
  br i1 %18, label %19, label %.loopexit

19:                                               ; preds = %17
  %20 = zext i32 %.01 to i64
  %21 = getelementptr inbounds i32, ptr %.04, i64 %20
  %22 = load i32, ptr %21, align 4
  %23 = sext i32 %22 to i64
  %24 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %23
  %25 = load i32, ptr %24, align 4
  %26 = add nsw i32 %22, 1
  %27 = sext i32 %26 to i64
  %28 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %27
  %29 = load i32, ptr %28, align 4
  br label %30

30:                                               ; preds = %48, %19
  %.18 = phi i32 [ %.07, %19 ], [ %.29, %48 ]
  %.2 = phi i64 [ %.1, %19 ], [ %.3, %48 ]
  %.0 = phi i32 [ %25, %19 ], [ %49, %48 ]
  %31 = icmp slt i32 %.0, %29
  br i1 %31, label %32, label %50

32:                                               ; preds = %30
  %33 = sext i32 %.0 to i64
  %34 = getelementptr inbounds [1048576 x i32], ptr @col, i64 0, i64 %33
  %35 = load i32, ptr %34, align 4
  %36 = sext i32 %35 to i64
  %37 = getelementptr inbounds i32, ptr %1, i64 %36
  %38 = load i32, ptr %37, align 4
  %39 = icmp eq i32 %38, -1
  br i1 %39, label %40, label %48

40:                                               ; preds = %32
  %41 = sext i32 %35 to i64
  %42 = getelementptr inbounds i32, ptr %1, i64 %41
  store i32 %16, ptr %42, align 4
  %43 = add nsw i32 %.18, 1
  %44 = sext i32 %.18 to i64
  %45 = getelementptr inbounds i32, ptr %.05, i64 %44
  store i32 %35, ptr %45, align 4
  %46 = sext i32 %35 to i64
  %47 = add nsw i64 %.2, %46
  br label %48

48:                                               ; preds = %32, %40
  %.29 = phi i32 [ %43, %40 ], [ %.18, %32 ]
  %.3 = phi i64 [ %47, %40 ], [ %.2, %32 ]
  %49 = add nsw i32 %.0, 1
  br label %30, !llvm.loop !12

50:                                               ; preds = %30
  %51 = add nuw nsw i32 %.01, 1
  br label %17, !llvm.loop !13

52:                                               ; preds = %14
  call void @free(ptr noundef %.04) #5
  call void @free(ptr noundef %.05) #5
  ret i64 %.02
}

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal i64 @bfs_pf(i32 noundef %0, ptr noundef %1) #0 {
  br label %3

3:                                                ; preds = %5, %2
  %.03 = phi i32 [ 0, %2 ], [ %8, %5 ]
  %4 = icmp ult i32 %.03, 262144
  br i1 %4, label %5, label %9

5:                                                ; preds = %3
  %6 = zext i32 %.03 to i64
  %7 = getelementptr inbounds i32, ptr %1, i64 %6
  store i32 -1, ptr %7, align 4
  %8 = add nuw nsw i32 %.03, 1
  br label %3, !llvm.loop !14

9:                                                ; preds = %3
  %10 = call dereferenceable_or_null(1048576) ptr @malloc(i64 noundef 1048576) #6
  %11 = call dereferenceable_or_null(1048576) ptr @malloc(i64 noundef 1048576) #6
  store i32 %0, ptr %10, align 4
  %12 = sext i32 %0 to i64
  %13 = getelementptr inbounds i32, ptr %1, i64 %12
  store i32 0, ptr %13, align 4
  br label %14

.loopexit:                                        ; preds = %17
  br label %14, !llvm.loop !15

14:                                               ; preds = %.loopexit, %9
  %.010 = phi i32 [ 0, %9 ], [ %16, %.loopexit ]
  %.06 = phi i32 [ 1, %9 ], [ %.07, %.loopexit ]
  %.05 = phi ptr [ %11, %9 ], [ %.04, %.loopexit ]
  %.04 = phi ptr [ %10, %9 ], [ %.05, %.loopexit ]
  %.02 = phi i64 [ 0, %9 ], [ %.1, %.loopexit ]
  %.not = icmp eq i32 %.06, 0
  br i1 %.not, label %68, label %15

15:                                               ; preds = %14
  %16 = add nuw nsw i32 %.010, 1
  br label %17

17:                                               ; preds = %66, %15
  %.07 = phi i32 [ 0, %15 ], [ %.18, %66 ]
  %.1 = phi i64 [ %.02, %15 ], [ %.2, %66 ]
  %.01 = phi i32 [ 0, %15 ], [ %67, %66 ]
  %18 = icmp slt i32 %.01, %.06
  br i1 %18, label %19, label %.loopexit

19:                                               ; preds = %17
  %20 = zext i32 %.01 to i64
  %21 = getelementptr inbounds i32, ptr %.04, i64 %20
  %22 = load i32, ptr %21, align 4
  %23 = sext i32 %22 to i64
  %24 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %23
  %25 = load i32, ptr %24, align 4
  %26 = add nuw nsw i32 %.01, 4
  %27 = icmp slt i32 %26, %.06
  br i1 %27, label %28, label %38

28:                                               ; preds = %19
  %29 = add nuw nsw i32 %.01, 4
  %30 = zext i32 %29 to i64
  %31 = getelementptr inbounds i32, ptr %.04, i64 %30
  %32 = load i32, ptr %31, align 4
  %33 = sext i32 %32 to i64
  %34 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %33
  %35 = load i32, ptr %34, align 4
  %36 = sext i32 %35 to i64
  %37 = getelementptr inbounds [1048576 x i32], ptr @col, i64 0, i64 %36
  call void @llvm.prefetch.p0(ptr nonnull %37, i32 0, i32 3, i32 1)
  br label %38

38:                                               ; preds = %28, %19
  br label %39

39:                                               ; preds = %64, %38
  %.18 = phi i32 [ %.07, %38 ], [ %.29, %64 ]
  %.2 = phi i64 [ %.1, %38 ], [ %.3, %64 ]
  %.0 = phi i32 [ %25, %38 ], [ %65, %64 ]
  %40 = zext i32 %.01 to i64
  %41 = getelementptr inbounds i32, ptr %.04, i64 %40
  %42 = load i32, ptr %41, align 4
  %43 = add nsw i32 %42, 1
  %44 = sext i32 %43 to i64
  %45 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %44
  %46 = load i32, ptr %45, align 4
  %47 = icmp slt i32 %.0, %46
  br i1 %47, label %48, label %66

48:                                               ; preds = %39
  %49 = sext i32 %.0 to i64
  %50 = getelementptr inbounds [1048576 x i32], ptr @col, i64 0, i64 %49
  %51 = load i32, ptr %50, align 4
  %52 = sext i32 %51 to i64
  %53 = getelementptr inbounds i32, ptr %1, i64 %52
  %54 = load i32, ptr %53, align 4
  %55 = icmp eq i32 %54, -1
  br i1 %55, label %56, label %64

56:                                               ; preds = %48
  %57 = sext i32 %51 to i64
  %58 = getelementptr inbounds i32, ptr %1, i64 %57
  store i32 %16, ptr %58, align 4
  %59 = add nsw i32 %.18, 1
  %60 = sext i32 %.18 to i64
  %61 = getelementptr inbounds i32, ptr %.05, i64 %60
  store i32 %51, ptr %61, align 4
  %62 = sext i32 %51 to i64
  %63 = add nsw i64 %.2, %62
  br label %64

64:                                               ; preds = %48, %56
  %.29 = phi i32 [ %59, %56 ], [ %.18, %48 ]
  %.3 = phi i64 [ %63, %56 ], [ %.2, %48 ]
  %65 = add nsw i32 %.0, 1
  br label %39, !llvm.loop !16

66:                                               ; preds = %39
  %67 = add nuw nsw i32 %.01, 1
  br label %17, !llvm.loop !17

68:                                               ; preds = %14
  call void @free(ptr noundef %.04) #5
  call void @free(ptr noundef %.05) #5
  ret i64 %.02
}

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal i64 @bfs_batch(i32 noundef %0, ptr noundef %1, i32 noundef %2) #0 {
  %4 = alloca [16 x i32], align 4
  %5 = alloca [16 x i32], align 4
  %6 = alloca [16 x i32], align 4
  br label %7

7:                                                ; preds = %9, %3
  %.04 = phi i32 [ 0, %3 ], [ %12, %9 ]
  %8 = icmp ult i32 %.04, 262144
  br i1 %8, label %9, label %13

9:                                                ; preds = %7
  %10 = zext i32 %.04 to i64
  %11 = getelementptr inbounds i32, ptr %1, i64 %10
  store i32 -1, ptr %11, align 4
  %12 = add nuw nsw i32 %.04, 1
  br label %7, !llvm.loop !18

13:                                               ; preds = %7
  %14 = call dereferenceable_or_null(1048576) ptr @malloc(i64 noundef 1048576) #6
  %15 = call dereferenceable_or_null(1048576) ptr @malloc(i64 noundef 1048576) #6
  store i32 %0, ptr %14, align 4
  %16 = sext i32 %0 to i64
  %17 = getelementptr inbounds i32, ptr %1, i64 %16
  store i32 0, ptr %17, align 4
  br label %18

.loopexit:                                        ; preds = %83
  br label %18, !llvm.loop !19

18:                                               ; preds = %.loopexit, %13
  %.015 = phi i32 [ 0, %13 ], [ %20, %.loopexit ]
  %.07 = phi i32 [ 1, %13 ], [ %.412, %.loopexit ]
  %.06 = phi ptr [ %15, %13 ], [ %.05, %.loopexit ]
  %.05 = phi ptr [ %14, %13 ], [ %.06, %.loopexit ]
  %.03 = phi i64 [ 0, %13 ], [ %.5, %.loopexit ]
  %.not = icmp eq i32 %.07, 0
  br i1 %.not, label %118, label %19

19:                                               ; preds = %18
  %20 = add nuw nsw i32 %.015, 1
  br label %21

21:                                               ; preds = %81, %19
  %.016 = phi i32 [ 0, %19 ], [ %82, %81 ]
  %.08 = phi i32 [ 0, %19 ], [ %.19, %81 ]
  %.1 = phi i64 [ %.03, %19 ], [ %.2, %81 ]
  %22 = add nsw i32 %.016, %2
  %.not19 = icmp sgt i32 %22, %.07
  br i1 %.not19, label %.preheader21, label %.preheader20

.preheader21:                                     ; preds = %21
  br label %83

.preheader20:                                     ; preds = %21
  br label %23

23:                                               ; preds = %.preheader20, %25
  %.018 = phi i32 [ %49, %25 ], [ 0, %.preheader20 ]
  %24 = icmp slt i32 %.018, %2
  br i1 %24, label %25, label %.preheader

.preheader:                                       ; preds = %23
  br label %50

25:                                               ; preds = %23
  %26 = add nsw i32 %.016, %.018
  %27 = sext i32 %26 to i64
  %28 = getelementptr inbounds i32, ptr %.05, i64 %27
  %29 = load i32, ptr %28, align 4
  %30 = zext i32 %.018 to i64
  %31 = getelementptr inbounds [16 x i32], ptr %4, i64 0, i64 %30
  store i32 %29, ptr %31, align 4
  %32 = zext i32 %.018 to i64
  %33 = getelementptr inbounds [16 x i32], ptr %4, i64 0, i64 %32
  %34 = load i32, ptr %33, align 4
  %35 = sext i32 %34 to i64
  %36 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %35
  %37 = load i32, ptr %36, align 4
  %38 = zext i32 %.018 to i64
  %39 = getelementptr inbounds [16 x i32], ptr %5, i64 0, i64 %38
  store i32 %37, ptr %39, align 4
  %40 = zext i32 %.018 to i64
  %41 = getelementptr inbounds [16 x i32], ptr %4, i64 0, i64 %40
  %42 = load i32, ptr %41, align 4
  %43 = add nsw i32 %42, 1
  %44 = sext i32 %43 to i64
  %45 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %44
  %46 = load i32, ptr %45, align 4
  %47 = zext i32 %.018 to i64
  %48 = getelementptr inbounds [16 x i32], ptr %6, i64 0, i64 %47
  store i32 %46, ptr %48, align 4
  %49 = add nuw nsw i32 %.018, 1
  br label %23, !llvm.loop !20

50:                                               ; preds = %.preheader, %79
  %.19 = phi i32 [ %.210, %79 ], [ %.08, %.preheader ]
  %.2 = phi i64 [ %.3, %79 ], [ %.1, %.preheader ]
  %.02 = phi i32 [ %80, %79 ], [ 0, %.preheader ]
  %51 = icmp slt i32 %.02, %2
  br i1 %51, label %52, label %81

52:                                               ; preds = %50
  %53 = zext i32 %.02 to i64
  %54 = getelementptr inbounds [16 x i32], ptr %5, i64 0, i64 %53
  %55 = load i32, ptr %54, align 4
  br label %56

56:                                               ; preds = %77, %52
  %.210 = phi i32 [ %.19, %52 ], [ %.311, %77 ]
  %.3 = phi i64 [ %.2, %52 ], [ %.4, %77 ]
  %.01 = phi i32 [ %55, %52 ], [ %78, %77 ]
  %57 = zext i32 %.02 to i64
  %58 = getelementptr inbounds [16 x i32], ptr %6, i64 0, i64 %57
  %59 = load i32, ptr %58, align 4
  %60 = icmp slt i32 %.01, %59
  br i1 %60, label %61, label %79

61:                                               ; preds = %56
  %62 = sext i32 %.01 to i64
  %63 = getelementptr inbounds [1048576 x i32], ptr @col, i64 0, i64 %62
  %64 = load i32, ptr %63, align 4
  %65 = sext i32 %64 to i64
  %66 = getelementptr inbounds i32, ptr %1, i64 %65
  %67 = load i32, ptr %66, align 4
  %68 = icmp eq i32 %67, -1
  br i1 %68, label %69, label %77

69:                                               ; preds = %61
  %70 = sext i32 %64 to i64
  %71 = getelementptr inbounds i32, ptr %1, i64 %70
  store i32 %20, ptr %71, align 4
  %72 = add nsw i32 %.210, 1
  %73 = sext i32 %.210 to i64
  %74 = getelementptr inbounds i32, ptr %.06, i64 %73
  store i32 %64, ptr %74, align 4
  %75 = sext i32 %64 to i64
  %76 = add nsw i64 %.3, %75
  br label %77

77:                                               ; preds = %61, %69
  %.311 = phi i32 [ %72, %69 ], [ %.210, %61 ]
  %.4 = phi i64 [ %76, %69 ], [ %.3, %61 ]
  %78 = add nsw i32 %.01, 1
  br label %56, !llvm.loop !21

79:                                               ; preds = %56
  %80 = add nuw nsw i32 %.02, 1
  br label %50, !llvm.loop !22

81:                                               ; preds = %50
  %82 = add nsw i32 %.016, %2
  br label %21, !llvm.loop !23

83:                                               ; preds = %.preheader21, %116
  %.117 = phi i32 [ %117, %116 ], [ %.016, %.preheader21 ]
  %.412 = phi i32 [ %.513, %116 ], [ %.08, %.preheader21 ]
  %.5 = phi i64 [ %.6, %116 ], [ %.1, %.preheader21 ]
  %84 = icmp slt i32 %.117, %.07
  br i1 %84, label %85, label %.loopexit

85:                                               ; preds = %83
  %86 = sext i32 %.117 to i64
  %87 = getelementptr inbounds i32, ptr %.05, i64 %86
  %88 = load i32, ptr %87, align 4
  %89 = sext i32 %88 to i64
  %90 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %89
  %91 = load i32, ptr %90, align 4
  %92 = add nsw i32 %88, 1
  %93 = sext i32 %92 to i64
  %94 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %93
  %95 = load i32, ptr %94, align 4
  br label %96

96:                                               ; preds = %114, %85
  %.513 = phi i32 [ %.412, %85 ], [ %.614, %114 ]
  %.6 = phi i64 [ %.5, %85 ], [ %.7, %114 ]
  %.0 = phi i32 [ %91, %85 ], [ %115, %114 ]
  %97 = icmp slt i32 %.0, %95
  br i1 %97, label %98, label %116

98:                                               ; preds = %96
  %99 = sext i32 %.0 to i64
  %100 = getelementptr inbounds [1048576 x i32], ptr @col, i64 0, i64 %99
  %101 = load i32, ptr %100, align 4
  %102 = sext i32 %101 to i64
  %103 = getelementptr inbounds i32, ptr %1, i64 %102
  %104 = load i32, ptr %103, align 4
  %105 = icmp eq i32 %104, -1
  br i1 %105, label %106, label %114

106:                                              ; preds = %98
  %107 = sext i32 %101 to i64
  %108 = getelementptr inbounds i32, ptr %1, i64 %107
  store i32 %20, ptr %108, align 4
  %109 = add nsw i32 %.513, 1
  %110 = sext i32 %.513 to i64
  %111 = getelementptr inbounds i32, ptr %.06, i64 %110
  store i32 %101, ptr %111, align 4
  %112 = sext i32 %101 to i64
  %113 = add nsw i64 %.6, %112
  br label %114

114:                                              ; preds = %98, %106
  %.614 = phi i32 [ %109, %106 ], [ %.513, %98 ]
  %.7 = phi i64 [ %113, %106 ], [ %.6, %98 ]
  %115 = add nsw i32 %.0, 1
  br label %96, !llvm.loop !24

116:                                              ; preds = %96
  %117 = add nsw i32 %.117, 1
  br label %83, !llvm.loop !25

118:                                              ; preds = %18
  call void @free(ptr noundef %.05) #5
  call void @free(ptr noundef %.06) #5
  ret i64 %.03
}

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal i64 @bfs_gather(i32 noundef %0, ptr noundef %1, i32 noundef %2) #0 {
  br label %4

4:                                                ; preds = %6, %3
  %.04 = phi i32 [ 0, %3 ], [ %9, %6 ]
  %5 = icmp ult i32 %.04, 262144
  br i1 %5, label %6, label %10

6:                                                ; preds = %4
  %7 = zext i32 %.04 to i64
  %8 = getelementptr inbounds i32, ptr %1, i64 %7
  store i32 -1, ptr %8, align 4
  %9 = add nuw nsw i32 %.04, 1
  br label %4, !llvm.loop !26

10:                                               ; preds = %4
  %11 = call dereferenceable_or_null(1048576) ptr @malloc(i64 noundef 1048576) #6
  %12 = call dereferenceable_or_null(1048576) ptr @malloc(i64 noundef 1048576) #6
  store i32 %0, ptr %11, align 4
  %13 = sext i32 %0 to i64
  %14 = getelementptr inbounds i32, ptr %1, i64 %13
  store i32 0, ptr %14, align 4
  br label %15

.loopexit:                                        ; preds = %286
  br label %15, !llvm.loop !27

15:                                               ; preds = %.loopexit, %10
  %.015 = phi i32 [ 0, %10 ], [ %17, %.loopexit ]
  %.07 = phi i32 [ 1, %10 ], [ %.412, %.loopexit ]
  %.06 = phi ptr [ %12, %10 ], [ %.05, %.loopexit ]
  %.05 = phi ptr [ %11, %10 ], [ %.06, %.loopexit ]
  %.03 = phi i64 [ 0, %10 ], [ %.5, %.loopexit ]
  %.not = icmp eq i32 %.07, 0
  br i1 %.not, label %321, label %16

16:                                               ; preds = %15
  %17 = add nuw nsw i32 %.015, 1
  br label %18

18:                                               ; preds = %284, %16
  %.016 = phi i32 [ 0, %16 ], [ %285, %284 ]
  %.08 = phi i32 [ 0, %16 ], [ %.19, %284 ]
  %.1 = phi i64 [ %.03, %16 ], [ %.2, %284 ]
  %19 = add nsw i32 %.016, %2
  %.not20 = icmp sgt i32 %19, %.07
  br i1 %.not20, label %.preheader22, label %.preheader21

.preheader22:                                     ; preds = %18
  br label %286

.preheader21:                                     ; preds = %18
  br label %bdl.o2header

bdl.o2header:                                     ; preds = %.preheader21, %bdl.exit
  %bdl.i2 = phi i32 [ 0, %.preheader21 ], [ %bdl.i2.next, %bdl.exit ]
  %bdl.iK = add i32 %bdl.i2, 16
  %bdl.canbatch = icmp sle i32 %bdl.iK, %2
  br i1 %bdl.canbatch, label %bdl.o2body, label %bdl.o2totail

bdl.o2totail:                                     ; preds = %bdl.o2header
  br label %228

bdl.o2body:                                       ; preds = %bdl.o2header
  %bdl.i0 = add i32 %bdl.i2, 0
  %bdl.i1 = add i32 %bdl.i2, 1
  %bdl.i223 = add i32 %bdl.i2, 2
  %bdl.i3 = add i32 %bdl.i2, 3
  %bdl.i4 = add i32 %bdl.i2, 4
  %bdl.i5 = add i32 %bdl.i2, 5
  %bdl.i6 = add i32 %bdl.i2, 6
  %bdl.i7 = add i32 %bdl.i2, 7
  %bdl.i8 = add i32 %bdl.i2, 8
  %bdl.i9 = add i32 %bdl.i2, 9
  %bdl.i10 = add i32 %bdl.i2, 10
  %bdl.i11 = add i32 %bdl.i2, 11
  %bdl.i12 = add i32 %bdl.i2, 12
  %bdl.i13 = add i32 %bdl.i2, 13
  %bdl.i14 = add i32 %bdl.i2, 14
  %bdl.i15 = add i32 %bdl.i2, 15
  %20 = add nsw i32 %.016, %bdl.i0
  %21 = sext i32 %20 to i64
  %22 = getelementptr inbounds i32, ptr %.05, i64 %21
  %23 = load i32, ptr %22, align 4
  %24 = sext i32 %23 to i64
  %25 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %24
  %26 = load i32, ptr %25, align 4
  %27 = add nsw i32 %23, 1
  %28 = sext i32 %27 to i64
  %29 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %28
  %30 = load i32, ptr %29, align 4
  %31 = add nsw i32 %.016, %bdl.i1
  %32 = sext i32 %31 to i64
  %33 = getelementptr inbounds i32, ptr %.05, i64 %32
  %34 = load i32, ptr %33, align 4
  %35 = sext i32 %34 to i64
  %36 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %35
  %37 = load i32, ptr %36, align 4
  %38 = add nsw i32 %34, 1
  %39 = sext i32 %38 to i64
  %40 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %39
  %41 = load i32, ptr %40, align 4
  %42 = add nsw i32 %.016, %bdl.i223
  %43 = sext i32 %42 to i64
  %44 = getelementptr inbounds i32, ptr %.05, i64 %43
  %45 = load i32, ptr %44, align 4
  %46 = sext i32 %45 to i64
  %47 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %46
  %48 = load i32, ptr %47, align 4
  %49 = add nsw i32 %45, 1
  %50 = sext i32 %49 to i64
  %51 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %50
  %52 = load i32, ptr %51, align 4
  %53 = add nsw i32 %.016, %bdl.i3
  %54 = sext i32 %53 to i64
  %55 = getelementptr inbounds i32, ptr %.05, i64 %54
  %56 = load i32, ptr %55, align 4
  %57 = sext i32 %56 to i64
  %58 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %57
  %59 = load i32, ptr %58, align 4
  %60 = add nsw i32 %56, 1
  %61 = sext i32 %60 to i64
  %62 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %61
  %63 = load i32, ptr %62, align 4
  %64 = add nsw i32 %.016, %bdl.i4
  %65 = sext i32 %64 to i64
  %66 = getelementptr inbounds i32, ptr %.05, i64 %65
  %67 = load i32, ptr %66, align 4
  %68 = sext i32 %67 to i64
  %69 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %68
  %70 = load i32, ptr %69, align 4
  %71 = add nsw i32 %67, 1
  %72 = sext i32 %71 to i64
  %73 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %72
  %74 = load i32, ptr %73, align 4
  %75 = add nsw i32 %.016, %bdl.i5
  %76 = sext i32 %75 to i64
  %77 = getelementptr inbounds i32, ptr %.05, i64 %76
  %78 = load i32, ptr %77, align 4
  %79 = sext i32 %78 to i64
  %80 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %79
  %81 = load i32, ptr %80, align 4
  %82 = add nsw i32 %78, 1
  %83 = sext i32 %82 to i64
  %84 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %83
  %85 = load i32, ptr %84, align 4
  %86 = add nsw i32 %.016, %bdl.i6
  %87 = sext i32 %86 to i64
  %88 = getelementptr inbounds i32, ptr %.05, i64 %87
  %89 = load i32, ptr %88, align 4
  %90 = sext i32 %89 to i64
  %91 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %90
  %92 = load i32, ptr %91, align 4
  %93 = add nsw i32 %89, 1
  %94 = sext i32 %93 to i64
  %95 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %94
  %96 = load i32, ptr %95, align 4
  %97 = add nsw i32 %.016, %bdl.i7
  %98 = sext i32 %97 to i64
  %99 = getelementptr inbounds i32, ptr %.05, i64 %98
  %100 = load i32, ptr %99, align 4
  %101 = sext i32 %100 to i64
  %102 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %101
  %103 = load i32, ptr %102, align 4
  %104 = add nsw i32 %100, 1
  %105 = sext i32 %104 to i64
  %106 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %105
  %107 = load i32, ptr %106, align 4
  %108 = add nsw i32 %.016, %bdl.i8
  %109 = sext i32 %108 to i64
  %110 = getelementptr inbounds i32, ptr %.05, i64 %109
  %111 = load i32, ptr %110, align 4
  %112 = sext i32 %111 to i64
  %113 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %112
  %114 = load i32, ptr %113, align 4
  %115 = add nsw i32 %111, 1
  %116 = sext i32 %115 to i64
  %117 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %116
  %118 = load i32, ptr %117, align 4
  %119 = add nsw i32 %.016, %bdl.i9
  %120 = sext i32 %119 to i64
  %121 = getelementptr inbounds i32, ptr %.05, i64 %120
  %122 = load i32, ptr %121, align 4
  %123 = sext i32 %122 to i64
  %124 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %123
  %125 = load i32, ptr %124, align 4
  %126 = add nsw i32 %122, 1
  %127 = sext i32 %126 to i64
  %128 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %127
  %129 = load i32, ptr %128, align 4
  %130 = add nsw i32 %.016, %bdl.i10
  %131 = sext i32 %130 to i64
  %132 = getelementptr inbounds i32, ptr %.05, i64 %131
  %133 = load i32, ptr %132, align 4
  %134 = sext i32 %133 to i64
  %135 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %134
  %136 = load i32, ptr %135, align 4
  %137 = add nsw i32 %133, 1
  %138 = sext i32 %137 to i64
  %139 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %138
  %140 = load i32, ptr %139, align 4
  %141 = add nsw i32 %.016, %bdl.i11
  %142 = sext i32 %141 to i64
  %143 = getelementptr inbounds i32, ptr %.05, i64 %142
  %144 = load i32, ptr %143, align 4
  %145 = sext i32 %144 to i64
  %146 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %145
  %147 = load i32, ptr %146, align 4
  %148 = add nsw i32 %144, 1
  %149 = sext i32 %148 to i64
  %150 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %149
  %151 = load i32, ptr %150, align 4
  %152 = add nsw i32 %.016, %bdl.i12
  %153 = sext i32 %152 to i64
  %154 = getelementptr inbounds i32, ptr %.05, i64 %153
  %155 = load i32, ptr %154, align 4
  %156 = sext i32 %155 to i64
  %157 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %156
  %158 = load i32, ptr %157, align 4
  %159 = add nsw i32 %155, 1
  %160 = sext i32 %159 to i64
  %161 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %160
  %162 = load i32, ptr %161, align 4
  %163 = add nsw i32 %.016, %bdl.i13
  %164 = sext i32 %163 to i64
  %165 = getelementptr inbounds i32, ptr %.05, i64 %164
  %166 = load i32, ptr %165, align 4
  %167 = sext i32 %166 to i64
  %168 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %167
  %169 = load i32, ptr %168, align 4
  %170 = add nsw i32 %166, 1
  %171 = sext i32 %170 to i64
  %172 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %171
  %173 = load i32, ptr %172, align 4
  %174 = add nsw i32 %.016, %bdl.i14
  %175 = sext i32 %174 to i64
  %176 = getelementptr inbounds i32, ptr %.05, i64 %175
  %177 = load i32, ptr %176, align 4
  %178 = sext i32 %177 to i64
  %179 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %178
  %180 = load i32, ptr %179, align 4
  %181 = add nsw i32 %177, 1
  %182 = sext i32 %181 to i64
  %183 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %182
  %184 = load i32, ptr %183, align 4
  %185 = add nsw i32 %.016, %bdl.i15
  %186 = sext i32 %185 to i64
  %187 = getelementptr inbounds i32, ptr %.05, i64 %186
  %188 = load i32, ptr %187, align 4
  %189 = sext i32 %188 to i64
  %190 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %189
  %191 = load i32, ptr %190, align 4
  %192 = add nsw i32 %188, 1
  %193 = sext i32 %192 to i64
  %194 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %193
  %195 = load i32, ptr %194, align 4
  br label %bdl.header

bdl.header:                                       ; preds = %bdl.lane15.merge, %bdl.o2body
  %.019.l0 = phi i32 [ %26, %bdl.o2body ], [ %.019.n0, %bdl.lane15.merge ]
  %.019.l1 = phi i32 [ %37, %bdl.o2body ], [ %.019.n1, %bdl.lane15.merge ]
  %.019.l2 = phi i32 [ %48, %bdl.o2body ], [ %.019.n2, %bdl.lane15.merge ]
  %.019.l3 = phi i32 [ %59, %bdl.o2body ], [ %.019.n3, %bdl.lane15.merge ]
  %.019.l4 = phi i32 [ %70, %bdl.o2body ], [ %.019.n4, %bdl.lane15.merge ]
  %.019.l5 = phi i32 [ %81, %bdl.o2body ], [ %.019.n5, %bdl.lane15.merge ]
  %.019.l6 = phi i32 [ %92, %bdl.o2body ], [ %.019.n6, %bdl.lane15.merge ]
  %.019.l7 = phi i32 [ %103, %bdl.o2body ], [ %.019.n7, %bdl.lane15.merge ]
  %.019.l8 = phi i32 [ %114, %bdl.o2body ], [ %.019.n8, %bdl.lane15.merge ]
  %.019.l9 = phi i32 [ %125, %bdl.o2body ], [ %.019.n9, %bdl.lane15.merge ]
  %.019.l10 = phi i32 [ %136, %bdl.o2body ], [ %.019.n10, %bdl.lane15.merge ]
  %.019.l11 = phi i32 [ %147, %bdl.o2body ], [ %.019.n11, %bdl.lane15.merge ]
  %.019.l12 = phi i32 [ %158, %bdl.o2body ], [ %.019.n12, %bdl.lane15.merge ]
  %.019.l13 = phi i32 [ %169, %bdl.o2body ], [ %.019.n13, %bdl.lane15.merge ]
  %.019.l14 = phi i32 [ %180, %bdl.o2body ], [ %.019.n14, %bdl.lane15.merge ]
  %.019.l15 = phi i32 [ %191, %bdl.o2body ], [ %.019.n15, %bdl.lane15.merge ]
  br label %bdl.lane0.check

bdl.lane0.check:                                  ; preds = %bdl.header
  %196 = icmp slt i32 %.019.l0, %30
  br i1 %196, label %bdl.lane0.body, label %bdl.lane0.merge

bdl.lane0.body:                                   ; preds = %bdl.lane0.check
  %197 = add nsw i32 %.019.l0, 1
  br label %bdl.lane0.merge

bdl.lane0.merge:                                  ; preds = %bdl.lane0.body, %bdl.lane0.check
  %.019.n0 = phi i32 [ %197, %bdl.lane0.body ], [ %.019.l0, %bdl.lane0.check ]
  br label %bdl.lane1.check

bdl.lane1.check:                                  ; preds = %bdl.lane0.merge
  %198 = icmp slt i32 %.019.l1, %41
  br i1 %198, label %bdl.lane1.body, label %bdl.lane1.merge

bdl.lane1.body:                                   ; preds = %bdl.lane1.check
  %199 = add nsw i32 %.019.l1, 1
  br label %bdl.lane1.merge

bdl.lane1.merge:                                  ; preds = %bdl.lane1.body, %bdl.lane1.check
  %.019.n1 = phi i32 [ %199, %bdl.lane1.body ], [ %.019.l1, %bdl.lane1.check ]
  br label %bdl.lane2.check

bdl.lane2.check:                                  ; preds = %bdl.lane1.merge
  %200 = icmp slt i32 %.019.l2, %52
  br i1 %200, label %bdl.lane2.body, label %bdl.lane2.merge

bdl.lane2.body:                                   ; preds = %bdl.lane2.check
  %201 = add nsw i32 %.019.l2, 1
  br label %bdl.lane2.merge

bdl.lane2.merge:                                  ; preds = %bdl.lane2.body, %bdl.lane2.check
  %.019.n2 = phi i32 [ %201, %bdl.lane2.body ], [ %.019.l2, %bdl.lane2.check ]
  br label %bdl.lane3.check

bdl.lane3.check:                                  ; preds = %bdl.lane2.merge
  %202 = icmp slt i32 %.019.l3, %63
  br i1 %202, label %bdl.lane3.body, label %bdl.lane3.merge

bdl.lane3.body:                                   ; preds = %bdl.lane3.check
  %203 = add nsw i32 %.019.l3, 1
  br label %bdl.lane3.merge

bdl.lane3.merge:                                  ; preds = %bdl.lane3.body, %bdl.lane3.check
  %.019.n3 = phi i32 [ %203, %bdl.lane3.body ], [ %.019.l3, %bdl.lane3.check ]
  br label %bdl.lane4.check

bdl.lane4.check:                                  ; preds = %bdl.lane3.merge
  %204 = icmp slt i32 %.019.l4, %74
  br i1 %204, label %bdl.lane4.body, label %bdl.lane4.merge

bdl.lane4.body:                                   ; preds = %bdl.lane4.check
  %205 = add nsw i32 %.019.l4, 1
  br label %bdl.lane4.merge

bdl.lane4.merge:                                  ; preds = %bdl.lane4.body, %bdl.lane4.check
  %.019.n4 = phi i32 [ %205, %bdl.lane4.body ], [ %.019.l4, %bdl.lane4.check ]
  br label %bdl.lane5.check

bdl.lane5.check:                                  ; preds = %bdl.lane4.merge
  %206 = icmp slt i32 %.019.l5, %85
  br i1 %206, label %bdl.lane5.body, label %bdl.lane5.merge

bdl.lane5.body:                                   ; preds = %bdl.lane5.check
  %207 = add nsw i32 %.019.l5, 1
  br label %bdl.lane5.merge

bdl.lane5.merge:                                  ; preds = %bdl.lane5.body, %bdl.lane5.check
  %.019.n5 = phi i32 [ %207, %bdl.lane5.body ], [ %.019.l5, %bdl.lane5.check ]
  br label %bdl.lane6.check

bdl.lane6.check:                                  ; preds = %bdl.lane5.merge
  %208 = icmp slt i32 %.019.l6, %96
  br i1 %208, label %bdl.lane6.body, label %bdl.lane6.merge

bdl.lane6.body:                                   ; preds = %bdl.lane6.check
  %209 = add nsw i32 %.019.l6, 1
  br label %bdl.lane6.merge

bdl.lane6.merge:                                  ; preds = %bdl.lane6.body, %bdl.lane6.check
  %.019.n6 = phi i32 [ %209, %bdl.lane6.body ], [ %.019.l6, %bdl.lane6.check ]
  br label %bdl.lane7.check

bdl.lane7.check:                                  ; preds = %bdl.lane6.merge
  %210 = icmp slt i32 %.019.l7, %107
  br i1 %210, label %bdl.lane7.body, label %bdl.lane7.merge

bdl.lane7.body:                                   ; preds = %bdl.lane7.check
  %211 = add nsw i32 %.019.l7, 1
  br label %bdl.lane7.merge

bdl.lane7.merge:                                  ; preds = %bdl.lane7.body, %bdl.lane7.check
  %.019.n7 = phi i32 [ %211, %bdl.lane7.body ], [ %.019.l7, %bdl.lane7.check ]
  br label %bdl.lane8.check

bdl.lane8.check:                                  ; preds = %bdl.lane7.merge
  %212 = icmp slt i32 %.019.l8, %118
  br i1 %212, label %bdl.lane8.body, label %bdl.lane8.merge

bdl.lane8.body:                                   ; preds = %bdl.lane8.check
  %213 = add nsw i32 %.019.l8, 1
  br label %bdl.lane8.merge

bdl.lane8.merge:                                  ; preds = %bdl.lane8.body, %bdl.lane8.check
  %.019.n8 = phi i32 [ %213, %bdl.lane8.body ], [ %.019.l8, %bdl.lane8.check ]
  br label %bdl.lane9.check

bdl.lane9.check:                                  ; preds = %bdl.lane8.merge
  %214 = icmp slt i32 %.019.l9, %129
  br i1 %214, label %bdl.lane9.body, label %bdl.lane9.merge

bdl.lane9.body:                                   ; preds = %bdl.lane9.check
  %215 = add nsw i32 %.019.l9, 1
  br label %bdl.lane9.merge

bdl.lane9.merge:                                  ; preds = %bdl.lane9.body, %bdl.lane9.check
  %.019.n9 = phi i32 [ %215, %bdl.lane9.body ], [ %.019.l9, %bdl.lane9.check ]
  br label %bdl.lane10.check

bdl.lane10.check:                                 ; preds = %bdl.lane9.merge
  %216 = icmp slt i32 %.019.l10, %140
  br i1 %216, label %bdl.lane10.body, label %bdl.lane10.merge

bdl.lane10.body:                                  ; preds = %bdl.lane10.check
  %217 = add nsw i32 %.019.l10, 1
  br label %bdl.lane10.merge

bdl.lane10.merge:                                 ; preds = %bdl.lane10.body, %bdl.lane10.check
  %.019.n10 = phi i32 [ %217, %bdl.lane10.body ], [ %.019.l10, %bdl.lane10.check ]
  br label %bdl.lane11.check

bdl.lane11.check:                                 ; preds = %bdl.lane10.merge
  %218 = icmp slt i32 %.019.l11, %151
  br i1 %218, label %bdl.lane11.body, label %bdl.lane11.merge

bdl.lane11.body:                                  ; preds = %bdl.lane11.check
  %219 = add nsw i32 %.019.l11, 1
  br label %bdl.lane11.merge

bdl.lane11.merge:                                 ; preds = %bdl.lane11.body, %bdl.lane11.check
  %.019.n11 = phi i32 [ %219, %bdl.lane11.body ], [ %.019.l11, %bdl.lane11.check ]
  br label %bdl.lane12.check

bdl.lane12.check:                                 ; preds = %bdl.lane11.merge
  %220 = icmp slt i32 %.019.l12, %162
  br i1 %220, label %bdl.lane12.body, label %bdl.lane12.merge

bdl.lane12.body:                                  ; preds = %bdl.lane12.check
  %221 = add nsw i32 %.019.l12, 1
  br label %bdl.lane12.merge

bdl.lane12.merge:                                 ; preds = %bdl.lane12.body, %bdl.lane12.check
  %.019.n12 = phi i32 [ %221, %bdl.lane12.body ], [ %.019.l12, %bdl.lane12.check ]
  br label %bdl.lane13.check

bdl.lane13.check:                                 ; preds = %bdl.lane12.merge
  %222 = icmp slt i32 %.019.l13, %173
  br i1 %222, label %bdl.lane13.body, label %bdl.lane13.merge

bdl.lane13.body:                                  ; preds = %bdl.lane13.check
  %223 = add nsw i32 %.019.l13, 1
  br label %bdl.lane13.merge

bdl.lane13.merge:                                 ; preds = %bdl.lane13.body, %bdl.lane13.check
  %.019.n13 = phi i32 [ %223, %bdl.lane13.body ], [ %.019.l13, %bdl.lane13.check ]
  br label %bdl.lane14.check

bdl.lane14.check:                                 ; preds = %bdl.lane13.merge
  %224 = icmp slt i32 %.019.l14, %184
  br i1 %224, label %bdl.lane14.body, label %bdl.lane14.merge

bdl.lane14.body:                                  ; preds = %bdl.lane14.check
  %225 = add nsw i32 %.019.l14, 1
  br label %bdl.lane14.merge

bdl.lane14.merge:                                 ; preds = %bdl.lane14.body, %bdl.lane14.check
  %.019.n14 = phi i32 [ %225, %bdl.lane14.body ], [ %.019.l14, %bdl.lane14.check ]
  br label %bdl.lane15.check

bdl.lane15.check:                                 ; preds = %bdl.lane14.merge
  %226 = icmp slt i32 %.019.l15, %195
  br i1 %226, label %bdl.lane15.body, label %bdl.lane15.merge

bdl.lane15.body:                                  ; preds = %bdl.lane15.check
  %227 = add nsw i32 %.019.l15, 1
  br label %bdl.lane15.merge

bdl.lane15.merge:                                 ; preds = %bdl.lane15.body, %bdl.lane15.check
  %.019.n15 = phi i32 [ %227, %bdl.lane15.body ], [ %.019.l15, %bdl.lane15.check ]
  %bdl.any1 = or i1 %196, %198
  %bdl.any2 = or i1 %bdl.any1, %200
  %bdl.any3 = or i1 %bdl.any2, %202
  %bdl.any4 = or i1 %bdl.any3, %204
  %bdl.any5 = or i1 %bdl.any4, %206
  %bdl.any6 = or i1 %bdl.any5, %208
  %bdl.any7 = or i1 %bdl.any6, %210
  %bdl.any8 = or i1 %bdl.any7, %212
  %bdl.any9 = or i1 %bdl.any8, %214
  %bdl.any10 = or i1 %bdl.any9, %216
  %bdl.any11 = or i1 %bdl.any10, %218
  %bdl.any12 = or i1 %bdl.any11, %220
  %bdl.any13 = or i1 %bdl.any12, %222
  %bdl.any14 = or i1 %bdl.any13, %224
  %bdl.any15 = or i1 %bdl.any14, %226
  br i1 %bdl.any15, label %bdl.header, label %bdl.exit

bdl.exit:                                         ; preds = %bdl.lane15.merge
  %bdl.i2.next = add i32 %bdl.i2, 16
  br label %bdl.o2header

228:                                              ; preds = %bdl.o2totail, %246
  %.018 = phi i32 [ %247, %246 ], [ %bdl.i2, %bdl.o2totail ]
  %229 = icmp slt i32 %.018, %2
  br i1 %229, label %230, label %.preheader

.preheader:                                       ; preds = %228
  br label %248

230:                                              ; preds = %228
  %231 = add nsw i32 %.016, %.018
  %232 = sext i32 %231 to i64
  %233 = getelementptr inbounds i32, ptr %.05, i64 %232
  %234 = load i32, ptr %233, align 4
  %235 = sext i32 %234 to i64
  %236 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %235
  %237 = load i32, ptr %236, align 4
  %238 = add nsw i32 %234, 1
  %239 = sext i32 %238 to i64
  %240 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %239
  %241 = load i32, ptr %240, align 4
  br label %242

242:                                              ; preds = %244, %230
  %.019 = phi i32 [ %237, %230 ], [ %245, %244 ]
  %243 = icmp slt i32 %.019, %241
  br i1 %243, label %244, label %246

244:                                              ; preds = %242
  %245 = add nsw i32 %.019, 1
  br label %242, !llvm.loop !28

246:                                              ; preds = %242
  %247 = add nuw nsw i32 %.018, 1
  br label %228, !llvm.loop !29

248:                                              ; preds = %.preheader, %282
  %.19 = phi i32 [ %.210, %282 ], [ %.08, %.preheader ]
  %.2 = phi i64 [ %.3, %282 ], [ %.1, %.preheader ]
  %.02 = phi i32 [ %283, %282 ], [ 0, %.preheader ]
  %249 = icmp slt i32 %.02, %2
  br i1 %249, label %250, label %284

250:                                              ; preds = %248
  %251 = add nsw i32 %.016, %.02
  %252 = sext i32 %251 to i64
  %253 = getelementptr inbounds i32, ptr %.05, i64 %252
  %254 = load i32, ptr %253, align 4
  %255 = sext i32 %254 to i64
  %256 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %255
  %257 = load i32, ptr %256, align 4
  %258 = add nsw i32 %254, 1
  %259 = sext i32 %258 to i64
  %260 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %259
  %261 = load i32, ptr %260, align 4
  br label %262

262:                                              ; preds = %280, %250
  %.210 = phi i32 [ %.19, %250 ], [ %.311, %280 ]
  %.3 = phi i64 [ %.2, %250 ], [ %.4, %280 ]
  %.01 = phi i32 [ %257, %250 ], [ %281, %280 ]
  %263 = icmp slt i32 %.01, %261
  br i1 %263, label %264, label %282

264:                                              ; preds = %262
  %265 = sext i32 %.01 to i64
  %266 = getelementptr inbounds [1048576 x i32], ptr @col, i64 0, i64 %265
  %267 = load i32, ptr %266, align 4
  %268 = sext i32 %267 to i64
  %269 = getelementptr inbounds i32, ptr %1, i64 %268
  %270 = load i32, ptr %269, align 4
  %271 = icmp eq i32 %270, -1
  br i1 %271, label %272, label %280

272:                                              ; preds = %264
  %273 = sext i32 %267 to i64
  %274 = getelementptr inbounds i32, ptr %1, i64 %273
  store i32 %17, ptr %274, align 4
  %275 = add nsw i32 %.210, 1
  %276 = sext i32 %.210 to i64
  %277 = getelementptr inbounds i32, ptr %.06, i64 %276
  store i32 %267, ptr %277, align 4
  %278 = sext i32 %267 to i64
  %279 = add nsw i64 %.3, %278
  br label %280

280:                                              ; preds = %264, %272
  %.311 = phi i32 [ %275, %272 ], [ %.210, %264 ]
  %.4 = phi i64 [ %279, %272 ], [ %.3, %264 ]
  %281 = add nsw i32 %.01, 1
  br label %262, !llvm.loop !30

282:                                              ; preds = %262
  %283 = add nuw nsw i32 %.02, 1
  br label %248, !llvm.loop !31

284:                                              ; preds = %248
  %285 = add nsw i32 %.016, %2
  br label %18, !llvm.loop !32

286:                                              ; preds = %.preheader22, %319
  %.117 = phi i32 [ %320, %319 ], [ %.016, %.preheader22 ]
  %.412 = phi i32 [ %.513, %319 ], [ %.08, %.preheader22 ]
  %.5 = phi i64 [ %.6, %319 ], [ %.1, %.preheader22 ]
  %287 = icmp slt i32 %.117, %.07
  br i1 %287, label %288, label %.loopexit

288:                                              ; preds = %286
  %289 = sext i32 %.117 to i64
  %290 = getelementptr inbounds i32, ptr %.05, i64 %289
  %291 = load i32, ptr %290, align 4
  %292 = sext i32 %291 to i64
  %293 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %292
  %294 = load i32, ptr %293, align 4
  %295 = add nsw i32 %291, 1
  %296 = sext i32 %295 to i64
  %297 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %296
  %298 = load i32, ptr %297, align 4
  br label %299

299:                                              ; preds = %317, %288
  %.513 = phi i32 [ %.412, %288 ], [ %.614, %317 ]
  %.6 = phi i64 [ %.5, %288 ], [ %.7, %317 ]
  %.0 = phi i32 [ %294, %288 ], [ %318, %317 ]
  %300 = icmp slt i32 %.0, %298
  br i1 %300, label %301, label %319

301:                                              ; preds = %299
  %302 = sext i32 %.0 to i64
  %303 = getelementptr inbounds [1048576 x i32], ptr @col, i64 0, i64 %302
  %304 = load i32, ptr %303, align 4
  %305 = sext i32 %304 to i64
  %306 = getelementptr inbounds i32, ptr %1, i64 %305
  %307 = load i32, ptr %306, align 4
  %308 = icmp eq i32 %307, -1
  br i1 %308, label %309, label %317

309:                                              ; preds = %301
  %310 = sext i32 %304 to i64
  %311 = getelementptr inbounds i32, ptr %1, i64 %310
  store i32 %17, ptr %311, align 4
  %312 = add nsw i32 %.513, 1
  %313 = sext i32 %.513 to i64
  %314 = getelementptr inbounds i32, ptr %.06, i64 %313
  store i32 %304, ptr %314, align 4
  %315 = sext i32 %304 to i64
  %316 = add nsw i64 %.6, %315
  br label %317

317:                                              ; preds = %301, %309
  %.614 = phi i32 [ %312, %309 ], [ %.513, %301 ]
  %.7 = phi i64 [ %316, %309 ], [ %.6, %301 ]
  %318 = add nsw i32 %.0, 1
  br label %299, !llvm.loop !33

319:                                              ; preds = %299
  %320 = add nsw i32 %.117, 1
  br label %286, !llvm.loop !34

321:                                              ; preds = %15
  call void @free(ptr noundef %.05) #5
  call void @free(ptr noundef %.06) #5
  ret i64 %.03
}

declare i32 @printf(ptr noundef, ...) #1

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

declare i32 @clock_gettime(i32 noundef, ptr noundef) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #3

declare void @free(ptr noundef) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @llvm.prefetch.p0(ptr nocapture readonly, i32 immarg, i32 immarg, i32 immarg) #4

attributes #0 = { noinline nounwind ssp uwtable(sync) "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+complxnum,+crc,+dotprod,+fp-armv8,+fp16fml,+fullfp16,+jsconv,+lse,+neon,+pauth,+ras,+rcpc,+rdm,+sha2,+sha3,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a,+zcm,+zcz" }
attributes #1 = { "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+complxnum,+crc,+dotprod,+fp-armv8,+fp16fml,+fullfp16,+jsconv,+lse,+neon,+pauth,+ras,+rcpc,+rdm,+sha2,+sha3,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a,+zcm,+zcz" }
attributes #2 = { allocsize(0) "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+complxnum,+crc,+dotprod,+fp-armv8,+fp16fml,+fullfp16,+jsconv,+lse,+neon,+pauth,+ras,+rcpc,+rdm,+sha2,+sha3,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a,+zcm,+zcz" }
attributes #3 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite) }
attributes #5 = { nounwind }
attributes #6 = { nounwind allocsize(0) }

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
!20 = distinct !{!20, !6}
!21 = distinct !{!21, !6}
!22 = distinct !{!22, !6}
!23 = distinct !{!23, !6}
!24 = distinct !{!24, !6}
!25 = distinct !{!25, !6}
!26 = distinct !{!26, !6}
!27 = distinct !{!27, !6}
!28 = distinct !{!28, !6}
!29 = distinct !{!29, !6}
!30 = distinct !{!30, !6}
!31 = distinct !{!31, !6}
!32 = distinct !{!32, !6}
!33 = distinct !{!33, !6}
!34 = distinct !{!34, !6}
