.intel_syntax noprefix

// gcc -Wall -O3 ./image2ascii.s -o image2ascii 

.section .text
.global main
main:
 // iniciando a pilha do programa
	push rbp
	mov rbp, rsp
	push rbx
	push r12 	 
	push r13 	
	push r14
	push r15
	sub rsp, 8
	/* Pegando os valores de agrc e argv
		 r12 = argc
		 r13 = *argv
		 assim vamos ler os valores somando de argv assim:
		 r13 -> ./nome_programa
		 r13 + 8 -> image2ascii.input 
		 r13 + 16 -> image2ascii.output
	*/
	mov r12, rdi
	mov r13, rsi

 // teste para ver se os argumentos foram maior que 3 
	cmp r12, 3
	jl LerrorArgs

	/* abrindo o primeiro arquivo
			fopen(argv[1], "r")
			r14 <- (image2ascii.input, r)
	*/
	mov rdi, [r13 + 8]
	lea rsi, [rip + input_mode]
	call fopen@plt
	test rax, rax
	jz LerrorFile
	mov r14, rax
	xor r12, r12

	/* abrind o arquivo de saida
			fopen(argv[2], "w")
			r15 <- (image2ascii.output, w)
	*/
	mov rdi, [r13 + 16]
	lea rsi, [rip + output_mode]
	call fopen@plt
	test rax, rax
	jz LerrorFile
	mov r15, rax

// vamos utiliar o r12 como contador, então limpamos eele inicialmente
	xor r12, r12

/* 
Nesta função executar o loop para ler a paleta de cores utilizadas para construir nossa imagem
    uutilizaremos r12 como contador
*/
Lcores_loop:
	//verificamos se o contador chegou em 16
	cmp r12, 16
	je Lcores_done

  /* lemos um numero hexadecimal e salvamos em tmp_val
        fscanf("image2ascii.input" , "%x", &tmp_val)
  */
	mov rdi, r14
	lea rsi, [rip + fmt_hex]
	lea rdx, [rip + tmp_val]
	xor eax, eax
	call fscanf@plt
	cmp eax, 1
	jne LerrorRead

 /*  Pegamos o endereço inicial onde será iniciado nossa paleta de cores
        salvando deacordo com r12 que vai de 0 até 16
	*/
	mov eax, dword ptr [rip + tmp_val]
	lea rcx, [rip + paleta]
	mov byte ptr [rcx + r12], al
	inc r12
	jmp Lcores_loop

/*  Função para finalizar a leitura da paleta de cores
    após terminar de ler a paleta, lemos a quantidade de imagens que vai ter no arquivo
*/
Lcores_done:
	//xor r12, r12

    /* Utilizando o fscanf("image2ascii.input", "%x", &qts_img)
        comparamos o eax com 1 , que é a saida de erro do fscanf, e tratamos.
    */
	mov rdi, r14
	lea rsi, [rip + fmt_qts_imgs]
	lea rdx, [rip + qts_img]
	xor eax, eax
	call fscanf@plt
	cmp eax, 1
	jne LerrorRead

  // armazenamos o valor no r13d para usarmos no loop de imagens como contador
	mov r13d, dword ptr [rip + qts_img]
	xor r12, r12

/* Função para ler todas as imagens que vai ter no arquivo que corresponde a esse padrão:
 
    num_triplas (x_0, y_0, b_0) .... (x_(n-1), y_(n-1), b_(n-1))
         .             .                          .
         .             .                          .
         .             .                          .
    num_triplas_(m)  

    sendo m a quantidades de imagens lida acima
*/
Limages_loop:
	// verificamos se chegou na ultima image (m)
	cmp r12d, r13d
	je Ldone

	// inicializamos o maior x,y para calcular o tamanho da imagem posteriormente
	mov dword ptr [rip + maior_x], 0
	mov dword ptr [rip + maior_y], 0

	 // lemos a quantidades que tripla que vai conter no arquivo
  // fscanf("image2ascii.input", "%d", &tmp_val)
	mov rdi, r14
	lea rsi, [rip + fmt_dec]
	lea rdx, [rip + qts_tripla]
	xor eax, eax
	call fscanf@plt
	cmp eax, -1
	je Ldone

	cmp eax, -1
	je LerrorRead
    // pegamos o valores das triplas em ebx
	mov ebx, dword ptr [rip + qts_tripla]

    /* Utilizando o memset para limpar todo o quadro da nossa imagem
        memset(&quadro, '.', 0x10000)
        . . . . . . . .
        . . . . . . . .
        . . . . . . . .
        . . . . . . .. 

    */
	lea rdi, [rip + quadro]
	mov rsi, '.'
	mov rdx, 0x10000
	call memset@plt

// Salvamos os valores de r12 e r13 antes de pegar as tuplas
	push r12
	push r13
	xor r12, r12

/* Loop para ler todos as triplas que estão no arquivo
    vamos utilizar o r12 como contador novamente.
    Verificando com o nosso ebx que é onde esta a quantida de imgs

*/
Ltupla_loop:
	// while (r12d < qts_img)
	cmp r12d, ebx
	jge Ltupla_done

	// lendo o valor de x com
	// fscanf("image2ascii.input", "%x", &tmp_x)
	mov rdi, r14
	lea rsi, [rip + fmt_hex]
	lea rdx, [rip + tmp_x]
	xor eax, eax
	call fscanf@plt
	cmp eax, 1
	jne LerrorRead

	// pegaremos o valor de x que vai ser armazenado e
	// e comparamos ele com o nosso maior valor armazenado
	mov eax, dword ptr [rip + tmp_x]
	cmp eax, dword ptr [rip + maior_x]

	// se for menor que o nosso maior valor de x, pula para Lskip_max_x
	jle Lskip_max_x

	// salvamos o novo valor do maior
	mov dword ptr [rip + maior_x], eax


Lskip_max_x:

	// lendo o valor de y com
	// fscanf("image2ascii.input", "%x", &tmp_y)
	mov rdi, r14
	lea rsi, [rip + fmt_hex]
	lea rdx, [rip + tmp_y]
	xor eax, eax
	call fscanf@plt
	cmp eax, 1
	jne LerrorRead
	

	mov eax, dword ptr [rip + tmp_y]
	cmp eax, dword ptr [rip + maior_y]
	jle Lskip_max_y
	mov dword ptr [rip + maior_y], eax
	

Lskip_max_y:

	// lendo b
	mov rdi, r14
	lea rsi, [rip + fmt_hex]
	lea rdx, [rip + tmp_b]
	xor eax, eax
	call fscanf@plt
	cmp eax, 1
	jne LerrorRead



	lea rcx, [rip + quadro]
	mov eax, dword ptr [rip + tmp_y]
	imul eax, eax, 256
	add eax, dword ptr [rip + tmp_x]

	movzx edx, byte ptr [rip + tmp_b]
	mov esi, edx
	shr esi, 4


	and edx, 0x0f
	lea r9, [rip + paleta]
	movzx edx, byte ptr [r9 + rdx]
	
Lrle_loop:
	cmp esi, 0
	je Lrle_done
	mov byte ptr [rcx + rax], dl
	inc eax
	dec esi
	jmp Lrle_loop

Lrle_done:
	inc r12
	jmp Ltupla_loop

Ltupla_done:
	pop r13
	pop r12

	// calculando a largura da imagem
	mov eax, dword ptr [rip + maior_x]
	inc eax
	mov dword ptr [rip + largura], eax

	// calculando a altura da imagem
	mov eax, dword ptr [rip + maior_y]
	inc eax
	mov dword ptr [rip + altura], eax

	// calculando a quantidade de bytes da imagem original
	mov eax, dword ptr [rip + largura]
	imul eax, dword ptr [rip + altura]
	//shr eax, 1


	mov dword ptr [rip + bytes_original], eax


	mov eax, ebx
	imul eax, eax, 3
	mov dword ptr [rip + bytes_comprimidos], eax

	cmp dword ptr [rip + bytes_original], 0
	je Lskip_taxa


	mov eax, dword ptr [rip + bytes_comprimidos]
	imul eax, eax, 100

	xor edx, edx
	div dword ptr [rip + bytes_original]

	mov dword ptr [rip + taxa_compressao], eax

	mov rdi, r15              
	lea rsi, [rip + fmt_taxa]
	mov edx, eax
	xor eax, eax
	call fprintf@plt         


	push r12
	push rbx
	xor r12, r12
Lskip_taxa:
	push r12
	push rbx
	xor r12, r12
Lprint_y:
	cmp r12d, dword ptr [rip + altura]
	je Lprint_end
	xor ebx, ebx



Lprint_x:
	cmp ebx, dword ptr [rip + largura]
	je Lprint_line
	lea rcx, [rip + quadro]
	mov eax, r12d
	imul eax, eax, 256
	add eax, ebx
	movzx r8d, byte ptr [rcx + rax]
	mov rdi, r15
	lea rsi, [rip + fmt_char]
	mov rdx, r8
	xor eax, eax
	call fprintf@plt
	inc ebx
	jmp Lprint_x
Lprint_line:
	mov rdi, r15
	lea rsi, [rip + fmt_newline]
	xor eax, eax
	call fprintf@plt
	inc r12d
	jmp Lprint_y
Lprint_end:
	pop rbx
	pop r12
	inc r12d
	jmp Limages_loop

Ldone:
	mov rdi, r14
	xor eax, eax
	call fclose@plt
	mov rdi, r15
	xor eax, eax
	call fclose@plt
	add rsp, 8
	pop r15
	pop r14
	pop r13
	pop r12
	pop rbx
	leave
	xor eax, eax
	ret

LerrorFile:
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

LerrorArgs:
	lea rdi, [rip + fmt_error_args]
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

LerrorRead:
	lea rdi, [rip + fmt_error_read]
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

.equ MAX_WIDTH, 256
.equ MAX_HEIGHT, 256
.equ TAM_TOTAL, 65536

.section .rodata
input_mode:
	.string "r"
output_mode:
	.string "w"
fmt_qts_imgs:
	.string "%x"
fmt_newline:
	.string "\n"
fmt_hex:
	.string "%x"
fmt_val:
	.string "%x"
fmt_dec:
	.string "%d"
fmt_cores_hex:
	.string "%x "
fmt_error_read:
	.string "Erro em ler o arquivo\n"
fmt_error_file:
	.string "Erro em ler arquivo\n"
fmt_error_args:
	.string "Error na quantidade de args\n"
fmt_char:
	.string "%c"
fmt_dec_n:
	.string "%d\n"
fmt_taxa:
	.string "[%d%%]\n"


.section .data
qts_img: 			.long 0
tmp_x: 				.long 0
tmp_y: 				.long 0
tmp_b: 				.long 0
tmp_val: 			.long 0
maior_x: 			.long 0
maior_y: 			.long 0
largura: 			.long 0
altura: 			.long 0
qts_tripla: 	.long 0
paleta: 			.space 16
bytes_original: 		.long 0
bytes_comprimidos: 	.long 0
taxa_compressao: 		.long 0

.section .bss
quadro:
	.space 65536
