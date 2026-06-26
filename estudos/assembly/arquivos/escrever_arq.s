.intel_syntax noprefix


.section .text
.global main
main:
    push rbx
    mov rbp, rsp

    sub rsp, 8
    push rbp
    // carregando parametros fopen("nome_arq", "mode")
    lea rdi, [rip + nome_arq]
    lea rsi, [rip + mode]

    call fopen@plt

    test rax, rax
    jz .Lerro_abrir_arq


    mov rbx ,rax
    // Printando se o arquivo foi aberto
    lea rdi, [rip + abriu_arq]
    lea rsi, [rip + nome_arq]
    xor eax, eax
    call printf@plt

    mov rdi, rbx
    lea rsi,  [rip + mensagem_arquivo]
    xor eax, eax
    call fprintf@plt


    // fechando o arquivo com fclose(FILE *f)
    mov rdi, rbx
    call fclose@plt

    test rax, rax
    jnz .Lerro_abrir_arq
    
       lea rdi, [rip + arquivo_fechado]
    lea rsi, [rip + nome_arq]
    xor eax, eax 

    call printf@plt
.Ldone:
    pop rbx
    add rsp, 8
    mov rsp, rbp
    pop rbp

    ret

.Lerro_abrir_arq:
    lea rdi, [rip + erro_abrir_arq]
    lea rsi, [rip + nome_arq]
    xor eax, eax
    call printf@plt
    pop rbx
    mov eax, 1
    leave
    ret

.section .rodata
// =============== Strings de leitura de arquivos
nome_arq:
    .string "example.txt"
mode:
    .string "w"


// =============== Arq aberto com sucesso
abriu_arq:
    .string "Arquivo foi aberto com sucesso com nome de: %s\n"
// =============== Falha em abrir arquivo

erro_abrir_arq:
    .string "Não foi possivel abrir o arquivo %"

fmt_arq:
    .string "0x%x\n"
// =============== Fechou arquivo 
arquivo_fechado:
    .string "Terminou de fechar o arquivo: %s\n"

fmt_hello:
    .string "%s"
mensagem_arquivo:
    .string "Hello, world!\n"

