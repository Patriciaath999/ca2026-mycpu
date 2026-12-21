// SPDX-License-Identifier: MIT
// quiz-nn: RV32I implementations for Problem E.

    .text

    .globl quiz_rank
    .type quiz_rank, @function
quiz_rank:                      # a0 = p * 1197 + o
    slli    t0, a0, 4
    slli    t1, a0, 1
    add     t0, t0, t1
    add     t0, t0, a0
    slli    t1, t0, 6
    sub     a0, t1, t0
    add     a0, a0, a1
    ret
    .size quiz_rank, .-quiz_rank

    .globl quiz_slot
    .type quiz_slot, @function
quiz_slot:                      # a0 = &quiz_states[i]
    slli    t0, a0, 7           # 128 * i
    slli    t1, a0, 1           #   2 * i
    add     t0, t0, t1
    lui     t1, %hi(quiz_states)
    addi    t1, t1, %lo(quiz_states)
    add     a0, t1, t0
    ret
    .size quiz_slot, .-quiz_slot

    .globl quiz_state_copy
    .type quiz_state_copy, @function
quiz_state_copy:                # copy exactly 130 bytes, using words and a halfword
    beq     a0, a1, 1f
    slli    t0, a0, 7
    slli    t1, a0, 1
    add     t0, t0, t1
    slli    t2, a1, 7
    slli    t3, a1, 1
    add     t2, t2, t3
    lui     t3, %hi(quiz_states)
    addi    t3, t3, %lo(quiz_states)
    add     t0, t0, t3
    add     t2, t2, t3
    lw      t4, 0(t2)
    sw      t4, 0(t0)
    lw      t4, 4(t2)
    sw      t4, 4(t0)
    lw      t4, 8(t2)
    sw      t4, 8(t0)
    lw      t4, 12(t2)
    sw      t4, 12(t0)
    lw      t4, 16(t2)
    sw      t4, 16(t0)
    lw      t4, 20(t2)
    sw      t4, 20(t0)
    lw      t4, 24(t2)
    sw      t4, 24(t0)
    lw      t4, 28(t2)
    sw      t4, 28(t0)
    lw      t4, 32(t2)
    sw      t4, 32(t0)
    lw      t4, 36(t2)
    sw      t4, 36(t0)
    lw      t4, 40(t2)
    sw      t4, 40(t0)
    lw      t4, 44(t2)
    sw      t4, 44(t0)
    lw      t4, 48(t2)
    sw      t4, 48(t0)
    lw      t4, 52(t2)
    sw      t4, 52(t0)
    lw      t4, 56(t2)
    sw      t4, 56(t0)
    lw      t4, 60(t2)
    sw      t4, 60(t0)
    lw      t4, 64(t2)
    sw      t4, 64(t0)
    lw      t4, 68(t2)
    sw      t4, 68(t0)
    lw      t4, 72(t2)
    sw      t4, 72(t0)
    lw      t4, 76(t2)
    sw      t4, 76(t0)
    lw      t4, 80(t2)
    sw      t4, 80(t0)
    lw      t4, 84(t2)
    sw      t4, 84(t0)
    lw      t4, 88(t2)
    sw      t4, 88(t0)
    lw      t4, 92(t2)
    sw      t4, 92(t0)
    lw      t4, 96(t2)
    sw      t4, 96(t0)
    lw      t4, 100(t2)
    sw      t4, 100(t0)
    lw      t4, 104(t2)
    sw      t4, 104(t0)
    lw      t4, 108(t2)
    sw      t4, 108(t0)
    lw      t4, 112(t2)
    sw      t4, 112(t0)
    lw      t4, 116(t2)
    sw      t4, 116(t0)
    lw      t4, 120(t2)
    sw      t4, 120(t0)
    lw      t4, 124(t2)
    sw      t4, 124(t0)
    lh      t4, 128(t2)
    sh      t4, 128(t0)
1:
    ret
    .size quiz_state_copy, .-quiz_state_copy

    .globl quiz_mul16
    .type quiz_mul16, @function
quiz_mul16:
.Lm16_mulptr:
    auipc   t4, %pcrel_hi(.Lm16_tab)
    addi    t4, t4, %pcrel_lo(.Lm16_mulptr)
    jal     t5, .Lmul16_raw
    mv      a0, t2
    ret
    .size quiz_mul16, .-quiz_mul16

# Internal leaf multiply: t2 = a0 * a1 (mod 2^32); expects t4 = .Lm16_tab; returns via t5.
# Clobbers a0, a1, t2, t3. Preserves t0, t1, t4, t6, a2..a7, s0..s11, sp, ra.
.Lmul16_raw:
    li      t2, 0
    beqz    a1, .Lm16_done
    bgez    a1, .Lm16_loop
    neg     a1, a1
    neg     a0, a0
.Lm16_loop:
    andi    t3, a1, 15
    srli    a1, a1, 4
    slli    t3, t3, 5
    add     t3, t4, t3
    jr      t3
.Lm16_next:
    slli    a0, a0, 4
    bnez    a1, .Lm16_loop
.Lm16_done:
    jr      t5

    .balign 32
.Lm16_tab:
    # 0
    j       .Lm16_next
    .balign 32
    # 1
    add     t2, t2, a0
    j       .Lm16_next
    .balign 32
    # 2
    slli    t3, a0, 1
    add     t2, t2, t3
    j       .Lm16_next
    .balign 32
    # 3
    slli    t3, a0, 1
    add     t2, t2, a0
    add     t2, t2, t3
    j       .Lm16_next
    .balign 32
    # 4
    slli    t3, a0, 2
    add     t2, t2, t3
    j       .Lm16_next
    .balign 32
    # 5
    slli    t3, a0, 2
    add     t2, t2, a0
    add     t2, t2, t3
    j       .Lm16_next
    .balign 32
    # 6
    slli    t3, a0, 1
    add     t2, t2, t3
    slli    t3, a0, 2
    add     t2, t2, t3
    j       .Lm16_next
    .balign 32
    # 7 = 8 - 1
    slli    t3, a0, 3
    add     t2, t2, t3
    sub     t2, t2, a0
    j       .Lm16_next
    .balign 32
    # 8
    slli    t3, a0, 3
    add     t2, t2, t3
    j       .Lm16_next
    .balign 32
    # 9
    slli    t3, a0, 3
    add     t2, t2, a0
    add     t2, t2, t3
    j       .Lm16_next
    .balign 32
    # 10 = 8 + 2
    slli    t3, a0, 1
    add     t2, t2, t3
    slli    t3, a0, 3
    add     t2, t2, t3
    j       .Lm16_next
    .balign 32
    # 11 = 8 + 2 + 1
    slli    t3, a0, 3
    add     t2, t2, t3
    slli    t3, a0, 1
    add     t2, t2, t3
    add     t2, t2, a0
    j       .Lm16_next
    .balign 32
    # 12 = 8 + 4
    slli    t3, a0, 2
    add     t2, t2, t3
    slli    t3, a0, 3
    add     t2, t2, t3
    j       .Lm16_next
    .balign 32
    # 13 = 8 + 4 + 1
    slli    t3, a0, 3
    add     t2, t2, t3
    slli    t3, a0, 2
    add     t2, t2, t3
    add     t2, t2, a0
    j       .Lm16_next
    .balign 32
    # 14 = 16 - 2
    slli    t3, a0, 4
    add     t2, t2, t3
    slli    t3, a0, 1
    sub     t2, t2, t3
    j       .Lm16_next
    .balign 32
    # 15 = 16 - 1
    slli    t3, a0, 4
    add     t2, t2, t3
    sub     t2, t2, a0
    j       .Lm16_next

    .globl quiz_net
    .type quiz_net, @function
quiz_net:                       # Q4.12 sine network, table pointer in a1 (leaf function)
    mv      t0, a0              # u (0..4096)
    mv      t1, a1              # p (advances by 2 per hidden unit)
    addi    a2, a1, 16          # end pointer
    addi    a4, a1, 50          # TAB base
    lh      t6, 48(a1)          # B2
    slli    t6, t6, 12          # acc = B2 * 4096
    li      a5, 16384
    li      a6, 32767
.Lm16_netptr:
    auipc   t4, %pcrel_hi(.Lm16_tab)
    addi    t4, t4, %pcrel_lo(.Lm16_netptr)
.Lnet_loop:
    # z = ((W[j] * u) >> 12) + B[j]
    lh      a0, 0(t1)           # W[j]
    mv      a1, t0              # u
    jal     t5, .Lmul16_raw
    srai    t2, t2, 12
    lh      t3, 16(t1)          # B[j]
    add     t2, t2, t3
    add     t2, t2, a5          # t = z + 16384

    bgtz    t2, .Lnet_pos
    lh      a1, 0(a4)           # t <= 0 -> TAB[0]
    j       .Lnet_mul_v
.Lnet_pos:
    ble     t2, a6, .Lnet_in_range
    mv      t2, a6              # clamp to 32767
.Lnet_in_range:
    andi    a1, t2, 1023        # f = t & 1023
    srli    t3, t2, 10          # i = t >> 10
    slli    t3, t3, 1
    add     t3, a4, t3          # &TAB[i]
    lh      a3, 0(t3)           # TAB[i]
    beqz    a1, .Lnet_no_interp
    lh      a0, 2(t3)           # TAB[i+1]
    sub     a0, a0, a3          # TAB[i+1] - TAB[i]
    jal     t5, .Lmul16_raw
    srai    t2, t2, 10
    add     a1, a3, t2          # interpolated activation
    j       .Lnet_mul_v
.Lnet_no_interp:
    mv      a1, a3
.Lnet_mul_v:
    lh      a0, 32(t1)          # V[j]
    jal     t5, .Lmul16_raw
    add     t6, t6, t2          # acc += V[j] * act
    addi    t1, t1, 2
    bne     t1, a2, .Lnet_loop

    srai    a0, t6, 12
    ret
    .size quiz_net, .-quiz_net

    .globl quiz_dfs
    .type quiz_dfs, @function
quiz_dfs:                       # recursive sum of (x ^ m), m = n..0
    mv      t2, a1              # acc = x ^ 0 = x
    beqz    a0, .Ldfs_zero
.Ldfs_rec:
    addi    sp, sp, -16
    sw      ra, 0(sp)
    xor     t0, a0, a1
    add     t2, t2, t0
    addi    a0, a0, -1
    beqz    a0, .Ldfs_bottom
    jal     ra, .Ldfs_rec
    lw      ra, 0(sp)
    addi    sp, sp, 16
    ret
.Ldfs_bottom:
    mv      a0, t2
    lw      ra, 0(sp)
    addi    sp, sp, 16
    ret
.Ldfs_zero:
    mv      a0, a1
    ret
    .size quiz_dfs, .-quiz_dfs
