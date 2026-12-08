library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Pairwise_Adder_32bit is
    Port (
        P_even : in  std_logic_vector(31 downto 0);
        P_odd  : in  std_logic_vector(31 downto 0);
        Sum_32 : out std_logic_vector(31 downto 0)
    );
end Pairwise_Adder_32bit;

architecture Behavioral of Pairwise_Adder_32bit is
    signal p : std_logic_vector(31 downto 0);
    signal g : std_logic_vector(31 downto 0);
    signal c : std_logic_vector(32 downto 0);
begin
    c(0) <= '0';

    --ripple-carry full adder gate chain across 32 bits
    gen_fa: for i in 0 to 31 generate
        p(i)      <= P_even(i) xor P_odd(i);
        g(i)      <= P_even(i) and P_odd(i);
        Sum_32(i) <= p(i) xor c(i);
        c(i+1)    <= g(i) or (p(i) and c(i));
    end generate gen_fa;
end Behavioral;
