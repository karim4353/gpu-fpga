# test.py
# Python script for running tests on the FPGA GPU

import os
import subprocess
import sys
from sw.host_driver.driver import AxiDriver

def run_command(cmd, cwd=None):
    """Run a shell command and return its exit code."""
    result = subprocess.run(cmd, shell=True, cwd=cwd, capture_output=True, text=True)
    if result.returncode != 0:
        print(f"Error: {cmd}\n{result.stderr}")
        return False
    print(result.stdout)
    return True

def run_test_program(test_name):
    """Run a test program and check its output."""
    driver_dir = "../sw/host_driver"
    test_path = os.path.join(driver_dir, test_name)
    if not os.path.exists(test_path):
        print(f"Error: Test program {test_path} not found")
        return False
    return run_command(f"./{test_name}", cwd=driver_dir)

def run_python_test():
    """Run a simple test using the Python driver."""
    try:
        driver = AxiDriver()
        print("Testing AXI driver...")
        driver.reset()
        driver.write_reg(0x08, 0xDEADBEEF)  # Write to DATA_IN
        value = driver.read_reg(0x0C)       # Read from DATA_OUT
        print(f"Read back: 0x{value:08X}")
        driver.start()
        driver.wait()
        print("Python driver test passed")
        return True
    except Exception as e:
        print(f"Python driver test failed: {e}")
        return False

def main():
    print("Running FPGA GPU tests...")
    tests = ["test_triangle", "test_texture"]
    success = True
    for test in tests:
        print(f"Running {test}...")
        if not run_test_program(test):
            success = False
    if not run_python_test():
        success = False
    if success:
        print("All tests passed!")
    else:
        print("Some tests failed!")
        sys.exit(1)

if __name__ == "__main__":
    main()