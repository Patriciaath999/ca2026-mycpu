// SPDX-License-Identifier: MIT
// Each store loop executes 256 word stores at the address in a0.
    .section .text
    .globl measure_store
    .type measure_store, @function
measure_store:
    li t0, 256
    li t1, 0x123456
    csrr t2, mcycle
    csrr t3, mhpmcounter9
1:
    sw t1, 0(a0)
    addi t0, t0, -1
    bnez t0, 1b
    csrr t4, mhpmcounter9
    csrr t5, mcycle
    sub t4, t4, t3
    sub t5, t5, t2
    sw t5, 0(a1)
    sw t4, 4(a1)
    ret
    .size measure_store, . - measure_store

    .globl measure_control
    .type measure_control, @function
measure_control:
    li t0, 256
    csrr t2, mcycle
    csrr t3, mhpmcounter9
2:
    nop
    addi t0, t0, -1
    bnez t0, 2b
    csrr t4, mhpmcounter9
    csrr t5, mcycle
    sub t4, t4, t3
    sub t5, t5, t2
    sw t5, 0(a0)
    sw t4, 4(a0)
    ret
    .size measure_control, . - measure_control
