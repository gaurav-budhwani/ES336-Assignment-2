# Task 2: Matrix Addition (Optimized)
# Objective: Add two 4x4 matrices (A and B) and store in C.
# Optimization: 
# 1. Row-Major Flattening: 4x4 matrix is contiguous 16 words. We treat it as a 1D array.
# 2. Pointer Arithmetic: Increment pointers by 4 bytes each step.
# 3. Single Loop: Removes nested loop overhead (i, j mechanics).

.data
    # Matrix A (4x4) - Flattened linear view
    matrixA: .word 1, 2, 3, 4
             .word 5, 6, 7, 8
             .word 9, 10, 11, 12
             .word 13, 14, 15, 16 

    # Matrix B (4x4)
    matrixB: .word 16, 15, 14, 13
             .word 12, 11, 10, 9
             .word 8, 7, 6, 5
             .word 4, 3, 2, 1

    # Matrix C (Result)
    matrixC: .space 64  # 16 words * 4 bytes = 64 bytes
    
    # Output formatting
    newline: .asciiz "\n"
    space:   .asciiz " "
    header:  .asciiz "Result Matrix C (4x4):\n"

.text
.globl main

main:
    # Initialize Pointers
    la      $t0, matrixA        # Pointer to A
    la      $t1, matrixB        # Pointer to B
    la      $t2, matrixC        # Pointer to C
    
    # Calculate End Pointer for A (Start + 16 words * 4 bytes = Start + 64)
    addi    $t3, $t0, 64        # End address of A
    
loop:
    # Check if we reached the end
    beq     $t0, $t3, end_loop
    
    # Load A[i] and B[i]
    lw      $t4, 0($t0)         # Load from A
    lw      $t5, 0($t1)         # Load from B
    
    # Compute Sum
    add     $t6, $t4, $t5       # Sum = A + B
    
    # Store to C[i]
    sw      $t6, 0($t2)         # Store to C
    
    # Increment Pointers
    addi    $t0, $t0, 4         # A++
    addi    $t1, $t1, 4         # B++
    addi    $t2, $t2, 4         # C++
    
    j       loop

end_loop:
    # ---------------------------------------------------------
    # Print Matrix C for Verification
    # ---------------------------------------------------------
    li      $v0, 4
    la      $a0, header
    syscall

    la      $t0, matrixC        # Reset Pointer to C
    li      $t1, 0              # i = 0 (Element Counter)

print_loop:
    bge     $t1, 16, exit_prog  # Process 16 elements
    
    lw      $a0, 0($t0)         # Load C[i]
    li      $v0, 1              # Print Int
    syscall
    
    li      $v0, 4
    la      $a0, space          # Print Space
    syscall
    
    # Check if we need a newline (every 4 elements)
    addi    $t1, $t1, 1         # i++
    addi    $t0, $t0, 4         # ptr++
    
    # If i % 4 == 0, print newline
    andi    $t2, $t1, 3         # i % 4
    bne     $t2, $0, print_loop
    
    li      $v0, 4
    la      $a0, newline
    syscall
    j       print_loop

exit_prog:
    li      $v0, 10
    syscall
