library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.io_pkg.ALL;
use work.memory_pkg.ALL;

entity host_interface is
    Generic (
        ADDR_WIDTH : integer := 32;  -- AXI4-Lite address width
        DATA_WIDTH : integer := 32   -- AXI4-Lite data width
    );
    Port (
        clk            : in  STD_LOGIC;
        rst            : in  STD_LOGIC;
        -- AXI4-Lite Slave Interface
        s_axi_awaddr   : in  STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0); -- Write address
        s_axi_awvalid  : in  STD_LOGIC;                     -- Write address valid
        s_axi_awready  : out STD_LOGIC;                     -- Write address ready
        s_axi_wdata    : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0); -- Write data
        s_axi_wvalid   : in  STD_LOGIC;                     -- Write data valid
        s_axi_wready   : out STD_LOGIC;                     -- Write data ready
        s_axi_bresp    : out STD_LOGIC_VECTOR(1 downto 0);  -- Write response
        s_axi_bvalid   : out STD_LOGIC;                     -- Write response valid
        s_axi_bready   : in  STD_LOGIC;                     -- Write response ready
        s_axi_araddr   : in  STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0); -- Read address
        s_axi_arvalid  : in  STD_LOGIC;                     -- Read address valid
        s_axi_arready  : out STD_LOGIC;                     -- Read address ready
        s_axi_rdata    : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0); -- Read data
        s_axi_rresp    : out STD_LOGIC_VECTOR(1 downto 0);  -- Read response
        s_axi_rvalid   : out STD_LOGIC;                     -- Read data valid
        s_axi_rready   : in  STD_LOGIC;                     -- Read data ready
        -- Internal interface to GPU
        gpu_addr       : out STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0); -- Address to GPU
        gpu_data_out   : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0); -- Data to GPU
        gpu_data_in    : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0); -- Data from GPU
        gpu_write_en   : out STD_LOGIC;                     -- Write enable
        gpu_read_en    : out STD_LOGIC;                     -- Read enable
        gpu_valid      : in  STD_LOGIC                      -- Valid signal from GPU
    );
end host_interface;

architecture Behavioral of host_interface is
    type state_t is (IDLE, WRITE_ADDR, WRITE_DATA, WRITE_RESP, READ_ADDR, READ_DATA);
    signal state : state_t;
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                state <= IDLE;
                s_axi_awready <= '0';
                s_axi_wready <= '0';
                s_axi_bvalid <= '0';
                s_axi_arready <= '0';
                s_axi_rvalid <= '0';
                s_axi_bresp <= "00"; -- OKAY response
                s_axi_rresp <= "00"; -- OKAY response
                gpu_addr <= (others => '0');
                gpu_data_out <= (others => '0');
                gpu_write_en <= '0';
                gpu_read_en <= '0';
                s_axi_rdata <= (others => '0');
            else
                case state is
                    when IDLE =>
                        s_axi_awready <= '0';
                        s_axi_wready <= '0';
                        s_axi_bvalid <= '0';
                        s_axi_arready <= '0';
                        s_axi_rvalid <= '0';
                        gpu_write_en <= '0';
                        gpu_read_en <= '0';
                        if s_axi_awvalid = '1' then
                            state <= WRITE_ADDR;
                        elsif s_axi_arvalid = '1' then
                            state <= READ_ADDR;
                        end if;
                    when WRITE_ADDR =>
                        s_axi_awready <= '1';
                        if s_axi_awvalid = '1' then
                            gpu_addr <= s_axi_awaddr;
                            state <= WRITE_DATA;
                        end if;
                    when WRITE_DATA =>
                        s_axi_wready <= '1';
                        if s_axi_wvalid = '1' then
                            gpu_data_out <= s_axi_wdata;
                            gpu_write_en <= '1';
                            state <= WRITE_RESP;
                        end if;
                    when WRITE_RESP =>
                        gpu_write_en <= '0';
                        s_axi_bvalid <= '1';
                        s_axi_bresp <= "00"; -- OKAY
                        if s_axi_bready = '1' then
                            state <= IDLE;
                        end if;
                    when READ_ADDR =>
                        s_axi_arready <= '1';
                        if s_axi_arvalid = '1' then
                            gpu_addr <= s_axi_araddr;
                            gpu_read_en <= '1';
                            state <= READ_DATA;
                        end if;
                    when READ_DATA =>
                        gpu_read_en <= '0';
                        if gpu_valid = '1' then
                            s_axi_rdata <= gpu_data_in;
                            s_axi_rvalid <= '1';
                            s_axi_rresp <= "00"; -- OKAY
                            if s_axi_rready = '1' then
                                state <= IDLE;
                            end if;
                        end if;
                end case;
            end if;
        end if;
    end process;
end Behavioral;