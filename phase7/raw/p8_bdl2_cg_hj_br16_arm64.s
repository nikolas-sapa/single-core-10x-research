	.build_version macos, 27, 0	sdk_version 27, 0
	.section	__TEXT,__text,regular,pure_instructions
	.globl	_main                           ; -- Begin function main
	.p2align	2
_main:                                  ; @main
	.cfi_startproc
; %bb.0:
	sub	sp, sp, #128
	stp	d11, d10, [sp, #32]             ; 16-byte Folded Spill
	stp	d9, d8, [sp, #48]               ; 16-byte Folded Spill
	stp	x24, x23, [sp, #64]             ; 16-byte Folded Spill
	stp	x22, x21, [sp, #80]             ; 16-byte Folded Spill
	stp	x20, x19, [sp, #96]             ; 16-byte Folded Spill
	stp	x29, x30, [sp, #112]            ; 16-byte Folded Spill
	add	x29, sp, #112
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	.cfi_offset w21, -40
	.cfi_offset w22, -48
	.cfi_offset w23, -56
	.cfi_offset w24, -64
	.cfi_offset b8, -72
	.cfi_offset b9, -80
	.cfi_offset b10, -88
	.cfi_offset b11, -96
	cmp	w0, #2
	b.gt	LBB0_3
; %bb.1:
Lloh0:
	adrp	x8, ___stderrp@GOTPAGE
Lloh1:
	ldr	x8, [x8, ___stderrp@GOTPAGEOFF]
Lloh2:
	ldr	x0, [x8]
	ldr	x8, [x1]
	str	x8, [sp]
Lloh3:
	adrp	x1, l_.str@PAGE
Lloh4:
	add	x1, x1, l_.str@PAGEOFF
LBB0_2:
	bl	_fprintf
	mov	w0, #2                          ; =0x2
	b	LBB0_22
LBB0_3:                                 ; %.preheader.preheader
	ldp	x19, x0, [x1, #8]
	bl	_atoi
	mov	x20, x0
	mov	w0, #33                         ; =0x21
	mov	w1, #0                          ; =0x0
	bl	_pthread_set_qos_class_self_np
Lloh5:
	adrp	x0, _head@PAGE
Lloh6:
	add	x0, x0, _head@PAGEOFF
	mov	w1, #255                        ; =0xff
	mov	w2, #1048576                    ; =0x100000
	bl	_memset
	mov	w21, #2097152                   ; =0x200000
LBB0_4:                                 ; %.preheader
                                        ; =>This Inner Loop Header: Depth=1
	bl	_xs
                                        ; kill: def $w0 killed $w0 killed $x0
	bl	_insert_key
	subs	w21, w21, #1
	b.ne	LBB0_4
; %bb.5:
	mov	w0, #4194304                    ; =0x400000
	bl	_malloc
	mov	x21, x0
	mov	x22, #0                         ; =0x0
Lloh7:
	adrp	x23, _key@PAGE
Lloh8:
	add	x23, x23, _key@PAGEOFF
	b	LBB0_7
LBB0_6:                                 ;   in Loop: Header=BB0_7 Depth=1
	str	w0, [x21, x22, lsl #2]
	add	x22, x22, #1
	cmp	x22, #256, lsl #12              ; =1048576
	b.eq	LBB0_9
LBB0_7:                                 ; =>This Inner Loop Header: Depth=1
	and	x24, x22, #0x3
	bl	_xs
	cbnz	x24, LBB0_6
; %bb.8:                                ;   in Loop: Header=BB0_7 Depth=1
	and	x8, x0, #0x1fffff
	ldr	w0, [x23, x8, lsl #2]
	b	LBB0_6
LBB0_9:
	bl	_cpu_now
	mov.16b	v8, v0
	bl	_now
	mov.16b	v9, v0
Lloh9:
	adrp	x1, l_.str.1@PAGE
Lloh10:
	add	x1, x1, l_.str.1@PAGEOFF
	mov	x0, x19
	bl	_strcmp
	cbz	w0, LBB0_14
; %bb.10:
Lloh11:
	adrp	x1, l_.str.2@PAGE
Lloh12:
	add	x1, x1, l_.str.2@PAGEOFF
	mov	x0, x19
	bl	_strcmp
	cbz	w0, LBB0_15
; %bb.11:
Lloh13:
	adrp	x1, l_.str.3@PAGE
Lloh14:
	add	x1, x1, l_.str.3@PAGEOFF
	mov	x0, x19
	bl	_strcmp
	cbz	w0, LBB0_16
; %bb.12:
Lloh15:
	adrp	x1, l_.str.4@PAGE
Lloh16:
	add	x1, x1, l_.str.4@PAGEOFF
	mov	x0, x19
	bl	_strcmp
	cbz	w0, LBB0_17
; %bb.13:
Lloh17:
	adrp	x8, ___stderrp@GOTPAGE
Lloh18:
	ldr	x8, [x8, ___stderrp@GOTPAGEOFF]
Lloh19:
	ldr	x0, [x8]
	str	x19, [sp]
Lloh20:
	adrp	x1, l_.str.5@PAGE
Lloh21:
	add	x1, x1, l_.str.5@PAGEOFF
	b	LBB0_2
LBB0_14:
	mov	x0, x21
	bl	_probe_naive
	b	LBB0_19
LBB0_15:
	mov	x0, x21
	bl	_probe_sel
	b	LBB0_19
LBB0_16:
	mov	x0, x21
	mov	w1, #8                          ; =0x8
	b	LBB0_18
LBB0_17:
	mov	x0, x21
	mov	w1, #16                         ; =0x10
LBB0_18:                                ; %vector.ph
	bl	_probe_manual
LBB0_19:                                ; %vector.ph
	bl	_cpu_now
	mov.16b	v10, v0
Lloh22:
	adrp	x21, _out@PAGE+32
Lloh23:
	add	x21, x21, _out@PAGEOFF+32
	mov	w22, #1048576                   ; =0x100000
	bl	_now
	movi.2d	v18, #0000000000000000
	mov.16b	v11, v0
	movi.2d	v0, #0000000000000000
	movi.2d	v2, #0000000000000000
	movi.2d	v3, #0000000000000000
	movi.2d	v4, #0000000000000000
	movi.2d	v1, #0000000000000000
	movi.2d	v6, #0000000000000000
	movi.2d	v5, #0000000000000000
LBB0_20:                                ; %vector.body
                                        ; =>This Inner Loop Header: Depth=1
	ldp	q7, q16, [x21, #-32]
	uaddw2.2d	v0, v0, v7
	uaddw.2d	v18, v18, v7
	ldp	q7, q17, [x21], #64
	uaddw2.2d	v3, v3, v16
	uaddw.2d	v2, v2, v16
	uaddw2.2d	v1, v1, v7
	uaddw.2d	v4, v4, v7
	uaddw2.2d	v5, v5, v17
	uaddw.2d	v6, v6, v17
	subs	x22, x22, #16
	b.ne	LBB0_20
; %bb.21:                               ; %middle.block
	add.2d	v2, v2, v18
	add.2d	v0, v3, v0
	add.2d	v3, v6, v4
	add.2d	v2, v3, v2
	add.2d	v1, v5, v1
	add.2d	v0, v1, v0
	add.2d	v0, v2, v0
	addp.2d	d0, v0
Lloh24:
	adrp	x8, ___stderrp@GOTPAGE
Lloh25:
	ldr	x8, [x8, ___stderrp@GOTPAGEOFF]
Lloh26:
	ldr	x0, [x8]
	str	d0, [sp]
Lloh27:
	adrp	x1, l_.str.6@PAGE
Lloh28:
	add	x1, x1, l_.str.6@PAGEOFF
	bl	_fprintf
	fsub	d0, d10, d8
	mov	x8, #145685290680320            ; =0x848000000000
	movk	x8, #16686, lsl #48
	fmov	d1, x8
	fdiv	d0, d0, d1
	fsub	d2, d11, d9
	fdiv	d1, d2, d1
	stp	d0, d1, [sp, #16]
	stp	x19, x20, [sp]
Lloh29:
	adrp	x0, l_.str.7@PAGE
Lloh30:
	add	x0, x0, l_.str.7@PAGEOFF
	bl	_printf
	mov	w0, #0                          ; =0x0
LBB0_22:
	ldp	x29, x30, [sp, #112]            ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #96]             ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #80]             ; 16-byte Folded Reload
	ldp	x24, x23, [sp, #64]             ; 16-byte Folded Reload
	ldp	d9, d8, [sp, #48]               ; 16-byte Folded Reload
	ldp	d11, d10, [sp, #32]             ; 16-byte Folded Reload
	add	sp, sp, #128
	ret
	.loh AdrpAdd	Lloh3, Lloh4
	.loh AdrpLdrGotLdr	Lloh0, Lloh1, Lloh2
	.loh AdrpAdd	Lloh5, Lloh6
	.loh AdrpAdd	Lloh7, Lloh8
	.loh AdrpAdd	Lloh9, Lloh10
	.loh AdrpAdd	Lloh11, Lloh12
	.loh AdrpAdd	Lloh13, Lloh14
	.loh AdrpAdd	Lloh15, Lloh16
	.loh AdrpAdd	Lloh20, Lloh21
	.loh AdrpLdrGotLdr	Lloh17, Lloh18, Lloh19
	.loh AdrpAdd	Lloh22, Lloh23
	.loh AdrpAdd	Lloh29, Lloh30
	.loh AdrpAdd	Lloh27, Lloh28
	.loh AdrpLdrGotLdr	Lloh24, Lloh25, Lloh26
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function insert_key
_insert_key:                            ; @insert_key
	.cfi_startproc
; %bb.0:
	mov	w8, #31153                      ; =0x79b1
	movk	w8, #3, lsl #16
	mul	w8, w0, w8
	adrp	x9, _used@PAGE
	ldrsw	x10, [x9, _used@PAGEOFF]
Lloh31:
	adrp	x11, _key@PAGE
Lloh32:
	add	x11, x11, _key@PAGEOFF
	str	w0, [x11, x10, lsl #2]
	and	w8, w8, #0x3ffff
Lloh33:
	adrp	x11, _val@PAGE
Lloh34:
	add	x11, x11, _val@PAGEOFF
	mov	w12, #1                         ; =0x1
	str	w12, [x11, x10, lsl #2]
Lloh35:
	adrp	x11, _head@PAGE
Lloh36:
	add	x11, x11, _head@PAGEOFF
	ldr	w12, [x11, w8, uxtw #2]
Lloh37:
	adrp	x13, _nxt@PAGE
Lloh38:
	add	x13, x13, _nxt@PAGEOFF
	str	w12, [x13, x10, lsl #2]
	str	w10, [x11, w8, uxtw #2]
	add	w8, w10, #1
	str	w8, [x9, _used@PAGEOFF]
	ret
	.loh AdrpAdd	Lloh37, Lloh38
	.loh AdrpAdd	Lloh35, Lloh36
	.loh AdrpAdd	Lloh33, Lloh34
	.loh AdrpAdd	Lloh31, Lloh32
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function xs
_xs:                                    ; @xs
	.cfi_startproc
; %bb.0:
	adrp	x8, _rs@PAGE
	ldr	x9, [x8, _rs@PAGEOFF]
	eor	x9, x9, x9, lsl #13
	eor	x9, x9, x9, lsr #7
	eor	x0, x9, x9, lsl #17
	str	x0, [x8, _rs@PAGEOFF]
	ret
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function cpu_now
_cpu_now:                               ; @cpu_now
	.cfi_startproc
; %bb.0:
	sub	sp, sp, #32
	stp	x29, x30, [sp, #16]             ; 16-byte Folded Spill
	add	x29, sp, #16
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	mov	x1, sp
	mov	w0, #12                         ; =0xc
	bl	_clock_gettime
	ldp	d0, d1, [sp]
	scvtf	d0, d0
	scvtf	d1, d1
	mov	x8, #225833675390976            ; =0xcd6500000000
	movk	x8, #16845, lsl #48
	fmov	d2, x8
	fmadd	d0, d0, d2, d1
	ldp	x29, x30, [sp, #16]             ; 16-byte Folded Reload
	add	sp, sp, #32
	ret
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function now
_now:                                   ; @now
	.cfi_startproc
; %bb.0:
	sub	sp, sp, #32
	stp	x29, x30, [sp, #16]             ; 16-byte Folded Spill
	add	x29, sp, #16
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	mov	x1, sp
	mov	w0, #6                          ; =0x6
	bl	_clock_gettime
	ldp	d0, d1, [sp]
	scvtf	d0, d0
	scvtf	d1, d1
	mov	x8, #225833675390976            ; =0xcd6500000000
	movk	x8, #16845, lsl #48
	fmov	d2, x8
	fmadd	d0, d0, d2, d1
	ldp	x29, x30, [sp, #16]             ; 16-byte Folded Reload
	add	sp, sp, #32
	ret
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function probe_naive
_probe_naive:                           ; @probe_naive
	.cfi_startproc
; %bb.0:
	sub	sp, sp, #416
	stp	x28, x27, [sp, #320]            ; 16-byte Folded Spill
	stp	x26, x25, [sp, #336]            ; 16-byte Folded Spill
	stp	x24, x23, [sp, #352]            ; 16-byte Folded Spill
	stp	x22, x21, [sp, #368]            ; 16-byte Folded Spill
	stp	x20, x19, [sp, #384]            ; 16-byte Folded Spill
	stp	x29, x30, [sp, #400]            ; 16-byte Folded Spill
	.cfi_def_cfa_offset 416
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
	str	x0, [sp, #8]                    ; 8-byte Folded Spill
	mov	x11, #0                         ; =0x0
	mov	w8, #16                         ; =0x10
Lloh39:
	adrp	x24, _key@PAGE
Lloh40:
	add	x24, x24, _key@PAGEOFF
Lloh41:
	adrp	x25, _val@PAGE
Lloh42:
	add	x25, x25, _val@PAGEOFF
Lloh43:
	adrp	x23, _nxt@PAGE
Lloh44:
	add	x23, x23, _nxt@PAGEOFF
	b	LBB5_2
LBB5_1:                                 ; %bdl.exit
                                        ;   in Loop: Header=BB5_2 Depth=1
	ldr	x11, [sp, #144]                 ; 8-byte Folded Reload
Lloh45:
	adrp	x8, _out@PAGE
Lloh46:
	add	x8, x8, _out@PAGEOFF
	ldp	w10, w9, [sp, #224]             ; 8-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldr	x9, [sp, #128]                  ; 8-byte Folded Reload
	str	w10, [x8, x9, lsl #2]
	ldr	x9, [sp, #120]                  ; 8-byte Folded Reload
	ldr	w10, [sp, #220]                 ; 4-byte Folded Reload
	str	w10, [x8, x9, lsl #2]
	ldr	x9, [sp, #112]                  ; 8-byte Folded Reload
	ldr	w10, [sp, #216]                 ; 4-byte Folded Reload
	str	w10, [x8, x9, lsl #2]
	ldr	w9, [sp, #272]                  ; 4-byte Folded Reload
	ldr	x10, [sp, #104]                 ; 8-byte Folded Reload
	str	w9, [x8, x10, lsl #2]
	ldr	w9, [sp, #268]                  ; 4-byte Folded Reload
	ldr	x10, [sp, #96]                  ; 8-byte Folded Reload
	str	w9, [x8, x10, lsl #2]
	ldr	w9, [sp, #264]                  ; 4-byte Folded Reload
	ldr	x10, [sp, #88]                  ; 8-byte Folded Reload
	str	w9, [x8, x10, lsl #2]
	ldr	w9, [sp, #260]                  ; 4-byte Folded Reload
	ldr	x10, [sp, #80]                  ; 8-byte Folded Reload
	str	w9, [x8, x10, lsl #2]
	ldr	w9, [sp, #256]                  ; 4-byte Folded Reload
	ldr	x10, [sp, #72]                  ; 8-byte Folded Reload
	str	w9, [x8, x10, lsl #2]
	ldr	w9, [sp, #252]                  ; 4-byte Folded Reload
	ldr	x10, [sp, #64]                  ; 8-byte Folded Reload
	str	w9, [x8, x10, lsl #2]
	ldr	w9, [sp, #248]                  ; 4-byte Folded Reload
	ldr	x10, [sp, #56]                  ; 8-byte Folded Reload
	str	w9, [x8, x10, lsl #2]
	ldr	w9, [sp, #244]                  ; 4-byte Folded Reload
	ldr	x10, [sp, #48]                  ; 8-byte Folded Reload
	str	w9, [x8, x10, lsl #2]
	ldr	w9, [sp, #240]                  ; 4-byte Folded Reload
	ldr	x10, [sp, #40]                  ; 8-byte Folded Reload
	str	w9, [x8, x10, lsl #2]
	ldr	w9, [sp, #236]                  ; 4-byte Folded Reload
	ldr	x10, [sp, #32]                  ; 8-byte Folded Reload
	str	w9, [x8, x10, lsl #2]
	ldr	w9, [sp, #232]                  ; 4-byte Folded Reload
	ldr	x10, [sp, #24]                  ; 8-byte Folded Reload
	str	w9, [x8, x10, lsl #2]
	add	x11, x11, #16
	ldr	w9, [sp, #276]                  ; 4-byte Folded Reload
	ldr	x10, [sp, #16]                  ; 8-byte Folded Reload
	str	w9, [x8, x10, lsl #2]
	ldr	x8, [sp, #136]                  ; 8-byte Folded Reload
	mov	w9, #65521                      ; =0xfff1
	movk	w9, #15, lsl #16
	cmp	x8, x9
	add	x8, x8, #16
	b.hs	LBB5_72
LBB5_2:                                 ; %bdl.o2body
                                        ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB5_5 Depth 2
	str	x8, [sp, #136]                  ; 8-byte Folded Spill
	stp	xzr, xzr, [sp, #216]            ; 16-byte Folded Spill
	stp	xzr, xzr, [sp, #264]            ; 16-byte Folded Spill
	stp	xzr, xzr, [sp, #248]            ; 16-byte Folded Spill
	stp	xzr, xzr, [sp, #232]            ; 16-byte Folded Spill
	ldr	x6, [sp, #8]                    ; 8-byte Folded Reload
	ldr	w8, [x6, x11, lsl #2]
	mov	w19, #31153                     ; =0x79b1
	movk	w19, #3, lsl #16
	str	w8, [sp, #212]                  ; 4-byte Folded Spill
	mul	w8, w8, w19
	and	w8, w8, #0x3ffff
Lloh47:
	adrp	x20, _head@PAGE
Lloh48:
	add	x20, x20, _head@PAGEOFF
	add	x21, x20, w8, uxtw #2
	orr	x8, x11, #0x1
	str	x8, [sp, #128]                  ; 8-byte Folded Spill
	ldr	w8, [x6, x8, lsl #2]
	str	w8, [sp, #208]                  ; 4-byte Folded Spill
	mul	w8, w8, w19
	and	w8, w8, #0x3ffff
	add	x3, x20, w8, uxtw #2
	orr	x8, x11, #0x2
	str	x8, [sp, #120]                  ; 8-byte Folded Spill
	ldr	w8, [x6, x8, lsl #2]
	str	w8, [sp, #204]                  ; 4-byte Folded Spill
	mul	w8, w8, w19
	and	w8, w8, #0x3ffff
	add	x22, x20, w8, uxtw #2
	orr	x8, x11, #0x3
	str	x8, [sp, #112]                  ; 8-byte Folded Spill
	ldr	w9, [x6, x8, lsl #2]
	orr	x8, x11, #0x4
	str	x8, [sp, #104]                  ; 8-byte Folded Spill
	ldr	w10, [x6, x8, lsl #2]
	mov	w8, #5                          ; =0x5
	orr	x8, x11, x8
	str	x8, [sp, #96]                   ; 8-byte Folded Spill
	ldr	w12, [x6, x8, lsl #2]
	stp	w10, w9, [sp, #196]             ; 8-byte Folded Spill
	mul	w8, w9, w19
	and	w8, w8, #0x3ffff
	mul	w9, w10, w19
	and	w4, w9, #0x3ffff
	str	w12, [sp, #192]                 ; 4-byte Folded Spill
	mul	w10, w12, w19
	and	w10, w10, #0x3ffff
	orr	x12, x11, #0x6
	str	x12, [sp, #88]                  ; 8-byte Folded Spill
	ldr	w12, [x6, x12, lsl #2]
	mov	x7, x11
	str	w12, [sp, #188]                 ; 4-byte Folded Spill
	mul	w11, w12, w19
	and	w11, w11, #0x3ffff
	orr	x12, x7, #0x7
	str	x12, [sp, #80]                  ; 8-byte Folded Spill
	ldr	w12, [x6, x12, lsl #2]
	str	w12, [sp, #184]                 ; 4-byte Folded Spill
	mul	w12, w12, w19
	and	w12, w12, #0x3ffff
	orr	x13, x7, #0x8
	str	x13, [sp, #72]                  ; 8-byte Folded Spill
	ldr	w13, [x6, x13, lsl #2]
	str	w13, [sp, #180]                 ; 4-byte Folded Spill
	mul	w13, w13, w19
	and	w13, w13, #0x3ffff
	mov	w14, #9                         ; =0x9
	orr	x14, x7, x14
	str	x14, [sp, #64]                  ; 8-byte Folded Spill
	ldr	w14, [x6, x14, lsl #2]
	str	w14, [sp, #176]                 ; 4-byte Folded Spill
	mul	w14, w14, w19
	and	w14, w14, #0x3ffff
	mov	w15, #10                        ; =0xa
	orr	x15, x7, x15
	str	x15, [sp, #56]                  ; 8-byte Folded Spill
	ldr	w16, [x6, x15, lsl #2]
	mov	w15, #11                        ; =0xb
	orr	x15, x7, x15
	str	x15, [sp, #48]                  ; 8-byte Folded Spill
	ldr	w17, [x6, x15, lsl #2]
	stp	w17, w16, [sp, #168]            ; 8-byte Folded Spill
	mul	w15, w16, w19
	and	w9, w15, #0x3ffff
	mul	w16, w17, w19
	and	w16, w16, #0x3ffff
	orr	x17, x7, #0xc
	str	x17, [sp, #40]                  ; 8-byte Folded Spill
	ldr	w17, [x6, x17, lsl #2]
	str	w17, [sp, #164]                 ; 4-byte Folded Spill
	mul	w17, w17, w19
	and	w17, w17, #0x3ffff
	mov	w0, #13                         ; =0xd
	orr	x0, x7, x0
	str	x0, [sp, #32]                   ; 8-byte Folded Spill
	ldr	w0, [x6, x0, lsl #2]
	str	w0, [sp, #160]                  ; 4-byte Folded Spill
	mul	w0, w0, w19
	and	w0, w0, #0x3ffff
	orr	x1, x7, #0xe
	str	x1, [sp, #24]                   ; 8-byte Folded Spill
	ldr	w1, [x6, x1, lsl #2]
	str	w1, [sp, #156]                  ; 4-byte Folded Spill
	mul	w1, w1, w19
	and	w5, w1, #0x3ffff
	add	x2, x20, w8, uxtw #2
	add	x4, x20, w4, uxtw #2
	add	x8, x20, w10, uxtw #2
	str	x8, [sp, #312]                  ; 8-byte Folded Spill
	add	x15, x20, w11, uxtw #2
	add	x8, x20, w12, uxtw #2
	str	x8, [sp, #304]                  ; 8-byte Folded Spill
	add	x26, x20, w13, uxtw #2
	add	x27, x20, w14, uxtw #2
	add	x28, x20, w9, uxtw #2
	add	x30, x20, w16, uxtw #2
	add	x1, x20, w17, uxtw #2
	add	x11, x20, w0, uxtw #2
	str	x7, [sp, #144]                  ; 8-byte Folded Spill
	orr	x8, x7, #0xf
	str	x8, [sp, #16]                   ; 8-byte Folded Spill
	ldr	w8, [x6, x8, lsl #2]
	str	w8, [sp, #152]                  ; 4-byte Folded Spill
	mul	w8, w8, w19
	and	w8, w8, #0x3ffff
	add	x16, x20, w5, uxtw #2
	add	x8, x20, w8, uxtw #2
	b	LBB5_5
LBB5_3:                                 ; %bdl.lane15.35
                                        ;   in Loop: Header=BB5_5 Depth=2
Lloh49:
	adrp	x8, _nxt@PAGE
Lloh50:
	add	x8, x8, _nxt@PAGEOFF
	add	x8, x8, x25, lsl #2
LBB5_4:                                 ; %bdl.lane15.merge
                                        ;   in Loop: Header=BB5_5 Depth=2
	and	w0, w5, w0
	and	w10, w10, w12
	and	w10, w0, w10
	and	w12, w6, w7
	and	w12, w12, w19
	and	w10, w10, w12
	and	w12, w20, w21
	and	w12, w12, w22
	and	w12, w12, w14
	and	w10, w10, w12
	and	w9, w9, w17
	and	w9, w9, w23
	and	w9, w9, w24
	and	w9, w9, w25
	and	w9, w10, w9
	cmn	w9, #1
	mov	x21, x3
Lloh51:
	adrp	x25, _val@PAGE
Lloh52:
	add	x25, x25, _val@PAGEOFF
	mov	x22, x2
Lloh53:
	adrp	x24, _key@PAGE
Lloh54:
	add	x24, x24, _key@PAGEOFF
	mov	x2, x4
Lloh55:
	adrp	x23, _nxt@PAGE
Lloh56:
	add	x23, x23, _nxt@PAGEOFF
	ldp	x4, x3, [sp, #288]              ; 16-byte Folded Reload
	ldr	x26, [sp, #280]                 ; 8-byte Folded Reload
	b.eq	LBB5_1
LBB5_5:                                 ; %bdl.header
                                        ;   Parent Loop BB5_2 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldrsw	x0, [x21]
	cmn	w0, #1
	b.eq	LBB5_9
; %bb.6:                                ; %bdl.lane0.
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w9, [x24, x0, lsl #2]
	ldr	w10, [sp, #212]                 ; 4-byte Folded Reload
	cmp	w9, w10
	ldr	x14, [sp, #312]                 ; 8-byte Folded Reload
	mov	x17, x15
	b.ne	LBB5_8
; %bb.7:                                ; %bdl.lane0.4
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w9, [x25, x0, lsl #2]
	ldr	w10, [sp, #228]                 ; 4-byte Folded Reload
	add	w10, w9, w10
	str	w10, [sp, #228]                 ; 4-byte Folded Spill
LBB5_8:                                 ; %bdl.lane0.5
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	x15, [sp, #304]                 ; 8-byte Folded Reload
	add	x21, x23, x0, lsl #2
	b	LBB5_10
LBB5_9:                                 ;   in Loop: Header=BB5_5 Depth=2
	mov	x17, x15
	ldp	x15, x14, [sp, #304]            ; 16-byte Folded Reload
LBB5_10:                                ; %bdl.lane1.check
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldrsw	x5, [x3]
	cmn	w5, #1
	b.eq	LBB5_14
; %bb.11:                               ; %bdl.lane1.
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w9, [x24, x5, lsl #2]
	ldr	w10, [sp, #208]                 ; 4-byte Folded Reload
	cmp	w9, w10
	b.ne	LBB5_13
; %bb.12:                               ; %bdl.lane1.6
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w9, [x25, x5, lsl #2]
	ldr	w10, [sp, #224]                 ; 4-byte Folded Reload
	add	w10, w9, w10
	str	w10, [sp, #224]                 ; 4-byte Folded Spill
LBB5_13:                                ; %bdl.lane1.7
                                        ;   in Loop: Header=BB5_5 Depth=2
	add	x3, x23, x5, lsl #2
LBB5_14:                                ; %bdl.lane2.check
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldrsw	x10, [x22]
	cmn	w10, #1
	b.eq	LBB5_18
; %bb.15:                               ; %bdl.lane2.
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w9, [x24, x10, lsl #2]
	ldr	w12, [sp, #204]                 ; 4-byte Folded Reload
	cmp	w9, w12
	b.ne	LBB5_17
; %bb.16:                               ; %bdl.lane2.8
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w9, [x25, x10, lsl #2]
	ldr	w12, [sp, #220]                 ; 4-byte Folded Reload
	add	w12, w9, w12
	str	w12, [sp, #220]                 ; 4-byte Folded Spill
LBB5_17:                                ; %bdl.lane2.9
                                        ;   in Loop: Header=BB5_5 Depth=2
	add	x22, x23, x10, lsl #2
LBB5_18:                                ; %bdl.lane3.check
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldrsw	x12, [x2]
	cmn	w12, #1
	b.eq	LBB5_22
; %bb.19:                               ; %bdl.lane3.
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w9, [x24, x12, lsl #2]
	ldr	w13, [sp, #200]                 ; 4-byte Folded Reload
	cmp	w9, w13
	b.ne	LBB5_21
; %bb.20:                               ; %bdl.lane3.10
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w9, [x25, x12, lsl #2]
	ldr	w13, [sp, #216]                 ; 4-byte Folded Reload
	add	w13, w9, w13
	str	w13, [sp, #216]                 ; 4-byte Folded Spill
LBB5_21:                                ; %bdl.lane3.11
                                        ;   in Loop: Header=BB5_5 Depth=2
	add	x2, x23, x12, lsl #2
LBB5_22:                                ; %bdl.lane4.check
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldrsw	x6, [x4]
	cmn	w6, #1
	b.eq	LBB5_26
; %bb.23:                               ; %bdl.lane4.
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w9, [x24, x6, lsl #2]
	ldr	w13, [sp, #196]                 ; 4-byte Folded Reload
	cmp	w9, w13
	b.ne	LBB5_25
; %bb.24:                               ; %bdl.lane4.12
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w9, [x25, x6, lsl #2]
	ldr	w13, [sp, #272]                 ; 4-byte Folded Reload
	add	w13, w9, w13
	str	w13, [sp, #272]                 ; 4-byte Folded Spill
LBB5_25:                                ; %bdl.lane4.13
                                        ;   in Loop: Header=BB5_5 Depth=2
	add	x4, x23, x6, lsl #2
LBB5_26:                                ; %bdl.lane5.check
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldrsw	x7, [x14]
	cmn	w7, #1
	b.eq	LBB5_30
; %bb.27:                               ; %bdl.lane5.
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w9, [x24, x7, lsl #2]
	ldr	w13, [sp, #192]                 ; 4-byte Folded Reload
	cmp	w9, w13
	b.ne	LBB5_29
; %bb.28:                               ; %bdl.lane5.14
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w9, [x25, x7, lsl #2]
	ldr	w13, [sp, #268]                 ; 4-byte Folded Reload
	add	w13, w9, w13
	str	w13, [sp, #268]                 ; 4-byte Folded Spill
LBB5_29:                                ; %bdl.lane5.15
                                        ;   in Loop: Header=BB5_5 Depth=2
	add	x14, x23, x7, lsl #2
LBB5_30:                                ; %bdl.lane6.check
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldrsw	x19, [x17]
	cmn	w19, #1
	b.eq	LBB5_34
; %bb.31:                               ; %bdl.lane6.
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w9, [x24, x19, lsl #2]
	ldr	w13, [sp, #188]                 ; 4-byte Folded Reload
	cmp	w9, w13
	b.ne	LBB5_33
; %bb.32:                               ; %bdl.lane6.16
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w9, [x25, x19, lsl #2]
	ldr	w13, [sp, #264]                 ; 4-byte Folded Reload
	add	w13, w9, w13
	str	w13, [sp, #264]                 ; 4-byte Folded Spill
LBB5_33:                                ; %bdl.lane6.17
                                        ;   in Loop: Header=BB5_5 Depth=2
	add	x17, x23, x19, lsl #2
LBB5_34:                                ; %bdl.lane7.check
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldrsw	x20, [x15]
	cmn	w20, #1
	str	x3, [sp, #296]                  ; 8-byte Folded Spill
	b.eq	LBB5_38
; %bb.35:                               ; %bdl.lane7.
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w9, [x24, x20, lsl #2]
	ldr	w13, [sp, #184]                 ; 4-byte Folded Reload
	cmp	w9, w13
	b.ne	LBB5_37
; %bb.36:                               ; %bdl.lane7.18
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w9, [x25, x20, lsl #2]
	ldr	w13, [sp, #260]                 ; 4-byte Folded Reload
	add	w13, w9, w13
	str	w13, [sp, #260]                 ; 4-byte Folded Spill
LBB5_37:                                ; %bdl.lane7.19
                                        ;   in Loop: Header=BB5_5 Depth=2
	mov	x3, x21
	add	x15, x23, x20, lsl #2
	b	LBB5_39
LBB5_38:                                ;   in Loop: Header=BB5_5 Depth=2
	mov	x3, x21
LBB5_39:                                ; %bdl.lane8.check
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldrsw	x21, [x26]
	cmn	w21, #1
	str	x4, [sp, #288]                  ; 8-byte Folded Spill
	b.eq	LBB5_43
; %bb.40:                               ; %bdl.lane8.
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w9, [x24, x21, lsl #2]
	ldr	w13, [sp, #180]                 ; 4-byte Folded Reload
	mov	x4, x2
	cmp	w9, w13
	b.ne	LBB5_42
; %bb.41:                               ; %bdl.lane8.20
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w9, [x25, x21, lsl #2]
	ldr	w13, [sp, #256]                 ; 4-byte Folded Reload
	add	w13, w9, w13
	str	w13, [sp, #256]                 ; 4-byte Folded Spill
LBB5_42:                                ; %bdl.lane8.21
                                        ;   in Loop: Header=BB5_5 Depth=2
	mov	x2, x22
	add	x9, x23, x21, lsl #2
	str	x9, [sp, #280]                  ; 8-byte Folded Spill
	b	LBB5_44
LBB5_43:                                ;   in Loop: Header=BB5_5 Depth=2
	str	x26, [sp, #280]                 ; 8-byte Folded Spill
	mov	x4, x2
	mov	x2, x22
LBB5_44:                                ; %bdl.lane9.check
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldrsw	x22, [x27]
	cmn	w22, #1
	str	x14, [sp, #312]                 ; 8-byte Folded Spill
	b.eq	LBB5_48
; %bb.45:                               ; %bdl.lane9.
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w9, [x24, x22, lsl #2]
	ldr	w13, [sp, #176]                 ; 4-byte Folded Reload
	cmp	w9, w13
	b.ne	LBB5_47
; %bb.46:                               ; %bdl.lane9.22
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w9, [x25, x22, lsl #2]
	ldr	w13, [sp, #252]                 ; 4-byte Folded Reload
	add	w13, w9, w13
	str	w13, [sp, #252]                 ; 4-byte Folded Spill
LBB5_47:                                ; %bdl.lane9.23
                                        ;   in Loop: Header=BB5_5 Depth=2
	add	x27, x23, x22, lsl #2
LBB5_48:                                ; %bdl.lane10.check
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldrsw	x14, [x28]
	cmn	w14, #1
	b.eq	LBB5_52
; %bb.49:                               ; %bdl.lane10.
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w9, [x24, x14, lsl #2]
	ldr	w13, [sp, #172]                 ; 4-byte Folded Reload
	cmp	w9, w13
	b.ne	LBB5_51
; %bb.50:                               ; %bdl.lane10.24
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w9, [x25, x14, lsl #2]
	ldr	w13, [sp, #248]                 ; 4-byte Folded Reload
	add	w13, w9, w13
	str	w13, [sp, #248]                 ; 4-byte Folded Spill
LBB5_51:                                ; %bdl.lane10.25
                                        ;   in Loop: Header=BB5_5 Depth=2
	add	x28, x23, x14, lsl #2
LBB5_52:                                ; %bdl.lane11.check
                                        ;   in Loop: Header=BB5_5 Depth=2
	str	x15, [sp, #304]                 ; 8-byte Folded Spill
	ldrsw	x9, [x30]
	cmn	w9, #1
	b.eq	LBB5_56
; %bb.53:                               ; %bdl.lane11.
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w15, [x24, x9, lsl #2]
	ldr	w13, [sp, #168]                 ; 4-byte Folded Reload
	cmp	w15, w13
	b.ne	LBB5_55
; %bb.54:                               ; %bdl.lane11.26
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w15, [x25, x9, lsl #2]
	ldr	w13, [sp, #244]                 ; 4-byte Folded Reload
	add	w13, w15, w13
	str	w13, [sp, #244]                 ; 4-byte Folded Spill
LBB5_55:                                ; %bdl.lane11.27
                                        ;   in Loop: Header=BB5_5 Depth=2
	mov	x15, x17
	add	x30, x23, x9, lsl #2
	b	LBB5_57
LBB5_56:                                ;   in Loop: Header=BB5_5 Depth=2
	mov	x15, x17
LBB5_57:                                ; %bdl.lane12.check
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldrsw	x17, [x1]
	cmn	w17, #1
	b.eq	LBB5_61
; %bb.58:                               ; %bdl.lane12.
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w1, [x24, x17, lsl #2]
	ldr	w13, [sp, #164]                 ; 4-byte Folded Reload
	cmp	w1, w13
	b.ne	LBB5_60
; %bb.59:                               ; %bdl.lane12.28
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w1, [x25, x17, lsl #2]
	ldr	w13, [sp, #240]                 ; 4-byte Folded Reload
	add	w13, w1, w13
	str	w13, [sp, #240]                 ; 4-byte Folded Spill
LBB5_60:                                ; %bdl.lane12.29
                                        ;   in Loop: Header=BB5_5 Depth=2
	add	x1, x23, x17, lsl #2
LBB5_61:                                ; %bdl.lane13.check
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldrsw	x23, [x11]
	cmn	w23, #1
	b.eq	LBB5_65
; %bb.62:                               ; %bdl.lane13.
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w11, [x24, x23, lsl #2]
	ldr	w13, [sp, #160]                 ; 4-byte Folded Reload
	cmp	w11, w13
	b.ne	LBB5_64
; %bb.63:                               ; %bdl.lane13.30
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w11, [x25, x23, lsl #2]
	ldr	w13, [sp, #236]                 ; 4-byte Folded Reload
	add	w13, w11, w13
	str	w13, [sp, #236]                 ; 4-byte Folded Spill
LBB5_64:                                ; %bdl.lane13.31
                                        ;   in Loop: Header=BB5_5 Depth=2
Lloh57:
	adrp	x11, _nxt@PAGE
Lloh58:
	add	x11, x11, _nxt@PAGEOFF
	add	x11, x11, x23, lsl #2
LBB5_65:                                ; %bdl.lane14.check
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldrsw	x24, [x16]
	cmn	w24, #1
	b.eq	LBB5_69
; %bb.66:                               ; %bdl.lane14.
                                        ;   in Loop: Header=BB5_5 Depth=2
Lloh59:
	adrp	x13, _key@PAGE
Lloh60:
	add	x13, x13, _key@PAGEOFF
	ldr	w16, [x13, x24, lsl #2]
	ldr	w13, [sp, #156]                 ; 4-byte Folded Reload
	cmp	w16, w13
	b.ne	LBB5_68
; %bb.67:                               ; %bdl.lane14.32
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w16, [x25, x24, lsl #2]
	ldr	w13, [sp, #232]                 ; 4-byte Folded Reload
	add	w13, w16, w13
	str	w13, [sp, #232]                 ; 4-byte Folded Spill
LBB5_68:                                ; %bdl.lane14.33
                                        ;   in Loop: Header=BB5_5 Depth=2
Lloh61:
	adrp	x13, _nxt@PAGE
Lloh62:
	add	x13, x13, _nxt@PAGEOFF
	add	x16, x13, x24, lsl #2
LBB5_69:                                ; %bdl.lane15.check
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldrsw	x25, [x8]
	cmn	w25, #1
	b.eq	LBB5_4
; %bb.70:                               ; %bdl.lane15.
                                        ;   in Loop: Header=BB5_5 Depth=2
Lloh63:
	adrp	x8, _key@PAGE
Lloh64:
	add	x8, x8, _key@PAGEOFF
	ldr	w8, [x8, x25, lsl #2]
	ldr	w13, [sp, #152]                 ; 4-byte Folded Reload
	cmp	w8, w13
	b.ne	LBB5_3
; %bb.71:                               ; %bdl.lane15.34
                                        ;   in Loop: Header=BB5_5 Depth=2
Lloh65:
	adrp	x8, _val@PAGE
Lloh66:
	add	x8, x8, _val@PAGEOFF
	ldr	w8, [x8, x25, lsl #2]
	ldr	w26, [sp, #276]                 ; 4-byte Folded Reload
	add	w26, w8, w26
	str	w26, [sp, #276]                 ; 4-byte Folded Spill
	b	LBB5_3
LBB5_72:                                ; %bdl.o2totail._crit_edge
	ldp	x29, x30, [sp, #400]            ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #384]            ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #368]            ; 16-byte Folded Reload
	ldp	x24, x23, [sp, #352]            ; 16-byte Folded Reload
	ldp	x26, x25, [sp, #336]            ; 16-byte Folded Reload
	ldp	x28, x27, [sp, #320]            ; 16-byte Folded Reload
	add	sp, sp, #416
	ret
	.loh AdrpAdd	Lloh43, Lloh44
	.loh AdrpAdd	Lloh41, Lloh42
	.loh AdrpAdd	Lloh39, Lloh40
	.loh AdrpAdd	Lloh45, Lloh46
	.loh AdrpAdd	Lloh47, Lloh48
	.loh AdrpAdd	Lloh49, Lloh50
	.loh AdrpAdd	Lloh55, Lloh56
	.loh AdrpAdd	Lloh53, Lloh54
	.loh AdrpAdd	Lloh51, Lloh52
	.loh AdrpAdd	Lloh57, Lloh58
	.loh AdrpAdd	Lloh59, Lloh60
	.loh AdrpAdd	Lloh61, Lloh62
	.loh AdrpAdd	Lloh63, Lloh64
	.loh AdrpAdd	Lloh65, Lloh66
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function probe_sel
_probe_sel:                             ; @probe_sel
	.cfi_startproc
; %bb.0:
	sub	sp, sp, #432
	stp	x28, x27, [sp, #336]            ; 16-byte Folded Spill
	stp	x26, x25, [sp, #352]            ; 16-byte Folded Spill
	stp	x24, x23, [sp, #368]            ; 16-byte Folded Spill
	stp	x22, x21, [sp, #384]            ; 16-byte Folded Spill
	stp	x20, x19, [sp, #400]            ; 16-byte Folded Spill
	stp	x29, x30, [sp, #416]            ; 16-byte Folded Spill
	.cfi_def_cfa_offset 432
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
	str	x0, [sp, #16]                   ; 8-byte Folded Spill
	mov	x10, #0                         ; =0x0
	mov	w8, #16                         ; =0x10
Lloh67:
	adrp	x4, _nxt@PAGE
Lloh68:
	add	x4, x4, _nxt@PAGEOFF
	b	LBB6_2
LBB6_1:                                 ; %bdl.exit
                                        ;   in Loop: Header=BB6_2 Depth=1
	ldr	x10, [sp, #152]                 ; 8-byte Folded Reload
Lloh69:
	adrp	x8, _out@PAGE
Lloh70:
	add	x8, x8, _out@PAGEOFF
	str	w17, [x8, x10, lsl #2]
	ldp	x11, x9, [sp, #128]             ; 16-byte Folded Reload
	str	w0, [x8, x9, lsl #2]
	ldr	w9, [sp, #272]                  ; 4-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldr	w9, [sp, #268]                  ; 4-byte Folded Reload
	ldr	x11, [sp, #120]                 ; 8-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldr	w9, [sp, #264]                  ; 4-byte Folded Reload
	ldr	x11, [sp, #112]                 ; 8-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldr	w9, [sp, #260]                  ; 4-byte Folded Reload
	ldr	x11, [sp, #104]                 ; 8-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldr	w9, [sp, #256]                  ; 4-byte Folded Reload
	ldr	x11, [sp, #96]                  ; 8-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldr	w9, [sp, #252]                  ; 4-byte Folded Reload
	ldr	x11, [sp, #88]                  ; 8-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldr	w9, [sp, #248]                  ; 4-byte Folded Reload
	ldr	x11, [sp, #80]                  ; 8-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldr	w9, [sp, #244]                  ; 4-byte Folded Reload
	ldr	x11, [sp, #72]                  ; 8-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldr	w9, [sp, #240]                  ; 4-byte Folded Reload
	ldr	x11, [sp, #64]                  ; 8-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldr	w9, [sp, #236]                  ; 4-byte Folded Reload
	ldr	x11, [sp, #56]                  ; 8-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldr	w9, [sp, #232]                  ; 4-byte Folded Reload
	ldr	x11, [sp, #48]                  ; 8-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldr	w9, [sp, #228]                  ; 4-byte Folded Reload
	ldr	x11, [sp, #40]                  ; 8-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldr	w9, [sp, #224]                  ; 4-byte Folded Reload
	ldr	x11, [sp, #32]                  ; 8-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	add	x10, x10, #16
	ldr	w9, [sp, #276]                  ; 4-byte Folded Reload
	ldr	x11, [sp, #24]                  ; 8-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldr	x8, [sp, #144]                  ; 8-byte Folded Reload
	mov	w9, #65521                      ; =0xfff1
	movk	w9, #15, lsl #16
	cmp	x8, x9
	add	x8, x8, #16
	b.hs	LBB6_87
LBB6_2:                                 ; %bdl.o2body
                                        ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB6_6 Depth 2
	str	x8, [sp, #144]                  ; 8-byte Folded Spill
	mov	w17, #0                         ; =0x0
	mov	w0, #0                          ; =0x0
	stp	xzr, xzr, [sp, #264]            ; 16-byte Folded Spill
	stp	xzr, xzr, [sp, #248]            ; 16-byte Folded Spill
	stp	xzr, xzr, [sp, #232]            ; 16-byte Folded Spill
	str	xzr, [sp, #224]                 ; 8-byte Folded Spill
	ldr	x20, [sp, #16]                  ; 8-byte Folded Reload
	ldr	w8, [x20, x10, lsl #2]
	mov	w22, #31153                     ; =0x79b1
	movk	w22, #3, lsl #16
	str	w8, [sp, #220]                  ; 4-byte Folded Spill
	mul	w8, w8, w22
	and	w8, w8, #0x3ffff
Lloh71:
	adrp	x23, _head@PAGE
Lloh72:
	add	x23, x23, _head@PAGEOFF
	add	x24, x23, w8, uxtw #2
	orr	x8, x10, #0x1
	str	x8, [sp, #136]                  ; 8-byte Folded Spill
	ldr	w8, [x20, x8, lsl #2]
	str	w8, [sp, #216]                  ; 4-byte Folded Spill
	mul	w8, w8, w22
	and	w8, w8, #0x3ffff
	add	x5, x23, w8, uxtw #2
	orr	x8, x10, #0x2
	str	x8, [sp, #128]                  ; 8-byte Folded Spill
	ldr	w8, [x20, x8, lsl #2]
	str	w8, [sp, #212]                  ; 4-byte Folded Spill
	mul	w8, w8, w22
	and	w8, w8, #0x3ffff
	add	x25, x23, w8, uxtw #2
	orr	x8, x10, #0x3
	str	x8, [sp, #120]                  ; 8-byte Folded Spill
	ldr	w9, [x20, x8, lsl #2]
	orr	x8, x10, #0x4
	str	x8, [sp, #112]                  ; 8-byte Folded Spill
	ldr	w11, [x20, x8, lsl #2]
	mov	w8, #5                          ; =0x5
	orr	x8, x10, x8
	str	x8, [sp, #104]                  ; 8-byte Folded Spill
	ldr	w12, [x20, x8, lsl #2]
	stp	w11, w9, [sp, #204]             ; 8-byte Folded Spill
	mul	w8, w9, w22
	and	w8, w8, #0x3ffff
	mul	w9, w11, w22
	and	w9, w9, #0x3ffff
	mov	x21, x10
	mul	w10, w12, w22
	and	w10, w10, #0x3ffff
	orr	x11, x21, #0x6
	str	x11, [sp, #96]                  ; 8-byte Folded Spill
	ldr	w11, [x20, x11, lsl #2]
	stp	w11, w12, [sp, #196]            ; 8-byte Folded Spill
	mul	w11, w11, w22
	and	w11, w11, #0x3ffff
	orr	x12, x21, #0x7
	str	x12, [sp, #88]                  ; 8-byte Folded Spill
	ldr	w12, [x20, x12, lsl #2]
	str	w12, [sp, #192]                 ; 4-byte Folded Spill
	mul	w12, w12, w22
	and	w12, w12, #0x3ffff
	orr	x13, x21, #0x8
	str	x13, [sp, #80]                  ; 8-byte Folded Spill
	ldr	w13, [x20, x13, lsl #2]
	str	w13, [sp, #188]                 ; 4-byte Folded Spill
	mul	w13, w13, w22
	and	w13, w13, #0x3ffff
	mov	w14, #9                         ; =0x9
	orr	x14, x21, x14
	str	x14, [sp, #72]                  ; 8-byte Folded Spill
	ldr	w14, [x20, x14, lsl #2]
	str	w14, [sp, #184]                 ; 4-byte Folded Spill
	mul	w14, w14, w22
	and	w14, w14, #0x3ffff
	mov	w15, #10                        ; =0xa
	orr	x15, x21, x15
	str	x15, [sp, #64]                  ; 8-byte Folded Spill
	ldr	w16, [x20, x15, lsl #2]
	mov	w15, #11                        ; =0xb
	orr	x15, x21, x15
	str	x15, [sp, #56]                  ; 8-byte Folded Spill
	ldr	w1, [x20, x15, lsl #2]
	stp	w1, w16, [sp, #176]             ; 8-byte Folded Spill
	mul	w15, w16, w22
	and	w16, w15, #0x3ffff
	mul	w15, w1, w22
	and	w1, w15, #0x3ffff
	orr	x15, x21, #0xc
	str	x15, [sp, #48]                  ; 8-byte Folded Spill
	ldr	w15, [x20, x15, lsl #2]
	str	w15, [sp, #172]                 ; 4-byte Folded Spill
	mul	w15, w15, w22
	and	w6, w15, #0x3ffff
	mov	w15, #13                        ; =0xd
	orr	x15, x21, x15
	str	x15, [sp, #40]                  ; 8-byte Folded Spill
	ldr	w15, [x20, x15, lsl #2]
	str	w15, [sp, #168]                 ; 4-byte Folded Spill
	mul	w15, w15, w22
	and	w7, w15, #0x3ffff
	orr	x15, x21, #0xe
	str	x15, [sp, #32]                  ; 8-byte Folded Spill
	ldr	w15, [x20, x15, lsl #2]
	str	w15, [sp, #164]                 ; 4-byte Folded Spill
	mul	w15, w15, w22
	and	w19, w15, #0x3ffff
	add	x15, x23, w8, uxtw #2
	add	x26, x23, w9, uxtw #2
	add	x3, x23, w10, uxtw #2
	add	x11, x23, w11, uxtw #2
	add	x10, x23, w12, uxtw #2
	add	x13, x23, w13, uxtw #2
	add	x12, x23, w14, uxtw #2
	add	x2, x23, w16, uxtw #2
	add	x9, x23, w1, uxtw #2
	add	x8, x23, w6, uxtw #2
	stp	x8, x9, [sp, #280]              ; 16-byte Folded Spill
	add	x8, x23, w7, uxtw #2
	str	x8, [sp, #328]                  ; 8-byte Folded Spill
	str	x21, [sp, #152]                 ; 8-byte Folded Spill
	orr	x8, x21, #0xf
	str	x8, [sp, #24]                   ; 8-byte Folded Spill
	ldr	w8, [x20, x8, lsl #2]
	str	w8, [sp, #160]                  ; 4-byte Folded Spill
	mul	w8, w8, w22
	and	w8, w8, #0x3ffff
	add	x9, x23, w19, uxtw #2
	str	x9, [sp, #320]                  ; 8-byte Folded Spill
	add	x19, x23, w8, uxtw #2
	b	LBB6_6
LBB6_3:                                 ; %bdl.lane15.34
                                        ;   in Loop: Header=BB6_6 Depth=2
	mov	x0, x17
Lloh73:
	adrp	x17, _val@PAGE
Lloh74:
	add	x17, x17, _val@PAGEOFF
	ldr	w19, [x17, x9, lsl #2]
LBB6_4:                                 ; %bdl.lane15.35
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w17, [sp, #276]                 ; 4-byte Folded Reload
	add	w17, w19, w17
	str	w17, [sp, #276]                 ; 4-byte Folded Spill
	add	x19, x4, x9, lsl #2
	mov	x17, x0
	mov	x0, x13
LBB6_5:                                 ; %bdl.lane15.merge
                                        ;   in Loop: Header=BB6_6 Depth=2
	and	w20, w21, w20
	and	w21, w22, w23
	and	w20, w20, w21
	and	w21, w24, w25
	and	w21, w21, w26
	and	w20, w20, w21
	and	w21, w27, w28
	and	w21, w21, w30
	and	w11, w21, w11
	and	w11, w20, w11
	and	w8, w16, w8
	and	w8, w8, w1
	and	w8, w8, w14
	and	w8, w8, w9
	and	w8, w11, w8
	cmn	w8, #1
	mov	x25, x15
	ldp	x15, x24, [sp, #304]            ; 16-byte Folded Reload
	ldr	x26, [sp, #296]                 ; 8-byte Folded Reload
	mov	x11, x6
	mov	x13, x12
	mov	x12, x7
	b.eq	LBB6_1
LBB6_6:                                 ; %bdl.header
                                        ;   Parent Loop BB6_2 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldrsw	x20, [x24]
	cmn	w20, #1
Lloh75:
	adrp	x14, _val@PAGE
Lloh76:
	add	x14, x14, _val@PAGEOFF
Lloh77:
	adrp	x1, _key@PAGE
Lloh78:
	add	x1, x1, _key@PAGEOFF
	b.eq	LBB6_11
; %bb.7:                                ; %bdl.lane0.
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w8, [x1, x20, lsl #2]
	ldr	w9, [sp, #220]                  ; 4-byte Folded Reload
	cmp	w8, w9
	b.ne	LBB6_9
; %bb.8:                                ; %bdl.lane0.4
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w8, [x14, x20, lsl #2]
	b	LBB6_10
LBB6_9:                                 ;   in Loop: Header=BB6_6 Depth=2
	mov	w8, #0                          ; =0x0
LBB6_10:                                ; %bdl.lane0.5
                                        ;   in Loop: Header=BB6_6 Depth=2
	add	w17, w8, w17
	add	x24, x4, x20, lsl #2
LBB6_11:                                ; %bdl.lane1.check
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldrsw	x21, [x5]
	cmn	w21, #1
	b.eq	LBB6_16
; %bb.12:                               ; %bdl.lane1.
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w8, [x1, x21, lsl #2]
	ldr	w9, [sp, #216]                  ; 4-byte Folded Reload
	cmp	w8, w9
	b.ne	LBB6_14
; %bb.13:                               ; %bdl.lane1.6
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w8, [x14, x21, lsl #2]
	b	LBB6_15
LBB6_14:                                ;   in Loop: Header=BB6_6 Depth=2
	mov	w8, #0                          ; =0x0
LBB6_15:                                ; %bdl.lane1.7
                                        ;   in Loop: Header=BB6_6 Depth=2
	add	w0, w8, w0
	add	x5, x4, x21, lsl #2
LBB6_16:                                ; %bdl.lane2.check
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldrsw	x22, [x25]
	cmn	w22, #1
	b.eq	LBB6_21
; %bb.17:                               ; %bdl.lane2.
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w8, [x1, x22, lsl #2]
	ldr	w9, [sp, #212]                  ; 4-byte Folded Reload
	cmp	w8, w9
	b.ne	LBB6_19
; %bb.18:                               ; %bdl.lane2.8
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w8, [x14, x22, lsl #2]
	b	LBB6_20
LBB6_19:                                ;   in Loop: Header=BB6_6 Depth=2
	mov	w8, #0                          ; =0x0
LBB6_20:                                ; %bdl.lane2.9
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w9, [sp, #272]                  ; 4-byte Folded Reload
	add	w9, w8, w9
	str	w9, [sp, #272]                  ; 4-byte Folded Spill
	add	x25, x4, x22, lsl #2
LBB6_21:                                ; %bdl.lane3.check
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldrsw	x23, [x15]
	cmn	w23, #1
	str	x24, [sp, #312]                 ; 8-byte Folded Spill
	b.eq	LBB6_24
; %bb.22:                               ; %bdl.lane3.
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w8, [x1, x23, lsl #2]
	ldr	w9, [sp, #208]                  ; 4-byte Folded Reload
	cmp	w8, w9
	b.ne	LBB6_25
; %bb.23:                               ; %bdl.lane3.10
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w8, [x14, x23, lsl #2]
	b	LBB6_26
LBB6_24:                                ;   in Loop: Header=BB6_6 Depth=2
	str	x15, [sp, #304]                 ; 8-byte Folded Spill
	b	LBB6_27
LBB6_25:                                ;   in Loop: Header=BB6_6 Depth=2
	mov	w8, #0                          ; =0x0
LBB6_26:                                ; %bdl.lane3.11
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w9, [sp, #268]                  ; 4-byte Folded Reload
	add	w9, w8, w9
	str	w9, [sp, #268]                  ; 4-byte Folded Spill
	add	x8, x4, x23, lsl #2
	str	x8, [sp, #304]                  ; 8-byte Folded Spill
LBB6_27:                                ; %bdl.lane4.check
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldrsw	x24, [x26]
	cmn	w24, #1
	b.eq	LBB6_30
; %bb.28:                               ; %bdl.lane4.
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w8, [x1, x24, lsl #2]
	ldr	w9, [sp, #204]                  ; 4-byte Folded Reload
	cmp	w8, w9
	b.ne	LBB6_31
; %bb.29:                               ; %bdl.lane4.12
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w8, [x14, x24, lsl #2]
	b	LBB6_32
LBB6_30:                                ;   in Loop: Header=BB6_6 Depth=2
	mov	x15, x25
	b	LBB6_33
LBB6_31:                                ;   in Loop: Header=BB6_6 Depth=2
	mov	w8, #0                          ; =0x0
LBB6_32:                                ; %bdl.lane4.13
                                        ;   in Loop: Header=BB6_6 Depth=2
	mov	x15, x25
	ldr	w9, [sp, #264]                  ; 4-byte Folded Reload
	add	w9, w8, w9
	str	w9, [sp, #264]                  ; 4-byte Folded Spill
	add	x26, x4, x24, lsl #2
LBB6_33:                                ; %bdl.lane5.check
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldrsw	x25, [x3]
	cmn	w25, #1
	str	x26, [sp, #296]                 ; 8-byte Folded Spill
	b.eq	LBB6_38
; %bb.34:                               ; %bdl.lane5.
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w8, [x1, x25, lsl #2]
	ldr	w9, [sp, #200]                  ; 4-byte Folded Reload
	cmp	w8, w9
	b.ne	LBB6_36
; %bb.35:                               ; %bdl.lane5.14
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w8, [x14, x25, lsl #2]
	b	LBB6_37
LBB6_36:                                ;   in Loop: Header=BB6_6 Depth=2
	mov	w8, #0                          ; =0x0
LBB6_37:                                ; %bdl.lane5.15
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w9, [sp, #260]                  ; 4-byte Folded Reload
	add	w9, w8, w9
	str	w9, [sp, #260]                  ; 4-byte Folded Spill
	add	x3, x4, x25, lsl #2
LBB6_38:                                ; %bdl.lane6.check
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldrsw	x26, [x11]
	cmn	w26, #1
	b.eq	LBB6_43
; %bb.39:                               ; %bdl.lane6.
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w8, [x1, x26, lsl #2]
	ldr	w9, [sp, #196]                  ; 4-byte Folded Reload
	cmp	w8, w9
	b.ne	LBB6_41
; %bb.40:                               ; %bdl.lane6.16
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w8, [x14, x26, lsl #2]
	b	LBB6_42
LBB6_41:                                ;   in Loop: Header=BB6_6 Depth=2
	mov	w8, #0                          ; =0x0
LBB6_42:                                ; %bdl.lane6.17
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w9, [sp, #256]                  ; 4-byte Folded Reload
	add	w9, w8, w9
	str	w9, [sp, #256]                  ; 4-byte Folded Spill
	add	x11, x4, x26, lsl #2
LBB6_43:                                ; %bdl.lane7.check
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldrsw	x27, [x10]
	cmn	w27, #1
	b.eq	LBB6_48
; %bb.44:                               ; %bdl.lane7.
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w8, [x1, x27, lsl #2]
	ldr	w9, [sp, #192]                  ; 4-byte Folded Reload
	cmp	w8, w9
	b.ne	LBB6_46
; %bb.45:                               ; %bdl.lane7.18
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w8, [x14, x27, lsl #2]
	b	LBB6_47
LBB6_46:                                ;   in Loop: Header=BB6_6 Depth=2
	mov	w8, #0                          ; =0x0
LBB6_47:                                ; %bdl.lane7.19
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w9, [sp, #252]                  ; 4-byte Folded Reload
	add	w9, w8, w9
	str	w9, [sp, #252]                  ; 4-byte Folded Spill
	add	x10, x4, x27, lsl #2
LBB6_48:                                ; %bdl.lane8.check
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldrsw	x28, [x13]
	cmn	w28, #1
	b.eq	LBB6_53
; %bb.49:                               ; %bdl.lane8.
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w8, [x1, x28, lsl #2]
	ldr	w9, [sp, #188]                  ; 4-byte Folded Reload
	cmp	w8, w9
	b.ne	LBB6_51
; %bb.50:                               ; %bdl.lane8.20
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w8, [x14, x28, lsl #2]
	b	LBB6_52
LBB6_51:                                ;   in Loop: Header=BB6_6 Depth=2
	mov	w8, #0                          ; =0x0
LBB6_52:                                ; %bdl.lane8.21
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w9, [sp, #248]                  ; 4-byte Folded Reload
	add	w9, w8, w9
	str	w9, [sp, #248]                  ; 4-byte Folded Spill
	add	x13, x4, x28, lsl #2
LBB6_53:                                ; %bdl.lane9.check
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldrsw	x30, [x12]
	cmn	w30, #1
	b.eq	LBB6_56
; %bb.54:                               ; %bdl.lane9.
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w8, [x1, x30, lsl #2]
	ldr	w9, [sp, #184]                  ; 4-byte Folded Reload
	cmp	w8, w9
	b.ne	LBB6_57
; %bb.55:                               ; %bdl.lane9.22
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w8, [x14, x30, lsl #2]
	b	LBB6_58
LBB6_56:                                ;   in Loop: Header=BB6_6 Depth=2
	mov	x6, x11
	b	LBB6_59
LBB6_57:                                ;   in Loop: Header=BB6_6 Depth=2
	mov	w8, #0                          ; =0x0
LBB6_58:                                ; %bdl.lane9.23
                                        ;   in Loop: Header=BB6_6 Depth=2
	mov	x6, x11
	ldr	w9, [sp, #244]                  ; 4-byte Folded Reload
	add	w9, w8, w9
	str	w9, [sp, #244]                  ; 4-byte Folded Spill
	add	x12, x4, x30, lsl #2
LBB6_59:                                ; %bdl.lane10.check
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldrsw	x11, [x2]
	cmn	w11, #1
	b.eq	LBB6_64
; %bb.60:                               ; %bdl.lane10.
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w8, [x1, x11, lsl #2]
	ldr	w9, [sp, #180]                  ; 4-byte Folded Reload
	cmp	w8, w9
	b.ne	LBB6_62
; %bb.61:                               ; %bdl.lane10.24
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w8, [x14, x11, lsl #2]
	b	LBB6_63
LBB6_62:                                ;   in Loop: Header=BB6_6 Depth=2
	mov	w8, #0                          ; =0x0
LBB6_63:                                ; %bdl.lane10.25
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w9, [sp, #240]                  ; 4-byte Folded Reload
	add	w9, w8, w9
	str	w9, [sp, #240]                  ; 4-byte Folded Spill
	add	x2, x4, x11, lsl #2
LBB6_64:                                ; %bdl.lane11.check
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	x8, [sp, #288]                  ; 8-byte Folded Reload
	ldrsw	x16, [x8]
	cmn	w16, #1
	b.eq	LBB6_69
; %bb.65:                               ; %bdl.lane11.
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w8, [x1, x16, lsl #2]
	ldr	w9, [sp, #176]                  ; 4-byte Folded Reload
	cmp	w8, w9
	b.ne	LBB6_67
; %bb.66:                               ; %bdl.lane11.26
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w8, [x14, x16, lsl #2]
	b	LBB6_68
LBB6_67:                                ;   in Loop: Header=BB6_6 Depth=2
	mov	w8, #0                          ; =0x0
LBB6_68:                                ; %bdl.lane11.27
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w9, [sp, #236]                  ; 4-byte Folded Reload
	add	w9, w8, w9
	str	w9, [sp, #236]                  ; 4-byte Folded Spill
	add	x8, x4, x16, lsl #2
	str	x8, [sp, #288]                  ; 8-byte Folded Spill
LBB6_69:                                ; %bdl.lane12.check
                                        ;   in Loop: Header=BB6_6 Depth=2
	mov	x7, x12
	ldr	x8, [sp, #280]                  ; 8-byte Folded Reload
	ldrsw	x8, [x8]
	cmn	w8, #1
	b.eq	LBB6_74
; %bb.70:                               ; %bdl.lane12.
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w9, [x1, x8, lsl #2]
	ldr	w12, [sp, #172]                 ; 4-byte Folded Reload
	cmp	w9, w12
	b.ne	LBB6_72
; %bb.71:                               ; %bdl.lane12.28
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w9, [x14, x8, lsl #2]
	b	LBB6_73
LBB6_72:                                ;   in Loop: Header=BB6_6 Depth=2
	mov	w9, #0                          ; =0x0
LBB6_73:                                ; %bdl.lane12.29
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w12, [sp, #232]                 ; 4-byte Folded Reload
	add	w12, w9, w12
	str	w12, [sp, #232]                 ; 4-byte Folded Spill
	add	x9, x4, x8, lsl #2
	str	x9, [sp, #280]                  ; 8-byte Folded Spill
LBB6_74:                                ; %bdl.lane13.check
                                        ;   in Loop: Header=BB6_6 Depth=2
	mov	x12, x13
	ldr	x9, [sp, #328]                  ; 8-byte Folded Reload
	ldrsw	x1, [x9]
	cmn	w1, #1
	b.eq	LBB6_79
; %bb.75:                               ; %bdl.lane13.
                                        ;   in Loop: Header=BB6_6 Depth=2
Lloh79:
	adrp	x9, _key@PAGE
Lloh80:
	add	x9, x9, _key@PAGEOFF
	ldr	w9, [x9, x1, lsl #2]
	ldr	w13, [sp, #168]                 ; 4-byte Folded Reload
	cmp	w9, w13
	b.ne	LBB6_77
; %bb.76:                               ; %bdl.lane13.30
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w9, [x14, x1, lsl #2]
	b	LBB6_78
LBB6_77:                                ;   in Loop: Header=BB6_6 Depth=2
	mov	w9, #0                          ; =0x0
LBB6_78:                                ; %bdl.lane13.31
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w13, [sp, #228]                 ; 4-byte Folded Reload
	add	w13, w9, w13
	str	w13, [sp, #228]                 ; 4-byte Folded Spill
	add	x9, x4, x1, lsl #2
LBB6_79:                                ; %bdl.lane14.check
                                        ;   in Loop: Header=BB6_6 Depth=2
	str	x9, [sp, #328]                  ; 8-byte Folded Spill
	ldr	x9, [sp, #320]                  ; 8-byte Folded Reload
	ldrsw	x14, [x9]
	cmn	w14, #1
	b.eq	LBB6_84
; %bb.80:                               ; %bdl.lane14.
                                        ;   in Loop: Header=BB6_6 Depth=2
Lloh81:
	adrp	x9, _key@PAGE
Lloh82:
	add	x9, x9, _key@PAGEOFF
	ldr	w9, [x9, x14, lsl #2]
	ldr	w13, [sp, #164]                 ; 4-byte Folded Reload
	cmp	w9, w13
	b.ne	LBB6_82
; %bb.81:                               ; %bdl.lane14.32
                                        ;   in Loop: Header=BB6_6 Depth=2
Lloh83:
	adrp	x9, _val@PAGE
Lloh84:
	add	x9, x9, _val@PAGEOFF
	ldr	w9, [x9, x14, lsl #2]
	b	LBB6_83
LBB6_82:                                ;   in Loop: Header=BB6_6 Depth=2
	mov	w9, #0                          ; =0x0
LBB6_83:                                ; %bdl.lane14.33
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w13, [sp, #224]                 ; 4-byte Folded Reload
	add	w13, w9, w13
	str	w13, [sp, #224]                 ; 4-byte Folded Spill
	add	x9, x4, x14, lsl #2
LBB6_84:                                ; %bdl.lane15.check
                                        ;   in Loop: Header=BB6_6 Depth=2
	str	x9, [sp, #320]                  ; 8-byte Folded Spill
	ldrsw	x9, [x19]
	cmn	w9, #1
	b.eq	LBB6_5
; %bb.85:                               ; %bdl.lane15.
                                        ;   in Loop: Header=BB6_6 Depth=2
	mov	x13, x0
Lloh85:
	adrp	x0, _key@PAGE
Lloh86:
	add	x0, x0, _key@PAGEOFF
	ldr	w19, [x0, x9, lsl #2]
	ldr	w0, [sp, #160]                  ; 4-byte Folded Reload
	cmp	w19, w0
	b.eq	LBB6_3
; %bb.86:                               ;   in Loop: Header=BB6_6 Depth=2
	mov	x0, x17
	mov	w19, #0                         ; =0x0
	b	LBB6_4
LBB6_87:                                ; %bdl.o2totail._crit_edge
	ldp	x29, x30, [sp, #416]            ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #400]            ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #384]            ; 16-byte Folded Reload
	ldp	x24, x23, [sp, #368]            ; 16-byte Folded Reload
	ldp	x26, x25, [sp, #352]            ; 16-byte Folded Reload
	ldp	x28, x27, [sp, #336]            ; 16-byte Folded Reload
	add	sp, sp, #432
	ret
	.loh AdrpAdd	Lloh67, Lloh68
	.loh AdrpAdd	Lloh69, Lloh70
	.loh AdrpAdd	Lloh71, Lloh72
	.loh AdrpAdd	Lloh73, Lloh74
	.loh AdrpAdd	Lloh77, Lloh78
	.loh AdrpAdd	Lloh75, Lloh76
	.loh AdrpAdd	Lloh79, Lloh80
	.loh AdrpAdd	Lloh81, Lloh82
	.loh AdrpAdd	Lloh83, Lloh84
	.loh AdrpAdd	Lloh85, Lloh86
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function probe_manual
_probe_manual:                          ; @probe_manual
	.cfi_startproc
; %bb.0:
	stp	x28, x27, [sp, #-96]!           ; 16-byte Folded Spill
	stp	x26, x25, [sp, #16]             ; 16-byte Folded Spill
	stp	x24, x23, [sp, #32]             ; 16-byte Folded Spill
	stp	x22, x21, [sp, #48]             ; 16-byte Folded Spill
	stp	x20, x19, [sp, #64]             ; 16-byte Folded Spill
	stp	x29, x30, [sp, #80]             ; 16-byte Folded Spill
	add	x29, sp, #80
	sub	sp, sp, #448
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
                                        ; kill: def $w1 killed $w1 def $x1
	mov	x22, #0                         ; =0x0
Lloh87:
	adrp	x8, ___stack_chk_guard@GOTPAGE
Lloh88:
	ldr	x8, [x8, ___stack_chk_guard@GOTPAGEOFF]
Lloh89:
	ldr	x8, [x8]
	stur	x8, [x29, #-96]
	mov	w8, #1048576                    ; =0x100000
	mov	w19, w1
	ubfiz	x21, x1, #2, #32
	and	x27, x19, #0x1c
	and	x9, x21, #0x3fffffff0
	str	x0, [sp, #128]                  ; 8-byte Folded Spill
	add	x24, x0, x9
	sub	x28, x29, #224
	add	x9, x28, x9
	stur	x9, [x29, #-232]                ; 8-byte Folded Spill
	and	x9, x19, #0xffffffffffffffe3
	stp	x1, x9, [x29, #-248]            ; 16-byte Folded Spill
	sub	x20, x29, #160
Lloh90:
	adrp	x26, _val@PAGE
Lloh91:
	add	x26, x26, _val@PAGEOFF
	udiv	w25, w8, w1
LBB7_1:                                 ; %.preheader14.preheader
                                        ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB7_7 Depth 2
                                        ;     Child Loop BB7_9 Depth 2
	mul	x23, x22, x19
	sub	x0, x29, #160
	mov	x1, x21
	bl	_bzero
	ldr	x8, [sp, #128]                  ; 8-byte Folded Reload
	add	x8, x8, x23, lsl #2
	ldp	w9, w10, [x8]
	ldp	w11, w12, [x8, #8]
	mov	w13, #31153                     ; =0x79b1
	movk	w13, #3, lsl #16
	mul	w9, w9, w13
	mul	w10, w10, w13
	mul	w11, w11, w13
	mul	w12, w12, w13
	and	w9, w9, #0x3ffff
	and	w10, w10, #0x3ffff
	and	w11, w11, #0x3ffff
	and	w12, w12, #0x3ffff
Lloh92:
	adrp	x14, _head@PAGE
Lloh93:
	add	x14, x14, _head@PAGEOFF
	ldr	w9, [x14, w9, uxtw #2]
	ldr	w10, [x14, w10, uxtw #2]
	ldr	w11, [x14, w11, uxtw #2]
	ldr	w12, [x14, w12, uxtw #2]
	stp	w9, w10, [x29, #-224]
	stp	w11, w12, [x29, #-216]
	cmp	x27, #4
	b.eq	LBB7_5
; %bb.2:                                ; %vector.body.1
                                        ;   in Loop: Header=BB7_1 Depth=1
	ldp	w9, w10, [x8, #16]
	ldp	w11, w12, [x8, #24]
	mul	w9, w9, w13
	mul	w10, w10, w13
	mul	w11, w11, w13
	mul	w12, w12, w13
	and	w9, w9, #0x3ffff
	and	w10, w10, #0x3ffff
	and	w11, w11, #0x3ffff
	and	w12, w12, #0x3ffff
	ldr	w9, [x14, w9, uxtw #2]
	ldr	w10, [x14, w10, uxtw #2]
	ldr	w11, [x14, w11, uxtw #2]
	ldr	w12, [x14, w12, uxtw #2]
	stp	w9, w10, [x29, #-208]
	stp	w11, w12, [x29, #-200]
	cmp	x27, #8
	b.eq	LBB7_5
; %bb.3:                                ; %vector.body.2
                                        ;   in Loop: Header=BB7_1 Depth=1
	ldp	w9, w10, [x8, #32]
	ldp	w11, w12, [x8, #40]
	mul	w9, w9, w13
	mul	w10, w10, w13
	mul	w11, w11, w13
	mul	w12, w12, w13
	and	w9, w9, #0x3ffff
	and	w10, w10, #0x3ffff
	and	w11, w11, #0x3ffff
	and	w12, w12, #0x3ffff
	ldr	w9, [x14, w9, uxtw #2]
	ldr	w10, [x14, w10, uxtw #2]
	ldr	w11, [x14, w11, uxtw #2]
	ldr	w12, [x14, w12, uxtw #2]
	stp	w9, w10, [x29, #-192]
	stp	w11, w12, [x29, #-184]
	cmp	x27, #12
	b.eq	LBB7_5
; %bb.4:                                ; %vector.body.3
                                        ;   in Loop: Header=BB7_1 Depth=1
	ldp	w9, w10, [x8, #48]
	ldp	w11, w12, [x8, #56]
	mul	w9, w9, w13
	mul	w10, w10, w13
	mul	w11, w11, w13
	mul	w12, w12, w13
	and	w9, w9, #0x3ffff
	and	w10, w10, #0x3ffff
	and	w11, w11, #0x3ffff
	and	w12, w12, #0x3ffff
	ldr	w9, [x14, w9, uxtw #2]
	ldr	w10, [x14, w10, uxtw #2]
	ldr	w11, [x14, w11, uxtw #2]
	ldr	w12, [x14, w12, uxtw #2]
	stp	w9, w10, [x29, #-176]
	stp	w11, w12, [x29, #-168]
LBB7_5:                                 ; %middle.block
                                        ;   in Loop: Header=BB7_1 Depth=1
	cmp	x19, x27
	b.eq	LBB7_8
; %bb.6:                                ; %.preheader14.preheader97
                                        ;   in Loop: Header=BB7_1 Depth=1
	ldp	x9, x10, [x29, #-240]           ; 16-byte Folded Reload
	mov	x11, x24
LBB7_7:                                 ; %.preheader14
                                        ;   Parent Loop BB7_1 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldr	w12, [x11], #4
	mul	w12, w12, w13
	and	w12, w12, #0x3ffff
	ldr	w12, [x14, w12, uxtw #2]
	str	w12, [x10], #4
	subs	x9, x9, #1
	b.ne	LBB7_7
LBB7_8:                                 ; %.preheader.preheader.preheader
                                        ;   in Loop: Header=BB7_1 Depth=1
	mov	x9, #0                          ; =0x0
	mov	w10, #0                         ; =0x0
Lloh94:
	adrp	x11, _out@PAGE
Lloh95:
	add	x11, x11, _out@PAGEOFF
	madd	x0, x21, x22, x11
Lloh96:
	adrp	x14, _key@PAGE
Lloh97:
	add	x14, x14, _key@PAGEOFF
Lloh98:
	adrp	x15, _nxt@PAGE
Lloh99:
	add	x15, x15, _nxt@PAGEOFF
LBB7_9:                                 ; %.preheader.preheader
                                        ;   Parent Loop BB7_1 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldrsw	x11, [x28, x9, lsl #2]
	cmn	w11, #1
	b.eq	LBB7_12
; %bb.10:                               ;   in Loop: Header=BB7_9 Depth=2
	ldr	w12, [x8, x9, lsl #2]
	ldr	w13, [x14, x11, lsl #2]
	cmp	w13, w12
	b.ne	LBB7_13
; %bb.11:                               ;   in Loop: Header=BB7_9 Depth=2
	ldr	w12, [x26, x11, lsl #2]
	b	LBB7_14
LBB7_12:                                ;   in Loop: Header=BB7_9 Depth=2
	mov	x11, x10
	b	LBB7_15
LBB7_13:                                ;   in Loop: Header=BB7_9 Depth=2
	mov	w12, #0                         ; =0x0
LBB7_14:                                ;   in Loop: Header=BB7_9 Depth=2
	ldr	w13, [x20, x9, lsl #2]
	add	w12, w13, w12
	str	w12, [x20, x9, lsl #2]
	ldr	w11, [x15, x11, lsl #2]
	str	w11, [x28, x9, lsl #2]
	cmn	w11, #1
	cinc	w11, w10, ne
	mov	x10, x11
LBB7_15:                                ; %.preheader
                                        ;   in Loop: Header=BB7_9 Depth=2
	add	x9, x9, #1
	cmp	x9, x19
	b.ne	LBB7_9
; %bb.16:                               ; %.preheader13.loopexit
                                        ;   in Loop: Header=BB7_9 Depth=2
	mov	x9, #0                          ; =0x0
	mov	w10, #0                         ; =0x0
	cbnz	w11, LBB7_9
; %bb.17:                               ; %.preheader12.preheader
                                        ;   in Loop: Header=BB7_1 Depth=1
	sub	x1, x29, #160
	mov	x2, x21
	bl	_memcpy
	add	x22, x22, #1
	add	x24, x24, x21
	cmp	x22, x25
	b.ne	LBB7_1
; %bb.18:
	ldur	x8, [x29, #-248]                ; 8-byte Folded Reload
	mul	w8, w25, w8
	mov	w9, #1048560                    ; =0xffff0
	cmp	w8, w9
	mov	w0, #31153                      ; =0x79b1
	movk	w0, #3, lsl #16
	b.hi	LBB7_92
; %bb.19:                               ; %bdl.o2body.preheader
	umull	x5, w25, w19
	b	LBB7_21
LBB7_20:                                ; %bdl.exit
                                        ;   in Loop: Header=BB7_21 Depth=1
Lloh100:
	adrp	x9, _out@PAGE
Lloh101:
	add	x9, x9, _out@PAGEOFF
	ldr	x10, [sp, #120]                 ; 8-byte Folded Reload
	ldp	w8, w11, [sp, #200]             ; 8-byte Folded Reload
	str	w8, [x9, x10, lsl #2]
	ldp	x12, x8, [sp, #104]             ; 16-byte Folded Reload
	str	w11, [x9, x8, lsl #2]
	add	x8, x10, #16
	ldr	w11, [sp, #260]                 ; 4-byte Folded Reload
	str	w11, [x9, x12, lsl #2]
	ldr	w11, [sp, #256]                 ; 4-byte Folded Reload
	ldp	x12, x13, [sp, #88]             ; 16-byte Folded Reload
	str	w11, [x9, x13, lsl #2]
	ldr	w11, [sp, #252]                 ; 4-byte Folded Reload
	str	w11, [x9, x12, lsl #2]
	ldr	w11, [sp, #248]                 ; 4-byte Folded Reload
	ldp	x12, x13, [sp, #72]             ; 16-byte Folded Reload
	str	w11, [x9, x13, lsl #2]
	ldr	w11, [sp, #244]                 ; 4-byte Folded Reload
	str	w11, [x9, x12, lsl #2]
	ldr	w11, [sp, #240]                 ; 4-byte Folded Reload
	ldp	x12, x13, [sp, #56]             ; 16-byte Folded Reload
	str	w11, [x9, x13, lsl #2]
	ldr	w11, [sp, #236]                 ; 4-byte Folded Reload
	str	w11, [x9, x12, lsl #2]
	ldr	w11, [sp, #232]                 ; 4-byte Folded Reload
	ldp	x12, x13, [sp, #40]             ; 16-byte Folded Reload
	str	w11, [x9, x13, lsl #2]
	ldr	w11, [sp, #228]                 ; 4-byte Folded Reload
	str	w11, [x9, x12, lsl #2]
	ldr	w11, [sp, #224]                 ; 4-byte Folded Reload
	ldp	x12, x13, [sp, #24]             ; 16-byte Folded Reload
	str	w11, [x9, x13, lsl #2]
	ldr	w11, [sp, #220]                 ; 4-byte Folded Reload
	str	w11, [x9, x12, lsl #2]
	ldr	w11, [sp, #216]                 ; 4-byte Folded Reload
	ldp	x12, x13, [sp, #8]              ; 16-byte Folded Reload
	str	w11, [x9, x13, lsl #2]
	ldr	w11, [sp, #212]                 ; 4-byte Folded Reload
	str	w11, [x9, x12, lsl #2]
	ldr	w11, [sp, #208]                 ; 4-byte Folded Reload
	ldr	x12, [sp]                       ; 8-byte Folded Reload
	str	w11, [x9, x12, lsl #2]
	mov	w9, #65505                      ; =0xffe1
	movk	w9, #15, lsl #16
	cmp	x10, x9
	mov	x5, x8
	mov	w0, #31153                      ; =0x79b1
	movk	w0, #3, lsl #16
	b.hs	LBB7_92
LBB7_21:                                ; %bdl.o2body
                                        ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB7_24 Depth 2
	stp	xzr, xzr, [sp, #200]            ; 16-byte Folded Spill
	stp	xzr, xzr, [sp, #248]            ; 16-byte Folded Spill
	stp	xzr, xzr, [sp, #232]            ; 16-byte Folded Spill
	stp	xzr, xzr, [sp, #216]            ; 16-byte Folded Spill
	ldr	x2, [sp, #128]                  ; 8-byte Folded Reload
	ldr	w8, [x2, x5, lsl #2]
	str	w8, [sp, #148]                  ; 4-byte Folded Spill
	mul	w8, w8, w0
	and	w8, w8, #0x3ffff
Lloh102:
	adrp	x4, _head@PAGE
Lloh103:
	add	x4, x4, _head@PAGEOFF
	add	x28, x4, w8, uxtw #2
	add	x8, x5, #1
	str	x8, [sp, #112]                  ; 8-byte Folded Spill
	ldr	w8, [x2, x8, lsl #2]
	str	w8, [sp, #144]                  ; 4-byte Folded Spill
	mul	w8, w8, w0
	and	w8, w8, #0x3ffff
	add	x19, x4, w8, uxtw #2
	add	x8, x5, #2
	str	x8, [sp, #104]                  ; 8-byte Folded Spill
	ldr	w8, [x2, x8, lsl #2]
	str	w8, [sp, #140]                  ; 4-byte Folded Spill
	mul	w8, w8, w0
	and	w8, w8, #0x3ffff
	add	x20, x4, w8, uxtw #2
	add	x8, x5, #3
	str	x8, [sp, #96]                   ; 8-byte Folded Spill
	ldr	w11, [x2, x8, lsl #2]
	add	x8, x5, #4
	str	x8, [sp, #88]                   ; 8-byte Folded Spill
	ldr	w9, [x2, x8, lsl #2]
	add	x8, x5, #5
	str	x8, [sp, #80]                   ; 8-byte Folded Spill
	ldr	w10, [x2, x8, lsl #2]
	str	w11, [sp, #136]                 ; 4-byte Folded Spill
	mul	w8, w11, w0
	and	w8, w8, #0x3ffff
	stp	w10, w9, [sp, #192]             ; 8-byte Folded Spill
	mul	w9, w9, w0
	and	w9, w9, #0x3ffff
	mul	w10, w10, w0
	and	w10, w10, #0x3ffff
	add	x11, x5, #6
	str	x11, [sp, #72]                  ; 8-byte Folded Spill
	ldr	w11, [x2, x11, lsl #2]
	str	w11, [sp, #188]                 ; 4-byte Folded Spill
	mul	w11, w11, w0
	and	w11, w11, #0x3ffff
	add	x12, x5, #7
	str	x12, [sp, #64]                  ; 8-byte Folded Spill
	ldr	w12, [x2, x12, lsl #2]
	str	w12, [sp, #184]                 ; 4-byte Folded Spill
	mul	w12, w12, w0
	and	w12, w12, #0x3ffff
	add	x13, x5, #8
	str	x13, [sp, #56]                  ; 8-byte Folded Spill
	ldr	w13, [x2, x13, lsl #2]
	str	w13, [sp, #180]                 ; 4-byte Folded Spill
	mul	w13, w13, w0
	and	w13, w13, #0x3ffff
	add	x14, x5, #9
	str	x14, [sp, #48]                  ; 8-byte Folded Spill
	ldr	w14, [x2, x14, lsl #2]
	str	w14, [sp, #176]                 ; 4-byte Folded Spill
	mul	w14, w14, w0
	and	w14, w14, #0x3ffff
	add	x15, x5, #10
	str	x15, [sp, #40]                  ; 8-byte Folded Spill
	ldr	w16, [x2, x15, lsl #2]
	add	x15, x5, #11
	str	x15, [sp, #32]                  ; 8-byte Folded Spill
	ldr	w17, [x2, x15, lsl #2]
	stp	w17, w16, [sp, #168]            ; 8-byte Folded Spill
	mul	w15, w16, w0
	and	w15, w15, #0x3ffff
	mul	w16, w17, w0
	and	w16, w16, #0x3ffff
	add	x17, x5, #12
	str	x17, [sp, #24]                  ; 8-byte Folded Spill
	ldr	w17, [x2, x17, lsl #2]
	str	w17, [sp, #164]                 ; 4-byte Folded Spill
	mul	w17, w17, w0
	and	w17, w17, #0x3ffff
	add	x1, x5, #13
	str	x1, [sp, #16]                   ; 8-byte Folded Spill
	ldr	w1, [x2, x1, lsl #2]
	str	w1, [sp, #160]                  ; 4-byte Folded Spill
	mul	w0, w1, w0
	and	w0, w0, #0x3ffff
	add	x1, x5, #14
	str	x1, [sp, #8]                    ; 8-byte Folded Spill
	ldr	w1, [x2, x1, lsl #2]
	mov	w3, #31153                      ; =0x79b1
	movk	w3, #3, lsl #16
	str	w1, [sp, #156]                  ; 4-byte Folded Spill
	mul	w1, w1, w3
	and	w1, w1, #0x3ffff
	add	x6, x4, w8, uxtw #2
	add	x7, x4, w9, uxtw #2
	mov	x9, x19
	mov	x19, x20
	add	x20, x4, w10, uxtw #2
	add	x22, x4, w11, uxtw #2
	add	x21, x4, w12, uxtw #2
	add	x23, x4, w13, uxtw #2
	add	x24, x4, w14, uxtw #2
	add	x25, x4, w15, uxtw #2
	add	x27, x4, w16, uxtw #2
	add	x30, x4, w17, uxtw #2
	add	x8, x4, w0, uxtw #2
	stur	x8, [x29, #-256]                ; 8-byte Folded Spill
	str	x5, [sp, #120]                  ; 8-byte Folded Spill
	add	x8, x5, #15
	str	x8, [sp]                        ; 8-byte Folded Spill
	ldr	w8, [x2, x8, lsl #2]
	str	w8, [sp, #152]                  ; 4-byte Folded Spill
	mul	w8, w8, w3
	and	w8, w8, #0x3ffff
	add	x10, x4, w1, uxtw #2
	str	x10, [sp, #264]                 ; 8-byte Folded Spill
	add	x10, x4, w8, uxtw #2
	b	LBB7_24
LBB7_22:                                ;   in Loop: Header=BB7_24 Depth=2
	mov	x6, x7
LBB7_23:                                ; %bdl.lane15.merge
                                        ;   in Loop: Header=BB7_24 Depth=2
	mov	x7, x22
	and	w11, w12, w11
	and	w12, w13, w14
	and	w11, w11, w12
	and	w12, w15, w16
	and	w12, w12, w17
	and	w11, w11, w12
	and	w12, w0, w1
	and	w12, w12, w2
	and	w12, w12, w20
	and	w11, w11, w12
	and	w8, w23, w8
	and	w8, w8, w3
	and	w8, w8, w4
	and	w8, w8, w5
	and	w8, w11, w8
	cmn	w8, #1
	mov	x22, x21
	mov	x21, x30
	mov	x23, x24
	ldp	x20, x24, [x29, #-240]          ; 16-byte Folded Reload
	mov	x30, x27
	ldur	x27, [x29, #-248]               ; 8-byte Folded Reload
	b.eq	LBB7_20
LBB7_24:                                ; %bdl.header
                                        ;   Parent Loop BB7_21 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldrsw	x11, [x28]
Lloh104:
	adrp	x4, _key@PAGE
Lloh105:
	add	x4, x4, _key@PAGEOFF
	cmn	w11, #1
	b.eq	LBB7_28
; %bb.25:                               ; %bdl.lane0.
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w8, [x4, x11, lsl #2]
	ldr	w12, [sp, #148]                 ; 4-byte Folded Reload
	cmp	w8, w12
Lloh106:
	adrp	x5, _nxt@PAGE
Lloh107:
	add	x5, x5, _nxt@PAGEOFF
	b.ne	LBB7_27
; %bb.26:                               ; %bdl.lane0.16
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w8, [x26, x11, lsl #2]
	ldr	w12, [sp, #200]                 ; 4-byte Folded Reload
	add	w12, w8, w12
	str	w12, [sp, #200]                 ; 4-byte Folded Spill
LBB7_27:                                ; %bdl.lane0.17
                                        ;   in Loop: Header=BB7_24 Depth=2
	add	x28, x5, x11, lsl #2
	b	LBB7_29
LBB7_28:                                ;   in Loop: Header=BB7_24 Depth=2
Lloh108:
	adrp	x5, _nxt@PAGE
Lloh109:
	add	x5, x5, _nxt@PAGEOFF
LBB7_29:                                ; %bdl.lane1.check
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldrsw	x12, [x9]
	cmn	w12, #1
	b.eq	LBB7_33
; %bb.30:                               ; %bdl.lane1.
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w8, [x4, x12, lsl #2]
	ldr	w9, [sp, #144]                  ; 4-byte Folded Reload
	cmp	w8, w9
	b.ne	LBB7_32
; %bb.31:                               ; %bdl.lane1.18
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w8, [x26, x12, lsl #2]
	ldr	w9, [sp, #204]                  ; 4-byte Folded Reload
	add	w9, w8, w9
	str	w9, [sp, #204]                  ; 4-byte Folded Spill
LBB7_32:                                ; %bdl.lane1.19
                                        ;   in Loop: Header=BB7_24 Depth=2
	add	x9, x5, x12, lsl #2
LBB7_33:                                ; %bdl.lane2.check
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldrsw	x13, [x19]
	cmn	w13, #1
	b.eq	LBB7_37
; %bb.34:                               ; %bdl.lane2.
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w8, [x4, x13, lsl #2]
	ldr	w14, [sp, #140]                 ; 4-byte Folded Reload
	cmp	w8, w14
	b.ne	LBB7_36
; %bb.35:                               ; %bdl.lane2.20
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w8, [x26, x13, lsl #2]
	ldr	w14, [sp, #260]                 ; 4-byte Folded Reload
	add	w14, w8, w14
	str	w14, [sp, #260]                 ; 4-byte Folded Spill
LBB7_36:                                ; %bdl.lane2.21
                                        ;   in Loop: Header=BB7_24 Depth=2
	add	x19, x5, x13, lsl #2
LBB7_37:                                ; %bdl.lane3.check
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldrsw	x14, [x6]
	cmn	w14, #1
	b.eq	LBB7_41
; %bb.38:                               ; %bdl.lane3.
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w8, [x4, x14, lsl #2]
	ldr	w15, [sp, #136]                 ; 4-byte Folded Reload
	cmp	w8, w15
	b.ne	LBB7_40
; %bb.39:                               ; %bdl.lane3.22
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w8, [x26, x14, lsl #2]
	ldr	w15, [sp, #256]                 ; 4-byte Folded Reload
	add	w15, w8, w15
	str	w15, [sp, #256]                 ; 4-byte Folded Spill
LBB7_40:                                ; %bdl.lane3.23
                                        ;   in Loop: Header=BB7_24 Depth=2
	add	x6, x5, x14, lsl #2
LBB7_41:                                ; %bdl.lane4.check
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldrsw	x15, [x7]
	cmn	w15, #1
	b.eq	LBB7_45
; %bb.42:                               ; %bdl.lane4.
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w8, [x4, x15, lsl #2]
	ldr	w16, [sp, #196]                 ; 4-byte Folded Reload
	cmp	w8, w16
	b.ne	LBB7_44
; %bb.43:                               ; %bdl.lane4.24
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w8, [x26, x15, lsl #2]
	ldr	w16, [sp, #252]                 ; 4-byte Folded Reload
	add	w16, w8, w16
	str	w16, [sp, #252]                 ; 4-byte Folded Spill
LBB7_44:                                ; %bdl.lane4.25
                                        ;   in Loop: Header=BB7_24 Depth=2
	add	x7, x5, x15, lsl #2
LBB7_45:                                ; %bdl.lane5.check
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldrsw	x16, [x20]
	cmn	w16, #1
	b.eq	LBB7_49
; %bb.46:                               ; %bdl.lane5.
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w8, [x4, x16, lsl #2]
	ldr	w17, [sp, #192]                 ; 4-byte Folded Reload
	cmp	w8, w17
	b.ne	LBB7_48
; %bb.47:                               ; %bdl.lane5.26
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w8, [x26, x16, lsl #2]
	ldr	w17, [sp, #248]                 ; 4-byte Folded Reload
	add	w17, w8, w17
	str	w17, [sp, #248]                 ; 4-byte Folded Spill
LBB7_48:                                ; %bdl.lane5.27
                                        ;   in Loop: Header=BB7_24 Depth=2
	add	x20, x5, x16, lsl #2
LBB7_49:                                ; %bdl.lane6.check
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldrsw	x17, [x22]
	cmn	w17, #1
	b.eq	LBB7_53
; %bb.50:                               ; %bdl.lane6.
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w8, [x4, x17, lsl #2]
	ldr	w0, [sp, #188]                  ; 4-byte Folded Reload
	cmp	w8, w0
	b.ne	LBB7_52
; %bb.51:                               ; %bdl.lane6.28
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w8, [x26, x17, lsl #2]
	ldr	w0, [sp, #244]                  ; 4-byte Folded Reload
	add	w0, w8, w0
	str	w0, [sp, #244]                  ; 4-byte Folded Spill
LBB7_52:                                ; %bdl.lane6.29
                                        ;   in Loop: Header=BB7_24 Depth=2
	add	x22, x5, x17, lsl #2
LBB7_53:                                ; %bdl.lane7.check
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldrsw	x0, [x21]
	cmn	w0, #1
	b.eq	LBB7_57
; %bb.54:                               ; %bdl.lane7.
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w8, [x4, x0, lsl #2]
	ldr	w1, [sp, #184]                  ; 4-byte Folded Reload
	cmp	w8, w1
	b.ne	LBB7_56
; %bb.55:                               ; %bdl.lane7.30
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w8, [x26, x0, lsl #2]
	ldr	w1, [sp, #240]                  ; 4-byte Folded Reload
	add	w1, w8, w1
	str	w1, [sp, #240]                  ; 4-byte Folded Spill
LBB7_56:                                ; %bdl.lane7.31
                                        ;   in Loop: Header=BB7_24 Depth=2
	add	x21, x5, x0, lsl #2
LBB7_57:                                ; %bdl.lane8.check
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldrsw	x1, [x23]
	cmn	w1, #1
	b.eq	LBB7_61
; %bb.58:                               ; %bdl.lane8.
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w8, [x4, x1, lsl #2]
	ldr	w2, [sp, #180]                  ; 4-byte Folded Reload
	cmp	w8, w2
	b.ne	LBB7_60
; %bb.59:                               ; %bdl.lane8.32
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w8, [x26, x1, lsl #2]
	ldr	w2, [sp, #236]                  ; 4-byte Folded Reload
	add	w2, w8, w2
	str	w2, [sp, #236]                  ; 4-byte Folded Spill
LBB7_60:                                ; %bdl.lane8.33
                                        ;   in Loop: Header=BB7_24 Depth=2
	add	x23, x5, x1, lsl #2
LBB7_61:                                ; %bdl.lane9.check
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldrsw	x2, [x24]
	cmn	w2, #1
	stur	x20, [x29, #-240]               ; 8-byte Folded Spill
	b.eq	LBB7_65
; %bb.62:                               ; %bdl.lane9.
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w8, [x4, x2, lsl #2]
	ldr	w3, [sp, #176]                  ; 4-byte Folded Reload
	cmp	w8, w3
	b.ne	LBB7_64
; %bb.63:                               ; %bdl.lane9.34
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w8, [x26, x2, lsl #2]
	ldr	w3, [sp, #232]                  ; 4-byte Folded Reload
	add	w3, w8, w3
	str	w3, [sp, #232]                  ; 4-byte Folded Spill
LBB7_64:                                ; %bdl.lane9.35
                                        ;   in Loop: Header=BB7_24 Depth=2
	add	x8, x5, x2, lsl #2
	stur	x8, [x29, #-232]                ; 8-byte Folded Spill
	b	LBB7_66
LBB7_65:                                ;   in Loop: Header=BB7_24 Depth=2
	stur	x24, [x29, #-232]               ; 8-byte Folded Spill
LBB7_66:                                ; %bdl.lane10.check
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldrsw	x20, [x25]
	cmn	w20, #1
	b.eq	LBB7_70
; %bb.67:                               ; %bdl.lane10.
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w8, [x4, x20, lsl #2]
	ldr	w3, [sp, #172]                  ; 4-byte Folded Reload
	mov	x24, x23
	cmp	w8, w3
	b.ne	LBB7_69
; %bb.68:                               ; %bdl.lane10.36
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w8, [x26, x20, lsl #2]
	ldr	w3, [sp, #228]                  ; 4-byte Folded Reload
	add	w3, w8, w3
	str	w3, [sp, #228]                  ; 4-byte Folded Spill
LBB7_69:                                ; %bdl.lane10.37
                                        ;   in Loop: Header=BB7_24 Depth=2
	add	x25, x5, x20, lsl #2
	b	LBB7_71
LBB7_70:                                ;   in Loop: Header=BB7_24 Depth=2
	mov	x24, x23
LBB7_71:                                ; %bdl.lane11.check
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldrsw	x23, [x27]
	cmn	w23, #1
	b.eq	LBB7_75
; %bb.72:                               ; %bdl.lane11.
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w8, [x4, x23, lsl #2]
	ldr	w3, [sp, #168]                  ; 4-byte Folded Reload
	cmp	w8, w3
	b.ne	LBB7_74
; %bb.73:                               ; %bdl.lane11.38
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w8, [x26, x23, lsl #2]
	ldr	w3, [sp, #224]                  ; 4-byte Folded Reload
	add	w3, w8, w3
	str	w3, [sp, #224]                  ; 4-byte Folded Spill
LBB7_74:                                ; %bdl.lane11.39
                                        ;   in Loop: Header=BB7_24 Depth=2
	add	x27, x5, x23, lsl #2
LBB7_75:                                ; %bdl.lane12.check
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldrsw	x8, [x30]
	cmn	w8, #1
	stur	x27, [x29, #-248]               ; 8-byte Folded Spill
	b.eq	LBB7_79
; %bb.76:                               ; %bdl.lane12.
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w3, [x4, x8, lsl #2]
	ldr	w4, [sp, #164]                  ; 4-byte Folded Reload
	cmp	w3, w4
	b.ne	LBB7_78
; %bb.77:                               ; %bdl.lane12.40
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w3, [x26, x8, lsl #2]
	ldr	w4, [sp, #220]                  ; 4-byte Folded Reload
	add	w4, w3, w4
	str	w4, [sp, #220]                  ; 4-byte Folded Spill
LBB7_78:                                ; %bdl.lane12.41
                                        ;   in Loop: Header=BB7_24 Depth=2
	add	x30, x5, x8, lsl #2
Lloh110:
	adrp	x4, _key@PAGE
Lloh111:
	add	x4, x4, _key@PAGEOFF
LBB7_79:                                ; %bdl.lane13.check
                                        ;   in Loop: Header=BB7_24 Depth=2
	mov	x27, x30
	ldur	x3, [x29, #-256]                ; 8-byte Folded Reload
	ldrsw	x3, [x3]
	mov	x30, x21
	cmn	w3, #1
	b.eq	LBB7_83
; %bb.80:                               ; %bdl.lane13.
                                        ;   in Loop: Header=BB7_24 Depth=2
	mov	x5, x9
	ldr	w9, [x4, x3, lsl #2]
	ldr	w4, [sp, #160]                  ; 4-byte Folded Reload
	mov	x21, x22
	cmp	w9, w4
	b.ne	LBB7_82
; %bb.81:                               ; %bdl.lane13.42
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w9, [x26, x3, lsl #2]
	ldr	w4, [sp, #216]                  ; 4-byte Folded Reload
	add	w4, w9, w4
	str	w4, [sp, #216]                  ; 4-byte Folded Spill
LBB7_82:                                ; %bdl.lane13.43
                                        ;   in Loop: Header=BB7_24 Depth=2
	mov	x22, x7
Lloh112:
	adrp	x9, _nxt@PAGE
Lloh113:
	add	x9, x9, _nxt@PAGEOFF
	add	x9, x9, x3, lsl #2
	stur	x9, [x29, #-256]                ; 8-byte Folded Spill
	mov	x9, x5
	b	LBB7_84
LBB7_83:                                ;   in Loop: Header=BB7_24 Depth=2
	mov	x21, x22
	mov	x22, x7
LBB7_84:                                ; %bdl.lane14.check
                                        ;   in Loop: Header=BB7_24 Depth=2
	mov	x7, x6
	ldr	x4, [sp, #264]                  ; 8-byte Folded Reload
	ldrsw	x4, [x4]
	cmn	w4, #1
	b.eq	LBB7_88
; %bb.85:                               ; %bdl.lane14.
                                        ;   in Loop: Header=BB7_24 Depth=2
Lloh114:
	adrp	x5, _key@PAGE
Lloh115:
	add	x5, x5, _key@PAGEOFF
	ldr	w5, [x5, x4, lsl #2]
	ldr	w6, [sp, #156]                  ; 4-byte Folded Reload
	cmp	w5, w6
	b.ne	LBB7_87
; %bb.86:                               ; %bdl.lane14.44
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w5, [x26, x4, lsl #2]
	mov	x26, x19
	ldr	w19, [sp, #212]                 ; 4-byte Folded Reload
	add	w19, w5, w19
	str	w19, [sp, #212]                 ; 4-byte Folded Spill
	mov	x19, x26
Lloh116:
	adrp	x26, _val@PAGE
Lloh117:
	add	x26, x26, _val@PAGEOFF
LBB7_87:                                ; %bdl.lane14.45
                                        ;   in Loop: Header=BB7_24 Depth=2
Lloh118:
	adrp	x5, _nxt@PAGE
Lloh119:
	add	x5, x5, _nxt@PAGEOFF
	add	x5, x5, x4, lsl #2
	str	x5, [sp, #264]                  ; 8-byte Folded Spill
LBB7_88:                                ; %bdl.lane15.check
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldrsw	x5, [x10]
	cmn	w5, #1
	b.eq	LBB7_22
; %bb.89:                               ; %bdl.lane15.
                                        ;   in Loop: Header=BB7_24 Depth=2
Lloh120:
	adrp	x10, _key@PAGE
Lloh121:
	add	x10, x10, _key@PAGEOFF
	ldr	w10, [x10, x5, lsl #2]
	ldr	w6, [sp, #152]                  ; 4-byte Folded Reload
	cmp	w10, w6
	b.ne	LBB7_91
; %bb.90:                               ; %bdl.lane15.46
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w10, [x26, x5, lsl #2]
	ldr	w6, [sp, #208]                  ; 4-byte Folded Reload
	add	w6, w10, w6
	str	w6, [sp, #208]                  ; 4-byte Folded Spill
Lloh122:
	adrp	x26, _val@PAGE
Lloh123:
	add	x26, x26, _val@PAGEOFF
LBB7_91:                                ; %bdl.lane15.47
                                        ;   in Loop: Header=BB7_24 Depth=2
	mov	x6, x7
Lloh124:
	adrp	x10, _nxt@PAGE
Lloh125:
	add	x10, x10, _nxt@PAGEOFF
	add	x10, x10, x5, lsl #2
	b	LBB7_23
LBB7_92:                                ; %bdl.o2totail.preheader
	lsr	w9, w8, #20
Lloh126:
	adrp	x13, _head@PAGE
Lloh127:
	add	x13, x13, _head@PAGEOFF
Lloh128:
	adrp	x14, _key@PAGE
Lloh129:
	add	x14, x14, _key@PAGEOFF
Lloh130:
	adrp	x15, _nxt@PAGE
Lloh131:
	add	x15, x15, _nxt@PAGEOFF
	cbnz	w9, LBB7_101
; %bb.93:                               ; %.lr.ph60.preheader
	mov	w8, w8
	b	LBB7_96
LBB7_94:                                ;   in Loop: Header=BB7_96 Depth=1
	mov	w11, #0                         ; =0x0
LBB7_95:                                ; %bdl.o2totail
                                        ;   in Loop: Header=BB7_96 Depth=1
Lloh132:
	adrp	x9, _out@PAGE
Lloh133:
	add	x9, x9, _out@PAGEOFF
	str	w11, [x9, x8, lsl #2]
	add	x8, x8, #1
	cmp	x8, #256, lsl #12               ; =1048576
	b.eq	LBB7_101
LBB7_96:                                ; %.lr.ph60
                                        ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB7_99 Depth 2
	ldr	x9, [sp, #128]                  ; 8-byte Folded Reload
	ldr	w9, [x9, x8, lsl #2]
	mul	w10, w9, w0
	and	w10, w10, #0x3ffff
	ldr	w10, [x13, w10, uxtw #2]
	cmn	w10, #1
	b.eq	LBB7_94
; %bb.97:                               ; %.lr.ph.preheader
                                        ;   in Loop: Header=BB7_96 Depth=1
	mov	w11, #0                         ; =0x0
	b	LBB7_99
LBB7_98:                                ;   in Loop: Header=BB7_99 Depth=2
	ldr	w10, [x15, w10, sxtw #2]
	cmn	w10, #1
	b.eq	LBB7_95
LBB7_99:                                ; %.lr.ph
                                        ;   Parent Loop BB7_96 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldr	w12, [x14, w10, sxtw #2]
	cmp	w12, w9
	b.ne	LBB7_98
; %bb.100:                              ;   in Loop: Header=BB7_99 Depth=2
	ldr	w12, [x26, w10, sxtw #2]
	add	w11, w12, w11
	b	LBB7_98
LBB7_101:                               ; %bdl.o2totail._crit_edge
	ldur	x8, [x29, #-96]
Lloh134:
	adrp	x9, ___stack_chk_guard@GOTPAGE
Lloh135:
	ldr	x9, [x9, ___stack_chk_guard@GOTPAGEOFF]
Lloh136:
	ldr	x9, [x9]
	cmp	x9, x8
	b.ne	LBB7_103
; %bb.102:                              ; %bdl.o2totail._crit_edge
	add	sp, sp, #448
	ldp	x29, x30, [sp, #80]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #64]             ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #48]             ; 16-byte Folded Reload
	ldp	x24, x23, [sp, #32]             ; 16-byte Folded Reload
	ldp	x26, x25, [sp, #16]             ; 16-byte Folded Reload
	ldp	x28, x27, [sp], #96             ; 16-byte Folded Reload
	ret
LBB7_103:                               ; %bdl.o2totail._crit_edge
	bl	___stack_chk_fail
	.loh AdrpAdd	Lloh90, Lloh91
	.loh AdrpLdrGotLdr	Lloh87, Lloh88, Lloh89
	.loh AdrpAdd	Lloh92, Lloh93
	.loh AdrpAdd	Lloh98, Lloh99
	.loh AdrpAdd	Lloh96, Lloh97
	.loh AdrpAdd	Lloh94, Lloh95
	.loh AdrpAdd	Lloh100, Lloh101
	.loh AdrpAdd	Lloh102, Lloh103
	.loh AdrpAdd	Lloh104, Lloh105
	.loh AdrpAdd	Lloh106, Lloh107
	.loh AdrpAdd	Lloh108, Lloh109
	.loh AdrpAdd	Lloh110, Lloh111
	.loh AdrpAdd	Lloh112, Lloh113
	.loh AdrpAdd	Lloh114, Lloh115
	.loh AdrpAdd	Lloh116, Lloh117
	.loh AdrpAdd	Lloh118, Lloh119
	.loh AdrpAdd	Lloh120, Lloh121
	.loh AdrpAdd	Lloh122, Lloh123
	.loh AdrpAdd	Lloh124, Lloh125
	.loh AdrpAdd	Lloh130, Lloh131
	.loh AdrpAdd	Lloh128, Lloh129
	.loh AdrpAdd	Lloh126, Lloh127
	.loh AdrpAdd	Lloh132, Lloh133
	.loh AdrpLdrGotLdr	Lloh134, Lloh135, Lloh136
	.cfi_endproc
                                        ; -- End function
	.section	__TEXT,__cstring,cstring_literals
l_.str:                                 ; @.str
	.asciz	"usage: %s arm rep\n"

.zerofill __DATA,__bss,_head,1048576,2  ; @head
.zerofill __DATA,__bss,_key,8388608,2   ; @key
l_.str.1:                               ; @.str.1
	.asciz	"naive"

l_.str.2:                               ; @.str.2
	.asciz	"sel"

l_.str.3:                               ; @.str.3
	.asciz	"manual8"

l_.str.4:                               ; @.str.4
	.asciz	"manual16"

l_.str.5:                               ; @.str.5
	.asciz	"bad arm %s\n"

.zerofill __DATA,__bss,_out,4194304,2   ; @out
l_.str.6:                               ; @.str.6
	.asciz	"sink=%llu\n"

l_.str.7:                               ; @.str.7
	.asciz	"%s,%d,%.3f,%.3f\n"

.zerofill __DATA,__bss,_used,4,2        ; @used
.zerofill __DATA,__bss,_val,8388608,2   ; @val
.zerofill __DATA,__bss,_nxt,8388608,2   ; @nxt
	.section	__DATA,__data
	.p2align	3, 0x0                          ; @rs
_rs:
	.quad	88172645463325252               ; 0x139408dcbbf7a44

.subsections_via_symbols
