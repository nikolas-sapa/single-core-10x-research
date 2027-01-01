; ModuleID = '/Users/nikolassapalidis/single-core-10x-research/experiments/benchmarks/e_bdlgen_hashjoin.c'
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
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca ptr, align 8
  %11 = alloca i32, align 4
  %12 = alloca double, align 8
  %13 = alloca double, align 8
  %14 = alloca double, align 8
  %15 = alloca double, align 8
  %16 = alloca i64, align 8
  %17 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
  store ptr %1, ptr %5, align 8
  %18 = load i32, ptr %4, align 4
  %19 = icmp slt i32 %18, 3
  br i1 %19, label %20, label %26

20:                                               ; preds = %2
  %21 = load ptr, ptr @__stderrp, align 8
  %22 = load ptr, ptr %5, align 8
  %23 = getelementptr inbounds ptr, ptr %22, i64 0
  %24 = load ptr, ptr %23, align 8
  %25 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %21, ptr noundef @.str, ptr noundef %24)
  store i32 2, ptr %3, align 4
  br label %146

26:                                               ; preds = %2
  %27 = load ptr, ptr %5, align 8
  %28 = getelementptr inbounds ptr, ptr %27, i64 1
  %29 = load ptr, ptr %28, align 8
  store ptr %29, ptr %6, align 8
  %30 = load ptr, ptr %5, align 8
  %31 = getelementptr inbounds ptr, ptr %30, i64 2
  %32 = load ptr, ptr %31, align 8
  %33 = call i32 @atoi(ptr noundef %32)
  store i32 %33, ptr %7, align 4
  %34 = call i32 @pthread_set_qos_class_self_np(i32 noundef 33, i32 noundef 0)
  store i32 0, ptr %8, align 4
  br label %35

35:                                               ; preds = %42, %26
  %36 = load i32, ptr %8, align 4
  %37 = icmp slt i32 %36, 262144
  br i1 %37, label %38, label %45

38:                                               ; preds = %35
  %39 = load i32, ptr %8, align 4
  %40 = sext i32 %39 to i64
  %41 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %40
  store i32 -1, ptr %41, align 4
  br label %42

42:                                               ; preds = %38
  %43 = load i32, ptr %8, align 4
  %44 = add nsw i32 %43, 1
  store i32 %44, ptr %8, align 4
  br label %35, !llvm.loop !5

45:                                               ; preds = %35
  store i32 0, ptr %9, align 4
  br label %46

46:                                               ; preds = %52, %45
  %47 = load i32, ptr %9, align 4
  %48 = icmp slt i32 %47, 2097152
  br i1 %48, label %49, label %55

49:                                               ; preds = %46
  %50 = call i64 @xs()
  %51 = trunc i64 %50 to i32
  call void @insert_key(i32 noundef %51, i32 noundef 1)
  br label %52

52:                                               ; preds = %49
  %53 = load i32, ptr %9, align 4
  %54 = add nsw i32 %53, 1
  store i32 %54, ptr %9, align 4
  br label %46, !llvm.loop !7

55:                                               ; preds = %46
  %56 = call ptr @malloc(i64 noundef 4194304) #4
  store ptr %56, ptr %10, align 8
  store i32 0, ptr %11, align 4
  br label %57

57:                                               ; preds = %78, %55
  %58 = load i32, ptr %11, align 4
  %59 = icmp slt i32 %58, 1048576
  br i1 %59, label %60, label %81

60:                                               ; preds = %57
  %61 = load i32, ptr %11, align 4
  %62 = srem i32 %61, 4
  %63 = icmp eq i32 %62, 0
  br i1 %63, label %64, label %69

64:                                               ; preds = %60
  %65 = call i64 @xs()
  %66 = and i64 %65, 2097151
  %67 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %66
  %68 = load i32, ptr %67, align 4
  br label %72

69:                                               ; preds = %60
  %70 = call i64 @xs()
  %71 = trunc i64 %70 to i32
  br label %72

72:                                               ; preds = %69, %64
  %73 = phi i32 [ %68, %64 ], [ %71, %69 ]
  %74 = load ptr, ptr %10, align 8
  %75 = load i32, ptr %11, align 4
  %76 = sext i32 %75 to i64
  %77 = getelementptr inbounds i32, ptr %74, i64 %76
  store i32 %73, ptr %77, align 4
  br label %78

78:                                               ; preds = %72
  %79 = load i32, ptr %11, align 4
  %80 = add nsw i32 %79, 1
  store i32 %80, ptr %11, align 4
  br label %57, !llvm.loop !8

81:                                               ; preds = %57
  %82 = call double @cpu_now()
  store double %82, ptr %12, align 8
  %83 = call double @now()
  store double %83, ptr %13, align 8
  %84 = load ptr, ptr %6, align 8
  %85 = call i32 @strcmp(ptr noundef %84, ptr noundef @.str.1)
  %86 = icmp ne i32 %85, 0
  br i1 %86, label %89, label %87

87:                                               ; preds = %81
  %88 = load ptr, ptr %10, align 8
  call void @probe_naive(ptr noundef %88)
  br label %114

89:                                               ; preds = %81
  %90 = load ptr, ptr %6, align 8
  %91 = call i32 @strcmp(ptr noundef %90, ptr noundef @.str.2)
  %92 = icmp ne i32 %91, 0
  br i1 %92, label %95, label %93

93:                                               ; preds = %89
  %94 = load ptr, ptr %10, align 8
  call void @probe_sel(ptr noundef %94)
  br label %113

95:                                               ; preds = %89
  %96 = load ptr, ptr %6, align 8
  %97 = call i32 @strcmp(ptr noundef %96, ptr noundef @.str.3)
  %98 = icmp ne i32 %97, 0
  br i1 %98, label %101, label %99

99:                                               ; preds = %95
  %100 = load ptr, ptr %10, align 8
  call void @probe_manual(ptr noundef %100, i32 noundef 8)
  br label %112

101:                                              ; preds = %95
  %102 = load ptr, ptr %6, align 8
  %103 = call i32 @strcmp(ptr noundef %102, ptr noundef @.str.4)
  %104 = icmp ne i32 %103, 0
  br i1 %104, label %107, label %105

105:                                              ; preds = %101
  %106 = load ptr, ptr %10, align 8
  call void @probe_manual(ptr noundef %106, i32 noundef 16)
  br label %111

107:                                              ; preds = %101
  %108 = load ptr, ptr @__stderrp, align 8
  %109 = load ptr, ptr %6, align 8
  %110 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %108, ptr noundef @.str.5, ptr noundef %109)
  store i32 2, ptr %3, align 4
  br label %146

111:                                              ; preds = %105
  br label %112

112:                                              ; preds = %111, %99
  br label %113

113:                                              ; preds = %112, %93
  br label %114

114:                                              ; preds = %113, %87
  %115 = call double @cpu_now()
  store double %115, ptr %14, align 8
  %116 = call double @now()
  store double %116, ptr %15, align 8
  store i64 0, ptr %16, align 8
  store i32 0, ptr %17, align 4
  br label %117

117:                                              ; preds = %128, %114
  %118 = load i32, ptr %17, align 4
  %119 = icmp slt i32 %118, 1048576
  br i1 %119, label %120, label %131

120:                                              ; preds = %117
  %121 = load i32, ptr %17, align 4
  %122 = sext i32 %121 to i64
  %123 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %122
  %124 = load i32, ptr %123, align 4
  %125 = zext i32 %124 to i64
  %126 = load i64, ptr %16, align 8
  %127 = add i64 %126, %125
  store i64 %127, ptr %16, align 8
  br label %128

128:                                              ; preds = %120
  %129 = load i32, ptr %17, align 4
  %130 = add nsw i32 %129, 1
  store i32 %130, ptr %17, align 4
  br label %117, !llvm.loop !9

131:                                              ; preds = %117
  %132 = load ptr, ptr @__stderrp, align 8
  %133 = load i64, ptr %16, align 8
  %134 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %132, ptr noundef @.str.6, i64 noundef %133)
  %135 = load ptr, ptr %6, align 8
  %136 = load i32, ptr %7, align 4
  %137 = load double, ptr %14, align 8
  %138 = load double, ptr %12, align 8
  %139 = fsub double %137, %138
  %140 = fdiv double %139, 1.000000e+06
  %141 = load double, ptr %15, align 8
  %142 = load double, ptr %13, align 8
  %143 = fsub double %141, %142
  %144 = fdiv double %143, 1.000000e+06
  %145 = call i32 (ptr, ...) @printf(ptr noundef @.str.7, ptr noundef %135, i32 noundef %136, double noundef %140, double noundef %144)
  store i32 0, ptr %3, align 4
  br label %146

146:                                              ; preds = %131, %107, %20
  %147 = load i32, ptr %3, align 4
  ret i32 %147
}

declare i32 @fprintf(ptr noundef, ptr noundef, ...) #1

declare i32 @atoi(ptr noundef) #1

declare i32 @pthread_set_qos_class_self_np(i32 noundef, i32 noundef) #1

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal void @insert_key(i32 noundef %0, i32 noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
  store i32 %1, ptr %4, align 4
  %6 = load i32, ptr %3, align 4
  %7 = mul i32 %6, -1640531535
  %8 = and i32 %7, 262143
  store i32 %8, ptr %5, align 4
  %9 = load i32, ptr %3, align 4
  %10 = load i32, ptr @used, align 4
  %11 = sext i32 %10 to i64
  %12 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %11
  store i32 %9, ptr %12, align 4
  %13 = load i32, ptr %4, align 4
  %14 = load i32, ptr @used, align 4
  %15 = sext i32 %14 to i64
  %16 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %15
  store i32 %13, ptr %16, align 4
  %17 = load i32, ptr %5, align 4
  %18 = zext i32 %17 to i64
  %19 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %18
  %20 = load i32, ptr %19, align 4
  %21 = load i32, ptr @used, align 4
  %22 = sext i32 %21 to i64
  %23 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %22
  store i32 %20, ptr %23, align 4
  %24 = load i32, ptr @used, align 4
  %25 = load i32, ptr %5, align 4
  %26 = zext i32 %25 to i64
  %27 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %26
  store i32 %24, ptr %27, align 4
  %28 = load i32, ptr @used, align 4
  %29 = add nsw i32 %28, 1
  store i32 %29, ptr @used, align 4
  ret void
}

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

; Function Attrs: allocsize(0)
declare ptr @malloc(i64 noundef) #2

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal double @cpu_now() #0 {
  %1 = alloca %struct.timespec, align 8
  %2 = call i32 @clock_gettime(i32 noundef 12, ptr noundef %1)
  %3 = getelementptr inbounds %struct.timespec, ptr %1, i32 0, i32 0
  %4 = load i64, ptr %3, align 8
  %5 = sitofp i64 %4 to double
  %6 = getelementptr inbounds %struct.timespec, ptr %1, i32 0, i32 1
  %7 = load i64, ptr %6, align 8
  %8 = sitofp i64 %7 to double
  %9 = call double @llvm.fmuladd.f64(double %5, double 1.000000e+09, double %8)
  ret double %9
}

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
define internal void @probe_naive(ptr noundef %0) #0 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  store ptr %0, ptr %6, align 8
  store i32 0, ptr %7, align 4
  br label %8

8:                                                ; preds = %51, %1
  %9 = load i32, ptr %7, align 4
  %10 = icmp slt i32 %9, 1048576
  br i1 %10, label %11, label %54

11:                                               ; preds = %8
  %12 = load ptr, ptr %6, align 8
  %13 = load i32, ptr %7, align 4
  %14 = sext i32 %13 to i64
  %15 = getelementptr inbounds i32, ptr %12, i64 %14
  %16 = load i32, ptr %15, align 4
  store i32 %16, ptr %2, align 4
  %17 = load i32, ptr %2, align 4
  %18 = mul i32 %17, -1640531535
  %19 = and i32 %18, 262143
  store i32 %19, ptr %3, align 4
  store i32 0, ptr %4, align 4
  %20 = load i32, ptr %3, align 4
  %21 = zext i32 %20 to i64
  %22 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %21
  %23 = load i32, ptr %22, align 4
  store i32 %23, ptr %5, align 4
  br label %24

24:                                               ; preds = %41, %11
  %25 = load i32, ptr %5, align 4
  %26 = icmp ne i32 %25, -1
  br i1 %26, label %27, label %46

27:                                               ; preds = %24
  %28 = load i32, ptr %5, align 4
  %29 = sext i32 %28 to i64
  %30 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %29
  %31 = load i32, ptr %30, align 4
  %32 = load i32, ptr %2, align 4
  %33 = icmp eq i32 %31, %32
  br i1 %33, label %34, label %41

34:                                               ; preds = %27
  %35 = load i32, ptr %5, align 4
  %36 = sext i32 %35 to i64
  %37 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %36
  %38 = load i32, ptr %37, align 4
  %39 = load i32, ptr %4, align 4
  %40 = add i32 %39, %38
  store i32 %40, ptr %4, align 4
  br label %41

41:                                               ; preds = %34, %27
  %42 = load i32, ptr %5, align 4
  %43 = sext i32 %42 to i64
  %44 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %43
  %45 = load i32, ptr %44, align 4
  store i32 %45, ptr %5, align 4
  br label %24, !llvm.loop !10

46:                                               ; preds = %24
  %47 = load i32, ptr %4, align 4
  %48 = load i32, ptr %7, align 4
  %49 = sext i32 %48 to i64
  %50 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %49
  store i32 %47, ptr %50, align 4
  br label %51

51:                                               ; preds = %46
  %52 = load i32, ptr %7, align 4
  %53 = add nsw i32 %52, 1
  store i32 %53, ptr %7, align 4
  br label %8, !llvm.loop !11

54:                                               ; preds = %8
  ret void
}

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal void @probe_sel(ptr noundef %0) #0 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  store ptr %0, ptr %6, align 8
  store i32 0, ptr %7, align 4
  br label %8

8:                                                ; preds = %53, %1
  %9 = load i32, ptr %7, align 4
  %10 = icmp slt i32 %9, 1048576
  br i1 %10, label %11, label %56

11:                                               ; preds = %8
  %12 = load ptr, ptr %6, align 8
  %13 = load i32, ptr %7, align 4
  %14 = sext i32 %13 to i64
  %15 = getelementptr inbounds i32, ptr %12, i64 %14
  %16 = load i32, ptr %15, align 4
  store i32 %16, ptr %2, align 4
  %17 = load i32, ptr %2, align 4
  %18 = mul i32 %17, -1640531535
  %19 = and i32 %18, 262143
  store i32 %19, ptr %3, align 4
  store i32 0, ptr %4, align 4
  %20 = load i32, ptr %3, align 4
  %21 = zext i32 %20 to i64
  %22 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %21
  %23 = load i32, ptr %22, align 4
  store i32 %23, ptr %5, align 4
  br label %24

24:                                               ; preds = %40, %11
  %25 = load i32, ptr %5, align 4
  %26 = icmp ne i32 %25, -1
  br i1 %26, label %27, label %48

27:                                               ; preds = %24
  %28 = load i32, ptr %5, align 4
  %29 = sext i32 %28 to i64
  %30 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %29
  %31 = load i32, ptr %30, align 4
  %32 = load i32, ptr %2, align 4
  %33 = icmp eq i32 %31, %32
  br i1 %33, label %34, label %39

34:                                               ; preds = %27
  %35 = load i32, ptr %5, align 4
  %36 = sext i32 %35 to i64
  %37 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %36
  %38 = load i32, ptr %37, align 4
  br label %40

39:                                               ; preds = %27
  br label %40

40:                                               ; preds = %39, %34
  %41 = phi i32 [ %38, %34 ], [ 0, %39 ]
  %42 = load i32, ptr %4, align 4
  %43 = add i32 %42, %41
  store i32 %43, ptr %4, align 4
  %44 = load i32, ptr %5, align 4
  %45 = sext i32 %44 to i64
  %46 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %45
  %47 = load i32, ptr %46, align 4
  store i32 %47, ptr %5, align 4
  br label %24, !llvm.loop !12

48:                                               ; preds = %24
  %49 = load i32, ptr %4, align 4
  %50 = load i32, ptr %7, align 4
  %51 = sext i32 %50 to i64
  %52 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %51
  store i32 %49, ptr %52, align 4
  br label %53

53:                                               ; preds = %48
  %54 = load i32, ptr %7, align 4
  %55 = add nsw i32 %54, 1
  store i32 %55, ptr %7, align 4
  br label %8, !llvm.loop !13

56:                                               ; preds = %8
  ret void
}

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal void @probe_manual(ptr noundef %0, i32 noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca ptr, align 8
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  %11 = alloca [16 x i32], align 4
  %12 = alloca [16 x i32], align 4
  %13 = alloca i32, align 4
  %14 = alloca i32, align 4
  %15 = alloca i32, align 4
  %16 = alloca i32, align 4
  %17 = alloca i32, align 4
  %18 = alloca i32, align 4
  %19 = alloca i32, align 4
  %20 = alloca i32, align 4
  store ptr %0, ptr %7, align 8
  store i32 %1, ptr %8, align 4
  %21 = load i32, ptr %8, align 4
  %22 = sdiv i32 1048576, %21
  store i32 %22, ptr %9, align 4
  store i32 0, ptr %10, align 4
  br label %23

23:                                               ; preds = %145, %2
  %24 = load i32, ptr %10, align 4
  %25 = load i32, ptr %9, align 4
  %26 = icmp slt i32 %24, %25
  br i1 %26, label %27, label %148

27:                                               ; preds = %23
  store i32 0, ptr %13, align 4
  br label %28

28:                                               ; preds = %54, %27
  %29 = load i32, ptr %13, align 4
  %30 = load i32, ptr %8, align 4
  %31 = icmp slt i32 %29, %30
  br i1 %31, label %32, label %57

32:                                               ; preds = %28
  %33 = load ptr, ptr %7, align 8
  %34 = load i32, ptr %10, align 4
  %35 = load i32, ptr %8, align 4
  %36 = mul nsw i32 %34, %35
  %37 = load i32, ptr %13, align 4
  %38 = add nsw i32 %36, %37
  %39 = sext i32 %38 to i64
  %40 = getelementptr inbounds i32, ptr %33, i64 %39
  %41 = load i32, ptr %40, align 4
  store i32 %41, ptr %14, align 4
  %42 = load i32, ptr %14, align 4
  %43 = mul i32 %42, -1640531535
  %44 = and i32 %43, 262143
  %45 = zext i32 %44 to i64
  %46 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %45
  %47 = load i32, ptr %46, align 4
  %48 = load i32, ptr %13, align 4
  %49 = sext i32 %48 to i64
  %50 = getelementptr inbounds [16 x i32], ptr %12, i64 0, i64 %49
  store i32 %47, ptr %50, align 4
  %51 = load i32, ptr %13, align 4
  %52 = sext i32 %51 to i64
  %53 = getelementptr inbounds [16 x i32], ptr %11, i64 0, i64 %52
  store i32 0, ptr %53, align 4
  br label %54

54:                                               ; preds = %32
  %55 = load i32, ptr %13, align 4
  %56 = add nsw i32 %55, 1
  store i32 %56, ptr %13, align 4
  br label %28, !llvm.loop !14

57:                                               ; preds = %28
  %58 = load i32, ptr %8, align 4
  store i32 %58, ptr %15, align 4
  br label %59

59:                                               ; preds = %123, %57
  %60 = load i32, ptr %15, align 4
  %61 = icmp ne i32 %60, 0
  br i1 %61, label %62, label %124

62:                                               ; preds = %59
  store i32 0, ptr %15, align 4
  store i32 0, ptr %16, align 4
  br label %63

63:                                               ; preds = %120, %62
  %64 = load i32, ptr %16, align 4
  %65 = load i32, ptr %8, align 4
  %66 = icmp slt i32 %64, %65
  br i1 %66, label %67, label %123

67:                                               ; preds = %63
  %68 = load i32, ptr %16, align 4
  %69 = sext i32 %68 to i64
  %70 = getelementptr inbounds [16 x i32], ptr %12, i64 0, i64 %69
  %71 = load i32, ptr %70, align 4
  store i32 %71, ptr %17, align 4
  %72 = load i32, ptr %17, align 4
  %73 = icmp ne i32 %72, -1
  br i1 %73, label %74, label %119

74:                                               ; preds = %67
  %75 = load ptr, ptr %7, align 8
  %76 = load i32, ptr %10, align 4
  %77 = load i32, ptr %8, align 4
  %78 = mul nsw i32 %76, %77
  %79 = load i32, ptr %16, align 4
  %80 = add nsw i32 %78, %79
  %81 = sext i32 %80 to i64
  %82 = getelementptr inbounds i32, ptr %75, i64 %81
  %83 = load i32, ptr %82, align 4
  store i32 %83, ptr %18, align 4
  %84 = load i32, ptr %17, align 4
  %85 = sext i32 %84 to i64
  %86 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %85
  %87 = load i32, ptr %86, align 4
  %88 = load i32, ptr %18, align 4
  %89 = icmp eq i32 %87, %88
  br i1 %89, label %90, label %95

90:                                               ; preds = %74
  %91 = load i32, ptr %17, align 4
  %92 = sext i32 %91 to i64
  %93 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %92
  %94 = load i32, ptr %93, align 4
  br label %96

95:                                               ; preds = %74
  br label %96

96:                                               ; preds = %95, %90
  %97 = phi i32 [ %94, %90 ], [ 0, %95 ]
  %98 = load i32, ptr %16, align 4
  %99 = sext i32 %98 to i64
  %100 = getelementptr inbounds [16 x i32], ptr %11, i64 0, i64 %99
  %101 = load i32, ptr %100, align 4
  %102 = add i32 %101, %97
  store i32 %102, ptr %100, align 4
  %103 = load i32, ptr %17, align 4
  %104 = sext i32 %103 to i64
  %105 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %104
  %106 = load i32, ptr %105, align 4
  %107 = load i32, ptr %16, align 4
  %108 = sext i32 %107 to i64
  %109 = getelementptr inbounds [16 x i32], ptr %12, i64 0, i64 %108
  store i32 %106, ptr %109, align 4
  %110 = load i32, ptr %16, align 4
  %111 = sext i32 %110 to i64
  %112 = getelementptr inbounds [16 x i32], ptr %12, i64 0, i64 %111
  %113 = load i32, ptr %112, align 4
  %114 = icmp ne i32 %113, -1
  br i1 %114, label %115, label %118

115:                                              ; preds = %96
  %116 = load i32, ptr %15, align 4
  %117 = add nsw i32 %116, 1
  store i32 %117, ptr %15, align 4
  br label %118

118:                                              ; preds = %115, %96
  br label %119

119:                                              ; preds = %118, %67
  br label %120

120:                                              ; preds = %119
  %121 = load i32, ptr %16, align 4
  %122 = add nsw i32 %121, 1
  store i32 %122, ptr %16, align 4
  br label %63, !llvm.loop !15

123:                                              ; preds = %63
  br label %59, !llvm.loop !16

124:                                              ; preds = %59
  store i32 0, ptr %19, align 4
  br label %125

125:                                              ; preds = %141, %124
  %126 = load i32, ptr %19, align 4
  %127 = load i32, ptr %8, align 4
  %128 = icmp slt i32 %126, %127
  br i1 %128, label %129, label %144

129:                                              ; preds = %125
  %130 = load i32, ptr %19, align 4
  %131 = sext i32 %130 to i64
  %132 = getelementptr inbounds [16 x i32], ptr %11, i64 0, i64 %131
  %133 = load i32, ptr %132, align 4
  %134 = load i32, ptr %10, align 4
  %135 = load i32, ptr %8, align 4
  %136 = mul nsw i32 %134, %135
  %137 = load i32, ptr %19, align 4
  %138 = add nsw i32 %136, %137
  %139 = sext i32 %138 to i64
  %140 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %139
  store i32 %133, ptr %140, align 4
  br label %141

141:                                              ; preds = %129
  %142 = load i32, ptr %19, align 4
  %143 = add nsw i32 %142, 1
  store i32 %143, ptr %19, align 4
  br label %125, !llvm.loop !17

144:                                              ; preds = %125
  br label %145

145:                                              ; preds = %144
  %146 = load i32, ptr %10, align 4
  %147 = add nsw i32 %146, 1
  store i32 %147, ptr %10, align 4
  br label %23, !llvm.loop !18

148:                                              ; preds = %23
  %149 = load i32, ptr %9, align 4
  %150 = load i32, ptr %8, align 4
  %151 = mul nsw i32 %149, %150
  store i32 %151, ptr %20, align 4
  br label %152

152:                                              ; preds = %195, %148
  %153 = load i32, ptr %20, align 4
  %154 = icmp slt i32 %153, 1048576
  br i1 %154, label %155, label %198

155:                                              ; preds = %152
  %156 = load ptr, ptr %7, align 8
  %157 = load i32, ptr %20, align 4
  %158 = sext i32 %157 to i64
  %159 = getelementptr inbounds i32, ptr %156, i64 %158
  %160 = load i32, ptr %159, align 4
  store i32 %160, ptr %3, align 4
  %161 = load i32, ptr %3, align 4
  %162 = mul i32 %161, -1640531535
  %163 = and i32 %162, 262143
  store i32 %163, ptr %4, align 4
  store i32 0, ptr %5, align 4
  %164 = load i32, ptr %4, align 4
  %165 = zext i32 %164 to i64
  %166 = getelementptr inbounds [262144 x i32], ptr @head, i64 0, i64 %165
  %167 = load i32, ptr %166, align 4
  store i32 %167, ptr %6, align 4
  br label %168

168:                                              ; preds = %185, %155
  %169 = load i32, ptr %6, align 4
  %170 = icmp ne i32 %169, -1
  br i1 %170, label %171, label %190

171:                                              ; preds = %168
  %172 = load i32, ptr %6, align 4
  %173 = sext i32 %172 to i64
  %174 = getelementptr inbounds [2097152 x i32], ptr @key, i64 0, i64 %173
  %175 = load i32, ptr %174, align 4
  %176 = load i32, ptr %3, align 4
  %177 = icmp eq i32 %175, %176
  br i1 %177, label %178, label %185

178:                                              ; preds = %171
  %179 = load i32, ptr %6, align 4
  %180 = sext i32 %179 to i64
  %181 = getelementptr inbounds [2097152 x i32], ptr @val, i64 0, i64 %180
  %182 = load i32, ptr %181, align 4
  %183 = load i32, ptr %5, align 4
  %184 = add i32 %183, %182
  store i32 %184, ptr %5, align 4
  br label %185

185:                                              ; preds = %178, %171
  %186 = load i32, ptr %6, align 4
  %187 = sext i32 %186 to i64
  %188 = getelementptr inbounds [2097152 x i32], ptr @nxt, i64 0, i64 %187
  %189 = load i32, ptr %188, align 4
  store i32 %189, ptr %6, align 4
  br label %168, !llvm.loop !10

190:                                              ; preds = %168
  %191 = load i32, ptr %5, align 4
  %192 = load i32, ptr %20, align 4
  %193 = sext i32 %192 to i64
  %194 = getelementptr inbounds [1048576 x i32], ptr @out, i64 0, i64 %193
  store i32 %191, ptr %194, align 4
  br label %195

195:                                              ; preds = %190
  %196 = load i32, ptr %20, align 4
  %197 = add nsw i32 %196, 1
  store i32 %197, ptr %20, align 4
  br label %152, !llvm.loop !19

198:                                              ; preds = %152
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
attributes #4 = { allocsize(0) }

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
