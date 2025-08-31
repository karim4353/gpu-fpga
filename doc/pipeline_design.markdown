# Pipeline Stages Design

## Overview
The GPU core implements a five-stage pipeline to maximize throughput and efficiency: Fetch, Decode, Issue, Execute, and Writeback. Each stage is designed to operate concurrently, with inter-stage registers to handle data dependencies and hazards.

## Pipeline Stages
1. **Fetch Stage**:
   - **Function**: Retrieves instructions from memory.
   - **Components**: Instruction fetch unit (`rtl/core/fetch_decode/instruction_fetch.vhd`).
   - **Key Features**: Supports branch prediction and instruction prefetching.
2. **Decode Stage**:
   - **Function**: Decodes instructions and extracts operands.
   - **Components**: Instruction decode unit (`rtl/core/fetch_decode/instruction_decode.vhd`).
   - **Key Features**: Handles register file access and immediate value extraction.
3. **Issue Stage**:
   - **Function**: Schedules instructions to execution units.
   - **Components**: Issue unit (`rtl/core/issue/issue_unit.vhd`).
   - **Key Features**: Warp scheduling for thread groups, hazard detection.
4. **Execute Stage**:
   - **Function**: Performs arithmetic, memory, or control operations.
   - **Components**: Vector ALU, scalar ALU, texture unit, memory access (`rtl/core/execute/`).
   - **Key Features**: SIMD execution, parallel memory access.
5. **Writeback Stage**:
   - **Function**: Writes results back to the register file or memory.
   - **Components**: Writeback unit (`rtl/core/writeback/writeback_unit.vhd`).
   - **Key Features**: Resolves data dependencies, updates status registers.

## Pipeline Control
- **Warp Scheduler**: Manages thread groups (`rtl/core/control/warp_scheduler.vhd`).
- **Control Unit**: Coordinates pipeline stages and handles stalls (`rtl/core/control/control_unit.vhd`).
- **Hazard Handling**: Data forwarding and stall insertion for resolving dependencies.

## Performance Considerations
- **Clock Frequency**: Targeted at 100–200 MHz, depending on FPGA platform.
- **Throughput**: One instruction per cycle per warp, with multiple warps in flight.
- **Latency**: 5 cycles for most instructions, higher for memory operations.

## Verification
Each stage is verified using dedicated testbenches (`tb/tb_fetch_decode.vhd`, `tb/tb_issue.vhd`, etc.).