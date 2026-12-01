library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity rainbow_colors is
  port (
    col : in integer range 0 to 639;
    row : in integer range 0 to 479;
    vga_r : out std_logic_vector(3 downto 0);
    vga_g : out std_logic_vector(3 downto 0);
    vga_b : out std_logic_vector(3 downto 0)
  );
end rainbow_colors;

architecture rtl of rainbow_colors is

  constant BAND_WIDTH : integer := 640 / 7;

begin

  -- RGB output: seven vertical rainbow bands
  process(col)
  begin
    if col < BAND_WIDTH then
      -- Red
      vga_r <= x"F";
      vga_g <= x"0";
      vga_b <= x"0";
    elsif col < 2 * BAND_WIDTH then
      -- Orange
      vga_r <= x"F";
      vga_g <= x"9";
      vga_b <= x"0";
    elsif col < 3 * BAND_WIDTH then
      -- Yellow
      vga_r <= x"F";
      vga_g <= x"F";
      vga_b <= x"0";
    elsif col < 4 * BAND_WIDTH then
      -- Green
      vga_r <= x"0";
      vga_g <= x"F";
      vga_b <= x"0";
    elsif col < 5 * BAND_WIDTH then
      -- Cyan
      vga_r <= x"0";
      vga_g <= x"9";
      vga_b <= x"9";
    elsif col < 6 * BAND_WIDTH then
      -- Blue
      vga_r <= x"0";
      vga_g <= x"0";
      vga_b <= x"F";
    else
      -- Violet
      vga_r <= x"9";
      vga_g <= x"0";
      vga_b <= x"D";
    end if;
  end process;

end architecture;