library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

--self-checking testbench for carry multiplexer network
entity tb_Carry_Mux_Network is
end tb_Carry_Mux_Network;

architecture Behavioral of tb_Carry_Mux_Network is
    signal tb_Cout_even : std_logic_vector(3 downto 0) := (others => '0');
    signal tb_SUB       : std_logic := '0';
    signal tb_WORD_MODE : std_logic := '0';
    signal tb_Cin_odd   : std_logic_vector(3 downto 0);

    constant DELAY : time := 20 ns;
begin
    UUT: entity work.Carry_Mux_Network
        port map (
            Cout_even => tb_Cout_even,
            SUB       => tb_SUB,
            WORD_MODE => tb_WORD_MODE,
            Cin_odd   => tb_Cin_odd
        );

    stim_proc: process
    begin
        --test 8-bit add mode isolates odd slices with SUB = 0
        tb_Cout_even <= "1010";
        tb_SUB       <= '0';
        tb_WORD_MODE <= '0';
        wait for DELAY;
        assert tb_Cin_odd = "0000"
            report "TEST 1 FAILED (8-bit add mode)" severity error;

        --test 8-bit subtract mode feeds SUB = 1 to odd slices
        tb_Cout_even <= "1010";
        tb_SUB       <= '1';
        tb_WORD_MODE <= '0';
        wait for DELAY;
        assert tb_Cin_odd = "1111"
            report "TEST 2 FAILED (8-bit sub mode)" severity error;

        --test 16-bit add mode bridges even carry-outs to odd slices
        tb_Cout_even <= "1010";
        tb_SUB       <= '0';
        tb_WORD_MODE <= '1';
        wait for DELAY;
        assert tb_Cin_odd = "1010"
            report "TEST 3 FAILED (16-bit add mode)" severity error;

        --test 16-bit subtract mode bridges even carry-outs regardless of SUB
        tb_Cout_even <= "0110";
        tb_SUB       <= '1';
        tb_WORD_MODE <= '1';
        wait for DELAY;
        assert tb_Cin_odd = "0110"
            report "TEST 4 FAILED (16-bit sub mode)" severity error;

        report "tb_Carry_Mux_Network passed" severity note;
        wait;
    end process;
end Behavioral;
