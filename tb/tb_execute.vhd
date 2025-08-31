library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.execute_pkg.ALL;
use work.alu_pkg.ALL;

entity tb_execute is
end tb_execute;

architecture Behavioral of tb_execute is
    component execute_unit
        Generic (
            REG_ADDR_WIDTH : integer := 5;
            DATA_WIDTH     : integer := 128;
            SCALAR_WIDTH   : integer := 32
        );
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
            mem_addr        : out STD_LOGIC_VECTOR(31 downto 0);
            mem_data_out    : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            mem_write_en    : out STD_LOGIC;
            result_out      : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            dest_reg_out    : out STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0);
            warp_id_out     : out STD_LOGIC_VECTOR(3 downto 0);
            valid_out       : out STD_LOGIC
        );
    end component;

    -- Signals
    constant CLK_PERIOD : time := 10 ns;
    signal clk, rst, enable, mem_write_en, valid_out : STD_LOGIC := '0';
    signal opcode_in : STD_LOGIC_VECTOR(5 downto 0) := (others => '0');
    signal dest_reg_in, dest_reg_out : STD_LOGIC_VECTOR(4 downto 0) := (others => '0');
    signal src1_data, src2_data, result_out, mem_data_out : STD_LOGIC_VECTOR(127 downto 0) := (others => '0');
    signal immediate_in : STD_LOGIC_VECTOR(10 downto 0) := (others => '0');
    signal warp_id_in, warp_id_out : STD_LOGIC_VECTOR(3 downto 0) := (others => '0');
    signal mem_addr : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');

begin
    -- Instantiate execute unit
    uut: execute_unit
        port map (
            clk             => clk,
            rst             => rst,
            enable          => enable,
            opcode_in       => opcode_in,
            dest_reg_in     => dest_reg_in,
            src1_data       => src1_data,
            src2_data       => src2_data,
            immediate_in    => immediate_in,
            warp_id_in      => warp_id_in,
            mem_addr        => mem_addr,
            mem_data_out    => mem_data_out,
            mem_write_en    => mem_write_en,
            result_out      => result_out,
            dest_reg_out    => dest_reg_out,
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
        dest_reg_in <= (others => '0');
        src1_data <= (others => '0');
        src2_data <= (others => '0');
        immediate_in <= (others => '0');
        warp_id_in <= (others => '0');
        wait for CLK_PERIOD * 2;
        rst <= '0';
        wait for CLK_PERIOD;

        -- Test VADD
        enable <= '1';
        opcode_in <= OPCODE_VADD;
        dest_reg_in <= "00001";
        src1_data <= X"00000001000000020000000300000004";
        src2_data <= X"00000005000000060000000700000008";
        warp_id_in <= "0010";
        wait for CLK_PERIOD * 2;
        assert valid_out = '1' report "VADD valid_out failed" severity error;
        assert result_out = X"00000006000000080000000A0000000C" report "VADD result failed" severity error;
        assert dest_reg_out = "00001" report "VADD dest_reg_out failed" severity error;
        assert warp_id_out = "0010" report "VADD warp_id_out failed" severity error;

        -- Test LOAD
        opcode_in <= OPCODE_LOAD;
        src1_data <= X"00000000000000000000000000001000";
        immediate_in <= "00000001000";
        wait for CLK_PERIOD * 2;
        assert mem_addr = X"00001008" report "LOAD mem_addr failed" severity error;
        assert valid_out = '0' report "LOAD valid_out failed" severity error;

        -- Test STORE
        opcode_in <= OPCODE_STORE;
        src2_data <= X"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA";
        wait for CLK_PERIOD * 2;
        assert mem_write_en = '1' report "STORE mem_write_en failed" severity error;
        assert mem_data_out = X"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" report "STORE mem_data_out failed" severity error;

        -- End simulation
        enable <= '0';
        wait for CLK_PERIOD * 10;
        report "Simulation completed" severity note;
        wait;
    end process;
end Behavioral;