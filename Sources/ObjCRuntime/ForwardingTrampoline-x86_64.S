// SPDX-License-Identifier: Apache-2.0
// The forward handlers of Forwarding.m for x86_64, one for each calling convention of a message.
// _NashiForwardMessage is entered in place of a method, with the receiver in rdi, the selector
// in rsi and the message's other arguments where the calling convention puts them (rdx, rcx,
// r8, r9, xmm0 to xmm7 with their count in al for a variadic call, the caller's stack).
// _NashiForwardMessageStret is entered for a message whose result is returned in memory: the
// address of the result in rdi, the receiver in rsi, the selector in rdx. Each keeps the argument
// registers, asks _NashiForwardingTarget for the object that takes the message, and sends the
// message to it with every argument as it arrived, through objc_msgSend or objc_msgSend_stret.

#if !defined(__x86_64__)
#error the forward handlers are written for x86_64 alone, like the messenger of the Objective-C runtime
#endif

// The frame: rbp, then the eight vector registers and the seven integer registers that may
// carry arguments, 192 bytes, which keep the stack aligned to 16 bytes at the call.
.macro SAVE_ARGUMENTS
    push %rbp
    .cfi_def_cfa_offset 16
    .cfi_offset %rbp, -16
    mov %rsp, %rbp
    .cfi_def_cfa_register %rbp
    sub $192, %rsp
    movdqa %xmm0, 0(%rsp)
    movdqa %xmm1, 16(%rsp)
    movdqa %xmm2, 32(%rsp)
    movdqa %xmm3, 48(%rsp)
    movdqa %xmm4, 64(%rsp)
    movdqa %xmm5, 80(%rsp)
    movdqa %xmm6, 96(%rsp)
    movdqa %xmm7, 112(%rsp)
    mov %rdi, 128(%rsp)
    mov %rsi, 136(%rsp)
    mov %rdx, 144(%rsp)
    mov %rcx, 152(%rsp)
    mov %r8, 160(%rsp)
    mov %r9, 168(%rsp)
    mov %rax, 176(%rsp)
.endm

.macro RESTORE_ARGUMENTS
    movdqa 0(%rsp), %xmm0
    movdqa 16(%rsp), %xmm1
    movdqa 32(%rsp), %xmm2
    movdqa 48(%rsp), %xmm3
    movdqa 64(%rsp), %xmm4
    movdqa 80(%rsp), %xmm5
    movdqa 96(%rsp), %xmm6
    movdqa 112(%rsp), %xmm7
    mov 128(%rsp), %rdi
    mov 136(%rsp), %rsi
    mov 144(%rsp), %rdx
    mov 152(%rsp), %rcx
    mov 160(%rsp), %r8
    mov 168(%rsp), %r9
    mov 176(%rsp), %rax
    leave
    .cfi_def_cfa %rsp, 8
    .cfi_same_value %rbp
.endm

    .text
    .globl _NashiForwardMessage
    .hidden _NashiForwardMessage
    .type _NashiForwardMessage, @function
    .p2align 4
_NashiForwardMessage:
    .cfi_startproc
    SAVE_ARGUMENTS
    // The receiver and the selector are already the first two arguments.
    call _NashiForwardingTarget
    mov %rax, %r11
    RESTORE_ARGUMENTS
    mov %r11, %rdi
    jmp objc_msgSend@PLT
    .cfi_endproc
    .size _NashiForwardMessage, . - _NashiForwardMessage

    .globl _NashiForwardMessageStret
    .hidden _NashiForwardMessageStret
    .type _NashiForwardMessageStret, @function
    .p2align 4
_NashiForwardMessageStret:
    .cfi_startproc
    SAVE_ARGUMENTS
    mov %rsi, %rdi
    mov %rdx, %rsi
    call _NashiForwardingTarget
    mov %rax, %r11
    RESTORE_ARGUMENTS
    mov %r11, %rsi
    jmp objc_msgSend_stret@PLT
    .cfi_endproc
    .size _NashiForwardMessageStret, . - _NashiForwardMessageStret

    .section .note.GNU-stack, "", @progbits
