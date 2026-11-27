/*
 * Copyright (c) 2011 Apple Inc.  All Rights Reserved.
 * Modifications for ELF: Copyright (c) 2026 the Nashi project.
 *
 * @APPLE_LICENSE_HEADER_START@
 * 
 * This file contains Original Code and/or Modifications of Original Code
 * as defined in and that are subject to the Apple Public Source License
 * Version 2.0 (the 'License'). You may not use this file except in
 * compliance with the License. Please obtain a copy of the License at
 * http://www.opensource.apple.com/apsl/ and read it before using this
 * file.
 * 
 * The Original Code and all software distributed under the License are
 * distributed on an 'AS IS' basis, WITHOUT WARRANTY OF ANY KIND, EITHER
 * EXPRESS OR IMPLIED, AND APPLE HEREBY DISCLAIMS ALL SUCH WARRANTIES,
 * INCLUDING WITHOUT LIMITATION, ANY WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE, QUIET ENJOYMENT OR NON-INFRINGEMENT.
 * Please see the License for the specific language governing rights and
 * limitations under the License.
 * 
 * @APPLE_LICENSE_HEADER_END@
 */

/********************************************************************
 *
 *  objc-msg-arm64-elf.S - ARM64 code to support objc messaging, for ELF
 *
 *  This is runtime/Messengers.subproj/objc-msg-arm64.s rewritten for an
 *  ELF assembler (2026-11-26): the same instructions for the one
 *  configuration the ELF port builds (LP64, packed isa, MSB tagged
 *  pointers, cache mask in the high 16 bits beside a 48-bit bucket
 *  pointer, raw IMP ^ isa in the cache, no pointer authentication, no
 *  preoptimized caches), with named macro arguments, ELF relocations,
 *  symbol types and sizes, and DWARF call frame information where the
 *  original has compact unwind entries. The table of restartable ranges
 *  is left out: no Linux facility reads it (see objc-cache.mm).
 *
 ********************************************************************/

#if defined(__aarch64__) && defined(__ELF__)

#include <TargetConditionals.h>
#include "isa.h"
#include "objc-config.h"

#if !__LP64__ || !SUPPORT_PACKED_ISA || SUPPORT_INDEXED_ISA
#   error objc-msg-arm64-elf.S: unsupported isa configuration
#endif
#if !SUPPORT_TAGGED_POINTERS || !SUPPORT_MSB_TAGGED_POINTERS
#   error objc-msg-arm64-elf.S: unsupported tagged pointer configuration
#endif
#if CACHE_MASK_STORAGE != CACHE_MASK_STORAGE_HIGH_16_BIG_ADDRS
#   error objc-msg-arm64-elf.S: unsupported cache mask storage
#endif
#if CACHE_IMP_ENCODING != CACHE_IMP_ENCODING_ISA_XOR
#   error objc-msg-arm64-elf.S: unsupported cache IMP encoding
#endif
#if CONFIG_USE_PREOPT_CACHES || defined(SEL_HASH_SHIFT_XOR)
#   error objc-msg-arm64-elf.S: preoptimized caches are not supported
#endif
#if __has_feature(ptrauth_calls) || __has_feature(ptrauth_returns)
#   error objc-msg-arm64-elf.S: pointer authentication is not supported
#endif

/* objc_super parameter to sendSuper */
#define RECEIVER         0
#define CLASS            8

/* Selected field offsets in class structure */
#define SUPERCLASS       8
#define CACHE            16

/* Selected field offsets in method structure */
#define METHOD_NAME      0
#define METHOD_TYPES     8
#define METHOD_IMP       16

#define BUCKET_SIZE      16


/********************************************************************
 * ENTRY functionName
 * MSG_ENTRY functionName
 * STATIC_ENTRY functionName
 * END_ENTRY functionName
 ********************************************************************/

.macro ENTRY name
	.text
	.p2align 5
	.globl	\name
	.type	\name, %function
\name:
	.cfi_startproc
.endm

.macro MSG_ENTRY name
	.text
	.p2align 10
	.globl	\name
	.type	\name, %function
\name:
	.cfi_startproc
.endm

.macro STATIC_ENTRY name
	.text
	.p2align 5
	.globl	\name
	.hidden	\name
	.type	\name, %function
\name:
	.cfi_startproc
.endm

.macro END_ENTRY name
	.cfi_endproc
	.size	\name, .-\name
.endm


/********************************************************************
 * SAVE_REGS kind
 * RESTORE_REGS kind
 * Save and restore the parameter registers around a call into C.
 * The frame is described for the unwinder: an exception may pass
 * through the call (+initialize, a forwarding handler).
 ********************************************************************/

#define MSGSEND 100
#define METHOD_INVOKE 101

.macro SAVE_REGS kind
	stp	x29, x30, [sp, #-16]!
	.cfi_def_cfa_offset 16
	.cfi_offset 29, -16
	.cfi_offset 30, -8
	mov	x29, sp
	.cfi_def_cfa_register 29
	sub	sp, sp,  #(10*8 + 8*16)
	stp	q0, q1,  [sp, #(0*16)]
	stp	q2, q3,  [sp, #(2*16)]
	stp	q4, q5,  [sp, #(4*16)]
	stp	q6, q7,  [sp, #(6*16)]
	stp	x0, x1,  [sp, #(8*16+0*8)]
	stp	x2, x3,  [sp, #(8*16+2*8)]
	stp	x4, x5,  [sp, #(8*16+4*8)]
	stp	x6, x7,  [sp, #(8*16+6*8)]
.if \kind == MSGSEND
	stp	x8, x15, [sp, #(8*16+8*8)]
	mov	x16, x15 // stashed by CacheLookup, restore to x16
.elseif \kind == METHOD_INVOKE
	str	x8,      [sp, #(8*16+8*8)]
.else
	.error "Unknown kind."
.endif
.endm

.macro RESTORE_REGS kind
	ldp	q0, q1,  [sp, #(0*16)]
	ldp	q2, q3,  [sp, #(2*16)]
	ldp	q4, q5,  [sp, #(4*16)]
	ldp	q6, q7,  [sp, #(6*16)]
	ldp	x0, x1,  [sp, #(8*16+0*8)]
	ldp	x2, x3,  [sp, #(8*16+2*8)]
	ldp	x4, x5,  [sp, #(8*16+4*8)]
	ldp	x6, x7,  [sp, #(8*16+6*8)]
.if \kind == MSGSEND
	ldp	x8, x16, [sp, #(8*16+8*8)]
	orr	x16, x16, #2  // for the sake of instrumentations, remember it was the slowpath
.elseif \kind == METHOD_INVOKE
	ldr	x8,      [sp, #(8*16+8*8)]
.else
	.error "Unknown kind."
.endif
	mov	sp, x29
	.cfi_def_cfa_register 31
	ldp	x29, x30, [sp], #16
	.cfi_def_cfa_offset 0
	.cfi_restore 29
	.cfi_restore 30
.endm


/********************************************************************
 *
 * CacheLookup NORMAL|GETIMP|LOOKUP MissLabelDynamic
 *
 * Locate the implementation for a selector in a class method cache.
 *
 * Takes:
 *	 x1 = selector
 *	 x16 = class to be searched
 *
 * Kills:
 * 	 x9,x10,x11,x12,x13,x15,x17
 *
 * Untouched:
 * 	 x14
 *
 * On exit: (found) calls or returns IMP
 *                  with x16 = class, x17 = IMP
 *          (not found) jumps to MissLabelDynamic
 *                  with x15 = class
 *          When the miss label is _objc_msgSend_uncached or
 *          _objc_msgLookup_uncached, 0x2 will be set in x16
 *          to remember we took the slowpath.
 *
 ********************************************************************/

#define NORMAL 0
#define GETIMP 1
#define LOOKUP 2

// CacheHit: x17 = cached IMP ^ isa, x16 = isa
.macro CacheHit Mode
.if \Mode == NORMAL
	eor	x17, x17, x16			// decode imp
	br	x17				// call imp
.elseif \Mode == GETIMP
	mov	x0, x17
	cbz	x0, 9f				// don't decode a nil imp
	eor	x0, x0, x16			// decode imp
9:	ret					// return IMP
.elseif \Mode == LOOKUP
	eor	x17, x17, x16			// decode imp
	cmp	x16, x15
	cinc	x16, x16, ne			// x16 += 1 when x15 != x16 (for instrumentation ; fallback to the parent class)
	ret					// return imp via x17
.else
	.error "oops"
.endif
.endm

.macro CacheLookup Mode, MissLabelDynamic
	mov	x15, x16			// stash the original isa
	ldr	x10, [x16, #CACHE]		// x10 = mask|buckets
	lsr	x11, x10, #48			// x11 = mask
	and	x10, x10, #0xffffffffffff	// x10 = buckets
	cbz	x10, \MissLabelDynamic		// no cache at all: not a class yet
						// (_objc_elf_blocks_settle)
	and	w12, w1, w11			// x12 = _cmd & mask

	add	x13, x10, x12, LSL #4
						// x13 = buckets + ((_cmd & mask) << (1+PTRSHIFT))

						// do {
1:	ldp	x17, x9, [x13], #-BUCKET_SIZE	//     {imp, sel} = *bucket--
	cmp	x9, x1				//     if (sel != _cmd) {
	b.ne	3f				//         scan more
						//     } else {
2:	CacheHit \Mode				// hit:    call or return imp
						//     }
3:	cbz	x9, \MissLabelDynamic		//     if (sel == 0) goto Miss;
	cmp	x13, x10			// } while (bucket >= buckets)
	b.hs	1b

	// wrap-around:
	//   x10 = first bucket
	//   x11 = mask
	//   x12 = _cmd & mask
	add	x13, x10, w11, UXTW #4
						// x13 = buckets + (mask << 1+PTRSHIFT)
	add	x12, x10, x12, LSL #4
						// x12 = first probed bucket

						// do {
4:	ldp	x17, x9, [x13], #-BUCKET_SIZE	//     {imp, sel} = *bucket--
	cmp	x9, x1				//     if (sel == _cmd)
	b.eq	2b				//         goto hit
	cmp	x9, #0				// } while (sel != 0 &&
	ccmp	x13, x12, #0, ne		//     bucket > first_probed)
	b.hi	4b

	b	\MissLabelDynamic
.endm


/********************************************************************
 *
 * id objc_msgSend(id self, SEL _cmd, ...);
 * IMP objc_msgLookup(id self, SEL _cmd, ...);
 * 
 * objc_msgLookup ABI:
 * IMP returned in x17
 * x16 reserved for our use but not used
 *
 ********************************************************************/

	.data
	.p2align 3
	.globl	objc_debug_taggedpointer_ext_classes
	.type	objc_debug_taggedpointer_ext_classes, %object
objc_debug_taggedpointer_ext_classes:
	.fill	256, 8, 0
	.size	objc_debug_taggedpointer_ext_classes, 256*8
	// The extended classes lie right before the basic ones: GetTaggedClass
	// indexes them with a negative offset from here.
	.globl	objc_debug_taggedpointer_classes
	.type	objc_debug_taggedpointer_classes, %object
objc_debug_taggedpointer_classes:
.Lobjc_debug_taggedpointer_classes:
	.fill	16, 8, 0
	.size	objc_debug_taggedpointer_classes, 16*8

// Look up the class for a tagged pointer in x0, placing it in x16.
.macro GetTaggedClass
	and	x10, x0, #0x7		// x10 = small tag
	asr	x11, x0, #55		// x11 = large tag with 1s filling the top (because bit 63 is 1 on a tagged pointer)
	cmp	x10, #7		// tag == 7?
	csel	x12, x11, x10, eq	// x12 = index in tagged pointer classes array, negative for extended tags.
				// The extended tag array is placed immediately before the basic tag array
				// so this looks into the right place either way. The sign extension done
				// by the asr instruction produces the value extended_tag - 256, which produces
				// the correct index in the extended tagged pointer classes array.

	// x16 = objc_debug_taggedpointer_classes[x12]
	adrp	x10, .Lobjc_debug_taggedpointer_classes
	add	x10, x10, :lo12:.Lobjc_debug_taggedpointer_classes
	ldr	x16, [x10, x12, LSL #3]
.endm

	MSG_ENTRY objc_msgSend

	cmp	x0, #0			// nil check and tagged pointer check
	b.le	.LNilOrTagged		//  (MSB tagged pointer looks negative)
	ldr	x14, [x0]		// x14 = raw isa
	and	x16, x14, #ISA_MASK	// x16 = class
.LGetIsaDone:
	// calls imp or objc_msgSend_uncached
	CacheLookup NORMAL, _objc_msgSend_uncached

.LNilOrTagged:
	b.eq	.LReturnZero		// nil check
	GetTaggedClass
	b	.LGetIsaDone

.LReturnZero:
	// x0 is already zero
	mov	x1, #0
	movi	d0, #0
	movi	d1, #0
	movi	d2, #0
	movi	d3, #0
	ret

	END_ENTRY objc_msgSend


	ENTRY objc_msgLookup
	cmp	x0, #0			// nil check and tagged pointer check
	b.le	.LLookup_NilOrTagged	//  (MSB tagged pointer looks negative)
	ldr	x13, [x0]		// x13 = isa
	and	x16, x13, #ISA_MASK	// x16 = class
.LLookup_GetIsaDone:
	// returns imp
	CacheLookup LOOKUP, _objc_msgLookup_uncached

.LLookup_NilOrTagged:
	b.eq	.LLookup_Nil	// nil check
	GetTaggedClass
	b	.LLookup_GetIsaDone

.LLookup_Nil:
	adr	x17, _objc_msgNil
	ret

	END_ENTRY objc_msgLookup


	STATIC_ENTRY _objc_msgNil

	// x0 is already zero
	mov	x1, #0
	movi	d0, #0
	movi	d1, #0
	movi	d2, #0
	movi	d3, #0
	ret
	
	END_ENTRY _objc_msgNil

	STATIC_ENTRY _objc_returnNil
	mov	x0, #0
	b	_objc_msgNil
	END_ENTRY _objc_returnNil


	ENTRY objc_msgSendSuper

	ldp	x0, x16, [x0]		// x0 = real receiver, x16 = class
	b	.L_objc_msgSendSuper2_body

	END_ENTRY objc_msgSendSuper

	// no _objc_msgLookupSuper

	ENTRY objc_msgSendSuper2

	ldp	x0, x16, [x0]		// x0 = real receiver, x16 = class
	ldr	x16, [x16, #SUPERCLASS]	// x16 = class->superclass
.L_objc_msgSendSuper2_body:
	CacheLookup NORMAL, _objc_msgSend_uncached

	END_ENTRY objc_msgSendSuper2

	
	ENTRY objc_msgLookupSuper2

	ldp	x0, x16, [x0]		// x0 = real receiver, x16 = class
	ldr	x16, [x16, #SUPERCLASS]	// x16 = class->superclass
	CacheLookup LOOKUP, _objc_msgLookup_uncached

	END_ENTRY objc_msgLookupSuper2


.macro MethodTableLookup
	
	SAVE_REGS MSGSEND

	// lookUpImpOrForward(obj, sel, cls, LOOKUP_INITIALIZE | LOOKUP_RESOLVER)
	// receiver and selector already in x0 and x1
	mov	x2, x16
	mov	x3, #3
	bl	lookUpImpOrForward

	// IMP in x0
	mov	x17, x0

	RESTORE_REGS MSGSEND

.endm

	STATIC_ENTRY _objc_msgSend_uncached

	// THIS IS NOT A CALLABLE C FUNCTION
	// Out-of-band x16 is the class to search
	
	MethodTableLookup
	br	x17

	END_ENTRY _objc_msgSend_uncached


	STATIC_ENTRY _objc_msgLookup_uncached

	// THIS IS NOT A CALLABLE C FUNCTION
	// Out-of-band x16 is the class to search
	
	MethodTableLookup
	ret

	END_ENTRY _objc_msgLookup_uncached


	STATIC_ENTRY cache_getImp

	// x0 is already the class: no isa to decode
	mov	x16, x0
	CacheLookup GETIMP, .LGetImpMissDynamic

.LGetImpMissDynamic:
	mov	x0, #0
	ret

	END_ENTRY cache_getImp


/********************************************************************
*
* id _objc_msgForward(id self, SEL _cmd,...);
*
* _objc_msgForward is the externally-callable
*   function returned by things like method_getImplementation().
* _objc_msgForward_impcache is the function pointer actually stored in
*   method caches.
*
********************************************************************/

	STATIC_ENTRY _objc_msgForward_impcache

	// No stret specialization.
	b	_objc_msgForward

	END_ENTRY _objc_msgForward_impcache

	
	ENTRY _objc_msgForward

	adrp	x17, :got:_objc_forward_handler
	ldr	x17, [x17, :got_lo12:_objc_forward_handler]
	ldr	x16, [x17]
	br	x16
	
	END_ENTRY _objc_msgForward
	
	
	ENTRY objc_msgSend_noarg
	b	objc_msgSend
	END_ENTRY objc_msgSend_noarg

	ENTRY objc_msgSend_debug
	b	objc_msgSend
	END_ENTRY objc_msgSend_debug

	ENTRY objc_msgSendSuper2_debug
	b	objc_msgSendSuper2
	END_ENTRY objc_msgSendSuper2_debug

	
	ENTRY method_invoke

	// See if this is a small method.
	tbnz	x1, #0, .L_method_invoke_small

	// We can directly load the IMP from big methods.
	// x1 is method triplet instead of SEL
	and	x1, x1, ~0x3
	add	x16, x1, #METHOD_IMP
	ldr	x17, [x16]
	ldr	x1, [x1, #METHOD_NAME]
	br	x17

.L_method_invoke_small:
	// Small methods require a call to handle swizzling.
	SAVE_REGS METHOD_INVOKE
	mov	x0, x1
	bl	_method_getImplementationAndName
	// ARM64 ABI: {IMP, SEL} is returned in x0, x1
	mov	x17, x0
	mov	x16, x1
	RESTORE_REGS METHOD_INVOKE
	mov	x1, x16
	br	x17

	END_ENTRY method_invoke

	.section .note.GNU-stack,"",%progbits

#endif
