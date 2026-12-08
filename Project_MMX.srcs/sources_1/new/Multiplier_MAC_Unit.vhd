library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Multiplier_MAC_Unit is
    Port (
        A     : in  std_logic_vector(63 downto 0);
        B     : in  std_logic_vector(63 downto 0);
        R_MUL : out std_logic_vector(63 downto 0);
        R_MAC : out std_logic_vector(63 downto 0)
    );
end Multiplier_MAC_Unit;

architecture Structural of Multiplier_MAC_Unit is
    signal p0 : std_logic_vector(31 downto 0);
    signal p1 : std_logic_vector(31 downto 0);
    signal p2 : std_logic_vector(31 downto 0);
    signal p3 : std_logic_vector(31 downto 0);
begin
    MULT0: entity work.Multiplier_16x16_Signed
        port map (
            A    => A(15 downto 0),
            B    => B(15 downto 0),
            Prod => p0
        );

    MULT1: entity work.Multiplier_16x16_Signed
        port map (
            A    => A(31 downto 16),
            B    => B(31 downto 16),
            Prod => p1
        );

    MULT2: entity work.Multiplier_16x16_Signed
        port map (
            A    => A(47 downto 32),
            B    => B(47 downto 32),
            Prod => p2
        );

    MULT3: entity work.Multiplier_16x16_Signed
        port map (
            A    => A(63 downto 48),
            B    => B(63 downto 48),
            Prod => p3
        );

    --pack lower 16 bits of each product for PMULLW
    R_MUL <= p3(15 downto 0) & p2(15 downto 0) & p1(15 downto 0) & p0(15 downto 0);

    --sum adjacent 32-bit products for PMADDWD
    ADD_LOW: entity work.Pairwise_Adder_32bit
        port map (
            P_even => p0,
            P_odd  => p1,
            Sum_32 => R_MAC(31 downto 0)
        );

    ADD_HIGH: entity work.Pairwise_Adder_32bit
        port map (
            P_even => p2,
            P_odd  => p3,
            Sum_32 => R_MAC(63 downto 32)
        );
end Structural;
