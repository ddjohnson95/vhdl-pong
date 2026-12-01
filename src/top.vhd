library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity top is
  port (
    -- Clock
    max10_clk1_50 : in std_logic;

    -- 7-segment displays
    hex0 : out std_logic_vector(7 downto 0);
    hex5 : out std_logic_vector(7 downto 0);

    -- Push-buttons
    key : in std_logic_vector(1 downto 0);

    -- LEDs
    ledr : out std_logic_vector(9 downto 0);

    -- Switches
    sw : in std_logic_vector(9 downto 0);

    -- VGA
    vga_hs : out std_logic;
    vga_vs : out std_logic;
    vga_r : out std_logic_vector(3 downto 0);
    vga_b : out std_logic_vector(3 downto 0);
    vga_g : out std_logic_vector(3 downto 0);

    -- Game controller buttons (GPIO connector)
    left_game_cont_up : in std_logic; -- GPIO_[7]
    left_game_cont_down : in std_logic; -- GPIO_[9]
    right_game_cont_up : in std_logic; -- GPIO_[23]
    right_game_cont_down : in std_logic -- GPIO_[25]
  );
end top;

architecture rtl of top is

  component pixel_clk_pll
    port
    (
      areset : in std_logic := '0';
      inclk0 : in std_logic := '0';
      c0 : out std_logic;
      locked : out std_logic 
    );
  end component;

  signal clk : std_logic; -- 25.170068 MHz
  signal rst : std_logic;
  signal pll_locked : std_logic;

  -- Input switches debounced and synchronized
  signal sw_sync : std_logic_vector(9 downto 0);

  -- Game controller buttons synchronized, debounced, and inverted
  signal left_up_btn : std_logic;
  signal left_down_btn : std_logic;
  signal right_up_btn : std_logic;
  signal right_down_btn : std_logic;

  signal left_score : integer range 0 to 9;
  signal right_score : integer range 0 to 9;

  -- VGA synchronization module output signals
  signal hsync : std_logic;
  signal vsync : std_logic;
  signal pixel_visible : std_logic;
  signal col : integer range 0 to 639;
  signal row : integer range 0 to 479;

  -- RGB signals from the color_bars demo
  signal color_bars_rgb_r : std_logic_vector(3 downto 0);
  signal color_bars_rgb_g : std_logic_vector(3 downto 0);
  signal color_bars_rgb_b : std_logic_vector(3 downto 0);

  -- RGB signals from the rainbow_colors demo
  signal rainbow_colors_rgb_r : std_logic_vector(3 downto 0);
  signal rainbow_colors_rgb_g : std_logic_vector(3 downto 0);
  signal rainbow_colors_rgb_b : std_logic_vector(3 downto 0);

  -- RGB signals from the Pong game
  signal pong_game_rgb_r : std_logic_vector(3 downto 0);
  signal pong_game_rgb_g : std_logic_vector(3 downto 0);
  signal pong_game_rgb_b : std_logic_vector(3 downto 0);

begin

  -- Unused LED outputs
  ledr(9 downto 5) <= (others => '0');

  -- Status LEDs for debugging
  ledr(0) <= rst;
  ledr(1) <= right_down_btn;
  ledr(2) <= right_up_btn;
  ledr(3) <= left_down_btn;
  ledr(4) <= left_up_btn;

  -- Generate 25.170068 MHz clock from 50 MHz clock
  PIXEL_CLK_PLL_INST : pixel_clk_pll
  port map (
		areset => not key(0),
		inclk0 => max10_clk1_50,
		c0 => clk,
		locked => pll_locked
	);

  -- Release the internal reset synchonously after the clock is stable
  RESET_SYNC_INST : entity work.reset_sync(rtl)
  port map(
    clk => clk,
    rst_in => not pll_locked,
    rst_out => rst
  );

  -- Debounce and synchronize the switches that select RGB driver source
  SWITCH_DEBOUNCER_INST : entity work.debouncer_gen_proc(rtl)
  generic map(
    switch_count => sw'length,
    timeout_cycles => 500000
  )
  port map(
    clk => clk,
    rst => rst,
    switches => sw,
    switches_debounced => sw_sync
  );

  -- Debounce and synchronize Pong game controller buttons
  GAME_CONT_DEBOUNCER_INST : entity work.debouncer_gen_proc(rtl)
  generic map(
    switch_count => 4,
    timeout_cycles => 500000
  )
  port map(
    clk => clk,
    rst => rst,
    switches(0) => not left_game_cont_up,
    switches(1) => not left_game_cont_down,
    switches(2) => not right_game_cont_up,
    switches(3) => not right_game_cont_down,
    switches_debounced(0) => left_up_btn,
    switches_debounced(1) => left_down_btn,
    switches_debounced(2) => right_up_btn,
    switches_debounced(3) => right_down_btn
  );

  -- Left player Pong game score 7-segment driver
  LEFT_SCORE_SEG7_INST : entity work.seg7_cont(rtl)
  port map(
    digit => left_score,
    segments => hex5
  );

  -- Right player Pong game score 7-segment driver
  RIGHT_SCORE_SEG7_INST : entity work.seg7_cont(rtl)
  port map(
    digit => right_score,
    segments => hex0
  );

  -- Generate the VGA synchronization signals
  VGA_SYNC_INST : entity work.vga_sync(rtl)
  port map(
    clk => clk,
    rst => rst,
    hsync => hsync,
    vsync => vsync,
    pixel_visible => pixel_visible,
    col => col,
    row => row
  );

  -- Select an input source based on the switches and register VGA outputs
  VGA_OUTPUT_INST : entity work.vga_output(rtl)
  port map(
    clk => clk,
    rst => rst,
    hsync => hsync,
    vsync => vsync,
    pixel_visible => pixel_visible,
    sw => sw_sync(1 downto 0),
    source_0_r => pong_game_rgb_r,
    source_0_g => pong_game_rgb_g,
    source_0_b => pong_game_rgb_b,
    source_1_r => color_bars_rgb_r,
    source_1_g => color_bars_rgb_g,
    source_1_b => color_bars_rgb_b,
    source_2_r => rainbow_colors_rgb_r,
    source_2_g => rainbow_colors_rgb_g,
    source_2_b => rainbow_colors_rgb_b,
    vga_hsync => vga_hs,
    vga_vsync => vga_vs,
    vga_r => vga_r,
    vga_g => vga_g,
    vga_b => vga_b
  );

  -- Red, green, blue color horizontal bars RGB driver
  COLOR_BARS_INST : entity work.color_bars(rtl)
  port map(
    col => col,
    row => row,
    vga_r => color_bars_rgb_r,
    vga_g => color_bars_rgb_g,
    vga_b => color_bars_rgb_b
  );

  -- Rainbow color vertical bars RGB driver
  RAINBOW_COLORS_INST : entity work.rainbow_colors(rtl)
  port map(
    col => col,
    row => row,
    vga_r => rainbow_colors_rgb_r,
    vga_g => rainbow_colors_rgb_g,
    vga_b => rainbow_colors_rgb_b
  );

  -- Pong game logic and RGB driver
  PONG_GAME_INST : entity work.pong_game(rtl)
  port map(
    clk => clk,
    rst => rst,
    col => col,
    row => row,
    vga_r => pong_game_rgb_r,
    vga_g => pong_game_rgb_g,
    vga_b => pong_game_rgb_b,
    left_up_btn => left_up_btn,
    left_down_btn => left_down_btn,
    right_up_btn => right_up_btn,
    right_down_btn => right_down_btn,
    left_score => left_score,
    right_score => right_score
  );

end architecture;