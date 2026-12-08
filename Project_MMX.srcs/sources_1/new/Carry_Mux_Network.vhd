library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Carry_Mux_Network is
    Port (
        Cout_even : in  std_logic_vector(3 downto 0);
        SUB       : in  std_logic;
        WORD_MODE : in  std_logic;
        Cin_odd   : out std_logic_vector(3 downto 0)
    );
end Carry_Mux_Network;

architecture Behavioral of Carry_Mux_Network is
begin
    --gate multiplexer selects Cout_even in 16-bit mode or SUB in 8-bit mode
    gen_mux: for j in 0 to 3 generate
        Cin_odd(j) <= (WORD_MODE and Cout_even(j)) or ((not WORD_MODE) and SUB);
    end generate gen_mux;
end Behavioral;
