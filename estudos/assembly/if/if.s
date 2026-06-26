.intel_syntax noprefix


.section .text
.global main
main:
	push rbp
	mov rbp, rsp
	sub rsp, 16
	
	jmp .Lcondicional

.Lcondicional:
	// executando printf("Digite seu numero:");
	lea rdi, [rip + promt_msg]
	xor rax, rax
	call printf@plt
	// executa scanf("%d", *buff);
	lea rdi, [rip + fmt_in]
	lea rsi, [rip + buff]
	xor rax, rax
	call scanf@plt
	// executa printf("Você digitou o numero %d\n", *buff)
	lea rdi, [rip + fmt_out]
	mov rsi, [rip + buff] 
	xor rax, rax
	call printf@plt

	// pula para a flag se for correto
	mov eax, [rip + buff]
	cmp eax, 777
	je .Lcorrect_numer
	jmp .Lfail_number

.Lfail_number:
	lea rdi, [rip + errou]
	xor rax, rax
	call printf@plt

	jmp .Lexit
.Lcorrect_numer:
	lea rdi, [rip + flag_secret]
	xor rax, rax
	call printf@plt

	jmp .Lexit
.Lincorrect_number:
	lea rdi, [rip + fake_flag]
	xor rax, rax
	call printf@plt

.Lexit:
	add rsp, 16
	xor rax, rax
	pop rbp
	ret

.section .bss
buff:
	.space 4

.section .data
flag_secret:
    .byte 0x6b, 0x61, 0x73, 0x6b, 0x61, 0x66, 0x74, 0x61, 0x7b, 0x4e, 0x75, 0x6d, 0x43, 0x6f, 0x6d, 0x70, 0x65, 0x6e, 0x73, 0x61, 0x21, 0x7d, 0x0a, 0x00

.section .rodata
promt_msg:
	.string "Tente acertar o numero: "
fmt_in:
	.string "%d"
fmt_out:
	.string "Voce digitou: %d\n"
errou:
	.string "Ta errado chefe!\n"
fake_flag:
	.string "kaskafta{ta errada viu pae!}\n"
