// test_triangle.c
// Test program for rendering a triangle using FPGA GPU
#include <stdio.h>
#include <stdint.h>
#include "sw_common.h"

int main() {
    axi_driver_t *driver = axi_init();
    if (!driver) {
        fprintf(stderr, "Error: Failed to initialize AXI driver\n");
        return 1;
    }

    // Vertex data: 3 vertices (x, y, z, w) in 32-bit float format
    uint32_t vertex_data[] = {
        0x3F800000, 0x00000000, 0x00000000, 0x3F800000, // (1.0, 0.0, 0.0, 1.0)
        0x00000000, 0x3F800000, 0x00000000, 0x3F800000, // (0.0, 1.0, 0.0, 1.0)
        0xBF800000, 0x00000000, 0x00000000, 0x3F800000  // (-1.0, 0.0, 0.0, 1.0)
    };

    // Load vertex shader microcode (from vertex_shader.bin)
    uint32_t vertex_shader[] = {
        0x20010000, 0x20020004, 0x20030008, 0x2004000C, // LD R1-R4
        0x10010105, 0x10010106, 0x10010107,             // VADD V1
        0x21010010, 0x21020014, 0x21030018, 0x2104001C, // ST R1-R4
        0x7C000000                                       // NOP
    };

    // Write vertex data to GPU memory (address 0x1000)
    axi_write_mem(driver, 0x1000, vertex_data, 12);

    // Write vertex shader to instruction memory (address 0x0000)
    axi_write_mem(driver, 0x0000, vertex_shader, 8);

    // Start GPU execution
    axi_start(driver);
    axi_wait(driver);

    // Read back transformed vertices (address 0x1010)
    uint32_t output_data[12];
    axi_read_mem(driver, 0x1010, output_data, 12);

    // Print results
    printf("Transformed vertices:\n");
    for (int i = 0; i < 12; i += 4) {
        printf("Vertex %d: (0x%08X, 0x%08X, 0x%08X, 0x%08X)\n",
               i / 4, output_data[i], output_data[i + 1], output_data[i + 2], output_data[i + 3]);
    }

    axi_cleanup(driver);
    return 0;
}