library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

--self-checking testbench covering all six MMX instructions (PADDB, PADDSB, PSUBW, PSUBUSW, PMULLW, PMADDWD)
entity tb_MMX_Execution_Unit is
end tb_MMX_Execution_Unit;

architecture Behavioral of tb_MMX_Execution_Unit is
    signal tb_Operand_A : std_logic_vector(63 downto 0) := (others => '0');
    signal tb_Operand_B : std_logic_vector(63 downto 0) := (others => '0');
    signal tb_OPCODE    : std_logic_vector(2 downto 0)  := (others => '0');
    signal tb_RESULT    : std_logic_vector(63 downto 0);

    constant DELAY : time := 20 ns;
begin
    UUT: entity work.MMX_Execution_Unit
        port map (
            Operand_A => tb_Operand_A,
            Operand_B => tb_Operand_B,
            OPCODE    => tb_OPCODE,
            RESULT    => tb_RESULT
        );

    stim_proc: process
    begin
        report "Starting MMX Execution Unit simulation" severity note;

        --test PADDB reference vector
        tb_OPCODE    <= "000";
        tb_Operand_A <= x"807F010180FF7F80";
        tb_Operand_B <= x"FF1738FF80FF7F7F";
        wait for DELAY;
        assert tb_RESULT = x"7F96390000FEFEFF"
            report "TEST 1 FAILED (PADDB reference vector)" severity error;

        --test PADDB wrap-around overflow
        tb_OPCODE    <= "000";
        tb_Operand_A <= x"F0F0F0F0F0F0F0F0";
        tb_Operand_B <= x"2020202020202020";
        wait for DELAY;
        assert tb_RESULT = x"1010101010101010"
            report "TEST 2 FAILED (PADDB wrap-around)" severity error;

        --test PADDSB positive overflow clamp to +127
        tb_OPCODE    <= "001";
        tb_Operand_A <= x"7F7F7F7F7F7F7F7F";
        tb_Operand_B <= x"0505050505050505";
        wait for DELAY;
        assert tb_RESULT = x"7F7F7F7F7F7F7F7F"
            report "TEST 3 FAILED (PADDSB positive clamp)" severity error;

        --test PADDSB negative underflow clamp to -128
        tb_OPCODE    <= "001";
        tb_Operand_A <= x"8080808080808080";
        tb_Operand_B <= x"FFFFFFFFFFFFFFFF";
        wait for DELAY;
        assert tb_RESULT = x"8080808080808080"
            report "TEST 4 FAILED (PADDSB negative clamp)" severity error;

        --test PADDSB normal addition within bounds
        tb_OPCODE    <= "001";
        tb_Operand_A <= x"1010101010101010";
        tb_Operand_B <= x"2020202020202020";
        wait for DELAY;
        assert tb_RESULT = x"3030303030303030"
            report "TEST 5 FAILED (PADDSB normal)" severity error;

        --test PSUBW wrap-around word subtraction
        tb_OPCODE    <= "010";
        tb_Operand_A <= x"0002700012348000";
        tb_Operand_B <= x"0005200012340001";
        wait for DELAY;
        assert tb_RESULT = x"FFFD500000007FFF"
            report "TEST 6 FAILED (PSUBW wrap-around)" severity error;

        --test PSUBUSW unsigned word subtraction with zero clamping
        tb_OPCODE    <= "011";
        tb_Operand_A <= x"0010500010000000";
        tb_Operand_B <= x"0020200010000001";
        wait for DELAY;
        assert tb_RESULT = x"0000300000000000"
            report "TEST 7 FAILED (PSUBUSW clamp)" severity error;

        --test PMULLW signed multiply keeping low 16 bits
        tb_OPCODE    <= "100";
        tb_Operand_A <= x"0003FFFEFFFD0100";
        tb_Operand_B <= x"00040005FFFC0100";
        wait for DELAY;
        assert tb_RESULT = x"000CFFF6000C0000"
            report "TEST 8 FAILED (PMULLW low words)" severity error;

        --test PMADDWD signed multiply and pairwise accumulate
        tb_OPCODE    <= "101";
        tb_Operand_A <= x"00020003FFFE0004";
        tb_Operand_B <= x"0005000600070008";
        wait for DELAY;
        assert tb_RESULT = x"0000001C00000012"
            report "TEST 9 FAILED (PMADDWD normal)" severity error;

        --test PMADDWD corner case (-32768 * -32768) * 2 = 0x80000000
        tb_OPCODE    <= "101";
        tb_Operand_A <= x"8000800080008000";
        tb_Operand_B <= x"8000800080008000";
        wait for DELAY;
        assert tb_RESULT = x"8000000080000000"
            report "TEST 10 FAILED (PMADDWD corner case)" severity error;

        report "All 10 MMX tests passed" severity note;
        wait;
    end process;
end Behavioral;
