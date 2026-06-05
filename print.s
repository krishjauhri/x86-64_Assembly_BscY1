    .data
format: .asciz "Name: %s, Signed1: %d,Percent: %%, Unsigned1: %u, String2: %s, Signed2: %d, Signed3: %d, String3: %s\n%"

# Arguments (strings are pointers, integers are 64-bit quads)
arg1:   .asciz "Pieteeeeeee"     # %s
arg2:   .quad 10          # %d
arg3:   .quad -42         # %u (prints as 18446744073709551574)
arg4:   .asciz ""    # %s
arg5:   .quad -2147483648       # %d
arg6:   .quad -99         # %d (Signed3)
arg7:   .asciz "Done"     # %s

    .text
    .global main
    .global my_printf

# ============================================================
# string_length: count characters until NUL
# in:  %rsi = char*
# out: %rax = length
# ============================================================
string_length:
    movq $0, %rax
    movq %rsi, %rdx
len_loop:
    cmpb $0, (%rdx)
    je len_done
    incq %rdx
    incq %rax
    jmp len_loop
len_done:
    ret

# ============================================================
# int_to_unsigned_string: uint64 → ASCII
# in:  %rsi = value, %rdi = buffer (>=32 bytes)
# out: %rax = start, %rdx = length
# ============================================================
int_to_unsigned_string:
    pushq %r10
    movq %rsi, %rcx
    movq %rdi, %r8
    movq %r8, %r9
    addq $32, %r9
    movb $0, (%r9)
    cmpq $0, %rcx
    jne u_loop
    decq %r9
    movb $'0', (%r9)
    movq %r9, %rax
    movq $1, %rdx
    popq %r10
    ret
u_loop:
    movq $10, %r10
u_step:
    movq $0, %rdx
    movq %rcx, %rax
    divq %r10
    addb $'0', %dl
    decq %r9
    movb %dl, (%r9)
    movq %rax, %rcx
    cmpq $0, %rcx
    jne u_step
    movq %r9, %rax
    movq %r8, %rdx
    addq $32, %rdx
    subq %r9, %rdx
    popq %r10
    ret

# ============================================================
# int_to_signed_string: int64 → ASCII
# in:  %rsi = value, %rdi = memory where we build
# out: %rax = start, %rdx = length
# ============================================================
int_to_signed_string:
    pushq %r10
    movq %rsi, %rcx       #rsi has integer value
    movq $0, %r10
    cmpq $0, %rcx
    jge s_pos
    negq %rcx
    movb $'-', (%rdi)
    incq %rdi
    movq $1, %r10
s_pos:
    movq %rdi, %r8
    movq %r8, %r9
    addq $32, %r9
    movb $0, (%r9)
s_loop:
    movq %rcx, %rax
    cqto
    movq $10, %r11
    idivq %r11
    addb $'0', %dl
    decq %r9
    movb %dl, (%r9)
    movq %rax, %rcx
    cmpq $0, %rcx
    jne s_loop
    movq %r9, %rax
    movq %r8, %rdx
    addq $32, %rdx
    subq %r9, %rdx
    cmpq $0, %r10
    je s_done
    decq %rax
    movb $'-', (%rax)
    incq %rdx
s_done:
    popq %r10
    ret

# ============================================================
# write_stdout: write(1, buf, len)
# in:  %rsi = buf, %rdx = len
# ============================================================
write_stdout:
    movq $1, %rax
    movq $1, %rdi
    syscall
    ret

# ============================================================
# my_printf
# Supports: %s, %d (signed), %u (unsigned), %% (literal percent)
# First 5 consuming args from registers; remaining from caller stack.
# Integers and strings are passed as ADDRESSES; integers are dereferenced.
# Counter r10 increments on %s/%d/%u; %% does not consume.
# Stack args are computed from rbp each time: 16(%rbp) + (idx-5)*8
# ============================================================
my_printf:
    pushq %rbp
    movq %rsp, %rbp
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15

    movq %rdi, %rbx            # format string
    movq $0, %r10              # specifier counter

    movq %rsi, %r12            # idx 0
    movq %rdx, %r13            # idx 1
    movq %rcx, %r14            # idx 2
    movq %r8,  %r15            # idx 3
    subq $8, %rsp
    movq %r9, -8(%rbp)
next_char:
    movzbq (%rbx), %rax
    cmpb $0, %al
    je end_printf
    cmpb $'%', %al
    je dispatch
    movq $1, %rax       # syscall write
    movq $1, %rdi       # stdout
    movq %rbx, %rsi     # adress of char
    movq $1, %rdx       # argument length
    syscall
    incq %rbx
    jmp next_char

dispatch:
    incq %rbx
    movzbq (%rbx), %rax         #look at char after %
    cmpb $0, %al
    je handle_endpercent
    cmpb $'s', %al
    je handle_string
    cmpb $'d', %al
    je handle_signed
    cmpb $'u', %al
    je handle_unsigned
    cmpb $'%', %al
    je handle_percent
    movq $1, %rax
    movq $1, %rdi
    movq %rbx, %rsi
    decq %rsi
    movq $2, %rdx               #length 2 because %something
    syscall
    incq %rbx
    jmp next_char

# get_next_arg_addr
get_next_arg_addr:
    cmpq $0, %r10
    je arg_reg0
    cmpq $1, %r10
    je arg_reg1
    cmpq $2, %r10
    je arg_reg2
    cmpq $3, %r10
    je arg_reg3
    cmpq $4, %r10
    je arg_reg4
    movq %r10, %rax            # rax = specifier index
    subq $5, %rax              # rax = stack arg index
    imulq $8, %rax, %rax       # rax = offset in bytes
    movq 16(%rbp,%rax), %rax   # rax = *(rbp + 16 + offset)
    ret
arg_reg0: movq %r12, %rax
ret
arg_reg1: movq %r13, %rax
 ret
arg_reg2: movq %r14, %rax
 ret
arg_reg3: movq %r15, %rax
 ret
arg_reg4:
 movq -8(%rbp), %rax
 ret

# %s
handle_string:
    call get_next_arg_addr
    movq %rax, %rsi                  #pointer to string
    call string_length
    movq %rax, %rdx                  #string length
    call write_stdout
    incq %r10                        # inc specifier counter
    incq %rbx                        # get past rbx
    jmp next_char

# %d (signed)
handle_signed:
    call get_next_arg_addr
    movq (%rax), %rsi
    subq $64, %rsp
    movq %rsp, %rdi
    call int_to_signed_string
    movq %rax, %rsi
    call write_stdout
    addq $64, %rsp
    incq %r10                  # inc specifier counter
    incq %rbx
    jmp next_char

# %u (unsigned)
handle_unsigned:
    call get_next_arg_addr
    movq (%rax), %rsi
    subq $64, %rsp
    movq %rsp, %rdi
    call int_to_unsigned_string
    movq %rax, %rsi
    call write_stdout
    addq $64, %rsp
    incq %r10                  # inc specifier counter
    incq %rbx
    jmp next_char

# %% (literal percent) — non-consuming
handle_percent:
    subq $8, %rsp
    movb $'%', (%rsp)
    movq $1, %rax
    movq $1, %rdi
    movq %rsp, %rsi
    movq $1, %rdx
    syscall
    addq $8, %rsp
    incq %rbx
    jmp next_char

handle_endpercent:
    movb $'%', (%rsp)
    movq $1, %rax
    movq $1, %rdi
    movq %rsp, %rsi
    movq $1, %rdx
    syscall
    jmp end_printf

# ------------------------------------------------------------
# End of my_printf
# ------------------------------------------------------------
end_printf:
    addq $8, %rsp              # free local slot for 5th reg arg
    popq %r15
    popq %r14
    popq %r13
    popq %r12
    popq %rbx
    popq %rbp
    ret

# ============================================================
# main — respect registers-first, then stack order
# First 5 consuming args in registers (addresses).
# Remaining consuming args pushed in REVERSE order of appearance
# so the first consumed after %% is at 16(%rbp).
# ============================================================
main:
    pushq %rbp
    movq %rsp, %rbp

    # format string
    movq $format, %rdi

    # First 5 consuming args in registers (all addresses)
    movq $arg1, %rsi           # %s (Name)
    movq $arg2, %rdx           # %d (Signed1)
    movq $arg3, %rcx           # %u (Unsigned1)
    movq $arg4, %r8            # %s (String2)
    movq $arg5, %r9            # %d (Signed2)

    # Remaining consuming args on stack — REVERSE order:
    # After first 5 and %%: %d (Signed3), then %s (String3)
       pushq $arg7                 # %s (Striing)  
       pushq $arg6                 # %d (Signed3) pushed last (consumed first)

    call my_printf

    # Clean 2 pushed args
    addq $16, %rsp

    # exit(0)
    movq $0, %rdi
    movq $60, %rax
    syscall
