library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vga_output is
  port (
    clk : in std_logic;
    rst : in std_logic;
    
    -- Horizontal and vertical sync signals
    hsync : in std_logic;
    vsync : in std_logic;

    -- True if this pixel is within the visible area
    pixel_visible : in std_logic;

    -- Debounced switch to select input source
    sw : in std_logic_vector(1 downto 0);

    -- Input source 0
    source_0_r : in std_logic_vector(3 downto 0);
    source_0_g : in std_logic_vector(3 downto 0);
    source_0_b : in std_logic_vector(3 downto 0);

    -- Input source 
    source_1_r : in std_logic_vector(3 downto 0);
    source_1_g : in std_logic_vector(3 downto 0);
    source_1_b : in std_logic_vector(3 downto 0);

    -- Input source 1
    source_2_r : in std_logic_vector(3 downto 0);
    source_2_g : in std_logic_vector(3 downto 0);
    source_2_b : in std_logic_vector(3 downto 0);

    -- Registered H/V sync signals
    vga_hsync : out std_logic;
    vga_vsync : out std_logic;

    -- Muxed and registered output
    vga_r : out std_logic_vector(3 downto 0);
    vga_g : out std_logic_vector(3 downto 0);
    vga_b : out std_logic_vector(3 downto 0)
  );
end vga_output;

architecture rtl of vga_output is

  signal rgb_r : std_logic_vector(3 downto 0);
  signal rgb_g : std_logic_vector(3 downto 0);
  signal rgb_b : std_logic_vector(3 downto 0);

begin

  SOURCE_SELECTOR_PROC : process (all)
  begin
    if sw = "01" then
      rgb_r <= source_1_r;
      rgb_g <= source_1_g;
      rgb_b <= source_1_b;

    elsif sw(1) = '1' then
      rgb_r <= source_2_r;
      rgb_g <= source_2_g;
      rgb_b <= source_2_b;

    else
      rgb_r <= source_0_r;
      rgb_g <= source_0_g;
      rgb_b <= source_0_b;

    end if;
  end process;

  -- Register sync and color so each VGA pixel is stable for the full pixel period
  VGA_OUTPUT_REG_PROC : process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        vga_hsync <= '1';
        vga_vsync <= '1';
        vga_r <= (others => '0');
        vga_g <= (others => '0');
        vga_b <= (others => '0');

      else
        vga_hsync <= hsync;
        vga_vsync <= vsync;

        if pixel_visible = '1' then
          vga_r <= rgb_r;
          vga_g <= rgb_g;
          vga_b <= rgb_b;
        else
          vga_r <= x"0";
          vga_g <= x"0";
          vga_b <= x"0";
        end if;
      end if;
    end if;
  end process;

end architecture;