library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

--self-checking testbench for 16x16 signed multiplier
entity tb_Multiplier_16x16_Signed is
end tb_Multiplier_16x16_Signed;

architecture Behavioral of tb_Multiplier_16x16_Signed is
    signal tb_A    : std_logic_vector(15 downto 0) := (others => '0');
    signal tb_B    : std_logic_vector(15 downto 0) := (others => '0');
    signal tb_Prod : std_logic_vector(31 downto 0);

    constant DELAY : time := 20 ns;
begin
    UUT: entity work.Multiplier_16x16_Signed
        port map (
            A    => tb_A,
            B    => tb_B,
            Prod => tb_Prod
        );

    stim_proc: process
    begin
        --test 12 * 5 = 60
        tb_A <= x"000C";
        tb_B <= x"0005";
        wait for DELAY;
        assert tb_Prod = x"0000003C"
            report "TEST 1 FAILED (12 * 5)" severity error;

        --test -12 * 5 = -60
        tb_A <= x"FFF4";
        tb_B <= x"0005";
        wait for DELAY;
        assert tb_Prod = x"FFFFFFC4"
            report "TEST 2 FAILED (-12 * 5)" severity error;

        --test -10 * -7 = 70
        tb_A <= x"FFF6";
        tb_B <= x"FFF9";
        wait for DELAY;
        assert tb_Prod = x"00000046"
            report "TEST 3 FAILED (-10 * -7)" severity error;

        --test -32768 * -32768 = +1073741824 (0x40000000)
        tb_A <= x"8000";
        tb_B <= x"8000";
        wait for DELAY;
        assert tb_Prod = x"40000000"
            report "TEST 4 FAILED (-32768 * -32768)" severity error;

        report "tb_Multiplier_16x16_Signed passed" severity note;
        wait;
    end process;
end Behavioral;
