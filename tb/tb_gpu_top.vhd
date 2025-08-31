library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.io_pkg.ALL;
use work.memory_pkg.ALL;
use work.interconnect_pkg.ALL;
use work.tb_pkg.ALL;

entity tb_gpu_top is
end tb_gpu_top;

architecture Behavioral of tb_gpu_top is
    component gpu_top
        Generic (
            ADDR_WIDTH     : integer := 32;
            DATA_WIDTH     : integer := 128;
            AXI_DATA_WIDTH : integer := 32
        );
        Port (
            clk            : in  STD_LOGIC;
            rst            : in  STD_LOGIC;
            s_axi_awaddr   : in  STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0);
            s_axi_awvalid  : in  STD_LOGIC;
            s_axi_awready  : out STD_LOGIC;
            s_axi_wdata    : in  STD_LOGIC_VECTOR(AXI_DATA_WIDTH-1 downto 0);
            s_axi_wvalid   : in  STD_LOGIC;
            s_axi_wready   : out STD_LOGIC;
            s_axi_bresp    : out STD_LOGIC_VECTOR(1 downto 0);
            s_axi_bvalid   : out STD_LOGIC;
            s_axi_bready   : in  STD_LOGIC;
            s_axi_araddr   : in  STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0);
            s_axi_arvalid  : in  STD_LOGIC;
            s_axi_arready  : out STD_LOGIC;
            s_axi_rdata    : out STD_LOGIC_VECTOR(AXI_DATA_WIDTH-1 downto 0);
            s_axi_rresp    : out STD_LOGIC_VECTOR(1 downto 0);
            s_axi_rvalid   : out STD_LOGIC;
            s_axi_rready   : in  STD_LOGIC;
            uart_tx        : out STD_LOGIC;
            uart_rx        : in  STD_LOGIC
        );
    end component;

    -- Signals
    constant CLK_PERIOD : time := 10 ns;
    signal clk, rst, s_axi_awvalid, s_axi_wvalid, s_axi_bready, s_axi_arvalid, s_axi_rready : STD_LOGIC := '0';
    signal s_axi_awready, s_axi_wready, s_axi_bvalid, s_axi_arready, s_axi_rvalid : STD_LOGIC;
    signal s_axi_bresp, s_axi_rresp : STD_LOGIC_VECTOR(1 downto 0);
    signal s_axi_awaddr, s_axi_araddr : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal s_axi_wdata, s_axi_rdata : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal uart_tx, uart_rx : STD_LOGIC := '1';

begin
    -- Instantiate GPU top
    uut: gpu_top
        port map (
            clk            => clk,
            rst            => rst,
            s_axi_awaddr   => s_axi_awaddr,
            s_axi_awvalid  => s_axi_awvalid,
            s_axi_awready  => s_axi_awready,
            s_axi_wdata    => s_axi_wdata,
            s_axi_wvalid   => s_axi_wvalid,
            s_axi_wready   => s_axi_wready,
            s_axi_bresp    => s_axi_bresp,
            s_axi_bvalid   => s_axi_bvalid,
            s_axi_bready   => s_axi_bready,
            s_axi_araddr   => s_axi_araddr,
            s_axi_arvalid  => s_axi_arvalid,
            s_axi_arready  => s_axi_arready,
            s_axi_rdata    => s_axi_rdata,
            s_axi_rresp    => s_axi_rresp,
            s_axi_rvalid   => s_axi_rvalid,
            s_axi_rready   => s_axi_rready,
            uart_tx        => uart_tx,
            uart_rx        => uart_rx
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
        s_axi_awvalid <= '0';
        s_axi_wvalid <= '0';
        s_axi_bready <= '0';
        s_axi_arvalid <= '0';
        s_axi_rready <= '0';
        uart_rx <= '1';
        wait for CLK_PERIOD * 2;
        rst <= '0';
        wait for CLK_PERIOD;

        -- Test AXI write to configure core
        s_axi_awaddr <= X"00001000";
        s_axi_wdata <= X"DEADBEEF";
        s_axi_awvalid <= '1';
        s_axi_wvalid <= '1';
        s_axi_bready <= '1';
        wait until s_axi_awready = '1' and s_axi_wready = '1';
        wait for CLK_PERIOD;
        s_axi_awvalid <= '0';
        s_axi_wvalid <= '0';
        wait until s_axi_bvalid = '1';
        assert s_axi_bresp = AXI_RESP_OKAY report "GPU top AXI write response failed" severity error;

        -- Test AXI read from core
        s_axi_araddr <= X"00001000";
        s_axi_arvalid <= '1';
        s_axi_rready <= '1';
        wait until s_axi_arready = '1';
        wait for CLK_PERIOD;
        s_axi_arvalid <= '0';
        wait until s_axi_rvalid = '1';
        assert s_axi_rresp = AXI_RESP_OKAY report "GPU top AXI read response failed" severity error;

        -- Test UART output (core status)
        wait for CLK_PERIOD * (100_000_000 / 115_200) * 10; -- Wait for UART transmission
        assert uart_tx = '0' report "GPU top UART start bit failed" severity error;

        -- End simulation
        wait for CLK_PERIOD * 10;
        report "Simulation completed" severity note;
        wait;
    end process;
end Behavioral;