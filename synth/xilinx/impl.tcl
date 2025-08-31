# impl.tcl
# Tcl script for Vivado implementation of the GPU FPGA project

# Open the synthesized design
open_run synth_1

# Implementation settings
set_property -name {STEPS.OPT_DESIGN.ARGS.DIRECTIVE} -value {Explore} -objects [get_runs impl_1]
set_property -name {STEPS.PLACE_DESIGN.ARGS.DIRECTIVE} -value {Explore} -objects [get_runs impl_1]
set_property -name {STEPS.PHYS_OPT_DESIGN.IS_ENABLED} -value {true} -objects [get_runs impl_1]
set_property -name {STEPS.ROUTE_DESIGN.ARGS.DIRECTIVE} -value {Explore} -objects [get_runs impl_1]

# Run implementation
launch_runs impl_1 -to_step route_design -jobs 4
wait_on_run impl_1

# Generate bitstream
write_bitstream -force ../gpu_fpga_project.bit

# Generate reports
report_timing_summary -file ../reports/timing_report.txt
report_utilization -file ../reports/utilization_report.txt
report_power -file ../reports/power_report.txt

puts "Implementation completed"