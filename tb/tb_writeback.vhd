library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.writeback_pkg.ALL;
use work.execute_pkg.ALL;

entity tb_writeback is
end tb_writeback;

architecture Behavioral of tb_writeback is
    component writeback_unit
        Generic (
            REG_ADDR_WIDTH : integer := 5;
            DATA_WIDTH     : integer := 128
        );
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

    -- Signals
    constant CLK_PERIOD : time := 10 ns;
    signal clk, rst, enable, reg_write_en, valid_out : STD_LOGIC := '0';
    signal opcode_in : STD_LOGIC_VECTOR(5 downto 0) := (others => '0');
    signal result_in, reg_write_data : STD_LOGIC_VECTOR(127 downto 0) := (others => '0');
    signal dest_reg_in, reg_write_addr : STD_LOGIC_VECTOR(4 downto 0) := (others => '0');
    signal warp_id_in, warp_id_out : STD_LOGIC_VECTOR(3 downto 0) := (others => '0');

begin
    -- Instantiate writeback unit
    uut: writeback_unit
        port map (
            clk             => clk,
            rst             => rst,
            enable          => enable,
            opcode_in       => opcode_in,
            result_in       => result_in,
            dest_reg_in     => dest_reg_in,
            warp_id_in      => warp_id_in,
            reg_write_en    => reg_write_en,
            reg_write_addr  => reg_write_addr,
            reg_write_data  => reg_write_data,
            warp_id_out     => warp_id_out,
            valid_out       => valid_out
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
        opcode_in <= (others => '0');
        result_in <= (others => '0');
        dest_reg_in <= (others => '0');
        warp_id_in <= (others => '0');
        wait for CLK_PERIOD * 2;
        rst <= '0';
        wait for CLK_PERIOD;

        -- Test VADD writeback
        enable <= '1';
        opcode_in <= OPCODE_VADD;
        result_in <= X"00000006000000080000000A0000000C";
        dest_reg_in <= "00001";
        warp_id_in <= "0010";
        wait for CLK_PERIOD * 2;
        assert reg_write_en = '1' report "VADD reg_write_en failed" severity error;
        assert reg_write_addr = "00001" report "VADD reg_write_addr failed" severity error;
        assert reg_write_data = X"00000006000000080000000A0000000C" report "VADD reg_write_data failed" severity error;
        assert valid_out = '1' report "VADD valid_out failed" severity error;

        -- Test STORE (no writeback)
        opcode_in <= OPCODE_STORE;
        wait for CLK_PERIOD * 2;
        assert reg_write_en = '0' report "STORE reg_write_en failed" severity error;
        assert valid_out = '1' report "STORE valid_out failed" severity error;

        -- End simulation
        enable <= '0';
        wait for CLK_PERIOD * 10;
        report "Simulation completed" severity note;
        wait;
    end process;
end Behavioral;