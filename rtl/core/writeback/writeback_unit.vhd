library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.writeback_pkg.ALL;
use work.execute_pkg.ALL;

entity writeback_unit is
    Generic (
        REG_ADDR_WIDTH : integer := 5;   -- Register address width
        DATA_WIDTH     : integer := 128  -- Data width (vector register)
    );
    Port (
        clk             : in  STD_LOGIC;
        rst             : in  STD_LOGIC;
        enable          : in  STD_LOGIC;                     -- Enable writeback stage
        opcode_in       : in  STD_LOGIC_VECTOR(5 downto 0);  -- Opcode from execute stage
        result_in       : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0); -- Execution result
        dest_reg_in     : in  STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0); -- Destination register
        warp_id_in      : in  STD_LOGIC_VECTOR(3 downto 0);  -- Warp ID
        reg_write_en    : out STD_LOGIC;                     -- Register file write enable
        reg_write_addr  : out STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0); -- Register write address
        reg_write_data  : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0); -- Register write data
        warp_id_out     : out STD_LOGIC_VECTOR(3 downto 0);  -- Warp ID pass-through
        valid_out       : out STD_LOGIC                      -- Writeback complete
    );
end writeback_unit;

architecture Behavioral of writeback_unit is
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                reg_write_en <= '0';
                reg_write_addr <= (others => '0');
                reg_write_data <= (others => '0');
                warp_id_out <= (others => '0');
                valid_out <= '0';
            elsif enable = '1' then
                warp_id_out <= warp_id_in;
                case opcode_in is
                    when OPCODE_VADD | OPCODE_VSUB | OPCODE_SADD | OPCODE_SSUB | OPCODE_SMUL =>
                        -- Write result to register file
                        reg_write_en <= '1';
                        reg_write_addr <= dest_reg_in;
                        reg_write_data <= result_in;
                        valid_out <= '1';
                    when OPCODE_LOAD =>
                        -- Write loaded data to register file
                        reg_write_en <= '1';
                        reg_write_addr <= dest_reg_in;
                        reg_write_data <= result_in; -- Assume result_in contains loaded data
                        valid_out <= '1';
                    when OPCODE_STORE =>
                        -- No register write for store
                        reg_write_en <= '0';
                        valid_out <= '1';
                    when others =>
                        reg_write_en <= '0';
                        valid_out <= '0';
                end case;
            else
                reg_write_en <= '0';
                valid_out <= '0';
            end if;
        end if;
    end process;
end Behavioral;