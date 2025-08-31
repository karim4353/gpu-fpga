#!/bin/bash
# run.sh
# Shell script to run simulations for the GPU FPGA project using GHDL

# Set GHDL run options
GHDL="ghdl"
GHDL_RUN_FLAGS="--std=08 --vcd=sim_output.vcd"

# Run simulations for each testbench
$GHDL -r tb_alu $GHDL_RUN_FLAGS --stop-time=500ns
echo "ALU simulation completed"

$GHDL -r tb_control $GHDL_RUN_FLAGS --stop-time=500ns
echo "Control unit simulation completed"

$GHDL -r tb_fetch_decode $GHDL_RUN_FLAGS --stop-time=500ns
echo "Fetch/Decode simulation completed"

$GHDL -r tb_issue $GHDL_RUN_FLAGS --stop-time=500ns
echo "Issue unit simulation completed"

$GHDL -r tb_execute $GHDL_RUN_FLAGS --stop-time=500ns
echo "Execute unit simulation completed"

$GHDL -r tb_writeback $GHDL_RUN_FLAGS --stop-time=500ns
echo "Writeback unit simulation completed"

$GHDL -r tb_memory $GHDL_RUN_FLAGS --stop-time=500ns
echo "Memory subsystem simulation completed"

$GHDL -r tb_interconnect $GHDL_RUN_FLAGS --stop-time=500ns
echo "Interconnect simulation completed"

$GHDL -r tb_io $GHDL_RUN_FLAGS --stop-time=1000ns
echo "IO interfaces simulation completed"

$GHDL -r tb_core $GHDL_RUN_FLAGS --stop-time=1000ns
echo "Core simulation completed"

$GHDL -r tb_gpu_top $GHDL_RUN_FLAGS --stop-time=1000ns
echo "GPU top simulation completed"

echo "All simulations completed"
echo "VCD output generated in sim_output.vcd"