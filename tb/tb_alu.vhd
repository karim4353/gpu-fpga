library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.alu_pkg.ALL;

entity tb_alu is
end tb_alu;

architecture Behavioral of tb_alu is
    -- Component declarations
    component vector_alu
        Generic (
            DATA_WIDTH : integer := 128;
            THREADS    : integer := 32
        );
        Port (
            clk         : in  STD_LOGIC;
            rst         : in  STD_LOGIC;
            enable      : in  STD_LOGIC;
            opcode      : in  STD_LOGIC_VECTOR(5 downto 0);
            data_a      : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            data_b      : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            thread_mask : in  STD_LOGIC_VECTOR(THREADS-1 downto 0);
            result      : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            valid       : out STD_LOGIC
        );
    end component;

    component scalar_alu
        Generic (
            DATA_WIDTH : integer := 32
        );
        Port (
            clk         : in  STD_LOGIC;
            rst         : in  STD_LOGIC;
            enable      : in  STD_LOGIC;
            opcode      : in  STD_LOGIC_VECTOR(5 downto 0);
            data_a      : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            data_b      : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            result      : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            valid       : out STD_LOGIC
        );
    end component;

    -- Signals
    constant CLK_PERIOD : time := 10 ns;
    signal clk, rst, enable : STD_LOGIC := '0';
    signal vec_opcode, scalar_opcode : STD_LOGIC_VECTOR(5 downto 0);
    signal vec_data_a, vec_data_b, vec_result : STD_LOGIC_VECTOR(127 downto 0);
    signal scalar_data_a, scalar_data_b, scalar_result : STD_LOGIC_VECTOR(31 downto 0);
    signal thread_mask : STD_LOGIC_VECTOR(31 downto 0);
    signal vec_valid, scalar_valid : STD_LOGIC;

begin
    -- Instantiate vector ALU
    uut_vector: vector_alu
        port map (
            clk         => clk,
            rst         => rst,
            enable      => enable,
            opcode      => vec_opcode,
            data_a      => vec_data_a,
            data_b      => vec_data_b,
            thread_mask => thread_mask,
            result      => vec_result,
            valid       => vec_valid
        );

    -- Instantiate scalar ALU
    uut_scalar: scalar_alu
        port map (
            clk         => clk,
            rst         => rst,
            enable      => enable,
            opcode      => scalar_opcode,
            data_a      => scalar_data_a,
            data_b      => scalar_data_b,
            result      => scalar_result,
            valid       => scalar_valid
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
        vec_opcode <= (others => '0');
        scalar_opcode <= (others => '0');
        vec_data_a <= (others => '0');
        vec_data_b <= (others => '0');
        scalar_data_a <= (others => '0');
        scalar_data_b <= (others => '0');
        thread_mask <= (others => '1');
        wait for CLK_PERIOD * 2;
        rst <= '0';
        wait for CLK_PERIOD;

        -- Test vector ALU addition
        enable <= '1';
        vec_opcode <= OPCODE_VADD;
        vec_data_a <= X"00000001000000020000000300000004";
        vec_data_b <= X"00000005000000060000000700000008";
        wait for CLK_PERIOD * 2;
        assert vec_result = X"00000006000000080000000A0000000C" report "Vector ALU addition failed" severity error;

        -- Test vector ALU subtraction
        vec_opcode <= OPCODE_VSUB;
        wait for CLK_PERIOD * 2;
        assert vec_result = X"000000FC000000FC000000FC000000FC" report "Vector ALU subtraction failed" severity error;

        -- Test scalar ALU addition
        scalar_opcode <= OPCODE_SADD;
        scalar_data_a <= X"00000010";
        scalar_data_b <= X"00000020";
        wait for CLK_PERIOD * 2;
        assert scalar_result = X"00000030" report "Scalar ALU addition failed" severity error;

        -- Test scalar ALU multiplication
        scalar_opcode <= OPCODE_SMUL;
        scalar_data_a <= X"00000005";
        scalar_data_b <= X"00000003";
        wait for CLK_PERIOD * 2;
        assert scalar_result = X"0000000F" report "Scalar ALU multiplication failed" severity error;

        -- End simulation
        enable <= '0';
        wait for CLK_PERIOD * 10;
        report "Simulation completed" severity note;
        wait;
    end process;
end Behavioral;