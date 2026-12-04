
; ============================================
; Hadamard matrix
; Windows x86-64
; NASM + MinGW GCC
; ============================================

section .rdata
    fmt_input   db "%d", 0
    fmt_prompt  db "Enter N (0..10): ", 0
    fmt_char    db "%c ", 0
    fmt_newline db 10, 0
    fmt_title   db "Hadamard matrix:", 10, 0
    fmt_error   db "Invalid input or memory allocation error", 10, 0

section .text

global main

extern printf
extern scanf
extern malloc
extern free

main:

    ; ----------------------------------------
    ; Стандартный кадр стека
    ; ----------------------------------------

    push rbp
    mov rbp, rsp

    ; Сохранение регистров
    push rbx
    push rsi
    push rdi
    push r12

    ; Локальные переменные и shadow space
    sub rsp, 80

    ; [rbp-40] N
    ; [rbp-44] size
    ; R12     pointer
    ; RBX     size
    ; RSI     i
    ; RDI     j
    ;
    ; [rsp ... rsp+31] shadow space

    ; ----------------------------------------
    ; Ввод N
    ; ----------------------------------------

    lea rcx, [rel fmt_prompt]
    xor eax, eax
    call printf

    lea rcx, [rel fmt_input]
    lea rdx, [rbp-40]
    xor eax, eax
    call scanf

    cmp eax, 1
    jne input_error

    ; Проверка диапазона

    mov eax, [rbp-40]

    cmp eax, 0
    jl input_error

    cmp eax, 10
    jg input_error

    ; ----------------------------------------
    ; size = 2^N
    ; ----------------------------------------

    mov ecx, [rbp-40]

    mov eax, 1
    shl eax, cl

    mov ebx, eax

    mov [rbp-44], ebx

    ; ----------------------------------------
    ; size_arr = size * size
    ; ----------------------------------------

    mov eax, ebx
    imul rax, rax

    ; malloc(size_arr)

    mov rcx, rax
    call malloc

    test rax, rax
    jz input_error

    ; Сохраняем адрес массива

    mov r12, rax

    ; ----------------------------------------
    ; Заполнение матрицы
    ; ----------------------------------------

    xor esi, esi

row_fill:

    cmp esi, ebx
    jge print_matrix

    xor edi, edi

col_fill:

    cmp edi, ebx
    jge next_row_fill

    ; index = i * size + j

    mov r10d, esi
    imul r10d, ebx
    add r10d, edi

    ; x = i AND j

    mov eax, esi
    and eax, edi

    ; parity = 0

    xor ecx, ecx

bit_loop:

    test eax, eax
    jz bit_loop_end

    test eax, 1
    jz bit_next

    xor ecx, 1

bit_next:

    shr eax, 1
    jmp bit_loop

bit_loop_end:

    ; Чётная чётность -> '+'

    test ecx, 1
    jnz write_minus

    mov byte [r12+r10], '+'
    jmp next_col_fill

write_minus:

    mov byte [r12+r10], '-'

next_col_fill:

    inc edi
    jmp col_fill

next_row_fill:

    inc esi
    jmp row_fill

    ; ----------------------------------------
    ; Вывод матрицы
    ; ----------------------------------------

print_matrix:

    lea rcx, [rel fmt_title]
    xor eax, eax
    call printf

    xor esi, esi

row_print:

    cmp esi, ebx
    jge program_end

    xor edi, edi

col_print:

    cmp edi, ebx
    jge next_row_print

    ; index = i * size + j

    mov r10d, esi
    imul r10d, ebx
    add r10d, edi

    ; Получаем символ

    movzx edx, byte [r12+r10]

    ; printf("%c ", symbol)

    lea rcx, [rel fmt_char]
    xor eax, eax
    call printf

    inc edi
    jmp col_print

next_row_print:

    lea rcx, [rel fmt_newline]
    xor eax, eax
    call printf

    inc esi
    jmp row_print

    ; ----------------------------------------
    ; Освобождение памяти
    ; ----------------------------------------

program_end:

    mov rcx, r12
    call free

    xor eax, eax
    jmp exit_program

input_error:

    lea rcx, [rel fmt_error]
    xor eax, eax
    call printf

    mov eax, 1

    ; ----------------------------------------
    ; Завершение программы
    ; ----------------------------------------

exit_program:

    add rsp, 80

    pop r12
    pop rdi
    pop rsi
    pop rbx

    mov rsp, rbp
    pop rbp

    ret
