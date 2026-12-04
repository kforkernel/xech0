/*
Copyright (c) 2026 @kforkernel
All rights reserved.

Licensed under the kforkernel Use License (KUL) v1.0.

See LICENSE.md for terms and conditions.
*/



.intel_syntax noprefix

.section .rodata
newline:
	.ascii "\n"
space:
	.ascii " "

.section .text
.global _start
_start:
	cmp QWORD PTR [rsp], 2
	jge enough_args
	print_newline:
	# code below runs if argc < 2 and the prints \n and quits, jge enough_args means greater or equal then jump to enough_args 
	mov rdi, 1
	lea rsi, [rip + newline]
	mov rdx, 1
	mov rax, 1
	syscall
	mov rdi, 0
	mov rax, 60
	syscall

	print_space:
		mov rdi, 1
		lea rsi, [rip + space]
		mov rdx, 1
		mov rax, 1
		syscall
		jmp loop_thru_argv

	enough_args:
	mov r12, 1
	mov r13, [rsp]
	loop_thru_argv:
	add r12, 1
	mov rdi, 1
	mov rsi, [rsp + r12*8]	# contains the adress of first char of argv at index of counter (r12)
	mov rdx, 0

	loop_thru_argv_chars:
		cmp BYTE PTR [rsi + rdx], 0
		je success	# je means jump if equal
		add rdx, 1
		jmp loop_thru_argv_chars

	success:
	mov rax, 1
	syscall
	cmp r12, r13
	je print_newline
	jmp print_space

