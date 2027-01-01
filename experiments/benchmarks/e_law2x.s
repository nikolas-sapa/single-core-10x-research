	.build_version macos, 27, 0	sdk_version 27, 0
	.section	__TEXT,__literal16,16byte_literals
	.p2align	4, 0x0                          ; -- Begin function main
lCPI0_0:
	.long	0                               ; 0x0
	.long	1                               ; 0x1
	.long	2                               ; 0x2
	.long	3                               ; 0x3
	.section	__TEXT,__text,regular,pure_instructions
	.globl	_main
	.p2align	2
_main:                                  ; @main
	.cfi_startproc
; %bb.0:
	sub	sp, sp, #400
	stp	d13, d12, [sp, #256]            ; 16-byte Folded Spill
	stp	d11, d10, [sp, #272]            ; 16-byte Folded Spill
	stp	d9, d8, [sp, #288]              ; 16-byte Folded Spill
	stp	x28, x27, [sp, #304]            ; 16-byte Folded Spill
	stp	x26, x25, [sp, #320]            ; 16-byte Folded Spill
	stp	x24, x23, [sp, #336]            ; 16-byte Folded Spill
	stp	x22, x21, [sp, #352]            ; 16-byte Folded Spill
	stp	x20, x19, [sp, #368]            ; 16-byte Folded Spill
	stp	x29, x30, [sp, #384]            ; 16-byte Folded Spill
	add	x29, sp, #384
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	.cfi_offset w21, -40
	.cfi_offset w22, -48
	.cfi_offset w23, -56
	.cfi_offset w24, -64
	.cfi_offset w25, -72
	.cfi_offset w26, -80
	.cfi_offset w27, -88
	.cfi_offset w28, -96
	.cfi_offset b8, -104
	.cfi_offset b9, -112
	.cfi_offset b10, -120
	.cfi_offset b11, -128
	.cfi_offset b12, -136
	.cfi_offset b13, -144
	mov	x22, x1
	mov	x19, x0
Lloh0:
	adrp	x8, ___stack_chk_guard@GOTPAGE
Lloh1:
	ldr	x8, [x8, ___stack_chk_guard@GOTPAGEOFF]
Lloh2:
	ldr	x8, [x8]
	stur	x8, [x29, #-144]
	mov	w0, #64                         ; =0x40
	mov	w1, #67108864                   ; =0x4000000
	bl	_aligned_alloc
	adrp	x8, _perm@PAGE
	str	x0, [x8, _perm@PAGEOFF]
	cbz	x0, LBB0_126
; %bb.1:
Lloh3:
	adrp	x8, lCPI0_0@PAGE
Lloh4:
	ldr	q0, [x8, lCPI0_0@PAGEOFF]
	add	x8, x0, #32
	mov	w9, #16777216                   ; =0x1000000
	movi.4s	v1, #4
	movi.4s	v2, #8
	movi.4s	v3, #12
	movi.4s	v4, #16
LBB0_2:                                 ; =>This Inner Loop Header: Depth=1
	add.4s	v5, v0, v1
	add.4s	v6, v0, v2
	add.4s	v7, v0, v3
	stp	q0, q5, [x8, #-32]
	stp	q6, q7, [x8], #64
	add.4s	v0, v0, v4
	subs	x9, x9, #16
	b.ne	LBB0_2
; %bb.3:
	mov	x8, #58809                      ; =0xe5b9
	movk	x8, #7396, lsl #16
	movk	x8, #18285, lsl #32
	movk	x8, #48984, lsl #48
	mov	x17, #31765                     ; =0x7c15
	movk	x17, #32586, lsl #16
	movk	x17, #31161, lsl #32
	movk	x17, #40503, lsl #48
	mov	x9, #4587                       ; =0x11eb
	movk	x9, #4913, lsl #16
	movk	x9, #18875, lsl #32
	movk	x9, #38096, lsl #48
	mov	x11, #61524                     ; =0xf054
	movk	x11, #64809, lsl #16
	movk	x11, #59109, lsl #32
	movk	x11, #30941, lsl #48
	adrp	x10, _sm_state@PAGE
	ldr	x16, [x10, _sm_state@PAGEOFF]
	mov	x12, #63530                     ; =0xf82a
	movk	x12, #65172, lsl #16
	movk	x12, #62322, lsl #32
	movk	x12, #15470, lsl #48
	add	x12, x16, x12
	mov	x13, #29759                     ; =0x743f
	movk	x13, #32223, lsl #16
	movk	x13, #27948, lsl #32
	movk	x13, #55974, lsl #48
	add	x13, x16, x13
	add	x14, x16, x11
	add	x15, x16, x17
	mov	x1, #33440                      ; =0x82a0
	movk	x1, #59727, lsl #16
	movk	x1, #14127, lsl #32
	movk	x1, #50927, lsl #48
	add	x16, x16, x1
	mov	w1, #16777215                   ; =0xffffff
LBB0_4:                                 ; =>This Inner Loop Header: Depth=1
	eor	x2, x15, x15, lsr #30
	mul	x2, x2, x8
	eor	x2, x2, x2, lsr #27
	mul	x2, x2, x9
	eor	x2, x2, x2, lsr #31
	udiv	x3, x2, x1
	msub	x2, x3, x1, x2
	ldr	w3, [x0, x1, lsl #2]
	ldr	w4, [x0, x2, lsl #2]
	str	w4, [x0, x1, lsl #2]
	str	w3, [x0, x2, lsl #2]
	add	x12, x12, x17
	add	x13, x13, x17
	add	x14, x14, x17
	add	x15, x15, x17
	add	x16, x16, x17
	subs	x1, x1, #1
	b.hi	LBB0_4
; %bb.5:
	movi.2d	v0, #0000000000000000
	add	x17, x0, #32
	movi.2d	v1, #0000000000000000
	mov	w0, #16777216                   ; =0x1000000
	movi.2d	v3, #0000000000000000
	movi.2d	v4, #0000000000000000
	movi.2d	v5, #0000000000000000
	movi.2d	v2, #0000000000000000
	movi.2d	v7, #0000000000000000
	movi.2d	v6, #0000000000000000
LBB0_6:                                 ; =>This Inner Loop Header: Depth=1
	ldp	q16, q17, [x17, #-32]
	uaddw2.2d	v1, v1, v16
	uaddw.2d	v0, v0, v16
	ldp	q16, q18, [x17], #64
	uaddw2.2d	v4, v4, v17
	uaddw.2d	v3, v3, v17
	uaddw2.2d	v2, v2, v16
	uaddw.2d	v5, v5, v16
	uaddw2.2d	v6, v6, v18
	uaddw.2d	v7, v7, v18
	subs	x0, x0, #16
	b.ne	LBB0_6
; %bb.7:
	add.2d	v0, v3, v0
	add.2d	v1, v4, v1
	add.2d	v3, v7, v5
	add.2d	v0, v3, v0
	add.2d	v2, v6, v2
	add.2d	v1, v2, v1
	add.2d	v0, v0, v1
	addp.2d	d0, v0
	fmov	x21, d0
Lloh5:
	adrp	x17, _start@PAGE+8
Lloh6:
	add	x17, x17, _start@PAGEOFF+8
	mov	w0, #32                         ; =0x20
LBB0_8:                                 ; =>This Inner Loop Header: Depth=1
	eor	x1, x15, x15, lsr #30
	eor	x2, x12, x12, lsr #30
	eor	x3, x13, x13, lsr #30
	eor	x4, x14, x14, lsr #30
	mul	x1, x1, x8
	mul	x2, x2, x8
	mul	x3, x3, x8
	mul	x4, x4, x8
	eor	x1, x1, x1, lsr #27
	eor	x2, x2, x2, lsr #27
	eor	x3, x3, x3, lsr #27
	eor	x4, x4, x4, lsr #27
	mul	x1, x1, x9
	mul	x2, x2, x9
	mul	x3, x3, x9
	mul	x4, x4, x9
	lsr	x5, x1, #31
	lsr	x6, x2, #31
	lsr	x7, x3, #31
	lsr	x20, x4, #31
	eor	w1, w5, w1
	eor	w2, w6, w2
	eor	w3, w7, w3
	eor	w4, w20, w4
	and	w1, w1, #0xffffff
	and	w2, w2, #0xffffff
	and	w3, w3, #0xffffff
	and	w4, w4, #0xffffff
	stp	w1, w2, [x17, #-8]
	add	x15, x15, x11
	add	x12, x12, x11
	stp	w3, w4, [x17], #16
	add	x13, x13, x11
	add	x14, x14, x11
	subs	x0, x0, #4
	b.ne	LBB0_8
; %bb.9:
	str	x16, [x10, _sm_state@PAGEOFF]
	cmp	w19, #1
	b.gt	LBB0_12
; %bb.10:
Lloh7:
	adrp	x8, ___stderrp@GOTPAGE
Lloh8:
	ldr	x8, [x8, ___stderrp@GOTPAGEOFF]
Lloh9:
	ldr	x3, [x8]
Lloh10:
	adrp	x0, l_.str@PAGE
Lloh11:
	add	x0, x0, l_.str@PAGEOFF
	mov	w1, #64                         ; =0x40
LBB0_11:
	mov	w2, #1                          ; =0x1
	bl	_fwrite
	b	LBB0_16
LBB0_12:
	ldr	x20, [x22, #8]
Lloh12:
	adrp	x1, l_.str.1@PAGE
Lloh13:
	add	x1, x1, l_.str.1@PAGEOFF
	mov	x0, x20
	bl	_strcmp
	cbz	w0, LBB0_19
; %bb.13:
Lloh14:
	adrp	x1, l_.str.15@PAGE
Lloh15:
	add	x1, x1, l_.str.15@PAGEOFF
	mov	x0, x20
	bl	_strcmp
	cbz	w0, LBB0_51
; %bb.14:
Lloh16:
	adrp	x8, ___stderrp@GOTPAGE
Lloh17:
	ldr	x8, [x8, ___stderrp@GOTPAGEOFF]
Lloh18:
	ldr	x0, [x8]
	str	x20, [sp]
Lloh19:
	adrp	x1, l_.str.23@PAGE
Lloh20:
	add	x1, x1, l_.str.23@PAGEOFF
LBB0_15:
	bl	_fprintf
LBB0_16:
	mov	w0, #3                          ; =0x3
LBB0_17:
	ldur	x8, [x29, #-144]
Lloh21:
	adrp	x9, ___stack_chk_guard@GOTPAGE
Lloh22:
	ldr	x9, [x9, ___stack_chk_guard@GOTPAGEOFF]
Lloh23:
	ldr	x9, [x9]
	cmp	x9, x8
	b.ne	LBB0_127
; %bb.18:
	ldp	x29, x30, [sp, #384]            ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #368]            ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #352]            ; 16-byte Folded Reload
	ldp	x24, x23, [sp, #336]            ; 16-byte Folded Reload
	ldp	x26, x25, [sp, #320]            ; 16-byte Folded Reload
	ldp	x28, x27, [sp, #304]            ; 16-byte Folded Reload
	ldp	d9, d8, [sp, #288]              ; 16-byte Folded Reload
	ldp	d11, d10, [sp, #272]            ; 16-byte Folded Reload
	ldp	d13, d12, [sp, #256]            ; 16-byte Folded Reload
	add	sp, sp, #400
	ret
LBB0_19:
	mov	w8, #2097152                    ; =0x200000
	mov	w9, #16777216                   ; =0x1000000
	stp	x8, x21, [sp, #8]
	str	x9, [sp]
Lloh24:
	adrp	x0, l_.str.2@PAGE
Lloh25:
	add	x0, x0, l_.str.2@PAGEOFF
	bl	_printf
	mov	x8, #0                          ; =0x0
	mov	w9, #0                          ; =0x0
Lloh26:
	adrp	x10, _perm@PAGE
Lloh27:
	ldr	x10, [x10, _perm@PAGEOFF]
LBB0_20:                                ; =>This Inner Loop Header: Depth=1
	ldr	w9, [x10, w9, sxtw #2]
	lsr	x11, x8, #24
	add	x8, x8, #1
	cmp	w9, #0
	ccmp	x11, #0, #0, ne
	b.eq	LBB0_20
; %bb.21:
Lloh28:
	adrp	x9, l_.str.4@PAGE
Lloh29:
	add	x9, x9, l_.str.4@PAGEOFF
	mov	w10, #16777216                  ; =0x1000000
Lloh30:
	adrp	x11, l_.str.5@PAGE
Lloh31:
	add	x11, x11, l_.str.5@PAGEOFF
	cmp	x8, x10
	csel	x9, x11, x9, ne
	cset	w21, ne
	stp	x8, x10, [sp]
	str	x9, [sp, #16]
Lloh32:
	adrp	x0, l_.str.3@PAGE
Lloh33:
	add	x0, x0, l_.str.3@PAGEOFF
	bl	_printf
	mov	x23, #0                         ; =0x0
	add	x24, sp, #112
	add	x25, x24, #4
	add	x28, x24, #12
	mov	w12, #2097152                   ; =0x200000
Lloh34:
	adrp	x19, _start@PAGE
Lloh35:
	add	x19, x19, _start@PAGEOFF
	b	LBB0_24
LBB0_22:                                ;   in Loop: Header=BB0_24 Depth=1
	mov	x12, #0                         ; =0x0
LBB0_23:                                ;   in Loop: Header=BB0_24 Depth=1
	cmp	x12, x27
Lloh36:
	adrp	x8, l_.str.10@PAGE
Lloh37:
	add	x8, x8, l_.str.10@PAGEOFF
Lloh38:
	adrp	x9, l_.str.11@PAGE
Lloh39:
	add	x9, x9, l_.str.11@PAGEOFF
	csel	x8, x9, x8, ne
	stp	x12, x8, [sp, #16]
	cinc	w21, w21, ne
Lloh40:
	adrp	x8, l_.str.8@PAGE
Lloh41:
	add	x8, x8, l_.str.8@PAGEOFF
	stp	x26, x8, [sp]
Lloh42:
	adrp	x0, l_.str.7@PAGE
Lloh43:
	add	x0, x0, l_.str.7@PAGEOFF
	bl	_printf
	add	x23, x23, #1
	cmp	x23, #5
	mov	w12, #2097152                   ; =0x200000
	b.eq	LBB0_50
LBB0_24:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_26 Depth 2
                                        ;       Child Loop BB0_28 Depth 3
                                        ;     Child Loop BB0_32 Depth 2
                                        ;       Child Loop BB0_34 Depth 3
                                        ;       Child Loop BB0_38 Depth 3
                                        ;     Child Loop BB0_43 Depth 2
                                        ;       Child Loop BB0_46 Depth 3
                                        ;       Child Loop BB0_49 Depth 3
	mov	x8, #0                          ; =0x0
	mov	x27, #0                         ; =0x0
Lloh44:
	adrp	x9, _KS_GRID@PAGE
Lloh45:
	add	x9, x9, _KS_GRID@PAGEOFF
	ldr	w26, [x9, x23, lsl #2]
Lloh46:
	adrp	x9, _perm@PAGE
Lloh47:
	ldr	x9, [x9, _perm@PAGEOFF]
	sdiv	w20, w12, w26
	b	LBB0_26
LBB0_25:                                ;   in Loop: Header=BB0_26 Depth=2
	add	x8, x8, #1
	cmp	x8, x26
	b.eq	LBB0_29
LBB0_26:                                ;   Parent Loop BB0_24 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB0_28 Depth 3
	cmp	w20, #1
	b.lt	LBB0_25
; %bb.27:                               ;   in Loop: Header=BB0_26 Depth=2
	ldr	w10, [x19, x8, lsl #2]
	mov	x11, x20
LBB0_28:                                ;   Parent Loop BB0_24 Depth=1
                                        ;     Parent Loop BB0_26 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldr	w10, [x9, w10, sxtw #2]
	add	x27, x27, x10
	subs	w11, w11, #1
	b.ne	LBB0_28
	b	LBB0_25
LBB0_29:                                ;   in Loop: Header=BB0_24 Depth=1
	stp	x12, x27, [sp, #8]
	str	x26, [sp]
Lloh48:
	adrp	x0, l_.str.6@PAGE
Lloh49:
	add	x0, x0, l_.str.6@PAGEOFF
	bl	_printf
	lsl	x22, x26, #2
	add	x0, sp, #112
	mov	x1, x19
	mov	x2, x22
	bl	_memcpy
	cmp	w20, #1
	b.lt	LBB0_39
; %bb.30:                               ;   in Loop: Header=BB0_24 Depth=1
	mov	x8, #0                          ; =0x0
Lloh50:
	adrp	x9, _perm@PAGE
Lloh51:
	ldr	x9, [x9, _perm@PAGEOFF]
	and	x10, x26, #0xfffffffe
	mov	x11, x20
	b	LBB0_32
LBB0_31:                                ;   in Loop: Header=BB0_32 Depth=2
	subs	w11, w11, #1
	b.le	LBB0_40
LBB0_32:                                ;   Parent Loop BB0_24 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB0_34 Depth 3
                                        ;       Child Loop BB0_38 Depth 3
	cbz	x23, LBB0_36
; %bb.33:                               ;   in Loop: Header=BB0_32 Depth=2
	mov	x12, #0                         ; =0x0
	mov	x13, x10
	mov	x14, x25
LBB0_34:                                ;   Parent Loop BB0_24 Depth=1
                                        ;     Parent Loop BB0_32 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldpsw	x15, x16, [x14, #-4]
	ldr	w15, [x9, x15, lsl #2]
	ldr	w16, [x9, x16, lsl #2]
	stp	w15, w16, [x14, #-4]
	add	x8, x8, x15
	add	x12, x12, x16
	add	x14, x14, #8
	subs	x13, x13, #2
	b.ne	LBB0_34
; %bb.35:                               ;   in Loop: Header=BB0_32 Depth=2
	add	x8, x12, x8
	mov	x13, x10
	cmp	x10, x26
	b.eq	LBB0_31
	b	LBB0_37
LBB0_36:                                ;   in Loop: Header=BB0_32 Depth=2
	mov	x13, #0                         ; =0x0
LBB0_37:                                ;   in Loop: Header=BB0_32 Depth=2
	sub	x12, x26, x13
	add	x13, x24, x13, lsl #2
LBB0_38:                                ;   Parent Loop BB0_24 Depth=1
                                        ;     Parent Loop BB0_32 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldrsw	x14, [x13]
	ldr	w14, [x9, x14, lsl #2]
	str	w14, [x13], #4
	add	x8, x8, x14
	subs	x12, x12, #1
	b.ne	LBB0_38
	b	LBB0_31
LBB0_39:                                ;   in Loop: Header=BB0_24 Depth=1
	mov	x8, #0                          ; =0x0
LBB0_40:                                ;   in Loop: Header=BB0_24 Depth=1
	cmp	x8, x27
Lloh52:
	adrp	x9, l_.str.10@PAGE
Lloh53:
	add	x9, x9, l_.str.10@PAGEOFF
Lloh54:
	adrp	x10, l_.str.11@PAGE
Lloh55:
	add	x10, x10, l_.str.11@PAGEOFF
	csel	x9, x10, x9, ne
	stp	x8, x9, [sp, #16]
	cinc	w21, w21, ne
Lloh56:
	adrp	x8, l_.str.9@PAGE
Lloh57:
	add	x8, x8, l_.str.9@PAGEOFF
	stp	x26, x8, [sp]
Lloh58:
	adrp	x0, l_.str.7@PAGE
Lloh59:
	add	x0, x0, l_.str.7@PAGEOFF
	bl	_printf
	add	x0, sp, #112
	mov	x1, x19
	mov	x2, x22
	bl	_memcpy
	cmp	w20, #1
	b.lt	LBB0_22
; %bb.41:                               ;   in Loop: Header=BB0_24 Depth=1
	mov	x12, #0                         ; =0x0
Lloh60:
	adrp	x8, _perm@PAGE
Lloh61:
	ldr	x8, [x8, _perm@PAGEOFF]
	sub	x9, x26, #1
	mov	x10, #-6148914691236517206      ; =0xaaaaaaaaaaaaaaaa
	movk	x10, #43691
	umulh	x10, x9, x10
	lsr	x10, x10, #2
	mov	w11, #6                         ; =0x6
	msub	x10, x10, x11, x9
	add	x9, x10, #1
	cmp	x9, #6
	csinc	x10, xzr, x10, eq
	sub	x11, x10, x26
	b	LBB0_43
LBB0_42:                                ;   in Loop: Header=BB0_43 Depth=2
	subs	w20, w20, #1
	b.le	LBB0_23
LBB0_43:                                ;   Parent Loop BB0_24 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB0_46 Depth 3
                                        ;       Child Loop BB0_49 Depth 3
	cmp	w26, #6
	b.hs	LBB0_45
; %bb.44:                               ;   in Loop: Header=BB0_43 Depth=2
	mov	x13, #0                         ; =0x0
	cmp	x9, #6
	b.eq	LBB0_42
	b	LBB0_48
LBB0_45:                                ;   in Loop: Header=BB0_43 Depth=2
	mov	x13, #0                         ; =0x0
	mov	x14, x28
LBB0_46:                                ;   Parent Loop BB0_24 Depth=1
                                        ;     Parent Loop BB0_43 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldursw	x15, [x14, #-12]
	ldr	w15, [x8, x15, lsl #2]
	sxtw	x16, w15
	lsl	x16, x16, #2
	prfm	pldl1keep, [x8, x16]
	stur	w15, [x14, #-12]
	add	x12, x12, x15
	ldursw	x15, [x14, #-8]
	ldr	w15, [x8, x15, lsl #2]
	sxtw	x16, w15
	lsl	x16, x16, #2
	prfm	pldl1keep, [x8, x16]
	stur	w15, [x14, #-8]
	ldursw	x16, [x14, #-4]
	ldr	w16, [x8, x16, lsl #2]
	sxtw	x17, w16
	lsl	x17, x17, #2
	prfm	pldl1keep, [x8, x17]
	stur	w16, [x14, #-4]
	ldrsw	x17, [x14]
	ldr	w17, [x8, x17, lsl #2]
	sxtw	x0, w17
	lsl	x0, x0, #2
	prfm	pldl1keep, [x8, x0]
	str	w17, [x14]
	ldrsw	x0, [x14, #4]
	ldr	w0, [x8, x0, lsl #2]
	add	x15, x15, x16
	add	x12, x12, x15
	sxtw	x15, w0
	lsl	x15, x15, #2
	prfm	pldl1keep, [x8, x15]
	str	w0, [x14, #4]
	ldrsw	x15, [x14, #8]
	ldr	w15, [x8, x15, lsl #2]
	sxtw	x16, w15
	lsl	x16, x16, #2
	prfm	pldl1keep, [x8, x16]
	str	w15, [x14, #8]
	add	x16, x17, x0
	add	x15, x16, x15
	add	x12, x12, x15
	sub	x13, x13, #6
	add	x14, x14, #24
	cmp	x11, x13
	b.ne	LBB0_46
; %bb.47:                               ;   in Loop: Header=BB0_43 Depth=2
	neg	x13, x13
	cmp	x9, #6
	b.eq	LBB0_42
LBB0_48:                                ;   in Loop: Header=BB0_43 Depth=2
	add	x13, x24, x13, lsl #2
	mov	x14, x10
LBB0_49:                                ;   Parent Loop BB0_24 Depth=1
                                        ;     Parent Loop BB0_43 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldrsw	x15, [x13]
	ldr	w15, [x8, x15, lsl #2]
	sxtw	x16, w15
	lsl	x16, x16, #2
	prfm	pldl1keep, [x8, x16]
	str	w15, [x13], #4
	add	x12, x12, x15
	subs	x14, x14, #1
	b.ne	LBB0_49
	b	LBB0_42
LBB0_50:
	cmp	w21, #0
	cset	w19, ne
Lloh62:
	adrp	x8, l_.str.13@PAGE
Lloh63:
	add	x8, x8, l_.str.13@PAGEOFF
Lloh64:
	adrp	x9, l_.str.14@PAGE
Lloh65:
	add	x9, x9, l_.str.14@PAGEOFF
	csel	x0, x9, x8, ne
	bl	_puts
	mov	x0, x19
	b	LBB0_17
LBB0_51:
	cmp	w19, #6
	b.ne	LBB0_69
; %bb.52:
	ldr	x0, [x22, #16]
	bl	_atoi
	mov	x19, x0
	ldr	x0, [x22, #24]
	ldrb	w8, [x0]
	cmp	w8, #111
	b.ne	LBB0_55
; %bb.53:
	ldrb	w8, [x0, #1]
	cmp	w8, #110
	b.ne	LBB0_55
; %bb.54:
	ldrb	w8, [x0, #2]
	cbz	w8, LBB0_125
LBB0_55:
Lloh66:
	adrp	x1, l_.str.9@PAGE
Lloh67:
	add	x1, x1, l_.str.9@PAGEOFF
	bl	_strcmp
	cmp	w0, #0
	csetm	w8, ne
LBB0_56:
	str	w8, [sp, #100]                  ; 4-byte Folded Spill
	ldr	x0, [x22, #32]
	bl	_atoi
                                        ; kill: def $w0 killed $w0 def $x0
	str	x0, [sp, #104]                  ; 8-byte Folded Spill
	ldr	x0, [x22, #40]
	mov	x1, #0                          ; =0x0
	mov	w2, #10                         ; =0xa
	bl	_strtoull
	str	x0, [sp, #88]                   ; 8-byte Folded Spill
	cmp	w19, #32
	b.hi	LBB0_70
; %bb.57:
	mov	w28, w19
	mov	w8, #1                          ; =0x1
	lsl	x8, x8, x28
	mov	x9, #274                        ; =0x112
	movk	x9, #1, lsl #16
	movk	x9, #1, lsl #32
	tst	x8, x9
	b.eq	LBB0_70
; %bb.58:
	ldr	w8, [sp, #100]                  ; 4-byte Folded Reload
	tbnz	w8, #31, LBB0_70
; %bb.59:
	ldr	x8, [sp, #104]                  ; 8-byte Folded Reload
	cmp	w8, #0
	b.le	LBB0_70
; %bb.60:
Lloh68:
	adrp	x8, l_.str.9@PAGE
Lloh69:
	add	x8, x8, l_.str.9@PAGEOFF
	mov	w9, #2097152                    ; =0x200000
Lloh70:
	adrp	x10, l_.str.8@PAGE
Lloh71:
	add	x10, x10, l_.str.8@PAGEOFF
	ldr	w22, [sp, #100]                 ; 4-byte Folded Reload
	cmp	w22, #0
	csel	x8, x8, x10, eq
	udiv	w23, w9, w19
	ldr	x10, [sp, #88]                  ; 8-byte Folded Reload
	stp	x21, x10, [sp, #32]
	ldr	x10, [sp, #104]                 ; 8-byte Folded Reload
                                        ; kill: def $w10 killed $w10 killed $x10 def $x10
	stp	x10, x9, [sp, #16]
	mov	x21, x19
	stp	x21, x8, [sp]
Lloh72:
	adrp	x0, l_.str.18@PAGE
Lloh73:
	add	x0, x0, l_.str.18@PAGEOFF
	bl	_printf
Lloh74:
	adrp	x8, _perm@PAGE
Lloh75:
	ldr	x20, [x8, _perm@PAGEOFF]
	ubfiz	x2, x21, #2, #32
Lloh76:
	adrp	x1, _start@PAGE
Lloh77:
	add	x1, x1, _start@PAGEOFF
	add	x21, sp, #112
	add	x0, sp, #112
	str	x2, [sp, #80]                   ; 8-byte Folded Spill
	bl	_memcpy
	cbz	w22, LBB0_71
; %bb.61:
	and	x8, x28, #0xfffffffe
	add	x9, x21, #4
	mov	x10, x23
	b	LBB0_63
LBB0_62:                                ;   in Loop: Header=BB0_63 Depth=1
	subs	w10, w10, #1
	b.le	LBB0_80
LBB0_63:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_66 Depth 2
	cmp	w19, #1
	b.ne	LBB0_65
; %bb.64:                               ;   in Loop: Header=BB0_63 Depth=1
	mov	x11, #0                         ; =0x0
	b	LBB0_67
LBB0_65:                                ;   in Loop: Header=BB0_63 Depth=1
	mov	x11, #0                         ; =0x0
	mov	x12, x9
LBB0_66:                                ;   Parent Loop BB0_63 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldursw	x13, [x12, #-4]
	ldrsw	x13, [x20, x13, lsl #2]
	lsl	x14, x13, #2
	prfm	pldl1keep, [x20, x14]
	stur	w13, [x12, #-4]
	ldrsw	x13, [x12]
	ldrsw	x13, [x20, x13, lsl #2]
	lsl	x14, x13, #2
	prfm	pldl1keep, [x20, x14]
	str	w13, [x12], #8
	add	x11, x11, #2
	cmp	x8, x11
	b.ne	LBB0_66
LBB0_67:                                ;   in Loop: Header=BB0_63 Depth=1
	tbz	w28, #0, LBB0_62
; %bb.68:                               ;   in Loop: Header=BB0_63 Depth=1
	ldrsw	x12, [x21, x11, lsl #2]
	ldrsw	x12, [x20, x12, lsl #2]
	lsl	x13, x12, #2
	prfm	pldl1keep, [x20, x13]
	str	w12, [x21, x11, lsl #2]
	b	LBB0_62
LBB0_69:
Lloh78:
	adrp	x8, ___stderrp@GOTPAGE
Lloh79:
	ldr	x8, [x8, ___stderrp@GOTPAGEOFF]
Lloh80:
	ldr	x3, [x8]
Lloh81:
	adrp	x0, l_.str.16@PAGE
Lloh82:
	add	x0, x0, l_.str.16@PAGEOFF
	mov	w1, #39                         ; =0x27
	b	LBB0_11
LBB0_70:
Lloh83:
	adrp	x8, ___stderrp@GOTPAGE
Lloh84:
	ldr	x8, [x8, ___stderrp@GOTPAGEOFF]
Lloh85:
	ldr	x0, [x8]
	ldr	x8, [x22, #24]
	ldr	x9, [sp, #104]                  ; 8-byte Folded Reload
	stp	x8, x9, [sp, #8]
	str	x19, [sp]
Lloh86:
	adrp	x1, l_.str.17@PAGE
Lloh87:
	add	x1, x1, l_.str.17@PAGEOFF
	b	LBB0_15
LBB0_71:
	and	x8, x28, #0xfffffffc
	add	x9, x21, #8
	mov	x10, x23
	b	LBB0_73
LBB0_72:                                ;   in Loop: Header=BB0_73 Depth=1
	subs	w10, w10, #1
	b.le	LBB0_80
LBB0_73:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_76 Depth 2
                                        ;     Child Loop BB0_79 Depth 2
	cmp	w19, #4
	b.hs	LBB0_75
; %bb.74:                               ;   in Loop: Header=BB0_73 Depth=1
	mov	x12, #0                         ; =0x0
	b	LBB0_78
LBB0_75:                                ;   in Loop: Header=BB0_73 Depth=1
	mov	x11, x8
	mov	x12, x9
LBB0_76:                                ;   Parent Loop BB0_73 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldpsw	x13, x14, [x12, #-8]
	ldpsw	x15, x16, [x12]
	ldr	w13, [x20, x13, lsl #2]
	ldr	w14, [x20, x14, lsl #2]
	ldr	w15, [x20, x15, lsl #2]
	ldr	w16, [x20, x16, lsl #2]
	stp	w13, w14, [x12, #-8]
	stp	w15, w16, [x12], #16
	subs	x11, x11, #4
	b.ne	LBB0_76
; %bb.77:                               ;   in Loop: Header=BB0_73 Depth=1
	mov	x12, x8
	cmp	x8, x28
	b.eq	LBB0_72
LBB0_78:                                ;   in Loop: Header=BB0_73 Depth=1
	sub	x11, x28, x12
	add	x12, x21, x12, lsl #2
LBB0_79:                                ;   Parent Loop BB0_73 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldrsw	x13, [x12]
	ldr	w13, [x20, x13, lsl #2]
	str	w13, [x12], #4
	subs	x11, x11, #1
	b.ne	LBB0_79
	b	LBB0_72
LBB0_80:
Lloh88:
	adrp	x1, _start@PAGE
Lloh89:
	add	x1, x1, _start@PAGEOFF
	add	x21, sp, #112
	add	x0, sp, #112
	ldr	x2, [sp, #80]                   ; 8-byte Folded Reload
	bl	_memcpy
	ldr	w8, [sp, #100]                  ; 4-byte Folded Reload
	cbz	w8, LBB0_89
; %bb.81:
	and	x8, x28, #0xfffffffe
	add	x9, x21, #4
	mov	x10, x23
	b	LBB0_83
LBB0_82:                                ;   in Loop: Header=BB0_83 Depth=1
	subs	w10, w10, #1
	b.le	LBB0_98
LBB0_83:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_86 Depth 2
	cmp	w19, #1
	b.ne	LBB0_85
; %bb.84:                               ;   in Loop: Header=BB0_83 Depth=1
	mov	x11, #0                         ; =0x0
	b	LBB0_87
LBB0_85:                                ;   in Loop: Header=BB0_83 Depth=1
	mov	x11, #0                         ; =0x0
	mov	x12, x9
LBB0_86:                                ;   Parent Loop BB0_83 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldursw	x13, [x12, #-4]
	ldrsw	x13, [x20, x13, lsl #2]
	lsl	x14, x13, #2
	prfm	pldl1keep, [x20, x14]
	stur	w13, [x12, #-4]
	ldrsw	x13, [x12]
	ldrsw	x13, [x20, x13, lsl #2]
	lsl	x14, x13, #2
	prfm	pldl1keep, [x20, x14]
	str	w13, [x12], #8
	add	x11, x11, #2
	cmp	x8, x11
	b.ne	LBB0_86
LBB0_87:                                ;   in Loop: Header=BB0_83 Depth=1
	tbz	w28, #0, LBB0_82
; %bb.88:                               ;   in Loop: Header=BB0_83 Depth=1
	ldrsw	x12, [x21, x11, lsl #2]
	ldrsw	x12, [x20, x12, lsl #2]
	lsl	x13, x12, #2
	prfm	pldl1keep, [x20, x13]
	str	w12, [x21, x11, lsl #2]
	b	LBB0_82
LBB0_89:
	and	x8, x28, #0xfffffffc
	add	x9, x21, #8
	mov	x10, x23
	b	LBB0_91
LBB0_90:                                ;   in Loop: Header=BB0_91 Depth=1
	subs	w10, w10, #1
	b.le	LBB0_98
LBB0_91:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_94 Depth 2
                                        ;     Child Loop BB0_97 Depth 2
	cmp	w19, #4
	b.hs	LBB0_93
; %bb.92:                               ;   in Loop: Header=BB0_91 Depth=1
	mov	x12, #0                         ; =0x0
	b	LBB0_96
LBB0_93:                                ;   in Loop: Header=BB0_91 Depth=1
	mov	x11, x8
	mov	x12, x9
LBB0_94:                                ;   Parent Loop BB0_91 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldpsw	x13, x14, [x12, #-8]
	ldpsw	x15, x16, [x12]
	ldr	w13, [x20, x13, lsl #2]
	ldr	w14, [x20, x14, lsl #2]
	ldr	w15, [x20, x15, lsl #2]
	ldr	w16, [x20, x16, lsl #2]
	stp	w13, w14, [x12, #-8]
	stp	w15, w16, [x12], #16
	subs	x11, x11, #4
	b.ne	LBB0_94
; %bb.95:                               ;   in Loop: Header=BB0_91 Depth=1
	mov	x12, x8
	cmp	x8, x28
	b.eq	LBB0_90
LBB0_96:                                ;   in Loop: Header=BB0_91 Depth=1
	sub	x11, x28, x12
	add	x12, x21, x12, lsl #2
LBB0_97:                                ;   Parent Loop BB0_91 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldrsw	x13, [x12]
	ldr	w13, [x20, x13, lsl #2]
	str	w13, [x12], #4
	subs	x11, x11, #1
	b.ne	LBB0_97
	b	LBB0_90
LBB0_98:
	str	w23, [sp, #76]                  ; 4-byte Folded Spill
	mov	w26, #0                         ; =0x0
	sub	x8, x28, #1
	mov	x9, #-6148914691236517206       ; =0xaaaaaaaaaaaaaaaa
	movk	x9, #43691
	umulh	x9, x8, x9
	lsr	x9, x9, #2
	mov	w10, #6                         ; =0x6
	msub	x8, x9, x10, x8
	add	x23, x8, #1
	cmp	x23, #6
	csinc	x24, xzr, x8, eq
	and	x25, x28, #0xfffffffe
	sub	x21, x24, x28
	add	x22, sp, #112
	add	x20, x22, #12
	add	x8, x22, #4
	str	x8, [sp, #64]                   ; 8-byte Folded Spill
	mov	w9, #1                          ; =0x1
	mov	x8, #225833675390976            ; =0xcd6500000000
	movk	x8, #16845, lsl #48
	fmov	d8, x8
	mov	x8, #4512606826625236992        ; =0x3ea0000000000000
	fmov	d9, x8
LBB0_99:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_100 Depth 2
                                        ;       Child Loop BB0_103 Depth 3
                                        ;         Child Loop BB0_106 Depth 4
                                        ;         Child Loop BB0_109 Depth 4
                                        ;       Child Loop BB0_112 Depth 3
                                        ;         Child Loop BB0_115 Depth 4
                                        ;         Child Loop BB0_118 Depth 4
	str	w9, [sp, #60]                   ; 4-byte Folded Spill
LBB0_100:                               ;   Parent Loop BB0_99 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB0_103 Depth 3
                                        ;         Child Loop BB0_106 Depth 4
                                        ;         Child Loop BB0_109 Depth 4
                                        ;       Child Loop BB0_112 Depth 3
                                        ;         Child Loop BB0_115 Depth 4
                                        ;         Child Loop BB0_118 Depth 4
	add	x1, sp, #112
	mov	w0, #12                         ; =0xc
	bl	_clock_gettime
	ldp	d10, d11, [sp, #112]
	add	x1, sp, #112
	mov	w0, #6                          ; =0x6
	bl	_clock_gettime
	ldp	d12, d13, [sp, #112]
	add	x0, sp, #112
Lloh90:
	adrp	x1, _start@PAGE
Lloh91:
	add	x1, x1, _start@PAGEOFF
	ldr	x2, [sp, #80]                   ; 8-byte Folded Reload
	bl	_memcpy
Lloh92:
	adrp	x8, _perm@PAGE
Lloh93:
	ldr	x8, [x8, _perm@PAGEOFF]
	ldr	w9, [sp, #100]                  ; 4-byte Folded Reload
	cbz	w9, LBB0_110
; %bb.101:                              ;   in Loop: Header=BB0_100 Depth=2
	mov	x27, #0                         ; =0x0
	ldr	w9, [sp, #76]                   ; 4-byte Folded Reload
	b	LBB0_103
LBB0_102:                               ;   in Loop: Header=BB0_103 Depth=3
	subs	w9, w9, #1
	b.le	LBB0_119
LBB0_103:                               ;   Parent Loop BB0_99 Depth=1
                                        ;     Parent Loop BB0_100 Depth=2
                                        ; =>    This Loop Header: Depth=3
                                        ;         Child Loop BB0_106 Depth 4
                                        ;         Child Loop BB0_109 Depth 4
	cmp	w19, #6
	b.hs	LBB0_105
; %bb.104:                              ;   in Loop: Header=BB0_103 Depth=3
	mov	x10, #0                         ; =0x0
	cmp	x23, #6
	b.eq	LBB0_102
	b	LBB0_108
LBB0_105:                               ;   in Loop: Header=BB0_103 Depth=3
	mov	x10, #0                         ; =0x0
	mov	x11, x20
LBB0_106:                               ;   Parent Loop BB0_99 Depth=1
                                        ;     Parent Loop BB0_100 Depth=2
                                        ;       Parent Loop BB0_103 Depth=3
                                        ; =>      This Inner Loop Header: Depth=4
	ldursw	x12, [x11, #-12]
	ldr	w12, [x8, x12, lsl #2]
	sxtw	x13, w12
	lsl	x13, x13, #2
	prfm	pldl1keep, [x8, x13]
	stur	w12, [x11, #-12]
	add	x12, x27, x12
	ldursw	x13, [x11, #-8]
	ldr	w13, [x8, x13, lsl #2]
	sxtw	x14, w13
	lsl	x14, x14, #2
	prfm	pldl1keep, [x8, x14]
	stur	w13, [x11, #-8]
	ldursw	x14, [x11, #-4]
	ldr	w14, [x8, x14, lsl #2]
	sxtw	x15, w14
	lsl	x15, x15, #2
	prfm	pldl1keep, [x8, x15]
	stur	w14, [x11, #-4]
	ldrsw	x15, [x11]
	ldr	w15, [x8, x15, lsl #2]
	sxtw	x16, w15
	lsl	x16, x16, #2
	prfm	pldl1keep, [x8, x16]
	str	w15, [x11]
	ldrsw	x16, [x11, #4]
	ldr	w16, [x8, x16, lsl #2]
	add	x13, x13, x14
	add	x12, x12, x13
	sxtw	x13, w16
	lsl	x13, x13, #2
	prfm	pldl1keep, [x8, x13]
	str	w16, [x11, #4]
	ldrsw	x13, [x11, #8]
	ldr	w13, [x8, x13, lsl #2]
	sxtw	x14, w13
	lsl	x14, x14, #2
	prfm	pldl1keep, [x8, x14]
	str	w13, [x11, #8]
	add	x14, x15, x16
	add	x13, x14, x13
	add	x27, x12, x13
	sub	x10, x10, #6
	add	x11, x11, #24
	cmp	x21, x10
	b.ne	LBB0_106
; %bb.107:                              ;   in Loop: Header=BB0_103 Depth=3
	neg	x10, x10
	cmp	x23, #6
	b.eq	LBB0_102
LBB0_108:                               ;   in Loop: Header=BB0_103 Depth=3
	add	x10, x22, x10, lsl #2
	mov	x11, x24
LBB0_109:                               ;   Parent Loop BB0_99 Depth=1
                                        ;     Parent Loop BB0_100 Depth=2
                                        ;       Parent Loop BB0_103 Depth=3
                                        ; =>      This Inner Loop Header: Depth=4
	ldrsw	x12, [x10]
	ldr	w12, [x8, x12, lsl #2]
	sxtw	x13, w12
	lsl	x13, x13, #2
	prfm	pldl1keep, [x8, x13]
	str	w12, [x10], #4
	add	x27, x27, x12
	subs	x11, x11, #1
	b.ne	LBB0_109
	b	LBB0_102
LBB0_110:                               ;   in Loop: Header=BB0_100 Depth=2
	mov	x27, #0                         ; =0x0
	ldr	w9, [sp, #76]                   ; 4-byte Folded Reload
	ldr	x15, [sp, #64]                  ; 8-byte Folded Reload
	b	LBB0_112
LBB0_111:                               ;   in Loop: Header=BB0_112 Depth=3
	subs	w9, w9, #1
	b.le	LBB0_119
LBB0_112:                               ;   Parent Loop BB0_99 Depth=1
                                        ;     Parent Loop BB0_100 Depth=2
                                        ; =>    This Loop Header: Depth=3
                                        ;         Child Loop BB0_115 Depth 4
                                        ;         Child Loop BB0_118 Depth 4
	cmp	w19, #2
	b.hs	LBB0_114
; %bb.113:                              ;   in Loop: Header=BB0_112 Depth=3
	mov	x11, #0                         ; =0x0
	b	LBB0_117
LBB0_114:                               ;   in Loop: Header=BB0_112 Depth=3
	mov	x10, #0                         ; =0x0
	mov	x11, x25
	mov	x12, x15
LBB0_115:                               ;   Parent Loop BB0_99 Depth=1
                                        ;     Parent Loop BB0_100 Depth=2
                                        ;       Parent Loop BB0_112 Depth=3
                                        ; =>      This Inner Loop Header: Depth=4
	ldpsw	x13, x14, [x12, #-4]
	ldr	w13, [x8, x13, lsl #2]
	ldr	w14, [x8, x14, lsl #2]
	stp	w13, w14, [x12, #-4]
	add	x27, x27, x13
	add	x10, x10, x14
	add	x12, x12, #8
	subs	x11, x11, #2
	b.ne	LBB0_115
; %bb.116:                              ;   in Loop: Header=BB0_112 Depth=3
	add	x27, x10, x27
	mov	x11, x25
	cmp	x25, x28
	b.eq	LBB0_111
LBB0_117:                               ;   in Loop: Header=BB0_112 Depth=3
	sub	x10, x28, x11
	add	x11, x22, x11, lsl #2
LBB0_118:                               ;   Parent Loop BB0_99 Depth=1
                                        ;     Parent Loop BB0_100 Depth=2
                                        ;       Parent Loop BB0_112 Depth=3
                                        ; =>      This Inner Loop Header: Depth=4
	ldrsw	x12, [x11]
	ldr	w12, [x8, x12, lsl #2]
	str	w12, [x11], #4
	add	x27, x27, x12
	subs	x10, x10, #1
	b.ne	LBB0_118
	b	LBB0_111
LBB0_119:                               ;   in Loop: Header=BB0_100 Depth=2
	scvtf	d0, d10
	scvtf	d1, d11
	fmadd	d10, d0, d8, d1
	scvtf	d0, d12
	scvtf	d1, d13
	fmadd	d11, d0, d8, d1
	add	x1, sp, #112
	mov	w0, #6                          ; =0x6
	bl	_clock_gettime
	ldp	d0, d1, [sp, #112]
	scvtf	d0, d0
	scvtf	d1, d1
	fmadd	d12, d0, d8, d1
	add	x1, sp, #112
	mov	w0, #12                         ; =0xc
	bl	_clock_gettime
	ldp	d0, d1, [sp, #112]
	scvtf	d0, d0
	scvtf	d1, d1
	fmadd	d0, d0, d8, d1
	fsub	d0, d0, d10
	fmul	d0, d0, d9
	fsub	d1, d12, d11
	fmul	d1, d1, d9
	str	x27, [sp, #24]
	str	x26, [sp]
	stp	d0, d1, [sp, #8]
Lloh94:
	adrp	x0, l_.str.19@PAGE
Lloh95:
	add	x0, x0, l_.str.19@PAGEOFF
	bl	_printf
	ldr	x8, [sp, #88]                   ; 8-byte Folded Reload
	cmp	x27, x8
	b.ne	LBB0_121
; %bb.120:                              ;   in Loop: Header=BB0_100 Depth=2
	add	w26, w26, #1
	ldr	x8, [sp, #104]                  ; 8-byte Folded Reload
	cmp	w26, w8
	b.ne	LBB0_100
	b	LBB0_122
LBB0_121:                               ;   in Loop: Header=BB0_99 Depth=1
Lloh96:
	adrp	x8, ___stderrp@GOTPAGE
Lloh97:
	ldr	x8, [x8, ___stderrp@GOTPAGEOFF]
Lloh98:
	ldr	x0, [x8]
	ldr	x8, [sp, #88]                   ; 8-byte Folded Reload
	stp	x27, x8, [sp, #8]
	mov	x8, x26
	str	x8, [sp]
Lloh99:
	adrp	x1, l_.str.20@PAGE
Lloh100:
	add	x1, x1, l_.str.20@PAGEOFF
	bl	_fprintf
	mov	w9, #0                          ; =0x0
	add	w26, w26, #1
	ldr	x8, [sp, #104]                  ; 8-byte Folded Reload
	cmp	w26, w8
	b.ne	LBB0_99
	b	LBB0_124
LBB0_122:
	ldr	w8, [sp, #60]                   ; 4-byte Folded Reload
	tbz	w8, #0, LBB0_124
; %bb.123:
	ldr	x8, [sp, #104]                  ; 8-byte Folded Reload
                                        ; kill: def $w8 killed $w8 killed $x8 def $x8
	str	x8, [sp]
Lloh101:
	adrp	x0, l_.str.22@PAGE
Lloh102:
	add	x0, x0, l_.str.22@PAGEOFF
	bl	_printf
	mov	w0, #0                          ; =0x0
	b	LBB0_17
LBB0_124:
Lloh103:
	adrp	x0, l_str@PAGE
Lloh104:
	add	x0, x0, l_str@PAGEOFF
	bl	_puts
	mov	w0, #2                          ; =0x2
	b	LBB0_17
LBB0_125:
	mov	w8, #1                          ; =0x1
	b	LBB0_56
LBB0_126:
	bl	_main.cold.1
LBB0_127:
	bl	___stack_chk_fail
	.loh AdrpLdrGotLdr	Lloh0, Lloh1, Lloh2
	.loh AdrpLdr	Lloh3, Lloh4
	.loh AdrpAdd	Lloh5, Lloh6
	.loh AdrpAdd	Lloh10, Lloh11
	.loh AdrpLdrGotLdr	Lloh7, Lloh8, Lloh9
	.loh AdrpAdd	Lloh12, Lloh13
	.loh AdrpAdd	Lloh14, Lloh15
	.loh AdrpAdd	Lloh19, Lloh20
	.loh AdrpLdrGotLdr	Lloh16, Lloh17, Lloh18
	.loh AdrpLdrGotLdr	Lloh21, Lloh22, Lloh23
	.loh AdrpLdr	Lloh26, Lloh27
	.loh AdrpAdd	Lloh24, Lloh25
	.loh AdrpAdd	Lloh34, Lloh35
	.loh AdrpAdd	Lloh32, Lloh33
	.loh AdrpAdd	Lloh30, Lloh31
	.loh AdrpAdd	Lloh28, Lloh29
	.loh AdrpAdd	Lloh42, Lloh43
	.loh AdrpAdd	Lloh40, Lloh41
	.loh AdrpAdd	Lloh38, Lloh39
	.loh AdrpAdd	Lloh36, Lloh37
	.loh AdrpLdr	Lloh46, Lloh47
	.loh AdrpAdd	Lloh44, Lloh45
	.loh AdrpAdd	Lloh48, Lloh49
	.loh AdrpLdr	Lloh50, Lloh51
	.loh AdrpAdd	Lloh58, Lloh59
	.loh AdrpAdd	Lloh56, Lloh57
	.loh AdrpAdd	Lloh54, Lloh55
	.loh AdrpAdd	Lloh52, Lloh53
	.loh AdrpLdr	Lloh60, Lloh61
	.loh AdrpAdd	Lloh64, Lloh65
	.loh AdrpAdd	Lloh62, Lloh63
	.loh AdrpAdd	Lloh66, Lloh67
	.loh AdrpAdd	Lloh76, Lloh77
	.loh AdrpLdr	Lloh74, Lloh75
	.loh AdrpAdd	Lloh72, Lloh73
	.loh AdrpAdd	Lloh70, Lloh71
	.loh AdrpAdd	Lloh68, Lloh69
	.loh AdrpAdd	Lloh81, Lloh82
	.loh AdrpLdrGotLdr	Lloh78, Lloh79, Lloh80
	.loh AdrpAdd	Lloh86, Lloh87
	.loh AdrpLdrGotLdr	Lloh83, Lloh84, Lloh85
	.loh AdrpAdd	Lloh88, Lloh89
	.loh AdrpLdr	Lloh92, Lloh93
	.loh AdrpAdd	Lloh90, Lloh91
	.loh AdrpAdd	Lloh94, Lloh95
	.loh AdrpAdd	Lloh99, Lloh100
	.loh AdrpLdrGotLdr	Lloh96, Lloh97, Lloh98
	.loh AdrpAdd	Lloh101, Lloh102
	.loh AdrpAdd	Lloh103, Lloh104
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function main.cold.1
_main.cold.1:                           ; @main.cold.1
	.cfi_startproc
; %bb.0:
	stp	x29, x30, [sp, #-16]!           ; 16-byte Folded Spill
	mov	x29, sp
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
Lloh105:
	adrp	x8, ___stderrp@GOTPAGE
Lloh106:
	ldr	x8, [x8, ___stderrp@GOTPAGEOFF]
Lloh107:
	ldr	x3, [x8]
Lloh108:
	adrp	x0, l_.str.24@PAGE
Lloh109:
	add	x0, x0, l_.str.24@PAGEOFF
	mov	w1, #13                         ; =0xd
	mov	w2, #1                          ; =0x1
	bl	_fwrite
	mov	w0, #1                          ; =0x1
	bl	_exit
	.loh AdrpAdd	Lloh108, Lloh109
	.loh AdrpLdrGotLdr	Lloh105, Lloh106, Lloh107
	.cfi_endproc
                                        ; -- End function
	.section	__TEXT,__cstring,cstring_literals
l_.str:                                 ; @.str
	.asciz	"usage: e_law2x verify | run <k> <off|on> <reps> <expected_sink>\n"

l_.str.1:                               ; @.str.1
	.asciz	"verify"

l_.str.2:                               ; @.str.2
	.asciz	"# e_law2x verify N=%d HOPS=%d checksum=%llu\n"

.zerofill __DATA,__bss,_perm,8,3        ; @perm
l_.str.3:                               ; @.str.3
	.asciz	"cycle_steps=%lld expected=%d %s\n"

l_.str.4:                               ; @.str.4
	.asciz	"PASS"

l_.str.5:                               ; @.str.5
	.asciz	"FAIL"

	.section	__TEXT,__const
	.p2align	2, 0x0                          ; @KS_GRID
_KS_GRID:
	.long	1                               ; 0x1
	.long	4                               ; 0x4
	.long	8                               ; 0x8
	.long	16                              ; 0x10
	.long	32                              ; 0x20

	.section	__TEXT,__cstring,cstring_literals
l_.str.6:                               ; @.str.6
	.asciz	"oracle k=%d hops_total=%d sink=%llu\n"

l_.str.7:                               ; @.str.7
	.asciz	"check k=%d arm=%s sink=%llu %s\n"

l_.str.8:                               ; @.str.8
	.asciz	"on"

l_.str.9:                               ; @.str.9
	.asciz	"off"

l_.str.10:                              ; @.str.10
	.asciz	"OK"

l_.str.11:                              ; @.str.11
	.asciz	"MISMATCH"

l_.str.13:                              ; @.str.13
	.asciz	"VERIFY PASS"

l_.str.14:                              ; @.str.14
	.asciz	"VERIFY FAIL"

l_.str.15:                              ; @.str.15
	.asciz	"run"

l_.str.16:                              ; @.str.16
	.asciz	"run needs: k off|on reps expected_sink\n"

l_.str.17:                              ; @.str.17
	.asciz	"bad args k=%d arm=%s reps=%d\n"

l_.str.18:                              ; @.str.18
	.asciz	"# e_law2x run k=%d arm=%s reps=%d warm=2 hops_total=%d checksum=%llu expected_sink=%llu\n"

l_.str.19:                              ; @.str.19
	.asciz	"rep,%d,%.3f,%.3f,%llu\n"

l_.str.20:                              ; @.str.20
	.asciz	"SINK MISMATCH rep=%d got=%llu want=%llu\n"

l_.str.22:                              ; @.str.22
	.asciz	"sink_ok %d\n"

l_.str.23:                              ; @.str.23
	.asciz	"unknown mode '%s'\n"

l_.str.24:                              ; @.str.24
	.asciz	"FATAL: alloc\n"

.zerofill __DATA,__bss,_start,128,2     ; @start
	.section	__DATA,__data
	.p2align	3, 0x0                          ; @sm_state
_sm_state:
	.quad	-7046029254386353131            ; 0x9e3779b97f4a7c15

	.section	__TEXT,__cstring,cstring_literals
l_str:                                  ; @str
	.asciz	"sink_fail"

.subsections_via_symbols
