library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.ip_pkg.all;

entity axi_bram_ctrl is
    port (
        -- AXI4-Lite Slave Interface
        s_axi_aclk    : in  std_logic;
        s_axi_aresetn : in  std_logic;
        s_axi_awaddr  : in  std_logic_vector(31 downto 0);
        s_axi_awvalid : in  std_logic;
        s_axi_awready : out std_logic;
        s_axi_wdata   : in  std_logic_vector(31 downto 0);
        s_axi_wvalid  : in  std_logic;
        s_axi_wready  : out std_logic;
        s_axi_bresp   : out std_logic_vector(1 downto 0);
        s_axi_bvalid  : out std_logic;
        s_axi_bready  : in  std_logic;
        s_axi_araddr  : in  std_logic_vector(31 downto 0);
        s_axi_arvalid : in  std_logic;
        s_axi_arready : out std_logic;
        s_axi_rdata   : out std_logic_vector(31 downto 0);
        s_axi_rresp   : out std_logic_vector(1 downto 0);
        s_axi_rvalid  : out std_logic;
        s_axi_rready  : in  std_logic;
        -- BRAM Interface
        bram_addr     : out std_logic_vector(15 downto 0);
        bram_din      : out std_logic_vector(31 downto 0);
        bram_dout     : in  std_logic_vector(31 downto 0);
        bram_en       : out std_logic;
        bram_we       : out std_logic
    );
end entity axi_bram_ctrl;

architecture rtl of axi_bram_ctrl is
    type state_type is (IDLE, WRITE_ADDR, WRITE_DATA, WRITE_RESP, READ_ADDR, READ_DATA);
    signal state : state_type;
    signal addr_reg : std_logic_vector(15 downto 0);
begin
    process (s_axi_aclk, s_axi_aresetn)
    begin
        if s_axi_aresetn = '0' then
            state <= IDLE;
            s_axi_awready <= '0';
            s_axi_wready <= '0';
            s_axi_bvalid <= '0';
            s_axi_arready <= '0';
            s_axi_rvalid <= '0';
            s_axi_bresp <= "00"; -- OKAY
            s_axi_rresp <= "00"; -- OKAY
            bram_en <= '0';
            bram_we <= '0';
        elsif rising_edge(s_axi_aclk) then
            case state is
                when IDLE =>
                    s_axi_awready <= '0';
                    s_axi_wready <= '0';
                    s_axi_bvalid <= '0';
                    s_axi_arready <= '0';
                    s_axi_rvalid <= '0';
                    if s_axi_awvalid = '1' then
                        state <= WRITE_ADDR;
                        s_axi_awready <= '1';
                        addr_reg <= s_axi_awaddr(15 downto 0);
                    elsif s_axi_arvalid = '1' then
                        state <= READ_ADDR;
                        s_axi_arready <= '1';
                        addr_reg <= s_axi_araddr(15 downto 0);
                    end if;
                when WRITE_ADDR =>
                    s_axi_awready <= '0';
                    if s_axi_wvalid = '1' then
                        state <= WRITE_DATA;
                        s_axi_wready <= '1';
                        bram_addr <= addr_reg;
                        bram_din <= s_axi_wdata;
                        bram_en <= '1';
                        bram_we <= '1';
                    end if;
                when WRITE_DATA =>
                    s_axi_wready <= '0';
                    bram_en <= '0';
                    bram_we <= '0';
                    s_axi_bvalid <= '1';
                    state <= WRITE_RESP;
                when WRITE_RESP =>
                    if s_axi_bready = '1' then
                        s_axi_bvalid <= '0';
                        state <= IDLE;
                    end if;
                when READ_ADDR =>
                    s_axi_arready <= '0';
                    bram_addr <= addr_reg;
                    bram_en <= '1';
                    state <= READ_DATA;
                when READ_DATA =>
                    bram_en <= '0';
                    s_axi_rdata <= bram_dout;
                    s_axi_rvalid <= '1';
                    s_axi_rresp <= "00"; -- OKAY
                    if s_axi_rready = '1' then
                        s_axi_rvalid <= '0';
                        state <= IDLE;
                    end if;
            end case;
        end if;
    end process;
end architecture rtl;