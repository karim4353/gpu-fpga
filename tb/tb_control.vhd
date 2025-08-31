library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.control_pkg.ALL;
use work.fetch_decode_pkg.ALL;

entity tb_control is
end tb_control;

architecture Behavioral of tb_control is
    component control_unit
        Port (
            clk            : in  STD_LOGIC;
            rst            : in  STD_LOGIC;
            instr_opcode   : in  STD_LOGIC_VECTOR(5 downto 0);
            pipeline_stall : in  STD_LOGIC;
            warp_id        : in  STD_LOGIC_VECTOR(3 downto 0);
            control_signals : out control_signals_t;
            pipeline_enable : out STD_LOGIC
        );
    end component;

    -- Signals
    constant CLK_PERIOD : time := 10 ns;
    signal clk, rst, pipeline_stall, pipeline_enable : STD_LOGIC := '0';
    signal instr_opcode : STD_LOGIC_VECTOR(5 downto 0) := (others => '0');
    signal warp_id : STD_LOGIC_VECTOR(3 downto 0) := (others => '0');
    signal control_signals : control_signals_t;

begin
    -- Instantiate control unit
    uut: control_unit
        port map (
            clk            => clk,
            rst            => rst,
            instr_opcode   => instr_opcode,
            pipeline_stall => pipeline_stall,
            warp_id        => warp_id,
            control_signals => control_signals,
            pipeline_enable => pipeline_enable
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
        pipeline_stall <= '0';
        instr_opcode <= (others => '0');
        warp_id <= "0000";
        wait for CLK_PERIOD * 2;
        rst <= '0';
        wait for CLK_PERIOD;

        -- Test FETCH state
        wait for CLK_PERIOD;
        assert control_signals.fetch_en = '1' report "FETCH state failed" severity error;

        -- Test DECODE with VADD
        instr_opcode <= OPCODE_VADD;
        wait for CLK_PERIOD * 2;
        assert control_signals.decode_en = '1' report "DECODE state failed" severity error;

        -- Test ISSUE
        wait for CLK_PERIOD * 2;
        assert control_signals.issue_en = '1' report "ISSUE state failed" severity error;

        -- Test EXECUTE with VADD
        wait for CLK_PERIOD * 2;
        assert control_signals.execute_en = '1' and control_signals.alu_vector = '1' report "EXECUTE VADD failed" severity error;

        -- Test WRITEBACK
        wait for CLK_PERIOD * 2;
        assert control_signals.writeback_en = '1' report "WRITEBACK state failed" severity error;

        -- Test pipeline stall
        pipeline_stall <= '1';
        wait for CLK_PERIOD * 2;
        assert pipeline_enable = '0' report "Pipeline stall failed" severity error;

        -- End simulation
        wait for CLK_PERIOD * 10;
        report "Simulation completed" severity note;
        wait;
    end process;
end Behavioral;