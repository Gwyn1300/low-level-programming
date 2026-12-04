
; ============================================
; Hadamard matrix
; Windows x86-32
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

    push ebp
    mov ebp, esp

    ; Сохранение регистров
    push ebx
    push esi
    push edi

    ; Локальные переменные
    sub esp, 24

    ; [ebp-16] N
    ; [ebp-20] size
    ; [ebp-24] size_arr
    ; [ebp-28] i
    ; [ebp-32] j
    ; [ebp-36] pointer

    ; ----------------------------------------
    ; Ввод N
    ; ----------------------------------------

    push dword fmt_prompt
    call printf
    add esp, 4

    push dword [ebp-16]
    ; Адрес N будет записан ниже корректно
    add esp, 4

    lea eax, [ebp-16]
    push eax
    push dword fmt_input
    call scanf
    add esp, 8

    cmp eax, 1
    jne input_error

    ; Проверка диапазона N
    mov eax, [ebp-16]

    cmp eax, 0
    jl input_error

    cmp eax, 10
    jg input_error

    ; ----------------------------------------
    ; size = 2^N
    ; ----------------------------------------

    mov ecx, [ebp-16]

    mov eax, 1
    shl eax, cl

    mov [ebp-20], eax

    ; ----------------------------------------
    ; size_arr = size * size
    ; ----------------------------------------

    imul eax, eax

    mov [ebp-24], eax

    ; ----------------------------------------
    ; Выделение памяти через malloc
    ; ----------------------------------------

    push dword [ebp-24]
    call malloc
    add esp, 4

    test eax, eax
    jz input_error

    mov [ebp-36], eax

    ; ----------------------------------------
    ; Заполнение матрицы
    ; ----------------------------------------

    mov esi, 0

row_fill:

    cmp esi, [ebp-20]
    jge print_matrix

    mov edi, 0

col_fill:

    cmp edi, [ebp-20]
    jge next_row_fill

    ; Индекс элемента:
    ; index = i * size + j

    mov eax, esi
    imul eax, [ebp-20]
    add eax, edi

    mov ebx, [ebp-36]

    ; x = i AND j

    mov edx, esi
    and edx, edi

    ; parity = 0

    xor ecx, ecx

bit_loop:

    test edx, edx
    jz bit_loop_end

    test edx, 1
    jz bit_next

    xor ecx, 1

bit_next:

    shr edx, 1
    jmp bit_loop

bit_loop_end:

    ; Если количество единиц чётное,
    ; записываем '+'

    test ecx, 1
    jnz write_minus

    mov byte [ebx+eax], '+'
    jmp next_col_fill

write_minus:

    mov byte [ebx+eax], '-'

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

    push dword fmt_title
    call printf
    add esp, 4

    mov esi, 0

row_print:

    cmp esi, [ebp-20]
    jge program_end

    mov edi, 0

col_print:

    cmp edi, [ebp-20]
    jge next_row_print

    ; index = i * size + j

    mov eax, esi
    imul eax, [ebp-20]
    add eax, edi

    mov ebx, [ebp-36]

    ; Получаем символ
    movzx eax, byte [ebx+eax]

    ; printf("%c ", symbol)

    push eax
    push dword fmt_char
    call printf
    add esp, 8

    inc edi
    jmp col_print

next_row_print:

    push dword fmt_newline
    call printf
    add esp, 4

    inc esi
    jmp row_print

    ; ----------------------------------------
    ; Освобождение памяти
    ; ----------------------------------------

program_end:

    push dword [ebp-36]
    call free
    add esp, 4

    xor eax, eax
    jmp exit_program

input_error:

    push dword fmt_error
    call printf
    add esp, 4

    mov eax, 1

    ; ----------------------------------------
    ; Завершение программы
    ; ----------------------------------------

exit_program:

    add esp, 24

    pop edi
    pop esi
    pop ebx

    mov esp, ebp
    pop ebp

    ret
