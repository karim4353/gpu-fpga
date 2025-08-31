library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.control_pkg.ALL;

entity control_unit is
    Port (
        clk          : in  STD_LOGIC;
        rst          : in  STD_LOGIC;
        instr_opcode : in  STD_LOGIC_VECTOR(5 downto 0); -- Opcode from decode stage
        pipeline_stall : in  STD_LOGIC;                 -- Stall signal from pipeline
        warp_id      : in  STD_LOGIC_VECTOR(3 downto 0); -- Warp ID from scheduler
        control_signals : out control_signals_t;         -- Control signals to pipeline
        pipeline_enable : out STD_LOGIC                 -- Enable pipeline stages
    );
end control_unit;

architecture Behavioral of control_unit is
    type state_t is (FETCH, DECODE, ISSUE, EXECUTE, WRITEBACK);
    signal current_state, next_state : state_t;
begin
    -- State machine process
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                current_state <= FETCH;
                control_signals <= (others => '0');
                pipeline_enable <= '0';
            else
                current_state <= next_state;
            end if;
        end if;
    end process;

    -- Next state and output logic
    process(current_state, instr_opcode, pipeline_stall, warp_id)
    begin
        pipeline_enable <= '1';
        control_signals <= (others => '0');

        case current_state is
            when FETCH =>
                control_signals.fetch_en <= '1';
                if pipeline_stall = '0' then
                    next_state <= DECODE;
                else
                    next_state <= FETCH;
                end if;
            when DECODE =>
                control_signals.decode_en <= '1';
                if pipeline_stall = '0' then
                    next_state <= ISSUE;
                else
                    next_state <= DECODE;
                end if;
            when ISSUE =>
                control_signals.issue_en <= '1';
                if pipeline_stall = '0' then
                    next_state <= EXECUTE;
                else
                    next_state <= ISSUE;
                end if;
            when EXECUTE =>
                control_signals.execute_en <= '1';
                case instr_opcode is
                    when OPCODE_VADD | OPCODE_VSUB =>
                        control_signals.alu_vector <= '1';
                    when OPCODE_SADD | OPCODE_SSUB | OPCODE_SMUL =>
                        control_signals.alu_scalar <= '1';
                    when others =>
                        null;
                end case;
                if pipeline_stall = '0' then
                    next_state <= WRITEBACK;
                else
                    next_state <= EXECUTE;
                end if;
            when WRITEBACK =>
                control_signals.writeback_en <= '1';
                if pipeline_stall = '0' then
                    next_state <= FETCH;
                else
                    next_state <= WRITEBACK;
                end if;
        end case;

        if pipeline_stall = '1' then
            pipeline_enable <= '0';
        end if;
    end process;
end Behavioral;