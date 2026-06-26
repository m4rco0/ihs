.intel_syntax noprefix

// gcc -Wall ler_escrever_arq.s -o ler_escrever_arq.elf -g

.section .text
.global main
main:
	//prologue
	push rbp
	mov rbp, rsp
	push rbx
	push r12
	sub rsp, 16

	// abrindo arquivo fopen("image2ascii.input", "r");
	// com perimissão de leitura
	lea rdi, [rip + input_file]
	lea rsi, [rip + input_mode]
	call fopen@plt

	// salva o FILE *file no rbx e limpa o r12
	mov rbx, rax
	xor r12, r12

// Função para ler todas as cores
.Lcores_loop:
	// verifica se r12 == 16 
	//		se sim, pula para .Lcores_done
	cmp r12, 16
	je .Lcores_done

	// Vamos utilizar o fscanf(*FILE, "%x", &val) 
	// 		- *FILE é o ponteiro para o arquivo do fopen
	//		- "%x" vai ser um valor hexadecimal
	//      - &val é um valor temporario 
	mov rdi, rbx
	lea rsi, [rip + fmt_hex]
	lea rdx, [rip + tmp_val]
	xor eax, eax
	call fscanf@plt
	
	// Se o fscanf foi feito corretamente, o valor do eax vai ser  1
	// caso contrario, vamos para .LerrorRead
	cmp eax, 1
	jne .LerrorRead

	//  Vamos salvar o valor de cada hexadecimal na memória
	// o eax vai receber o ponteiro do valor temporario 
	mov eax, dword ptr [rip + tmp_val]
	
	// pegamos o espaço de memória que queremos armazenar que está paleta com espaço de 16 bits
	lea rcx, [rip + paleta]
	
	// usaremos o r12 que é nosso incrementador para salvar no local certo da memória
	mov byte ptr [rcx + r12], al

	// diminuimos 1 do r12 e voltamos para o topo
	inc r12
	jmp .Lcores_loop



// Função após armazenarmos o hexadecimal de cores

.Lcores_done:
	// printamos "Cores: "
	lea rdi, [rip + fmt_cores]
    xor eax, eax
    call printf@plt

	// começaremos agora do r12 = 0 para r12 = 16
    xor r12, r12

// Loop reverso para printar as cores
.Lprintar_cores:

	// se r12 == 16 printa a quebra de linha no .Lprintar_cores_done
	cmp r12, 16
	je .Lprintar_cores_done

	// lemo
	lea rdi, [rip + fmt_cores_hex]
	lea rax, [rip + paleta]
	movzx esi, byte ptr [rax + r12]
	xor eax, eax
	call printf@plt
	inc r12
	jmp .Lprintar_cores


.Lprintar_cores_done:
	lea rdi, [rip + fmt_newline]
	xor eax, eax
	call printf@plt

	jmp .Ldone
.Ldone:
	add rsp, 16
	pop rbx
	pop r12
	mov rbp, rsp
	pop rbp
	ret

.LerrorFile:
    call printf@plt

	jmp .Ldone

.LerrorRead:
	lea rdi, [rip + fmt_error_read]
	xor eax, eax

	call printf@plt
	mov eax, 1
	jmp .Ldone

.section .rodata
input_file:
	.string "image2ascii.input"
input_mode:
	.string "r"
output_file:
	.string "image2ascii.output"
output_mode:
	.string "w"

fmt_newline:
	.string "\n"
fmt_error_file:
	.string "Erro em ler arquivo\n"
fmt_hex:
	.string "%x"
fmt_cores:
	.string "Cores: \n"
fmt_cores_hex:
	.string "%x "
fmt_error_read:
	.string "Erro em ler o arquivo\n"
.section .data
paleta:
	.space 16
tmp_val:
	.long 0