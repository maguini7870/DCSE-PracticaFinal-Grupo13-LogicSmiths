----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 03.12.2026 12:36:29
-- Design Name: 
-- Module Name: reg_DATA_ADC - Behavioral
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

entity reg_DATA_ADC is
Port ( CLK100   : in STD_LOGIC; -- clk a 100 MHz
       nRST     : in STD_LOGIC;  -- reset asíncrono activo a nivel bajo
       DRDY     : in STD_LOGIC; -- dato de habilitación de carga
       DATA_in  : in STD_LOGIC_VECTOR(11 downto 0); -- DATA del ADC_Controller (cambia durante la conversión)
       DATA_out : out STD_LOGIC_VECTOR(11 downto 0)); -- última muestra completa (la que lee el ARM)
end reg_DATA_ADC;

architecture Behavioral of reg_DATA_ADC is

begin
process (nRST, CLK100)
begin
    if nRST = '0' then -- reset asíncrono
        DATA_out <= (others => '0'); -- la muestra guardada pasa a 0
    elsif CLK100'event and CLK100 = '1' then
        if DRDY = '1' then -- se carga
            DATA_out <= DATA_in; -- si es '0' se mantiene el valor anterior
        end if;       
    end if;
end process;
end Behavioral;
