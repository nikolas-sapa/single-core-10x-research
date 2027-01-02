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
	mov	x20, #0                         ; =0x0
	mov	w8, #16                         ; =0x10
	b	LBB5_2
LBB5_1:                                 ; %bdl.exit
                                        ;   in Loop: Header=BB5_2 Depth=1
	ldr	x20, [sp, #152]                 ; 8-byte Folded Reload
Lloh39:
	adrp	x8, _out@PAGE
Lloh40:
	add	x8, x8, _out@PAGEOFF
	ldr	w9, [sp, #280]                  ; 4-byte Folded Reload
	str	w9, [x8, x20, lsl #2]
	ldr	w9, [sp, #276]                  ; 4-byte Folded Reload
	ldp	x10, x11, [sp, #128]            ; 16-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldr	w9, [sp, #272]                  ; 4-byte Folded Reload
	str	w9, [x8, x10, lsl #2]
	ldr	w9, [sp, #268]                  ; 4-byte Folded Reload
	ldp	x10, x11, [sp, #112]            ; 16-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldr	w9, [sp, #264]                  ; 4-byte Folded Reload
	str	w9, [x8, x10, lsl #2]
	ldr	w9, [sp, #260]                  ; 4-byte Folded Reload
	ldp	x10, x11, [sp, #96]             ; 16-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldp	w9, w11, [sp, #252]             ; 8-byte Folded Reload
	str	w11, [x8, x10, lsl #2]
	ldp	x10, x11, [sp, #80]             ; 16-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldp	w9, w11, [sp, #244]             ; 8-byte Folded Reload
	str	w11, [x8, x10, lsl #2]
	ldp	x10, x11, [sp, #64]             ; 16-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldp	w9, w11, [sp, #236]             ; 8-byte Folded Reload
	str	w11, [x8, x10, lsl #2]
	ldp	x10, x11, [sp, #48]             ; 16-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldp	w9, w11, [sp, #228]             ; 8-byte Folded Reload
	str	w11, [x8, x10, lsl #2]
	ldp	x10, x11, [sp, #32]             ; 16-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldr	w9, [sp, #224]                  ; 4-byte Folded Reload
	str	w9, [x8, x10, lsl #2]
	add	x20, x20, #16
	ldr	w9, [sp, #284]                  ; 4-byte Folded Reload
	ldr	x10, [sp, #24]                  ; 8-byte Folded Reload
	str	w9, [x8, x10, lsl #2]
	ldr	x8, [sp, #144]                  ; 8-byte Folded Reload
	mov	w9, #65521                      ; =0xfff1
	movk	w9, #15, lsl #16
	cmp	x8, x9
	add	x8, x8, #16
	b.hs	LBB5_42
LBB5_2:                                 ; %bdl.o2body
                                        ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB5_4 Depth 2
	str	x8, [sp, #144]                  ; 8-byte Folded Spill
	stp	xzr, xzr, [sp, #272]            ; 16-byte Folded Spill
	stp	xzr, xzr, [sp, #256]            ; 16-byte Folded Spill
	stp	xzr, xzr, [sp, #240]            ; 16-byte Folded Spill
	stp	xzr, xzr, [sp, #224]            ; 16-byte Folded Spill
	ldr	x19, [sp, #16]                  ; 8-byte Folded Reload
	ldr	w8, [x19, x20, lsl #2]
	mov	w21, #31153                     ; =0x79b1
	movk	w21, #3, lsl #16
	str	w8, [sp, #220]                  ; 4-byte Folded Spill
	mul	w8, w8, w21
	and	w8, w8, #0x3ffff
Lloh41:
	adrp	x22, _head@PAGE
Lloh42:
	add	x22, x22, _head@PAGEOFF
	add	x0, x22, w8, uxtw #2
	orr	x8, x20, #0x1
	str	x8, [sp, #136]                  ; 8-byte Folded Spill
	ldr	w8, [x19, x8, lsl #2]
	str	w8, [sp, #216]                  ; 4-byte Folded Spill
	mul	w8, w8, w21
	and	w8, w8, #0x3ffff
	add	x5, x22, w8, uxtw #2
	orr	x8, x20, #0x2
	str	x8, [sp, #128]                  ; 8-byte Folded Spill
	ldr	w8, [x19, x8, lsl #2]
	str	w8, [sp, #212]                  ; 4-byte Folded Spill
	mul	w8, w8, w21
	and	w8, w8, #0x3ffff
	add	x23, x22, w8, uxtw #2
	orr	x8, x20, #0x3
	str	x8, [sp, #120]                  ; 8-byte Folded Spill
	ldr	w9, [x19, x8, lsl #2]
	orr	x8, x20, #0x4
	str	x8, [sp, #112]                  ; 8-byte Folded Spill
	ldr	w10, [x19, x8, lsl #2]
	mov	w8, #5                          ; =0x5
	orr	x8, x20, x8
	str	x8, [sp, #104]                  ; 8-byte Folded Spill
	ldr	w11, [x19, x8, lsl #2]
	stp	w10, w9, [sp, #204]             ; 8-byte Folded Spill
	mul	w8, w9, w21
	and	w8, w8, #0x3ffff
	mul	w9, w10, w21
	and	w9, w9, #0x3ffff
	str	w11, [sp, #200]                 ; 4-byte Folded Spill
	mul	w10, w11, w21
	and	w10, w10, #0x3ffff
	orr	x11, x20, #0x6
	str	x11, [sp, #96]                  ; 8-byte Folded Spill
	ldr	w11, [x19, x11, lsl #2]
	str	w11, [sp, #196]                 ; 4-byte Folded Spill
	mul	w11, w11, w21
	and	w11, w11, #0x3ffff
	orr	x12, x20, #0x7
	str	x12, [sp, #88]                  ; 8-byte Folded Spill
	ldr	w12, [x19, x12, lsl #2]
	str	w12, [sp, #192]                 ; 4-byte Folded Spill
	mul	w12, w12, w21
	and	w12, w12, #0x3ffff
	orr	x13, x20, #0x8
	str	x13, [sp, #80]                  ; 8-byte Folded Spill
	ldr	w13, [x19, x13, lsl #2]
	str	w13, [sp, #188]                 ; 4-byte Folded Spill
	mul	w13, w13, w21
	and	w13, w13, #0x3ffff
	mov	w14, #9                         ; =0x9
	orr	x14, x20, x14
	str	x14, [sp, #72]                  ; 8-byte Folded Spill
	ldr	w14, [x19, x14, lsl #2]
	str	w14, [sp, #184]                 ; 4-byte Folded Spill
	mul	w14, w14, w21
	and	w14, w14, #0x3ffff
	mov	w15, #10                        ; =0xa
	orr	x15, x20, x15
	str	x15, [sp, #64]                  ; 8-byte Folded Spill
	ldr	w16, [x19, x15, lsl #2]
	mov	w15, #11                        ; =0xb
	orr	x15, x20, x15
	str	x15, [sp, #56]                  ; 8-byte Folded Spill
	ldr	w17, [x19, x15, lsl #2]
	stp	w17, w16, [sp, #176]            ; 8-byte Folded Spill
	mul	w15, w16, w21
	and	w15, w15, #0x3ffff
	mul	w16, w17, w21
	and	w17, w16, #0x3ffff
	orr	x16, x20, #0xc
	str	x16, [sp, #48]                  ; 8-byte Folded Spill
	ldr	w16, [x19, x16, lsl #2]
	str	w16, [sp, #172]                 ; 4-byte Folded Spill
	mul	w16, w16, w21
	and	w1, w16, #0x3ffff
	mov	w16, #13                        ; =0xd
	orr	x16, x20, x16
	str	x16, [sp, #40]                  ; 8-byte Folded Spill
	ldr	w16, [x19, x16, lsl #2]
	str	w16, [sp, #168]                 ; 4-byte Folded Spill
	mul	w16, w16, w21
	and	w6, w16, #0x3ffff
	orr	x16, x20, #0xe
	str	x16, [sp, #32]                  ; 8-byte Folded Spill
	ldr	w16, [x19, x16, lsl #2]
	str	w16, [sp, #164]                 ; 4-byte Folded Spill
	mul	w16, w16, w21
	and	w7, w16, #0x3ffff
	add	x16, x22, w8, uxtw #2
	add	x25, x22, w9, uxtw #2
	add	x26, x22, w10, uxtw #2
	add	x27, x22, w11, uxtw #2
	add	x28, x22, w12, uxtw #2
	add	x10, x22, w13, uxtw #2
	add	x3, x22, w14, uxtw #2
	add	x4, x22, w15, uxtw #2
	add	x8, x22, w17, uxtw #2
	str	x8, [sp, #328]                  ; 8-byte Folded Spill
	add	x12, x22, w1, uxtw #2
	add	x6, x22, w6, uxtw #2
	str	x20, [sp, #152]                 ; 8-byte Folded Spill
	orr	x8, x20, #0xf
	str	x8, [sp, #24]                   ; 8-byte Folded Spill
	ldr	w8, [x19, x8, lsl #2]
	str	w8, [sp, #160]                  ; 4-byte Folded Spill
	mul	w9, w8, w21
	and	w9, w9, #0x3ffff
	add	x7, x22, w7, uxtw #2
	add	x19, x22, w9, uxtw #2
	b	LBB5_4
LBB5_3:                                 ;   in Loop: Header=BB5_4 Depth=2
	mov	x16, x13
	mov	x10, x2
	and	w20, w21, w20
	and	w21, w22, w23
	and	w20, w20, w21
	and	w21, w24, w25
	and	w21, w21, w26
	and	w20, w20, w21
	and	w21, w27, w28
	and	w21, w21, w30
	and	w14, w21, w14
	and	w14, w20, w14
	and	w9, w9, w17
	and	w9, w9, w15
	and	w9, w9, w1
	and	w9, w9, w11
	and	w9, w14, w9
	cmn	w9, #1
	ldp	x25, x23, [sp, #312]            ; 16-byte Folded Reload
	ldp	x27, x26, [sp, #296]            ; 16-byte Folded Reload
	ldr	x28, [sp, #288]                 ; 8-byte Folded Reload
	b.eq	LBB5_1
LBB5_4:                                 ; %bdl.header
                                        ;   Parent Loop BB5_2 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldrsw	x20, [x0]
	cmn	w20, #1
Lloh43:
	adrp	x1, _key@PAGE
Lloh44:
	add	x1, x1, _key@PAGEOFF
Lloh45:
	adrp	x13, _val@PAGE
Lloh46:
	add	x13, x13, _val@PAGEOFF
Lloh47:
	adrp	x17, _nxt@PAGE
Lloh48:
	add	x17, x17, _nxt@PAGEOFF
	b.eq	LBB5_6
; %bb.5:                                ; %bdl.lane0.hop
                                        ;   in Loop: Header=BB5_4 Depth=2
	lsl	x9, x20, #2
	ldr	w11, [x1, x9]
	ldr	w14, [x13, x9]
	ldr	w8, [sp, #220]                  ; 4-byte Folded Reload
	cmp	w11, w8
	csel	w11, w14, wzr, eq
	ldr	w8, [sp, #280]                  ; 4-byte Folded Reload
	add	w8, w11, w8
	str	w8, [sp, #280]                  ; 4-byte Folded Spill
	add	x0, x17, x9
LBB5_6:                                 ; %bdl.lane1.check
                                        ;   in Loop: Header=BB5_4 Depth=2
	ldrsw	x21, [x5]
	cmn	w21, #1
	b.eq	LBB5_8
; %bb.7:                                ; %bdl.lane1.hop
                                        ;   in Loop: Header=BB5_4 Depth=2
	lsl	x9, x21, #2
	ldr	w11, [x1, x9]
	ldr	w14, [x13, x9]
	ldr	w8, [sp, #216]                  ; 4-byte Folded Reload
	cmp	w11, w8
	csel	w11, w14, wzr, eq
	ldr	w8, [sp, #276]                  ; 4-byte Folded Reload
	add	w8, w11, w8
	str	w8, [sp, #276]                  ; 4-byte Folded Spill
	add	x5, x17, x9
LBB5_8:                                 ; %bdl.lane2.check
                                        ;   in Loop: Header=BB5_4 Depth=2
	ldrsw	x22, [x23]
	cmn	w22, #1
	b.eq	LBB5_10
; %bb.9:                                ; %bdl.lane2.hop
                                        ;   in Loop: Header=BB5_4 Depth=2
	lsl	x9, x22, #2
	ldr	w11, [x1, x9]
	ldr	w14, [x13, x9]
	ldr	w8, [sp, #212]                  ; 4-byte Folded Reload
	cmp	w11, w8
	csel	w11, w14, wzr, eq
	ldr	w8, [sp, #272]                  ; 4-byte Folded Reload
	add	w8, w11, w8
	str	w8, [sp, #272]                  ; 4-byte Folded Spill
	add	x8, x17, x9
	str	x8, [sp, #320]                  ; 8-byte Folded Spill
	b	LBB5_11
LBB5_10:                                ;   in Loop: Header=BB5_4 Depth=2
	str	x23, [sp, #320]                 ; 8-byte Folded Spill
LBB5_11:                                ; %bdl.lane3.check
                                        ;   in Loop: Header=BB5_4 Depth=2
	ldrsw	x23, [x16]
	cmn	w23, #1
	b.eq	LBB5_13
; %bb.12:                               ; %bdl.lane3.hop
                                        ;   in Loop: Header=BB5_4 Depth=2
	lsl	x9, x23, #2
	ldr	w11, [x1, x9]
	ldr	w14, [x13, x9]
	ldr	w8, [sp, #208]                  ; 4-byte Folded Reload
	cmp	w11, w8
	csel	w11, w14, wzr, eq
	ldr	w8, [sp, #268]                  ; 4-byte Folded Reload
	add	w8, w11, w8
	str	w8, [sp, #268]                  ; 4-byte Folded Spill
	add	x16, x17, x9
LBB5_13:                                ; %bdl.lane4.check
                                        ;   in Loop: Header=BB5_4 Depth=2
	ldrsw	x24, [x25]
	cmn	w24, #1
	b.eq	LBB5_15
; %bb.14:                               ; %bdl.lane4.hop
                                        ;   in Loop: Header=BB5_4 Depth=2
	lsl	x9, x24, #2
	ldr	w11, [x1, x9]
	ldr	w14, [x13, x9]
	ldr	w8, [sp, #204]                  ; 4-byte Folded Reload
	cmp	w11, w8
	csel	w11, w14, wzr, eq
	ldr	w8, [sp, #264]                  ; 4-byte Folded Reload
	add	w8, w11, w8
	str	w8, [sp, #264]                  ; 4-byte Folded Spill
	add	x8, x17, x9
	str	x8, [sp, #312]                  ; 8-byte Folded Spill
	b	LBB5_16
LBB5_15:                                ;   in Loop: Header=BB5_4 Depth=2
	str	x25, [sp, #312]                 ; 8-byte Folded Spill
LBB5_16:                                ; %bdl.lane5.check
                                        ;   in Loop: Header=BB5_4 Depth=2
	ldrsw	x25, [x26]
	cmn	w25, #1
	b.eq	LBB5_18
; %bb.17:                               ; %bdl.lane5.hop
                                        ;   in Loop: Header=BB5_4 Depth=2
	lsl	x9, x25, #2
	ldr	w11, [x1, x9]
	ldr	w14, [x13, x9]
	ldr	w8, [sp, #200]                  ; 4-byte Folded Reload
	cmp	w11, w8
	csel	w11, w14, wzr, eq
	ldr	w8, [sp, #260]                  ; 4-byte Folded Reload
	add	w8, w11, w8
	str	w8, [sp, #260]                  ; 4-byte Folded Spill
	add	x8, x17, x9
	str	x8, [sp, #304]                  ; 8-byte Folded Spill
	b	LBB5_19
LBB5_18:                                ;   in Loop: Header=BB5_4 Depth=2
	str	x26, [sp, #304]                 ; 8-byte Folded Spill
LBB5_19:                                ; %bdl.lane6.check
                                        ;   in Loop: Header=BB5_4 Depth=2
	ldrsw	x26, [x27]
	cmn	w26, #1
	b.eq	LBB5_21
; %bb.20:                               ; %bdl.lane6.hop
                                        ;   in Loop: Header=BB5_4 Depth=2
	lsl	x9, x26, #2
	ldr	w11, [x1, x9]
	ldr	w14, [x13, x9]
	ldr	w8, [sp, #196]                  ; 4-byte Folded Reload
	cmp	w11, w8
	csel	w11, w14, wzr, eq
	ldr	w8, [sp, #256]                  ; 4-byte Folded Reload
	add	w8, w11, w8
	str	w8, [sp, #256]                  ; 4-byte Folded Spill
	add	x8, x17, x9
	str	x8, [sp, #296]                  ; 8-byte Folded Spill
	b	LBB5_22
LBB5_21:                                ;   in Loop: Header=BB5_4 Depth=2
	str	x27, [sp, #296]                 ; 8-byte Folded Spill
LBB5_22:                                ; %bdl.lane7.check
                                        ;   in Loop: Header=BB5_4 Depth=2
	ldrsw	x27, [x28]
	cmn	w27, #1
	b.eq	LBB5_24
; %bb.23:                               ; %bdl.lane7.hop
                                        ;   in Loop: Header=BB5_4 Depth=2
	lsl	x8, x27, #2
	ldr	w9, [x1, x8]
	ldr	w11, [x13, x8]
	ldr	w14, [sp, #192]                 ; 4-byte Folded Reload
	cmp	w9, w14
	csel	w9, w11, wzr, eq
	ldr	w11, [sp, #252]                 ; 4-byte Folded Reload
	add	w11, w9, w11
	str	w11, [sp, #252]                 ; 4-byte Folded Spill
	add	x8, x17, x8
	str	x8, [sp, #288]                  ; 8-byte Folded Spill
	b	LBB5_25
LBB5_24:                                ;   in Loop: Header=BB5_4 Depth=2
	str	x28, [sp, #288]                 ; 8-byte Folded Spill
LBB5_25:                                ; %bdl.lane8.check
                                        ;   in Loop: Header=BB5_4 Depth=2
	ldrsw	x28, [x10]
	cmn	w28, #1
	b.eq	LBB5_27
; %bb.26:                               ; %bdl.lane8.hop
                                        ;   in Loop: Header=BB5_4 Depth=2
	lsl	x9, x28, #2
	ldr	w11, [x1, x9]
	ldr	w13, [x13, x9]
	ldr	w8, [sp, #188]                  ; 4-byte Folded Reload
	cmp	w11, w8
	csel	w11, w13, wzr, eq
	ldr	w8, [sp, #248]                  ; 4-byte Folded Reload
	add	w8, w11, w8
	str	w8, [sp, #248]                  ; 4-byte Folded Spill
	add	x10, x17, x9
LBB5_27:                                ; %bdl.lane9.check
                                        ;   in Loop: Header=BB5_4 Depth=2
	ldrsw	x30, [x3]
	cmn	w30, #1
	b.eq	LBB5_29
; %bb.28:                               ; %bdl.lane9.hop
                                        ;   in Loop: Header=BB5_4 Depth=2
	lsl	x9, x30, #2
	ldr	w11, [x1, x9]
Lloh49:
	adrp	x13, _val@PAGE
Lloh50:
	add	x13, x13, _val@PAGEOFF
	ldr	w14, [x13, x9]
	ldr	w8, [sp, #184]                  ; 4-byte Folded Reload
	cmp	w11, w8
	csel	w11, w14, wzr, eq
	ldr	w8, [sp, #244]                  ; 4-byte Folded Reload
	add	w8, w11, w8
	str	w8, [sp, #244]                  ; 4-byte Folded Spill
	add	x3, x17, x9
	b	LBB5_30
LBB5_29:                                ;   in Loop: Header=BB5_4 Depth=2
Lloh51:
	adrp	x13, _val@PAGE
Lloh52:
	add	x13, x13, _val@PAGEOFF
LBB5_30:                                ; %bdl.lane10.check
                                        ;   in Loop: Header=BB5_4 Depth=2
	ldrsw	x14, [x4]
	cmn	w14, #1
	b.eq	LBB5_32
; %bb.31:                               ; %bdl.lane10.hop
                                        ;   in Loop: Header=BB5_4 Depth=2
	lsl	x9, x14, #2
	ldr	w11, [x1, x9]
	ldr	w15, [x13, x9]
	ldr	w8, [sp, #180]                  ; 4-byte Folded Reload
	cmp	w11, w8
	csel	w11, w15, wzr, eq
	ldr	w8, [sp, #240]                  ; 4-byte Folded Reload
	add	w8, w11, w8
	str	w8, [sp, #240]                  ; 4-byte Folded Spill
	add	x4, x17, x9
LBB5_32:                                ; %bdl.lane11.check
                                        ;   in Loop: Header=BB5_4 Depth=2
	mov	x2, x10
	ldr	x8, [sp, #328]                  ; 8-byte Folded Reload
	ldrsw	x9, [x8]
	cmn	w9, #1
	b.eq	LBB5_34
; %bb.33:                               ; %bdl.lane11.hop
                                        ;   in Loop: Header=BB5_4 Depth=2
	lsl	x10, x9, #2
	ldr	w11, [x1, x10]
	ldr	w15, [x13, x10]
	ldr	w8, [sp, #176]                  ; 4-byte Folded Reload
	cmp	w11, w8
	csel	w11, w15, wzr, eq
	ldr	w8, [sp, #236]                  ; 4-byte Folded Reload
	add	w8, w11, w8
	str	w8, [sp, #236]                  ; 4-byte Folded Spill
	add	x8, x17, x10
LBB5_34:                                ; %bdl.lane12.check
                                        ;   in Loop: Header=BB5_4 Depth=2
	str	x8, [sp, #328]                  ; 8-byte Folded Spill
	ldrsw	x17, [x12]
	cmn	w17, #1
	b.eq	LBB5_36
; %bb.35:                               ; %bdl.lane12.hop
                                        ;   in Loop: Header=BB5_4 Depth=2
	lsl	x11, x17, #2
	ldr	w12, [x1, x11]
	ldr	w15, [x13, x11]
	ldr	w8, [sp, #172]                  ; 4-byte Folded Reload
	cmp	w12, w8
	csel	w12, w15, wzr, eq
	ldr	w8, [sp, #232]                  ; 4-byte Folded Reload
	add	w8, w12, w8
	str	w8, [sp, #232]                  ; 4-byte Folded Spill
Lloh53:
	adrp	x8, _nxt@PAGE
Lloh54:
	add	x8, x8, _nxt@PAGEOFF
	add	x12, x8, x11
LBB5_36:                                ; %bdl.lane13.check
                                        ;   in Loop: Header=BB5_4 Depth=2
	ldrsw	x15, [x6]
	cmn	w15, #1
	b.eq	LBB5_38
; %bb.37:                               ; %bdl.lane13.hop
                                        ;   in Loop: Header=BB5_4 Depth=2
	lsl	x11, x15, #2
	ldr	w1, [x1, x11]
	ldr	w6, [x13, x11]
	ldr	w8, [sp, #168]                  ; 4-byte Folded Reload
	cmp	w1, w8
	csel	w1, w6, wzr, eq
	ldr	w8, [sp, #228]                  ; 4-byte Folded Reload
	add	w8, w1, w8
	str	w8, [sp, #228]                  ; 4-byte Folded Spill
Lloh55:
	adrp	x8, _nxt@PAGE
Lloh56:
	add	x8, x8, _nxt@PAGEOFF
	add	x6, x8, x11
LBB5_38:                                ; %bdl.lane14.check
                                        ;   in Loop: Header=BB5_4 Depth=2
	mov	x13, x16
	ldrsw	x1, [x7]
	cmn	w1, #1
	b.eq	LBB5_40
; %bb.39:                               ; %bdl.lane14.hop
                                        ;   in Loop: Header=BB5_4 Depth=2
	lsl	x11, x1, #2
Lloh57:
	adrp	x8, _key@PAGE
Lloh58:
	add	x8, x8, _key@PAGEOFF
	ldr	w7, [x8, x11]
Lloh59:
	adrp	x8, _val@PAGE
Lloh60:
	add	x8, x8, _val@PAGEOFF
	ldr	w16, [x8, x11]
	ldr	w8, [sp, #164]                  ; 4-byte Folded Reload
	cmp	w7, w8
	csel	w16, w16, wzr, eq
	ldr	w8, [sp, #224]                  ; 4-byte Folded Reload
	add	w8, w16, w8
	str	w8, [sp, #224]                  ; 4-byte Folded Spill
Lloh61:
	adrp	x8, _nxt@PAGE
Lloh62:
	add	x8, x8, _nxt@PAGEOFF
	add	x7, x8, x11
LBB5_40:                                ; %bdl.lane15.check
                                        ;   in Loop: Header=BB5_4 Depth=2
	ldrsw	x11, [x19]
	cmn	w11, #1
	b.eq	LBB5_3
; %bb.41:                               ; %bdl.lane15.hop
                                        ;   in Loop: Header=BB5_4 Depth=2
	lsl	x16, x11, #2
Lloh63:
	adrp	x8, _key@PAGE
Lloh64:
	add	x8, x8, _key@PAGEOFF
	ldr	w19, [x8, x16]
Lloh65:
	adrp	x8, _val@PAGE
Lloh66:
	add	x8, x8, _val@PAGEOFF
	ldr	w8, [x8, x16]
	ldr	w10, [sp, #160]                 ; 4-byte Folded Reload
	cmp	w19, w10
	csel	w8, w8, wzr, eq
	ldr	w19, [sp, #284]                 ; 4-byte Folded Reload
	add	w19, w8, w19
	str	w19, [sp, #284]                 ; 4-byte Folded Spill
Lloh67:
	adrp	x8, _nxt@PAGE
Lloh68:
	add	x8, x8, _nxt@PAGEOFF
	add	x19, x8, x16
	b	LBB5_3
LBB5_42:                                ; %bdl.o2totail._crit_edge
	ldp	x29, x30, [sp, #416]            ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #400]            ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #384]            ; 16-byte Folded Reload
	ldp	x24, x23, [sp, #368]            ; 16-byte Folded Reload
	ldp	x26, x25, [sp, #352]            ; 16-byte Folded Reload
	ldp	x28, x27, [sp, #336]            ; 16-byte Folded Reload
	add	sp, sp, #432
	ret
	.loh AdrpAdd	Lloh39, Lloh40
	.loh AdrpAdd	Lloh41, Lloh42
	.loh AdrpAdd	Lloh47, Lloh48
	.loh AdrpAdd	Lloh45, Lloh46
	.loh AdrpAdd	Lloh43, Lloh44
	.loh AdrpAdd	Lloh49, Lloh50
	.loh AdrpAdd	Lloh51, Lloh52
	.loh AdrpAdd	Lloh53, Lloh54
	.loh AdrpAdd	Lloh55, Lloh56
	.loh AdrpAdd	Lloh61, Lloh62
	.loh AdrpAdd	Lloh59, Lloh60
	.loh AdrpAdd	Lloh57, Lloh58
	.loh AdrpAdd	Lloh67, Lloh68
	.loh AdrpAdd	Lloh65, Lloh66
	.loh AdrpAdd	Lloh63, Lloh64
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
	mov	x20, #0                         ; =0x0
	mov	w8, #16                         ; =0x10
	b	LBB6_2
LBB6_1:                                 ; %bdl.exit
                                        ;   in Loop: Header=BB6_2 Depth=1
	ldr	x20, [sp, #152]                 ; 8-byte Folded Reload
Lloh69:
	adrp	x8, _out@PAGE
Lloh70:
	add	x8, x8, _out@PAGEOFF
	ldr	w9, [sp, #280]                  ; 4-byte Folded Reload
	str	w9, [x8, x20, lsl #2]
	ldr	w9, [sp, #276]                  ; 4-byte Folded Reload
	ldp	x10, x11, [sp, #128]            ; 16-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldr	w9, [sp, #272]                  ; 4-byte Folded Reload
	str	w9, [x8, x10, lsl #2]
	ldr	w9, [sp, #268]                  ; 4-byte Folded Reload
	ldp	x10, x11, [sp, #112]            ; 16-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldr	w9, [sp, #264]                  ; 4-byte Folded Reload
	str	w9, [x8, x10, lsl #2]
	ldr	w9, [sp, #260]                  ; 4-byte Folded Reload
	ldp	x10, x11, [sp, #96]             ; 16-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldp	w9, w11, [sp, #252]             ; 8-byte Folded Reload
	str	w11, [x8, x10, lsl #2]
	ldp	x10, x11, [sp, #80]             ; 16-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldp	w9, w11, [sp, #244]             ; 8-byte Folded Reload
	str	w11, [x8, x10, lsl #2]
	ldp	x10, x11, [sp, #64]             ; 16-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldp	w9, w11, [sp, #236]             ; 8-byte Folded Reload
	str	w11, [x8, x10, lsl #2]
	ldp	x10, x11, [sp, #48]             ; 16-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldp	w9, w11, [sp, #228]             ; 8-byte Folded Reload
	str	w11, [x8, x10, lsl #2]
	ldp	x10, x11, [sp, #32]             ; 16-byte Folded Reload
	str	w9, [x8, x11, lsl #2]
	ldr	w9, [sp, #224]                  ; 4-byte Folded Reload
	str	w9, [x8, x10, lsl #2]
	add	x20, x20, #16
	ldr	w9, [sp, #284]                  ; 4-byte Folded Reload
	ldr	x10, [sp, #24]                  ; 8-byte Folded Reload
	str	w9, [x8, x10, lsl #2]
	ldr	x8, [sp, #144]                  ; 8-byte Folded Reload
	mov	w9, #65521                      ; =0xfff1
	movk	w9, #15, lsl #16
	cmp	x8, x9
	add	x8, x8, #16
	b.hs	LBB6_42
LBB6_2:                                 ; %bdl.o2body
                                        ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB6_4 Depth 2
	str	x8, [sp, #144]                  ; 8-byte Folded Spill
	stp	xzr, xzr, [sp, #272]            ; 16-byte Folded Spill
	stp	xzr, xzr, [sp, #256]            ; 16-byte Folded Spill
	stp	xzr, xzr, [sp, #240]            ; 16-byte Folded Spill
	stp	xzr, xzr, [sp, #224]            ; 16-byte Folded Spill
	ldr	x19, [sp, #16]                  ; 8-byte Folded Reload
	ldr	w8, [x19, x20, lsl #2]
	mov	w21, #31153                     ; =0x79b1
	movk	w21, #3, lsl #16
	str	w8, [sp, #220]                  ; 4-byte Folded Spill
	mul	w8, w8, w21
	and	w8, w8, #0x3ffff
Lloh71:
	adrp	x22, _head@PAGE
Lloh72:
	add	x22, x22, _head@PAGEOFF
	add	x0, x22, w8, uxtw #2
	orr	x8, x20, #0x1
	str	x8, [sp, #136]                  ; 8-byte Folded Spill
	ldr	w8, [x19, x8, lsl #2]
	str	w8, [sp, #216]                  ; 4-byte Folded Spill
	mul	w8, w8, w21
	and	w8, w8, #0x3ffff
	add	x5, x22, w8, uxtw #2
	orr	x8, x20, #0x2
	str	x8, [sp, #128]                  ; 8-byte Folded Spill
	ldr	w8, [x19, x8, lsl #2]
	str	w8, [sp, #212]                  ; 4-byte Folded Spill
	mul	w8, w8, w21
	and	w8, w8, #0x3ffff
	add	x23, x22, w8, uxtw #2
	orr	x8, x20, #0x3
	str	x8, [sp, #120]                  ; 8-byte Folded Spill
	ldr	w9, [x19, x8, lsl #2]
	orr	x8, x20, #0x4
	str	x8, [sp, #112]                  ; 8-byte Folded Spill
	ldr	w10, [x19, x8, lsl #2]
	mov	w8, #5                          ; =0x5
	orr	x8, x20, x8
	str	x8, [sp, #104]                  ; 8-byte Folded Spill
	ldr	w11, [x19, x8, lsl #2]
	stp	w10, w9, [sp, #204]             ; 8-byte Folded Spill
	mul	w8, w9, w21
	and	w8, w8, #0x3ffff
	mul	w9, w10, w21
	and	w9, w9, #0x3ffff
	str	w11, [sp, #200]                 ; 4-byte Folded Spill
	mul	w10, w11, w21
	and	w10, w10, #0x3ffff
	orr	x11, x20, #0x6
	str	x11, [sp, #96]                  ; 8-byte Folded Spill
	ldr	w11, [x19, x11, lsl #2]
	str	w11, [sp, #196]                 ; 4-byte Folded Spill
	mul	w11, w11, w21
	and	w11, w11, #0x3ffff
	orr	x12, x20, #0x7
	str	x12, [sp, #88]                  ; 8-byte Folded Spill
	ldr	w12, [x19, x12, lsl #2]
	str	w12, [sp, #192]                 ; 4-byte Folded Spill
	mul	w12, w12, w21
	and	w12, w12, #0x3ffff
	orr	x13, x20, #0x8
	str	x13, [sp, #80]                  ; 8-byte Folded Spill
	ldr	w13, [x19, x13, lsl #2]
	str	w13, [sp, #188]                 ; 4-byte Folded Spill
	mul	w13, w13, w21
	and	w13, w13, #0x3ffff
	mov	w14, #9                         ; =0x9
	orr	x14, x20, x14
	str	x14, [sp, #72]                  ; 8-byte Folded Spill
	ldr	w14, [x19, x14, lsl #2]
	str	w14, [sp, #184]                 ; 4-byte Folded Spill
	mul	w14, w14, w21
	and	w14, w14, #0x3ffff
	mov	w15, #10                        ; =0xa
	orr	x15, x20, x15
	str	x15, [sp, #64]                  ; 8-byte Folded Spill
	ldr	w16, [x19, x15, lsl #2]
	mov	w15, #11                        ; =0xb
	orr	x15, x20, x15
	str	x15, [sp, #56]                  ; 8-byte Folded Spill
	ldr	w17, [x19, x15, lsl #2]
	stp	w17, w16, [sp, #176]            ; 8-byte Folded Spill
	mul	w15, w16, w21
	and	w15, w15, #0x3ffff
	mul	w16, w17, w21
	and	w17, w16, #0x3ffff
	orr	x16, x20, #0xc
	str	x16, [sp, #48]                  ; 8-byte Folded Spill
	ldr	w16, [x19, x16, lsl #2]
	str	w16, [sp, #172]                 ; 4-byte Folded Spill
	mul	w16, w16, w21
	and	w1, w16, #0x3ffff
	mov	w16, #13                        ; =0xd
	orr	x16, x20, x16
	str	x16, [sp, #40]                  ; 8-byte Folded Spill
	ldr	w16, [x19, x16, lsl #2]
	str	w16, [sp, #168]                 ; 4-byte Folded Spill
	mul	w16, w16, w21
	and	w6, w16, #0x3ffff
	orr	x16, x20, #0xe
	str	x16, [sp, #32]                  ; 8-byte Folded Spill
	ldr	w16, [x19, x16, lsl #2]
	str	w16, [sp, #164]                 ; 4-byte Folded Spill
	mul	w16, w16, w21
	and	w7, w16, #0x3ffff
	add	x16, x22, w8, uxtw #2
	add	x25, x22, w9, uxtw #2
	add	x26, x22, w10, uxtw #2
	add	x27, x22, w11, uxtw #2
	add	x28, x22, w12, uxtw #2
	add	x10, x22, w13, uxtw #2
	add	x3, x22, w14, uxtw #2
	add	x4, x22, w15, uxtw #2
	add	x8, x22, w17, uxtw #2
	str	x8, [sp, #328]                  ; 8-byte Folded Spill
	add	x12, x22, w1, uxtw #2
	add	x6, x22, w6, uxtw #2
	str	x20, [sp, #152]                 ; 8-byte Folded Spill
	orr	x8, x20, #0xf
	str	x8, [sp, #24]                   ; 8-byte Folded Spill
	ldr	w8, [x19, x8, lsl #2]
	str	w8, [sp, #160]                  ; 4-byte Folded Spill
	mul	w9, w8, w21
	and	w9, w9, #0x3ffff
	add	x7, x22, w7, uxtw #2
	add	x19, x22, w9, uxtw #2
	b	LBB6_4
LBB6_3:                                 ;   in Loop: Header=BB6_4 Depth=2
	mov	x16, x13
	mov	x10, x2
	and	w20, w21, w20
	and	w21, w22, w23
	and	w20, w20, w21
	and	w21, w24, w25
	and	w21, w21, w26
	and	w20, w20, w21
	and	w21, w27, w28
	and	w21, w21, w30
	and	w14, w21, w14
	and	w14, w20, w14
	and	w9, w9, w17
	and	w9, w9, w15
	and	w9, w9, w1
	and	w9, w9, w11
	and	w9, w14, w9
	cmn	w9, #1
	ldp	x25, x23, [sp, #312]            ; 16-byte Folded Reload
	ldp	x27, x26, [sp, #296]            ; 16-byte Folded Reload
	ldr	x28, [sp, #288]                 ; 8-byte Folded Reload
	b.eq	LBB6_1
LBB6_4:                                 ; %bdl.header
                                        ;   Parent Loop BB6_2 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldrsw	x20, [x0]
	cmn	w20, #1
Lloh73:
	adrp	x1, _key@PAGE
Lloh74:
	add	x1, x1, _key@PAGEOFF
Lloh75:
	adrp	x13, _val@PAGE
Lloh76:
	add	x13, x13, _val@PAGEOFF
Lloh77:
	adrp	x17, _nxt@PAGE
Lloh78:
	add	x17, x17, _nxt@PAGEOFF
	b.eq	LBB6_6
; %bb.5:                                ; %bdl.lane0.hop
                                        ;   in Loop: Header=BB6_4 Depth=2
	lsl	x9, x20, #2
	ldr	w11, [x1, x9]
	ldr	w14, [x13, x9]
	ldr	w8, [sp, #220]                  ; 4-byte Folded Reload
	cmp	w11, w8
	csel	w11, w14, wzr, eq
	ldr	w8, [sp, #280]                  ; 4-byte Folded Reload
	add	w8, w11, w8
	str	w8, [sp, #280]                  ; 4-byte Folded Spill
	add	x0, x17, x9
LBB6_6:                                 ; %bdl.lane1.check
                                        ;   in Loop: Header=BB6_4 Depth=2
	ldrsw	x21, [x5]
	cmn	w21, #1
	b.eq	LBB6_8
; %bb.7:                                ; %bdl.lane1.hop
                                        ;   in Loop: Header=BB6_4 Depth=2
	lsl	x9, x21, #2
	ldr	w11, [x1, x9]
	ldr	w14, [x13, x9]
	ldr	w8, [sp, #216]                  ; 4-byte Folded Reload
	cmp	w11, w8
	csel	w11, w14, wzr, eq
	ldr	w8, [sp, #276]                  ; 4-byte Folded Reload
	add	w8, w11, w8
	str	w8, [sp, #276]                  ; 4-byte Folded Spill
	add	x5, x17, x9
LBB6_8:                                 ; %bdl.lane2.check
                                        ;   in Loop: Header=BB6_4 Depth=2
	ldrsw	x22, [x23]
	cmn	w22, #1
	b.eq	LBB6_10
; %bb.9:                                ; %bdl.lane2.hop
                                        ;   in Loop: Header=BB6_4 Depth=2
	lsl	x9, x22, #2
	ldr	w11, [x1, x9]
	ldr	w14, [x13, x9]
	ldr	w8, [sp, #212]                  ; 4-byte Folded Reload
	cmp	w11, w8
	csel	w11, w14, wzr, eq
	ldr	w8, [sp, #272]                  ; 4-byte Folded Reload
	add	w8, w11, w8
	str	w8, [sp, #272]                  ; 4-byte Folded Spill
	add	x8, x17, x9
	str	x8, [sp, #320]                  ; 8-byte Folded Spill
	b	LBB6_11
LBB6_10:                                ;   in Loop: Header=BB6_4 Depth=2
	str	x23, [sp, #320]                 ; 8-byte Folded Spill
LBB6_11:                                ; %bdl.lane3.check
                                        ;   in Loop: Header=BB6_4 Depth=2
	ldrsw	x23, [x16]
	cmn	w23, #1
	b.eq	LBB6_13
; %bb.12:                               ; %bdl.lane3.hop
                                        ;   in Loop: Header=BB6_4 Depth=2
	lsl	x9, x23, #2
	ldr	w11, [x1, x9]
	ldr	w14, [x13, x9]
	ldr	w8, [sp, #208]                  ; 4-byte Folded Reload
	cmp	w11, w8
	csel	w11, w14, wzr, eq
	ldr	w8, [sp, #268]                  ; 4-byte Folded Reload
	add	w8, w11, w8
	str	w8, [sp, #268]                  ; 4-byte Folded Spill
	add	x16, x17, x9
LBB6_13:                                ; %bdl.lane4.check
                                        ;   in Loop: Header=BB6_4 Depth=2
	ldrsw	x24, [x25]
	cmn	w24, #1
	b.eq	LBB6_15
; %bb.14:                               ; %bdl.lane4.hop
                                        ;   in Loop: Header=BB6_4 Depth=2
	lsl	x9, x24, #2
	ldr	w11, [x1, x9]
	ldr	w14, [x13, x9]
	ldr	w8, [sp, #204]                  ; 4-byte Folded Reload
	cmp	w11, w8
	csel	w11, w14, wzr, eq
	ldr	w8, [sp, #264]                  ; 4-byte Folded Reload
	add	w8, w11, w8
	str	w8, [sp, #264]                  ; 4-byte Folded Spill
	add	x8, x17, x9
	str	x8, [sp, #312]                  ; 8-byte Folded Spill
	b	LBB6_16
LBB6_15:                                ;   in Loop: Header=BB6_4 Depth=2
	str	x25, [sp, #312]                 ; 8-byte Folded Spill
LBB6_16:                                ; %bdl.lane5.check
                                        ;   in Loop: Header=BB6_4 Depth=2
	ldrsw	x25, [x26]
	cmn	w25, #1
	b.eq	LBB6_18
; %bb.17:                               ; %bdl.lane5.hop
                                        ;   in Loop: Header=BB6_4 Depth=2
	lsl	x9, x25, #2
	ldr	w11, [x1, x9]
	ldr	w14, [x13, x9]
	ldr	w8, [sp, #200]                  ; 4-byte Folded Reload
	cmp	w11, w8
	csel	w11, w14, wzr, eq
	ldr	w8, [sp, #260]                  ; 4-byte Folded Reload
	add	w8, w11, w8
	str	w8, [sp, #260]                  ; 4-byte Folded Spill
	add	x8, x17, x9
	str	x8, [sp, #304]                  ; 8-byte Folded Spill
	b	LBB6_19
LBB6_18:                                ;   in Loop: Header=BB6_4 Depth=2
	str	x26, [sp, #304]                 ; 8-byte Folded Spill
LBB6_19:                                ; %bdl.lane6.check
                                        ;   in Loop: Header=BB6_4 Depth=2
	ldrsw	x26, [x27]
	cmn	w26, #1
	b.eq	LBB6_21
; %bb.20:                               ; %bdl.lane6.hop
                                        ;   in Loop: Header=BB6_4 Depth=2
	lsl	x9, x26, #2
	ldr	w11, [x1, x9]
	ldr	w14, [x13, x9]
	ldr	w8, [sp, #196]                  ; 4-byte Folded Reload
	cmp	w11, w8
	csel	w11, w14, wzr, eq
	ldr	w8, [sp, #256]                  ; 4-byte Folded Reload
	add	w8, w11, w8
	str	w8, [sp, #256]                  ; 4-byte Folded Spill
	add	x8, x17, x9
	str	x8, [sp, #296]                  ; 8-byte Folded Spill
	b	LBB6_22
LBB6_21:                                ;   in Loop: Header=BB6_4 Depth=2
	str	x27, [sp, #296]                 ; 8-byte Folded Spill
LBB6_22:                                ; %bdl.lane7.check
                                        ;   in Loop: Header=BB6_4 Depth=2
	ldrsw	x27, [x28]
	cmn	w27, #1
	b.eq	LBB6_24
; %bb.23:                               ; %bdl.lane7.hop
                                        ;   in Loop: Header=BB6_4 Depth=2
	lsl	x8, x27, #2
	ldr	w9, [x1, x8]
	ldr	w11, [x13, x8]
	ldr	w14, [sp, #192]                 ; 4-byte Folded Reload
	cmp	w9, w14
	csel	w9, w11, wzr, eq
	ldr	w11, [sp, #252]                 ; 4-byte Folded Reload
	add	w11, w9, w11
	str	w11, [sp, #252]                 ; 4-byte Folded Spill
	add	x8, x17, x8
	str	x8, [sp, #288]                  ; 8-byte Folded Spill
	b	LBB6_25
LBB6_24:                                ;   in Loop: Header=BB6_4 Depth=2
	str	x28, [sp, #288]                 ; 8-byte Folded Spill
LBB6_25:                                ; %bdl.lane8.check
                                        ;   in Loop: Header=BB6_4 Depth=2
	ldrsw	x28, [x10]
	cmn	w28, #1
	b.eq	LBB6_27
; %bb.26:                               ; %bdl.lane8.hop
                                        ;   in Loop: Header=BB6_4 Depth=2
	lsl	x9, x28, #2
	ldr	w11, [x1, x9]
	ldr	w13, [x13, x9]
	ldr	w8, [sp, #188]                  ; 4-byte Folded Reload
	cmp	w11, w8
	csel	w11, w13, wzr, eq
	ldr	w8, [sp, #248]                  ; 4-byte Folded Reload
	add	w8, w11, w8
	str	w8, [sp, #248]                  ; 4-byte Folded Spill
	add	x10, x17, x9
LBB6_27:                                ; %bdl.lane9.check
                                        ;   in Loop: Header=BB6_4 Depth=2
	ldrsw	x30, [x3]
	cmn	w30, #1
	b.eq	LBB6_29
; %bb.28:                               ; %bdl.lane9.hop
                                        ;   in Loop: Header=BB6_4 Depth=2
	lsl	x9, x30, #2
	ldr	w11, [x1, x9]
Lloh79:
	adrp	x13, _val@PAGE
Lloh80:
	add	x13, x13, _val@PAGEOFF
	ldr	w14, [x13, x9]
	ldr	w8, [sp, #184]                  ; 4-byte Folded Reload
	cmp	w11, w8
	csel	w11, w14, wzr, eq
	ldr	w8, [sp, #244]                  ; 4-byte Folded Reload
	add	w8, w11, w8
	str	w8, [sp, #244]                  ; 4-byte Folded Spill
	add	x3, x17, x9
	b	LBB6_30
LBB6_29:                                ;   in Loop: Header=BB6_4 Depth=2
Lloh81:
	adrp	x13, _val@PAGE
Lloh82:
	add	x13, x13, _val@PAGEOFF
LBB6_30:                                ; %bdl.lane10.check
                                        ;   in Loop: Header=BB6_4 Depth=2
	ldrsw	x14, [x4]
	cmn	w14, #1
	b.eq	LBB6_32
; %bb.31:                               ; %bdl.lane10.hop
                                        ;   in Loop: Header=BB6_4 Depth=2
	lsl	x9, x14, #2
	ldr	w11, [x1, x9]
	ldr	w15, [x13, x9]
	ldr	w8, [sp, #180]                  ; 4-byte Folded Reload
	cmp	w11, w8
	csel	w11, w15, wzr, eq
	ldr	w8, [sp, #240]                  ; 4-byte Folded Reload
	add	w8, w11, w8
	str	w8, [sp, #240]                  ; 4-byte Folded Spill
	add	x4, x17, x9
LBB6_32:                                ; %bdl.lane11.check
                                        ;   in Loop: Header=BB6_4 Depth=2
	mov	x2, x10
	ldr	x8, [sp, #328]                  ; 8-byte Folded Reload
	ldrsw	x9, [x8]
	cmn	w9, #1
	b.eq	LBB6_34
; %bb.33:                               ; %bdl.lane11.hop
                                        ;   in Loop: Header=BB6_4 Depth=2
	lsl	x10, x9, #2
	ldr	w11, [x1, x10]
	ldr	w15, [x13, x10]
	ldr	w8, [sp, #176]                  ; 4-byte Folded Reload
	cmp	w11, w8
	csel	w11, w15, wzr, eq
	ldr	w8, [sp, #236]                  ; 4-byte Folded Reload
	add	w8, w11, w8
	str	w8, [sp, #236]                  ; 4-byte Folded Spill
	add	x8, x17, x10
LBB6_34:                                ; %bdl.lane12.check
                                        ;   in Loop: Header=BB6_4 Depth=2
	str	x8, [sp, #328]                  ; 8-byte Folded Spill
	ldrsw	x17, [x12]
	cmn	w17, #1
	b.eq	LBB6_36
; %bb.35:                               ; %bdl.lane12.hop
                                        ;   in Loop: Header=BB6_4 Depth=2
	lsl	x11, x17, #2
	ldr	w12, [x1, x11]
	ldr	w15, [x13, x11]
	ldr	w8, [sp, #172]                  ; 4-byte Folded Reload
	cmp	w12, w8
	csel	w12, w15, wzr, eq
	ldr	w8, [sp, #232]                  ; 4-byte Folded Reload
	add	w8, w12, w8
	str	w8, [sp, #232]                  ; 4-byte Folded Spill
Lloh83:
	adrp	x8, _nxt@PAGE
Lloh84:
	add	x8, x8, _nxt@PAGEOFF
	add	x12, x8, x11
LBB6_36:                                ; %bdl.lane13.check
                                        ;   in Loop: Header=BB6_4 Depth=2
	ldrsw	x15, [x6]
	cmn	w15, #1
	b.eq	LBB6_38
; %bb.37:                               ; %bdl.lane13.hop
                                        ;   in Loop: Header=BB6_4 Depth=2
	lsl	x11, x15, #2
	ldr	w1, [x1, x11]
	ldr	w6, [x13, x11]
	ldr	w8, [sp, #168]                  ; 4-byte Folded Reload
	cmp	w1, w8
	csel	w1, w6, wzr, eq
	ldr	w8, [sp, #228]                  ; 4-byte Folded Reload
	add	w8, w1, w8
	str	w8, [sp, #228]                  ; 4-byte Folded Spill
Lloh85:
	adrp	x8, _nxt@PAGE
Lloh86:
	add	x8, x8, _nxt@PAGEOFF
	add	x6, x8, x11
LBB6_38:                                ; %bdl.lane14.check
                                        ;   in Loop: Header=BB6_4 Depth=2
	mov	x13, x16
	ldrsw	x1, [x7]
	cmn	w1, #1
	b.eq	LBB6_40
; %bb.39:                               ; %bdl.lane14.hop
                                        ;   in Loop: Header=BB6_4 Depth=2
	lsl	x11, x1, #2
Lloh87:
	adrp	x8, _key@PAGE
Lloh88:
	add	x8, x8, _key@PAGEOFF
	ldr	w7, [x8, x11]
Lloh89:
	adrp	x8, _val@PAGE
Lloh90:
	add	x8, x8, _val@PAGEOFF
	ldr	w16, [x8, x11]
	ldr	w8, [sp, #164]                  ; 4-byte Folded Reload
	cmp	w7, w8
	csel	w16, w16, wzr, eq
	ldr	w8, [sp, #224]                  ; 4-byte Folded Reload
	add	w8, w16, w8
	str	w8, [sp, #224]                  ; 4-byte Folded Spill
Lloh91:
	adrp	x8, _nxt@PAGE
Lloh92:
	add	x8, x8, _nxt@PAGEOFF
	add	x7, x8, x11
LBB6_40:                                ; %bdl.lane15.check
                                        ;   in Loop: Header=BB6_4 Depth=2
	ldrsw	x11, [x19]
	cmn	w11, #1
	b.eq	LBB6_3
; %bb.41:                               ; %bdl.lane15.hop
                                        ;   in Loop: Header=BB6_4 Depth=2
	lsl	x16, x11, #2
Lloh93:
	adrp	x8, _key@PAGE
Lloh94:
	add	x8, x8, _key@PAGEOFF
	ldr	w19, [x8, x16]
Lloh95:
	adrp	x8, _val@PAGE
Lloh96:
	add	x8, x8, _val@PAGEOFF
	ldr	w8, [x8, x16]
	ldr	w10, [sp, #160]                 ; 4-byte Folded Reload
	cmp	w19, w10
	csel	w8, w8, wzr, eq
	ldr	w19, [sp, #284]                 ; 4-byte Folded Reload
	add	w19, w8, w19
	str	w19, [sp, #284]                 ; 4-byte Folded Spill
Lloh97:
	adrp	x8, _nxt@PAGE
Lloh98:
	add	x8, x8, _nxt@PAGEOFF
	add	x19, x8, x16
	b	LBB6_3
LBB6_42:                                ; %bdl.o2totail._crit_edge
	ldp	x29, x30, [sp, #416]            ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #400]            ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #384]            ; 16-byte Folded Reload
	ldp	x24, x23, [sp, #368]            ; 16-byte Folded Reload
	ldp	x26, x25, [sp, #352]            ; 16-byte Folded Reload
	ldp	x28, x27, [sp, #336]            ; 16-byte Folded Reload
	add	sp, sp, #432
	ret
	.loh AdrpAdd	Lloh69, Lloh70
	.loh AdrpAdd	Lloh71, Lloh72
	.loh AdrpAdd	Lloh77, Lloh78
	.loh AdrpAdd	Lloh75, Lloh76
	.loh AdrpAdd	Lloh73, Lloh74
	.loh AdrpAdd	Lloh79, Lloh80
	.loh AdrpAdd	Lloh81, Lloh82
	.loh AdrpAdd	Lloh83, Lloh84
	.loh AdrpAdd	Lloh85, Lloh86
	.loh AdrpAdd	Lloh91, Lloh92
	.loh AdrpAdd	Lloh89, Lloh90
	.loh AdrpAdd	Lloh87, Lloh88
	.loh AdrpAdd	Lloh97, Lloh98
	.loh AdrpAdd	Lloh95, Lloh96
	.loh AdrpAdd	Lloh93, Lloh94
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
	sub	sp, sp, #480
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
Lloh99:
	adrp	x8, ___stack_chk_guard@GOTPAGE
Lloh100:
	ldr	x8, [x8, ___stack_chk_guard@GOTPAGEOFF]
Lloh101:
	ldr	x8, [x8]
	stur	x8, [x29, #-96]
	mov	w8, #1048576                    ; =0x100000
	mov	w19, w1
	ubfiz	x21, x1, #2, #32
	and	x26, x19, #0x1c
	and	x9, x21, #0x3fffffff0
	str	x0, [sp, #136]                  ; 8-byte Folded Spill
	add	x24, x0, x9
	sub	x28, x29, #224
	add	x27, x28, x9
	and	x9, x19, #0xffffffffffffffe3
	stp	x1, x9, [x29, #-240]            ; 16-byte Folded Spill
	sub	x20, x29, #160
	udiv	w25, w8, w1
LBB7_1:                                 ; %.preheader14.preheader
                                        ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB7_7 Depth 2
                                        ;     Child Loop BB7_9 Depth 2
	mul	x23, x22, x19
	sub	x0, x29, #160
	mov	x1, x21
	bl	_bzero
	ldr	x8, [sp, #136]                  ; 8-byte Folded Reload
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
Lloh102:
	adrp	x14, _head@PAGE
Lloh103:
	add	x14, x14, _head@PAGEOFF
	ldr	w9, [x14, w9, uxtw #2]
	ldr	w10, [x14, w10, uxtw #2]
	ldr	w11, [x14, w11, uxtw #2]
	ldr	w12, [x14, w12, uxtw #2]
	stp	w9, w10, [x29, #-224]
	stp	w11, w12, [x29, #-216]
	cmp	x26, #4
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
	cmp	x26, #8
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
	cmp	x26, #12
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
	cmp	x19, x26
	b.eq	LBB7_8
; %bb.6:                                ; %.preheader14.preheader97
                                        ;   in Loop: Header=BB7_1 Depth=1
	ldur	x9, [x29, #-232]                ; 8-byte Folded Reload
	mov	x10, x27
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
Lloh104:
	adrp	x11, _out@PAGE
Lloh105:
	add	x11, x11, _out@PAGEOFF
	madd	x0, x21, x22, x11
Lloh106:
	adrp	x14, _val@PAGE
Lloh107:
	add	x14, x14, _val@PAGEOFF
Lloh108:
	adrp	x15, _key@PAGE
Lloh109:
	add	x15, x15, _key@PAGEOFF
Lloh110:
	adrp	x23, _nxt@PAGE
Lloh111:
	add	x23, x23, _nxt@PAGEOFF
LBB7_9:                                 ; %.preheader.preheader
                                        ;   Parent Loop BB7_1 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldrsw	x11, [x28, x9, lsl #2]
	cmn	w11, #1
	b.eq	LBB7_12
; %bb.10:                               ;   in Loop: Header=BB7_9 Depth=2
	ldr	w12, [x8, x9, lsl #2]
	ldr	w13, [x15, x11, lsl #2]
	cmp	w13, w12
	b.ne	LBB7_13
; %bb.11:                               ;   in Loop: Header=BB7_9 Depth=2
	ldr	w12, [x14, x11, lsl #2]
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
	ldr	w11, [x23, x11, lsl #2]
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
	ldur	x8, [x29, #-240]                ; 8-byte Folded Reload
	mul	w8, w25, w8
	mov	w9, #1048560                    ; =0xffff0
	cmp	w8, w9
	mov	w13, #31153                     ; =0x79b1
	movk	w13, #3, lsl #16
Lloh112:
	adrp	x14, _head@PAGE
Lloh113:
	add	x14, x14, _head@PAGEOFF
	b.hi	LBB7_55
; %bb.19:                               ; %bdl.o2body.preheader
	umull	x10, w25, w19
	b	LBB7_21
LBB7_20:                                ; %bdl.exit
                                        ;   in Loop: Header=BB7_21 Depth=1
Lloh114:
	adrp	x9, _out@PAGE
Lloh115:
	add	x9, x9, _out@PAGEOFF
	ldp	x11, x10, [sp, #120]            ; 16-byte Folded Reload
	ldr	w8, [sp, #212]                  ; 4-byte Folded Reload
	str	w8, [x9, x10, lsl #2]
	ldr	w8, [sp, #216]                  ; 4-byte Folded Reload
	str	w8, [x9, x11, lsl #2]
	add	x8, x10, #16
	ldr	x11, [sp, #112]                 ; 8-byte Folded Reload
	str	w22, [x9, x11, lsl #2]
	ldr	x11, [sp, #104]                 ; 8-byte Folded Reload
	str	w21, [x9, x11, lsl #2]
	ldp	x12, x11, [sp, #88]             ; 16-byte Folded Reload
	str	w24, [x9, x11, lsl #2]
	ldr	w11, [sp, #260]                 ; 4-byte Folded Reload
	str	w11, [x9, x12, lsl #2]
	ldr	w11, [sp, #256]                 ; 4-byte Folded Reload
	ldp	x12, x13, [sp, #72]             ; 16-byte Folded Reload
	str	w11, [x9, x13, lsl #2]
	ldr	w11, [sp, #252]                 ; 4-byte Folded Reload
	str	w11, [x9, x12, lsl #2]
	ldr	w11, [sp, #248]                 ; 4-byte Folded Reload
	ldp	x12, x13, [sp, #56]             ; 16-byte Folded Reload
	str	w11, [x9, x13, lsl #2]
	ldr	w11, [sp, #244]                 ; 4-byte Folded Reload
	str	w11, [x9, x12, lsl #2]
	ldr	w11, [sp, #240]                 ; 4-byte Folded Reload
	ldp	x12, x13, [sp, #40]             ; 16-byte Folded Reload
	str	w11, [x9, x13, lsl #2]
	ldr	w11, [sp, #236]                 ; 4-byte Folded Reload
	str	w11, [x9, x12, lsl #2]
	ldr	w11, [sp, #232]                 ; 4-byte Folded Reload
	ldp	x12, x13, [sp, #24]             ; 16-byte Folded Reload
	str	w11, [x9, x13, lsl #2]
	ldr	w11, [sp, #228]                 ; 4-byte Folded Reload
	str	w11, [x9, x12, lsl #2]
	ldr	w11, [sp, #224]                 ; 4-byte Folded Reload
	ldp	x12, x13, [sp, #8]              ; 16-byte Folded Reload
	str	w11, [x9, x13, lsl #2]
	ldr	w11, [sp, #220]                 ; 4-byte Folded Reload
	str	w11, [x9, x12, lsl #2]
	mov	w9, #65505                      ; =0xffe1
	movk	w9, #15, lsl #16
	cmp	x10, x9
	mov	x10, x8
	mov	w13, #31153                     ; =0x79b1
	movk	w13, #3, lsl #16
Lloh116:
	adrp	x14, _head@PAGE
Lloh117:
	add	x14, x14, _head@PAGEOFF
	b.hs	LBB7_55
LBB7_21:                                ; %bdl.o2body
                                        ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB7_23 Depth 2
	stp	xzr, xzr, [sp, #216]            ; 16-byte Folded Spill
	mov	w22, #0                         ; =0x0
	mov	w21, #0                         ; =0x0
	mov	w24, #0                         ; =0x0
	stp	xzr, xzr, [sp, #248]            ; 16-byte Folded Spill
	stp	xzr, xzr, [sp, #232]            ; 16-byte Folded Spill
	ldr	x2, [sp, #136]                  ; 8-byte Folded Reload
	ldr	w8, [x2, x10, lsl #2]
	stp	w8, wzr, [sp, #208]             ; 8-byte Folded Spill
	mul	w8, w8, w13
	and	w8, w8, #0x3ffff
	add	x6, x14, w8, uxtw #2
	add	x8, x10, #1
	str	x8, [sp, #120]                  ; 8-byte Folded Spill
	ldr	w8, [x2, x8, lsl #2]
	str	w8, [sp, #204]                  ; 4-byte Folded Spill
	mul	w8, w8, w13
	and	w8, w8, #0x3ffff
	add	x7, x14, w8, uxtw #2
	add	x8, x10, #2
	str	x8, [sp, #112]                  ; 8-byte Folded Spill
	ldr	w8, [x2, x8, lsl #2]
	str	w8, [sp, #200]                  ; 4-byte Folded Spill
	mul	w8, w8, w13
	and	w8, w8, #0x3ffff
	add	x19, x14, w8, uxtw #2
	add	x8, x10, #3
	str	x8, [sp, #104]                  ; 8-byte Folded Spill
	ldr	w9, [x2, x8, lsl #2]
	add	x8, x10, #4
	str	x8, [sp, #96]                   ; 8-byte Folded Spill
	ldr	w11, [x2, x8, lsl #2]
	add	x8, x10, #5
	str	x8, [sp, #88]                   ; 8-byte Folded Spill
	ldr	w12, [x2, x8, lsl #2]
	stp	w11, w9, [sp, #192]             ; 8-byte Folded Spill
	mul	w8, w9, w13
	and	w8, w8, #0x3ffff
	mul	w9, w11, w13
	and	w9, w9, #0x3ffff
	mov	x5, x10
	mul	w10, w12, w13
	and	w10, w10, #0x3ffff
	add	x11, x5, #6
	str	x11, [sp, #80]                  ; 8-byte Folded Spill
	ldr	w11, [x2, x11, lsl #2]
	stp	w11, w12, [sp, #184]            ; 8-byte Folded Spill
	mul	w11, w11, w13
	and	w11, w11, #0x3ffff
	add	x12, x5, #7
	str	x12, [sp, #72]                  ; 8-byte Folded Spill
	ldr	w12, [x2, x12, lsl #2]
	str	w12, [sp, #180]                 ; 4-byte Folded Spill
	mul	w12, w12, w13
	and	w12, w12, #0x3ffff
	add	x15, x5, #8
	str	x15, [sp, #64]                  ; 8-byte Folded Spill
	ldr	w15, [x2, x15, lsl #2]
	str	w15, [sp, #176]                 ; 4-byte Folded Spill
	mul	w13, w15, w13
	and	w13, w13, #0x3ffff
	add	x15, x5, #9
	str	x15, [sp, #56]                  ; 8-byte Folded Spill
	ldr	w15, [x2, x15, lsl #2]
	mov	w3, #31153                      ; =0x79b1
	movk	w3, #3, lsl #16
	mov	x4, x14
	str	w15, [sp, #172]                 ; 4-byte Folded Spill
	mul	w14, w15, w3
	and	w14, w14, #0x3ffff
	add	x15, x5, #10
	str	x15, [sp, #48]                  ; 8-byte Folded Spill
	ldr	w16, [x2, x15, lsl #2]
	add	x15, x5, #11
	str	x15, [sp, #40]                  ; 8-byte Folded Spill
	ldr	w17, [x2, x15, lsl #2]
	stp	w17, w16, [sp, #164]            ; 8-byte Folded Spill
	mul	w15, w16, w3
	and	w15, w15, #0x3ffff
	mul	w16, w17, w3
	and	w16, w16, #0x3ffff
	add	x17, x5, #12
	str	x17, [sp, #32]                  ; 8-byte Folded Spill
	ldr	w17, [x2, x17, lsl #2]
	str	w17, [sp, #160]                 ; 4-byte Folded Spill
	mul	w17, w17, w3
	and	w17, w17, #0x3ffff
	add	x0, x5, #13
	str	x0, [sp, #24]                   ; 8-byte Folded Spill
	ldr	w0, [x2, x0, lsl #2]
	str	w0, [sp, #156]                  ; 4-byte Folded Spill
	mul	w0, w0, w3
	and	w0, w0, #0x3ffff
	add	x1, x5, #14
	str	x1, [sp, #16]                   ; 8-byte Folded Spill
	ldr	w1, [x2, x1, lsl #2]
	str	w1, [sp, #152]                  ; 4-byte Folded Spill
	mul	w1, w1, w3
	and	w1, w1, #0x3ffff
	add	x20, x4, w8, uxtw #2
	add	x25, x4, w9, uxtw #2
	add	x26, x4, w10, uxtw #2
	add	x27, x4, w11, uxtw #2
	add	x9, x4, w12, uxtw #2
	add	x11, x4, w13, uxtw #2
	add	x8, x4, w14, uxtw #2
	stp	x8, x9, [x29, #-240]            ; 16-byte Folded Spill
	add	x8, x4, w15, uxtw #2
	stur	x8, [x29, #-248]                ; 8-byte Folded Spill
	add	x8, x4, w16, uxtw #2
	str	x8, [sp, #264]                  ; 8-byte Folded Spill
	add	x12, x4, w17, uxtw #2
	add	x13, x4, w0, uxtw #2
	str	x5, [sp, #128]                  ; 8-byte Folded Spill
	add	x8, x5, #15
	str	x8, [sp, #8]                    ; 8-byte Folded Spill
	ldr	w8, [x2, x8, lsl #2]
	str	w8, [sp, #148]                  ; 4-byte Folded Spill
	mul	w8, w8, w3
	and	w8, w8, #0x3ffff
	add	x14, x4, w1, uxtw #2
	add	x15, x4, w8, uxtw #2
	b	LBB7_23
LBB7_22:                                ;   in Loop: Header=BB7_23 Depth=2
	mov	x19, x26
	mov	x11, x25
	and	w16, w17, w16
	and	w17, w0, w1
	and	w16, w16, w17
	and	w17, w2, w3
	and	w17, w17, w4
	and	w16, w16, w17
	and	w17, w5, w6
	and	w17, w17, w7
	and	w9, w17, w9
	and	w9, w16, w9
	and	w8, w23, w8
	and	w8, w8, w30
	and	w8, w8, w28
	and	w8, w8, w20
	and	w8, w9, w8
	cmn	w8, #1
	ldur	x6, [x29, #-256]                ; 8-byte Folded Reload
	ldp	x7, x25, [sp, #288]             ; 16-byte Folded Reload
Lloh118:
	adrp	x23, _nxt@PAGE
Lloh119:
	add	x23, x23, _nxt@PAGEOFF
	mov	x26, x27
	ldp	x20, x27, [sp, #272]            ; 16-byte Folded Reload
	b.eq	LBB7_20
LBB7_23:                                ; %bdl.header
                                        ;   Parent Loop BB7_21 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldrsw	x16, [x6]
	cmn	w16, #1
Lloh120:
	adrp	x28, _val@PAGE
Lloh121:
	add	x28, x28, _val@PAGEOFF
Lloh122:
	adrp	x30, _key@PAGE
Lloh123:
	add	x30, x30, _key@PAGEOFF
	b.eq	LBB7_25
; %bb.24:                               ; %bdl.lane0.hop
                                        ;   in Loop: Header=BB7_23 Depth=2
	lsl	x8, x16, #2
	ldr	w9, [x30, x8]
	ldr	w17, [x28, x8]
	ldr	w10, [sp, #208]                 ; 4-byte Folded Reload
	cmp	w9, w10
	csel	w9, w17, wzr, eq
	ldr	w10, [sp, #212]                 ; 4-byte Folded Reload
	add	w10, w9, w10
	str	w10, [sp, #212]                 ; 4-byte Folded Spill
	add	x6, x23, x8
LBB7_25:                                ; %bdl.lane1.check
                                        ;   in Loop: Header=BB7_23 Depth=2
	ldrsw	x17, [x7]
	cmn	w17, #1
	b.eq	LBB7_27
; %bb.26:                               ; %bdl.lane1.hop
                                        ;   in Loop: Header=BB7_23 Depth=2
	lsl	x8, x17, #2
	ldr	w9, [x30, x8]
	ldr	w0, [x28, x8]
	ldr	w10, [sp, #204]                 ; 4-byte Folded Reload
	cmp	w9, w10
	csel	w9, w0, wzr, eq
	ldr	w10, [sp, #216]                 ; 4-byte Folded Reload
	add	w10, w9, w10
	str	w10, [sp, #216]                 ; 4-byte Folded Spill
	add	x7, x23, x8
LBB7_27:                                ; %bdl.lane2.check
                                        ;   in Loop: Header=BB7_23 Depth=2
	ldrsw	x0, [x19]
	cmn	w0, #1
	b.eq	LBB7_29
; %bb.28:                               ; %bdl.lane2.hop
                                        ;   in Loop: Header=BB7_23 Depth=2
	lsl	x8, x0, #2
	ldr	w9, [x30, x8]
	ldr	w1, [x28, x8]
	ldr	w10, [sp, #200]                 ; 4-byte Folded Reload
	cmp	w9, w10
	csel	w9, w1, wzr, eq
	add	w22, w9, w22
	add	x19, x23, x8
LBB7_29:                                ; %bdl.lane3.check
                                        ;   in Loop: Header=BB7_23 Depth=2
	ldrsw	x1, [x20]
	cmn	w1, #1
	b.eq	LBB7_31
; %bb.30:                               ; %bdl.lane3.hop
                                        ;   in Loop: Header=BB7_23 Depth=2
	lsl	x8, x1, #2
	ldr	w9, [x30, x8]
	ldr	w2, [x28, x8]
	ldr	w10, [sp, #196]                 ; 4-byte Folded Reload
	cmp	w9, w10
	csel	w9, w2, wzr, eq
	add	w21, w9, w21
	add	x20, x23, x8
LBB7_31:                                ; %bdl.lane4.check
                                        ;   in Loop: Header=BB7_23 Depth=2
	ldrsw	x2, [x25]
	cmn	w2, #1
	b.eq	LBB7_33
; %bb.32:                               ; %bdl.lane4.hop
                                        ;   in Loop: Header=BB7_23 Depth=2
	lsl	x8, x2, #2
	ldr	w9, [x30, x8]
	ldr	w3, [x28, x8]
	ldr	w10, [sp, #192]                 ; 4-byte Folded Reload
	cmp	w9, w10
	csel	w9, w3, wzr, eq
	add	w24, w9, w24
	add	x25, x23, x8
LBB7_33:                                ; %bdl.lane5.check
                                        ;   in Loop: Header=BB7_23 Depth=2
	ldrsw	x3, [x26]
	cmn	w3, #1
	b.eq	LBB7_35
; %bb.34:                               ; %bdl.lane5.hop
                                        ;   in Loop: Header=BB7_23 Depth=2
	lsl	x8, x3, #2
	ldr	w9, [x30, x8]
	ldr	w4, [x28, x8]
	ldr	w10, [sp, #188]                 ; 4-byte Folded Reload
	cmp	w9, w10
	csel	w9, w4, wzr, eq
	ldr	w10, [sp, #260]                 ; 4-byte Folded Reload
	add	w10, w9, w10
	str	w10, [sp, #260]                 ; 4-byte Folded Spill
	add	x26, x23, x8
LBB7_35:                                ; %bdl.lane6.check
                                        ;   in Loop: Header=BB7_23 Depth=2
	ldrsw	x4, [x27]
	cmn	w4, #1
	b.eq	LBB7_37
; %bb.36:                               ; %bdl.lane6.hop
                                        ;   in Loop: Header=BB7_23 Depth=2
	lsl	x8, x4, #2
	ldr	w9, [x30, x8]
	ldr	w5, [x28, x8]
	ldr	w10, [sp, #184]                 ; 4-byte Folded Reload
	cmp	w9, w10
	csel	w9, w5, wzr, eq
	ldr	w10, [sp, #256]                 ; 4-byte Folded Reload
	add	w10, w9, w10
	str	w10, [sp, #256]                 ; 4-byte Folded Spill
	add	x27, x23, x8
LBB7_37:                                ; %bdl.lane7.check
                                        ;   in Loop: Header=BB7_23 Depth=2
	stur	x6, [x29, #-256]                ; 8-byte Folded Spill
	ldur	x8, [x29, #-232]                ; 8-byte Folded Reload
	ldrsw	x5, [x8]
	cmn	w5, #1
	str	x25, [sp, #296]                 ; 8-byte Folded Spill
	b.eq	LBB7_39
; %bb.38:                               ; %bdl.lane7.hop
                                        ;   in Loop: Header=BB7_23 Depth=2
	lsl	x8, x5, #2
	ldr	w9, [x30, x8]
	ldr	w6, [x28, x8]
	ldr	w10, [sp, #180]                 ; 4-byte Folded Reload
	cmp	w9, w10
	csel	w9, w6, wzr, eq
	ldr	w10, [sp, #252]                 ; 4-byte Folded Reload
	add	w10, w9, w10
	str	w10, [sp, #252]                 ; 4-byte Folded Spill
	add	x8, x23, x8
LBB7_39:                                ; %bdl.lane8.check
                                        ;   in Loop: Header=BB7_23 Depth=2
	stur	x8, [x29, #-232]                ; 8-byte Folded Spill
	str	x7, [sp, #288]                  ; 8-byte Folded Spill
	ldrsw	x6, [x11]
	cmn	w6, #1
	b.eq	LBB7_41
; %bb.40:                               ; %bdl.lane8.hop
                                        ;   in Loop: Header=BB7_23 Depth=2
	lsl	x8, x6, #2
	ldr	w9, [x30, x8]
	ldr	w7, [x28, x8]
	ldr	w10, [sp, #176]                 ; 4-byte Folded Reload
	cmp	w9, w10
	csel	w9, w7, wzr, eq
	ldr	w10, [sp, #248]                 ; 4-byte Folded Reload
	add	w10, w9, w10
	str	w10, [sp, #248]                 ; 4-byte Folded Spill
	add	x11, x23, x8
LBB7_41:                                ; %bdl.lane9.check
                                        ;   in Loop: Header=BB7_23 Depth=2
	stp	x20, x27, [sp, #272]            ; 16-byte Folded Spill
	ldur	x8, [x29, #-240]                ; 8-byte Folded Reload
	ldrsw	x7, [x8]
	mov	x27, x26
	cmn	w7, #1
	b.eq	LBB7_43
; %bb.42:                               ; %bdl.lane9.hop
                                        ;   in Loop: Header=BB7_23 Depth=2
	lsl	x8, x7, #2
	ldr	w9, [x30, x8]
	ldr	w20, [x28, x8]
	ldr	w10, [sp, #172]                 ; 4-byte Folded Reload
	cmp	w9, w10
	csel	w9, w20, wzr, eq
	ldr	w10, [sp, #244]                 ; 4-byte Folded Reload
	add	w10, w9, w10
	str	w10, [sp, #244]                 ; 4-byte Folded Spill
	add	x8, x23, x8
LBB7_43:                                ; %bdl.lane10.check
                                        ;   in Loop: Header=BB7_23 Depth=2
	stur	x8, [x29, #-240]                ; 8-byte Folded Spill
	mov	x26, x19
	ldur	x8, [x29, #-248]                ; 8-byte Folded Reload
	ldrsw	x9, [x8]
	cmn	w9, #1
	b.eq	LBB7_45
; %bb.44:                               ; %bdl.lane10.hop
                                        ;   in Loop: Header=BB7_23 Depth=2
	lsl	x8, x9, #2
	ldr	w10, [x30, x8]
	ldr	w20, [x28, x8]
	ldr	w19, [sp, #168]                 ; 4-byte Folded Reload
	cmp	w10, w19
	csel	w10, w20, wzr, eq
	ldr	w19, [sp, #240]                 ; 4-byte Folded Reload
	add	w19, w10, w19
	str	w19, [sp, #240]                 ; 4-byte Folded Spill
	add	x8, x23, x8
LBB7_45:                                ; %bdl.lane11.check
                                        ;   in Loop: Header=BB7_23 Depth=2
	stur	x8, [x29, #-248]                ; 8-byte Folded Spill
	mov	x25, x11
	ldr	x8, [sp, #264]                  ; 8-byte Folded Reload
	ldrsw	x23, [x8]
	cmn	w23, #1
	b.eq	LBB7_47
; %bb.46:                               ; %bdl.lane11.hop
                                        ;   in Loop: Header=BB7_23 Depth=2
	lsl	x8, x23, #2
	ldr	w11, [x30, x8]
	ldr	w20, [x28, x8]
	ldr	w10, [sp, #164]                 ; 4-byte Folded Reload
	cmp	w11, w10
	csel	w11, w20, wzr, eq
	ldr	w10, [sp, #236]                 ; 4-byte Folded Reload
	add	w10, w11, w10
	str	w10, [sp, #236]                 ; 4-byte Folded Spill
Lloh124:
	adrp	x10, _nxt@PAGE
Lloh125:
	add	x10, x10, _nxt@PAGEOFF
	add	x8, x10, x8
	str	x8, [sp, #264]                  ; 8-byte Folded Spill
LBB7_47:                                ; %bdl.lane12.check
                                        ;   in Loop: Header=BB7_23 Depth=2
	ldrsw	x8, [x12]
	cmn	w8, #1
	b.eq	LBB7_49
; %bb.48:                               ; %bdl.lane12.hop
                                        ;   in Loop: Header=BB7_23 Depth=2
	lsl	x12, x8, #2
	ldr	w20, [x30, x12]
	ldr	w28, [x28, x12]
	ldr	w10, [sp, #160]                 ; 4-byte Folded Reload
	cmp	w20, w10
	csel	w20, w28, wzr, eq
	ldr	w10, [sp, #232]                 ; 4-byte Folded Reload
	add	w10, w20, w10
	str	w10, [sp, #232]                 ; 4-byte Folded Spill
Lloh126:
	adrp	x10, _nxt@PAGE
Lloh127:
	add	x10, x10, _nxt@PAGEOFF
	add	x12, x10, x12
LBB7_49:                                ; %bdl.lane13.check
                                        ;   in Loop: Header=BB7_23 Depth=2
	ldrsw	x30, [x13]
	cmn	w30, #1
	b.eq	LBB7_51
; %bb.50:                               ; %bdl.lane13.hop
                                        ;   in Loop: Header=BB7_23 Depth=2
	lsl	x13, x30, #2
Lloh128:
	adrp	x10, _key@PAGE
Lloh129:
	add	x10, x10, _key@PAGEOFF
	ldr	w20, [x10, x13]
Lloh130:
	adrp	x10, _val@PAGE
Lloh131:
	add	x10, x10, _val@PAGEOFF
	ldr	w28, [x10, x13]
	ldr	w10, [sp, #156]                 ; 4-byte Folded Reload
	cmp	w20, w10
	csel	w20, w28, wzr, eq
	ldr	w10, [sp, #228]                 ; 4-byte Folded Reload
	add	w10, w20, w10
	str	w10, [sp, #228]                 ; 4-byte Folded Spill
Lloh132:
	adrp	x10, _nxt@PAGE
Lloh133:
	add	x10, x10, _nxt@PAGEOFF
	add	x13, x10, x13
LBB7_51:                                ; %bdl.lane14.check
                                        ;   in Loop: Header=BB7_23 Depth=2
	ldrsw	x28, [x14]
	cmn	w28, #1
	b.eq	LBB7_53
; %bb.52:                               ; %bdl.lane14.hop
                                        ;   in Loop: Header=BB7_23 Depth=2
	lsl	x14, x28, #2
Lloh134:
	adrp	x10, _key@PAGE
Lloh135:
	add	x10, x10, _key@PAGEOFF
	ldr	w20, [x10, x14]
Lloh136:
	adrp	x10, _val@PAGE
Lloh137:
	add	x10, x10, _val@PAGEOFF
	ldr	w19, [x10, x14]
	ldr	w10, [sp, #152]                 ; 4-byte Folded Reload
	cmp	w20, w10
	csel	w19, w19, wzr, eq
	ldr	w10, [sp, #224]                 ; 4-byte Folded Reload
	add	w10, w19, w10
	str	w10, [sp, #224]                 ; 4-byte Folded Spill
Lloh138:
	adrp	x10, _nxt@PAGE
Lloh139:
	add	x10, x10, _nxt@PAGEOFF
	add	x14, x10, x14
LBB7_53:                                ; %bdl.lane15.check
                                        ;   in Loop: Header=BB7_23 Depth=2
	ldrsw	x20, [x15]
	cmn	w20, #1
	b.eq	LBB7_22
; %bb.54:                               ; %bdl.lane15.hop
                                        ;   in Loop: Header=BB7_23 Depth=2
	lsl	x15, x20, #2
Lloh140:
	adrp	x10, _key@PAGE
Lloh141:
	add	x10, x10, _key@PAGEOFF
	ldr	w19, [x10, x15]
	mov	x10, x24
	mov	x24, x21
	mov	x21, x22
Lloh142:
	adrp	x22, _val@PAGE
Lloh143:
	add	x22, x22, _val@PAGEOFF
	ldr	w22, [x22, x15]
	ldr	w11, [sp, #148]                 ; 4-byte Folded Reload
	cmp	w19, w11
	csel	w19, w22, wzr, eq
	mov	x22, x21
	mov	x21, x24
	mov	x24, x10
	ldr	w10, [sp, #220]                 ; 4-byte Folded Reload
	add	w10, w19, w10
	str	w10, [sp, #220]                 ; 4-byte Folded Spill
Lloh144:
	adrp	x10, _nxt@PAGE
Lloh145:
	add	x10, x10, _nxt@PAGEOFF
	add	x15, x10, x15
	b	LBB7_22
LBB7_55:                                ; %bdl.o2totail.preheader
	lsr	w9, w8, #20
Lloh146:
	adrp	x15, _val@PAGE
Lloh147:
	add	x15, x15, _val@PAGEOFF
Lloh148:
	adrp	x16, _key@PAGE
Lloh149:
	add	x16, x16, _key@PAGEOFF
	cbnz	w9, LBB7_64
; %bb.56:                               ; %.lr.ph60.preheader
	mov	w8, w8
	b	LBB7_59
LBB7_57:                                ;   in Loop: Header=BB7_59 Depth=1
	mov	w11, #0                         ; =0x0
LBB7_58:                                ; %bdl.o2totail
                                        ;   in Loop: Header=BB7_59 Depth=1
Lloh150:
	adrp	x9, _out@PAGE
Lloh151:
	add	x9, x9, _out@PAGEOFF
	str	w11, [x9, x8, lsl #2]
	add	x8, x8, #1
	cmp	x8, #256, lsl #12               ; =1048576
	b.eq	LBB7_64
LBB7_59:                                ; %.lr.ph60
                                        ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB7_62 Depth 2
	ldr	x9, [sp, #136]                  ; 8-byte Folded Reload
	ldr	w9, [x9, x8, lsl #2]
	mul	w10, w9, w13
	and	w10, w10, #0x3ffff
	ldr	w10, [x14, w10, uxtw #2]
	cmn	w10, #1
	b.eq	LBB7_57
; %bb.60:                               ; %.lr.ph.preheader
                                        ;   in Loop: Header=BB7_59 Depth=1
	mov	w11, #0                         ; =0x0
	b	LBB7_62
LBB7_61:                                ;   in Loop: Header=BB7_62 Depth=2
	ldr	w10, [x23, w10, sxtw #2]
	cmn	w10, #1
	b.eq	LBB7_58
LBB7_62:                                ; %.lr.ph
                                        ;   Parent Loop BB7_59 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldr	w12, [x16, w10, sxtw #2]
	cmp	w12, w9
	b.ne	LBB7_61
; %bb.63:                               ;   in Loop: Header=BB7_62 Depth=2
	ldr	w12, [x15, w10, sxtw #2]
	add	w11, w12, w11
	b	LBB7_61
LBB7_64:                                ; %bdl.o2totail._crit_edge
	ldur	x8, [x29, #-96]
Lloh152:
	adrp	x9, ___stack_chk_guard@GOTPAGE
Lloh153:
	ldr	x9, [x9, ___stack_chk_guard@GOTPAGEOFF]
Lloh154:
	ldr	x9, [x9]
	cmp	x9, x8
	b.ne	LBB7_66
; %bb.65:                               ; %bdl.o2totail._crit_edge
	add	sp, sp, #480
	ldp	x29, x30, [sp, #80]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #64]             ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #48]             ; 16-byte Folded Reload
	ldp	x24, x23, [sp, #32]             ; 16-byte Folded Reload
	ldp	x26, x25, [sp, #16]             ; 16-byte Folded Reload
	ldp	x28, x27, [sp], #96             ; 16-byte Folded Reload
	ret
LBB7_66:                                ; %bdl.o2totail._crit_edge
	bl	___stack_chk_fail
	.loh AdrpLdrGotLdr	Lloh99, Lloh100, Lloh101
	.loh AdrpAdd	Lloh102, Lloh103
	.loh AdrpAdd	Lloh110, Lloh111
	.loh AdrpAdd	Lloh108, Lloh109
	.loh AdrpAdd	Lloh106, Lloh107
	.loh AdrpAdd	Lloh104, Lloh105
	.loh AdrpAdd	Lloh112, Lloh113
	.loh AdrpAdd	Lloh116, Lloh117
	.loh AdrpAdd	Lloh114, Lloh115
	.loh AdrpAdd	Lloh118, Lloh119
	.loh AdrpAdd	Lloh122, Lloh123
	.loh AdrpAdd	Lloh120, Lloh121
	.loh AdrpAdd	Lloh124, Lloh125
	.loh AdrpAdd	Lloh126, Lloh127
	.loh AdrpAdd	Lloh132, Lloh133
	.loh AdrpAdd	Lloh130, Lloh131
	.loh AdrpAdd	Lloh128, Lloh129
	.loh AdrpAdd	Lloh138, Lloh139
	.loh AdrpAdd	Lloh136, Lloh137
	.loh AdrpAdd	Lloh134, Lloh135
	.loh AdrpAdd	Lloh144, Lloh145
	.loh AdrpAdd	Lloh142, Lloh143
	.loh AdrpAdd	Lloh140, Lloh141
	.loh AdrpAdd	Lloh148, Lloh149
	.loh AdrpAdd	Lloh146, Lloh147
	.loh AdrpAdd	Lloh150, Lloh151
	.loh AdrpLdrGotLdr	Lloh152, Lloh153, Lloh154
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
