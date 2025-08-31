# isa_definition.asm
# Assembly definition of GPU ISA for the FPGA GPU project
# Instruction format: 32-bit fixed-length
# Fields: [opcode:6 | dest:5 | src1:5 | src2:5 | immediate:11]

# Opcode definitions (used by assembler.py)
.define ADD  000000  # dest = src1 + src2
.define SUB  000001  # dest = src1 - src2
.define MUL  000010  # dest = src1 * src2
.define DIV  000011  # dest = src1 / src2
.define VADD 000100  # Vector addition (4x32-bit)
.define VMUL 000101  # Vector multiplication (4x32-bit)
.define LD   001000  # Load from memory: dest = mem[src1 + imm]
.define ST   001001  # Store to memory: mem[src1 + imm] = src2
.define JMP  010000  # Jump to PC + immediate
.define BRZ  010001  # Branch if src1 == 0 to PC + immediate
.define BRNZ 010010  # Branch if src1 != 0 to PC + immediate
.define TEX  011000  # Texture fetch: dest = texture[src1]
.define NOP  011111  # No operation

# Register definitions
# General-purpose registers (32-bit)
.define R0   00000
.define R1   00001
.define R2   00010
.define R3   00011
.define R4   00100
.define R5   00101
.define R6   00110
.define R7   00111
.define R8   01000
.define R9   01001
.define R10  01010
.define R11  01011
.define R12  01100
.define R13  01101
.define R14  01110
.define R15  01111
.define R16  10000
.define R17  10001
.define R18  10010
.define R19  10011
.define R20  10100
.define R21  10101
.define R22  10110
.define R23  10111
.define R24  11000
.define R25  11001
.define R26  11010
.define R27  11011
.define R28  11100
.define R29  11101
.define R30  11110
.define R31  11111

# Vector registers (4x32-bit)
.define V0   00000
.define V1   00001
.define V2   00010
.define V3   00011
.define V4   00100
.define V5   00101
.define V6   00110
.define V7   00111

# Example instructions (for reference, not executed)
# ADD R1, R2, R3     # Encodes to: 000000_00001_00010_00011_00000000000
# LD R4, R5, 16      # Encodes to: 001000_00100_00101_00000_00000100000
# VADD V1, V2, V3    # Encodes to: 000100_00001_00010_00011_00000000000
# JMP 100            # Encodes to: 010000_00000_00000_00000_00001100100
# TEX R3, R1         # Encodes to: 011000_00011_00001_00000_00000000000
# NOP                # Encodes to: 011111_00000_00000_00000_00000000000