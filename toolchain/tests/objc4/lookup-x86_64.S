// SPDX-License-Identifier: Apache-2.0
// Callers of the objc_msgLookup family for returns_x86_64.m. Those functions are not C
// functions: they return the IMP in r11 and, in the zero flag, whether a forwarded message is
// to take the struct-return convention. Each caller here takes the arguments of the lookup it
// names, calls it, and returns the IMP in rax; the zero flag is stored in lookup_zero_flag.

    .data
    .globl lookup_zero_flag
    .type lookup_zero_flag, @object
lookup_zero_flag:
    .byte 0
    .size lookup_zero_flag, 1

.macro CALLER name, lookup
    .text
    .globl \name
    .type \name, @function
    .p2align 4
\name:
    .cfi_startproc
    push %rbp
    .cfi_def_cfa_offset 16
    .cfi_offset %rbp, -16
    mov %rsp, %rbp
    .cfi_def_cfa_register %rbp
    call \lookup@PLT
    setz %al
    movb %al, lookup_zero_flag(%rip)
    mov %r11, %rax
    pop %rbp
    .cfi_def_cfa %rsp, 8
    ret
    .cfi_endproc
    .size \name, . - \name
.endm

    CALLER call_msgLookup, objc_msgLookup
    CALLER call_msgLookup_fpret, objc_msgLookup_fpret
    CALLER call_msgLookup_fp2ret, objc_msgLookup_fp2ret
    CALLER call_msgLookup_stret, objc_msgLookup_stret
    CALLER call_msgLookupSuper2, objc_msgLookupSuper2
    CALLER call_msgLookupSuper2_stret, objc_msgLookupSuper2_stret

    .section .note.GNU-stack, "", @progbits
