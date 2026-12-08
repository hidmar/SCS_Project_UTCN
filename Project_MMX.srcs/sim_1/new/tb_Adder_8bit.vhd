library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

--self-checking testbench for 8-bit adder slice
entity tb_Adder_8bit is
end tb_Adder_8bit;

architecture Behavioral of tb_Adder_8bit is
    signal tb_A    : std_logic_vector(7 downto 0) := (others => '0');
    signal tb_B    : std_logic_vector(7 downto 0) := (others => '0');
    signal tb_Cin  : std_logic := '0';
    signal tb_Sum  : std_logic_vector(7 downto 0);
    signal tb_Cout : std_logic;

    constant DELAY : time := 20 ns;
begin
    UUT: entity work.Adder_8bit
        port map (
            A    => tb_A,
            B    => tb_B,
            Cin  => tb_Cin,
            Sum  => tb_Sum,
            Cout => tb_Cout
        );

    stim_proc: process
    begin
        --test 70 + 50 + 0 = 120, cout = 0
        tb_A   <= x"46";
        tb_B   <= x"32";
        tb_Cin <= '0';
        wait for DELAY;
        assert (tb_Sum = x"78" and tb_Cout = '0')
            report "TEST 1 FAILED (70 + 50 + 0)" severity error;

        --test 70 + 50 + 1 = 121, cout = 0
        tb_A   <= x"46";
        tb_B   <= x"32";
        tb_Cin <= '1';
        wait for DELAY;
        assert (tb_Sum = x"79" and tb_Cout = '0')
            report "TEST 2 FAILED (70 + 50 + 1)" severity error;

        --test 200 + 100 + 0 = 44 with carry out
        tb_A   <= x"C8";
        tb_B   <= x"64";
        tb_Cin <= '0';
        wait for DELAY;
        assert (tb_Sum = x"2C" and tb_Cout = '1')
            report "TEST 3 FAILED (200 + 100 carry out)" severity error;

        --test 70 + (-19) via two's complement (70 + ~19 + 1 = 51)
        tb_A   <= x"46";
        tb_B   <= x"EC";
        tb_Cin <= '1';
        wait for DELAY;
        assert (tb_Sum = x"33" and tb_Cout = '1')
            report "TEST 4 FAILED (70 - 19 = 51)" severity error;

        report "tb_Adder_8bit passed" severity note;
        wait;
    end process;
end Behavioral;
