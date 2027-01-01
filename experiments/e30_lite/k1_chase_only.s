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
