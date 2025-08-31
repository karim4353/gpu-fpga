# synth.py
# Python script for synthesizing the FPGA GPU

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

def synth_quartus():
    """Synthesize using Quartus for Intel/Altera FPGA."""
    synth_dir = "../synth/intel"
    quartus_cmd = (
        "quartus_map --read_settings_files=on --write_settings_files=off gpu_project -c synth.qsf && "
        "quartus_fit gpu_project && "
        "quartus_asm gpu_project && "
        "quartus_sta gpu_project"
    )
    reports_dir = "../synth/reports"
    os.makedirs(reports_dir, exist_ok=True)
    return run_command(quartus_cmd, cwd=synth_dir)

def synth_diamond():
    """Synthesize using Lattice Diamond for Lattice FPGA."""
    synth_dir = "../synth/lattice"
    diamond_cmd = (
        "diamondc ../synth/lattice/synth.lpf"
    )
    reports_dir = "../synth/reports"
    os.makedirs(reports_dir, exist_ok=True)
    return run_command(diamond_cmd, cwd=synth_dir)

def main():
    print("Synthesizing FPGA GPU...")
    print("Synthesizing for Intel/Altera (Quartus)...")
    quartus_success = synth_quartus()
    print("Synthesizing for Lattice (Diamond)...")
    diamond_success = synth_diamond()
    if quartus_success and diamond_success:
        print("All synthesis runs completed successfully!")
    else:
        print("Some synthesis runs failed!")
        sys.exit(1)

if __name__ == "__main__":
    main()