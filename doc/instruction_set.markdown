# Custom GPU Instruction Set Architecture (ISA) Specification

## Overview
The custom GPU ISA is designed for efficient execution of graphics and parallel computing workloads. It supports Single Instruction, Multiple Data (SIMD) operations, scalar operations, and memory access instructions, optimized for the FPGA-based GPU.

## Instruction Format
Each instruction is 32 bits, with the following fields:
- **Opcode (6 bits)**: Specifies the instruction type.
- **Destination Register (5 bits)**: Target register for result.
- **Source Register 1 (5 bits)**: First source operand.
- **Source Register 2 (5 bits)**: Second source operand.
- **Immediate/Offset (11 bits)**: Immediate value or memory offset.
- **Control Bits (3 bits)**: Flags for conditional execution or pipeline control.

## Instruction Categories
1. **Arithmetic Instructions**:
   - `VADD`: Vector addition (SIMD).
   - `VSUB`: Vector subtraction.
   - `SMUL`: Scalar multiplication.
   - `SDIV`: Scalar division.
2. **Memory Instructions**:
   - `LOAD`: Load data from L1 cache or SRAM.
   - `STORE`: Store data to memory.
   - `TEXFETCH`: Fetch texture data (optional).
3. **Control Instructions**:
   - `BRANCH`: Conditional or unconditional branch.
   - `JUMP`: Absolute jump to address.
   - `SYNC`: Synchronize thread warps.
4. **Special Instructions**:
   - `NOP`: No operation.
   - `HALT`: Stop execution.

## Register File
- **Vector Registers**: 32 registers (V0–V31), each 128 bits wide for SIMD operations.
- **Scalar Registers**: 16 registers (S0–S15), each 32 bits wide.
- **Special Registers**: Program counter (PC), status register (SR).

## Example Instruction
```
VADD V1, V2, V3
```
- Opcode: `VADD` (6'h01)
- Destination: V1 (5'h01)
- Source 1: V2 (5'h02)
- Source 2: V3 (5'h03)
- Encoded: `000001 00001 00010 00011 00000000000`

## Notes
- Instructions are fetched and decoded in the `fetch_decode` module (`rtl/core/fetch_decode/`).
- The ISA is extensible to support additional operations via microcode updates (`sw/microcode/`).