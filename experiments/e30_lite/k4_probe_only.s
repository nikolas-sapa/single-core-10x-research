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
