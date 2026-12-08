library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Adder_8bit is
    Port (
        A    : in  std_logic_vector(7 downto 0);
        B    : in  std_logic_vector(7 downto 0);
        Cin  : in  std_logic;
        Sum  : out std_logic_vector(7 downto 0);
        Cout : out std_logic
    );
end Adder_8bit;

architecture Behavioral of Adder_8bit is
    signal p : std_logic_vector(7 downto 0);
    signal g : std_logic_vector(7 downto 0);
    signal c : std_logic_vector(8 downto 0);
begin
    c(0) <= Cin;

    --ripple-carry full adder gate chain across 8 bits
    gen_fa: for i in 0 to 7 generate
        p(i)   <= A(i) xor B(i);
        g(i)   <= A(i) and B(i);
        Sum(i) <= p(i) xor c(i);
        c(i+1) <= g(i) or (p(i) and c(i));
    end generate gen_fa;

    Cout <= c(8);
end Behavioral;
