library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

package io_pkg is
    -- AXI4-Lite response codes
    constant AXI_RESP_OKAY   : STD_LOGIC_VECTOR(1 downto 0) := "00";
    constant AXI_RESP_SLVERR : STD_LOGIC_VECTOR(1 downto 0) := "10";

    -- Type definitions for IO interfaces
    type axi_control_t is record
        addr      : STD_LOGIC_VECTOR(31 downto 0);
        data      : STD_LOGIC_VECTOR(31 downto 0);
        write_en  : STD_LOGIC;
        read_en   : STD_LOGIC;
        valid     : STD_LOGIC;
    end record;

    type uart_control_t is record
        tx_start  : STD_LOGIC;
        tx_ready  : STD_LOGIC;
        rx_valid  : STD_LOGIC;
    end record;
end package io_pkg;

package body io_pkg is
end package body io_pkg;