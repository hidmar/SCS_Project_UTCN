library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Multiplier_16x16_Signed is
    Port (
        A    : in  std_logic_vector(15 downto 0);
        B    : in  std_logic_vector(15 downto 0);
        Prod : out std_logic_vector(31 downto 0)
    );
end Multiplier_16x16_Signed;

architecture Behavioral of Multiplier_16x16_Signed is
begin
    --baugh-wooley 16x16 signed multiplier built from logic gates
    process(A, B)
        type pp_matrix is array (0 to 15) of std_logic_vector(15 downto 0);
        variable pp      : pp_matrix;
        variable acc     : std_logic_vector(31 downto 0);
        variable row_val : std_logic_vector(31 downto 0);
        variable carry   : std_logic;
        variable sum_bit : std_logic;
        variable p_bit   : std_logic;
    begin
        --generate Baugh-Wooley AND/NAND partial products
        for r in 0 to 14 loop
            for c in 0 to 14 loop
                pp(r)(c) := A(c) and B(r);
            end loop;
            pp(r)(15) := not (A(15) and B(r));
        end loop;

        for c in 0 to 14 loop
            pp(15)(c) := not (A(c) and B(15));
        end loop;
        pp(15)(15) := A(15) and B(15);

        --initialize accumulator with row 0 and Baugh-Wooley '1' bits at 16 and 31
        acc := (others => '0');
        acc(15 downto 0) := pp(0);
        acc(16) := '1';
        acc(31) := '1';

        --reduce shifted rows 1..15 using full adder gate equations
        for r in 1 to 15 loop
            row_val := (others => '0');
            row_val(r + 15 downto r) := pp(r);
            carry := '0';
            for k in 0 to 31 loop
                p_bit   := acc(k) xor row_val(k);
                sum_bit := p_bit xor carry;
                carry   := (acc(k) and row_val(k)) or (p_bit and carry);
                acc(k)  := sum_bit;
            end loop;
        end loop;

        Prod <= acc;
    end process;
end Behavioral;
