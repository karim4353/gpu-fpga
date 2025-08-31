library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.interconnect_pkg.ALL;
use work.memory_pkg.ALL;

entity crossbar is
    Generic (
        NUM_PORTS   : integer := 4;   -- Number of input/output ports
        ADDR_WIDTH  : integer := 32;  -- Address width
        DATA_WIDTH  : integer := 128  -- Data width
    );
    Port (
        clk            : in  STD_LOGIC;
        rst            : in  STD_LOGIC;
        req_in         : in  crossbar_req_array_t(0 to NUM_PORTS-1); -- Request inputs
        resp_out       : out crossbar_resp_array_t(0 to NUM_PORTS-1); -- Response outputs
        mem_addr       : out STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0); -- Memory address
        mem_data_in    : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0); -- Memory data input
        mem_data_out   : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0); -- Memory data output
        mem_write_en   : out STD_LOGIC;                     -- Memory write enable
        mem_valid      : in  STD_LOGIC;                     -- Memory valid signal
        error_out      : out STD_LOGIC                      -- Error signal (e.g., multiple requests)
    );
end crossbar;

architecture Behavioral of crossbar is
    type priority_t is array (0 to NUM_PORTS-1) of integer range 0 to NUM_PORTS-1;
    signal priorities : priority_t;
    signal selected_port : integer range 0 to NUM_PORTS-1;
    signal multiple_requests : STD_LOGIC;
begin
    process(clk)
        variable highest_priority : integer;
        variable active_requests : integer;
    begin
        if rising_edge(clk) then
            if rst = '1' then
                selected_port <= 0;
                mem_addr <= (others => '0');
                mem_data_out <= (others => '0');
                mem_write_en <= '0';
                error_out <= '0';
                for i in 0 to NUM_PORTS-1 loop
                    resp_out(i).data <= (others => '0');
                    resp_out(i).valid <= '0';
                    priorities(i) <= i; -- Initialize priorities
                end loop;
            else
                -- Count active requests and find highest priority
                active_requests := 0;
                highest_priority := 0;
                multiple_requests <= '0';
                for i in 0 to NUM_PORTS-1 loop
                    if req_in(i).valid = '1' then
                        active_requests := active_requests + 1;
                        if priorities(i) > priorities(highest_priority) then
                            highest_priority := i;
                        end if;
                    end if;
                end loop;

                if active_requests > 1 then
                    multiple_requests <= '1';
                    error_out <= '1';
                else
                    error_out <= '0';
                end if;

                if active_requests >= 1 then
                    selected_port <= highest_priority;
                    mem_addr <= req_in(highest_priority).addr;
                    mem_data_out <= req_in(highest_priority).data;
                    mem_write_en <= req_in(highest_priority).write_en;
                    for i in 0 to NUM_PORTS-1 loop
                        if i = highest_priority then
                            resp_out(i).data <= mem_data_in;
                            resp_out(i).valid <= mem_valid;
                        else
                            resp_out(i).valid <= '0';
                            resp_out(i).data <= (others => '0');
                        end if;
                    end loop;
                    -- Update priorities (simplified: rotate priorities)
                    for i in 0 to NUM_PORTS-1 loop
                        if i = highest_priority then
                            priorities(i) <= 0; -- Lowest priority after use
                        elsif priorities(i) < NUM_PORTS-1 then
                            priorities(i) <= priorities(i) + 1;
                        end if;
                    end loop;
                else
                    mem_write_en <= '0';
                    for i in 0 to NUM_PORTS-1 loop
                        resp_out(i).valid <= '0';
                        resp_out(i).data <= (others => '0');
                    end loop;
                end if;
            end if;
        end if;
    end process;
end Behavioral;