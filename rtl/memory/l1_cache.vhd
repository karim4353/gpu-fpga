library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library work;
use work.memory_pkg.ALL;

entity l1_cache is
    Generic (
        CACHE_SIZE     : integer := 16384; -- Cache size in bytes (16 KB)
        LINE_SIZE      : integer := 64;    -- Cache line size in bytes
        ASSOC_WAYS     : integer := 4;     -- 4-way set associative
        ADDR_WIDTH     : integer := 32;    -- Address width
        DATA_WIDTH     : integer := 128    -- Data width
    );
    Port (
        clk            : in  STD_LOGIC;
        rst            : in  STD_LOGIC;
        read_en        : in  STD_LOGIC;                     -- Read enable
        write_en       : in  STD_LOGIC;                     -- Write enable
        addr           : in  STD_LOGIC_VECTOR(ADDR_WIDTH-1 downto 0); -- Memory address
        write_data     : in  STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0); -- Write data
        read_data      : out STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0); -- Read data
        hit            : out STD_LOGIC;                      -- Cache hit signal
        valid_out      : out STD_LOGIC                      -- Valid output signal
    );
end l1_cache;

architecture Behavioral of l1_cache is
    constant NUM_LINES : integer := CACHE_SIZE / LINE_SIZE;
    constant INDEX_WIDTH : integer := log2(NUM_LINES / ASSOC_WAYS);
    constant TAG_WIDTH : integer := ADDR_WIDTH - INDEX_WIDTH - log2(LINE_SIZE);
    
    type cache_line_t is record
        valid : STD_LOGIC;
        tag   : STD_LOGIC_VECTOR(TAG_WIDTH-1 downto 0);
        data  : STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
    end record;
    
    type cache_array_t is array (0 to NUM_LINES-1) of cache_line_t;
    signal cache : cache_array_t;
begin
    process(clk)
        variable index : integer;
        variable tag   : STD_LOGIC_VECTOR(TAG_WIDTH-1 downto 0);
    begin
        if rising_edge(clk) then
            if rst = '1' then
                cache <= (others => (valid => '0', tag => (others => '0'), data => (others => '0')));
                read_data <= (others => '0');
                hit <= '0';
                valid_out <= '0';
            else
                index := TO_INTEGER(UNSIGNED(addr(INDEX_WIDTH + log2(LINE_SIZE)-1 downto log2(LINE_SIZE))));
                tag := addr(ADDR_WIDTH-1 downto INDEX_WIDTH + log2(LINE_SIZE));
                
                if read_en = '1' then
                    -- Check for cache hit
                    for i in 0 to ASSOC_WAYS-1 loop
                        if cache(index * ASSOC_WAYS + i).valid = '1' and cache(index * ASSOC_WAYS + i).tag = tag then
                            read_data <= cache(index * ASSOC_WAYS + i).data;
                            hit <= '1';
                            valid_out <= '1';
                            exit;
                        else
                            hit <= '0';
                            valid_out <= '0';
                        end if;
                    end loop;
                elsif write_en = '1' then
                    -- Write to cache (simplified write-back policy)
                    for i in 0 to ASSOC_WAYS-1 loop
                        if cache(index * ASSOC_WAYS + i).valid = '0' then
                            cache(index * ASSOC_WAYS + i).valid <= '1';
                            cache(index * ASSOC_WAYS + i).tag <= tag;
                            cache(index * ASSOC_WAYS + i).data <= write_data;
                            valid_out <= '1';
                            hit <= '1';
                            exit;
                        end if;
                    end loop;
                else
                    valid_out <= '0';
                    hit <= '0';
                end if;
            end if;
        end if;
    end process;
    
    -- Helper function for log2
    function log2(n : integer) return integer is
        variable i : integer := 0;
    begin
        while (2**i < n) loop
            i := i + 1;
        end loop;
        return i;
    end function;
end Behavioral;