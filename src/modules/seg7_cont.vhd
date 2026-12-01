library ieee;
use ieee.std_logic_1164.all;

entity seg7_cont is
  port (
    digit : in integer range 0 to 9;
    segments : out std_logic_vector(7 downto 0)
  );
end entity seg7_cont;

architecture rtl of seg7_cont is
begin

  ENCODER_PROC : process(digit)

    -- Segments from the DE10-Lite user manual
    constant A : integer := 0;
    constant B : integer := 1;
    constant C : integer := 2;
    constant D : integer := 3;
    constant E : integer := 4;
    constant F : integer := 5;
    constant G : integer := 6;
    constant DP : integer := 7;

  begin
    segments <= (others => '0');

    case digit is

      when 0 =>
        segments(G) <= '1';

      when 1 =>
        segments <= (others => '1');
        segments(B) <= '0';
        segments(C) <= '0';

      when 2 =>
        segments(C) <= '1';
        segments(F) <= '1';

      when 3 =>
        segments(E) <= '1';
        segments(F) <= '1';

      when 4 =>
        segments(A) <= '1';
        segments(D) <= '1';
        segments(E) <= '1';

      when 5 =>
        segments(B) <= '1';
        segments(E) <= '1';

      when 6 =>
        segments(B) <= '1';

      when 7 =>
        segments(D) <= '1';
        segments(E) <= '1';
        segments(F) <= '1';
        segments(G) <= '1';

      when 8 =>

      when 9 =>
        segments(E) <= '1';

      when others =>
        segments <= (others => '1');

    end case;

    segments(DP) <= '1';
  end process;

end architecture rtl;