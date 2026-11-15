%include "io64.inc"
extern printf

section .rodata
    a       dd 1.0, 2.0, 3.0, 0.0
    b       dd 4.0, 5.0, 6.0, 0.0
    one     dd 1.0
    fmt     db "Scalar SSE: %.8f", 10, "Vector SSE: %.8f", 10, 0

section .data
    dot_tmp     dd 0.0
    norm_a      dd 0.0
    norm_b      dd 0.0
    result_s    dd 0.0
    result_v    dd 0.0

section .text
global main

main:
    sub rsp, 40

; =========================================
; Скалярные инструкции SSE
; =========================================

    ; Скалярное произведение a * b
    movss xmm0, [rel a]
    mulss xmm0, [rel b]

    movss xmm1, [rel a + 4]
    mulss xmm1, [rel b + 4]
    addss xmm0, xmm1

    movss xmm1, [rel a + 8]
    mulss xmm1, [rel b + 8]
    addss xmm0, xmm1

    movss [rel dot_tmp], xmm0

    ; Длина вектора a
    movss xmm0, [rel a]
    mulss xmm0, [rel a]

    movss xmm1, [rel a + 4]
    mulss xmm1, [rel a + 4]
    addss xmm0, xmm1

    movss xmm1, [rel a + 8]
    mulss xmm1, [rel a + 8]
    addss xmm0, xmm1

    sqrtss xmm0, xmm0
    movss [rel norm_a], xmm0

    ; Длина вектора b
    movss xmm0, [rel b]
    mulss xmm0, [rel b]

    movss xmm1, [rel b + 4]
    mulss xmm1, [rel b + 4]
    addss xmm0, xmm1

    movss xmm1, [rel b + 8]
    mulss xmm1, [rel b + 8]
    addss xmm0, xmm1

    sqrtss xmm0, xmm0

    ; cos = (a * b) / (|a| * |b|)
    mulss xmm0, [rel norm_a]
    movss xmm1, [rel dot_tmp]
    divss xmm1, xmm0

    movss [rel result_s], xmm1

; =========================================
; Векторные инструкции SSE
; =========================================

    ; Скалярное произведение векторов
    movups xmm0, [rel a]
    dpps xmm0, [rel b], 0x71
    movss [rel dot_tmp], xmm0

    ; Длина вектора a
    movups xmm0, [rel a]
    dpps xmm0, xmm0, 0x71
    sqrtss xmm0, xmm0
    movss [rel norm_a], xmm0

    ; Длина вектора b
    movups xmm0, [rel b]
    dpps xmm0, xmm0, 0x71
    sqrtss xmm0, xmm0
    mulss xmm0, [rel norm_a]

    ; cos = (a * b) / (|a| * |b|)
    movss xmm1, [rel dot_tmp]
    divss xmm1, xmm0
    movss [rel result_v], xmm1

; =========================================
; Вывод результатов
; =========================================

    lea rcx, [rel fmt]

    cvtss2sd xmm1, [rel result_s]
    cvtss2sd xmm2, [rel result_v]

    movq rdx, xmm1
    movq r8, xmm2
    mov eax, 2
    call printf

    add rsp, 40
    xor eax, eax
    ret