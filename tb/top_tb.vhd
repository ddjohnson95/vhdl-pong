library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

use std.env.finish;

entity top_tb is
end top_tb;

architecture sim of top_tb is

  constant clk_hz : integer := 50e6;
  constant clk_period : time := 1 sec / clk_hz;

  -- Clock inputs
  signal max10_clk1_50 : std_logic := '1';

  -- 7-segment displays
  signal hex0 : std_logic_vector(7 downto 0);
  signal hex5 : std_logic_vector(7 downto 0);

  -- Push-buttons
  signal key : std_logic_vector(1 downto 0) := (others => '0');

  -- LEDs
  signal ledr : std_logic_vector(9 downto 0);

  -- Switches
  signal sw : std_logic_vector(9 downto 0) := (others => '0');

  -- VGA
  signal vga_hs : std_logic;
  signal vga_vs : std_logic;
  signal vga_r : std_logic_vector(3 downto 0);
  signal vga_b : std_logic_vector(3 downto 0);
  signal vga_g : std_logic_vector(3 downto 0);

  -- Game controller buttons (active low)
  signal left_game_cont_up : std_logic := '1';
  signal left_game_cont_down : std_logic := '1';
  signal right_game_cont_up : std_logic := '1';
  signal right_game_cont_down : std_logic := '1';

  -- Print a timestamped text line
  procedure print_ts(msg : string) is
    variable l : line;
  begin
    write(l, to_string(now) & " - " & msg);
    writeline(output, l);
    deallocate(l);
  end procedure;

begin

  max10_clk1_50 <= not max10_clk1_50 after clk_period / 2;

  left_game_cont_up <= '1';
  left_game_cont_down <= '1';
  right_game_cont_up <= '1';
  right_game_cont_down <= '1';

  TOP_INST : entity work.top(rtl)
  port map(
    max10_clk1_50 => max10_clk1_50,
    hex0 => hex0,
    hex5 => hex5,
    key => key,
    ledr => ledr,
    sw => sw,
    vga_hs => vga_hs,
    vga_vs => vga_vs,
    vga_r => vga_r,
    vga_g => vga_g,
    vga_b => vga_b,
    left_game_cont_up => left_game_cont_up,
    left_game_cont_down => left_game_cont_down,
    right_game_cont_up => right_game_cont_up,
    right_game_cont_down => right_game_cont_down
  );

  VSYNC_DETECTOR_PROC : process
  begin
    wait until falling_edge(vga_vs);
    print_ts("VSYNC pulse begin");
    
    wait until rising_edge(vga_vs);
    print_ts("VSYNC pulse end");
  end process;

  SEQUENCER_PROC : process
  begin
    wait for clk_period * 2;
    key(0) <= '1';

    print_ts("Releasing reset button");
    
    wait until << signal top_inst.rst : std_logic >> = '0';
    print_ts("Internal reset released in top module");
    
    wait;
  end process;

end architecture;