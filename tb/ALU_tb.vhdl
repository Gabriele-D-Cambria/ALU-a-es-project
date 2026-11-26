library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library std;
use std.textio.all;
use std.standard.all;

entity ALU_tb is
end entity;


architecture beh of ALU_tb is
  constant clk_period : time := 8 ns;
  constant OP_NOP   : std_logic_vector(3 downto 0) := "0000";
  constant OP_LOAD  : std_logic_vector(3 downto 0) := "0001";
  constant OP_NOT   : std_logic_vector(3 downto 0) := "0010";
  constant OP_AND   : std_logic_vector(3 downto 0) := "0011";
  constant OP_OR    : std_logic_vector(3 downto 0) := "0100";
  constant OP_LSL   : std_logic_vector(3 downto 0) := "0101";
  constant OP_LSR   : std_logic_vector(3 downto 0) := "0110";
  constant OP_ASR   : std_logic_vector(3 downto 0) := "0111";
  constant OP_ADD   : std_logic_vector(3 downto 0) := "1000";
  constant OP_CMP   : std_logic_vector(3 downto 0) := "1001";
  constant OP_INV_A : std_logic_vector(3 downto 0) := "1010";
  constant OP_INV_F : std_logic_vector(3 downto 0) := "1111";

  -- DUT component declaration
  component ALU is
    port (
      clk        : in  std_logic;
      rst        : in  std_logic;
      op_code    : in  std_logic_vector(3 downto 0);
      indata     : in  std_logic_vector(7 downto 0);
      in_valid   : in  std_logic;
      outdata    : out std_logic_vector(7 downto 0);
      zflag      : out std_logic;
      out_valid  : out std_logic
    );
  end component;

  -- Signals and constants declaration
  signal clk            : std_logic := '0';
  signal reset          : std_logic := '1';
  signal op_code_ext    : std_logic_vector(3 downto 0) := (others => '0');
  signal indata_ext     : std_logic_vector(7 downto 0) := (others => '0');
  signal in_valid_ext   : std_logic := '0';
  signal outdata_ext    : std_logic_vector(7 downto 0);
  signal zflag_ext      : std_logic;
  signal out_valid_ext  : std_logic;
  signal testing        : boolean := true;

begin

  clk <= not clk after clk_period/2 when testing else '0';

  i_DUT: ALU
    port map (
      clk => clk,
      rst => reset,
      op_code => op_code_ext,
      indata => indata_ext,
      in_valid => in_valid_ext,
      outdata => outdata_ext,
      zflag => zflag_ext,
      out_valid => out_valid_ext
    );


  p_STIMULUS: process

    procedure apply_and_check(
      constant test_name  : in string;
      constant op         : in std_logic_vector(3 downto 0);
      constant data_in    : in std_logic_vector(7 downto 0);
      constant valid_in   : in std_logic;
      constant exp_out    : in std_logic_vector(7 downto 0);
      constant exp_zflag  : in std_logic;
      constant exp_valid  : in std_logic
    ) is

    begin
	    op_code_ext   <= op;
      indata_ext    <= data_in;
      in_valid_ext  <= valid_in;

      -- Wait for the ALU tu register the operation
      wait until rising_edge(clk);
      wait for 1 ns;

      -- Self check of the output
      assert outdata_ext = exp_out
        report "[FAIL] " & test_name & " | outdata mismatch"
        severity error;

      assert zflag_ext = exp_zflag
        report "[FAIL] " & test_name & " | zflag mismatch"
        severity error;

      assert out_valid_ext = exp_valid
        report "[FAIL] " & test_name & " | out_valid mismatch"
        severity error;

      end procedure;

  begin

    -- =======================
    -- 1. RESET
    -- =======================

    reset <= '1';
    wait for 2 * clk_period;

    assert outdata_ext = x"00" and zflag_ext = '0' and out_valid_ext = '0'
      report "[FAIL] Reset failed"
      severity error;

    reset <= '0';
    wait until rising_edge(clk);
    wait for 1 ns;

    -- =======================
    -- 2. NOP
    -- =======================

    apply_and_check("NOP after reset",          OP_NOP,   x"05", '1', x"00", '0', '1');

    -- =======================
    -- 3. LOAD
    -- =======================

    apply_and_check("LOAD ignored",             OP_LOAD,  x"E0", '0', x"00", '0', '0');
    apply_and_check("LOAD -32 (0xE0)",          OP_LOAD,  x"E0", '1', x"E0", '0', '1');

    -- =======================
    -- 4. BITWISE OPERATIONS
    -- =======================

    apply_and_check("NOT 0xF0 -> 0x0F",         OP_NOT,   x"F0", '1', x"0F", '0', '1');
    apply_and_check("AND 0xA5 & 0xE0 -> 0XA0",  OP_AND,   x"A5", '1', x"A0", '0', '1');
    apply_and_check("OR 0xA5 & 0xE0 -> 0XE5",   OP_OR,    x"A5", '1', x"E5", '0', '1');
    apply_and_check("OR (ignored) -> 0xE5",     OP_OR,    x"00", '0', x"E5", '0', '0');

    -- =======================
    -- 5. SHIFT OPERATIONS
    -- =======================

    apply_and_check("LSL 0xF0 -> 0xE0",         OP_LSL,   x"F0", '1', x"E0", '0', '1');
    apply_and_check("LSR 0xF0 -> 0x78",         OP_LSR,   x"F0", '1', x"78", '0', '1');
    apply_and_check("ASR pos 0x60 -> 0x30",     OP_ASR,   x"60", '1', x"30", '0', '1');
    apply_and_check("ASR neg 0xF0 -> 0xF8",     OP_ASR,   x"F0", '1', x"F8", '0', '1');


    -- =======================
    -- 6. ADDITION
    -- =======================

    apply_and_check("ADD: Load +10",            OP_LOAD,  x"0A", '1', x"0A", '0', '1');
    apply_and_check("ADD: +20 + 10 = +30",      OP_ADD,   x"14", '1', x"1E", '0', '1');
    apply_and_check("ADD: -3  + 10 = +7",       OP_ADD,   x"FD", '1', x"07", '0', '1');
    apply_and_check("ADD: -10 + 10 = 0",        OP_ADD,   x"F6", '1', x"00", '1', '1');

    apply_and_check("ADD: Load -10",            OP_LOAD,  x"F6", '1', x"F6", '0', '1');
    apply_and_check("ADD: -20 + -10 = -30",     OP_ADD,   x"EC", '1', x"E2", '0', '1');

    -- Borderline -> wrap-around to zero: -128 + (-128) = 0
    -- Should be "1|0000|0000" on 9-bit
    apply_and_check("ADD: Load -128",           OP_LOAD,  x"80", '1', x"80", '0', '1');
    apply_and_check("ADD: -128 + (-128) = 0",    OP_ADD,  x"80", '1', x"00", '1', '1');

    -- =======================
    -- 7. COMPARISON
    -- 0x00 -> equal, 0x01 -> indata > REG, 0xFF -> indata < REG
    -- =======================

    apply_and_check("CMP: Load +10",             OP_LOAD,  x"0A", '1', x"0A", '0', '1');
    apply_and_check("CMP: +10 = +10",            OP_CMP,   x"0A", '1', x"00", '1', '1');
    apply_and_check("CMP: +20 > +10",            OP_CMP,   x"14", '1', x"01", '0', '1');
    apply_and_check("CMP: -5  < +10",            OP_CMP,   x"FB", '1', x"FF", '0', '1');

    -- Borderline -> verifies the 9-bit extension for comparison
    --  due to overflow generated by the subtraction operation
    apply_and_check("CMP: Load -128",             OP_LOAD,  x"80", '1', x"80", '0', '1');
    apply_and_check("CMP: +127 > -128",           OP_CMP,   x"7F", '1', x"01", '0', '1');
    apply_and_check("CMP: Load +127",             OP_LOAD,  x"7F", '1', x"7F", '0', '1');
    apply_and_check("CMP: -128 < +127",           OP_CMP,   x"80", '1', x"FF", '0', '1');

    -- =======================
    -- 6. INVALID OPCODES, HOLD and idle
    -- =======================

    apply_and_check("LOAD 0x42 (ref)",            OP_LOAD,  x"42", '1', x"42", '0', '1');
    apply_and_check("INVALID 1010",               OP_INV_A, x"FA", '1', x"42", '0', '0');
    apply_and_check("INVALID 1111",               OP_INV_F, x"FA", '1', x"42", '0', '0');
    apply_and_check("NOP (hold)",                  OP_NOP,  x"FF", '1', x"42", '0', '1');
    apply_and_check("NOP (idle)",                  OP_NOP,  x"01", '0', x"42", '0', '0');

    -- =======================
    -- 7. RESET MID-OPERATION
    -- =======================

    reset <= '1';

    wait for 1 ns;

    assert outdata_ext = x"00" and zflag_ext = '0' and out_valid_ext = '0'
      report "[FAIL] Reset mid-operation failed"
      severity error;

    wait for 2 * clk_period;

    report "Finished Testing" severity note;
    testing <= false;
    wait;

  end process;
end architecture;
