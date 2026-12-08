library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity AddSub_Sat_Unit is
    Port (
        A         : in  std_logic_vector(63 downto 0);
        B         : in  std_logic_vector(63 downto 0);
        SUB       : in  std_logic;
        WORD_MODE : in  std_logic;
        SAT_EN    : in  std_logic;
        R_ADD     : out std_logic_vector(63 downto 0)
    );
end AddSub_Sat_Unit;

architecture Structural of AddSub_Sat_Unit is
    signal B_eff       : std_logic_vector(63 downto 0);
    signal raw_sum     : std_logic_vector(63 downto 0);
    signal cin_slices  : std_logic_vector(7 downto 0);
    signal cout_slices : std_logic_vector(7 downto 0);
    signal cout_even   : std_logic_vector(3 downto 0);
    signal cin_odd     : std_logic_vector(3 downto 0);
    signal cout_word   : std_logic_vector(3 downto 0);
begin
    --invert B bits for two's complement subtraction
    gen_xor: for k in 0 to 63 generate
        B_eff(k) <= B(k) xor SUB;
    end generate gen_xor;

    cout_even(0) <= cout_slices(0);
    cout_even(1) <= cout_slices(2);
    cout_even(2) <= cout_slices(4);
    cout_even(3) <= cout_slices(6);

    cout_word(0) <= cout_slices(1);
    cout_word(1) <= cout_slices(3);
    cout_word(2) <= cout_slices(5);
    cout_word(3) <= cout_slices(7);

    U_CARRY_MUX: entity work.Carry_Mux_Network
        port map (
            Cout_even => cout_even,
            SUB       => SUB,
            WORD_MODE => WORD_MODE,
            Cin_odd   => cin_odd
        );

    gen_adders: for i in 0 to 7 generate
        cin_slices(i) <= SUB when (i mod 2 = 0) else cin_odd(i/2);

        U_ADD_SLICE: entity work.Adder_8bit
            port map (
                A    => A(8*i+7 downto 8*i),
                B    => B_eff(8*i+7 downto 8*i),
                Cin  => cin_slices(i),
                Sum  => raw_sum(8*i+7 downto 8*i),
                Cout => cout_slices(i)
            );
    end generate gen_adders;

    U_SAT: entity work.Saturation_Logic
        port map (
            Raw_Sum    => raw_sum,
            Op_A       => A,
            Op_B       => B,
            Cout_word  => cout_word,
            SAT_EN     => SAT_EN,
            WORD_MODE  => WORD_MODE,
            Sat_Result => R_ADD
        );
end Structural;
