// SPDX-License-Identifier: MIT
// quiz-arith: RV32I implementations for Problem C.

    .section .rodata
    .balign 4
.Lclz_lut:
    .byte 8, 7, 6, 6, 5, 5, 5, 5, 4, 4, 4, 4, 4, 4, 4, 4
    .rept 16
    .byte 3
    .endr
    .rept 32
    .byte 2
    .endr
    .rept 64
    .byte 1
    .endr
    .rept 128
    .byte 0
    .endr

    .balign 4
.Lisqrt_jt:
    .word .Lisq_e15, .Lisq_e14, .Lisq_e13, .Lisq_e12
    .word .Lisq_e11, .Lisq_e10, .Lisq_e9,  .Lisq_e8
    .word .Lisq_e7,  .Lisq_e6,  .Lisq_e5,  .Lisq_e4
    .word .Lisq_e3,  .Lisq_e2,  .Lisq_e1,  .Lisq_e0

    .text

    .globl quiz_mulu
    .type quiz_mulu, @function
quiz_mulu:                      # a0 * a1 modulo 2^32; 4-bit jump table
    bgeu    a0, a1, 1f
    mv      t0, a0
    mv      a0, a1
    mv      a1, t0
1:
    li      t2, 0
    beqz    a1, .Lmulu_done
2:
.Lmulu_ptr:
    auipc   t4, %pcrel_hi(.Lmulu_tab)
    addi    t4, t4, %pcrel_lo(.Lmulu_ptr)
.Lmulu_loop:
    andi    t3, a1, 15
    srli    a1, a1, 4
    slli    t3, t3, 5
    add     t3, t4, t3
    jr      t3
.Lmulu_next:
    slli    a0, a0, 4
    bnez    a1, .Lmulu_loop
.Lmulu_done:
    mv      a0, t2
    ret

    .balign 32
.Lmulu_tab:
    # 0
    j       .Lmulu_next
    .balign 32
    # 1
    add     t2, t2, a0
    j       .Lmulu_next
    .balign 32
    # 2
    slli    t3, a0, 1
    add     t2, t2, t3
    j       .Lmulu_next
    .balign 32
    # 3
    slli    t3, a0, 1
    add     t2, t2, a0
    add     t2, t2, t3
    j       .Lmulu_next
    .balign 32
    # 4
    slli    t3, a0, 2
    add     t2, t2, t3
    j       .Lmulu_next
    .balign 32
    # 5
    slli    t3, a0, 2
    add     t2, t2, a0
    add     t2, t2, t3
    j       .Lmulu_next
    .balign 32
    # 6
    slli    t3, a0, 1
    add     t2, t2, t3
    slli    t3, a0, 2
    add     t2, t2, t3
    j       .Lmulu_next
    .balign 32
    # 7 = 8 - 1
    slli    t3, a0, 3
    add     t2, t2, t3
    sub     t2, t2, a0
    j       .Lmulu_next
    .balign 32
    # 8
    slli    t3, a0, 3
    add     t2, t2, t3
    j       .Lmulu_next
    .balign 32
    # 9
    slli    t3, a0, 3
    add     t2, t2, a0
    add     t2, t2, t3
    j       .Lmulu_next
    .balign 32
    # 10 = 8 + 2
    slli    t3, a0, 1
    add     t2, t2, t3
    slli    t3, a0, 3
    add     t2, t2, t3
    j       .Lmulu_next
    .balign 32
    # 11 = 8 + 2 + 1
    slli    t3, a0, 3
    add     t2, t2, t3
    slli    t3, a0, 1
    add     t2, t2, t3
    add     t2, t2, a0
    j       .Lmulu_next
    .balign 32
    # 12 = 8 + 4
    slli    t3, a0, 2
    add     t2, t2, t3
    slli    t3, a0, 3
    add     t2, t2, t3
    j       .Lmulu_next
    .balign 32
    # 13 = 8 + 4 + 1
    slli    t3, a0, 3
    add     t2, t2, t3
    slli    t3, a0, 2
    add     t2, t2, t3
    add     t2, t2, a0
    j       .Lmulu_next
    .balign 32
    # 14 = 16 - 2
    slli    t3, a0, 4
    add     t2, t2, t3
    slli    t3, a0, 1
    sub     t2, t2, t3
    j       .Lmulu_next
    .balign 32
    # 15 = 16 - 1
    slli    t3, a0, 4
    add     t2, t2, t3
    sub     t2, t2, a0
    j       .Lmulu_next
    .size quiz_mulu, .-quiz_mulu

    .globl quiz_qmul15
    .type quiz_qmul15, @function
quiz_qmul15:                    # signed Q15 product, nearest; ties away from zero
    xor     t4, a0, a1
    srli    t4, t4, 31
    bgez    a0, 5f
    neg     a0, a0
5:
    bgez    a1, 6f
    neg     a1, a1
6:
    bltu    a0, a1, 12f
    mv      t0, a0
    mv      t1, a1
    j       13f
12:
    mv      t0, a1
    mv      t1, a0
13:
    li      t2, 0
    beqz    t1, 8f
7:
    andi    t3, t1, 1
    beqz    t3, .Lqmul_s0
    add     t2, t2, t0
.Lqmul_s0:
    andi    t3, t1, 2
    beqz    t3, .Lqmul_s1
    slli    t5, t0, 1
    add     t2, t2, t5
.Lqmul_s1:
    andi    t3, t1, 4
    beqz    t3, .Lqmul_s2
    slli    t5, t0, 2
    add     t2, t2, t5
.Lqmul_s2:
    andi    t3, t1, 8
    beqz    t3, .Lqmul_s3
    slli    t5, t0, 3
    add     t2, t2, t5
.Lqmul_s3:
    srli    t1, t1, 4
    beqz    t1, 8f
    slli    t0, t0, 4
    j       7b
8:
    li      t3, 16384
    add     t2, t2, t3
    srli    a0, t2, 15
    beqz    t4, 11f
    neg     a0, a0
11:
    ret
    .size quiz_qmul15, .-quiz_qmul15

    .globl quiz_udivmod
    .type quiz_udivmod, @function
quiz_udivmod:                   # unsigned divide: inlined LUT-CLZ + 32-step unrolled ladder
    bltu    a0, a1, .Ludiv_zero
    lui     t6, %hi(.Lclz_lut)
    addi    t6, t6, %lo(.Lclz_lut)

    # t4 = clz(a0), fast path when top byte is nonzero
    srli    t1, a0, 24
    beqz    t1, .Lud_n_lo
    add     t3, t6, t1
    lbu     t4, 0(t3)
    j       .Lud_d_clz
.Lud_n_lo:
    srli    t1, a0, 16
    bnez    t1, .Lud_n_b2
    srli    t1, a0, 8
    bnez    t1, .Lud_n_b1
    add     t3, t6, a0
    lbu     t4, 0(t3)
    addi    t4, t4, 24
    j       .Lud_d_clz
.Lud_n_b1:
    add     t3, t6, t1
    lbu     t4, 0(t3)
    addi    t4, t4, 16
    j       .Lud_d_clz
.Lud_n_b2:
    add     t3, t6, t1
    lbu     t4, 0(t3)
    addi    t4, t4, 8

.Lud_d_clz:
    # t2 = clz(a1)
    srli    t1, a1, 16
    bnez    t1, .Lud_d_hi16
    srli    t1, a1, 8
    bnez    t1, .Lud_d_b1
    add     t3, t6, a1
    lbu     t2, 0(t3)
    addi    t2, t2, 24
    j       .Lud_go
.Lud_d_b1:
    add     t3, t6, t1
    lbu     t2, 0(t3)
    addi    t2, t2, 16
    j       .Lud_go
.Lud_d_hi16:
    srli    t3, t1, 8
    bnez    t3, .Lud_d_b3
    add     t3, t6, t1
    lbu     t2, 0(t3)
    addi    t2, t2, 8
    j       .Lud_go
.Lud_d_b3:
    add     t3, t6, t3
    lbu     t2, 0(t3)

.Lud_go:
    sub     t4, t2, t4          # shift = clz(d) - clz(n) (0..31)
    sll     t0, a1, t4          # aligned divisor
    li      t2, 0               # quotient (a0 holds remainder)

    li      t3, 31
    sub     t3, t3, t4          # skip = 31 - shift
    slli    t4, t3, 4
    slli    t3, t3, 2
    add     t3, t4, t3          # skip * 20 bytes
1:
.Ludiv_ptr:
    auipc   t4, %pcrel_hi(.Ludiv_ladder)
    addi    t4, t4, %pcrel_lo(.Ludiv_ptr)
    add     t4, t4, t3
    jr      t4

.Ludiv_ladder:
    .rept 31
    slli    t2, t2, 1
    bltu    a0, t0, 2f
    sub     a0, a0, t0
    ori     t2, t2, 1
2:
    srli    t0, t0, 1
    .endr
    slli    t2, t2, 1
    bltu    a0, t0, 2f
    sub     a0, a0, t0
    ori     t2, t2, 1
2:
    mv      a1, a0
    mv      a0, t2
    ret
.Ludiv_zero:
    mv      a1, a0
    li      a0, 0
    ret
    .size quiz_udivmod, .-quiz_udivmod

    .globl quiz_isqrt
    .type quiz_isqrt, @function
quiz_isqrt:                     # a0 = floor(sqrt(x)), a1 = x - a0*a0
    beqz    a0, .Lisqrt_zero
    lui     t6, %hi(.Lclz_lut)
    addi    t6, t6, %lo(.Lclz_lut)

    # t2 = clz(a0)
    srli    t1, a0, 16
    bnez    t1, .Lisq_hi16
    srli    t1, a0, 8
    bnez    t1, .Lisq_b1
    add     t3, t6, a0
    lbu     t2, 0(t3)
    addi    t2, t2, 24
    j       .Lisq_dispatch
.Lisq_b1:
    add     t3, t6, t1
    lbu     t2, 0(t3)
    addi    t2, t2, 16
    j       .Lisq_dispatch
.Lisq_hi16:
    srli    t3, t1, 8
    bnez    t3, .Lisq_b3
    add     t3, t6, t1
    lbu     t2, 0(t3)
    addi    t2, t2, 8
    j       .Lisq_dispatch
.Lisq_b3:
    add     t3, t6, t3
    lbu     t2, 0(t3)

.Lisq_dispatch:
    lui     t4, %hi(.Lisqrt_jt)
    addi    t4, t4, %lo(.Lisqrt_jt)
    andi    t3, t2, -2          # (clz >> 1) * 2
    slli    t3, t3, 1           # (clz >> 1) * 4
    add     t4, t4, t3
    lw      t4, 0(t4)
    jr      t4

.Lisq_e15:
    lui     t1, 0x40000
    sub     t0, a0, t1
    srli    t2, t1, 2
    j       .Lisq_14
.Lisq_e14:
    lui     t1, 0x10000
    sub     t0, a0, t1
    srli    t2, t1, 2
    j       .Lisq_13
.Lisq_e13:
    lui     t1, 0x04000
    sub     t0, a0, t1
    srli    t2, t1, 2
    j       .Lisq_12
.Lisq_e12:
    lui     t1, 0x01000
    sub     t0, a0, t1
    srli    t2, t1, 2
    j       .Lisq_11
.Lisq_e11:
    lui     t1, 0x00400
    sub     t0, a0, t1
    srli    t2, t1, 2
    j       .Lisq_10
.Lisq_e10:
    lui     t1, 0x00100
    sub     t0, a0, t1
    srli    t2, t1, 2
    j       .Lisq_9
.Lisq_e9:
    lui     t1, 0x00040
    sub     t0, a0, t1
    srli    t2, t1, 2
    j       .Lisq_8
.Lisq_e8:
    lui     t1, 0x00010
    sub     t0, a0, t1
    srli    t2, t1, 2
    j       .Lisq_7
.Lisq_e7:
    lui     t1, 0x00004
    sub     t0, a0, t1
    srli    t2, t1, 2
    j       .Lisq_6
.Lisq_e6:
    lui     t1, 0x00001
    sub     t0, a0, t1
    j       .Lisq_5
.Lisq_e5:
    li      t1, 1024
    sub     t0, a0, t1
    j       .Lisq_4
.Lisq_e4:
    li      t1, 256
    sub     t0, a0, t1
    j       .Lisq_3
.Lisq_e3:
    li      t1, 64
    sub     t0, a0, t1
    j       .Lisq_2
.Lisq_e2:
    li      t1, 16
    sub     t0, a0, t1
    j       .Lisq_1
.Lisq_e1:
    li      t1, 4
    sub     t0, a0, t1
    j       .Lisq_0
.Lisq_e0:
    addi    a1, a0, -1
    li      a0, 1
    ret

.Lisq_14:
    add     t3, t1, t2
    srli    t1, t1, 1
    bltu    t0, t3, 1f
    sub     t0, t0, t3
    add     t1, t1, t2
1:
    srli    t2, t2, 2
.Lisq_13:
    add     t3, t1, t2
    srli    t1, t1, 1
    bltu    t0, t3, 1f
    sub     t0, t0, t3
    add     t1, t1, t2
1:
    srli    t2, t2, 2
.Lisq_12:
    add     t3, t1, t2
    srli    t1, t1, 1
    bltu    t0, t3, 1f
    sub     t0, t0, t3
    add     t1, t1, t2
1:
    srli    t2, t2, 2
.Lisq_11:
    add     t3, t1, t2
    srli    t1, t1, 1
    bltu    t0, t3, 1f
    sub     t0, t0, t3
    add     t1, t1, t2
1:
    srli    t2, t2, 2
.Lisq_10:
    add     t3, t1, t2
    srli    t1, t1, 1
    bltu    t0, t3, 1f
    sub     t0, t0, t3
    add     t1, t1, t2
1:
    srli    t2, t2, 2
.Lisq_9:
    add     t3, t1, t2
    srli    t1, t1, 1
    bltu    t0, t3, 1f
    sub     t0, t0, t3
    add     t1, t1, t2
1:
    srli    t2, t2, 2
.Lisq_8:
    add     t3, t1, t2
    srli    t1, t1, 1
    bltu    t0, t3, 1f
    sub     t0, t0, t3
    add     t1, t1, t2
1:
    srli    t2, t2, 2
.Lisq_7:
    add     t3, t1, t2
    srli    t1, t1, 1
    bltu    t0, t3, 1f
    sub     t0, t0, t3
    add     t1, t1, t2
1:
    srli    t2, t2, 2
.Lisq_6:
    add     t3, t1, t2
    srli    t1, t1, 1
    bltu    t0, t3, 1f
    sub     t0, t0, t3
    add     t1, t1, t2
1:
.Lisq_5:
    addi    t3, t1, 1024
    srli    t1, t1, 1
    bltu    t0, t3, 1f
    sub     t0, t0, t3
    addi    t1, t1, 1024
1:
.Lisq_4:
    addi    t3, t1, 256
    srli    t1, t1, 1
    bltu    t0, t3, 1f
    sub     t0, t0, t3
    addi    t1, t1, 256
1:
.Lisq_3:
    addi    t3, t1, 64
    srli    t1, t1, 1
    bltu    t0, t3, 1f
    sub     t0, t0, t3
    addi    t1, t1, 64
1:
.Lisq_2:
    addi    t3, t1, 16
    srli    t1, t1, 1
    bltu    t0, t3, 1f
    sub     t0, t0, t3
    addi    t1, t1, 16
1:
.Lisq_1:
    addi    t3, t1, 4
    srli    t1, t1, 1
    bltu    t0, t3, 1f
    sub     t0, t0, t3
    addi    t1, t1, 4
1:
.Lisq_0:
    addi    t3, t1, 1
    srli    t1, t1, 1
    bltu    t0, t3, 1f
    sub     t0, t0, t3
    addi    t1, t1, 1
1:
    mv      a0, t1
    mv      a1, t0
    ret
.Lisqrt_zero:
    li      a1, 0
    ret
    .size quiz_isqrt, .-quiz_isqrt

    .globl quiz_smin
    .type quiz_smin, @function
quiz_smin:                      # signed minimum
    blt     a0, a1, 1f
    mv      a0, a1
1:
    ret
    .size quiz_smin, .-quiz_smin

    .globl quiz_clz5
    .type quiz_clz5, @function
quiz_clz5:                      # leading-zero count; 256-byte LUT
    lui     t2, %hi(.Lclz_lut)
    addi    t2, t2, %lo(.Lclz_lut)
    srli    t1, a0, 16
    bnez    t1, .Lclz_hi16
    srli    t1, a0, 8
    bnez    t1, .Lclz_b1
    add     t2, t2, a0
    lbu     a0, 0(t2)
    addi    a0, a0, 24
    ret
.Lclz_b1:
    add     t2, t2, t1
    lbu     a0, 0(t2)
    addi    a0, a0, 16
    ret
.Lclz_hi16:
    srli    t0, t1, 8
    bnez    t0, .Lclz_b3
    add     t2, t2, t1
    lbu     a0, 0(t2)
    addi    a0, a0, 8
    ret
.Lclz_b3:
    add     t2, t2, t0
    lbu     a0, 0(t2)
    ret
    .size quiz_clz5, .-quiz_clz5
