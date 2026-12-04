section .data
    s_data:
        times 16 db 0

    c_data:
        dd 1       
        dd 0        
        dd 10       
        dd 0x128e3fb7   

section .text
    global main
    extern access3

main:
    sub rsp, 40

    lea rcx, [rel s_data]   
    lea rdx, [rel c_data]   

    call access3

    add rsp, 40
    xor eax, eax
    ret