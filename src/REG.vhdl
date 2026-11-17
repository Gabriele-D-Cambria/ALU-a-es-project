library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library std;
use std.textio.all;
use std.standard.all;

/**
* D-Flip-flop register with enable and positive reset
*/
entity REG is
  generic (
    N : integer := 8
  );
  port(
    clk     : in std_logic;
    rst     : in std_logic;
    en      : in std_logic;
    d_in    : in std_logic_vector(N-1 downto 0);
    d_out   : out std_logic_vector(N-1 downto 0)
  );
end entity;

architecture rtl of REG is
begin
  p_REG : process(clk, rst)
  begin
    if rst = '1' then
      d_out <= (others => '0');
    elsif rising_edge(clk) then
      if en = '1' then
        d_out <= d_in;
      end if;
    end if;
  end process;
end architecture;
