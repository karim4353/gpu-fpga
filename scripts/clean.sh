#!/bin/bash
# clean.sh
# Shell script to clean generated files in the FPGA GPU project

echo "Cleaning generated files..."

# Clean microcode binaries
rm -f ../sw/microcode/*.bin

# Clean driver and test programs
make -C ../sw/host_driver clean

# Clean simulation files
rm -rf ../tb/work ../tb/*.vcd ../tb/*.wlf

# Clean synthesis outputs
rm -rf ../synth/intel/output_files ../synth/intel/*.rpt ../synth/intel/*.smsg
rm -rf ../synth/lattice/*.rpt ../synth/lattice/*.log ../synth/lattice/*.dir

# Clean reports
rm -f ../synth/reports/*.txt

echo "Clean completed!"