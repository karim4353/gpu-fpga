# GPU Architecture Overview

## Introduction
This document provides a high-level overview of the custom GPU architecture designed for implementation on an FPGA. The GPU is optimized for parallel processing, supporting graphics rendering and general-purpose computing tasks. The architecture emphasizes modularity, scalability, and compatibility with multiple FPGA platforms.

## Architecture Components
The GPU architecture is divided into several key components:
- **Core Pipeline**: A multi-stage pipeline handling instruction fetch, decode, issue, execution, and writeback.
- **Memory Subsystem**: Includes a multi-ported register file, L1 cache, and SRAM controller for efficient data access.
- **Control Unit**: Manages instruction scheduling and thread execution via a warp scheduler.
- **Interconnect**: A non-blocking crossbar switch for communication between core and memory.
- **IO Interfaces**: AXI4-Lite for host communication and an optional UART for debugging.

## Design Goals
- **Performance**: Achieve high throughput for SIMD operations and graphics workloads.
- **Flexibility**: Support a custom Instruction Set Architecture (ISA) for diverse applications.
- **Portability**: Compatible with Xilinx, Intel/Altera, and Lattice FPGAs.
- **Verification**: Comprehensive testbenches for functional and timing verification.

## Block Diagram
Refer to `block_diagram.pdf` for a visual representation of the architecture, illustrating the interconnections between the pipeline, memory, and IO components.

## Key Features
- **SIMD Execution**: Vector ALU for parallel arithmetic operations.
- **Pipelined Design**: Five-stage pipeline to maximize throughput.
- **Scalable Memory**: Configurable L1 cache and register file sizes.
- **Host Integration**: AXI4-Lite interface for seamless host-FPGA communication.

## Next Steps
Detailed specifications for each component are provided in the following documents:
- `instruction_set.md`: Custom GPU ISA.
- `pipeline_design.md`: Pipeline stage details.
- `memory_hierarchy.md`: Memory subsystem design.