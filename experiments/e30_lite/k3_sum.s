	.section	__TEXT,__text,regular,pure_instructions
	.build_version macos, 18, 0
	.globl	_k1_chase                       ; -- Begin function k1_chase
	.p2align	2
_k1_chase:                              ; @k1_chase
	.cfi_startproc
; %bb.0:
	mov	x8, x0
	mov	w0, w2
	cbz	x1, LBB0_2
LBB0_1:                                 ; =>This Inner Loop Header: Depth=1
	ldr	w0, [x8, x0, lsl #2]
	subs	x1, x1, #1
	b.ne	LBB0_1
LBB0_2:
                                        ; kill: def $w0 killed $w0 killed $x0
	ret
	.cfi_endproc
                                        ; -- End function
	.globl	_k2_batch                       ; -- Begin function k2_batch
	.p2align	2
_k2_batch:                              ; @k2_batch
	.cfi_startproc
; %bb.0:
	cmp	x3, #32
	b.hs	LBB1_2
LBB1_1:
	ret
LBB1_2:
	mov	w8, #32                         ; =0x20
	b	LBB1_4
LBB1_3:                                 ;   in Loop: Header=BB1_4 Depth=1
	add	x8, x8, #32
	add	x2, x2, #128
	cmp	x8, x3
	b.hi	LBB1_1
LBB1_4:                                 ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB1_6 Depth 2
                                        ;       Child Loop BB1_7 Depth 3
	cbz	x1, LBB1_3
; %bb.5:                                ;   in Loop: Header=BB1_4 Depth=1
	mov	x9, #0                          ; =0x0
LBB1_6:                                 ;   Parent Loop BB1_4 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB1_7 Depth 3
	mov	x10, #0                         ; =0x0
LBB1_7:                                 ;   Parent Loop BB1_4 Depth=1
                                        ;     Parent Loop BB1_6 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldr	w11, [x2, x10]
	ldr	w11, [x0, x11, lsl #2]
	str	w11, [x2, x10]
	add	x10, x10, #4
	cmp	x10, #128
	b.ne	LBB1_7
; %bb.8:                                ;   in Loop: Header=BB1_6 Depth=2
	add	x9, x9, #1
	cmp	x9, x1
	b.ne	LBB1_6
	b	LBB1_3
	.cfi_endproc
                                        ; -- End function
	.globl	_k3_sum                         ; -- Begin function k3_sum
	.p2align	2
_k3_sum:                                ; @k3_sum
	.cfi_startproc
; %bb.0:
	cbz	x1, LBB2_3
; %bb.1:
	cmp	x1, #16
	b.hs	LBB2_4
; %bb.2:
	mov	x9, #0                          ; =0x0
	mov	w8, #0                          ; =0x0
	b	LBB2_7
LBB2_3:
	mov	w8, #0                          ; =0x0
	mov	x0, x8
	ret
LBB2_4:
	and	x9, x1, #0xfffffffffffffff0
	add	x8, x0, #32
	movi.2d	v0, #0000000000000000
	movi.2d	v1, #0x0000ff000000ff
	mov	x10, x9
	movi.2d	v2, #0000000000000000
	movi.2d	v3, #0000000000000000
	movi.2d	v4, #0000000000000000
LBB2_5:                                 ; =>This Inner Loop Header: Depth=1
	ldp	q5, q6, [x8, #-32]
	ldp	q7, q16, [x8], #64
	and.16b	v5, v5, v1
	and.16b	v6, v6, v1
	and.16b	v7, v7, v1
	and.16b	v16, v16, v1
	add.4s	v0, v5, v0
	add.4s	v2, v6, v2
	add.4s	v3, v7, v3
	add.4s	v4, v16, v4
	subs	x10, x10, #16
	b.ne	LBB2_5
; %bb.6:
	add.4s	v0, v2, v0
	add.4s	v0, v3, v0
	add.4s	v0, v4, v0
	addv.4s	s0, v0
	fmov	w8, s0
	cmp	x9, x1
	b.eq	LBB2_9
LBB2_7:
	sub	x10, x1, x9
	add	x9, x0, x9, lsl #2
LBB2_8:                                 ; =>This Inner Loop Header: Depth=1
	ldrb	w11, [x9], #4
	add	w8, w11, w8
	subs	x10, x10, #1
	b.ne	LBB2_8
LBB2_9:
	mov	x0, x8
	ret
	.cfi_endproc
                                        ; -- End function
	.globl	_k4_probe                       ; -- Begin function k4_probe
	.p2align	2
_k4_probe:                              ; @k4_probe
	.cfi_startproc
; %bb.0:
	mov	w8, #31153                      ; =0x79b1
	movk	w8, #40503, lsl #16
	mul	w9, w2, w8
LBB3_1:                                 ; =>This Inner Loop Header: Depth=1
	mov	w8, w9
	and	x8, x8, x1
	ldr	w10, [x0, x8, lsl #2]
	add	w9, w9, #1
	cmp	w10, w2
	b.ne	LBB3_1
; %bb.2:
	mov	x0, x8
	ret
	.cfi_endproc
                                        ; -- End function
.subsections_via_symbols
