; ModuleID = '/tmp/e_bdlgen/hashjoin_pred.ll'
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
define i32 @main(i32 noundef %arg, ptr noundef %arg1) #0 {
bb:
  %i = icmp slt i32 %arg, 3
  br i1 %i, label %bb2, label %bb6

bb2:                                              ; preds = %bb
  %i3 = load ptr, ptr @__stderrp, align 8
  %i4 = load ptr, ptr %arg1, align 8
  %i5 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %i3, ptr noundef nonnull @.str, ptr noundef %i4) #4
  br label %bb82

bb6:                                              ; preds = %bb
  %i7 = getelementptr inbounds ptr, ptr %arg1, i64 1
  %i8 = load ptr, ptr %i7, align 8
  %i9 = getelementptr inbounds ptr, ptr %arg1, i64 2
  %i10 = load ptr, ptr %i9, align 8
  %i11 = call i32 @atoi(ptr nocapture noundef %i10) #4
  %i12 = call i32 @pthread_set_qos_class_self_np(i32 noundef 33, i32 noundef 0) #4
  br label %bb13

bb13:                                             ; preds = %bb15, %bb6
  %.05 = phi i32 [ 0, %bb6 ], [ %i18, %bb15 ]
  %i14 = icmp ult i32 %.05, 262144
  br i1 %i14, label %bb15, label %bb19.preheader

bb19.preheader:                                   ; preds = %bb13
  br label %bb19

bb15:                                             ; preds = %bb13
  %i16 = zext i32 %.05 to i64
  %i17 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %i16
  store i32 -1, ptr %i17, align 4
  %i18 = add nuw nsw i32 %.05, 1
  br label %bb13, !llvm.loop !5

bb19:                                             ; preds = %bb19.preheader, %bb21
  %.04 = phi i32 [ %i24, %bb21 ], [ 0, %bb19.preheader ]
  %i20 = icmp ult i32 %.04, 2097152
  br i1 %i20, label %bb21, label %bb25

bb21:                                             ; preds = %bb19
  %i22 = call i64 @xs()
  %i23 = trunc i64 %i22 to i32
  call void @insert_key(i32 noundef %i23, i32 noundef 1)
  %i24 = add nuw nsw i32 %.04, 1
  br label %bb19, !llvm.loop !7

bb25:                                             ; preds = %bb19
  %i26 = call dereferenceable_or_null(4194304) ptr @malloc(i64 noundef 4194304) #5
  br label %bb27

bb27:                                             ; preds = %bb40, %bb25
  %.03 = phi i32 [ 0, %bb25 ], [ %i44, %bb40 ]
  %i28 = icmp ult i32 %.03, 1048576
  br i1 %i28, label %bb29, label %bb45

bb29:                                             ; preds = %bb27
  %i30 = and i32 %.03, 3
  %i31 = icmp eq i32 %i30, 0
  br i1 %i31, label %bb32, label %bb37

bb32:                                             ; preds = %bb29
  %i33 = call i64 @xs()
  %i34 = and i64 %i33, 2097151
  %i35 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %i34
  %i36 = load i32, ptr %i35, align 4
  br label %bb40

bb37:                                             ; preds = %bb29
  %i38 = call i64 @xs()
  %i39 = trunc i64 %i38 to i32
  br label %bb40

bb40:                                             ; preds = %bb37, %bb32
  %i41 = phi i32 [ %i36, %bb32 ], [ %i39, %bb37 ]
  %i42 = zext i32 %.03 to i64
  %i43 = getelementptr inbounds i32, ptr %i26, i64 %i42
  store i32 %i41, ptr %i43, align 4
  %i44 = add nuw nsw i32 %.03, 1
  br label %bb27, !llvm.loop !8

bb45:                                             ; preds = %bb27
  %i46 = call double @cpu_now()
  %i47 = call double @now()
  %i48 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %i8, ptr noundef nonnull dereferenceable(6) @.str.1) #4
  %.not = icmp eq i32 %i48, 0
  br i1 %.not, label %bb49, label %bb50

bb49:                                             ; preds = %bb45
  call void @probe_naive(ptr noundef %i26)
  br label %bb62

bb50:                                             ; preds = %bb45
  %i51 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %i8, ptr noundef nonnull dereferenceable(4) @.str.2) #4
  %.not6 = icmp eq i32 %i51, 0
  br i1 %.not6, label %bb52, label %bb53

bb52:                                             ; preds = %bb50
  call void @probe_sel(ptr noundef %i26)
  br label %bb62

bb53:                                             ; preds = %bb50
  %i54 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %i8, ptr noundef nonnull dereferenceable(8) @.str.3) #4
  %.not7 = icmp eq i32 %i54, 0
  br i1 %.not7, label %bb55, label %bb56

bb55:                                             ; preds = %bb53
  call void @probe_manual(ptr noundef %i26, i32 noundef 8)
  br label %bb62

bb56:                                             ; preds = %bb53
  %i57 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %i8, ptr noundef nonnull dereferenceable(9) @.str.4) #4
  %.not8 = icmp eq i32 %i57, 0
  br i1 %.not8, label %bb58, label %bb59

bb58:                                             ; preds = %bb56
  call void @probe_manual(ptr noundef %i26, i32 noundef 16)
  br label %bb62

bb59:                                             ; preds = %bb56
  %i60 = load ptr, ptr @__stderrp, align 8
  %i61 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %i60, ptr noundef nonnull @.str.5, ptr noundef %i8) #4
  br label %bb82

bb62:                                             ; preds = %bb58, %bb55, %bb52, %bb49
  %i63 = call double @cpu_now()
  %i64 = call double @now()
  br label %bb65

bb65:                                             ; preds = %bb67, %bb62
  %.02 = phi i64 [ 0, %bb62 ], [ %i72, %bb67 ]
  %.01 = phi i32 [ 0, %bb62 ], [ %i73, %bb67 ]
  %i66 = icmp ult i32 %.01, 1048576
  br i1 %i66, label %bb67, label %bb74

bb67:                                             ; preds = %bb65
  %i68 = zext i32 %.01 to i64
  %i69 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %i68
  %i70 = load i32, ptr %i69, align 4
  %i71 = zext i32 %i70 to i64
  %i72 = add i64 %.02, %i71
  %i73 = add nuw nsw i32 %.01, 1
  br label %bb65, !llvm.loop !9

bb74:                                             ; preds = %bb65
  %i75 = load ptr, ptr @__stderrp, align 8
  %i76 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %i75, ptr noundef nonnull @.str.6, i64 noundef %.02) #4
  %i77 = fsub double %i63, %i46
  %i78 = fdiv double %i77, 1.000000e+06
  %i79 = fsub double %i64, %i47
  %i80 = fdiv double %i79, 1.000000e+06
  %i81 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.7, ptr noundef %i8, i32 noundef %i11, double noundef %i78, double noundef %i80) #4
  br label %bb82

bb82:                                             ; preds = %bb74, %bb59, %bb2
  %.0 = phi i32 [ 2, %bb2 ], [ 2, %bb59 ], [ 0, %bb74 ]
  ret i32 %.0
}

declare i32 @fprintf(ptr noundef, ptr noundef, ...) #1

declare i32 @atoi(ptr noundef) #1

declare i32 @pthread_set_qos_class_self_np(i32 noundef, i32 noundef) #1

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal void @insert_key(i32 noundef %arg, i32 noundef %arg1) #0 {
bb:
  %i = mul i32 %arg, 227761
  %i2 = and i32 %i, 262143
  %i3 = load i32, ptr @used, align 4
  %i4 = sext i32 %i3 to i64
  %i5 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %i4
  store i32 %arg, ptr %i5, align 4
  %i6 = sext i32 %i3 to i64
  %i7 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %i6
  store i32 %arg1, ptr %i7, align 4
  %i8 = zext i32 %i2 to i64
  %i9 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %i8
  %i10 = load i32, ptr %i9, align 4
  %i11 = load i32, ptr @used, align 4
  %i12 = sext i32 %i11 to i64
  %i13 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %i12
  store i32 %i10, ptr %i13, align 4
  %i14 = zext i32 %i2 to i64
  %i15 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %i14
  store i32 %i11, ptr %i15, align 4
  %i16 = load i32, ptr @used, align 4
  %i17 = add nsw i32 %i16, 1
  store i32 %i17, ptr @used, align 4
  ret void
}

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal i64 @xs() #0 {
bb:
  %i = load i64, ptr @rs, align 8
  %i1 = shl i64 %i, 13
  %i2 = xor i64 %i, %i1
  %i3 = lshr i64 %i2, 7
  %i4 = xor i64 %i2, %i3
  %i5 = shl i64 %i4, 17
  %i6 = xor i64 %i4, %i5
  store i64 %i6, ptr @rs, align 8
  ret i64 %i6
}

; Function Attrs: allocsize(0)
declare ptr @malloc(i64 noundef) #2

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal double @cpu_now() #0 {
bb:
  %i = alloca %struct.timespec, align 8
  %i1 = call i32 @clock_gettime(i32 noundef 12, ptr noundef nonnull %i) #4
  %i2 = load i64, ptr %i, align 8
  %i3 = sitofp i64 %i2 to double
  %i4 = getelementptr inbounds %struct.timespec, ptr %i, i64 0, i32 1
  %i5 = load i64, ptr %i4, align 8
  %i6 = sitofp i64 %i5 to double
  %i7 = call double @llvm.fmuladd.f64(double %i3, double 1.000000e+09, double %i6)
  ret double %i7
}

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal double @now() #0 {
bb:
  %i = alloca %struct.timespec, align 8
  %i1 = call i32 @clock_gettime(i32 noundef 6, ptr noundef nonnull %i) #4
  %i2 = load i64, ptr %i, align 8
  %i3 = sitofp i64 %i2 to double
  %i4 = getelementptr inbounds %struct.timespec, ptr %i, i64 0, i32 1
  %i5 = load i64, ptr %i4, align 8
  %i6 = sitofp i64 %i5 to double
  %i7 = call double @llvm.fmuladd.f64(double %i3, double 1.000000e+09, double %i6)
  ret double %i7
}

declare i32 @strcmp(ptr noundef, ptr noundef) #1

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal void @probe_naive(ptr noundef %arg) #0 {
bb:
  br label %bdl.o2header

bdl.o2header:                                     ; preds = %bb, %bdl.exit
  %bdl.i2 = phi i32 [ 0, %bb ], [ %bdl.i2.next, %bdl.exit ]
  %bdl.iK = add i32 %bdl.i2, 8
  %bdl.canbatch = icmp ule i32 %bdl.iK, 1048576
  br i1 %bdl.canbatch, label %bdl.o2body, label %bdl.o2totail

bdl.o2totail:                                     ; preds = %bdl.o2header
  br label %bb1

bdl.o2body:                                       ; preds = %bdl.o2header
  %bdl.i0 = add i32 %bdl.i2, 0
  %bdl.i1 = add i32 %bdl.i2, 1
  %bdl.i21 = add i32 %bdl.i2, 2
  %bdl.i3 = add i32 %bdl.i2, 3
  %bdl.i4 = add i32 %bdl.i2, 4
  %bdl.i5 = add i32 %bdl.i2, 5
  %bdl.i6 = add i32 %bdl.i2, 6
  %bdl.i7 = add i32 %bdl.i2, 7
  %0 = zext i32 %bdl.i0 to i64
  %1 = getelementptr inbounds i32, ptr %arg, i64 %0
  %2 = load i32, ptr %1, align 4
  %3 = mul i32 %2, 227761
  %4 = and i32 %3, 262143
  %5 = zext i32 %4 to i64
  %6 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %5
  %7 = zext i32 %bdl.i1 to i64
  %8 = getelementptr inbounds i32, ptr %arg, i64 %7
  %9 = load i32, ptr %8, align 4
  %10 = mul i32 %9, 227761
  %11 = and i32 %10, 262143
  %12 = zext i32 %11 to i64
  %13 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %12
  %14 = zext i32 %bdl.i21 to i64
  %15 = getelementptr inbounds i32, ptr %arg, i64 %14
  %16 = load i32, ptr %15, align 4
  %17 = mul i32 %16, 227761
  %18 = and i32 %17, 262143
  %19 = zext i32 %18 to i64
  %20 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %19
  %21 = zext i32 %bdl.i3 to i64
  %22 = getelementptr inbounds i32, ptr %arg, i64 %21
  %23 = load i32, ptr %22, align 4
  %24 = mul i32 %23, 227761
  %25 = and i32 %24, 262143
  %26 = zext i32 %25 to i64
  %27 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %26
  %28 = zext i32 %bdl.i4 to i64
  %29 = getelementptr inbounds i32, ptr %arg, i64 %28
  %30 = load i32, ptr %29, align 4
  %31 = mul i32 %30, 227761
  %32 = and i32 %31, 262143
  %33 = zext i32 %32 to i64
  %34 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %33
  %35 = zext i32 %bdl.i5 to i64
  %36 = getelementptr inbounds i32, ptr %arg, i64 %35
  %37 = load i32, ptr %36, align 4
  %38 = mul i32 %37, 227761
  %39 = and i32 %38, 262143
  %40 = zext i32 %39 to i64
  %41 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %40
  %42 = zext i32 %bdl.i6 to i64
  %43 = getelementptr inbounds i32, ptr %arg, i64 %42
  %44 = load i32, ptr %43, align 4
  %45 = mul i32 %44, 227761
  %46 = and i32 %45, 262143
  %47 = zext i32 %46 to i64
  %48 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %47
  %49 = zext i32 %bdl.i7 to i64
  %50 = getelementptr inbounds i32, ptr %arg, i64 %49
  %51 = load i32, ptr %50, align 4
  %52 = mul i32 %51, 227761
  %53 = and i32 %52, 262143
  %54 = zext i32 %53 to i64
  %55 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %54
  br label %bdl.header

bdl.header:                                       ; preds = %bdl.lane7.merge, %bdl.o2body
  %.02.l0 = phi i32 [ 0, %bdl.o2body ], [ %.02.n0, %bdl.lane7.merge ]
  %.02.l1 = phi i32 [ 0, %bdl.o2body ], [ %.02.n1, %bdl.lane7.merge ]
  %.02.l2 = phi i32 [ 0, %bdl.o2body ], [ %.02.n2, %bdl.lane7.merge ]
  %.02.l3 = phi i32 [ 0, %bdl.o2body ], [ %.02.n3, %bdl.lane7.merge ]
  %.02.l4 = phi i32 [ 0, %bdl.o2body ], [ %.02.n4, %bdl.lane7.merge ]
  %.02.l5 = phi i32 [ 0, %bdl.o2body ], [ %.02.n5, %bdl.lane7.merge ]
  %.02.l6 = phi i32 [ 0, %bdl.o2body ], [ %.02.n6, %bdl.lane7.merge ]
  %.02.l7 = phi i32 [ 0, %bdl.o2body ], [ %.02.n7, %bdl.lane7.merge ]
  %.01.in.l0 = phi ptr [ %6, %bdl.o2body ], [ %.01.in.n0, %bdl.lane7.merge ]
  %.01.in.l1 = phi ptr [ %13, %bdl.o2body ], [ %.01.in.n1, %bdl.lane7.merge ]
  %.01.in.l2 = phi ptr [ %20, %bdl.o2body ], [ %.01.in.n2, %bdl.lane7.merge ]
  %.01.in.l3 = phi ptr [ %27, %bdl.o2body ], [ %.01.in.n3, %bdl.lane7.merge ]
  %.01.in.l4 = phi ptr [ %34, %bdl.o2body ], [ %.01.in.n4, %bdl.lane7.merge ]
  %.01.in.l5 = phi ptr [ %41, %bdl.o2body ], [ %.01.in.n5, %bdl.lane7.merge ]
  %.01.in.l6 = phi ptr [ %48, %bdl.o2body ], [ %.01.in.n6, %bdl.lane7.merge ]
  %.01.in.l7 = phi ptr [ %55, %bdl.o2body ], [ %.01.in.n7, %bdl.lane7.merge ]
  br label %bdl.lane0.check

bdl.lane0.check:                                  ; preds = %bdl.header
  %56 = load i32, ptr %.01.in.l0, align 4
  %57 = icmp eq i32 %56, -1
  br i1 %57, label %bdl.lane0.merge, label %bdl.lane0.body

bdl.lane0.body:                                   ; preds = %bdl.lane0.check
  %58 = sext i32 %56 to i64
  %59 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %58
  %60 = load i32, ptr %59, align 4
  %61 = icmp eq i32 %60, %2
  %62 = sext i32 %56 to i64
  %63 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %62
  %64 = load i32, ptr %63, align 4
  %65 = select i1 %61, i32 %64, i32 0
  %66 = add i32 %.02.l0, %65
  %67 = sext i32 %56 to i64
  %68 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %67
  br label %bdl.lane0.merge

bdl.lane0.merge:                                  ; preds = %bdl.lane0.body, %bdl.lane0.check
  %.02.n0 = phi i32 [ %66, %bdl.lane0.body ], [ %.02.l0, %bdl.lane0.check ]
  %.01.in.n0 = phi ptr [ %68, %bdl.lane0.body ], [ %.01.in.l0, %bdl.lane0.check ]
  br label %bdl.lane1.check

bdl.lane1.check:                                  ; preds = %bdl.lane0.merge
  %69 = load i32, ptr %.01.in.l1, align 4
  %70 = icmp eq i32 %69, -1
  br i1 %70, label %bdl.lane1.merge, label %bdl.lane1.body

bdl.lane1.body:                                   ; preds = %bdl.lane1.check
  %71 = sext i32 %69 to i64
  %72 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %71
  %73 = load i32, ptr %72, align 4
  %74 = icmp eq i32 %73, %9
  %75 = sext i32 %69 to i64
  %76 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %75
  %77 = load i32, ptr %76, align 4
  %78 = select i1 %74, i32 %77, i32 0
  %79 = add i32 %.02.l1, %78
  %80 = sext i32 %69 to i64
  %81 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %80
  br label %bdl.lane1.merge

bdl.lane1.merge:                                  ; preds = %bdl.lane1.body, %bdl.lane1.check
  %.02.n1 = phi i32 [ %79, %bdl.lane1.body ], [ %.02.l1, %bdl.lane1.check ]
  %.01.in.n1 = phi ptr [ %81, %bdl.lane1.body ], [ %.01.in.l1, %bdl.lane1.check ]
  br label %bdl.lane2.check

bdl.lane2.check:                                  ; preds = %bdl.lane1.merge
  %82 = load i32, ptr %.01.in.l2, align 4
  %83 = icmp eq i32 %82, -1
  br i1 %83, label %bdl.lane2.merge, label %bdl.lane2.body

bdl.lane2.body:                                   ; preds = %bdl.lane2.check
  %84 = sext i32 %82 to i64
  %85 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %84
  %86 = load i32, ptr %85, align 4
  %87 = icmp eq i32 %86, %16
  %88 = sext i32 %82 to i64
  %89 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %88
  %90 = load i32, ptr %89, align 4
  %91 = select i1 %87, i32 %90, i32 0
  %92 = add i32 %.02.l2, %91
  %93 = sext i32 %82 to i64
  %94 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %93
  br label %bdl.lane2.merge

bdl.lane2.merge:                                  ; preds = %bdl.lane2.body, %bdl.lane2.check
  %.02.n2 = phi i32 [ %92, %bdl.lane2.body ], [ %.02.l2, %bdl.lane2.check ]
  %.01.in.n2 = phi ptr [ %94, %bdl.lane2.body ], [ %.01.in.l2, %bdl.lane2.check ]
  br label %bdl.lane3.check

bdl.lane3.check:                                  ; preds = %bdl.lane2.merge
  %95 = load i32, ptr %.01.in.l3, align 4
  %96 = icmp eq i32 %95, -1
  br i1 %96, label %bdl.lane3.merge, label %bdl.lane3.body

bdl.lane3.body:                                   ; preds = %bdl.lane3.check
  %97 = sext i32 %95 to i64
  %98 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %97
  %99 = load i32, ptr %98, align 4
  %100 = icmp eq i32 %99, %23
  %101 = sext i32 %95 to i64
  %102 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %101
  %103 = load i32, ptr %102, align 4
  %104 = select i1 %100, i32 %103, i32 0
  %105 = add i32 %.02.l3, %104
  %106 = sext i32 %95 to i64
  %107 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %106
  br label %bdl.lane3.merge

bdl.lane3.merge:                                  ; preds = %bdl.lane3.body, %bdl.lane3.check
  %.02.n3 = phi i32 [ %105, %bdl.lane3.body ], [ %.02.l3, %bdl.lane3.check ]
  %.01.in.n3 = phi ptr [ %107, %bdl.lane3.body ], [ %.01.in.l3, %bdl.lane3.check ]
  br label %bdl.lane4.check

bdl.lane4.check:                                  ; preds = %bdl.lane3.merge
  %108 = load i32, ptr %.01.in.l4, align 4
  %109 = icmp eq i32 %108, -1
  br i1 %109, label %bdl.lane4.merge, label %bdl.lane4.body

bdl.lane4.body:                                   ; preds = %bdl.lane4.check
  %110 = sext i32 %108 to i64
  %111 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %110
  %112 = load i32, ptr %111, align 4
  %113 = icmp eq i32 %112, %30
  %114 = sext i32 %108 to i64
  %115 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %114
  %116 = load i32, ptr %115, align 4
  %117 = select i1 %113, i32 %116, i32 0
  %118 = add i32 %.02.l4, %117
  %119 = sext i32 %108 to i64
  %120 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %119
  br label %bdl.lane4.merge

bdl.lane4.merge:                                  ; preds = %bdl.lane4.body, %bdl.lane4.check
  %.02.n4 = phi i32 [ %118, %bdl.lane4.body ], [ %.02.l4, %bdl.lane4.check ]
  %.01.in.n4 = phi ptr [ %120, %bdl.lane4.body ], [ %.01.in.l4, %bdl.lane4.check ]
  br label %bdl.lane5.check

bdl.lane5.check:                                  ; preds = %bdl.lane4.merge
  %121 = load i32, ptr %.01.in.l5, align 4
  %122 = icmp eq i32 %121, -1
  br i1 %122, label %bdl.lane5.merge, label %bdl.lane5.body

bdl.lane5.body:                                   ; preds = %bdl.lane5.check
  %123 = sext i32 %121 to i64
  %124 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %123
  %125 = load i32, ptr %124, align 4
  %126 = icmp eq i32 %125, %37
  %127 = sext i32 %121 to i64
  %128 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %127
  %129 = load i32, ptr %128, align 4
  %130 = select i1 %126, i32 %129, i32 0
  %131 = add i32 %.02.l5, %130
  %132 = sext i32 %121 to i64
  %133 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %132
  br label %bdl.lane5.merge

bdl.lane5.merge:                                  ; preds = %bdl.lane5.body, %bdl.lane5.check
  %.02.n5 = phi i32 [ %131, %bdl.lane5.body ], [ %.02.l5, %bdl.lane5.check ]
  %.01.in.n5 = phi ptr [ %133, %bdl.lane5.body ], [ %.01.in.l5, %bdl.lane5.check ]
  br label %bdl.lane6.check

bdl.lane6.check:                                  ; preds = %bdl.lane5.merge
  %134 = load i32, ptr %.01.in.l6, align 4
  %135 = icmp eq i32 %134, -1
  br i1 %135, label %bdl.lane6.merge, label %bdl.lane6.body

bdl.lane6.body:                                   ; preds = %bdl.lane6.check
  %136 = sext i32 %134 to i64
  %137 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %136
  %138 = load i32, ptr %137, align 4
  %139 = icmp eq i32 %138, %44
  %140 = sext i32 %134 to i64
  %141 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %140
  %142 = load i32, ptr %141, align 4
  %143 = select i1 %139, i32 %142, i32 0
  %144 = add i32 %.02.l6, %143
  %145 = sext i32 %134 to i64
  %146 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %145
  br label %bdl.lane6.merge

bdl.lane6.merge:                                  ; preds = %bdl.lane6.body, %bdl.lane6.check
  %.02.n6 = phi i32 [ %144, %bdl.lane6.body ], [ %.02.l6, %bdl.lane6.check ]
  %.01.in.n6 = phi ptr [ %146, %bdl.lane6.body ], [ %.01.in.l6, %bdl.lane6.check ]
  br label %bdl.lane7.check

bdl.lane7.check:                                  ; preds = %bdl.lane6.merge
  %147 = load i32, ptr %.01.in.l7, align 4
  %148 = icmp eq i32 %147, -1
  br i1 %148, label %bdl.lane7.merge, label %bdl.lane7.body

bdl.lane7.body:                                   ; preds = %bdl.lane7.check
  %149 = sext i32 %147 to i64
  %150 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %149
  %151 = load i32, ptr %150, align 4
  %152 = icmp eq i32 %151, %51
  %153 = sext i32 %147 to i64
  %154 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %153
  %155 = load i32, ptr %154, align 4
  %156 = select i1 %152, i32 %155, i32 0
  %157 = add i32 %.02.l7, %156
  %158 = sext i32 %147 to i64
  %159 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %158
  br label %bdl.lane7.merge

bdl.lane7.merge:                                  ; preds = %bdl.lane7.body, %bdl.lane7.check
  %.02.n7 = phi i32 [ %157, %bdl.lane7.body ], [ %.02.l7, %bdl.lane7.check ]
  %.01.in.n7 = phi ptr [ %159, %bdl.lane7.body ], [ %.01.in.l7, %bdl.lane7.check ]
  %bdl.alive0 = xor i1 %57, true
  %bdl.alive1 = xor i1 %70, true
  %bdl.any1 = or i1 %bdl.alive0, %bdl.alive1
  %bdl.alive2 = xor i1 %83, true
  %bdl.any2 = or i1 %bdl.any1, %bdl.alive2
  %bdl.alive3 = xor i1 %96, true
  %bdl.any3 = or i1 %bdl.any2, %bdl.alive3
  %bdl.alive4 = xor i1 %109, true
  %bdl.any4 = or i1 %bdl.any3, %bdl.alive4
  %bdl.alive5 = xor i1 %122, true
  %bdl.any5 = or i1 %bdl.any4, %bdl.alive5
  %bdl.alive6 = xor i1 %135, true
  %bdl.any6 = or i1 %bdl.any5, %bdl.alive6
  %bdl.alive7 = xor i1 %148, true
  %bdl.any7 = or i1 %bdl.any6, %bdl.alive7
  br i1 %bdl.any7, label %bdl.header, label %bdl.exit

bdl.exit:                                         ; preds = %bdl.lane7.merge
  %160 = zext i32 %bdl.i0 to i64
  %161 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %160
  store i32 %.02.n0, ptr %161, align 4
  %162 = zext i32 %bdl.i1 to i64
  %163 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %162
  store i32 %.02.n1, ptr %163, align 4
  %164 = zext i32 %bdl.i21 to i64
  %165 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %164
  store i32 %.02.n2, ptr %165, align 4
  %166 = zext i32 %bdl.i3 to i64
  %167 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %166
  store i32 %.02.n3, ptr %167, align 4
  %168 = zext i32 %bdl.i4 to i64
  %169 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %168
  store i32 %.02.n4, ptr %169, align 4
  %170 = zext i32 %bdl.i5 to i64
  %171 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %170
  store i32 %.02.n5, ptr %171, align 4
  %172 = zext i32 %bdl.i6 to i64
  %173 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %172
  store i32 %.02.n6, ptr %173, align 4
  %174 = zext i32 %bdl.i7 to i64
  %175 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %174
  store i32 %.02.n7, ptr %175, align 4
  %bdl.i2.next = add i32 %bdl.i2, 8
  br label %bdl.o2header

bb1:                                              ; preds = %bdl.o2totail, %bb24
  %.0 = phi i32 [ %i27, %bb24 ], [ %bdl.i2, %bdl.o2totail ]
  %i = icmp ult i32 %.0, 1048576
  br i1 %i, label %bb2, label %bb28

bb2:                                              ; preds = %bb1
  %i3 = zext i32 %.0 to i64
  %i4 = getelementptr inbounds i32, ptr %arg, i64 %i3
  %i5 = load i32, ptr %i4, align 4
  %i6 = mul i32 %i5, 227761
  %i7 = and i32 %i6, 262143
  %i8 = zext i32 %i7 to i64
  %i9 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %i8
  br label %bb10

bb10:                                             ; preds = %bb11, %bb2
  %.02 = phi i32 [ 0, %bb2 ], [ %.1, %bb11 ]
  %.01.in = phi ptr [ %i9, %bb2 ], [ %i23, %bb11 ]
  %.01 = load i32, ptr %.01.in, align 4
  %.not = icmp eq i32 %.01, -1
  br i1 %.not, label %bb24, label %bb11

bb11:                                             ; preds = %bb10
  %i12 = sext i32 %.01 to i64
  %i13 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %i12
  %i14 = load i32, ptr %i13, align 4
  %i15 = icmp eq i32 %i14, %i5
  %i17 = sext i32 %.01 to i64
  %i18 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %i17
  %i19 = load i32, ptr %i18, align 4
  %i20 = select i1 %i15, i32 %i19, i32 0
  %.1 = add i32 %.02, %i20
  %i22 = sext i32 %.01 to i64
  %i23 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %i22
  br label %bb10, !llvm.loop !10

bb24:                                             ; preds = %bb10
  %i25 = zext i32 %.0 to i64
  %i26 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %i25
  store i32 %.02, ptr %i26, align 4
  %i27 = add nuw nsw i32 %.0, 1
  br label %bb1, !llvm.loop !11

bb28:                                             ; preds = %bb1
  ret void
}

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal void @probe_sel(ptr noundef %arg) #0 {
bb:
  br label %bb1

bb1:                                              ; preds = %bb25, %bb
  %.0 = phi i32 [ 0, %bb ], [ %i28, %bb25 ]
  %i = icmp ult i32 %.0, 1048576
  br i1 %i, label %bb2, label %bb29

bb2:                                              ; preds = %bb1
  %i3 = zext i32 %.0 to i64
  %i4 = getelementptr inbounds i32, ptr %arg, i64 %i3
  %i5 = load i32, ptr %i4, align 4
  %i6 = mul i32 %i5, 227761
  %i7 = and i32 %i6, 262143
  %i8 = zext i32 %i7 to i64
  %i9 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %i8
  br label %bb10

bb10:                                             ; preds = %bb20, %bb2
  %.02 = phi i32 [ 0, %bb2 ], [ %i22, %bb20 ]
  %.01.in = phi ptr [ %i9, %bb2 ], [ %i24, %bb20 ]
  %.01 = load i32, ptr %.01.in, align 4
  %.not = icmp eq i32 %.01, -1
  br i1 %.not, label %bb25, label %bb11

bb11:                                             ; preds = %bb10
  %i12 = sext i32 %.01 to i64
  %i13 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %i12
  %i14 = load i32, ptr %i13, align 4
  %i15 = icmp eq i32 %i14, %i5
  br i1 %i15, label %bb16, label %bb20

bb16:                                             ; preds = %bb11
  %i17 = sext i32 %.01 to i64
  %i18 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %i17
  %i19 = load i32, ptr %i18, align 4
  br label %bb20

bb20:                                             ; preds = %bb16, %bb11
  %i21 = phi i32 [ %i19, %bb16 ], [ 0, %bb11 ]
  %i22 = add i32 %.02, %i21
  %i23 = sext i32 %.01 to i64
  %i24 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %i23
  br label %bb10, !llvm.loop !12

bb25:                                             ; preds = %bb10
  %i26 = zext i32 %.0 to i64
  %i27 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %i26
  store i32 %.02, ptr %i27, align 4
  %i28 = add nuw nsw i32 %.0, 1
  br label %bb1, !llvm.loop !13

bb29:                                             ; preds = %bb1
  ret void
}

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal void @probe_manual(ptr noundef %arg, i32 noundef %arg1) #0 {
bb:
  %i = alloca [16 x i32], align 4
  %i2 = alloca [16 x i32], align 4
  %i3 = sdiv i32 1048576, %arg1
  br label %bb4

bb4:                                              ; preds = %bb73, %bb
  %.08 = phi i32 [ 0, %bb ], [ %i74, %bb73 ]
  %i5 = icmp slt i32 %.08, %i3
  br i1 %i5, label %bb6.preheader, label %bb75

bb6.preheader:                                    ; preds = %bb4
  br label %bb6

bb6:                                              ; preds = %bb6.preheader, %bb8
  %.07 = phi i32 [ %i23, %bb8 ], [ 0, %bb6.preheader ]
  %i7 = icmp slt i32 %.07, %arg1
  br i1 %i7, label %bb8, label %bb24.preheader

bb24.preheader:                                   ; preds = %bb6
  br label %bb24

bb8:                                              ; preds = %bb6
  %i9 = mul nsw i32 %.08, %arg1
  %i10 = add nsw i32 %i9, %.07
  %i11 = sext i32 %i10 to i64
  %i12 = getelementptr inbounds i32, ptr %arg, i64 %i11
  %i13 = load i32, ptr %i12, align 4
  %i14 = mul i32 %i13, 227761
  %i15 = and i32 %i14, 262143
  %i16 = zext i32 %i15 to i64
  %i17 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %i16
  %i18 = load i32, ptr %i17, align 4
  %i19 = zext i32 %.07 to i64
  %i20 = getelementptr inbounds [16 x i32], ptr %i2, i64 0, i64 %i19
  store i32 %i18, ptr %i20, align 4
  %i21 = zext i32 %.07 to i64
  %i22 = getelementptr inbounds [16 x i32], ptr %i, i64 0, i64 %i21
  store i32 0, ptr %i22, align 4
  %i23 = add nuw nsw i32 %.07, 1
  br label %bb6, !llvm.loop !14

bb24.loopexit:                                    ; preds = %bb25
  br label %bb24, !llvm.loop !15

bb24:                                             ; preds = %bb24.preheader, %bb24.loopexit
  %.05 = phi i32 [ %.16, %bb24.loopexit ], [ %arg1, %bb24.preheader ]
  %.not9 = icmp eq i32 %.05, 0
  br i1 %.not9, label %bb62.preheader, label %bb25.preheader

bb62.preheader:                                   ; preds = %bb24
  br label %bb62

bb25.preheader:                                   ; preds = %bb24
  br label %bb25

bb25:                                             ; preds = %bb25.preheader, %bb60
  %.16 = phi i32 [ %.3, %bb60 ], [ 0, %bb25.preheader ]
  %.04 = phi i32 [ %i61, %bb60 ], [ 0, %bb25.preheader ]
  %i26 = icmp slt i32 %.04, %arg1
  br i1 %i26, label %bb27, label %bb24.loopexit

bb27:                                             ; preds = %bb25
  %i28 = zext i32 %.04 to i64
  %i29 = getelementptr inbounds [16 x i32], ptr %i2, i64 0, i64 %i28
  %i30 = load i32, ptr %i29, align 4
  %.not10 = icmp eq i32 %i30, -1
  br i1 %.not10, label %bb60, label %bb31

bb31:                                             ; preds = %bb27
  %i32 = mul nsw i32 %.08, %arg1
  %i33 = add nsw i32 %i32, %.04
  %i34 = sext i32 %i33 to i64
  %i35 = getelementptr inbounds i32, ptr %arg, i64 %i34
  %i36 = load i32, ptr %i35, align 4
  %i37 = sext i32 %i30 to i64
  %i38 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %i37
  %i39 = load i32, ptr %i38, align 4
  %i40 = icmp eq i32 %i39, %i36
  br i1 %i40, label %bb41, label %bb45

bb41:                                             ; preds = %bb31
  %i42 = sext i32 %i30 to i64
  %i43 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %i42
  %i44 = load i32, ptr %i43, align 4
  br label %bb45

bb45:                                             ; preds = %bb41, %bb31
  %i46 = phi i32 [ %i44, %bb41 ], [ 0, %bb31 ]
  %i47 = zext i32 %.04 to i64
  %i48 = getelementptr inbounds [16 x i32], ptr %i, i64 0, i64 %i47
  %i49 = load i32, ptr %i48, align 4
  %i50 = add i32 %i49, %i46
  store i32 %i50, ptr %i48, align 4
  %i51 = sext i32 %i30 to i64
  %i52 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %i51
  %i53 = load i32, ptr %i52, align 4
  %i54 = zext i32 %.04 to i64
  %i55 = getelementptr inbounds [16 x i32], ptr %i2, i64 0, i64 %i54
  store i32 %i53, ptr %i55, align 4
  %i56 = zext i32 %.04 to i64
  %i57 = getelementptr inbounds [16 x i32], ptr %i2, i64 0, i64 %i56
  %i58 = load i32, ptr %i57, align 4
  %.not11 = icmp ne i32 %i58, -1
  %i59 = zext i1 %.not11 to i32
  %spec.select = add nsw i32 %.16, %i59
  br label %bb60

bb60:                                             ; preds = %bb45, %bb27
  %.3 = phi i32 [ %spec.select, %bb45 ], [ %.16, %bb27 ]
  %i61 = add nuw nsw i32 %.04, 1
  br label %bb25, !llvm.loop !16

bb62:                                             ; preds = %bb62.preheader, %bb64
  %.01 = phi i32 [ %i72, %bb64 ], [ 0, %bb62.preheader ]
  %i63 = icmp slt i32 %.01, %arg1
  br i1 %i63, label %bb64, label %bb73

bb64:                                             ; preds = %bb62
  %i65 = zext i32 %.01 to i64
  %i66 = getelementptr inbounds [16 x i32], ptr %i, i64 0, i64 %i65
  %i67 = load i32, ptr %i66, align 4
  %i68 = mul nsw i32 %.08, %arg1
  %i69 = add nsw i32 %i68, %.01
  %i70 = sext i32 %i69 to i64
  %i71 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %i70
  store i32 %i67, ptr %i71, align 4
  %i72 = add nuw nsw i32 %.01, 1
  br label %bb62, !llvm.loop !17

bb73:                                             ; preds = %bb62
  %i74 = add nuw nsw i32 %.08, 1
  br label %bb4, !llvm.loop !18

bb75:                                             ; preds = %bb4
  %i76 = mul nsw i32 %i3, %arg1
  br label %bb77

bb77:                                             ; preds = %bb101, %bb75
  %.0 = phi i32 [ %i76, %bb75 ], [ %i104, %bb101 ]
  %i78 = icmp slt i32 %.0, 1048576
  br i1 %i78, label %bb79, label %bb105

bb79:                                             ; preds = %bb77
  %i80 = sext i32 %.0 to i64
  %i81 = getelementptr inbounds i32, ptr %arg, i64 %i80
  %i82 = load i32, ptr %i81, align 4
  %i83 = mul i32 %i82, 227761
  %i84 = and i32 %i83, 262143
  %i85 = zext i32 %i84 to i64
  %i86 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %i85
  br label %bb87

bb87:                                             ; preds = %bb98, %bb79
  %.03.in = phi ptr [ %i86, %bb79 ], [ %i100, %bb98 ]
  %.02 = phi i32 [ 0, %bb79 ], [ %.1, %bb98 ]
  %.03 = load i32, ptr %.03.in, align 4
  %.not = icmp eq i32 %.03, -1
  br i1 %.not, label %bb101, label %bb88

bb88:                                             ; preds = %bb87
  %i89 = sext i32 %.03 to i64
  %i90 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %i89
  %i91 = load i32, ptr %i90, align 4
  %i92 = icmp eq i32 %i91, %i82
  br i1 %i92, label %bb93, label %bb98

bb93:                                             ; preds = %bb88
  %i94 = sext i32 %.03 to i64
  %i95 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %i94
  %i96 = load i32, ptr %i95, align 4
  %i97 = add i32 %.02, %i96
  br label %bb98

bb98:                                             ; preds = %bb93, %bb88
  %.1 = phi i32 [ %i97, %bb93 ], [ %.02, %bb88 ]
  %i99 = sext i32 %.03 to i64
  %i100 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %i99
  br label %bb87, !llvm.loop !10

bb101:                                            ; preds = %bb87
  %i102 = sext i32 %.0 to i64
  %i103 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %i102
  store i32 %.02, ptr %i103, align 4
  %i104 = add nsw i32 %.0, 1
  br label %bb77, !llvm.loop !19

bb105:                                            ; preds = %bb77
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
