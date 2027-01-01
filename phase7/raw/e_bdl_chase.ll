; ModuleID = '/Users/nikolassapalidis/single-core-10x-research/phase7/raw/e_bdl_chase.c'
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
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  %13 = alloca double, align 8
  %14 = alloca double, align 8
  %15 = alloca i64, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
  store ptr %1, ptr %5, align 8
  %16 = load i32, ptr %4, align 4
  %17 = icmp slt i32 %16, 3
  br i1 %17, label %18, label %24

18:                                               ; preds = %2
  %19 = load ptr, ptr @__stderrp, align 8
  %20 = load ptr, ptr %5, align 8
  %21 = getelementptr inbounds ptr, ptr %20, i64 0
  %22 = load ptr, ptr %21, align 8
  %23 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %19, ptr noundef @.str, ptr noundef %22)
  store i32 2, ptr %3, align 4
  br label %122

24:                                               ; preds = %2
  %25 = load ptr, ptr %5, align 8
  %26 = getelementptr inbounds ptr, ptr %25, i64 1
  %27 = load ptr, ptr %26, align 8
  store ptr %27, ptr %6, align 8
  %28 = load ptr, ptr %5, align 8
  %29 = getelementptr inbounds ptr, ptr %28, i64 2
  %30 = load ptr, ptr %29, align 8
  %31 = call i32 @atoi(ptr noundef %30)
  store i32 %31, ptr %7, align 4
  %32 = call i32 @pthread_set_qos_class_self_np(i32 noundef 33, i32 noundef 0)
  store i32 0, ptr %8, align 4
  br label %33

33:                                               ; preds = %40, %24
  %34 = load i32, ptr %8, align 4
  %35 = icmp slt i32 %34, 262144
  br i1 %35, label %36, label %43

36:                                               ; preds = %33
  %37 = load i32, ptr %8, align 4
  %38 = sext i32 %37 to i64
  %39 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %38
  store i32 -1, ptr %39, align 4
  br label %40

40:                                               ; preds = %36
  %41 = load i32, ptr %8, align 4
  %42 = add nsw i32 %41, 1
  store i32 %42, ptr %8, align 4
  br label %33, !llvm.loop !5

43:                                               ; preds = %33
  store i32 0, ptr %9, align 4
  br label %44

44:                                               ; preds = %67, %43
  %45 = load i32, ptr %9, align 4
  %46 = icmp slt i32 %45, 2097152
  br i1 %46, label %47, label %70

47:                                               ; preds = %44
  %48 = call i64 @xs()
  %49 = trunc i64 %48 to i32
  store i32 %49, ptr %10, align 4
  %50 = load i32, ptr %10, align 4
  %51 = mul i32 %50, -1640531535
  %52 = and i32 %51, 262143
  store i32 %52, ptr %11, align 4
  %53 = load i32, ptr %9, align 4
  %54 = sext i32 %53 to i64
  %55 = getelementptr inbounds [2097152 x i32], ptr @val0, i64 0, i64 %54
  store i32 1, ptr %55, align 4
  %56 = load i32, ptr %11, align 4
  %57 = zext i32 %56 to i64
  %58 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %57
  %59 = load i32, ptr %58, align 4
  %60 = load i32, ptr %9, align 4
  %61 = sext i32 %60 to i64
  %62 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %61
  store i32 %59, ptr %62, align 4
  %63 = load i32, ptr %9, align 4
  %64 = load i32, ptr %11, align 4
  %65 = zext i32 %64 to i64
  %66 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %65
  store i32 %63, ptr %66, align 4
  br label %67

67:                                               ; preds = %47
  %68 = load i32, ptr %9, align 4
  %69 = add nsw i32 %68, 1
  store i32 %69, ptr %9, align 4
  br label %44, !llvm.loop !7

70:                                               ; preds = %44
  store i32 0, ptr %12, align 4
  br label %71

71:                                               ; preds = %80, %70
  %72 = load i32, ptr %12, align 4
  %73 = icmp slt i32 %72, 1048576
  br i1 %73, label %74, label %83

74:                                               ; preds = %71
  %75 = call i64 @xs()
  %76 = trunc i64 %75 to i32
  %77 = load i32, ptr %12, align 4
  %78 = sext i32 %77 to i64
  %79 = getelementptr inbounds [1048576 x i32], ptr @probes_arr, i64 0, i64 %78
  store i32 %76, ptr %79, align 4
  br label %80

80:                                               ; preds = %74
  %81 = load i32, ptr %12, align 4
  %82 = add nsw i32 %81, 1
  store i32 %82, ptr %12, align 4
  br label %71, !llvm.loop !8

83:                                               ; preds = %71
  call void @llvm.memset.p0.i64(ptr align 4 @out, i8 0, i64 4194304, i1 false)
  %84 = call double @now()
  store double %84, ptr %13, align 8
  %85 = load ptr, ptr %6, align 8
  %86 = call i32 @strcmp(ptr noundef %85, ptr noundef @.str.1)
  %87 = icmp ne i32 %86, 0
  br i1 %87, label %88, label %92

88:                                               ; preds = %83
  %89 = load ptr, ptr %6, align 8
  %90 = call i32 @strcmp(ptr noundef %89, ptr noundef @.str.2)
  %91 = icmp ne i32 %90, 0
  br i1 %91, label %93, label %92

92:                                               ; preds = %88, %83
  call void @chase_naive(ptr noundef @probes_arr)
  br label %109

93:                                               ; preds = %88
  %94 = load ptr, ptr %6, align 8
  %95 = call i32 @strcmp(ptr noundef %94, ptr noundef @.str.3)
  %96 = icmp ne i32 %95, 0
  br i1 %96, label %98, label %97

97:                                               ; preds = %93
  call void @chase_manual(ptr noundef @probes_arr, i32 noundef 8)
  br label %108

98:                                               ; preds = %93
  %99 = load ptr, ptr %6, align 8
  %100 = call i32 @strcmp(ptr noundef %99, ptr noundef @.str.4)
  %101 = icmp ne i32 %100, 0
  br i1 %101, label %103, label %102

102:                                              ; preds = %98
  call void @chase_manual(ptr noundef @probes_arr, i32 noundef 16)
  br label %107

103:                                              ; preds = %98
  %104 = load ptr, ptr @__stderrp, align 8
  %105 = load ptr, ptr %6, align 8
  %106 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %104, ptr noundef @.str.5, ptr noundef %105)
  store i32 2, ptr %3, align 4
  br label %122

107:                                              ; preds = %102
  br label %108

108:                                              ; preds = %107, %97
  br label %109

109:                                              ; preds = %108, %92
  %110 = call double @now()
  store double %110, ptr %14, align 8
  %111 = call i64 @sink_of_out()
  store i64 %111, ptr %15, align 8
  %112 = load ptr, ptr @__stderrp, align 8
  %113 = load i64, ptr %15, align 8
  %114 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %112, ptr noundef @.str.6, i64 noundef %113)
  %115 = load ptr, ptr %6, align 8
  %116 = load i32, ptr %7, align 4
  %117 = load double, ptr %14, align 8
  %118 = load double, ptr %13, align 8
  %119 = fsub double %117, %118
  %120 = fdiv double %119, 1.000000e+06
  %121 = call i32 (ptr, ...) @printf(ptr noundef @.str.7, ptr noundef %115, i32 noundef %116, double noundef %120)
  store i32 0, ptr %3, align 4
  br label %122

122:                                              ; preds = %109, %103, %18
  %123 = load i32, ptr %3, align 4
  ret i32 %123
}

declare i32 @fprintf(ptr noundef, ptr noundef, ...) #1

declare i32 @atoi(ptr noundef) #1

declare i32 @pthread_set_qos_class_self_np(i32 noundef, i32 noundef) #1

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal i64 @xs() #0 {
  %1 = load i64, ptr @rs, align 8
  %2 = shl i64 %1, 13
  %3 = load i64, ptr @rs, align 8
  %4 = xor i64 %3, %2
  store i64 %4, ptr @rs, align 8
  %5 = load i64, ptr @rs, align 8
  %6 = lshr i64 %5, 7
  %7 = load i64, ptr @rs, align 8
  %8 = xor i64 %7, %6
  store i64 %8, ptr @rs, align 8
  %9 = load i64, ptr @rs, align 8
  %10 = shl i64 %9, 17
  %11 = load i64, ptr @rs, align 8
  %12 = xor i64 %11, %10
  store i64 %12, ptr @rs, align 8
  %13 = load i64, ptr @rs, align 8
  ret i64 %13
}

; Function Attrs: nocallback nofree nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr nocapture writeonly, i8, i64, i1 immarg) #2

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal double @now() #0 {
  %1 = alloca %struct.timespec, align 8
  %2 = call i32 @clock_gettime(i32 noundef 6, ptr noundef %1)
  %3 = getelementptr inbounds %struct.timespec, ptr %1, i32 0, i32 0
  %4 = load i64, ptr %3, align 8
  %5 = sitofp i64 %4 to double
  %6 = getelementptr inbounds %struct.timespec, ptr %1, i32 0, i32 1
  %7 = load i64, ptr %6, align 8
  %8 = sitofp i64 %7 to double
  %9 = call double @llvm.fmuladd.f64(double %5, double 1.000000e+09, double %8)
  ret double %9
}

declare i32 @strcmp(ptr noundef, ptr noundef) #1

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal void @chase_naive(ptr noundef %0) #0 {
  %2 = alloca ptr, align 8
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store ptr %0, ptr %2, align 8
  store i32 0, ptr %3, align 4
  br label %6

6:                                                ; preds = %39, %1
  %7 = load i32, ptr %3, align 4
  %8 = icmp slt i32 %7, 1048576
  br i1 %8, label %9, label %42

9:                                                ; preds = %6
  %10 = load ptr, ptr %2, align 8
  %11 = load i32, ptr %3, align 4
  %12 = sext i32 %11 to i64
  %13 = getelementptr inbounds i32, ptr %10, i64 %12
  %14 = load i32, ptr %13, align 4
  %15 = mul i32 %14, -1640531535
  %16 = and i32 %15, 262143
  %17 = zext i32 %16 to i64
  %18 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %17
  %19 = load i32, ptr %18, align 4
  store i32 %19, ptr %4, align 4
  store i32 0, ptr %5, align 4
  br label %20

20:                                               ; preds = %23, %9
  %21 = load i32, ptr %4, align 4
  %22 = icmp ne i32 %21, -1
  br i1 %22, label %23, label %34

23:                                               ; preds = %20
  %24 = load i32, ptr %4, align 4
  %25 = sext i32 %24 to i64
  %26 = getelementptr inbounds [2097152 x i32], ptr @val0, i64 0, i64 %25
  %27 = load i32, ptr %26, align 4
  %28 = load i32, ptr %5, align 4
  %29 = add i32 %28, %27
  store i32 %29, ptr %5, align 4
  %30 = load i32, ptr %4, align 4
  %31 = sext i32 %30 to i64
  %32 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %31
  %33 = load i32, ptr %32, align 4
  store i32 %33, ptr %4, align 4
  br label %20, !llvm.loop !9

34:                                               ; preds = %20
  %35 = load i32, ptr %5, align 4
  %36 = load i32, ptr %3, align 4
  %37 = sext i32 %36 to i64
  %38 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %37
  store i32 %35, ptr %38, align 4
  br label %39

39:                                               ; preds = %34
  %40 = load i32, ptr %3, align 4
  %41 = add nsw i32 %40, 1
  store i32 %41, ptr %3, align 4
  br label %6, !llvm.loop !10

42:                                               ; preds = %6
  ret void
}

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal void @chase_manual(ptr noundef %0, i32 noundef %1) #0 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca [16 x i32], align 4
  %8 = alloca [16 x i32], align 4
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  %13 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
  store i32 %1, ptr %4, align 4
  %14 = load i32, ptr %4, align 4
  %15 = sdiv i32 1048576, %14
  store i32 %15, ptr %5, align 4
  store i32 0, ptr %6, align 4
  br label %16

16:                                               ; preds = %118, %2
  %17 = load i32, ptr %6, align 4
  %18 = load i32, ptr %5, align 4
  %19 = icmp slt i32 %17, %18
  br i1 %19, label %20, label %121

20:                                               ; preds = %16
  store i32 0, ptr %9, align 4
  br label %21

21:                                               ; preds = %46, %20
  %22 = load i32, ptr %9, align 4
  %23 = load i32, ptr %4, align 4
  %24 = icmp slt i32 %22, %23
  br i1 %24, label %25, label %49

25:                                               ; preds = %21
  %26 = load i32, ptr %9, align 4
  %27 = sext i32 %26 to i64
  %28 = getelementptr inbounds [16 x i32], ptr %8, i64 0, i64 %27
  store i32 0, ptr %28, align 4
  %29 = load ptr, ptr %3, align 8
  %30 = load i32, ptr %6, align 4
  %31 = load i32, ptr %4, align 4
  %32 = mul nsw i32 %30, %31
  %33 = load i32, ptr %9, align 4
  %34 = add nsw i32 %32, %33
  %35 = sext i32 %34 to i64
  %36 = getelementptr inbounds i32, ptr %29, i64 %35
  %37 = load i32, ptr %36, align 4
  %38 = mul i32 %37, -1640531535
  %39 = and i32 %38, 262143
  %40 = zext i32 %39 to i64
  %41 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %40
  %42 = load i32, ptr %41, align 4
  %43 = load i32, ptr %9, align 4
  %44 = sext i32 %43 to i64
  %45 = getelementptr inbounds [16 x i32], ptr %7, i64 0, i64 %44
  store i32 %42, ptr %45, align 4
  br label %46

46:                                               ; preds = %25
  %47 = load i32, ptr %9, align 4
  %48 = add nsw i32 %47, 1
  store i32 %48, ptr %9, align 4
  br label %21, !llvm.loop !11

49:                                               ; preds = %21
  %50 = load i32, ptr %4, align 4
  store i32 %50, ptr %10, align 4
  br label %51

51:                                               ; preds = %96, %49
  %52 = load i32, ptr %10, align 4
  %53 = icmp ne i32 %52, 0
  br i1 %53, label %54, label %97

54:                                               ; preds = %51
  store i32 0, ptr %10, align 4
  store i32 0, ptr %11, align 4
  br label %55

55:                                               ; preds = %93, %54
  %56 = load i32, ptr %11, align 4
  %57 = load i32, ptr %4, align 4
  %58 = icmp slt i32 %56, %57
  br i1 %58, label %59, label %96

59:                                               ; preds = %55
  %60 = load i32, ptr %11, align 4
  %61 = sext i32 %60 to i64
  %62 = getelementptr inbounds [16 x i32], ptr %7, i64 0, i64 %61
  %63 = load i32, ptr %62, align 4
  store i32 %63, ptr %12, align 4
  %64 = load i32, ptr %12, align 4
  %65 = icmp ne i32 %64, -1
  br i1 %65, label %66, label %92

66:                                               ; preds = %59
  %67 = load i32, ptr %12, align 4
  %68 = sext i32 %67 to i64
  %69 = getelementptr inbounds [2097152 x i32], ptr @val0, i64 0, i64 %68
  %70 = load i32, ptr %69, align 4
  %71 = load i32, ptr %11, align 4
  %72 = sext i32 %71 to i64
  %73 = getelementptr inbounds [16 x i32], ptr %8, i64 0, i64 %72
  %74 = load i32, ptr %73, align 4
  %75 = add i32 %74, %70
  store i32 %75, ptr %73, align 4
  %76 = load i32, ptr %12, align 4
  %77 = sext i32 %76 to i64
  %78 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %77
  %79 = load i32, ptr %78, align 4
  %80 = load i32, ptr %11, align 4
  %81 = sext i32 %80 to i64
  %82 = getelementptr inbounds [16 x i32], ptr %7, i64 0, i64 %81
  store i32 %79, ptr %82, align 4
  %83 = load i32, ptr %11, align 4
  %84 = sext i32 %83 to i64
  %85 = getelementptr inbounds [16 x i32], ptr %7, i64 0, i64 %84
  %86 = load i32, ptr %85, align 4
  %87 = icmp ne i32 %86, -1
  br i1 %87, label %88, label %91

88:                                               ; preds = %66
  %89 = load i32, ptr %10, align 4
  %90 = add nsw i32 %89, 1
  store i32 %90, ptr %10, align 4
  br label %91

91:                                               ; preds = %88, %66
  br label %92

92:                                               ; preds = %91, %59
  br label %93

93:                                               ; preds = %92
  %94 = load i32, ptr %11, align 4
  %95 = add nsw i32 %94, 1
  store i32 %95, ptr %11, align 4
  br label %55, !llvm.loop !12

96:                                               ; preds = %55
  br label %51, !llvm.loop !13

97:                                               ; preds = %51
  store i32 0, ptr %13, align 4
  br label %98

98:                                               ; preds = %114, %97
  %99 = load i32, ptr %13, align 4
  %100 = load i32, ptr %4, align 4
  %101 = icmp slt i32 %99, %100
  br i1 %101, label %102, label %117

102:                                              ; preds = %98
  %103 = load i32, ptr %13, align 4
  %104 = sext i32 %103 to i64
  %105 = getelementptr inbounds [16 x i32], ptr %8, i64 0, i64 %104
  %106 = load i32, ptr %105, align 4
  %107 = load i32, ptr %6, align 4
  %108 = load i32, ptr %4, align 4
  %109 = mul nsw i32 %107, %108
  %110 = load i32, ptr %13, align 4
  %111 = add nsw i32 %109, %110
  %112 = sext i32 %111 to i64
  %113 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %112
  store i32 %106, ptr %113, align 4
  br label %114

114:                                              ; preds = %102
  %115 = load i32, ptr %13, align 4
  %116 = add nsw i32 %115, 1
  store i32 %116, ptr %13, align 4
  br label %98, !llvm.loop !14

117:                                              ; preds = %98
  br label %118

118:                                              ; preds = %117
  %119 = load i32, ptr %6, align 4
  %120 = add nsw i32 %119, 1
  store i32 %120, ptr %6, align 4
  br label %16, !llvm.loop !15

121:                                              ; preds = %16
  ret void
}

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal i64 @sink_of_out() #0 {
  %1 = alloca i64, align 8
  %2 = alloca i32, align 4
  store i64 0, ptr %1, align 8
  store i32 0, ptr %2, align 4
  br label %3

3:                                                ; preds = %14, %0
  %4 = load i32, ptr %2, align 4
  %5 = icmp slt i32 %4, 1048576
  br i1 %5, label %6, label %17

6:                                                ; preds = %3
  %7 = load i32, ptr %2, align 4
  %8 = sext i32 %7 to i64
  %9 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %8
  %10 = load i32, ptr %9, align 4
  %11 = zext i32 %10 to i64
  %12 = load i64, ptr %1, align 8
  %13 = add i64 %12, %11
  store i64 %13, ptr %1, align 8
  br label %14

14:                                               ; preds = %6
  %15 = load i32, ptr %2, align 4
  %16 = add nsw i32 %15, 1
  store i32 %16, ptr %2, align 4
  br label %3, !llvm.loop !16

17:                                               ; preds = %3
  %18 = load i64, ptr %1, align 8
  ret i64 %18
}

declare i32 @printf(ptr noundef, ...) #1

declare i32 @clock_gettime(i32 noundef, ptr noundef) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #3

attributes #0 = { noinline nounwind ssp uwtable(sync) "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+complxnum,+crc,+dotprod,+fp-armv8,+fp16fml,+fullfp16,+jsconv,+lse,+neon,+pauth,+ras,+rcpc,+rdm,+sha2,+sha3,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a,+zcm,+zcz" }
attributes #1 = { "frame-pointer"="non-leaf" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="apple-m1" "target-features"="+aes,+complxnum,+crc,+dotprod,+fp-armv8,+fp16fml,+fullfp16,+jsconv,+lse,+neon,+pauth,+ras,+rcpc,+rdm,+sha2,+sha3,+v8.1a,+v8.2a,+v8.3a,+v8.4a,+v8.5a,+v8a,+zcm,+zcz" }
attributes #2 = { nocallback nofree nounwind willreturn memory(argmem: write) }
attributes #3 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }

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
