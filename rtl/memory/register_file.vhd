library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.memory_pkg.ALL;

entity register_file is
    Generic (
        REG_ADDR_WIDTH : integer := 5;   -- Register address width
        DATA_WIDTH     : integer := 128; -- Vector register width
        NUM_REGISTERS  : integer := 32;  -- Number of vector registers
        NUM_SCALAR_REG : integer := 16   -- Number of scalar registers
    );
    Port (
        clk            : in  STD_LOGIC;
        rst            : in  STD_LOGIC;
        write_en       : in  STD_LOGIC;                     -- Write enable
        write_addr     : in  STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0); -- Write address
        write_data     : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);     -- Write data
        read_addr1     : in  STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0); -- Read address 1
        read_addr2     : in  STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0); -- Read address 2
        read_data1     : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);     -- Read data 1
        read_data2     : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);     -- Read data 2
        scalar_read_addr : in  STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0); -- Scalar read address
        scalar_write_addr : in  STD_LOGIC_VECTOR(REG_ADDR_WIDTH-1 downto 0); -- Scalar write address
        scalar_write_en : in  STD_LOGIC;                     -- Scalar write enable
        scalar_write_data : in  STD_LOGIC_VECTOR(31 downto 0); -- Scalar write data
        scalar_read_data : out STD_LOGIC_VECTOR(31 downto 0) -- Scalar read data
    );
end register_file;

architecture Behavioral of register_file is
    type reg_array_t is array (0 to NUM_REGISTERS-1) of STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
    type scalar_reg_array_t is array (0 to NUM_SCALAR_REG-1) of STD_LOGIC_VECTOR(31 downto 0);
    signal vector_regs : reg_array_t;
    signal scalar_regs : scalar_reg_array_t;
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                vector_regs <= (others => (others => '0'));
                scalar_regs <= (others => (others => '0'));
                read_data1 <= (others => '0');
                read_data2 <= (others => '0');
                scalar_read_data <= (others => '0');
            else
                -- Write to vector registers
                if write_en = '1' and TO_INTEGER(UNSIGNED(write_addr)) < NUM_REGISTERS then
                    vector_regs(TO_INTEGER(UNSIGNED(write_addr))) <= write_data;
                end if;
                
                -- Write to scalar registers
                if scalar_write_en = '1' and TO_INTEGER(UNSIGNED(scalar_write_addr)) < NUM_SCALAR_REG then
                    scalar_regs(TO_INTEGER(UNSIGNED(scalar_write_addr))) <= scalar_write_data;
                end if;
                
                -- Read from vector registers
                if TO_INTEGER(UNSIGNED(read_addr1)) < NUM_REGISTERS then
                    read_data1 <= vector_regs(TO_INTEGER(UNSIGNED(read_addr1)));
                else
                    read_data1 <= (others => '0');
                end if;
                
                if TO_INTEGER(UNSIGNED(read_addr2)) < NUM_REGISTERS then
                    read_data2 <= vector_regs(TO_INTEGER(UNSIGNED(read_addr2)));
                else
                    read_data2 <= (others => '0');
                end if;
                
                -- Read from scalar registers
                if TO_INTEGER(UNSIGNED(scalar_read_addr)) < NUM_SCALAR_REG then
                    scalar_read_data <= scalar_regs(TO_INTEGER(UNSIGNED(scalar_read_addr)));
                else
                    scalar_read_data <= (others => '0');
                end if;
            end if;
        end if;
    end process;
end Behavioral;