----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 13.12.2026 12:53:42
-- Design Name: 
-- Module Name: Deteccion_De_Picos_ADC_Av2 - Behavioral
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

entity Deteccion_De_Picos_ADC_Av2 is
generic ( K : integer := 16 ); -- Reusamos nuestro MAV con N = 2^K muestras. En placa K = 16 (164 ms). En simulacion K = 2 (N = 4).
Port ( CLK100  : in  STD_LOGIC; -- reloj a 100 MHz
       nRST    : in  STD_LOGIC; -- rst asincrono activo a nivel bajo
       DRDY    : in  STD_LOGIC; -- pulso de 1 ciclo para una muestra nueva
       DATA_in : in  STD_LOGIC_VECTOR(11 downto 0); -- muestra completa del ADC_Controller
       MAXIMO  : out STD_LOGIC_VECTOR(11 downto 0); -- max de la última ventana
       MINIMO  : out STD_LOGIC_VECTOR(11 downto 0)); -- min de la última ventana
end Deteccion_De_Picos_ADC_Av2;

architecture Behavioral of Deteccion_De_Picos_ADC_Av2 is

-- Declaración de señales:

-- Max y min de la ventana en curso. El max empezará en 0 y el min en 4095, para que la primera muestra de la ventana sustituya a los dos.
signal max_act : unsigned(11 downto 0);
signal min_act : unsigned(11 downto 0);

-- Max y min contando tambien la muestra actual como si fuera la "suma" de nuestro MAV_ADC).
signal max_sig : unsigned(11 downto 0);
signal min_sig : unsigned(11 downto 0);

signal n_muestras : integer range 0 to 2**K - 1; -- Muestras ya leídas en la ventana actual que van de 0 a N-1.

begin

-- Usamos comparadores para que si la muestra nueva supera al max o baja del min, sea sustituida.
max_sig <= unsigned(DATA_in) when unsigned(DATA_in) > max_act else max_act;
min_sig <= unsigned(DATA_in) when unsigned(DATA_in) < min_act else min_act;

process (nRST, CLK100)
begin
    if nRST = '0' then -- rst asincrono
        max_act    <= (others => '0');
        min_act    <= (others => '1');
        n_muestras <= 0;
        MAXIMO     <= (others => '0');
        MINIMO     <= (others => '0');
    elsif CLK100'event and CLK100 = '1' then
        if DRDY = '1' then  -- solo ocurre con una muestra nueva
            if n_muestras = 2**K - 1 then -- es la última muestra de la ventana
                MAXIMO     <= std_logic_vector(max_sig); -- incluye la última muestra
                MINIMO     <= std_logic_vector(min_sig);
                max_act    <= (others => '0'); -- empieza una ventana nueva
                min_act    <= (others => '1');
                n_muestras <= 0;
            else
                max_act    <= max_sig;
                min_act    <= min_sig;
                n_muestras <= n_muestras + 1;
            end if;
        end if;
    end if;
end process;

end Behavioral;