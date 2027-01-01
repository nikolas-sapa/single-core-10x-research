; ModuleID = '/Users/nikolassapalidis/single-core-10x-research/experiments/benchmarks/e_bdlgen_bfs.c'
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
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  %8 = alloca ptr, align 8
  %9 = alloca double, align 8
  %10 = alloca double, align 8
  %11 = alloca i64, align 8
  %12 = alloca double, align 8
  %13 = alloca double, align 8
  %14 = alloca i64, align 8
  %15 = alloca i32, align 4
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
  call void @build_graph()
  %33 = call ptr @malloc(i64 noundef 1048576) #5
  store ptr %33, ptr %8, align 8
  %34 = call double @cpu_now()
  store double %34, ptr %9, align 8
  %35 = call double @now()
  store double %35, ptr %10, align 8
  store i64 0, ptr %11, align 8
  %36 = load ptr, ptr %6, align 8
  %37 = call i32 @strcmp(ptr noundef %36, ptr noundef @.str.1)
  %38 = icmp ne i32 %37, 0
  br i1 %38, label %42, label %39

39:                                               ; preds = %24
  %40 = load ptr, ptr %8, align 8
  %41 = call i64 @bfs_naive(i32 noundef 0, ptr noundef %40)
  store i64 %41, ptr %11, align 8
  br label %86

42:                                               ; preds = %24
  %43 = load ptr, ptr %6, align 8
  %44 = call i32 @strcmp(ptr noundef %43, ptr noundef @.str.2)
  %45 = icmp ne i32 %44, 0
  br i1 %45, label %49, label %46

46:                                               ; preds = %42
  %47 = load ptr, ptr %8, align 8
  %48 = call i64 @bfs_pf(i32 noundef 0, ptr noundef %47)
  store i64 %48, ptr %11, align 8
  br label %85

49:                                               ; preds = %42
  %50 = load ptr, ptr %6, align 8
  %51 = call i32 @strcmp(ptr noundef %50, ptr noundef @.str.3)
  %52 = icmp ne i32 %51, 0
  br i1 %52, label %56, label %53

53:                                               ; preds = %49
  %54 = load ptr, ptr %8, align 8
  %55 = call i64 @bfs_batch(i32 noundef 0, ptr noundef %54, i32 noundef 8)
  store i64 %55, ptr %11, align 8
  br label %84

56:                                               ; preds = %49
  %57 = load ptr, ptr %6, align 8
  %58 = call i32 @strcmp(ptr noundef %57, ptr noundef @.str.4)
  %59 = icmp ne i32 %58, 0
  br i1 %59, label %63, label %60

60:                                               ; preds = %56
  %61 = load ptr, ptr %8, align 8
  %62 = call i64 @bfs_batch(i32 noundef 0, ptr noundef %61, i32 noundef 16)
  store i64 %62, ptr %11, align 8
  br label %83

63:                                               ; preds = %56
  %64 = load ptr, ptr %6, align 8
  %65 = call i32 @strcmp(ptr noundef %64, ptr noundef @.str.5)
  %66 = icmp ne i32 %65, 0
  br i1 %66, label %70, label %67

67:                                               ; preds = %63
  %68 = load ptr, ptr %8, align 8
  %69 = call i64 @bfs_gather(i32 noundef 0, ptr noundef %68, i32 noundef 8)
  store i64 %69, ptr %11, align 8
  br label %82

70:                                               ; preds = %63
  %71 = load ptr, ptr %6, align 8
  %72 = call i32 @strcmp(ptr noundef %71, ptr noundef @.str.6)
  %73 = icmp ne i32 %72, 0
  br i1 %73, label %77, label %74

74:                                               ; preds = %70
  %75 = load ptr, ptr %8, align 8
  %76 = call i64 @bfs_gather(i32 noundef 0, ptr noundef %75, i32 noundef 16)
  store i64 %76, ptr %11, align 8
  br label %81

77:                                               ; preds = %70
  %78 = load ptr, ptr @__stderrp, align 8
  %79 = load ptr, ptr %6, align 8
  %80 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %78, ptr noundef @.str.7, ptr noundef %79)
  store i32 2, ptr %3, align 4
  br label %122

81:                                               ; preds = %74
  br label %82

82:                                               ; preds = %81, %67
  br label %83

83:                                               ; preds = %82, %60
  br label %84

84:                                               ; preds = %83, %53
  br label %85

85:                                               ; preds = %84, %46
  br label %86

86:                                               ; preds = %85, %39
  %87 = call double @cpu_now()
  store double %87, ptr %12, align 8
  %88 = call double @now()
  store double %88, ptr %13, align 8
  store i64 0, ptr %14, align 8
  store i32 0, ptr %15, align 4
  br label %89

89:                                               ; preds = %102, %86
  %90 = load i32, ptr %15, align 4
  %91 = icmp slt i32 %90, 262144
  br i1 %91, label %92, label %105

92:                                               ; preds = %89
  %93 = load ptr, ptr %8, align 8
  %94 = load i32, ptr %15, align 4
  %95 = sext i32 %94 to i64
  %96 = getelementptr inbounds i32, ptr %93, i64 %95
  %97 = load i32, ptr %96, align 4
  %98 = add nsw i32 %97, 1
  %99 = sext i32 %98 to i64
  %100 = load i64, ptr %14, align 8
  %101 = add nsw i64 %100, %99
  store i64 %101, ptr %14, align 8
  br label %102

102:                                              ; preds = %92
  %103 = load i32, ptr %15, align 4
  %104 = add nsw i32 %103, 1
  store i32 %104, ptr %15, align 4
  br label %89, !llvm.loop !5

105:                                              ; preds = %89
  %106 = load ptr, ptr @__stderrp, align 8
  %107 = load i64, ptr %11, align 8
  %108 = load i64, ptr %14, align 8
  %109 = add nsw i64 %107, %108
  %110 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %106, ptr noundef @.str.8, i64 noundef %109)
  %111 = load ptr, ptr %6, align 8
  %112 = load i32, ptr %7, align 4
  %113 = load double, ptr %12, align 8
  %114 = load double, ptr %9, align 8
  %115 = fsub double %113, %114
  %116 = fdiv double %115, 1.000000e+06
  %117 = load double, ptr %13, align 8
  %118 = load double, ptr %10, align 8
  %119 = fsub double %117, %118
  %120 = fdiv double %119, 1.000000e+06
  %121 = call i32 (ptr, ...) @printf(ptr noundef @.str.9, ptr noundef %111, i32 noundef %112, double noundef %116, double noundef %120)
  store i32 0, ptr %3, align 4
  br label %122

122:                                              ; preds = %105, %77, %18
  %123 = load i32, ptr %3, align 4
  ret i32 %123
}

declare i32 @fprintf(ptr noundef, ptr noundef, ...) #1

declare i32 @atoi(ptr noundef) #1

declare i32 @pthread_set_qos_class_self_np(i32 noundef, i32 noundef) #1

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal void @build_graph() #0 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  br label %4

4:                                                ; preds = %25, %0
  %5 = load i32, ptr %1, align 4
  %6 = icmp slt i32 %5, 262144
  br i1 %6, label %7, label %28

7:                                                ; preds = %4
  store i32 0, ptr %2, align 4
  br label %8

8:                                                ; preds = %21, %7
  %9 = load i32, ptr %2, align 4
  %10 = icmp slt i32 %9, 4
  br i1 %10, label %11, label %24

11:                                               ; preds = %8
  %12 = call i64 @xs()
  %13 = and i64 %12, 262143
  %14 = trunc i64 %13 to i32
  %15 = load i32, ptr %1, align 4
  %16 = mul nsw i32 %15, 4
  %17 = load i32, ptr %2, align 4
  %18 = add nsw i32 %16, %17
  %19 = sext i32 %18 to i64
  %20 = getelementptr inbounds [1048576 x i32], ptr @col, i64 0, i64 %19
  store i32 %14, ptr %20, align 4
  br label %21

21:                                               ; preds = %11
  %22 = load i32, ptr %2, align 4
  %23 = add nsw i32 %22, 1
  store i32 %23, ptr %2, align 4
  br label %8, !llvm.loop !7

24:                                               ; preds = %8
  br label %25

25:                                               ; preds = %24
  %26 = load i32, ptr %1, align 4
  %27 = add nsw i32 %26, 1
  store i32 %27, ptr %1, align 4
  br label %4, !llvm.loop !8

28:                                               ; preds = %4
  store i32 0, ptr %3, align 4
  br label %29

29:                                               ; preds = %38, %28
  %30 = load i32, ptr %3, align 4
  %31 = icmp sle i32 %30, 262144
  br i1 %31, label %32, label %41

32:                                               ; preds = %29
  %33 = load i32, ptr %3, align 4
  %34 = mul nsw i32 %33, 4
  %35 = load i32, ptr %3, align 4
  %36 = sext i32 %35 to i64
  %37 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %36
  store i32 %34, ptr %37, align 4
  br label %38

38:                                               ; preds = %32
  %39 = load i32, ptr %3, align 4
  %40 = add nsw i32 %39, 1
  store i32 %40, ptr %3, align 4
  br label %29, !llvm.loop !9

41:                                               ; preds = %29
  ret void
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
define internal i64 @bfs_naive(i32 noundef %0, ptr noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca i64, align 8
  %6 = alloca i32, align 4
  %7 = alloca ptr, align 8
  %8 = alloca ptr, align 8
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  %13 = alloca i32, align 4
  %14 = alloca i32, align 4
  %15 = alloca i32, align 4
  %16 = alloca i32, align 4
  %17 = alloca i32, align 4
  %18 = alloca ptr, align 8
  store i32 %0, ptr %3, align 4
  store ptr %1, ptr %4, align 8
  store i64 0, ptr %5, align 8
  store i32 0, ptr %6, align 4
  br label %19

19:                                               ; preds = %27, %2
  %20 = load i32, ptr %6, align 4
  %21 = icmp slt i32 %20, 262144
  br i1 %21, label %22, label %30

22:                                               ; preds = %19
  %23 = load ptr, ptr %4, align 8
  %24 = load i32, ptr %6, align 4
  %25 = sext i32 %24 to i64
  %26 = getelementptr inbounds i32, ptr %23, i64 %25
  store i32 -1, ptr %26, align 4
  br label %27

27:                                               ; preds = %22
  %28 = load i32, ptr %6, align 4
  %29 = add nsw i32 %28, 1
  store i32 %29, ptr %6, align 4
  br label %19, !llvm.loop !10

30:                                               ; preds = %19
  %31 = call ptr @malloc(i64 noundef 1048576) #5
  store ptr %31, ptr %7, align 8
  %32 = call ptr @malloc(i64 noundef 1048576) #5
  store ptr %32, ptr %8, align 8
  store i32 0, ptr %9, align 4
  store i32 0, ptr %10, align 4
  store i32 0, ptr %11, align 4
  %33 = load i32, ptr %3, align 4
  %34 = load ptr, ptr %7, align 8
  %35 = load i32, ptr %9, align 4
  %36 = add nsw i32 %35, 1
  store i32 %36, ptr %9, align 4
  %37 = sext i32 %35 to i64
  %38 = getelementptr inbounds i32, ptr %34, i64 %37
  store i32 %33, ptr %38, align 4
  %39 = load ptr, ptr %4, align 8
  %40 = load i32, ptr %3, align 4
  %41 = sext i32 %40 to i64
  %42 = getelementptr inbounds i32, ptr %39, i64 %41
  store i32 0, ptr %42, align 4
  br label %43

43:                                               ; preds = %108, %30
  %44 = load i32, ptr %9, align 4
  %45 = icmp ne i32 %44, 0
  br i1 %45, label %46, label %113

46:                                               ; preds = %43
  store i32 0, ptr %10, align 4
  %47 = load i32, ptr %11, align 4
  %48 = add nsw i32 %47, 1
  store i32 %48, ptr %11, align 4
  store i32 0, ptr %12, align 4
  br label %49

49:                                               ; preds = %105, %46
  %50 = load i32, ptr %12, align 4
  %51 = load i32, ptr %9, align 4
  %52 = icmp slt i32 %50, %51
  br i1 %52, label %53, label %108

53:                                               ; preds = %49
  %54 = load ptr, ptr %7, align 8
  %55 = load i32, ptr %12, align 4
  %56 = sext i32 %55 to i64
  %57 = getelementptr inbounds i32, ptr %54, i64 %56
  %58 = load i32, ptr %57, align 4
  store i32 %58, ptr %13, align 4
  %59 = load i32, ptr %13, align 4
  %60 = sext i32 %59 to i64
  %61 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %60
  %62 = load i32, ptr %61, align 4
  store i32 %62, ptr %14, align 4
  %63 = load i32, ptr %13, align 4
  %64 = add nsw i32 %63, 1
  %65 = sext i32 %64 to i64
  %66 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %65
  %67 = load i32, ptr %66, align 4
  store i32 %67, ptr %15, align 4
  %68 = load i32, ptr %14, align 4
  store i32 %68, ptr %16, align 4
  br label %69

69:                                               ; preds = %101, %53
  %70 = load i32, ptr %16, align 4
  %71 = load i32, ptr %15, align 4
  %72 = icmp slt i32 %70, %71
  br i1 %72, label %73, label %104

73:                                               ; preds = %69
  %74 = load i32, ptr %16, align 4
  %75 = sext i32 %74 to i64
  %76 = getelementptr inbounds [1048576 x i32], ptr @col, i64 0, i64 %75
  %77 = load i32, ptr %76, align 4
  store i32 %77, ptr %17, align 4
  %78 = load ptr, ptr %4, align 8
  %79 = load i32, ptr %17, align 4
  %80 = sext i32 %79 to i64
  %81 = getelementptr inbounds i32, ptr %78, i64 %80
  %82 = load i32, ptr %81, align 4
  %83 = icmp eq i32 %82, -1
  br i1 %83, label %84, label %100

84:                                               ; preds = %73
  %85 = load i32, ptr %11, align 4
  %86 = load ptr, ptr %4, align 8
  %87 = load i32, ptr %17, align 4
  %88 = sext i32 %87 to i64
  %89 = getelementptr inbounds i32, ptr %86, i64 %88
  store i32 %85, ptr %89, align 4
  %90 = load i32, ptr %17, align 4
  %91 = load ptr, ptr %8, align 8
  %92 = load i32, ptr %10, align 4
  %93 = add nsw i32 %92, 1
  store i32 %93, ptr %10, align 4
  %94 = sext i32 %92 to i64
  %95 = getelementptr inbounds i32, ptr %91, i64 %94
  store i32 %90, ptr %95, align 4
  %96 = load i32, ptr %17, align 4
  %97 = sext i32 %96 to i64
  %98 = load i64, ptr %5, align 8
  %99 = add nsw i64 %98, %97
  store i64 %99, ptr %5, align 8
  br label %100

100:                                              ; preds = %84, %73
  br label %101

101:                                              ; preds = %100
  %102 = load i32, ptr %16, align 4
  %103 = add nsw i32 %102, 1
  store i32 %103, ptr %16, align 4
  br label %69, !llvm.loop !11

104:                                              ; preds = %69
  br label %105

105:                                              ; preds = %104
  %106 = load i32, ptr %12, align 4
  %107 = add nsw i32 %106, 1
  store i32 %107, ptr %12, align 4
  br label %49, !llvm.loop !12

108:                                              ; preds = %49
  %109 = load ptr, ptr %7, align 8
  store ptr %109, ptr %18, align 8
  %110 = load ptr, ptr %8, align 8
  store ptr %110, ptr %7, align 8
  %111 = load ptr, ptr %18, align 8
  store ptr %111, ptr %8, align 8
  %112 = load i32, ptr %10, align 4
  store i32 %112, ptr %9, align 4
  br label %43, !llvm.loop !13

113:                                              ; preds = %43
  %114 = load ptr, ptr %7, align 8
  call void @free(ptr noundef %114)
  %115 = load ptr, ptr %8, align 8
  call void @free(ptr noundef %115)
  %116 = load i64, ptr %5, align 8
  ret i64 %116
}

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal i64 @bfs_pf(i32 noundef %0, ptr noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca i64, align 8
  %6 = alloca i32, align 4
  %7 = alloca ptr, align 8
  %8 = alloca ptr, align 8
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  %13 = alloca i32, align 4
  %14 = alloca i32, align 4
  %15 = alloca i32, align 4
  %16 = alloca ptr, align 8
  store i32 %0, ptr %3, align 4
  store ptr %1, ptr %4, align 8
  store i64 0, ptr %5, align 8
  store i32 0, ptr %6, align 4
  br label %17

17:                                               ; preds = %25, %2
  %18 = load i32, ptr %6, align 4
  %19 = icmp slt i32 %18, 262144
  br i1 %19, label %20, label %28

20:                                               ; preds = %17
  %21 = load ptr, ptr %4, align 8
  %22 = load i32, ptr %6, align 4
  %23 = sext i32 %22 to i64
  %24 = getelementptr inbounds i32, ptr %21, i64 %23
  store i32 -1, ptr %24, align 4
  br label %25

25:                                               ; preds = %20
  %26 = load i32, ptr %6, align 4
  %27 = add nsw i32 %26, 1
  store i32 %27, ptr %6, align 4
  br label %17, !llvm.loop !14

28:                                               ; preds = %17
  %29 = call ptr @malloc(i64 noundef 1048576) #5
  store ptr %29, ptr %7, align 8
  %30 = call ptr @malloc(i64 noundef 1048576) #5
  store ptr %30, ptr %8, align 8
  store i32 0, ptr %9, align 4
  store i32 0, ptr %10, align 4
  store i32 0, ptr %11, align 4
  %31 = load i32, ptr %3, align 4
  %32 = load ptr, ptr %7, align 8
  %33 = load i32, ptr %9, align 4
  %34 = add nsw i32 %33, 1
  store i32 %34, ptr %9, align 4
  %35 = sext i32 %33 to i64
  %36 = getelementptr inbounds i32, ptr %32, i64 %35
  store i32 %31, ptr %36, align 4
  %37 = load ptr, ptr %4, align 8
  %38 = load i32, ptr %3, align 4
  %39 = sext i32 %38 to i64
  %40 = getelementptr inbounds i32, ptr %37, i64 %39
  store i32 0, ptr %40, align 4
  br label %41

41:                                               ; preds = %125, %28
  %42 = load i32, ptr %9, align 4
  %43 = icmp ne i32 %42, 0
  br i1 %43, label %44, label %130

44:                                               ; preds = %41
  store i32 0, ptr %10, align 4
  %45 = load i32, ptr %11, align 4
  %46 = add nsw i32 %45, 1
  store i32 %46, ptr %11, align 4
  store i32 0, ptr %12, align 4
  br label %47

47:                                               ; preds = %122, %44
  %48 = load i32, ptr %12, align 4
  %49 = load i32, ptr %9, align 4
  %50 = icmp slt i32 %48, %49
  br i1 %50, label %51, label %125

51:                                               ; preds = %47
  %52 = load ptr, ptr %7, align 8
  %53 = load i32, ptr %12, align 4
  %54 = sext i32 %53 to i64
  %55 = getelementptr inbounds i32, ptr %52, i64 %54
  %56 = load i32, ptr %55, align 4
  %57 = sext i32 %56 to i64
  %58 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %57
  %59 = load i32, ptr %58, align 4
  store i32 %59, ptr %13, align 4
  %60 = load i32, ptr %12, align 4
  %61 = add nsw i32 %60, 4
  %62 = load i32, ptr %9, align 4
  %63 = icmp slt i32 %61, %62
  br i1 %63, label %64, label %76

64:                                               ; preds = %51
  %65 = load ptr, ptr %7, align 8
  %66 = load i32, ptr %12, align 4
  %67 = add nsw i32 %66, 4
  %68 = sext i32 %67 to i64
  %69 = getelementptr inbounds i32, ptr %65, i64 %68
  %70 = load i32, ptr %69, align 4
  %71 = sext i32 %70 to i64
  %72 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %71
  %73 = load i32, ptr %72, align 4
  %74 = sext i32 %73 to i64
  %75 = getelementptr inbounds [1048576 x i32], ptr @col, i64 0, i64 %74
  call void @llvm.prefetch.p0(ptr %75, i32 0, i32 3, i32 1)
  br label %76

76:                                               ; preds = %64, %51
  %77 = load i32, ptr %13, align 4
  store i32 %77, ptr %14, align 4
  br label %78

78:                                               ; preds = %118, %76
  %79 = load i32, ptr %14, align 4
  %80 = load ptr, ptr %7, align 8
  %81 = load i32, ptr %12, align 4
  %82 = sext i32 %81 to i64
  %83 = getelementptr inbounds i32, ptr %80, i64 %82
  %84 = load i32, ptr %83, align 4
  %85 = add nsw i32 %84, 1
  %86 = sext i32 %85 to i64
  %87 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %86
  %88 = load i32, ptr %87, align 4
  %89 = icmp slt i32 %79, %88
  br i1 %89, label %90, label %121

90:                                               ; preds = %78
  %91 = load i32, ptr %14, align 4
  %92 = sext i32 %91 to i64
  %93 = getelementptr inbounds [1048576 x i32], ptr @col, i64 0, i64 %92
  %94 = load i32, ptr %93, align 4
  store i32 %94, ptr %15, align 4
  %95 = load ptr, ptr %4, align 8
  %96 = load i32, ptr %15, align 4
  %97 = sext i32 %96 to i64
  %98 = getelementptr inbounds i32, ptr %95, i64 %97
  %99 = load i32, ptr %98, align 4
  %100 = icmp eq i32 %99, -1
  br i1 %100, label %101, label %117

101:                                              ; preds = %90
  %102 = load i32, ptr %11, align 4
  %103 = load ptr, ptr %4, align 8
  %104 = load i32, ptr %15, align 4
  %105 = sext i32 %104 to i64
  %106 = getelementptr inbounds i32, ptr %103, i64 %105
  store i32 %102, ptr %106, align 4
  %107 = load i32, ptr %15, align 4
  %108 = load ptr, ptr %8, align 8
  %109 = load i32, ptr %10, align 4
  %110 = add nsw i32 %109, 1
  store i32 %110, ptr %10, align 4
  %111 = sext i32 %109 to i64
  %112 = getelementptr inbounds i32, ptr %108, i64 %111
  store i32 %107, ptr %112, align 4
  %113 = load i32, ptr %15, align 4
  %114 = sext i32 %113 to i64
  %115 = load i64, ptr %5, align 8
  %116 = add nsw i64 %115, %114
  store i64 %116, ptr %5, align 8
  br label %117

117:                                              ; preds = %101, %90
  br label %118

118:                                              ; preds = %117
  %119 = load i32, ptr %14, align 4
  %120 = add nsw i32 %119, 1
  store i32 %120, ptr %14, align 4
  br label %78, !llvm.loop !15

121:                                              ; preds = %78
  br label %122

122:                                              ; preds = %121
  %123 = load i32, ptr %12, align 4
  %124 = add nsw i32 %123, 1
  store i32 %124, ptr %12, align 4
  br label %47, !llvm.loop !16

125:                                              ; preds = %47
  %126 = load ptr, ptr %7, align 8
  store ptr %126, ptr %16, align 8
  %127 = load ptr, ptr %8, align 8
  store ptr %127, ptr %7, align 8
  %128 = load ptr, ptr %16, align 8
  store ptr %128, ptr %8, align 8
  %129 = load i32, ptr %10, align 4
  store i32 %129, ptr %9, align 4
  br label %41, !llvm.loop !17

130:                                              ; preds = %41
  %131 = load ptr, ptr %7, align 8
  call void @free(ptr noundef %131)
  %132 = load ptr, ptr %8, align 8
  call void @free(ptr noundef %132)
  %133 = load i64, ptr %5, align 8
  ret i64 %133
}

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal i64 @bfs_batch(i32 noundef %0, ptr noundef %1, i32 noundef %2) #0 {
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i64, align 8
  %8 = alloca i32, align 4
  %9 = alloca ptr, align 8
  %10 = alloca ptr, align 8
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  %13 = alloca i32, align 4
  %14 = alloca i32, align 4
  %15 = alloca [16 x i32], align 4
  %16 = alloca [16 x i32], align 4
  %17 = alloca [16 x i32], align 4
  %18 = alloca i32, align 4
  %19 = alloca i32, align 4
  %20 = alloca i32, align 4
  %21 = alloca i32, align 4
  %22 = alloca i32, align 4
  %23 = alloca i32, align 4
  %24 = alloca i32, align 4
  %25 = alloca i32, align 4
  %26 = alloca i32, align 4
  %27 = alloca ptr, align 8
  store i32 %0, ptr %4, align 4
  store ptr %1, ptr %5, align 8
  store i32 %2, ptr %6, align 4
  store i64 0, ptr %7, align 8
  store i32 0, ptr %8, align 4
  br label %28

28:                                               ; preds = %36, %3
  %29 = load i32, ptr %8, align 4
  %30 = icmp slt i32 %29, 262144
  br i1 %30, label %31, label %39

31:                                               ; preds = %28
  %32 = load ptr, ptr %5, align 8
  %33 = load i32, ptr %8, align 4
  %34 = sext i32 %33 to i64
  %35 = getelementptr inbounds i32, ptr %32, i64 %34
  store i32 -1, ptr %35, align 4
  br label %36

36:                                               ; preds = %31
  %37 = load i32, ptr %8, align 4
  %38 = add nsw i32 %37, 1
  store i32 %38, ptr %8, align 4
  br label %28, !llvm.loop !18

39:                                               ; preds = %28
  %40 = call ptr @malloc(i64 noundef 1048576) #5
  store ptr %40, ptr %9, align 8
  %41 = call ptr @malloc(i64 noundef 1048576) #5
  store ptr %41, ptr %10, align 8
  store i32 0, ptr %11, align 4
  store i32 0, ptr %12, align 4
  store i32 0, ptr %13, align 4
  %42 = load i32, ptr %4, align 4
  %43 = load ptr, ptr %9, align 8
  %44 = load i32, ptr %11, align 4
  %45 = add nsw i32 %44, 1
  store i32 %45, ptr %11, align 4
  %46 = sext i32 %44 to i64
  %47 = getelementptr inbounds i32, ptr %43, i64 %46
  store i32 %42, ptr %47, align 4
  %48 = load ptr, ptr %5, align 8
  %49 = load i32, ptr %4, align 4
  %50 = sext i32 %49 to i64
  %51 = getelementptr inbounds i32, ptr %48, i64 %50
  store i32 0, ptr %51, align 4
  br label %52

52:                                               ; preds = %221, %39
  %53 = load i32, ptr %11, align 4
  %54 = icmp ne i32 %53, 0
  br i1 %54, label %55, label %226

55:                                               ; preds = %52
  store i32 0, ptr %12, align 4
  %56 = load i32, ptr %13, align 4
  %57 = add nsw i32 %56, 1
  store i32 %57, ptr %13, align 4
  store i32 0, ptr %14, align 4
  br label %58

58:                                               ; preds = %157, %55
  %59 = load i32, ptr %14, align 4
  %60 = load i32, ptr %6, align 4
  %61 = add nsw i32 %59, %60
  %62 = load i32, ptr %11, align 4
  %63 = icmp sle i32 %61, %62
  br i1 %63, label %64, label %161

64:                                               ; preds = %58
  store i32 0, ptr %18, align 4
  br label %65

65:                                               ; preds = %101, %64
  %66 = load i32, ptr %18, align 4
  %67 = load i32, ptr %6, align 4
  %68 = icmp slt i32 %66, %67
  br i1 %68, label %69, label %104

69:                                               ; preds = %65
  %70 = load ptr, ptr %9, align 8
  %71 = load i32, ptr %14, align 4
  %72 = load i32, ptr %18, align 4
  %73 = add nsw i32 %71, %72
  %74 = sext i32 %73 to i64
  %75 = getelementptr inbounds i32, ptr %70, i64 %74
  %76 = load i32, ptr %75, align 4
  %77 = load i32, ptr %18, align 4
  %78 = sext i32 %77 to i64
  %79 = getelementptr inbounds [16 x i32], ptr %15, i64 0, i64 %78
  store i32 %76, ptr %79, align 4
  %80 = load i32, ptr %18, align 4
  %81 = sext i32 %80 to i64
  %82 = getelementptr inbounds [16 x i32], ptr %15, i64 0, i64 %81
  %83 = load i32, ptr %82, align 4
  %84 = sext i32 %83 to i64
  %85 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %84
  %86 = load i32, ptr %85, align 4
  %87 = load i32, ptr %18, align 4
  %88 = sext i32 %87 to i64
  %89 = getelementptr inbounds [16 x i32], ptr %16, i64 0, i64 %88
  store i32 %86, ptr %89, align 4
  %90 = load i32, ptr %18, align 4
  %91 = sext i32 %90 to i64
  %92 = getelementptr inbounds [16 x i32], ptr %15, i64 0, i64 %91
  %93 = load i32, ptr %92, align 4
  %94 = add nsw i32 %93, 1
  %95 = sext i32 %94 to i64
  %96 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %95
  %97 = load i32, ptr %96, align 4
  %98 = load i32, ptr %18, align 4
  %99 = sext i32 %98 to i64
  %100 = getelementptr inbounds [16 x i32], ptr %17, i64 0, i64 %99
  store i32 %97, ptr %100, align 4
  br label %101

101:                                              ; preds = %69
  %102 = load i32, ptr %18, align 4
  %103 = add nsw i32 %102, 1
  store i32 %103, ptr %18, align 4
  br label %65, !llvm.loop !19

104:                                              ; preds = %65
  store i32 0, ptr %19, align 4
  br label %105

105:                                              ; preds = %153, %104
  %106 = load i32, ptr %19, align 4
  %107 = load i32, ptr %6, align 4
  %108 = icmp slt i32 %106, %107
  br i1 %108, label %109, label %156

109:                                              ; preds = %105
  %110 = load i32, ptr %19, align 4
  %111 = sext i32 %110 to i64
  %112 = getelementptr inbounds [16 x i32], ptr %16, i64 0, i64 %111
  %113 = load i32, ptr %112, align 4
  store i32 %113, ptr %20, align 4
  br label %114

114:                                              ; preds = %149, %109
  %115 = load i32, ptr %20, align 4
  %116 = load i32, ptr %19, align 4
  %117 = sext i32 %116 to i64
  %118 = getelementptr inbounds [16 x i32], ptr %17, i64 0, i64 %117
  %119 = load i32, ptr %118, align 4
  %120 = icmp slt i32 %115, %119
  br i1 %120, label %121, label %152

121:                                              ; preds = %114
  %122 = load i32, ptr %20, align 4
  %123 = sext i32 %122 to i64
  %124 = getelementptr inbounds [1048576 x i32], ptr @col, i64 0, i64 %123
  %125 = load i32, ptr %124, align 4
  store i32 %125, ptr %21, align 4
  %126 = load ptr, ptr %5, align 8
  %127 = load i32, ptr %21, align 4
  %128 = sext i32 %127 to i64
  %129 = getelementptr inbounds i32, ptr %126, i64 %128
  %130 = load i32, ptr %129, align 4
  %131 = icmp eq i32 %130, -1
  br i1 %131, label %132, label %148

132:                                              ; preds = %121
  %133 = load i32, ptr %13, align 4
  %134 = load ptr, ptr %5, align 8
  %135 = load i32, ptr %21, align 4
  %136 = sext i32 %135 to i64
  %137 = getelementptr inbounds i32, ptr %134, i64 %136
  store i32 %133, ptr %137, align 4
  %138 = load i32, ptr %21, align 4
  %139 = load ptr, ptr %10, align 8
  %140 = load i32, ptr %12, align 4
  %141 = add nsw i32 %140, 1
  store i32 %141, ptr %12, align 4
  %142 = sext i32 %140 to i64
  %143 = getelementptr inbounds i32, ptr %139, i64 %142
  store i32 %138, ptr %143, align 4
  %144 = load i32, ptr %21, align 4
  %145 = sext i32 %144 to i64
  %146 = load i64, ptr %7, align 8
  %147 = add nsw i64 %146, %145
  store i64 %147, ptr %7, align 8
  br label %148

148:                                              ; preds = %132, %121
  br label %149

149:                                              ; preds = %148
  %150 = load i32, ptr %20, align 4
  %151 = add nsw i32 %150, 1
  store i32 %151, ptr %20, align 4
  br label %114, !llvm.loop !20

152:                                              ; preds = %114
  br label %153

153:                                              ; preds = %152
  %154 = load i32, ptr %19, align 4
  %155 = add nsw i32 %154, 1
  store i32 %155, ptr %19, align 4
  br label %105, !llvm.loop !21

156:                                              ; preds = %105
  br label %157

157:                                              ; preds = %156
  %158 = load i32, ptr %6, align 4
  %159 = load i32, ptr %14, align 4
  %160 = add nsw i32 %159, %158
  store i32 %160, ptr %14, align 4
  br label %58, !llvm.loop !22

161:                                              ; preds = %58
  br label %162

162:                                              ; preds = %218, %161
  %163 = load i32, ptr %14, align 4
  %164 = load i32, ptr %11, align 4
  %165 = icmp slt i32 %163, %164
  br i1 %165, label %166, label %221

166:                                              ; preds = %162
  %167 = load ptr, ptr %9, align 8
  %168 = load i32, ptr %14, align 4
  %169 = sext i32 %168 to i64
  %170 = getelementptr inbounds i32, ptr %167, i64 %169
  %171 = load i32, ptr %170, align 4
  store i32 %171, ptr %22, align 4
  %172 = load i32, ptr %22, align 4
  %173 = sext i32 %172 to i64
  %174 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %173
  %175 = load i32, ptr %174, align 4
  store i32 %175, ptr %23, align 4
  %176 = load i32, ptr %22, align 4
  %177 = add nsw i32 %176, 1
  %178 = sext i32 %177 to i64
  %179 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %178
  %180 = load i32, ptr %179, align 4
  store i32 %180, ptr %24, align 4
  %181 = load i32, ptr %23, align 4
  store i32 %181, ptr %25, align 4
  br label %182

182:                                              ; preds = %214, %166
  %183 = load i32, ptr %25, align 4
  %184 = load i32, ptr %24, align 4
  %185 = icmp slt i32 %183, %184
  br i1 %185, label %186, label %217

186:                                              ; preds = %182
  %187 = load i32, ptr %25, align 4
  %188 = sext i32 %187 to i64
  %189 = getelementptr inbounds [1048576 x i32], ptr @col, i64 0, i64 %188
  %190 = load i32, ptr %189, align 4
  store i32 %190, ptr %26, align 4
  %191 = load ptr, ptr %5, align 8
  %192 = load i32, ptr %26, align 4
  %193 = sext i32 %192 to i64
  %194 = getelementptr inbounds i32, ptr %191, i64 %193
  %195 = load i32, ptr %194, align 4
  %196 = icmp eq i32 %195, -1
  br i1 %196, label %197, label %213

197:                                              ; preds = %186
  %198 = load i32, ptr %13, align 4
  %199 = load ptr, ptr %5, align 8
  %200 = load i32, ptr %26, align 4
  %201 = sext i32 %200 to i64
  %202 = getelementptr inbounds i32, ptr %199, i64 %201
  store i32 %198, ptr %202, align 4
  %203 = load i32, ptr %26, align 4
  %204 = load ptr, ptr %10, align 8
  %205 = load i32, ptr %12, align 4
  %206 = add nsw i32 %205, 1
  store i32 %206, ptr %12, align 4
  %207 = sext i32 %205 to i64
  %208 = getelementptr inbounds i32, ptr %204, i64 %207
  store i32 %203, ptr %208, align 4
  %209 = load i32, ptr %26, align 4
  %210 = sext i32 %209 to i64
  %211 = load i64, ptr %7, align 8
  %212 = add nsw i64 %211, %210
  store i64 %212, ptr %7, align 8
  br label %213

213:                                              ; preds = %197, %186
  br label %214

214:                                              ; preds = %213
  %215 = load i32, ptr %25, align 4
  %216 = add nsw i32 %215, 1
  store i32 %216, ptr %25, align 4
  br label %182, !llvm.loop !23

217:                                              ; preds = %182
  br label %218

218:                                              ; preds = %217
  %219 = load i32, ptr %14, align 4
  %220 = add nsw i32 %219, 1
  store i32 %220, ptr %14, align 4
  br label %162, !llvm.loop !24

221:                                              ; preds = %162
  %222 = load ptr, ptr %9, align 8
  store ptr %222, ptr %27, align 8
  %223 = load ptr, ptr %10, align 8
  store ptr %223, ptr %9, align 8
  %224 = load ptr, ptr %27, align 8
  store ptr %224, ptr %10, align 8
  %225 = load i32, ptr %12, align 4
  store i32 %225, ptr %11, align 4
  br label %52, !llvm.loop !25

226:                                              ; preds = %52
  %227 = load ptr, ptr %9, align 8
  call void @free(ptr noundef %227)
  %228 = load ptr, ptr %10, align 8
  call void @free(ptr noundef %228)
  %229 = load i64, ptr %7, align 8
  ret i64 %229
}

; Function Attrs: noinline nounwind ssp uwtable(sync)
define internal i64 @bfs_gather(i32 noundef %0, ptr noundef %1, i32 noundef %2) #0 {
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i64, align 8
  %8 = alloca i32, align 4
  %9 = alloca ptr, align 8
  %10 = alloca ptr, align 8
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  %13 = alloca i32, align 4
  %14 = alloca i32, align 4
  %15 = alloca i32, align 4
  %16 = alloca i32, align 4
  %17 = alloca i32, align 4
  %18 = alloca i32, align 4
  %19 = alloca i32, align 4
  %20 = alloca i32, align 4
  %21 = alloca i32, align 4
  %22 = alloca i32, align 4
  %23 = alloca i32, align 4
  %24 = alloca i32, align 4
  %25 = alloca i32, align 4
  %26 = alloca i32, align 4
  %27 = alloca i32, align 4
  %28 = alloca i32, align 4
  %29 = alloca i32, align 4
  %30 = alloca i32, align 4
  %31 = alloca ptr, align 8
  store i32 %0, ptr %4, align 4
  store ptr %1, ptr %5, align 8
  store i32 %2, ptr %6, align 4
  store i64 0, ptr %7, align 8
  store i32 0, ptr %8, align 4
  br label %32

32:                                               ; preds = %40, %3
  %33 = load i32, ptr %8, align 4
  %34 = icmp slt i32 %33, 262144
  br i1 %34, label %35, label %43

35:                                               ; preds = %32
  %36 = load ptr, ptr %5, align 8
  %37 = load i32, ptr %8, align 4
  %38 = sext i32 %37 to i64
  %39 = getelementptr inbounds i32, ptr %36, i64 %38
  store i32 -1, ptr %39, align 4
  br label %40

40:                                               ; preds = %35
  %41 = load i32, ptr %8, align 4
  %42 = add nsw i32 %41, 1
  store i32 %42, ptr %8, align 4
  br label %32, !llvm.loop !26

43:                                               ; preds = %32
  %44 = call ptr @malloc(i64 noundef 1048576) #5
  store ptr %44, ptr %9, align 8
  %45 = call ptr @malloc(i64 noundef 1048576) #5
  store ptr %45, ptr %10, align 8
  store i32 0, ptr %11, align 4
  store i32 0, ptr %12, align 4
  store i32 0, ptr %13, align 4
  %46 = load i32, ptr %4, align 4
  %47 = load ptr, ptr %9, align 8
  %48 = load i32, ptr %11, align 4
  %49 = add nsw i32 %48, 1
  store i32 %49, ptr %11, align 4
  %50 = sext i32 %48 to i64
  %51 = getelementptr inbounds i32, ptr %47, i64 %50
  store i32 %46, ptr %51, align 4
  %52 = load ptr, ptr %5, align 8
  %53 = load i32, ptr %4, align 4
  %54 = sext i32 %53 to i64
  %55 = getelementptr inbounds i32, ptr %52, i64 %54
  store i32 0, ptr %55, align 4
  br label %56

56:                                               ; preds = %238, %43
  %57 = load i32, ptr %11, align 4
  %58 = icmp ne i32 %57, 0
  br i1 %58, label %59, label %243

59:                                               ; preds = %56
  store i32 0, ptr %12, align 4
  %60 = load i32, ptr %13, align 4
  %61 = add nsw i32 %60, 1
  store i32 %61, ptr %13, align 4
  store i32 0, ptr %14, align 4
  br label %62

62:                                               ; preds = %174, %59
  %63 = load i32, ptr %14, align 4
  %64 = load i32, ptr %6, align 4
  %65 = add nsw i32 %63, %64
  %66 = load i32, ptr %11, align 4
  %67 = icmp sle i32 %65, %66
  br i1 %67, label %68, label %178

68:                                               ; preds = %62
  store i32 0, ptr %15, align 4
  br label %69

69:                                               ; preds = %108, %68
  %70 = load i32, ptr %15, align 4
  %71 = load i32, ptr %6, align 4
  %72 = icmp slt i32 %70, %71
  br i1 %72, label %73, label %111

73:                                               ; preds = %69
  %74 = load ptr, ptr %9, align 8
  %75 = load i32, ptr %14, align 4
  %76 = load i32, ptr %15, align 4
  %77 = add nsw i32 %75, %76
  %78 = sext i32 %77 to i64
  %79 = getelementptr inbounds i32, ptr %74, i64 %78
  %80 = load i32, ptr %79, align 4
  store i32 %80, ptr %16, align 4
  %81 = load i32, ptr %16, align 4
  %82 = sext i32 %81 to i64
  %83 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %82
  %84 = load i32, ptr %83, align 4
  store i32 %84, ptr %17, align 4
  %85 = load i32, ptr %16, align 4
  %86 = add nsw i32 %85, 1
  %87 = sext i32 %86 to i64
  %88 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %87
  %89 = load i32, ptr %88, align 4
  store i32 %89, ptr %18, align 4
  %90 = load i32, ptr %17, align 4
  store i32 %90, ptr %19, align 4
  br label %91

91:                                               ; preds = %104, %73
  %92 = load i32, ptr %19, align 4
  %93 = load i32, ptr %18, align 4
  %94 = icmp slt i32 %92, %93
  br i1 %94, label %95, label %107

95:                                               ; preds = %91
  %96 = load ptr, ptr %5, align 8
  %97 = load i32, ptr %19, align 4
  %98 = sext i32 %97 to i64
  %99 = getelementptr inbounds [1048576 x i32], ptr @col, i64 0, i64 %98
  %100 = load i32, ptr %99, align 4
  %101 = sext i32 %100 to i64
  %102 = getelementptr inbounds i32, ptr %96, i64 %101
  %103 = load i32, ptr %102, align 4
  br label %104

104:                                              ; preds = %95
  %105 = load i32, ptr %19, align 4
  %106 = add nsw i32 %105, 1
  store i32 %106, ptr %19, align 4
  br label %91, !llvm.loop !27

107:                                              ; preds = %91
  br label %108

108:                                              ; preds = %107
  %109 = load i32, ptr %15, align 4
  %110 = add nsw i32 %109, 1
  store i32 %110, ptr %15, align 4
  br label %69, !llvm.loop !28

111:                                              ; preds = %69
  store i32 0, ptr %20, align 4
  br label %112

112:                                              ; preds = %170, %111
  %113 = load i32, ptr %20, align 4
  %114 = load i32, ptr %6, align 4
  %115 = icmp slt i32 %113, %114
  br i1 %115, label %116, label %173

116:                                              ; preds = %112
  %117 = load ptr, ptr %9, align 8
  %118 = load i32, ptr %14, align 4
  %119 = load i32, ptr %20, align 4
  %120 = add nsw i32 %118, %119
  %121 = sext i32 %120 to i64
  %122 = getelementptr inbounds i32, ptr %117, i64 %121
  %123 = load i32, ptr %122, align 4
  store i32 %123, ptr %21, align 4
  %124 = load i32, ptr %21, align 4
  %125 = sext i32 %124 to i64
  %126 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %125
  %127 = load i32, ptr %126, align 4
  store i32 %127, ptr %22, align 4
  %128 = load i32, ptr %21, align 4
  %129 = add nsw i32 %128, 1
  %130 = sext i32 %129 to i64
  %131 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %130
  %132 = load i32, ptr %131, align 4
  store i32 %132, ptr %23, align 4
  %133 = load i32, ptr %22, align 4
  store i32 %133, ptr %24, align 4
  br label %134

134:                                              ; preds = %166, %116
  %135 = load i32, ptr %24, align 4
  %136 = load i32, ptr %23, align 4
  %137 = icmp slt i32 %135, %136
  br i1 %137, label %138, label %169

138:                                              ; preds = %134
  %139 = load i32, ptr %24, align 4
  %140 = sext i32 %139 to i64
  %141 = getelementptr inbounds [1048576 x i32], ptr @col, i64 0, i64 %140
  %142 = load i32, ptr %141, align 4
  store i32 %142, ptr %25, align 4
  %143 = load ptr, ptr %5, align 8
  %144 = load i32, ptr %25, align 4
  %145 = sext i32 %144 to i64
  %146 = getelementptr inbounds i32, ptr %143, i64 %145
  %147 = load i32, ptr %146, align 4
  %148 = icmp eq i32 %147, -1
  br i1 %148, label %149, label %165

149:                                              ; preds = %138
  %150 = load i32, ptr %13, align 4
  %151 = load ptr, ptr %5, align 8
  %152 = load i32, ptr %25, align 4
  %153 = sext i32 %152 to i64
  %154 = getelementptr inbounds i32, ptr %151, i64 %153
  store i32 %150, ptr %154, align 4
  %155 = load i32, ptr %25, align 4
  %156 = load ptr, ptr %10, align 8
  %157 = load i32, ptr %12, align 4
  %158 = add nsw i32 %157, 1
  store i32 %158, ptr %12, align 4
  %159 = sext i32 %157 to i64
  %160 = getelementptr inbounds i32, ptr %156, i64 %159
  store i32 %155, ptr %160, align 4
  %161 = load i32, ptr %25, align 4
  %162 = sext i32 %161 to i64
  %163 = load i64, ptr %7, align 8
  %164 = add nsw i64 %163, %162
  store i64 %164, ptr %7, align 8
  br label %165

165:                                              ; preds = %149, %138
  br label %166

166:                                              ; preds = %165
  %167 = load i32, ptr %24, align 4
  %168 = add nsw i32 %167, 1
  store i32 %168, ptr %24, align 4
  br label %134, !llvm.loop !29

169:                                              ; preds = %134
  br label %170

170:                                              ; preds = %169
  %171 = load i32, ptr %20, align 4
  %172 = add nsw i32 %171, 1
  store i32 %172, ptr %20, align 4
  br label %112, !llvm.loop !30

173:                                              ; preds = %112
  br label %174

174:                                              ; preds = %173
  %175 = load i32, ptr %6, align 4
  %176 = load i32, ptr %14, align 4
  %177 = add nsw i32 %176, %175
  store i32 %177, ptr %14, align 4
  br label %62, !llvm.loop !31

178:                                              ; preds = %62
  br label %179

179:                                              ; preds = %235, %178
  %180 = load i32, ptr %14, align 4
  %181 = load i32, ptr %11, align 4
  %182 = icmp slt i32 %180, %181
  br i1 %182, label %183, label %238

183:                                              ; preds = %179
  %184 = load ptr, ptr %9, align 8
  %185 = load i32, ptr %14, align 4
  %186 = sext i32 %185 to i64
  %187 = getelementptr inbounds i32, ptr %184, i64 %186
  %188 = load i32, ptr %187, align 4
  store i32 %188, ptr %26, align 4
  %189 = load i32, ptr %26, align 4
  %190 = sext i32 %189 to i64
  %191 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %190
  %192 = load i32, ptr %191, align 4
  store i32 %192, ptr %27, align 4
  %193 = load i32, ptr %26, align 4
  %194 = add nsw i32 %193, 1
  %195 = sext i32 %194 to i64
  %196 = getelementptr inbounds [262145 x i32], ptr @row, i64 0, i64 %195
  %197 = load i32, ptr %196, align 4
  store i32 %197, ptr %28, align 4
  %198 = load i32, ptr %27, align 4
  store i32 %198, ptr %29, align 4
  br label %199

199:                                              ; preds = %231, %183
  %200 = load i32, ptr %29, align 4
  %201 = load i32, ptr %28, align 4
  %202 = icmp slt i32 %200, %201
  br i1 %202, label %203, label %234

203:                                              ; preds = %199
  %204 = load i32, ptr %29, align 4
  %205 = sext i32 %204 to i64
  %206 = getelementptr inbounds [1048576 x i32], ptr @col, i64 0, i64 %205
  %207 = load i32, ptr %206, align 4
  store i32 %207, ptr %30, align 4
  %208 = load ptr, ptr %5, align 8
  %209 = load i32, ptr %30, align 4
  %210 = sext i32 %209 to i64
  %211 = getelementptr inbounds i32, ptr %208, i64 %210
  %212 = load i32, ptr %211, align 4
  %213 = icmp eq i32 %212, -1
  br i1 %213, label %214, label %230

214:                                              ; preds = %203
  %215 = load i32, ptr %13, align 4
  %216 = load ptr, ptr %5, align 8
  %217 = load i32, ptr %30, align 4
  %218 = sext i32 %217 to i64
  %219 = getelementptr inbounds i32, ptr %216, i64 %218
  store i32 %215, ptr %219, align 4
  %220 = load i32, ptr %30, align 4
  %221 = load ptr, ptr %10, align 8
  %222 = load i32, ptr %12, align 4
  %223 = add nsw i32 %222, 1
  store i32 %223, ptr %12, align 4
  %224 = sext i32 %222 to i64
  %225 = getelementptr inbounds i32, ptr %221, i64 %224
  store i32 %220, ptr %225, align 4
  %226 = load i32, ptr %30, align 4
  %227 = sext i32 %226 to i64
  %228 = load i64, ptr %7, align 8
  %229 = add nsw i64 %228, %227
  store i64 %229, ptr %7, align 8
  br label %230

230:                                              ; preds = %214, %203
  br label %231

231:                                              ; preds = %230
  %232 = load i32, ptr %29, align 4
  %233 = add nsw i32 %232, 1
  store i32 %233, ptr %29, align 4
  br label %199, !llvm.loop !32

234:                                              ; preds = %199
  br label %235

235:                                              ; preds = %234
  %236 = load i32, ptr %14, align 4
  %237 = add nsw i32 %236, 1
  store i32 %237, ptr %14, align 4
  br label %179, !llvm.loop !33

238:                                              ; preds = %179
  %239 = load ptr, ptr %9, align 8
  store ptr %239, ptr %31, align 8
  %240 = load ptr, ptr %10, align 8
  store ptr %240, ptr %9, align 8
  %241 = load ptr, ptr %31, align 8
  store ptr %241, ptr %10, align 8
  %242 = load i32, ptr %12, align 4
  store i32 %242, ptr %11, align 4
  br label %56, !llvm.loop !34

243:                                              ; preds = %56
  %244 = load ptr, ptr %9, align 8
  call void @free(ptr noundef %244)
  %245 = load ptr, ptr %10, align 8
  call void @free(ptr noundef %245)
  %246 = load i64, ptr %7, align 8
  ret i64 %246
}

declare i32 @printf(ptr noundef, ...) #1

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
attributes #5 = { allocsize(0) }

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
