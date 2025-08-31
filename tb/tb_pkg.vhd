library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

package tb_pkg is
    -- Constants for testbenches
    constant CLK_PERIOD : time := 10 ns;

    -- Procedure to reset system
    procedure reset_system(signal rst : out STD_LOGIC; wait_time : in time);

    -- Procedure to check AXI response
    procedure check_axi_response(signal resp : in STD_LOGIC_VECTOR(1 downto 0); expected : in STD_LOGIC_VECTOR(1 downto 0); msg : in string);

end package tb_pkg;

package body tb_pkg is
    procedure reset_system(signal rst : out STD_LOGIC; wait_time : in time) is
    begin
        rst <= '1';
        wait for wait_time;
        rst <= '0';
    end procedure;

    procedure check_axi_response(signal resp : in STD_LOGIC_VECTOR(1 downto 0); expected : in STD_LOGIC_VECTOR(1 downto 0); msg : in string) is
    begin
        assert resp = expected report msg severity error;
    end procedure;
end package body tb_pkg;