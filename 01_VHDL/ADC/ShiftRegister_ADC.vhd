----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 28.10.2026 17:19:07
-- Design Name: 
-- Module Name: ShiftRegister_ADC - Behavioral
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

entity ShiftRegister_ADC is
    Port ( DATA : out STD_LOGIC_VECTOR(11 downto 0); -- 12 bits
           SDATA : in STD_LOGIC;
           tick : in STD_LOGIC;
           CLK100 : in STD_LOGIC;
           en_SCLK  : in STD_LOGIC;
           nRST : in STD_LOGIC); -- se añade extra un reset asincrono activo a nivel bajo
end ShiftRegister_ADC;

architecture Behavioral of ShiftRegister_ADC is

signal reg : std_logic_vector(15 downto 0); -- el valor inicial lo fija el reset

begin
process (nRST, CLK100)
begin 
    if nRST = '0' then
        reg <= (others => '0'); -- reset asincrono
    elsif CLK100'event and CLK100 = '1' then -- activo por flanco de subida
       if en_SCLK = '1'  and tick = '1' then
            reg <= reg(14 downto 0) & SDATA; -- bit por la derecha (MSB llega primero)
        end if;
    end if;    
end process;  
DATA  <= reg(11 downto 0);
end Behavioral;
