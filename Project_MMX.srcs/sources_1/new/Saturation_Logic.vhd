library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Saturation_Logic is
    Port (
        Raw_Sum    : in  std_logic_vector(63 downto 0);
        Op_A       : in  std_logic_vector(63 downto 0);
        Op_B       : in  std_logic_vector(63 downto 0);
        Cout_word  : in  std_logic_vector(3 downto 0);
        SAT_EN     : in  std_logic;
        WORD_MODE  : in  std_logic;
        Sat_Result : out std_logic_vector(63 downto 0)
    );
end Saturation_Logic;

architecture Behavioral of Saturation_Logic is
    constant POS_CLAMP : std_logic_vector(7 downto 0) := x"7F";
    constant NEG_CLAMP : std_logic_vector(7 downto 0) := x"80";

    signal ovf_pos  : std_logic_vector(7 downto 0);
    signal ovf_neg  : std_logic_vector(7 downto 0);
    signal use_pos  : std_logic_vector(7 downto 0);
    signal use_neg  : std_logic_vector(7 downto 0);
    signal use_zero : std_logic_vector(7 downto 0);
    signal use_raw  : std_logic_vector(7 downto 0);
begin
    --combinational overflow detection and 4-to-1 clamping mux per byte
    gen_bytes: for i in 0 to 7 generate
        ovf_pos(i)  <= (not Op_A(8*i+7)) and (not Op_B(8*i+7)) and Raw_Sum(8*i+7);
        ovf_neg(i)  <= Op_A(8*i+7) and Op_B(8*i+7) and (not Raw_Sum(8*i+7));
        use_pos(i)  <= SAT_EN and (not WORD_MODE) and ovf_pos(i);
        use_neg(i)  <= SAT_EN and (not WORD_MODE) and ovf_neg(i);
        use_zero(i) <= SAT_EN and WORD_MODE and (not Cout_word(i/2));
        use_raw(i)  <= (not use_pos(i)) and (not use_neg(i)) and (not use_zero(i));

        gen_bits: for b in 0 to 7 generate
            Sat_Result(8*i+b) <= (Raw_Sum(8*i+b) and use_raw(i)) or
                                 (POS_CLAMP(b) and use_pos(i)) or
                                 (NEG_CLAMP(b) and use_neg(i));
        end generate gen_bits;
    end generate gen_bytes;
end Behavioral;
