# driver.py
# Python wrapper for AXI driver to interact with FPGA GPU
import ctypes
import time
from ctypes import c_uint32, c_size_t, POINTER

# Load the shared library
try:
    driver_lib = ctypes.CDLL("./libdriver.so")
except OSError as e:
    raise RuntimeError(f"Failed to load libdriver.so: {e}")

# Define function prototypes
driver_lib.axi_init.restype = ctypes.c_void_p
driver_lib.axi_cleanup.argtypes = [ctypes.c_void_p]
driver_lib.axi_write_reg.argtypes = [ctypes.c_void_p, c_uint32, c_uint32]
driver_lib.axi_read_reg.argtypes = [ctypes.c_void_p, c_uint32]
driver_lib.axi_read_reg.restype = c_uint32
driver_lib.axi_write_mem.argtypes = [ctypes.c_void_p, c_uint32, POINTER(c_uint32), c_size_t]
driver_lib.axi_read_mem.argtypes = [ctypes.c_void_p, c_uint32, POINTER(c_uint32), c_size_t]
driver_lib.axi_start.argtypes = [ctypes.c_void_p]
driver_lib.axi_reset.argtypes = [ctypes.c_void_p]
driver_lib.axi_is_busy.argtypes = [ctypes.c_void_p]
driver_lib.axi_is_busy.restype = ctypes.c_int
driver_lib.axi_wait.argtypes = [ctypes.c_void_p]

class AxiDriver:
    def __init__(self):
        self.driver = driver_lib.axi_init()
        if not self.driver:
            raise RuntimeError("Failed to initialize AXI driver")

    def __del__(self):
        driver_lib.axi_cleanup(self.driver)

    def write_reg(self, offset: int, value: int):
        driver_lib.axi_write_reg(self.driver, c_uint32(offset), c_uint32(value))

    def read_reg(self, offset: int) -> int:
        return driver_lib.axi_read_reg(self.driver, c_uint32(offset))

    def write_mem(self, addr: int, data: list):
        arr = (c_uint32 * len(data))(*data)
        driver_lib.axi_write_mem(self.driver, c_uint32(addr), arr, c_size_t(len(data)))

    def read_mem(self, addr: int, len: int) -> list:
        arr = (c_uint32 * len)()
        driver_lib.axi_read_mem(self.driver, c_uint32(addr), arr, c_size_t(len))
        return list(arr)

    def start(self):
        driver_lib.axi_start(self.driver)

    def reset(self):
        driver_lib.axi_reset(self.driver)

    def is_busy(self) -> bool:
        return driver_lib.axi_is_busy(self.driver) != 0

    def wait(self):
        driver_lib.axi_wait(self.driver)