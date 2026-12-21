// SPDX-License-Identifier: MIT
// quiz-enc: RV32I instruction encoders for Problem A.

    .text

    .globl quiz_mk_i
    .type quiz_mk_i, @function
quiz_mk_i:
    slli    t0, a4, 20
    slli    t1, a3, 15
    or      t0, t0, t1
    slli    t1, a1, 12
    or      t0, t0, t1
    slli    t1, a2, 7
    or      t0, t0, t1
    or      a0, t0, a0
    ret
    .size quiz_mk_i, .-quiz_mk_i

    .globl quiz_mk_s
    .type quiz_mk_s, @function
quiz_mk_s:
    srai    t0, a3, 5
    slli    t0, t0, 25
    slli    t1, a2, 20
    or      t0, t0, t1
    slli    t1, a1, 15
    or      t0, t0, t1
    slli    t1, a0, 12
    or      t0, t0, t1
    slli    t1, a3, 27
    srli    t1, t1, 20
    or      t0, t0, t1
    ori     a0, t0, 0x23
    ret
    .size quiz_mk_s, .-quiz_mk_s

    .globl quiz_mk_b
    .type quiz_mk_b, @function
quiz_mk_b:
    srai    t0, a3, 12
    slli    t0, t0, 31
    andi    t1, a3, 0x7e0
    or      t1, t1, a2
    slli    t1, t1, 20
    or      t0, t0, t1
    slli    t1, a1, 15
    or      t0, t0, t1
    slli    t1, a0, 12
    or      t0, t0, t1
    slli    t1, a3, 27
    srli    t1, t1, 20
    or      t0, t0, t1
    srli    t1, a3, 4
    andi    t1, t1, 0x80
    or      t0, t0, t1
    ori     a0, t0, 0x63
    ret
    .size quiz_mk_b, .-quiz_mk_b

    .globl quiz_mk_j
    .type quiz_mk_j, @function
quiz_mk_j:
    lui     t0, 0x800ff         # 0x800ff000: extracts off[20] (bit 31) and off[19:12]
    and     t0, a1, t0
    slli    t1, a1, 21
    srli    t1, t1, 1           # off[10:1] at bits 30:21
    or      t0, t0, t1
    srli    t1, a1, 11
    andi    t1, t1, 1
    slli    t1, t1, 20          # off[11] at bit 20
    or      t0, t0, t1
    slli    a0, a0, 7           # rd at bits 11:7
    or      a0, a0, t0
    ori     a0, a0, 0x6f
    ret
    .size quiz_mk_j, .-quiz_mk_j

    .globl quiz_mk_u
    .type quiz_mk_u, @function
quiz_mk_u:
    slli    t0, a2, 12
    slli    t1, a1, 7
    or      t0, t0, t1
    or      a0, t0, a0
    ret
    .size quiz_mk_u, .-quiz_mk_u
