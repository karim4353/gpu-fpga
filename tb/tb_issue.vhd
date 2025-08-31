library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.issue_pkg.ALL;
use work.fetch_decode_pkg.ALL;

entity tb_issue is
end tb_issue;

architecture Behavioral of tb_issue is
    component issue_unit
        Generic (
            REG_ADDR_WIDTH : integer := 5;
            INSTR_WIDTH    : integer := 32
        );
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

    -- Signals
    constant CLK_PERIOD : time := 10 ns;
    signal clk, rst, enable, stall_in, issue_valid : STD_LOGIC := '0';
    signal opcode_in, issue_opcode : STD_LOGIC_VECTOR(5 downto 0);
    signal dest_reg_in, src1_reg_in, src2_reg_in, issue_dest_reg, issue_src1_reg, issue_src2_reg : STD_LOGIC_VECTOR(4 downto 0);
    signal immediate_in, issue_immediate : STD_LOGIC_VECTOR(10 downto 0);
    signal warp_id_in, issue_warp_id : STD_LOGIC_VECTOR(3 downto 0);

begin
    -- Instantiate issue unit
    uut: issue_unit
        port map (
            clk            => clk,
            rst            => rst,
            enable         => enable,
            opcode_in      => opcode_in,
            dest_reg_in    => dest_reg_in,
            src1_reg_in    => src1_reg_in,
            src2_reg_in    => src2_reg_in,
            immediate_in   => immediate_in,
            warp_id_in     => warp_id_in,
            stall_in       => stall_in,
            issue_valid    => issue_valid,
            issue_opcode   => issue_opcode,
            issue_dest_reg => issue_dest_reg,
            issue_src1_reg => issue_src1_reg,
            issue_src2_reg => issue_src2_reg,
            issue_immediate => issue_immediate,
            issue_warp_id  => issue_warp_id
        );

    -- Clock process
    clk_process: process
    begin
        while true loop
            clk <= '0';
            wait for CLK_PERIOD / 2;
            clk <= '1';
            wait for CLK_PERIOD / 2;
        end loop;
    end process;

    -- Stimulus process
    stim_process: process
    begin
        -- Initialize
        rst <= '1';
        enable <= '0';
        stall_in <= '0';
        opcode_in <= (others => '0');
        dest_reg_in <= (others => '0');
        src1_reg_in <= (others => '0');
        src2_reg_in <= (others => '0');
        immediate_in <= (others => '0');
        warp_id_in <= (others => '0');
        wait for CLK_PERIOD * 2;
        rst <= '0';
        wait for CLK_PERIOD;

        -- Test issue with VADD
        enable <= '1';
        opcode_in <= OPCODE_VADD;
        dest_reg_in <= "00001";
        src1_reg_in <= "00010";
        src2_reg_in <= "00011";
        immediate_in <= "00000000001";
        warp_id_in <= "0010";
        wait for CLK_PERIOD * 2;
        assert issue_valid = '1' report "Issue valid failed" severity error;
        assert issue_opcode = OPCODE_VADD report "Issue opcode failed" severity error;
        assert issue_dest_reg = "00001" report "Issue dest_reg failed" severity error;
        assert issue_warp_id = "0010" report "Issue warp_id failed" severity error;

        -- Test stall
        stall_in <= '1';
        wait for CLK_PERIOD * 2;
        assert issue_valid = '0' report "Stall handling failed" severity error;

        -- End simulation
        enable <= '0';
        wait for CLK_PERIOD * 10;
        report "Simulation completed" severity note;
        wait;
    end process;
end Behavioral;