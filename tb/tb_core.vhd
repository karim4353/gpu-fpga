library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.fetch_decode_pkg.ALL;
use work.execute_pkg.ALL;
use work.writeback_pkg.ALL;
use work.control_pkg.ALL;
use work.memory_pkg.ALL;
use work.tb_pkg.ALL;

entity tb_core is
end tb_core;

architecture Behavioral of tb_core is
    component top_core
        Generic (
            ADDR_WIDTH     : integer := 32;
            INSTR_WIDTH    : integer := 32;
            REG_ADDR_WIDTH : integer := 5;
            DATA_WIDTH     : integer := 128;
            WARP_SIZE      : integer := 32;
            MAX_WARPS      : integer := 8
        );
        Port (
            clk            : in  STD_LOGIC;
            rst            : in  STD_LOGIC;
            enable         : in  STD_LOGIC;
            instr_mem_addr : out STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0);
            instr_mem_data : in  STD_LOGIC_VECTOR(INSTR_WIDTH-1 downto 0);
            data_mem_addr  : out STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0);
            data_mem_data_in : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            data_mem_data_out : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            data_mem_write_en : out STD_LOGIC;
            core_valid     : out STD_LOGIC
        );
    end component;

    -- Signals
    constant CLK_PERIOD : time := 10 ns;
    signal clk, rst, enable, data_mem_write_en, core_valid : STD_LOGIC := '0';
    signal instr_mem_addr, data_mem_addr : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal instr_mem_data : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal data_mem_data_in, data_mem_data_out : STD_LOGIC_VECTOR(127 downto 0) := (others => '0');

begin
    -- Instantiate core
    uut: top_core
        port map (
            clk            => clk,
            rst            => rst,
            enable         => enable,
            instr_mem_addr => instr_mem_addr,
            instr_mem_data => instr_mem_data,
            data_mem_addr  => data_mem_addr,
            data_mem_data_in => data_mem_data_in,
            data_mem_data_out => data_mem_data_out,
            data_mem_write_en => data_mem_write_en,
            core_valid     => core_valid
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
        instr_mem_data <= (others => '0');
        data_mem_data_in <= (others => '0');
        wait for CLK_PERIOD * 2;
        rst <= '0';
        wait for CLK_PERIOD;

        -- Test VADD instruction
        enable <= '1';
        instr_mem_data <= OPCODE_VADD & "00001" & "00010" & "00011" & "00000000000";
        data_mem_data_in <= X"00000005000000060000000700000008";
        wait for CLK_PERIOD * 5; -- Wait for pipeline
        assert core_valid = '1' report "Core valid failed" severity error;
        assert data_mem_write_en = '1' report "Core write enable failed" severity error;
        assert data_mem_data_out = X"00000006000000080000000A0000000C" report "Core VADD result failed" severity error;

        -- Test LOAD instruction
        instr_mem_data <= OPCODE_LOAD & "00001" & "00000" & "00000" & "00001000000";
        data_mem_data_in <= X"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA";
        wait for CLK_PERIOD * 5;
        assert core_valid = '1' report "Core LOAD valid failed" severity error;
        assert data_mem_write_en = '1' report "Core LOAD write enable failed" severity error;
        assert data_mem_data_out = X"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" report "Core LOAD result failed" severity error;

        -- End simulation
        enable <= '0';
        wait for CLK_PERIOD * 10;
        report "Simulation completed" severity note;
        wait;
    end process;
end Behavioral;