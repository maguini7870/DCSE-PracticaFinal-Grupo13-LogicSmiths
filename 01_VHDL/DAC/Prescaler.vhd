----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 28.10.2026 15:47:10
-- Design Name: 
-- Module Name: Prescaler - Behavioral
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

entity Prescaler is
generic ( DIV : integer := 4 ); -- El DAC permite solo 30 MHZ, como el CLK100 va a 100MHZ, hacemos 100 MHZ / 4 = 25 MHz
    Port ( CLK100 : in STD_LOGIC;
           nRST : in STD_LOGIC;
           clkDiv : out STD_LOGIC);
end Prescaler;

architecture Behavioral of Prescaler is
signal cuenta : integer range 0 to DIV-1;  -- sin valor inicial para que lo fije el reset
signal clkDiv_i : std_logic;
begin
process (nRST, CLK100)
begin
    if nRST = '0' then  -- Hacemos rst asincrono
        cuenta <= 0;
        clkDiv_i <= '0';
        elsif CLK100'event and CLK100 = '1' then
            if cuenta = DIV-1 then 
                cuenta <= 0;  -- cuenta se rst
             else
             cuenta <= cuenta + 1; -- sigue contando
             end if;
             
             if cuenta < DIV/2 then -- Primera parte de la cuenta (DC 50%)
                clkDiv_i <= '0';
             else
                clkDiv_i <= '1';  -- Segunda parte de la cuenta (DC 50%)
             end if;
         end if;
    end process;     
    
clkDiv <= clkDiv_i; -- asignamos la señal interna al puerto de salida    
end Behavioral;
