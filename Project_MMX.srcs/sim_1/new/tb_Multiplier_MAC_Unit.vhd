library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

--self-checking testbench for 4x16 multiplier and 2x32 MAC subsystem
entity tb_Multiplier_MAC_Unit is
end tb_Multiplier_MAC_Unit;

architecture Behavioral of tb_Multiplier_MAC_Unit is
    signal tb_A     : std_logic_vector(63 downto 0) := (others => '0');
    signal tb_B     : std_logic_vector(63 downto 0) := (others => '0');
    signal tb_R_MUL : std_logic_vector(63 downto 0);
    signal tb_R_MAC : std_logic_vector(63 downto 0);

    constant DELAY : time := 20 ns;
begin
    UUT: entity work.Multiplier_MAC_Unit
        port map (
            A     => tb_A,
            B     => tb_B,
            R_MUL => tb_R_MUL,
            R_MAC => tb_R_MAC
        );

    stim_proc: process
    begin
        --test mixed signs: (3*2, 4*-5, -2*6, 5*10) -> products 6, -20, -12, 50
        tb_A <= x"00030004FFFE0005";
        tb_B <= x"0002FFFB0006000A";
        wait for DELAY;
        assert (tb_R_MUL = x"0006FFECFFF40032" and tb_R_MAC = x"FFFFFFF200000026")
            report "TEST 1 FAILED (mixed signed MAC)" severity error;

        --test overflow truncation and (-32768 * -32768)*2 corner case
        tb_A <= x"8000800001000100";
        tb_B <= x"8000800001000002";
        wait for DELAY;
        assert (tb_R_MUL = x"0000000000000200" and tb_R_MAC = x"8000000000010200")
            report "TEST 2 FAILED (truncation and corner case)" severity error;

        report "tb_Multiplier_MAC_Unit passed" severity note;
        wait;
    end process;
end Behavioral;
