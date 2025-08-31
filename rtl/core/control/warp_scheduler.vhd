library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.control_pkg.ALL;

entity warp_scheduler is
    Generic (
        WARP_SIZE   : integer := 32;  -- Number of threads per warp
        MAX_WARPS   : integer := 8    -- Maximum number of active warps
    );
    Port (
        clk         : in  STD_LOGIC;
        rst         : in  STD_LOGIC;
        enable      : in  STD_LOGIC;
        instr_valid : in  STD_LOGIC;  -- Instruction is valid
        instr_addr  : in  STD_LOGIC_VECTOR(31 downto 0); -- Instruction address
        warp_id     : out STD_LOGIC_VECTOR(3 downto 0);  -- Selected warp ID
        thread_mask : out STD_LOGIC_VECTOR(WARP_SIZE-1 downto 0); -- Active threads
        ready       : out STD_LOGIC   -- Scheduler ready signal
    );
end warp_scheduler;

architecture Behavioral of warp_scheduler is
    type warp_state_t is (IDLE, ACTIVE, STALLED);
    type warp_array_t is array (0 to MAX_WARPS-1) of warp_state_t;
    signal warp_states : warp_array_t;
    signal current_warp : UNSIGNED(3 downto 0);
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                warp_states <= (others => IDLE);
                current_warp <= (others => '0');
                warp_id <= (others => '0');
                thread_mask <= (others => '0');
                ready <= '0';
            elsif enable = '1' and instr_valid = '1' then
                -- Round-robin warp scheduling
                for i in 0 to MAX_WARPS-1 loop
                    if warp_states(i) = ACTIVE then
                        warp_id <= STD_LOGIC_VECTOR(TO_UNSIGNED(i, 4));
                        thread_mask <= (others => '1'); -- All threads active
                        ready <= '1';
                        exit;
                    end if;
                end loop;
                -- Update warp states (simplified)
                if warp_states(TO_INTEGER(current_warp)) = ACTIVE then
                    warp_states(TO_INTEGER(current_warp)) <= IDLE;
                end if;
                current_warp <= current_warp + 1;
            else
                ready <= '0';
            end if;
        end if;
    end process;
end Behavioral;