library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

package interconnect_pkg is
    -- Request record
    type crossbar_req_t is record
        addr     : STD_LOGIC_VECTOR(31 downto 0); -- Address
        data     : STD_LOGIC_VECTOR(127 downto 0); -- Write data
        write_en : STD_LOGIC;                     -- Write enable
        valid    : STD_LOGIC;                     -- Request valid
    end record;

    -- Response record
    type crossbar_resp_t is record
        data  : STD_LOGIC_VECTOR(127 downto 0); -- Read data
        valid : STD_LOGIC;                      -- Response valid
        error : STD_LOGIC;                      -- Error signal
    end record;

    -- Arrays for multiple ports
    type crossbar_req_array_t is array (natural range <>) of crossbar_req_t;
    type crossbar_resp_array_t is array (natural range <>) of crossbar_resp_t;

    -- Constants for interconnect
    constant MAX_PORTS : integer := 8; -- Maximum number of crossbar ports
end package interconnect_pkg;

package body interconnect_pkg is
end package body interconnect_pkg;