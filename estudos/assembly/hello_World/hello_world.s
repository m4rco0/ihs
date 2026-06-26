// Using Intel syntax instead of AT&T
.intel_syntax noprefix

// HOW TO COMPILE: gcc -Wall hello_world.s -o hello_world.elf

// Executable code segment
.section .text
// Main function
.global main
main:
	// Prologue (saving stack registers)
	push rbp
	mov rbp, rsp
	// Alocando 16 bytes para stack 
	sub rsp, 16
	
	// printando hello wordl !
	lea rdi, [rip + hello_word_message]
	call printf@plt

	done:
		xor rax, rax
		mov rsp, rbp
		pop rbp
		ret


.section .data

.section .rodata
hello_word_message:
	.string "Hello, world!\n"

