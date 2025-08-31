// sw_common.h
// Common header for FPGA GPU software components

#ifndef SW_COMMON_H
#define SW_COMMON_H

#include <stdint.h>

// Driver context type
typedef struct axi_driver axi_driver_t;

// Function prototypes
axi_driver_t* axi_init(void);
void axi_cleanup(axi_driver_t *driver);
void axi_write_reg(axi_driver_t *driver, uint32_t offset, uint32_t value);
uint32_t axi_read_reg(axi_driver_t *driver, uint32_t offset);
void axi_write_mem(axi_driver_t *driver, uint32_t addr, uint32_t *data, size_t len);
void axi_read_mem(axi_driver_t *driver, uint32_t addr, uint32_t *data, size_t len);
void axi_start(axi_driver_t *driver);
void axi_reset(axi_driver_t *driver);
int axi_is_busy(axi_driver_t *driver);
void axi_wait(axi_driver_t *driver);

#endif // SW_COMMON_H