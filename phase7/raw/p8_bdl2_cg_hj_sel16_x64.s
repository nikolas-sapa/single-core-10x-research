	.build_version macos, 27, 0	sdk_version 27, 0
	.section	__TEXT,__text,regular,pure_instructions
	.section	__TEXT,__literal8,8byte_literals
	.p2align	3, 0x0                          ## -- Begin function main
LCPI0_0:
	.quad	0x412e848000000000              ## double 1.0E+6
	.section	__TEXT,__text,regular,pure_instructions
	.globl	_main
	.p2align	4
_main:                                  ## @main
	.cfi_startproc
## %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	subq	$40, %rsp
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	cmpl	$2, %edi
	jg	LBB0_2
## %bb.1:
	movq	___stderrp@GOTPCREL(%rip), %rax
	movq	(%rax), %rdi
	movq	(%rsi), %rdx
	leaq	L_.str(%rip), %rsi
LBB0_21:
	xorl	%eax, %eax
	callq	_fprintf
	movl	$2, %r15d
	jmp	LBB0_22
LBB0_2:                                 ## %.preheader.preheader
	movq	8(%rsi), %rbx
	movq	16(%rsi), %rdi
	callq	_atoi
	movl	%eax, %r14d
	movl	$33, %edi
	xorl	%esi, %esi
	callq	_pthread_set_qos_class_self_np
	leaq	_head(%rip), %rdi
	movl	$1048576, %edx                  ## imm = 0x100000
	movl	$255, %esi
	callq	_memset
	movl	$2097152, %r15d                 ## imm = 0x200000
	.p2align	4
LBB0_3:                                 ## %.preheader
                                        ## =>This Inner Loop Header: Depth=1
	callq	_xs
	movl	%eax, %edi
	callq	_insert_key
	decl	%r15d
	jne	LBB0_3
## %bb.4:
	movl	$4194304, %edi                  ## imm = 0x400000
	callq	_malloc
	movq	%rax, %r15
	xorl	%r12d, %r12d
	leaq	_key(%rip), %r13
	jmp	LBB0_5
	.p2align	4
LBB0_7:                                 ##   in Loop: Header=BB0_5 Depth=1
	movl	%eax, (%r15,%r12,4)
	incq	%r12
	cmpq	$1048576, %r12                  ## imm = 0x100000
	je	LBB0_8
LBB0_5:                                 ## =>This Inner Loop Header: Depth=1
	callq	_xs
	testb	$3, %r12b
	jne	LBB0_7
## %bb.6:                               ##   in Loop: Header=BB0_5 Depth=1
	andl	$2097151, %eax                  ## imm = 0x1FFFFF
	movl	(%r13,%rax,4), %eax
	jmp	LBB0_7
LBB0_8:
	callq	_cpu_now
	movq	%xmm0, -64(%rbp)                ## 8-byte Folded Spill
	callq	_now
	movq	%xmm0, -72(%rbp)                ## 8-byte Folded Spill
	leaq	L_.str.1(%rip), %rsi
	movq	%rbx, %rdi
	callq	_strcmp
	testl	%eax, %eax
	je	LBB0_9
## %bb.10:
	leaq	L_.str.2(%rip), %rsi
	movq	%rbx, %rdi
	callq	_strcmp
	testl	%eax, %eax
	je	LBB0_11
## %bb.12:
	leaq	L_.str.3(%rip), %rsi
	movq	%rbx, %rdi
	callq	_strcmp
	testl	%eax, %eax
	je	LBB0_13
## %bb.14:
	leaq	L_.str.4(%rip), %rsi
	movq	%rbx, %rdi
	callq	_strcmp
	testl	%eax, %eax
	je	LBB0_15
## %bb.20:
	movq	___stderrp@GOTPCREL(%rip), %rax
	movq	(%rax), %rdi
	leaq	L_.str.5(%rip), %rsi
	movq	%rbx, %rdx
	jmp	LBB0_21
LBB0_9:
	movq	%r15, %rdi
	callq	_probe_naive
	jmp	LBB0_17
LBB0_11:
	movq	%r15, %rdi
	callq	_probe_sel
	jmp	LBB0_17
LBB0_13:
	movq	%r15, %rdi
	movl	$8, %esi
	jmp	LBB0_16
LBB0_15:
	movq	%r15, %rdi
	movl	$16, %esi
LBB0_16:                                ## %vector.ph
	callq	_probe_manual
LBB0_17:                                ## %vector.ph
	callq	_cpu_now
	movq	%xmm0, -56(%rbp)                ## 8-byte Folded Spill
	xorl	%r15d, %r15d
	callq	_now
	pxor	%xmm3, %xmm3
	movq	%xmm0, -48(%rbp)                ## 8-byte Folded Spill
	leaq	_out(%rip), %rax
	pxor	%xmm0, %xmm0
	.p2align	4
LBB0_18:                                ## %vector.body
                                        ## =>This Inner Loop Header: Depth=1
	pmovzxdq	(%rax,%r15,4), %xmm1            ## xmm1 = mem[0],zero,mem[1],zero
	paddq	%xmm3, %xmm1
	pmovzxdq	8(%rax,%r15,4), %xmm2           ## xmm2 = mem[0],zero,mem[1],zero
	paddq	%xmm0, %xmm2
	pmovzxdq	16(%rax,%r15,4), %xmm3          ## xmm3 = mem[0],zero,mem[1],zero
	pmovzxdq	24(%rax,%r15,4), %xmm0          ## xmm0 = mem[0],zero,mem[1],zero
	paddq	%xmm1, %xmm3
	paddq	%xmm2, %xmm0
	addq	$8, %r15
	cmpq	$1048576, %r15                  ## imm = 0x100000
	jne	LBB0_18
## %bb.19:                              ## %middle.block
	paddq	%xmm3, %xmm0
	pshufd	$238, %xmm0, %xmm1              ## xmm1 = xmm0[2,3,2,3]
	paddq	%xmm0, %xmm1
	movq	%xmm1, %rdx
	movq	___stderrp@GOTPCREL(%rip), %rax
	movq	(%rax), %rdi
	leaq	L_.str.6(%rip), %rsi
	xorl	%r15d, %r15d
	xorl	%eax, %eax
	callq	_fprintf
	movsd	-56(%rbp), %xmm0                ## 8-byte Reload
                                        ## xmm0 = mem[0],zero
	subsd	-64(%rbp), %xmm0                ## 8-byte Folded Reload
	movsd	LCPI0_0(%rip), %xmm2            ## xmm2 = [1.0E+6,0.0E+0]
	divsd	%xmm2, %xmm0
	movsd	-48(%rbp), %xmm1                ## 8-byte Reload
                                        ## xmm1 = mem[0],zero
	subsd	-72(%rbp), %xmm1                ## 8-byte Folded Reload
	divsd	%xmm2, %xmm1
	leaq	L_.str.7(%rip), %rdi
	movq	%rbx, %rsi
	movl	%r14d, %edx
	movb	$2, %al
	callq	_printf
LBB0_22:
	movl	%r15d, %eax
	addq	$40, %rsp
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	retq
	.cfi_endproc
                                        ## -- End function
	.p2align	4                               ## -- Begin function insert_key
_insert_key:                            ## @insert_key
	.cfi_startproc
## %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	imull	$227761, %edi, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	movslq	_used(%rip), %rcx
	leaq	_key(%rip), %rdx
	movl	%edi, (%rdx,%rcx,4)
	leaq	_val(%rip), %rdx
	movl	$1, (%rdx,%rcx,4)
	leaq	_head(%rip), %rdx
	movl	(%rdx,%rax,4), %esi
	leaq	_nxt(%rip), %rdi
	movl	%esi, (%rdi,%rcx,4)
	movl	%ecx, (%rdx,%rax,4)
	leal	1(%rcx), %eax
	movl	%eax, _used(%rip)
	popq	%rbp
	retq
	.cfi_endproc
                                        ## -- End function
	.p2align	4                               ## -- Begin function xs
_xs:                                    ## @xs
	.cfi_startproc
## %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	movq	_rs(%rip), %rax
	movq	%rax, %rcx
	shlq	$13, %rcx
	xorq	%rax, %rcx
	movq	%rcx, %rdx
	shrq	$7, %rdx
	xorq	%rcx, %rdx
	movq	%rdx, %rax
	shlq	$17, %rax
	xorq	%rdx, %rax
	movq	%rax, _rs(%rip)
	popq	%rbp
	retq
	.cfi_endproc
                                        ## -- End function
	.section	__TEXT,__literal8,8byte_literals
	.p2align	3, 0x0                          ## -- Begin function cpu_now
LCPI3_0:
	.quad	0x41cdcd6500000000              ## double 1.0E+9
	.section	__TEXT,__text,regular,pure_instructions
	.p2align	4
_cpu_now:                               ## @cpu_now
	.cfi_startproc
## %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	subq	$16, %rsp
	leaq	-16(%rbp), %rsi
	movl	$12, %edi
	callq	_clock_gettime
	cvtsi2sdq	-16(%rbp), %xmm0
	cvtsi2sdq	-8(%rbp), %xmm1
	mulsd	LCPI3_0(%rip), %xmm0
	addsd	%xmm1, %xmm0
	addq	$16, %rsp
	popq	%rbp
	retq
	.cfi_endproc
                                        ## -- End function
	.section	__TEXT,__literal8,8byte_literals
	.p2align	3, 0x0                          ## -- Begin function now
LCPI4_0:
	.quad	0x41cdcd6500000000              ## double 1.0E+9
	.section	__TEXT,__text,regular,pure_instructions
	.p2align	4
_now:                                   ## @now
	.cfi_startproc
## %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	subq	$16, %rsp
	leaq	-16(%rbp), %rsi
	movl	$6, %edi
	callq	_clock_gettime
	cvtsi2sdq	-16(%rbp), %xmm0
	cvtsi2sdq	-8(%rbp), %xmm1
	mulsd	LCPI4_0(%rip), %xmm0
	addsd	%xmm1, %xmm0
	addq	$16, %rsp
	popq	%rbp
	retq
	.cfi_endproc
                                        ## -- End function
	.p2align	4                               ## -- Begin function probe_naive
_probe_naive:                           ## @probe_naive
	.cfi_startproc
## %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	subq	$312, %rsp                      ## imm = 0x138
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdi, -280(%rbp)                ## 8-byte Spill
	movl	$16, %eax
	xorl	%edx, %edx
	leaq	_key(%rip), %rdi
	leaq	_val(%rip), %rbx
	leaq	_nxt(%rip), %r10
	jmp	LBB5_1
	.p2align	4
LBB5_20:                                ## %bdl.exit
                                        ##   in Loop: Header=BB5_1 Depth=1
	movq	-416(%rbp), %rdx                ## 8-byte Reload
	leaq	_out(%rip), %rax
	movl	-104(%rbp), %ecx                ## 4-byte Reload
	movl	%ecx, (%rax,%rdx,4)
	movq	-400(%rbp), %rcx                ## 8-byte Reload
	movl	-100(%rbp), %esi                ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-392(%rbp), %rcx                ## 8-byte Reload
	movl	-96(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-384(%rbp), %rcx                ## 8-byte Reload
	movl	-92(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-376(%rbp), %rcx                ## 8-byte Reload
	movl	-88(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-368(%rbp), %rcx                ## 8-byte Reload
	movl	-84(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-360(%rbp), %rcx                ## 8-byte Reload
	movl	-80(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-352(%rbp), %rcx                ## 8-byte Reload
	movl	-76(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-344(%rbp), %rcx                ## 8-byte Reload
	movl	-72(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-336(%rbp), %rcx                ## 8-byte Reload
	movl	-68(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-328(%rbp), %rcx                ## 8-byte Reload
	movl	-64(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-320(%rbp), %rcx                ## 8-byte Reload
	movl	-60(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-312(%rbp), %rcx                ## 8-byte Reload
	movl	-56(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-304(%rbp), %rcx                ## 8-byte Reload
	movl	-52(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-296(%rbp), %rcx                ## 8-byte Reload
	movl	-48(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-288(%rbp), %rcx                ## 8-byte Reload
	movl	-44(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	addq	$16, %rdx
	movq	-408(%rbp), %rax                ## 8-byte Reload
	cmpq	$1048561, %rax                  ## imm = 0xFFFF1
	leaq	16(%rax), %rax
	jae	LBB5_21
LBB5_1:                                 ## %bdl.o2body
                                        ## =>This Loop Header: Depth=1
                                        ##     Child Loop BB5_2 Depth 2
	movq	%rax, -408(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$1, %rax
	movq	%rax, -400(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$2, %rax
	movq	%rax, -392(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$3, %rax
	movq	%rax, -384(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$4, %rax
	movq	%rax, -376(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$5, %rax
	movq	%rax, -368(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$6, %rax
	movq	%rax, -360(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$7, %rax
	movq	%rax, -352(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$8, %rax
	movq	%rax, -344(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$9, %rax
	movq	%rax, -336(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$10, %rax
	movq	%rax, -328(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$11, %rax
	movq	%rax, -320(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$12, %rax
	movq	%rax, -312(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$13, %rax
	movq	%rax, -304(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$14, %rax
	movq	%rax, -296(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$15, %rax
	movq	%rax, -288(%rbp)                ## 8-byte Spill
	movq	-280(%rbp), %rcx                ## 8-byte Reload
	movl	(%rcx,%rdx,4), %eax
	movl	%eax, -208(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	_head(%rip), %rsi
	leaq	(%rsi,%rax,4), %r8
	movl	4(%rcx,%rdx,4), %eax
	movl	%eax, -204(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %r9
	movl	8(%rcx,%rdx,4), %eax
	movl	%eax, -200(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %r11
	movl	12(%rcx,%rdx,4), %eax
	movl	%eax, -196(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %r14
	movl	16(%rcx,%rdx,4), %eax
	movl	%eax, -192(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %r15
	movl	20(%rcx,%rdx,4), %eax
	movl	%eax, -188(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %r12
	movl	24(%rcx,%rdx,4), %eax
	movl	%eax, -184(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -112(%rbp)                ## 8-byte Spill
	movl	28(%rcx,%rdx,4), %eax
	movl	%eax, -180(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %r13
	movl	32(%rcx,%rdx,4), %eax
	movl	%eax, -176(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -272(%rbp)                ## 8-byte Spill
	movl	36(%rcx,%rdx,4), %eax
	movl	%eax, -172(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -264(%rbp)                ## 8-byte Spill
	movl	40(%rcx,%rdx,4), %eax
	movl	%eax, -168(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -256(%rbp)                ## 8-byte Spill
	movl	44(%rcx,%rdx,4), %eax
	movl	%eax, -164(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -248(%rbp)                ## 8-byte Spill
	movl	48(%rcx,%rdx,4), %eax
	movl	%eax, -160(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -240(%rbp)                ## 8-byte Spill
	movl	52(%rcx,%rdx,4), %eax
	movl	%eax, -156(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -232(%rbp)                ## 8-byte Spill
	movl	56(%rcx,%rdx,4), %eax
	movl	%eax, -152(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -224(%rbp)                ## 8-byte Spill
	movq	%rdx, -416(%rbp)                ## 8-byte Spill
	movl	60(%rcx,%rdx,4), %eax
	movq	%r9, %rcx
	movl	%eax, -148(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -216(%rbp)                ## 8-byte Spill
	movl	$0, -104(%rbp)                  ## 4-byte Folded Spill
	movl	$0, -100(%rbp)                  ## 4-byte Folded Spill
	movl	$0, -96(%rbp)                   ## 4-byte Folded Spill
	movl	$0, -92(%rbp)                   ## 4-byte Folded Spill
	movl	$0, -88(%rbp)                   ## 4-byte Folded Spill
	movl	$0, -84(%rbp)                   ## 4-byte Folded Spill
	movl	$0, -80(%rbp)                   ## 4-byte Folded Spill
	movl	$0, -76(%rbp)                   ## 4-byte Folded Spill
	movl	$0, -72(%rbp)                   ## 4-byte Folded Spill
	movl	$0, -68(%rbp)                   ## 4-byte Folded Spill
	movl	$0, -64(%rbp)                   ## 4-byte Folded Spill
	movl	$0, -60(%rbp)                   ## 4-byte Folded Spill
	movl	$0, -56(%rbp)                   ## 4-byte Folded Spill
	movl	$0, -52(%rbp)                   ## 4-byte Folded Spill
	movl	$0, -48(%rbp)                   ## 4-byte Folded Spill
	movl	$0, -44(%rbp)                   ## 4-byte Folded Spill
	jmp	LBB5_2
	.p2align	4
LBB5_69:                                ## %bdl.lane15.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	addl	%eax, -44(%rbp)                 ## 4-byte Folded Spill
	leaq	_nxt(%rip), %rax
	leaq	(%rax,%rdi,4), %rax
	movq	%rax, -216(%rbp)                ## 8-byte Spill
LBB5_19:                                ## %bdl.lane15.merge
                                        ##   in Loop: Header=BB5_2 Depth=2
	movq	-432(%rbp), %rax                ## 8-byte Reload
	andl	-424(%rbp), %eax                ## 4-byte Folded Reload
	andl	-136(%rbp), %r13d               ## 4-byte Folded Reload
	andl	%eax, %r13d
	andl	-128(%rbp), %ecx                ## 4-byte Folded Reload
	andl	-120(%rbp), %ecx                ## 4-byte Folded Reload
	andl	%r13d, %ecx
	andl	%edx, %r14d
	andl	%r15d, %r14d
	andl	%r12d, %r14d
	andl	%ecx, %r14d
	andl	%r8d, %r9d
	andl	%r10d, %r9d
	andl	%esi, %r9d
	andl	%edi, %r9d
	andl	%r14d, %r9d
	cmpl	$-1, %r9d
	movq	%rbx, %rdi
	leaq	_val(%rip), %rbx
	leaq	_nxt(%rip), %r10
	movq	-480(%rbp), %r8                 ## 8-byte Reload
	movq	-472(%rbp), %rcx                ## 8-byte Reload
	movq	-464(%rbp), %r11                ## 8-byte Reload
	movq	-456(%rbp), %r14                ## 8-byte Reload
	movq	-448(%rbp), %r15                ## 8-byte Reload
	movq	-440(%rbp), %r12                ## 8-byte Reload
	movq	-144(%rbp), %r13                ## 8-byte Reload
	je	LBB5_20
LBB5_2:                                 ## %bdl.header
                                        ##   Parent Loop BB5_1 Depth=1
                                        ## =>  This Inner Loop Header: Depth=2
	movslq	(%r8), %rdx
	cmpq	$-1, %rdx
	je	LBB5_3
## %bb.22:                              ## %bdl.lane0.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	movq	%rcx, %r8
	xorl	%eax, %eax
	movl	-208(%rbp), %ecx                ## 4-byte Reload
	cmpl	%ecx, (%rdi,%rdx,4)
	movq	-112(%rbp), %rsi                ## 8-byte Reload
	jne	LBB5_24
## %bb.23:                              ## %bdl.lane0.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	movl	(%rbx,%rdx,4), %eax
LBB5_24:                                ## %bdl.lane0.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	movq	%rbx, %r9
	addl	%eax, -104(%rbp)                ## 4-byte Folded Spill
	leaq	(%r10,%rdx,4), %rbx
	movq	%r8, %rcx
	jmp	LBB5_4
	.p2align	4
LBB5_3:                                 ##   in Loop: Header=BB5_2 Depth=2
	movq	%rbx, %r9
	movq	%r8, %rbx
	movq	-112(%rbp), %rsi                ## 8-byte Reload
LBB5_4:                                 ## %bdl.lane1.check
                                        ##   in Loop: Header=BB5_2 Depth=2
	movslq	(%rcx), %r8
	cmpq	$-1, %r8
	movq	%r13, -144(%rbp)                ## 8-byte Spill
	movq	%r8, -424(%rbp)                 ## 8-byte Spill
	je	LBB5_5
## %bb.25:                              ## %bdl.lane1.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	xorl	%eax, %eax
	movl	-204(%rbp), %ecx                ## 4-byte Reload
	cmpl	%ecx, (%rdi,%r8,4)
	jne	LBB5_27
## %bb.26:                              ## %bdl.lane1.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	movl	(%r9,%r8,4), %eax
LBB5_27:                                ## %bdl.lane1.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	addl	%eax, -100(%rbp)                ## 4-byte Folded Spill
	leaq	(%r10,%r8,4), %rcx
LBB5_5:                                 ##   in Loop: Header=BB5_2 Depth=2
	movq	%rbx, %r8
	movslq	(%r11), %r13
	cmpq	$-1, %r13
	movq	%r9, %rbx
	movq	%rcx, %r9
	je	LBB5_6
## %bb.28:                              ## %bdl.lane2.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	xorl	%eax, %eax
	movl	-200(%rbp), %ecx                ## 4-byte Reload
	cmpl	%ecx, (%rdi,%r13,4)
	jne	LBB5_30
## %bb.29:                              ## %bdl.lane2.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	movl	(%rbx,%r13,4), %eax
LBB5_30:                                ## %bdl.lane2.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	addl	%eax, -96(%rbp)                 ## 4-byte Folded Spill
	leaq	(%r10,%r13,4), %r11
LBB5_6:                                 ## %bdl.lane3.check
                                        ##   in Loop: Header=BB5_2 Depth=2
	movslq	(%r14), %rax
	movq	%rax, -136(%rbp)                ## 8-byte Spill
	cmpq	$-1, %rax
	je	LBB5_7
## %bb.31:                              ## %bdl.lane3.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	xorl	%eax, %eax
	movl	-196(%rbp), %ecx                ## 4-byte Reload
	movq	-136(%rbp), %r14                ## 8-byte Reload
	cmpl	%ecx, (%rdi,%r14,4)
	movq	-136(%rbp), %rcx                ## 8-byte Reload
	jne	LBB5_33
## %bb.32:                              ## %bdl.lane3.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	movl	(%rbx,%rcx,4), %eax
LBB5_33:                                ## %bdl.lane3.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	addl	%eax, -92(%rbp)                 ## 4-byte Folded Spill
	leaq	(%r10,%rcx,4), %r14
LBB5_7:                                 ## %bdl.lane4.check
                                        ##   in Loop: Header=BB5_2 Depth=2
	movslq	(%r15), %rcx
	cmpq	$-1, %rcx
	movq	%rdx, -432(%rbp)                ## 8-byte Spill
	je	LBB5_8
## %bb.34:                              ## %bdl.lane4.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	xorl	%eax, %eax
	movl	-192(%rbp), %edx                ## 4-byte Reload
	cmpl	%edx, (%rdi,%rcx,4)
	jne	LBB5_36
## %bb.35:                              ## %bdl.lane4.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	movl	(%rbx,%rcx,4), %eax
LBB5_36:                                ## %bdl.lane4.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	addl	%eax, -88(%rbp)                 ## 4-byte Folded Spill
	leaq	(%r10,%rcx,4), %r15
LBB5_8:                                 ## %bdl.lane5.check
                                        ##   in Loop: Header=BB5_2 Depth=2
	movslq	(%r12), %rax
	movq	%rax, -128(%rbp)                ## 8-byte Spill
	cmpq	$-1, %rax
	movq	%r11, -464(%rbp)                ## 8-byte Spill
	je	LBB5_9
## %bb.37:                              ## %bdl.lane5.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	xorl	%edx, %edx
	movl	-188(%rbp), %eax                ## 4-byte Reload
	movq	-128(%rbp), %r12                ## 8-byte Reload
	cmpl	%eax, (%rdi,%r12,4)
	movq	-128(%rbp), %rax                ## 8-byte Reload
	jne	LBB5_39
## %bb.38:                              ## %bdl.lane5.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	movl	(%rbx,%rax,4), %edx
LBB5_39:                                ## %bdl.lane5.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	addl	%edx, -84(%rbp)                 ## 4-byte Folded Spill
	leaq	(%r10,%rax,4), %r12
LBB5_9:                                 ## %bdl.lane6.check
                                        ##   in Loop: Header=BB5_2 Depth=2
	movslq	(%rsi), %rax
	movq	%rax, -120(%rbp)                ## 8-byte Spill
	cmpq	$-1, %rax
	movq	-216(%rbp), %r11                ## 8-byte Reload
	movq	%r14, -456(%rbp)                ## 8-byte Spill
	je	LBB5_10
## %bb.40:                              ## %bdl.lane6.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	xorl	%edx, %edx
	movl	-184(%rbp), %eax                ## 4-byte Reload
	movq	-120(%rbp), %rsi                ## 8-byte Reload
	cmpl	%eax, (%rdi,%rsi,4)
	movq	-120(%rbp), %rax                ## 8-byte Reload
	jne	LBB5_42
## %bb.41:                              ## %bdl.lane6.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	movl	(%rbx,%rax,4), %edx
LBB5_42:                                ## %bdl.lane6.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	addl	%edx, -80(%rbp)                 ## 4-byte Folded Spill
	leaq	(%r10,%rax,4), %rsi
LBB5_10:                                ## %bdl.lane7.check
                                        ##   in Loop: Header=BB5_2 Depth=2
	movq	-144(%rbp), %rax                ## 8-byte Reload
	movslq	(%rax), %r14
	cmpq	$-1, %r14
	je	LBB5_11
## %bb.43:                              ## %bdl.lane7.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	xorl	%edx, %edx
	movl	-180(%rbp), %eax                ## 4-byte Reload
	cmpl	%eax, (%rdi,%r14,4)
	jne	LBB5_45
## %bb.44:                              ## %bdl.lane7.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	movl	(%rbx,%r14,4), %edx
LBB5_45:                                ## %bdl.lane7.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	addl	%edx, -76(%rbp)                 ## 4-byte Folded Spill
	leaq	(%r10,%r14,4), %rax
	movq	%rax, -144(%rbp)                ## 8-byte Spill
LBB5_11:                                ## %bdl.lane8.check
                                        ##   in Loop: Header=BB5_2 Depth=2
	movq	%rsi, -112(%rbp)                ## 8-byte Spill
	movq	-272(%rbp), %rax                ## 8-byte Reload
	movslq	(%rax), %rdx
	cmpq	$-1, %rdx
	movq	%r15, -448(%rbp)                ## 8-byte Spill
	je	LBB5_12
## %bb.46:                              ## %bdl.lane8.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	xorl	%esi, %esi
	movl	-176(%rbp), %eax                ## 4-byte Reload
	cmpl	%eax, (%rdi,%rdx,4)
	jne	LBB5_48
## %bb.47:                              ## %bdl.lane8.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	movl	(%rbx,%rdx,4), %esi
LBB5_48:                                ## %bdl.lane8.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	addl	%esi, -72(%rbp)                 ## 4-byte Folded Spill
	leaq	(%r10,%rdx,4), %rax
LBB5_12:                                ## %bdl.lane9.check
                                        ##   in Loop: Header=BB5_2 Depth=2
	movq	%rax, -272(%rbp)                ## 8-byte Spill
	movq	-264(%rbp), %rax                ## 8-byte Reload
	movslq	(%rax), %r15
	cmpq	$-1, %r15
	movq	%r12, -440(%rbp)                ## 8-byte Spill
	je	LBB5_13
## %bb.49:                              ## %bdl.lane9.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	xorl	%esi, %esi
	movl	-172(%rbp), %eax                ## 4-byte Reload
	cmpl	%eax, (%rdi,%r15,4)
	jne	LBB5_51
## %bb.50:                              ## %bdl.lane9.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	movl	(%rbx,%r15,4), %esi
LBB5_51:                                ## %bdl.lane9.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	addl	%esi, -68(%rbp)                 ## 4-byte Folded Spill
	leaq	(%r10,%r15,4), %rax
LBB5_13:                                ## %bdl.lane10.check
                                        ##   in Loop: Header=BB5_2 Depth=2
	movq	%rax, -264(%rbp)                ## 8-byte Spill
	movq	-256(%rbp), %rax                ## 8-byte Reload
	movslq	(%rax), %r12
	cmpq	$-1, %r12
	movq	%r9, -472(%rbp)                 ## 8-byte Spill
	je	LBB5_14
## %bb.52:                              ## %bdl.lane10.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	xorl	%esi, %esi
	movl	-168(%rbp), %eax                ## 4-byte Reload
	cmpl	%eax, (%rdi,%r12,4)
	jne	LBB5_54
## %bb.53:                              ## %bdl.lane10.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	movl	(%rbx,%r12,4), %esi
LBB5_54:                                ## %bdl.lane10.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	addl	%esi, -64(%rbp)                 ## 4-byte Folded Spill
	leaq	(%r10,%r12,4), %rax
LBB5_14:                                ## %bdl.lane11.check
                                        ##   in Loop: Header=BB5_2 Depth=2
	movq	%rax, -256(%rbp)                ## 8-byte Spill
	movq	-248(%rbp), %rax                ## 8-byte Reload
	movslq	(%rax), %r9
	cmpq	$-1, %r9
	movq	%r8, -480(%rbp)                 ## 8-byte Spill
	je	LBB5_15
## %bb.55:                              ## %bdl.lane11.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	xorl	%esi, %esi
	movl	-164(%rbp), %eax                ## 4-byte Reload
	cmpl	%eax, (%rdi,%r9,4)
	jne	LBB5_57
## %bb.56:                              ## %bdl.lane11.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	movl	(%rbx,%r9,4), %esi
LBB5_57:                                ## %bdl.lane11.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	addl	%esi, -60(%rbp)                 ## 4-byte Folded Spill
	leaq	(%r10,%r9,4), %rax
LBB5_15:                                ## %bdl.lane12.check
                                        ##   in Loop: Header=BB5_2 Depth=2
	movq	%rax, -248(%rbp)                ## 8-byte Spill
	movq	-240(%rbp), %rax                ## 8-byte Reload
	movslq	(%rax), %r8
	cmpq	$-1, %r8
	je	LBB5_16
## %bb.58:                              ## %bdl.lane12.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	xorl	%esi, %esi
	movl	-160(%rbp), %eax                ## 4-byte Reload
	cmpl	%eax, (%rdi,%r8,4)
	jne	LBB5_60
## %bb.59:                              ## %bdl.lane12.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	movl	(%rbx,%r8,4), %esi
LBB5_60:                                ## %bdl.lane12.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	addl	%esi, -56(%rbp)                 ## 4-byte Folded Spill
	leaq	(%r10,%r8,4), %rax
LBB5_16:                                ## %bdl.lane13.check
                                        ##   in Loop: Header=BB5_2 Depth=2
	movq	%rax, -240(%rbp)                ## 8-byte Spill
	movq	-232(%rbp), %rax                ## 8-byte Reload
	movslq	(%rax), %r10
	cmpq	$-1, %r10
	je	LBB5_17
## %bb.61:                              ## %bdl.lane13.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	xorl	%esi, %esi
	movl	-156(%rbp), %eax                ## 4-byte Reload
	cmpl	%eax, (%rdi,%r10,4)
	jne	LBB5_63
## %bb.62:                              ## %bdl.lane13.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	movl	(%rbx,%r10,4), %esi
LBB5_63:                                ## %bdl.lane13.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	addl	%esi, -52(%rbp)                 ## 4-byte Folded Spill
	leaq	_nxt(%rip), %rax
	leaq	(%rax,%r10,4), %rax
	movq	%rax, -232(%rbp)                ## 8-byte Spill
LBB5_17:                                ## %bdl.lane14.check
                                        ##   in Loop: Header=BB5_2 Depth=2
	movq	%rdi, %rbx
	movq	-224(%rbp), %rax                ## 8-byte Reload
	movslq	(%rax), %rsi
	cmpq	$-1, %rsi
	je	LBB5_18
## %bb.64:                              ## %bdl.lane14.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	xorl	%edi, %edi
	movl	-152(%rbp), %eax                ## 4-byte Reload
	cmpl	%eax, (%rbx,%rsi,4)
	jne	LBB5_66
## %bb.65:                              ## %bdl.lane14.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	leaq	_val(%rip), %rax
	movl	(%rax,%rsi,4), %edi
LBB5_66:                                ## %bdl.lane14.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	addl	%edi, -48(%rbp)                 ## 4-byte Folded Spill
	leaq	_nxt(%rip), %rax
	leaq	(%rax,%rsi,4), %rax
	movq	%rax, -224(%rbp)                ## 8-byte Spill
LBB5_18:                                ## %bdl.lane15.check
                                        ##   in Loop: Header=BB5_2 Depth=2
	movslq	(%r11), %rdi
	cmpq	$-1, %rdi
	je	LBB5_19
## %bb.67:                              ## %bdl.lane15.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	xorl	%eax, %eax
	movl	-148(%rbp), %r11d               ## 4-byte Reload
	cmpl	%r11d, (%rbx,%rdi,4)
	jne	LBB5_69
## %bb.68:                              ## %bdl.lane15.hop
                                        ##   in Loop: Header=BB5_2 Depth=2
	leaq	_val(%rip), %rax
	movl	(%rax,%rdi,4), %eax
	jmp	LBB5_69
LBB5_21:                                ## %bdl.o2totail._crit_edge
	addq	$312, %rsp                      ## imm = 0x138
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	retq
	.cfi_endproc
                                        ## -- End function
	.p2align	4                               ## -- Begin function probe_sel
_probe_sel:                             ## @probe_sel
	.cfi_startproc
## %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	subq	$312, %rsp                      ## imm = 0x138
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	movq	%rdi, -280(%rbp)                ## 8-byte Spill
	movl	$16, %eax
	xorl	%edx, %edx
	leaq	_key(%rip), %rdi
	leaq	_val(%rip), %rbx
	leaq	_nxt(%rip), %r10
	jmp	LBB6_1
	.p2align	4
LBB6_20:                                ## %bdl.exit
                                        ##   in Loop: Header=BB6_1 Depth=1
	movq	-416(%rbp), %rdx                ## 8-byte Reload
	leaq	_out(%rip), %rax
	movl	-104(%rbp), %ecx                ## 4-byte Reload
	movl	%ecx, (%rax,%rdx,4)
	movq	-400(%rbp), %rcx                ## 8-byte Reload
	movl	-100(%rbp), %esi                ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-392(%rbp), %rcx                ## 8-byte Reload
	movl	-96(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-384(%rbp), %rcx                ## 8-byte Reload
	movl	-92(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-376(%rbp), %rcx                ## 8-byte Reload
	movl	-88(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-368(%rbp), %rcx                ## 8-byte Reload
	movl	-84(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-360(%rbp), %rcx                ## 8-byte Reload
	movl	-80(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-352(%rbp), %rcx                ## 8-byte Reload
	movl	-76(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-344(%rbp), %rcx                ## 8-byte Reload
	movl	-72(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-336(%rbp), %rcx                ## 8-byte Reload
	movl	-68(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-328(%rbp), %rcx                ## 8-byte Reload
	movl	-64(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-320(%rbp), %rcx                ## 8-byte Reload
	movl	-60(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-312(%rbp), %rcx                ## 8-byte Reload
	movl	-56(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-304(%rbp), %rcx                ## 8-byte Reload
	movl	-52(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-296(%rbp), %rcx                ## 8-byte Reload
	movl	-48(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	movq	-288(%rbp), %rcx                ## 8-byte Reload
	movl	-44(%rbp), %esi                 ## 4-byte Reload
	movl	%esi, (%rax,%rcx,4)
	addq	$16, %rdx
	movq	-408(%rbp), %rax                ## 8-byte Reload
	cmpq	$1048561, %rax                  ## imm = 0xFFFF1
	leaq	16(%rax), %rax
	jae	LBB6_21
LBB6_1:                                 ## %bdl.o2body
                                        ## =>This Loop Header: Depth=1
                                        ##     Child Loop BB6_2 Depth 2
	movq	%rax, -408(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$1, %rax
	movq	%rax, -400(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$2, %rax
	movq	%rax, -392(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$3, %rax
	movq	%rax, -384(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$4, %rax
	movq	%rax, -376(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$5, %rax
	movq	%rax, -368(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$6, %rax
	movq	%rax, -360(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$7, %rax
	movq	%rax, -352(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$8, %rax
	movq	%rax, -344(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$9, %rax
	movq	%rax, -336(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$10, %rax
	movq	%rax, -328(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$11, %rax
	movq	%rax, -320(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$12, %rax
	movq	%rax, -312(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$13, %rax
	movq	%rax, -304(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$14, %rax
	movq	%rax, -296(%rbp)                ## 8-byte Spill
	movq	%rdx, %rax
	orq	$15, %rax
	movq	%rax, -288(%rbp)                ## 8-byte Spill
	movq	-280(%rbp), %rcx                ## 8-byte Reload
	movl	(%rcx,%rdx,4), %eax
	movl	%eax, -208(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	_head(%rip), %rsi
	leaq	(%rsi,%rax,4), %r8
	movl	4(%rcx,%rdx,4), %eax
	movl	%eax, -204(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %r9
	movl	8(%rcx,%rdx,4), %eax
	movl	%eax, -200(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %r11
	movl	12(%rcx,%rdx,4), %eax
	movl	%eax, -196(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %r14
	movl	16(%rcx,%rdx,4), %eax
	movl	%eax, -192(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %r15
	movl	20(%rcx,%rdx,4), %eax
	movl	%eax, -188(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %r12
	movl	24(%rcx,%rdx,4), %eax
	movl	%eax, -184(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -112(%rbp)                ## 8-byte Spill
	movl	28(%rcx,%rdx,4), %eax
	movl	%eax, -180(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %r13
	movl	32(%rcx,%rdx,4), %eax
	movl	%eax, -176(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -272(%rbp)                ## 8-byte Spill
	movl	36(%rcx,%rdx,4), %eax
	movl	%eax, -172(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -264(%rbp)                ## 8-byte Spill
	movl	40(%rcx,%rdx,4), %eax
	movl	%eax, -168(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -256(%rbp)                ## 8-byte Spill
	movl	44(%rcx,%rdx,4), %eax
	movl	%eax, -164(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -248(%rbp)                ## 8-byte Spill
	movl	48(%rcx,%rdx,4), %eax
	movl	%eax, -160(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -240(%rbp)                ## 8-byte Spill
	movl	52(%rcx,%rdx,4), %eax
	movl	%eax, -156(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -232(%rbp)                ## 8-byte Spill
	movl	56(%rcx,%rdx,4), %eax
	movl	%eax, -152(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -224(%rbp)                ## 8-byte Spill
	movq	%rdx, -416(%rbp)                ## 8-byte Spill
	movl	60(%rcx,%rdx,4), %eax
	movq	%r9, %rcx
	movl	%eax, -148(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -216(%rbp)                ## 8-byte Spill
	movl	$0, -104(%rbp)                  ## 4-byte Folded Spill
	movl	$0, -100(%rbp)                  ## 4-byte Folded Spill
	movl	$0, -96(%rbp)                   ## 4-byte Folded Spill
	movl	$0, -92(%rbp)                   ## 4-byte Folded Spill
	movl	$0, -88(%rbp)                   ## 4-byte Folded Spill
	movl	$0, -84(%rbp)                   ## 4-byte Folded Spill
	movl	$0, -80(%rbp)                   ## 4-byte Folded Spill
	movl	$0, -76(%rbp)                   ## 4-byte Folded Spill
	movl	$0, -72(%rbp)                   ## 4-byte Folded Spill
	movl	$0, -68(%rbp)                   ## 4-byte Folded Spill
	movl	$0, -64(%rbp)                   ## 4-byte Folded Spill
	movl	$0, -60(%rbp)                   ## 4-byte Folded Spill
	movl	$0, -56(%rbp)                   ## 4-byte Folded Spill
	movl	$0, -52(%rbp)                   ## 4-byte Folded Spill
	movl	$0, -48(%rbp)                   ## 4-byte Folded Spill
	movl	$0, -44(%rbp)                   ## 4-byte Folded Spill
	jmp	LBB6_2
	.p2align	4
LBB6_69:                                ## %bdl.lane15.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	addl	%eax, -44(%rbp)                 ## 4-byte Folded Spill
	leaq	_nxt(%rip), %rax
	leaq	(%rax,%rdi,4), %rax
	movq	%rax, -216(%rbp)                ## 8-byte Spill
LBB6_19:                                ## %bdl.lane15.merge
                                        ##   in Loop: Header=BB6_2 Depth=2
	movq	-432(%rbp), %rax                ## 8-byte Reload
	andl	-424(%rbp), %eax                ## 4-byte Folded Reload
	andl	-136(%rbp), %r13d               ## 4-byte Folded Reload
	andl	%eax, %r13d
	andl	-128(%rbp), %ecx                ## 4-byte Folded Reload
	andl	-120(%rbp), %ecx                ## 4-byte Folded Reload
	andl	%r13d, %ecx
	andl	%edx, %r14d
	andl	%r15d, %r14d
	andl	%r12d, %r14d
	andl	%ecx, %r14d
	andl	%r8d, %r9d
	andl	%r10d, %r9d
	andl	%esi, %r9d
	andl	%edi, %r9d
	andl	%r14d, %r9d
	cmpl	$-1, %r9d
	movq	%rbx, %rdi
	leaq	_val(%rip), %rbx
	leaq	_nxt(%rip), %r10
	movq	-480(%rbp), %r8                 ## 8-byte Reload
	movq	-472(%rbp), %rcx                ## 8-byte Reload
	movq	-464(%rbp), %r11                ## 8-byte Reload
	movq	-456(%rbp), %r14                ## 8-byte Reload
	movq	-448(%rbp), %r15                ## 8-byte Reload
	movq	-440(%rbp), %r12                ## 8-byte Reload
	movq	-144(%rbp), %r13                ## 8-byte Reload
	je	LBB6_20
LBB6_2:                                 ## %bdl.header
                                        ##   Parent Loop BB6_1 Depth=1
                                        ## =>  This Inner Loop Header: Depth=2
	movslq	(%r8), %rdx
	cmpq	$-1, %rdx
	je	LBB6_3
## %bb.22:                              ## %bdl.lane0.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	movq	%rcx, %r8
	xorl	%eax, %eax
	movl	-208(%rbp), %ecx                ## 4-byte Reload
	cmpl	%ecx, (%rdi,%rdx,4)
	movq	-112(%rbp), %rsi                ## 8-byte Reload
	jne	LBB6_24
## %bb.23:                              ## %bdl.lane0.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	movl	(%rbx,%rdx,4), %eax
LBB6_24:                                ## %bdl.lane0.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	movq	%rbx, %r9
	addl	%eax, -104(%rbp)                ## 4-byte Folded Spill
	leaq	(%r10,%rdx,4), %rbx
	movq	%r8, %rcx
	jmp	LBB6_4
	.p2align	4
LBB6_3:                                 ##   in Loop: Header=BB6_2 Depth=2
	movq	%rbx, %r9
	movq	%r8, %rbx
	movq	-112(%rbp), %rsi                ## 8-byte Reload
LBB6_4:                                 ## %bdl.lane1.check
                                        ##   in Loop: Header=BB6_2 Depth=2
	movslq	(%rcx), %r8
	cmpq	$-1, %r8
	movq	%r13, -144(%rbp)                ## 8-byte Spill
	movq	%r8, -424(%rbp)                 ## 8-byte Spill
	je	LBB6_5
## %bb.25:                              ## %bdl.lane1.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	xorl	%eax, %eax
	movl	-204(%rbp), %ecx                ## 4-byte Reload
	cmpl	%ecx, (%rdi,%r8,4)
	jne	LBB6_27
## %bb.26:                              ## %bdl.lane1.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	movl	(%r9,%r8,4), %eax
LBB6_27:                                ## %bdl.lane1.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	addl	%eax, -100(%rbp)                ## 4-byte Folded Spill
	leaq	(%r10,%r8,4), %rcx
LBB6_5:                                 ##   in Loop: Header=BB6_2 Depth=2
	movq	%rbx, %r8
	movslq	(%r11), %r13
	cmpq	$-1, %r13
	movq	%r9, %rbx
	movq	%rcx, %r9
	je	LBB6_6
## %bb.28:                              ## %bdl.lane2.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	xorl	%eax, %eax
	movl	-200(%rbp), %ecx                ## 4-byte Reload
	cmpl	%ecx, (%rdi,%r13,4)
	jne	LBB6_30
## %bb.29:                              ## %bdl.lane2.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	movl	(%rbx,%r13,4), %eax
LBB6_30:                                ## %bdl.lane2.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	addl	%eax, -96(%rbp)                 ## 4-byte Folded Spill
	leaq	(%r10,%r13,4), %r11
LBB6_6:                                 ## %bdl.lane3.check
                                        ##   in Loop: Header=BB6_2 Depth=2
	movslq	(%r14), %rax
	movq	%rax, -136(%rbp)                ## 8-byte Spill
	cmpq	$-1, %rax
	je	LBB6_7
## %bb.31:                              ## %bdl.lane3.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	xorl	%eax, %eax
	movl	-196(%rbp), %ecx                ## 4-byte Reload
	movq	-136(%rbp), %r14                ## 8-byte Reload
	cmpl	%ecx, (%rdi,%r14,4)
	movq	-136(%rbp), %rcx                ## 8-byte Reload
	jne	LBB6_33
## %bb.32:                              ## %bdl.lane3.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	movl	(%rbx,%rcx,4), %eax
LBB6_33:                                ## %bdl.lane3.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	addl	%eax, -92(%rbp)                 ## 4-byte Folded Spill
	leaq	(%r10,%rcx,4), %r14
LBB6_7:                                 ## %bdl.lane4.check
                                        ##   in Loop: Header=BB6_2 Depth=2
	movslq	(%r15), %rcx
	cmpq	$-1, %rcx
	movq	%rdx, -432(%rbp)                ## 8-byte Spill
	je	LBB6_8
## %bb.34:                              ## %bdl.lane4.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	xorl	%eax, %eax
	movl	-192(%rbp), %edx                ## 4-byte Reload
	cmpl	%edx, (%rdi,%rcx,4)
	jne	LBB6_36
## %bb.35:                              ## %bdl.lane4.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	movl	(%rbx,%rcx,4), %eax
LBB6_36:                                ## %bdl.lane4.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	addl	%eax, -88(%rbp)                 ## 4-byte Folded Spill
	leaq	(%r10,%rcx,4), %r15
LBB6_8:                                 ## %bdl.lane5.check
                                        ##   in Loop: Header=BB6_2 Depth=2
	movslq	(%r12), %rax
	movq	%rax, -128(%rbp)                ## 8-byte Spill
	cmpq	$-1, %rax
	movq	%r11, -464(%rbp)                ## 8-byte Spill
	je	LBB6_9
## %bb.37:                              ## %bdl.lane5.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	xorl	%edx, %edx
	movl	-188(%rbp), %eax                ## 4-byte Reload
	movq	-128(%rbp), %r12                ## 8-byte Reload
	cmpl	%eax, (%rdi,%r12,4)
	movq	-128(%rbp), %rax                ## 8-byte Reload
	jne	LBB6_39
## %bb.38:                              ## %bdl.lane5.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	movl	(%rbx,%rax,4), %edx
LBB6_39:                                ## %bdl.lane5.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	addl	%edx, -84(%rbp)                 ## 4-byte Folded Spill
	leaq	(%r10,%rax,4), %r12
LBB6_9:                                 ## %bdl.lane6.check
                                        ##   in Loop: Header=BB6_2 Depth=2
	movslq	(%rsi), %rax
	movq	%rax, -120(%rbp)                ## 8-byte Spill
	cmpq	$-1, %rax
	movq	-216(%rbp), %r11                ## 8-byte Reload
	movq	%r14, -456(%rbp)                ## 8-byte Spill
	je	LBB6_10
## %bb.40:                              ## %bdl.lane6.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	xorl	%edx, %edx
	movl	-184(%rbp), %eax                ## 4-byte Reload
	movq	-120(%rbp), %rsi                ## 8-byte Reload
	cmpl	%eax, (%rdi,%rsi,4)
	movq	-120(%rbp), %rax                ## 8-byte Reload
	jne	LBB6_42
## %bb.41:                              ## %bdl.lane6.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	movl	(%rbx,%rax,4), %edx
LBB6_42:                                ## %bdl.lane6.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	addl	%edx, -80(%rbp)                 ## 4-byte Folded Spill
	leaq	(%r10,%rax,4), %rsi
LBB6_10:                                ## %bdl.lane7.check
                                        ##   in Loop: Header=BB6_2 Depth=2
	movq	-144(%rbp), %rax                ## 8-byte Reload
	movslq	(%rax), %r14
	cmpq	$-1, %r14
	je	LBB6_11
## %bb.43:                              ## %bdl.lane7.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	xorl	%edx, %edx
	movl	-180(%rbp), %eax                ## 4-byte Reload
	cmpl	%eax, (%rdi,%r14,4)
	jne	LBB6_45
## %bb.44:                              ## %bdl.lane7.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	movl	(%rbx,%r14,4), %edx
LBB6_45:                                ## %bdl.lane7.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	addl	%edx, -76(%rbp)                 ## 4-byte Folded Spill
	leaq	(%r10,%r14,4), %rax
	movq	%rax, -144(%rbp)                ## 8-byte Spill
LBB6_11:                                ## %bdl.lane8.check
                                        ##   in Loop: Header=BB6_2 Depth=2
	movq	%rsi, -112(%rbp)                ## 8-byte Spill
	movq	-272(%rbp), %rax                ## 8-byte Reload
	movslq	(%rax), %rdx
	cmpq	$-1, %rdx
	movq	%r15, -448(%rbp)                ## 8-byte Spill
	je	LBB6_12
## %bb.46:                              ## %bdl.lane8.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	xorl	%esi, %esi
	movl	-176(%rbp), %eax                ## 4-byte Reload
	cmpl	%eax, (%rdi,%rdx,4)
	jne	LBB6_48
## %bb.47:                              ## %bdl.lane8.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	movl	(%rbx,%rdx,4), %esi
LBB6_48:                                ## %bdl.lane8.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	addl	%esi, -72(%rbp)                 ## 4-byte Folded Spill
	leaq	(%r10,%rdx,4), %rax
LBB6_12:                                ## %bdl.lane9.check
                                        ##   in Loop: Header=BB6_2 Depth=2
	movq	%rax, -272(%rbp)                ## 8-byte Spill
	movq	-264(%rbp), %rax                ## 8-byte Reload
	movslq	(%rax), %r15
	cmpq	$-1, %r15
	movq	%r12, -440(%rbp)                ## 8-byte Spill
	je	LBB6_13
## %bb.49:                              ## %bdl.lane9.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	xorl	%esi, %esi
	movl	-172(%rbp), %eax                ## 4-byte Reload
	cmpl	%eax, (%rdi,%r15,4)
	jne	LBB6_51
## %bb.50:                              ## %bdl.lane9.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	movl	(%rbx,%r15,4), %esi
LBB6_51:                                ## %bdl.lane9.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	addl	%esi, -68(%rbp)                 ## 4-byte Folded Spill
	leaq	(%r10,%r15,4), %rax
LBB6_13:                                ## %bdl.lane10.check
                                        ##   in Loop: Header=BB6_2 Depth=2
	movq	%rax, -264(%rbp)                ## 8-byte Spill
	movq	-256(%rbp), %rax                ## 8-byte Reload
	movslq	(%rax), %r12
	cmpq	$-1, %r12
	movq	%r9, -472(%rbp)                 ## 8-byte Spill
	je	LBB6_14
## %bb.52:                              ## %bdl.lane10.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	xorl	%esi, %esi
	movl	-168(%rbp), %eax                ## 4-byte Reload
	cmpl	%eax, (%rdi,%r12,4)
	jne	LBB6_54
## %bb.53:                              ## %bdl.lane10.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	movl	(%rbx,%r12,4), %esi
LBB6_54:                                ## %bdl.lane10.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	addl	%esi, -64(%rbp)                 ## 4-byte Folded Spill
	leaq	(%r10,%r12,4), %rax
LBB6_14:                                ## %bdl.lane11.check
                                        ##   in Loop: Header=BB6_2 Depth=2
	movq	%rax, -256(%rbp)                ## 8-byte Spill
	movq	-248(%rbp), %rax                ## 8-byte Reload
	movslq	(%rax), %r9
	cmpq	$-1, %r9
	movq	%r8, -480(%rbp)                 ## 8-byte Spill
	je	LBB6_15
## %bb.55:                              ## %bdl.lane11.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	xorl	%esi, %esi
	movl	-164(%rbp), %eax                ## 4-byte Reload
	cmpl	%eax, (%rdi,%r9,4)
	jne	LBB6_57
## %bb.56:                              ## %bdl.lane11.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	movl	(%rbx,%r9,4), %esi
LBB6_57:                                ## %bdl.lane11.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	addl	%esi, -60(%rbp)                 ## 4-byte Folded Spill
	leaq	(%r10,%r9,4), %rax
LBB6_15:                                ## %bdl.lane12.check
                                        ##   in Loop: Header=BB6_2 Depth=2
	movq	%rax, -248(%rbp)                ## 8-byte Spill
	movq	-240(%rbp), %rax                ## 8-byte Reload
	movslq	(%rax), %r8
	cmpq	$-1, %r8
	je	LBB6_16
## %bb.58:                              ## %bdl.lane12.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	xorl	%esi, %esi
	movl	-160(%rbp), %eax                ## 4-byte Reload
	cmpl	%eax, (%rdi,%r8,4)
	jne	LBB6_60
## %bb.59:                              ## %bdl.lane12.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	movl	(%rbx,%r8,4), %esi
LBB6_60:                                ## %bdl.lane12.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	addl	%esi, -56(%rbp)                 ## 4-byte Folded Spill
	leaq	(%r10,%r8,4), %rax
LBB6_16:                                ## %bdl.lane13.check
                                        ##   in Loop: Header=BB6_2 Depth=2
	movq	%rax, -240(%rbp)                ## 8-byte Spill
	movq	-232(%rbp), %rax                ## 8-byte Reload
	movslq	(%rax), %r10
	cmpq	$-1, %r10
	je	LBB6_17
## %bb.61:                              ## %bdl.lane13.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	xorl	%esi, %esi
	movl	-156(%rbp), %eax                ## 4-byte Reload
	cmpl	%eax, (%rdi,%r10,4)
	jne	LBB6_63
## %bb.62:                              ## %bdl.lane13.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	movl	(%rbx,%r10,4), %esi
LBB6_63:                                ## %bdl.lane13.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	addl	%esi, -52(%rbp)                 ## 4-byte Folded Spill
	leaq	_nxt(%rip), %rax
	leaq	(%rax,%r10,4), %rax
	movq	%rax, -232(%rbp)                ## 8-byte Spill
LBB6_17:                                ## %bdl.lane14.check
                                        ##   in Loop: Header=BB6_2 Depth=2
	movq	%rdi, %rbx
	movq	-224(%rbp), %rax                ## 8-byte Reload
	movslq	(%rax), %rsi
	cmpq	$-1, %rsi
	je	LBB6_18
## %bb.64:                              ## %bdl.lane14.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	xorl	%edi, %edi
	movl	-152(%rbp), %eax                ## 4-byte Reload
	cmpl	%eax, (%rbx,%rsi,4)
	jne	LBB6_66
## %bb.65:                              ## %bdl.lane14.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	leaq	_val(%rip), %rax
	movl	(%rax,%rsi,4), %edi
LBB6_66:                                ## %bdl.lane14.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	addl	%edi, -48(%rbp)                 ## 4-byte Folded Spill
	leaq	_nxt(%rip), %rax
	leaq	(%rax,%rsi,4), %rax
	movq	%rax, -224(%rbp)                ## 8-byte Spill
LBB6_18:                                ## %bdl.lane15.check
                                        ##   in Loop: Header=BB6_2 Depth=2
	movslq	(%r11), %rdi
	cmpq	$-1, %rdi
	je	LBB6_19
## %bb.67:                              ## %bdl.lane15.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	xorl	%eax, %eax
	movl	-148(%rbp), %r11d               ## 4-byte Reload
	cmpl	%r11d, (%rbx,%rdi,4)
	jne	LBB6_69
## %bb.68:                              ## %bdl.lane15.hop
                                        ##   in Loop: Header=BB6_2 Depth=2
	leaq	_val(%rip), %rax
	movl	(%rax,%rdi,4), %eax
	jmp	LBB6_69
LBB6_21:                                ## %bdl.o2totail._crit_edge
	addq	$312, %rsp                      ## imm = 0x138
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	retq
	.cfi_endproc
                                        ## -- End function
	.p2align	4                               ## -- Begin function probe_manual
_probe_manual:                          ## @probe_manual
	.cfi_startproc
## %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	subq	$456, %rsp                      ## imm = 0x1C8
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
                                        ## kill: def $esi killed $esi def $rsi
	movq	%rdi, %r12
	movq	___stack_chk_guard@GOTPCREL(%rip), %rax
	movq	(%rax), %rax
	movq	%rax, -48(%rbp)
	xorl	%ecx, %ecx
	movl	$1048576, %eax                  ## imm = 0x100000
	xorl	%edx, %edx
	divl	%esi
                                        ## kill: def $eax killed $eax def $rax
	movq	%rsi, -264(%rbp)                ## 8-byte Spill
	movl	%esi, %ebx
	leaq	(,%rbx,4), %rsi
	movq	%rsi, %r15
	andq	$-8, %r15
	leaq	-112(%rbp), %rdi
	movq	%r12, -280(%rbp)                ## 8-byte Spill
	movq	%rax, -272(%rbp)                ## 8-byte Spill
	.p2align	4
LBB7_1:                                 ## %.preheader14.preheader
                                        ## =>This Loop Header: Depth=1
                                        ##     Child Loop BB7_2 Depth 2
                                        ##     Child Loop BB7_6 Depth 2
	movq	%rsi, %rdx
	imulq	%rcx, %rdx
	leaq	_out(%rip), %rax
	addq	%rax, %rdx
	movq	%rdx, -184(%rbp)                ## 8-byte Spill
	movq	%rcx, -192(%rbp)                ## 8-byte Spill
	movq	%rcx, %r13
	imulq	%rbx, %r13
	movq	%rsi, %r14
	callq	___bzero
	movq	-280(%rbp), %rax                ## 8-byte Reload
	leaq	(%rax,%r13,4), %rax
	xorl	%ecx, %ecx
	leaq	_head(%rip), %rsi
	.p2align	4
LBB7_2:                                 ## %.preheader14
                                        ##   Parent Loop BB7_1 Depth=1
                                        ## =>  This Inner Loop Header: Depth=2
	imull	$227761, (%r12,%rcx), %edx      ## imm = 0x379B1
	andl	$262143, %edx                   ## imm = 0x3FFFF
	movl	(%rsi,%rdx,4), %edx
	movl	%edx, -176(%rbp,%rcx)
	imull	$227761, 4(%r12,%rcx), %edx     ## imm = 0x379B1
	andl	$262143, %edx                   ## imm = 0x3FFFF
	movl	(%rsi,%rdx,4), %edx
	movl	%edx, -172(%rbp,%rcx)
	addq	$8, %rcx
	cmpq	%rcx, %r15
	jne	LBB7_2
## %bb.3:                               ## %.preheader.preheader.preheader.unr-lcssa
                                        ##   in Loop: Header=BB7_1 Depth=1
	testb	$1, %bl
	je	LBB7_5
## %bb.4:                               ## %.preheader14.epil
                                        ##   in Loop: Header=BB7_1 Depth=1
	imull	$227761, (%r12,%rcx), %edx      ## imm = 0x379B1
	andl	$262143, %edx                   ## imm = 0x3FFFF
	movl	(%rsi,%rdx,4), %edx
	movl	%edx, -176(%rbp,%rcx)
LBB7_5:                                 ## %.preheader.preheader.preheader
                                        ##   in Loop: Header=BB7_1 Depth=1
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	leaq	_key(%rip), %r9
	leaq	_val(%rip), %r10
	leaq	_nxt(%rip), %r13
	.p2align	4
LBB7_6:                                 ## %.preheader.preheader
                                        ##   Parent Loop BB7_1 Depth=1
                                        ## =>  This Inner Loop Header: Depth=2
	movslq	-176(%rbp,%rcx,4), %rsi
	cmpq	$-1, %rsi
	je	LBB7_10
## %bb.7:                               ##   in Loop: Header=BB7_6 Depth=2
	movl	(%r9,%rsi,4), %r8d
	xorl	%edi, %edi
	cmpl	(%rax,%rcx,4), %r8d
	jne	LBB7_9
## %bb.8:                               ##   in Loop: Header=BB7_6 Depth=2
	movl	(%r10,%rsi,4), %edi
LBB7_9:                                 ##   in Loop: Header=BB7_6 Depth=2
	addl	%edi, -112(%rbp,%rcx,4)
	movl	(%r13,%rsi,4), %esi
	movl	%esi, -176(%rbp,%rcx,4)
	xorl	%edi, %edi
	cmpl	$-1, %esi
	setne	%dil
	addl	%edi, %edx
LBB7_10:                                ## %.preheader
                                        ##   in Loop: Header=BB7_6 Depth=2
	incq	%rcx
	cmpq	%rbx, %rcx
	jne	LBB7_6
## %bb.11:                              ## %.preheader13.loopexit
                                        ##   in Loop: Header=BB7_6 Depth=2
	xorl	%ecx, %ecx
	testl	%edx, %edx
	movl	$0, %edx
	jne	LBB7_6
## %bb.12:                              ## %.preheader12.preheader
                                        ##   in Loop: Header=BB7_1 Depth=1
	movq	-184(%rbp), %rdi                ## 8-byte Reload
	leaq	-112(%rbp), %rsi
	movq	%r14, %rdx
	callq	_memcpy
	leaq	-112(%rbp), %rdi
	movq	%r14, %rsi
	movq	-192(%rbp), %rcx                ## 8-byte Reload
	incq	%rcx
	addq	%r14, %r12
	movq	-272(%rbp), %rax                ## 8-byte Reload
	cmpq	%rax, %rcx
	jne	LBB7_1
## %bb.13:
	movq	-264(%rbp), %rdx                ## 8-byte Reload
	imull	%eax, %edx
	cmpl	$1048560, %edx                  ## imm = 0xFFFF0
	leaq	_head(%rip), %rsi
	leaq	_val(%rip), %r11
	ja	LBB7_35
## %bb.14:                              ## %bdl.o2body.preheader
	imulq	%rbx, %rax
	jmp	LBB7_15
	.p2align	4
LBB7_34:                                ## %bdl.exit
                                        ##   in Loop: Header=BB7_15 Depth=1
	leaq	_out(%rip), %rax
	movq	-272(%rbp), %rcx                ## 8-byte Reload
	movl	-196(%rbp), %edx                ## 4-byte Reload
	movl	%edx, (%rax,%rcx,4)
	movl	-256(%rbp), %edx                ## 4-byte Reload
	movl	%edx, 4(%rax,%rcx,4)
	movl	-252(%rbp), %edx                ## 4-byte Reload
	movl	%edx, 8(%rax,%rcx,4)
	movl	-248(%rbp), %edx                ## 4-byte Reload
	movl	%edx, 12(%rax,%rcx,4)
	movl	-244(%rbp), %edx                ## 4-byte Reload
	movl	%edx, 16(%rax,%rcx,4)
	movl	-240(%rbp), %edx                ## 4-byte Reload
	movl	%edx, 20(%rax,%rcx,4)
	movl	-236(%rbp), %edx                ## 4-byte Reload
	movl	%edx, 24(%rax,%rcx,4)
	movl	-232(%rbp), %edx                ## 4-byte Reload
	movl	%edx, 28(%rax,%rcx,4)
	movl	-228(%rbp), %edx                ## 4-byte Reload
	movl	%edx, 32(%rax,%rcx,4)
	movl	-224(%rbp), %edx                ## 4-byte Reload
	movl	%edx, 36(%rax,%rcx,4)
	movl	-220(%rbp), %edx                ## 4-byte Reload
	movl	%edx, 40(%rax,%rcx,4)
	movl	-216(%rbp), %edx                ## 4-byte Reload
	movl	%edx, 44(%rax,%rcx,4)
	movl	-212(%rbp), %edx                ## 4-byte Reload
	movl	%edx, 48(%rax,%rcx,4)
	movl	-208(%rbp), %edx                ## 4-byte Reload
	movl	%edx, 52(%rax,%rcx,4)
	movl	-204(%rbp), %edx                ## 4-byte Reload
	movl	%edx, 56(%rax,%rcx,4)
	movl	-200(%rbp), %edx                ## 4-byte Reload
	movl	%edx, 60(%rax,%rcx,4)
	leaq	16(%rcx), %rdx
	cmpq	$1048545, %rcx                  ## imm = 0xFFFE1
	movq	%rdx, %rax
	leaq	_head(%rip), %rsi
	jae	LBB7_35
LBB7_15:                                ## %bdl.o2body
                                        ## =>This Loop Header: Depth=1
                                        ##     Child Loop BB7_16 Depth 2
	movq	-280(%rbp), %rcx                ## 8-byte Reload
	movl	(%rcx,%rax,4), %edi
	movl	4(%rcx,%rax,4), %r8d
	movq	%rax, %rdx
	movl	%edi, -344(%rbp)                ## 4-byte Spill
	imull	$227761, %edi, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rdi
	movl	%r8d, -340(%rbp)                ## 4-byte Spill
	imull	$227761, %r8d, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %r10
	movl	8(%rcx,%rdx,4), %eax
	movl	%eax, -336(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -368(%rbp)                ## 8-byte Spill
	movl	12(%rcx,%rdx,4), %eax
	movl	%eax, -332(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %r8
	movl	16(%rcx,%rdx,4), %eax
	movl	%eax, -328(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %r14
	movl	20(%rcx,%rdx,4), %eax
	movl	%eax, -324(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %r15
	movl	24(%rcx,%rdx,4), %eax
	movl	%eax, -320(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %r12
	movl	28(%rcx,%rdx,4), %eax
	movl	%eax, -316(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -264(%rbp)                ## 8-byte Spill
	movl	32(%rcx,%rdx,4), %eax
	movl	%eax, -312(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -416(%rbp)                ## 8-byte Spill
	movl	36(%rcx,%rdx,4), %eax
	movl	%eax, -308(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -408(%rbp)                ## 8-byte Spill
	movl	40(%rcx,%rdx,4), %eax
	movl	%eax, -304(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -400(%rbp)                ## 8-byte Spill
	movl	44(%rcx,%rdx,4), %eax
	movl	%eax, -300(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -392(%rbp)                ## 8-byte Spill
	movl	48(%rcx,%rdx,4), %eax
	movl	%eax, -296(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -384(%rbp)                ## 8-byte Spill
	movl	52(%rcx,%rdx,4), %eax
	movl	%eax, -292(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -376(%rbp)                ## 8-byte Spill
	movl	56(%rcx,%rdx,4), %eax
	movl	%eax, -288(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -360(%rbp)                ## 8-byte Spill
	movq	%rdx, -272(%rbp)                ## 8-byte Spill
	movl	60(%rcx,%rdx,4), %eax
	movl	%eax, -284(%rbp)                ## 4-byte Spill
	imull	$227761, %eax, %eax             ## imm = 0x379B1
	andl	$262143, %eax                   ## imm = 0x3FFFF
	leaq	(%rsi,%rax,4), %rax
	movq	%rax, -352(%rbp)                ## 8-byte Spill
	movq	%rdi, %rax
	movl	$0, -196(%rbp)                  ## 4-byte Folded Spill
	movl	$0, -256(%rbp)                  ## 4-byte Folded Spill
	movl	$0, -252(%rbp)                  ## 4-byte Folded Spill
	movl	$0, -248(%rbp)                  ## 4-byte Folded Spill
	movl	$0, -244(%rbp)                  ## 4-byte Folded Spill
	movl	$0, -240(%rbp)                  ## 4-byte Folded Spill
	movl	$0, -236(%rbp)                  ## 4-byte Folded Spill
	movl	$0, -232(%rbp)                  ## 4-byte Folded Spill
	movl	$0, -228(%rbp)                  ## 4-byte Folded Spill
	movl	$0, -224(%rbp)                  ## 4-byte Folded Spill
	movl	$0, -220(%rbp)                  ## 4-byte Folded Spill
	movl	$0, -216(%rbp)                  ## 4-byte Folded Spill
	movl	$0, -212(%rbp)                  ## 4-byte Folded Spill
	movl	$0, -208(%rbp)                  ## 4-byte Folded Spill
	movl	$0, -204(%rbp)                  ## 4-byte Folded Spill
	movl	$0, -200(%rbp)                  ## 4-byte Folded Spill
	jmp	LBB7_16
	.p2align	4
LBB7_92:                                ## %bdl.lane15.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	addl	%edi, -200(%rbp)                ## 4-byte Folded Spill
	leaq	_nxt(%rip), %rsi
	leaq	(%rsi,%rax,4), %rdx
	movq	%rdx, -352(%rbp)                ## 8-byte Spill
	movq	%r10, %rdx
	movq	%rcx, %r10
LBB7_33:                                ## %bdl.lane15.merge
                                        ##   in Loop: Header=BB7_16 Depth=2
	movq	-464(%rbp), %rcx                ## 8-byte Reload
	andl	-456(%rbp), %ecx                ## 4-byte Folded Reload
	movq	-448(%rbp), %rsi                ## 8-byte Reload
	andl	%r10d, %esi
	andl	%ecx, %esi
	andl	-440(%rbp), %r9d                ## 4-byte Folded Reload
	andl	%r12d, %r9d
	andl	%esi, %r9d
	andl	-192(%rbp), %r8d                ## 4-byte Folded Reload
	andl	-184(%rbp), %r8d                ## 4-byte Folded Reload
	andl	%ebx, %r8d
	andl	%r9d, %r8d
	andl	%r15d, %r14d
	andl	%r13d, %r14d
	andl	%r11d, %r14d
	andl	%eax, %r14d
	andl	%r8d, %r14d
	cmpl	$-1, %r14d
	leaq	_val(%rip), %r11
	leaq	_nxt(%rip), %r13
	movq	-496(%rbp), %r8                 ## 8-byte Reload
	movq	-488(%rbp), %r14                ## 8-byte Reload
	movq	-480(%rbp), %r15                ## 8-byte Reload
	movq	-472(%rbp), %r12                ## 8-byte Reload
	movq	-432(%rbp), %rax                ## 8-byte Reload
	movq	%rdx, %r10
	je	LBB7_34
LBB7_16:                                ## %bdl.header
                                        ##   Parent Loop BB7_15 Depth=1
                                        ## =>  This Inner Loop Header: Depth=2
	movslq	(%rax), %rsi
	cmpq	$-1, %rsi
	leaq	_key(%rip), %rdi
	je	LBB7_17
## %bb.45:                              ## %bdl.lane0.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	xorl	%eax, %eax
	movl	-344(%rbp), %ecx                ## 4-byte Reload
	cmpl	%ecx, (%rdi,%rsi,4)
	jne	LBB7_47
## %bb.46:                              ## %bdl.lane0.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	movl	(%r11,%rsi,4), %eax
LBB7_47:                                ## %bdl.lane0.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	addl	%eax, -196(%rbp)                ## 4-byte Folded Spill
	leaq	(,%rsi,4), %rax
	addq	%r13, %rax
LBB7_17:                                ## %bdl.lane1.check
                                        ##   in Loop: Header=BB7_16 Depth=2
	movq	%rax, -432(%rbp)                ## 8-byte Spill
	movslq	(%r10), %r9
	cmpq	$-1, %r9
	je	LBB7_18
## %bb.48:                              ## %bdl.lane1.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	xorl	%eax, %eax
	movl	-340(%rbp), %ecx                ## 4-byte Reload
	cmpl	%ecx, (%rdi,%r9,4)
	jne	LBB7_50
## %bb.49:                              ## %bdl.lane1.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	movl	(%r11,%r9,4), %eax
LBB7_50:                                ## %bdl.lane1.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	addl	%eax, -256(%rbp)                ## 4-byte Folded Spill
	leaq	(,%r9,4), %r10
	addq	%r13, %r10
LBB7_18:                                ## %bdl.lane2.check
                                        ##   in Loop: Header=BB7_16 Depth=2
	movq	-368(%rbp), %rax                ## 8-byte Reload
	movslq	(%rax), %rbx
	cmpq	$-1, %rbx
	movq	%rbx, -448(%rbp)                ## 8-byte Spill
	je	LBB7_19
## %bb.51:                              ## %bdl.lane2.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	xorl	%eax, %eax
	movl	-336(%rbp), %ecx                ## 4-byte Reload
	cmpl	%ecx, (%rdi,%rbx,4)
	jne	LBB7_53
## %bb.52:                              ## %bdl.lane2.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	movl	(%r11,%rbx,4), %eax
LBB7_53:                                ## %bdl.lane2.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	addl	%eax, -252(%rbp)                ## 4-byte Folded Spill
	leaq	(,%rbx,4), %rax
	addq	%r13, %rax
LBB7_19:                                ##   in Loop: Header=BB7_16 Depth=2
	movq	%r10, %rbx
	movq	%rax, -368(%rbp)                ## 8-byte Spill
	movslq	(%r8), %r10
	cmpq	$-1, %r10
	movq	%rsi, -464(%rbp)                ## 8-byte Spill
	movq	%r9, -456(%rbp)                 ## 8-byte Spill
	je	LBB7_20
## %bb.54:                              ## %bdl.lane3.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	xorl	%eax, %eax
	movl	-332(%rbp), %ecx                ## 4-byte Reload
	cmpl	%ecx, (%rdi,%r10,4)
	jne	LBB7_56
## %bb.55:                              ## %bdl.lane3.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	movl	(%r11,%r10,4), %eax
LBB7_56:                                ## %bdl.lane3.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	addl	%eax, -248(%rbp)                ## 4-byte Folded Spill
	leaq	(,%r10,4), %r8
	addq	%r13, %r8
LBB7_20:                                ## %bdl.lane4.check
                                        ##   in Loop: Header=BB7_16 Depth=2
	movslq	(%r14), %r9
	cmpq	$-1, %r9
	je	LBB7_21
## %bb.57:                              ## %bdl.lane4.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	xorl	%eax, %eax
	movl	-328(%rbp), %ecx                ## 4-byte Reload
	cmpl	%ecx, (%rdi,%r9,4)
	jne	LBB7_59
## %bb.58:                              ## %bdl.lane4.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	movl	(%r11,%r9,4), %eax
LBB7_59:                                ## %bdl.lane4.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	addl	%eax, -244(%rbp)                ## 4-byte Folded Spill
	leaq	(,%r9,4), %r14
	addq	%r13, %r14
LBB7_21:                                ## %bdl.lane5.check
                                        ##   in Loop: Header=BB7_16 Depth=2
	movslq	(%r15), %rsi
	cmpq	$-1, %rsi
	movq	%rsi, -440(%rbp)                ## 8-byte Spill
	je	LBB7_22
## %bb.60:                              ## %bdl.lane5.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	xorl	%eax, %eax
	movl	-324(%rbp), %ecx                ## 4-byte Reload
	cmpl	%ecx, (%rdi,%rsi,4)
	movq	%rsi, %rcx
	jne	LBB7_62
## %bb.61:                              ## %bdl.lane5.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	movl	(%r11,%rcx,4), %eax
LBB7_62:                                ## %bdl.lane5.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	addl	%eax, -240(%rbp)                ## 4-byte Folded Spill
	leaq	(,%rcx,4), %r15
	addq	%r13, %r15
LBB7_22:                                ## %bdl.lane6.check
                                        ##   in Loop: Header=BB7_16 Depth=2
	movslq	(%r12), %rdx
	cmpq	$-1, %rdx
	movq	%r8, -496(%rbp)                 ## 8-byte Spill
	movq	%rdx, -424(%rbp)                ## 8-byte Spill
	je	LBB7_23
## %bb.63:                              ## %bdl.lane6.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	xorl	%eax, %eax
	movl	-320(%rbp), %ecx                ## 4-byte Reload
	cmpl	%ecx, (%rdi,%rdx,4)
	movq	%rdx, %rcx
	jne	LBB7_65
## %bb.64:                              ## %bdl.lane6.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	movl	(%r11,%rcx,4), %eax
LBB7_65:                                ## %bdl.lane6.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	addl	%eax, -236(%rbp)                ## 4-byte Folded Spill
	leaq	(,%rcx,4), %r12
	addq	%r13, %r12
LBB7_23:                                ## %bdl.lane7.check
                                        ##   in Loop: Header=BB7_16 Depth=2
	movq	-264(%rbp), %rax                ## 8-byte Reload
	movslq	(%rax), %r8
	cmpq	$-1, %r8
	je	LBB7_24
## %bb.66:                              ## %bdl.lane7.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	xorl	%eax, %eax
	movl	-316(%rbp), %ecx                ## 4-byte Reload
	cmpl	%ecx, (%rdi,%r8,4)
	jne	LBB7_68
## %bb.67:                              ## %bdl.lane7.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	movl	(%r11,%r8,4), %eax
LBB7_68:                                ## %bdl.lane7.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	addl	%eax, -232(%rbp)                ## 4-byte Folded Spill
	leaq	(,%r8,4), %rax
	addq	%r13, %rax
LBB7_24:                                ## %bdl.lane8.check
                                        ##   in Loop: Header=BB7_16 Depth=2
	movq	%rax, -264(%rbp)                ## 8-byte Spill
	movq	-416(%rbp), %rax                ## 8-byte Reload
	movslq	(%rax), %rcx
	movq	%rcx, -192(%rbp)                ## 8-byte Spill
	cmpq	$-1, %rcx
	je	LBB7_25
## %bb.69:                              ## %bdl.lane8.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	xorl	%eax, %eax
	movl	-312(%rbp), %ecx                ## 4-byte Reload
	movq	-192(%rbp), %rsi                ## 8-byte Reload
	cmpl	%ecx, (%rdi,%rsi,4)
	movq	-192(%rbp), %rcx                ## 8-byte Reload
	jne	LBB7_71
## %bb.70:                              ## %bdl.lane8.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	movl	(%r11,%rcx,4), %eax
LBB7_71:                                ## %bdl.lane8.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	addl	%eax, -228(%rbp)                ## 4-byte Folded Spill
	leaq	(,%rcx,4), %rax
	addq	%r13, %rax
LBB7_25:                                ## %bdl.lane9.check
                                        ##   in Loop: Header=BB7_16 Depth=2
	movq	%rax, -416(%rbp)                ## 8-byte Spill
	movq	-408(%rbp), %rax                ## 8-byte Reload
	movslq	(%rax), %rcx
	movq	%rcx, -184(%rbp)                ## 8-byte Spill
	cmpq	$-1, %rcx
	je	LBB7_26
## %bb.72:                              ## %bdl.lane9.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	xorl	%eax, %eax
	movl	-308(%rbp), %ecx                ## 4-byte Reload
	movq	-184(%rbp), %rsi                ## 8-byte Reload
	cmpl	%ecx, (%rdi,%rsi,4)
	movq	-184(%rbp), %rcx                ## 8-byte Reload
	jne	LBB7_74
## %bb.73:                              ## %bdl.lane9.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	movl	(%r11,%rcx,4), %eax
LBB7_74:                                ## %bdl.lane9.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	addl	%eax, -224(%rbp)                ## 4-byte Folded Spill
	leaq	(,%rcx,4), %rax
	addq	%r13, %rax
LBB7_26:                                ## %bdl.lane10.check
                                        ##   in Loop: Header=BB7_16 Depth=2
	movq	%rax, -408(%rbp)                ## 8-byte Spill
	movq	-400(%rbp), %rax                ## 8-byte Reload
	movslq	(%rax), %rsi
	cmpq	$-1, %rsi
	movq	%r14, -488(%rbp)                ## 8-byte Spill
	je	LBB7_27
## %bb.75:                              ## %bdl.lane10.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	movq	%r10, %rcx
	movq	%rbx, %rdx
	xorl	%eax, %eax
	movl	-304(%rbp), %ebx                ## 4-byte Reload
	cmpl	%ebx, (%rdi,%rsi,4)
	jne	LBB7_77
## %bb.76:                              ## %bdl.lane10.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	movl	(%r11,%rsi,4), %eax
LBB7_77:                                ## %bdl.lane10.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	addl	%eax, -220(%rbp)                ## 4-byte Folded Spill
	movq	%rsi, %rbx
	leaq	(,%rsi,4), %rax
	addq	%r13, %rax
	movq	%rcx, %r10
	jmp	LBB7_28
	.p2align	4
LBB7_27:                                ##   in Loop: Header=BB7_16 Depth=2
	movq	%rbx, %rdx
	movq	%rsi, %rbx
LBB7_28:                                ## %bdl.lane11.check
                                        ##   in Loop: Header=BB7_16 Depth=2
	movq	%rax, -400(%rbp)                ## 8-byte Spill
	movq	-392(%rbp), %rax                ## 8-byte Reload
	movslq	(%rax), %r14
	cmpq	$-1, %r14
	movq	%r15, -480(%rbp)                ## 8-byte Spill
	je	LBB7_29
## %bb.78:                              ## %bdl.lane11.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	xorl	%eax, %eax
	movl	-300(%rbp), %esi                ## 4-byte Reload
	cmpl	%esi, (%rdi,%r14,4)
	jne	LBB7_80
## %bb.79:                              ## %bdl.lane11.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	movl	(%r11,%r14,4), %eax
LBB7_80:                                ## %bdl.lane11.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	addl	%eax, -216(%rbp)                ## 4-byte Folded Spill
	leaq	(,%r14,4), %rax
	addq	%r13, %rax
LBB7_29:                                ## %bdl.lane12.check
                                        ##   in Loop: Header=BB7_16 Depth=2
	movq	%rax, -392(%rbp)                ## 8-byte Spill
	movq	-384(%rbp), %rax                ## 8-byte Reload
	movslq	(%rax), %r15
	cmpq	$-1, %r15
	je	LBB7_30
## %bb.81:                              ## %bdl.lane12.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	xorl	%eax, %eax
	movl	-296(%rbp), %esi                ## 4-byte Reload
	cmpl	%esi, (%rdi,%r15,4)
	jne	LBB7_83
## %bb.82:                              ## %bdl.lane12.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	movl	(%r11,%r15,4), %eax
LBB7_83:                                ## %bdl.lane12.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	addl	%eax, -212(%rbp)                ## 4-byte Folded Spill
	leaq	(,%r15,4), %rax
	addq	%r13, %rax
LBB7_30:                                ## %bdl.lane13.check
                                        ##   in Loop: Header=BB7_16 Depth=2
	movq	%rax, -384(%rbp)                ## 8-byte Spill
	movq	-376(%rbp), %rax                ## 8-byte Reload
	movslq	(%rax), %r13
	cmpq	$-1, %r13
	je	LBB7_31
## %bb.84:                              ## %bdl.lane13.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	xorl	%eax, %eax
	movl	-292(%rbp), %esi                ## 4-byte Reload
	cmpl	%esi, (%rdi,%r13,4)
	jne	LBB7_86
## %bb.85:                              ## %bdl.lane13.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	movl	(%r11,%r13,4), %eax
LBB7_86:                                ## %bdl.lane13.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	addl	%eax, -208(%rbp)                ## 4-byte Folded Spill
	leaq	_nxt(%rip), %rax
	leaq	(%rax,%r13,4), %rax
LBB7_31:                                ## %bdl.lane14.check
                                        ##   in Loop: Header=BB7_16 Depth=2
	movq	%rax, -376(%rbp)                ## 8-byte Spill
	movq	-360(%rbp), %rax                ## 8-byte Reload
	movslq	(%rax), %r11
	cmpq	$-1, %r11
	movq	%r12, -472(%rbp)                ## 8-byte Spill
	je	LBB7_32
## %bb.87:                              ## %bdl.lane14.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	xorl	%eax, %eax
	leaq	_key(%rip), %rdi
	movl	-288(%rbp), %esi                ## 4-byte Reload
	cmpl	%esi, (%rdi,%r11,4)
	jne	LBB7_89
## %bb.88:                              ## %bdl.lane14.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	leaq	_val(%rip), %rax
	movl	(%rax,%r11,4), %eax
LBB7_89:                                ## %bdl.lane14.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	addl	%eax, -204(%rbp)                ## 4-byte Folded Spill
	leaq	_nxt(%rip), %rax
	leaq	(%rax,%r11,4), %rax
	movq	%rax, -360(%rbp)                ## 8-byte Spill
LBB7_32:                                ## %bdl.lane15.check
                                        ##   in Loop: Header=BB7_16 Depth=2
	movq	-352(%rbp), %rax                ## 8-byte Reload
	movslq	(%rax), %rax
	cmpq	$-1, %rax
	movq	-424(%rbp), %r12                ## 8-byte Reload
	je	LBB7_33
## %bb.90:                              ## %bdl.lane15.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	movq	%r10, %rcx
	movq	%rdx, %r10
	xorl	%edi, %edi
	leaq	_key(%rip), %rsi
	movl	-284(%rbp), %edx                ## 4-byte Reload
	cmpl	%edx, (%rsi,%rax,4)
	jne	LBB7_92
## %bb.91:                              ## %bdl.lane15.hop
                                        ##   in Loop: Header=BB7_16 Depth=2
	leaq	_val(%rip), %rsi
	movl	(%rsi,%rax,4), %edi
	jmp	LBB7_92
LBB7_35:                                ## %bdl.o2totail.preheader
	cmpl	$1048575, %edx                  ## imm = 0xFFFFF
	leaq	_key(%rip), %rdi
	ja	LBB7_43
## %bb.36:                              ## %.lr.ph60.preheader
	movl	%edx, %eax
	jmp	LBB7_37
	.p2align	4
LBB7_42:                                ## %bdl.o2totail
                                        ##   in Loop: Header=BB7_37 Depth=1
	leaq	_out(%rip), %rcx
	movl	%edx, (%rcx,%rax,4)
	incq	%rax
	cmpq	$1048576, %rax                  ## imm = 0x100000
	leaq	_head(%rip), %rsi
	je	LBB7_43
LBB7_37:                                ## %.lr.ph60
                                        ## =>This Loop Header: Depth=1
                                        ##     Child Loop BB7_38 Depth 2
	movq	-280(%rbp), %rcx                ## 8-byte Reload
	movl	(%rcx,%rax,4), %ecx
	imull	$227761, %ecx, %edx             ## imm = 0x379B1
	andl	$262143, %edx                   ## imm = 0x3FFFF
	movl	(%rsi,%rdx,4), %esi
	xorl	%edx, %edx
	jmp	LBB7_38
	.p2align	4
LBB7_41:                                ##   in Loop: Header=BB7_38 Depth=2
	movl	(%r13,%rsi,4), %esi
LBB7_38:                                ## %.lr.ph60
                                        ##   Parent Loop BB7_37 Depth=1
                                        ## =>  This Inner Loop Header: Depth=2
	cmpl	$-1, %esi
	je	LBB7_42
## %bb.39:                              ## %.lr.ph
                                        ##   in Loop: Header=BB7_38 Depth=2
	movslq	%esi, %rsi
	cmpl	%ecx, (%rdi,%rsi,4)
	jne	LBB7_41
## %bb.40:                              ##   in Loop: Header=BB7_38 Depth=2
	addl	(%r11,%rsi,4), %edx
	jmp	LBB7_41
LBB7_43:                                ## %bdl.o2totail._crit_edge
	movq	___stack_chk_guard@GOTPCREL(%rip), %rax
	movq	(%rax), %rax
	cmpq	-48(%rbp), %rax
	jne	LBB7_93
## %bb.44:                              ## %bdl.o2totail._crit_edge
	addq	$456, %rsp                      ## imm = 0x1C8
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	retq
LBB7_93:                                ## %bdl.o2totail._crit_edge
	callq	___stack_chk_fail
	.cfi_endproc
                                        ## -- End function
	.section	__TEXT,__cstring,cstring_literals
L_.str:                                 ## @.str
	.asciz	"usage: %s arm rep\n"

.zerofill __DATA,__bss,_head,1048576,4  ## @head
.zerofill __DATA,__bss,_key,8388608,4   ## @key
L_.str.1:                               ## @.str.1
	.asciz	"naive"

L_.str.2:                               ## @.str.2
	.asciz	"sel"

L_.str.3:                               ## @.str.3
	.asciz	"manual8"

L_.str.4:                               ## @.str.4
	.asciz	"manual16"

L_.str.5:                               ## @.str.5
	.asciz	"bad arm %s\n"

.zerofill __DATA,__bss,_out,4194304,4   ## @out
L_.str.6:                               ## @.str.6
	.asciz	"sink=%llu\n"

L_.str.7:                               ## @.str.7
	.asciz	"%s,%d,%.3f,%.3f\n"

.zerofill __DATA,__bss,_used,4,2        ## @used
.zerofill __DATA,__bss,_val,8388608,4   ## @val
.zerofill __DATA,__bss,_nxt,8388608,4   ## @nxt
	.section	__DATA,__data
	.p2align	3, 0x0                          ## @rs
_rs:
	.quad	88172645463325252               ## 0x139408dcbbf7a44

.subsections_via_symbols
