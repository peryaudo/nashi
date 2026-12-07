/*
 * Copyright (c) 1999-2007 Apple Inc.  All Rights Reserved.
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
 *  objc-msg-x86_64-elf.S - x86-64 code to support objc messaging, for ELF
 *
 *  This is runtime/Messengers.subproj/objc-msg-x86_64.s rewritten for
 *  an ELF assembler (2026-12-06), with what objc-msg-simulator-x86_64.s
 *  has for the configuration of the x86_64 iOS simulator, the one the
 *  ELF port builds on x86_64: raw isa (no packed isa), MSB tagged
 *  pointers with the tag in bits 60 to 63 and the extended tag in bits
 *  52 to 59, the cache mask stored apart from the bucket pointer with
 *  an end marker, IMP ^ isa in the cache, no preoptimized caches. The
 *  same instructions, and one more compare in the cache lookup: a class
 *  without any cache (zeroed memory, see elf/README.md, "Blocks") goes
 *  to the lookup in C instead of being read as a cache at address 0.
 *  MethodTableLookup sets the forwarding flag as objc-msg-x86_64.s does
 *  (equal for a struct return only), not as the simulator file does, and
 *  a lookup that finds a struct-return method in the cache sets it equal
 *  too, as the uncached lookup does.
 *  Named macro arguments and labels, ELF symbol types, sizes and
 *  visibility, references through the GOT and the PLT where the symbol
 *  may be preempted, and DWARF call frame information where the
 *  original has compact unwind entries. The table of restartable
 *  ranges is left out: no Linux facility reads it (see objc-cache.mm).
 *
 ********************************************************************/

#if defined(__x86_64__) && defined(__ELF__)

#include <TargetConditionals.h>
#include "objc-config.h"

#if !__LP64__ || SUPPORT_PACKED_ISA || SUPPORT_INDEXED_ISA
#   error objc-msg-x86_64-elf.S: unsupported isa configuration
#endif
#if !SUPPORT_TAGGED_POINTERS || !SUPPORT_MSB_TAGGED_POINTERS
#   error objc-msg-x86_64-elf.S: unsupported tagged pointer configuration
#endif
#if CACHE_MASK_STORAGE != CACHE_MASK_STORAGE_OUTLINED
#   error objc-msg-x86_64-elf.S: unsupported cache mask storage
#endif
#if CACHE_IMP_ENCODING != CACHE_IMP_ENCODING_ISA_XOR
#   error objc-msg-x86_64-elf.S: unsupported cache IMP encoding
#endif
#if CONFIG_USE_PREOPT_CACHES
#   error objc-msg-x86_64-elf.S: preoptimized caches are not supported
#endif
#if !SUPPORT_STRET || !SUPPORT_FIXUP
#   error objc-msg-x86_64-elf.S: the x86_64 runtime has struct returns and fixup
#endif


/********************************************************************
 * Macro parameters
 ********************************************************************/

#define NORMAL 0
#define FPRET 1
#define FP2RET 2
#define STRET 3

#define CALL 100
#define GETIMP 101
#define LOOKUP 102

#define MSGSEND 200
#define METHOD_INVOKE 201
#define METHOD_INVOKE_STRET 202


/********************************************************************
 * Structure definitions.
 ********************************************************************/

// objc_super parameter to sendSuper
#define receiver 	0
#define class 		8

// Selected field offsets in class structure
#define superclass	8
#define cache_buckets	16
#define cache_mask	24

// Method descriptor
#define method_name 	0
#define method_imp 	16

// Method cache
#define cached_sel 	0
#define cached_imp 	8


/********************************************************************
 * ENTRY functionName
 * STATIC_ENTRY functionName
 * END_ENTRY functionName
 ********************************************************************/

.macro ENTRY name
	.text
	.globl	\name
	.type	\name, @function
	.p2align 6, 0x90
\name:
	.cfi_startproc
.endm

.macro STATIC_ENTRY name
	.text
	.globl	\name
	.hidden	\name
	.type	\name, @function
	.p2align 2, 0x90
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
 * Create a stack frame and save all argument registers in preparation
 * for a function call, and restore them and pop the frame. The frame
 * is described for the unwinder: an exception may pass through the
 * call (+initialize, a forwarding handler).
 ********************************************************************/

.macro SAVE_REGS kind

.if \kind != MSGSEND && \kind != METHOD_INVOKE && \kind != METHOD_INVOKE_STRET
	.error "Unknown kind."
.endif
	push	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	mov	%rsp, %rbp
	.cfi_def_cfa_register %rbp

	sub	$0x80, %rsp

	movdqa	%xmm0, -0x80(%rbp)
	push	%rax			// might be xmm parameter count
	movdqa	%xmm1, -0x70(%rbp)
	push	%rdi
	movdqa	%xmm2, -0x60(%rbp)
.if \kind == MSGSEND || \kind == METHOD_INVOKE_STRET
	push	%rsi
.endif
	movdqa	%xmm3, -0x50(%rbp)
.if \kind == MSGSEND || \kind == METHOD_INVOKE
	push	%rdx
.endif
	movdqa	%xmm4, -0x40(%rbp)
	push	%rcx
	movdqa	%xmm5, -0x30(%rbp)
	push	%r8
	movdqa	%xmm6, -0x20(%rbp)
	push	%r9
	movdqa	%xmm7, -0x10(%rbp)
.if \kind == MSGSEND
	push	%r10
.endif

.endm


.macro RESTORE_REGS kind

.if \kind == MSGSEND
	pop	%r10
	orq	$2, %r10 // for the sake of instrumentations, remember it was the slowpath
.endif
	movdqa	-0x80(%rbp), %xmm0
	pop	%r9
	movdqa	-0x70(%rbp), %xmm1
	pop	%r8
	movdqa	-0x60(%rbp), %xmm2
	pop	%rcx
	movdqa	-0x50(%rbp), %xmm3
.if \kind == MSGSEND || \kind == METHOD_INVOKE
	pop	%rdx
.endif
	movdqa	-0x40(%rbp), %xmm4
.if \kind == MSGSEND || \kind == METHOD_INVOKE_STRET
	pop	%rsi
.endif
	movdqa	-0x30(%rbp), %xmm5
	pop	%rdi
	movdqa	-0x20(%rbp), %xmm6
	pop	%rax
	movdqa	-0x10(%rbp), %xmm7
	leave
	.cfi_def_cfa %rsp, 8
	.cfi_same_value %rbp

.endm


/////////////////////////////////////////////////////////////////////
//
// CacheLookup	return-type, caller, miss
//
// Locate the implementation for a class in a selector's method cache.
//
// Takes:
//	  mode = NORMAL, FPRET, FP2RET, STRET
//	  caller = CALL, LOOKUP, GETIMP
//	  rdi or rsi (STRET) = receiver
//	  rsi or rdx (STRET) = selector
//	  r10 = class to search
//
// On exit: r10 clobbered
//	    (found) calls or returns IMP in r11, eq/ne set for forwarding
//	    (not found) jumps to miss, class still in r10
//
/////////////////////////////////////////////////////////////////////

.macro CacheHit mode, caller

	// r11 = found bucket

.if \caller == GETIMP
	movq	cached_imp(%r11), %rax	// return imp
	cmpq	$0, %rax
	jz	9f			// don't xor a nil imp
	xorq	%r10, %rax		// xor the isa with the imp
9:	ret

.elseif \caller == CALL
	movq	cached_imp(%r11), %r11	// load imp
	xorq	%r10, %r11		// xor imp and isa
.if \mode != STRET
	// ne already set for forwarding by `xor`
.else
	cmp	%r11, %r11		// set eq for stret forwarding
.endif
	jmp	*%r11			// call imp

.elseif \caller == LOOKUP
	movq	cached_imp(%r11), %r11
	xorq	%r10, %r11		// return imp ^ isa
.if \mode == STRET
	cmp	%r11, %r11		// set eq for stret forwarding
.endif
	ret

.else
	.error "oops"
.endif

.endm


.macro CompareSel mode
.if \mode != STRET
	cmpq	cached_sel(%r11), %rsi	// if (bucket->sel != _cmd)
.else
	cmpq	cached_sel(%r11), %rdx	// if (bucket->sel != _cmd)
.endif
.endm


.macro CacheLookup mode, caller, miss
	cmpq	$0, cache_buckets(%r10)	// no cache at all: not a class yet
	je	\miss			// (_objc_elf_blocks_settle)
.if \mode != STRET
	movq	%rsi, %r11		// r11 = _cmd
.else
	movq	%rdx, %r11		// r11 = _cmd
.endif
	andl	cache_mask(%r10), %r11d	// r11 = _cmd & class->cache.mask
	shlq	$4, %r11		// r11 = offset = (_cmd & mask)<<4
	addq	cache_buckets(%r10), %r11	// r11 = class->cache.buckets + offset

	CompareSel \mode
	jne 	1f			//     scan more
	CacheHit \mode, \caller		// call or return imp

1:
	// loop
	cmpq	$1, cached_sel(%r11)
	jbe	3f			// if (bucket->sel <= 1) wrap or miss

	addq	$16, %r11		// bucket++
2:
	CompareSel \mode
	jne 	1b			//     scan more
	CacheHit \mode, \caller		// call or return imp

3:
	// wrap or miss
	jb	\miss			// if (bucket->sel < 1) cache miss
	// wrap
	movq	cached_imp(%r11), %r11	// bucket->imp is really first bucket
	jmp 	2f

	// Clone scanning loop to miss instead of hang when cache is corrupt.
	// The slow path may detect any corruption and halt later.

1:
	// loop
	cmpq	$1, cached_sel(%r11)
	jbe	3f			// if (bucket->sel <= 1) wrap or miss

	addq	$16, %r11		// bucket++
2:
	CompareSel \mode
	jne 	1b			//     scan more
	CacheHit \mode, \caller		// call or return imp

3:
	// double wrap or miss
	jmp	\miss

.endm


/////////////////////////////////////////////////////////////////////
//
// MethodTableLookup NORMAL|FPRET|FP2RET|STRET
//
// Takes:	rdi or rsi (STRET) = receiver
//		rsi or rdx (STRET) = selector to search for
// 		r10 = class to search
//
// On exit: imp in %r11, eq/ne set for forwarding
//
/////////////////////////////////////////////////////////////////////

.macro MethodTableLookup mode

	SAVE_REGS MSGSEND

	// lookUpImpOrForward(obj, sel, cls, <flags>)
.if \mode == STRET
	movq	%rsi, %rdi
	movq	%rdx, %rsi
.else
	// receiver already in rdi
	// selector already in rsi
.endif
	movq	%r10, %rdx
.if \mode == FPRET
	// flags are LOOKUP_INITIALIZE | LOOKUP_RESOLVER | LOOKUP_FPRET
	movl	$((1 << 0) | (1 << 1) | (1 << 4)), %ecx
.elseif \mode == FP2RET
	// flags are LOOKUP_INITIALIZE | LOOKUP_RESOLVER | LOOKUP_FP2RET
	movl	$((1 << 0) | (1 << 1) | (1 << 5)), %ecx
.else
	// flags are LOOKUP_INITIALIZE | LOOKUP_RESOLVER
	movl	$((1 << 0) | (1 << 1)), %ecx
.endif
	call	lookUpImpOrForward@PLT

	// IMP is now in %rax
	movq	%rax, %r11

	RESTORE_REGS MSGSEND

.if \mode == STRET
	cmp	%r11, %r11		// set eq for stret forwarding
.else
	test	%r11, %r11		// set ne for nonstret forwarding
.endif

.endm


/////////////////////////////////////////////////////////////////////
//
// GetIsaCheckNil return-type, nil_or_tagged
// GetIsaSupport return-type, nil, isa_done
// NilTestReturnZero return-type
// NilTestReturnIMP return-type
//
// Sets r10 = obj->isa.
// Looks up the real class if receiver is a tagged pointer object.
// Returns zero or a zero-returning IMP if obj is nil.
//
// Takes:	mode = NORMAL or FPRET or FP2RET or STRET
//		rdi or rsi (STRET) = receiver
//
// On exit from GetIsaCheckNil:
//		r10 = receiver->isa
//		r11 is clobbered
//
/////////////////////////////////////////////////////////////////////

.macro ZeroReturn
	xorl	%eax, %eax
	xorl	%edx, %edx
	xorps	%xmm0, %xmm0
	xorps	%xmm1, %xmm1
.endm

.macro ZeroReturnFPRET
	fldz
	ZeroReturn
.endm

.macro ZeroReturnFP2RET
	fldz
	fldz
	ZeroReturn
.endm

.macro ZeroReturnSTRET
	// rax gets the struct-return address as passed in rdi
	movq	%rdi, %rax
.endm

	STATIC_ENTRY _objc_msgNil
	ZeroReturn
	ret
	END_ENTRY _objc_msgNil

	STATIC_ENTRY _objc_msgNil_fpret
	ZeroReturnFPRET
	ret
	END_ENTRY _objc_msgNil_fpret

	STATIC_ENTRY _objc_msgNil_fp2ret
	ZeroReturnFP2RET
	ret
	END_ENTRY _objc_msgNil_fp2ret

	STATIC_ENTRY _objc_msgNil_stret
	ZeroReturnSTRET
	ret
	END_ENTRY _objc_msgNil_stret


.macro GetIsaCheckNil mode, nil_or_tagged
.if \mode != STRET
	testq	%rdi, %rdi
.else
	testq	%rsi, %rsi
.endif
	jle	\nil_or_tagged		// MSB tagged pointer looks negative

.if \mode != STRET
	movq	(%rdi), %r10		// r10 = isa
.else
	movq	(%rsi), %r10		// r10 = isa
.endif
.endm


.macro GetIsaSupport mode, nil, isa_done
	jz	\nil			// flags set by GetIsaCheckNil
.if \mode != STRET
	movq	%rdi, %r11
.else
	movq	%rsi, %r11
.endif
	// basic tagged
	shrq	$60, %r11
	leaq	.Lobjc_debug_taggedpointer_classes(%rip), %r10
	movq	(%r10, %r11, 8), %r10	// read isa from table
	movq	"OBJC_CLASS_$___NSUnrecognizedTaggedPointer"@GOTPCREL(%rip), %r11
	cmp	%r10, %r11
	jne	\isa_done
	// ext tagged
.if \mode != STRET
	movq	%rdi, %r11
.else
	movq	%rsi, %r11
.endif
	shrq	$52, %r11
	andl	$0xff, %r11d
	leaq	.Lobjc_debug_taggedpointer_ext_classes(%rip), %r10
	movq	(%r10, %r11, 8), %r10	// read isa from table
	jmp	\isa_done
.endm


.macro NilTestReturnZero mode
.if \mode == NORMAL
	ZeroReturn
.elseif \mode == FPRET
	ZeroReturnFPRET
.elseif \mode == FP2RET
	ZeroReturnFP2RET
.elseif \mode == STRET
	ZeroReturnSTRET
.else
	.error "oops"
.endif
	ret
.endm


.macro NilTestReturnIMP mode
.if \mode == NORMAL
	leaq	_objc_msgNil(%rip), %r11
.elseif \mode == FPRET
	leaq	_objc_msgNil_fpret(%rip), %r11
.elseif \mode == FP2RET
	leaq	_objc_msgNil_fp2ret(%rip), %r11
.elseif \mode == STRET
	leaq	_objc_msgNil_stret(%rip), %r11
.else
	.error "oops"
.endif
	ret
.endm


/********************************************************************
 * MsgSend name, mode, uncached
 * MsgLookup name, mode, uncached
 * The body of objc_msgSend and objc_msgLookup in each return form:
 * the receiver's class, the cache, the tagged pointer tables, nil.
 ********************************************************************/

.macro MsgSend name, mode, uncached
	ENTRY \name

	GetIsaCheckNil \mode, .L\name\()_nil_or_tagged	// r10 = self->isa, or return zero
.L\name\()_isa_done:
	CacheLookup \mode, CALL, .L\name\()_miss	// calls IMP on success

	.p2align 3
.L\name\()_nil_or_tagged:
	GetIsaSupport \mode, .L\name\()_nil, .L\name\()_isa_done
.L\name\()_nil:
	NilTestReturnZero \mode

// cache miss: go search the method lists
.L\name\()_miss:
	// isa still in r10
	jmp	\uncached

	END_ENTRY \name
.endm

.macro MsgLookup name, mode, uncached
	ENTRY \name

	GetIsaCheckNil \mode, .L\name\()_nil_or_tagged	// r10 = self->isa, or return zero IMP
.L\name\()_isa_done:
	CacheLookup \mode, LOOKUP, .L\name\()_miss	// returns IMP on success

	.p2align 3
.L\name\()_nil_or_tagged:
	GetIsaSupport \mode, .L\name\()_nil, .L\name\()_isa_done
.L\name\()_nil:
	NilTestReturnIMP \mode

// cache miss: go search the method lists
.L\name\()_miss:
	// isa still in r10
	jmp	\uncached

	END_ENTRY \name
.endm

/********************************************************************
 * MsgSendSuper name, mode, caller, super2, uncached
 * The body of objc_msgSendSuper, objc_msgSendSuper2 and
 * objc_msgLookupSuper2: objc_super in rdi, or in rsi for a struct return.
 ********************************************************************/

.macro MsgSendSuper name, mode, caller, super2, uncached
	ENTRY \name

.if \mode != STRET
	movq	class(%rdi), %r10	// cls = objc_super->class
	movq	receiver(%rdi), %rdi	// load real receiver
.else
	movq	class(%rsi), %r10	// cls = objc_super->class
	movq	receiver(%rsi), %rsi	// load real receiver
.endif
.if \super2
	movq	superclass(%r10), %r10	// cls = class->superclass
.endif
	CacheLookup \mode, \caller, .L\name\()_miss	// calls or returns IMP on success

// cache miss: go search the method lists
.L\name\()_miss:
	// class still in r10
	jmp	\uncached

	END_ENTRY \name
.endm

/********************************************************************
 * Fixup name, target, selreg
 * The fixup entry (never called: fixup messaging is not supported) and
 * the fixed-up entry that loads _cmd from the message_ref.
 ********************************************************************/

.macro Fixup name, target, selreg
	ENTRY \name\()_fixup
	int3
	END_ENTRY \name\()_fixup

	STATIC_ENTRY \name\()_fixedup
	// Load _cmd from the message_ref
	movq	8(\selreg), \selreg
	jmp	\target
	END_ENTRY \name\()_fixedup
.endm


/********************************************************************
 * IMP cache_getImp(Class cls, SEL sel)
 *
 * On entry:	rdi = class whose cache is to be searched
 *		rsi = selector to search for
 *
 * If found, returns method implementation.
 * If not found, returns NULL.
 ********************************************************************/

	STATIC_ENTRY cache_getImp

// do lookup
	movq	%rdi, %r10		// move class to r10 for CacheLookup
	CacheLookup NORMAL, GETIMP, .Lcache_getImp_miss	// returns IMP on success

.Lcache_getImp_miss:
// cache miss, return nil
	xorl	%eax, %eax
	ret

	END_ENTRY cache_getImp


/********************************************************************
 *
 * id objc_msgSend(id self, SEL	_cmd,...);
 * IMP objc_msgLookup(id self, SEL _cmd, ...);
 *
 * objc_msgLookup ABI:
 * IMP returned in r11
 * Forwarding returned in Z flag
 * r10 reserved for our use but not used
 *
 ********************************************************************/

	.data
	.p2align 3
	.globl	objc_debug_taggedpointer_classes
	.type	objc_debug_taggedpointer_classes, @object
objc_debug_taggedpointer_classes:
.Lobjc_debug_taggedpointer_classes:
	.fill	16, 8, 0
	.size	objc_debug_taggedpointer_classes, 16*8
	.globl	objc_debug_taggedpointer_ext_classes
	.type	objc_debug_taggedpointer_ext_classes, @object
objc_debug_taggedpointer_ext_classes:
.Lobjc_debug_taggedpointer_ext_classes:
	.fill	256, 8, 0
	.size	objc_debug_taggedpointer_ext_classes, 256*8

	MsgSend objc_msgSend, NORMAL, _objc_msgSend_uncached
	MsgLookup objc_msgLookup, NORMAL, _objc_msgLookup_uncached
	Fixup objc_msgSend, objc_msgSend, %rsi


/********************************************************************
 *
 * id objc_msgSendSuper(struct objc_super *super, SEL _cmd,...);
 * id objc_msgSendSuper2(struct objc_super *super, SEL _cmd,...);
 * IMP objc_msgLookupSuper2(struct objc_super *super, SEL _cmd,...);
 *
 * struct objc_super {
 *		id	receiver;
 *		Class	class;
 * };
 *
 * objc_super->class of the Super2 forms is a subclass of the class
 * to search.
 ********************************************************************/

	MsgSendSuper objc_msgSendSuper, NORMAL, CALL, 0, _objc_msgSend_uncached
	MsgSendSuper objc_msgSendSuper2, NORMAL, CALL, 1, _objc_msgSend_uncached
	MsgSendSuper objc_msgLookupSuper2, NORMAL, LOOKUP, 1, _objc_msgLookup_uncached
	Fixup objc_msgSendSuper2, objc_msgSendSuper2, %rsi


/********************************************************************
 *
 * double objc_msgSend_fpret(id self, SEL _cmd,...);
 * Used for `long double` return only. `float` and `double` use objc_msgSend.
 *
 ********************************************************************/

	MsgSend objc_msgSend_fpret, FPRET, _objc_msgSend_fpret_uncached
	MsgLookup objc_msgLookup_fpret, FPRET, _objc_msgLookup_fpret_uncached
	Fixup objc_msgSend_fpret, objc_msgSend_fpret, %rsi


/********************************************************************
 *
 * double objc_msgSend_fp2ret(id self, SEL _cmd,...);
 * Used for `complex long double` return only.
 *
 ********************************************************************/

	MsgSend objc_msgSend_fp2ret, FP2RET, _objc_msgSend_fp2ret_uncached
	MsgLookup objc_msgLookup_fp2ret, FP2RET, _objc_msgLookup_fp2ret_uncached
	Fixup objc_msgSend_fp2ret, objc_msgSend_fp2ret, %rsi


/********************************************************************
 *
 * void	objc_msgSend_stret(void *st_addr, id self, SEL _cmd, ...);
 *
 * objc_msgSend_stret is the struct-return form of msgSend.
 * The ABI calls for rdi to be used as the address of the structure
 * being returned, with the parameters in the succeeding locations.
 *
 * On entry:	rdi is the address where the structure is returned,
 *		rsi is the message receiver,
 *		rdx is the selector
 ********************************************************************/

	MsgSend objc_msgSend_stret, STRET, _objc_msgSend_stret_uncached
	MsgLookup objc_msgLookup_stret, STRET, _objc_msgLookup_stret_uncached
	Fixup objc_msgSend_stret, objc_msgSend_stret, %rdx


/********************************************************************
 *
 * void objc_msgSendSuper_stret(void *st_addr, struct objc_super *super, SEL _cmd, ...);
 * void objc_msgSendSuper2_stret(void *st_addr, struct objc_super *super, SEL _cmd, ...);
 * IMP objc_msgLookupSuper2_stret(void *st_addr, struct objc_super *super, SEL _cmd, ...);
 *
 * On entry:	rdi is the address where the structure is returned,
 *		rsi is the address of the objc_super structure,
 *		rdx is the selector
 *
 ********************************************************************/

	MsgSendSuper objc_msgSendSuper_stret, STRET, CALL, 0, _objc_msgSend_stret_uncached
	MsgSendSuper objc_msgSendSuper2_stret, STRET, CALL, 1, _objc_msgSend_stret_uncached
	MsgSendSuper objc_msgLookupSuper2_stret, STRET, LOOKUP, 1, _objc_msgLookup_stret_uncached
	Fixup objc_msgSendSuper2_stret, objc_msgSendSuper2_stret, %rdx


/********************************************************************
 *
 * _objc_msgSend_uncached and the other forms
 * _objc_msgLookup_uncached and the other forms
 * The uncached method lookup.
 *
 * THESE ARE NOT CALLABLE C FUNCTIONS
 * Out-of-band r10 is the searched class
 *
 ********************************************************************/

.macro Uncached name, mode, caller
	STATIC_ENTRY \name

	// r10 is already the class to search
	MethodTableLookup \mode		// r11 = IMP
.if \caller == CALL
	jmp	*%r11			// goto *imp
.else
	ret
.endif

	END_ENTRY \name
.endm

	Uncached _objc_msgSend_uncached, NORMAL, CALL
	Uncached _objc_msgSend_stret_uncached, STRET, CALL
	Uncached _objc_msgSend_fpret_uncached, FPRET, CALL
	Uncached _objc_msgSend_fp2ret_uncached, FP2RET, CALL
	Uncached _objc_msgLookup_uncached, NORMAL, LOOKUP
	Uncached _objc_msgLookup_stret_uncached, STRET, LOOKUP
	Uncached _objc_msgLookup_fpret_uncached, FPRET, LOOKUP
	Uncached _objc_msgLookup_fp2ret_uncached, FP2RET, LOOKUP


/********************************************************************
*
* id _objc_msgForward(id self, SEL _cmd,...);
*
* _objc_msgForward and _objc_msgForward_stret are the externally-callable
*   functions returned by things like method_getImplementation().
* _objc_msgForward_impcache is the function pointer actually stored in
*   method caches.
*
********************************************************************/

	STATIC_ENTRY _objc_msgForward_impcache
	// Method cache version

	// THIS IS NOT A CALLABLE C FUNCTION
	// Out-of-band condition register is EQ for stret, NE otherwise.

	je	.L_objc_msgForward_stret
	jmp	.L_objc_msgForward

	END_ENTRY _objc_msgForward_impcache


	ENTRY _objc_msgForward
.L_objc_msgForward:
	// Non-stret version

	movq	_objc_forward_handler@GOTPCREL(%rip), %r11
	movq	(%r11), %r11
	jmp	*%r11

	END_ENTRY _objc_msgForward


	ENTRY _objc_msgForward_stret
.L_objc_msgForward_stret:
	// Struct-return version

	movq	_objc_forward_stret_handler@GOTPCREL(%rip), %r11
	movq	(%r11), %r11
	jmp	*%r11

	END_ENTRY _objc_msgForward_stret


.macro Alias name, target
	ENTRY \name
	jmp	\target
	END_ENTRY \name
.endm

	Alias objc_msgSend_debug, objc_msgSend
	Alias objc_msgSendSuper2_debug, objc_msgSendSuper2
	Alias objc_msgSend_stret_debug, objc_msgSend_stret
	Alias objc_msgSendSuper2_stret_debug, objc_msgSendSuper2_stret
	Alias objc_msgSend_fpret_debug, objc_msgSend_fpret
	Alias objc_msgSend_fp2ret_debug, objc_msgSend_fp2ret
	Alias objc_msgSend_noarg, objc_msgSend


/********************************************************************
 * method_invoke(id self, Method m, ...)
 * method_invoke_stret(void *st_addr, id self, Method m, ...)
 ********************************************************************/

.macro MethodInvoke name, kind, mreg, mregb
	ENTRY \name

	// See if this is a small method.
	testb	$1, \mregb
	jnz	.L\name\()_small

	// We can directly load the IMP from big methods.
	movq	method_imp(\mreg), %r11
	movq	method_name(\mreg), \mreg
	jmp	*%r11

.L\name\()_small:
	// Small methods require a call to handle swizzling.
	SAVE_REGS \kind
	movq	\mreg, %rdi
	call	_method_getImplementationAndName@PLT
	// {IMP, SEL} is returned in rax, rdx
	movq	%rdx, \mreg
	movq	%rax, %r11
	RESTORE_REGS \kind
	jmp	*%r11

	END_ENTRY \name
.endm

	MethodInvoke method_invoke, METHOD_INVOKE, %rsi, %sil
	MethodInvoke method_invoke_stret, METHOD_INVOKE_STRET, %rdx, %dl

	.section .note.GNU-stack,"",@progbits

#endif
