library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

--self-checking testbench for opcode instruction decoder
entity tb_Instruction_Decoder is
end tb_Instruction_Decoder;

architecture Behavioral of tb_Instruction_Decoder is
    signal tb_OPCODE    : std_logic_vector(2 downto 0) := (others => '0');
    signal tb_SUB       : std_logic;
    signal tb_WORD_MODE : std_logic;
    signal tb_SAT_EN    : std_logic;
    signal tb_MUX_SEL   : std_logic_vector(1 downto 0);

    constant DELAY : time := 20 ns;
begin
    UUT: entity work.Instruction_Decoder
        port map (
            OPCODE    => tb_OPCODE,
            SUB       => tb_SUB,
            WORD_MODE => tb_WORD_MODE,
            SAT_EN    => tb_SAT_EN,
            MUX_SEL   => tb_MUX_SEL
        );

    stim_proc: process
    begin
        --test 000 = PADDB
        tb_OPCODE <= "000";
        wait for DELAY;
        assert (tb_SUB = '0' and tb_WORD_MODE = '0' and tb_SAT_EN = '0' and tb_MUX_SEL = "00")
            report "TEST 1 FAILED (000 PADDB)" severity error;

        --test 001 = PADDSB
        tb_OPCODE <= "001";
        wait for DELAY;
        assert (tb_SUB = '0' and tb_WORD_MODE = '0' and tb_SAT_EN = '1' and tb_MUX_SEL = "00")
            report "TEST 2 FAILED (001 PADDSB)" severity error;

        --test 010 = PSUBW
        tb_OPCODE <= "010";
        wait for DELAY;
        assert (tb_SUB = '1' and tb_WORD_MODE = '1' and tb_SAT_EN = '0' and tb_MUX_SEL = "00")
            report "TEST 3 FAILED (010 PSUBW)" severity error;

        --test 011 = PSUBUSW
        tb_OPCODE <= "011";
        wait for DELAY;
        assert (tb_SUB = '1' and tb_WORD_MODE = '1' and tb_SAT_EN = '1' and tb_MUX_SEL = "00")
            report "TEST 4 FAILED (011 PSUBUSW)" severity error;

        --test 100 = PMULLW
        tb_OPCODE <= "100";
        wait for DELAY;
        assert (tb_SUB = '0' and tb_WORD_MODE = '0' and tb_SAT_EN = '0' and tb_MUX_SEL = "01")
            report "TEST 5 FAILED (100 PMULLW)" severity error;

        --test 101 = PMADDWD
        tb_OPCODE <= "101";
        wait for DELAY;
        assert (tb_SUB = '0' and tb_WORD_MODE = '0' and tb_SAT_EN = '0' and tb_MUX_SEL = "10")
            report "TEST 6 FAILED (101 PMADDWD)" severity error;

        --test 111 = unused opcode defaults to 0
        tb_OPCODE <= "111";
        wait for DELAY;
        assert (tb_SUB = '0' and tb_WORD_MODE = '0' and tb_SAT_EN = '0' and tb_MUX_SEL = "00")
            report "TEST 7 FAILED (111 default)" severity error;

        report "tb_Instruction_Decoder passed" severity note;
        wait;
    end process;
end Behavioral;
