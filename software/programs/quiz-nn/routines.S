// SPDX-License-Identifier: MIT
    .text

    .globl quiz_rank
    .type quiz_rank, @function
quiz_rank:                      # a0 = p * 1197 + o (1197 = 19 * 63)
    slli    t0, a0, 4           # 16p
    slli    t1, a0, 1           # 2p
    add     t0, t0, t1          # 18p
    add     t0, t0, a0          # 19p
    slli    t1, t0, 6           # 1216p
    sub     t0, t1, t0          # 1197p
    add     a0, t0, a1
    ret
    .size quiz_rank, .-quiz_rank

    .globl quiz_slot
    .type quiz_slot, @function
quiz_slot:                      # a0 = quiz_states + 130 * i
    slli    t0, a0, 7           # 128i
    slli    t1, a0, 1           # 2i
    add     t0, t0, t1          # 130i
    lui     a0, %hi(quiz_states)
    addi    a0, a0, %lo(quiz_states)
    add     a0, a0, t0
    ret
    .size quiz_slot, .-quiz_slot

    .globl quiz_state_copy
    .type quiz_state_copy, @function
quiz_state_copy:                # copy 130 bytes (32 words + 1 halfword), dst=a0, src=a1
    slli    t0, a0, 7
    slli    t1, a0, 1
    add     t0, t0, t1
    slli    t2, a1, 7
    slli    t3, a1, 1
    add     t2, t2, t3
    lui     t4, %hi(quiz_states)
    addi    t4, t4, %lo(quiz_states)
    add     a0, t4, t0          # dst_ptr
    add     a1, t4, t2          # src_ptr
    addi    t5, a1, 128         # end of 32 words
1:
    lw      t0, 0(a1)
    lw      t1, 4(a1)
    lw      t2, 8(a1)
    lw      t3, 12(a1)
    sw      t0, 0(a0)
    sw      t1, 4(a0)
    sw      t2, 8(a0)
    sw      t3, 12(a0)
    addi    a1, a1, 16
    addi    a0, a0, 16
    bne     a1, t5, 1b
    lhu     t0, 0(a1)
    sh      t0, 0(a0)
    ret
    .size quiz_state_copy, .-quiz_state_copy

    .globl quiz_mul16
    .type quiz_mul16, @function
quiz_mul16:                     # a0 = a * b, b in [-4096, 4096]
    bgez    a1, 0f
    sub     a0, zero, a0
    sub     a1, zero, a1
0:
    mv      t0, a0
    li      a0, 0
    beqz    a1, 2f
1:
    andi    t1, a1, 1
    sub     t1, zero, t1
    and     t1, t1, t0
    add     a0, a0, t1
    slli    t0, t0, 1
    srli    a1, a1, 1
    bnez    a1, 1b
2:
    ret
    .size quiz_mul16, .-quiz_mul16

    .globl quiz_net
    .type quiz_net, @function
quiz_net:                       # a0 = u (Q4.12), a1 = p (58 int16_t)
    addi    sp, sp, -32
    sw      ra, 28(sp)
    sw      s0, 24(sp)
    sw      s1, 20(sp)
    sw      s2, 16(sp)
    sw      s3, 12(sp)
    sw      s4, 8(sp)
    sw      s5, 4(sp)

    mv      s0, a0              # s0 = u
    mv      s1, a1              # s1 = p
    lh      s2, 48(s1)          # p[24] = B2
    slli    s2, s2, 12          # s2 = acc = B2 * 4096
    li      s3, 0               # s3 = byte offset 2*j (0..14)
    li      s4, 16
1:
    add     t0, s1, s3
    lh      a0, 0(t0)           # W[j]
    mv      a1, s0              # u
    call    quiz_mul16
    srai    a0, a0, 12          # (W[j] * u) >> 12
    add     t0, s1, s3
    lh      t1, 16(t0)          # B[j]
    add     a0, a0, t1          # z
    li      t2, 16384
    add     t1, a0, t2          # t = z + 16384
    bgez    t1, 2f
    li      t1, 0
2:
    li      t2, 32767
    ble     t1, t2, 3f
    mv      t1, t2
3:
    srli    t2, t1, 10          # i = t >> 10
    andi    a1, t1, 1023        # f = t & 1023
    slli    t2, t2, 1           # 2 * i
    add     t2, t2, s1
    lh      s5, 50(t2)          # tab[i]
    lh      t3, 52(t2)          # tab[i + 1]
    sub     a0, t3, s5          # tab[i + 1] - tab[i]
    call    quiz_mul16
    srai    a0, a0, 10
    add     a1, s5, a0          # act = tab[i] + (((tab[i+1]-tab[i])*f) >> 10)
    add     t0, s1, s3
    lh      a0, 32(t0)          # V[j]
    call    quiz_mul16
    add     s2, s2, a0          # acc += V[j] * act

    addi    s3, s3, 2
    bne     s3, s4, 1b

    srai    a0, s2, 12          # return acc >> 12

    lw      s5, 4(sp)
    lw      s4, 8(sp)
    lw      s3, 12(sp)
    lw      s2, 16(sp)
    lw      s1, 20(sp)
    lw      s0, 24(sp)
    lw      ra, 28(sp)
    addi    sp, sp, 32
    ret
    .size quiz_net, .-quiz_net

    .globl quiz_dfs
    .type quiz_dfs, @function
quiz_dfs:                       # recursive, 16-byte frame per level
    beqz    a0, 1f
    addi    sp, sp, -16
    sw      ra, 12(sp)
    xor     t0, a1, a0
    sw      t0, 0(sp)
    addi    a0, a0, -1
    call    quiz_dfs
    lw      t0, 0(sp)
    lw      ra, 12(sp)
    addi    sp, sp, 16
    add     a0, a0, t0
    ret
1:
    mv      a0, a1
    ret
    .size quiz_dfs, .-quiz_dfs
