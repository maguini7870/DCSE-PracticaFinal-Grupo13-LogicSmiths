----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10.11.2026 18:47:45
-- Design Name: 
-- Module Name: DetFlanco - Behavioral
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity DetFlanco is
    Port ( clk100 : in STD_LOGIC;
           nRST : in STD_LOGIC;
           DONE : in STD_LOGIC; -- Es el que viene del DAC_Controller
           enCnt : out STD_LOGIC); -- Es el pulso de 1 ciclo al detectar el flanco
end DetFlanco;

-- dos biestables tipo d en cascada con compuerta AND (reciclado de la práctica 1)
architecture Behavioral of DetFlanco is
 signal rg1: std_logic;
 signal rg2 : std_logic;

begin
process (nRST, clk100)
  begin
    if
        nRST = '0' then -- RST asíncrono activo por nivel bajo
        rg1 <= '0';
        rg2 <= '0';
        elsif clk100'event and clk100 = '1' then
        rg1 <= DONE; -- DONE lo retrasamos 1 ciclo
        rg2 <= rg1; -- DONE lo retrasamos 2 ciclo
        end if;
end process;
        
 enCnt <= rg1 and not (rg2);   -- pulso de 1 ciclo al subir 'DONE1' en que DONE acaba de subir        

end Behavioral;
