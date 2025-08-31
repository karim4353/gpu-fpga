// test_texture.c
// Test program for texture mapping using FPGA GPU
#include <stdio.h>
#include <stdint.h>
#include "sw_common.h"

int main() {
    axi_driver_t *driver = axi_init();
    if (!driver) {
        fprintf(stderr, "Error: Failed to initialize AXI driver\n");
        return 1;
    }

    // Texture coordinates (u, v) in 32-bit float format
    uint32_t tex_coords[] = {
        0x3F800000, 0x3F800000, // (1.0, 1.0)
        0x00000000, 0x00000000  // (0.0, 0.0)
    };

    // Load pixel shader microcode (from pixel_shader.bin)
    uint32_t pixel_shader[] = {
        0x20010000, 0x20020004, // LD R1, R2
        0x60030001,             // TEX R3, R1
        0x02040305,             // MUL R4, R3, R5
        0x21040008,             // ST R4
        0x7C000000              // NOP
    };

    // Write texture coordinates to GPU memory (address 0x2000)
    axi_write_mem(driver, 0x2000, tex_coords, 4);

    // Write pixel shader to instruction memory (address 0x0000)
    axi_write_mem(driver, 0x0000, pixel_shader, 6);

    // Start GPU execution
    axi_start(driver);
    axi_wait(driver);

    // Read back pixel color (address 0x2008)
    uint32_t pixel_data[1];
    axi_read_mem(driver, 0x2008, pixel_data, 1);

    // Print result
    printf("Pixel color: 0x%08X\n", pixel_data[0]);

    axi_cleanup(driver);
    return 0;
}