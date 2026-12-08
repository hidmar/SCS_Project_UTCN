library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Multiplier_16x16_Signed is
    Port (
        A    : in  std_logic_vector(15 downto 0);
        B    : in  std_logic_vector(15 downto 0);
        Prod : out std_logic_vector(31 downto 0)
    );
end Multiplier_16x16_Signed;

architecture Behavioral of Multiplier_16x16_Signed is
begin
    --signed 16x16 multiplication producing 32-bit product
    Prod <= std_logic_vector(signed(A) * signed(B));
end Behavioral;
