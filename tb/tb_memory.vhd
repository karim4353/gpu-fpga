library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.memory_pkg.ALL;

entity tb_memory is
end tb_memory;

architecture Behavioral of tb_memory is
    component register_file
        Generic (
            REG_ADDR_WIDTH : integer := 5;
            DATA_WIDTH     : integer := 128;
            NUM_REGISTERS  : integer := 32;
            NUM_SCALAR_REG : integer := 16
        );
        Port (
            clk            : in  STD_LOGIC;
            rst            : in  STD_LOGIC;
            write_en       : in  STD_LOGIC;
            write_addr     : in  STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0);
            write_data     : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            read_addr1     : in  STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0);
            read_addr2     : in  STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0);
            read_data1     : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            read_data2     : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            scalar_read_addr : in  STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0);
            scalar_write_addr : in  STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0);
            scalar_write_en : in  STD_LOGIC;
            scalar_write_data : in  STD_LOGIC_VECTOR(31 downto 0);
            scalar_read_data : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    component l1_cache
        Generic (
            CACHE_SIZE     : integer := 16384;
            LINE_SIZE      : integer := 64;
            ASSOC_WAYS     : integer := 4;
            ADDR_WIDTH     : integer := 32;
            DATA_WIDTH     : integer := 128
        );
        Port (
            clk            : in  STD_LOGIC;
            rst            : in  STD_LOGIC;
            read_en        : in  STD_LOGIC;
            write_en       : in  STD_LOGIC;
            addr           : in  STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0);
            write_data     : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            read_data      : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            hit            : out STD_LOGIC;
            valid_out      : out STD_LOGIC
        );
    end component;

    component sram_controller
        Generic (
            ADDR_WIDTH : integer := 32;
            DATA_WIDTH : integer := 128;
            PIPELINE_STAGES : integer := 2
        );
        Port (
            clk            : in  STD_LOGIC;
            rst            : in  STD_LOGIC;
            read_en        : in  STD_LOGIC;
            write_en       : in  STD_LOGIC;
            addr           : in  STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0);
            write_data     : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            read_data      : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            sram_ce_n      : out STD_LOGIC;
            sram_oe_n      : out STD_LOGIC;
            sram_we_n      : out STD_LOGIC;
            sram_addr      : out STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0);
            sram_data      : inout STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            error_out      : out STD_LOGIC;
            valid_out      : out STD_LOGIC
        );
    end component;

    -- Signals
    constant CLK_PERIOD : time := 10 ns;
    signal clk, rst, reg_write_en, reg_scalar_write_en, cache_read_en, cache_write_en, sram_read_en, sram_write_en : STD_LOGIC := '0';
    signal reg_write_addr, reg_read_addr1, reg_read_addr2, reg_scalar_read_addr, reg_scalar_write_addr : STD_LOGIC_VECTOR(4 downto 0) := (others => '0');
    signal reg_write_data, reg_read_data1, reg_read_data2, cache_write_data, cache_read_data, sram_write_data, sram_read_data : STD_LOGIC_VECTOR(127 downto 0) := (others => '0');
    signal reg_scalar_write_data, reg_scalar_read_data : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal cache_addr, sram_addr : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal cache_hit, cache_valid, sram_error, sram_valid : STD_LOGIC := '0';
    signal sram_ce_n, sram_oe_n, sram_we_n : STD_LOGIC;
    signal sram_data : STD_LOGIC_VECTOR(127 downto 0);

begin
    -- Instantiate components
    uut_reg_file: register_file
        port map (
            clk            => clk,
            rst            => rst,
            write_en       => reg_write_en,
            write_addr     => reg_write_addr,
            write_data     => reg_write_data,
            read_addr1     => reg_read_addr1,
            read_addr2     => reg_read_addr2,
            read_data1     => reg_read_data1,
            read_data2     => reg_read_data2,
            scalar_read_addr => reg_scalar_read_addr,
            scalar_write_addr => reg_scalar_write_addr,
            scalar_write_en => reg_scalar_write_en,
            scalar_write_data => reg_scalar_write_data,
            scalar_read_data => reg_scalar_read_data
        );

    uut_cache: l1_cache
        port map (
            clk            => clk,
            rst            => rst,
            read_en        => cache_read_en,
            write_en       => cache_write_en,
            addr           => cache_addr,
            write_data     => cache_write_data,
            read_data      => cache_read_data,
            hit            => cache_hit,
            valid_out      => cache_valid
        );

    uut_sram: sram_controller
        port map (
            clk            => clk,
            rst            => rst,
            read_en        => sram_read_en,
            write_en       => sram_write_en,
            addr           => sram_addr,
            write_data     => sram_write_data,
            read_data      => sram_read_data,
            sram_ce_n      => sram_ce_n,
            sram_oe_n      => sram_oe_n,
            sram_we_n      => sram_we_n,
            sram_addr      => open,
            sram_data      => sram_data,
            error_out      => sram_error,
            valid_out      => sram_valid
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
        reg_write_en <= '0';
        reg_scalar_write_en <= '0';
        cache_read_en <= '0';
        cache_write_en <= '0';
        sram_read_en <= '0';
        sram_write_en <= '0';
        wait for CLK_PERIOD * 2;
        rst <= '0';
        wait for CLK_PERIOD;

        -- Test register file
        reg_write_en <= '1';
        reg_write_addr <= "00001";
        reg_write_data <= X"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA";
        wait for CLK_PERIOD;
        reg_write_en <= '0';
        reg_read_addr1 <= "00001";
        wait for CLK_PERIOD * 2;
        assert reg_read_data1 = X"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" report "Register file read failed" severity error;

        -- Test scalar register
        reg_scalar_write_en <= '1';
        reg_scalar_write_addr <= "00001";
        reg_scalar_write_data <= X"000000FF";
        wait for CLK_PERIOD;
        reg_scalar_write_en <= '0';
        reg_scalar_read_addr <= "00001";
        wait for CLK_PERIOD * 2;
        assert reg_scalar_read_data = X"000000FF" report "Scalar register read failed" severity error;

        -- Test cache write and read
        cache_write_en <= '1';
        cache_addr <= X"00001000";
        cache_write_data <= X"BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB";
        wait for CLK_PERIOD * 2;
        cache_write_en <= '0';
        cache_read_en <= '1';
        wait for CLK_PERIOD * 2;
        assert cache_hit = '1' report "Cache hit failed" severity error;
        assert cache_read_data = X"BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB" report "Cache read failed" severity error;

        -- Test SRAM write and read
        sram_write_en <= '1';
        sram_addr <= X"00002000";
        sram_write_data <= X"CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC";
        sram_data <= X"CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC";
        wait for CLK_PERIOD * 2;
        sram_write_en <= '0';
        sram_read_en <= '1';
        wait for CLK_PERIOD * 2;
        assert sram_read_data = X"CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC" report "SRAM read failed" severity error;

        -- End simulation
        wait for CLK_PERIOD * 10;
        report "Simulation completed" severity note;
        wait;
    end process;
end Behavioral;