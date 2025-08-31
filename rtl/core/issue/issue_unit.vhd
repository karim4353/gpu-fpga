library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.issue_pkg.ALL;
use work.fetch_decode_pkg.ALL;

entity issue_unit is
    Generic (
        REG_ADDR_WIDTH : integer := 5;  -- Register address width
        INSTR_WIDTH    : integer := 32  -- Instruction width
    );
    Port (
        clk            : in  STD_LOGIC;
        rst            : in  STD_LOGIC;
        enable         : in  STD_LOGIC;                     -- Enable issue stage
        opcode_in      : in  STD_LOGIC_VECTOR(5 downto 0);  -- Opcode from decode
        dest_reg_in    : in  STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0); -- Destination register
        src1_reg_in    : in  STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0); -- Source register 1
        src2_reg_in    : in  STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0); -- Source register 2
        immediate_in   : in  STD_LOGIC_VECTOR(10 downto 0); -- Immediate value
        warp_id_in     : in  STD_LOGIC_VECTOR(3 downto 0);  -- Warp ID from scheduler
        stall_in       : in  STD_LOGIC;                     -- Pipeline stall signal
        issue_valid    : out STD_LOGIC;                     -- Instruction issued valid
        issue_opcode   : out STD_LOGIC_VECTOR(5 downto 0);  -- Issued opcode
        issue_dest_reg : out STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0); -- Issued destination
        issue_src1_reg : out STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0); -- Issued source 1
        issue_src2_reg : out STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0); -- Issued source 2
        issue_immediate: out STD_LOGIC_VECTOR(10 downto 0); -- Issued immediate
        issue_warp_id  : out STD_LOGIC_VECTOR(3 downto 0)   -- Issued warp ID
    );
end issue_unit;

architecture Behavioral of issue_unit is
    signal hazard_detected : STD_LOGIC;
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                issue_valid <= '0';
                issue_opcode <= (others => '0');
                issue_dest_reg <= (others => '0');
                issue_src1_reg <= (others => '0');
                issue_src2_reg <= (others => '0');
                issue_immediate <= (others => '0');
                issue_warp_id <= (others => '0');
                hazard_detected <= '0';
            elsif enable = '1' and stall_in = '0' then
                -- Simple hazard detection (placeholder, assumes no RAW hazards)
                hazard_detected <= '0'; -- Replace with actual dependency check logic
                
                if hazard_detected = '0' then
                    -- Pass through decoded instruction fields
                    issue_opcode <= opcode_in;
                    issue_dest_reg <= dest_reg_in;
                    issue_src1_reg <= src1_reg_in;
                    issue_src2_reg <= src2_reg_in;
                    issue_immediate <= immediate_in;
                    issue_warp_id <= warp_id_in;
                    issue_valid <= '1';
                else
                    issue_valid <= '0';
                end if;
            else
                issue_valid <= '0';
            end if;
        end if;
    end process;
end Behavioral;