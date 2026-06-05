.section .bss
.align 8
history_table:         # Table of 2048 entries (one byte each), stores 4-bit local history per branch address
    .skip 2048         # 2048 bytes reserved; only low 4 bits used per entry

pattern_table:         # Table of 2048 entries (one byte each), stores 2-bit saturating counter per branch+history
    .skip 2048         # 2048 bytes reserved; only low 2 bits used per entry

.section .text
.globl init
.globl predict_branch
.globl actual_branch

# ------------------------------------------------------------
# init:
# Initializes history_table and pattern_table for all entries:
# - history_table entries = 0 (no history yet)
# - pattern_table entries = 1 (weakly taken state)
# ------------------------------------------------------------
init:
    pushq %rbp
    movq %rsp, %rbp

    movq $0, %rcx
init_loop:
    cmpq $2048, %rcx
    je init_done

    movb $0, history_table(%rcx)
    movb $1, pattern_table(%rcx)

    incq %rcx
    jmp init_loop

init_done:
    movq %rbp, %rsp
    popq %rbp
    ret

# ------------------------------------------------------------
# predict_branch:
# Predicts branch outcome using two-level scheme.
# Input:  %rdi = branch address
# Output: %rax = prediction (0=not taken, 1=taken)
# ------------------------------------------------------------
predict_branch:
    pushq %rbp
    movq %rsp, %rbp

    movq %rdi, %rax
    andq $0x7FF, %rax                    # Mask to lower 11 bits for history index
    movb history_table(%rax), %r8b
    andb $0xF, %r8b                      # Keep only low 4 bits of history

    movq %rdi, %rcx
    andq $0x7FF, %rcx                    # Lower 11 bits for XOR
    xorb %r8b, %cl                       # XOR branch index with history

    movzbl %cl, %edx                     # Zero extend for table index
    movb pattern_table(%edx), %r8b       # Load 2-bit counter into r8b

    cmpb $2, %r8b                        # Predict taken if counter >= 2
    setae %al
    movzbq %al, %rax

    movq %rbp, %rsp
    popq %rbp
    ret

# ------------------------------------------------------------
# actual_branch:
# Updates predictor tables based on actual branch outcome.
# Input:
#   %rdi = branch address
#   %rsi = actual outcome (0 = not taken, 1 = taken)
# ------------------------------------------------------------
actual_branch:
    pushq %rbp
    movq %rsp, %rbp

    movq %rdi, %rax
    andq $0x7FF, %rax
    movb history_table(%rax), %r8b
    andb $0xF, %r8b

    movq %rdi, %rcx
    andq $0x7FF, %rcx
    xorb %r8b, %cl

    movzbl %cl, %edx
    movb pattern_table(%edx), %r8b

    cmpb $0, %sil
    je not_taken_update

    # Taken: increment counter if not maxed at 3
    cmpb $3, %r8b
    je store_counter
    incb %r8b
    jmp store_counter

not_taken_update:
    # Not-taken: decrement counter if not zero
    cmpb $0, %r8b
    je store_counter
    decb %r8b

store_counter:
    movb %r8b, pattern_table(%edx)

    # Update local history: shift left, add outcome, keep 4 bits
    movb history_table(%rax), %r8b
    shlb $1, %r8b
    orb %sil, %r8b
    andb $0xF, %r8b
    movb %r8b, history_table(%rax)

    movq %rbp, %rsp
    popq %rbp
    ret
