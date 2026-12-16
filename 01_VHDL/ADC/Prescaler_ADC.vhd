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

entity Prescaler_ADC is
generic ( DIV : integer := 6 ); -- El ADC permite solo 20 MHZ, como el CLK100 va a 100MHZ, hacemos 100 MHZ / 6 16,67 MHz (division entre nuumero impar no se puede)
    Port ( CLK100 : in STD_LOGIC;
           nRST : in STD_LOGIC;
           SCLK : out STD_LOGIC;
           enSCLK : in STD_LOGIC;    -- SCLK estará solo activo en el estado SHIFTING
           tick   : out STD_LOGIC);  -- para el fin de cuenta
end Prescaler_ADC;

architecture Behavioral of Prescaler_ADC is
signal cuenta : integer range 0 to DIV-1;  -- valor inicial lo fija el reset
signal SCLK_i : std_logic;
begin
process (nRST, CLK100)
begin
    if nRST = '0' then  -- Hacemos rst asincrono
        cuenta <= 0;
        SCLK_i <= '1'; -- ADC en '1'
        elsif CLK100'event and CLK100 = '1' then
            if enSCLK = '1' then
                 if cuenta = DIV-1 then  -- activamos SCLK
                 cuenta <= 0;  -- cuenta se rst
                 else
                 cuenta <= cuenta + 1; -- sigue contando
                 end if;   
            if cuenta < DIV/2 then -- Primera parte de la cuenta (DC 50%)
            SCLK_i <= '0';
            else
               SCLK_i <= '1';  -- Segunda parte de la cuenta (DC 50%)
            end if;
            else
            cuenta <= 0;
            SCLK_i <= '1';
            end if;
    end if;
end process;     
    
SCLK <= SCLK_i; -- asignamos la señal interna al puerto de salida    
tick <= '1' when (enSCLK = '1' and cuenta = 0) else '0';  -- Aplicamos when para el fin de cuenta
end Behavioral;
