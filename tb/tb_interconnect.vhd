library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.interconnect_pkg.ALL;
use work.memory_pkg.ALL;

entity tb_interconnect is
end tb_interconnect;

architecture Behavioral of tb_interconnect is
    component crossbar
        Generic (
            NUM_PORTS   : integer := 4;
            ADDR_WIDTH  : integer := 32;
            DATA_WIDTH  : integer := 128
        );
        Port (
            clk            : in  STD_LOGIC;
            rst            : in  STD_LOGIC;
            req_in         : in  crossbar_req_array_t(0 to NUM_PORTS-1);
            resp_out       : out crossbar_resp_array_t(0 to NUM_PORTS-1);
            mem_addr       : out STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0);
            mem_data_in    : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            mem_data_out   : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            mem_write_en   : out STD_LOGIC;
            mem_valid      : in  STD_LOGIC;
            error_out      : out STD_LOGIC
        );
    end component;

    -- Signals
    constant CLK_PERIOD : time := 10 ns;
    signal clk, rst, mem_write_en, mem_valid, error_out : STD_LOGIC := '0';
    signal req_in : crossbar_req_array_t(0 to 3);
    signal resp_out : crossbar_resp_array_t(0 to 3);
    signal mem_addr : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal mem_data_in, mem_data_out : STD_LOGIC_VECTOR(127 downto 0) := (others => '0');

begin
    -- Instantiate crossbar
    uut: crossbar
        port map (
            clk            => clk,
            rst            => rst,
            req_in         => req_in,
            resp_out       => resp_out,
            mem_addr       => mem_addr,
            mem_data_in    => mem_data_in,
            mem_data_out   => mem_data_out,
            mem_write_en   => mem_write_en,
            mem_valid      => mem_valid,
            error_out      => error_out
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
        req_in <= (others => (addr => (others => '0'), data => (others => '0'), write_en => '0', valid => '0'));
        mem_data_in <= (others => '0');
        mem_valid <= '0';
        wait for CLK_PERIOD * 2;
        rst <= '0';
        wait for CLK_PERIOD;

        -- Test single port request (write)
        req_in(0).addr <= X"00001000";
        req_in(0).data <= X"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA";
        req_in(0).write_en <= '1';
        req_in(0).valid <= '1';
        wait for CLK_PERIOD * 2;
        assert mem_addr = X"00001000" report "Crossbar write addr failed" severity error;
        assert mem_data_out = X"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" report "Crossbar write data failed" severity error;
        assert mem_write_en = '1' report "Crossbar write_en failed" severity error;

        -- Test single port request (read)
        req_in(0).write_en <= '0';
        mem_data_in <= X"BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB";
        mem_valid <= '1';
        wait for CLK_PERIOD * 2;
        assert resp_out(0).data = X"BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB" report "Crossbar read data failed" severity error;
        assert resp_out(0).valid = '1' report "Crossbar read valid failed" severity error;

        -- Test multiple requests (error case)
        req_in(1).addr <= X"00002000";
        req_in(1).valid <= '1';
        wait for CLK_PERIOD * 2;
        assert error_out = '1' report "Crossbar multiple requests error failed" severity error;

        -- End simulation
        req_in <= (others => (addr => (others => '0'), data => (others => '0'), write_en => '0', valid => '0'));
        wait for CLK_PERIOD * 10;
        report "Simulation completed" severity note;
        wait;
    end process;
end Behavioral;