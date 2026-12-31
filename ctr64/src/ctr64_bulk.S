/* ARM11 bulk copies for ctr64. Small and unaligned requests go to the
 * original library. Read and write only complete chunks within n; the
 * tail bits select the remaining word, halfword and byte accesses.
 * r0 is the result, r9 is untouched. ARM state, AAPCS. */
.syntax unified
.arm
.text
.balign 16
.global __wrap_memcpy
.type __wrap_memcpy, %function
__wrap_memcpy:
    cmp     r2, #32
    blo     __real_memcpy
    orr     r3, r1, r0
    tst     r3, #3
    bne     __real_memcpy
    push    {r4-r8, r10, r11, lr}
    mov     ip, r0
1:
    ldmia   r1!, {r3-r8, r10, lr}
    sub     r2, r2, #32
    stmia   ip!, {r3-r8, r10, lr}
    cmp     r2, #32
    bhs     1b
    tst     r2, #16
    ldmiane r1!, {r3-r6}
    stmiane ip!, {r3-r6}
    tst     r2, #8
    ldmiane r1!, {r3-r4}
    stmiane ip!, {r3-r4}
    pop     {r4-r8, r10, r11, lr}
    tst     r2, #4
    ldrne   r3, [r1], #4
    strne   r3, [ip], #4
    tst     r2, #2
    ldrhne  r3, [r1], #2
    strhne  r3, [ip], #2
    tst     r2, #1
    ldrbne  r3, [r1]
    strbne  r3, [ip]
    bx      lr
.size __wrap_memcpy, .-__wrap_memcpy

.balign 16
.global __wrap_memset
.type __wrap_memset, %function
__wrap_memset:
    cmp     r2, #32
    blo     __real_memset
    tst     r0, #3
    bne     __real_memset
    push    {r4-r8, lr}
    uxtb    r1, r1
    orr     r1, r1, r1, lsl #8
    orr     r1, r1, r1, lsl #16
    mov     ip, r0
    mov     r3, r1
    mov     r4, r1
    mov     r5, r1
    mov     r6, r1
    mov     r7, r1
    mov     r8, r1
    mov     lr, r1
2:
    stmia   ip!, {r1, r3-r8, lr}
    sub     r2, r2, #32
    cmp     r2, #32
    bhs     2b
    tst     r2, #16
    stmiane ip!, {r1, r3-r5}
    tst     r2, #8
    stmiane ip!, {r1, r3}
    pop     {r4-r8, lr}
    tst     r2, #4
    strne   r1, [ip], #4
    tst     r2, #2
    strhne  r1, [ip], #2
    tst     r2, #1
    strbne  r1, [ip]
    bx      lr
.size __wrap_memset, .-__wrap_memset
.section .note.GNU-stack,"",%progbits
