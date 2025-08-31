library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.fetch_decode_pkg.ALL;

entity instruction_decode is
    Generic (
        INSTR_WIDTH : integer := 32; -- Instruction width
        REG_ADDR_WIDTH : integer := 5 -- Register address width
    );
    Port (
        clk          : in  STD_LOGIC;
        rst          : in  STD_LOGIC;
        enable       : in  STD_LOGIC; -- Enable decode stage
        instr_in     : in  STD_LOGIC_VECTOR(INSTR_WIDTH-1 downto 0); -- Input instruction
        opcode_out   : out STD_LOGIC_VECTOR(5 downto 0); -- Decoded opcode
        dest_reg     : out STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0); -- Destination register
        src1_reg     : out STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0); -- Source register 1
        src2_reg     : out STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0); -- Source register 2
        immediate    : out STD_LOGIC_VECTOR(10 downto 0); -- Immediate value
        valid        : out STD_LOGIC -- Decoded instruction valid
    );
end instruction_decode;

architecture Behavioral of instruction_decode is
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                opcode_out <= (others => '0');
                dest_reg <= (others => '0');
                src1_reg <= (others => '0');
                src2_reg <= (others => '0');
                immediate <= (others => '0');
                valid <= '0';
            elsif enable = '1' then
                -- Decode instruction fields
                opcode_out <= instr_in(31 downto 26);
                dest_reg <= instr_in(25 downto 21);
                src1_reg <= instr_in(20 downto 16);
                src2_reg <= instr_in(15 downto 11);
                immediate <= instr_in(10 downto 0);
                valid <= '1';
            else
                valid <= '0';
            end if;
        end if;
    end process;
end Behavioral;