library ieee;
use ieee.std_logic_1164.all;

package ip_pkg is
    -- Constants for AXI interface
    constant AXI_ADDR_WIDTH : integer := 32;
    constant AXI_DATA_WIDTH : integer := 32;
    constant AXI_RESP_OKAY  : std_logic_vector(1 downto 0) := "00";
    constant AXI_RESP_EXOKAY: std_logic_vector(1 downto 0) := "01";
    constant AXI_RESP_SLVERR: std_logic_vector(1 downto 0) := "10";
    constant AXI_RESP_DECERR: std_logic_vector(1 downto 0) := "11";

    -- Target selection for PLL
    constant TARGET : string := "ALTERA"; -- or "LATTICE"
end package ip_pkg;