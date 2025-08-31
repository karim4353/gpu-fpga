library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.fetch_decode_pkg.ALL;

entity tb_fetch_decode is
end tb_fetch_decode;

architecture Behavioral of tb_fetch_decode is
    component instruction_fetch
        Generic (
            ADDR_WIDTH : integer := 32;
            INSTR_WIDTH : integer := 32
        );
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
        Generic (
            INSTR_WIDTH : integer := 32;
            REG_ADDR_WIDTH : integer := 5
        );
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

    -- Signals
    constant CLK_PERIOD : time := 10 ns;
    signal clk, rst, fetch_enable, decode_enable, branch_taken, fetch_valid, decode_valid : STD_LOGIC := '0';
    signal pc_in, branch_addr, pc_out : STD_LOGIC_VECTOR(31 downto 0);
    signal instr_out : STD_LOGIC_VECTOR(31 downto 0);
    signal opcode_out : STD_LOGIC_VECTOR(5 downto 0);
    signal dest_reg, src1_reg, src2_reg : STD_LOGIC_VECTOR(4 downto 0);
    signal immediate : STD_LOGIC_VECTOR(10 downto 0);

begin
    -- Instantiate fetch and decode
    uut_fetch: instruction_fetch
        port map (
            clk          => clk,
            rst          => rst,
            enable       => fetch_enable,
            pc_in        => pc_in,
            branch_addr  => branch_addr,
            branch_taken => branch_taken,
            instr_out    => instr_out,
            pc_out       => pc_out,
            valid        => fetch_valid
        );

    uut_decode: instruction_decode
        port map (
            clk          => clk,
            rst          => rst,
            enable       => decode_enable,
            instr_in     => instr_out,
            opcode_out   => opcode_out,
            dest_reg     => dest_reg,
            src1_reg     => src1_reg,
            src2_reg     => src2_reg,
            immediate    => immediate,
            valid        => decode_valid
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
        fetch_enable <= '0';
        decode_enable <= '0';
        pc_in <= (others => '0');
        branch_addr <= (others => '0');
        branch_taken <= '0';
        wait for CLK_PERIOD * 2;
        rst <= '0';
        wait for CLK_PERIOD;

        -- Test fetch
        fetch_enable <= '1';
        pc_in <= X"00000000";
        wait for CLK_PERIOD * 2;
        assert instr_out = OPCODE_VADD & "00001" & "00010" & "00011" & "00000000000" report "Fetch VADD instruction failed" severity error;
        assert pc_out = X"00000004" report "PC increment failed" severity error;

        -- Test decode
        decode_enable <= '1';
        wait for CLK_PERIOD * 2;
        assert opcode_out = OPCODE_VADD report "Decode opcode failed" severity error;
        assert dest_reg = "00001" report "Decode dest_reg failed" severity error;
        assert src1_reg = "00010" report "Decode src1_reg failed" severity error;
        assert src2_reg = "00011" report "Decode src2_reg failed" severity error;

        -- Test branch
        branch_taken <= '1';
        branch_addr <= X"00000010";
        wait for CLK_PERIOD * 2;
        assert pc_out = X"00000010" report "Branch PC update failed" severity error;

        -- End simulation
        fetch_enable <= '0';
        decode_enable <= '0';
        wait for CLK_PERIOD * 10;
        report "Simulation completed" severity note;
        wait;
    end process;
end Behavioral;