library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

package alu_pkg is
    -- ALU opcode constants
    constant OPCODE_VADD : STD_LOGIC_VECTOR(5 downto 0) := "000001"; -- Vector addition
    constant OPCODE_VSUB : STD_LOGIC_VECTOR(5 downto 0) := "000010"; -- Vector subtraction
    constant OPCODE_SADD : STD_LOGIC_VECTOR(5 downto 0) := "000011"; -- Scalar addition
    constant OPCODE_SSUB : STD_LOGIC_VECTOR(5 downto 0) := "000100"; -- Scalar subtraction
    constant OPCODE_SMUL : STD_LOGIC_VECTOR(5 downto 0) := "000101"; -- Scalar multiplication

    -- Type definitions
    type alu_operation is (
        VADD, VSUB, SADD, SSUB, SMUL, NONE
    );
end package alu_pkg;

package body alu_pkg is
end package body alu_pkg;