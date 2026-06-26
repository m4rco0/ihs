.intel_syntax noprefix

.section .text
.global main
main:
	push rbp
	mov rbp, rsp

	sub rsp, 8
	push r12
	//abrir arquivo com fopen("filename", "r");
	lea rdi, [rip + filename]
	mov rsi, [rip + mode]

	call fopen@plt

	test rax, rax
	jz .Lerr

	mov r12, rax

.Lread_loop:
	// lendo um caractere com fgets(str *buffer, 256, )
	lea rdi, [rip + buffer]
	mov rsi, 256
	mov rdx, r12
	call fgets@plt

	test rax, rax
	jz .Ldone

	lea rdi, [rip + fmt]
	lea rsi, [rip + buffer]
	mov rdx, r12
	xor rax, rax 
	call printf@plt



.Lerr:
	lea rdi, [rip + err_msg]
	xor eax, eax
	call printf@plt
	mov eax, 1

.Ldone:
	mov rdi, r12
	call fclose@plt

	xor eax, eax
	jmp .Lexit

.Lexit:
	add rsp, 8
	pop r12
	pop rbp
	ret

.section .rodata
filename:
	.string "input.txt"
mode:
	.string "r"
fmt:
	.string "%s"
err_msg:
	.string "Erro em abrir o arquivo.\n"
write_msg:
	.string "Hello, world!\n"

.section .bss
buffer:
	.space 256
vector_color:
	.4byte
