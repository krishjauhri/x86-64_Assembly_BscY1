
.global sha1_chunk

.text

sha1_chunk:

    #prologue
    pushq %rbp
    movq %rsp, %rbp
    movq $16, %rdx

    movq $16, %rdx           # Start loop at 16

extendloop:
    cmpq $80, %rdx
    jge initialize           # If rdx >= 80, break

    movq %rdx, %rax
    subq $3, %rax
    movl (%rsi, %rax, 4), %r8d   # W[i-3]

    movq %rdx, %r9
    subq $8, %r9
    movl (%rsi, %r9, 4), %r9d   # W[i-8]

    movq %rdx, %r10
    subq $14, %r10
    movl (%rsi, %r10, 4), %r10d  # W[i-14]

    movq %rdx, %r12
    subq $16, %r12
    movl (%rsi, %r12, 4), %r11d  # W[i-16]

    xorl %r9d, %r8d
    xorl %r10d, %r8d
    xorl %r11d, %r8d

    rol $1, %r8d                 # rol1

    movl %r8d, (%rsi, %rdx, 4)   # Store W[i]

    inc %rdx
    jmp extendloop

initialize:
    movq $0, %rdx
    pushq %r12
    pushq %r13
    pushq %r14

    movl (%rdi), %ecx
    movl 4(%rdi), %r8d
    movl 8(%rdi), %r9d
    movl 12(%rdi), %r10d
    movl 16(%rdi), %r11d

mainloop:




    cmpq $79, %rdx
    jg final

    pushq %r11
    pushq %r10
    pushq %r9
    pushq %r8
    pushq %rcx

    cmpq $19, %rdx
    jg val20_less40

valless20:

    movl $0x5A827999, %r13d

    andl %r8d, %r9d
    notl %r8d
    andl %r8d, %r10d
    orl %r9d,%r10d
    movl %r10d, %r12d

    jmp endOp

val20_less40:

    cmpq $39, %rdx
    jg val40_less60

    xorl %r8d, %r9d
    xorl %r9d, %r10d
    movl %r10d, %r12d

    movl $0x6ED9EBA1, %r13d

    jmp endOp

val40_less60:



    cmpq $59, %rdx
    jg val60_less80

    pushq %r10
    pushq %r9
    pushq %r8
    andl %r9d, %r8d
    popq %r9
    andl %r9d, %r10d
    popq %r9
    popq %r14
    andl %r14d, %r9d
    orl %r8d, %r9d
    orl %r9d, %r10d
    movl %r10d, %r12d

    movl $0x8F1BBCDC, %r13d

    jmp endOp

val60_less80:

    xorl %r8d, %r9d
    xorl %r9d, %r10d
    movl %r10d, %r12d

    movl $0xCA62C1D6, %r13d

endOp:

    popq %rcx
    popq %r8
    popq %r9
    popq %r10
    popq %r11

    pushq %rcx
    rol $5, %ecx
    addl %r12d,%ecx
    addl %r11d,%ecx
    addl %r13d,%ecx
    addl (%rsi,%rdx,4),%ecx
    movl %ecx, %r14d
    popq %rcx

    movl %r10d,%r11d
    movl %r9d, %r10d

    rol $30, %r8d
    movl %r8d, %r9d
    movl %ecx, %r8d
    movl %r14d, %ecx

    inc %rdx
    jmp mainloop

final:


    addl %ecx, (%rdi)
    addl %r8d, 4(%rdi)
    addl %r9d, 8(%rdi)
    addl %r10d, 12(%rdi)
    addl %r11d, 16(%rdi)


    popq %r14
    popq %r13
    popq %r12



    #epilogue
    movq %rbp, %rsp
    popq %rbp
    movq $0, %rdi
    ret

