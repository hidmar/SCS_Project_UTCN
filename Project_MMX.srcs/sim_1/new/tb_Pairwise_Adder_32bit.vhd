library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

--self-checking testbench for 32-bit pairwise adder
entity tb_Pairwise_Adder_32bit is
end tb_Pairwise_Adder_32bit;

architecture Behavioral of tb_Pairwise_Adder_32bit is
    signal tb_P_even : std_logic_vector(31 downto 0) := (others => '0');
    signal tb_P_odd  : std_logic_vector(31 downto 0) := (others => '0');
    signal tb_Sum_32 : std_logic_vector(31 downto 0);

    constant DELAY : time := 20 ns;
begin
    UUT: entity work.Pairwise_Adder_32bit
        port map (
            P_even => tb_P_even,
            P_odd  => tb_P_odd,
            Sum_32 => tb_Sum_32
        );

    stim_proc: process
    begin
        --test 100 + 250 = 350
        tb_P_even <= x"00000064";
        tb_P_odd  <= x"000000FA";
        wait for DELAY;
        assert tb_Sum_32 = x"0000015E"
            report "TEST 1 FAILED (100 + 250)" severity error;

        --test 70 + (-19) = 51
        tb_P_even <= x"00000046";
        tb_P_odd  <= x"FFFFFFED";
        wait for DELAY;
        assert tb_Sum_32 = x"00000033"
            report "TEST 2 FAILED (70 + (-19))" severity error;

        --test 0x40000000 + 0x40000000 = 0x80000000 (PMADDWD wrap-around)
        tb_P_even <= x"40000000";
        tb_P_odd  <= x"40000000";
        wait for DELAY;
        assert tb_Sum_32 = x"80000000"
            report "TEST 3 FAILED (0x40000000 + 0x40000000)" severity error;

        report "tb_Pairwise_Adder_32bit passed" severity note;
        wait;
    end process;
end Behavioral;
