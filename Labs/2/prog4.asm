%include "io64.inc"
extern printf

section .rodata
    one         dq 1.0
    three       dq 3.0
    ln2         dq 0.6931471805599453
    fmt_yes     db "Condition is TRUE", 10, 0
    fmt_no      db "Condition is FALSE", 10, 0
    fmt_error   db "Invalid logarithm argument", 10, 0

section .data
    x           dq 1.0
    y           dq 0.1
    a           dq 2.0
    arg         dq 0.0
    ln_result   dq 0.0
    rhs         dq 0.0

section .text
global main

main:
    sub rsp, 40

    ; arg = sin(-x) + a
    fld qword [rel x]
    fchs
    fsin
    fadd qword [rel a]
    fstp qword [rel arg]

    ; Проверяем, что arg > 0
    fld qword [rel arg]
    ftst
    fstsw ax
    sahf
    fstp st0
    jbe .invalid

    ; ln(arg) = log2(arg) * ln(2)
    fldln2
    fld qword [rel arg]
    fyl2x
    fstp qword [rel ln_result]

    ; rhs = (ln_result)^3
    fld qword [rel ln_result]
    fld st0
    fmulp st1, st0
    fld qword [rel ln_result]
    fmulp st1, st0
    fstp qword [rel rhs]

    ; Проверяем y < rhs
    fld qword [rel rhs]
    fld qword [rel y]
    fcomip st0, st1
    fstp st0
    ja .yes

.no:
    lea rcx, [rel fmt_no]
    call printf
    jmp .exit

.yes:
    lea rcx, [rel fmt_yes]
    call printf
    jmp .exit

.invalid:
    lea rcx, [rel fmt_error]
    call printf

.exit:
    add rsp, 40
    xor eax, eax
    ret