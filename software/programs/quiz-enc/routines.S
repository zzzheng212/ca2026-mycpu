// SPDX-License-Identifier: MIT
    .text

    .globl quiz_mk_i
    .type quiz_mk_i, @function
quiz_mk_i:                      # a0=opcode, a1=funct3, a2=rd, a3=rs1, a4=imm
    slli    a1, a1, 12
    slli    a2, a2, 7
    slli    a3, a3, 15
    slli    a4, a4, 20
    or      a0, a0, a1
    or      a0, a0, a2
    or      a0, a0, a3
    or      a0, a0, a4
    ret
    .size quiz_mk_i, .-quiz_mk_i

    .globl quiz_mk_s
    .type quiz_mk_s, @function
quiz_mk_s:                      # a0=funct3, a1=rs1, a2=rs2, a3=imm
    slli    a0, a0, 12
    ori     a0, a0, 0x23
    slli    a1, a1, 15
    slli    a2, a2, 20
    srli    t0, a3, 5
    slli    t0, t0, 25
    andi    t1, a3, 0x1f
    slli    t1, t1, 7
    or      a0, a0, a1
    or      a0, a0, a2
    or      a0, a0, t0
    or      a0, a0, t1
    ret
    .size quiz_mk_s, .-quiz_mk_s

    .globl quiz_mk_b
    .type quiz_mk_b, @function
quiz_mk_b:                      # a0=funct3, a1=rs1, a2=rs2, a3=off
    slli    a0, a0, 12
    ori     a0, a0, 0x63
    slli    a1, a1, 15
    slli    a2, a2, 20
    srli    t0, a3, 12
    slli    t0, t0, 31
    srli    t1, a3, 5
    andi    t1, t1, 0x3f
    slli    t1, t1, 25
    srli    t2, a3, 1
    andi    t2, t2, 0xf
    slli    t2, t2, 8
    srli    t3, a3, 11
    andi    t3, t3, 1
    slli    t3, t3, 7
    or      a0, a0, a1
    or      a0, a0, a2
    or      a0, a0, t0
    or      a0, a0, t1
    or      a0, a0, t2
    or      a0, a0, t3
    ret
    .size quiz_mk_b, .-quiz_mk_b

    .globl quiz_mk_j
    .type quiz_mk_j, @function
quiz_mk_j:                      # a0=rd, a1=off
    slli    a0, a0, 7
    ori     a0, a0, 0x6f
    srli    t0, a1, 20
    slli    t0, t0, 31
    srli    t1, a1, 1
    andi    t1, t1, 0x3ff
    slli    t1, t1, 21
    srli    t2, a1, 11
    andi    t2, t2, 1
    slli    t2, t2, 20
    srli    t3, a1, 12
    andi    t3, t3, 0xff
    slli    t3, t3, 12
    or      a0, a0, t0
    or      a0, a0, t1
    or      a0, a0, t2
    or      a0, a0, t3
    ret
    .size quiz_mk_j, .-quiz_mk_j

    .globl quiz_mk_u
    .type quiz_mk_u, @function
quiz_mk_u:                      # a0=opcode, a1=rd, a2=imm20
    slli    a1, a1, 7
    slli    a2, a2, 12
    or      a0, a0, a1
    or      a0, a0, a2
    ret
    .size quiz_mk_u, .-quiz_mk_u
