# COA Assignment 2: MIPS Programming Report

**Student Name**: Gaurav Budhwani  
**Assignment**: MIPS Assembly Programming  
**Simulator**: QtSpim / SPIM  

---

## 1. Assumptions & Environment

### General Architecture
- **ISA**: Code is written for **MIPS32** architecture.
- **Simulator**: Designed for and verified on **QtSpim** (Qt-based MIPS Simulator).
- **Execution**: The `main` label is the entry point. Programs exit cleanly via `syscall 10`.

### Memory & Data Management
- **Alignment**: All arrays and matrices are **word-aligned** (4-byte boundaries).
- **Data Order**: Matrices are stored in **Row-Major Order**.
- **Initialization**: Input data (matrices/arrays) is initialized in the `.data` segment for demonstration.
- **Register Usage**:
  - **Performance**: Prioritized register-based variables over stack storage.
  - **Conventions**: Standard `$a0-$a3` (args), `$v0-$v1` (returns), `$ra` (return addr) followed.
  - **Pointers**: Extensive use of **pointer arithmetic** (e.g., `addi $ptr, 4`) instead of index calculation (`base + i*4`) to reduce instruction count.

---

## 2. Task Reports

### Task 1: Array Statistics (Max, Min, Average)
**Objective**: Compute Highest value & index, Lowest value & index, and Average value of Array A[100].

#### Implementation Details
- **Pointer Arithmetic**: Used direct pointer incrementing to traverse the array, saving multiplication instructions inside the loop.
- **Initialization**: Max and Min are initialized with `A[0]` instead of arbitrary constants (like `0x7FFFFFFF`). This ensures robustness for any range of integer inputs.
- **Branching**: Logic optimized to minimize redundant comparisons (a new Max is checked first).

#### Console Output (Verification)
*(Input Array A contains 1..100)*
```text
Highest Value: 100
at index: 99
Lowest Value: 1
at index: 0
Average Value: 50 + 50/100
```
*Result Confirmation*: Max is 100 (at last index 99). Min is 1 (at index 0). Average of 1..100 is 50.5 (Integer: 50, Remainder: 50).

---

### Task 2: Matrix Addition
**Objective**: Add two 4x4 matrices A and B, store in C.

#### Implementation Details
- **Flattening**: The 4x4 matrix is treated as a single contiguous 1D array of 16 integers.
- **Single Loop**: Eliminated nested `row/col` loops efficiently. A single loop iterates 16 times, loading from A and B pointers and storing to C pointer.
- **Result Verification**: Added a print loop to display the result matrix C.

#### Console Output (Verification)
*(Matrix A: 1..16, Matrix B: 16..1)*
```text
Result Matrix C (4x4):
17 17 17 17 
17 17 17 17 
17 17 17 17 
17 17 17 17 
```
*Result Confirmation*: Element `A[i] + B[i]` is always `(i+1) + (16-i) = 17`.

---

### Task 3: Quick Sort
**Objective**: Sort an array using Quick Sort.

#### Implementation Details (Optimized)
- **Hoare Partition Scheme**: Implemented Hoare partition (indices starting from ends) which performs ~3x fewer swaps on average compared to the standard Lomuto partition.
- **Inlined Swaps**: Removed the overhead of `cus_swap` function call by inlining the swap logic directly.
- **Tail Call Optimization**: The second recursive call `quicksort(p+1, high)` is converted into a loop (`j qs_start`), reusing the stack frame. This reduces worst-case stack depth from **O(N)** to **O(log N)**.

#### Console Output (Verification)
*(Input: Random mixed integers including negatives)*
```text
-5, -1, 0, 2, 3, 4, 8, 9, 10, 12, 12, 12, 23, 43, 44, 45, 55, 99, 
```
*Result Confirmation*: The output array is strictly non-decreasing.

---

### Task 4: Binary Search
**Objective**: Search for an element in a sorted array.

#### Implementation Details
- **Bitwise Shifting**: specific `srl` instruction used for dividing by 2 to calculate `mid`.
- **Branching Optimization**: Checks organized to favor the "continue" paths, improving flow for pipelined processors (theoretical).
- **Search Logic**: Returns 0-based index if found, -1 if not.

#### Console Output (Verification)
*(Sorted Input: 2, 5, 8, 12, ..., 91)*
```text
Found at index: 5
Not found (-1)
```
*Result Confirmation*: searched for 23 (found at idx 5) and 100 (not present).

---

### Task 5: Matrix Multiplication (5x5)
**Objective**: Multiply two 5x5 matrices.

#### Implementation Details
- **Loop Unrolling**: Since N=5 is small and fixed, the innermost loop (`k`) is **fully unrolled** (5 explicit multiply-add blocks). This removes loop control overhead (`bge`, `addi`) for the inner calculation.
- **Register Caching**: The running sum is kept in a temporary register (`$t6`) and stored to memory only once per element.
- **Comparison to Compiler**:
  - **Unrolling**: Manual unrolling mimics `-O3` optimization for small fixed loops.
  - **Strength Reduction**: Address calculations use simplified pointer logic similar to compiler optimization.

#### Console Output (Verification)
*(Matrix A * Identity Matrix B)*
```text
Result Matrix C (5x5):
1 2 3 4 5 
6 7 8 9 10 
11 12 13 14 15 
16 17 18 19 20 
21 22 23 24 25 
```
*Result Confirmation*: Multiplication by Identity matrix yields the original matrix correctly.

---

### Task 6: Manual Assembly
**Objective**: Assemble specific MIPS code structure.

#### Assembly Table
| Address | Instruction | Type | Binary | Hex |
| :--- | :--- | :--- | :--- | :--- |
| `0x00400000` | `addi $a0, $0, 0` | I | `001000 00000 00100 0000000000000000` | `0x20040000` |
| `0x00400004` | `lw $t1, 0($gp)` | I | `100011 11100 01001 0000000000000000` | `0x8F890000` |
| `0x00400008` | `lw $t2, 4($gp)` | I | `100011 11100 01010 0000000000000100` | `0x8F8A0004` |
| `0x0040000C` | `add $t3, $t2, $t1` | R | `000000 01010 01001 01011 00000 100000` | `0x01495820` |
| `0x00400010` | `sub $t4, $t2, $t1` | R | `000000 01010 01001 01100 00000 100010` | `0x01496022` |
| `0x00400014` | `slt $t5, $t4, $t3` | R | `000000 01100 01011 01101 00000 101010` | `0x018B682A` |
| `0x00400018` | `beq $t5, $0, noswp` | I | `000100 01101 00000 0000000000000011` | `0x11A00003` |
| `0x0040001C` | `nop` | R | `000000 00000 00000 00000 00000 000000` | `0x00000000` |
| `0x00400020` | `sw $t2, 0($gp)` | I | `101011 11100 01010 0000000000000000` | `0xAF8A0000` |
| `0x00400024` | `sw $t1, 4($gp)` | I | `101011 11100 01001 0000000000000100` | `0xAF890004` |
| `0x00400028` | `j do` | J | `000010 00000100000000000000000000` | `0x08100000` |
