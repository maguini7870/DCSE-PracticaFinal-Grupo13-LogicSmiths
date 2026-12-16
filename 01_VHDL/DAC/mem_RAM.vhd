----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 06.11.2026 18:26:32
-- Design Name: 
-- Module Name: mem_RAM - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.numeric_std.all;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity mem_RAM is
generic(
d_width : INTEGER := 12; --width of each data word (segun la práctica seran de 12 bits del DAC aunque en realidad de transmiten en 16 bits)
addr_width : INTEGER := 14); --number of data words the memory can store (2^14 = 16384 palabras)

    Port ( clk : in STD_LOGIC; --system clock
           wr_en : in STD_LOGIC;  --write enable
           addr_rd : in STD_LOGIC_VECTOR(addr_width-1 DOWNTO 0); -- RANGE 0 TO size-1; --address to read
           addr_wr : in STD_LOGIC_VECTOR(addr_width-1 DOWNTO 0); -- RANGE 0 TO size-1; --address to write
           data_in : in STD_LOGIC_VECTOR(d_width-1 DOWNTO 0); --input data to write
           data_out : out STD_LOGIC_VECTOR(d_width-1 DOWNTO 0)
           ); --output data read
end mem_RAM; 

architecture Behavioral of mem_RAM is

TYPE memory IS ARRAY((2**addr_width)-1 DOWNTO 0) OF STD_LOGIC_VECTOR(d_width-1 DOWNTO 0);
SIGNAL ram : memory;

begin
process (clk)
begin

if(clk'EVENT AND clk = '1') then
            IF(wr_en = '1') then --write enable is asserted
                ram(TO_INTEGER(UNSIGNED(addr_wr))) <= data_in; --write input data into memory
            END IF;
            data_out <= ram(TO_INTEGER(UNSIGNED(addr_rd))); --output data at the stored address (lectura síncrona)
        END IF;
END PROCESS;
end Behavioral;