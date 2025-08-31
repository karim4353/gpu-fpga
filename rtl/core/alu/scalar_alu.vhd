library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.alu_pkg.ALL;

entity scalar_alu is
    Generic (
        DATA_WIDTH : integer := 32 -- Scalar register width in bits
    );
    Port (
        clk         : in  STD_LOGIC;
        rst         : in  STD_LOGIC;
        enable      : in  STD_LOGIC;
        opcode      : in  STD_LOGIC_VECTOR(5 downto 0);
        src1        : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
        src2        : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
        dest        : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
        valid       : out STD_LOGIC
    );
end scalar_alu;

architecture Behavioral of scalar_alu is
    signal result : STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                dest <= (others => '0');
                valid <= '0';
            elsif enable = '1' then
                valid <= '1';
                case opcode is
                    when OPCODE_SADD =>
                        result <= STD_LOGIC_VECTOR(
                            UNSIGNED(src1) + UNSIGNED(src2)
                        );
                    when OPCODE_SSUB =>
                        result <= STD_LOGIC_VECTOR(
                            UNSIGNED(src1) - UNSIGNED(src2)
                        );
                    when OPCODE_SMUL =>
                        result <= STD_LOGIC_VECTOR(
                            UNSIGNED(src1) * UNSIGNED(src2)
                        );
                    when others =>
                        result <= (others => '0');
                        valid <= '0';
                end case;
                dest <= result;
            else
                valid <= '0';
            end if;
        end if;
    end process;
end Behavioral;