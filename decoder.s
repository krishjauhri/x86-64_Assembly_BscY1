
.data
	format: .asciz "%c"
.text
	
.include "final.s"

.global main

# ************************************************************
# Subroutine: decode                                         *
# Description: decodes message as defined in Assignment 3    *
#   - 2 byte unknown                                         *
#   - 4 byte index                                           *
#   - 1 byte amount                                          *
#   - 1 byte character                                       *
# Parameters:                                                *
#   first: the address of the message to read                *
#   return: no return value                                  *
# ************************************************************

/***
loop:
	get character
	mov 8 right
	get number of times to print the character
	print the character the number of times
	mov 8 right
	get next address
	mov to next address
	repeat 
	***/

decode:
	# prologue
	pushq	%rbp 			# push the base pointer (and align the stack)
	movq	%rsp, %rbp		# copy stack pointer value to base pointer

	movq	$0, %rdx 		# set initial offset to zero
	
main_loop: 				

	movq	$MESSAGE, %rdi		# first parameter: address of the message
	# clears all registers
	movq 	$0, %r8
	movq	$0, %r12
	movq 	$0, %r13
	movq	$0, %r14

	movq (%rdi, %rdx, 8), %r8
	movq 	$0, %rdx

	movb	%r8b, %r12b		# saves the character in r12
	shr 	$8, %r8			# bit shift
	movb	%r8b, %r13b		# saves the number of char in r13
	shr 	$8, %r8			# bit shift
	movl	%r8d, %r14d		# saves next address in r14
	
	# char -> r12, numChar -> r13, nextAdd -> r14

print:						# prints out the character
	movq 	$0, %rsi			# clears %rsi
	movq 	%r12, %rsi
	movq	$format, %rdi
	xor	%rax, %rax
	call printf

	cmp $1, %r13 			# checks if it should be printed out again
	dec %r13
	jg print

loop_end:				# goes to start again if rdi address is not equall to 0 
	movq $0, %rdi		# resets rdi
	movl %r14d, %edi		# 
	cmp $0, %rdi		
	je end

	movq $0, %rdx
	movl %r14d, %edx		# set offset
	jmp main_loop 			# jumps to the start of the loop

end:
	# epilogue
	movq	%rbp, %rsp		# clear local variables from stack
	popq	%rbp			# restore base pointer location 
	ret

main:
	pushq	%rbp 			# push the base pointer (and align the stack)
	movq	%rsp, %rbp		# copy stack pointer value to base pointer

	movq	$MESSAGE, %rdi	# first parameter: address of the message
	call	decode			# call decode

	popq	%rbp			# restore base pointer location 
	movq	$0, %rdi		# load program exit code
	call	exit			# exit the program
