# GPU FPGA Project
**An open-source GPU architecture for FPGAs — custom ISA, pipelined core, and full software stack for simulation, synthesis, and testing.**  

---

## Overview
This project implements a custom GPU architecture on an FPGA, designed for high-performance graphics processing and parallel computing tasks. The design includes a custom Instruction Set Architecture (ISA), a pipelined GPU core, memory subsystems, and host interfaces. The project is structured to support simulation, synthesis, and verification across multiple FPGA platforms (Xilinx, Intel/Altera, Lattice).

## Repository Structure
- **doc/**: Design documentation, specifications, and diagrams.
- **rtl/**: VHDL source files for the GPU core, memory, interconnect, and IO interfaces.
- **tb/**: Testbenches for verifying individual components and the entire GPU.
- **sim/**: Simulation scripts for ModelSim, GHDL, and Vivado Simulator.
- **synth/**: Synthesis scripts and constraints for Xilinx, Intel/Altera, and Lattice FPGAs.
- **sw/**: Software components, including microcode, host drivers, and test programs.
- **scripts/**: Automation scripts for building, testing, simulation, and synthesis.
- **ip/**: Reusable IP blocks, such as AXI BRAM controller and PLL.

## Setup Instructions
1. **Prerequisites**:
   - VHDL simulator (e.g., ModelSim, GHDL, or Vivado Simulator).
   - FPGA synthesis tools (e.g., Xilinx Vivado, Intel Quartus, Lattice Diamond).
   - Python 3.x for running automation scripts.
   - C compiler (e.g., gcc) for building host drivers.
   - Git for cloning the repository.

2. **Clone the Repository**:
   ```bash
   git clone <repository_url>
   cd gpu_fpga_project
   ```

3. **Simulation**:
   - Navigate to `sim/modelsim/` for ModelSim simulations:
     ```bash
     do compile.do
     do simulate.do
     ```
   - For GHDL, use:
     ```bash
     cd sim/ghdl
     ./compile.sh
     ./run.sh
     ```
   - For Vivado, use:
     ```bash
     cd sim/vivado_sim
     vivado -mode tcl -source sim.tcl
     ```

4. **Synthesis**:
   - For Xilinx FPGAs:
     ```bash
     cd synth/xilinx
     vivado -mode tcl -source synth.tcl
     ```
   - For Intel/Altera FPGAs:
     ```bash
     cd synth/intel
     quartus_sh --flow compile synth.qsf
     ```
   - For Lattice FPGAs:
     ```bash
     cd synth/lattice
     diamondc synth.lpf
     ```

5. **Building Software**:
   - Assemble microcode:
     ```bash
     cd sw/microcode
     python assembler.py isa_definition.asm
     ```
   - Build host driver:
     ```bash
     cd sw/host_driver
     make
     ```

6. **Running Tests**:
   - Execute testbenches:
     ```bash
     cd scripts
     python test.py
     ```
   - Run test programs:
     ```bash
     cd sw/host_driver/test_programs
     ./test_triangle
     ./test_texture
     ```

## Contributing
Contributions are welcome! Please follow these steps:
1. Fork the repository.
2. Create a feature branch (`git checkout -b feature/YourFeature`).
3. Commit your changes (`git commit -m "Add YourFeature"`).
4. Push to the branch (`git push origin feature/YourFeature`).
5. Open a pull request.

## License
See the [LICENSE](LICENSE) file for details.

## Contact
For questions or issues, please open an issue on the repository or contact the project maintainer.