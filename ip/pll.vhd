library ieee;
use ieee.std_logic_1164.all;

entity pll is
    port (
        refclk   : in  std_logic;  -- Reference clock (e.g., 50 MHz)
        rst      : in  std_logic;  -- Reset
        outclk_0 : out std_logic;  -- Output clock (e.g., 100 MHz)
        locked   : out std_logic   -- PLL lock signal
    );
end entity pll;

architecture rtl of pll is
    -- Component declaration for Intel/Altera PLL (generic, replace with specific IP)
    component altpll
        port (
            inclk0 : in  std_logic;
            c0     : out std_logic;
            locked : out std_logic
        );
    end component;

    -- Component declaration for Lattice PLL (generic, replace with specific IP)
    component ecp5_pll
        port (
            clkin  : in  std_logic;
            clkout : out std_logic;
            lock   : out std_logic
        );
    end component;

    signal pll_outclk : std_logic;
    signal pll_locked : std_logic;
begin
    -- Intel/Altera PLL instantiation
    altera_pll: if TARGET = "ALTERA" generate
        pll_inst: altpll
        port map (
            inclk0 => refclk,
            c0     => pll_outclk,
            locked => pll_locked
        );
    end generate;

    -- Lattice PLL instantiation
    lattice_pll: if TARGET = "LATTICE" generate
        pll_inst: ecp5_pll
        port map (
            clkin  => refclk,
            clkout => pll_outclk,
            lock   => pll_locked
        );
    end generate;

    outclk_0 <= pll_outclk;
    locked <= pll_locked;

    -- Reset handling
    process (refclk, rst)
    begin
        if rst = '1' then
            outclk_0 <= '0';
        elsif rising_edge(refclk) then
            outclk_0 <= pll_outclk;
        end if;
    end process;
end architecture rtl;