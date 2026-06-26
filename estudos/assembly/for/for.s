.intel_syntax noprefix


.section .text

.global main
main:
	push rbp
	mov rbp, rsp
	push rbx
	sub rsp, 16
	mov rbx, 1

	jmp .Lloop_start



.Lloop_start:
	lea rdi, [rip + fmt]
	mov rsi, rbx
	xor eax, eax
	call printf@plt

	inc rbx

	cmp rbx, 6
	jle .Lloop_start

	jmp .Ldone

.Ldone:
	pop rbx
	xor eax, eax
	mov rsp, rbp
	pop rbp
	ret
.section .rodata
fmt:
	.string "%d\n"
