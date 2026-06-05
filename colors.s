
.data
	format: .asciz "\x1b[38;5;%dm\x1b[48;5;%dm%c" 
	specialeffectformat: .asciz "\x1B[%dm%c"
	reset_end_format: .asciz "\x1B[%dm "
	# ended_corectly: .asciz "Ended correctly"


	# .asciz "\x1b[38;5;%dm\x1b[48;5;%dm%c\x1b[0m"    -> 38 foreground, 48 background
	# probably should be format
.text
	
.include "final.s"

.global main
decode:
	# prologue
	pushq	%rbp 			# push the base pointer (and align the stack)
	movq	%rsp, %rbp		# copy stack pointer value to base pointer

	movq	$0, %rdx 		# set initial offset to zero

	

	push %r8				# saves callee saved registers
	push %r12
	push %r13
	push %r14
	push %r15

	movq %rdi, %r15			# saves the address in r15
	
main_loop: 				
	
	
	
	# clears all registers
	movq 	$0, %r8
	movq	$0, %r12
	movq 	$0, %r13
	movq	$0, %r14
	movq	$0, %r9
	movq 	$0, %rax 

	movq (%r15, %rdx, 8), %r8
	movq 	$0, %rdx

	movb	%r8b, %r12b		# saves the character in r12
	shr 	$8, %r8			# bit shift
	movb	%r8b, %r13b		# saves the number of char in r13
	shr 	$8, %r8			# bit shift
	movl	%r8d, %r14d		# saves next address in r14
	shr 	$32, %r8		
	movw	%r8w, %r9w		# saves both colors to r9
	
	# char -> r12, numChar -> r13, nextAdd -> r14, color -> r9
	
	push %r9				# saves colors
	push %r9

check_effects:

	movq $0, %rbx			# if the values are the same jump to the special effect
	movb %r9b, %bl			# in rbx is color of foreground
	shr $8, %r9
	cmpq %rbx, %r9
	je specialeffect

print_color:						# prepares the correct values for printf function
	
	movq %rbx, %rsi		# color of foreground		
	movq %r9, %rdx			# color of background
	movq $format, %rdi	# loads correct format for printf
	movq %r12, %rcx		# prints out the character
	jmp print

specialeffect:
	movq %r12, %rdx				# character in r12
	movq %rbx, %rsi				# special efect

	cmpq $0, %rsi
	je reset_to_normal

	cmpq $37, %rsi
	je stop_blinking

	cmpq $42, %rsi
	je bold

	cmpq $66, %rsi
	je faint

	cmpq $105, %rsi
	je conceal

	cmpq $153, %rsi
	je reveal

	cmpq $182, %rsi
	je blink

reset_to_normal:
	movq $specialeffectformat, %rdi 		# prepares for the print, character is already in rdx
	movq $0 , %rsi
	jmp print
	
stop_blinking:
	movq $specialeffectformat, %rdi 		# prepares for the print, character is already in rdx
	movq $25, %rsi
	jmp print
bold:
	movq $specialeffectformat, %rdi 		# prepares for the print, character is already in rdx
	movq $1, %rsi
	jmp print

faint:
	movq $specialeffectformat, %rdi 		# prepares for the print, character is already in rdx
	movq $2, %rsi
	jmp print

conceal:
	movq $specialeffectformat, %rdi 		# prepares for the print, character is already in rdx
	movq $8 , %rsi
	jmp print

reveal:
	movq $specialeffectformat, %rdi 		# prepares for the print, character is already in rdx
	movq $28, %rsi
	jmp print

blink:
	movq $specialeffectformat, %rdi 		# prepares for the print, character is already in rdx
	movq  $5, %rsi
	jmp print

print:						# prints out the character
	movq $0, %rax
	call printf

	pop %r9
	pop %r9
	cmp $1, %r13 			# checks if it should be printed out again
	dec %r13
	push %r9
	push %r9
	jg check_effects

loop_end:					# goes to start again if rdi address is not equall to 0 
	cmp $0, %r14		
	je end

	movq $0, %rdx
	movl %r14d, %edx		# set offset

	pop %r9
	pop %r9
	jmp main_loop 			# jumps to the start of the loop

end:
	popq %r9
	popq %r9

	xor %rax, %rax
	movq $0, %rsi
	movq $reset_end_format, %rdi
	call printf

#	movq $0, %rax
#	movq $ended_corectly, %rdi
#	call printf


	pop %r15				# restore the registers
	pop %r14
	pop %r13
	pop %r12
	pop %r8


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
