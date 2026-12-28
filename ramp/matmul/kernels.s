	.section	__TEXT,__text,regular,pure_instructions
	.build_version macos, 15, 0	sdk_version 15, 5
	.globl	_mm_naive                       ; -- Begin function mm_naive
	.p2align	2
_mm_naive:                              ; @mm_naive
	.cfi_startproc
; %bb.0:
	cmp	w0, #1
	b.lt	LBB0_25
; %bb.1:
	cmp	w1, #1
	b.lt	LBB0_25
; %bb.2:
	stp	x29, x30, [sp, #-16]!           ; 16-byte Folded Spill
	mov	x29, sp
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	mov	w8, w1
	cmp	w2, #0
	b.le	LBB0_10
; %bb.3:
	mov	w9, w2
	mov	w10, w0
	cmp	w2, #15
	b.hi	LBB0_11
; %bb.4:
	mov	x11, #0                         ; =0x0
	lsl	x12, x8, #2
	lsl	x13, x9, #2
LBB0_5:                                 ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_6 Depth 2
                                        ;       Child Loop BB0_7 Depth 3
	mov	x14, #0                         ; =0x0
	mul	x15, x11, x8
	add	x15, x5, x15, lsl #2
	mov	x16, x4
LBB0_6:                                 ;   Parent Loop BB0_5 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB0_7 Depth 3
	movi	d0, #0000000000000000
	mov	x17, x3
	mov	x0, x16
	mov	x1, x9
LBB0_7:                                 ;   Parent Loop BB0_5 Depth=1
                                        ;     Parent Loop BB0_6 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldr	s1, [x17], #4
	ldr	s2, [x0]
	fmul	s1, s1, s2
	fadd	s0, s0, s1
	add	x0, x0, x12
	subs	x1, x1, #1
	b.ne	LBB0_7
; %bb.8:                                ;   in Loop: Header=BB0_6 Depth=2
	str	s0, [x15, x14, lsl #2]
	add	x14, x14, #1
	add	x16, x16, #4
	cmp	x14, x8
	b.ne	LBB0_6
; %bb.9:                                ;   in Loop: Header=BB0_5 Depth=1
	add	x11, x11, #1
	add	x3, x3, x13
	cmp	x11, x10
	b.ne	LBB0_5
	b	LBB0_24
LBB0_10:
	umull	x8, w8, w0
	lsl	x1, x8, #2
	mov	x0, x5
	bl	_bzero
	b	LBB0_24
LBB0_11:
	cmp	w1, #1
	b.ne	LBB0_18
; %bb.12:
	mov	x11, #0                         ; =0x0
	and	x12, x9, #0x7ffffff0
	add	x13, x3, #32
	lsl	x14, x9, #2
	add	x15, x4, #32
	sub	x16, x9, x12
	ubfx	x1, x9, #4, #27
	umull	x17, w8, w1
	add	x17, x4, x17, lsl #6
	lsl	x0, x8, #2
	add	x1, x3, x1, lsl #6
	b	LBB0_14
LBB0_13:                                ;   in Loop: Header=BB0_14 Depth=1
	str	s0, [x5, x2, lsl #2]
	add	x11, x11, #1
	add	x13, x13, x14
	add	x1, x1, x14
	cmp	x11, x10
	b.eq	LBB0_24
LBB0_14:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_15 Depth 2
                                        ;     Child Loop BB0_17 Depth 2
	mul	x2, x11, x8
	movi	d0, #0000000000000000
	mov	x3, x15
	mov	x4, x13
	mov	x6, x12
LBB0_15:                                ;   Parent Loop BB0_14 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldp	q1, q2, [x4, #-32]
	ldp	q3, q4, [x4], #64
	ldp	q5, q6, [x3, #-32]
	ldp	q7, q16, [x3], #64
	fmul.4s	v1, v1, v5
	mov	s5, v1[3]
	mov	s17, v1[2]
	mov	s18, v1[1]
	fmul.4s	v2, v2, v6
	mov	s6, v2[3]
	mov	s19, v2[2]
	mov	s20, v2[1]
	fmul.4s	v3, v3, v7
	mov	s7, v3[3]
	mov	s21, v3[2]
	mov	s22, v3[1]
	fmul.4s	v4, v4, v16
	mov	s16, v4[3]
	mov	s23, v4[2]
	mov	s24, v4[1]
	fadd	s0, s0, s1
	fadd	s0, s0, s18
	fadd	s0, s0, s17
	fadd	s0, s0, s5
	fadd	s0, s0, s2
	fadd	s0, s0, s20
	fadd	s0, s0, s19
	fadd	s0, s0, s6
	fadd	s0, s0, s3
	fadd	s0, s0, s22
	fadd	s0, s0, s21
	fadd	s0, s0, s7
	fadd	s0, s0, s4
	fadd	s0, s0, s24
	fadd	s0, s0, s23
	fadd	s0, s0, s16
	subs	x6, x6, #16
	b.ne	LBB0_15
; %bb.16:                               ;   in Loop: Header=BB0_14 Depth=1
	mov	x3, x1
	mov	x4, x17
	mov	x6, x16
	cmp	x9, x12
	b.eq	LBB0_13
LBB0_17:                                ;   Parent Loop BB0_14 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldr	s1, [x3], #4
	ldr	s2, [x4]
	fmul	s1, s1, s2
	fadd	s0, s0, s1
	add	x4, x4, x0
	subs	x6, x6, #1
	b.ne	LBB0_17
	b	LBB0_13
LBB0_18:
	mov	x11, #0                         ; =0x0
	lsl	x12, x9, #2
	lsl	x13, x8, #2
LBB0_19:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_20 Depth 2
                                        ;       Child Loop BB0_21 Depth 3
	mov	x14, #0                         ; =0x0
	mul	x15, x11, x8
	add	x15, x5, x15, lsl #2
	mov	x16, x4
LBB0_20:                                ;   Parent Loop BB0_19 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB0_21 Depth 3
	movi	d0, #0000000000000000
	mov	x17, x9
	mov	x0, x16
	mov	x1, x3
LBB0_21:                                ;   Parent Loop BB0_19 Depth=1
                                        ;     Parent Loop BB0_20 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldr	s1, [x1], #4
	ldr	s2, [x0]
	fmul	s1, s1, s2
	fadd	s0, s0, s1
	add	x0, x0, x13
	subs	x17, x17, #1
	b.ne	LBB0_21
; %bb.22:                               ;   in Loop: Header=BB0_20 Depth=2
	str	s0, [x15, x14, lsl #2]
	add	x14, x14, #1
	add	x16, x16, #4
	cmp	x14, x8
	b.ne	LBB0_20
; %bb.23:                               ;   in Loop: Header=BB0_19 Depth=1
	add	x11, x11, #1
	add	x3, x3, x12
	cmp	x11, x10
	b.ne	LBB0_19
LBB0_24:
	ldp	x29, x30, [sp], #16             ; 16-byte Folded Reload
LBB0_25:
	mov	w0, #0                          ; =0x0
	ret
	.cfi_endproc
                                        ; -- End function
	.globl	_mm_ijk                         ; -- Begin function mm_ijk
	.p2align	2
_mm_ijk:                                ; @mm_ijk
	.cfi_startproc
; %bb.0:
	cmp	w0, #1
	b.lt	LBB1_25
; %bb.1:
	cmp	w1, #1
	b.lt	LBB1_25
; %bb.2:
	stp	x29, x30, [sp, #-16]!           ; 16-byte Folded Spill
	mov	x29, sp
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	mov	w8, w1
	cmp	w2, #0
	b.le	LBB1_10
; %bb.3:
	mov	w9, w2
	mov	w10, w0
	cmp	w2, #15
	b.hi	LBB1_11
; %bb.4:
	mov	x11, #0                         ; =0x0
	lsl	x12, x8, #2
	lsl	x13, x9, #2
LBB1_5:                                 ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB1_6 Depth 2
                                        ;       Child Loop BB1_7 Depth 3
	mov	x14, #0                         ; =0x0
	mul	x15, x11, x8
	add	x15, x5, x15, lsl #2
	mov	x16, x4
LBB1_6:                                 ;   Parent Loop BB1_5 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB1_7 Depth 3
	movi	d0, #0000000000000000
	mov	x17, x3
	mov	x0, x16
	mov	x1, x9
LBB1_7:                                 ;   Parent Loop BB1_5 Depth=1
                                        ;     Parent Loop BB1_6 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldr	s1, [x17], #4
	ldr	s2, [x0]
	fmul	s1, s1, s2
	fadd	s0, s0, s1
	add	x0, x0, x12
	subs	x1, x1, #1
	b.ne	LBB1_7
; %bb.8:                                ;   in Loop: Header=BB1_6 Depth=2
	str	s0, [x15, x14, lsl #2]
	add	x14, x14, #1
	add	x16, x16, #4
	cmp	x14, x8
	b.ne	LBB1_6
; %bb.9:                                ;   in Loop: Header=BB1_5 Depth=1
	add	x11, x11, #1
	add	x3, x3, x13
	cmp	x11, x10
	b.ne	LBB1_5
	b	LBB1_24
LBB1_10:
	umull	x8, w8, w0
	lsl	x1, x8, #2
	mov	x0, x5
	bl	_bzero
	b	LBB1_24
LBB1_11:
	cmp	w1, #1
	b.ne	LBB1_18
; %bb.12:
	mov	x11, #0                         ; =0x0
	and	x12, x9, #0x7ffffff0
	add	x13, x3, #32
	lsl	x14, x9, #2
	add	x15, x4, #32
	sub	x16, x9, x12
	ubfx	x1, x9, #4, #27
	umull	x17, w8, w1
	add	x17, x4, x17, lsl #6
	lsl	x0, x8, #2
	add	x1, x3, x1, lsl #6
	b	LBB1_14
LBB1_13:                                ;   in Loop: Header=BB1_14 Depth=1
	str	s0, [x5, x2, lsl #2]
	add	x11, x11, #1
	add	x13, x13, x14
	add	x1, x1, x14
	cmp	x11, x10
	b.eq	LBB1_24
LBB1_14:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB1_15 Depth 2
                                        ;     Child Loop BB1_17 Depth 2
	mul	x2, x11, x8
	movi	d0, #0000000000000000
	mov	x3, x15
	mov	x4, x13
	mov	x6, x12
LBB1_15:                                ;   Parent Loop BB1_14 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldp	q1, q2, [x4, #-32]
	ldp	q3, q4, [x4], #64
	ldp	q5, q6, [x3, #-32]
	ldp	q7, q16, [x3], #64
	fmul.4s	v1, v1, v5
	mov	s5, v1[3]
	mov	s17, v1[2]
	mov	s18, v1[1]
	fmul.4s	v2, v2, v6
	mov	s6, v2[3]
	mov	s19, v2[2]
	mov	s20, v2[1]
	fmul.4s	v3, v3, v7
	mov	s7, v3[3]
	mov	s21, v3[2]
	mov	s22, v3[1]
	fmul.4s	v4, v4, v16
	mov	s16, v4[3]
	mov	s23, v4[2]
	mov	s24, v4[1]
	fadd	s0, s0, s1
	fadd	s0, s0, s18
	fadd	s0, s0, s17
	fadd	s0, s0, s5
	fadd	s0, s0, s2
	fadd	s0, s0, s20
	fadd	s0, s0, s19
	fadd	s0, s0, s6
	fadd	s0, s0, s3
	fadd	s0, s0, s22
	fadd	s0, s0, s21
	fadd	s0, s0, s7
	fadd	s0, s0, s4
	fadd	s0, s0, s24
	fadd	s0, s0, s23
	fadd	s0, s0, s16
	subs	x6, x6, #16
	b.ne	LBB1_15
; %bb.16:                               ;   in Loop: Header=BB1_14 Depth=1
	mov	x3, x1
	mov	x4, x17
	mov	x6, x16
	cmp	x9, x12
	b.eq	LBB1_13
LBB1_17:                                ;   Parent Loop BB1_14 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldr	s1, [x3], #4
	ldr	s2, [x4]
	fmul	s1, s1, s2
	fadd	s0, s0, s1
	add	x4, x4, x0
	subs	x6, x6, #1
	b.ne	LBB1_17
	b	LBB1_13
LBB1_18:
	mov	x11, #0                         ; =0x0
	lsl	x12, x9, #2
	lsl	x13, x8, #2
LBB1_19:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB1_20 Depth 2
                                        ;       Child Loop BB1_21 Depth 3
	mov	x14, #0                         ; =0x0
	mul	x15, x11, x8
	add	x15, x5, x15, lsl #2
	mov	x16, x4
LBB1_20:                                ;   Parent Loop BB1_19 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB1_21 Depth 3
	movi	d0, #0000000000000000
	mov	x17, x9
	mov	x0, x16
	mov	x1, x3
LBB1_21:                                ;   Parent Loop BB1_19 Depth=1
                                        ;     Parent Loop BB1_20 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldr	s1, [x1], #4
	ldr	s2, [x0]
	fmul	s1, s1, s2
	fadd	s0, s0, s1
	add	x0, x0, x13
	subs	x17, x17, #1
	b.ne	LBB1_21
; %bb.22:                               ;   in Loop: Header=BB1_20 Depth=2
	str	s0, [x15, x14, lsl #2]
	add	x14, x14, #1
	add	x16, x16, #4
	cmp	x14, x8
	b.ne	LBB1_20
; %bb.23:                               ;   in Loop: Header=BB1_19 Depth=1
	add	x11, x11, #1
	add	x3, x3, x12
	cmp	x11, x10
	b.ne	LBB1_19
LBB1_24:
	ldp	x29, x30, [sp], #16             ; 16-byte Folded Reload
LBB1_25:
	mov	w0, #0                          ; =0x0
	ret
	.cfi_endproc
                                        ; -- End function
	.globl	_mm_ikj                         ; -- Begin function mm_ikj
	.p2align	2
_mm_ikj:                                ; @mm_ikj
	.cfi_startproc
; %bb.0:
	stp	x26, x25, [sp, #-80]!           ; 16-byte Folded Spill
	stp	x24, x23, [sp, #16]             ; 16-byte Folded Spill
	stp	x22, x21, [sp, #32]             ; 16-byte Folded Spill
	stp	x20, x19, [sp, #48]             ; 16-byte Folded Spill
	stp	x29, x30, [sp, #64]             ; 16-byte Folded Spill
	add	x29, sp, #64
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
	mov	x19, x5
	mov	x20, x4
	mov	x21, x3
	mov	x22, x2
	mov	x23, x1
	mov	x24, x0
	smull	x8, w0, w1
	lsl	x1, x8, #2
	mov	x0, x5
	bl	_bzero
	cmp	w24, #1
	b.lt	LBB2_10
; %bb.1:
	cmp	w22, #1
	b.lt	LBB2_10
; %bb.2:
	cmp	w23, #1
	b.lt	LBB2_10
; %bb.3:
	mov	w8, w23
	mov	w9, w22
	mov	w10, w24
	cmp	w23, #16
	b.hs	LBB2_11
; %bb.4:
	mov	x11, #0                         ; =0x0
	lsl	x12, x8, #2
LBB2_5:                                 ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB2_6 Depth 2
                                        ;       Child Loop BB2_7 Depth 3
	mov	x13, #0                         ; =0x0
	mul	x14, x11, x9
	add	x14, x21, x14, lsl #2
	mov	x15, x20
LBB2_6:                                 ;   Parent Loop BB2_5 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB2_7 Depth 3
	ldr	s0, [x14, x13, lsl #2]
	mov	x16, x15
	mov	x17, x19
	mov	x0, x8
LBB2_7:                                 ;   Parent Loop BB2_5 Depth=1
                                        ;     Parent Loop BB2_6 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldr	s1, [x16], #4
	fmul	s1, s0, s1
	ldr	s2, [x17]
	fadd	s1, s2, s1
	str	s1, [x17], #4
	subs	x0, x0, #1
	b.ne	LBB2_7
; %bb.8:                                ;   in Loop: Header=BB2_6 Depth=2
	add	x13, x13, #1
	add	x15, x15, x12
	cmp	x13, x9
	b.ne	LBB2_6
; %bb.9:                                ;   in Loop: Header=BB2_5 Depth=1
	add	x11, x11, #1
	add	x19, x19, x12
	cmp	x11, x10
	b.ne	LBB2_5
LBB2_10:
	mov	w0, #0                          ; =0x0
	ldp	x29, x30, [sp, #64]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #48]             ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #32]             ; 16-byte Folded Reload
	ldp	x24, x23, [sp, #16]             ; 16-byte Folded Reload
	ldp	x26, x25, [sp], #80             ; 16-byte Folded Reload
	ret
LBB2_11:
	mov	x11, #0                         ; =0x0
	ubfiz	x12, x23, #2, #32
	umull	x13, w22, w23
	add	x13, x20, x13, lsl #2
	add	x14, x19, x12
	and	x15, x8, #0x7ffffff0
	add	x16, x19, #32
	lsl	x17, x8, #2
	add	x0, x20, #32
	ubfx	x1, x8, #4, #27
	lsl	x2, x1, #6
	add	x1, x19, x2
	add	x2, x20, x2
	sub	x3, x8, x15
	mov	x4, x19
	b	LBB2_13
LBB2_12:                                ;   in Loop: Header=BB2_13 Depth=1
	add	x11, x11, #1
	add	x16, x16, x17
	add	x1, x1, x17
	add	x4, x4, x17
	cmp	x11, x10
	b.eq	LBB2_10
LBB2_13:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB2_22 Depth 2
                                        ;       Child Loop BB2_23 Depth 3
                                        ;     Child Loop BB2_16 Depth 2
                                        ;       Child Loop BB2_17 Depth 3
                                        ;       Child Loop BB2_20 Depth 3
	mul	x6, x12, x11
	add	x7, x14, x6
	mul	x5, x11, x9
	add	x5, x21, x5, lsl #2
	add	x6, x19, x6
	cmp	x6, x13
	mov	x6, #0                          ; =0x0
	ccmp	x7, x20, #0, lo
	b.hi	LBB2_21
; %bb.14:                               ;   in Loop: Header=BB2_13 Depth=1
	mov	x7, x2
	mov	x22, x0
	b	LBB2_16
LBB2_15:                                ;   in Loop: Header=BB2_16 Depth=2
	add	x6, x6, #1
	add	x22, x22, x17
	add	x7, x7, x17
	cmp	x6, x9
	b.eq	LBB2_12
LBB2_16:                                ;   Parent Loop BB2_13 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB2_17 Depth 3
                                        ;       Child Loop BB2_20 Depth 3
	ldr	s0, [x5, x6, lsl #2]
	mov	x23, x22
	mov	x24, x16
	mov	x25, x15
LBB2_17:                                ;   Parent Loop BB2_13 Depth=1
                                        ;     Parent Loop BB2_16 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldp	q1, q2, [x23, #-32]
	ldp	q3, q4, [x23], #64
	fmul.4s	v1, v1, v0[0]
	fmul.4s	v2, v2, v0[0]
	fmul.4s	v3, v3, v0[0]
	fmul.4s	v4, v4, v0[0]
	ldp	q5, q6, [x24, #-32]
	ldp	q7, q16, [x24]
	fadd.4s	v1, v5, v1
	fadd.4s	v2, v6, v2
	fadd.4s	v3, v7, v3
	fadd.4s	v4, v16, v4
	stp	q1, q2, [x24, #-32]
	stp	q3, q4, [x24], #64
	subs	x25, x25, #16
	b.ne	LBB2_17
; %bb.18:                               ;   in Loop: Header=BB2_16 Depth=2
	cmp	x8, x15
	b.eq	LBB2_15
; %bb.19:                               ;   in Loop: Header=BB2_16 Depth=2
	mov	x23, x3
	mov	x24, x7
	mov	x25, x1
LBB2_20:                                ;   Parent Loop BB2_13 Depth=1
                                        ;     Parent Loop BB2_16 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldr	s1, [x24], #4
	fmul	s1, s0, s1
	ldr	s2, [x25]
	fadd	s1, s2, s1
	str	s1, [x25], #4
	subs	x23, x23, #1
	b.ne	LBB2_20
	b	LBB2_15
LBB2_21:                                ;   in Loop: Header=BB2_13 Depth=1
	mov	x7, x20
LBB2_22:                                ;   Parent Loop BB2_13 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB2_23 Depth 3
	ldr	s0, [x5, x6, lsl #2]
	mov	x22, x7
	mov	x23, x4
	mov	x24, x8
LBB2_23:                                ;   Parent Loop BB2_13 Depth=1
                                        ;     Parent Loop BB2_22 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldr	s1, [x22], #4
	fmul	s1, s0, s1
	ldr	s2, [x23]
	fadd	s1, s2, s1
	str	s1, [x23], #4
	subs	x24, x24, #1
	b.ne	LBB2_23
; %bb.24:                               ;   in Loop: Header=BB2_22 Depth=2
	add	x6, x6, #1
	add	x7, x7, x17
	cmp	x6, x9
	b.ne	LBB2_22
	b	LBB2_12
	.cfi_endproc
                                        ; -- End function
	.globl	_mm_jik                         ; -- Begin function mm_jik
	.p2align	2
_mm_jik:                                ; @mm_jik
	.cfi_startproc
; %bb.0:
	cmp	w1, #1
	b.lt	LBB3_40
; %bb.1:
	cmp	w0, #1
	b.lt	LBB3_40
; %bb.2:
	mov	w8, w1
	cmp	w2, #0
	b.le	LBB3_10
; %bb.3:
	mov	w9, w2
	mov	w10, w0
	cmp	w2, #15
	b.hi	LBB3_15
; %bb.4:
	mov	x11, #0                         ; =0x0
	lsl	x12, x8, #2
	lsl	x13, x9, #2
LBB3_5:                                 ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB3_6 Depth 2
                                        ;       Child Loop BB3_7 Depth 3
	mov	x14, #0                         ; =0x0
	add	x15, x5, x11, lsl #2
	mov	x16, x3
LBB3_6:                                 ;   Parent Loop BB3_5 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB3_7 Depth 3
	movi	d0, #0000000000000000
	mov	x17, x16
	mov	x0, x4
	mov	x1, x9
LBB3_7:                                 ;   Parent Loop BB3_5 Depth=1
                                        ;     Parent Loop BB3_6 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldr	s1, [x17], #4
	ldr	s2, [x0]
	fmul	s1, s1, s2
	fadd	s0, s0, s1
	add	x0, x0, x12
	subs	x1, x1, #1
	b.ne	LBB3_7
; %bb.8:                                ;   in Loop: Header=BB3_6 Depth=2
	mul	x17, x14, x8
	str	s0, [x15, x17, lsl #2]
	add	x14, x14, #1
	add	x16, x16, x13
	cmp	x14, x10
	b.ne	LBB3_6
; %bb.9:                                ;   in Loop: Header=BB3_5 Depth=1
	add	x11, x11, #1
	add	x4, x4, #4
	cmp	x11, x8
	b.ne	LBB3_5
	b	LBB3_40
LBB3_10:
	mov	w9, w0
	cmp	w0, #15
	b.hi	LBB3_22
; %bb.11:
	mov	x10, #0                         ; =0x0
	lsl	x11, x8, #2
LBB3_12:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB3_13 Depth 2
	mov	x12, x5
	mov	x13, x9
LBB3_13:                                ;   Parent Loop BB3_12 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	str	wzr, [x12]
	add	x12, x12, x11
	subs	x13, x13, #1
	b.ne	LBB3_13
; %bb.14:                               ;   in Loop: Header=BB3_12 Depth=1
	add	x10, x10, #1
	add	x5, x5, #4
	cmp	x10, x8
	b.ne	LBB3_12
	b	LBB3_40
LBB3_15:
	cmp	w1, #1
	b.ne	LBB3_26
; %bb.16:
	mov	x11, #0                         ; =0x0
	and	x12, x9, #0x7ffffff0
	add	x13, x3, #32
	lsl	x14, x9, #2
	add	x15, x4, #32
	sub	x16, x9, x12
	ubfx	x1, x9, #4, #27
	umull	x17, w8, w1
	add	x17, x4, x17, lsl #6
	lsl	x0, x8, #2
	add	x1, x3, x1, lsl #6
	b	LBB3_18
LBB3_17:                                ;   in Loop: Header=BB3_18 Depth=1
	mul	x2, x11, x8
	str	s0, [x5, x2, lsl #2]
	add	x11, x11, #1
	add	x13, x13, x14
	add	x1, x1, x14
	cmp	x11, x10
	b.eq	LBB3_40
LBB3_18:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB3_19 Depth 2
                                        ;     Child Loop BB3_21 Depth 2
	movi	d0, #0000000000000000
	mov	x2, x15
	mov	x3, x13
	mov	x4, x12
LBB3_19:                                ;   Parent Loop BB3_18 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldp	q1, q2, [x3, #-32]
	ldp	q3, q4, [x3], #64
	ldp	q5, q6, [x2, #-32]
	ldp	q7, q16, [x2], #64
	fmul.4s	v1, v1, v5
	mov	s5, v1[3]
	mov	s17, v1[2]
	mov	s18, v1[1]
	fmul.4s	v2, v2, v6
	mov	s6, v2[3]
	mov	s19, v2[2]
	mov	s20, v2[1]
	fmul.4s	v3, v3, v7
	mov	s7, v3[3]
	mov	s21, v3[2]
	mov	s22, v3[1]
	fmul.4s	v4, v4, v16
	mov	s16, v4[3]
	mov	s23, v4[2]
	mov	s24, v4[1]
	fadd	s0, s0, s1
	fadd	s0, s0, s18
	fadd	s0, s0, s17
	fadd	s0, s0, s5
	fadd	s0, s0, s2
	fadd	s0, s0, s20
	fadd	s0, s0, s19
	fadd	s0, s0, s6
	fadd	s0, s0, s3
	fadd	s0, s0, s22
	fadd	s0, s0, s21
	fadd	s0, s0, s7
	fadd	s0, s0, s4
	fadd	s0, s0, s24
	fadd	s0, s0, s23
	fadd	s0, s0, s16
	subs	x4, x4, #16
	b.ne	LBB3_19
; %bb.20:                               ;   in Loop: Header=BB3_18 Depth=1
	mov	x2, x1
	mov	x3, x17
	mov	x4, x16
	cmp	x9, x12
	b.eq	LBB3_17
LBB3_21:                                ;   Parent Loop BB3_18 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	ldr	s1, [x2], #4
	ldr	s2, [x3]
	fmul	s1, s1, s2
	fadd	s0, s0, s1
	add	x3, x3, x0
	subs	x4, x4, #1
	b.ne	LBB3_21
	b	LBB3_17
LBB3_22:
	cmp	w1, #1
	b.ne	LBB3_32
; %bb.23:
	and	x11, x9, #0x7ffffff0
	subs	x10, x9, x11
	b.ne	LBB3_36
; %bb.24:
	add	x8, x5, #32
	movi.2d	v0, #0000000000000000
LBB3_25:                                ; =>This Inner Loop Header: Depth=1
	stp	q0, q0, [x8, #-32]
	stp	q0, q0, [x8], #64
	subs	x11, x11, #16
	b.ne	LBB3_25
	b	LBB3_40
LBB3_26:
	mov	x11, #0                         ; =0x0
	lsl	x12, x9, #2
	lsl	x13, x8, #2
LBB3_27:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB3_28 Depth 2
                                        ;       Child Loop BB3_29 Depth 3
	mov	x14, #0                         ; =0x0
	add	x15, x5, x11, lsl #2
	mov	x16, x3
LBB3_28:                                ;   Parent Loop BB3_27 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB3_29 Depth 3
	movi	d0, #0000000000000000
	mov	x17, x9
	mov	x0, x4
	mov	x1, x16
LBB3_29:                                ;   Parent Loop BB3_27 Depth=1
                                        ;     Parent Loop BB3_28 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldr	s1, [x1], #4
	ldr	s2, [x0]
	fmul	s1, s1, s2
	fadd	s0, s0, s1
	add	x0, x0, x13
	subs	x17, x17, #1
	b.ne	LBB3_29
; %bb.30:                               ;   in Loop: Header=BB3_28 Depth=2
	mul	x17, x14, x8
	str	s0, [x15, x17, lsl #2]
	add	x14, x14, #1
	add	x16, x16, x12
	cmp	x14, x10
	b.ne	LBB3_28
; %bb.31:                               ;   in Loop: Header=BB3_27 Depth=1
	add	x11, x11, #1
	add	x4, x4, #4
	cmp	x11, x8
	b.ne	LBB3_27
	b	LBB3_40
LBB3_32:
	mov	x10, #0                         ; =0x0
	lsl	x11, x8, #2
LBB3_33:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB3_34 Depth 2
	mov	x12, x9
	mov	x13, x5
LBB3_34:                                ;   Parent Loop BB3_33 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	str	wzr, [x13]
	add	x13, x13, x11
	subs	x12, x12, #1
	b.ne	LBB3_34
; %bb.35:                               ;   in Loop: Header=BB3_33 Depth=1
	add	x10, x10, #1
	add	x5, x5, #4
	cmp	x10, x8
	b.ne	LBB3_33
	b	LBB3_40
LBB3_36:
	add	x12, x5, #32
	movi.2d	v0, #0000000000000000
LBB3_37:                                ; =>This Inner Loop Header: Depth=1
	stp	q0, q0, [x12, #-32]
	stp	q0, q0, [x12], #64
	subs	x11, x11, #16
	b.ne	LBB3_37
; %bb.38:
	ubfx	x9, x9, #4, #27
	umull	x9, w8, w9
	add	x9, x5, x9, lsl #6
	lsl	x8, x8, #2
LBB3_39:                                ; =>This Inner Loop Header: Depth=1
	str	wzr, [x9]
	add	x9, x9, x8
	subs	x10, x10, #1
	b.ne	LBB3_39
LBB3_40:
	mov	w0, #0                          ; =0x0
	ret
	.cfi_endproc
                                        ; -- End function
	.globl	_mm_jki                         ; -- Begin function mm_jki
	.p2align	2
_mm_jki:                                ; @mm_jki
	.cfi_startproc
; %bb.0:
	stp	x24, x23, [sp, #-64]!           ; 16-byte Folded Spill
	stp	x22, x21, [sp, #16]             ; 16-byte Folded Spill
	stp	x20, x19, [sp, #32]             ; 16-byte Folded Spill
	stp	x29, x30, [sp, #48]             ; 16-byte Folded Spill
	add	x29, sp, #48
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	.cfi_offset w21, -40
	.cfi_offset w22, -48
	.cfi_offset w23, -56
	.cfi_offset w24, -64
	mov	x20, x5
	mov	x21, x4
	mov	x19, x3
	mov	x22, x2
	mov	x23, x1
	mov	x24, x0
	smull	x8, w0, w1
	lsl	x1, x8, #2
	mov	x0, x5
	bl	_bzero
	cmp	w23, #1
	b.lt	LBB4_26
; %bb.1:
	cmp	w22, #1
	b.lt	LBB4_26
; %bb.2:
	cmp	w24, #1
	b.lt	LBB4_26
; %bb.3:
	mov	w8, w22
	mov	w10, w23
	mov	w9, w24
	cmp	w24, #15
	b.hi	LBB4_10
; %bb.4:
	mov	x11, #0                         ; =0x0
	lsl	x12, x10, #2
	lsl	x13, x8, #2
LBB4_5:                                 ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB4_6 Depth 2
                                        ;       Child Loop BB4_7 Depth 3
	mov	x14, #0                         ; =0x0
	add	x15, x21, x11, lsl #2
	mov	x16, x19
LBB4_6:                                 ;   Parent Loop BB4_5 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB4_7 Depth 3
	mul	x17, x14, x10
	ldr	s0, [x15, x17, lsl #2]
	mov	x17, x16
	mov	x0, x20
	mov	x1, x9
LBB4_7:                                 ;   Parent Loop BB4_5 Depth=1
                                        ;     Parent Loop BB4_6 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldr	s1, [x17]
	fmul	s1, s0, s1
	ldr	s2, [x0]
	fadd	s1, s2, s1
	str	s1, [x0]
	add	x0, x0, x12
	add	x17, x17, x13
	subs	x1, x1, #1
	b.ne	LBB4_7
; %bb.8:                                ;   in Loop: Header=BB4_6 Depth=2
	add	x14, x14, #1
	add	x16, x16, #4
	cmp	x14, x8
	b.ne	LBB4_6
; %bb.9:                                ;   in Loop: Header=BB4_5 Depth=1
	add	x11, x11, #1
	add	x20, x20, #4
	cmp	x11, x10
	b.ne	LBB4_5
	b	LBB4_26
LBB4_10:
	cmp	w23, #1
	b.ne	LBB4_15
; %bb.11:
	cmp	w22, #1
	b.ne	LBB4_15
; %bb.12:
	add	x11, x8, x9
	add	x11, x19, x11, lsl #2
	sub	x11, x11, #4
	ldr	s0, [x21]
	cmp	x11, x20
	b.ls	LBB4_21
; %bb.13:
	add	x11, x20, x9, lsl #2
	cmp	x11, x19
	b.ls	LBB4_21
; %bb.14:
	mov	x11, #0                         ; =0x0
	b	LBB4_24
LBB4_15:
	mov	x11, #0                         ; =0x0
	lsl	x12, x10, #2
	lsl	x13, x8, #2
LBB4_16:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB4_17 Depth 2
                                        ;       Child Loop BB4_18 Depth 3
	mov	x14, #0                         ; =0x0
	add	x15, x21, x11, lsl #2
	mov	x16, x19
LBB4_17:                                ;   Parent Loop BB4_16 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB4_18 Depth 3
	mul	x17, x14, x10
	ldr	s0, [x15, x17, lsl #2]
	mov	x17, x16
	mov	x0, x20
	mov	x1, x9
LBB4_18:                                ;   Parent Loop BB4_16 Depth=1
                                        ;     Parent Loop BB4_17 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldr	s1, [x17]
	fmul	s1, s0, s1
	ldr	s2, [x0]
	fadd	s1, s2, s1
	str	s1, [x0]
	add	x0, x0, x12
	add	x17, x17, x13
	subs	x1, x1, #1
	b.ne	LBB4_18
; %bb.19:                               ;   in Loop: Header=BB4_17 Depth=2
	add	x14, x14, #1
	add	x16, x16, #4
	cmp	x14, x8
	b.ne	LBB4_17
; %bb.20:                               ;   in Loop: Header=BB4_16 Depth=1
	add	x11, x11, #1
	add	x20, x20, #4
	cmp	x11, x10
	b.ne	LBB4_16
	b	LBB4_26
LBB4_21:
	and	x11, x9, #0x7ffffff0
	add	x12, x20, #32
	add	x13, x19, #32
	mov	x14, x11
LBB4_22:                                ; =>This Inner Loop Header: Depth=1
	ldp	q1, q2, [x13, #-32]
	ldp	q3, q4, [x13], #64
	fmul.4s	v1, v1, v0[0]
	fmul.4s	v2, v2, v0[0]
	fmul.4s	v3, v3, v0[0]
	fmul.4s	v4, v4, v0[0]
	ldp	q5, q6, [x12, #-32]
	ldp	q7, q16, [x12]
	fadd.4s	v1, v5, v1
	fadd.4s	v2, v6, v2
	fadd.4s	v3, v7, v3
	fadd.4s	v4, v16, v4
	stp	q1, q2, [x12, #-32]
	stp	q3, q4, [x12], #64
	subs	x14, x14, #16
	b.ne	LBB4_22
; %bb.23:
	cmp	x11, x9
	b.eq	LBB4_26
LBB4_24:
	umull	x12, w11, w10
	add	x12, x20, x12, lsl #2
	lsl	x10, x10, #2
	umull	x13, w11, w8
	add	x13, x19, x13, lsl #2
	lsl	x8, x8, #2
	sub	x9, x9, x11
LBB4_25:                                ; =>This Inner Loop Header: Depth=1
	ldr	s1, [x13]
	fmul	s1, s0, s1
	ldr	s2, [x12]
	fadd	s1, s2, s1
	str	s1, [x12]
	add	x12, x12, x10
	add	x13, x13, x8
	subs	x9, x9, #1
	b.ne	LBB4_25
LBB4_26:
	mov	w0, #0                          ; =0x0
	ldp	x29, x30, [sp, #48]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #32]             ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #16]             ; 16-byte Folded Reload
	ldp	x24, x23, [sp], #64             ; 16-byte Folded Reload
	ret
	.cfi_endproc
                                        ; -- End function
	.globl	_mm_kij                         ; -- Begin function mm_kij
	.p2align	2
_mm_kij:                                ; @mm_kij
	.cfi_startproc
; %bb.0:
	stp	x26, x25, [sp, #-80]!           ; 16-byte Folded Spill
	stp	x24, x23, [sp, #16]             ; 16-byte Folded Spill
	stp	x22, x21, [sp, #32]             ; 16-byte Folded Spill
	stp	x20, x19, [sp, #48]             ; 16-byte Folded Spill
	stp	x29, x30, [sp, #64]             ; 16-byte Folded Spill
	add	x29, sp, #64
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
	mov	x19, x5
	mov	x20, x4
	mov	x21, x3
	mov	x24, x2
	mov	x22, x1
	mov	x23, x0
	smull	x8, w0, w1
	lsl	x1, x8, #2
	mov	x0, x5
	bl	_bzero
	cmp	w24, #1
	b.lt	LBB5_10
; %bb.1:
	cmp	w23, #1
	b.lt	LBB5_10
; %bb.2:
	cmp	w22, #1
	b.lt	LBB5_10
; %bb.3:
	mov	w8, w24
	mov	w9, w22
	mov	w10, w23
	cmp	w22, #16
	b.hs	LBB5_11
; %bb.4:
	mov	x11, #0                         ; =0x0
	lsl	x12, x9, #2
LBB5_5:                                 ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB5_6 Depth 2
                                        ;       Child Loop BB5_7 Depth 3
	mov	x13, #0                         ; =0x0
	add	x14, x21, x11, lsl #2
	mov	x15, x19
LBB5_6:                                 ;   Parent Loop BB5_5 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB5_7 Depth 3
	mul	x16, x13, x8
	ldr	s0, [x14, x16, lsl #2]
	mov	x16, x20
	mov	x17, x15
	mov	x0, x9
LBB5_7:                                 ;   Parent Loop BB5_5 Depth=1
                                        ;     Parent Loop BB5_6 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldr	s1, [x16], #4
	fmul	s1, s0, s1
	ldr	s2, [x17]
	fadd	s1, s2, s1
	str	s1, [x17], #4
	subs	x0, x0, #1
	b.ne	LBB5_7
; %bb.8:                                ;   in Loop: Header=BB5_6 Depth=2
	add	x13, x13, #1
	add	x15, x15, x12
	cmp	x13, x10
	b.ne	LBB5_6
; %bb.9:                                ;   in Loop: Header=BB5_5 Depth=1
	add	x11, x11, #1
	add	x20, x20, x12
	cmp	x11, x8
	b.ne	LBB5_5
LBB5_10:
	mov	w0, #0                          ; =0x0
	ldp	x29, x30, [sp, #64]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #48]             ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #32]             ; 16-byte Folded Reload
	ldp	x24, x23, [sp, #16]             ; 16-byte Folded Reload
	ldp	x26, x25, [sp], #80             ; 16-byte Folded Reload
	ret
LBB5_11:
	mov	x11, #0                         ; =0x0
	umull	x12, w22, w23
	add	x12, x19, x12, lsl #2
	ubfiz	x13, x22, #2, #32
	add	x14, x20, x13
	and	x15, x9, #0x7ffffff0
	add	x16, x19, #32
	lsl	x17, x9, #2
	add	x0, x20, #32
	ubfx	x1, x9, #4, #27
	lsl	x2, x1, #6
	add	x1, x19, x2
	add	x2, x20, x2
	sub	x3, x9, x15
	mov	x4, x20
	b	LBB5_13
LBB5_12:                                ;   in Loop: Header=BB5_13 Depth=1
	add	x11, x11, #1
	add	x0, x0, x17
	add	x2, x2, x17
	add	x4, x4, x17
	cmp	x11, x8
	b.eq	LBB5_10
LBB5_13:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB5_22 Depth 2
                                        ;       Child Loop BB5_23 Depth 3
                                        ;     Child Loop BB5_16 Depth 2
                                        ;       Child Loop BB5_17 Depth 3
                                        ;       Child Loop BB5_20 Depth 3
	mul	x6, x13, x11
	add	x7, x20, x6
	add	x5, x21, x11, lsl #2
	add	x6, x14, x6
	cmp	x6, x19
	mov	x6, #0                          ; =0x0
	ccmp	x7, x12, #2, hi
	b.lo	LBB5_21
; %bb.14:                               ;   in Loop: Header=BB5_13 Depth=1
	mov	x7, x1
	mov	x22, x16
	b	LBB5_16
LBB5_15:                                ;   in Loop: Header=BB5_16 Depth=2
	add	x6, x6, #1
	add	x22, x22, x17
	add	x7, x7, x17
	cmp	x6, x10
	b.eq	LBB5_12
LBB5_16:                                ;   Parent Loop BB5_13 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB5_17 Depth 3
                                        ;       Child Loop BB5_20 Depth 3
	mul	x23, x6, x8
	ldr	s0, [x5, x23, lsl #2]
	mov	x23, x0
	mov	x24, x22
	mov	x25, x15
LBB5_17:                                ;   Parent Loop BB5_13 Depth=1
                                        ;     Parent Loop BB5_16 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldp	q1, q2, [x23, #-32]
	ldp	q3, q4, [x23], #64
	fmul.4s	v1, v1, v0[0]
	fmul.4s	v2, v2, v0[0]
	fmul.4s	v3, v3, v0[0]
	fmul.4s	v4, v4, v0[0]
	ldp	q5, q6, [x24, #-32]
	ldp	q7, q16, [x24]
	fadd.4s	v1, v5, v1
	fadd.4s	v2, v6, v2
	fadd.4s	v3, v7, v3
	fadd.4s	v4, v16, v4
	stp	q1, q2, [x24, #-32]
	stp	q3, q4, [x24], #64
	subs	x25, x25, #16
	b.ne	LBB5_17
; %bb.18:                               ;   in Loop: Header=BB5_16 Depth=2
	cmp	x9, x15
	b.eq	LBB5_15
; %bb.19:                               ;   in Loop: Header=BB5_16 Depth=2
	mov	x23, x3
	mov	x24, x2
	mov	x25, x7
LBB5_20:                                ;   Parent Loop BB5_13 Depth=1
                                        ;     Parent Loop BB5_16 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldr	s1, [x24], #4
	fmul	s1, s0, s1
	ldr	s2, [x25]
	fadd	s1, s2, s1
	str	s1, [x25], #4
	subs	x23, x23, #1
	b.ne	LBB5_20
	b	LBB5_15
LBB5_21:                                ;   in Loop: Header=BB5_13 Depth=1
	mov	x7, x19
LBB5_22:                                ;   Parent Loop BB5_13 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB5_23 Depth 3
	mul	x22, x6, x8
	ldr	s0, [x5, x22, lsl #2]
	mov	x22, x4
	mov	x23, x7
	mov	x24, x9
LBB5_23:                                ;   Parent Loop BB5_13 Depth=1
                                        ;     Parent Loop BB5_22 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldr	s1, [x22], #4
	fmul	s1, s0, s1
	ldr	s2, [x23]
	fadd	s1, s2, s1
	str	s1, [x23], #4
	subs	x24, x24, #1
	b.ne	LBB5_23
; %bb.24:                               ;   in Loop: Header=BB5_22 Depth=2
	add	x6, x6, #1
	add	x7, x7, x17
	cmp	x6, x10
	b.ne	LBB5_22
	b	LBB5_12
	.cfi_endproc
                                        ; -- End function
	.globl	_mm_kji                         ; -- Begin function mm_kji
	.p2align	2
_mm_kji:                                ; @mm_kji
	.cfi_startproc
; %bb.0:
	stp	x24, x23, [sp, #-64]!           ; 16-byte Folded Spill
	stp	x22, x21, [sp, #16]             ; 16-byte Folded Spill
	stp	x20, x19, [sp, #32]             ; 16-byte Folded Spill
	stp	x29, x30, [sp, #48]             ; 16-byte Folded Spill
	add	x29, sp, #48
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	.cfi_offset w21, -40
	.cfi_offset w22, -48
	.cfi_offset w23, -56
	.cfi_offset w24, -64
	mov	x20, x5
	mov	x21, x4
	mov	x19, x3
	mov	x22, x2
	mov	x23, x1
	mov	x24, x0
	smull	x8, w0, w1
	lsl	x1, x8, #2
	mov	x0, x5
	bl	_bzero
	cmp	w22, #1
	b.lt	LBB6_26
; %bb.1:
	cmp	w23, #1
	b.lt	LBB6_26
; %bb.2:
	cmp	w24, #1
	b.lt	LBB6_26
; %bb.3:
	mov	w8, w22
	mov	w10, w23
	mov	w9, w24
	cmp	w24, #15
	b.hi	LBB6_10
; %bb.4:
	mov	x11, #0                         ; =0x0
	lsl	x12, x10, #2
	lsl	x13, x8, #2
LBB6_5:                                 ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB6_6 Depth 2
                                        ;       Child Loop BB6_7 Depth 3
	mov	x14, #0                         ; =0x0
	mul	x15, x11, x10
	add	x15, x21, x15, lsl #2
	mov	x16, x20
LBB6_6:                                 ;   Parent Loop BB6_5 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB6_7 Depth 3
	ldr	s0, [x15, x14, lsl #2]
	mov	x17, x19
	mov	x0, x16
	mov	x1, x9
LBB6_7:                                 ;   Parent Loop BB6_5 Depth=1
                                        ;     Parent Loop BB6_6 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldr	s1, [x17]
	fmul	s1, s0, s1
	ldr	s2, [x0]
	fadd	s1, s2, s1
	str	s1, [x0]
	add	x0, x0, x12
	add	x17, x17, x13
	subs	x1, x1, #1
	b.ne	LBB6_7
; %bb.8:                                ;   in Loop: Header=BB6_6 Depth=2
	add	x14, x14, #1
	add	x16, x16, #4
	cmp	x14, x10
	b.ne	LBB6_6
; %bb.9:                                ;   in Loop: Header=BB6_5 Depth=1
	add	x11, x11, #1
	add	x19, x19, #4
	cmp	x11, x8
	b.ne	LBB6_5
	b	LBB6_26
LBB6_10:
	cmp	w23, #1
	b.ne	LBB6_15
; %bb.11:
	cmp	w22, #1
	b.ne	LBB6_15
; %bb.12:
	add	x11, x19, x9, lsl #2
	ldr	s0, [x21]
	cmp	x11, x20
	b.ls	LBB6_21
; %bb.13:
	add	x11, x10, x9
	add	x11, x20, x11, lsl #2
	sub	x11, x11, #4
	cmp	x11, x19
	b.ls	LBB6_21
; %bb.14:
	mov	x11, #0                         ; =0x0
	b	LBB6_24
LBB6_15:
	mov	x11, #0                         ; =0x0
	lsl	x12, x10, #2
	lsl	x13, x8, #2
LBB6_16:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB6_17 Depth 2
                                        ;       Child Loop BB6_18 Depth 3
	mov	x14, #0                         ; =0x0
	mul	x15, x11, x10
	add	x15, x21, x15, lsl #2
	mov	x16, x20
LBB6_17:                                ;   Parent Loop BB6_16 Depth=1
                                        ; =>  This Loop Header: Depth=2
                                        ;       Child Loop BB6_18 Depth 3
	ldr	s0, [x15, x14, lsl #2]
	mov	x17, x19
	mov	x0, x16
	mov	x1, x9
LBB6_18:                                ;   Parent Loop BB6_16 Depth=1
                                        ;     Parent Loop BB6_17 Depth=2
                                        ; =>    This Inner Loop Header: Depth=3
	ldr	s1, [x17]
	fmul	s1, s0, s1
	ldr	s2, [x0]
	fadd	s1, s2, s1
	str	s1, [x0]
	add	x0, x0, x12
	add	x17, x17, x13
	subs	x1, x1, #1
	b.ne	LBB6_18
; %bb.19:                               ;   in Loop: Header=BB6_17 Depth=2
	add	x14, x14, #1
	add	x16, x16, #4
	cmp	x14, x10
	b.ne	LBB6_17
; %bb.20:                               ;   in Loop: Header=BB6_16 Depth=1
	add	x11, x11, #1
	add	x19, x19, #4
	cmp	x11, x8
	b.ne	LBB6_16
	b	LBB6_26
LBB6_21:
	and	x11, x9, #0x7ffffff0
	add	x12, x20, #32
	add	x13, x19, #32
	mov	x14, x11
LBB6_22:                                ; =>This Inner Loop Header: Depth=1
	ldp	q1, q2, [x13, #-32]
	ldp	q3, q4, [x13], #64
	fmul.4s	v1, v1, v0[0]
	fmul.4s	v2, v2, v0[0]
	fmul.4s	v3, v3, v0[0]
	fmul.4s	v4, v4, v0[0]
	ldp	q5, q6, [x12, #-32]
	ldp	q7, q16, [x12]
	fadd.4s	v1, v5, v1
	fadd.4s	v2, v6, v2
	fadd.4s	v3, v7, v3
	fadd.4s	v4, v16, v4
	stp	q1, q2, [x12, #-32]
	stp	q3, q4, [x12], #64
	subs	x14, x14, #16
	b.ne	LBB6_22
; %bb.23:
	cmp	x11, x9
	b.eq	LBB6_26
LBB6_24:
	umull	x12, w11, w10
	add	x12, x20, x12, lsl #2
	lsl	x10, x10, #2
	umull	x13, w11, w8
	add	x13, x19, x13, lsl #2
	lsl	x8, x8, #2
	sub	x9, x9, x11
LBB6_25:                                ; =>This Inner Loop Header: Depth=1
	ldr	s1, [x13]
	fmul	s1, s0, s1
	ldr	s2, [x12]
	fadd	s1, s2, s1
	str	s1, [x12]
	add	x12, x12, x10
	add	x13, x13, x8
	subs	x9, x9, #1
	b.ne	LBB6_25
LBB6_26:
	mov	w0, #0                          ; =0x0
	ldp	x29, x30, [sp, #48]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #32]             ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #16]             ; 16-byte Folded Reload
	ldp	x24, x23, [sp], #64             ; 16-byte Folded Reload
	ret
	.cfi_endproc
                                        ; -- End function
	.globl	_mm_blocked                     ; -- Begin function mm_blocked
	.p2align	2
_mm_blocked:                            ; @mm_blocked
	.cfi_startproc
; %bb.0:
	mov	w0, #-1                         ; =0xffffffff
	ret
	.cfi_endproc
                                        ; -- End function
	.globl	_mm_neon                        ; -- Begin function mm_neon
	.p2align	2
_mm_neon:                               ; @mm_neon
	.cfi_startproc
; %bb.0:
	mov	w0, #-1                         ; =0xffffffff
	ret
	.cfi_endproc
                                        ; -- End function
	.globl	_mm_threaded                    ; -- Begin function mm_threaded
	.p2align	2
_mm_threaded:                           ; @mm_threaded
	.cfi_startproc
; %bb.0:
	mov	w0, #-1                         ; =0xffffffff
	ret
	.cfi_endproc
                                        ; -- End function
.subsections_via_symbols
