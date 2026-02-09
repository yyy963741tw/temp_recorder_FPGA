--
-- Synopsys
-- Vhdl wrapper for top level design, written on Tue Sep 30 15:39:05 2025
--
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity wrapper_for_work_i2c_master_logic_2080000_20000_1_input_clkbus_clk is
   port (
      clk : in std_logic;
      reset_n : in std_logic;
      ena : in std_logic;
      addr : in std_logic_vector(6 downto 0);
      rw : in std_logic;
      data_wr : in std_logic_vector(7 downto 0);
      busy : out std_logic;
      data_rd : out std_logic_vector(7 downto 0);
      ack_error : in std_logic;
      sda : in std_logic;
      scl : in std_logic
   );
end wrapper_for_work_i2c_master_logic_2080000_20000_1_input_clkbus_clk;

architecture logic of wrapper_for_work_i2c_master_logic_2080000_20000_1_input_clkbus_clk is

component work_i2c_master_logic_2080000_20000_1_input_clkbus_clk
 port (
   clk : in std_logic;
   reset_n : in std_logic;
   ena : in std_logic;
   addr : in std_logic_vector (6 downto 0);
   rw : in std_logic;
   data_wr : in std_logic_vector (7 downto 0);
   busy : out std_logic;
   data_rd : out std_logic_vector (7 downto 0);
   ack_error : inout std_logic;
   sda : inout std_logic;
   scl : inout std_logic
 );
end component;

signal tmp_clk : std_logic;
signal tmp_reset_n : std_logic;
signal tmp_ena : std_logic;
signal tmp_addr : std_logic_vector (6 downto 0);
signal tmp_rw : std_logic;
signal tmp_data_wr : std_logic_vector (7 downto 0);
signal tmp_busy : std_logic;
signal tmp_data_rd : std_logic_vector (7 downto 0);
signal tmp_ack_error : std_logic;
signal tmp_sda : std_logic;
signal tmp_scl : std_logic;

begin

tmp_clk <= clk;

tmp_reset_n <= reset_n;

tmp_ena <= ena;

tmp_addr <= addr;

tmp_rw <= rw;

tmp_data_wr <= data_wr;

busy <= tmp_busy;

data_rd <= tmp_data_rd;

tmp_ack_error <= ack_error;

tmp_sda <= sda;

tmp_scl <= scl;



u1:   work_i2c_master_logic_2080000_20000_1_input_clkbus_clk port map (
		clk => tmp_clk,
		reset_n => tmp_reset_n,
		ena => tmp_ena,
		addr => tmp_addr,
		rw => tmp_rw,
		data_wr => tmp_data_wr,
		busy => tmp_busy,
		data_rd => tmp_data_rd,
		ack_error => tmp_ack_error,
		sda => tmp_sda,
		scl => tmp_scl
       );
end logic;
