library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.execute_pkg.ALL;
use work.alu_pkg.ALL;
use work.fetch_decode_pkg.ALL;

entity execute_unit is
    Generic (
        REG_ADDR_WIDTH : integer := 5;   -- Register address width
        DATA_WIDTH     : integer := 128; -- Vector data width
        SCALAR_WIDTH   : integer := 32   -- Scalar data width
    );
    Port (
        clk             : in  STD_LOGIC;
        rst             : in  STD_LOGIC;
        enable          : in  STD_LOGIC;                     -- Enable execute stage
        opcode_in       : in  STD_LOGIC_VECTOR(5 downto 0);  -- Opcode from issue
        dest_reg_in     : in  STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0); -- Destination register
        src1_data       : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);     -- Source data 1
        src2_data       : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);     -- Source data 2
        immediate_in    : in  STD_LOGIC_VECTOR(10 downto 0); -- Immediate value
        warp_id_in      : in  STD_LOGIC_VECTOR(3 downto 0);  -- Warp ID
        mem_addr        : out STD_LOGIC_VECTOR(31 downto 0); -- Memory address for load/store
        mem_data_out    : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0); -- Data to memory
        mem_write_en    : out STD_LOGIC;                    -- Memory write enable
        result_out      : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0); -- Execution result
        dest_reg_out    : out STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0); -- Destination register
        warp_id_out     : out STD_LOGIC_VECTOR(3 downto 0); -- Warp ID pass-through
        valid_out       : out STD_LOGIC                     -- Result valid
    );
end execute_unit;

architecture Behavioral of execute_unit is
    signal alu_result : STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
    signal alu_valid  : STD_LOGIC;
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                result_out <= (others => '0');
                dest_reg_out <= (others => '0');
                warp_id_out <= (others => '0');
                mem_addr <= (others => '0');
                mem_data_out <= (others => '0');
                mem_write_en <= '0';
                valid_out <= '0';
            elsif enable = '1' then
                -- Default outputs
                mem_write_en <= '0';
                valid_out <= '0';
                dest_reg_out <= dest_reg_in;
                warp_id_out <= warp_id_in;

                case opcode_in is
                    when OPCODE_VADD | OPCODE_VSUB =>
                        -- Vector ALU operations (handled by external vector_alu)
                        valid_out <= '1';
                        result_out <= alu_result; -- Assume vector_alu result is connected
                    when OPCODE_SADD | OPCODE_SSUB | OPCODE_SMUL =>
                        -- Scalar ALU operations (handled by external scalar_alu)
                        valid_out <= '1';
                        result_out <= (SCALAR_WIDTH-1 downto 0 => alu_result(SCALAR_WIDTH-1 downto 0), others => '0');
                    when OPCODE_LOAD =>
                        -- Memory load (address calculation)
                        mem_addr <= STD_LOGIC_VECTOR(UNSIGNED(src1_data(31 downto 0)) + UNSIGNED(immediate_in));
                        mem_write_en <= '0';
                        valid_out <= '0'; -- Result comes from memory
                    when OPCODE_STORE =>
                        -- Memory store
                        mem_addr <= STD_LOGIC_VECTOR(UNSIGNED(src1_data(31 downto 0)) + UNSIGNED(immediate_in));
                        mem_data_out <= src2_data;
                        mem_write_en <= '1';
                        valid_out <= '0';
                    when others =>
                        result_out <= (others => '0');
                        valid_out <= '0';
                end case;
            else
                valid_out <= '0';
            end if;
        end if;
    end process;
end Behavioral;