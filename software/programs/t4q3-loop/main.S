// SPDX-License-Identifier: MIT
// A 32-iteration loop of serialized minstret reads for T4 Q3.
    .section .text
    .globl main
    .type main, @function
main:
    li t1, 8
    csrw mhpmevent10, t1
    li t1, 4
    csrw mhpmevent6, t1
    li t1, 0
    csrw mhpmcounter10, t1
    csrw mhpmcounter6, t1
    li t1, 32
    .globl t4q3_loop_begin
t4q3_loop_begin:
    csrr t0, minstret
    addi t1, t1, -1
    bnez t1, t4q3_loop_begin
    .globl t4q3_loop_end
t4q3_loop_end:
    add a0, t0, zero
    csrr t2, mhpmcounter10
    csrr t3, mhpmcounter6
    li a0, 0
    ret
    .size main, . - main
