-- ============================================================================
--  DSD Lab 2 - Experiment 6 (VHDL exercise) : BCD counter in VHDL
-- ============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity bcd_counter_vhd is
  generic (MAX : natural := 9);
  port (clk   : in  std_logic;
        rst_n : in  std_logic;
        clr   : in  std_logic;
        en    : in  std_logic;
        q     : out std_logic_vector(3 downto 0);
        co    : out std_logic);
end entity bcd_counter_vhd;

architecture rtl of bcd_counter_vhd is
  signal cnt : unsigned(3 downto 0);
begin
  process (clk, rst_n)
  begin
    if rst_n = '0' then
      cnt <= (others => '0');
    elsif rising_edge(clk) then
      if clr = '1' then
        cnt <= (others => '0');
      elsif en = '1' then
        if cnt = to_unsigned(MAX, 4) then
          cnt <= (others => '0');
        else
          cnt <= cnt + 1;
        end if;
      end if;
    end if;
  end process;

  q  <= std_logic_vector(cnt);
  co <= '1' when (en = '1' and cnt = to_unsigned(MAX, 4)) else '0';
end architecture rtl;
