%include "io64.inc"
extern scanf
extern printf

section .rodata
    eps         dd 0.000001
    format_in   db "%f", 0
    format_out  db "e^x = %.7f", 10, 0
    one      dd 1.0
    abs_mask dd 0x7fffffff

section .data
    x       dd 0.0
    u       dd 1.0
    s       dd 1.0
    k       dd 1.0


section .text
global main

main:
    ; Выравнивание стека и shadow space для Windows x64
    sub rsp, 40

    ; Ввод x
    PRINT_STRING "Enter x: "
    lea rcx, [rel format_in]
    lea rdx, [rel x]
    call scanf

    ; u = 1, s = 1, k = 1
    movss xmm0, [rel u]
    movss xmm1, [rel s]
    movss xmm2, [rel x]
    movss xmm3, [rel k]

.loop:
    
    mulss xmm0, xmm2
    divss xmm0, xmm3

    
    addss xmm1, xmm0

    movd eax, xmm0

    and eax, 0x7fffffff

    ; Возвращаем биты в XMM4
    movd xmm4, eax

    ; Проверяем |u| < eps
    ucomiss xmm4, [rel eps]
    jb .done

    addss xmm3, [rel one]

    jmp .loop

.done:
    ; Вывод s как double для printf
    cvtss2sd xmm1, xmm1
    lea rcx, [rel format_out]
    movq rdx, xmm1
    mov eax, 1
    call printf

    add rsp, 40
    xor eax, eax
    ret


    