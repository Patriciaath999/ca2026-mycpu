// SPDX-License-Identifier: MIT
// Measure a straight run of serializing minstret reads.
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
    .globl t4q3_begin
t4q3_begin:
    .rept 32
    csrr t0, minstret
    .endr
    .globl t4q3_end
t4q3_end:
    add a0, t0, zero
    csrr t2, mhpmcounter10
    csrr t3, mhpmcounter6
    li a0, 0
    ret
    .size main, . - main
