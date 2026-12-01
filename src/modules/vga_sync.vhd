library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vga_sync is
  port (
    clk : in std_logic;
    rst : in std_logic;
    hsync : out std_logic;
    vsync : out std_logic;
    pixel_visible : out std_logic; -- True if col/row is within the visible region
    col : out integer range 0 to 639;
    row : out integer range 0 to 479
  );
end vga_sync;

architecture rtl of vga_sync is

  -- VGA 640x480 @ 60 Hz timing (25.175 MHz pixel clock)
  constant H_SYNC : natural := 96;
  constant H_POST_SYNC : natural := 48; -- H back porch + H left border
  constant H_VISIBLE : natural := 640;
  constant H_PRE_SYNC  : natural := 16; -- H right border + H front porch
  constant H_TOTAL : natural := H_SYNC + H_POST_SYNC + H_VISIBLE + H_PRE_SYNC;

  constant V_SYNC : natural := 2;
  constant V_POST_SYNC : natural := 33; -- V back porch + V top border
  constant V_VISIBLE : natural := 480;
  constant V_PRE_SYNC  : natural := 10; -- V bottom border + V front porch
  constant V_TOTAL : natural := V_SYNC + V_POST_SYNC + V_VISIBLE + V_PRE_SYNC;

  constant H_ACTIVE_START : natural := H_SYNC + H_POST_SYNC;
  constant V_ACTIVE_START : natural := V_SYNC + V_POST_SYNC;

  signal h_cnt : integer range 0 to H_TOTAL - 1;
  signal v_cnt : integer range 0 to V_TOTAL - 1;

begin

  COUNTERS_PROC : process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        h_cnt <= 0;
        v_cnt <= 0;

      else
        if h_cnt = H_TOTAL - 1 then
          h_cnt <= 0;

          if v_cnt = V_TOTAL - 1 then
            v_cnt <= 0;
          else
            v_cnt <= v_cnt + 1;
          end if;

        else
          h_cnt <= h_cnt + 1;

        end if;
      end if;
    end if;
  end process;

  hsync <= '0' when h_cnt < H_SYNC and rst = '0' else '1';
  vsync <= '0' when v_cnt < V_SYNC and rst = '0' else '1';

  PIXEL_VISIBLE_PROC : process(all)
    variable is_visible : boolean;
  begin
    pixel_visible <= '0';
    col <= 0;
    row <= 0;

    is_visible :=
      h_cnt >= H_ACTIVE_START and h_cnt < H_ACTIVE_START + H_VISIBLE and
      v_cnt >= V_ACTIVE_START and v_cnt < V_ACTIVE_START + V_VISIBLE;

    if is_visible then
      pixel_visible <= '1';
      col <= h_cnt - H_ACTIVE_START;
      row <= v_cnt - V_ACTIVE_START;
    end if;

  end process;

end architecture;