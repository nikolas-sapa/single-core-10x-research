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
