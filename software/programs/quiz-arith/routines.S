// SPDX-License-Identifier: MIT
    .text

    .globl quiz_mulu
    .type quiz_mulu, @function
quiz_mulu:                      # a0 = a * b modulo 2^32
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
    ret
    .size quiz_mulu, .-quiz_mulu

    .globl quiz_qmul15
    .type quiz_qmul15, @function
quiz_qmul15:                    # a0 = a * b in Q15, rounded, tie away from zero
    xor     t2, a0, a1
    srai    t2, t2, 31
    srai    t0, a0, 31
    xor     a0, a0, t0
    sub     t0, a0, t0
    srai    t1, a1, 31
    xor     a1, a1, t1
    sub     a1, a1, t1
    bltu    a1, t0, 0f
    mv      t3, t0
    mv      t0, a1
    mv      a1, t3
0:
    li      a0, 0
    beqz    a1, 2f
1:
    andi    t3, a1, 1
    beqz    t3, 3f
    add     a0, a0, t0
3:
    slli    t0, t0, 1
    srli    a1, a1, 1
    bnez    a1, 1b
2:
    li      t3, 16384
    add     a0, a0, t3
    srli    a0, a0, 15
    xor     a0, a0, t2
    sub     a0, a0, t2
    ret
    .size quiz_qmul15, .-quiz_qmul15

    .globl quiz_udivmod
    .type quiz_udivmod, @function
quiz_udivmod:                   # a0 = n / d, a1 = n % d (unsigned, d != 0)
    mv      t1, a1
    bltu    a0, t1, 4f
    mv      t0, a0
    li      a0, 0
    li      t2, 1
    srli    t3, t0, 1
1:
    bltu    t3, t1, 2f
    slli    t1, t1, 1
    slli    t2, t2, 1
    j       1b
2:
    bltu    t0, t1, 3f
    sub     t0, t0, t1
    or      a0, a0, t2
3:
    srli    t1, t1, 1
    srli    t2, t2, 1
    bnez    t2, 2b
    mv      a1, t0
    ret
4:
    mv      a1, a0
    li      a0, 0
    ret
    .size quiz_udivmod, .-quiz_udivmod

    .globl quiz_isqrt
    .type quiz_isqrt, @function
quiz_isqrt:                     # a0 = floor(sqrt(x)), a1 = x - a0 * a0
    mv      a1, a0
    li      a0, 0
    li      t0, 1
    slli    t0, t0, 30
1:
    add     t1, a0, t0
    srli    a0, a0, 1
    bltu    a1, t1, 2f
    sub     a1, a1, t1
    add     a0, a0, t0
2:
    srli    t0, t0, 2
    bnez    t0, 1b
    ret
    .size quiz_isqrt, .-quiz_isqrt

    .globl quiz_smin
    .type quiz_smin, @function
quiz_smin:
    slt     t0, a1, a0
    sub     t0, zero, t0
    xor     t1, a0, a1
    and     t1, t1, t0
    xor     a0, a0, t1
    ret
    .size quiz_smin, .-quiz_smin

    .globl quiz_clz5
    .type quiz_clz5, @function
quiz_clz5:
    li      t0, 0
    srli    t1, a0, 16
    bnez    t1, 1f
    addi    t0, t0, 16
    slli    a0, a0, 16
1:
    srli    t1, a0, 24
    bnez    t1, 2f
    addi    t0, t0, 8
    slli    a0, a0, 8
2:
    srli    t1, a0, 28
    bnez    t1, 3f
    addi    t0, t0, 4
    slli    a0, a0, 4
3:
    srli    t1, a0, 30
    bnez    t1, 4f
    addi    t0, t0, 2
    slli    a0, a0, 2
4:
    srli    t1, a0, 31
    bnez    t1, 5f
    addi    t0, t0, 1
5:
    mv      a0, t0
    ret
    .size quiz_clz5, .-quiz_clz5
