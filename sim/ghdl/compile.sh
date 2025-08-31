#!/bin/bash
# compile.sh
# Shell script to compile VHDL files for the GPU FPGA project using GHDL

# Set GHDL options
GHDL="ghdl"
GHDL_FLAGS="-a --std=08 --work=work"

# Create work directory if it doesn't exist
mkdir -p work

# Compile VHDL packages
$GHDL $GHDL_FLAGS ../../rtl/core/alu/alu_pkg.vhd
$GHDL $GHDL_FLAGS ../../rtl/core/control/control_pkg.vhd
$GHDL $GHDL_FLAGS ../../rtl/core/fetch_decode/fetch_decode_pkg.vhd
$GHDL $GHDL_FLAGS ../../rtl/core/issue/issue_pkg.vhd
$GHDL $GHDL_FLAGS ../../rtl/core/execute/execute_pkg.vhd
$GHDL $GHDL_FLAGS ../../rtl/core/writeback/writeback_pkg.vhd
$GHDL $GHDL_FLAGS ../../rtl/memory/memory_pkg.vhd
$GHDL $GHDL_FLAGS ../../rtl/interconnect/interconnect_pkg.vhd
$GHDL $GHDL_FLAGS ../../rtl/io/io_pkg.vhd
$GHDL $GHDL_FLAGS ../../tb/tb_pkg.vhd

# Compile VHDL source files
$GHDL $GHDL_FLAGS ../../rtl/core/alu/vector_alu.vhd
$GHDL $GHDL_FLAGS ../../rtl/core/alu/scalar_alu.vhd
$GHDL $GHDL_FLAGS ../../rtl/core/control/warp_scheduler.vhd
$GHDL $GHDL_FLAGS ../../rtl/core/control/control_unit.vhd
$GHDL $GHDL_FLAGS ../../rtl/core/fetch_decode/instruction_fetch.vhd
$GHDL $GHDL_FLAGS ../../rtl/core/fetch_decode/instruction_decode.vhd
$GHDL $GHDL_FLAGS ../../rtl/core/issue/issue_unit.vhd
$GHDL $GHDL_FLAGS ../../rtl/core/execute/execute_unit.vhd
$GHDL $GHDL_FLAGS ../../rtl/core/execute/texture_unit.vhd
$GHDL $GHDL_FLAGS ../../rtl/core/writeback/writeback_unit.vhd
$GHDL $GHDL_FLAGS ../../rtl/core/top_core.vhd
$GHDL $GHDL_FLAGS ../../rtl/memory/register_file.vhd
$GHDL $GHDL_FLAGS ../../rtl/memory/l1_cache.vhd
$GHDL $GHDL_FLAGS ../../rtl/memory/sram_controller.vhd
$GHDL $GHDL_FLAGS ../../rtl/interconnect/crossbar.vhd
$GHDL $GHDL_FLAGS ../../rtl/io/host_interface.vhd
$GHDL $GHDL_FLAGS ../../rtl/io/uart_interface.vhd
$GHDL $GHDL_FLAGS ../../rtl/gpu_top.vhd

# Compile testbenches
$GHDL $GHDL_FLAGS ../../tb/tb_alu.vhd
$GHDL $GHDL_FLAGS ../../tb/tb_control.vhd
$GHDL $GHDL_FLAGS ../../tb/tb_fetch_decode.vhd
$GHDL $GHDL_FLAGS ../../tb/tb_issue.vhd
$GHDL $GHDL_FLAGS ../../tb/tb_execute.vhd
$GHDL $GHDL_FLAGS ../../tb/tb_writeback.vhd
$GHDL $GHDL_FLAGS ../../tb/tb_memory.vhd
$GHDL $GHDL_FLAGS ../../tb/tb_interconnect.vhd
$GHDL $GHDL_FLAGS ../../tb/tb_io.vhd
$GHDL $GHDL_FLAGS ../../tb/tb_core.vhd
$GHDL $GHDL_FLAGS ../../tb/tb_gpu_top.vhd

# Elaborate testbenches
$GHDL -e --std=08 -fexplicit tb_alu
$GHDL -e --std=08 -fexplicit tb_control
$GHDL -e --std=08 -fexplicit tb_fetch_decode
$GHDL -e --std=08 -fexplicit tb_issue
$GHDL -e --std=08 -fexplicit tb_execute
$GHDL -e --std=08 -fexplicit tb_writeback
$GHDL -e --std=08 -fexplicit tb_memory
$GHDL -e --std=08 -fexplicit tb_interconnect
$GHDL -e --std=08 -fexplicit tb_io
$GHDL -e --std=08 -fexplicit tb_core
$GHDL -e --std=08 -fexplicit tb_gpu_top

echo "Compilation and elaboration completed"