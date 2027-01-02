; ModuleID = '/tmp/p8/hashjoin_in.ll'
source_filename = "/Users/nikolassapalidis/single-core-10x-research/experiments/benchmarks/e_bdlgen_hashjoin.c"
target datalayout = "e-m:o-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-n32:64-S128-Fn32"
target triple = "arm64-apple-macosx27.0.0"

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
  %7 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %5, ptr noundef nonnull @.str, ptr noundef %6) #5
  br label %84

8:                                                ; preds = %2
  %9 = getelementptr inbounds ptr, ptr %1, i64 1
  %10 = load ptr, ptr %9, align 8
  %11 = getelementptr inbounds ptr, ptr %1, i64 2
  %12 = load ptr, ptr %11, align 8
  %13 = call i32 @atoi(ptr nocapture noundef %12) #5
  %14 = call i32 @pthread_set_qos_class_self_np(i32 noundef 33, i32 noundef 0) #5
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
  br label %15, !llvm.loop !6

21:                                               ; preds = %.preheader, %23
  %.04 = phi i32 [ %26, %23 ], [ 0, %.preheader ]
  %22 = icmp ult i32 %.04, 2097152
  br i1 %22, label %23, label %27

23:                                               ; preds = %21
  %24 = call i64 @xs()
  %25 = trunc i64 %24 to i32
  call void @insert_key(i32 noundef %25, i32 noundef 1)
  %26 = add nuw nsw i32 %.04, 1
  br label %21, !llvm.loop !8

27:                                               ; preds = %21
  %28 = call dereferenceable_or_null(4194304) ptr @malloc(i64 noundef 4194304) #6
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
  br label %29, !llvm.loop !9

47:                                               ; preds = %29
  %48 = call double @cpu_now()
  %49 = call double @now()
  %50 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %10, ptr noundef nonnull dereferenceable(6) @.str.1) #5
  %.not = icmp eq i32 %50, 0
  br i1 %.not, label %51, label %52

51:                                               ; preds = %47
  call void @probe_naive(ptr noundef %28)
  br label %64

52:                                               ; preds = %47
  %53 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %10, ptr noundef nonnull dereferenceable(4) @.str.2) #5
  %.not6 = icmp eq i32 %53, 0
  br i1 %.not6, label %54, label %55

54:                                               ; preds = %52
  call void @probe_sel(ptr noundef %28)
  br label %64

55:                                               ; preds = %52
  %56 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %10, ptr noundef nonnull dereferenceable(8) @.str.3) #5
  %.not7 = icmp eq i32 %56, 0
  br i1 %.not7, label %57, label %58

57:                                               ; preds = %55
  call void @probe_manual(ptr noundef %28, i32 noundef 8)
  br label %64

58:                                               ; preds = %55
  %59 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %10, ptr noundef nonnull dereferenceable(9) @.str.4) #5
  %.not8 = icmp eq i32 %59, 0
  br i1 %.not8, label %60, label %61

60:                                               ; preds = %58
  call void @probe_manual(ptr noundef %28, i32 noundef 16)
  br label %64

61:                                               ; preds = %58
  %62 = load ptr, ptr @__stderrp, align 8
  %63 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %62, ptr noundef nonnull @.str.5, ptr noundef %10) #5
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
  br label %67, !llvm.loop !10

76:                                               ; preds = %67
  %77 = load ptr, ptr @__stderrp, align 8
  %78 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %77, ptr noundef nonnull @.str.6, i64 noundef %.02) #5
  %79 = fsub double %65, %48
  %80 = fdiv double %79, 1.000000e+06
  %81 = fsub double %66, %49
  %82 = fdiv double %81, 1.000000e+06
  %83 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.7, ptr noundef %10, i32 noundef %13, double noundef %80, double noundef %82) #5
  br label %84

84:                                               ; preds = %76, %61, %4
  %.0 = phi i32 [ 2, %4 ], [ 2, %61 ], [ 0, %76 ]
  ret i32 %.0
}

; Function Attrs: nounwind
declare i32 @fprintf(ptr noundef, ptr noundef, ...) #1

declare i32 @atoi(ptr noundef) #2

declare i32 @pthread_set_qos_class_self_np(i32 noundef, i32 noundef) #2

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
declare ptr @malloc(i64 noundef) #3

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

; Function Attrs: nounwind
declare i32 @strcmp(ptr noundef, ptr noundef) #1

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal void @probe_naive(ptr noundef %0) #0 {
  br label %bdl.o2header

bdl.o2header:                                     ; preds = %1, %bdl.exit
  %bdl.i2 = phi i32 [ 0, %1 ], [ %bdl.i2.next, %bdl.exit ]
  %bdl.iK = add i32 %bdl.i2, 16
  %bdl.canbatch = icmp ule i32 %bdl.iK, 1048576
  br i1 %bdl.canbatch, label %bdl.o2body, label %bdl.o2totail

bdl.o2totail:                                     ; preds = %bdl.o2header
  br label %354

bdl.o2body:                                       ; preds = %bdl.o2header
  %bdl.i0 = add i32 %bdl.i2, 0
  %bdl.i1 = add i32 %bdl.i2, 1
  %bdl.i23 = add i32 %bdl.i2, 2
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
  %58 = zext i32 %bdl.i8 to i64
  %59 = getelementptr inbounds i32, ptr %0, i64 %58
  %60 = load i32, ptr %59, align 4
  %61 = mul i32 %60, 227761
  %62 = and i32 %61, 262143
  %63 = zext i32 %62 to i64
  %64 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %63
  %65 = zext i32 %bdl.i9 to i64
  %66 = getelementptr inbounds i32, ptr %0, i64 %65
  %67 = load i32, ptr %66, align 4
  %68 = mul i32 %67, 227761
  %69 = and i32 %68, 262143
  %70 = zext i32 %69 to i64
  %71 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %70
  %72 = zext i32 %bdl.i10 to i64
  %73 = getelementptr inbounds i32, ptr %0, i64 %72
  %74 = load i32, ptr %73, align 4
  %75 = mul i32 %74, 227761
  %76 = and i32 %75, 262143
  %77 = zext i32 %76 to i64
  %78 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %77
  %79 = zext i32 %bdl.i11 to i64
  %80 = getelementptr inbounds i32, ptr %0, i64 %79
  %81 = load i32, ptr %80, align 4
  %82 = mul i32 %81, 227761
  %83 = and i32 %82, 262143
  %84 = zext i32 %83 to i64
  %85 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %84
  %86 = zext i32 %bdl.i12 to i64
  %87 = getelementptr inbounds i32, ptr %0, i64 %86
  %88 = load i32, ptr %87, align 4
  %89 = mul i32 %88, 227761
  %90 = and i32 %89, 262143
  %91 = zext i32 %90 to i64
  %92 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %91
  %93 = zext i32 %bdl.i13 to i64
  %94 = getelementptr inbounds i32, ptr %0, i64 %93
  %95 = load i32, ptr %94, align 4
  %96 = mul i32 %95, 227761
  %97 = and i32 %96, 262143
  %98 = zext i32 %97 to i64
  %99 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %98
  %100 = zext i32 %bdl.i14 to i64
  %101 = getelementptr inbounds i32, ptr %0, i64 %100
  %102 = load i32, ptr %101, align 4
  %103 = mul i32 %102, 227761
  %104 = and i32 %103, 262143
  %105 = zext i32 %104 to i64
  %106 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %105
  %107 = zext i32 %bdl.i15 to i64
  %108 = getelementptr inbounds i32, ptr %0, i64 %107
  %109 = load i32, ptr %108, align 4
  %110 = mul i32 %109, 227761
  %111 = and i32 %110, 262143
  %112 = zext i32 %111 to i64
  %113 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %112
  br label %bdl.header

bdl.header:                                       ; preds = %bdl.lane15.merge, %bdl.o2body
  %.02.l0 = phi i32 [ 0, %bdl.o2body ], [ %.02.n0, %bdl.lane15.merge ]
  %.02.l1 = phi i32 [ 0, %bdl.o2body ], [ %.02.n1, %bdl.lane15.merge ]
  %.02.l2 = phi i32 [ 0, %bdl.o2body ], [ %.02.n2, %bdl.lane15.merge ]
  %.02.l3 = phi i32 [ 0, %bdl.o2body ], [ %.02.n3, %bdl.lane15.merge ]
  %.02.l4 = phi i32 [ 0, %bdl.o2body ], [ %.02.n4, %bdl.lane15.merge ]
  %.02.l5 = phi i32 [ 0, %bdl.o2body ], [ %.02.n5, %bdl.lane15.merge ]
  %.02.l6 = phi i32 [ 0, %bdl.o2body ], [ %.02.n6, %bdl.lane15.merge ]
  %.02.l7 = phi i32 [ 0, %bdl.o2body ], [ %.02.n7, %bdl.lane15.merge ]
  %.02.l8 = phi i32 [ 0, %bdl.o2body ], [ %.02.n8, %bdl.lane15.merge ]
  %.02.l9 = phi i32 [ 0, %bdl.o2body ], [ %.02.n9, %bdl.lane15.merge ]
  %.02.l10 = phi i32 [ 0, %bdl.o2body ], [ %.02.n10, %bdl.lane15.merge ]
  %.02.l11 = phi i32 [ 0, %bdl.o2body ], [ %.02.n11, %bdl.lane15.merge ]
  %.02.l12 = phi i32 [ 0, %bdl.o2body ], [ %.02.n12, %bdl.lane15.merge ]
  %.02.l13 = phi i32 [ 0, %bdl.o2body ], [ %.02.n13, %bdl.lane15.merge ]
  %.02.l14 = phi i32 [ 0, %bdl.o2body ], [ %.02.n14, %bdl.lane15.merge ]
  %.02.l15 = phi i32 [ 0, %bdl.o2body ], [ %.02.n15, %bdl.lane15.merge ]
  %.01.in.l0 = phi ptr [ %8, %bdl.o2body ], [ %.01.in.n0, %bdl.lane15.merge ]
  %.01.in.l1 = phi ptr [ %15, %bdl.o2body ], [ %.01.in.n1, %bdl.lane15.merge ]
  %.01.in.l2 = phi ptr [ %22, %bdl.o2body ], [ %.01.in.n2, %bdl.lane15.merge ]
  %.01.in.l3 = phi ptr [ %29, %bdl.o2body ], [ %.01.in.n3, %bdl.lane15.merge ]
  %.01.in.l4 = phi ptr [ %36, %bdl.o2body ], [ %.01.in.n4, %bdl.lane15.merge ]
  %.01.in.l5 = phi ptr [ %43, %bdl.o2body ], [ %.01.in.n5, %bdl.lane15.merge ]
  %.01.in.l6 = phi ptr [ %50, %bdl.o2body ], [ %.01.in.n6, %bdl.lane15.merge ]
  %.01.in.l7 = phi ptr [ %57, %bdl.o2body ], [ %.01.in.n7, %bdl.lane15.merge ]
  %.01.in.l8 = phi ptr [ %64, %bdl.o2body ], [ %.01.in.n8, %bdl.lane15.merge ]
  %.01.in.l9 = phi ptr [ %71, %bdl.o2body ], [ %.01.in.n9, %bdl.lane15.merge ]
  %.01.in.l10 = phi ptr [ %78, %bdl.o2body ], [ %.01.in.n10, %bdl.lane15.merge ]
  %.01.in.l11 = phi ptr [ %85, %bdl.o2body ], [ %.01.in.n11, %bdl.lane15.merge ]
  %.01.in.l12 = phi ptr [ %92, %bdl.o2body ], [ %.01.in.n12, %bdl.lane15.merge ]
  %.01.in.l13 = phi ptr [ %99, %bdl.o2body ], [ %.01.in.n13, %bdl.lane15.merge ]
  %.01.in.l14 = phi ptr [ %106, %bdl.o2body ], [ %.01.in.n14, %bdl.lane15.merge ]
  %.01.in.l15 = phi ptr [ %113, %bdl.o2body ], [ %.01.in.n15, %bdl.lane15.merge ]
  br label %bdl.lane0.check

bdl.lane0.check:                                  ; preds = %bdl.header
  %114 = load i32, ptr %.01.in.l0, align 4
  %115 = icmp eq i32 %114, -1
  br i1 %115, label %bdl.lane0.merge, label %bdl.lane0.

bdl.lane0.merge:                                  ; preds = %bdl.lane0.check, %bdl.lane0.5
  %.02.n0 = phi i32 [ %186, %bdl.lane0.5 ], [ %.02.l0, %bdl.lane0.check ]
  %.01.in.n0 = phi ptr [ %188, %bdl.lane0.5 ], [ %.01.in.l0, %bdl.lane0.check ]
  br label %bdl.lane1.check

bdl.lane1.check:                                  ; preds = %bdl.lane0.merge
  %116 = load i32, ptr %.01.in.l1, align 4
  %117 = icmp eq i32 %116, -1
  br i1 %117, label %bdl.lane1.merge, label %bdl.lane1.

bdl.lane1.merge:                                  ; preds = %bdl.lane1.check, %bdl.lane1.7
  %.02.n1 = phi i32 [ %197, %bdl.lane1.7 ], [ %.02.l1, %bdl.lane1.check ]
  %.01.in.n1 = phi ptr [ %199, %bdl.lane1.7 ], [ %.01.in.l1, %bdl.lane1.check ]
  br label %bdl.lane2.check

bdl.lane2.check:                                  ; preds = %bdl.lane1.merge
  %118 = load i32, ptr %.01.in.l2, align 4
  %119 = icmp eq i32 %118, -1
  br i1 %119, label %bdl.lane2.merge, label %bdl.lane2.

bdl.lane2.merge:                                  ; preds = %bdl.lane2.check, %bdl.lane2.9
  %.02.n2 = phi i32 [ %208, %bdl.lane2.9 ], [ %.02.l2, %bdl.lane2.check ]
  %.01.in.n2 = phi ptr [ %210, %bdl.lane2.9 ], [ %.01.in.l2, %bdl.lane2.check ]
  br label %bdl.lane3.check

bdl.lane3.check:                                  ; preds = %bdl.lane2.merge
  %120 = load i32, ptr %.01.in.l3, align 4
  %121 = icmp eq i32 %120, -1
  br i1 %121, label %bdl.lane3.merge, label %bdl.lane3.

bdl.lane3.merge:                                  ; preds = %bdl.lane3.check, %bdl.lane3.11
  %.02.n3 = phi i32 [ %219, %bdl.lane3.11 ], [ %.02.l3, %bdl.lane3.check ]
  %.01.in.n3 = phi ptr [ %221, %bdl.lane3.11 ], [ %.01.in.l3, %bdl.lane3.check ]
  br label %bdl.lane4.check

bdl.lane4.check:                                  ; preds = %bdl.lane3.merge
  %122 = load i32, ptr %.01.in.l4, align 4
  %123 = icmp eq i32 %122, -1
  br i1 %123, label %bdl.lane4.merge, label %bdl.lane4.

bdl.lane4.merge:                                  ; preds = %bdl.lane4.check, %bdl.lane4.13
  %.02.n4 = phi i32 [ %230, %bdl.lane4.13 ], [ %.02.l4, %bdl.lane4.check ]
  %.01.in.n4 = phi ptr [ %232, %bdl.lane4.13 ], [ %.01.in.l4, %bdl.lane4.check ]
  br label %bdl.lane5.check

bdl.lane5.check:                                  ; preds = %bdl.lane4.merge
  %124 = load i32, ptr %.01.in.l5, align 4
  %125 = icmp eq i32 %124, -1
  br i1 %125, label %bdl.lane5.merge, label %bdl.lane5.

bdl.lane5.merge:                                  ; preds = %bdl.lane5.check, %bdl.lane5.15
  %.02.n5 = phi i32 [ %241, %bdl.lane5.15 ], [ %.02.l5, %bdl.lane5.check ]
  %.01.in.n5 = phi ptr [ %243, %bdl.lane5.15 ], [ %.01.in.l5, %bdl.lane5.check ]
  br label %bdl.lane6.check

bdl.lane6.check:                                  ; preds = %bdl.lane5.merge
  %126 = load i32, ptr %.01.in.l6, align 4
  %127 = icmp eq i32 %126, -1
  br i1 %127, label %bdl.lane6.merge, label %bdl.lane6.

bdl.lane6.merge:                                  ; preds = %bdl.lane6.check, %bdl.lane6.17
  %.02.n6 = phi i32 [ %252, %bdl.lane6.17 ], [ %.02.l6, %bdl.lane6.check ]
  %.01.in.n6 = phi ptr [ %254, %bdl.lane6.17 ], [ %.01.in.l6, %bdl.lane6.check ]
  br label %bdl.lane7.check

bdl.lane7.check:                                  ; preds = %bdl.lane6.merge
  %128 = load i32, ptr %.01.in.l7, align 4
  %129 = icmp eq i32 %128, -1
  br i1 %129, label %bdl.lane7.merge, label %bdl.lane7.

bdl.lane7.merge:                                  ; preds = %bdl.lane7.check, %bdl.lane7.19
  %.02.n7 = phi i32 [ %263, %bdl.lane7.19 ], [ %.02.l7, %bdl.lane7.check ]
  %.01.in.n7 = phi ptr [ %265, %bdl.lane7.19 ], [ %.01.in.l7, %bdl.lane7.check ]
  br label %bdl.lane8.check

bdl.lane8.check:                                  ; preds = %bdl.lane7.merge
  %130 = load i32, ptr %.01.in.l8, align 4
  %131 = icmp eq i32 %130, -1
  br i1 %131, label %bdl.lane8.merge, label %bdl.lane8.

bdl.lane8.merge:                                  ; preds = %bdl.lane8.check, %bdl.lane8.21
  %.02.n8 = phi i32 [ %274, %bdl.lane8.21 ], [ %.02.l8, %bdl.lane8.check ]
  %.01.in.n8 = phi ptr [ %276, %bdl.lane8.21 ], [ %.01.in.l8, %bdl.lane8.check ]
  br label %bdl.lane9.check

bdl.lane9.check:                                  ; preds = %bdl.lane8.merge
  %132 = load i32, ptr %.01.in.l9, align 4
  %133 = icmp eq i32 %132, -1
  br i1 %133, label %bdl.lane9.merge, label %bdl.lane9.

bdl.lane9.merge:                                  ; preds = %bdl.lane9.check, %bdl.lane9.23
  %.02.n9 = phi i32 [ %285, %bdl.lane9.23 ], [ %.02.l9, %bdl.lane9.check ]
  %.01.in.n9 = phi ptr [ %287, %bdl.lane9.23 ], [ %.01.in.l9, %bdl.lane9.check ]
  br label %bdl.lane10.check

bdl.lane10.check:                                 ; preds = %bdl.lane9.merge
  %134 = load i32, ptr %.01.in.l10, align 4
  %135 = icmp eq i32 %134, -1
  br i1 %135, label %bdl.lane10.merge, label %bdl.lane10.

bdl.lane10.merge:                                 ; preds = %bdl.lane10.check, %bdl.lane10.25
  %.02.n10 = phi i32 [ %296, %bdl.lane10.25 ], [ %.02.l10, %bdl.lane10.check ]
  %.01.in.n10 = phi ptr [ %298, %bdl.lane10.25 ], [ %.01.in.l10, %bdl.lane10.check ]
  br label %bdl.lane11.check

bdl.lane11.check:                                 ; preds = %bdl.lane10.merge
  %136 = load i32, ptr %.01.in.l11, align 4
  %137 = icmp eq i32 %136, -1
  br i1 %137, label %bdl.lane11.merge, label %bdl.lane11.

bdl.lane11.merge:                                 ; preds = %bdl.lane11.check, %bdl.lane11.27
  %.02.n11 = phi i32 [ %307, %bdl.lane11.27 ], [ %.02.l11, %bdl.lane11.check ]
  %.01.in.n11 = phi ptr [ %309, %bdl.lane11.27 ], [ %.01.in.l11, %bdl.lane11.check ]
  br label %bdl.lane12.check

bdl.lane12.check:                                 ; preds = %bdl.lane11.merge
  %138 = load i32, ptr %.01.in.l12, align 4
  %139 = icmp eq i32 %138, -1
  br i1 %139, label %bdl.lane12.merge, label %bdl.lane12.

bdl.lane12.merge:                                 ; preds = %bdl.lane12.check, %bdl.lane12.29
  %.02.n12 = phi i32 [ %318, %bdl.lane12.29 ], [ %.02.l12, %bdl.lane12.check ]
  %.01.in.n12 = phi ptr [ %320, %bdl.lane12.29 ], [ %.01.in.l12, %bdl.lane12.check ]
  br label %bdl.lane13.check

bdl.lane13.check:                                 ; preds = %bdl.lane12.merge
  %140 = load i32, ptr %.01.in.l13, align 4
  %141 = icmp eq i32 %140, -1
  br i1 %141, label %bdl.lane13.merge, label %bdl.lane13.

bdl.lane13.merge:                                 ; preds = %bdl.lane13.check, %bdl.lane13.31
  %.02.n13 = phi i32 [ %329, %bdl.lane13.31 ], [ %.02.l13, %bdl.lane13.check ]
  %.01.in.n13 = phi ptr [ %331, %bdl.lane13.31 ], [ %.01.in.l13, %bdl.lane13.check ]
  br label %bdl.lane14.check

bdl.lane14.check:                                 ; preds = %bdl.lane13.merge
  %142 = load i32, ptr %.01.in.l14, align 4
  %143 = icmp eq i32 %142, -1
  br i1 %143, label %bdl.lane14.merge, label %bdl.lane14.

bdl.lane14.merge:                                 ; preds = %bdl.lane14.check, %bdl.lane14.33
  %.02.n14 = phi i32 [ %340, %bdl.lane14.33 ], [ %.02.l14, %bdl.lane14.check ]
  %.01.in.n14 = phi ptr [ %342, %bdl.lane14.33 ], [ %.01.in.l14, %bdl.lane14.check ]
  br label %bdl.lane15.check

bdl.lane15.check:                                 ; preds = %bdl.lane14.merge
  %144 = load i32, ptr %.01.in.l15, align 4
  %145 = icmp eq i32 %144, -1
  br i1 %145, label %bdl.lane15.merge, label %bdl.lane15.

bdl.lane15.merge:                                 ; preds = %bdl.lane15.check, %bdl.lane15.35
  %.02.n15 = phi i32 [ %351, %bdl.lane15.35 ], [ %.02.l15, %bdl.lane15.check ]
  %.01.in.n15 = phi ptr [ %353, %bdl.lane15.35 ], [ %.01.in.l15, %bdl.lane15.check ]
  %bdl.alive0 = xor i1 %115, true
  %bdl.alive1 = xor i1 %117, true
  %bdl.any1 = or i1 %bdl.alive0, %bdl.alive1
  %bdl.alive2 = xor i1 %119, true
  %bdl.any2 = or i1 %bdl.any1, %bdl.alive2
  %bdl.alive3 = xor i1 %121, true
  %bdl.any3 = or i1 %bdl.any2, %bdl.alive3
  %bdl.alive4 = xor i1 %123, true
  %bdl.any4 = or i1 %bdl.any3, %bdl.alive4
  %bdl.alive5 = xor i1 %125, true
  %bdl.any5 = or i1 %bdl.any4, %bdl.alive5
  %bdl.alive6 = xor i1 %127, true
  %bdl.any6 = or i1 %bdl.any5, %bdl.alive6
  %bdl.alive7 = xor i1 %129, true
  %bdl.any7 = or i1 %bdl.any6, %bdl.alive7
  %bdl.alive8 = xor i1 %131, true
  %bdl.any8 = or i1 %bdl.any7, %bdl.alive8
  %bdl.alive9 = xor i1 %133, true
  %bdl.any9 = or i1 %bdl.any8, %bdl.alive9
  %bdl.alive10 = xor i1 %135, true
  %bdl.any10 = or i1 %bdl.any9, %bdl.alive10
  %bdl.alive11 = xor i1 %137, true
  %bdl.any11 = or i1 %bdl.any10, %bdl.alive11
  %bdl.alive12 = xor i1 %139, true
  %bdl.any12 = or i1 %bdl.any11, %bdl.alive12
  %bdl.alive13 = xor i1 %141, true
  %bdl.any13 = or i1 %bdl.any12, %bdl.alive13
  %bdl.alive14 = xor i1 %143, true
  %bdl.any14 = or i1 %bdl.any13, %bdl.alive14
  %bdl.alive15 = xor i1 %145, true
  %bdl.any15 = or i1 %bdl.any14, %bdl.alive15
  br i1 %bdl.any15, label %bdl.header, label %bdl.exit

bdl.exit:                                         ; preds = %bdl.lane15.merge
  %146 = zext i32 %bdl.i0 to i64
  %147 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %146
  store i32 %.02.n0, ptr %147, align 4
  %148 = zext i32 %bdl.i1 to i64
  %149 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %148
  store i32 %.02.n1, ptr %149, align 4
  %150 = zext i32 %bdl.i23 to i64
  %151 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %150
  store i32 %.02.n2, ptr %151, align 4
  %152 = zext i32 %bdl.i3 to i64
  %153 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %152
  store i32 %.02.n3, ptr %153, align 4
  %154 = zext i32 %bdl.i4 to i64
  %155 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %154
  store i32 %.02.n4, ptr %155, align 4
  %156 = zext i32 %bdl.i5 to i64
  %157 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %156
  store i32 %.02.n5, ptr %157, align 4
  %158 = zext i32 %bdl.i6 to i64
  %159 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %158
  store i32 %.02.n6, ptr %159, align 4
  %160 = zext i32 %bdl.i7 to i64
  %161 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %160
  store i32 %.02.n7, ptr %161, align 4
  %162 = zext i32 %bdl.i8 to i64
  %163 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %162
  store i32 %.02.n8, ptr %163, align 4
  %164 = zext i32 %bdl.i9 to i64
  %165 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %164
  store i32 %.02.n9, ptr %165, align 4
  %166 = zext i32 %bdl.i10 to i64
  %167 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %166
  store i32 %.02.n10, ptr %167, align 4
  %168 = zext i32 %bdl.i11 to i64
  %169 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %168
  store i32 %.02.n11, ptr %169, align 4
  %170 = zext i32 %bdl.i12 to i64
  %171 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %170
  store i32 %.02.n12, ptr %171, align 4
  %172 = zext i32 %bdl.i13 to i64
  %173 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %172
  store i32 %.02.n13, ptr %173, align 4
  %174 = zext i32 %bdl.i14 to i64
  %175 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %174
  store i32 %.02.n14, ptr %175, align 4
  %176 = zext i32 %bdl.i15 to i64
  %177 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %176
  store i32 %.02.n15, ptr %177, align 4
  %bdl.i2.next = add i32 %bdl.i2, 16
  br label %bdl.o2header

bdl.lane0.:                                       ; preds = %bdl.lane0.check
  %178 = sext i32 %114 to i64
  %179 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %178
  %180 = load i32, ptr %179, align 4
  %181 = icmp eq i32 %180, %4
  br i1 %181, label %bdl.lane0.4, label %bdl.lane0.5

bdl.lane0.4:                                      ; preds = %bdl.lane0.
  %182 = sext i32 %114 to i64
  %183 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %182
  %184 = load i32, ptr %183, align 4
  %185 = add i32 %.02.l0, %184
  br label %bdl.lane0.5

bdl.lane0.5:                                      ; preds = %bdl.lane0.4, %bdl.lane0.
  %186 = phi i32 [ %185, %bdl.lane0.4 ], [ %.02.l0, %bdl.lane0. ]
  %187 = sext i32 %114 to i64
  %188 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %187
  br label %bdl.lane0.merge, !llvm.loop !11

bdl.lane1.:                                       ; preds = %bdl.lane1.check
  %189 = sext i32 %116 to i64
  %190 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %189
  %191 = load i32, ptr %190, align 4
  %192 = icmp eq i32 %191, %11
  br i1 %192, label %bdl.lane1.6, label %bdl.lane1.7

bdl.lane1.6:                                      ; preds = %bdl.lane1.
  %193 = sext i32 %116 to i64
  %194 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %193
  %195 = load i32, ptr %194, align 4
  %196 = add i32 %.02.l1, %195
  br label %bdl.lane1.7

bdl.lane1.7:                                      ; preds = %bdl.lane1.6, %bdl.lane1.
  %197 = phi i32 [ %196, %bdl.lane1.6 ], [ %.02.l1, %bdl.lane1. ]
  %198 = sext i32 %116 to i64
  %199 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %198
  br label %bdl.lane1.merge, !llvm.loop !11

bdl.lane2.:                                       ; preds = %bdl.lane2.check
  %200 = sext i32 %118 to i64
  %201 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %200
  %202 = load i32, ptr %201, align 4
  %203 = icmp eq i32 %202, %18
  br i1 %203, label %bdl.lane2.8, label %bdl.lane2.9

bdl.lane2.8:                                      ; preds = %bdl.lane2.
  %204 = sext i32 %118 to i64
  %205 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %204
  %206 = load i32, ptr %205, align 4
  %207 = add i32 %.02.l2, %206
  br label %bdl.lane2.9

bdl.lane2.9:                                      ; preds = %bdl.lane2.8, %bdl.lane2.
  %208 = phi i32 [ %207, %bdl.lane2.8 ], [ %.02.l2, %bdl.lane2. ]
  %209 = sext i32 %118 to i64
  %210 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %209
  br label %bdl.lane2.merge, !llvm.loop !11

bdl.lane3.:                                       ; preds = %bdl.lane3.check
  %211 = sext i32 %120 to i64
  %212 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %211
  %213 = load i32, ptr %212, align 4
  %214 = icmp eq i32 %213, %25
  br i1 %214, label %bdl.lane3.10, label %bdl.lane3.11

bdl.lane3.10:                                     ; preds = %bdl.lane3.
  %215 = sext i32 %120 to i64
  %216 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %215
  %217 = load i32, ptr %216, align 4
  %218 = add i32 %.02.l3, %217
  br label %bdl.lane3.11

bdl.lane3.11:                                     ; preds = %bdl.lane3.10, %bdl.lane3.
  %219 = phi i32 [ %218, %bdl.lane3.10 ], [ %.02.l3, %bdl.lane3. ]
  %220 = sext i32 %120 to i64
  %221 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %220
  br label %bdl.lane3.merge, !llvm.loop !11

bdl.lane4.:                                       ; preds = %bdl.lane4.check
  %222 = sext i32 %122 to i64
  %223 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %222
  %224 = load i32, ptr %223, align 4
  %225 = icmp eq i32 %224, %32
  br i1 %225, label %bdl.lane4.12, label %bdl.lane4.13

bdl.lane4.12:                                     ; preds = %bdl.lane4.
  %226 = sext i32 %122 to i64
  %227 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %226
  %228 = load i32, ptr %227, align 4
  %229 = add i32 %.02.l4, %228
  br label %bdl.lane4.13

bdl.lane4.13:                                     ; preds = %bdl.lane4.12, %bdl.lane4.
  %230 = phi i32 [ %229, %bdl.lane4.12 ], [ %.02.l4, %bdl.lane4. ]
  %231 = sext i32 %122 to i64
  %232 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %231
  br label %bdl.lane4.merge, !llvm.loop !11

bdl.lane5.:                                       ; preds = %bdl.lane5.check
  %233 = sext i32 %124 to i64
  %234 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %233
  %235 = load i32, ptr %234, align 4
  %236 = icmp eq i32 %235, %39
  br i1 %236, label %bdl.lane5.14, label %bdl.lane5.15

bdl.lane5.14:                                     ; preds = %bdl.lane5.
  %237 = sext i32 %124 to i64
  %238 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %237
  %239 = load i32, ptr %238, align 4
  %240 = add i32 %.02.l5, %239
  br label %bdl.lane5.15

bdl.lane5.15:                                     ; preds = %bdl.lane5.14, %bdl.lane5.
  %241 = phi i32 [ %240, %bdl.lane5.14 ], [ %.02.l5, %bdl.lane5. ]
  %242 = sext i32 %124 to i64
  %243 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %242
  br label %bdl.lane5.merge, !llvm.loop !11

bdl.lane6.:                                       ; preds = %bdl.lane6.check
  %244 = sext i32 %126 to i64
  %245 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %244
  %246 = load i32, ptr %245, align 4
  %247 = icmp eq i32 %246, %46
  br i1 %247, label %bdl.lane6.16, label %bdl.lane6.17

bdl.lane6.16:                                     ; preds = %bdl.lane6.
  %248 = sext i32 %126 to i64
  %249 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %248
  %250 = load i32, ptr %249, align 4
  %251 = add i32 %.02.l6, %250
  br label %bdl.lane6.17

bdl.lane6.17:                                     ; preds = %bdl.lane6.16, %bdl.lane6.
  %252 = phi i32 [ %251, %bdl.lane6.16 ], [ %.02.l6, %bdl.lane6. ]
  %253 = sext i32 %126 to i64
  %254 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %253
  br label %bdl.lane6.merge, !llvm.loop !11

bdl.lane7.:                                       ; preds = %bdl.lane7.check
  %255 = sext i32 %128 to i64
  %256 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %255
  %257 = load i32, ptr %256, align 4
  %258 = icmp eq i32 %257, %53
  br i1 %258, label %bdl.lane7.18, label %bdl.lane7.19

bdl.lane7.18:                                     ; preds = %bdl.lane7.
  %259 = sext i32 %128 to i64
  %260 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %259
  %261 = load i32, ptr %260, align 4
  %262 = add i32 %.02.l7, %261
  br label %bdl.lane7.19

bdl.lane7.19:                                     ; preds = %bdl.lane7.18, %bdl.lane7.
  %263 = phi i32 [ %262, %bdl.lane7.18 ], [ %.02.l7, %bdl.lane7. ]
  %264 = sext i32 %128 to i64
  %265 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %264
  br label %bdl.lane7.merge, !llvm.loop !11

bdl.lane8.:                                       ; preds = %bdl.lane8.check
  %266 = sext i32 %130 to i64
  %267 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %266
  %268 = load i32, ptr %267, align 4
  %269 = icmp eq i32 %268, %60
  br i1 %269, label %bdl.lane8.20, label %bdl.lane8.21

bdl.lane8.20:                                     ; preds = %bdl.lane8.
  %270 = sext i32 %130 to i64
  %271 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %270
  %272 = load i32, ptr %271, align 4
  %273 = add i32 %.02.l8, %272
  br label %bdl.lane8.21

bdl.lane8.21:                                     ; preds = %bdl.lane8.20, %bdl.lane8.
  %274 = phi i32 [ %273, %bdl.lane8.20 ], [ %.02.l8, %bdl.lane8. ]
  %275 = sext i32 %130 to i64
  %276 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %275
  br label %bdl.lane8.merge, !llvm.loop !11

bdl.lane9.:                                       ; preds = %bdl.lane9.check
  %277 = sext i32 %132 to i64
  %278 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %277
  %279 = load i32, ptr %278, align 4
  %280 = icmp eq i32 %279, %67
  br i1 %280, label %bdl.lane9.22, label %bdl.lane9.23

bdl.lane9.22:                                     ; preds = %bdl.lane9.
  %281 = sext i32 %132 to i64
  %282 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %281
  %283 = load i32, ptr %282, align 4
  %284 = add i32 %.02.l9, %283
  br label %bdl.lane9.23

bdl.lane9.23:                                     ; preds = %bdl.lane9.22, %bdl.lane9.
  %285 = phi i32 [ %284, %bdl.lane9.22 ], [ %.02.l9, %bdl.lane9. ]
  %286 = sext i32 %132 to i64
  %287 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %286
  br label %bdl.lane9.merge, !llvm.loop !11

bdl.lane10.:                                      ; preds = %bdl.lane10.check
  %288 = sext i32 %134 to i64
  %289 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %288
  %290 = load i32, ptr %289, align 4
  %291 = icmp eq i32 %290, %74
  br i1 %291, label %bdl.lane10.24, label %bdl.lane10.25

bdl.lane10.24:                                    ; preds = %bdl.lane10.
  %292 = sext i32 %134 to i64
  %293 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %292
  %294 = load i32, ptr %293, align 4
  %295 = add i32 %.02.l10, %294
  br label %bdl.lane10.25

bdl.lane10.25:                                    ; preds = %bdl.lane10.24, %bdl.lane10.
  %296 = phi i32 [ %295, %bdl.lane10.24 ], [ %.02.l10, %bdl.lane10. ]
  %297 = sext i32 %134 to i64
  %298 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %297
  br label %bdl.lane10.merge, !llvm.loop !11

bdl.lane11.:                                      ; preds = %bdl.lane11.check
  %299 = sext i32 %136 to i64
  %300 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %299
  %301 = load i32, ptr %300, align 4
  %302 = icmp eq i32 %301, %81
  br i1 %302, label %bdl.lane11.26, label %bdl.lane11.27

bdl.lane11.26:                                    ; preds = %bdl.lane11.
  %303 = sext i32 %136 to i64
  %304 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %303
  %305 = load i32, ptr %304, align 4
  %306 = add i32 %.02.l11, %305
  br label %bdl.lane11.27

bdl.lane11.27:                                    ; preds = %bdl.lane11.26, %bdl.lane11.
  %307 = phi i32 [ %306, %bdl.lane11.26 ], [ %.02.l11, %bdl.lane11. ]
  %308 = sext i32 %136 to i64
  %309 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %308
  br label %bdl.lane11.merge, !llvm.loop !11

bdl.lane12.:                                      ; preds = %bdl.lane12.check
  %310 = sext i32 %138 to i64
  %311 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %310
  %312 = load i32, ptr %311, align 4
  %313 = icmp eq i32 %312, %88
  br i1 %313, label %bdl.lane12.28, label %bdl.lane12.29

bdl.lane12.28:                                    ; preds = %bdl.lane12.
  %314 = sext i32 %138 to i64
  %315 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %314
  %316 = load i32, ptr %315, align 4
  %317 = add i32 %.02.l12, %316
  br label %bdl.lane12.29

bdl.lane12.29:                                    ; preds = %bdl.lane12.28, %bdl.lane12.
  %318 = phi i32 [ %317, %bdl.lane12.28 ], [ %.02.l12, %bdl.lane12. ]
  %319 = sext i32 %138 to i64
  %320 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %319
  br label %bdl.lane12.merge, !llvm.loop !11

bdl.lane13.:                                      ; preds = %bdl.lane13.check
  %321 = sext i32 %140 to i64
  %322 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %321
  %323 = load i32, ptr %322, align 4
  %324 = icmp eq i32 %323, %95
  br i1 %324, label %bdl.lane13.30, label %bdl.lane13.31

bdl.lane13.30:                                    ; preds = %bdl.lane13.
  %325 = sext i32 %140 to i64
  %326 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %325
  %327 = load i32, ptr %326, align 4
  %328 = add i32 %.02.l13, %327
  br label %bdl.lane13.31

bdl.lane13.31:                                    ; preds = %bdl.lane13.30, %bdl.lane13.
  %329 = phi i32 [ %328, %bdl.lane13.30 ], [ %.02.l13, %bdl.lane13. ]
  %330 = sext i32 %140 to i64
  %331 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %330
  br label %bdl.lane13.merge, !llvm.loop !11

bdl.lane14.:                                      ; preds = %bdl.lane14.check
  %332 = sext i32 %142 to i64
  %333 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %332
  %334 = load i32, ptr %333, align 4
  %335 = icmp eq i32 %334, %102
  br i1 %335, label %bdl.lane14.32, label %bdl.lane14.33

bdl.lane14.32:                                    ; preds = %bdl.lane14.
  %336 = sext i32 %142 to i64
  %337 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %336
  %338 = load i32, ptr %337, align 4
  %339 = add i32 %.02.l14, %338
  br label %bdl.lane14.33

bdl.lane14.33:                                    ; preds = %bdl.lane14.32, %bdl.lane14.
  %340 = phi i32 [ %339, %bdl.lane14.32 ], [ %.02.l14, %bdl.lane14. ]
  %341 = sext i32 %142 to i64
  %342 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %341
  br label %bdl.lane14.merge, !llvm.loop !11

bdl.lane15.:                                      ; preds = %bdl.lane15.check
  %343 = sext i32 %144 to i64
  %344 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %343
  %345 = load i32, ptr %344, align 4
  %346 = icmp eq i32 %345, %109
  br i1 %346, label %bdl.lane15.34, label %bdl.lane15.35

bdl.lane15.34:                                    ; preds = %bdl.lane15.
  %347 = sext i32 %144 to i64
  %348 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %347
  %349 = load i32, ptr %348, align 4
  %350 = add i32 %.02.l15, %349
  br label %bdl.lane15.35

bdl.lane15.35:                                    ; preds = %bdl.lane15.34, %bdl.lane15.
  %351 = phi i32 [ %350, %bdl.lane15.34 ], [ %.02.l15, %bdl.lane15. ]
  %352 = sext i32 %144 to i64
  %353 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %352
  br label %bdl.lane15.merge, !llvm.loop !11

354:                                              ; preds = %bdl.o2totail, %378
  %.0 = phi i32 [ %381, %378 ], [ %bdl.i2, %bdl.o2totail ]
  %355 = icmp ult i32 %.0, 1048576
  br i1 %355, label %356, label %382

356:                                              ; preds = %354
  %357 = zext i32 %.0 to i64
  %358 = getelementptr inbounds i32, ptr %0, i64 %357
  %359 = load i32, ptr %358, align 4
  %360 = mul i32 %359, 227761
  %361 = and i32 %360, 262143
  %362 = zext i32 %361 to i64
  %363 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %362
  br label %364

364:                                              ; preds = %375, %356
  %.02 = phi i32 [ 0, %356 ], [ %.1, %375 ]
  %.01.in = phi ptr [ %363, %356 ], [ %377, %375 ]
  %.01 = load i32, ptr %.01.in, align 4
  %.not = icmp eq i32 %.01, -1
  br i1 %.not, label %378, label %365

365:                                              ; preds = %364
  %366 = sext i32 %.01 to i64
  %367 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %366
  %368 = load i32, ptr %367, align 4
  %369 = icmp eq i32 %368, %359
  br i1 %369, label %370, label %375

370:                                              ; preds = %365
  %371 = sext i32 %.01 to i64
  %372 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %371
  %373 = load i32, ptr %372, align 4
  %374 = add i32 %.02, %373
  br label %375

375:                                              ; preds = %370, %365
  %.1 = phi i32 [ %374, %370 ], [ %.02, %365 ]
  %376 = sext i32 %.01 to i64
  %377 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %376
  br label %364, !llvm.loop !11

378:                                              ; preds = %364
  %379 = zext i32 %.0 to i64
  %380 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %379
  store i32 %.02, ptr %380, align 4
  %381 = add nuw nsw i32 %.0, 1
  br label %354, !llvm.loop !12

382:                                              ; preds = %354
  ret void
}

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal void @probe_sel(ptr noundef %0) #0 {
  br label %bdl.o2header

bdl.o2header:                                     ; preds = %1, %bdl.exit
  %bdl.i2 = phi i32 [ 0, %1 ], [ %bdl.i2.next, %bdl.exit ]
  %bdl.iK = add i32 %bdl.i2, 16
  %bdl.canbatch = icmp ule i32 %bdl.iK, 1048576
  br i1 %bdl.canbatch, label %bdl.o2body, label %bdl.o2totail

bdl.o2totail:                                     ; preds = %bdl.o2header
  br label %354

bdl.o2body:                                       ; preds = %bdl.o2header
  %bdl.i0 = add i32 %bdl.i2, 0
  %bdl.i1 = add i32 %bdl.i2, 1
  %bdl.i23 = add i32 %bdl.i2, 2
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
  %58 = zext i32 %bdl.i8 to i64
  %59 = getelementptr inbounds i32, ptr %0, i64 %58
  %60 = load i32, ptr %59, align 4
  %61 = mul i32 %60, 227761
  %62 = and i32 %61, 262143
  %63 = zext i32 %62 to i64
  %64 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %63
  %65 = zext i32 %bdl.i9 to i64
  %66 = getelementptr inbounds i32, ptr %0, i64 %65
  %67 = load i32, ptr %66, align 4
  %68 = mul i32 %67, 227761
  %69 = and i32 %68, 262143
  %70 = zext i32 %69 to i64
  %71 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %70
  %72 = zext i32 %bdl.i10 to i64
  %73 = getelementptr inbounds i32, ptr %0, i64 %72
  %74 = load i32, ptr %73, align 4
  %75 = mul i32 %74, 227761
  %76 = and i32 %75, 262143
  %77 = zext i32 %76 to i64
  %78 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %77
  %79 = zext i32 %bdl.i11 to i64
  %80 = getelementptr inbounds i32, ptr %0, i64 %79
  %81 = load i32, ptr %80, align 4
  %82 = mul i32 %81, 227761
  %83 = and i32 %82, 262143
  %84 = zext i32 %83 to i64
  %85 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %84
  %86 = zext i32 %bdl.i12 to i64
  %87 = getelementptr inbounds i32, ptr %0, i64 %86
  %88 = load i32, ptr %87, align 4
  %89 = mul i32 %88, 227761
  %90 = and i32 %89, 262143
  %91 = zext i32 %90 to i64
  %92 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %91
  %93 = zext i32 %bdl.i13 to i64
  %94 = getelementptr inbounds i32, ptr %0, i64 %93
  %95 = load i32, ptr %94, align 4
  %96 = mul i32 %95, 227761
  %97 = and i32 %96, 262143
  %98 = zext i32 %97 to i64
  %99 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %98
  %100 = zext i32 %bdl.i14 to i64
  %101 = getelementptr inbounds i32, ptr %0, i64 %100
  %102 = load i32, ptr %101, align 4
  %103 = mul i32 %102, 227761
  %104 = and i32 %103, 262143
  %105 = zext i32 %104 to i64
  %106 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %105
  %107 = zext i32 %bdl.i15 to i64
  %108 = getelementptr inbounds i32, ptr %0, i64 %107
  %109 = load i32, ptr %108, align 4
  %110 = mul i32 %109, 227761
  %111 = and i32 %110, 262143
  %112 = zext i32 %111 to i64
  %113 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %112
  br label %bdl.header

bdl.header:                                       ; preds = %bdl.lane15.merge, %bdl.o2body
  %.02.l0 = phi i32 [ 0, %bdl.o2body ], [ %.02.n0, %bdl.lane15.merge ]
  %.02.l1 = phi i32 [ 0, %bdl.o2body ], [ %.02.n1, %bdl.lane15.merge ]
  %.02.l2 = phi i32 [ 0, %bdl.o2body ], [ %.02.n2, %bdl.lane15.merge ]
  %.02.l3 = phi i32 [ 0, %bdl.o2body ], [ %.02.n3, %bdl.lane15.merge ]
  %.02.l4 = phi i32 [ 0, %bdl.o2body ], [ %.02.n4, %bdl.lane15.merge ]
  %.02.l5 = phi i32 [ 0, %bdl.o2body ], [ %.02.n5, %bdl.lane15.merge ]
  %.02.l6 = phi i32 [ 0, %bdl.o2body ], [ %.02.n6, %bdl.lane15.merge ]
  %.02.l7 = phi i32 [ 0, %bdl.o2body ], [ %.02.n7, %bdl.lane15.merge ]
  %.02.l8 = phi i32 [ 0, %bdl.o2body ], [ %.02.n8, %bdl.lane15.merge ]
  %.02.l9 = phi i32 [ 0, %bdl.o2body ], [ %.02.n9, %bdl.lane15.merge ]
  %.02.l10 = phi i32 [ 0, %bdl.o2body ], [ %.02.n10, %bdl.lane15.merge ]
  %.02.l11 = phi i32 [ 0, %bdl.o2body ], [ %.02.n11, %bdl.lane15.merge ]
  %.02.l12 = phi i32 [ 0, %bdl.o2body ], [ %.02.n12, %bdl.lane15.merge ]
  %.02.l13 = phi i32 [ 0, %bdl.o2body ], [ %.02.n13, %bdl.lane15.merge ]
  %.02.l14 = phi i32 [ 0, %bdl.o2body ], [ %.02.n14, %bdl.lane15.merge ]
  %.02.l15 = phi i32 [ 0, %bdl.o2body ], [ %.02.n15, %bdl.lane15.merge ]
  %.01.in.l0 = phi ptr [ %8, %bdl.o2body ], [ %.01.in.n0, %bdl.lane15.merge ]
  %.01.in.l1 = phi ptr [ %15, %bdl.o2body ], [ %.01.in.n1, %bdl.lane15.merge ]
  %.01.in.l2 = phi ptr [ %22, %bdl.o2body ], [ %.01.in.n2, %bdl.lane15.merge ]
  %.01.in.l3 = phi ptr [ %29, %bdl.o2body ], [ %.01.in.n3, %bdl.lane15.merge ]
  %.01.in.l4 = phi ptr [ %36, %bdl.o2body ], [ %.01.in.n4, %bdl.lane15.merge ]
  %.01.in.l5 = phi ptr [ %43, %bdl.o2body ], [ %.01.in.n5, %bdl.lane15.merge ]
  %.01.in.l6 = phi ptr [ %50, %bdl.o2body ], [ %.01.in.n6, %bdl.lane15.merge ]
  %.01.in.l7 = phi ptr [ %57, %bdl.o2body ], [ %.01.in.n7, %bdl.lane15.merge ]
  %.01.in.l8 = phi ptr [ %64, %bdl.o2body ], [ %.01.in.n8, %bdl.lane15.merge ]
  %.01.in.l9 = phi ptr [ %71, %bdl.o2body ], [ %.01.in.n9, %bdl.lane15.merge ]
  %.01.in.l10 = phi ptr [ %78, %bdl.o2body ], [ %.01.in.n10, %bdl.lane15.merge ]
  %.01.in.l11 = phi ptr [ %85, %bdl.o2body ], [ %.01.in.n11, %bdl.lane15.merge ]
  %.01.in.l12 = phi ptr [ %92, %bdl.o2body ], [ %.01.in.n12, %bdl.lane15.merge ]
  %.01.in.l13 = phi ptr [ %99, %bdl.o2body ], [ %.01.in.n13, %bdl.lane15.merge ]
  %.01.in.l14 = phi ptr [ %106, %bdl.o2body ], [ %.01.in.n14, %bdl.lane15.merge ]
  %.01.in.l15 = phi ptr [ %113, %bdl.o2body ], [ %.01.in.n15, %bdl.lane15.merge ]
  br label %bdl.lane0.check

bdl.lane0.check:                                  ; preds = %bdl.header
  %114 = load i32, ptr %.01.in.l0, align 4
  %115 = icmp eq i32 %114, -1
  br i1 %115, label %bdl.lane0.merge, label %bdl.lane0.

bdl.lane0.merge:                                  ; preds = %bdl.lane0.check, %bdl.lane0.5
  %.02.n0 = phi i32 [ %186, %bdl.lane0.5 ], [ %.02.l0, %bdl.lane0.check ]
  %.01.in.n0 = phi ptr [ %188, %bdl.lane0.5 ], [ %.01.in.l0, %bdl.lane0.check ]
  br label %bdl.lane1.check

bdl.lane1.check:                                  ; preds = %bdl.lane0.merge
  %116 = load i32, ptr %.01.in.l1, align 4
  %117 = icmp eq i32 %116, -1
  br i1 %117, label %bdl.lane1.merge, label %bdl.lane1.

bdl.lane1.merge:                                  ; preds = %bdl.lane1.check, %bdl.lane1.7
  %.02.n1 = phi i32 [ %197, %bdl.lane1.7 ], [ %.02.l1, %bdl.lane1.check ]
  %.01.in.n1 = phi ptr [ %199, %bdl.lane1.7 ], [ %.01.in.l1, %bdl.lane1.check ]
  br label %bdl.lane2.check

bdl.lane2.check:                                  ; preds = %bdl.lane1.merge
  %118 = load i32, ptr %.01.in.l2, align 4
  %119 = icmp eq i32 %118, -1
  br i1 %119, label %bdl.lane2.merge, label %bdl.lane2.

bdl.lane2.merge:                                  ; preds = %bdl.lane2.check, %bdl.lane2.9
  %.02.n2 = phi i32 [ %208, %bdl.lane2.9 ], [ %.02.l2, %bdl.lane2.check ]
  %.01.in.n2 = phi ptr [ %210, %bdl.lane2.9 ], [ %.01.in.l2, %bdl.lane2.check ]
  br label %bdl.lane3.check

bdl.lane3.check:                                  ; preds = %bdl.lane2.merge
  %120 = load i32, ptr %.01.in.l3, align 4
  %121 = icmp eq i32 %120, -1
  br i1 %121, label %bdl.lane3.merge, label %bdl.lane3.

bdl.lane3.merge:                                  ; preds = %bdl.lane3.check, %bdl.lane3.11
  %.02.n3 = phi i32 [ %219, %bdl.lane3.11 ], [ %.02.l3, %bdl.lane3.check ]
  %.01.in.n3 = phi ptr [ %221, %bdl.lane3.11 ], [ %.01.in.l3, %bdl.lane3.check ]
  br label %bdl.lane4.check

bdl.lane4.check:                                  ; preds = %bdl.lane3.merge
  %122 = load i32, ptr %.01.in.l4, align 4
  %123 = icmp eq i32 %122, -1
  br i1 %123, label %bdl.lane4.merge, label %bdl.lane4.

bdl.lane4.merge:                                  ; preds = %bdl.lane4.check, %bdl.lane4.13
  %.02.n4 = phi i32 [ %230, %bdl.lane4.13 ], [ %.02.l4, %bdl.lane4.check ]
  %.01.in.n4 = phi ptr [ %232, %bdl.lane4.13 ], [ %.01.in.l4, %bdl.lane4.check ]
  br label %bdl.lane5.check

bdl.lane5.check:                                  ; preds = %bdl.lane4.merge
  %124 = load i32, ptr %.01.in.l5, align 4
  %125 = icmp eq i32 %124, -1
  br i1 %125, label %bdl.lane5.merge, label %bdl.lane5.

bdl.lane5.merge:                                  ; preds = %bdl.lane5.check, %bdl.lane5.15
  %.02.n5 = phi i32 [ %241, %bdl.lane5.15 ], [ %.02.l5, %bdl.lane5.check ]
  %.01.in.n5 = phi ptr [ %243, %bdl.lane5.15 ], [ %.01.in.l5, %bdl.lane5.check ]
  br label %bdl.lane6.check

bdl.lane6.check:                                  ; preds = %bdl.lane5.merge
  %126 = load i32, ptr %.01.in.l6, align 4
  %127 = icmp eq i32 %126, -1
  br i1 %127, label %bdl.lane6.merge, label %bdl.lane6.

bdl.lane6.merge:                                  ; preds = %bdl.lane6.check, %bdl.lane6.17
  %.02.n6 = phi i32 [ %252, %bdl.lane6.17 ], [ %.02.l6, %bdl.lane6.check ]
  %.01.in.n6 = phi ptr [ %254, %bdl.lane6.17 ], [ %.01.in.l6, %bdl.lane6.check ]
  br label %bdl.lane7.check

bdl.lane7.check:                                  ; preds = %bdl.lane6.merge
  %128 = load i32, ptr %.01.in.l7, align 4
  %129 = icmp eq i32 %128, -1
  br i1 %129, label %bdl.lane7.merge, label %bdl.lane7.

bdl.lane7.merge:                                  ; preds = %bdl.lane7.check, %bdl.lane7.19
  %.02.n7 = phi i32 [ %263, %bdl.lane7.19 ], [ %.02.l7, %bdl.lane7.check ]
  %.01.in.n7 = phi ptr [ %265, %bdl.lane7.19 ], [ %.01.in.l7, %bdl.lane7.check ]
  br label %bdl.lane8.check

bdl.lane8.check:                                  ; preds = %bdl.lane7.merge
  %130 = load i32, ptr %.01.in.l8, align 4
  %131 = icmp eq i32 %130, -1
  br i1 %131, label %bdl.lane8.merge, label %bdl.lane8.

bdl.lane8.merge:                                  ; preds = %bdl.lane8.check, %bdl.lane8.21
  %.02.n8 = phi i32 [ %274, %bdl.lane8.21 ], [ %.02.l8, %bdl.lane8.check ]
  %.01.in.n8 = phi ptr [ %276, %bdl.lane8.21 ], [ %.01.in.l8, %bdl.lane8.check ]
  br label %bdl.lane9.check

bdl.lane9.check:                                  ; preds = %bdl.lane8.merge
  %132 = load i32, ptr %.01.in.l9, align 4
  %133 = icmp eq i32 %132, -1
  br i1 %133, label %bdl.lane9.merge, label %bdl.lane9.

bdl.lane9.merge:                                  ; preds = %bdl.lane9.check, %bdl.lane9.23
  %.02.n9 = phi i32 [ %285, %bdl.lane9.23 ], [ %.02.l9, %bdl.lane9.check ]
  %.01.in.n9 = phi ptr [ %287, %bdl.lane9.23 ], [ %.01.in.l9, %bdl.lane9.check ]
  br label %bdl.lane10.check

bdl.lane10.check:                                 ; preds = %bdl.lane9.merge
  %134 = load i32, ptr %.01.in.l10, align 4
  %135 = icmp eq i32 %134, -1
  br i1 %135, label %bdl.lane10.merge, label %bdl.lane10.

bdl.lane10.merge:                                 ; preds = %bdl.lane10.check, %bdl.lane10.25
  %.02.n10 = phi i32 [ %296, %bdl.lane10.25 ], [ %.02.l10, %bdl.lane10.check ]
  %.01.in.n10 = phi ptr [ %298, %bdl.lane10.25 ], [ %.01.in.l10, %bdl.lane10.check ]
  br label %bdl.lane11.check

bdl.lane11.check:                                 ; preds = %bdl.lane10.merge
  %136 = load i32, ptr %.01.in.l11, align 4
  %137 = icmp eq i32 %136, -1
  br i1 %137, label %bdl.lane11.merge, label %bdl.lane11.

bdl.lane11.merge:                                 ; preds = %bdl.lane11.check, %bdl.lane11.27
  %.02.n11 = phi i32 [ %307, %bdl.lane11.27 ], [ %.02.l11, %bdl.lane11.check ]
  %.01.in.n11 = phi ptr [ %309, %bdl.lane11.27 ], [ %.01.in.l11, %bdl.lane11.check ]
  br label %bdl.lane12.check

bdl.lane12.check:                                 ; preds = %bdl.lane11.merge
  %138 = load i32, ptr %.01.in.l12, align 4
  %139 = icmp eq i32 %138, -1
  br i1 %139, label %bdl.lane12.merge, label %bdl.lane12.

bdl.lane12.merge:                                 ; preds = %bdl.lane12.check, %bdl.lane12.29
  %.02.n12 = phi i32 [ %318, %bdl.lane12.29 ], [ %.02.l12, %bdl.lane12.check ]
  %.01.in.n12 = phi ptr [ %320, %bdl.lane12.29 ], [ %.01.in.l12, %bdl.lane12.check ]
  br label %bdl.lane13.check

bdl.lane13.check:                                 ; preds = %bdl.lane12.merge
  %140 = load i32, ptr %.01.in.l13, align 4
  %141 = icmp eq i32 %140, -1
  br i1 %141, label %bdl.lane13.merge, label %bdl.lane13.

bdl.lane13.merge:                                 ; preds = %bdl.lane13.check, %bdl.lane13.31
  %.02.n13 = phi i32 [ %329, %bdl.lane13.31 ], [ %.02.l13, %bdl.lane13.check ]
  %.01.in.n13 = phi ptr [ %331, %bdl.lane13.31 ], [ %.01.in.l13, %bdl.lane13.check ]
  br label %bdl.lane14.check

bdl.lane14.check:                                 ; preds = %bdl.lane13.merge
  %142 = load i32, ptr %.01.in.l14, align 4
  %143 = icmp eq i32 %142, -1
  br i1 %143, label %bdl.lane14.merge, label %bdl.lane14.

bdl.lane14.merge:                                 ; preds = %bdl.lane14.check, %bdl.lane14.33
  %.02.n14 = phi i32 [ %340, %bdl.lane14.33 ], [ %.02.l14, %bdl.lane14.check ]
  %.01.in.n14 = phi ptr [ %342, %bdl.lane14.33 ], [ %.01.in.l14, %bdl.lane14.check ]
  br label %bdl.lane15.check

bdl.lane15.check:                                 ; preds = %bdl.lane14.merge
  %144 = load i32, ptr %.01.in.l15, align 4
  %145 = icmp eq i32 %144, -1
  br i1 %145, label %bdl.lane15.merge, label %bdl.lane15.

bdl.lane15.merge:                                 ; preds = %bdl.lane15.check, %bdl.lane15.35
  %.02.n15 = phi i32 [ %351, %bdl.lane15.35 ], [ %.02.l15, %bdl.lane15.check ]
  %.01.in.n15 = phi ptr [ %353, %bdl.lane15.35 ], [ %.01.in.l15, %bdl.lane15.check ]
  %bdl.alive0 = xor i1 %115, true
  %bdl.alive1 = xor i1 %117, true
  %bdl.any1 = or i1 %bdl.alive0, %bdl.alive1
  %bdl.alive2 = xor i1 %119, true
  %bdl.any2 = or i1 %bdl.any1, %bdl.alive2
  %bdl.alive3 = xor i1 %121, true
  %bdl.any3 = or i1 %bdl.any2, %bdl.alive3
  %bdl.alive4 = xor i1 %123, true
  %bdl.any4 = or i1 %bdl.any3, %bdl.alive4
  %bdl.alive5 = xor i1 %125, true
  %bdl.any5 = or i1 %bdl.any4, %bdl.alive5
  %bdl.alive6 = xor i1 %127, true
  %bdl.any6 = or i1 %bdl.any5, %bdl.alive6
  %bdl.alive7 = xor i1 %129, true
  %bdl.any7 = or i1 %bdl.any6, %bdl.alive7
  %bdl.alive8 = xor i1 %131, true
  %bdl.any8 = or i1 %bdl.any7, %bdl.alive8
  %bdl.alive9 = xor i1 %133, true
  %bdl.any9 = or i1 %bdl.any8, %bdl.alive9
  %bdl.alive10 = xor i1 %135, true
  %bdl.any10 = or i1 %bdl.any9, %bdl.alive10
  %bdl.alive11 = xor i1 %137, true
  %bdl.any11 = or i1 %bdl.any10, %bdl.alive11
  %bdl.alive12 = xor i1 %139, true
  %bdl.any12 = or i1 %bdl.any11, %bdl.alive12
  %bdl.alive13 = xor i1 %141, true
  %bdl.any13 = or i1 %bdl.any12, %bdl.alive13
  %bdl.alive14 = xor i1 %143, true
  %bdl.any14 = or i1 %bdl.any13, %bdl.alive14
  %bdl.alive15 = xor i1 %145, true
  %bdl.any15 = or i1 %bdl.any14, %bdl.alive15
  br i1 %bdl.any15, label %bdl.header, label %bdl.exit

bdl.exit:                                         ; preds = %bdl.lane15.merge
  %146 = zext i32 %bdl.i0 to i64
  %147 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %146
  store i32 %.02.n0, ptr %147, align 4
  %148 = zext i32 %bdl.i1 to i64
  %149 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %148
  store i32 %.02.n1, ptr %149, align 4
  %150 = zext i32 %bdl.i23 to i64
  %151 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %150
  store i32 %.02.n2, ptr %151, align 4
  %152 = zext i32 %bdl.i3 to i64
  %153 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %152
  store i32 %.02.n3, ptr %153, align 4
  %154 = zext i32 %bdl.i4 to i64
  %155 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %154
  store i32 %.02.n4, ptr %155, align 4
  %156 = zext i32 %bdl.i5 to i64
  %157 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %156
  store i32 %.02.n5, ptr %157, align 4
  %158 = zext i32 %bdl.i6 to i64
  %159 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %158
  store i32 %.02.n6, ptr %159, align 4
  %160 = zext i32 %bdl.i7 to i64
  %161 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %160
  store i32 %.02.n7, ptr %161, align 4
  %162 = zext i32 %bdl.i8 to i64
  %163 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %162
  store i32 %.02.n8, ptr %163, align 4
  %164 = zext i32 %bdl.i9 to i64
  %165 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %164
  store i32 %.02.n9, ptr %165, align 4
  %166 = zext i32 %bdl.i10 to i64
  %167 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %166
  store i32 %.02.n10, ptr %167, align 4
  %168 = zext i32 %bdl.i11 to i64
  %169 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %168
  store i32 %.02.n11, ptr %169, align 4
  %170 = zext i32 %bdl.i12 to i64
  %171 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %170
  store i32 %.02.n12, ptr %171, align 4
  %172 = zext i32 %bdl.i13 to i64
  %173 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %172
  store i32 %.02.n13, ptr %173, align 4
  %174 = zext i32 %bdl.i14 to i64
  %175 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %174
  store i32 %.02.n14, ptr %175, align 4
  %176 = zext i32 %bdl.i15 to i64
  %177 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %176
  store i32 %.02.n15, ptr %177, align 4
  %bdl.i2.next = add i32 %bdl.i2, 16
  br label %bdl.o2header

bdl.lane0.:                                       ; preds = %bdl.lane0.check
  %178 = sext i32 %114 to i64
  %179 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %178
  %180 = load i32, ptr %179, align 4
  %181 = icmp eq i32 %180, %4
  br i1 %181, label %bdl.lane0.4, label %bdl.lane0.5

bdl.lane0.4:                                      ; preds = %bdl.lane0.
  %182 = sext i32 %114 to i64
  %183 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %182
  %184 = load i32, ptr %183, align 4
  br label %bdl.lane0.5

bdl.lane0.5:                                      ; preds = %bdl.lane0.4, %bdl.lane0.
  %185 = phi i32 [ %184, %bdl.lane0.4 ], [ 0, %bdl.lane0. ]
  %186 = add i32 %.02.l0, %185
  %187 = sext i32 %114 to i64
  %188 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %187
  br label %bdl.lane0.merge, !llvm.loop !13

bdl.lane1.:                                       ; preds = %bdl.lane1.check
  %189 = sext i32 %116 to i64
  %190 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %189
  %191 = load i32, ptr %190, align 4
  %192 = icmp eq i32 %191, %11
  br i1 %192, label %bdl.lane1.6, label %bdl.lane1.7

bdl.lane1.6:                                      ; preds = %bdl.lane1.
  %193 = sext i32 %116 to i64
  %194 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %193
  %195 = load i32, ptr %194, align 4
  br label %bdl.lane1.7

bdl.lane1.7:                                      ; preds = %bdl.lane1.6, %bdl.lane1.
  %196 = phi i32 [ %195, %bdl.lane1.6 ], [ 0, %bdl.lane1. ]
  %197 = add i32 %.02.l1, %196
  %198 = sext i32 %116 to i64
  %199 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %198
  br label %bdl.lane1.merge, !llvm.loop !13

bdl.lane2.:                                       ; preds = %bdl.lane2.check
  %200 = sext i32 %118 to i64
  %201 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %200
  %202 = load i32, ptr %201, align 4
  %203 = icmp eq i32 %202, %18
  br i1 %203, label %bdl.lane2.8, label %bdl.lane2.9

bdl.lane2.8:                                      ; preds = %bdl.lane2.
  %204 = sext i32 %118 to i64
  %205 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %204
  %206 = load i32, ptr %205, align 4
  br label %bdl.lane2.9

bdl.lane2.9:                                      ; preds = %bdl.lane2.8, %bdl.lane2.
  %207 = phi i32 [ %206, %bdl.lane2.8 ], [ 0, %bdl.lane2. ]
  %208 = add i32 %.02.l2, %207
  %209 = sext i32 %118 to i64
  %210 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %209
  br label %bdl.lane2.merge, !llvm.loop !13

bdl.lane3.:                                       ; preds = %bdl.lane3.check
  %211 = sext i32 %120 to i64
  %212 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %211
  %213 = load i32, ptr %212, align 4
  %214 = icmp eq i32 %213, %25
  br i1 %214, label %bdl.lane3.10, label %bdl.lane3.11

bdl.lane3.10:                                     ; preds = %bdl.lane3.
  %215 = sext i32 %120 to i64
  %216 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %215
  %217 = load i32, ptr %216, align 4
  br label %bdl.lane3.11

bdl.lane3.11:                                     ; preds = %bdl.lane3.10, %bdl.lane3.
  %218 = phi i32 [ %217, %bdl.lane3.10 ], [ 0, %bdl.lane3. ]
  %219 = add i32 %.02.l3, %218
  %220 = sext i32 %120 to i64
  %221 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %220
  br label %bdl.lane3.merge, !llvm.loop !13

bdl.lane4.:                                       ; preds = %bdl.lane4.check
  %222 = sext i32 %122 to i64
  %223 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %222
  %224 = load i32, ptr %223, align 4
  %225 = icmp eq i32 %224, %32
  br i1 %225, label %bdl.lane4.12, label %bdl.lane4.13

bdl.lane4.12:                                     ; preds = %bdl.lane4.
  %226 = sext i32 %122 to i64
  %227 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %226
  %228 = load i32, ptr %227, align 4
  br label %bdl.lane4.13

bdl.lane4.13:                                     ; preds = %bdl.lane4.12, %bdl.lane4.
  %229 = phi i32 [ %228, %bdl.lane4.12 ], [ 0, %bdl.lane4. ]
  %230 = add i32 %.02.l4, %229
  %231 = sext i32 %122 to i64
  %232 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %231
  br label %bdl.lane4.merge, !llvm.loop !13

bdl.lane5.:                                       ; preds = %bdl.lane5.check
  %233 = sext i32 %124 to i64
  %234 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %233
  %235 = load i32, ptr %234, align 4
  %236 = icmp eq i32 %235, %39
  br i1 %236, label %bdl.lane5.14, label %bdl.lane5.15

bdl.lane5.14:                                     ; preds = %bdl.lane5.
  %237 = sext i32 %124 to i64
  %238 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %237
  %239 = load i32, ptr %238, align 4
  br label %bdl.lane5.15

bdl.lane5.15:                                     ; preds = %bdl.lane5.14, %bdl.lane5.
  %240 = phi i32 [ %239, %bdl.lane5.14 ], [ 0, %bdl.lane5. ]
  %241 = add i32 %.02.l5, %240
  %242 = sext i32 %124 to i64
  %243 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %242
  br label %bdl.lane5.merge, !llvm.loop !13

bdl.lane6.:                                       ; preds = %bdl.lane6.check
  %244 = sext i32 %126 to i64
  %245 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %244
  %246 = load i32, ptr %245, align 4
  %247 = icmp eq i32 %246, %46
  br i1 %247, label %bdl.lane6.16, label %bdl.lane6.17

bdl.lane6.16:                                     ; preds = %bdl.lane6.
  %248 = sext i32 %126 to i64
  %249 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %248
  %250 = load i32, ptr %249, align 4
  br label %bdl.lane6.17

bdl.lane6.17:                                     ; preds = %bdl.lane6.16, %bdl.lane6.
  %251 = phi i32 [ %250, %bdl.lane6.16 ], [ 0, %bdl.lane6. ]
  %252 = add i32 %.02.l6, %251
  %253 = sext i32 %126 to i64
  %254 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %253
  br label %bdl.lane6.merge, !llvm.loop !13

bdl.lane7.:                                       ; preds = %bdl.lane7.check
  %255 = sext i32 %128 to i64
  %256 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %255
  %257 = load i32, ptr %256, align 4
  %258 = icmp eq i32 %257, %53
  br i1 %258, label %bdl.lane7.18, label %bdl.lane7.19

bdl.lane7.18:                                     ; preds = %bdl.lane7.
  %259 = sext i32 %128 to i64
  %260 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %259
  %261 = load i32, ptr %260, align 4
  br label %bdl.lane7.19

bdl.lane7.19:                                     ; preds = %bdl.lane7.18, %bdl.lane7.
  %262 = phi i32 [ %261, %bdl.lane7.18 ], [ 0, %bdl.lane7. ]
  %263 = add i32 %.02.l7, %262
  %264 = sext i32 %128 to i64
  %265 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %264
  br label %bdl.lane7.merge, !llvm.loop !13

bdl.lane8.:                                       ; preds = %bdl.lane8.check
  %266 = sext i32 %130 to i64
  %267 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %266
  %268 = load i32, ptr %267, align 4
  %269 = icmp eq i32 %268, %60
  br i1 %269, label %bdl.lane8.20, label %bdl.lane8.21

bdl.lane8.20:                                     ; preds = %bdl.lane8.
  %270 = sext i32 %130 to i64
  %271 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %270
  %272 = load i32, ptr %271, align 4
  br label %bdl.lane8.21

bdl.lane8.21:                                     ; preds = %bdl.lane8.20, %bdl.lane8.
  %273 = phi i32 [ %272, %bdl.lane8.20 ], [ 0, %bdl.lane8. ]
  %274 = add i32 %.02.l8, %273
  %275 = sext i32 %130 to i64
  %276 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %275
  br label %bdl.lane8.merge, !llvm.loop !13

bdl.lane9.:                                       ; preds = %bdl.lane9.check
  %277 = sext i32 %132 to i64
  %278 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %277
  %279 = load i32, ptr %278, align 4
  %280 = icmp eq i32 %279, %67
  br i1 %280, label %bdl.lane9.22, label %bdl.lane9.23

bdl.lane9.22:                                     ; preds = %bdl.lane9.
  %281 = sext i32 %132 to i64
  %282 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %281
  %283 = load i32, ptr %282, align 4
  br label %bdl.lane9.23

bdl.lane9.23:                                     ; preds = %bdl.lane9.22, %bdl.lane9.
  %284 = phi i32 [ %283, %bdl.lane9.22 ], [ 0, %bdl.lane9. ]
  %285 = add i32 %.02.l9, %284
  %286 = sext i32 %132 to i64
  %287 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %286
  br label %bdl.lane9.merge, !llvm.loop !13

bdl.lane10.:                                      ; preds = %bdl.lane10.check
  %288 = sext i32 %134 to i64
  %289 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %288
  %290 = load i32, ptr %289, align 4
  %291 = icmp eq i32 %290, %74
  br i1 %291, label %bdl.lane10.24, label %bdl.lane10.25

bdl.lane10.24:                                    ; preds = %bdl.lane10.
  %292 = sext i32 %134 to i64
  %293 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %292
  %294 = load i32, ptr %293, align 4
  br label %bdl.lane10.25

bdl.lane10.25:                                    ; preds = %bdl.lane10.24, %bdl.lane10.
  %295 = phi i32 [ %294, %bdl.lane10.24 ], [ 0, %bdl.lane10. ]
  %296 = add i32 %.02.l10, %295
  %297 = sext i32 %134 to i64
  %298 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %297
  br label %bdl.lane10.merge, !llvm.loop !13

bdl.lane11.:                                      ; preds = %bdl.lane11.check
  %299 = sext i32 %136 to i64
  %300 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %299
  %301 = load i32, ptr %300, align 4
  %302 = icmp eq i32 %301, %81
  br i1 %302, label %bdl.lane11.26, label %bdl.lane11.27

bdl.lane11.26:                                    ; preds = %bdl.lane11.
  %303 = sext i32 %136 to i64
  %304 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %303
  %305 = load i32, ptr %304, align 4
  br label %bdl.lane11.27

bdl.lane11.27:                                    ; preds = %bdl.lane11.26, %bdl.lane11.
  %306 = phi i32 [ %305, %bdl.lane11.26 ], [ 0, %bdl.lane11. ]
  %307 = add i32 %.02.l11, %306
  %308 = sext i32 %136 to i64
  %309 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %308
  br label %bdl.lane11.merge, !llvm.loop !13

bdl.lane12.:                                      ; preds = %bdl.lane12.check
  %310 = sext i32 %138 to i64
  %311 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %310
  %312 = load i32, ptr %311, align 4
  %313 = icmp eq i32 %312, %88
  br i1 %313, label %bdl.lane12.28, label %bdl.lane12.29

bdl.lane12.28:                                    ; preds = %bdl.lane12.
  %314 = sext i32 %138 to i64
  %315 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %314
  %316 = load i32, ptr %315, align 4
  br label %bdl.lane12.29

bdl.lane12.29:                                    ; preds = %bdl.lane12.28, %bdl.lane12.
  %317 = phi i32 [ %316, %bdl.lane12.28 ], [ 0, %bdl.lane12. ]
  %318 = add i32 %.02.l12, %317
  %319 = sext i32 %138 to i64
  %320 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %319
  br label %bdl.lane12.merge, !llvm.loop !13

bdl.lane13.:                                      ; preds = %bdl.lane13.check
  %321 = sext i32 %140 to i64
  %322 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %321
  %323 = load i32, ptr %322, align 4
  %324 = icmp eq i32 %323, %95
  br i1 %324, label %bdl.lane13.30, label %bdl.lane13.31

bdl.lane13.30:                                    ; preds = %bdl.lane13.
  %325 = sext i32 %140 to i64
  %326 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %325
  %327 = load i32, ptr %326, align 4
  br label %bdl.lane13.31

bdl.lane13.31:                                    ; preds = %bdl.lane13.30, %bdl.lane13.
  %328 = phi i32 [ %327, %bdl.lane13.30 ], [ 0, %bdl.lane13. ]
  %329 = add i32 %.02.l13, %328
  %330 = sext i32 %140 to i64
  %331 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %330
  br label %bdl.lane13.merge, !llvm.loop !13

bdl.lane14.:                                      ; preds = %bdl.lane14.check
  %332 = sext i32 %142 to i64
  %333 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %332
  %334 = load i32, ptr %333, align 4
  %335 = icmp eq i32 %334, %102
  br i1 %335, label %bdl.lane14.32, label %bdl.lane14.33

bdl.lane14.32:                                    ; preds = %bdl.lane14.
  %336 = sext i32 %142 to i64
  %337 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %336
  %338 = load i32, ptr %337, align 4
  br label %bdl.lane14.33

bdl.lane14.33:                                    ; preds = %bdl.lane14.32, %bdl.lane14.
  %339 = phi i32 [ %338, %bdl.lane14.32 ], [ 0, %bdl.lane14. ]
  %340 = add i32 %.02.l14, %339
  %341 = sext i32 %142 to i64
  %342 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %341
  br label %bdl.lane14.merge, !llvm.loop !13

bdl.lane15.:                                      ; preds = %bdl.lane15.check
  %343 = sext i32 %144 to i64
  %344 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %343
  %345 = load i32, ptr %344, align 4
  %346 = icmp eq i32 %345, %109
  br i1 %346, label %bdl.lane15.34, label %bdl.lane15.35

bdl.lane15.34:                                    ; preds = %bdl.lane15.
  %347 = sext i32 %144 to i64
  %348 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %347
  %349 = load i32, ptr %348, align 4
  br label %bdl.lane15.35

bdl.lane15.35:                                    ; preds = %bdl.lane15.34, %bdl.lane15.
  %350 = phi i32 [ %349, %bdl.lane15.34 ], [ 0, %bdl.lane15. ]
  %351 = add i32 %.02.l15, %350
  %352 = sext i32 %144 to i64
  %353 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %352
  br label %bdl.lane15.merge, !llvm.loop !13

354:                                              ; preds = %bdl.o2totail, %379
  %.0 = phi i32 [ %382, %379 ], [ %bdl.i2, %bdl.o2totail ]
  %355 = icmp ult i32 %.0, 1048576
  br i1 %355, label %356, label %383

356:                                              ; preds = %354
  %357 = zext i32 %.0 to i64
  %358 = getelementptr inbounds i32, ptr %0, i64 %357
  %359 = load i32, ptr %358, align 4
  %360 = mul i32 %359, 227761
  %361 = and i32 %360, 262143
  %362 = zext i32 %361 to i64
  %363 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %362
  br label %364

364:                                              ; preds = %374, %356
  %.02 = phi i32 [ 0, %356 ], [ %376, %374 ]
  %.01.in = phi ptr [ %363, %356 ], [ %378, %374 ]
  %.01 = load i32, ptr %.01.in, align 4
  %.not = icmp eq i32 %.01, -1
  br i1 %.not, label %379, label %365

365:                                              ; preds = %364
  %366 = sext i32 %.01 to i64
  %367 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %366
  %368 = load i32, ptr %367, align 4
  %369 = icmp eq i32 %368, %359
  br i1 %369, label %370, label %374

370:                                              ; preds = %365
  %371 = sext i32 %.01 to i64
  %372 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %371
  %373 = load i32, ptr %372, align 4
  br label %374

374:                                              ; preds = %365, %370
  %375 = phi i32 [ %373, %370 ], [ 0, %365 ]
  %376 = add i32 %.02, %375
  %377 = sext i32 %.01 to i64
  %378 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %377
  br label %364, !llvm.loop !13

379:                                              ; preds = %364
  %380 = zext i32 %.0 to i64
  %381 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %380
  store i32 %.02, ptr %381, align 4
  %382 = add nuw nsw i32 %.0, 1
  br label %354, !llvm.loop !14

383:                                              ; preds = %354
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
  br label %8, !llvm.loop !15

.loopexit:                                        ; preds = %27
  br label %26, !llvm.loop !16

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
  br label %27, !llvm.loop !17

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
  br label %64, !llvm.loop !18

75:                                               ; preds = %64
  %76 = add nuw nsw i32 %.08, 1
  br label %6, !llvm.loop !19

77:                                               ; preds = %6
  %78 = mul nsw i32 %5, %1
  br label %bdl.o2header

bdl.o2header:                                     ; preds = %77, %bdl.exit
  %bdl.i2 = phi i32 [ %78, %77 ], [ %bdl.i2.next, %bdl.exit ]
  %bdl.iK = add i32 %bdl.i2, 16
  %bdl.canbatch = icmp sle i32 %bdl.iK, 1048576
  br i1 %bdl.canbatch, label %bdl.o2body, label %bdl.o2totail

bdl.o2totail:                                     ; preds = %bdl.o2header
  br label %431

bdl.o2body:                                       ; preds = %bdl.o2header
  %bdl.i0 = add i32 %bdl.i2, 0
  %bdl.i1 = add i32 %bdl.i2, 1
  %bdl.i215 = add i32 %bdl.i2, 2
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
  %79 = sext i32 %bdl.i0 to i64
  %80 = getelementptr inbounds i32, ptr %0, i64 %79
  %81 = load i32, ptr %80, align 4
  %82 = mul i32 %81, 227761
  %83 = and i32 %82, 262143
  %84 = zext i32 %83 to i64
  %85 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %84
  %86 = sext i32 %bdl.i1 to i64
  %87 = getelementptr inbounds i32, ptr %0, i64 %86
  %88 = load i32, ptr %87, align 4
  %89 = mul i32 %88, 227761
  %90 = and i32 %89, 262143
  %91 = zext i32 %90 to i64
  %92 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %91
  %93 = sext i32 %bdl.i215 to i64
  %94 = getelementptr inbounds i32, ptr %0, i64 %93
  %95 = load i32, ptr %94, align 4
  %96 = mul i32 %95, 227761
  %97 = and i32 %96, 262143
  %98 = zext i32 %97 to i64
  %99 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %98
  %100 = sext i32 %bdl.i3 to i64
  %101 = getelementptr inbounds i32, ptr %0, i64 %100
  %102 = load i32, ptr %101, align 4
  %103 = mul i32 %102, 227761
  %104 = and i32 %103, 262143
  %105 = zext i32 %104 to i64
  %106 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %105
  %107 = sext i32 %bdl.i4 to i64
  %108 = getelementptr inbounds i32, ptr %0, i64 %107
  %109 = load i32, ptr %108, align 4
  %110 = mul i32 %109, 227761
  %111 = and i32 %110, 262143
  %112 = zext i32 %111 to i64
  %113 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %112
  %114 = sext i32 %bdl.i5 to i64
  %115 = getelementptr inbounds i32, ptr %0, i64 %114
  %116 = load i32, ptr %115, align 4
  %117 = mul i32 %116, 227761
  %118 = and i32 %117, 262143
  %119 = zext i32 %118 to i64
  %120 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %119
  %121 = sext i32 %bdl.i6 to i64
  %122 = getelementptr inbounds i32, ptr %0, i64 %121
  %123 = load i32, ptr %122, align 4
  %124 = mul i32 %123, 227761
  %125 = and i32 %124, 262143
  %126 = zext i32 %125 to i64
  %127 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %126
  %128 = sext i32 %bdl.i7 to i64
  %129 = getelementptr inbounds i32, ptr %0, i64 %128
  %130 = load i32, ptr %129, align 4
  %131 = mul i32 %130, 227761
  %132 = and i32 %131, 262143
  %133 = zext i32 %132 to i64
  %134 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %133
  %135 = sext i32 %bdl.i8 to i64
  %136 = getelementptr inbounds i32, ptr %0, i64 %135
  %137 = load i32, ptr %136, align 4
  %138 = mul i32 %137, 227761
  %139 = and i32 %138, 262143
  %140 = zext i32 %139 to i64
  %141 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %140
  %142 = sext i32 %bdl.i9 to i64
  %143 = getelementptr inbounds i32, ptr %0, i64 %142
  %144 = load i32, ptr %143, align 4
  %145 = mul i32 %144, 227761
  %146 = and i32 %145, 262143
  %147 = zext i32 %146 to i64
  %148 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %147
  %149 = sext i32 %bdl.i10 to i64
  %150 = getelementptr inbounds i32, ptr %0, i64 %149
  %151 = load i32, ptr %150, align 4
  %152 = mul i32 %151, 227761
  %153 = and i32 %152, 262143
  %154 = zext i32 %153 to i64
  %155 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %154
  %156 = sext i32 %bdl.i11 to i64
  %157 = getelementptr inbounds i32, ptr %0, i64 %156
  %158 = load i32, ptr %157, align 4
  %159 = mul i32 %158, 227761
  %160 = and i32 %159, 262143
  %161 = zext i32 %160 to i64
  %162 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %161
  %163 = sext i32 %bdl.i12 to i64
  %164 = getelementptr inbounds i32, ptr %0, i64 %163
  %165 = load i32, ptr %164, align 4
  %166 = mul i32 %165, 227761
  %167 = and i32 %166, 262143
  %168 = zext i32 %167 to i64
  %169 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %168
  %170 = sext i32 %bdl.i13 to i64
  %171 = getelementptr inbounds i32, ptr %0, i64 %170
  %172 = load i32, ptr %171, align 4
  %173 = mul i32 %172, 227761
  %174 = and i32 %173, 262143
  %175 = zext i32 %174 to i64
  %176 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %175
  %177 = sext i32 %bdl.i14 to i64
  %178 = getelementptr inbounds i32, ptr %0, i64 %177
  %179 = load i32, ptr %178, align 4
  %180 = mul i32 %179, 227761
  %181 = and i32 %180, 262143
  %182 = zext i32 %181 to i64
  %183 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %182
  %184 = sext i32 %bdl.i15 to i64
  %185 = getelementptr inbounds i32, ptr %0, i64 %184
  %186 = load i32, ptr %185, align 4
  %187 = mul i32 %186, 227761
  %188 = and i32 %187, 262143
  %189 = zext i32 %188 to i64
  %190 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %189
  br label %bdl.header

bdl.header:                                       ; preds = %bdl.lane15.merge, %bdl.o2body
  %.03.in.l0 = phi ptr [ %85, %bdl.o2body ], [ %.03.in.n0, %bdl.lane15.merge ]
  %.03.in.l1 = phi ptr [ %92, %bdl.o2body ], [ %.03.in.n1, %bdl.lane15.merge ]
  %.03.in.l2 = phi ptr [ %99, %bdl.o2body ], [ %.03.in.n2, %bdl.lane15.merge ]
  %.03.in.l3 = phi ptr [ %106, %bdl.o2body ], [ %.03.in.n3, %bdl.lane15.merge ]
  %.03.in.l4 = phi ptr [ %113, %bdl.o2body ], [ %.03.in.n4, %bdl.lane15.merge ]
  %.03.in.l5 = phi ptr [ %120, %bdl.o2body ], [ %.03.in.n5, %bdl.lane15.merge ]
  %.03.in.l6 = phi ptr [ %127, %bdl.o2body ], [ %.03.in.n6, %bdl.lane15.merge ]
  %.03.in.l7 = phi ptr [ %134, %bdl.o2body ], [ %.03.in.n7, %bdl.lane15.merge ]
  %.03.in.l8 = phi ptr [ %141, %bdl.o2body ], [ %.03.in.n8, %bdl.lane15.merge ]
  %.03.in.l9 = phi ptr [ %148, %bdl.o2body ], [ %.03.in.n9, %bdl.lane15.merge ]
  %.03.in.l10 = phi ptr [ %155, %bdl.o2body ], [ %.03.in.n10, %bdl.lane15.merge ]
  %.03.in.l11 = phi ptr [ %162, %bdl.o2body ], [ %.03.in.n11, %bdl.lane15.merge ]
  %.03.in.l12 = phi ptr [ %169, %bdl.o2body ], [ %.03.in.n12, %bdl.lane15.merge ]
  %.03.in.l13 = phi ptr [ %176, %bdl.o2body ], [ %.03.in.n13, %bdl.lane15.merge ]
  %.03.in.l14 = phi ptr [ %183, %bdl.o2body ], [ %.03.in.n14, %bdl.lane15.merge ]
  %.03.in.l15 = phi ptr [ %190, %bdl.o2body ], [ %.03.in.n15, %bdl.lane15.merge ]
  %.02.l0 = phi i32 [ 0, %bdl.o2body ], [ %.02.n0, %bdl.lane15.merge ]
  %.02.l1 = phi i32 [ 0, %bdl.o2body ], [ %.02.n1, %bdl.lane15.merge ]
  %.02.l2 = phi i32 [ 0, %bdl.o2body ], [ %.02.n2, %bdl.lane15.merge ]
  %.02.l3 = phi i32 [ 0, %bdl.o2body ], [ %.02.n3, %bdl.lane15.merge ]
  %.02.l4 = phi i32 [ 0, %bdl.o2body ], [ %.02.n4, %bdl.lane15.merge ]
  %.02.l5 = phi i32 [ 0, %bdl.o2body ], [ %.02.n5, %bdl.lane15.merge ]
  %.02.l6 = phi i32 [ 0, %bdl.o2body ], [ %.02.n6, %bdl.lane15.merge ]
  %.02.l7 = phi i32 [ 0, %bdl.o2body ], [ %.02.n7, %bdl.lane15.merge ]
  %.02.l8 = phi i32 [ 0, %bdl.o2body ], [ %.02.n8, %bdl.lane15.merge ]
  %.02.l9 = phi i32 [ 0, %bdl.o2body ], [ %.02.n9, %bdl.lane15.merge ]
  %.02.l10 = phi i32 [ 0, %bdl.o2body ], [ %.02.n10, %bdl.lane15.merge ]
  %.02.l11 = phi i32 [ 0, %bdl.o2body ], [ %.02.n11, %bdl.lane15.merge ]
  %.02.l12 = phi i32 [ 0, %bdl.o2body ], [ %.02.n12, %bdl.lane15.merge ]
  %.02.l13 = phi i32 [ 0, %bdl.o2body ], [ %.02.n13, %bdl.lane15.merge ]
  %.02.l14 = phi i32 [ 0, %bdl.o2body ], [ %.02.n14, %bdl.lane15.merge ]
  %.02.l15 = phi i32 [ 0, %bdl.o2body ], [ %.02.n15, %bdl.lane15.merge ]
  br label %bdl.lane0.check

bdl.lane0.check:                                  ; preds = %bdl.header
  %191 = load i32, ptr %.03.in.l0, align 4
  %192 = icmp eq i32 %191, -1
  br i1 %192, label %bdl.lane0.merge, label %bdl.lane0.

bdl.lane0.merge:                                  ; preds = %bdl.lane0.check, %bdl.lane0.17
  %.03.in.n0 = phi ptr [ %265, %bdl.lane0.17 ], [ %.03.in.l0, %bdl.lane0.check ]
  %.02.n0 = phi i32 [ %263, %bdl.lane0.17 ], [ %.02.l0, %bdl.lane0.check ]
  br label %bdl.lane1.check

bdl.lane1.check:                                  ; preds = %bdl.lane0.merge
  %193 = load i32, ptr %.03.in.l1, align 4
  %194 = icmp eq i32 %193, -1
  br i1 %194, label %bdl.lane1.merge, label %bdl.lane1.

bdl.lane1.merge:                                  ; preds = %bdl.lane1.check, %bdl.lane1.19
  %.03.in.n1 = phi ptr [ %276, %bdl.lane1.19 ], [ %.03.in.l1, %bdl.lane1.check ]
  %.02.n1 = phi i32 [ %274, %bdl.lane1.19 ], [ %.02.l1, %bdl.lane1.check ]
  br label %bdl.lane2.check

bdl.lane2.check:                                  ; preds = %bdl.lane1.merge
  %195 = load i32, ptr %.03.in.l2, align 4
  %196 = icmp eq i32 %195, -1
  br i1 %196, label %bdl.lane2.merge, label %bdl.lane2.

bdl.lane2.merge:                                  ; preds = %bdl.lane2.check, %bdl.lane2.21
  %.03.in.n2 = phi ptr [ %287, %bdl.lane2.21 ], [ %.03.in.l2, %bdl.lane2.check ]
  %.02.n2 = phi i32 [ %285, %bdl.lane2.21 ], [ %.02.l2, %bdl.lane2.check ]
  br label %bdl.lane3.check

bdl.lane3.check:                                  ; preds = %bdl.lane2.merge
  %197 = load i32, ptr %.03.in.l3, align 4
  %198 = icmp eq i32 %197, -1
  br i1 %198, label %bdl.lane3.merge, label %bdl.lane3.

bdl.lane3.merge:                                  ; preds = %bdl.lane3.check, %bdl.lane3.23
  %.03.in.n3 = phi ptr [ %298, %bdl.lane3.23 ], [ %.03.in.l3, %bdl.lane3.check ]
  %.02.n3 = phi i32 [ %296, %bdl.lane3.23 ], [ %.02.l3, %bdl.lane3.check ]
  br label %bdl.lane4.check

bdl.lane4.check:                                  ; preds = %bdl.lane3.merge
  %199 = load i32, ptr %.03.in.l4, align 4
  %200 = icmp eq i32 %199, -1
  br i1 %200, label %bdl.lane4.merge, label %bdl.lane4.

bdl.lane4.merge:                                  ; preds = %bdl.lane4.check, %bdl.lane4.25
  %.03.in.n4 = phi ptr [ %309, %bdl.lane4.25 ], [ %.03.in.l4, %bdl.lane4.check ]
  %.02.n4 = phi i32 [ %307, %bdl.lane4.25 ], [ %.02.l4, %bdl.lane4.check ]
  br label %bdl.lane5.check

bdl.lane5.check:                                  ; preds = %bdl.lane4.merge
  %201 = load i32, ptr %.03.in.l5, align 4
  %202 = icmp eq i32 %201, -1
  br i1 %202, label %bdl.lane5.merge, label %bdl.lane5.

bdl.lane5.merge:                                  ; preds = %bdl.lane5.check, %bdl.lane5.27
  %.03.in.n5 = phi ptr [ %320, %bdl.lane5.27 ], [ %.03.in.l5, %bdl.lane5.check ]
  %.02.n5 = phi i32 [ %318, %bdl.lane5.27 ], [ %.02.l5, %bdl.lane5.check ]
  br label %bdl.lane6.check

bdl.lane6.check:                                  ; preds = %bdl.lane5.merge
  %203 = load i32, ptr %.03.in.l6, align 4
  %204 = icmp eq i32 %203, -1
  br i1 %204, label %bdl.lane6.merge, label %bdl.lane6.

bdl.lane6.merge:                                  ; preds = %bdl.lane6.check, %bdl.lane6.29
  %.03.in.n6 = phi ptr [ %331, %bdl.lane6.29 ], [ %.03.in.l6, %bdl.lane6.check ]
  %.02.n6 = phi i32 [ %329, %bdl.lane6.29 ], [ %.02.l6, %bdl.lane6.check ]
  br label %bdl.lane7.check

bdl.lane7.check:                                  ; preds = %bdl.lane6.merge
  %205 = load i32, ptr %.03.in.l7, align 4
  %206 = icmp eq i32 %205, -1
  br i1 %206, label %bdl.lane7.merge, label %bdl.lane7.

bdl.lane7.merge:                                  ; preds = %bdl.lane7.check, %bdl.lane7.31
  %.03.in.n7 = phi ptr [ %342, %bdl.lane7.31 ], [ %.03.in.l7, %bdl.lane7.check ]
  %.02.n7 = phi i32 [ %340, %bdl.lane7.31 ], [ %.02.l7, %bdl.lane7.check ]
  br label %bdl.lane8.check

bdl.lane8.check:                                  ; preds = %bdl.lane7.merge
  %207 = load i32, ptr %.03.in.l8, align 4
  %208 = icmp eq i32 %207, -1
  br i1 %208, label %bdl.lane8.merge, label %bdl.lane8.

bdl.lane8.merge:                                  ; preds = %bdl.lane8.check, %bdl.lane8.33
  %.03.in.n8 = phi ptr [ %353, %bdl.lane8.33 ], [ %.03.in.l8, %bdl.lane8.check ]
  %.02.n8 = phi i32 [ %351, %bdl.lane8.33 ], [ %.02.l8, %bdl.lane8.check ]
  br label %bdl.lane9.check

bdl.lane9.check:                                  ; preds = %bdl.lane8.merge
  %209 = load i32, ptr %.03.in.l9, align 4
  %210 = icmp eq i32 %209, -1
  br i1 %210, label %bdl.lane9.merge, label %bdl.lane9.

bdl.lane9.merge:                                  ; preds = %bdl.lane9.check, %bdl.lane9.35
  %.03.in.n9 = phi ptr [ %364, %bdl.lane9.35 ], [ %.03.in.l9, %bdl.lane9.check ]
  %.02.n9 = phi i32 [ %362, %bdl.lane9.35 ], [ %.02.l9, %bdl.lane9.check ]
  br label %bdl.lane10.check

bdl.lane10.check:                                 ; preds = %bdl.lane9.merge
  %211 = load i32, ptr %.03.in.l10, align 4
  %212 = icmp eq i32 %211, -1
  br i1 %212, label %bdl.lane10.merge, label %bdl.lane10.

bdl.lane10.merge:                                 ; preds = %bdl.lane10.check, %bdl.lane10.37
  %.03.in.n10 = phi ptr [ %375, %bdl.lane10.37 ], [ %.03.in.l10, %bdl.lane10.check ]
  %.02.n10 = phi i32 [ %373, %bdl.lane10.37 ], [ %.02.l10, %bdl.lane10.check ]
  br label %bdl.lane11.check

bdl.lane11.check:                                 ; preds = %bdl.lane10.merge
  %213 = load i32, ptr %.03.in.l11, align 4
  %214 = icmp eq i32 %213, -1
  br i1 %214, label %bdl.lane11.merge, label %bdl.lane11.

bdl.lane11.merge:                                 ; preds = %bdl.lane11.check, %bdl.lane11.39
  %.03.in.n11 = phi ptr [ %386, %bdl.lane11.39 ], [ %.03.in.l11, %bdl.lane11.check ]
  %.02.n11 = phi i32 [ %384, %bdl.lane11.39 ], [ %.02.l11, %bdl.lane11.check ]
  br label %bdl.lane12.check

bdl.lane12.check:                                 ; preds = %bdl.lane11.merge
  %215 = load i32, ptr %.03.in.l12, align 4
  %216 = icmp eq i32 %215, -1
  br i1 %216, label %bdl.lane12.merge, label %bdl.lane12.

bdl.lane12.merge:                                 ; preds = %bdl.lane12.check, %bdl.lane12.41
  %.03.in.n12 = phi ptr [ %397, %bdl.lane12.41 ], [ %.03.in.l12, %bdl.lane12.check ]
  %.02.n12 = phi i32 [ %395, %bdl.lane12.41 ], [ %.02.l12, %bdl.lane12.check ]
  br label %bdl.lane13.check

bdl.lane13.check:                                 ; preds = %bdl.lane12.merge
  %217 = load i32, ptr %.03.in.l13, align 4
  %218 = icmp eq i32 %217, -1
  br i1 %218, label %bdl.lane13.merge, label %bdl.lane13.

bdl.lane13.merge:                                 ; preds = %bdl.lane13.check, %bdl.lane13.43
  %.03.in.n13 = phi ptr [ %408, %bdl.lane13.43 ], [ %.03.in.l13, %bdl.lane13.check ]
  %.02.n13 = phi i32 [ %406, %bdl.lane13.43 ], [ %.02.l13, %bdl.lane13.check ]
  br label %bdl.lane14.check

bdl.lane14.check:                                 ; preds = %bdl.lane13.merge
  %219 = load i32, ptr %.03.in.l14, align 4
  %220 = icmp eq i32 %219, -1
  br i1 %220, label %bdl.lane14.merge, label %bdl.lane14.

bdl.lane14.merge:                                 ; preds = %bdl.lane14.check, %bdl.lane14.45
  %.03.in.n14 = phi ptr [ %419, %bdl.lane14.45 ], [ %.03.in.l14, %bdl.lane14.check ]
  %.02.n14 = phi i32 [ %417, %bdl.lane14.45 ], [ %.02.l14, %bdl.lane14.check ]
  br label %bdl.lane15.check

bdl.lane15.check:                                 ; preds = %bdl.lane14.merge
  %221 = load i32, ptr %.03.in.l15, align 4
  %222 = icmp eq i32 %221, -1
  br i1 %222, label %bdl.lane15.merge, label %bdl.lane15.

bdl.lane15.merge:                                 ; preds = %bdl.lane15.check, %bdl.lane15.47
  %.03.in.n15 = phi ptr [ %430, %bdl.lane15.47 ], [ %.03.in.l15, %bdl.lane15.check ]
  %.02.n15 = phi i32 [ %428, %bdl.lane15.47 ], [ %.02.l15, %bdl.lane15.check ]
  %bdl.alive0 = xor i1 %192, true
  %bdl.alive1 = xor i1 %194, true
  %bdl.any1 = or i1 %bdl.alive0, %bdl.alive1
  %bdl.alive2 = xor i1 %196, true
  %bdl.any2 = or i1 %bdl.any1, %bdl.alive2
  %bdl.alive3 = xor i1 %198, true
  %bdl.any3 = or i1 %bdl.any2, %bdl.alive3
  %bdl.alive4 = xor i1 %200, true
  %bdl.any4 = or i1 %bdl.any3, %bdl.alive4
  %bdl.alive5 = xor i1 %202, true
  %bdl.any5 = or i1 %bdl.any4, %bdl.alive5
  %bdl.alive6 = xor i1 %204, true
  %bdl.any6 = or i1 %bdl.any5, %bdl.alive6
  %bdl.alive7 = xor i1 %206, true
  %bdl.any7 = or i1 %bdl.any6, %bdl.alive7
  %bdl.alive8 = xor i1 %208, true
  %bdl.any8 = or i1 %bdl.any7, %bdl.alive8
  %bdl.alive9 = xor i1 %210, true
  %bdl.any9 = or i1 %bdl.any8, %bdl.alive9
  %bdl.alive10 = xor i1 %212, true
  %bdl.any10 = or i1 %bdl.any9, %bdl.alive10
  %bdl.alive11 = xor i1 %214, true
  %bdl.any11 = or i1 %bdl.any10, %bdl.alive11
  %bdl.alive12 = xor i1 %216, true
  %bdl.any12 = or i1 %bdl.any11, %bdl.alive12
  %bdl.alive13 = xor i1 %218, true
  %bdl.any13 = or i1 %bdl.any12, %bdl.alive13
  %bdl.alive14 = xor i1 %220, true
  %bdl.any14 = or i1 %bdl.any13, %bdl.alive14
  %bdl.alive15 = xor i1 %222, true
  %bdl.any15 = or i1 %bdl.any14, %bdl.alive15
  br i1 %bdl.any15, label %bdl.header, label %bdl.exit

bdl.exit:                                         ; preds = %bdl.lane15.merge
  %223 = sext i32 %bdl.i0 to i64
  %224 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %223
  store i32 %.02.n0, ptr %224, align 4
  %225 = sext i32 %bdl.i1 to i64
  %226 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %225
  store i32 %.02.n1, ptr %226, align 4
  %227 = sext i32 %bdl.i215 to i64
  %228 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %227
  store i32 %.02.n2, ptr %228, align 4
  %229 = sext i32 %bdl.i3 to i64
  %230 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %229
  store i32 %.02.n3, ptr %230, align 4
  %231 = sext i32 %bdl.i4 to i64
  %232 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %231
  store i32 %.02.n4, ptr %232, align 4
  %233 = sext i32 %bdl.i5 to i64
  %234 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %233
  store i32 %.02.n5, ptr %234, align 4
  %235 = sext i32 %bdl.i6 to i64
  %236 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %235
  store i32 %.02.n6, ptr %236, align 4
  %237 = sext i32 %bdl.i7 to i64
  %238 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %237
  store i32 %.02.n7, ptr %238, align 4
  %239 = sext i32 %bdl.i8 to i64
  %240 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %239
  store i32 %.02.n8, ptr %240, align 4
  %241 = sext i32 %bdl.i9 to i64
  %242 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %241
  store i32 %.02.n9, ptr %242, align 4
  %243 = sext i32 %bdl.i10 to i64
  %244 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %243
  store i32 %.02.n10, ptr %244, align 4
  %245 = sext i32 %bdl.i11 to i64
  %246 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %245
  store i32 %.02.n11, ptr %246, align 4
  %247 = sext i32 %bdl.i12 to i64
  %248 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %247
  store i32 %.02.n12, ptr %248, align 4
  %249 = sext i32 %bdl.i13 to i64
  %250 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %249
  store i32 %.02.n13, ptr %250, align 4
  %251 = sext i32 %bdl.i14 to i64
  %252 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %251
  store i32 %.02.n14, ptr %252, align 4
  %253 = sext i32 %bdl.i15 to i64
  %254 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %253
  store i32 %.02.n15, ptr %254, align 4
  %bdl.i2.next = add i32 %bdl.i2, 16
  br label %bdl.o2header

bdl.lane0.:                                       ; preds = %bdl.lane0.check
  %255 = sext i32 %191 to i64
  %256 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %255
  %257 = load i32, ptr %256, align 4
  %258 = icmp eq i32 %257, %81
  br i1 %258, label %bdl.lane0.16, label %bdl.lane0.17

bdl.lane0.16:                                     ; preds = %bdl.lane0.
  %259 = sext i32 %191 to i64
  %260 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %259
  %261 = load i32, ptr %260, align 4
  %262 = add i32 %.02.l0, %261
  br label %bdl.lane0.17

bdl.lane0.17:                                     ; preds = %bdl.lane0., %bdl.lane0.16
  %263 = phi i32 [ %262, %bdl.lane0.16 ], [ %.02.l0, %bdl.lane0. ]
  %264 = sext i32 %191 to i64
  %265 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %264
  br label %bdl.lane0.merge, !llvm.loop !11

bdl.lane1.:                                       ; preds = %bdl.lane1.check
  %266 = sext i32 %193 to i64
  %267 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %266
  %268 = load i32, ptr %267, align 4
  %269 = icmp eq i32 %268, %88
  br i1 %269, label %bdl.lane1.18, label %bdl.lane1.19

bdl.lane1.18:                                     ; preds = %bdl.lane1.
  %270 = sext i32 %193 to i64
  %271 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %270
  %272 = load i32, ptr %271, align 4
  %273 = add i32 %.02.l1, %272
  br label %bdl.lane1.19

bdl.lane1.19:                                     ; preds = %bdl.lane1., %bdl.lane1.18
  %274 = phi i32 [ %273, %bdl.lane1.18 ], [ %.02.l1, %bdl.lane1. ]
  %275 = sext i32 %193 to i64
  %276 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %275
  br label %bdl.lane1.merge, !llvm.loop !11

bdl.lane2.:                                       ; preds = %bdl.lane2.check
  %277 = sext i32 %195 to i64
  %278 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %277
  %279 = load i32, ptr %278, align 4
  %280 = icmp eq i32 %279, %95
  br i1 %280, label %bdl.lane2.20, label %bdl.lane2.21

bdl.lane2.20:                                     ; preds = %bdl.lane2.
  %281 = sext i32 %195 to i64
  %282 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %281
  %283 = load i32, ptr %282, align 4
  %284 = add i32 %.02.l2, %283
  br label %bdl.lane2.21

bdl.lane2.21:                                     ; preds = %bdl.lane2., %bdl.lane2.20
  %285 = phi i32 [ %284, %bdl.lane2.20 ], [ %.02.l2, %bdl.lane2. ]
  %286 = sext i32 %195 to i64
  %287 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %286
  br label %bdl.lane2.merge, !llvm.loop !11

bdl.lane3.:                                       ; preds = %bdl.lane3.check
  %288 = sext i32 %197 to i64
  %289 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %288
  %290 = load i32, ptr %289, align 4
  %291 = icmp eq i32 %290, %102
  br i1 %291, label %bdl.lane3.22, label %bdl.lane3.23

bdl.lane3.22:                                     ; preds = %bdl.lane3.
  %292 = sext i32 %197 to i64
  %293 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %292
  %294 = load i32, ptr %293, align 4
  %295 = add i32 %.02.l3, %294
  br label %bdl.lane3.23

bdl.lane3.23:                                     ; preds = %bdl.lane3., %bdl.lane3.22
  %296 = phi i32 [ %295, %bdl.lane3.22 ], [ %.02.l3, %bdl.lane3. ]
  %297 = sext i32 %197 to i64
  %298 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %297
  br label %bdl.lane3.merge, !llvm.loop !11

bdl.lane4.:                                       ; preds = %bdl.lane4.check
  %299 = sext i32 %199 to i64
  %300 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %299
  %301 = load i32, ptr %300, align 4
  %302 = icmp eq i32 %301, %109
  br i1 %302, label %bdl.lane4.24, label %bdl.lane4.25

bdl.lane4.24:                                     ; preds = %bdl.lane4.
  %303 = sext i32 %199 to i64
  %304 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %303
  %305 = load i32, ptr %304, align 4
  %306 = add i32 %.02.l4, %305
  br label %bdl.lane4.25

bdl.lane4.25:                                     ; preds = %bdl.lane4., %bdl.lane4.24
  %307 = phi i32 [ %306, %bdl.lane4.24 ], [ %.02.l4, %bdl.lane4. ]
  %308 = sext i32 %199 to i64
  %309 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %308
  br label %bdl.lane4.merge, !llvm.loop !11

bdl.lane5.:                                       ; preds = %bdl.lane5.check
  %310 = sext i32 %201 to i64
  %311 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %310
  %312 = load i32, ptr %311, align 4
  %313 = icmp eq i32 %312, %116
  br i1 %313, label %bdl.lane5.26, label %bdl.lane5.27

bdl.lane5.26:                                     ; preds = %bdl.lane5.
  %314 = sext i32 %201 to i64
  %315 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %314
  %316 = load i32, ptr %315, align 4
  %317 = add i32 %.02.l5, %316
  br label %bdl.lane5.27

bdl.lane5.27:                                     ; preds = %bdl.lane5., %bdl.lane5.26
  %318 = phi i32 [ %317, %bdl.lane5.26 ], [ %.02.l5, %bdl.lane5. ]
  %319 = sext i32 %201 to i64
  %320 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %319
  br label %bdl.lane5.merge, !llvm.loop !11

bdl.lane6.:                                       ; preds = %bdl.lane6.check
  %321 = sext i32 %203 to i64
  %322 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %321
  %323 = load i32, ptr %322, align 4
  %324 = icmp eq i32 %323, %123
  br i1 %324, label %bdl.lane6.28, label %bdl.lane6.29

bdl.lane6.28:                                     ; preds = %bdl.lane6.
  %325 = sext i32 %203 to i64
  %326 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %325
  %327 = load i32, ptr %326, align 4
  %328 = add i32 %.02.l6, %327
  br label %bdl.lane6.29

bdl.lane6.29:                                     ; preds = %bdl.lane6., %bdl.lane6.28
  %329 = phi i32 [ %328, %bdl.lane6.28 ], [ %.02.l6, %bdl.lane6. ]
  %330 = sext i32 %203 to i64
  %331 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %330
  br label %bdl.lane6.merge, !llvm.loop !11

bdl.lane7.:                                       ; preds = %bdl.lane7.check
  %332 = sext i32 %205 to i64
  %333 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %332
  %334 = load i32, ptr %333, align 4
  %335 = icmp eq i32 %334, %130
  br i1 %335, label %bdl.lane7.30, label %bdl.lane7.31

bdl.lane7.30:                                     ; preds = %bdl.lane7.
  %336 = sext i32 %205 to i64
  %337 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %336
  %338 = load i32, ptr %337, align 4
  %339 = add i32 %.02.l7, %338
  br label %bdl.lane7.31

bdl.lane7.31:                                     ; preds = %bdl.lane7., %bdl.lane7.30
  %340 = phi i32 [ %339, %bdl.lane7.30 ], [ %.02.l7, %bdl.lane7. ]
  %341 = sext i32 %205 to i64
  %342 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %341
  br label %bdl.lane7.merge, !llvm.loop !11

bdl.lane8.:                                       ; preds = %bdl.lane8.check
  %343 = sext i32 %207 to i64
  %344 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %343
  %345 = load i32, ptr %344, align 4
  %346 = icmp eq i32 %345, %137
  br i1 %346, label %bdl.lane8.32, label %bdl.lane8.33

bdl.lane8.32:                                     ; preds = %bdl.lane8.
  %347 = sext i32 %207 to i64
  %348 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %347
  %349 = load i32, ptr %348, align 4
  %350 = add i32 %.02.l8, %349
  br label %bdl.lane8.33

bdl.lane8.33:                                     ; preds = %bdl.lane8., %bdl.lane8.32
  %351 = phi i32 [ %350, %bdl.lane8.32 ], [ %.02.l8, %bdl.lane8. ]
  %352 = sext i32 %207 to i64
  %353 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %352
  br label %bdl.lane8.merge, !llvm.loop !11

bdl.lane9.:                                       ; preds = %bdl.lane9.check
  %354 = sext i32 %209 to i64
  %355 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %354
  %356 = load i32, ptr %355, align 4
  %357 = icmp eq i32 %356, %144
  br i1 %357, label %bdl.lane9.34, label %bdl.lane9.35

bdl.lane9.34:                                     ; preds = %bdl.lane9.
  %358 = sext i32 %209 to i64
  %359 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %358
  %360 = load i32, ptr %359, align 4
  %361 = add i32 %.02.l9, %360
  br label %bdl.lane9.35

bdl.lane9.35:                                     ; preds = %bdl.lane9., %bdl.lane9.34
  %362 = phi i32 [ %361, %bdl.lane9.34 ], [ %.02.l9, %bdl.lane9. ]
  %363 = sext i32 %209 to i64
  %364 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %363
  br label %bdl.lane9.merge, !llvm.loop !11

bdl.lane10.:                                      ; preds = %bdl.lane10.check
  %365 = sext i32 %211 to i64
  %366 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %365
  %367 = load i32, ptr %366, align 4
  %368 = icmp eq i32 %367, %151
  br i1 %368, label %bdl.lane10.36, label %bdl.lane10.37

bdl.lane10.36:                                    ; preds = %bdl.lane10.
  %369 = sext i32 %211 to i64
  %370 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %369
  %371 = load i32, ptr %370, align 4
  %372 = add i32 %.02.l10, %371
  br label %bdl.lane10.37

bdl.lane10.37:                                    ; preds = %bdl.lane10., %bdl.lane10.36
  %373 = phi i32 [ %372, %bdl.lane10.36 ], [ %.02.l10, %bdl.lane10. ]
  %374 = sext i32 %211 to i64
  %375 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %374
  br label %bdl.lane10.merge, !llvm.loop !11

bdl.lane11.:                                      ; preds = %bdl.lane11.check
  %376 = sext i32 %213 to i64
  %377 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %376
  %378 = load i32, ptr %377, align 4
  %379 = icmp eq i32 %378, %158
  br i1 %379, label %bdl.lane11.38, label %bdl.lane11.39

bdl.lane11.38:                                    ; preds = %bdl.lane11.
  %380 = sext i32 %213 to i64
  %381 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %380
  %382 = load i32, ptr %381, align 4
  %383 = add i32 %.02.l11, %382
  br label %bdl.lane11.39

bdl.lane11.39:                                    ; preds = %bdl.lane11., %bdl.lane11.38
  %384 = phi i32 [ %383, %bdl.lane11.38 ], [ %.02.l11, %bdl.lane11. ]
  %385 = sext i32 %213 to i64
  %386 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %385
  br label %bdl.lane11.merge, !llvm.loop !11

bdl.lane12.:                                      ; preds = %bdl.lane12.check
  %387 = sext i32 %215 to i64
  %388 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %387
  %389 = load i32, ptr %388, align 4
  %390 = icmp eq i32 %389, %165
  br i1 %390, label %bdl.lane12.40, label %bdl.lane12.41

bdl.lane12.40:                                    ; preds = %bdl.lane12.
  %391 = sext i32 %215 to i64
  %392 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %391
  %393 = load i32, ptr %392, align 4
  %394 = add i32 %.02.l12, %393
  br label %bdl.lane12.41

bdl.lane12.41:                                    ; preds = %bdl.lane12., %bdl.lane12.40
  %395 = phi i32 [ %394, %bdl.lane12.40 ], [ %.02.l12, %bdl.lane12. ]
  %396 = sext i32 %215 to i64
  %397 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %396
  br label %bdl.lane12.merge, !llvm.loop !11

bdl.lane13.:                                      ; preds = %bdl.lane13.check
  %398 = sext i32 %217 to i64
  %399 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %398
  %400 = load i32, ptr %399, align 4
  %401 = icmp eq i32 %400, %172
  br i1 %401, label %bdl.lane13.42, label %bdl.lane13.43

bdl.lane13.42:                                    ; preds = %bdl.lane13.
  %402 = sext i32 %217 to i64
  %403 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %402
  %404 = load i32, ptr %403, align 4
  %405 = add i32 %.02.l13, %404
  br label %bdl.lane13.43

bdl.lane13.43:                                    ; preds = %bdl.lane13., %bdl.lane13.42
  %406 = phi i32 [ %405, %bdl.lane13.42 ], [ %.02.l13, %bdl.lane13. ]
  %407 = sext i32 %217 to i64
  %408 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %407
  br label %bdl.lane13.merge, !llvm.loop !11

bdl.lane14.:                                      ; preds = %bdl.lane14.check
  %409 = sext i32 %219 to i64
  %410 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %409
  %411 = load i32, ptr %410, align 4
  %412 = icmp eq i32 %411, %179
  br i1 %412, label %bdl.lane14.44, label %bdl.lane14.45

bdl.lane14.44:                                    ; preds = %bdl.lane14.
  %413 = sext i32 %219 to i64
  %414 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %413
  %415 = load i32, ptr %414, align 4
  %416 = add i32 %.02.l14, %415
  br label %bdl.lane14.45

bdl.lane14.45:                                    ; preds = %bdl.lane14., %bdl.lane14.44
  %417 = phi i32 [ %416, %bdl.lane14.44 ], [ %.02.l14, %bdl.lane14. ]
  %418 = sext i32 %219 to i64
  %419 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %418
  br label %bdl.lane14.merge, !llvm.loop !11

bdl.lane15.:                                      ; preds = %bdl.lane15.check
  %420 = sext i32 %221 to i64
  %421 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %420
  %422 = load i32, ptr %421, align 4
  %423 = icmp eq i32 %422, %186
  br i1 %423, label %bdl.lane15.46, label %bdl.lane15.47

bdl.lane15.46:                                    ; preds = %bdl.lane15.
  %424 = sext i32 %221 to i64
  %425 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %424
  %426 = load i32, ptr %425, align 4
  %427 = add i32 %.02.l15, %426
  br label %bdl.lane15.47

bdl.lane15.47:                                    ; preds = %bdl.lane15., %bdl.lane15.46
  %428 = phi i32 [ %427, %bdl.lane15.46 ], [ %.02.l15, %bdl.lane15. ]
  %429 = sext i32 %221 to i64
  %430 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %429
  br label %bdl.lane15.merge, !llvm.loop !11

431:                                              ; preds = %bdl.o2totail, %455
  %.0 = phi i32 [ %458, %455 ], [ %bdl.i2, %bdl.o2totail ]
  %432 = icmp slt i32 %.0, 1048576
  br i1 %432, label %433, label %459

433:                                              ; preds = %431
  %434 = sext i32 %.0 to i64
  %435 = getelementptr inbounds i32, ptr %0, i64 %434
  %436 = load i32, ptr %435, align 4
  %437 = mul i32 %436, 227761
  %438 = and i32 %437, 262143
  %439 = zext i32 %438 to i64
  %440 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %439
  br label %441

441:                                              ; preds = %452, %433
  %.03.in = phi ptr [ %440, %433 ], [ %454, %452 ]
  %.02 = phi i32 [ 0, %433 ], [ %.1, %452 ]
  %.03 = load i32, ptr %.03.in, align 4
  %.not = icmp eq i32 %.03, -1
  br i1 %.not, label %455, label %442

442:                                              ; preds = %441
  %443 = sext i32 %.03 to i64
  %444 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %443
  %445 = load i32, ptr %444, align 4
  %446 = icmp eq i32 %445, %436
  br i1 %446, label %447, label %452

447:                                              ; preds = %442
  %448 = sext i32 %.03 to i64
  %449 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %448
  %450 = load i32, ptr %449, align 4
  %451 = add i32 %.02, %450
  br label %452

452:                                              ; preds = %447, %442
  %.1 = phi i32 [ %451, %447 ], [ %.02, %442 ]
  %453 = sext i32 %.03 to i64
  %454 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %453
  br label %441, !llvm.loop !11

455:                                              ; preds = %441
  %456 = sext i32 %.0 to i64
  %457 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %456
  store i32 %.02, ptr %457, align 4
  %458 = add nsw i32 %.0, 1
  br label %431, !llvm.loop !20

459:                                              ; preds = %431
  ret void
}

declare i32 @printf(ptr noundef, ...) #2

declare i32 @clock_gettime(i32 noundef, ptr noundef) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #4

attributes #0 = { noinline nounwind ssp uwtable(sync) "frame-pointer"="non-leaf" "no-trapping-math"="true" "probe-stack"="__chkstk_darwin" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #1 = { nounwind "frame-pointer"="non-leaf" "no-trapping-math"="true" "probe-stack"="__chkstk_darwin" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #2 = { "frame-pointer"="non-leaf" "no-trapping-math"="true" "probe-stack"="__chkstk_darwin" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #3 = { allocsize(0) "frame-pointer"="non-leaf" "no-trapping-math"="true" "probe-stack"="__chkstk_darwin" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+altnzcv,+bti,+ccdp,+ccidx,+ccpp,+complxnum,+crc,+dit,+dotprod,+flagm,+fp-armv8,+fp16fml,+fptoint,+fullfp16,+jsconv,+lse,+neon,+pauth,+perfmon,+predres,+ras,+rcpc,+rdm,+sb,+sha2,+sha3,+specrestrict,+ssbs,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a" }
attributes #4 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #5 = { nounwind }
attributes #6 = { nounwind allocsize(0) }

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
!18 = distinct !{!18, !7}
!19 = distinct !{!19, !7}
!20 = distinct !{!20, !7}
