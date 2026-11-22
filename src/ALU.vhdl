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

signal register_en    : std_logic;
signal register_out   : std_logic_vector(7 downto 0);
signal addition       : std_logic_vector(7 downto 0);
signal bitwise_not    : std_logic_vector(7 downto 0);
signal bitwise_and    : std_logic_vector(7 downto 0);
signal bitwise_or     : std_logic_vector(7 downto 0);

signal lshift_left    : std_logic_vector(7 downto 0);
signal lshift_right   : std_logic_vector(7 downto 0);
signal ashift_right   : std_logic_vector(7 downto 0);

signal compare        : std_logic_vector(7 downto 0);

begin

  register_en <= invalid when op_code = "0001" else '0';

  addition <= register_out + indata;

  bitwise_not <= not indata;

  bitwise_and <= register_out and indata;

  bitwise_or  <= register_out or indata;

  lshift_left   <= indata(6 downto 0) & '0';
  lshift_right  <= '0' & indata(7 downto 1);
  ashift_right  <= indata(7) & indata(7 downto 1);

  compare <= register_out - indata;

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

  with op_code select outdata <=
    register_out  when "0001",
    addition      when "0010",
    bitwise_not   when "0011",
    bitwise_and   when "0100",
    bitwise_or    when "0101",
    lshift_left   when "0110",
    lshift_right  when "0111",
    ashift_right  when "1000",
    compare       when "1001",
    (others => '0') when others;

end architecture;
