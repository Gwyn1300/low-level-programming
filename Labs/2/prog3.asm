%include "io64.inc"
extern printf

section .rodata
    two         dq 2.0
    format_out  db "x = %.6f radians", 10, 0

section .data
    a       dq 3.0
    b       dq 1.0
    result  dq 0.0

section .text
global main

main:
    sub rsp, 40

    ; Вычисляем y = (a + b) / 2
    fld qword [rel a]       ; ST0 = a
    fadd qword [rel b]      ; ST0 = a + b
    fdiv qword [rel two]    ; ST0 = (a + b) / 2

    ; Вычисляем atan(y)
    fld1                    ; ST0 = 1, ST1 = y
    fxch st1                ; ST0 = y, ST1 = 1
    fpatan                  ; ST0 = atan(y)

   
    fstp qword [rel result]

    lea rcx, [rel format_out]
    movsd xmm1, [rel result]
    movq rdx, xmm1
    mov eax, 1
    call printf

    add rsp, 40
    xor eax, eax
    ret