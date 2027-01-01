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
	stp	d13, d12, [sp, #-144]!          ; 16-byte Folded Spill
	stp	d11, d10, [sp, #16]             ; 16-byte Folded Spill
	stp	d9, d8, [sp, #32]               ; 16-byte Folded Spill
	stp	x28, x27, [sp, #48]             ; 16-byte Folded Spill
	stp	x26, x25, [sp, #64]             ; 16-byte Folded Spill
	stp	x24, x23, [sp, #80]             ; 16-byte Folded Spill
	stp	x22, x21, [sp, #96]             ; 16-byte Folded Spill
	stp	x20, x19, [sp, #112]            ; 16-byte Folded Spill
	stp	x29, x30, [sp, #128]            ; 16-byte Folded Spill
	add	x29, sp, #128
	sub	sp, sp, #720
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
Lloh0:
	adrp	x8, ___stack_chk_guard@GOTPAGE
Lloh1:
	ldr	x8, [x8, ___stack_chk_guard@GOTPAGEOFF]
Lloh2:
	ldr	x8, [x8]
	stur	x8, [x29, #-144]
	cmp	w0, #1
	b.gt	LBB0_3
; %bb.1:
Lloh3:
	adrp	x8, ___stderrp@GOTPAGE
Lloh4:
	ldr	x8, [x8, ___stderrp@GOTPAGEOFF]
Lloh5:
	ldr	x3, [x8]
Lloh6:
	adrp	x0, l_.str@PAGE
Lloh7:
	add	x0, x0, l_.str@PAGEOFF
	mov	w1, #139                        ; =0x8b
LBB0_2:
	mov	w2, #1                          ; =0x1
	bl	_fwrite
	b	LBB0_6
LBB0_3:
	mov	x25, x1
	mov	x19, x0
	ldr	x20, [x1, #8]
Lloh8:
	adrp	x1, l_.str.1@PAGE
Lloh9:
	add	x1, x1, l_.str.1@PAGEOFF
	mov	x0, x20
	bl	_strcmp
	cbz	w0, LBB0_9
; %bb.4:
Lloh10:
	adrp	x1, l_.str.16@PAGE
Lloh11:
	add	x1, x1, l_.str.16@PAGEOFF
	mov	x0, x20
	bl	_strcmp
	cbz	w0, LBB0_12
; %bb.5:
Lloh12:
	adrp	x8, ___stderrp@GOTPAGE
Lloh13:
	ldr	x8, [x8, ___stderrp@GOTPAGEOFF]
Lloh14:
	ldr	x0, [x8]
	str	x20, [sp]
Lloh15:
	adrp	x1, l_.str.28@PAGE
Lloh16:
	add	x1, x1, l_.str.28@PAGEOFF
	bl	_fprintf
LBB0_6:
	mov	w0, #3                          ; =0x3
LBB0_7:
	ldur	x8, [x29, #-144]
Lloh17:
	adrp	x9, ___stack_chk_guard@GOTPAGE
Lloh18:
	ldr	x9, [x9, ___stack_chk_guard@GOTPAGEOFF]
Lloh19:
	ldr	x9, [x9]
	cmp	x9, x8
	b.ne	LBB0_74
; %bb.8:
	add	sp, sp, #720
	ldp	x29, x30, [sp, #128]            ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #112]            ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #96]             ; 16-byte Folded Reload
	ldp	x24, x23, [sp, #80]             ; 16-byte Folded Reload
	ldp	x26, x25, [sp, #64]             ; 16-byte Folded Reload
	ldp	x28, x27, [sp, #48]             ; 16-byte Folded Reload
	ldp	d9, d8, [sp, #32]               ; 16-byte Folded Reload
	ldp	d11, d10, [sp, #16]             ; 16-byte Folded Reload
	ldp	d13, d12, [sp], #144            ; 16-byte Folded Reload
	ret
LBB0_9:
	cmp	w19, #4
	b.ne	LBB0_21
; %bb.10:
	ldr	x0, [x25, #16]
	bl	_atoi
	mov	x20, x0
	ldr	x0, [x25, #24]
	mov	x1, #0                          ; =0x0
	mov	w2, #10                         ; =0xa
	bl	_strtoull
	mov	x21, x0
	mov	x0, x20
	mov	x1, x21
	bl	_init_table
	bl	_verify_chains
	mov	x19, x0
	adrp	x22, _nprobe@PAGE
	ldrb	w8, [x22, _nprobe@PAGEOFF]
Lloh20:
	adrp	x9, _nkeys@PAGE
Lloh21:
	ldr	w9, [x9, _nkeys@PAGEOFF]
Lloh22:
	adrp	x10, _nbucket@PAGE
Lloh23:
	ldr	w10, [x10, _nbucket@PAGEOFF]
Lloh24:
	adrp	x11, _nnodes@PAGE
Lloh25:
	ldr	w11, [x11, _nnodes@PAGEOFF]
	cmp	w8, #0
	mov	w8, #2097152                    ; =0x200000
	csel	x8, x8, xzr, ne
	stp	x8, x21, [sp, #32]
	stp	x10, x11, [sp, #16]
	stp	x20, x9, [sp]
Lloh26:
	adrp	x0, l_.str.3@PAGE
Lloh27:
	add	x0, x0, l_.str.3@PAGEOFF
	bl	_printf
Lloh28:
	adrp	x8, l_.str.6@PAGE
Lloh29:
	add	x8, x8, l_.str.6@PAGEOFF
Lloh30:
	adrp	x9, l_.str.5@PAGE
Lloh31:
	add	x9, x9, l_.str.5@PAGEOFF
	cmp	w19, #0
	csel	x8, x9, x8, eq
	str	x8, [sp]
Lloh32:
	adrp	x0, l_.str.4@PAGE
Lloh33:
	add	x0, x0, l_.str.4@PAGEOFF
	bl	_printf
	cbz	w19, LBB0_24
; %bb.11:
	str	x19, [sp]
Lloh34:
	adrp	x0, l_.str.7@PAGE
Lloh35:
	add	x0, x0, l_.str.7@PAGEOFF
	b	LBB0_42
LBB0_12:
	cmp	w19, #8
	b.ne	LBB0_22
; %bb.13:
	ldr	x0, [x25, #16]
	bl	_atoi
	mov	x23, x0
	ldr	x0, [x25, #24]
	bl	_atoi
	mov	x26, x0
	ldr	x0, [x25, #32]
	bl	_atoi
	mov	x28, x0
	ldr	x0, [x25, #40]
	mov	x1, #0                          ; =0x0
	mov	w2, #10                         ; =0xa
	bl	_strtoull
	str	x0, [sp, #104]                  ; 8-byte Folded Spill
	ldr	x0, [x25, #48]
	mov	x1, #0                          ; =0x0
	mov	w2, #10                         ; =0xa
	bl	_strtoull
	str	x0, [sp, #96]                   ; 8-byte Folded Spill
	ldr	x0, [x25, #56]
	mov	x1, #0                          ; =0x0
	mov	w2, #10                         ; =0xa
	bl	_strtoull
	mov	x24, x0
	ldr	x0, [x25, #64]
Lloh36:
	adrp	x1, l_.str.18@PAGE
Lloh37:
	add	x1, x1, l_.str.18@PAGEOFF
	bl	_strtok
	cbz	x0, LBB0_23
; %bb.14:
	mov	w27, #0                         ; =0x0
	mov	x19, #0                         ; =0x0
	mov	x21, #0                         ; =0x0
	sub	x22, x29, #208
Lloh38:
	adrp	x25, l_.str.18@PAGE
Lloh39:
	add	x25, x25, l_.str.18@PAGEOFF
LBB0_15:                                ; =>This Inner Loop Header: Depth=1
	bl	_atoi
	add	x20, x21, #1
	str	w0, [x22, x21, lsl #2]
	mov	x0, #0                          ; =0x0
	mov	x1, x25
	bl	_strtok
	sub	x19, x19, #4
	add	w27, w27, #4
	cbz	x0, LBB0_17
; %bb.16:                               ;   in Loop: Header=BB0_15 Depth=1
	cmp	x21, #15
	mov	x21, x20
	b.lo	LBB0_15
LBB0_17:
	cmp	w26, #1
	b.lt	LBB0_23
; %bb.18:
	cmp	w28, #0
	b.le	LBB0_23
; %bb.19:
	mov	x0, x23
	mov	x1, x24
	bl	_init_table
	bl	_verify_chains
                                        ; kill: def $w0 killed $w0 def $x0
	cbz	w0, LBB0_46
; %bb.20:
Lloh40:
	adrp	x8, ___stderrp@GOTPAGE
Lloh41:
	ldr	x8, [x8, ___stderrp@GOTPAGEOFF]
Lloh42:
	ldr	x8, [x8]
	str	x0, [sp]
Lloh43:
	adrp	x1, l_.str.20@PAGE
Lloh44:
	add	x1, x1, l_.str.20@PAGEOFF
	mov	x0, x8
	bl	_fprintf
	mov	w0, #1                          ; =0x1
	b	LBB0_7
LBB0_21:
Lloh45:
	adrp	x8, ___stderrp@GOTPAGE
Lloh46:
	ldr	x8, [x8, ___stderrp@GOTPAGEOFF]
Lloh47:
	ldr	x3, [x8]
Lloh48:
	adrp	x0, l_.str.2@PAGE
Lloh49:
	add	x0, x0, l_.str.2@PAGEOFF
	mov	w1, #24                         ; =0x18
	b	LBB0_2
LBB0_22:
Lloh50:
	adrp	x8, ___stderrp@GOTPAGE
Lloh51:
	ldr	x8, [x8, ___stderrp@GOTPAGEOFF]
Lloh52:
	ldr	x3, [x8]
Lloh53:
	adrp	x0, l_.str.17@PAGE
Lloh54:
	add	x0, x0, l_.str.17@PAGEOFF
	mov	w1, #72                         ; =0x48
	b	LBB0_2
LBB0_23:
Lloh55:
	adrp	x8, ___stderrp@GOTPAGE
Lloh56:
	ldr	x8, [x8, ___stderrp@GOTPAGEOFF]
Lloh57:
	ldr	x3, [x8]
Lloh58:
	adrp	x0, l_.str.19@PAGE
Lloh59:
	add	x0, x0, l_.str.19@PAGEOFF
	mov	w1, #9                          ; =0x9
	b	LBB0_2
LBB0_24:
	ldrb	w8, [x22, _nprobe@PAGEOFF]
	cmp	w8, #1
	b.ne	LBB0_38
; %bb.25:
	mov	x8, #0                          ; =0x0
	mov	x21, #0                         ; =0x0
	mov	x22, #0                         ; =0x0
Lloh60:
	adrp	x9, _probes@PAGE
Lloh61:
	ldr	x9, [x9, _probes@PAGEOFF]
Lloh62:
	adrp	x10, _heads@PAGE
Lloh63:
	ldr	x10, [x10, _heads@PAGEOFF]
Lloh64:
	adrp	x11, _bmask@PAGE
Lloh65:
	ldr	w11, [x11, _bmask@PAGEOFF]
	mov	x12, #36045                     ; =0x8ccd
	movk	x12, #60757, lsl #16
	movk	x12, #45015, lsl #32
	movk	x12, #65361, lsl #48
	mov	x13, #60499                     ; =0xec53
	movk	x13, #6789, lsl #16
	movk	x13, #47614, lsl #32
	movk	x13, #50382, lsl #48
	b	LBB0_29
LBB0_26:                                ;   in Loop: Header=BB0_29 Depth=1
	mov	x15, #0                         ; =0x0
LBB0_27:                                ;   in Loop: Header=BB0_29 Depth=1
	add	x14, x14, x15, lsl #2
	ldr	w14, [x14, #16]
	add	x21, x21, x14
	add	x22, x22, #1
LBB0_28:                                ;   in Loop: Header=BB0_29 Depth=1
	add	x8, x8, #1
	cmp	x8, #512, lsl #12               ; =2097152
	b.eq	LBB0_39
LBB0_29:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_30 Depth 2
	ldr	w15, [x9, x8, lsl #2]
	mul	x14, x15, x12
	eor	x14, x14, x14, lsr #33
	mul	x14, x14, x13
	lsr	x14, x14, #32
	and	w14, w11, w14
	ldr	x14, [x10, w14, uxtw #3]
	cbz	x14, LBB0_28
LBB0_30:                                ;   Parent Loop BB0_29 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldr	w16, [x14]
	cmp	w16, w15
	b.eq	LBB0_26
; %bb.31:                               ;   in Loop: Header=BB0_30 Depth=2
	ldr	w16, [x14, #4]
	cmp	w16, w15
	b.eq	LBB0_35
; %bb.32:                               ;   in Loop: Header=BB0_30 Depth=2
	ldr	w16, [x14, #8]
	cmp	w16, w15
	b.eq	LBB0_36
; %bb.33:                               ;   in Loop: Header=BB0_30 Depth=2
	ldr	w16, [x14, #12]
	cmp	w16, w15
	b.eq	LBB0_37
; %bb.34:                               ;   in Loop: Header=BB0_30 Depth=2
	ldr	x14, [x14, #32]
	cbnz	x14, LBB0_30
	b	LBB0_28
LBB0_35:                                ;   in Loop: Header=BB0_29 Depth=1
	mov	w15, #1                         ; =0x1
	b	LBB0_27
LBB0_36:                                ;   in Loop: Header=BB0_29 Depth=1
	mov	w15, #2                         ; =0x2
	b	LBB0_27
LBB0_37:                                ;   in Loop: Header=BB0_29 Depth=1
	mov	w15, #3                         ; =0x3
	b	LBB0_27
LBB0_38:
	mov	x22, #0                         ; =0x0
	mov	x21, #0                         ; =0x0
	movi.2d	v0, #0000000000000000
	b	LBB0_40
LBB0_39:
	mov	x8, #4701758010974797824        ; =0x4140000000000000
	fmov	d0, x8
LBB0_40:
	ucvtf	d1, x22
	fdiv	d0, d1, d0
	stp	x21, x22, [sp]
	str	d0, [sp, #16]
Lloh66:
	adrp	x0, l_.str.8@PAGE
Lloh67:
	add	x0, x0, l_.str.8@PAGEOFF
	bl	_printf
	mov	w9, #5000                       ; =0x1388
	adrp	x8, _nhit@PAGE
	ldrb	w8, [x8, _nhit@PAGEOFF]
	mov	w10, #524288                    ; =0x80000
	cmp	w8, #0
	csel	w8, w10, wzr, ne
	orr	w10, w8, w9
	add	x9, x22, x9
	cmp	x9, x8
	ccmp	x22, x10, #2, hs
	b.ls	LBB0_43
; %bb.41:
	str	x8, [sp]
Lloh68:
	adrp	x0, l_.str.9@PAGE
Lloh69:
	add	x0, x0, l_.str.9@PAGEOFF
LBB0_42:
	bl	_printf
	mov	w0, #1                          ; =0x1
	b	LBB0_7
LBB0_43:
	mov	x23, #0                         ; =0x0
	mov	w28, #0                         ; =0x0
	adrp	x25, _probes@PAGE
Lloh70:
	adrp	x26, l_.str.11@PAGE
Lloh71:
	add	x26, x26, l_.str.11@PAGEOFF
Lloh72:
	adrp	x27, l_.str.12@PAGE
Lloh73:
	add	x27, x27, l_.str.12@PAGEOFF
	mov	w24, #68                        ; =0x44
Lloh74:
	adrp	x19, l_.str.10@PAGE
Lloh75:
	add	x19, x19, l_.str.10@PAGEOFF
LBB0_44:                                ; =>This Inner Loop Header: Depth=1
Lloh76:
	adrp	x8, l___const.main.KSG@PAGE
Lloh77:
	add	x8, x8, l___const.main.KSG@PAGEOFF
	ldr	w20, [x8, x23]
	ldr	x1, [x25, _probes@PAGEOFF]
	mov	x0, x20
	bl	_probe_A
	cmp	x0, x21
	ccmp	x1, x22, #0, eq
	cinc	w28, w28, ne
	csel	x8, x27, x26, ne
	mov	w9, #65                         ; =0x41
	stp	x9, x20, [sp]
	stp	x0, x1, [sp, #16]
	str	x8, [sp, #32]
	mov	x0, x19
	bl	_printf
	ldr	x1, [x25, _probes@PAGEOFF]
	mov	x0, x20
	bl	_probe_B
	cmp	x0, x21
	ccmp	x1, x22, #0, eq
	cinc	w28, w28, ne
	csel	x8, x27, x26, ne
	mov	w9, #66                         ; =0x42
	stp	x9, x20, [sp]
	stp	x0, x1, [sp, #16]
	str	x8, [sp, #32]
	mov	x0, x19
	bl	_printf
	ldr	x1, [x25, _probes@PAGEOFF]
	mov	x0, x20
	bl	_probe_C
	cmp	x0, x21
	ccmp	x1, x22, #0, eq
	cinc	w28, w28, ne
	csel	x8, x27, x26, ne
	mov	w9, #67                         ; =0x43
	stp	x9, x20, [sp]
	stp	x0, x1, [sp, #16]
	str	x8, [sp, #32]
	mov	x0, x19
	bl	_printf
	ldr	x1, [x25, _probes@PAGEOFF]
	mov	x0, x20
	bl	_probe_D
	cmp	x0, x21
	ccmp	x1, x22, #0, eq
	cinc	w28, w28, ne
	csel	x8, x27, x26, ne
	stp	x24, x20, [sp]
	stp	x0, x1, [sp, #16]
	str	x8, [sp, #32]
	mov	x0, x19
	bl	_printf
	add	x23, x23, #4
	cmp	x23, #16
	b.ne	LBB0_44
; %bb.45:
	cmp	w28, #0
	cset	w19, ne
Lloh78:
	adrp	x8, l_.str.15@PAGE
Lloh79:
	add	x8, x8, l_.str.15@PAGEOFF
Lloh80:
	adrp	x9, l_.str.14@PAGE
Lloh81:
	add	x9, x9, l_.str.14@PAGEOFF
	csel	x8, x9, x8, ne
	stp	x21, x22, [sp, #8]
	str	x8, [sp]
Lloh82:
	adrp	x0, l_.str.13@PAGE
Lloh83:
	add	x0, x0, l_.str.13@PAGEOFF
	bl	_printf
	mov	x0, x19
	b	LBB0_7
LBB0_46:
	sub	x9, x20, #1
	adrp	x8, lCPI0_0@PAGE
	cmp	x9, #7
	b.hs	LBB0_48
; %bb.47:
	mov	x9, #0                          ; =0x0
	mov	x10, #0                         ; =0x0
	b	LBB0_51
LBB0_48:
	and	x9, x20, #0x7ffffffffffffff8
	lsl	x10, x9, #2
	add	x11, sp, #384
	add	x11, x11, #64
	add	x12, sp, #128
	add	x12, x12, #64
	and	x13, x20, #0xfffffffffffffff8
	sub	x14, x29, #208
	ldr	q0, [x8, lCPI0_0@PAGEOFF]
	add	x14, x14, #16
LBB0_49:                                ; =>This Inner Loop Header: Depth=1
	ldp	q1, q16, [x14, #-16]
	mov.16b	v2, v1
	mov.16b	v3, v1
	mov.16b	v4, v1
	mov.16b	v17, v16
	mov.16b	v18, v16
	mov.16b	v19, v16
	sub	x15, x12, #64
	stp	q0, q0, [x11, #-32]
	stp	q0, q0, [x11, #-64]
	stp	q0, q0, [x11, #32]
	st4.4s	{ v1, v2, v3, v4 }, [x15]
	st4.4s	{ v16, v17, v18, v19 }, [x12]
	stp	q0, q0, [x11], #128
	add	x12, x12, #128
	add	x14, x14, #32
	subs	x13, x13, #8
	b.ne	LBB0_49
; %bb.50:
	cmp	x20, x9
	b.eq	LBB0_53
LBB0_51:
	sub	x13, x29, #208
	sub	x11, x9, x20
	lsl	x12, x10, #2
	add	x10, sp, #384
	add	x10, x10, x12
	add	x14, sp, #128
	add	x12, x14, x12
	ldr	q0, [x8, lCPI0_0@PAGEOFF]
	add	x8, x13, x9, lsl #2
LBB0_52:                                ; =>This Inner Loop Header: Depth=1
	str	q0, [x10], #16
	ld1r.4s	{ v1 }, [x8], #4
	str	q1, [x12], #16
	adds	x11, x11, #1
	b.lo	LBB0_52
LBB0_53:
	neg	x20, x19
	ldp	x9, x8, [sp, #96]               ; 16-byte Folded Reload
	stp	x8, x9, [sp, #40]
	stp	x27, x24, [sp, #24]
	str	x28, [sp, #64]                  ; 8-byte Folded Spill
	stp	x26, x28, [sp, #8]
Lloh84:
	adrp	x0, l_.str.21@PAGE
Lloh85:
	add	x0, x0, l_.str.21@PAGEOFF
	str	x23, [sp]
	bl	_printf
	and	w8, w27, #0xff
	mov	w9, #52429                      ; =0xcccd
	movk	w9, #52428, lsl #16
	mul	w8, w8, w9
	mov	w9, #858993459                  ; =0x33333333
	mov	w19, #5                         ; =0x5
	cmp	w8, w9
	b.hi	LBB0_56
; %bb.54:
	mov	w8, #3                          ; =0x3
LBB0_55:                                ; =>This Inner Loop Header: Depth=1
	add	w9, w19, #2
	cmp	w19, #5
	csel	w19, w8, w9, eq
	sdiv	w9, w27, w19
	msub	w9, w9, w19, w27
	cbz	w9, LBB0_55
LBB0_56:
	mov	x21, #0                         ; =0x0
	add	x22, sp, #384
	add	x23, sp, #128
	adrp	x25, _probes@PAGE
Lloh86:
	adrp	x24, _ARM_FN@PAGE
Lloh87:
	add	x24, x24, _ARM_FN@PAGEOFF
LBB0_57:                                ; =>This Inner Loop Header: Depth=1
	ldrsw	x8, [x22, x21, lsl #2]
	ldr	x8, [x24, x8, lsl #3]
	ldr	w0, [x23, x21, lsl #2]
	ldr	x1, [x25, _probes@PAGEOFF]
	blr	x8
	add	x21, x21, #1
	cmp	x20, x21
	b.ne	LBB0_57
; %bb.58:
	mov	x21, #0                         ; =0x0
	add	x22, sp, #384
	add	x23, sp, #128
LBB0_59:                                ; =>This Inner Loop Header: Depth=1
	ldrsw	x8, [x22, x21]
	ldr	x8, [x24, x8, lsl #3]
	ldr	w0, [x23, x21]
	ldr	x1, [x25, _probes@PAGEOFF]
	blr	x8
	add	x21, x21, #4
	subs	x20, x20, #1
	b.ne	LBB0_59
; %bb.60:
	str	x26, [sp, #72]                  ; 8-byte Folded Spill
	mov	w9, #0                          ; =0x0
	mov	x8, #225833675390976            ; =0xcd6500000000
	movk	x8, #16845, lsl #48
	fmov	d8, x8
	mov	x8, #4701758010974797824        ; =0x4140000000000000
	fmov	d9, x8
	movi.2d	v10, #0000000000000000
	str	w19, [sp, #84]                  ; 4-byte Folded Spill
LBB0_61:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_62 Depth 2
	str	x9, [sp, #88]                   ; 8-byte Folded Spill
	mul	w8, w9, w19
	sdiv	w9, w8, w27
	msub	w22, w9, w27, w8
	mov	x23, x27
LBB0_62:                                ;   Parent Loop BB0_61 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	sdiv	w8, w22, w27
	msub	w21, w8, w27, w22
	add	x1, sp, #112
	mov	w0, #12                         ; =0xc
	bl	_clock_gettime
	ldp	d0, d1, [sp, #112]
	scvtf	d0, d0
	scvtf	d1, d1
	fmadd	d11, d0, d8, d1
	add	x1, sp, #112
	mov	w0, #6                          ; =0x6
	bl	_clock_gettime
	ldp	d0, d1, [sp, #112]
	scvtf	d0, d0
	scvtf	d1, d1
	add	x8, sp, #384
	ldrsw	x19, [x8, w21, sxtw #2]
	fmadd	d12, d0, d8, d1
	mov	x20, x24
	ldr	x8, [x24, x19, lsl #3]
	add	x9, sp, #128
	ldr	w24, [x9, w21, sxtw #2]
	mov	x28, x25
	ldr	x1, [x25, _probes@PAGEOFF]
	mov	x0, x24
	blr	x8
	mov	x25, x0
	mov	x26, x1
	add	x1, sp, #112
	mov	w0, #6                          ; =0x6
	bl	_clock_gettime
	ldp	d0, d1, [sp, #112]
	scvtf	d0, d0
	scvtf	d1, d1
	fmadd	d13, d0, d8, d1
	add	x1, sp, #112
	mov	w0, #12                         ; =0xc
	bl	_clock_gettime
	ldp	d0, d1, [sp, #112]
	scvtf	d0, d0
	scvtf	d1, d1
	fmadd	d0, d0, d8, d1
Lloh88:
	adrp	x8, _ARM_NAME@PAGE
Lloh89:
	add	x8, x8, _ARM_NAME@PAGEOFF
	ldrsb	x21, [x8, x19]
	fsub	d0, d0, d11
	adrp	x8, _nprobe@PAGE
	ldrb	w8, [x8, _nprobe@PAGEOFF]
	cmp	w8, #0
	fcsel	d1, d9, d10, ne
	fdiv	d0, d0, d1
	fsub	d2, d13, d12
	fdiv	d1, d2, d1
	stp	x25, x26, [sp, #40]
	stp	x21, x24, [sp, #8]
	ldr	x8, [sp, #88]                   ; 8-byte Folded Reload
	str	x8, [sp]
	stp	d0, d1, [sp, #24]
Lloh90:
	adrp	x0, l_.str.22@PAGE
Lloh91:
	add	x0, x0, l_.str.22@PAGEOFF
	bl	_printf
	ldp	x8, x9, [sp, #96]               ; 16-byte Folded Reload
	cmp	x25, x9
	ccmp	x26, x8, #0, eq
	b.ne	LBB0_71
; %bb.63:                               ;   in Loop: Header=BB0_62 Depth=2
	add	w22, w22, #1
	subs	w23, w23, #1
	mov	x25, x28
	mov	x24, x20
	b.ne	LBB0_62
; %bb.64:                               ;   in Loop: Header=BB0_61 Depth=1
	ldr	x9, [sp, #88]                   ; 8-byte Folded Reload
	add	w9, w9, #1
	ldr	x8, [sp, #72]                   ; 8-byte Folded Reload
	cmp	w9, w8
	ldr	w19, [sp, #84]                  ; 4-byte Folded Reload
	b.ne	LBB0_61
; %bb.65:
	mov	w9, #0                          ; =0x0
	mov	x8, #225833675390976            ; =0xcd6500000000
	movk	x8, #16845, lsl #48
	fmov	d8, x8
	mov	x8, #4701758010974797824        ; =0x4140000000000000
	fmov	d9, x8
	movi.2d	v10, #0000000000000000
LBB0_66:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_67 Depth 2
	str	x9, [sp, #88]                   ; 8-byte Folded Spill
	mul	w8, w9, w19
	sdiv	w9, w8, w27
	msub	w22, w9, w27, w8
	mov	x23, x27
LBB0_67:                                ;   Parent Loop BB0_66 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	sdiv	w8, w22, w27
	msub	w19, w8, w27, w22
Lloh92:
	adrp	x8, _scrub@PAGE
Lloh93:
	ldr	x0, [x8, _scrub@PAGEOFF]
	mov	w1, #170                        ; =0xaa
	mov	w2, #268435456                  ; =0x10000000
	bl	_memset
	add	x1, sp, #112
	mov	w0, #12                         ; =0xc
	bl	_clock_gettime
	ldp	d0, d1, [sp, #112]
	scvtf	d0, d0
	scvtf	d1, d1
	fmadd	d11, d0, d8, d1
	add	x1, sp, #112
	mov	w0, #6                          ; =0x6
	bl	_clock_gettime
	ldp	d0, d1, [sp, #112]
	scvtf	d0, d0
	scvtf	d1, d1
	add	x8, sp, #384
	ldrsw	x21, [x8, w19, sxtw #2]
	fmadd	d12, d0, d8, d1
	ldr	x8, [x24, x21, lsl #3]
	add	x9, sp, #128
	ldr	w24, [x9, w19, sxtw #2]
	ldr	x1, [x25, _probes@PAGEOFF]
	mov	x0, x24
	blr	x8
	mov	x25, x0
	mov	x26, x1
	add	x1, sp, #112
	mov	w0, #6                          ; =0x6
	bl	_clock_gettime
	ldp	d0, d1, [sp, #112]
	scvtf	d0, d0
	scvtf	d1, d1
	fmadd	d13, d0, d8, d1
	add	x1, sp, #112
	mov	w0, #12                         ; =0xc
	bl	_clock_gettime
	ldp	d0, d1, [sp, #112]
	scvtf	d0, d0
	scvtf	d1, d1
	fmadd	d0, d0, d8, d1
Lloh94:
	adrp	x8, _ARM_NAME@PAGE
Lloh95:
	add	x8, x8, _ARM_NAME@PAGEOFF
	ldrsb	x21, [x8, x21]
	fsub	d0, d0, d11
	adrp	x8, _nprobe@PAGE
	ldrb	w8, [x8, _nprobe@PAGEOFF]
	cmp	w8, #0
	fcsel	d1, d9, d10, ne
	fdiv	d0, d0, d1
	fsub	d2, d13, d12
	fdiv	d1, d2, d1
	stp	x25, x26, [sp, #40]
	stp	x21, x24, [sp, #8]
	ldr	x8, [sp, #88]                   ; 8-byte Folded Reload
	str	x8, [sp]
	stp	d0, d1, [sp, #24]
Lloh96:
	adrp	x0, l_.str.25@PAGE
Lloh97:
	add	x0, x0, l_.str.25@PAGEOFF
	bl	_printf
	ldp	x8, x9, [sp, #96]               ; 16-byte Folded Reload
	cmp	x25, x9
	ccmp	x26, x8, #0, eq
	b.ne	LBB0_73
; %bb.68:                               ;   in Loop: Header=BB0_67 Depth=2
	add	w22, w22, #1
	subs	w23, w23, #1
	mov	x25, x28
	mov	x24, x20
	b.ne	LBB0_67
; %bb.69:                               ;   in Loop: Header=BB0_66 Depth=1
	ldr	x9, [sp, #88]                   ; 8-byte Folded Reload
	add	w9, w9, #1
	ldr	x8, [sp, #64]                   ; 8-byte Folded Reload
	cmp	w9, w8
	ldr	w19, [sp, #84]                  ; 4-byte Folded Reload
	b.ne	LBB0_66
; %bb.70:
	ldp	x8, x9, [sp, #64]               ; 16-byte Folded Reload
                                        ; kill: def $w8 killed $w8 killed $x8 def $x8
                                        ; kill: def $w9 killed $w9 killed $x9 def $x9
	stp	x9, x8, [sp]
Lloh98:
	adrp	x0, l_.str.27@PAGE
Lloh99:
	add	x0, x0, l_.str.27@PAGEOFF
	bl	_printf
	mov	w0, #0                          ; =0x0
	b	LBB0_7
LBB0_71:
Lloh100:
	adrp	x8, ___stderrp@GOTPAGE
Lloh101:
	ldr	x8, [x8, ___stderrp@GOTPAGEOFF]
Lloh102:
	ldr	x0, [x8]
	ldp	x9, x8, [sp, #96]               ; 16-byte Folded Reload
	stp	x8, x9, [sp, #40]
	stp	x25, x26, [sp, #24]
                                        ; kill: def $w24 killed $w24 killed $x24 def $x24
	stp	x21, x24, [sp, #8]
	ldr	x20, [sp, #88]                  ; 8-byte Folded Reload
                                        ; kill: def $w20 killed $w20 killed $x20 def $x20
Lloh103:
	adrp	x1, l_.str.23@PAGE
Lloh104:
	add	x1, x1, l_.str.23@PAGEOFF
	str	x20, [sp]
LBB0_72:
	bl	_fprintf
Lloh105:
	adrp	x0, l_str.38@PAGE
Lloh106:
	add	x0, x0, l_str.38@PAGEOFF
	bl	_puts
	mov	w0, #2                          ; =0x2
	b	LBB0_7
LBB0_73:
Lloh107:
	adrp	x8, ___stderrp@GOTPAGE
Lloh108:
	ldr	x8, [x8, ___stderrp@GOTPAGEOFF]
Lloh109:
	ldr	x0, [x8]
	ldp	x9, x8, [sp, #96]               ; 16-byte Folded Reload
	stp	x8, x9, [sp, #40]
	stp	x25, x26, [sp, #24]
                                        ; kill: def $w24 killed $w24 killed $x24 def $x24
	stp	x21, x24, [sp, #8]
	ldr	x23, [sp, #88]                  ; 8-byte Folded Reload
                                        ; kill: def $w23 killed $w23 killed $x23 def $x23
Lloh110:
	adrp	x1, l_.str.26@PAGE
Lloh111:
	add	x1, x1, l_.str.26@PAGEOFF
	str	x23, [sp]
	b	LBB0_72
LBB0_74:
	bl	___stack_chk_fail
	.loh AdrpLdrGotLdr	Lloh0, Lloh1, Lloh2
	.loh AdrpAdd	Lloh6, Lloh7
	.loh AdrpLdrGotLdr	Lloh3, Lloh4, Lloh5
	.loh AdrpAdd	Lloh8, Lloh9
	.loh AdrpAdd	Lloh10, Lloh11
	.loh AdrpAdd	Lloh15, Lloh16
	.loh AdrpLdrGotLdr	Lloh12, Lloh13, Lloh14
	.loh AdrpLdrGotLdr	Lloh17, Lloh18, Lloh19
	.loh AdrpAdd	Lloh32, Lloh33
	.loh AdrpAdd	Lloh30, Lloh31
	.loh AdrpAdd	Lloh28, Lloh29
	.loh AdrpAdd	Lloh26, Lloh27
	.loh AdrpLdr	Lloh24, Lloh25
	.loh AdrpLdr	Lloh22, Lloh23
	.loh AdrpLdr	Lloh20, Lloh21
	.loh AdrpAdd	Lloh34, Lloh35
	.loh AdrpAdd	Lloh36, Lloh37
	.loh AdrpAdd	Lloh38, Lloh39
	.loh AdrpAdd	Lloh43, Lloh44
	.loh AdrpLdrGotLdr	Lloh40, Lloh41, Lloh42
	.loh AdrpAdd	Lloh48, Lloh49
	.loh AdrpLdrGotLdr	Lloh45, Lloh46, Lloh47
	.loh AdrpAdd	Lloh53, Lloh54
	.loh AdrpLdrGotLdr	Lloh50, Lloh51, Lloh52
	.loh AdrpAdd	Lloh58, Lloh59
	.loh AdrpLdrGotLdr	Lloh55, Lloh56, Lloh57
	.loh AdrpLdr	Lloh64, Lloh65
	.loh AdrpLdr	Lloh62, Lloh63
	.loh AdrpLdr	Lloh60, Lloh61
	.loh AdrpAdd	Lloh66, Lloh67
	.loh AdrpAdd	Lloh68, Lloh69
	.loh AdrpAdd	Lloh74, Lloh75
	.loh AdrpAdd	Lloh72, Lloh73
	.loh AdrpAdd	Lloh70, Lloh71
	.loh AdrpAdd	Lloh76, Lloh77
	.loh AdrpAdd	Lloh82, Lloh83
	.loh AdrpAdd	Lloh80, Lloh81
	.loh AdrpAdd	Lloh78, Lloh79
	.loh AdrpAdd	Lloh84, Lloh85
	.loh AdrpAdd	Lloh86, Lloh87
	.loh AdrpAdd	Lloh90, Lloh91
	.loh AdrpAdd	Lloh88, Lloh89
	.loh AdrpAdd	Lloh96, Lloh97
	.loh AdrpAdd	Lloh94, Lloh95
	.loh AdrpLdr	Lloh92, Lloh93
	.loh AdrpAdd	Lloh98, Lloh99
	.loh AdrpAdd	Lloh103, Lloh104
	.loh AdrpLdrGotLdr	Lloh100, Lloh101, Lloh102
	.loh AdrpAdd	Lloh105, Lloh106
	.loh AdrpAdd	Lloh110, Lloh111
	.loh AdrpLdrGotLdr	Lloh107, Lloh108, Lloh109
	.cfi_endproc
                                        ; -- End function
	.section	__TEXT,__literal16,16byte_literals
	.p2align	4, 0x0                          ; -- Begin function init_table
lCPI1_0:
	.long	0                               ; 0x0
	.long	1                               ; 0x1
	.long	2                               ; 0x2
	.long	3                               ; 0x3
	.section	__TEXT,__text,regular,pure_instructions
	.p2align	2
_init_table:                            ; @init_table
	.cfi_startproc
; %bb.0:
	sub	sp, sp, #160
	stp	x28, x27, [sp, #64]             ; 16-byte Folded Spill
	stp	x26, x25, [sp, #80]             ; 16-byte Folded Spill
	stp	x24, x23, [sp, #96]             ; 16-byte Folded Spill
	stp	x22, x21, [sp, #112]            ; 16-byte Folded Spill
	stp	x20, x19, [sp, #128]            ; 16-byte Folded Spill
	stp	x29, x30, [sp, #144]            ; 16-byte Folded Spill
	add	x29, sp, #144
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
	mov	x21, x1
	cmp	w0, #32
	b.eq	LBB1_3
; %bb.1:
	cmp	w0, #64
	b.ne	LBB1_67
; %bb.2:
	mov	w19, #4194304                   ; =0x400000
	b	LBB1_4
LBB1_3:
	mov	w19, #2097152                   ; =0x200000
LBB1_4:
	adrp	x8, _nkeys@PAGE
	str	w19, [x8, _nkeys@PAGEOFF]
	mov	w8, #1                          ; =0x1
Lloh112:
	adrp	x9, _nprobe@PAGE
	strb	w8, [x9, _nprobe@PAGEOFF]
	lsr	w22, w19, #4
Lloh113:
	adrp	x9, _nbucket@PAGE
	str	w22, [x9, _nbucket@PAGEOFF]
	sub	w28, w22, #1
Lloh114:
	adrp	x9, _bmask@PAGE
	str	w28, [x9, _bmask@PAGEOFF]
Lloh115:
	adrp	x9, _nhit@PAGE
	strb	w8, [x9, _nhit@PAGEOFF]
	ubfiz	x25, x19, #2, #32
	mov	x0, x25
	bl	_malloc
	mov	x20, x0
	adrp	x8, _keys@PAGE
	str	x0, [x8, _keys@PAGEOFF]
	mov	w0, #8388608                    ; =0x800000
	bl	_malloc
	mov	x27, x0
	adrp	x8, _probes@PAGE
	str	x0, [x8, _probes@PAGEOFF]
	ubfiz	x0, x22, #3, #32
	bl	_malloc
	adrp	x8, _heads@PAGE
	str	x0, [x8, _heads@PAGEOFF]
	cbz	x20, LBB1_60
; %bb.5:
	cbz	x27, LBB1_60
; %bb.6:
	cbz	x0, LBB1_60
; %bb.7:
	str	x0, [sp, #8]                    ; 8-byte Folded Spill
	mov	w0, #268435456                  ; =0x10000000
	bl	_malloc
	adrp	x8, _scrub@PAGE
	str	x0, [x8, _scrub@PAGEOFF]
	cbz	x0, LBB1_61
; %bb.8:
	mov	x8, #0                          ; =0x0
	mov	x26, #58809                     ; =0xe5b9
	movk	x26, #7396, lsl #16
	movk	x26, #18285, lsl #32
	movk	x26, #48984, lsl #48
	mov	x24, #31765                     ; =0x7c15
	movk	x24, #32586, lsl #16
	movk	x24, #31161, lsl #32
	movk	x24, #40503, lsl #48
	mov	x23, #4587                      ; =0x11eb
	movk	x23, #4913, lsl #16
	movk	x23, #18875, lsl #32
	movk	x23, #38096, lsl #48
	mov	w11, w19
LBB1_9:                                 ; =>This Inner Loop Header: Depth=1
	add	x21, x21, x24
	eor	x9, x21, x21, lsr #30
	mul	x9, x9, x26
	eor	x9, x9, x9, lsr #27
	mul	x9, x9, x23
	lsr	x10, x9, #31
	eor	w9, w10, w9
	cmn	w9, #1
	b.eq	LBB1_9
; %bb.10:                               ;   in Loop: Header=BB1_9 Depth=1
	str	w9, [x20, x8, lsl #2]
	add	x8, x8, #1
	cmp	x8, x11
	b.ne	LBB1_9
; %bb.11:
	str	x11, [sp, #48]                  ; 8-byte Folded Spill
	str	x27, [sp]                       ; 8-byte Folded Spill
	mov	x0, x22
	mov	w1, #4                          ; =0x4
	bl	_calloc
	mov	x19, x0
	lsl	x27, x22, #2
	orr	x0, x27, #0x4
	bl	_malloc
	str	x0, [sp, #56]                   ; 8-byte Folded Spill
	mov	x0, x25
	mov	x25, x19
	bl	_malloc
	mov	x19, x0
	str	x27, [sp, #24]                  ; 8-byte Folded Spill
	mov	x0, x27
	bl	_malloc
	ldr	x12, [sp, #56]                  ; 8-byte Folded Reload
	cbz	x25, LBB1_62
; %bb.12:
	cbz	x12, LBB1_62
; %bb.13:
	mov	x13, x19
	cbz	x19, LBB1_62
; %bb.14:
	cbz	x0, LBB1_62
; %bb.15:
	mov	x27, #36045                     ; =0x8ccd
	movk	x27, #60757, lsl #16
	movk	x27, #45015, lsl #32
	movk	x27, #65361, lsl #48
	mov	x19, #60499                     ; =0xec53
	movk	x19, #6789, lsl #16
	movk	x19, #47614, lsl #32
	movk	x19, #50382, lsl #48
	ldr	x8, [sp, #48]                   ; 8-byte Folded Reload
	mov	x9, x20
LBB1_16:                                ; =>This Inner Loop Header: Depth=1
	ldr	w10, [x9], #4
	mul	x10, x10, x27
	eor	x10, x10, x10, lsr #33
	mul	x10, x10, x19
	lsr	x10, x10, #32
	and	w10, w28, w10
	ldr	w11, [x25, w10, uxtw #2]
	add	w11, w11, #1
	str	w11, [x25, w10, uxtw #2]
	subs	x8, x8, #1
	b.ne	LBB1_16
; %bb.17:
	stp	x0, x13, [sp, #32]              ; 16-byte Folded Spill
	mov	w9, #0                          ; =0x0
	ldr	x0, [sp, #24]                   ; 8-byte Folded Reload
LBB1_18:                                ; =>This Inner Loop Header: Depth=1
	str	w9, [x12, x8, lsl #2]
	ldr	w10, [x25, x8, lsl #2]
	add	w9, w10, w9
	add	x8, x8, #1
	cmp	x22, x8
	b.ne	LBB1_18
; %bb.19:
	str	x25, [sp, #16]                  ; 8-byte Folded Spill
	bl	_malloc
	cbz	x0, LBB1_63
; %bb.20:
	mov	x25, x0
	ldr	x1, [sp, #56]                   ; 8-byte Folded Reload
	ldr	x2, [sp, #24]                   ; 8-byte Folded Reload
	bl	_memcpy
	ldp	x14, x8, [sp, #40]              ; 16-byte Folded Reload
	mov	x9, x20
LBB1_21:                                ; =>This Inner Loop Header: Depth=1
	ldr	w10, [x9], #4
	mul	x11, x10, x27
	eor	x11, x11, x11, lsr #33
	mul	x11, x11, x19
	lsr	x11, x11, #32
	and	w11, w28, w11
	ldr	w12, [x25, w11, uxtw #2]
	add	w13, w12, #1
	str	w13, [x25, w11, uxtw #2]
	str	w10, [x14, x12, lsl #2]
	subs	x8, x8, #1
	b.ne	LBB1_21
; %bb.22:
	mov	x0, x25
	bl	_free
	movi.2d	v0, #0000000000000000
	mov	w8, #3                          ; =0x3
	dup.2d	v1, x8
	movi.2d	v2, #0000000000000000
	ldr	x19, [sp, #16]                  ; 8-byte Folded Reload
	add	x8, x19, #32
	mov	x9, x22
	movi.2d	v4, #0000000000000000
	movi.2d	v5, #0000000000000000
	movi.2d	v6, #0000000000000000
	movi.2d	v3, #0000000000000000
	movi.2d	v16, #0000000000000000
	movi.2d	v7, #0000000000000000
LBB1_23:                                ; =>This Inner Loop Header: Depth=1
	ldp	q17, q18, [x8, #-32]
	uaddw.2d	v19, v1, v17
	ldp	q20, q21, [x8], #64
	uaddw2.2d	v17, v1, v17
	uaddw.2d	v22, v1, v18
	uaddw2.2d	v18, v1, v18
	uaddw.2d	v23, v1, v20
	uaddw2.2d	v20, v1, v20
	uaddw.2d	v24, v1, v21
	usra.2d	v2, v17, #2
	usra.2d	v0, v19, #2
	uaddw2.2d	v17, v1, v21
	usra.2d	v5, v18, #2
	usra.2d	v4, v22, #2
	usra.2d	v3, v20, #2
	usra.2d	v6, v23, #2
	usra.2d	v7, v17, #2
	usra.2d	v16, v24, #2
	subs	x9, x9, #16
	b.ne	LBB1_23
; %bb.24:
	add.2d	v0, v4, v0
	add.2d	v1, v5, v2
	add.2d	v2, v16, v6
	add.2d	v0, v2, v0
	add.2d	v2, v7, v3
	add.2d	v1, v2, v1
	add.2d	v0, v0, v1
	addp.2d	d0, v0
	fmov	x9, d0
	adrp	x8, _nnodes@PAGE
	str	w9, [x8, _nnodes@PAGEOFF]
	str	x9, [sp, #24]                   ; 8-byte Folded Spill
	ubfiz	x1, x9, #6, #32
	mov	w0, #64                         ; =0x40
	bl	_aligned_alloc
	adrp	x8, _pool@PAGE
	str	x0, [x8, _pool@PAGEOFF]
	cbz	x0, LBB1_64
; %bb.25:
	mov	x28, x0
	mov	x9, #0                          ; =0x0
	mov	w8, #0                          ; =0x0
	ldp	x5, x10, [sp, #32]              ; 16-byte Folded Reload
	add	x10, x10, #8
	mov	w11, #-1                        ; =0xffffffff
	ldr	x4, [sp, #56]                   ; 8-byte Folded Reload
	b	LBB1_28
LBB1_26:                                ;   in Loop: Header=BB1_28 Depth=1
	add	w8, w13, w8
LBB1_27:                                ;   in Loop: Header=BB1_28 Depth=1
	add	x9, x9, #1
	cmp	x9, x22
	b.eq	LBB1_45
LBB1_28:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB1_33 Depth 2
	ldr	w12, [x19, x9, lsl #2]
	cbz	w12, LBB1_44
; %bb.29:                               ;   in Loop: Header=BB1_28 Depth=1
	str	w8, [x5, x9, lsl #2]
	add	w14, w12, #3
	lsr	w13, w14, #2
	cmp	w14, #4
	b.lo	LBB1_26
; %bb.30:                               ;   in Loop: Header=BB1_28 Depth=1
	mov	x14, #0                         ; =0x0
	ldr	w16, [x4, x9, lsl #2]
	ubfiz	x15, x13, #2, #32
	add	x16, x10, x16, lsl #2
	mov	w17, #1                         ; =0x1
	mov	x0, x8
	b	LBB1_33
LBB1_31:                                ;   in Loop: Header=BB1_33 Depth=2
	ldr	w3, [x16, #4]
	mov	x2, x3
LBB1_32:                                ;   in Loop: Header=BB1_33 Depth=2
	str	w3, [x1, #12]
	str	w2, [x1, #28]
	add	w0, w0, #1
	add	x2, x28, x0, lsl #6
	cmp	x17, x13
	csel	x2, x2, xzr, lo
	str	x2, [x1, #32]
	add	x14, x14, #4
	add	x17, x17, #1
	add	x16, x16, #16
	cmp	x15, x14
	b.eq	LBB1_26
LBB1_33:                                ;   Parent Loop BB1_28 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	cmp	x14, x12
	b.hs	LBB1_35
; %bb.34:                               ;   in Loop: Header=BB1_33 Depth=2
	ldur	w3, [x16, #-8]
	mov	x2, x3
	b	LBB1_36
LBB1_35:                                ;   in Loop: Header=BB1_33 Depth=2
	mov	w2, #0                          ; =0x0
	mov	w3, #-1                         ; =0xffffffff
LBB1_36:                                ;   in Loop: Header=BB1_33 Depth=2
	mov	w1, w0
	add	x1, x28, x1, lsl #6
	str	w3, [x1]
	str	w2, [x1, #16]
	add	x2, x14, #1
	cmp	x2, x12
	b.hs	LBB1_38
; %bb.37:                               ;   in Loop: Header=BB1_33 Depth=2
	ldur	w3, [x16, #-4]
	mov	x2, x3
	b	LBB1_39
LBB1_38:                                ;   in Loop: Header=BB1_33 Depth=2
	mov	w2, #0                          ; =0x0
	mov	w3, #-1                         ; =0xffffffff
LBB1_39:                                ;   in Loop: Header=BB1_33 Depth=2
	str	w3, [x1, #4]
	str	w2, [x1, #20]
	add	x2, x14, #2
	cmp	x2, x12
	b.hs	LBB1_41
; %bb.40:                               ;   in Loop: Header=BB1_33 Depth=2
	ldr	w3, [x16]
	mov	x2, x3
	b	LBB1_42
LBB1_41:                                ;   in Loop: Header=BB1_33 Depth=2
	mov	w2, #0                          ; =0x0
	mov	w3, #-1                         ; =0xffffffff
LBB1_42:                                ;   in Loop: Header=BB1_33 Depth=2
	str	w3, [x1, #8]
	str	w2, [x1, #24]
	add	x2, x14, #3
	cmp	x2, x12
	b.lo	LBB1_31
; %bb.43:                               ;   in Loop: Header=BB1_33 Depth=2
	mov	w2, #0                          ; =0x0
	mov	w3, #-1                         ; =0xffffffff
	b	LBB1_32
LBB1_44:                                ;   in Loop: Header=BB1_28 Depth=1
	str	w11, [x5, x9, lsl #2]
	b	LBB1_27
LBB1_45:
	ldr	x9, [sp, #24]                   ; 8-byte Folded Reload
	cmp	w8, w9
	b.ne	LBB1_65
; %bb.46:
	mov	w25, w9
	lsl	x0, x25, #2
	bl	_malloc
	mov	x27, x0
	mov	x19, x25
	lsl	x1, x25, #6
	mov	w0, #64                         ; =0x40
	bl	_aligned_alloc
	cbz	x27, LBB1_66
; %bb.47:
	mov	x25, x0
	cbz	x0, LBB1_66
; %bb.48:
	ldp	x13, x14, [sp, #24]             ; 16-byte Folded Reload
	ldr	x15, [sp, #8]                   ; 8-byte Folded Reload
	cbz	w13, LBB1_51
; %bb.49:
	cmp	x19, #3
	b.hi	LBB1_52
; %bb.50:
	mov	x8, #0                          ; =0x0
	b	LBB1_68
LBB1_51:
	mov	w8, #-1                         ; =0xffffffff
	b	LBB1_71
LBB1_52:
	adrp	x9, lCPI1_0@PAGE
	cmp	x19, #16
	b.hs	LBB1_54
; %bb.53:
	mov	x8, #0                          ; =0x0
	b	LBB1_58
LBB1_54:
	and	x8, x13, #0xfffffff0
	ldr	q0, [x9, lCPI1_0@PAGEOFF]
	add	x10, x27, #32
	movi.4s	v1, #4
	movi.4s	v2, #8
	movi.4s	v3, #12
	movi.4s	v4, #16
	mov	x11, x8
LBB1_55:                                ; =>This Inner Loop Header: Depth=1
	add.4s	v5, v0, v1
	add.4s	v6, v0, v2
	add.4s	v7, v0, v3
	stp	q0, q5, [x10, #-32]
	stp	q6, q7, [x10], #64
	add.4s	v0, v0, v4
	subs	x11, x11, #16
	b.ne	LBB1_55
; %bb.56:
	cmp	x19, x8
	b.eq	LBB1_70
; %bb.57:
	tst	x13, #0xc
	b.eq	LBB1_68
LBB1_58:
	mov	x10, x8
	dup.4s	v0, w10
	and	x8, x13, #0xfffffffc
	ldr	q1, [x9, lCPI1_0@PAGEOFF]
	orr.16b	v0, v0, v1
	sub	x9, x10, x8
	add	x10, x27, x10, lsl #2
	movi.4s	v1, #4
LBB1_59:                                ; =>This Inner Loop Header: Depth=1
	str	q0, [x10], #16
	add.4s	v0, v0, v1
	adds	x9, x9, #4
	b.ne	LBB1_59
	b	LBB1_69
LBB1_60:
	bl	_init_table.cold.1
LBB1_61:
	bl	_init_table.cold.7
LBB1_62:
	bl	_init_table.cold.2
LBB1_63:
	bl	_init_table.cold.6
LBB1_64:
	bl	_init_table.cold.5
LBB1_65:
	bl	_init_table.cold.3
LBB1_66:
	bl	_init_table.cold.4
LBB1_67:
	bl	_init_table.cold.8
LBB1_68:
	str	w8, [x27, x8, lsl #2]
	add	x8, x8, #1
LBB1_69:
	cmp	x19, x8
	b.ne	LBB1_68
LBB1_70:
	subs	w8, w13, #1
	b.eq	LBB1_74
LBB1_71:
	mov	w9, w8
	add	x9, x9, #1
	add	x8, x27, w8, uxtw #2
LBB1_72:                                ; =>This Inner Loop Header: Depth=1
	add	x21, x21, x24
	eor	x10, x21, x21, lsr #30
	mul	x10, x10, x26
	eor	x10, x10, x10, lsr #27
	mul	x10, x10, x23
	eor	x10, x10, x10, lsr #31
	udiv	x11, x10, x9
	msub	x10, x11, x9, x10
	ldr	w11, [x8]
	ldr	w12, [x27, x10, lsl #2]
	str	w12, [x8], #-4
	str	w11, [x27, x10, lsl #2]
	cmp	w9, #2
	sub	x9, x9, #1
	b.ne	LBB1_72
; %bb.73:
	cbz	w13, LBB1_101
LBB1_74:
	mov	x8, x19
	mov	x9, x28
	mov	x10, x27
LBB1_75:                                ; =>This Inner Loop Header: Depth=1
	ldr	w11, [x10], #4
	add	x11, x25, x11, lsl #6
	ldp	q0, q1, [x9]
	stp	q0, q1, [x11]
	ldp	q0, q1, [x9, #32]
	stp	q0, q1, [x11, #32]
	add	x9, x9, #64
	subs	x8, x8, #1
	b.ne	LBB1_75
; %bb.76:
	sub	x9, x19, #1
	and	x8, x13, #0x7
	cmp	x9, #7
	b.hs	LBB1_78
; %bb.77:
	mov	x9, #0                          ; =0x0
	cbnz	x8, LBB1_97
	b	LBB1_101
LBB1_78:
	mov	x9, #0                          ; =0x0
	add	x10, x27, #16
	and	x11, x13, #0xfffffff8
	neg	x11, x11
	b	LBB1_80
LBB1_79:                                ;   in Loop: Header=BB1_80 Depth=1
	str	x13, [x12]
	sub	x9, x9, #8
	add	x10, x10, #32
	cmp	x11, x9
	b.eq	LBB1_96
LBB1_80:                                ; =>This Inner Loop Header: Depth=1
	ldur	w12, [x10, #-16]
	add	x12, x25, x12, lsl #6
	ldr	x13, [x12, #32]!
	cbz	x13, LBB1_82
; %bb.81:                               ;   in Loop: Header=BB1_80 Depth=1
	sub	x13, x13, x28
	lsr	x13, x13, #6
	ldr	w13, [x27, w13, uxtw #2]
	add	x13, x25, x13, lsl #6
LBB1_82:                                ;   in Loop: Header=BB1_80 Depth=1
	str	x13, [x12]
	ldur	w12, [x10, #-12]
	add	x12, x25, x12, lsl #6
	ldr	x13, [x12, #32]!
	cbz	x13, LBB1_84
; %bb.83:                               ;   in Loop: Header=BB1_80 Depth=1
	sub	x13, x13, x28
	lsr	x13, x13, #6
	ldr	w13, [x27, w13, uxtw #2]
	add	x13, x25, x13, lsl #6
LBB1_84:                                ;   in Loop: Header=BB1_80 Depth=1
	str	x13, [x12]
	ldur	w12, [x10, #-8]
	add	x12, x25, x12, lsl #6
	ldr	x13, [x12, #32]!
	cbz	x13, LBB1_86
; %bb.85:                               ;   in Loop: Header=BB1_80 Depth=1
	sub	x13, x13, x28
	lsr	x13, x13, #6
	ldr	w13, [x27, w13, uxtw #2]
	add	x13, x25, x13, lsl #6
LBB1_86:                                ;   in Loop: Header=BB1_80 Depth=1
	str	x13, [x12]
	ldur	w12, [x10, #-4]
	add	x12, x25, x12, lsl #6
	ldr	x13, [x12, #32]!
	cbz	x13, LBB1_88
; %bb.87:                               ;   in Loop: Header=BB1_80 Depth=1
	sub	x13, x13, x28
	lsr	x13, x13, #6
	ldr	w13, [x27, w13, uxtw #2]
	add	x13, x25, x13, lsl #6
LBB1_88:                                ;   in Loop: Header=BB1_80 Depth=1
	str	x13, [x12]
	ldr	w12, [x10]
	add	x12, x25, x12, lsl #6
	ldr	x13, [x12, #32]!
	cbz	x13, LBB1_90
; %bb.89:                               ;   in Loop: Header=BB1_80 Depth=1
	sub	x13, x13, x28
	lsr	x13, x13, #6
	ldr	w13, [x27, w13, uxtw #2]
	add	x13, x25, x13, lsl #6
LBB1_90:                                ;   in Loop: Header=BB1_80 Depth=1
	str	x13, [x12]
	ldr	w12, [x10, #4]
	add	x12, x25, x12, lsl #6
	ldr	x13, [x12, #32]!
	cbz	x13, LBB1_92
; %bb.91:                               ;   in Loop: Header=BB1_80 Depth=1
	sub	x13, x13, x28
	lsr	x13, x13, #6
	ldr	w13, [x27, w13, uxtw #2]
	add	x13, x25, x13, lsl #6
LBB1_92:                                ;   in Loop: Header=BB1_80 Depth=1
	str	x13, [x12]
	ldr	w12, [x10, #8]
	add	x12, x25, x12, lsl #6
	ldr	x13, [x12, #32]!
	cbz	x13, LBB1_94
; %bb.93:                               ;   in Loop: Header=BB1_80 Depth=1
	sub	x13, x13, x28
	lsr	x13, x13, #6
	ldr	w13, [x27, w13, uxtw #2]
	add	x13, x25, x13, lsl #6
LBB1_94:                                ;   in Loop: Header=BB1_80 Depth=1
	str	x13, [x12]
	ldr	w12, [x10, #12]
	add	x12, x25, x12, lsl #6
	ldr	x13, [x12, #32]!
	cbz	x13, LBB1_79
; %bb.95:                               ;   in Loop: Header=BB1_80 Depth=1
	sub	x13, x13, x28
	lsr	x13, x13, #6
	ldr	w13, [x27, w13, uxtw #2]
	add	x13, x25, x13, lsl #6
	b	LBB1_79
LBB1_96:
	neg	x9, x9
	cbz	x8, LBB1_101
LBB1_97:
	add	x9, x27, x9, lsl #2
	b	LBB1_99
LBB1_98:                                ;   in Loop: Header=BB1_99 Depth=1
	str	x11, [x10]
	subs	x8, x8, #1
	b.eq	LBB1_101
LBB1_99:                                ; =>This Inner Loop Header: Depth=1
	ldr	w10, [x9], #4
	add	x10, x25, x10, lsl #6
	ldr	x11, [x10, #32]!
	cbz	x11, LBB1_98
; %bb.100:                              ;   in Loop: Header=BB1_99 Depth=1
	sub	x11, x11, x28
	lsr	x11, x11, #6
	ldr	w11, [x27, w11, uxtw #2]
	add	x11, x25, x11, lsl #6
	b	LBB1_98
LBB1_101:
	add	x8, x15, #32
	add	x9, x14, #16
	b	LBB1_104
LBB1_102:                               ;   in Loop: Header=BB1_104 Depth=1
	ldr	w10, [x27, x10, lsl #2]
	add	x10, x25, x10, lsl #6
LBB1_103:                               ;   in Loop: Header=BB1_104 Depth=1
	str	x10, [x8, #24]
	add	x8, x8, #64
	add	x9, x9, #32
	subs	x22, x22, #8
	b.eq	LBB1_127
LBB1_104:                               ; =>This Inner Loop Header: Depth=1
	ldur	w10, [x9, #-16]
	cmn	w10, #1
	b.eq	LBB1_106
; %bb.105:                              ;   in Loop: Header=BB1_104 Depth=1
	ldr	w10, [x27, x10, lsl #2]
	add	x10, x25, x10, lsl #6
	b	LBB1_107
LBB1_106:                               ;   in Loop: Header=BB1_104 Depth=1
	mov	x10, #0                         ; =0x0
LBB1_107:                               ;   in Loop: Header=BB1_104 Depth=1
	stur	x10, [x8, #-32]
	ldur	w10, [x9, #-12]
	cmn	w10, #1
	b.eq	LBB1_109
; %bb.108:                              ;   in Loop: Header=BB1_104 Depth=1
	ldr	w10, [x27, x10, lsl #2]
	add	x10, x25, x10, lsl #6
	b	LBB1_110
LBB1_109:                               ;   in Loop: Header=BB1_104 Depth=1
	mov	x10, #0                         ; =0x0
LBB1_110:                               ;   in Loop: Header=BB1_104 Depth=1
	stur	x10, [x8, #-24]
	ldur	w10, [x9, #-8]
	cmn	w10, #1
	b.eq	LBB1_112
; %bb.111:                              ;   in Loop: Header=BB1_104 Depth=1
	ldr	w10, [x27, x10, lsl #2]
	add	x10, x25, x10, lsl #6
	b	LBB1_113
LBB1_112:                               ;   in Loop: Header=BB1_104 Depth=1
	mov	x10, #0                         ; =0x0
LBB1_113:                               ;   in Loop: Header=BB1_104 Depth=1
	stur	x10, [x8, #-16]
	ldur	w10, [x9, #-4]
	cmn	w10, #1
	b.eq	LBB1_115
; %bb.114:                              ;   in Loop: Header=BB1_104 Depth=1
	ldr	w10, [x27, x10, lsl #2]
	add	x10, x25, x10, lsl #6
	b	LBB1_116
LBB1_115:                               ;   in Loop: Header=BB1_104 Depth=1
	mov	x10, #0                         ; =0x0
LBB1_116:                               ;   in Loop: Header=BB1_104 Depth=1
	stur	x10, [x8, #-8]
	ldr	w10, [x9]
	cmn	w10, #1
	b.eq	LBB1_118
; %bb.117:                              ;   in Loop: Header=BB1_104 Depth=1
	ldr	w10, [x27, x10, lsl #2]
	add	x10, x25, x10, lsl #6
	b	LBB1_119
LBB1_118:                               ;   in Loop: Header=BB1_104 Depth=1
	mov	x10, #0                         ; =0x0
LBB1_119:                               ;   in Loop: Header=BB1_104 Depth=1
	str	x10, [x8]
	ldr	w10, [x9, #4]
	cmn	w10, #1
	b.eq	LBB1_121
; %bb.120:                              ;   in Loop: Header=BB1_104 Depth=1
	ldr	w10, [x27, x10, lsl #2]
	add	x10, x25, x10, lsl #6
	b	LBB1_122
LBB1_121:                               ;   in Loop: Header=BB1_104 Depth=1
	mov	x10, #0                         ; =0x0
LBB1_122:                               ;   in Loop: Header=BB1_104 Depth=1
	str	x10, [x8, #8]
	ldr	w10, [x9, #8]
	cmn	w10, #1
	b.eq	LBB1_124
; %bb.123:                              ;   in Loop: Header=BB1_104 Depth=1
	ldr	w10, [x27, x10, lsl #2]
	add	x10, x25, x10, lsl #6
	b	LBB1_125
LBB1_124:                               ;   in Loop: Header=BB1_104 Depth=1
	mov	x10, #0                         ; =0x0
LBB1_125:                               ;   in Loop: Header=BB1_104 Depth=1
	str	x10, [x8, #16]
	ldr	w10, [x9, #12]
	cmn	w10, #1
	b.ne	LBB1_102
; %bb.126:                              ;   in Loop: Header=BB1_104 Depth=1
	mov	x10, #0                         ; =0x0
	b	LBB1_103
LBB1_127:
	mov	x22, #61524                     ; =0xf054
	movk	x22, #64809, lsl #16
	movk	x22, #59109, lsl #32
	movk	x22, #30941, lsl #48
	mov	x0, x28
	bl	_free
	adrp	x8, _pool@PAGE
	str	x25, [x8, _pool@PAGEOFF]
	mov	x0, x27
	bl	_free
	ldr	x0, [sp, #16]                   ; 8-byte Folded Reload
	bl	_free
	ldr	x0, [sp, #56]                   ; 8-byte Folded Reload
	bl	_free
	ldr	x0, [sp, #40]                   ; 8-byte Folded Reload
	bl	_free
	ldr	x0, [sp, #32]                   ; 8-byte Folded Reload
	bl	_free
	ldr	x8, [sp, #48]                   ; 8-byte Folded Reload
	sub	x9, x8, #1
	mov	x8, #3769106432                 ; =0xe0a80000
	movk	x8, #64083, lsl #32
	movk	x8, #52683, lsl #48
	add	x8, x21, x8
	ldr	x2, [sp]                        ; 8-byte Folded Reload
	add	x10, x2, #8
	add	x11, x21, x24
	mov	x12, #63530                     ; =0xf82a
	movk	x12, #65172, lsl #16
	movk	x12, #62322, lsl #32
	movk	x12, #15470, lsl #48
	add	x12, x21, x12
	mov	x13, #29759                     ; =0x743f
	movk	x13, #32223, lsl #16
	movk	x13, #27948, lsl #32
	movk	x13, #55974, lsl #48
	add	x13, x21, x13
	add	x14, x21, x22
	mov	w15, #524288                    ; =0x80000
LBB1_128:                               ; =>This Inner Loop Header: Depth=1
	eor	x16, x11, x11, lsr #30
	eor	x17, x12, x12, lsr #30
	eor	x0, x13, x13, lsr #30
	eor	x1, x14, x14, lsr #30
	mul	x16, x16, x26
	mul	x17, x17, x26
	mul	x0, x0, x26
	mul	x1, x1, x26
	eor	x16, x16, x16, lsr #27
	eor	x17, x17, x17, lsr #27
	eor	x0, x0, x0, lsr #27
	eor	x1, x1, x1, lsr #27
	mul	x16, x16, x23
	mul	x17, x17, x23
	mul	x0, x0, x23
	mul	x1, x1, x23
	eor	x16, x16, x16, lsr #31
	eor	x17, x17, x17, lsr #31
	eor	x0, x0, x0, lsr #31
	eor	x1, x1, x1, lsr #31
	and	x16, x16, x9
	and	x17, x17, x9
	and	x0, x0, x9
	and	x1, x1, x9
	ldr	w16, [x20, x16, lsl #2]
	ldr	w17, [x20, x17, lsl #2]
	ldr	w0, [x20, x0, lsl #2]
	ldr	w1, [x20, x1, lsl #2]
	stp	w16, w17, [x10, #-8]
	add	x11, x11, x22
	add	x12, x12, x22
	stp	w0, w1, [x10], #16
	add	x13, x13, x22
	add	x14, x14, x22
	subs	x15, x15, #4
	b.ne	LBB1_128
; %bb.129:
	mov	w10, #524288                    ; =0x80000
LBB1_130:                               ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB1_131 Depth 2
	add	x9, x8, x24
LBB1_131:                               ;   Parent Loop BB1_130 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	add	x8, x8, x24
	eor	x11, x9, x9, lsr #30
	mul	x11, x11, x26
	eor	x11, x11, x11, lsr #27
	mul	x11, x11, x23
	lsr	x12, x11, #31
	eor	w11, w12, w11
	add	x9, x9, x24
	cmn	w11, #1
	b.eq	LBB1_131
; %bb.132:                              ;   in Loop: Header=BB1_130 Depth=1
	str	w11, [x2, x10, lsl #2]
	add	x10, x10, #1
	cmp	x10, #512, lsl #12              ; =2097152
	b.ne	LBB1_130
; %bb.133:
	mov	w8, #2097151                    ; =0x1fffff
LBB1_134:                               ; =>This Inner Loop Header: Depth=1
	eor	x10, x9, x9, lsr #30
	mul	x10, x10, x26
	eor	x10, x10, x10, lsr #27
	mul	x10, x10, x23
	eor	x10, x10, x10, lsr #31
	add	x11, x8, #1
	udiv	x12, x10, x11
	msub	x10, x12, x11, x10
	ldr	w11, [x2, x8, lsl #2]
	ldr	w12, [x2, x10, lsl #2]
	str	w12, [x2, x8, lsl #2]
	str	w11, [x2, x10, lsl #2]
	add	x9, x9, x24
	sub	x8, x8, #1
	cbnz	w8, LBB1_134
; %bb.135:
	ldp	x29, x30, [sp, #144]            ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #128]            ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #112]            ; 16-byte Folded Reload
	ldp	x24, x23, [sp, #96]             ; 16-byte Folded Reload
	ldp	x26, x25, [sp, #80]             ; 16-byte Folded Reload
	ldp	x28, x27, [sp, #64]             ; 16-byte Folded Reload
	add	sp, sp, #160
	ret
	.loh AdrpAdrp	Lloh114, Lloh115
	.loh AdrpAdrp	Lloh113, Lloh114
	.loh AdrpAdrp	Lloh112, Lloh113
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function verify_chains
_verify_chains:                         ; @verify_chains
	.cfi_startproc
; %bb.0:
Lloh116:
	adrp	x8, _nbucket@PAGE
Lloh117:
	ldr	w10, [x8, _nbucket@PAGEOFF]
	cbz	w10, LBB2_24
; %bb.1:
	mov	x11, #0                         ; =0x0
	mov	x8, #0                          ; =0x0
	mov	x9, #0                          ; =0x0
Lloh118:
	adrp	x12, _heads@PAGE
Lloh119:
	ldr	x12, [x12, _heads@PAGEOFF]
LBB2_2:                                 ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB2_4 Depth 2
	ldr	x13, [x12, x11, lsl #3]
	cbz	x13, LBB2_23
; %bb.3:                                ;   in Loop: Header=BB2_2 Depth=1
	mov	x14, #0                         ; =0x0
LBB2_4:                                 ;   Parent Loop BB2_2 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldr	w16, [x13]
	ldr	w15, [x13, #16]
	cmn	w16, #1
	b.eq	LBB2_7
; %bb.5:                                ;   in Loop: Header=BB2_4 Depth=2
	cmp	w15, w16
	b.ne	LBB2_27
; %bb.6:                                ;   in Loop: Header=BB2_4 Depth=2
	add	x9, x9, #1
	b	LBB2_8
LBB2_7:                                 ;   in Loop: Header=BB2_4 Depth=2
	cbnz	w15, LBB2_29
LBB2_8:                                 ;   in Loop: Header=BB2_4 Depth=2
	ldr	w16, [x13, #4]
	ldr	w15, [x13, #20]
	cmn	w16, #1
	b.eq	LBB2_11
; %bb.9:                                ;   in Loop: Header=BB2_4 Depth=2
	cmp	w15, w16
	b.ne	LBB2_27
; %bb.10:                               ;   in Loop: Header=BB2_4 Depth=2
	add	x9, x9, #1
	b	LBB2_12
LBB2_11:                                ;   in Loop: Header=BB2_4 Depth=2
	cbnz	w15, LBB2_29
LBB2_12:                                ;   in Loop: Header=BB2_4 Depth=2
	ldr	w16, [x13, #8]
	ldr	w15, [x13, #24]
	cmn	w16, #1
	b.eq	LBB2_15
; %bb.13:                               ;   in Loop: Header=BB2_4 Depth=2
	cmp	w15, w16
	b.ne	LBB2_27
; %bb.14:                               ;   in Loop: Header=BB2_4 Depth=2
	add	x9, x9, #1
	b	LBB2_16
LBB2_15:                                ;   in Loop: Header=BB2_4 Depth=2
	cbnz	w15, LBB2_29
LBB2_16:                                ;   in Loop: Header=BB2_4 Depth=2
	ldr	w16, [x13, #12]
	ldr	w15, [x13, #28]
	cmn	w16, #1
	b.eq	LBB2_19
; %bb.17:                               ;   in Loop: Header=BB2_4 Depth=2
	cmp	w15, w16
	b.ne	LBB2_27
; %bb.18:                               ;   in Loop: Header=BB2_4 Depth=2
	add	x9, x9, #1
	b	LBB2_20
LBB2_19:                                ;   in Loop: Header=BB2_4 Depth=2
	cbnz	w15, LBB2_29
LBB2_20:                                ;   in Loop: Header=BB2_4 Depth=2
	ldr	x13, [x13, #32]
	cbz	x13, LBB2_22
; %bb.21:                               ;   in Loop: Header=BB2_4 Depth=2
	sub	x14, x14, #1
	cmn	x14, #1, lsl #12                ; =4096
	b.ne	LBB2_4
	b	LBB2_30
LBB2_22:                                ;   in Loop: Header=BB2_2 Depth=1
	sub	x8, x8, x14
	add	x8, x8, #1
LBB2_23:                                ;   in Loop: Header=BB2_2 Depth=1
	add	x11, x11, #1
	cmp	x11, x10
	b.ne	LBB2_2
	b	LBB2_25
LBB2_24:
	mov	x9, #0                          ; =0x0
	mov	x8, #0                          ; =0x0
LBB2_25:
Lloh120:
	adrp	x10, _nkeys@PAGE
Lloh121:
	ldr	w10, [x10, _nkeys@PAGEOFF]
	cmp	x9, x10
	b.ne	LBB2_28
; %bb.26:
Lloh122:
	adrp	x9, _nnodes@PAGE
Lloh123:
	ldr	w9, [x9, _nnodes@PAGEOFF]
	cmp	x8, x9
	mov	w8, #5                          ; =0x5
	csel	w0, wzr, w8, eq
	ret
LBB2_27:
	mov	w0, #3                          ; =0x3
	ret
LBB2_28:
	mov	w0, #4                          ; =0x4
	ret
LBB2_29:
	mov	w0, #2                          ; =0x2
	ret
LBB2_30:
	mov	w0, #1                          ; =0x1
	ret
	.loh AdrpLdr	Lloh116, Lloh117
	.loh AdrpLdr	Lloh118, Lloh119
	.loh AdrpLdr	Lloh120, Lloh121
	.loh AdrpLdr	Lloh122, Lloh123
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function die
_die:                                   ; @die
	.cfi_startproc
; %bb.0:
	sub	sp, sp, #32
	stp	x29, x30, [sp, #16]             ; 16-byte Folded Spill
	add	x29, sp, #16
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
Lloh124:
	adrp	x8, ___stderrp@GOTPAGE
Lloh125:
	ldr	x8, [x8, ___stderrp@GOTPAGEOFF]
Lloh126:
	ldr	x8, [x8]
	str	x0, [sp]
Lloh127:
	adrp	x1, l_.str.37@PAGE
Lloh128:
	add	x1, x1, l_.str.37@PAGEOFF
	mov	x0, x8
	bl	_fprintf
	mov	w0, #1                          ; =0x1
	bl	_exit
	.loh AdrpAdd	Lloh127, Lloh128
	.loh AdrpLdrGotLdr	Lloh124, Lloh125, Lloh126
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function probe_A
_probe_A:                               ; @probe_A
	.cfi_startproc
; %bb.0:
	stp	x28, x27, [sp, #-96]!           ; 16-byte Folded Spill
	stp	x26, x25, [sp, #16]             ; 16-byte Folded Spill
	stp	x24, x23, [sp, #32]             ; 16-byte Folded Spill
	stp	x22, x21, [sp, #48]             ; 16-byte Folded Spill
	stp	x20, x19, [sp, #64]             ; 16-byte Folded Spill
	stp	x29, x30, [sp, #80]             ; 16-byte Folded Spill
	add	x29, sp, #80
	sub	x9, sp, #1504
	and	sp, x9, #0xffffffffffffffc0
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
Lloh129:
	adrp	x8, ___stack_chk_guard@GOTPAGE
Lloh130:
	ldr	x8, [x8, ___stack_chk_guard@GOTPAGEOFF]
Lloh131:
	ldr	x8, [x8]
	str	x8, [sp, #1496]
	adrp	x8, _nprobe@PAGE
	ldrb	w8, [x8, _nprobe@PAGEOFF]
	mov	w9, #2097152                    ; =0x200000
	cmp	w8, #0
	csel	w16, w9, wzr, ne
	cmp	w8, #1
	b.ne	LBB4_33
; %bb.1:
	mov	w17, #0                         ; =0x0
	mov	x22, #0                         ; =0x0
	mov	x21, #0                         ; =0x0
	mov	w2, #0                          ; =0x0
Lloh132:
	adrp	x8, _bmask@PAGE
Lloh133:
	ldr	w3, [x8, _bmask@PAGEOFF]
Lloh134:
	adrp	x8, _heads@PAGE
Lloh135:
	ldr	x27, [x8, _heads@PAGEOFF]
	add	x8, sp, #320
	orr	x4, x8, #0x10
	add	x23, sp, #48
	add	x20, sp, #64
	add	x24, sp, #128
	add	x25, sp, #1368
	mov	w19, #2                         ; =0x2
	add	x26, sp, #192
	str	x1, [sp, #32]                   ; 8-byte Folded Spill
	stp	w16, w0, [sp, #24]              ; 8-byte Folded Spill
	str	w3, [sp, #20]                   ; 4-byte Folded Spill
	str	x4, [sp, #8]                    ; 8-byte Folded Spill
	b	LBB4_3
LBB4_2:                                 ;   in Loop: Header=BB4_3 Depth=1
	add	w17, w17, #1
	add	w2, w2, w0
	cmp	w2, w16
	b.hs	LBB4_34
LBB4_3:                                 ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB4_5 Depth 2
                                        ;     Child Loop BB4_8 Depth 2
                                        ;       Child Loop BB4_11 Depth 3
                                        ;       Child Loop BB4_18 Depth 3
	sub	w8, w16, w2
	cmp	w8, w0
	csel	w28, w8, w0, lo
	cbz	w28, LBB4_2
; %bb.4:                                ;   in Loop: Header=BB4_3 Depth=1
	stp	w2, w17, [sp, #40]              ; 8-byte Folded Spill
	msub	w8, w0, w17, w16
	cmp	w0, w8
	csel	w1, w0, w8, lo
	add	x0, sp, #48
	bl	_bzero
	mov	x12, #60499                     ; =0xec53
	movk	x12, #6789, lsl #16
	movk	x12, #47614, lsl #32
	movk	x12, #50382, lsl #48
	mov	x11, #36045                     ; =0x8ccd
	movk	x11, #60757, lsl #16
	movk	x11, #45015, lsl #32
	movk	x11, #65361, lsl #48
	ldr	w3, [sp, #20]                   ; 4-byte Folded Reload
	ldr	w2, [sp, #40]                   ; 4-byte Folded Reload
	ldr	x1, [sp, #32]                   ; 8-byte Folded Reload
	mov	x8, #0                          ; =0x0
	mov	x9, x2
LBB4_5:                                 ;   Parent Loop BB4_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldr	w10, [x1, w9, uxtw #2]
	str	w10, [x20, x8, lsl #2]
	mul	x10, x10, x11
	eor	x10, x10, x10, lsr #33
	mul	x10, x10, x12
	lsr	x10, x10, #32
	and	w10, w3, w10
	str	w10, [x24, x8, lsl #2]
	prfm	pldl1keep, [x27, w10, uxtw #3]
	add	x8, x8, #1
	add	w9, w9, #1
	cmp	x8, x28
	b.lo	LBB4_5
; %bb.6:                                ;   in Loop: Header=BB4_3 Depth=1
	mov	x8, x28
	ldp	w16, w0, [sp, #24]              ; 8-byte Folded Reload
	ldr	w17, [sp, #44]                  ; 4-byte Folded Reload
	ldr	x4, [sp, #8]                    ; 8-byte Folded Reload
	mov	w5, #1                          ; =0x1
	b	LBB4_8
LBB4_7:                                 ;   in Loop: Header=BB4_8 Depth=2
	cbz	w8, LBB4_2
LBB4_8:                                 ;   Parent Loop BB4_3 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB4_11 Depth 3
                                        ;       Child Loop BB4_18 Depth 3
	mov	x9, #0                          ; =0x0
	add	x10, sp, #320
	b	LBB4_11
LBB4_9:                                 ;   in Loop: Header=BB4_11 Depth=3
	ldr	x11, [x25, x9, lsl #3]
	ldp	q0, q1, [x11]
	stp	q0, q1, [x10]
	ldp	q0, q1, [x11, #32]
	stp	q0, q1, [x10, #32]
LBB4_10:                                ;   in Loop: Header=BB4_11 Depth=3
	add	x9, x9, #1
	add	x10, x10, #64
	cmp	x9, x28
	b.hs	LBB4_14
LBB4_11:                                ;   Parent Loop BB4_3 Depth=1
                                        ;     Parent Loop BB4_8 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldrb	w11, [x23, x9]
	cmp	w11, #1
	b.eq	LBB4_9
; %bb.12:                               ;   in Loop: Header=BB4_11 Depth=3
	cbnz	w11, LBB4_10
; %bb.13:                               ;   in Loop: Header=BB4_11 Depth=3
	ldr	w11, [x24, x9, lsl #2]
	ldr	x11, [x27, x11, lsl #3]
	str	x11, [x26, x9, lsl #3]
	b	LBB4_10
LBB4_14:                                ;   in Loop: Header=BB4_8 Depth=2
	mov	x9, #0                          ; =0x0
	mov	x10, x4
	b	LBB4_18
LBB4_15:                                ;   in Loop: Header=BB4_18 Depth=3
	add	x22, x22, x13
	add	x21, x21, #1
LBB4_16:                                ;   in Loop: Header=BB4_18 Depth=3
	strb	w19, [x23, x9]
	sub	w8, w8, #1
LBB4_17:                                ;   in Loop: Header=BB4_18 Depth=3
	add	x9, x9, #1
	add	x10, x10, #64
	cmp	x9, x28
	b.hs	LBB4_7
LBB4_18:                                ;   Parent Loop BB4_3 Depth=1
                                        ;     Parent Loop BB4_8 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldrb	w11, [x23, x9]
	cmp	w11, #1
	b.eq	LBB4_22
; %bb.19:                               ;   in Loop: Header=BB4_18 Depth=3
	cbnz	w11, LBB4_17
; %bb.20:                               ;   in Loop: Header=BB4_18 Depth=3
	ldr	x11, [x26, x9, lsl #3]
	str	x11, [x25, x9, lsl #3]
	cbz	x11, LBB4_16
; %bb.21:                               ;   in Loop: Header=BB4_18 Depth=3
	strb	w5, [x23, x9]
	b	LBB4_17
LBB4_22:                                ;   in Loop: Header=BB4_18 Depth=3
	ldr	w11, [x20, x9, lsl #2]
	ldp	w13, w15, [x10, #-16]
	ldp	w14, w12, [x10, #-8]
	cmp	w13, w11
	ccmp	w15, w11, #4, ne
	ccmp	w14, w11, #4, ne
	ccmp	w12, w11, #4, ne
	b.ne	LBB4_25
; %bb.23:                               ;   in Loop: Header=BB4_18 Depth=3
	cmp	w13, w11
	b.ne	LBB4_27
; %bb.24:                               ;   in Loop: Header=BB4_18 Depth=3
	ldr	w13, [x10]
	cmp	w15, w11
	b.eq	LBB4_28
	b	LBB4_29
LBB4_25:                                ;   in Loop: Header=BB4_18 Depth=3
	ldr	x11, [x10, #16]
	cbz	x11, LBB4_16
; %bb.26:                               ;   in Loop: Header=BB4_18 Depth=3
	str	x11, [x25, x9, lsl #3]
	b	LBB4_17
LBB4_27:                                ;   in Loop: Header=BB4_18 Depth=3
	mov	x13, #0                         ; =0x0
	cmp	w15, w11
	b.ne	LBB4_29
LBB4_28:                                ;   in Loop: Header=BB4_18 Depth=3
	ldr	w13, [x10, #4]
LBB4_29:                                ;   in Loop: Header=BB4_18 Depth=3
	cmp	w14, w11
	b.eq	LBB4_31
; %bb.30:                               ;   in Loop: Header=BB4_18 Depth=3
	cmp	w12, w11
	b.ne	LBB4_15
	b	LBB4_32
LBB4_31:                                ;   in Loop: Header=BB4_18 Depth=3
	ldr	w13, [x10, #8]
	cmp	w12, w11
	b.ne	LBB4_15
LBB4_32:                                ;   in Loop: Header=BB4_18 Depth=3
	ldr	w13, [x10, #12]
	b	LBB4_15
LBB4_33:
	mov	x21, #0                         ; =0x0
	mov	x22, #0                         ; =0x0
LBB4_34:
	ldr	x8, [sp, #1496]
Lloh136:
	adrp	x9, ___stack_chk_guard@GOTPAGE
Lloh137:
	ldr	x9, [x9, ___stack_chk_guard@GOTPAGEOFF]
Lloh138:
	ldr	x9, [x9]
	cmp	x9, x8
	b.ne	LBB4_36
; %bb.35:
	mov	x0, x22
	mov	x1, x21
	sub	sp, x29, #80
	ldp	x29, x30, [sp, #80]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #64]             ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #48]             ; 16-byte Folded Reload
	ldp	x24, x23, [sp, #32]             ; 16-byte Folded Reload
	ldp	x26, x25, [sp, #16]             ; 16-byte Folded Reload
	ldp	x28, x27, [sp], #96             ; 16-byte Folded Reload
	ret
LBB4_36:
	bl	___stack_chk_fail
	.loh AdrpLdrGotLdr	Lloh129, Lloh130, Lloh131
	.loh AdrpLdr	Lloh134, Lloh135
	.loh AdrpAdrp	Lloh132, Lloh134
	.loh AdrpLdr	Lloh132, Lloh133
	.loh AdrpLdrGotLdr	Lloh136, Lloh137, Lloh138
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function probe_B
_probe_B:                               ; @probe_B
	.cfi_startproc
; %bb.0:
	stp	x28, x27, [sp, #-96]!           ; 16-byte Folded Spill
	stp	x26, x25, [sp, #16]             ; 16-byte Folded Spill
	stp	x24, x23, [sp, #32]             ; 16-byte Folded Spill
	stp	x22, x21, [sp, #48]             ; 16-byte Folded Spill
	stp	x20, x19, [sp, #64]             ; 16-byte Folded Spill
	stp	x29, x30, [sp, #80]             ; 16-byte Folded Spill
	add	x29, sp, #80
	sub	x9, sp, #1504
	and	sp, x9, #0xffffffffffffffc0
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
Lloh139:
	adrp	x8, ___stack_chk_guard@GOTPAGE
Lloh140:
	ldr	x8, [x8, ___stack_chk_guard@GOTPAGEOFF]
Lloh141:
	ldr	x8, [x8]
	str	x8, [sp, #1496]
	adrp	x8, _nprobe@PAGE
	ldrb	w8, [x8, _nprobe@PAGEOFF]
	mov	w9, #2097152                    ; =0x200000
	cmp	w8, #0
	csel	w14, w9, wzr, ne
	cmp	w8, #1
	b.ne	LBB5_34
; %bb.1:
	mov	w15, #0                         ; =0x0
	mov	x22, #0                         ; =0x0
	mov	x21, #0                         ; =0x0
	mov	w16, #0                         ; =0x0
Lloh142:
	adrp	x8, _bmask@PAGE
Lloh143:
	ldr	w17, [x8, _bmask@PAGEOFF]
Lloh144:
	adrp	x8, _heads@PAGE
Lloh145:
	ldr	x27, [x8, _heads@PAGEOFF]
	add	x8, sp, #320
	orr	x2, x8, #0x20
	add	x23, sp, #48
	add	x20, sp, #64
	add	x24, sp, #128
	add	x25, sp, #1368
	mov	w19, #2                         ; =0x2
	add	x26, sp, #192
	str	x1, [sp, #32]                   ; 8-byte Folded Spill
	stp	w14, w0, [sp, #24]              ; 8-byte Folded Spill
	str	w17, [sp, #20]                  ; 4-byte Folded Spill
	str	x2, [sp, #8]                    ; 8-byte Folded Spill
	b	LBB5_3
LBB5_2:                                 ;   in Loop: Header=BB5_3 Depth=1
	add	w15, w15, #1
	add	w16, w16, w0
	cmp	w16, w14
	b.hs	LBB5_35
LBB5_3:                                 ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB5_5 Depth 2
                                        ;     Child Loop BB5_8 Depth 2
                                        ;       Child Loop BB5_11 Depth 3
                                        ;       Child Loop BB5_18 Depth 3
	sub	w8, w14, w16
	cmp	w8, w0
	csel	w28, w8, w0, lo
	cbz	w28, LBB5_2
; %bb.4:                                ;   in Loop: Header=BB5_3 Depth=1
	stp	w16, w15, [sp, #40]             ; 8-byte Folded Spill
	msub	w8, w0, w15, w14
	cmp	w0, w8
	csel	w1, w0, w8, lo
	add	x0, sp, #48
	bl	_bzero
	mov	x12, #60499                     ; =0xec53
	movk	x12, #6789, lsl #16
	movk	x12, #47614, lsl #32
	movk	x12, #50382, lsl #48
	mov	x11, #36045                     ; =0x8ccd
	movk	x11, #60757, lsl #16
	movk	x11, #45015, lsl #32
	movk	x11, #65361, lsl #48
	ldr	w17, [sp, #20]                  ; 4-byte Folded Reload
	ldr	w16, [sp, #40]                  ; 4-byte Folded Reload
	ldr	x1, [sp, #32]                   ; 8-byte Folded Reload
	mov	x8, #0                          ; =0x0
	mov	x9, x16
LBB5_5:                                 ;   Parent Loop BB5_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldr	w10, [x1, w9, uxtw #2]
	str	w10, [x20, x8, lsl #2]
	mul	x10, x10, x11
	eor	x10, x10, x10, lsr #33
	mul	x10, x10, x12
	lsr	x10, x10, #32
	and	w10, w17, w10
	str	w10, [x24, x8, lsl #2]
	prfm	pldl1keep, [x27, w10, uxtw #3]
	add	x8, x8, #1
	add	w9, w9, #1
	cmp	x8, x28
	b.lo	LBB5_5
; %bb.6:                                ;   in Loop: Header=BB5_3 Depth=1
	mov	x8, x28
	ldp	w14, w0, [sp, #24]              ; 8-byte Folded Reload
	ldr	w15, [sp, #44]                  ; 4-byte Folded Reload
	ldr	x2, [sp, #8]                    ; 8-byte Folded Reload
	mov	w3, #1                          ; =0x1
	b	LBB5_8
LBB5_7:                                 ;   in Loop: Header=BB5_8 Depth=2
	cbz	w8, LBB5_2
LBB5_8:                                 ;   Parent Loop BB5_3 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB5_11 Depth 3
                                        ;       Child Loop BB5_18 Depth 3
	mov	x9, #0                          ; =0x0
	add	x10, sp, #320
	b	LBB5_11
LBB5_9:                                 ;   in Loop: Header=BB5_11 Depth=3
	ldr	x11, [x25, x9, lsl #3]
	ldp	q0, q1, [x11]
	stp	q0, q1, [x10]
	ldp	q0, q1, [x11, #32]
	stp	q0, q1, [x10, #32]
LBB5_10:                                ;   in Loop: Header=BB5_11 Depth=3
	add	x9, x9, #1
	add	x10, x10, #64
	cmp	x9, x28
	b.hs	LBB5_14
LBB5_11:                                ;   Parent Loop BB5_3 Depth=1
                                        ;     Parent Loop BB5_8 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldrb	w11, [x23, x9]
	cmp	w11, #1
	b.eq	LBB5_9
; %bb.12:                               ;   in Loop: Header=BB5_11 Depth=3
	cbnz	w11, LBB5_10
; %bb.13:                               ;   in Loop: Header=BB5_11 Depth=3
	ldr	w11, [x24, x9, lsl #2]
	ldr	x11, [x27, x11, lsl #3]
	str	x11, [x26, x9, lsl #3]
	b	LBB5_10
LBB5_14:                                ;   in Loop: Header=BB5_8 Depth=2
	mov	x9, #0                          ; =0x0
	mov	x10, x2
	b	LBB5_18
LBB5_15:                                ;   in Loop: Header=BB5_18 Depth=3
	add	x22, x22, x12
	add	x21, x21, #1
LBB5_16:                                ;   in Loop: Header=BB5_18 Depth=3
	strb	w19, [x23, x9]
	sub	w8, w8, #1
LBB5_17:                                ;   in Loop: Header=BB5_18 Depth=3
	add	x9, x9, #1
	add	x10, x10, #64
	cmp	x9, x28
	b.hs	LBB5_7
LBB5_18:                                ;   Parent Loop BB5_3 Depth=1
                                        ;     Parent Loop BB5_8 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldrb	w11, [x23, x9]
	cmp	w11, #1
	b.eq	LBB5_22
; %bb.19:                               ;   in Loop: Header=BB5_18 Depth=3
	cbnz	w11, LBB5_17
; %bb.20:                               ;   in Loop: Header=BB5_18 Depth=3
	ldr	x11, [x26, x9, lsl #3]
	str	x11, [x25, x9, lsl #3]
	cbz	x11, LBB5_16
; %bb.21:                               ;   in Loop: Header=BB5_18 Depth=3
	strb	w3, [x23, x9]
	b	LBB5_17
LBB5_22:                                ;   in Loop: Header=BB5_18 Depth=3
	ldr	w11, [x20, x9, lsl #2]
	ldur	q0, [x10, #-32]
	dup.4s	v1, w11
	cmeq.4s	v1, v0, v1
	umaxv.4s	s1, v1
	fmov	w12, s1
	tbz	w12, #0, LBB5_25
; %bb.23:                               ;   in Loop: Header=BB5_18 Depth=3
	fmov	w12, s0
	cmp	w12, w11
	b.ne	LBB5_27
; %bb.24:                               ;   in Loop: Header=BB5_18 Depth=3
	ldur	w12, [x10, #-16]
	b	LBB5_28
LBB5_25:                                ;   in Loop: Header=BB5_18 Depth=3
	ldr	x11, [x10]
	cbz	x11, LBB5_16
; %bb.26:                               ;   in Loop: Header=BB5_18 Depth=3
	str	x11, [x25, x9, lsl #3]
	b	LBB5_17
LBB5_27:                                ;   in Loop: Header=BB5_18 Depth=3
	mov	x12, #0                         ; =0x0
LBB5_28:                                ;   in Loop: Header=BB5_18 Depth=3
	mov.s	w13, v0[1]
	cmp	w13, w11
	b.ne	LBB5_30
; %bb.29:                               ;   in Loop: Header=BB5_18 Depth=3
	ldur	w12, [x10, #-12]
LBB5_30:                                ;   in Loop: Header=BB5_18 Depth=3
	mov.s	w13, v0[2]
	cmp	w13, w11
	b.ne	LBB5_32
; %bb.31:                               ;   in Loop: Header=BB5_18 Depth=3
	ldur	w12, [x10, #-8]
LBB5_32:                                ;   in Loop: Header=BB5_18 Depth=3
	mov.s	w13, v0[3]
	cmp	w13, w11
	b.ne	LBB5_15
; %bb.33:                               ;   in Loop: Header=BB5_18 Depth=3
	ldur	w12, [x10, #-4]
	b	LBB5_15
LBB5_34:
	mov	x21, #0                         ; =0x0
	mov	x22, #0                         ; =0x0
LBB5_35:
	ldr	x8, [sp, #1496]
Lloh146:
	adrp	x9, ___stack_chk_guard@GOTPAGE
Lloh147:
	ldr	x9, [x9, ___stack_chk_guard@GOTPAGEOFF]
Lloh148:
	ldr	x9, [x9]
	cmp	x9, x8
	b.ne	LBB5_37
; %bb.36:
	mov	x0, x22
	mov	x1, x21
	sub	sp, x29, #80
	ldp	x29, x30, [sp, #80]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #64]             ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #48]             ; 16-byte Folded Reload
	ldp	x24, x23, [sp, #32]             ; 16-byte Folded Reload
	ldp	x26, x25, [sp, #16]             ; 16-byte Folded Reload
	ldp	x28, x27, [sp], #96             ; 16-byte Folded Reload
	ret
LBB5_37:
	bl	___stack_chk_fail
	.loh AdrpLdrGotLdr	Lloh139, Lloh140, Lloh141
	.loh AdrpLdr	Lloh144, Lloh145
	.loh AdrpAdrp	Lloh142, Lloh144
	.loh AdrpLdr	Lloh142, Lloh143
	.loh AdrpLdrGotLdr	Lloh146, Lloh147, Lloh148
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function probe_C
_probe_C:                               ; @probe_C
	.cfi_startproc
; %bb.0:
	stp	x28, x27, [sp, #-96]!           ; 16-byte Folded Spill
	stp	x26, x25, [sp, #16]             ; 16-byte Folded Spill
	stp	x24, x23, [sp, #32]             ; 16-byte Folded Spill
	stp	x22, x21, [sp, #48]             ; 16-byte Folded Spill
	stp	x20, x19, [sp, #64]             ; 16-byte Folded Spill
	stp	x29, x30, [sp, #80]             ; 16-byte Folded Spill
	add	x29, sp, #80
	sub	x9, sp, #1504
	and	sp, x9, #0xffffffffffffffc0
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
Lloh149:
	adrp	x8, ___stack_chk_guard@GOTPAGE
Lloh150:
	ldr	x8, [x8, ___stack_chk_guard@GOTPAGEOFF]
Lloh151:
	ldr	x8, [x8]
	str	x8, [sp, #1496]
	adrp	x8, _nprobe@PAGE
	ldrb	w8, [x8, _nprobe@PAGEOFF]
	mov	w9, #2097152                    ; =0x200000
	cmp	w8, #0
	csel	w14, w9, wzr, ne
	cmp	w8, #1
	b.ne	LBB6_35
; %bb.1:
	mov	w15, #0                         ; =0x0
	mov	x22, #0                         ; =0x0
	mov	x21, #0                         ; =0x0
	mov	w16, #0                         ; =0x0
Lloh152:
	adrp	x8, _bmask@PAGE
Lloh153:
	ldr	w17, [x8, _bmask@PAGEOFF]
Lloh154:
	adrp	x8, _heads@PAGE
Lloh155:
	ldr	x27, [x8, _heads@PAGEOFF]
	add	x8, sp, #320
	orr	x2, x8, #0x20
	add	x23, sp, #48
	add	x20, sp, #64
	add	x24, sp, #128
	add	x25, sp, #1368
	mov	w19, #2                         ; =0x2
	add	x26, sp, #192
	str	x1, [sp, #32]                   ; 8-byte Folded Spill
	stp	w14, w0, [sp, #24]              ; 8-byte Folded Spill
	str	w17, [sp, #20]                  ; 4-byte Folded Spill
	str	x2, [sp, #8]                    ; 8-byte Folded Spill
	b	LBB6_3
LBB6_2:                                 ;   in Loop: Header=BB6_3 Depth=1
	add	w15, w15, #1
	add	w16, w16, w0
	cmp	w16, w14
	b.hs	LBB6_36
LBB6_3:                                 ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB6_5 Depth 2
                                        ;     Child Loop BB6_8 Depth 2
                                        ;       Child Loop BB6_11 Depth 3
                                        ;       Child Loop BB6_18 Depth 3
	sub	w8, w14, w16
	cmp	w8, w0
	csel	w28, w8, w0, lo
	cbz	w28, LBB6_2
; %bb.4:                                ;   in Loop: Header=BB6_3 Depth=1
	stp	w16, w15, [sp, #40]             ; 8-byte Folded Spill
	msub	w8, w0, w15, w14
	cmp	w0, w8
	csel	w1, w0, w8, lo
	add	x0, sp, #48
	bl	_bzero
	mov	x12, #60499                     ; =0xec53
	movk	x12, #6789, lsl #16
	movk	x12, #47614, lsl #32
	movk	x12, #50382, lsl #48
	mov	x11, #36045                     ; =0x8ccd
	movk	x11, #60757, lsl #16
	movk	x11, #45015, lsl #32
	movk	x11, #65361, lsl #48
	ldr	w17, [sp, #20]                  ; 4-byte Folded Reload
	ldr	w16, [sp, #40]                  ; 4-byte Folded Reload
	ldr	x1, [sp, #32]                   ; 8-byte Folded Reload
	mov	x8, #0                          ; =0x0
	mov	x9, x16
LBB6_5:                                 ;   Parent Loop BB6_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldr	w10, [x1, w9, uxtw #2]
	str	w10, [x20, x8, lsl #2]
	mul	x10, x10, x11
	eor	x10, x10, x10, lsr #33
	mul	x10, x10, x12
	lsr	x10, x10, #32
	and	w10, w17, w10
	str	w10, [x24, x8, lsl #2]
	prfm	pldl1keep, [x27, w10, uxtw #3]
	add	x8, x8, #1
	add	w9, w9, #1
	cmp	x8, x28
	b.lo	LBB6_5
; %bb.6:                                ;   in Loop: Header=BB6_3 Depth=1
	mov	x8, x28
	ldp	w14, w0, [sp, #24]              ; 8-byte Folded Reload
	ldr	w15, [sp, #44]                  ; 4-byte Folded Reload
	ldr	x2, [sp, #8]                    ; 8-byte Folded Reload
	mov	w3, #1                          ; =0x1
	b	LBB6_8
LBB6_7:                                 ;   in Loop: Header=BB6_8 Depth=2
	cbz	w8, LBB6_2
LBB6_8:                                 ;   Parent Loop BB6_3 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB6_11 Depth 3
                                        ;       Child Loop BB6_18 Depth 3
	mov	x9, #0                          ; =0x0
	add	x10, sp, #320
	b	LBB6_11
LBB6_9:                                 ;   in Loop: Header=BB6_11 Depth=3
	ldr	x11, [x25, x9, lsl #3]
	ldp	q0, q1, [x11]
	stp	q0, q1, [x10]
	ldp	q0, q1, [x11, #32]
	stp	q0, q1, [x10, #32]
LBB6_10:                                ;   in Loop: Header=BB6_11 Depth=3
	add	x9, x9, #1
	add	x10, x10, #64
	cmp	x9, x28
	b.hs	LBB6_14
LBB6_11:                                ;   Parent Loop BB6_3 Depth=1
                                        ;     Parent Loop BB6_8 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldrb	w11, [x23, x9]
	cmp	w11, #1
	b.eq	LBB6_9
; %bb.12:                               ;   in Loop: Header=BB6_11 Depth=3
	cbnz	w11, LBB6_10
; %bb.13:                               ;   in Loop: Header=BB6_11 Depth=3
	ldr	w11, [x24, x9, lsl #2]
	ldr	x11, [x27, x11, lsl #3]
	str	x11, [x26, x9, lsl #3]
	b	LBB6_10
LBB6_14:                                ;   in Loop: Header=BB6_8 Depth=2
	mov	x9, #0                          ; =0x0
	mov	x10, x2
	b	LBB6_18
LBB6_15:                                ;   in Loop: Header=BB6_18 Depth=3
	add	x22, x22, x12
	add	x21, x21, #1
LBB6_16:                                ;   in Loop: Header=BB6_18 Depth=3
	strb	w19, [x23, x9]
	sub	w8, w8, #1
LBB6_17:                                ;   in Loop: Header=BB6_18 Depth=3
	add	x9, x9, #1
	add	x10, x10, #64
	cmp	x9, x28
	b.hs	LBB6_7
LBB6_18:                                ;   Parent Loop BB6_3 Depth=1
                                        ;     Parent Loop BB6_8 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldrb	w11, [x23, x9]
	cmp	w11, #1
	b.eq	LBB6_22
; %bb.19:                               ;   in Loop: Header=BB6_18 Depth=3
	cbnz	w11, LBB6_17
; %bb.20:                               ;   in Loop: Header=BB6_18 Depth=3
	ldr	x11, [x26, x9, lsl #3]
	str	x11, [x25, x9, lsl #3]
	cbz	x11, LBB6_16
; %bb.21:                               ;   in Loop: Header=BB6_18 Depth=3
	strb	w3, [x23, x9]
	b	LBB6_27
LBB6_22:                                ;   in Loop: Header=BB6_18 Depth=3
	ldr	w11, [x20, x9, lsl #2]
	ldur	q0, [x10, #-32]
	dup.4s	v1, w11
	cmeq.4s	v1, v0, v1
	umaxv.4s	s1, v1
	fmov	w12, s1
	tbz	w12, #0, LBB6_25
; %bb.23:                               ;   in Loop: Header=BB6_18 Depth=3
	fmov	w12, s0
	cmp	w12, w11
	b.ne	LBB6_28
; %bb.24:                               ;   in Loop: Header=BB6_18 Depth=3
	ldur	w12, [x10, #-16]
	b	LBB6_29
LBB6_25:                                ;   in Loop: Header=BB6_18 Depth=3
	ldr	x11, [x10]
	cbz	x11, LBB6_16
; %bb.26:                               ;   in Loop: Header=BB6_18 Depth=3
	str	x11, [x25, x9, lsl #3]
LBB6_27:                                ;   in Loop: Header=BB6_18 Depth=3
	prfm	pldl1keep, [x11]
	b	LBB6_17
LBB6_28:                                ;   in Loop: Header=BB6_18 Depth=3
	mov	x12, #0                         ; =0x0
LBB6_29:                                ;   in Loop: Header=BB6_18 Depth=3
	mov.s	w13, v0[1]
	cmp	w13, w11
	b.ne	LBB6_31
; %bb.30:                               ;   in Loop: Header=BB6_18 Depth=3
	ldur	w12, [x10, #-12]
LBB6_31:                                ;   in Loop: Header=BB6_18 Depth=3
	mov.s	w13, v0[2]
	cmp	w13, w11
	b.ne	LBB6_33
; %bb.32:                               ;   in Loop: Header=BB6_18 Depth=3
	ldur	w12, [x10, #-8]
LBB6_33:                                ;   in Loop: Header=BB6_18 Depth=3
	mov.s	w13, v0[3]
	cmp	w13, w11
	b.ne	LBB6_15
; %bb.34:                               ;   in Loop: Header=BB6_18 Depth=3
	ldur	w12, [x10, #-4]
	b	LBB6_15
LBB6_35:
	mov	x21, #0                         ; =0x0
	mov	x22, #0                         ; =0x0
LBB6_36:
	ldr	x8, [sp, #1496]
Lloh156:
	adrp	x9, ___stack_chk_guard@GOTPAGE
Lloh157:
	ldr	x9, [x9, ___stack_chk_guard@GOTPAGEOFF]
Lloh158:
	ldr	x9, [x9]
	cmp	x9, x8
	b.ne	LBB6_38
; %bb.37:
	mov	x0, x22
	mov	x1, x21
	sub	sp, x29, #80
	ldp	x29, x30, [sp, #80]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #64]             ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #48]             ; 16-byte Folded Reload
	ldp	x24, x23, [sp, #32]             ; 16-byte Folded Reload
	ldp	x26, x25, [sp, #16]             ; 16-byte Folded Reload
	ldp	x28, x27, [sp], #96             ; 16-byte Folded Reload
	ret
LBB6_38:
	bl	___stack_chk_fail
	.loh AdrpLdrGotLdr	Lloh149, Lloh150, Lloh151
	.loh AdrpLdr	Lloh154, Lloh155
	.loh AdrpAdrp	Lloh152, Lloh154
	.loh AdrpLdr	Lloh152, Lloh153
	.loh AdrpLdrGotLdr	Lloh156, Lloh157, Lloh158
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function probe_D
_probe_D:                               ; @probe_D
	.cfi_startproc
; %bb.0:
	stp	x28, x27, [sp, #-96]!           ; 16-byte Folded Spill
	stp	x26, x25, [sp, #16]             ; 16-byte Folded Spill
	stp	x24, x23, [sp, #32]             ; 16-byte Folded Spill
	stp	x22, x21, [sp, #48]             ; 16-byte Folded Spill
	stp	x20, x19, [sp, #64]             ; 16-byte Folded Spill
	stp	x29, x30, [sp, #80]             ; 16-byte Folded Spill
	add	x29, sp, #80
	sub	x9, sp, #1504
	and	sp, x9, #0xffffffffffffffc0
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
Lloh159:
	adrp	x8, ___stack_chk_guard@GOTPAGE
Lloh160:
	ldr	x8, [x8, ___stack_chk_guard@GOTPAGEOFF]
Lloh161:
	ldr	x8, [x8]
	str	x8, [sp, #1496]
	adrp	x8, _nprobe@PAGE
	ldrb	w8, [x8, _nprobe@PAGEOFF]
	mov	w9, #2097152                    ; =0x200000
	cmp	w8, #0
	csel	w16, w9, wzr, ne
	cmp	w8, #1
	b.ne	LBB7_34
; %bb.1:
	mov	w17, #0                         ; =0x0
	mov	x22, #0                         ; =0x0
	mov	x21, #0                         ; =0x0
	mov	w2, #0                          ; =0x0
Lloh162:
	adrp	x8, _bmask@PAGE
Lloh163:
	ldr	w3, [x8, _bmask@PAGEOFF]
Lloh164:
	adrp	x8, _heads@PAGE
Lloh165:
	ldr	x27, [x8, _heads@PAGEOFF]
	add	x8, sp, #320
	orr	x4, x8, #0x10
	add	x23, sp, #48
	add	x20, sp, #64
	add	x24, sp, #128
	add	x25, sp, #1368
	mov	w19, #2                         ; =0x2
	add	x26, sp, #192
	str	x1, [sp, #32]                   ; 8-byte Folded Spill
	stp	w16, w0, [sp, #24]              ; 8-byte Folded Spill
	str	w3, [sp, #20]                   ; 4-byte Folded Spill
	str	x4, [sp, #8]                    ; 8-byte Folded Spill
	b	LBB7_3
LBB7_2:                                 ;   in Loop: Header=BB7_3 Depth=1
	add	w17, w17, #1
	add	w2, w2, w0
	cmp	w2, w16
	b.hs	LBB7_35
LBB7_3:                                 ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB7_5 Depth 2
                                        ;     Child Loop BB7_8 Depth 2
                                        ;       Child Loop BB7_11 Depth 3
                                        ;       Child Loop BB7_18 Depth 3
	sub	w8, w16, w2
	cmp	w8, w0
	csel	w28, w8, w0, lo
	cbz	w28, LBB7_2
; %bb.4:                                ;   in Loop: Header=BB7_3 Depth=1
	stp	w2, w17, [sp, #40]              ; 8-byte Folded Spill
	msub	w8, w0, w17, w16
	cmp	w0, w8
	csel	w1, w0, w8, lo
	add	x0, sp, #48
	bl	_bzero
	mov	x12, #60499                     ; =0xec53
	movk	x12, #6789, lsl #16
	movk	x12, #47614, lsl #32
	movk	x12, #50382, lsl #48
	mov	x11, #36045                     ; =0x8ccd
	movk	x11, #60757, lsl #16
	movk	x11, #45015, lsl #32
	movk	x11, #65361, lsl #48
	ldr	w3, [sp, #20]                   ; 4-byte Folded Reload
	ldr	w2, [sp, #40]                   ; 4-byte Folded Reload
	ldr	x1, [sp, #32]                   ; 8-byte Folded Reload
	mov	x8, #0                          ; =0x0
	mov	x9, x2
LBB7_5:                                 ;   Parent Loop BB7_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldr	w10, [x1, w9, uxtw #2]
	str	w10, [x20, x8, lsl #2]
	mul	x10, x10, x11
	eor	x10, x10, x10, lsr #33
	mul	x10, x10, x12
	lsr	x10, x10, #32
	and	w10, w3, w10
	str	w10, [x24, x8, lsl #2]
	prfm	pldl1keep, [x27, w10, uxtw #3]
	add	x8, x8, #1
	add	w9, w9, #1
	cmp	x8, x28
	b.lo	LBB7_5
; %bb.6:                                ;   in Loop: Header=BB7_3 Depth=1
	mov	x8, x28
	ldp	w16, w0, [sp, #24]              ; 8-byte Folded Reload
	ldr	w17, [sp, #44]                  ; 4-byte Folded Reload
	ldr	x4, [sp, #8]                    ; 8-byte Folded Reload
	mov	w5, #1                          ; =0x1
	b	LBB7_8
LBB7_7:                                 ;   in Loop: Header=BB7_8 Depth=2
	cbz	w8, LBB7_2
LBB7_8:                                 ;   Parent Loop BB7_3 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB7_11 Depth 3
                                        ;       Child Loop BB7_18 Depth 3
	mov	x9, #0                          ; =0x0
	add	x10, sp, #320
	b	LBB7_11
LBB7_9:                                 ;   in Loop: Header=BB7_11 Depth=3
	ldr	x11, [x25, x9, lsl #3]
	ldp	q0, q1, [x11]
	stp	q0, q1, [x10]
	ldp	q0, q1, [x11, #32]
	stp	q0, q1, [x10, #32]
LBB7_10:                                ;   in Loop: Header=BB7_11 Depth=3
	add	x9, x9, #1
	add	x10, x10, #64
	cmp	x9, x28
	b.hs	LBB7_14
LBB7_11:                                ;   Parent Loop BB7_3 Depth=1
                                        ;     Parent Loop BB7_8 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldrb	w11, [x23, x9]
	cmp	w11, #1
	b.eq	LBB7_9
; %bb.12:                               ;   in Loop: Header=BB7_11 Depth=3
	cbnz	w11, LBB7_10
; %bb.13:                               ;   in Loop: Header=BB7_11 Depth=3
	ldr	w11, [x24, x9, lsl #2]
	ldr	x11, [x27, x11, lsl #3]
	str	x11, [x26, x9, lsl #3]
	b	LBB7_10
LBB7_14:                                ;   in Loop: Header=BB7_8 Depth=2
	mov	x9, #0                          ; =0x0
	mov	x10, x4
	b	LBB7_18
LBB7_15:                                ;   in Loop: Header=BB7_18 Depth=3
	add	x22, x22, x13
	add	x21, x21, #1
LBB7_16:                                ;   in Loop: Header=BB7_18 Depth=3
	strb	w19, [x23, x9]
	sub	w8, w8, #1
LBB7_17:                                ;   in Loop: Header=BB7_18 Depth=3
	add	x9, x9, #1
	add	x10, x10, #64
	cmp	x9, x28
	b.hs	LBB7_7
LBB7_18:                                ;   Parent Loop BB7_3 Depth=1
                                        ;     Parent Loop BB7_8 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldrb	w11, [x23, x9]
	cmp	w11, #1
	b.eq	LBB7_22
; %bb.19:                               ;   in Loop: Header=BB7_18 Depth=3
	cbnz	w11, LBB7_17
; %bb.20:                               ;   in Loop: Header=BB7_18 Depth=3
	ldr	x11, [x26, x9, lsl #3]
	str	x11, [x25, x9, lsl #3]
	cbz	x11, LBB7_16
; %bb.21:                               ;   in Loop: Header=BB7_18 Depth=3
	strb	w5, [x23, x9]
	b	LBB7_27
LBB7_22:                                ;   in Loop: Header=BB7_18 Depth=3
	ldr	w11, [x20, x9, lsl #2]
	ldp	w13, w15, [x10, #-16]
	ldp	w14, w12, [x10, #-8]
	cmp	w13, w11
	ccmp	w15, w11, #4, ne
	ccmp	w14, w11, #4, ne
	ccmp	w12, w11, #4, ne
	b.ne	LBB7_25
; %bb.23:                               ;   in Loop: Header=BB7_18 Depth=3
	cmp	w13, w11
	b.ne	LBB7_28
; %bb.24:                               ;   in Loop: Header=BB7_18 Depth=3
	ldr	w13, [x10]
	cmp	w15, w11
	b.eq	LBB7_29
	b	LBB7_30
LBB7_25:                                ;   in Loop: Header=BB7_18 Depth=3
	ldr	x11, [x10, #16]
	cbz	x11, LBB7_16
; %bb.26:                               ;   in Loop: Header=BB7_18 Depth=3
	str	x11, [x25, x9, lsl #3]
LBB7_27:                                ;   in Loop: Header=BB7_18 Depth=3
	prfm	pldl1keep, [x11]
	b	LBB7_17
LBB7_28:                                ;   in Loop: Header=BB7_18 Depth=3
	mov	x13, #0                         ; =0x0
	cmp	w15, w11
	b.ne	LBB7_30
LBB7_29:                                ;   in Loop: Header=BB7_18 Depth=3
	ldr	w13, [x10, #4]
LBB7_30:                                ;   in Loop: Header=BB7_18 Depth=3
	cmp	w14, w11
	b.eq	LBB7_32
; %bb.31:                               ;   in Loop: Header=BB7_18 Depth=3
	cmp	w12, w11
	b.ne	LBB7_15
	b	LBB7_33
LBB7_32:                                ;   in Loop: Header=BB7_18 Depth=3
	ldr	w13, [x10, #8]
	cmp	w12, w11
	b.ne	LBB7_15
LBB7_33:                                ;   in Loop: Header=BB7_18 Depth=3
	ldr	w13, [x10, #12]
	b	LBB7_15
LBB7_34:
	mov	x21, #0                         ; =0x0
	mov	x22, #0                         ; =0x0
LBB7_35:
	ldr	x8, [sp, #1496]
Lloh166:
	adrp	x9, ___stack_chk_guard@GOTPAGE
Lloh167:
	ldr	x9, [x9, ___stack_chk_guard@GOTPAGEOFF]
Lloh168:
	ldr	x9, [x9]
	cmp	x9, x8
	b.ne	LBB7_37
; %bb.36:
	mov	x0, x22
	mov	x1, x21
	sub	sp, x29, #80
	ldp	x29, x30, [sp, #80]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #64]             ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #48]             ; 16-byte Folded Reload
	ldp	x24, x23, [sp, #32]             ; 16-byte Folded Reload
	ldp	x26, x25, [sp, #16]             ; 16-byte Folded Reload
	ldp	x28, x27, [sp], #96             ; 16-byte Folded Reload
	ret
LBB7_37:
	bl	___stack_chk_fail
	.loh AdrpLdrGotLdr	Lloh159, Lloh160, Lloh161
	.loh AdrpLdr	Lloh164, Lloh165
	.loh AdrpAdrp	Lloh162, Lloh164
	.loh AdrpLdr	Lloh162, Lloh163
	.loh AdrpLdrGotLdr	Lloh166, Lloh167, Lloh168
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function init_table.cold.1
_init_table.cold.1:                     ; @init_table.cold.1
	.cfi_startproc
; %bb.0:
	stp	x29, x30, [sp, #-16]!           ; 16-byte Folded Spill
	mov	x29, sp
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
Lloh169:
	adrp	x0, l_.str.31@PAGE
Lloh170:
	add	x0, x0, l_.str.31@PAGEOFF
	bl	_die
	.loh AdrpAdd	Lloh169, Lloh170
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function init_table.cold.2
_init_table.cold.2:                     ; @init_table.cold.2
	.cfi_startproc
; %bb.0:
	stp	x29, x30, [sp, #-16]!           ; 16-byte Folded Spill
	mov	x29, sp
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	bl	_OUTLINED_FUNCTION_0
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function init_table.cold.3
_init_table.cold.3:                     ; @init_table.cold.3
	.cfi_startproc
; %bb.0:
	stp	x29, x30, [sp, #-16]!           ; 16-byte Folded Spill
	mov	x29, sp
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
Lloh171:
	adrp	x0, l_.str.35@PAGE
Lloh172:
	add	x0, x0, l_.str.35@PAGEOFF
	bl	_die
	.loh AdrpAdd	Lloh171, Lloh172
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function init_table.cold.4
_init_table.cold.4:                     ; @init_table.cold.4
	.cfi_startproc
; %bb.0:
	stp	x29, x30, [sp, #-16]!           ; 16-byte Folded Spill
	mov	x29, sp
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
Lloh173:
	adrp	x0, l_.str.36@PAGE
Lloh174:
	add	x0, x0, l_.str.36@PAGEOFF
	bl	_die
	.loh AdrpAdd	Lloh173, Lloh174
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function init_table.cold.5
_init_table.cold.5:                     ; @init_table.cold.5
	.cfi_startproc
; %bb.0:
	stp	x29, x30, [sp, #-16]!           ; 16-byte Folded Spill
	mov	x29, sp
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
Lloh175:
	adrp	x0, l_.str.34@PAGE
Lloh176:
	add	x0, x0, l_.str.34@PAGEOFF
	bl	_die
	.loh AdrpAdd	Lloh175, Lloh176
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function init_table.cold.6
_init_table.cold.6:                     ; @init_table.cold.6
	.cfi_startproc
; %bb.0:
	stp	x29, x30, [sp, #-16]!           ; 16-byte Folded Spill
	mov	x29, sp
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	bl	_OUTLINED_FUNCTION_0
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function init_table.cold.7
_init_table.cold.7:                     ; @init_table.cold.7
	.cfi_startproc
; %bb.0:
	stp	x29, x30, [sp, #-16]!           ; 16-byte Folded Spill
	mov	x29, sp
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
Lloh177:
	adrp	x0, l_.str.32@PAGE
Lloh178:
	add	x0, x0, l_.str.32@PAGEOFF
	bl	_die
	.loh AdrpAdd	Lloh177, Lloh178
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function init_table.cold.8
_init_table.cold.8:                     ; @init_table.cold.8
	.cfi_startproc
; %bb.0:
	stp	x29, x30, [sp, #-16]!           ; 16-byte Folded Spill
	mov	x29, sp
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
Lloh179:
	adrp	x0, l_.str.29@PAGE
Lloh180:
	add	x0, x0, l_.str.29@PAGEOFF
	bl	_die
	.loh AdrpAdd	Lloh179, Lloh180
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function OUTLINED_FUNCTION_0
_OUTLINED_FUNCTION_0:                   ; @OUTLINED_FUNCTION_0 Thunk
	.cfi_startproc
; %bb.0:
	adrp	x0, l_.str.33@PAGE
	add	x0, x0, l_.str.33@PAGEOFF
	b	_die
	.cfi_endproc
                                        ; -- End function
	.section	__TEXT,__cstring,cstring_literals
l_.str:                                 ; @.str
	.asciz	"usage: e_imv2 verify <32|64> <seed>\n       e_imv2 run <32|64> <reps_warm> <reps_cold> <expected_sink> <expected_hits> <seed> <k1[,k4,...]>\n"

l_.str.1:                               ; @.str.1
	.asciz	"verify"

l_.str.2:                               ; @.str.2
	.asciz	"verify needs: size seed\n"

l_.str.3:                               ; @.str.3
	.asciz	"# e_imv2 verify size=%d nkeys=%u nbucket=%u nnodes=%u nprobe=%u seed=%llu\n"

.zerofill __DATA,__bss,_nkeys,4,2       ; @nkeys
.zerofill __DATA,__bss,_nbucket,4,2     ; @nbucket
.zerofill __DATA,__bss,_nnodes,4,2      ; @nnodes
.zerofill __DATA,__bss,_nprobe,1,2      ; @nprobe
l_.str.4:                               ; @.str.4
	.asciz	"chain_integrity=%s\n"

l_.str.5:                               ; @.str.5
	.asciz	"PASS"

l_.str.6:                               ; @.str.6
	.asciz	"FAIL"

l_.str.7:                               ; @.str.7
	.asciz	"VERIFY FAIL rc=%d\n"

l_.str.8:                               ; @.str.8
	.asciz	"oracle sink=%llu hits=%llu hit_rate=%.4f\n"

.zerofill __DATA,__bss,_nhit,1,2        ; @nhit
l_.str.9:                               ; @.str.9
	.asciz	"hit_band FAIL (design %u)\n"

	.section	__TEXT,__literal16,16byte_literals
	.p2align	2, 0x0                          ; @__const.main.KSG
l___const.main.KSG:
	.long	1                               ; 0x1
	.long	4                               ; 0x4
	.long	8                               ; 0x8
	.long	16                              ; 0x10

	.section	__DATA,__const
	.p2align	3, 0x0                          ; @ARM_FN
_ARM_FN:
	.quad	_probe_A
	.quad	_probe_B
	.quad	_probe_C
	.quad	_probe_D

.zerofill __DATA,__bss,_probes,8,3      ; @probes
	.section	__TEXT,__cstring,cstring_literals
l_.str.10:                              ; @.str.10
	.asciz	"check arm=%c k=%d sink=%llu hits=%llu %s\n"

	.section	__TEXT,__const
_ARM_NAME:                              ; @ARM_NAME
	.ascii	"ABCD"

	.section	__TEXT,__cstring,cstring_literals
l_.str.11:                              ; @.str.11
	.asciz	"OK"

l_.str.12:                              ; @.str.12
	.asciz	"MISMATCH"

l_.str.13:                              ; @.str.13
	.asciz	"%s expected_sink=%llu expected_hits=%llu\n"

l_.str.14:                              ; @.str.14
	.asciz	"VERIFY FAIL"

l_.str.15:                              ; @.str.15
	.asciz	"VERIFY PASS"

l_.str.16:                              ; @.str.16
	.asciz	"run"

l_.str.17:                              ; @.str.17
	.asciz	"run needs: size reps_warm reps_cold expected_sink expected_hits seed ks\n"

l_.str.18:                              ; @.str.18
	.asciz	","

l_.str.19:                              ; @.str.19
	.asciz	"bad args\n"

l_.str.20:                              ; @.str.20
	.asciz	"chain integrity FAIL rc=%d\n"

l_.str.21:                              ; @.str.21
	.asciz	"# e_imv2 run size=%d rw=%d rc=%d ncfg=%d seed=%llu expected_sink=%llu expected_hits=%llu\n"

l_.str.22:                              ; @.str.22
	.asciz	"rep,warm,%d,%c,%d,%.3f,%.3f,%llu,%llu\n"

l_.str.23:                              ; @.str.23
	.asciz	"SINK MISMATCH warm r=%d arm=%c k=%d got=%llu/%llu want=%llu/%llu\n"

l_.str.25:                              ; @.str.25
	.asciz	"rep,cold,%d,%c,%d,%.3f,%.3f,%llu,%llu\n"

l_.str.26:                              ; @.str.26
	.asciz	"SINK MISMATCH cold r=%d arm=%c k=%d got=%llu/%llu want=%llu/%llu\n"

l_.str.27:                              ; @.str.27
	.asciz	"sink_ok warm=%d cold=%d\n"

l_.str.28:                              ; @.str.28
	.asciz	"unknown mode '%s'\n"

l_.str.29:                              ; @.str.29
	.asciz	"size must be 32 or 64"

.zerofill __DATA,__bss,_bmask,4,2       ; @bmask
.zerofill __DATA,__bss,_keys,8,3        ; @keys
.zerofill __DATA,__bss,_heads,8,3       ; @heads
l_.str.31:                              ; @.str.31
	.asciz	"alloc"

.zerofill __DATA,__bss,_scrub,8,3       ; @scrub
l_.str.32:                              ; @.str.32
	.asciz	"alloc scrub"

l_.str.33:                              ; @.str.33
	.asciz	"alloc build"

.zerofill __DATA,__bss,_pool,8,3        ; @pool
l_.str.34:                              ; @.str.34
	.asciz	"alloc pool"

l_.str.35:                              ; @.str.35
	.asciz	"node count mismatch"

l_.str.36:                              ; @.str.36
	.asciz	"alloc shuffle"

l_.str.37:                              ; @.str.37
	.asciz	"FATAL: %s\n"

l_str.38:                               ; @str.38
	.asciz	"sink_fail"

.subsections_via_symbols
