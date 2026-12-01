library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity color_bars is
  port (
    col : in integer range 0 to 639;
    row : in integer range 0 to 479;
    vga_r : out std_logic_vector(3 downto 0);
    vga_g : out std_logic_vector(3 downto 0);
    vga_b : out std_logic_vector(3 downto 0)
  );
end color_bars;

architecture rtl of color_bars is
begin

  -- RGB output: three horizontal bars
  process(row)
  begin
    if row < 160 then
      -- Top third: red
      vga_r <= x"F";
      vga_g <= x"0";
      vga_b <= x"0";
    elsif row < 320 then
      -- Middle third: green
      vga_r <= x"0";
      vga_g <= x"F";
      vga_b <= x"0";
    else
      -- Bottom third: blue
      vga_r <= x"0";
      vga_g <= x"0";
      vga_b <= x"F";
    end if;
  end process;

end architecture;