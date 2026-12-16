----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 08.12.2026 20:43:57
-- Design Name: 
-- Module Name: MAV_ADC - Behavioral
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
use IEEE.NUMERIC_STD.ALL;


-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity MAV_ADC is
generic ( K : integer := 16 );  -- N = 2^K muestras por ventana. En placa K = 16 (164 ms aprox). En simulacion ponemos K = 2 porque sino son demasiadas muetras.
Port ( CLK100  : in  STD_LOGIC; -- reloj a 100 MHz
       nRST    : in  STD_LOGIC; -- reset asincrono activo a nivel bajo
       DRDY    : in  STD_LOGIC;  -- pulso de 1 ciclo: hay muestra nueva
       DATA_in : in  STD_LOGIC_VECTOR(11 downto 0); -- muestra completa del ADC_Controller
       MAV     : out STD_LOGIC_VECTOR(11 downto 0));-- MAV de la ultima ventana (REG2)
end MAV_ADC;

architecture Behavioral of MAV_ADC is

-- el acumulador necesita 12 + K bits para que no se desborde
-- con K = 16 son 28 bits
signal acum : unsigned(11+K downto 0);
-- Suma de la muestra actual con lo acumulado (combinacional).
signal suma : unsigned(11+K downto 0);
-- Muestras ya acumuladas en la ventana actual: de 0 a N-1.
signal n_muestras : integer range 0 to 2**K - 1;

begin

-- acumulado + muestra nueva (ampliada a 12+K bits)
suma <= acum + resize(unsigned(DATA_in), 12+K);

process (nRST, CLK100)
begin
    if nRST = '0' then -- rst asincrono
        acum       <= (others => '0');
        n_muestras <= 0;
        MAV        <= (others => '0');
    elsif CLK100'event and CLK100 = '1' then
        if DRDY = '1' then  -- solo se da si llega una muestra nueva
            if n_muestras = 2**K - 1 then -- es la ultima muestra de la ventana
                MAV <= std_logic_vector(suma(11+K downto K)); -- dividimos entre 2^K quitando los K bits de abajo
                acum <= (others => '0'); -- empieza una ventana nueva
                n_muestras <= 0;
            else
                acum <= suma; -- acumulador
                n_muestras <= n_muestras + 1;
            end if;
        end if;
    end if;
end process;

end Behavioral;