library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity MMX_Execution_Unit is
    Port (
        Operand_A : in  std_logic_vector(63 downto 0);
        Operand_B : in  std_logic_vector(63 downto 0);
        OPCODE    : in  std_logic_vector(2 downto 0);
        RESULT    : out std_logic_vector(63 downto 0)
    );
end MMX_Execution_Unit;

architecture Structural of MMX_Execution_Unit is
    signal sig_sub       : std_logic;
    signal sig_word_mode : std_logic;
    signal sig_sat_en    : std_logic;
    signal sig_mux_sel   : std_logic_vector(1 downto 0);
    signal sig_r_add     : std_logic_vector(63 downto 0);
    signal sig_r_mul     : std_logic_vector(63 downto 0);
    signal sig_r_mac     : std_logic_vector(63 downto 0);
begin
    U_DECODER: entity work.Instruction_Decoder
        port map (
            OPCODE    => OPCODE,
            SUB       => sig_sub,
            WORD_MODE => sig_word_mode,
            SAT_EN    => sig_sat_en,
            MUX_SEL   => sig_mux_sel
        );

    U_ADDSUB: entity work.AddSub_Sat_Unit
        port map (
            A         => Operand_A,
            B         => Operand_B,
            SUB       => sig_sub,
            WORD_MODE => sig_word_mode,
            SAT_EN    => sig_sat_en,
            R_ADD     => sig_r_add
        );

    U_MAC: entity work.Multiplier_MAC_Unit
        port map (
            A     => Operand_A,
            B     => Operand_B,
            R_MUL => sig_r_mul,
            R_MAC => sig_r_mac
        );

    U_MUX: entity work.Result_Mux_64
        port map (
            R_ADD   => sig_r_add,
            R_MUL   => sig_r_mul,
            R_MAC   => sig_r_mac,
            MUX_SEL => sig_mux_sel,
            RESULT  => RESULT
        );
end Structural;
