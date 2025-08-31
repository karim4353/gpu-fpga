library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.io_pkg.ALL;
use work.memory_pkg.ALL;
use work.interconnect_pkg.ALL;
use work.fetch_decode_pkg.ALL;
use work.execute_pkg.ALL;

entity gpu_top is
    Generic (
        ADDR_WIDTH     : integer := 32;  -- Address width
        DATA_WIDTH     : integer := 128; -- Vector data width
        AXI_DATA_WIDTH : integer := 32   -- AXI4-Lite data width
    );
    Port (
        clk            : in  STD_LOGIC;
        rst            : in  STD_LOGIC;
        -- AXI4-Lite Slave Interface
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
        -- UART Interface
        uart_tx        : out STD_LOGIC;
        uart_rx        : in  STD_LOGIC
    );
end gpu_top;

architecture Behavioral of gpu_top is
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
            instr_mem_data : in  STD_LOGIC_VECTOR(31 downto 0);
            data_mem_addr  : out STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0);
            data_mem_data_in : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            data_mem_data_out : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
            data_mem_write_en : out STD_LOGIC;
            core_valid     : out STD_LOGIC
        );
    end component;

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

    -- Internal signals
    signal core_instr_addr : STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0);
    signal core_instr_data : STD_LOGIC_VECTOR(31 downto 0);
    signal core_data_addr  : STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0);
    signal core_data_in    : STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
    signal core_data_out   : STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
    signal core_write_en   : STD_LOGIC;
    signal core_valid      : STD_LOGIC;
    signal axi_gpu_addr    : STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0);
    signal axi_gpu_data_out : STD_LOGIC_VECTOR(AXI_DATA_WIDTH-1 downto 0);
    signal axi_gpu_data_in : STD_LOGIC_VECTOR(AXI_DATA_WIDTH-1 downto 0);
    signal axi_write_en    : STD_LOGIC;
    signal axi_read_en     : STD_LOGIC;
    signal axi_valid       : STD_LOGIC;
    signal uart_tx_data    : STD_LOGIC_VECTOR(7 downto 0);
    signal uart_tx_start   : STD_LOGIC;
    signal uart_tx_ready   : STD_LOGIC;
    signal uart_rx_data    : STD_LOGIC_VECTOR(7 downto 0);
    signal uart_rx_valid   : STD_LOGIC;
    signal crossbar_req    : crossbar_req_array_t(0 to 3);
    signal crossbar_resp   : crossbar_resp_array_t(0 to 3);
    signal mem_addr        : STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0);
    signal mem_data_in     : STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
    signal mem_data_out    : STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
    signal mem_write_en    : STD_LOGIC;
    signal mem_valid       : STD_LOGIC;

begin
    -- Instantiate components
    gpu_core: top_core
        port map (
            clk            => clk,
            rst            => rst,
            enable         => '1', -- Always enabled
            instr_mem_addr => core_instr_addr,
            instr_mem_data => core_instr_data,
            data_mem_addr  => core_data_addr,
            data_mem_data_in => core_data_in,
            data_mem_data_out => core_data_out,
            data_mem_write_en => core_write_en,
            core_valid     => core_valid
        );

    axi_interface: host_interface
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
            gpu_addr       => axi_gpu_addr,
            gpu_data_out   => axi_gpu_data_out,
            gpu_data_in    => axi_gpu_data_in,
            gpu_write_en   => axi_write_en,
            gpu_read_en    => axi_read_en,
            gpu_valid      => axi_valid
        );

    uart: uart_interface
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

    crossbar_inst: crossbar
        port map (
            clk            => clk,
            rst            => rst,
            req_in         => crossbar_req,
            resp_out       => crossbar_resp,
            mem_addr       => mem_addr,
            mem_data_in    => mem_data_in,
            mem_data_out   => mem_data_out,
            mem_write_en   => mem_write_en,
            mem_valid      => mem_valid,
            error_out      => open -- Not used in this top-level
        );

    -- Connect crossbar requests (simplified example)
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                crossbar_req <= (others => (addr => (others => '0'), data => (others => '0'), write_en => '0', valid => '0'));
                core_instr_data <= (others => '0');
                core_data_in <= (others => '0');
                axi_gpu_data_in <= (others => '0');
                uart_tx_data <= (others => '0');
                uart_tx_start <= '0';
                mem_valid <= '0';
            else
                -- Core data memory request
                crossbar_req(0).addr <= core_data_addr;
                crossbar_req(0).data <= core_data_out;
                crossbar_req(0).write_en <= core_write_en;
                crossbar_req(0).valid <= core_write_en or core_valid;
                
                -- AXI interface request
                crossbar_req(1).addr <= axi_gpu_addr;
                crossbar_req(1).data <= (DATA_WIDTH-1 downto AXI_DATA_WIDTH => '0', AXI_DATA_WIDTH-1 downto 0 => axi_gpu_data_out);
                crossbar_req(1).write_en <= axi_write_en;
                crossbar_req(1).valid <= axi_write_en or axi_read_en;
                
                -- Placeholder for other ports
                crossbar_req(2).valid <= '0';
                crossbar_req(3).valid <= '0';
                
                -- Route responses
                core_data_in <= crossbar_resp(0).data;
                axi_gpu_data_in <= crossbar_resp(1).data(AXI_DATA_WIDTH-1 downto 0);
                mem_valid <= crossbar_resp(0).valid or crossbar_resp(1).valid;
                
                -- UART debug (placeholder: send core status)
                if core_valid = '1' then
                    uart_tx_data <= core_data_addr(7 downto 0); -- Example: send lower address bits
                    uart_tx_start <= '1';
                else
                    uart_tx_start <= '0';
                end if;
            end if;
        end if;
    end process;

end Behavioral;