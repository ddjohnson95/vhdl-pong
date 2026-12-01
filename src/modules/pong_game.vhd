library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pong_game is
  port (
    clk : in std_logic;
    rst : in std_logic;
    col : in integer range 0 to 639;
    row : in integer range 0 to 479;
    vga_r : out std_logic_vector(3 downto 0);
    vga_g : out std_logic_vector(3 downto 0);
    vga_b : out std_logic_vector(3 downto 0);
    left_up_btn : in std_logic;
    left_down_btn : in std_logic;
    right_up_btn : in std_logic;
    right_down_btn : in std_logic;
    left_score : out integer range 0 to 9;
    right_score : out integer range 0 to 9
  );
end pong_game;

architecture rtl of pong_game is

  constant SCREEN_WIDTH : integer := 640;
  constant SCREEN_HEIGHT : integer := 480;

  -- Show the Game over banner when a player reaches this score
  constant MAX_SCORE : integer := 9;

  type game_state_t is (START_PLAYING, PLAYING, GAME_OVER);
  signal game_state : game_state_t;

begin

  GAME_STATE_PROC : process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        game_state <= START_PLAYING;

      else

        case game_state is
          when START_PLAYING =>
            if left_up_btn = '1' or left_down_btn = '1'
              or right_up_btn = '1' or right_down_btn = '1' then
              game_state <= PLAYING;
            end if;

          when PLAYING =>
            if left_score = MAX_SCORE or right_score = MAX_SCORE then
              game_state <= GAME_OVER;
            end if;

          when GAME_OVER =>
            null;
            
        end case;
      end if;
    end if;
  end process;

end architecture;