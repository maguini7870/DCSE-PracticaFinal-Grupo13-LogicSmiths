----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 28.10.2026 17:19:07
-- Design Name: 
-- Module Name: ShiftRegister - Behavioral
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

entity ShiftRegister is
    Port ( DATA1 : in STD_LOGIC_VECTOR(11 downto 0);
           D1 : out STD_LOGIC;
           LoadData : in STD_LOGIC;
           enShift : in STD_LOGIC;
           clkDiv : in STD_LOGIC;
           nRST : in STD_LOGIC);   -- se añade extra un reset asincrono activo a nivel bajo
end ShiftRegister;

architecture Behavioral of ShiftRegister is

signal reg : std_logic_vector(15 downto 0); -- el alor inicial lo fija el reset

begin
process (nRST, clkDiv)
begin 
    if nRST = '0' then
        reg <= (others => '0'); -- reset asincrono
    elsif clkDiv'event and clkDiv = '1' then -- activo por flanco de subida
       if LoadData = '1' then
        reg <= "0000" & DATA1;  -- carga paralela
        elsif enShift = '1' then
        reg <= reg(14 downto 0) & '0'; -- desplaza a la izquierda
     end if;
  end if;    
end process;  
D1 <= reg(15); -- salida serie (MSB)
end Behavioral;
