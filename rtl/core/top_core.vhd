library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.fetch_decode_pkg.ALL;
use work.issue_pkg.ALL;
use work.execute_pkg.ALL;
use work.writeback_pkg.ALL;
use work.alu_pkg.ALL;

entity top_core is
    Generic (
        ADDR_WIDTH     : integer := 32;  -- Address width
        INSTR_WIDTH    : integer := 32;  -- Instruction width
        REG_ADDR_WIDTH : integer := 5;   -- Register address width
        DATA_WIDTH     : integer := 128; -- Vector data width
        WARP_SIZE      : integer := 32;  -- Threads per warp
        MAX_WARPS      : integer := 8    -- Maximum warps
    );
    Port (
        clk            : in  STD_LOGIC;
        rst            : in  STD_LOGIC;
        enable         : in  STD_LOGIC;
        instr_mem_addr : out STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0); -- Instruction memory address
        instr_mem_data : in  STD_LOGIC_VECTOR(INSTR_WIDTH-1 downto 0); -- Instruction memory data
        data_mem_addr  : out STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0); -- Data memory address
        data_mem_data_in : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0); -- Data memory input
        data_mem_data_out : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0); -- Data memory output
        data_mem_write_en : out STD_LOGIC;                    -- Data memory write enable
        core_valid     : out STD_LOGIC                       -- Core output valid
    );
end top_core;

architecture Behavioral of top_core is
    -- Component declarations
    component instruction_fetch
        Port (
            clk          : in  STD_LOGIC;
            rst          : in  STD_LOGIC;
            enable       : in  STD_LOGIC;
            pc_in        : in  STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0);
            branch_addr  : in  STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0);
            branch_taken : in  STD_LOGIC;
            instr_out    : out STD_LOGIC_VECTOR(INSTR_WIDTH-1 downto 0);
            pc_out       : out STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0);
            valid        : out STD_LOGIC
        );
    end component;

    component instruction_decode
        Port (
            clk          : in  STD_LOGIC;
            rst          : in  STD_LOGIC;
            enable       : in  STD_LOGIC;
            instr_in     : in  STD_LOGIC_VECTOR(INSTR_WIDTH-1 downto 0);
            opcode_out   : out STD_LOGIC_VECTOR(5 downto 0);
            dest_reg     : out STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0);
            src1_reg     : out STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0);
            src2_reg     : out STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0);
            immediate    : out STD_LOGIC_VECTOR(10 downto 0);
            valid        : out STD_LOGIC
        );
    end component;

    component issue_unit
        Port (
            clk            : in  STD_LOGIC;
            rst            : in  STD_LOGIC;
            enable         : in  STD_LOGIC;
            opcode_in      : in  STD_LOGIC_VECTOR(5 downto 0);
            dest_reg_in    : in  STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0);
            src1_reg_in    : in  STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0);
            src2_reg_in    : in  STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0);
            immediate_in   : in  STD_LOGIC_VECTOR(10 downto 0);
            warp_id_in     : in  STD_LOGIC_VECTOR(3 downto 0);
            stall_in       : in  STD_LOGIC;
            issue_valid    : out STD_LOGIC;
            issue_opcode   : out STD_LOGIC_VECTOR(5 downto 0);
            issue_dest_reg : out STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0);
            issue_src1_reg : out STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0);
            issue_src2_reg : out STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0);
            issue_immediate: out STD_LOGIC_VECTOR(10 downto 0);
            issue_warp_id  : out STD_LOGIC_VECTOR(3 downto 0)
        );
    end component;

    component execute_unit
        Port (
            clk             : in  STD_LOGIC;
            rst             : in  STD_LOGIC;
            enable          : in  STD_LOGIC;
            opcode_in       : in  STD_LOGIC_VECTOR(5 downto 0);
            dest_reg_in     : in  STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0);
            src1_data       : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            src2_data       : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            immediate_in    : in  STD_LOGIC_VECTOR(10 downto 0);
            warp_id_in      : in  STD_LOGIC_VECTOR(3 downto 0);
            mem_addr        : out STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0);
            mem_data_out    : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            mem_write_en    : out STD_LOGIC;
            result_out      : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            dest_reg_out    : out STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0);
            warp_id_out     : out STD_LOGIC_VECTOR(3 downto 0);
            valid_out       : out STD_LOGIC
        );
    end component;

    component writeback_unit
        Port (
            clk             : in  STD_LOGIC;
            rst             : in  STD_LOGIC;
            enable          : in  STD_LOGIC;
            opcode_in       : in  STD_LOGIC_VECTOR(5 downto 0);
            result_in       : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            dest_reg_in     : in  STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0);
            warp_id_in      : in  STD_LOGIC_VECTOR(3 downto 0);
            reg_write_en    : out STD_LOGIC;
            reg_write_addr  : out STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0);
            reg_write_data  : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            warp_id_out     : out STD_LOGIC_VECTOR(3 downto 0);
            valid_out       : out STD_LOGIC
        );
    end component;

    component warp_scheduler
        Port (
            clk         : in  STD_LOGIC;
            rst         : in  STD_LOGIC;
            enable      : in  STD_LOGIC;
            instr_valid : in  STD_LOGIC;
            instr_addr  : in  STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0);
            warp_id     : out STD_LOGIC_VECTOR(3 downto 0);
            thread_mask : out STD_LOGIC_VECTOR(WARP_SIZE-1 downto 0);
            ready       : out STD_LOGIC
        );
    end component;

    -- Signals for pipeline stages
    signal fetch_instr_out    : STD_LOGIC_VECTOR(INSTR_WIDTH-1 downto 0);
    signal fetch_pc_out       : STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0);
    signal fetch_valid        : STD_LOGIC;
    signal decode_opcode      : STD_LOGIC_VECTOR(5 downto 0);
    signal decode_dest_reg    : STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0);
    signal decode_src1_reg    : STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0);
    signal decode_src2_reg    : STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0);
    signal decode_immediate   : STD_LOGIC_VECTOR(10 downto 0);
    signal decode_valid       : STD_LOGIC;
    signal issue_opcode       : STD_LOGIC_VECTOR(5 downto 0);
    signal issue_dest_reg     : STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0);
    signal issue_src1_reg     : STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0);
    signal issue_src2_reg     : STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0);
    signal issue_immediate    : STD_LOGIC_VECTOR(10 downto 0);
    signal issue_warp_id      : STD_LOGIC_VECTOR(3 downto 0);
    signal issue_valid        : STD_LOGIC;
    signal execute_result     : STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
    signal execute_dest_reg   : STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0);
    signal execute_warp_id    : STD_LOGIC_VECTOR(3 downto 0);
    signal execute_valid      : STD_LOGIC;
    signal writeback_valid    : STD_LOGIC;
    signal warp_id            : STD_LOGIC_VECTOR(3 downto 0);
    signal thread_mask        : STD_LOGIC_VECTOR(WARP_SIZE-1 downto 0);
    signal scheduler_ready    : STD_LOGIC;
    signal pipeline_stall     : STD_LOGIC; -- Simplified stall signal
    signal src1_data, src2_data : STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);

begin
    -- Instantiate pipeline components
    fetch_stage: instruction_fetch
        port map (
            clk          => clk,
            rst          => rst,
            enable       => enable,
            pc_in        => fetch_pc_out, -- Loop back PC
            branch_addr  => (others => '0'), -- Placeholder for branch
            branch_taken => '0', -- Placeholder
            instr_out    => fetch_instr_out,
            pc_out       => fetch_pc_out,
            valid        => fetch_valid
        );

    decode_stage: instruction_decode
        port map (
            clk          => clk,
            rst          => rst,
            enable       => fetch_valid,
            instr_in     => fetch_instr_out,
            opcode_out   => decode_opcode,
            dest_reg     => decode_dest_reg,
            src1_reg     => decode_src1_reg,
            src2_reg     => decode_src2_reg,
            immediate    => decode_immediate,
            valid        => decode_valid
        );

    issue_stage: issue_unit
        port map (
            clk            => clk,
            rst            => rst,
            enable         => decode_valid,
            opcode_in      => decode_opcode,
            dest_reg_in    => decode_dest_reg,
            src1_reg_in    => decode_src1_reg,
            src2_reg_in    => decode_src2_reg,
            immediate_in   => decode_immediate,
            warp_id_in     => warp_id,
            stall_in       => pipeline_stall,
            issue_valid    => issue_valid,
            issue_opcode   => issue_opcode,
            issue_dest_reg => issue_dest_reg,
            issue_src1_reg => issue_src1_reg,
            issue_src2_reg => issue_src2_reg,
            issue_immediate => issue_immediate,
            issue_warp_id  => issue_warp_id
        );

    execute_stage: execute_unit
        port map (
            clk             => clk,
            rst             => rst,
            enable          => issue_valid,
            opcode_in       => issue_opcode,
            dest_reg_in     => issue_dest_reg,
            src1_data       => src1_data,
            src2_data       => src2_data,
            immediate_in    => issue_immediate,
            warp_id_in      => issue_warp_id,
            mem_addr        => data_mem_addr,
            mem_data_out    => data_mem_data_out,
            mem_write_en    => data_mem_write_en,
            result_out      => execute_result,
            dest_reg_out    => execute_dest_reg,
            warp_id_out     => execute_warp_id,
            valid_out       => execute_valid
        );

    writeback_stage: writeback_unit
        port map (
            clk             => clk,
            rst             => rst,
            enable          => execute_valid,
            opcode_in       => issue_opcode,
            result_in       => execute_result,
            dest_reg_in     => execute_dest_reg,
            warp_id_in      => execute_warp_id,
            reg_write_en    => open, -- Connect to register file
            reg_write_addr  => open,
            reg_write_data  => open,
            warp_id_out     => open,
            valid_out       => writeback_valid
        );

    scheduler: warp_scheduler
        port map (
            clk         => clk,
            rst         => rst,
            enable      => enable,
            instr_valid => fetch_valid,
            instr_addr  => fetch_pc_out,
            warp_id     => warp_id,
            thread_mask => thread_mask,
            ready       => scheduler_ready
        );

    -- Simplified register file read (placeholder)
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                src1_data <= (others => '0');
                src2_data <= (others => '0');
            elsif issue_valid = '1' then
                -- Placeholder: Fetch data from register file based on issue_src1_reg, issue_src2_reg
                src1_data <= (others => '0');
                src2_data <= (others => '0');
            end if;
        end if;
    end process;

    -- Output signals
    instr_mem_addr <= fetch_pc_out;
    core_valid <= writeback_valid;
    pipeline_stall <= '0'; -- Placeholder for stall logic

end Behavioral;