// SPDX-License-Identifier: Apache-2.0
// The forward handler of Forwarding.m for aarch64. It is entered in place of a method, with
// the receiver in x0, the selector in x1 and the message's other arguments where the calling
// convention puts them (x2 to x7, x8 for a result in memory, v0 to v7, the caller's stack).
// It keeps the argument registers, asks _NashiForwardingTarget for the object that takes the
// message, and sends the message to it with every argument as it arrived.

#if !defined(__aarch64__)
#error the forward handler is written for aarch64 alone, like the messenger of the Objective-C runtime
#endif

    .text
    .globl _NashiForwardMessage
    .hidden _NashiForwardMessage
    .type _NashiForwardMessage, %function
    .balign 4
_NashiForwardMessage:
    .cfi_startproc
    stp x29, x30, [sp, #-16]!
    .cfi_def_cfa_offset 16
    .cfi_offset 29, -16
    .cfi_offset 30, -8
    mov x29, sp
    .cfi_def_cfa_register 29
    sub sp, sp, #208
    stp q0, q1, [sp, #0]
    stp q2, q3, [sp, #32]
    stp q4, q5, [sp, #64]
    stp q6, q7, [sp, #96]
    stp x0, x1, [sp, #128]
    stp x2, x3, [sp, #144]
    stp x4, x5, [sp, #160]
    stp x6, x7, [sp, #176]
    str x8, [sp, #192]
    bl _NashiForwardingTarget
    mov x9, x0
    ldp q0, q1, [sp, #0]
    ldp q2, q3, [sp, #32]
    ldp q4, q5, [sp, #64]
    ldp q6, q7, [sp, #96]
    ldp x0, x1, [sp, #128]
    ldp x2, x3, [sp, #144]
    ldp x4, x5, [sp, #160]
    ldp x6, x7, [sp, #176]
    ldr x8, [sp, #192]
    mov x0, x9
    mov sp, x29
    .cfi_def_cfa_register 31
    ldp x29, x30, [sp], #16
    .cfi_def_cfa_offset 0
    .cfi_restore 29
    .cfi_restore 30
    b objc_msgSend
    .cfi_endproc
    .size _NashiForwardMessage, . - _NashiForwardMessage

    .section .note.GNU-stack, "", %progbits
