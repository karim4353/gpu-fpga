library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.io_pkg.ALL;

entity uart_interface is
    Generic (
        CLK_FREQ    : integer := 100_000_000; -- Clock frequency (100 MHz)
        BAUD_RATE   : integer := 115_200;     -- UART baud rate
        DATA_BITS   : integer := 8            -- Number of data bits
    );
    Port (
        clk         : in  STD_LOGIC;
        rst         : in  STD_LOGIC;
        tx_data     : in  STD_LOGIC_VECTOR(DATA_BITS-1 downto 0); -- Transmit data
        tx_start    : in  STD_LOGIC;                     -- Start transmission
        tx_ready    : out STD_LOGIC;                     -- Transmitter ready
        tx          : out STD_LOGIC;                     -- UART TX line
        rx          : in  STD_LOGIC;                     -- UART RX line
        rx_data     : out STD_LOGIC_VECTOR(DATA_BITS-1 downto 0); -- Received data
        rx_valid    : out STD_LOGIC                      -- Receive valid
    );
end uart_interface;

architecture Behavioral of uart_interface is
    constant BAUD_DIV : integer := CLK_FREQ / BAUD_RATE;
    signal tx_counter : integer range 0 to BAUD_DIV-1;
    signal tx_state : integer range 0 to DATA_BITS+1;
    signal tx_shift_reg : STD_LOGIC_VECTOR(DATA_BITS-1 downto 0);
    signal rx_counter : integer range 0 to BAUD_DIV-1;
    signal rx_state : integer range 0 to DATA_BITS+1;
    signal rx_shift_reg : STD_LOGIC_VECTOR(DATA_BITS-1 downto 0);
begin
    -- Transmit process
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                tx <= '1'; -- Idle state
                tx_ready <= '1';
                tx_counter <= 0;
                tx_state <= 0;
                tx_shift_reg <= (others => '0');
            else
                if tx_state = 0 then
                    tx_ready <= '1';
                    if tx_start = '1' then
                        tx_shift_reg <= tx_data;
                        tx_state <= 1; -- Start bit
                        tx_counter <= 0;
                        tx_ready <= '0';
                    end if;
                else
                    if tx_counter = BAUD_DIV-1 then
                        tx_counter <= 0;
                        case tx_state is
                            when 1 => tx <= '0'; -- Start bit
                            when 2 to DATA_BITS+1 =>
                                tx <= tx_shift_reg(0);
                                tx_shift_reg <= '0' & tx_shift_reg(DATA_BITS-1 downto 1);
                            when others => tx <= '1'; -- Stop bit
                                tx_state <= 0;
                        end case;
                        tx_state <= tx_state + 1;
                    else
                        tx_counter <= tx_counter + 1;
                    end if;
                end if;
            end if;
        end if;
    end process;

    -- Receive process
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                rx_valid <= '0';
                rx_data <= (others => '0');
                rx_counter <= 0;
                rx_state <= 0;
                rx_shift_reg <= (others => '0');
            else
                if rx_state = 0 then
                    if rx = '0' then -- Detect start bit
                        rx_state <= 1;
                        rx_counter <= BAUD_DIV / 2; -- Sample in middle of bit
                    end if;
                else
                    if rx_counter = BAUD_DIV-1 then
                        rx_counter <= 0;
                        case rx_state is
                            when 1 to DATA_BITS =>
                                rx_shift_reg <= rx & rx_shift_reg(DATA_BITS-1 downto 1);
                            when DATA_BITS+1 =>
                                rx_data <= rx_shift_reg;
                                rx_valid <= '1';
                                rx_state <= 0;
                            when others =>
                                rx_state <= 0;
                        end case;
                        rx_state <= rx_state + 1;
                    else
                        rx_counter <= rx_counter + 1;
                    end if;
                end if;
            end if;
        end if;
    end process;
end Behavioral;