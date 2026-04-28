library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

--
--
--
entity dsp_core is
	port
	(
		clk : in std_logic;
		rst_n : in std_logic;
		
		smpl_data : out std_logic_vector(31 downto 0);
		smpl_valid : out std_logic;
		smpl_ready : in std_logic
	);
end entity;

--
--
--
architecture rtl of dsp_core is

	signal fs_cnt : natural := 0;
	signal fs_tick : std_logic := '0';
	signal smpl_valid_r : std_logic := '1';
	
	signal dds_out : signed(15 downto 0);

begin

	dds_sin_inst : entity work.dds_sin
		port map
		(
			clk => clk,
			rst_n => rst_n,
			sin_out => dds_out,
			phase_step => x"0000afcb"
		);

	--
	--
	--
	process(clk, rst_n)
	begin
		if rst_n = '0' then
			fs_cnt <= 0;
			fs_tick <= '0';
		elsif rising_edge(clk) then
			fs_tick <= '0';
			if fs_cnt = 1999 then -- 96MHz/2000 = 48kHz
				fs_cnt <= 0;
				fs_tick <= '1';
			else
				fs_cnt <= fs_cnt + 1;
			end if;
		end if;
	end process;
	
	--
	--
	--
	process(clk, rst_n)
	begin
		if rst_n = '0' then
		elsif rising_edge(clk) then

			-- send outputs samples at fs speed
			smpl_valid <= '0';	
			if fs_tick = '1' then
				if smpl_ready = '1' then
					smpl_data <= std_logic_vector(dds_out) & std_logic_vector(dds_out);
					smpl_valid <= '1';
				end if;
			end if;
		end if;
	end process;

end architecture;
