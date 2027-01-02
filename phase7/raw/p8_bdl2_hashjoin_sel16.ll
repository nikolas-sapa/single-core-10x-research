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
  br label %338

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
  br i1 %115, label %bdl.lane0.merge, label %bdl.lane0.hop

bdl.lane0.merge:                                  ; preds = %bdl.lane0.check, %bdl.lane0.hop
  %.02.n0 = phi i32 [ %bdl.fused0, %bdl.lane0.hop ], [ %.02.l0, %bdl.lane0.check ]
  %.01.in.n0 = phi ptr [ %187, %bdl.lane0.hop ], [ %.01.in.l0, %bdl.lane0.check ]
  br label %bdl.lane1.check

bdl.lane1.check:                                  ; preds = %bdl.lane0.merge
  %116 = load i32, ptr %.01.in.l1, align 4
  %117 = icmp eq i32 %116, -1
  br i1 %117, label %bdl.lane1.merge, label %bdl.lane1.hop

bdl.lane1.merge:                                  ; preds = %bdl.lane1.check, %bdl.lane1.hop
  %.02.n1 = phi i32 [ %bdl.fused1, %bdl.lane1.hop ], [ %.02.l1, %bdl.lane1.check ]
  %.01.in.n1 = phi ptr [ %197, %bdl.lane1.hop ], [ %.01.in.l1, %bdl.lane1.check ]
  br label %bdl.lane2.check

bdl.lane2.check:                                  ; preds = %bdl.lane1.merge
  %118 = load i32, ptr %.01.in.l2, align 4
  %119 = icmp eq i32 %118, -1
  br i1 %119, label %bdl.lane2.merge, label %bdl.lane2.hop

bdl.lane2.merge:                                  ; preds = %bdl.lane2.check, %bdl.lane2.hop
  %.02.n2 = phi i32 [ %bdl.fused2, %bdl.lane2.hop ], [ %.02.l2, %bdl.lane2.check ]
  %.01.in.n2 = phi ptr [ %207, %bdl.lane2.hop ], [ %.01.in.l2, %bdl.lane2.check ]
  br label %bdl.lane3.check

bdl.lane3.check:                                  ; preds = %bdl.lane2.merge
  %120 = load i32, ptr %.01.in.l3, align 4
  %121 = icmp eq i32 %120, -1
  br i1 %121, label %bdl.lane3.merge, label %bdl.lane3.hop

bdl.lane3.merge:                                  ; preds = %bdl.lane3.check, %bdl.lane3.hop
  %.02.n3 = phi i32 [ %bdl.fused3, %bdl.lane3.hop ], [ %.02.l3, %bdl.lane3.check ]
  %.01.in.n3 = phi ptr [ %217, %bdl.lane3.hop ], [ %.01.in.l3, %bdl.lane3.check ]
  br label %bdl.lane4.check

bdl.lane4.check:                                  ; preds = %bdl.lane3.merge
  %122 = load i32, ptr %.01.in.l4, align 4
  %123 = icmp eq i32 %122, -1
  br i1 %123, label %bdl.lane4.merge, label %bdl.lane4.hop

bdl.lane4.merge:                                  ; preds = %bdl.lane4.check, %bdl.lane4.hop
  %.02.n4 = phi i32 [ %bdl.fused4, %bdl.lane4.hop ], [ %.02.l4, %bdl.lane4.check ]
  %.01.in.n4 = phi ptr [ %227, %bdl.lane4.hop ], [ %.01.in.l4, %bdl.lane4.check ]
  br label %bdl.lane5.check

bdl.lane5.check:                                  ; preds = %bdl.lane4.merge
  %124 = load i32, ptr %.01.in.l5, align 4
  %125 = icmp eq i32 %124, -1
  br i1 %125, label %bdl.lane5.merge, label %bdl.lane5.hop

bdl.lane5.merge:                                  ; preds = %bdl.lane5.check, %bdl.lane5.hop
  %.02.n5 = phi i32 [ %bdl.fused5, %bdl.lane5.hop ], [ %.02.l5, %bdl.lane5.check ]
  %.01.in.n5 = phi ptr [ %237, %bdl.lane5.hop ], [ %.01.in.l5, %bdl.lane5.check ]
  br label %bdl.lane6.check

bdl.lane6.check:                                  ; preds = %bdl.lane5.merge
  %126 = load i32, ptr %.01.in.l6, align 4
  %127 = icmp eq i32 %126, -1
  br i1 %127, label %bdl.lane6.merge, label %bdl.lane6.hop

bdl.lane6.merge:                                  ; preds = %bdl.lane6.check, %bdl.lane6.hop
  %.02.n6 = phi i32 [ %bdl.fused6, %bdl.lane6.hop ], [ %.02.l6, %bdl.lane6.check ]
  %.01.in.n6 = phi ptr [ %247, %bdl.lane6.hop ], [ %.01.in.l6, %bdl.lane6.check ]
  br label %bdl.lane7.check

bdl.lane7.check:                                  ; preds = %bdl.lane6.merge
  %128 = load i32, ptr %.01.in.l7, align 4
  %129 = icmp eq i32 %128, -1
  br i1 %129, label %bdl.lane7.merge, label %bdl.lane7.hop

bdl.lane7.merge:                                  ; preds = %bdl.lane7.check, %bdl.lane7.hop
  %.02.n7 = phi i32 [ %bdl.fused7, %bdl.lane7.hop ], [ %.02.l7, %bdl.lane7.check ]
  %.01.in.n7 = phi ptr [ %257, %bdl.lane7.hop ], [ %.01.in.l7, %bdl.lane7.check ]
  br label %bdl.lane8.check

bdl.lane8.check:                                  ; preds = %bdl.lane7.merge
  %130 = load i32, ptr %.01.in.l8, align 4
  %131 = icmp eq i32 %130, -1
  br i1 %131, label %bdl.lane8.merge, label %bdl.lane8.hop

bdl.lane8.merge:                                  ; preds = %bdl.lane8.check, %bdl.lane8.hop
  %.02.n8 = phi i32 [ %bdl.fused8, %bdl.lane8.hop ], [ %.02.l8, %bdl.lane8.check ]
  %.01.in.n8 = phi ptr [ %267, %bdl.lane8.hop ], [ %.01.in.l8, %bdl.lane8.check ]
  br label %bdl.lane9.check

bdl.lane9.check:                                  ; preds = %bdl.lane8.merge
  %132 = load i32, ptr %.01.in.l9, align 4
  %133 = icmp eq i32 %132, -1
  br i1 %133, label %bdl.lane9.merge, label %bdl.lane9.hop

bdl.lane9.merge:                                  ; preds = %bdl.lane9.check, %bdl.lane9.hop
  %.02.n9 = phi i32 [ %bdl.fused9, %bdl.lane9.hop ], [ %.02.l9, %bdl.lane9.check ]
  %.01.in.n9 = phi ptr [ %277, %bdl.lane9.hop ], [ %.01.in.l9, %bdl.lane9.check ]
  br label %bdl.lane10.check

bdl.lane10.check:                                 ; preds = %bdl.lane9.merge
  %134 = load i32, ptr %.01.in.l10, align 4
  %135 = icmp eq i32 %134, -1
  br i1 %135, label %bdl.lane10.merge, label %bdl.lane10.hop

bdl.lane10.merge:                                 ; preds = %bdl.lane10.check, %bdl.lane10.hop
  %.02.n10 = phi i32 [ %bdl.fused10, %bdl.lane10.hop ], [ %.02.l10, %bdl.lane10.check ]
  %.01.in.n10 = phi ptr [ %287, %bdl.lane10.hop ], [ %.01.in.l10, %bdl.lane10.check ]
  br label %bdl.lane11.check

bdl.lane11.check:                                 ; preds = %bdl.lane10.merge
  %136 = load i32, ptr %.01.in.l11, align 4
  %137 = icmp eq i32 %136, -1
  br i1 %137, label %bdl.lane11.merge, label %bdl.lane11.hop

bdl.lane11.merge:                                 ; preds = %bdl.lane11.check, %bdl.lane11.hop
  %.02.n11 = phi i32 [ %bdl.fused11, %bdl.lane11.hop ], [ %.02.l11, %bdl.lane11.check ]
  %.01.in.n11 = phi ptr [ %297, %bdl.lane11.hop ], [ %.01.in.l11, %bdl.lane11.check ]
  br label %bdl.lane12.check

bdl.lane12.check:                                 ; preds = %bdl.lane11.merge
  %138 = load i32, ptr %.01.in.l12, align 4
  %139 = icmp eq i32 %138, -1
  br i1 %139, label %bdl.lane12.merge, label %bdl.lane12.hop

bdl.lane12.merge:                                 ; preds = %bdl.lane12.check, %bdl.lane12.hop
  %.02.n12 = phi i32 [ %bdl.fused12, %bdl.lane12.hop ], [ %.02.l12, %bdl.lane12.check ]
  %.01.in.n12 = phi ptr [ %307, %bdl.lane12.hop ], [ %.01.in.l12, %bdl.lane12.check ]
  br label %bdl.lane13.check

bdl.lane13.check:                                 ; preds = %bdl.lane12.merge
  %140 = load i32, ptr %.01.in.l13, align 4
  %141 = icmp eq i32 %140, -1
  br i1 %141, label %bdl.lane13.merge, label %bdl.lane13.hop

bdl.lane13.merge:                                 ; preds = %bdl.lane13.check, %bdl.lane13.hop
  %.02.n13 = phi i32 [ %bdl.fused13, %bdl.lane13.hop ], [ %.02.l13, %bdl.lane13.check ]
  %.01.in.n13 = phi ptr [ %317, %bdl.lane13.hop ], [ %.01.in.l13, %bdl.lane13.check ]
  br label %bdl.lane14.check

bdl.lane14.check:                                 ; preds = %bdl.lane13.merge
  %142 = load i32, ptr %.01.in.l14, align 4
  %143 = icmp eq i32 %142, -1
  br i1 %143, label %bdl.lane14.merge, label %bdl.lane14.hop

bdl.lane14.merge:                                 ; preds = %bdl.lane14.check, %bdl.lane14.hop
  %.02.n14 = phi i32 [ %bdl.fused14, %bdl.lane14.hop ], [ %.02.l14, %bdl.lane14.check ]
  %.01.in.n14 = phi ptr [ %327, %bdl.lane14.hop ], [ %.01.in.l14, %bdl.lane14.check ]
  br label %bdl.lane15.check

bdl.lane15.check:                                 ; preds = %bdl.lane14.merge
  %144 = load i32, ptr %.01.in.l15, align 4
  %145 = icmp eq i32 %144, -1
  br i1 %145, label %bdl.lane15.merge, label %bdl.lane15.hop

bdl.lane15.merge:                                 ; preds = %bdl.lane15.check, %bdl.lane15.hop
  %.02.n15 = phi i32 [ %bdl.fused15, %bdl.lane15.hop ], [ %.02.l15, %bdl.lane15.check ]
  %.01.in.n15 = phi ptr [ %337, %bdl.lane15.hop ], [ %.01.in.l15, %bdl.lane15.check ]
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

bdl.lane0.hop:                                    ; preds = %bdl.lane0.check
  %178 = sext i32 %114 to i64
  %179 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %178
  %180 = load i32, ptr %179, align 4
  %181 = icmp eq i32 %180, %4
  %182 = sext i32 %114 to i64
  %183 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %182
  %184 = load i32, ptr %183, align 4
  %185 = add i32 %.02.l0, %184
  %bdl.fused0 = select i1 %181, i32 %185, i32 %.02.l0
  %186 = sext i32 %114 to i64
  %187 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %186
  br label %bdl.lane0.merge

bdl.lane1.hop:                                    ; preds = %bdl.lane1.check
  %188 = sext i32 %116 to i64
  %189 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %188
  %190 = load i32, ptr %189, align 4
  %191 = icmp eq i32 %190, %11
  %192 = sext i32 %116 to i64
  %193 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %192
  %194 = load i32, ptr %193, align 4
  %195 = add i32 %.02.l1, %194
  %bdl.fused1 = select i1 %191, i32 %195, i32 %.02.l1
  %196 = sext i32 %116 to i64
  %197 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %196
  br label %bdl.lane1.merge

bdl.lane2.hop:                                    ; preds = %bdl.lane2.check
  %198 = sext i32 %118 to i64
  %199 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %198
  %200 = load i32, ptr %199, align 4
  %201 = icmp eq i32 %200, %18
  %202 = sext i32 %118 to i64
  %203 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %202
  %204 = load i32, ptr %203, align 4
  %205 = add i32 %.02.l2, %204
  %bdl.fused2 = select i1 %201, i32 %205, i32 %.02.l2
  %206 = sext i32 %118 to i64
  %207 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %206
  br label %bdl.lane2.merge

bdl.lane3.hop:                                    ; preds = %bdl.lane3.check
  %208 = sext i32 %120 to i64
  %209 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %208
  %210 = load i32, ptr %209, align 4
  %211 = icmp eq i32 %210, %25
  %212 = sext i32 %120 to i64
  %213 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %212
  %214 = load i32, ptr %213, align 4
  %215 = add i32 %.02.l3, %214
  %bdl.fused3 = select i1 %211, i32 %215, i32 %.02.l3
  %216 = sext i32 %120 to i64
  %217 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %216
  br label %bdl.lane3.merge

bdl.lane4.hop:                                    ; preds = %bdl.lane4.check
  %218 = sext i32 %122 to i64
  %219 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %218
  %220 = load i32, ptr %219, align 4
  %221 = icmp eq i32 %220, %32
  %222 = sext i32 %122 to i64
  %223 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %222
  %224 = load i32, ptr %223, align 4
  %225 = add i32 %.02.l4, %224
  %bdl.fused4 = select i1 %221, i32 %225, i32 %.02.l4
  %226 = sext i32 %122 to i64
  %227 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %226
  br label %bdl.lane4.merge

bdl.lane5.hop:                                    ; preds = %bdl.lane5.check
  %228 = sext i32 %124 to i64
  %229 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %228
  %230 = load i32, ptr %229, align 4
  %231 = icmp eq i32 %230, %39
  %232 = sext i32 %124 to i64
  %233 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %232
  %234 = load i32, ptr %233, align 4
  %235 = add i32 %.02.l5, %234
  %bdl.fused5 = select i1 %231, i32 %235, i32 %.02.l5
  %236 = sext i32 %124 to i64
  %237 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %236
  br label %bdl.lane5.merge

bdl.lane6.hop:                                    ; preds = %bdl.lane6.check
  %238 = sext i32 %126 to i64
  %239 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %238
  %240 = load i32, ptr %239, align 4
  %241 = icmp eq i32 %240, %46
  %242 = sext i32 %126 to i64
  %243 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %242
  %244 = load i32, ptr %243, align 4
  %245 = add i32 %.02.l6, %244
  %bdl.fused6 = select i1 %241, i32 %245, i32 %.02.l6
  %246 = sext i32 %126 to i64
  %247 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %246
  br label %bdl.lane6.merge

bdl.lane7.hop:                                    ; preds = %bdl.lane7.check
  %248 = sext i32 %128 to i64
  %249 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %248
  %250 = load i32, ptr %249, align 4
  %251 = icmp eq i32 %250, %53
  %252 = sext i32 %128 to i64
  %253 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %252
  %254 = load i32, ptr %253, align 4
  %255 = add i32 %.02.l7, %254
  %bdl.fused7 = select i1 %251, i32 %255, i32 %.02.l7
  %256 = sext i32 %128 to i64
  %257 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %256
  br label %bdl.lane7.merge

bdl.lane8.hop:                                    ; preds = %bdl.lane8.check
  %258 = sext i32 %130 to i64
  %259 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %258
  %260 = load i32, ptr %259, align 4
  %261 = icmp eq i32 %260, %60
  %262 = sext i32 %130 to i64
  %263 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %262
  %264 = load i32, ptr %263, align 4
  %265 = add i32 %.02.l8, %264
  %bdl.fused8 = select i1 %261, i32 %265, i32 %.02.l8
  %266 = sext i32 %130 to i64
  %267 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %266
  br label %bdl.lane8.merge

bdl.lane9.hop:                                    ; preds = %bdl.lane9.check
  %268 = sext i32 %132 to i64
  %269 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %268
  %270 = load i32, ptr %269, align 4
  %271 = icmp eq i32 %270, %67
  %272 = sext i32 %132 to i64
  %273 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %272
  %274 = load i32, ptr %273, align 4
  %275 = add i32 %.02.l9, %274
  %bdl.fused9 = select i1 %271, i32 %275, i32 %.02.l9
  %276 = sext i32 %132 to i64
  %277 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %276
  br label %bdl.lane9.merge

bdl.lane10.hop:                                   ; preds = %bdl.lane10.check
  %278 = sext i32 %134 to i64
  %279 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %278
  %280 = load i32, ptr %279, align 4
  %281 = icmp eq i32 %280, %74
  %282 = sext i32 %134 to i64
  %283 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %282
  %284 = load i32, ptr %283, align 4
  %285 = add i32 %.02.l10, %284
  %bdl.fused10 = select i1 %281, i32 %285, i32 %.02.l10
  %286 = sext i32 %134 to i64
  %287 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %286
  br label %bdl.lane10.merge

bdl.lane11.hop:                                   ; preds = %bdl.lane11.check
  %288 = sext i32 %136 to i64
  %289 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %288
  %290 = load i32, ptr %289, align 4
  %291 = icmp eq i32 %290, %81
  %292 = sext i32 %136 to i64
  %293 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %292
  %294 = load i32, ptr %293, align 4
  %295 = add i32 %.02.l11, %294
  %bdl.fused11 = select i1 %291, i32 %295, i32 %.02.l11
  %296 = sext i32 %136 to i64
  %297 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %296
  br label %bdl.lane11.merge

bdl.lane12.hop:                                   ; preds = %bdl.lane12.check
  %298 = sext i32 %138 to i64
  %299 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %298
  %300 = load i32, ptr %299, align 4
  %301 = icmp eq i32 %300, %88
  %302 = sext i32 %138 to i64
  %303 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %302
  %304 = load i32, ptr %303, align 4
  %305 = add i32 %.02.l12, %304
  %bdl.fused12 = select i1 %301, i32 %305, i32 %.02.l12
  %306 = sext i32 %138 to i64
  %307 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %306
  br label %bdl.lane12.merge

bdl.lane13.hop:                                   ; preds = %bdl.lane13.check
  %308 = sext i32 %140 to i64
  %309 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %308
  %310 = load i32, ptr %309, align 4
  %311 = icmp eq i32 %310, %95
  %312 = sext i32 %140 to i64
  %313 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %312
  %314 = load i32, ptr %313, align 4
  %315 = add i32 %.02.l13, %314
  %bdl.fused13 = select i1 %311, i32 %315, i32 %.02.l13
  %316 = sext i32 %140 to i64
  %317 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %316
  br label %bdl.lane13.merge

bdl.lane14.hop:                                   ; preds = %bdl.lane14.check
  %318 = sext i32 %142 to i64
  %319 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %318
  %320 = load i32, ptr %319, align 4
  %321 = icmp eq i32 %320, %102
  %322 = sext i32 %142 to i64
  %323 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %322
  %324 = load i32, ptr %323, align 4
  %325 = add i32 %.02.l14, %324
  %bdl.fused14 = select i1 %321, i32 %325, i32 %.02.l14
  %326 = sext i32 %142 to i64
  %327 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %326
  br label %bdl.lane14.merge

bdl.lane15.hop:                                   ; preds = %bdl.lane15.check
  %328 = sext i32 %144 to i64
  %329 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %328
  %330 = load i32, ptr %329, align 4
  %331 = icmp eq i32 %330, %109
  %332 = sext i32 %144 to i64
  %333 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %332
  %334 = load i32, ptr %333, align 4
  %335 = add i32 %.02.l15, %334
  %bdl.fused15 = select i1 %331, i32 %335, i32 %.02.l15
  %336 = sext i32 %144 to i64
  %337 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %336
  br label %bdl.lane15.merge

338:                                              ; preds = %bdl.o2totail, %362
  %.0 = phi i32 [ %365, %362 ], [ %bdl.i2, %bdl.o2totail ]
  %339 = icmp ult i32 %.0, 1048576
  br i1 %339, label %340, label %366

340:                                              ; preds = %338
  %341 = zext i32 %.0 to i64
  %342 = getelementptr inbounds i32, ptr %0, i64 %341
  %343 = load i32, ptr %342, align 4
  %344 = mul i32 %343, 227761
  %345 = and i32 %344, 262143
  %346 = zext i32 %345 to i64
  %347 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %346
  br label %348

348:                                              ; preds = %359, %340
  %.02 = phi i32 [ 0, %340 ], [ %.1, %359 ]
  %.01.in = phi ptr [ %347, %340 ], [ %361, %359 ]
  %.01 = load i32, ptr %.01.in, align 4
  %.not = icmp eq i32 %.01, -1
  br i1 %.not, label %362, label %349

349:                                              ; preds = %348
  %350 = sext i32 %.01 to i64
  %351 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %350
  %352 = load i32, ptr %351, align 4
  %353 = icmp eq i32 %352, %343
  br i1 %353, label %354, label %359

354:                                              ; preds = %349
  %355 = sext i32 %.01 to i64
  %356 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %355
  %357 = load i32, ptr %356, align 4
  %358 = add i32 %.02, %357
  br label %359

359:                                              ; preds = %354, %349
  %.1 = phi i32 [ %358, %354 ], [ %.02, %349 ]
  %360 = sext i32 %.01 to i64
  %361 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %360
  br label %348, !llvm.loop !11

362:                                              ; preds = %348
  %363 = zext i32 %.0 to i64
  %364 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %363
  store i32 %.02, ptr %364, align 4
  %365 = add nuw nsw i32 %.0, 1
  br label %338, !llvm.loop !12

366:                                              ; preds = %338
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
  br label %338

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
  br i1 %115, label %bdl.lane0.merge, label %bdl.lane0.hop

bdl.lane0.merge:                                  ; preds = %bdl.lane0.check, %bdl.lane0.hop
  %.02.n0 = phi i32 [ %185, %bdl.lane0.hop ], [ %.02.l0, %bdl.lane0.check ]
  %.01.in.n0 = phi ptr [ %187, %bdl.lane0.hop ], [ %.01.in.l0, %bdl.lane0.check ]
  br label %bdl.lane1.check

bdl.lane1.check:                                  ; preds = %bdl.lane0.merge
  %116 = load i32, ptr %.01.in.l1, align 4
  %117 = icmp eq i32 %116, -1
  br i1 %117, label %bdl.lane1.merge, label %bdl.lane1.hop

bdl.lane1.merge:                                  ; preds = %bdl.lane1.check, %bdl.lane1.hop
  %.02.n1 = phi i32 [ %195, %bdl.lane1.hop ], [ %.02.l1, %bdl.lane1.check ]
  %.01.in.n1 = phi ptr [ %197, %bdl.lane1.hop ], [ %.01.in.l1, %bdl.lane1.check ]
  br label %bdl.lane2.check

bdl.lane2.check:                                  ; preds = %bdl.lane1.merge
  %118 = load i32, ptr %.01.in.l2, align 4
  %119 = icmp eq i32 %118, -1
  br i1 %119, label %bdl.lane2.merge, label %bdl.lane2.hop

bdl.lane2.merge:                                  ; preds = %bdl.lane2.check, %bdl.lane2.hop
  %.02.n2 = phi i32 [ %205, %bdl.lane2.hop ], [ %.02.l2, %bdl.lane2.check ]
  %.01.in.n2 = phi ptr [ %207, %bdl.lane2.hop ], [ %.01.in.l2, %bdl.lane2.check ]
  br label %bdl.lane3.check

bdl.lane3.check:                                  ; preds = %bdl.lane2.merge
  %120 = load i32, ptr %.01.in.l3, align 4
  %121 = icmp eq i32 %120, -1
  br i1 %121, label %bdl.lane3.merge, label %bdl.lane3.hop

bdl.lane3.merge:                                  ; preds = %bdl.lane3.check, %bdl.lane3.hop
  %.02.n3 = phi i32 [ %215, %bdl.lane3.hop ], [ %.02.l3, %bdl.lane3.check ]
  %.01.in.n3 = phi ptr [ %217, %bdl.lane3.hop ], [ %.01.in.l3, %bdl.lane3.check ]
  br label %bdl.lane4.check

bdl.lane4.check:                                  ; preds = %bdl.lane3.merge
  %122 = load i32, ptr %.01.in.l4, align 4
  %123 = icmp eq i32 %122, -1
  br i1 %123, label %bdl.lane4.merge, label %bdl.lane4.hop

bdl.lane4.merge:                                  ; preds = %bdl.lane4.check, %bdl.lane4.hop
  %.02.n4 = phi i32 [ %225, %bdl.lane4.hop ], [ %.02.l4, %bdl.lane4.check ]
  %.01.in.n4 = phi ptr [ %227, %bdl.lane4.hop ], [ %.01.in.l4, %bdl.lane4.check ]
  br label %bdl.lane5.check

bdl.lane5.check:                                  ; preds = %bdl.lane4.merge
  %124 = load i32, ptr %.01.in.l5, align 4
  %125 = icmp eq i32 %124, -1
  br i1 %125, label %bdl.lane5.merge, label %bdl.lane5.hop

bdl.lane5.merge:                                  ; preds = %bdl.lane5.check, %bdl.lane5.hop
  %.02.n5 = phi i32 [ %235, %bdl.lane5.hop ], [ %.02.l5, %bdl.lane5.check ]
  %.01.in.n5 = phi ptr [ %237, %bdl.lane5.hop ], [ %.01.in.l5, %bdl.lane5.check ]
  br label %bdl.lane6.check

bdl.lane6.check:                                  ; preds = %bdl.lane5.merge
  %126 = load i32, ptr %.01.in.l6, align 4
  %127 = icmp eq i32 %126, -1
  br i1 %127, label %bdl.lane6.merge, label %bdl.lane6.hop

bdl.lane6.merge:                                  ; preds = %bdl.lane6.check, %bdl.lane6.hop
  %.02.n6 = phi i32 [ %245, %bdl.lane6.hop ], [ %.02.l6, %bdl.lane6.check ]
  %.01.in.n6 = phi ptr [ %247, %bdl.lane6.hop ], [ %.01.in.l6, %bdl.lane6.check ]
  br label %bdl.lane7.check

bdl.lane7.check:                                  ; preds = %bdl.lane6.merge
  %128 = load i32, ptr %.01.in.l7, align 4
  %129 = icmp eq i32 %128, -1
  br i1 %129, label %bdl.lane7.merge, label %bdl.lane7.hop

bdl.lane7.merge:                                  ; preds = %bdl.lane7.check, %bdl.lane7.hop
  %.02.n7 = phi i32 [ %255, %bdl.lane7.hop ], [ %.02.l7, %bdl.lane7.check ]
  %.01.in.n7 = phi ptr [ %257, %bdl.lane7.hop ], [ %.01.in.l7, %bdl.lane7.check ]
  br label %bdl.lane8.check

bdl.lane8.check:                                  ; preds = %bdl.lane7.merge
  %130 = load i32, ptr %.01.in.l8, align 4
  %131 = icmp eq i32 %130, -1
  br i1 %131, label %bdl.lane8.merge, label %bdl.lane8.hop

bdl.lane8.merge:                                  ; preds = %bdl.lane8.check, %bdl.lane8.hop
  %.02.n8 = phi i32 [ %265, %bdl.lane8.hop ], [ %.02.l8, %bdl.lane8.check ]
  %.01.in.n8 = phi ptr [ %267, %bdl.lane8.hop ], [ %.01.in.l8, %bdl.lane8.check ]
  br label %bdl.lane9.check

bdl.lane9.check:                                  ; preds = %bdl.lane8.merge
  %132 = load i32, ptr %.01.in.l9, align 4
  %133 = icmp eq i32 %132, -1
  br i1 %133, label %bdl.lane9.merge, label %bdl.lane9.hop

bdl.lane9.merge:                                  ; preds = %bdl.lane9.check, %bdl.lane9.hop
  %.02.n9 = phi i32 [ %275, %bdl.lane9.hop ], [ %.02.l9, %bdl.lane9.check ]
  %.01.in.n9 = phi ptr [ %277, %bdl.lane9.hop ], [ %.01.in.l9, %bdl.lane9.check ]
  br label %bdl.lane10.check

bdl.lane10.check:                                 ; preds = %bdl.lane9.merge
  %134 = load i32, ptr %.01.in.l10, align 4
  %135 = icmp eq i32 %134, -1
  br i1 %135, label %bdl.lane10.merge, label %bdl.lane10.hop

bdl.lane10.merge:                                 ; preds = %bdl.lane10.check, %bdl.lane10.hop
  %.02.n10 = phi i32 [ %285, %bdl.lane10.hop ], [ %.02.l10, %bdl.lane10.check ]
  %.01.in.n10 = phi ptr [ %287, %bdl.lane10.hop ], [ %.01.in.l10, %bdl.lane10.check ]
  br label %bdl.lane11.check

bdl.lane11.check:                                 ; preds = %bdl.lane10.merge
  %136 = load i32, ptr %.01.in.l11, align 4
  %137 = icmp eq i32 %136, -1
  br i1 %137, label %bdl.lane11.merge, label %bdl.lane11.hop

bdl.lane11.merge:                                 ; preds = %bdl.lane11.check, %bdl.lane11.hop
  %.02.n11 = phi i32 [ %295, %bdl.lane11.hop ], [ %.02.l11, %bdl.lane11.check ]
  %.01.in.n11 = phi ptr [ %297, %bdl.lane11.hop ], [ %.01.in.l11, %bdl.lane11.check ]
  br label %bdl.lane12.check

bdl.lane12.check:                                 ; preds = %bdl.lane11.merge
  %138 = load i32, ptr %.01.in.l12, align 4
  %139 = icmp eq i32 %138, -1
  br i1 %139, label %bdl.lane12.merge, label %bdl.lane12.hop

bdl.lane12.merge:                                 ; preds = %bdl.lane12.check, %bdl.lane12.hop
  %.02.n12 = phi i32 [ %305, %bdl.lane12.hop ], [ %.02.l12, %bdl.lane12.check ]
  %.01.in.n12 = phi ptr [ %307, %bdl.lane12.hop ], [ %.01.in.l12, %bdl.lane12.check ]
  br label %bdl.lane13.check

bdl.lane13.check:                                 ; preds = %bdl.lane12.merge
  %140 = load i32, ptr %.01.in.l13, align 4
  %141 = icmp eq i32 %140, -1
  br i1 %141, label %bdl.lane13.merge, label %bdl.lane13.hop

bdl.lane13.merge:                                 ; preds = %bdl.lane13.check, %bdl.lane13.hop
  %.02.n13 = phi i32 [ %315, %bdl.lane13.hop ], [ %.02.l13, %bdl.lane13.check ]
  %.01.in.n13 = phi ptr [ %317, %bdl.lane13.hop ], [ %.01.in.l13, %bdl.lane13.check ]
  br label %bdl.lane14.check

bdl.lane14.check:                                 ; preds = %bdl.lane13.merge
  %142 = load i32, ptr %.01.in.l14, align 4
  %143 = icmp eq i32 %142, -1
  br i1 %143, label %bdl.lane14.merge, label %bdl.lane14.hop

bdl.lane14.merge:                                 ; preds = %bdl.lane14.check, %bdl.lane14.hop
  %.02.n14 = phi i32 [ %325, %bdl.lane14.hop ], [ %.02.l14, %bdl.lane14.check ]
  %.01.in.n14 = phi ptr [ %327, %bdl.lane14.hop ], [ %.01.in.l14, %bdl.lane14.check ]
  br label %bdl.lane15.check

bdl.lane15.check:                                 ; preds = %bdl.lane14.merge
  %144 = load i32, ptr %.01.in.l15, align 4
  %145 = icmp eq i32 %144, -1
  br i1 %145, label %bdl.lane15.merge, label %bdl.lane15.hop

bdl.lane15.merge:                                 ; preds = %bdl.lane15.check, %bdl.lane15.hop
  %.02.n15 = phi i32 [ %335, %bdl.lane15.hop ], [ %.02.l15, %bdl.lane15.check ]
  %.01.in.n15 = phi ptr [ %337, %bdl.lane15.hop ], [ %.01.in.l15, %bdl.lane15.check ]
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

bdl.lane0.hop:                                    ; preds = %bdl.lane0.check
  %178 = sext i32 %114 to i64
  %179 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %178
  %180 = load i32, ptr %179, align 4
  %181 = icmp eq i32 %180, %4
  %182 = sext i32 %114 to i64
  %183 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %182
  %184 = load i32, ptr %183, align 4
  %bdl.fused0 = select i1 %181, i32 %184, i32 0
  %185 = add i32 %.02.l0, %bdl.fused0
  %186 = sext i32 %114 to i64
  %187 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %186
  br label %bdl.lane0.merge

bdl.lane1.hop:                                    ; preds = %bdl.lane1.check
  %188 = sext i32 %116 to i64
  %189 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %188
  %190 = load i32, ptr %189, align 4
  %191 = icmp eq i32 %190, %11
  %192 = sext i32 %116 to i64
  %193 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %192
  %194 = load i32, ptr %193, align 4
  %bdl.fused1 = select i1 %191, i32 %194, i32 0
  %195 = add i32 %.02.l1, %bdl.fused1
  %196 = sext i32 %116 to i64
  %197 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %196
  br label %bdl.lane1.merge

bdl.lane2.hop:                                    ; preds = %bdl.lane2.check
  %198 = sext i32 %118 to i64
  %199 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %198
  %200 = load i32, ptr %199, align 4
  %201 = icmp eq i32 %200, %18
  %202 = sext i32 %118 to i64
  %203 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %202
  %204 = load i32, ptr %203, align 4
  %bdl.fused2 = select i1 %201, i32 %204, i32 0
  %205 = add i32 %.02.l2, %bdl.fused2
  %206 = sext i32 %118 to i64
  %207 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %206
  br label %bdl.lane2.merge

bdl.lane3.hop:                                    ; preds = %bdl.lane3.check
  %208 = sext i32 %120 to i64
  %209 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %208
  %210 = load i32, ptr %209, align 4
  %211 = icmp eq i32 %210, %25
  %212 = sext i32 %120 to i64
  %213 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %212
  %214 = load i32, ptr %213, align 4
  %bdl.fused3 = select i1 %211, i32 %214, i32 0
  %215 = add i32 %.02.l3, %bdl.fused3
  %216 = sext i32 %120 to i64
  %217 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %216
  br label %bdl.lane3.merge

bdl.lane4.hop:                                    ; preds = %bdl.lane4.check
  %218 = sext i32 %122 to i64
  %219 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %218
  %220 = load i32, ptr %219, align 4
  %221 = icmp eq i32 %220, %32
  %222 = sext i32 %122 to i64
  %223 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %222
  %224 = load i32, ptr %223, align 4
  %bdl.fused4 = select i1 %221, i32 %224, i32 0
  %225 = add i32 %.02.l4, %bdl.fused4
  %226 = sext i32 %122 to i64
  %227 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %226
  br label %bdl.lane4.merge

bdl.lane5.hop:                                    ; preds = %bdl.lane5.check
  %228 = sext i32 %124 to i64
  %229 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %228
  %230 = load i32, ptr %229, align 4
  %231 = icmp eq i32 %230, %39
  %232 = sext i32 %124 to i64
  %233 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %232
  %234 = load i32, ptr %233, align 4
  %bdl.fused5 = select i1 %231, i32 %234, i32 0
  %235 = add i32 %.02.l5, %bdl.fused5
  %236 = sext i32 %124 to i64
  %237 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %236
  br label %bdl.lane5.merge

bdl.lane6.hop:                                    ; preds = %bdl.lane6.check
  %238 = sext i32 %126 to i64
  %239 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %238
  %240 = load i32, ptr %239, align 4
  %241 = icmp eq i32 %240, %46
  %242 = sext i32 %126 to i64
  %243 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %242
  %244 = load i32, ptr %243, align 4
  %bdl.fused6 = select i1 %241, i32 %244, i32 0
  %245 = add i32 %.02.l6, %bdl.fused6
  %246 = sext i32 %126 to i64
  %247 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %246
  br label %bdl.lane6.merge

bdl.lane7.hop:                                    ; preds = %bdl.lane7.check
  %248 = sext i32 %128 to i64
  %249 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %248
  %250 = load i32, ptr %249, align 4
  %251 = icmp eq i32 %250, %53
  %252 = sext i32 %128 to i64
  %253 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %252
  %254 = load i32, ptr %253, align 4
  %bdl.fused7 = select i1 %251, i32 %254, i32 0
  %255 = add i32 %.02.l7, %bdl.fused7
  %256 = sext i32 %128 to i64
  %257 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %256
  br label %bdl.lane7.merge

bdl.lane8.hop:                                    ; preds = %bdl.lane8.check
  %258 = sext i32 %130 to i64
  %259 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %258
  %260 = load i32, ptr %259, align 4
  %261 = icmp eq i32 %260, %60
  %262 = sext i32 %130 to i64
  %263 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %262
  %264 = load i32, ptr %263, align 4
  %bdl.fused8 = select i1 %261, i32 %264, i32 0
  %265 = add i32 %.02.l8, %bdl.fused8
  %266 = sext i32 %130 to i64
  %267 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %266
  br label %bdl.lane8.merge

bdl.lane9.hop:                                    ; preds = %bdl.lane9.check
  %268 = sext i32 %132 to i64
  %269 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %268
  %270 = load i32, ptr %269, align 4
  %271 = icmp eq i32 %270, %67
  %272 = sext i32 %132 to i64
  %273 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %272
  %274 = load i32, ptr %273, align 4
  %bdl.fused9 = select i1 %271, i32 %274, i32 0
  %275 = add i32 %.02.l9, %bdl.fused9
  %276 = sext i32 %132 to i64
  %277 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %276
  br label %bdl.lane9.merge

bdl.lane10.hop:                                   ; preds = %bdl.lane10.check
  %278 = sext i32 %134 to i64
  %279 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %278
  %280 = load i32, ptr %279, align 4
  %281 = icmp eq i32 %280, %74
  %282 = sext i32 %134 to i64
  %283 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %282
  %284 = load i32, ptr %283, align 4
  %bdl.fused10 = select i1 %281, i32 %284, i32 0
  %285 = add i32 %.02.l10, %bdl.fused10
  %286 = sext i32 %134 to i64
  %287 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %286
  br label %bdl.lane10.merge

bdl.lane11.hop:                                   ; preds = %bdl.lane11.check
  %288 = sext i32 %136 to i64
  %289 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %288
  %290 = load i32, ptr %289, align 4
  %291 = icmp eq i32 %290, %81
  %292 = sext i32 %136 to i64
  %293 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %292
  %294 = load i32, ptr %293, align 4
  %bdl.fused11 = select i1 %291, i32 %294, i32 0
  %295 = add i32 %.02.l11, %bdl.fused11
  %296 = sext i32 %136 to i64
  %297 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %296
  br label %bdl.lane11.merge

bdl.lane12.hop:                                   ; preds = %bdl.lane12.check
  %298 = sext i32 %138 to i64
  %299 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %298
  %300 = load i32, ptr %299, align 4
  %301 = icmp eq i32 %300, %88
  %302 = sext i32 %138 to i64
  %303 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %302
  %304 = load i32, ptr %303, align 4
  %bdl.fused12 = select i1 %301, i32 %304, i32 0
  %305 = add i32 %.02.l12, %bdl.fused12
  %306 = sext i32 %138 to i64
  %307 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %306
  br label %bdl.lane12.merge

bdl.lane13.hop:                                   ; preds = %bdl.lane13.check
  %308 = sext i32 %140 to i64
  %309 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %308
  %310 = load i32, ptr %309, align 4
  %311 = icmp eq i32 %310, %95
  %312 = sext i32 %140 to i64
  %313 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %312
  %314 = load i32, ptr %313, align 4
  %bdl.fused13 = select i1 %311, i32 %314, i32 0
  %315 = add i32 %.02.l13, %bdl.fused13
  %316 = sext i32 %140 to i64
  %317 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %316
  br label %bdl.lane13.merge

bdl.lane14.hop:                                   ; preds = %bdl.lane14.check
  %318 = sext i32 %142 to i64
  %319 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %318
  %320 = load i32, ptr %319, align 4
  %321 = icmp eq i32 %320, %102
  %322 = sext i32 %142 to i64
  %323 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %322
  %324 = load i32, ptr %323, align 4
  %bdl.fused14 = select i1 %321, i32 %324, i32 0
  %325 = add i32 %.02.l14, %bdl.fused14
  %326 = sext i32 %142 to i64
  %327 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %326
  br label %bdl.lane14.merge

bdl.lane15.hop:                                   ; preds = %bdl.lane15.check
  %328 = sext i32 %144 to i64
  %329 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %328
  %330 = load i32, ptr %329, align 4
  %331 = icmp eq i32 %330, %109
  %332 = sext i32 %144 to i64
  %333 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %332
  %334 = load i32, ptr %333, align 4
  %bdl.fused15 = select i1 %331, i32 %334, i32 0
  %335 = add i32 %.02.l15, %bdl.fused15
  %336 = sext i32 %144 to i64
  %337 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %336
  br label %bdl.lane15.merge

338:                                              ; preds = %bdl.o2totail, %363
  %.0 = phi i32 [ %366, %363 ], [ %bdl.i2, %bdl.o2totail ]
  %339 = icmp ult i32 %.0, 1048576
  br i1 %339, label %340, label %367

340:                                              ; preds = %338
  %341 = zext i32 %.0 to i64
  %342 = getelementptr inbounds i32, ptr %0, i64 %341
  %343 = load i32, ptr %342, align 4
  %344 = mul i32 %343, 227761
  %345 = and i32 %344, 262143
  %346 = zext i32 %345 to i64
  %347 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %346
  br label %348

348:                                              ; preds = %358, %340
  %.02 = phi i32 [ 0, %340 ], [ %360, %358 ]
  %.01.in = phi ptr [ %347, %340 ], [ %362, %358 ]
  %.01 = load i32, ptr %.01.in, align 4
  %.not = icmp eq i32 %.01, -1
  br i1 %.not, label %363, label %349

349:                                              ; preds = %348
  %350 = sext i32 %.01 to i64
  %351 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %350
  %352 = load i32, ptr %351, align 4
  %353 = icmp eq i32 %352, %343
  br i1 %353, label %354, label %358

354:                                              ; preds = %349
  %355 = sext i32 %.01 to i64
  %356 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %355
  %357 = load i32, ptr %356, align 4
  br label %358

358:                                              ; preds = %349, %354
  %359 = phi i32 [ %357, %354 ], [ 0, %349 ]
  %360 = add i32 %.02, %359
  %361 = sext i32 %.01 to i64
  %362 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %361
  br label %348, !llvm.loop !13

363:                                              ; preds = %348
  %364 = zext i32 %.0 to i64
  %365 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %364
  store i32 %.02, ptr %365, align 4
  %366 = add nuw nsw i32 %.0, 1
  br label %338, !llvm.loop !14

367:                                              ; preds = %338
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
  br label %415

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
  br i1 %192, label %bdl.lane0.merge, label %bdl.lane0.hop

bdl.lane0.merge:                                  ; preds = %bdl.lane0.check, %bdl.lane0.hop
  %.03.in.n0 = phi ptr [ %264, %bdl.lane0.hop ], [ %.03.in.l0, %bdl.lane0.check ]
  %.02.n0 = phi i32 [ %bdl.fused0, %bdl.lane0.hop ], [ %.02.l0, %bdl.lane0.check ]
  br label %bdl.lane1.check

bdl.lane1.check:                                  ; preds = %bdl.lane0.merge
  %193 = load i32, ptr %.03.in.l1, align 4
  %194 = icmp eq i32 %193, -1
  br i1 %194, label %bdl.lane1.merge, label %bdl.lane1.hop

bdl.lane1.merge:                                  ; preds = %bdl.lane1.check, %bdl.lane1.hop
  %.03.in.n1 = phi ptr [ %274, %bdl.lane1.hop ], [ %.03.in.l1, %bdl.lane1.check ]
  %.02.n1 = phi i32 [ %bdl.fused1, %bdl.lane1.hop ], [ %.02.l1, %bdl.lane1.check ]
  br label %bdl.lane2.check

bdl.lane2.check:                                  ; preds = %bdl.lane1.merge
  %195 = load i32, ptr %.03.in.l2, align 4
  %196 = icmp eq i32 %195, -1
  br i1 %196, label %bdl.lane2.merge, label %bdl.lane2.hop

bdl.lane2.merge:                                  ; preds = %bdl.lane2.check, %bdl.lane2.hop
  %.03.in.n2 = phi ptr [ %284, %bdl.lane2.hop ], [ %.03.in.l2, %bdl.lane2.check ]
  %.02.n2 = phi i32 [ %bdl.fused2, %bdl.lane2.hop ], [ %.02.l2, %bdl.lane2.check ]
  br label %bdl.lane3.check

bdl.lane3.check:                                  ; preds = %bdl.lane2.merge
  %197 = load i32, ptr %.03.in.l3, align 4
  %198 = icmp eq i32 %197, -1
  br i1 %198, label %bdl.lane3.merge, label %bdl.lane3.hop

bdl.lane3.merge:                                  ; preds = %bdl.lane3.check, %bdl.lane3.hop
  %.03.in.n3 = phi ptr [ %294, %bdl.lane3.hop ], [ %.03.in.l3, %bdl.lane3.check ]
  %.02.n3 = phi i32 [ %bdl.fused3, %bdl.lane3.hop ], [ %.02.l3, %bdl.lane3.check ]
  br label %bdl.lane4.check

bdl.lane4.check:                                  ; preds = %bdl.lane3.merge
  %199 = load i32, ptr %.03.in.l4, align 4
  %200 = icmp eq i32 %199, -1
  br i1 %200, label %bdl.lane4.merge, label %bdl.lane4.hop

bdl.lane4.merge:                                  ; preds = %bdl.lane4.check, %bdl.lane4.hop
  %.03.in.n4 = phi ptr [ %304, %bdl.lane4.hop ], [ %.03.in.l4, %bdl.lane4.check ]
  %.02.n4 = phi i32 [ %bdl.fused4, %bdl.lane4.hop ], [ %.02.l4, %bdl.lane4.check ]
  br label %bdl.lane5.check

bdl.lane5.check:                                  ; preds = %bdl.lane4.merge
  %201 = load i32, ptr %.03.in.l5, align 4
  %202 = icmp eq i32 %201, -1
  br i1 %202, label %bdl.lane5.merge, label %bdl.lane5.hop

bdl.lane5.merge:                                  ; preds = %bdl.lane5.check, %bdl.lane5.hop
  %.03.in.n5 = phi ptr [ %314, %bdl.lane5.hop ], [ %.03.in.l5, %bdl.lane5.check ]
  %.02.n5 = phi i32 [ %bdl.fused5, %bdl.lane5.hop ], [ %.02.l5, %bdl.lane5.check ]
  br label %bdl.lane6.check

bdl.lane6.check:                                  ; preds = %bdl.lane5.merge
  %203 = load i32, ptr %.03.in.l6, align 4
  %204 = icmp eq i32 %203, -1
  br i1 %204, label %bdl.lane6.merge, label %bdl.lane6.hop

bdl.lane6.merge:                                  ; preds = %bdl.lane6.check, %bdl.lane6.hop
  %.03.in.n6 = phi ptr [ %324, %bdl.lane6.hop ], [ %.03.in.l6, %bdl.lane6.check ]
  %.02.n6 = phi i32 [ %bdl.fused6, %bdl.lane6.hop ], [ %.02.l6, %bdl.lane6.check ]
  br label %bdl.lane7.check

bdl.lane7.check:                                  ; preds = %bdl.lane6.merge
  %205 = load i32, ptr %.03.in.l7, align 4
  %206 = icmp eq i32 %205, -1
  br i1 %206, label %bdl.lane7.merge, label %bdl.lane7.hop

bdl.lane7.merge:                                  ; preds = %bdl.lane7.check, %bdl.lane7.hop
  %.03.in.n7 = phi ptr [ %334, %bdl.lane7.hop ], [ %.03.in.l7, %bdl.lane7.check ]
  %.02.n7 = phi i32 [ %bdl.fused7, %bdl.lane7.hop ], [ %.02.l7, %bdl.lane7.check ]
  br label %bdl.lane8.check

bdl.lane8.check:                                  ; preds = %bdl.lane7.merge
  %207 = load i32, ptr %.03.in.l8, align 4
  %208 = icmp eq i32 %207, -1
  br i1 %208, label %bdl.lane8.merge, label %bdl.lane8.hop

bdl.lane8.merge:                                  ; preds = %bdl.lane8.check, %bdl.lane8.hop
  %.03.in.n8 = phi ptr [ %344, %bdl.lane8.hop ], [ %.03.in.l8, %bdl.lane8.check ]
  %.02.n8 = phi i32 [ %bdl.fused8, %bdl.lane8.hop ], [ %.02.l8, %bdl.lane8.check ]
  br label %bdl.lane9.check

bdl.lane9.check:                                  ; preds = %bdl.lane8.merge
  %209 = load i32, ptr %.03.in.l9, align 4
  %210 = icmp eq i32 %209, -1
  br i1 %210, label %bdl.lane9.merge, label %bdl.lane9.hop

bdl.lane9.merge:                                  ; preds = %bdl.lane9.check, %bdl.lane9.hop
  %.03.in.n9 = phi ptr [ %354, %bdl.lane9.hop ], [ %.03.in.l9, %bdl.lane9.check ]
  %.02.n9 = phi i32 [ %bdl.fused9, %bdl.lane9.hop ], [ %.02.l9, %bdl.lane9.check ]
  br label %bdl.lane10.check

bdl.lane10.check:                                 ; preds = %bdl.lane9.merge
  %211 = load i32, ptr %.03.in.l10, align 4
  %212 = icmp eq i32 %211, -1
  br i1 %212, label %bdl.lane10.merge, label %bdl.lane10.hop

bdl.lane10.merge:                                 ; preds = %bdl.lane10.check, %bdl.lane10.hop
  %.03.in.n10 = phi ptr [ %364, %bdl.lane10.hop ], [ %.03.in.l10, %bdl.lane10.check ]
  %.02.n10 = phi i32 [ %bdl.fused10, %bdl.lane10.hop ], [ %.02.l10, %bdl.lane10.check ]
  br label %bdl.lane11.check

bdl.lane11.check:                                 ; preds = %bdl.lane10.merge
  %213 = load i32, ptr %.03.in.l11, align 4
  %214 = icmp eq i32 %213, -1
  br i1 %214, label %bdl.lane11.merge, label %bdl.lane11.hop

bdl.lane11.merge:                                 ; preds = %bdl.lane11.check, %bdl.lane11.hop
  %.03.in.n11 = phi ptr [ %374, %bdl.lane11.hop ], [ %.03.in.l11, %bdl.lane11.check ]
  %.02.n11 = phi i32 [ %bdl.fused11, %bdl.lane11.hop ], [ %.02.l11, %bdl.lane11.check ]
  br label %bdl.lane12.check

bdl.lane12.check:                                 ; preds = %bdl.lane11.merge
  %215 = load i32, ptr %.03.in.l12, align 4
  %216 = icmp eq i32 %215, -1
  br i1 %216, label %bdl.lane12.merge, label %bdl.lane12.hop

bdl.lane12.merge:                                 ; preds = %bdl.lane12.check, %bdl.lane12.hop
  %.03.in.n12 = phi ptr [ %384, %bdl.lane12.hop ], [ %.03.in.l12, %bdl.lane12.check ]
  %.02.n12 = phi i32 [ %bdl.fused12, %bdl.lane12.hop ], [ %.02.l12, %bdl.lane12.check ]
  br label %bdl.lane13.check

bdl.lane13.check:                                 ; preds = %bdl.lane12.merge
  %217 = load i32, ptr %.03.in.l13, align 4
  %218 = icmp eq i32 %217, -1
  br i1 %218, label %bdl.lane13.merge, label %bdl.lane13.hop

bdl.lane13.merge:                                 ; preds = %bdl.lane13.check, %bdl.lane13.hop
  %.03.in.n13 = phi ptr [ %394, %bdl.lane13.hop ], [ %.03.in.l13, %bdl.lane13.check ]
  %.02.n13 = phi i32 [ %bdl.fused13, %bdl.lane13.hop ], [ %.02.l13, %bdl.lane13.check ]
  br label %bdl.lane14.check

bdl.lane14.check:                                 ; preds = %bdl.lane13.merge
  %219 = load i32, ptr %.03.in.l14, align 4
  %220 = icmp eq i32 %219, -1
  br i1 %220, label %bdl.lane14.merge, label %bdl.lane14.hop

bdl.lane14.merge:                                 ; preds = %bdl.lane14.check, %bdl.lane14.hop
  %.03.in.n14 = phi ptr [ %404, %bdl.lane14.hop ], [ %.03.in.l14, %bdl.lane14.check ]
  %.02.n14 = phi i32 [ %bdl.fused14, %bdl.lane14.hop ], [ %.02.l14, %bdl.lane14.check ]
  br label %bdl.lane15.check

bdl.lane15.check:                                 ; preds = %bdl.lane14.merge
  %221 = load i32, ptr %.03.in.l15, align 4
  %222 = icmp eq i32 %221, -1
  br i1 %222, label %bdl.lane15.merge, label %bdl.lane15.hop

bdl.lane15.merge:                                 ; preds = %bdl.lane15.check, %bdl.lane15.hop
  %.03.in.n15 = phi ptr [ %414, %bdl.lane15.hop ], [ %.03.in.l15, %bdl.lane15.check ]
  %.02.n15 = phi i32 [ %bdl.fused15, %bdl.lane15.hop ], [ %.02.l15, %bdl.lane15.check ]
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

bdl.lane0.hop:                                    ; preds = %bdl.lane0.check
  %255 = sext i32 %191 to i64
  %256 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %255
  %257 = load i32, ptr %256, align 4
  %258 = icmp eq i32 %257, %81
  %259 = sext i32 %191 to i64
  %260 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %259
  %261 = load i32, ptr %260, align 4
  %262 = add i32 %.02.l0, %261
  %bdl.fused0 = select i1 %258, i32 %262, i32 %.02.l0
  %263 = sext i32 %191 to i64
  %264 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %263
  br label %bdl.lane0.merge

bdl.lane1.hop:                                    ; preds = %bdl.lane1.check
  %265 = sext i32 %193 to i64
  %266 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %265
  %267 = load i32, ptr %266, align 4
  %268 = icmp eq i32 %267, %88
  %269 = sext i32 %193 to i64
  %270 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %269
  %271 = load i32, ptr %270, align 4
  %272 = add i32 %.02.l1, %271
  %bdl.fused1 = select i1 %268, i32 %272, i32 %.02.l1
  %273 = sext i32 %193 to i64
  %274 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %273
  br label %bdl.lane1.merge

bdl.lane2.hop:                                    ; preds = %bdl.lane2.check
  %275 = sext i32 %195 to i64
  %276 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %275
  %277 = load i32, ptr %276, align 4
  %278 = icmp eq i32 %277, %95
  %279 = sext i32 %195 to i64
  %280 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %279
  %281 = load i32, ptr %280, align 4
  %282 = add i32 %.02.l2, %281
  %bdl.fused2 = select i1 %278, i32 %282, i32 %.02.l2
  %283 = sext i32 %195 to i64
  %284 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %283
  br label %bdl.lane2.merge

bdl.lane3.hop:                                    ; preds = %bdl.lane3.check
  %285 = sext i32 %197 to i64
  %286 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %285
  %287 = load i32, ptr %286, align 4
  %288 = icmp eq i32 %287, %102
  %289 = sext i32 %197 to i64
  %290 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %289
  %291 = load i32, ptr %290, align 4
  %292 = add i32 %.02.l3, %291
  %bdl.fused3 = select i1 %288, i32 %292, i32 %.02.l3
  %293 = sext i32 %197 to i64
  %294 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %293
  br label %bdl.lane3.merge

bdl.lane4.hop:                                    ; preds = %bdl.lane4.check
  %295 = sext i32 %199 to i64
  %296 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %295
  %297 = load i32, ptr %296, align 4
  %298 = icmp eq i32 %297, %109
  %299 = sext i32 %199 to i64
  %300 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %299
  %301 = load i32, ptr %300, align 4
  %302 = add i32 %.02.l4, %301
  %bdl.fused4 = select i1 %298, i32 %302, i32 %.02.l4
  %303 = sext i32 %199 to i64
  %304 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %303
  br label %bdl.lane4.merge

bdl.lane5.hop:                                    ; preds = %bdl.lane5.check
  %305 = sext i32 %201 to i64
  %306 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %305
  %307 = load i32, ptr %306, align 4
  %308 = icmp eq i32 %307, %116
  %309 = sext i32 %201 to i64
  %310 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %309
  %311 = load i32, ptr %310, align 4
  %312 = add i32 %.02.l5, %311
  %bdl.fused5 = select i1 %308, i32 %312, i32 %.02.l5
  %313 = sext i32 %201 to i64
  %314 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %313
  br label %bdl.lane5.merge

bdl.lane6.hop:                                    ; preds = %bdl.lane6.check
  %315 = sext i32 %203 to i64
  %316 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %315
  %317 = load i32, ptr %316, align 4
  %318 = icmp eq i32 %317, %123
  %319 = sext i32 %203 to i64
  %320 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %319
  %321 = load i32, ptr %320, align 4
  %322 = add i32 %.02.l6, %321
  %bdl.fused6 = select i1 %318, i32 %322, i32 %.02.l6
  %323 = sext i32 %203 to i64
  %324 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %323
  br label %bdl.lane6.merge

bdl.lane7.hop:                                    ; preds = %bdl.lane7.check
  %325 = sext i32 %205 to i64
  %326 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %325
  %327 = load i32, ptr %326, align 4
  %328 = icmp eq i32 %327, %130
  %329 = sext i32 %205 to i64
  %330 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %329
  %331 = load i32, ptr %330, align 4
  %332 = add i32 %.02.l7, %331
  %bdl.fused7 = select i1 %328, i32 %332, i32 %.02.l7
  %333 = sext i32 %205 to i64
  %334 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %333
  br label %bdl.lane7.merge

bdl.lane8.hop:                                    ; preds = %bdl.lane8.check
  %335 = sext i32 %207 to i64
  %336 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %335
  %337 = load i32, ptr %336, align 4
  %338 = icmp eq i32 %337, %137
  %339 = sext i32 %207 to i64
  %340 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %339
  %341 = load i32, ptr %340, align 4
  %342 = add i32 %.02.l8, %341
  %bdl.fused8 = select i1 %338, i32 %342, i32 %.02.l8
  %343 = sext i32 %207 to i64
  %344 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %343
  br label %bdl.lane8.merge

bdl.lane9.hop:                                    ; preds = %bdl.lane9.check
  %345 = sext i32 %209 to i64
  %346 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %345
  %347 = load i32, ptr %346, align 4
  %348 = icmp eq i32 %347, %144
  %349 = sext i32 %209 to i64
  %350 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %349
  %351 = load i32, ptr %350, align 4
  %352 = add i32 %.02.l9, %351
  %bdl.fused9 = select i1 %348, i32 %352, i32 %.02.l9
  %353 = sext i32 %209 to i64
  %354 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %353
  br label %bdl.lane9.merge

bdl.lane10.hop:                                   ; preds = %bdl.lane10.check
  %355 = sext i32 %211 to i64
  %356 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %355
  %357 = load i32, ptr %356, align 4
  %358 = icmp eq i32 %357, %151
  %359 = sext i32 %211 to i64
  %360 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %359
  %361 = load i32, ptr %360, align 4
  %362 = add i32 %.02.l10, %361
  %bdl.fused10 = select i1 %358, i32 %362, i32 %.02.l10
  %363 = sext i32 %211 to i64
  %364 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %363
  br label %bdl.lane10.merge

bdl.lane11.hop:                                   ; preds = %bdl.lane11.check
  %365 = sext i32 %213 to i64
  %366 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %365
  %367 = load i32, ptr %366, align 4
  %368 = icmp eq i32 %367, %158
  %369 = sext i32 %213 to i64
  %370 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %369
  %371 = load i32, ptr %370, align 4
  %372 = add i32 %.02.l11, %371
  %bdl.fused11 = select i1 %368, i32 %372, i32 %.02.l11
  %373 = sext i32 %213 to i64
  %374 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %373
  br label %bdl.lane11.merge

bdl.lane12.hop:                                   ; preds = %bdl.lane12.check
  %375 = sext i32 %215 to i64
  %376 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %375
  %377 = load i32, ptr %376, align 4
  %378 = icmp eq i32 %377, %165
  %379 = sext i32 %215 to i64
  %380 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %379
  %381 = load i32, ptr %380, align 4
  %382 = add i32 %.02.l12, %381
  %bdl.fused12 = select i1 %378, i32 %382, i32 %.02.l12
  %383 = sext i32 %215 to i64
  %384 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %383
  br label %bdl.lane12.merge

bdl.lane13.hop:                                   ; preds = %bdl.lane13.check
  %385 = sext i32 %217 to i64
  %386 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %385
  %387 = load i32, ptr %386, align 4
  %388 = icmp eq i32 %387, %172
  %389 = sext i32 %217 to i64
  %390 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %389
  %391 = load i32, ptr %390, align 4
  %392 = add i32 %.02.l13, %391
  %bdl.fused13 = select i1 %388, i32 %392, i32 %.02.l13
  %393 = sext i32 %217 to i64
  %394 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %393
  br label %bdl.lane13.merge

bdl.lane14.hop:                                   ; preds = %bdl.lane14.check
  %395 = sext i32 %219 to i64
  %396 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %395
  %397 = load i32, ptr %396, align 4
  %398 = icmp eq i32 %397, %179
  %399 = sext i32 %219 to i64
  %400 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %399
  %401 = load i32, ptr %400, align 4
  %402 = add i32 %.02.l14, %401
  %bdl.fused14 = select i1 %398, i32 %402, i32 %.02.l14
  %403 = sext i32 %219 to i64
  %404 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %403
  br label %bdl.lane14.merge

bdl.lane15.hop:                                   ; preds = %bdl.lane15.check
  %405 = sext i32 %221 to i64
  %406 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %405
  %407 = load i32, ptr %406, align 4
  %408 = icmp eq i32 %407, %186
  %409 = sext i32 %221 to i64
  %410 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %409
  %411 = load i32, ptr %410, align 4
  %412 = add i32 %.02.l15, %411
  %bdl.fused15 = select i1 %408, i32 %412, i32 %.02.l15
  %413 = sext i32 %221 to i64
  %414 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %413
  br label %bdl.lane15.merge

415:                                              ; preds = %bdl.o2totail, %439
  %.0 = phi i32 [ %442, %439 ], [ %bdl.i2, %bdl.o2totail ]
  %416 = icmp slt i32 %.0, 1048576
  br i1 %416, label %417, label %443

417:                                              ; preds = %415
  %418 = sext i32 %.0 to i64
  %419 = getelementptr inbounds i32, ptr %0, i64 %418
  %420 = load i32, ptr %419, align 4
  %421 = mul i32 %420, 227761
  %422 = and i32 %421, 262143
  %423 = zext i32 %422 to i64
  %424 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %423
  br label %425

425:                                              ; preds = %436, %417
  %.03.in = phi ptr [ %424, %417 ], [ %438, %436 ]
  %.02 = phi i32 [ 0, %417 ], [ %.1, %436 ]
  %.03 = load i32, ptr %.03.in, align 4
  %.not = icmp eq i32 %.03, -1
  br i1 %.not, label %439, label %426

426:                                              ; preds = %425
  %427 = sext i32 %.03 to i64
  %428 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %427
  %429 = load i32, ptr %428, align 4
  %430 = icmp eq i32 %429, %420
  br i1 %430, label %431, label %436

431:                                              ; preds = %426
  %432 = sext i32 %.03 to i64
  %433 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %432
  %434 = load i32, ptr %433, align 4
  %435 = add i32 %.02, %434
  br label %436

436:                                              ; preds = %431, %426
  %.1 = phi i32 [ %435, %431 ], [ %.02, %426 ]
  %437 = sext i32 %.03 to i64
  %438 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %437
  br label %425, !llvm.loop !11

439:                                              ; preds = %425
  %440 = sext i32 %.0 to i64
  %441 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %440
  store i32 %.02, ptr %441, align 4
  %442 = add nsw i32 %.0, 1
  br label %415, !llvm.loop !20

443:                                              ; preds = %415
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
