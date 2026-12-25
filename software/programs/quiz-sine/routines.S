// SPDX-License-Identifier: MIT
    .text

    .globl quiz_f32_to_bf16
    .type quiz_f32_to_bf16, @function
quiz_f32_to_bf16:               # a0 = BF16 of binary32 a0 (round to nearest even)
    srli    t0, a0, 16
    andi    t0, t0, 1
    li      t1, 0x7fff
    add     t0, t0, t1
    add     a0, a0, t0
    srli    a0, a0, 16
    ret
    .size quiz_f32_to_bf16, .-quiz_f32_to_bf16

    .globl quiz_fold
    .type quiz_fold, @function
quiz_fold:                      # a0 = r (0..1024), a1 = neg (0..1)
    srli    a1, a0, 11
    andi    a1, a1, 1
    andi    a0, a0, 2047
    li      t0, 1024
    bleu    a0, t0, 1f
    li      t1, 2048
    sub     a0, t1, a0
1:
    ret
    .size quiz_fold, .-quiz_fold

    .globl quiz_mulq15
    .type quiz_mulq15, @function
quiz_mulq15:                    # a0 = (a0 * a1) >> 15 unsigned
    bltu    a1, a0, 0f
    mv      t0, a0
    mv      a0, a1
    mv      a1, t0
0:
    mv      t0, a0
    li      a0, 0
    beqz    a1, 2f
1:
    andi    t1, a1, 1
    beqz    t1, 3f
    add     a0, a0, t0
3:
    slli    t0, t0, 1
    srli    a1, a1, 1
    bnez    a1, 1b
2:
    srli    a0, a0, 15
    ret
    .size quiz_mulq15, .-quiz_mulq15

    .globl quiz_sinq
    .type quiz_sinq, @function
quiz_sinq:                      # A=51421, B=20922, C=2269
    addi    sp, sp, -16
    sw      ra, 12(sp)
    sw      s0, 8(sp)
    sw      s1, 4(sp)

    slli    s0, a0, 5           # u = x << 5
    mv      a0, s0
    mv      a1, s0
    call    quiz_mulq15
    mv      s1, a0              # s1 = u2 = (u * u) >> 15

    li      a0, 2269            # C
    mv      a1, s1
    call    quiz_mulq15
    li      t0, 20922           # B
    sub     a1, t0, a0          # t = B - ((C * u2) >> 15)

    mv      a0, s1
    call    quiz_mulq15
    li      t0, 51421           # A
    sub     a1, t0, a0          # t = A - ((u2 * t) >> 15)

    mv      a0, s0
    call    quiz_mulq15         # p = (u * t) >> 15

    lw      s1, 4(sp)
    lw      s0, 8(sp)
    lw      ra, 12(sp)
    addi    sp, sp, 16
    ret
    .size quiz_sinq, .-quiz_sinq
