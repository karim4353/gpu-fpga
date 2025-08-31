library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

package control_pkg is
    -- Control signals record
    type control_signals_t is record
        fetch_en    : STD_LOGIC; -- Enable fetch stage
        decode_en   : STD_LOGIC; -- Enable decode stage
        issue_en    : STD_LOGIC; -- Enable issue stage
        execute_en  : STD_LOGIC; -- Enable execute stage
        writeback_en: STD_LOGIC; -- Enable writeback stage
        alu_vector  : STD_LOGIC; -- Enable vector ALU
        alu_scalar  : STD_LOGIC; -- Enable scalar ALU
    end record;

    -- Opcode constants (aligned with alu_pkg)
    constant OPCODE_VADD : STD_LOGIC_VECTOR(5 downto 0) := "000001"; -- Vector addition
    constant OPCODE_VSUB : STD_LOGIC_VECTOR(5 downto 0) := "000010"; -- Vector subtraction
    constant OPCODE_SADD : STD_LOGIC_VECTOR(5 downto 0) := "000011"; -- Scalar addition
    constant OPCODE_SSUB : STD_LOGIC_VECTOR(5 downto 0) := "000100"; -- Scalar subtraction
    constant OPCODE_SMUL : STD_LOGIC_VECTOR(5 downto 0) := "000101"; -- Scalar multiplication
end package control_pkg;

package body control_pkg is
end package body control_pkg;