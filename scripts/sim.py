# sim.py
# Python script for running simulations of the FPGA GPU

import os
import subprocess
import sys

def run_command(cmd, cwd=None):
    """Run a shell command and return its exit code."""
    result = subprocess.run(cmd, shell=True, cwd=cwd, capture_output=True, text=True)
    if result.returncode != 0:
        print(f"Error: {cmd}\n{result.stderr}")
        return False
    print(result.stdout)
    return True

def run_modelsim():
    """Run simulation using ModelSim."""
    tb_dir = "../tb"
    sim_cmd = (
        "vsim -c -do \"vlib work; "
        "vcom -2008 ../rtl/core/alu/*.vhd ../rtl/core/control/*.vhd "
        "../rtl/core/fetch_decode/*.vhd ../rtl/core/issue/*.vhd "
        "../rtl/core/execute/*.vhd ../rtl/core/writeback/*.vhd "
        "../rtl/memory/*.vhd ../rtl/interconnect/*.vhd ../rtl/io/*.vhd "
        "../rtl/*.vhd ../tb/*.vhd; "
        "vsim -t ps work.tb_gpu_top; "
        "add wave -r /*; run -all; quit\""
    )
    return run_command(sim_cmd, cwd=tb_dir)

def run_ghdl():
    """Run simulation using GHDL."""
    tb_dir = "../tb"
    analyze_cmd = (
        "ghdl -a --std=08 ../rtl/core/alu/*.vhd ../rtl/core/control/*.vhd "
        "../rtl/core/fetch_decode/*.vhd ../rtl/core/issue/*.vhd "
        "../rtl/core/execute/*.vhd ../rtl/core/writeback/*.vhd "
        "../rtl/memory/*.vhd ../rtl/interconnect/*.vhd ../rtl/io/*.vhd "
        "../rtl/*.vhd ../tb/*.vhd"
    )
    elaborate_cmd = "ghdl -e --std=08 tb_gpu_top"
    run_cmd = "ghdl -r --std=08 tb_gpu_top --vcd=simulation.vcd"
    return (run_command(analyze_cmd, cwd=tb_dir) and
            run_command(elaborate_cmd, cwd=tb_dir) and
            run_command(run_cmd, cwd=tb_dir))

def main():
    print("Running FPGA GPU simulations...")
    print("Running ModelSim simulation...")
    modelsim_success = run_modelsim()
    print("Running GHDL simulation...")
    ghdl_success = run_ghdl()
    if modelsim_success and ghdl_success:
        print("All simulations passed!")
    else:
        print("Some simulations failed!")
        sys.exit(1)

if __name__ == "__main__":
    main()