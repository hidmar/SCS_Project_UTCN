library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

--self-checking testbench for 64-bit partitioned add/sub and saturation unit
entity tb_AddSub_Sat_Unit is
end tb_AddSub_Sat_Unit;

architecture Behavioral of tb_AddSub_Sat_Unit is
    signal tb_A         : std_logic_vector(63 downto 0) := (others => '0');
    signal tb_B         : std_logic_vector(63 downto 0) := (others => '0');
    signal tb_SUB       : std_logic := '0';
    signal tb_WORD_MODE : std_logic := '0';
    signal tb_SAT_EN    : std_logic := '0';
    signal tb_R_ADD     : std_logic_vector(63 downto 0);

    constant DELAY : time := 20 ns;
begin
    UUT: entity work.AddSub_Sat_Unit
        port map (
            A         => tb_A,
            B         => tb_B,
            SUB       => tb_SUB,
            WORD_MODE => tb_WORD_MODE,
            SAT_EN    => tb_SAT_EN,
            R_ADD     => tb_R_ADD
        );

    stim_proc: process
    begin
        --test PADDB wrap-around: 200 + 100 = 44 (0x2C) per byte
        tb_SUB       <= '0';
        tb_WORD_MODE <= '0';
        tb_SAT_EN    <= '0';
        tb_A         <= x"C8C8C8C8C8C8C8C8";
        tb_B         <= x"6464646464646464";
        wait for DELAY;
        assert tb_R_ADD = x"2C2C2C2C2C2C2C2C"
            report "TEST 1 FAILED (PADDB)" severity error;

        --test PADDSB mixed: 100+50->127, -100+(-50)->-128, 70+(-19)=51
        tb_SUB       <= '0';
        tb_WORD_MODE <= '0';
        tb_SAT_EN    <= '1';
        tb_A         <= x"64649C9C46464646";
        tb_B         <= x"3232CECEEDEDEDED";
        wait for DELAY;
        assert tb_R_ADD = x"7F7F808033333333"
            report "TEST 2 FAILED (PADDSB mixed lanes)" severity error;

        --test PSUBW wrap-around: 10-25=-15, 1000-400=600, 50-50=0, 0-1=-1
        tb_SUB       <= '1';
        tb_WORD_MODE <= '1';
        tb_SAT_EN    <= '0';
        tb_A         <= x"000A03E800320000";
        tb_B         <= x"0019019000320001";
        wait for DELAY;
        assert tb_R_ADD = x"FFF102580000FFFF"
            report "TEST 3 FAILED (PSUBW)" severity error;

        --test PSUBUSW unsigned saturation: negative lanes clamp to 0000
        tb_SUB       <= '1';
        tb_WORD_MODE <= '1';
        tb_SAT_EN    <= '1';
        tb_A         <= x"000A03E800320000";
        tb_B         <= x"0019019000320001";
        wait for DELAY;
        assert tb_R_ADD = x"0000025800000000"
            report "TEST 4 FAILED (PSUBUSW)" severity error;

        report "tb_AddSub_Sat_Unit passed" severity note;
        wait;
    end process;
end Behavioral;
