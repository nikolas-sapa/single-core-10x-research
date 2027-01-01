; ModuleID = '/Users/nikolassapalidis/single-core-10x-research/phase7/raw/e_bdl_chase.ll'
source_filename = "/Users/nikolassapalidis/single-core-10x-research/phase7/raw/e_bdl_chase.c"
target datalayout = "e-m:o-i64:64-i128:128-n32:64-S128"
target triple = "arm64-apple-macosx18.0.0"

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
  %7 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %5, ptr noundef nonnull @.str, ptr noundef %6) #4
  br label %69

8:                                                ; preds = %2
  %9 = getelementptr inbounds ptr, ptr %1, i64 1
  %10 = load ptr, ptr %9, align 8
  %11 = getelementptr inbounds ptr, ptr %1, i64 2
  %12 = load ptr, ptr %11, align 8
  %13 = call i32 @atoi(ptr nocapture noundef %12) #4
  %14 = call i32 @pthread_set_qos_class_self_np(i32 noundef 33, i32 noundef 0) #4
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
  br label %15, !llvm.loop !5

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
  br label %21, !llvm.loop !7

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
  br label %38, !llvm.loop !8

46:                                               ; preds = %38
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(4194304) @out, i8 0, i64 4194304, i1 false)
  %47 = call double @now()
  %48 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %10, ptr noundef nonnull dereferenceable(6) @.str.1) #4
  %.not = icmp eq i32 %48, 0
  br i1 %.not, label %51, label %49

49:                                               ; preds = %46
  %50 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %10, ptr noundef nonnull dereferenceable(5) @.str.2) #4
  %.not4 = icmp eq i32 %50, 0
  br i1 %.not4, label %51, label %52

51:                                               ; preds = %49, %46
  call void @chase_naive(ptr noundef nonnull @probes_arr)
  br label %61

52:                                               ; preds = %49
  %53 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %10, ptr noundef nonnull dereferenceable(8) @.str.3) #4
  %.not5 = icmp eq i32 %53, 0
  br i1 %.not5, label %54, label %55

54:                                               ; preds = %52
  call void @chase_manual(ptr noundef nonnull @probes_arr, i32 noundef 8)
  br label %61

55:                                               ; preds = %52
  %56 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %10, ptr noundef nonnull dereferenceable(9) @.str.4) #4
  %.not6 = icmp eq i32 %56, 0
  br i1 %.not6, label %57, label %58

57:                                               ; preds = %55
  call void @chase_manual(ptr noundef nonnull @probes_arr, i32 noundef 16)
  br label %61

58:                                               ; preds = %55
  %59 = load ptr, ptr @__stderrp, align 8
  %60 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %59, ptr noundef nonnull @.str.5, ptr noundef %10) #4
  br label %69

61:                                               ; preds = %54, %57, %51
  %62 = call double @now()
  %63 = call i64 @sink_of_out()
  %64 = load ptr, ptr @__stderrp, align 8
  %65 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %64, ptr noundef nonnull @.str.6, i64 noundef %63) #4
  %66 = fsub double %62, %47
  %67 = fdiv double %66, 1.000000e+06
  %68 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.7, ptr noundef %10, i32 noundef %13, double noundef %67) #4
  br label %69

69:                                               ; preds = %61, %58, %4
  %.0 = phi i32 [ 2, %4 ], [ 2, %58 ], [ 0, %61 ]
  ret i32 %.0
}

declare i32 @fprintf(ptr noundef, ptr noundef, ...) #1

declare i32 @atoi(ptr noundef) #1

declare i32 @pthread_set_qos_class_self_np(i32 noundef, i32 noundef) #1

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
declare void @llvm.memset.p0.i64(ptr nocapture writeonly, i8, i64, i1 immarg) #2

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
define internal void @chase_naive(ptr noundef %0) #0 {
  br label %2

2:                                                ; preds = %20, %1
  %.01 = phi i32 [ 0, %1 ], [ %23, %20 ]
  %3 = icmp ult i32 %.01, 1048576
  br i1 %3, label %4, label %24

4:                                                ; preds = %2
  %5 = zext i32 %.01 to i64
  %6 = getelementptr inbounds i32, ptr %0, i64 %5
  %7 = load i32, ptr %6, align 4
  %8 = mul i32 %7, 227761
  %9 = and i32 %8, 262143
  %10 = zext i32 %9 to i64
  %11 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %10
  br label %12

12:                                               ; preds = %13, %4
  %.02.in = phi ptr [ %11, %4 ], [ %19, %13 ]
  %.0 = phi i32 [ 0, %4 ], [ %17, %13 ]
  %.02 = load i32, ptr %.02.in, align 4
  %.not = icmp eq i32 %.02, -1
  br i1 %.not, label %20, label %13

13:                                               ; preds = %12
  %14 = sext i32 %.02 to i64
  %15 = getelementptr inbounds [2097152 x i32], ptr @val0, i64 0, i64 %14
  %16 = load i32, ptr %15, align 4
  %17 = add i32 %.0, %16
  %18 = sext i32 %.02 to i64
  %19 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %18
  br label %12, !llvm.loop !9

20:                                               ; preds = %12
  %21 = zext i32 %.01 to i64
  %22 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %21
  store i32 %.0, ptr %22, align 4
  %23 = add nuw nsw i32 %.01, 1
  br label %2, !llvm.loop !10

24:                                               ; preds = %2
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
  br label %8, !llvm.loop !11

.loopexit:                                        ; preds = %27
  br label %26, !llvm.loop !12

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
  br label %27, !llvm.loop !13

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
  br label %52, !llvm.loop !14

63:                                               ; preds = %52
  %64 = add nuw nsw i32 %.03, 1
  br label %6, !llvm.loop !15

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
  br label %1, !llvm.loop !16

10:                                               ; preds = %1
  ret i64 %.0
}

declare i32 @printf(ptr noundef, ...) #1

declare i32 @clock_gettime(i32 noundef, ptr noundef) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #3

attributes #0 = { noinline nounwind ssp uwtable(sync) "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+complxnum,+crc,+dotprod,+fp-armv8,+fp16fml,+fullfp16,+jsconv,+lse,+neon,+pauth,+ras,+rcpc,+rdm,+sha2,+sha3,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a,+zcm,+zcz" }
attributes #1 = { "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+complxnum,+crc,+dotprod,+fp-armv8,+fp16fml,+fullfp16,+jsconv,+lse,+neon,+pauth,+ras,+rcpc,+rdm,+sha2,+sha3,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a,+zcm,+zcz" }
attributes #2 = { nocallback nofree nounwind willreturn memory(argmem: write) }
attributes #3 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nounwind }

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
