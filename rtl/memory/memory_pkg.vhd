library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

package memory_pkg is
    -- Type definitions for memory subsystem
    type memory_control_t is record
        read_en  : STD_LOGIC; -- Read enable
        write_en : STD_LOGIC; -- Write enable
        valid    : STD_LOGIC; -- Valid signal
    end record;

    -- Constants for memory subsystem
    constant VECTOR_REG_SIZE : integer := 128; -- Vector register width
    constant SCALAR_REG_SIZE : integer := 32;  -- Scalar register width
    constant CACHE_LINE_SIZE : integer := 64;  -- Cache line size in bytes
end package memory_pkg;

package body memory_pkg is
end package body memory_pkg;