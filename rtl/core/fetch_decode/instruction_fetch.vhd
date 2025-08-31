library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.fetch_decode_pkg.ALL;

entity instruction_fetch is
    Generic (
        ADDR_WIDTH : integer := 32; -- Instruction address width
        INSTR_WIDTH : integer := 32 -- Instruction width
    );
    Port (
        clk          : in  STD_LOGIC;
        rst          : in  STD_LOGIC;
        enable       : in  STD_LOGIC; -- Enable fetch stage
        pc_in        : in  STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0); -- Program counter
        branch_addr  : in  STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0); -- Branch target address
        branch_taken : in  STD_LOGIC; -- Branch control signal
        instr_out    : out STD_LOGIC_VECTOR(INSTR_WIDTH-1 downto 0); -- Fetched instruction
        pc_out       : out STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0); -- Updated PC
        valid        : out STD_LOGIC -- Instruction valid signal
    );
end instruction_fetch;

architecture Behavioral of instruction_fetch is
    signal pc_reg : STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0);
    signal instr_mem : STD_LOGIC_VECTOR(INSTR_WIDTH-1 downto 0); -- Simplified instruction memory
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                pc_reg <= (others => '0');
                instr_out <= (others => '0');
                pc_out <= (others => '0');
                valid <= '0';
            elsif enable = '1' then
                if branch_taken = '1' then
                    pc_reg <= branch_addr;
                else
                    pc_reg <= STD_LOGIC_VECTOR(UNSIGNED(pc_in) + 4); -- Increment PC by 4
                end if;
                
                -- Simplified instruction memory access (replace with actual memory interface)
                case pc_in is
                    when X"00000000" =>
                        instr_mem <= OPCODE_VADD & "00001" & "00010" & "00011" & "00000000000"; -- VADD V1, V2, V3
                    when X"00000004" =>
                        instr_mem <= OPCODE_SADD & "00001" & "00010" & "00011" & "00000000000"; -- SADD S1, S2, S3
                    when others =>
                        instr_mem <= (others => '0');
                end case;
                
                instr_out <= instr_mem;
                pc_out <= pc_reg;
                valid <= '1';
            else
                valid <= '0';
            end if;
        end if;
    end process;
end Behavioral;