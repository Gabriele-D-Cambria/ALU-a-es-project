library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ALU is
  port (
    clk       : in  std_logic;
    rst       : in  std_logic;
    op_code   : in  std_logic_vector(3 downto 0);
    indata    : in  std_logic_vector(7 downto 0);
    in_valid   : in  std_logic;
    outdata   : out std_logic_vector(7 downto 0);
    Zflag     : out std_logic;
    out_valid  : out std_logic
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

signal reg_en         : std_logic;
signal reg_out        : std_logic_vector(7 downto 0);
signal addition       : std_logic_vector(7 downto 0);
signal bitwise_not    : std_logic_vector(7 downto 0);
signal bitwise_and    : std_logic_vector(7 downto 0);
signal bitwise_or     : std_logic_vector(7 downto 0);
signal lshift_left    : std_logic_vector(7 downto 0);
signal lshift_right   : std_logic_vector(7 downto 0);
signal ashift_right   : std_logic_vector(7 downto 0);
signal compare        : std_logic_vector(7 downto 0);

signal outdata_reg_in : std_logic_vector(7 downto 0);
signal outdata_reg_en : std_logic;
signal valid_reg_in   : std_logic;
signal zflag_reg_in   : std_logic;

begin

  reg_en <= in_valid when op_code = "0001" else '0';

  bitwise_not <= not indata;
  bitwise_and <= reg_out and indata;
  bitwise_or  <= reg_out or indata;
  lshift_left   <= indata(6 downto 0) & '0';
  lshift_right  <= '0' & indata(7 downto 1);
  ashift_right  <= indata(7) & indata(7 downto 1);

  addition <= std_logic_vector(signed(reg_out) + signed(indata));
  compare <= std_logic_vector(signed(reg_out) - signed(indata));

i_REG: REG
    generic map(
      N => 8
    )
    port map(
      clk   => clk,
      rst   => rst,
      en    => reg_en,
      d_in  => indata,
      d_out => reg_out
    );

  with op_code select outdata_reg_in <=
    indata        when "0001",
    bitwise_not   when "0010",
    bitwise_and   when "0011",
    bitwise_or    when "0100",
    lshift_left   when "0101",
    lshift_right  when "0110",
    ashift_right  when "0111",
    addition      when "1000",
    compare       when "1001",
    (others => '0') when others;

    -- The conditions for disabling the enable of the output register are the following:
    --  - op_code = x"0" (NOP)
    --  - op_code(3 downto 1) = "101" (Invalid operations 101X)
    --  - op_code(3 downto 2) = "11" (Invalid operations 11XX)
    --  - in_valid = '0'  (Invalid input data, avoids to update the outdata beforehand)
    outdata_reg_en <= '0' when
                     op_code = x"0" or op_code(3 downto 1) = "101" or op_code(3 downto 2) = "11"
                     else in_valid;

i_OUT: REG
    generic map(
      N => 8
    )
    port map(
      clk   => clk,
      rst   => rst,
      en    => outdata_reg_en,
      d_in  => outdata_reg_in,
      d_out => outdata
    );

    -- The conditions for enabling the zflag register are the following:
    --  - in_valid = '1' (The input data is valid)
    --  - op_code(3 downto 1) = "100" (Either addition or compare operation)
    --  - outdata_reg_in = x"00" (The result of the operation is zero. This
    --    wire is already being piloted to addition or comparison based on the op_code)
  zflag_reg_in <= in_valid
                  when op_code(3 downto 1) = "100" and outdata_reg_in = x"00"
                  else '0';

i_ZFLAG: REG
  generic map(
    N => 1
  )
  port map(
    clk      => clk,
    rst      => rst,
    en       => '1',
    d_in(0)  => zflag_reg_in,
    d_out(0) => zflag
  );

  -- The conditions for enablig the out_valid register are the following:
  --  - in_valid = '1' (The input data is valid)
  --  - op_code(3) = '0' or op_code(3 downto 1) = "100" (The operation one of the supported ones)
  valid_reg_in <= in_valid
                  when in_valid = '1' and (op_code(3) = '0' or op_code(3 downto 1) = "100")
                  else '0';

i_VALID: REG
    generic map(
      N => 1
    )
    port map(
      clk      => clk,
      rst      => rst,
      en       => '1',
      d_in(0)  => valid_reg_in,
      d_out(0) => out_valid
    );

end architecture;
