# assembler.py
# Python script to assemble GPU microcode into binary format

import sys
import re

# Opcode table from isa_definition.asm
opcodes = {
    'ADD': '000000',
    'SUB': '000001',
    'MUL': '000010',
    'DIV': '000011',
    'VADD': '000100',
    'VMUL': '000101',
    'LD': '001000',
    'ST': '001001',
    'JMP': '010000',
    'BRZ': '010001',
    'BRNZ': '010010',
    'TEX': '011000',
    'NOP': '011111'
}

def parse_register(reg):
    """Parse register (R0-R31 or V0-V7) to 5-bit binary."""
    if reg.startswith('R'):
        reg_num = int(reg[1:])
        if 0 <= reg_num <= 31:
            return format(reg_num, '05b')
        else:
            raise ValueError(f"Invalid register: {reg}")
    elif reg.startswith('V'):
        reg_num = int(reg[1:])
        if 0 <= reg_num <= 7:
            return format(reg_num, '05b')
        else:
            raise ValueError(f"Invalid vector register: {reg}")
    else:
        raise ValueError(f"Unknown register type: {reg}")

def assemble_instruction(line):
    """Assemble a single instruction into a 32-bit binary string."""
    line = line.strip()
    if not line or line.startswith('#'):
        return None

    # Split instruction into parts
    parts = re.split(r'\s*,\s*|\s+', line)
    parts = [p for p in parts if p]

    if not parts:
        return None

    opcode = parts[0].upper()
    if opcode not in opcodes:
        raise ValueError(f"Unknown opcode: {opcode}")

    # Initialize fields
    opcode_bin = opcodes[opcode]
    dest_bin = '00000'
    src1_bin = '00000'
    src2_bin = '00000'
    imm_bin = '00000000000'

    # Parse based on instruction type
    if opcode in ['ADD', 'SUB', 'MUL', 'DIV', 'VADD', 'VMUL']:
        if len(parts) != 4:
            raise ValueError(f"Expected 3 operands for {opcode}, got {len(parts)-1}")
        dest_bin = parse_register(parts[1])
        src1_bin = parse_register(parts[2])
        src2_bin = parse_register(parts[3])
    elif opcode in ['LD', 'ST']:
        if len(parts) != 4:
            raise ValueError(f"Expected 3 operands for {opcode}, got {len(parts)-1}")
        dest_bin = parse_register(parts[1])
        src1_bin = parse_register(parts[2])
        imm_bin = format(int(parts[3]), '011b')
    elif opcode in ['JMP', 'BRZ', 'BRNZ']:
        if len(parts) != 2:
            raise ValueError(f"Expected 1 operand for {opcode}, got {len(parts)-1}")
        imm_bin = format(int(parts[1]), '011b')
    elif opcode == 'TEX':
        if len(parts) != 3:
            raise ValueError(f"Expected 2 operands for {opcode}, got {len(parts)-1}")
        dest_bin = parse_register(parts[1])
        src1_bin = parse_register(parts[2])
    elif opcode == 'NOP':
        if len(parts) != 1:
            raise ValueError(f"NOP takes no operands, got {len(parts)-1}")

    # Combine fields into 32-bit instruction
    instruction = f"{opcode_bin}_{dest_bin}_{src1_bin}_{src2_bin}_{imm_bin}"
    return instruction

def assemble_file(input_file, output_file):
    """Assemble an input .asm file to a binary .bin file."""
    instructions = []
    with open(input_file, 'r') as f:
        for line in f:
            binary = assemble_instruction(line)
            if binary:
                instructions.append(binary)

    with open(output_file, 'w') as f:
        for instr in instructions:
            f.write(f"{instr}\n")

if __name__ == "__main__":
    if len(sys.argv) != 3:
        print("Usage: python assembler.py <input.asm> <output.bin>")
        sys.exit(1)
    
    input_file = sys.argv[1]
    output_file = sys.argv[2]
    try:
        assemble_file(input_file, output_file)
        print(f"Assembly completed: {output_file}")
    except Exception as e:
        print(f"Error: {e}")
        sys.exit(1)