.data

file1:
        .asciz "helLo\nline 1\nonly END\n\0"

file2:
        .asciz "heLlo\nline 2\nonly end\n\0"

start_msg:
	.asciz "$diff file1 file2\n\n"

diff_msg:
        .asciz "%ldc%ld\n< "

outputchar:
	.asciz "%c"

linesep:
	.asciz "\n---\n> "

newline:
	.asciz "\n\n"

#-----------------------------------------------------------------------------------------------------
# %rdi takes argc (argument counter)
# %rsi takes argv (argument vector)
#
# %rdx has 1 till diff and gets 0 (true till false) for every line
# %rcx holds the line number (start at 0 and increase everytime \n reached)
# %r12 starts at 0 and keeps incrementing for bit offset from first char in every line for file1
# %r13 starts at 0 and keeps incrementing for bit offset from first char in every line for file2
#
# %r8 for 1st characters bit offset for each line in file1 (required for diff output)
# %r9 for 1st characters bit offset for each line in file2
# %r14 for character in file 1
# %r15 for character in file 2
#
# %r10 checks for -i (ignore case)
# %r11 checks for -B (ignore empty lines)
#
# overview:
#       1. everytime a line is different, we change rdx to 0, at the end we write whole output
#       2. end of file has a delimiter (null terminator) which we see to stop running program
#       3. registers (%r13 and r12) has a value 1 at start and keeps incrementing by 1 everytime the loop
#        compares the 2 char from the files so that the next char compared is 1 byte ahead
#       4. movb msg(%rbx), %al takes the chr at offset %rbx from msg (no $ before msg as we want
#        memory address and not immediate value
#       5. r8 and r9 store the first byte offset for each lines and used for output if line diff
#	6. for -i: for ascii values between 65 and 91, add 32 to get the lowercase of that alphabet
#       7. keep checking till '\n' reached ('\n' is ascii 10) then:
#        increments %r12 %r13; increments %rcx; check output; check -B
#       8. when '\0'(null terminator) is reached, end the program
#
#------------------------------------------------------------------------------------------------------



.text

.global main

main:
        #prologue
        pushq %rbp
        movq %rsp, %rbp

	movq $0, %r10					# checks case insensitivity
	movq $0, %r11					# checks ignoring blank lines

	cmpq $1, %rdi
	je subroutine_diff
	#-----------------------------------------------------------------------------

	#check for -i or -B
	cmpq $2, %rdi
	jne both
	movq 8(%rsi), %rdi
	movb 1(%rdi), %al

	cmpb $105, %al
	je ignorecase

	movq $1, %r11					# blank line ignore
	jmp subroutine_diff

	ignorecase:
	movq $1, %r10					#case insensitive
	jmp subroutine_diff

	both:
	movq $1, %r10
	movq $1, %r11

	subroutine_diff:
	call diff

	#epilogue
	movq %rbp, %rsp
        popq %rbp

# main subroutine diff---------------------------------------------------------------------------------
diff:
        #prologue
        pushq %rbp
        movq %rsp, %rbp

        pushq %r12                                      #callee saved register
        pushq %r13                                      #callee saved register
        pushq %r14                                      #callee saved register
        pushq %r15                                      #callee saved register

	movq $0, %r12                                   #file 1 offset
        movq $0, %r13                                   #file 2 offset

	movq $0, %r14
	movq $0, %r15

        movq $0, %r8                                    #file 1 line 1 offset
        movq $0, %r9                                    #file 2 line 1 offset

        movq $1, %rcx                                   #line number
        movq $1, %rdx                                   #line diff state

        call filecompare

        #epilogue
        popq %r15
        popq %r14
        popq %r13
        popq %r12

        movq %rbp, %rsp
        popq %rbp
        ret
#-------------------------------------------------------------------------------------------------------





#main function filecompare>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
filecompare:
        #prologue
        pushq %rbp
        movq %rsp, %rbp



        # loop -------------------------------------------------------------------------------------------------
	charcompare:
        movb file1(%r12), %r14b                         #moving char from file 1 to r14
        movb file2(%r13), %r15b                         #moving char from file 2 to r15

        #check end
        cmpb $0, %r14b
        je exit

	cmpb $0, %r15b
	je exit

	#check -B
	cmpq $1, %r11
	jne checknewline

	file1blankline:
        cmpb $10, %r14b
	jne file2blankline
	decq %r12					#r12 is 1 less than current
	cmpb $10, file1(%r12)
	incq %r12					#r12 back to current
	jne file2blankline

	file1B:
	incq %r12					#r12 to next
	jmp charcompare

	file2blankline:
	cmpb $10, %r15b
	jne checknewline
	decq %r13					#r13 to 1 less than current
	cmpb $10, file2(%r13)
	incq %r13					#r13 to current
	jne checknewline

	file2B:
        incq %r13
        jmp charcompare

        checknewline:
        cmpb $10, %r14b
        je outputreset

        incq %r12                                       #add 1 to %r12 (byte offset)
        incq %r13                                       #add 1 to %r13 (byte offset)

	#check -i
	cmpq $1, %r10					#case sensitive
	jne plaincheck

	lowerlimitfile1:
	cmpb $97, %r14b					#check for lowercase
	jle lowerlimitfile2

	upperlimitfile1:
	cmpb $122, %r14b
	jge plaincheck

	subb $32, %r14b

	lowerlimitfile2:
        cmpb $97, %r15b                                 #check for lowercase
        jle plaincheck

        upperlimitfile2:
        cmpb $122, %r15b
        jge plaincheck

        subb $32, %r15b

	plaincheck:
	cmpb %r14b, %r15b
	je charcompare
	movq $0, %rdx
	jmp charcompare
        # ------------------------------------------------------------------------------------------------------

	exit:
        #epilogue
        movq %rbp, %rsp
        popq %rbp
        ret
#>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>





outputreset:
        cmpq $0, %rdx
        jne reset

	# line number message ========================================================================

	pushq %rdx					#caller saved registers preserved after printf
	pushq %rcx
	pushq %r8
	pushq %r9
	pushq %r10
	pushq %r11

	movq $diff_msg, %rdi
	movq %rcx, %rsi
	movq %rcx, %rdx
	movq $0, %rax
	subq $8, %rsp					#16 byte stack alignment
	call printf
	addq $8, %rsp

	popq %r11					#caller saved register get back start value
	popq %r10
	popq %r9
	popq %r8
	popq %rcx
	popq %rdx
	# ===========================================================================================

	#output file1 and file2 lines ===============================================================

	printline1:					# output line from file2

        pushq %rdx                                      #caller saved registers preserved after printf
        pushq %rcx
        pushq %r8
        pushq %r9
        pushq %r10
        pushq %r11

	cmpq %r8, %r12
	je printsep

	movq $outputchar, %rdi
	movb file1(%r8), %sil
	movq $0, %rax
	call printf

        popq %r11                                       #caller saved register get back start value
        popq %r10
        popq %r9
        popq %r8
        popq %rcx
        popq %rdx
	incq %r8

	jmp printline1

	printsep:

        pushq %rdx                                      #caller saved registers preserved after printf
        pushq %rcx
        pushq %r8
        pushq %r9
        pushq %r10
        pushq %r11

        movq $linesep, %rdi
        movq $0, %rax
        call printf

        popq %r11                                       #caller saved register get back start value
        popq %r10
        popq %r9
        popq %r8
        popq %rcx
        popq %rdx

        printline2:					#output line from file2

        pushq %rdx                                      #caller saved registers preserved after printf
        pushq %rcx
        pushq %r8
        pushq %r9
        pushq %r10
        pushq %r11

        cmpq %r9, %r13
        je reset

        movq $outputchar, %rdi
        movb file2(%r9), %sil
        movq $0, %rax
        call printf

        popq %r11                                       #caller saved register get back start value
        popq %r10
        popq %r9
        popq %r8
        popq %rcx
        popq %rdx
        incq %r9

        jmp printline2



	#============================================================================================

reset:

        pushq %rdx                                      #caller saved registers preserved after printf
        pushq %rcx
        pushq %r8
        pushq %r9
        pushq %r10
        pushq %r11

        movq $newline, %rdi
        movq $0, %rax
        call printf

        popq %r11                                       #caller saved register get back start value
        popq %r10
        popq %r9
        popq %r8
        popq %rcx
        popq %rdx

        movq $1, %rdx
 	incq %rcx

	incq %r12
	incq %r13

	movq %r12, %r8
	movq %r13, %r9

	jmp charcompare
