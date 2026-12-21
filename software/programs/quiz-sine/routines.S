// SPDX-License-Identifier: MIT
// quiz-sine: RV32I implementations for Problem D.

    .text

    .globl quiz_f32_to_bf16
    .type quiz_f32_to_bf16, @function
quiz_f32_to_bf16:               # binary32 bits to BF16, round-to-nearest ties-to-even
    srli    t0, a0, 16          # retained BF16 candidate
    andi    t1, t0, 1           # tie breaks toward an even retained value
    li      t2, 32767           # 0x7fff + retained LSB
    add     t1, t1, t2
    add     a0, a0, t1
    srli    a0, a0, 16
    ret
    .size quiz_f32_to_bf16, .-quiz_f32_to_bf16

    .globl quiz_fold
    .type quiz_fold, @function
quiz_fold:                      # fold any angle into a quarter-turn and sign
    srli    a1, a0, 11
    andi    a1, a1, 1           # sign of the sine
    andi    a0, a0, 0x7ff       # position in the half-turn
    li      t0, 1024
    bleu    a0, t0, 1f
    slli    t0, t0, 1           # 2Q
    sub     a0, t0, a0
1:
    ret
    .size quiz_fold, .-quiz_fold

    .globl quiz_mulq15
    .type quiz_mulq15, @function
quiz_mulq15:                    # floor((x * y) / 2^15), product fits in 32 bits
    bgeu    a0, a1, 1f
    mv      t0, a0
    mv      a0, a1
    mv      a1, t0
1:
    jal     t5, .Lmul_raw
    srli    a0, t2, 15
    ret
    .size quiz_mulq15, .-quiz_mulq15

# Internal leaf multiply: t2 = a0 * a1 (mod 2^32), clobbers a0, a1, t2, t3, t4; returns via t5.
.Lmul_raw:
.Lmq_ptrbase:
    auipc   t4, %pcrel_hi(.Lmq_tab)
    addi    t4, t4, %pcrel_lo(.Lmq_ptrbase)
    li      t2, 0
    beqz    a1, .Lmq_done
.Lmq_loop:
    andi    t3, a1, 15
    srli    a1, a1, 4
    slli    t3, t3, 5
    add     t3, t4, t3
    jr      t3
.Lmq_next:
    slli    a0, a0, 4
    bnez    a1, .Lmq_loop
.Lmq_done:
    jr      t5

    .balign 32
.Lmq_tab:
    # 0
    j       .Lmq_next
    .balign 32
    # 1
    add     t2, t2, a0
    j       .Lmq_next
    .balign 32
    # 2
    slli    t3, a0, 1
    add     t2, t2, t3
    j       .Lmq_next
    .balign 32
    # 3
    slli    t3, a0, 1
    add     t2, t2, a0
    add     t2, t2, t3
    j       .Lmq_next
    .balign 32
    # 4
    slli    t3, a0, 2
    add     t2, t2, t3
    j       .Lmq_next
    .balign 32
    # 5
    slli    t3, a0, 2
    add     t2, t2, a0
    add     t2, t2, t3
    j       .Lmq_next
    .balign 32
    # 6
    slli    t3, a0, 1
    add     t2, t2, t3
    slli    t3, a0, 2
    add     t2, t2, t3
    j       .Lmq_next
    .balign 32
    # 7 = 8 - 1
    slli    t3, a0, 3
    add     t2, t2, t3
    sub     t2, t2, a0
    j       .Lmq_next
    .balign 32
    # 8
    slli    t3, a0, 3
    add     t2, t2, t3
    j       .Lmq_next
    .balign 32
    # 9
    slli    t3, a0, 3
    add     t2, t2, a0
    add     t2, t2, t3
    j       .Lmq_next
    .balign 32
    # 10 = 8 + 2
    slli    t3, a0, 1
    add     t2, t2, t3
    slli    t3, a0, 3
    add     t2, t2, t3
    j       .Lmq_next
    .balign 32
    # 11 = 8 + 2 + 1
    slli    t3, a0, 3
    add     t2, t2, t3
    slli    t3, a0, 1
    add     t2, t2, t3
    add     t2, t2, a0
    j       .Lmq_next
    .balign 32
    # 12 = 8 + 4
    slli    t3, a0, 2
    add     t2, t2, t3
    slli    t3, a0, 3
    add     t2, t2, t3
    j       .Lmq_next
    .balign 32
    # 13 = 8 + 4 + 1
    slli    t3, a0, 3
    add     t2, t2, t3
    slli    t3, a0, 2
    add     t2, t2, t3
    add     t2, t2, a0
    j       .Lmq_next
    .balign 32
    # 14 = 16 - 2
    slli    t3, a0, 4
    add     t2, t2, t3
    slli    t3, a0, 1
    sub     t2, t2, t3
    j       .Lmq_next
    .balign 32
    # 15 = 16 - 1
    slli    t3, a0, 4
    add     t2, t2, t3
    sub     t2, t2, a0
    j       .Lmq_next

    .globl quiz_sinq
    .type quiz_sinq, @function
quiz_sinq:                      # quintic P(x / 1024) in Q15 (leaf function)
    beqz    a0, .Lsinq_zero
    mv      t0, a0              # t0 = x (0..1024)
    mv      a1, a0
    jal     t5, .Lmul_raw       # t2 = x * x
    srli    t1, t2, 5           # t1 = u2 = ((x << 5)^2) >> 15 = (x * x) >> 5

    # t2 = (2269 * u2) >> 15; 2269 = 2048 + 256 - 32 - 4 + 1
    slli    t2, t1, 11
    slli    t3, t1, 8
    add     t2, t2, t3
    slli    t3, t1, 5
    sub     t2, t2, t3
    slli    t3, t1, 2
    sub     t2, t2, t3
    add     t2, t2, t1
    srli    t2, t2, 15
    li      t3, 20922           # B
    sub     a0, t3, t2          # t = B - ((C * u2) >> 15)

    mv      a1, t1              # u2
    bgeu    a0, a1, 1f
    mv      t3, a0
    mv      a0, a1
    mv      a1, t3
1:
    jal     t5, .Lmul_raw       # t2 = u2 * t
    srli    t2, t2, 15
    li      t3, 51421           # A
    sub     a0, t3, t2          # t = A - ((u2 * t) >> 15)

    mv      a1, t0              # x (<= 1024)
    jal     t5, .Lmul_raw       # t2 = t * x
    srli    a0, t2, 10          # ((x << 5) * t) >> 15 = (x * t) >> 10
.Lsinq_zero:
    ret
    .size quiz_sinq, .-quiz_sinq
