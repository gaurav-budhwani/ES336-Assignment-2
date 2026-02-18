# Task 1: Array Statistics (Optimized)
# Objective: Compute Highest value & index, Lowest value & index, and Average value of Array A[100].
# Optimization:
# 1. Pointer Arithmetic: Avoids `i * 4` multiplication in every iteration.
# 2. Initialization: Initialize Min/Max with A[0] to avoid unnecessary updates and magic numbers.
# 3. Efficient Branching: Streamlined comparisons.

.data
array:  .word   1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20
        .word   21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40
        .word   41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60
        .word   61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80
        .word   81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99, 100

n:      .word   100
str_highest: .asciiz "Highest Value: "
str_index: .asciiz "at index: "
str_lowest: .asciiz "Lowest Value: "
str_average: .asciiz "Average Value: "
str_plus: .asciiz " + "
str_slash: .asciiz "/"
newline: .asciiz "\n"

.text
.globl main

main:
    la      $gp, array              # $gp = Base Address of Array
    lw      $t0, n                  # $t0 = N (100)
    
    # Initialization Phase
    # Load A[0] to initialize Max and Min.
    # This avoids using artificial limits (like 0x7FFFFFFF) and 
    # ensures correct behavior even if array has extreme values.
    lw      $t4, 0($gp)             # Load A[0]
    
    move    $v0, $t4                # Max Value = A[0]
    li      $v1, 0                  # Max Index = 0
    
    move    $s0, $t4                # Min Value = A[0]
    li      $s1, 0                  # Min Index = 0
    
    move    $s2, $t4                # Sum = A[0]
    
    # Pointer and Loop Setup
    addi    $t1, $gp, 4             # Current Pointer = Base + 4 (Start at A[1])
    li      $t2, 1                  # Current Index i = 1
    
loop:
    beq     $t2, $t0, end_loop      # If i == N, exit loop
    
    lw      $t4, 0($t1)             # Load A[i]
    add     $s2, $s2, $t4           # Sum += A[i]
    
    # Compare for Max
    # Branch optimization: If new value > current max, it CANNOT be new min (unless max==min initialized).
    # Since we initialized validly, we can check max first.
    bgt     $t4, $v0, new_max
    
    # Compare for Min
    blt     $t4, $s0, new_min
    
    j       next_iter

new_max:
    move    $v0, $t4                # Update Max Value
    move    $v1, $t2                # Update Max Index
    j       next_iter               # Skip Min check (A[i] > Max >= Min)

new_min:
    move    $s0, $t4                # Update Min Value
    move    $s1, $t2                # Update Min Index

next_iter:
    addi    $t1, $t1, 4             # Pointer++
    addi    $t2, $t2, 1             # Index++
    j       loop

end_loop:
    # Average Calculation
    div     $s2, $t0                # Sum / N
    mflo    $s2                     # Quotient
    mfhi    $s3                     # Remainder

    # Printing Results
    
    # Save Max Value in temp because $v0 is used for syscalls
    move    $t4, $v0

    # Print Highest
    li      $v0, 4
    la      $a0, str_highest
    syscall
    li      $v0, 1
    move    $a0, $t4
    syscall
    li      $v0, 4
    la      $a0, newline
    syscall
    
    # Print Max Index
    la      $a0, str_index
    syscall
    li      $v0, 1
    move    $a0, $v1
    syscall
    li      $v0, 4
    la      $a0, newline
    syscall

    # Print Lowest
    li      $v0, 4
    la      $a0, str_lowest
    syscall
    li      $v0, 1
    move    $a0, $s0
    syscall
    li      $v0, 4
    la      $a0, newline
    syscall
    
    # Print Min Index
    la      $a0, str_index
    syscall
    li      $v0, 1
    move    $a0, $s1
    syscall
    li      $v0, 4
    la      $a0, newline
    syscall

    # Print Average (Quotient + Remainder/N)
    la      $a0, str_average
    syscall
    li      $v0, 1
    move    $a0, $s2
    syscall
    li      $v0, 4
    la      $a0, str_plus
    syscall
    li      $v0, 1
    move    $a0, $s3
    syscall
    li      $v0, 4
    la      $a0, str_slash
    syscall
    li      $v0, 1
    move    $a0, $t0
    syscall
    
    # Exit
    li      $v0, 10
    syscall
