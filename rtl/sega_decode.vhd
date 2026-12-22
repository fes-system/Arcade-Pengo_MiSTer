-- FES: written for fes-system in place of upstream's sega_decode.vhd, which
-- carries no licence. Same ports, same table and the same three clocks from
-- I_A and I_D to O_D.
--
-- license:BSD-3-Clause
-- copyright-holders:Nicola Salmoria, David Haywood
--
-- The Sega 315-5010 (Pengo) row of MAME's src/mame/machine/segacrpt_device.cpp,
-- mame0220. Bits 7, 5 and 3 of a program byte are replaced from a table that A12,
-- A8, A4 and A0 pick, with one half for opcode fetches and one for data. Bits 5
-- and 3 pick the column; bit 7 reverses the columns and inverts all three bits.
--
-- Redistribution and use in source and binary forms, with or without
-- modification, are permitted provided that the following conditions are met:
--
-- 1. Redistributions of source code must retain the above copyright notice,
--    this list of conditions and the following disclaimer.
-- 2. Redistributions in binary form must reproduce the above copyright notice,
--    this list of conditions and the following disclaimer in the documentation
--    and/or other materials provided with the distribution.
-- 3. Neither the name of the copyright holder nor the names of its contributors
--    may be used to endorse or promote products derived from this software
--    without specific prior written permission.
--
-- THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
-- AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
-- IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
-- DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE
-- FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
-- DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
-- SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
-- CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
-- OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
-- OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.

library ieee;
	use ieee.std_logic_1164.all;
	use ieee.numeric_std.all;

entity sega_decode is
	port (
		I_DEC    : in  std_logic; -- '0' passes I_D on undecoded
		I_CK     : in  std_logic;
		--
		I_A      : in  std_logic_vector(6 downto 0); -- M1_n, A12, A8, A4, A0, D5, D3
		I_D      : in  std_logic_vector(7 downto 0);
		O_D      : out std_logic_vector(7 downto 0)
	);
end entity;

architecture rtl of sega_decode is
	type row_t is array (0 to 3) of std_logic_vector(7 downto 0);
	type table_t is array (0 to 31) of row_t;
	-- MAME's table, its opcode rows first and then its data rows. A12 A8 A4 A0 count up.
	constant CONVERT : table_t := (
		-- opcode
		(x"A0", x"80", x"A8", x"88"),
		(x"28", x"A8", x"08", x"88"),
		(x"A0", x"80", x"20", x"00"),
		(x"08", x"28", x"88", x"A8"),
		(x"08", x"00", x"88", x"80"),
		(x"A0", x"80", x"20", x"00"),
		(x"A0", x"80", x"20", x"00"),
		(x"A0", x"80", x"20", x"00"),
		(x"88", x"80", x"08", x"00"),
		(x"88", x"80", x"08", x"00"),
		(x"08", x"28", x"88", x"A8"),
		(x"A0", x"80", x"A8", x"88"),
		(x"08", x"00", x"88", x"80"),
		(x"00", x"08", x"20", x"28"),
		(x"08", x"28", x"88", x"A8"),
		(x"08", x"00", x"88", x"80"),
		-- data
		(x"28", x"A8", x"08", x"88"),
		(x"A0", x"80", x"A8", x"88"),
		(x"A0", x"80", x"20", x"00"),
		(x"A0", x"80", x"A8", x"88"),
		(x"28", x"A8", x"08", x"88"),
		(x"08", x"00", x"88", x"80"),
		(x"A0", x"80", x"20", x"00"),
		(x"00", x"08", x"20", x"28"),
		(x"A0", x"80", x"20", x"00"),
		(x"00", x"08", x"20", x"28"),
		(x"08", x"28", x"88", x"A8"),
		(x"A0", x"80", x"20", x"00"),
		(x"88", x"80", x"08", x"00"),
		(x"88", x"80", x"08", x"00"),
		(x"08", x"28", x"88", x"A8"),
		(x"A0", x"80", x"20", x"00")
	);

	signal row    : unsigned(4 downto 0) := (others => '0');
	signal column : unsigned(1 downto 0) := (others => '0');
	signal value  : std_logic_vector(7 downto 0) := (others => '0');
begin
	decode : process (I_CK)
	begin
		if rising_edge(I_CK) then
			if I_DEC = '0' then
				O_D <= I_D;
			else
				row    <= unsigned(I_A(6 downto 2));
				column <= unsigned(I_A(1 downto 0) xor (I_D(7) & I_D(7)));
				value  <= CONVERT(to_integer(row))(to_integer(column));

				O_D <= I_D;
				O_D(7) <= value(7) xor I_D(7);
				O_D(5) <= value(5) xor I_D(7);
				O_D(3) <= value(3) xor I_D(7);
			end if;
		end if;
	end process;
end architecture;
