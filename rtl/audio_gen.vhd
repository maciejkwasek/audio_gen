library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library work;

--
--
--
entity audio_gen is
	port
	(
		clk : in std_logic;
		rst_n : in std_logic;

		dac_lrck : out std_logic;
		dac_bck : out std_logic;
		dac_dout : out std_logic
	);
end entity;

--
--
--
architecture rtl of audio_gen is

	signal clk96 : std_logic := '0';
	signal locked96 : std_logic := '0';
	
	signal clk24_576 : std_logic := '0';
	signal locked24_576 : std_logic := '0';

	signal fifodac_data : std_logic_vector(31 downto 0);
	signal fifodac_valid : std_logic;
	signal dacfifo_ready : std_logic;
	
	signal dspcorefifo_data : std_logic_vector(31 downto 0);
	signal dspcorefifo_valid : std_logic;
	signal fifodspcore_ready : std_logic;

begin
	--
	
	pll96 : entity work.pll_96mhz
		port map
		(
			areset => not rst_n,
			inclk0 => clk,
			c0 =>  clk96,
			locked => locked96
		);
		
	pll24_576 :entity work.pll_24mhz576
		port map
		(
			areset => not rst_n,
			inclk0 => clk96,
			c0 => clk24_576,
			locked => locked24_576
		);
		
	dsp_core_inst : entity work.dsp_core
		port map
		(
			clk => clk96,
			rst_n => rst_n and locked96,
			
			smpl_data => dspcorefifo_data,
			smpl_valid => dspcorefifo_valid,
			smpl_ready => not fifodspcore_ready
		);
		
	dac_i2stx_inst : entity work.i2s_tx
		port map
		(
			clk => clk24_576,
			rst_n => rst_n and locked24_576,
			
			lrck => dac_lrck,
			bck => dac_bck,
			dout => dac_dout,
			
			smpl_data => fifodac_data,
			smpl_valid => not fifodac_valid,
			smpl_ready => dacfifo_ready
		);
		
	mixerdac_fifo_inst : entity work.smpl_fifo
		port map
		(
			rdclk => clk24_576,
			wrclk => clk96,

			data => dspcorefifo_data,
			wrreq => dspcorefifo_valid,
			wrfull => fifodspcore_ready,

			q => fifodac_data,
			rdreq => dacfifo_ready,
			rdempty => fifodac_valid
			
		);	
end architecture;
