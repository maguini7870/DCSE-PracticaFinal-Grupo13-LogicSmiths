----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 08.12.2026 21:06:38
-- Design Name: 
-- Module Name: Frecuencimetro_ADC - Behavioral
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

entity Frecuencimetro_ADC is
generic ( UMBRAL  : integer := 2048; -- mitad de escala (1,65 V)
          HIST    : integer := 64; -- histeresis de 64 LSB (unos 50 mV) para que el ruido no de cruces falsos
          P       : integer := 4; -- se miden 2^P = 16 periodos
          CNT_MAX : integer := 2**24 - 1 ); -- si pasan 2^24 muestras sin cruces (unos 42 s) damos 0, sin señal
Port ( CLK100   : in  STD_LOGIC; -- reloj a 100 MHz
       nRST     : in  STD_LOGIC; -- rst asincrono activo a nivel bajo
       DRDY     : in  STD_LOGIC; -- pulso de 1 ciclo para una muestra nueva
       DATA_in  : in  STD_LOGIC_VECTOR(11 downto 0); -- muestra del ADC_Controller
       MUESTRAS : out STD_LOGIC_VECTOR(23 downto 0)); -- muestras en 2^P periodos (será REG3)
end Frecuencimetro_ADC;

architecture Behavioral of Frecuencimetro_ADC is

signal x  : integer range 0 to 4095; -- muestra como número
signal nivel  : std_logic; -- salida del comparador con histeresis
signal cruce  : std_logic; -- '1' si esta muestra hace subir la señal 'nivel'
signal sincronizado : std_logic; -- '1' cuando ya se ha visto el primer cruce
signal cnt  : integer range 0 to CNT_MAX; -- muestras desde el inicio de la medida
signal periodos : integer range 0 to 2**P - 1;  -- periodos completados en la medida

begin

x <= to_integer(unsigned(DATA_in));

-- Cruce de subida: el comparador esta abajo y la muestra supera el umbral alto
cruce <= '1' when (nivel = '0' and x > UMBRAL + HIST) else '0';

process (nRST, CLK100)
begin
    if nRST = '0' then  -- rst asincrono
        nivel <= '0';
        sincronizado <= '0';
        cnt <= 0;
        periodos <= 0;
        MUESTRAS <= (others => '0');
    elsif CLK100'event and CLK100 = '1' then
        if DRDY = '1' then -- todo ocurre solo si muestra es nueva

-- Comparador con histeresis
            if x > UMBRAL + HIST then
                nivel <= '1';
            elsif x < UMBRAL - HIST then
                nivel <= '0';
            end if;

-- Medida del periodo
            if sincronizado = '1' and cnt = CNT_MAX then
-- Si hemasiadas muestras sin completar la medida, entonces no registra la señal
                MUESTRAS     <= (others => '0');
                sincronizado <= '0';
                cnt          <= 0;
                periodos     <= 0;
            elsif cruce = '1' then
                if sincronizado = '0' then
-- Primer cruce: empieza la medida en esta muestra
                    sincronizado <= '1';
                    cnt          <= 0;
                    periodos     <= 0;
                elsif periodos = 2**P - 1 then
-- Se completan 2^P periodos y las muestras van desde el cruce inicial hasta este
                    MUESTRAS <= std_logic_vector(to_unsigned(cnt + 1, 24));
                    cnt      <= 0; -- este cruce es el inicio de la siguiente medida 
                    periodos <= 0;
                else
                    periodos <= periodos + 1; -- se acumula
                    cnt      <= cnt + 1;
                end if;
            elsif sincronizado = '1' then
                cnt <= cnt + 1; -- muestra dentro de un periodo
            end if;

        end if;
    end if;
end process;

end Behavioral;
