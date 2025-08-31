// driver.c
// C driver for AXI4-Lite interface to interact with FPGA GPU
#include <stdio.h>
#include <stdlib.h>
#include <fcntl.h>
#include <sys/mman.h>
#include <unistd.h>
#include "sw_common.h"

// Memory-mapped registers (base address and offsets)
#define AXI_BASE_ADDR 0x43C00000
#define REG_CONTROL   0x00  // Control register (start, reset)
#define REG_STATUS    0x04  // Status register (done, busy)
#define REG_DATA_IN   0x08  // Input data register
#define REG_DATA_OUT  0x0C  // Output data register
#define REG_ADDR      0x10  // Memory address for read/write
#define MEM_SIZE      0x1000 // 4KB memory-mapped region

// Driver context
struct axi_driver {
    int fd;
    volatile uint32_t *base;
};

// Initialize AXI driver
axi_driver_t* axi_init() {
    axi_driver_t *driver = malloc(sizeof(axi_driver_t));
    if (!driver) {
        fprintf(stderr, "Error: Failed to allocate driver memory\n");
        return NULL;
    }

    driver->fd = open("/dev/mem", O_RDWR | O_SYNC);
    if (driver->fd < 0) {
        fprintf(stderr, "Error: Failed to open /dev/mem\n");
        free(driver);
        return NULL;
    }

    driver->base = (uint32_t *)mmap(NULL, MEM_SIZE, PROT_READ | PROT_WRITE, MAP_SHARED, driver->fd, AXI_BASE_ADDR);
    if (driver->base == MAP_FAILED) {
        fprintf(stderr, "Error: Failed to map AXI memory\n");
        close(driver->fd);
        free(driver);
        return NULL;
    }

    return driver;
}

// Cleanup AXI driver
void axi_cleanup(axi_driver_t *driver) {
    if (driver) {
        munmap((void *)driver->base, MEM_SIZE);
        close(driver->fd);
        free(driver);
    }
}

// Write to AXI register
void axi_write_reg(axi_driver_t *driver, uint32_t offset, uint32_t value) {
    driver->base[offset >> 2] = value;
}

// Read from AXI register
uint32_t axi_read_reg(axi_driver_t *driver, uint32_t offset) {
    return driver->base[offset >> 2];
}

// Write data to GPU memory
void axi_write_mem(axi_driver_t *driver, uint32_t addr, uint32_t *data, size_t len) {
    axi_write_reg(driver, REG_ADDR, addr);
    for (size_t i = 0; i < len; i++) {
        axi_write_reg(driver, REG_DATA_IN, data[i]);
    }
}

// Read data from GPU memory
void axi_read_mem(axi_driver_t *driver, uint32_t addr, uint32_t *data, size_t len) {
    axi_write_reg(driver, REG_ADDR, addr);
    for (size_t i = 0; i < len; i++) {
        data[i] = axi_read_reg(driver, REG_DATA_OUT);
    }
}

// Start GPU execution
void axi_start(axi_driver_t *driver) {
    axi_write_reg(driver, REG_CONTROL, 0x1); // Set start bit
}

// Reset GPU
void axi_reset(axi_driver_t *driver) {
    axi_write_reg(driver, REG_CONTROL, 0x2); // Set reset bit
}

// Check if GPU is busy
int axi_is_busy(axi_driver_t *driver) {
    return (axi_read_reg(driver, REG_STATUS) & 0x1) != 0;
}

// Wait for GPU completion
void axi_wait(axi_driver_t *driver) {
    while (axi_is_busy(driver)) {
        usleep(1000); // Wait 1ms
    }
}