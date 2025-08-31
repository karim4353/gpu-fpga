# Block Diagram Description

## Overview
The `block_diagram.pdf` file provides a visual representation of the GPU architecture, illustrating the interconnections between major components. Since direct generation of PDF content is not supported here, this document describes the contents of the block diagram.

## Diagram Contents
The block diagram includes the following components:
- **GPU Core**: Depicts the five-stage pipeline (Fetch, Decode, Issue, Execute, Writeback).
- **Memory Subsystem**: Shows the register file, L1 cache, SRAM controller, and optional DDR controller.
- **Interconnect**: Illustrates the non-blocking crossbar connecting the core and memory.
- **IO Interfaces**: Displays the AXI4-Lite host interface and optional UART for debugging.
- **Control Unit**: Highlights the warp scheduler and control unit managing pipeline flow.

## Connections
- **Core to Memory**: Bidirectional data flow via the crossbar interconnect.
- **Host to GPU**: AXI4-Lite interface for instruction and data transfer.
- **Control Signals**: Flow from the control unit to all pipeline stages and memory components.

## Notes
- The diagram is referenced in `gpu_architecture.md` for a high-level overview.
- It is generated using diagramming tools (e.g., Visio, draw.io) and saved as `block_diagram.pdf` in the `doc/` directory.
- For implementation details, refer to the VHDL files in `rtl/` and testbenches in `tb/`.