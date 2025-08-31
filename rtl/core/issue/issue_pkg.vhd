library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

package issue_pkg is
    -- Type definitions for issue stage
    type issue_control_t is record
        issue_en    : STD_LOGIC; -- Enable issue stage
        valid       : STD_LOGIC; -- Instruction valid signal
    end record;

    -- Constants for issue stage
    constant MAX_WARPS : integer := 8; -- Maximum number of warps
end package issue_pkg;

package body issue_pkg is
end package body issue_pkg;