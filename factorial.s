.data
	questionFormat: .asciz "Input number \n"
	num: .quad 0
	output: .asciz "%ld\n"
	input: .asciz "%ld"

.text
.global main

main:		# prelogue
	pushq %rbp
	movq %rsp, %rbp

		# print output
	movq $questionFormat, %rdi
	movq $0, %rax
	call printf

		# scans the input
	movq $num, %rsi
	movq $input, %rdi
	movq $0, %rax
	call scanf

	movq num, %rdi			# moves the value to rdi for the subroutine
 	call factorial			# calls subroutine

end:
	movq %rax, %rsi			# moves the result of factorial into rsi for output
	movq $output, %rdi		# format of output
	movq $0, %rax
	call printf				# prints out result

	movq %rbp, %rsp			# epilogue
	pop %rbp

	movq $0, %rdi			# call exit
	movq $60, %rax
	syscall

factorial:
	push %rbp				# prelogue
	movq %rsp, %rbp

	mov $1, %rax			# moves 1 to rax for the start

	cmpq $0, %rdi			# recursion conditional
	je factEnd				# if the count is already 0, jump to end

	pushq %rdi				# pushes the value onto the stack for future computations
	decq %rdi				# decremens the number

	call factorial			# recursion

	popq %r10				# pops the number from the stack and
	mulq %r10				# multiplies it with rax

factEnd:
	movq %rbp, %rsp			# epilogue
	popq %rbp				
	ret						# jumps back to line 54 as many times as the recursion was and multiplies the rax with decrementing number, then jumps back to line 27
