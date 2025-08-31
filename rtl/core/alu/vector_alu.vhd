library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.alu_pkg.ALL;

entity vector_alu is
    Generic (
        VECTOR_WIDTH : integer := 128; -- Vector register width in bits
        SIMD_LANES   : integer := 4   -- Number of SIMD lanes
    );
    Port (
        clk         : in  STD_LOGIC;
        rst         : in  STD_LOGIC;
        enable      : in  STD_LOGIC;
        opcode      : in  STD_LOGIC_VECTOR(5 downto 0);
        src1        : in  STD_LOGIC_VECTOR(VECTOR_WIDTH-1 downto 0);
        src2        : in  STD_LOGIC_VECTOR(VECTOR_WIDTH-1 downto 0);
        dest        : out STD_LOGIC_VECTOR(VECTOR_WIDTH-1 downto 0);
        valid       : out STD_LOGIC
    );
end vector_alu;

architecture Behavioral of vector_alu is
    signal result : STD_LOGIC_VECTOR(VECTOR_WIDTH-1 downto 0);
begin
    process(clk)
        variable lane_result : STD_LOGIC_VECTOR(31 downto 0); -- 32-bit per lane
    begin
        if rising_edge(clk) then
            if rst = '1' then
                dest <= (others => '0');
                valid <= '0';
            elsif enable = '1' then
                valid <= '1';
                case opcode is
                    when OPCODE_VADD =>
                        for i in 0 to SIMD_LANES-1 loop
                            lane_result := STD_LOGIC_VECTOR(
                                UNSIGNED(src1(32*(i+1)-1 downto 32*i)) +
                                UNSIGNED(src2(32*(i+1)-1 downto 32*i))
                            );
                            result(32*(i+1)-1 downto 32*i) <= lane_result;
                        end loop;
                    when OPCODE_VSUB =>
                        for i in 0 to SIMD_LANES-1 loop
                            lane_result := STD_LOGIC_VECTOR(
                                UNSIGNED(src1(32*(i+1)-1 downto 32*i)) -
                                UNSIGNED(src2(32*(i+1)-1 downto 32*i))
                            );
                            result(32*(i+1)-1 downto 32*i) <= lane_result;
                        end loop;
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