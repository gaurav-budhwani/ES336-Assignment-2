# Task 6: Manual Assembly

## Code Snippet
```mips
Do:     addi $a0, $0, $0     # 0: Initialize $a0 = 0
        lw   $t1, 0($gp)     # 1: Load word from $gp+0 to $t1
        lw   $t2, 4($gp)     # 2: Load word from $gp+4 to $t2
        add  $t3, $t2, $t1   # 3: $t3 = $t2 + $t1
        sub  $t4, $t2, $t1   # 4: $t4 = $t2 - $t1
        slt  $t5, $t4, $t3   # 5: Set $t5 = 1 if $t4 < $t3 else 0
        beq  $t5, $0, noswp  # 6: If $t5 == 0, jump to noswp (PC + 4 + offset)
        nop                  # 7: Delay Slot
swp:    sw   $t2, 0($gp)     # 8: Store $t2 to $gp+0
        sw   $t1, 4($gp)     # 9: Store $t1 to $gp+4
noswp:  j    do              # 10: Jump back to Start
```

## Assumptions
- **Base Address**: `0x00400000`
- **Register Map**:
  - `$0` ($zero): 0
  - `$a0`: 4
  - `$t1`: 9
  - `$t2`: 10
  - `$t3`: 11
  - `$t4`: 12
  - `$t5`: 13
  - `$gp`: 28
- **Branch/Jump**:
  - `beq`: Target is `noswp` (Instr 10). PC is at Instr 7 (0x1C). Offset = (Target - (PC+4))/4 = (0x28 - 0x20)/4 = 2. Wait.
    - PC of `beq` is `0x00400018`.
    - PC+4 is `0x0040001C`.
    - Target `noswp` is at `0x00400028`.
    - Offset = (0x28 - 0x1C) / 4 = 12 / 4 = 3.
  - `j`: Target is `Do` (Instr 0). Address `0x00400000`.
    - Index = 0x00400000 >> 2 = 0x0100000.
    - Instr Code = 0x08000000 | Index = 0x08100000.

## Assembly Table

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
