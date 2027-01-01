; ModuleID = '/tmp/e_bdlgen/hashjoin_canon.ll'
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
  br i1 %i14, label %bb15, label %.preheader

.preheader:                                       ; preds = %bb13
  br label %bb19

bb15:                                             ; preds = %bb13
  %i16 = zext i32 %.05 to i64
  %i17 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %i16
  store i32 -1, ptr %i17, align 4
  %i18 = add nuw nsw i32 %.05, 1
  br label %bb13, !llvm.loop !5

bb19:                                             ; preds = %bb21, %.preheader
  %.04 = phi i32 [ %i24, %bb21 ], [ 0, %.preheader ]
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
  br label %bb1

bb1:                                              ; preds = %bb24, %bb
  %.0 = phi i32 [ 0, %bb ], [ %i27, %bb24 ]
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

bb10:                                             ; preds = %bb21, %bb2
  %.02 = phi i32 [ 0, %bb2 ], [ %.1, %bb21 ]
  %.01.in = phi ptr [ %i9, %bb2 ], [ %i23, %bb21 ]
  %.01 = load i32, ptr %.01.in, align 4
  %.not = icmp eq i32 %.01, -1
  br i1 %.not, label %bb24, label %bb11

bb11:                                             ; preds = %bb10
  %i12 = sext i32 %.01 to i64
  %i13 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %i12
  %i14 = load i32, ptr %i13, align 4
  %i15 = icmp eq i32 %i14, %i5
  br i1 %i15, label %bb16, label %bb21

bb16:                                             ; preds = %bb11
  %i17 = sext i32 %.01 to i64
  %i18 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %i17
  %i19 = load i32, ptr %i18, align 4
  %i20 = add i32 %.02, %i19
  br label %bb21

bb21:                                             ; preds = %bb16, %bb11
  %.1 = phi i32 [ %i20, %bb16 ], [ %.02, %bb11 ]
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
  br i1 %i5, label %.preheader14, label %bb75

.preheader14:                                     ; preds = %bb4
  br label %bb6

bb6:                                              ; preds = %bb8, %.preheader14
  %.07 = phi i32 [ %i23, %bb8 ], [ 0, %.preheader14 ]
  %i7 = icmp slt i32 %.07, %arg1
  br i1 %i7, label %bb8, label %.preheader13

.preheader13:                                     ; preds = %bb6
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

.loopexit:                                        ; preds = %bb25
  br label %bb24, !llvm.loop !15

bb24:                                             ; preds = %.loopexit, %.preheader13
  %.05 = phi i32 [ %.16, %.loopexit ], [ %arg1, %.preheader13 ]
  %.not9 = icmp eq i32 %.05, 0
  br i1 %.not9, label %.preheader12, label %.preheader

.preheader12:                                     ; preds = %bb24
  br label %bb62

.preheader:                                       ; preds = %bb24
  br label %bb25

bb25:                                             ; preds = %bb60, %.preheader
  %.16 = phi i32 [ %.3, %bb60 ], [ 0, %.preheader ]
  %.04 = phi i32 [ %i61, %bb60 ], [ 0, %.preheader ]
  %i26 = icmp slt i32 %.04, %arg1
  br i1 %i26, label %bb27, label %.loopexit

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

bb62:                                             ; preds = %bb64, %.preheader12
  %.01 = phi i32 [ %i72, %bb64 ], [ 0, %.preheader12 ]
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
