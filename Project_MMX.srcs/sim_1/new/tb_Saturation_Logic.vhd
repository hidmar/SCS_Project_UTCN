library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

--self-checking testbench for saturation clamping logic
entity tb_Saturation_Logic is
end tb_Saturation_Logic;

architecture Behavioral of tb_Saturation_Logic is
    signal tb_Raw_Sum    : std_logic_vector(63 downto 0) := (others => '0');
    signal tb_Op_A       : std_logic_vector(63 downto 0) := (others => '0');
    signal tb_Op_B       : std_logic_vector(63 downto 0) := (others => '0');
    signal tb_Cout_word  : std_logic_vector(3 downto 0)  := (others => '0');
    signal tb_SAT_EN     : std_logic := '0';
    signal tb_WORD_MODE  : std_logic := '0';
    signal tb_Sat_Result : std_logic_vector(63 downto 0);

    constant DELAY : time := 20 ns;
begin
    UUT: entity work.Saturation_Logic
        port map (
            Raw_Sum    => tb_Raw_Sum,
            Op_A       => tb_Op_A,
            Op_B       => tb_Op_B,
            Cout_word  => tb_Cout_word,
            SAT_EN     => tb_SAT_EN,
            WORD_MODE  => tb_WORD_MODE,
            Sat_Result => tb_Sat_Result
        );

    stim_proc: process
    begin
        --test wrap-around bypass when SAT_EN = 0
        tb_SAT_EN    <= '0';
        tb_WORD_MODE <= '0';
        tb_Raw_Sum   <= x"123456789ABCDEF0";
        tb_Op_A      <= x"7F7F7F7F7F7F7F7F";
        tb_Op_B      <= x"0505050505050505";
        tb_Cout_word <= "0000";
        wait for DELAY;
        assert tb_Sat_Result = x"123456789ABCDEF0"
            report "TEST 1 FAILED (wrap-around bypass)" severity error;

        --test PADDSB positive overflow clamp (100 + 50 -> +127)
        tb_SAT_EN    <= '1';
        tb_WORD_MODE <= '0';
        tb_Op_A      <= x"6464646464646464";
        tb_Op_B      <= x"3232323232323232";
        tb_Raw_Sum   <= x"9696969696969696";
        tb_Cout_word <= "0000";
        wait for DELAY;
        assert tb_Sat_Result = x"7F7F7F7F7F7F7F7F"
            report "TEST 2 FAILED (PADDSB positive overflow)" severity error;

        --test PADDSB negative underflow clamp (-100 + -50 -> -128)
        tb_SAT_EN    <= '1';
        tb_WORD_MODE <= '0';
        tb_Op_A      <= x"9C9C9C9C9C9C9C9C";
        tb_Op_B      <= x"CECECECECECECECE";
        tb_Raw_Sum   <= x"6A6A6A6A6A6A6A6A";
        tb_Cout_word <= "0000";
        wait for DELAY;
        assert tb_Sat_Result = x"8080808080808080"
            report "TEST 3 FAILED (PADDSB negative underflow)" severity error;

        --test PSUBUSW borrow clamp where Cout_word = 0 clamps word to 0000
        tb_SAT_EN    <= '1';
        tb_WORD_MODE <= '1';
        tb_Raw_Sum   <= x"FFF030000000FFFF";
        tb_Op_A      <= (others => '0');
        tb_Op_B      <= (others => '0');
        tb_Cout_word <= "0110";
        wait for DELAY;
        assert tb_Sat_Result = x"0000300000000000"
            report "TEST 4 FAILED (PSUBUSW borrow clamp)" severity error;

        report "tb_Saturation_Logic passed" severity note;
        wait;
    end process;
end Behavioral;
