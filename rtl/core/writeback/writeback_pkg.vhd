library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

package writeback_pkg is
    -- Type definitions for writeback stage
    type writeback_control_t is record
        reg_write_en : STD_LOGIC; -- Register file write enable
        valid        : STD_LOGIC; -- Writeback valid signal
    end record;
end package writeback_pkg;

package body writeback_pkg is
end package body writeback_pkg;