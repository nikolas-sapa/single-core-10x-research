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
