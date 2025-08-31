# synth.tcl
# Tcl script for Vivado synthesis of the GPU FPGA project

# Create project
create_project -force gpu_fpga_project ./gpu_fpga_project -part xc7a100tcsg324-1

# Add VHDL source files
add_files ../../rtl/core/alu/alu_pkg.vhd
add_files ../../rtl/core/control/control_pkg.vhd
add_files ../../rtl/core/fetch_decode/fetch_decode_pkg.vhd
add_files ../../rtl/core/issue/issue_pkg.vhd
add_files ../../rtl/core/execute/execute_pkg.vhd
add_files ../../rtl/core/writeback/writeback_pkg.vhd
add_files ../../rtl/memory/memory_pkg.vhd
add_files ../../rtl/interconnect/interconnect_pkg.vhd
add_files ../../rtl/io/io_pkg.vhd

add_files ../../rtl/core/alu/vector_alu.vhd
add_files ../../rtl/core/alu/scalar_alu.vhd
add_files ../../rtl/core/control/warp_scheduler.vhd
add_files ../../rtl/core/control/control_unit.vhd
add_files ../../rtl/core/fetch_decode/instruction_fetch.vhd
add_files ../../rtl/core/fetch_decode/instruction_decode.vhd
add_files ../../rtl/core/issue/issue_unit.vhd
add_files ../../rtl/core/execute/execute_unit.vhd
add_files ../../rtl/core/execute/texture_unit.vhd
add_files ../../rtl/core/writeback/writeback_unit.vhd
add_files ../../rtl/core/top_core.vhd
add_files ../../rtl/memory/register_file.vhd
add_files ../../rtl/memory/l1_cache.vhd
add_files ../../rtl/memory/sram_controller.vhd
add_files ../../rtl/interconnect/crossbar.vhd
add_files ../../rtl/io/host_interface.vhd
add_files ../../rtl/io/uart_interface.vhd
add_files ../../rtl/gpu_top.vhd

# Add constraints file
add_files -fileset constrs_1 constraints.xdc
set_property target_constrs_file constraints.xdc [current_fileset -constrset]

# Set top module
set_property top gpu_top [current_fileset]

# Synthesis settings
set_property -name {STEPS.SYNTH_DESIGN.ARGS.FLATTEN_HIERARCHY} -value {none} -objects [get_runs synth_1]
set_property -name {STEPS.SYNTH_DESIGN.ARGS.RETIMING} -value {true} -objects [get_runs synth_1]

# Run synthesis
launch_runs synth_1 -jobs 4
wait_on_run synth_1

# Generate reports
report_timing_summary -file ../reports/timing_report.txt
report_utilization -file ../reports/utilization_report.txt
report_power -file ../reports/power_report.txt

puts "Synthesis completed"