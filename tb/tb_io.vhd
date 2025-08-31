library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.io_pkg.ALL;
use work.tb_pkg.ALL;

entity tb_io is
end tb_io;

architecture Behavioral of tb_io is
    component host_interface
        Generic (
            ADDR_WIDTH : integer := 32;
            DATA_WIDTH : integer := 32
        );
        Port (
            clk            : in  STD_LOGIC;
            rst            : in  STD_LOGIC;
            s_axi_awaddr   : in  STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0);
            s_axi_awvalid  : in  STD_LOGIC;
            s_axi_awready  : out STD_LOGIC;
            s_axi_wdata    : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            s_axi_wvalid   : in  STD_LOGIC;
            s_axi_wready   : out STD_LOGIC;
            s_axi_bresp    : out STD_LOGIC_VECTOR(1 downto 0);
            s_axi_bvalid   : out STD_LOGIC;
            s_axi_bready   : in  STD_LOGIC;
            s_axi_araddr   : in  STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0);
            s_axi_arvalid  : in  STD_LOGIC;
            s_axi_arready  : out STD_LOGIC;
            s_axi_rdata    : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            s_axi_rresp    : out STD_LOGIC_VECTOR(1 downto 0);
            s_axi_rvalid   : out STD_LOGIC;
            s_axi_rready   : in  STD_LOGIC;
            gpu_addr       : out STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0);
            gpu_data_out   : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            gpu_data_in    : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            gpu_write_en   : out STD_LOGIC;
            gpu_read_en    : out STD_LOGIC;
            gpu_valid      : in  STD_LOGIC
        );
    end component;

    component uart_interface
        Generic (
            CLK_FREQ    : integer := 100_000_000;
            BAUD_RATE   : integer := 115_200;
            DATA_BITS   : integer := 8
        );
        Port (
            clk         : in  STD_LOGIC;
            rst         : in  STD_LOGIC;
            tx_data     : in  STD_LOGIC_VECTOR(DATA_BITS-1 downto 0);
            tx_start    : in  STD_LOGIC;
            tx_ready    : out STD_LOGIC;
            tx          : out STD_LOGIC;
            rx          : in  STD_LOGIC;
            rx_data     : out STD_LOGIC_VECTOR(DATA_BITS-1 downto 0);
            rx_valid    : out STD_LOGIC
        );
    end component;

    -- Signals
    constant CLK_PERIOD : time := 10 ns;
    signal clk, rst, s_axi_awvalid, s_axi_wvalid, s_axi_bready, s_axi_arvalid, s_axi_rready : STD_LOGIC := '0';
    signal s_axi_awready, s_axi_wready, s_axi_bvalid, s_axi_arready, s_axi_rvalid : STD_LOGIC;
    signal s_axi_bresp, s_axi_rresp : STD_LOGIC_VECTOR(1 downto 0);
    signal s_axi_awaddr, s_axi_araddr, gpu_addr : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal s_axi_wdata, s_axi_rdata, gpu_data_out, gpu_data_in : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal gpu_write_en, gpu_read_en, gpu_valid : STD_LOGIC := '0';
    signal uart_tx_data, uart_rx_data : STD_LOGIC_VECTOR(7 downto 0) := (others => '0');
    signal uart_tx_start, uart_tx_ready, uart_rx_valid, uart_tx, uart_rx : STD_LOGIC := '0';

begin
    -- Instantiate components
    uut_axi: host_interface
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
            gpu_addr       => gpu_addr,
            gpu_data_out   => gpu_data_out,
            gpu_data_in    => gpu_data_in,
            gpu_write_en   => gpu_write_en,
            gpu_read_en    => gpu_read_en,
            gpu_valid      => gpu_valid
        );

    uut_uart: uart_interface
        port map (
            clk         => clk,
            rst         => rst,
            tx_data     => uart_tx_data,
            tx_start    => uart_tx_start,
            tx_ready    => uart_tx_ready,
            tx          => uart_tx,
            rx          => uart_rx,
            rx_data     => uart_rx_data,
            rx_valid    => uart_rx_valid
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
        gpu_data_in <= (others => '0');
        gpu_valid <= '0';
        uart_tx_data <= (others => '0');
        uart_tx_start <= '0';
        uart_rx <= '1';
        wait for CLK_PERIOD * 2;
        rst <= '0';
        wait for CLK_PERIOD;

        -- Test AXI4-Lite write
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
        assert s_axi_bresp = AXI_RESP_OKAY report "AXI write response failed" severity error;
        assert gpu_addr = X"00001000" report "AXI write address failed" severity error;
        assert gpu_data_out = X"DEADBEEF" report "AXI write data failed" severity error;
        assert gpu_write_en = '1' report "AXI write enable failed" severity error;

        -- Test AXI4-Lite read
        s_axi_araddr <= X"00002000";
        s_axi_arvalid <= '1';
        s_axi_rready <= '1';
        gpu_data_in <= X"CAFEBABE";
        gpu_valid <= '1';
        wait until s_axi_arready = '1';
        wait for CLK_PERIOD;
        s_axi_arvalid <= '0';
        wait until s_axi_rvalid = '1';
        assert s_axi_rdata = X"CAFEBABE" report "AXI read data failed" severity error;
        assert s_axi_rresp = AXI_RESP_OKAY report "AXI read response failed" severity error;

        -- Test UART transmit
        uart_tx_data <= X"55";
        uart_tx_start <= '1';
        wait for CLK_PERIOD;
        uart_tx_start <= '0';
        wait until uart_tx_ready = '1';
        assert uart_tx = '0' report "UART start bit failed" severity error;
        wait for CLK_PERIOD * (100_000_000 / 115_200);
        assert uart_tx = '1' report "UART data bit failed" severity error;

        -- Test UART receive
        uart_rx <= '0'; -- Start bit
        wait for CLK_PERIOD * (100_000_000 / 115_200);
        for i in 0 to 7 loop
            uart_rx <= '1' when i mod 2 = 0 else '0';
            wait for CLK_PERIOD * (100_000_000 / 115_200);
        end loop;
        uart_rx <= '1'; -- Stop bit
        wait until uart_rx_valid = '1';
        assert uart_rx_data = X"AA" report "UART receive data failed" severity error;

        -- End simulation
        wait for CLK_PERIOD * 10;
        report "Simulation completed" severity note;
        wait;
    end process;
end Behavioral;