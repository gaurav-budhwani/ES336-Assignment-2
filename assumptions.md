# Assumptions for MIPS Assignment

## General Architecture
- **ISA**: Code is written for **MIPS32**.
- **Simulator**: Designed for and verified on **QtSpim** (Qt-based MIPS Simulator).
- **Execution**: The `main` label is the entry point. Programs exit via `syscall 10`.

## Memory & Data Management
- **Alignment**: All arrays and matrices are **word-aligned** (4-byte boundaries).
- **Data Order**: Matrices are stored in **Row-Major Order**.
- **Initialization**: Input data (matrices/arrays) is initialized in the `.data` segment for demonstration.
- **Register Usage**:
  - Prioritized **register-based variables** for performance.
  - **Function Calls**: Standard conventions (`$a0-$a3`, `$v0-$v1`, `$ra`) followed.
  - **Pointers**: Extensive use of pointer arithmetic (`addi $ptr, 4`) instead of index calculation.

## Task-Specific Assumptions & Optimizations

### Task 1: Array Statistics
- **Optimizations**: 
  - Uses direct pointer arithmetic.
  - Initializes Min/Max with `A[0]` to handle any integer range correctly.
  - Minimized branching in the inner loop.

### Task 2: Matrix Addition
- **Optimizations**:
  - **Flattening**: Treats 4x4 matrix as a single 1D array of 16 integers.
  - **Single Loop**: Eliminates nested loop overhead entirely.
  - **Pointers**: Uses three moving pointers for A, B, and C.
  - **Output**: Prints the resulting matrix C for verification.

### Task 3: Quick Sort
- **Algorithm**: Recursive Quick Sort using **Hoare Partition Scheme**.
- **Optimizations**:
  - **Hoare Partition**: Fewer swaps than Lomuto.
  - **Inlined Swaps**: Removed function call overhead.
  - **Tail Call Optimization**: Reduced stack depth to O(log N).
  - **Register Caching**: Array base pointer cached in `$s6`.

### Task 4: Binary Search
- **Sort Assumption**: Input array is sorted.
- **Optimizations**:
  - **Bitwise Shift**: `srl` used for division by 2.
  - **Branching**: Streamlined comparison logic.

### Task 5: Matrix Multiplication
- **Size**: Fixed at 5x5.
- **Optimizations**:
  - **Loop Unrolling**: Inner loop (`k=0..4`) fully unrolled.
  - **Register Caching**: Accumulator kept in register `$t6`.
  - **Comparison**: Mimics `-O3` compiler behavior.
  - **Output**: Prints the resulting matrix C for verification.

### Task 6: Manual Assembly
- **Base Address**: Text segment starts at `0x00400000`.
- **Decoding**: Standard MIPS32 opcode/funct fields used.
