# Memory Subsystem Design

## Overview
The memory subsystem is designed to provide fast, parallel access to data for the GPU core. It includes on-chip storage, caching, and interfaces to external memory, optimized for graphics and parallel computing workloads.

## Components
1. **Register File**:
   - **Description**: Multi-ported register file for vector and scalar registers.
   - **Implementation**: `rtl/memory/register_file.vhd`.
   - **Features**:
     - 32 vector registers (128-bit) and 16 scalar registers (32-bit).
     - Supports simultaneous read/write by multiple threads.
     - Configurable size via generics.
2. **L1 Cache**:
   - **Description**: On-chip cache for data and texture storage.
   - **Implementation**: `rtl/memory/l1_cache.vhd`.
   - **Features**:
     - 16 KB, 4-way set-associative.
     - Write-back policy for performance.
     - Supports texture sampling for graphics workloads.
3. **SRAM Controller**:
   - **Description**: Manages on-chip SRAM/BRAM for fast data storage.
   - **Implementation**: `rtl/memory/sram_controller.vhd`.
   - **Features**:
     - Interfaces with FPGA block RAM.
     - Configurable address space and latency.
4. **Interconnect**:
   - **Description**: Non-blocking crossbar for core-memory communication.
   - **Implementation**: `rtl/interconnect/crossbar.vhd`.
   - **Features**:
     - Supports multiple simultaneous transactions.
     - Low-latency data routing.

## Memory Hierarchy
- **Level 1**: Register file (fastest, thread-local storage).
- **Level 2**: L1 cache (shared across warps, low latency).
- **Level 3**: On-chip SRAM/BRAM (larger capacity, moderate latency).
- **Level 4**: External DDR memory (optional, via `rtl/ip/ddr_controller.vhd`).

## Design Considerations
- **Bandwidth**: Optimized for high-throughput SIMD operations.
- **Latency**: Minimized through pipelined memory access and caching.
- **Scalability**: Configurable cache and register file sizes for different FPGA platforms.

## Verification
The memory subsystem is tested using `tb/tb_memory.vhd`, which verifies register file access, cache coherence, and SRAM controller functionality.