library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Instruction_Decoder is
    Port (
        OPCODE    : in  std_logic_vector(2 downto 0);
        SUB       : out std_logic;
        WORD_MODE : out std_logic;
        SAT_EN    : out std_logic;
        MUX_SEL   : out std_logic_vector(1 downto 0)
    );
end Instruction_Decoder;

architecture Behavioral of Instruction_Decoder is
begin
    --minimized combinational boolean equations from opcode truth table
    SUB        <= (not OPCODE(2)) and OPCODE(1);
    WORD_MODE  <= (not OPCODE(2)) and OPCODE(1);
    SAT_EN     <= (not OPCODE(2)) and OPCODE(0);
    MUX_SEL(0) <= OPCODE(2) and (not OPCODE(1)) and (not OPCODE(0));
    MUX_SEL(1) <= OPCODE(2) and (not OPCODE(1)) and OPCODE(0);
end Behavioral;
