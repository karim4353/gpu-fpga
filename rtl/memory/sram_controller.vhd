library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.memory_pkg.ALL;

entity sram_controller is
    Generic (
        ADDR_WIDTH : integer := 32;  -- SRAM address width
        DATA_WIDTH : integer := 128  -- SRAM data width
    );
    Port (
        clk            : in  STD_LOGIC;
        rst            : in  STD_LOGIC;
        read_en        : in  STD_LOGIC;                     -- Read enable
        write_en       : in  STD_LOGIC;                     -- Write enable
        addr           : in  STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0); -- SRAM address
        write_data     : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0); -- Write data
        read_data      : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0); -- Read data
        sram_ce_n      : out STD_LOGIC;                     -- Chip enable (active low)
        sram_oe_n      : out STD_LOGIC;                     -- Output enable (active low)
        sram_we_n      : out STD_LOGIC;                     -- Write enable (active low)
        sram_addr      : out STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0); -- SRAM address
        sram_data      : inout STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0) -- SRAM data
    );
end sram_controller;

architecture Behavioral of sram_controller is
    signal sram_data_out : STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
    signal sram_data_in  : STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                sram_ce_n <= '1';
                sram_oe_n <= '1';
                sram_we_n <= '1';
                sram_addr <= (others => '0');
                sram_data_out <= (others => '0');
                read_data <= (others => '0');
            else
                if read_en = '1' then
                    sram_ce_n <= '0';
                    sram_oe_n <= '0';
                    sram_we_n <= '1';
                    sram_addr <= addr;
                    read_data <= sram_data; -- Read from SRAM
                elsif write_en = '1' then
                    sram_ce_n <= '0';
                    sram_oe_n <= '1';
                    sram_we_n <= '0';
                    sram_addr <= addr;
                    sram_data_out <= write_data;
                else
                    sram_ce_n <= '1';
                    sram_oe_n <= '1';
                    sram_we_n <= '1';
                end if;
            end if;
        end if;
    end process;

    -- Bidirectional SRAM data bus
    sram_data <= sram_data_out when write_en = '1' else (others => 'Z');
    sram_data_in <= sram_data when read_en = '1' else (others => '0');
end Behavioral;