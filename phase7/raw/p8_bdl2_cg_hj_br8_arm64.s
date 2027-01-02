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
	sub	sp, sp, #208
	stp	x28, x27, [sp, #112]            ; 16-byte Folded Spill
	stp	x26, x25, [sp, #128]            ; 16-byte Folded Spill
	stp	x24, x23, [sp, #144]            ; 16-byte Folded Spill
	stp	x22, x21, [sp, #160]            ; 16-byte Folded Spill
	stp	x20, x19, [sp, #176]            ; 16-byte Folded Spill
	stp	x29, x30, [sp, #192]            ; 16-byte Folded Spill
	.cfi_def_cfa_offset 208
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
	mov	x9, #0                          ; =0x0
	mov	w8, #8                          ; =0x8
Lloh39:
	adrp	x16, _val@PAGE
Lloh40:
	add	x16, x16, _val@PAGEOFF
Lloh41:
	adrp	x17, _nxt@PAGE
Lloh42:
	add	x17, x17, _nxt@PAGEOFF
	b	LBB5_2
LBB5_1:                                 ; %bdl.exit
                                        ;   in Loop: Header=BB5_2 Depth=1
	ldr	x9, [sp, #80]                   ; 8-byte Folded Reload
Lloh43:
	adrp	x8, _out@PAGE
Lloh44:
	add	x8, x8, _out@PAGEOFF
	str	w7, [x8, x9, lsl #2]
	ldr	x11, [sp, #64]                  ; 8-byte Folded Reload
	str	w19, [x8, x11, lsl #2]
	ldr	x11, [sp, #56]                  ; 8-byte Folded Reload
	str	w27, [x8, x11, lsl #2]
	ldr	x11, [sp, #48]                  ; 8-byte Folded Reload
	str	w28, [x8, x11, lsl #2]
	ldr	x11, [sp, #32]                  ; 8-byte Folded Reload
	str	w30, [x8, x11, lsl #2]
	ldr	x11, [sp, #24]                  ; 8-byte Folded Reload
	str	w10, [x8, x11, lsl #2]
	ldr	x10, [sp, #16]                  ; 8-byte Folded Reload
	str	w20, [x8, x10, lsl #2]
	add	x9, x9, #8
	ldr	w10, [sp, #100]                 ; 4-byte Folded Reload
	ldr	x11, [sp, #40]                  ; 8-byte Folded Reload
	str	w10, [x8, x11, lsl #2]
	ldr	x8, [sp, #72]                   ; 8-byte Folded Reload
	mov	w10, #65529                     ; =0xfff9
	movk	w10, #15, lsl #16
	cmp	x8, x10
	add	x8, x8, #8
	b.hs	LBB5_38
LBB5_2:                                 ; %bdl.o2body
                                        ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB5_5 Depth 2
	stp	x8, x9, [sp, #72]               ; 16-byte Folded Spill
	mov	w7, #0                          ; =0x0
	mov	w19, #0                         ; =0x0
	mov	w27, #0                         ; =0x0
	mov	w28, #0                         ; =0x0
	mov	w30, #0                         ; =0x0
	mov	w10, #0                         ; =0x0
	mov	w20, #0                         ; =0x0
	str	wzr, [sp, #100]                 ; 4-byte Folded Spill
	orr	x11, x9, #0x1
	orr	x1, x9, #0x2
	orr	x2, x9, #0x3
	orr	x4, x9, #0x4
	mov	w8, #5                          ; =0x5
	orr	x5, x9, x8
	orr	x6, x9, #0x6
	orr	x3, x9, #0x7
	ldr	x12, [sp, #8]                   ; 8-byte Folded Reload
	ldr	w22, [x12, x9, lsl #2]
	mov	w13, #31153                     ; =0x79b1
	movk	w13, #3, lsl #16
	mul	w8, w22, w13
	and	w8, w8, #0x3ffff
Lloh45:
	adrp	x0, _head@PAGE
Lloh46:
	add	x0, x0, _head@PAGEOFF
	add	x14, x0, w8, uxtw #2
	stp	x1, x11, [sp, #56]              ; 16-byte Folded Spill
	ldr	w24, [x12, x11, lsl #2]
	mul	w8, w24, w13
	and	w8, w8, #0x3ffff
	add	x21, x0, w8, uxtw #2
	ldr	w26, [x12, x1, lsl #2]
	mul	w8, w26, w13
	and	w8, w8, #0x3ffff
	str	x2, [sp, #48]                   ; 8-byte Folded Spill
	ldr	w23, [x12, x2, lsl #2]
	add	x9, x0, w8, uxtw #2
	mul	w8, w23, w13
	and	w8, w8, #0x3ffff
	add	x8, x0, w8, uxtw #2
	str	x8, [sp, #104]                  ; 8-byte Folded Spill
	stp	x5, x4, [sp, #24]               ; 16-byte Folded Spill
	ldr	w25, [x12, x4, lsl #2]
	mul	w8, w25, w13
	and	w8, w8, #0x3ffff
	add	x15, x0, w8, uxtw #2
	ldr	w8, [x12, x5, lsl #2]
	str	w8, [sp, #96]                   ; 4-byte Folded Spill
	mul	w8, w8, w13
	and	w8, w8, #0x3ffff
	str	x6, [sp, #16]                   ; 8-byte Folded Spill
	ldr	w11, [x12, x6, lsl #2]
	str	w11, [sp, #92]                  ; 4-byte Folded Spill
	mul	w11, w11, w13
	str	x3, [sp, #40]                   ; 8-byte Folded Spill
	ldr	w12, [x12, x3, lsl #2]
	and	w11, w11, #0x3ffff
	str	w12, [sp, #88]                  ; 4-byte Folded Spill
	mul	w13, w12, w13
	add	x5, x0, w8, uxtw #2
	and	w8, w13, #0x3ffff
	add	x13, x0, w11, uxtw #2
	add	x11, x0, w8, uxtw #2
	b	LBB5_5
LBB5_3:                                 ; %bdl.lane7.19
                                        ;   in Loop: Header=BB5_5 Depth=2
Lloh47:
	adrp	x11, _nxt@PAGE
Lloh48:
	add	x11, x11, _nxt@PAGEOFF
	add	x11, x11, x6, lsl #2
LBB5_4:                                 ; %bdl.lane7.merge
                                        ;   in Loop: Header=BB5_5 Depth=2
	and	w8, w0, w8
	and	w0, w1, w2
	and	w8, w8, w0
	and	w0, w3, w4
	and	w0, w0, w5
	and	w8, w8, w0
	and	w8, w8, w6
	cmn	w8, #1
	mov	x5, x17
Lloh49:
	adrp	x17, _nxt@PAGE
Lloh50:
	add	x17, x17, _nxt@PAGEOFF
	b.eq	LBB5_1
LBB5_5:                                 ; %bdl.header
                                        ;   Parent Loop BB5_2 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldrsw	x8, [x14]
	cmn	w8, #1
Lloh51:
	adrp	x6, _key@PAGE
Lloh52:
	add	x6, x6, _key@PAGEOFF
	b.eq	LBB5_9
; %bb.6:                                ; %bdl.lane0.
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w14, [x6, x8, lsl #2]
	cmp	w14, w22
	ldr	x12, [sp, #104]                 ; 8-byte Folded Reload
	b.ne	LBB5_8
; %bb.7:                                ; %bdl.lane0.4
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w14, [x16, x8, lsl #2]
	add	w7, w14, w7
LBB5_8:                                 ; %bdl.lane0.5
                                        ;   in Loop: Header=BB5_5 Depth=2
	add	x14, x17, x8, lsl #2
	b	LBB5_10
LBB5_9:                                 ;   in Loop: Header=BB5_5 Depth=2
	ldr	x12, [sp, #104]                 ; 8-byte Folded Reload
LBB5_10:                                ; %bdl.lane1.check
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldrsw	x0, [x21]
	cmn	w0, #1
	b.eq	LBB5_14
; %bb.11:                               ; %bdl.lane1.
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w1, [x6, x0, lsl #2]
	cmp	w1, w24
	b.ne	LBB5_13
; %bb.12:                               ; %bdl.lane1.6
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w1, [x16, x0, lsl #2]
	add	w19, w1, w19
LBB5_13:                                ; %bdl.lane1.7
                                        ;   in Loop: Header=BB5_5 Depth=2
	add	x21, x17, x0, lsl #2
LBB5_14:                                ; %bdl.lane2.check
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldrsw	x1, [x9]
	cmn	w1, #1
	b.eq	LBB5_18
; %bb.15:                               ; %bdl.lane2.
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w2, [x6, x1, lsl #2]
	cmp	w2, w26
	b.ne	LBB5_17
; %bb.16:                               ; %bdl.lane2.8
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w2, [x16, x1, lsl #2]
	add	w27, w2, w27
LBB5_17:                                ; %bdl.lane2.9
                                        ;   in Loop: Header=BB5_5 Depth=2
	add	x9, x17, x1, lsl #2
LBB5_18:                                ; %bdl.lane3.check
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldrsw	x2, [x12]
	cmn	w2, #1
	b.eq	LBB5_22
; %bb.19:                               ; %bdl.lane3.
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w3, [x6, x2, lsl #2]
	cmp	w3, w23
	b.ne	LBB5_21
; %bb.20:                               ; %bdl.lane3.10
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w3, [x16, x2, lsl #2]
	add	w28, w3, w28
LBB5_21:                                ; %bdl.lane3.11
                                        ;   in Loop: Header=BB5_5 Depth=2
	add	x12, x17, x2, lsl #2
	str	x12, [sp, #104]                 ; 8-byte Folded Spill
LBB5_22:                                ; %bdl.lane4.check
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldrsw	x3, [x15]
	cmn	w3, #1
	b.eq	LBB5_26
; %bb.23:                               ; %bdl.lane4.
                                        ;   in Loop: Header=BB5_5 Depth=2
	mov	x12, x9
	ldr	w9, [x6, x3, lsl #2]
	cmp	w9, w25
	b.ne	LBB5_25
; %bb.24:                               ; %bdl.lane4.12
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w9, [x16, x3, lsl #2]
	add	w30, w9, w30
LBB5_25:                                ; %bdl.lane4.13
                                        ;   in Loop: Header=BB5_5 Depth=2
	add	x15, x17, x3, lsl #2
	mov	x9, x12
LBB5_26:                                ; %bdl.lane5.check
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldrsw	x4, [x5]
	cmn	w4, #1
	b.eq	LBB5_30
; %bb.27:                               ; %bdl.lane5.
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w12, [x6, x4, lsl #2]
	ldr	w5, [sp, #96]                   ; 4-byte Folded Reload
	cmp	w12, w5
	b.ne	LBB5_29
; %bb.28:                               ; %bdl.lane5.14
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w12, [x16, x4, lsl #2]
	add	w10, w12, w10
LBB5_29:                                ; %bdl.lane5.15
                                        ;   in Loop: Header=BB5_5 Depth=2
	add	x17, x17, x4, lsl #2
	b	LBB5_31
LBB5_30:                                ;   in Loop: Header=BB5_5 Depth=2
	mov	x17, x5
LBB5_31:                                ; %bdl.lane6.check
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldrsw	x5, [x13]
	cmn	w5, #1
	b.eq	LBB5_35
; %bb.32:                               ; %bdl.lane6.
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w13, [x6, x5, lsl #2]
	ldr	w12, [sp, #92]                  ; 4-byte Folded Reload
	cmp	w13, w12
	b.ne	LBB5_34
; %bb.33:                               ; %bdl.lane6.16
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w13, [x16, x5, lsl #2]
	add	w20, w13, w20
LBB5_34:                                ; %bdl.lane6.17
                                        ;   in Loop: Header=BB5_5 Depth=2
Lloh53:
	adrp	x12, _nxt@PAGE
Lloh54:
	add	x12, x12, _nxt@PAGEOFF
	add	x13, x12, x5, lsl #2
LBB5_35:                                ; %bdl.lane7.check
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldrsw	x6, [x11]
	cmn	w6, #1
	b.eq	LBB5_4
; %bb.36:                               ; %bdl.lane7.
                                        ;   in Loop: Header=BB5_5 Depth=2
Lloh55:
	adrp	x11, _key@PAGE
Lloh56:
	add	x11, x11, _key@PAGEOFF
	ldr	w11, [x11, x6, lsl #2]
	ldr	w12, [sp, #88]                  ; 4-byte Folded Reload
	cmp	w11, w12
	b.ne	LBB5_3
; %bb.37:                               ; %bdl.lane7.18
                                        ;   in Loop: Header=BB5_5 Depth=2
	ldr	w11, [x16, x6, lsl #2]
	mov	x12, x9
	mov	x9, x25
	mov	x25, x23
	mov	x23, x21
	mov	x21, x14
	mov	x14, x16
	mov	x16, x26
	mov	x26, x24
	mov	x24, x22
	mov	x22, x20
	mov	x20, x10
	mov	x10, x30
	mov	x30, x28
	mov	x28, x27
	mov	x27, x19
	mov	x19, x7
	ldr	w7, [sp, #100]                  ; 4-byte Folded Reload
	add	w7, w11, w7
	str	w7, [sp, #100]                  ; 4-byte Folded Spill
	mov	x7, x19
	mov	x19, x27
	mov	x27, x28
	mov	x28, x30
	mov	x30, x10
	mov	x10, x20
	mov	x20, x22
	mov	x22, x24
	mov	x24, x26
	mov	x26, x16
	mov	x16, x14
	mov	x14, x21
	mov	x21, x23
	mov	x23, x25
	mov	x25, x9
	mov	x9, x12
	b	LBB5_3
LBB5_38:                                ; %bdl.o2totail._crit_edge
	ldp	x29, x30, [sp, #192]            ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #176]            ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #160]            ; 16-byte Folded Reload
	ldp	x24, x23, [sp, #144]            ; 16-byte Folded Reload
	ldp	x26, x25, [sp, #128]            ; 16-byte Folded Reload
	ldp	x28, x27, [sp, #112]            ; 16-byte Folded Reload
	add	sp, sp, #208
	ret
	.loh AdrpAdd	Lloh41, Lloh42
	.loh AdrpAdd	Lloh39, Lloh40
	.loh AdrpAdd	Lloh43, Lloh44
	.loh AdrpAdd	Lloh45, Lloh46
	.loh AdrpAdd	Lloh47, Lloh48
	.loh AdrpAdd	Lloh49, Lloh50
	.loh AdrpAdd	Lloh51, Lloh52
	.loh AdrpAdd	Lloh53, Lloh54
	.loh AdrpAdd	Lloh55, Lloh56
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function probe_sel
_probe_sel:                             ; @probe_sel
	.cfi_startproc
; %bb.0:
	sub	sp, sp, #208
	stp	x28, x27, [sp, #112]            ; 16-byte Folded Spill
	stp	x26, x25, [sp, #128]            ; 16-byte Folded Spill
	stp	x24, x23, [sp, #144]            ; 16-byte Folded Spill
	stp	x22, x21, [sp, #160]            ; 16-byte Folded Spill
	stp	x20, x19, [sp, #176]            ; 16-byte Folded Spill
	stp	x29, x30, [sp, #192]            ; 16-byte Folded Spill
	.cfi_def_cfa_offset 208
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
	mov	x9, #0                          ; =0x0
	mov	w8, #8                          ; =0x8
Lloh57:
	adrp	x15, _key@PAGE
Lloh58:
	add	x15, x15, _key@PAGEOFF
Lloh59:
	adrp	x16, _val@PAGE
Lloh60:
	add	x16, x16, _val@PAGEOFF
Lloh61:
	adrp	x17, _nxt@PAGE
Lloh62:
	add	x17, x17, _nxt@PAGEOFF
	b	LBB6_2
LBB6_1:                                 ; %bdl.exit
                                        ;   in Loop: Header=BB6_2 Depth=1
	ldr	x9, [sp, #80]                   ; 8-byte Folded Reload
Lloh63:
	adrp	x8, _out@PAGE
Lloh64:
	add	x8, x8, _out@PAGEOFF
	str	w2, [x8, x9, lsl #2]
	ldp	x10, x11, [sp, #56]             ; 16-byte Folded Reload
	str	w3, [x8, x11, lsl #2]
	str	w4, [x8, x10, lsl #2]
	ldr	x10, [sp, #48]                  ; 8-byte Folded Reload
	str	w5, [x8, x10, lsl #2]
	ldp	x10, x11, [sp, #24]             ; 16-byte Folded Reload
	str	w6, [x8, x11, lsl #2]
	str	w7, [x8, x10, lsl #2]
	ldr	x10, [sp, #16]                  ; 8-byte Folded Reload
	str	w19, [x8, x10, lsl #2]
	add	x9, x9, #8
	ldr	x10, [sp, #40]                  ; 8-byte Folded Reload
	str	w1, [x8, x10, lsl #2]
	ldr	x8, [sp, #72]                   ; 8-byte Folded Reload
	mov	w10, #65529                     ; =0xfff9
	movk	w10, #15, lsl #16
	cmp	x8, x10
	add	x8, x8, #8
	b.hs	LBB6_44
LBB6_2:                                 ; %bdl.o2body
                                        ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB6_6 Depth 2
	stp	x8, x9, [sp, #72]               ; 16-byte Folded Spill
	mov	w2, #0                          ; =0x0
	mov	w3, #0                          ; =0x0
	mov	w4, #0                          ; =0x0
	mov	w5, #0                          ; =0x0
	mov	w6, #0                          ; =0x0
	mov	w7, #0                          ; =0x0
	mov	w19, #0                         ; =0x0
	mov	w1, #0                          ; =0x0
	orr	x10, x9, #0x1
	orr	x13, x9, #0x2
	orr	x20, x9, #0x3
	orr	x23, x9, #0x4
	mov	w8, #5                          ; =0x5
	orr	x25, x9, x8
	orr	x27, x9, #0x6
	orr	x22, x9, #0x7
	ldr	x11, [sp, #8]                   ; 8-byte Folded Reload
	ldr	w8, [x11, x9, lsl #2]
	mov	w12, #31153                     ; =0x79b1
	movk	w12, #3, lsl #16
	str	w8, [sp, #108]                  ; 4-byte Folded Spill
	mul	w8, w8, w12
	and	w8, w8, #0x3ffff
Lloh65:
	adrp	x0, _head@PAGE
Lloh66:
	add	x0, x0, _head@PAGEOFF
	add	x14, x0, w8, uxtw #2
	stp	x13, x10, [sp, #56]             ; 16-byte Folded Spill
	ldr	w8, [x11, x10, lsl #2]
	str	w8, [sp, #104]                  ; 4-byte Folded Spill
	mul	w8, w8, w12
	and	w8, w8, #0x3ffff
	add	x21, x0, w8, uxtw #2
	ldr	w8, [x11, x13, lsl #2]
	str	w8, [sp, #100]                  ; 4-byte Folded Spill
	mul	w8, w8, w12
	and	w8, w8, #0x3ffff
	str	x20, [sp, #48]                  ; 8-byte Folded Spill
	ldr	w9, [x11, x20, lsl #2]
	add	x24, x0, w8, uxtw #2
	mul	w8, w9, w12
	and	w8, w8, #0x3ffff
	add	x26, x0, w8, uxtw #2
	stp	x25, x23, [sp, #24]             ; 16-byte Folded Spill
	ldr	w8, [x11, x23, lsl #2]
	stp	w8, w9, [sp, #92]               ; 8-byte Folded Spill
	mul	w8, w8, w12
	and	w8, w8, #0x3ffff
	add	x9, x0, w8, uxtw #2
	ldr	w8, [x11, x25, lsl #2]
	str	w8, [sp, #88]                   ; 4-byte Folded Spill
	mul	w8, w8, w12
	and	w8, w8, #0x3ffff
	str	x27, [sp, #16]                  ; 8-byte Folded Spill
	ldr	w23, [x11, x27, lsl #2]
	mul	w10, w23, w12
	str	x22, [sp, #40]                  ; 8-byte Folded Spill
	ldr	w25, [x11, x22, lsl #2]
	and	w10, w10, #0x3ffff
	mul	w11, w25, w12
	add	x12, x0, w8, uxtw #2
	and	w8, w11, #0x3ffff
	add	x13, x0, w10, uxtw #2
	add	x11, x0, w8, uxtw #2
	b	LBB6_6
LBB6_3:                                 ; %bdl.lane7.18
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w11, [x16, x22, lsl #2]
LBB6_4:                                 ; %bdl.lane7.19
                                        ;   in Loop: Header=BB6_6 Depth=2
	add	w1, w11, w1
	add	x11, x17, x22, lsl #2
LBB6_5:                                 ; %bdl.lane7.merge
                                        ;   in Loop: Header=BB6_6 Depth=2
	and	w8, w0, w8
	and	w0, w27, w28
	and	w8, w8, w0
	and	w10, w30, w10
	and	w10, w10, w20
	and	w8, w8, w10
	and	w8, w8, w22
	cmn	w8, #1
	b.eq	LBB6_1
LBB6_6:                                 ; %bdl.header
                                        ;   Parent Loop BB6_2 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldrsw	x8, [x14]
	cmn	w8, #1
	b.eq	LBB6_11
; %bb.7:                                ; %bdl.lane0.
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w10, [x15, x8, lsl #2]
	ldr	w14, [sp, #108]                 ; 4-byte Folded Reload
	cmp	w10, w14
	b.ne	LBB6_9
; %bb.8:                                ; %bdl.lane0.4
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w10, [x16, x8, lsl #2]
	b	LBB6_10
LBB6_9:                                 ;   in Loop: Header=BB6_6 Depth=2
	mov	w10, #0                         ; =0x0
LBB6_10:                                ; %bdl.lane0.5
                                        ;   in Loop: Header=BB6_6 Depth=2
	add	w2, w10, w2
	add	x14, x17, x8, lsl #2
LBB6_11:                                ; %bdl.lane1.check
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldrsw	x0, [x21]
	cmn	w0, #1
	b.eq	LBB6_16
; %bb.12:                               ; %bdl.lane1.
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w10, [x15, x0, lsl #2]
	ldr	w20, [sp, #104]                 ; 4-byte Folded Reload
	cmp	w10, w20
	b.ne	LBB6_14
; %bb.13:                               ; %bdl.lane1.6
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w10, [x16, x0, lsl #2]
	b	LBB6_15
LBB6_14:                                ;   in Loop: Header=BB6_6 Depth=2
	mov	w10, #0                         ; =0x0
LBB6_15:                                ; %bdl.lane1.7
                                        ;   in Loop: Header=BB6_6 Depth=2
	add	w3, w10, w3
	add	x21, x17, x0, lsl #2
LBB6_16:                                ; %bdl.lane2.check
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldrsw	x27, [x24]
	cmn	w27, #1
	b.eq	LBB6_21
; %bb.17:                               ; %bdl.lane2.
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w10, [x15, x27, lsl #2]
	ldr	w20, [sp, #100]                 ; 4-byte Folded Reload
	cmp	w10, w20
	b.ne	LBB6_19
; %bb.18:                               ; %bdl.lane2.8
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w10, [x16, x27, lsl #2]
	b	LBB6_20
LBB6_19:                                ;   in Loop: Header=BB6_6 Depth=2
	mov	w10, #0                         ; =0x0
LBB6_20:                                ; %bdl.lane2.9
                                        ;   in Loop: Header=BB6_6 Depth=2
	add	w4, w10, w4
	add	x24, x17, x27, lsl #2
LBB6_21:                                ; %bdl.lane3.check
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldrsw	x28, [x26]
	cmn	w28, #1
	b.eq	LBB6_26
; %bb.22:                               ; %bdl.lane3.
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w10, [x15, x28, lsl #2]
	ldr	w20, [sp, #96]                  ; 4-byte Folded Reload
	cmp	w10, w20
	b.ne	LBB6_24
; %bb.23:                               ; %bdl.lane3.10
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w10, [x16, x28, lsl #2]
	b	LBB6_25
LBB6_24:                                ;   in Loop: Header=BB6_6 Depth=2
	mov	w10, #0                         ; =0x0
LBB6_25:                                ; %bdl.lane3.11
                                        ;   in Loop: Header=BB6_6 Depth=2
	add	w5, w10, w5
	add	x26, x17, x28, lsl #2
LBB6_26:                                ; %bdl.lane4.check
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldrsw	x30, [x9]
	cmn	w30, #1
	b.eq	LBB6_31
; %bb.27:                               ; %bdl.lane4.
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w9, [x15, x30, lsl #2]
	ldr	w10, [sp, #92]                  ; 4-byte Folded Reload
	cmp	w9, w10
	b.ne	LBB6_29
; %bb.28:                               ; %bdl.lane4.12
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w9, [x16, x30, lsl #2]
	b	LBB6_30
LBB6_29:                                ;   in Loop: Header=BB6_6 Depth=2
	mov	w9, #0                          ; =0x0
LBB6_30:                                ; %bdl.lane4.13
                                        ;   in Loop: Header=BB6_6 Depth=2
	add	w6, w9, w6
	add	x9, x17, x30, lsl #2
LBB6_31:                                ; %bdl.lane5.check
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldrsw	x10, [x12]
	cmn	w10, #1
	b.eq	LBB6_36
; %bb.32:                               ; %bdl.lane5.
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w12, [x15, x10, lsl #2]
	ldr	w20, [sp, #88]                  ; 4-byte Folded Reload
	cmp	w12, w20
	b.ne	LBB6_34
; %bb.33:                               ; %bdl.lane5.14
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w12, [x16, x10, lsl #2]
	b	LBB6_35
LBB6_34:                                ;   in Loop: Header=BB6_6 Depth=2
	mov	w12, #0                         ; =0x0
LBB6_35:                                ; %bdl.lane5.15
                                        ;   in Loop: Header=BB6_6 Depth=2
	add	w7, w12, w7
	add	x12, x17, x10, lsl #2
LBB6_36:                                ; %bdl.lane6.check
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldrsw	x20, [x13]
	cmn	w20, #1
	b.eq	LBB6_41
; %bb.37:                               ; %bdl.lane6.
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w13, [x15, x20, lsl #2]
	cmp	w13, w23
	b.ne	LBB6_39
; %bb.38:                               ; %bdl.lane6.16
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w13, [x16, x20, lsl #2]
	b	LBB6_40
LBB6_39:                                ;   in Loop: Header=BB6_6 Depth=2
	mov	w13, #0                         ; =0x0
LBB6_40:                                ; %bdl.lane6.17
                                        ;   in Loop: Header=BB6_6 Depth=2
	add	w19, w13, w19
	add	x13, x17, x20, lsl #2
LBB6_41:                                ; %bdl.lane7.check
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldrsw	x22, [x11]
	cmn	w22, #1
	b.eq	LBB6_5
; %bb.42:                               ; %bdl.lane7.
                                        ;   in Loop: Header=BB6_6 Depth=2
	ldr	w11, [x15, x22, lsl #2]
	cmp	w11, w25
	b.eq	LBB6_3
; %bb.43:                               ;   in Loop: Header=BB6_6 Depth=2
	mov	w11, #0                         ; =0x0
	b	LBB6_4
LBB6_44:                                ; %bdl.o2totail._crit_edge
	ldp	x29, x30, [sp, #192]            ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #176]            ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #160]            ; 16-byte Folded Reload
	ldp	x24, x23, [sp, #144]            ; 16-byte Folded Reload
	ldp	x26, x25, [sp, #128]            ; 16-byte Folded Reload
	ldp	x28, x27, [sp, #112]            ; 16-byte Folded Reload
	add	sp, sp, #208
	ret
	.loh AdrpAdd	Lloh61, Lloh62
	.loh AdrpAdd	Lloh59, Lloh60
	.loh AdrpAdd	Lloh57, Lloh58
	.loh AdrpAdd	Lloh63, Lloh64
	.loh AdrpAdd	Lloh65, Lloh66
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function probe_manual
_probe_manual:                          ; @probe_manual
	.cfi_startproc
; %bb.0:
	sub	sp, sp, #368
	stp	x28, x27, [sp, #272]            ; 16-byte Folded Spill
	stp	x26, x25, [sp, #288]            ; 16-byte Folded Spill
	stp	x24, x23, [sp, #304]            ; 16-byte Folded Spill
	stp	x22, x21, [sp, #320]            ; 16-byte Folded Spill
	stp	x20, x19, [sp, #336]            ; 16-byte Folded Spill
	stp	x29, x30, [sp, #352]            ; 16-byte Folded Spill
	add	x29, sp, #352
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
Lloh67:
	adrp	x8, ___stack_chk_guard@GOTPAGE
Lloh68:
	ldr	x8, [x8, ___stack_chk_guard@GOTPAGEOFF]
Lloh69:
	ldr	x8, [x8]
	stur	x8, [x29, #-96]
	mov	w8, #1048576                    ; =0x100000
	mov	w19, w1
	ubfiz	x10, x1, #2, #32
	and	x21, x19, #0x1c
	and	x9, x10, #0x3fffffff0
	str	x0, [sp, #72]                   ; 8-byte Folded Spill
	add	x28, x0, x9
	add	x20, sp, #128
	add	x9, x20, x9
	str	x9, [sp, #104]                  ; 8-byte Folded Spill
	and	x9, x19, #0xffffffffffffffe3
	stp	x1, x9, [sp, #88]               ; 16-byte Folded Spill
Lloh70:
	adrp	x25, _key@PAGE
Lloh71:
	add	x25, x25, _key@PAGEOFF
	sub	x23, x29, #160
Lloh72:
	adrp	x26, _val@PAGE
Lloh73:
	add	x26, x26, _val@PAGEOFF
Lloh74:
	adrp	x27, _nxt@PAGE
Lloh75:
	add	x27, x27, _nxt@PAGEOFF
	udiv	w11, w8, w1
	mov	x1, x10
	stp	x11, x10, [sp, #112]            ; 16-byte Folded Spill
LBB7_1:                                 ; %.preheader14.preheader
                                        ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB7_7 Depth 2
                                        ;     Child Loop BB7_9 Depth 2
	mul	x24, x22, x19
	sub	x0, x29, #160
	bl	_bzero
	ldr	x8, [sp, #72]                   ; 8-byte Folded Reload
	add	x8, x8, x24, lsl #2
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
Lloh76:
	adrp	x14, _head@PAGE
Lloh77:
	add	x14, x14, _head@PAGEOFF
	ldr	w9, [x14, w9, uxtw #2]
	ldr	w10, [x14, w10, uxtw #2]
	ldr	w11, [x14, w11, uxtw #2]
	ldr	w12, [x14, w12, uxtw #2]
	stp	w9, w10, [sp, #128]
	stp	w11, w12, [sp, #136]
	cmp	x21, #4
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
	stp	w9, w10, [sp, #144]
	stp	w11, w12, [sp, #152]
	cmp	x21, #8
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
	stp	w9, w10, [sp, #160]
	stp	w11, w12, [sp, #168]
	cmp	x21, #12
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
	stp	w9, w10, [sp, #176]
	stp	w11, w12, [sp, #184]
LBB7_5:                                 ; %middle.block
                                        ;   in Loop: Header=BB7_1 Depth=1
	cmp	x19, x21
	b.eq	LBB7_8
; %bb.6:                                ; %.preheader14.preheader73
                                        ;   in Loop: Header=BB7_1 Depth=1
	ldp	x9, x10, [sp, #96]              ; 16-byte Folded Reload
	mov	x11, x28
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
Lloh78:
	adrp	x11, _out@PAGE
Lloh79:
	add	x11, x11, _out@PAGEOFF
	ldr	x12, [sp, #120]                 ; 8-byte Folded Reload
	madd	x0, x12, x22, x11
LBB7_9:                                 ; %.preheader.preheader
                                        ;   Parent Loop BB7_1 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldrsw	x11, [x20, x9, lsl #2]
	cmn	w11, #1
	b.eq	LBB7_12
; %bb.10:                               ;   in Loop: Header=BB7_9 Depth=2
	ldr	w12, [x8, x9, lsl #2]
	ldr	w13, [x25, x11, lsl #2]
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
	ldr	w13, [x23, x9, lsl #2]
	add	w12, w13, w12
	str	w12, [x23, x9, lsl #2]
	ldr	w11, [x27, x11, lsl #2]
	str	w11, [x20, x9, lsl #2]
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
	ldr	x2, [sp, #120]                  ; 8-byte Folded Reload
	bl	_memcpy
	ldp	x11, x1, [sp, #112]             ; 16-byte Folded Reload
	add	x22, x22, #1
	add	x28, x28, x1
	cmp	x22, x11
	b.ne	LBB7_1
; %bb.18:
	ldr	x8, [sp, #88]                   ; 8-byte Folded Reload
	mul	w8, w11, w8
	mov	w9, #1048568                    ; =0xffff8
	cmp	w8, w9
	b.hi	LBB7_55
; %bb.19:                               ; %bdl.o2body.preheader
	umull	x9, w11, w19
	b	LBB7_21
LBB7_20:                                ; %bdl.exit
                                        ;   in Loop: Header=BB7_21 Depth=1
Lloh80:
	adrp	x9, _out@PAGE
Lloh81:
	add	x9, x9, _out@PAGEOFF
	ldp	x8, x10, [sp, #56]              ; 16-byte Folded Reload
	str	w17, [x9, x8, lsl #2]
	add	x8, x10, #8
	ldr	w11, [sp, #112]                 ; 4-byte Folded Reload
	ldp	x12, x13, [sp, #40]             ; 16-byte Folded Reload
	str	w11, [x9, x13, lsl #2]
	ldr	w11, [sp, #104]                 ; 4-byte Folded Reload
	str	w11, [x9, x12, lsl #2]
	ldr	w11, [sp, #96]                  ; 4-byte Folded Reload
	ldp	x12, x13, [sp, #24]             ; 16-byte Folded Reload
	str	w11, [x9, x13, lsl #2]
	ldr	w11, [sp, #88]                  ; 4-byte Folded Reload
	str	w11, [x9, x12, lsl #2]
	ldr	w11, [sp, #84]                  ; 4-byte Folded Reload
	ldr	x12, [sp, #16]                  ; 8-byte Folded Reload
	str	w11, [x9, x12, lsl #2]
	ldr	x11, [sp, #8]                   ; 8-byte Folded Reload
	str	w16, [x9, x11, lsl #2]
	mov	w11, #65521                     ; =0xfff1
	movk	w11, #15, lsl #16
	cmp	x10, x11
	ldr	w11, [sp, #120]                 ; 4-byte Folded Reload
	str	w11, [x9, x10, lsl #2]
	mov	x9, x8
	b.hs	LBB7_55
LBB7_21:                                ; %bdl.o2body
                                        ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB7_24 Depth 2
	str	wzr, [sp, #120]                 ; 4-byte Folded Spill
	mov	w17, #0                         ; =0x0
	str	wzr, [sp, #112]                 ; 4-byte Folded Spill
	str	wzr, [sp, #104]                 ; 4-byte Folded Spill
	str	wzr, [sp, #96]                  ; 4-byte Folded Spill
	stp	wzr, wzr, [sp, #84]             ; 8-byte Folded Spill
	mov	w16, #0                         ; =0x0
	add	x10, x9, #1
	add	x14, x9, #2
	add	x15, x9, #3
	add	x1, x9, #4
	add	x2, x9, #5
	add	x4, x9, #6
	add	x6, x9, #7
	ldr	x11, [sp, #72]                  ; 8-byte Folded Reload
	stp	x10, x9, [sp, #56]              ; 16-byte Folded Spill
	ldr	w7, [x11, x9, lsl #2]
	mov	w12, #31153                     ; =0x79b1
	movk	w12, #3, lsl #16
	mul	w8, w7, w12
	and	w8, w8, #0x3ffff
Lloh82:
	adrp	x13, _head@PAGE
Lloh83:
	add	x13, x13, _head@PAGEOFF
	add	x30, x13, w8, uxtw #2
	ldr	w20, [x11, x10, lsl #2]
	mul	w8, w20, w12
	and	w8, w8, #0x3ffff
	add	x0, x13, w8, uxtw #2
	stp	x15, x14, [sp, #40]             ; 16-byte Folded Spill
	ldr	w21, [x11, x14, lsl #2]
	mul	w8, w21, w12
	and	w8, w8, #0x3ffff
	ldr	w28, [x11, x15, lsl #2]
	add	x23, x13, w8, uxtw #2
	mul	w8, w28, w12
	and	w8, w8, #0x3ffff
	add	x3, x13, w8, uxtw #2
	stp	x2, x1, [sp, #24]               ; 16-byte Folded Spill
	ldr	w9, [x11, x1, lsl #2]
	mul	w8, w9, w12
	and	w8, w8, #0x3ffff
	add	x5, x13, w8, uxtw #2
	ldr	w1, [x11, x2, lsl #2]
	mul	w8, w1, w12
	and	w8, w8, #0x3ffff
	stp	x6, x4, [sp, #8]                ; 16-byte Folded Spill
	ldr	w2, [x11, x4, lsl #2]
	mul	w10, w2, w12
	ldr	w4, [x11, x6, lsl #2]
	and	w10, w10, #0x3ffff
	mul	w11, w4, w12
	add	x6, x13, w8, uxtw #2
	and	w8, w11, #0x3ffff
	add	x19, x13, w10, uxtw #2
	add	x8, x13, w8, uxtw #2
	b	LBB7_24
LBB7_22:                                ; %bdl.lane7.31
                                        ;   in Loop: Header=BB7_24 Depth=2
	add	x8, x27, x15, lsl #2
LBB7_23:                                ; %bdl.lane7.merge
                                        ;   in Loop: Header=BB7_24 Depth=2
	and	w22, w24, w22
	and	w10, w10, w11
	and	w10, w22, w10
	and	w11, w12, w13
	and	w11, w11, w14
	and	w10, w10, w11
	and	w10, w10, w15
	cmn	w10, #1
	b.eq	LBB7_20
LBB7_24:                                ; %bdl.header
                                        ;   Parent Loop BB7_21 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldrsw	x22, [x30]
	cmn	w22, #1
	b.eq	LBB7_28
; %bb.25:                               ; %bdl.lane0.
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w10, [x25, x22, lsl #2]
	cmp	w10, w7
	b.ne	LBB7_27
; %bb.26:                               ; %bdl.lane0.16
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w10, [x26, x22, lsl #2]
	ldr	w11, [sp, #120]                 ; 4-byte Folded Reload
	add	w11, w10, w11
	str	w11, [sp, #120]                 ; 4-byte Folded Spill
LBB7_27:                                ; %bdl.lane0.17
                                        ;   in Loop: Header=BB7_24 Depth=2
	add	x30, x27, x22, lsl #2
LBB7_28:                                ; %bdl.lane1.check
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldrsw	x24, [x0]
	cmn	w24, #1
	b.eq	LBB7_32
; %bb.29:                               ; %bdl.lane1.
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w10, [x25, x24, lsl #2]
	cmp	w10, w20
	b.ne	LBB7_31
; %bb.30:                               ; %bdl.lane1.18
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w10, [x26, x24, lsl #2]
	add	w17, w10, w17
LBB7_31:                                ; %bdl.lane1.19
                                        ;   in Loop: Header=BB7_24 Depth=2
	add	x0, x27, x24, lsl #2
LBB7_32:                                ; %bdl.lane2.check
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldrsw	x10, [x23]
	cmn	w10, #1
	b.eq	LBB7_36
; %bb.33:                               ; %bdl.lane2.
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w11, [x25, x10, lsl #2]
	cmp	w11, w21
	b.ne	LBB7_35
; %bb.34:                               ; %bdl.lane2.20
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w11, [x26, x10, lsl #2]
	ldr	w12, [sp, #112]                 ; 4-byte Folded Reload
	add	w12, w11, w12
	str	w12, [sp, #112]                 ; 4-byte Folded Spill
LBB7_35:                                ; %bdl.lane2.21
                                        ;   in Loop: Header=BB7_24 Depth=2
	add	x23, x27, x10, lsl #2
LBB7_36:                                ; %bdl.lane3.check
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldrsw	x11, [x3]
	cmn	w11, #1
	b.eq	LBB7_40
; %bb.37:                               ; %bdl.lane3.
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w12, [x25, x11, lsl #2]
	cmp	w12, w28
	b.ne	LBB7_39
; %bb.38:                               ; %bdl.lane3.22
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w12, [x26, x11, lsl #2]
	ldr	w13, [sp, #104]                 ; 4-byte Folded Reload
	add	w13, w12, w13
	str	w13, [sp, #104]                 ; 4-byte Folded Spill
LBB7_39:                                ; %bdl.lane3.23
                                        ;   in Loop: Header=BB7_24 Depth=2
	add	x3, x27, x11, lsl #2
LBB7_40:                                ; %bdl.lane4.check
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldrsw	x12, [x5]
	cmn	w12, #1
	b.eq	LBB7_44
; %bb.41:                               ; %bdl.lane4.
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w13, [x25, x12, lsl #2]
	cmp	w13, w9
	b.ne	LBB7_43
; %bb.42:                               ; %bdl.lane4.24
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w13, [x26, x12, lsl #2]
	ldr	w14, [sp, #96]                  ; 4-byte Folded Reload
	add	w14, w13, w14
	str	w14, [sp, #96]                  ; 4-byte Folded Spill
LBB7_43:                                ; %bdl.lane4.25
                                        ;   in Loop: Header=BB7_24 Depth=2
	add	x5, x27, x12, lsl #2
LBB7_44:                                ; %bdl.lane5.check
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldrsw	x13, [x6]
	cmn	w13, #1
	b.eq	LBB7_48
; %bb.45:                               ; %bdl.lane5.
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w14, [x25, x13, lsl #2]
	cmp	w14, w1
	b.ne	LBB7_47
; %bb.46:                               ; %bdl.lane5.26
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w14, [x26, x13, lsl #2]
	ldr	w15, [sp, #88]                  ; 4-byte Folded Reload
	add	w15, w14, w15
	str	w15, [sp, #88]                  ; 4-byte Folded Spill
LBB7_47:                                ; %bdl.lane5.27
                                        ;   in Loop: Header=BB7_24 Depth=2
	add	x6, x27, x13, lsl #2
LBB7_48:                                ; %bdl.lane6.check
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldrsw	x14, [x19]
	cmn	w14, #1
	b.eq	LBB7_52
; %bb.49:                               ; %bdl.lane6.
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w15, [x25, x14, lsl #2]
	cmp	w15, w2
	b.ne	LBB7_51
; %bb.50:                               ; %bdl.lane6.28
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w15, [x26, x14, lsl #2]
	ldr	w19, [sp, #84]                  ; 4-byte Folded Reload
	add	w19, w15, w19
	str	w19, [sp, #84]                  ; 4-byte Folded Spill
LBB7_51:                                ; %bdl.lane6.29
                                        ;   in Loop: Header=BB7_24 Depth=2
	add	x19, x27, x14, lsl #2
LBB7_52:                                ; %bdl.lane7.check
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldrsw	x15, [x8]
	cmn	w15, #1
	b.eq	LBB7_23
; %bb.53:                               ; %bdl.lane7.
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w8, [x25, x15, lsl #2]
	cmp	w8, w4
	b.ne	LBB7_22
; %bb.54:                               ; %bdl.lane7.30
                                        ;   in Loop: Header=BB7_24 Depth=2
	ldr	w8, [x26, x15, lsl #2]
	add	w16, w8, w16
	b	LBB7_22
LBB7_55:                                ; %bdl.o2totail.preheader
	lsr	w9, w8, #20
	mov	w13, #31153                     ; =0x79b1
	movk	w13, #3, lsl #16
Lloh84:
	adrp	x14, _head@PAGE
Lloh85:
	add	x14, x14, _head@PAGEOFF
	cbnz	w9, LBB7_64
; %bb.56:                               ; %.lr.ph44.preheader
	mov	w8, w8
	b	LBB7_59
LBB7_57:                                ;   in Loop: Header=BB7_59 Depth=1
	mov	w11, #0                         ; =0x0
LBB7_58:                                ; %bdl.o2totail
                                        ;   in Loop: Header=BB7_59 Depth=1
Lloh86:
	adrp	x9, _out@PAGE
Lloh87:
	add	x9, x9, _out@PAGEOFF
	str	w11, [x9, x8, lsl #2]
	add	x8, x8, #1
	cmp	x8, #256, lsl #12               ; =1048576
	b.eq	LBB7_64
LBB7_59:                                ; %.lr.ph44
                                        ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB7_62 Depth 2
	ldr	x9, [sp, #72]                   ; 8-byte Folded Reload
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
	ldr	w10, [x27, w10, sxtw #2]
	cmn	w10, #1
	b.eq	LBB7_58
LBB7_62:                                ; %.lr.ph
                                        ;   Parent Loop BB7_59 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldr	w12, [x25, w10, sxtw #2]
	cmp	w12, w9
	b.ne	LBB7_61
; %bb.63:                               ;   in Loop: Header=BB7_62 Depth=2
	ldr	w12, [x26, w10, sxtw #2]
	add	w11, w12, w11
	b	LBB7_61
LBB7_64:                                ; %bdl.o2totail._crit_edge
	ldur	x8, [x29, #-96]
Lloh88:
	adrp	x9, ___stack_chk_guard@GOTPAGE
Lloh89:
	ldr	x9, [x9, ___stack_chk_guard@GOTPAGEOFF]
Lloh90:
	ldr	x9, [x9]
	cmp	x9, x8
	b.ne	LBB7_66
; %bb.65:                               ; %bdl.o2totail._crit_edge
	ldp	x29, x30, [sp, #352]            ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #336]            ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #320]            ; 16-byte Folded Reload
	ldp	x24, x23, [sp, #304]            ; 16-byte Folded Reload
	ldp	x26, x25, [sp, #288]            ; 16-byte Folded Reload
	ldp	x28, x27, [sp, #272]            ; 16-byte Folded Reload
	add	sp, sp, #368
	ret
LBB7_66:                                ; %bdl.o2totail._crit_edge
	bl	___stack_chk_fail
	.loh AdrpAdd	Lloh74, Lloh75
	.loh AdrpAdd	Lloh72, Lloh73
	.loh AdrpAdd	Lloh70, Lloh71
	.loh AdrpLdrGotLdr	Lloh67, Lloh68, Lloh69
	.loh AdrpAdd	Lloh76, Lloh77
	.loh AdrpAdd	Lloh78, Lloh79
	.loh AdrpAdd	Lloh80, Lloh81
	.loh AdrpAdd	Lloh82, Lloh83
	.loh AdrpAdd	Lloh84, Lloh85
	.loh AdrpAdd	Lloh86, Lloh87
	.loh AdrpLdrGotLdr	Lloh88, Lloh89, Lloh90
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
