# Task 4: Binary Search (Optimized)
# Objective: Binary Search on sorted Array A[10].
# Optimization:
# 1. Bitwise Shift: Use `srl` for division by 2.
# 2. Branch Minimization: Check equality last to favor common case (inequality).
# 3. Register reuse.

.data
array:  .word 2, 5, 8, 12, 16, 23, 38, 56, 72, 91
size:   .word 10
newline:.asciiz "\n"
found_msg: .asciiz "Found at index: "
not_found_msg: .asciiz "Not found (-1)\n"

.text
.globl main

main:
    # Test 1: Search for 23
    la      $a0, array
    lw      $a1, size
    li      $a2, 23
    jal     binary_search
    
    move    $a0, $v0
    jal     print_result
    
    # Test 2: Search for 100
    la      $a0, array
    lw      $a1, size
    li      $a2, 100
    jal     binary_search
    
    move    $a0, $v0
    jal     print_result
    
    li      $v0, 10
    syscall

# binary_search(arr, size, target)
binary_search:
    li      $t0, 0                  # Low
    addi    $t1, $a1, -1            # High = Size - 1
    
bs_loop:
    bgt     $t0, $t1, not_found     # if Low > High, exit
    
    # Mid = (Low + High) / 2
    add     $t2, $t0, $t1
    srl     $t2, $t2, 1             # Logical Shift Right (Div by 2)
    
    # Load A[Mid]
    sll     $t3, $t2, 2             # offset = Mid * 4
    add     $t3, $a0, $t3           # &A[Mid]
    lw      $t4, 0($t3)             # Value
    
    # Compare
    beq     $t4, $a2, found         # Found
    
    # Optimize: If Value < Target, Low = Mid + 1. Else High = Mid - 1
    # Use branch delay slot if possible (not in SPIM usually, but logic holds)
    blt     $t4, $a2, go_higher
    
    # go_lower: High = Mid - 1
    addi    $t1, $t2, -1
    j       bs_loop

go_higher:
    addi    $t0, $t2, 1
    j       bs_loop

found:
    move    $v0, $t2
    jr      $ra

not_found:
    li      $v0, -1
    jr      $ra

# Print Helper
print_result:
    move    $t0, $a0
    li      $t1, -1
    beq     $t0, $t1, pr_fail
    
    li      $v0, 4
    la      $a0, found_msg
    syscall
    
    li      $v0, 1
    move    $a0, $t0
    syscall
    
    li      $v0, 4
    la      $a0, newline
    syscall
    jr      $ra

pr_fail:
    li      $v0, 4
    la      $a0, not_found_msg
    syscall
    jr      $ra
