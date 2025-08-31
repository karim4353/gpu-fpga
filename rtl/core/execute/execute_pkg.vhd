library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

package execute_pkg is
    -- Opcode constants (aligned with alu_pkg and fetch_decode_pkg)
    constant OPCODE_VADD  : STD_LOGIC_VECTOR(5 downto 0) := "000001"; -- Vector addition
    constant OPCODE_VSUB  : STD_LOGIC_VECTOR(5 downto 0) := "000010"; -- Vector subtraction
    constant OPCODE_SADD  : STD_LOGIC_VECTOR(5 downto 0) := "000011"; -- Scalar addition
    constant OPCODE_SSUB  : STD_LOGIC_VECTOR(5 downto 0) := "000100"; -- Scalar subtraction
    constant OPCODE_SMUL  : STD_LOGIC_VECTOR(5 downto 0) := "000101"; -- Scalar multiplication
    constant OPCODE_LOAD  : STD_LOGIC_VECTOR(5 downto 0) := "000110"; -- Memory load
    constant OPCODE_STORE : STD_LOGIC_VECTOR(5 downto 0) := "000111"; -- Memory store
    constant OPCODE_TEXFETCH : STD_LOGIC_VECTOR(5 downto 0) := "001000"; -- Texture fetch

    -- Type definitions for execute stage
    type execute_control_t is record
        alu_en       : STD_LOGIC; -- Enable ALU operation
        mem_en       : STD_LOGIC; -- Enable memory operation
        texture_en   : STD_LOGIC; -- Enable texture unit
    end record;
end package execute_pkg;

package body execute_pkg is
end package body execute_pkg;