library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

--self-checking testbench for 64-bit 3-to-1 output multiplexer
entity tb_Result_Mux_64 is
end tb_Result_Mux_64;

architecture Behavioral of tb_Result_Mux_64 is
    signal tb_R_ADD   : std_logic_vector(63 downto 0) := x"1111111111111111";
    signal tb_R_MUL   : std_logic_vector(63 downto 0) := x"2222222222222222";
    signal tb_R_MAC   : std_logic_vector(63 downto 0) := x"3333333333333333";
    signal tb_MUX_SEL : std_logic_vector(1 downto 0)  := "00";
    signal tb_RESULT  : std_logic_vector(63 downto 0);

    constant DELAY : time := 20 ns;
begin
    UUT: entity work.Result_Mux_64
        port map (
            R_ADD   => tb_R_ADD,
            R_MUL   => tb_R_MUL,
            R_MAC   => tb_R_MAC,
            MUX_SEL => tb_MUX_SEL,
            RESULT  => tb_RESULT
        );

    stim_proc: process
    begin
        --test MUX_SEL = 00 selects R_ADD
        tb_MUX_SEL <= "00";
        wait for DELAY;
        assert tb_RESULT = x"1111111111111111"
            report "TEST 1 FAILED (MUX_SEL 00)" severity error;

        --test MUX_SEL = 01 selects R_MUL
        tb_MUX_SEL <= "01";
        wait for DELAY;
        assert tb_RESULT = x"2222222222222222"
            report "TEST 2 FAILED (MUX_SEL 01)" severity error;

        --test MUX_SEL = 10 selects R_MAC
        tb_MUX_SEL <= "10";
        wait for DELAY;
        assert tb_RESULT = x"3333333333333333"
            report "TEST 3 FAILED (MUX_SEL 10)" severity error;

        --test MUX_SEL = 11 outputs zero
        tb_MUX_SEL <= "11";
        wait for DELAY;
        assert tb_RESULT = x"0000000000000000"
            report "TEST 4 FAILED (MUX_SEL 11)" severity error;

        report "tb_Result_Mux_64 passed" severity note;
        wait;
    end process;
end Behavioral;
