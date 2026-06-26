.intel_syntax noprefix
.global main

main:
    push rbp
    mov rbp, rsp
    push rbx        
    push r12
    push r13
    push r14
    push r15
    sub rsp, 8

    mov r13, rdi  
    mov r14, rsi  
    cmp R13, 2 
    jl .LerrorArgs


    mov rdi, [r14 + 8]
    lea rsi, [rip + fmt_padi_test]
    xor rax, rax
    call printf@plt

.Ldone:
    mov rdi, rbx
    call fclose@plt
    mov rdi, r15
    call fclose@plt
    xor eax, eax
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    leave
    ret

.LerrorArgs:
    lea rdi, [rip + fmt_error_args]
    mov rsi, [r14]      
    xor eax, eax
    call printf@plt
    mov eax, 1
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    leave
    ret

.LerrorFile:
    lea rdi, [rip + fmt_error_file]
    xor eax, eax
    call printf@plt
    mov eax, 1
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    leave
    ret

.section .rodata

input_mode:      .string "r"
output_mode:     .string "w"
fmt_error_args:  .string "Uso: %s <text>\n"
fmt_error_file:  .string "Erro ao abrir arquivo!\n"
fmt_padi_test:   .string "O padilha é : %s\n"
