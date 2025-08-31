# compile.do
# Script to compile VHDL files for the GPU FPGA project in ModelSim

# Create and map work library
vlib work
vmap work work

# Compile VHDL packages
vcom -work work ../rtl/core/alu/alu_pkg.vhd
vcom -work work ../rtl/core/control/control_pkg.vhd
vcom -work work ../rtl/core/fetch_decode/fetch_decode_pkg.vhd
vcom -work work ../rtl/core/issue/issue_pkg.vhd
vcom -work work ../rtl/core/execute/execute_pkg.vhd
vcom -work work ../rtl/core/writeback/writeback_pkg.vhd
vcom -work work ../rtl/memory/memory_pkg.vhd
vcom -work work ../rtl/interconnect/interconnect_pkg.vhd
vcom -work work ../rtl/io/io_pkg.vhd
vcom -work work ../tb/tb_pkg.vhd

# Compile VHDL source files
vcom -work work ../rtl/core/alu/vector_alu.vhd
vcom -work work ../rtl/core/alu/scalar_alu.vhd
vcom -work work ../rtl/core/control/warp_scheduler.vhd
vcom -work work ../rtl/core/control/control_unit.vhd
vcom -work work ../rtl/core/fetch_decode/instruction_fetch.vhd
vcom -work work ../rtl/core/fetch_decode/instruction_decode.vhd
vcom -work work ../rtl/core/issue/issue_unit.vhd
vcom -work work ../rtl/core/execute/execute_unit.vhd
vcom -work work ../rtl/core/execute/texture_unit.vhd
vcom -work work ../rtl/core/writeback/writeback_unit.vhd
vcom -work work ../rtl/core/top_core.vhd
vcom -work work ../rtl/memory/register_file.vhd
vcom -work work ../rtl/memory/l1_cache.vhd
vcom -work work ../rtl/memory/sram_controller.vhd
vcom -work work ../rtl/interconnect/crossbar.vhd
vcom -work work ../rtl/io/host_interface.vhd
vcom -work work ../rtl/io/uart_interface.vhd
vcom -work work ../rtl/gpu_top.vhd

# Compile testbenches
vcom -work work ../tb/tb_alu.vhd
vcom -work work ../tb/tb_control.vhd
vcom -work work ../tb/tb_fetch_decode.vhd
vcom -work work ../tb/tb_issue.vhd
vcom -work work ../tb/tb_execute.vhd
vcom -work work ../tb/tb_writeback.vhd
vcom -work work ../tb/tb_memory.vhd
vcom -work work ../tb/tb_interconnect.vhd
vcom -work work ../tb/tb_io.vhd
vcom -work work ../tb/tb_core.vhd
vcom -work work ../tb/tb_gpu_top.vhd

# Report compilation status
echo "Compilation completed"