# simulate.do
# Script to run simulations for the GPU FPGA project in ModelSim

# Simulate each testbench
vsim -t ps work.tb_alu
do wave.do
run 500 ns
echo "ALU simulation completed"

vsim -t ps work.tb_control
do wave.do
run 500 ns
echo "Control unit simulation completed"

vsim -t ps work.tb_fetch_decode
do wave.do
run 500 ns
echo "Fetch/Decode simulation completed"

vsim -t ps work.tb_issue
do wave.do
run 500 ns
echo "Issue unit simulation completed"

vsim -t ps work.tb_execute
do wave.do
run 500 ns
echo "Execute unit simulation completed"

vsim -t ps work.tb_writeback
do wave.do
run 500 ns
echo "Writeback unit simulation completed"

vsim -t ps work.tb_memory
do wave.do
run 500 ns
echo "Memory subsystem simulation completed"

vsim -t ps work.tb_interconnect
do wave.do
run 500 ns
echo "Interconnect simulation completed"

vsim -t ps work.tb_io
do wave.do
run 1000 ns
echo "IO interfaces simulation completed"

vsim -t ps work.tb_core
do wave.do
run 1000 ns
echo "Core simulation completed"

vsim -t ps work.tb_gpu_top
do wave.do
run 1000 ns
echo "GPU top simulation completed"

# Exit ModelSim
quit -f