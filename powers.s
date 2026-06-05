.data
	baseInput: .asciz "Insert a base number and exponent\n"
	exponentInput: .asciz "Insert an exponent \n"
	format: .asciz "%ld %ld"
	outputFormat: .asciz "The result is %d\n"
	base: .quad 0
	exponent: .quad 0
.text
.global main

main:
	push %rbp
	mov %rsp, %rbp
	
	movq $baseInput, %rdi		# saves the output format into rdi
	xor %rax, %rax				# no vector arguments for %rax
	call printf

	movq $exponent, %rdx		# saves the address of exponent from in rdx
	movq $base, %rsi			# saves the address of base in rsi
	movq $format, %rdi			# saves the format for scanf
	xor %rax, %rax				
	call scanf


	movq base, %rdi				# saves base in %rdi
	movq exponent, %rsi			# saves exponent in %rsi
	call pow					# jumps to the subroutine pow

	mov $outputFormat, %rdi		# prepare values to for printf statement
	mov %rax, %rsi
	call printf


	movq	%rbp, %rsp		
	popq	%rbp                		# epilogue		
    xor %rdi, %rdi
    call exit

/***
pow multiplies the base number with rax register the number of times that the exponent specifies 
***/
pow:
	push %rbp
	mov %rsp, %rbp
	movq $1, %rax				# where the result is going to be changed

Nextpow:								
	
	cmpq $1, %rsi			# checks the condition if exponent is greater than 1
	jl end						# if yes jump to label end

	mulq %rdi  					# otherwise multiply base with rax
	decq %rsi				# decrement exponent so the loop isn't infinite
	
	jmp Nextpow						# jump to beginning fo the loop again

end:
	movq	%rbp, %rsp		
	popq	%rbp 
	ret
