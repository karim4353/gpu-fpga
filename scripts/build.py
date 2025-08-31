# build.py
# Python script for building the FPGA GPU project (software and microcode)

import os
import subprocess
import sys

def run_command(cmd, cwd=None):
    """Run a shell command and return its exit code."""
    result = subprocess.run(cmd, shell=True, cwd=cwd, capture_output=True, text=True)
    if result.returncode != 0:
        print(f"Error: {cmd}\n{result.stderr}")
        sys.exit(result.returncode)
    print(result.stdout)
    return result.returncode

def build_microcode():
    """Assemble microcode in sw/microcode/."""
    microcode_dir = "../sw/microcode"
    asm_files = ["vertex_shader.asm", "pixel_shader.asm"]
    for asm_file in asm_files:
        input_path = os.path.join(microcode_dir, asm_file)
        output_path = os.path.join(microcode_dir, asm_file.replace(".asm", ".bin"))
        if os.path.exists(input_path):
            run_command(f"python assembler.py {input_path} {output_path}", cwd=microcode_dir)
        else:
            print(f"Warning: {input_path} not found, skipping")

def build_driver():
    """Build the host driver and test programs."""
    driver_dir = "../sw/host_driver"
    run_command("make", cwd=driver_dir)

def main():
    print("Building FPGA GPU project...")
    build_microcode()
    build_driver()
    print("Build completed successfully!")

if __name__ == "__main__":
    main()