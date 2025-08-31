# sim.tcl
# Tcl script for Vivado simulation of the GPU FPGA project

# Set project properties
set_property -name {xsim.elaborate.debug_level} -value {all} -objects [current_fileset -simset]
set_property -name {xsim.simulate.runtime} -value {all} -objects [current_fileset -simset]

# Add VHDL source files
add_files -fileset [current_fileset -simset] ../../rtl/core/alu/alu_pkg.vhd
add_files -fileset [current_fileset -simset] ../../rtl/core/control/control_pkg.vhd
add_files -fileset [current_fileset -simset] ../../rtl/core/fetch_decode/fetch_decode_pkg.vhd
add_files -fileset [current_fileset -simset] ../../rtl/core/issue/issue_pkg.vhd
add_files -fileset [current_fileset -simset] ../../rtl/core/execute/execute_pkg.vhd
add_files -fileset [current_fileset -simset] ../../rtl/core/writeback/writeback_pkg.vhd
add_files -fileset [current_fileset -simset] ../../rtl/memory/memory_pkg.vhd
add_files -fileset [current_fileset -simset] ../../rtl/interconnect/interconnect_pkg.vhd
add_files -fileset [current_fileset -simset] ../../rtl/io/io_pkg.vhd
add_files -fileset [current_fileset -simset] ../../tb/tb_pkg.vhd
add_files -fileset [current_fileset -simset] ../sim_common_pkg.vhd

add_files -fileset [current_fileset -simset] ../../rtl/core/alu/vector_alu.vhd
add_files -fileset [current_fileset -simset] ../../rtl/core/alu/scalar_alu.vhd
add_files -fileset [current_fileset -simset] ../../rtl/core/control/warp_scheduler.vhd
add_files -fileset [current_fileset -simset] ../../rtl/core/control/control_unit.vhd
add_files -fileset [current_fileset -simset] ../../rtl/core/fetch_decode/instruction_fetch.vhd
add_files -fileset [current_fileset -simset] ../../rtl/core/fetch_decode/instruction_decode.vhd
add_files -fileset [current_fileset -simset] ../../rtl/core/issue/issue_unit.vhd
add_files -fileset [current_fileset -simset] ../../rtl/core/execute/execute_unit.vhd
add_files -fileset [current_fileset -simset] ../../rtl/core/execute/texture_unit.vhd
add_files -fileset [current_fileset -simset] ../../rtl/core/writeback/writeback_unit.vhd
add_files -fileset [current_fileset -simset] ../../rtl/core/top_core.vhd
add_files -fileset [current_fileset -simset] ../../rtl/memory/register_file.vhd
add_files -fileset [current_fileset -simset] ../../rtl/memory/l1_cache.vhd
add_files -fileset [current_fileset -simset] ../../rtl/memory/sram_controller.vhd
add_files -fileset [current_fileset -simset] ../../rtl/interconnect/crossbar.vhd
add_files -fileset [current_fileset -simset] ../../rtl/io/host_interface.vhd
add_files -fileset [current_fileset -simset] ../../rtl/io/uart_interface.vhd
add_files -fileset [current_fileset -simset] ../../rtl/gpu_top.vhd

# Add testbenches
add_files -fileset [current_fileset -simset] ../../tb/tb_alu.vhd
add_files -fileset [current_fileset -simset] ../../tb/tb_control.vhd
add_files -fileset [current_fileset -simset] ../../tb/tb_fetch_decode.vhd
add_files -fileset [current_fileset -simset] ../../tb/tb_issue.vhd
add_files -fileset [current_fileset -simset] ../../tb/tb_execute.vhd
add_files -fileset [current_fileset -simset] ../../tb/tb_writeback.vhd
add_files -fileset [current_fileset -simset] ../../tb/tb_memory.vhd
add_files -fileset [current_fileset -simset] ../../tb/tb_interconnect.vhd
add_files -fileset [current_fileset -simset] ../../tb/tb_io.vhd
add_files -fileset [current_fileset -simset] ../../tb/tb_core.vhd
add_files -fileset [current_fileset -simset] ../../tb/tb_gpu_top.vhd

# Compile the design
compile_simlib -simulator xsim -library work

# Simulate each testbench
launch_simulation -simset [current_fileset -simset] -mode behavioral -top tb_alu
run 500 ns
close_sim
puts "ALU simulation completed"

launch_simulation -simset [current_fileset -simset] -mode behavioral -top tb_control
run 500 ns
close_sim
puts "Control unit simulation completed"

launch_simulation -simset [current_fileset -simset] -mode behavioral -top tb_fetch_decode
run 500 ns
close_sim
puts "Fetch/Decode simulation completed"

launch_simulation -simset [current_fileset -simset] -mode behavioral -top tb_issue
run 500 ns
close_sim
puts "Issue unit simulation completed"

launch_simulation -simset [current_fileset -simset] -mode behavioral -top tb_execute
run 500 ns
close_sim
puts "Execute unit simulation completed"

launch_simulation -simset [current_fileset -simset] -mode behavioral -top tb_writeback
run 500 ns
close_sim
puts "Writeback unit simulation completed"

launch_simulation -simset [current_fileset -simset] -mode behavioral -top tb_memory
run 500 ns
close_sim
puts "Memory subsystem simulation completed"

launch_simulation -simset [current_fileset -simset] -mode behavioral -top tb_interconnect
run 500 ns
close_sim
puts "Interconnect simulation completed"

launch_simulation -simset [current_fileset -simset] -mode behavioral -top tb_io
run 1000 ns
close_sim
puts "IO interfaces simulation completed"

launch_simulation -simset [current_fileset -simset] -mode behavioral -top tb_core
run 1000 ns
close_sim
puts "Core simulation completed"

launch_simulation -simset [current_fileset -simset] -mode behavioral -top tb_gpu_top
run 1000 ns
close_sim
puts "GPU top simulation completed"

puts "All simulations completed"