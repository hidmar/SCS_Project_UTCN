library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Result_Mux_64 is
    Port (
        R_ADD   : in  std_logic_vector(63 downto 0);
        R_MUL   : in  std_logic_vector(63 downto 0);
        R_MAC   : in  std_logic_vector(63 downto 0);
        MUX_SEL : in  std_logic_vector(1 downto 0);
        RESULT  : out std_logic_vector(63 downto 0)
    );
end Result_Mux_64;

architecture Behavioral of Result_Mux_64 is
    signal sel_add : std_logic;
    signal sel_mul : std_logic;
    signal sel_mac : std_logic;
begin
    sel_add <= (not MUX_SEL(1)) and (not MUX_SEL(0));
    sel_mul <= (not MUX_SEL(1)) and MUX_SEL(0);
    sel_mac <= MUX_SEL(1) and (not MUX_SEL(0));

    --bitwise 3-to-1 AND-OR multiplexer
    gen_mux: for k in 0 to 63 generate
        RESULT(k) <= (R_ADD(k) and sel_add) or (R_MUL(k) and sel_mul) or (R_MAC(k) and sel_mac);
    end generate gen_mux;
end Behavioral;
