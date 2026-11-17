library ieee;
use ieee.std_logic_1164.all;

entity ALU is
  port (
    clk       : in  std_logic;
    rst       : in  std_logic;
    op_code   : in  std_logic_vector(3 downto 0);
    indata    : in  std_logic_vector(7 downto 0);
    invalid   : in  std_logic;
    outdata   : out std_logic_vector(7 downto 0);
    Zflag     : out std_logic;
    outvalid  : out std_logic
  );
end entity;

architecture arch of ALU is

component REG is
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
end component;

signal register_en   : std_logic;
signal register_out  : std_logic_vector(7 downto 0);

signal out_bundle     : std_logic_vector(8 downto 0);

begin

  register_en <= invalid when op_code = "0001" else '0';

i_REG: REG
    generic map(
      N => 8
    )
    port map(
      clk   => clk,
      rst   => rst,
      en    => register_en,
      d_in  => indata,
      d_out => register_out
    );

  with op_code select out_bundle <=
    '1' & register_out when "0001",
    (others => '0') when others;

end architecture;
