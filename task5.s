# Task 5: Matrix Multiplication (Optimized for N=5)
# Objective: Multiply two 5x5 matrices.
# Optimization: Fully unrolled inner loop (k).

.data
    matrixA: .word 1, 2, 3, 4, 5
             .word 6, 7, 8, 9, 10
             .word 11, 12, 13, 14, 15
             .word 16, 17, 18, 19, 20
             .word 21, 22, 23, 24, 25

    matrixB: .word 1, 0, 0, 0, 0
             .word 0, 1, 0, 0, 0
             .word 0, 0, 1, 0, 0
             .word 0, 0, 0, 1, 0
             .word 0, 0, 0, 0, 1

    matrixC: .space 100
    
    newline: .asciiz "\n"
    space:   .asciiz " "
    header:  .asciiz "Result Matrix C (5x5):\n"

.text
.globl main

main:
    la      $s0, matrixA        # Base A
    la      $s1, matrixB        # Base B
    la      $s2, matrixC        # Base C
    
    li      $t0, 0              # i = 0

loop_i:
    bge     $t0, 5, end_calc
    
    li      $t1, 0              # j = 0

loop_j:
    bge     $t1, 5, next_i
    
    # Calculate C[i][j] = Sum(A[i][k] * B[k][j]) for k=0..4
    
    # We need addresses of A[i][0] and B[0][j]
    # Addr_A_row_start = A + (i * 20)
    mul     $t2, $t0, 20
    add     $t3, $s0, $t2       # t3 = &A[i][0]
    
    # Addr_B_col_start = B + (j * 4)
    mul     $t4, $t1, 4
    add     $t5, $s1, $t4       # t5 = &B[0][j]
    
    li      $t6, 0              # Sum = 0
    
    # Unrolled Loop k=0..4
    lw      $t7, 0($t3)         # A[i][0]
    lw      $t8, 0($t5)         # B[0][j]
    mul     $t9, $t7, $t8
    add     $t6, $t6, $t9
    
    lw      $t7, 4($t3)         # A[i][1]
    lw      $t8, 20($t5)        # B[1][j]
    mul     $t9, $t7, $t8
    add     $t6, $t6, $t9
    
    lw      $t7, 8($t3)         # A[i][2]
    lw      $t8, 40($t5)        # B[2][j]
    mul     $t9, $t7, $t8
    add     $t6, $t6, $t9
    
    lw      $t7, 12($t3)        # A[i][3]
    lw      $t8, 60($t5)        # B[3][j]
    mul     $t9, $t7, $t8
    add     $t6, $t6, $t9
    
    lw      $t7, 16($t3)        # A[i][4]
    lw      $t8, 80($t5)        # B[4][j]
    mul     $t9, $t7, $t8
    add     $t6, $t6, $t9
    
    # Store to C
    sw      $t6, 0($s2)
    addi    $s2, $s2, 4         # C++
    
    addi    $t1, $t1, 1         # j++
    j       loop_j

next_i:
    addi    $t0, $t0, 1         # i++
    j       loop_i

end_calc:
    # ---------------------------------------------------------
    # Print Matrix C
    # ---------------------------------------------------------
    li      $v0, 4
    la      $a0, header
    syscall

    la      $t0, matrixC        # ptr = C
    li      $t1, 0              # i = 0

print_loop:
    bge     $t1, 25, exit_prog  # 25 elements
    
    lw      $a0, 0($t0)
    li      $v0, 1
    syscall
    
    li      $v0, 4
    la      $a0, space
    syscall
    
    addi    $t1, $t1, 1
    addi    $t0, $t0, 4
    
    # Newline every 5 elements (N=5)
    li      $t3, 5
    div     $t1, $t3
    mfhi    $t4                 # Remainder
    bne     $t4, $0, print_loop
    
    li      $v0, 4
    la      $a0, newline
    syscall
    j       print_loop

exit_prog:
    li      $v0, 10
    syscall
