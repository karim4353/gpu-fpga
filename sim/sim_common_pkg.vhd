library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

package sim_common_pkg is
    -- Constants for simulation
    constant SIM_CLK_PERIOD : time := 10 ns;
    constant SIM_MAX_CYCLES : integer := 1000;

    -- Procedure to initialize simulation signals
    procedure init_signals(
        signal clk : out STD_LOGIC;
        signal rst : out STD_LOGIC;
        signal enable : out STD_LOGIC
    );

    -- Procedure to wait for a number of clock cycles
    procedure wait_cycles(
        signal clk : in STD_LOGIC;
        constant cycles : in integer
    );

    -- Function to check AXI response
    function check_axi_resp(
        resp : STD_LOGIC_VECTOR(1 downto 0)
    ) return boolean;

end package sim_common_pkg;

package body sim_common_pkg is
    procedure init_signals(
        signal clk : out STD_LOGIC;
        signal rst : out STD_LOGIC;
        signal enable : out STD_LOGIC
    ) is
    begin
        clk <= '0';
        rst <= '1';
        enable <= '0';
        wait for SIM_CLK_PERIOD * 2;
        rst <= '0';
        wait for SIM_CLK_PERIOD;
        enable <= '1';
    end procedure;

    procedure wait_cycles(
        signal clk : in STD_LOGIC;
        constant cycles : in integer
    ) is
    begin
        for i in 1 to cycles loop
            wait until rising_edge(clk);
        end loop;
    end procedure;

    function check_axi_resp(
        resp : STD_LOGIC_VECTOR(1 downto 0)
    ) return boolean is
    begin
        if resp = "00" then
            return true; -- AXI_RESP_OKAY
        else
            report "AXI response error: " & integer'image(to_integer(unsigned(resp))) severity error;
            return false;
        end if;
    end function;

end package body sim_common_pkg;