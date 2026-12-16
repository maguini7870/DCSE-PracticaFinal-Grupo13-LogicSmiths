----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 02.12.2026 17:35:06
-- Design Name: 
-- Module Name: Temporizador_ADC - Behavioral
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


-- El ADC Controller va empaquetado como IP AXI-Lite: el ARM escribe START (REG0), espera DRDY y lee Data (REG1). Sin embargo, ese ritmo no es exacto, y no se puede poner una fs concreta en la memoria. Para ello, implementaremos un contador para que, en vez de que el ARM dé cada START, el ARM lo activa una vez y un contador da un pulso cada 250 ciclos.
entity Temporizador_ADC is
generic ( N_MUESTREO : integer := 250 );  -- N = f_CLK / fs = 100 MHz / 400 kHz = 250. Cogemos 400 KHz para fs porque aplicando Nyquist, se pueden adquirir señales de hasta 200 kHz, la conversión con CS es de 960 ns y El t_quiet del AD74.. impone que N sea mayor o igual a 103.
Port ( CLK100    : in STD_LOGIC; -- reloj a 100 MHz
       nRST      : in STD_LOGIC; -- rst
       axi_start : in STD_LOGIC; -- habilitación desde el ARM (REG0)
       START     : out STD_LOGIC); -- conversión para el ADC_Controller
end Temporizador_ADC;

architecture Behavioral of Temporizador_ADC is

signal cuenta : integer range 0 to N_MUESTREO-1; -- Cuenta de 0 a N-1: N estados y un pulso cada N ciclos. Usamos 8 bits del sintetizador (256 mayor que 250).

begin
process (nRST, CLK100)
begin

if nRST = '0' then -- rst asincrono
        cuenta <= 0;
    elsif CLK100'event and CLK100 = '1' then
        if axi_start = '1' then
            if cuenta = N_MUESTREO-1 then --habilitamos la cuenta y al llegar a N_MUESTREO-1 
                cuenta <= 0; -- vuelve al 0
            else
                cuenta <= cuenta + 1;
            end if;
        else
            cuenta <= 0;
        end if;
    end if;
end process;
START <= '1' when (axi_start = '1' and cuenta = N_MUESTREO-1) else '0';
-- en el fin de cuenta START sera '1'  durante el ciclo de N-1, siendo un pulso de 10 ns cada 2,5 us. Esto lo ve la FSM del ADC en el estado HOLD y arranca la conversion como si fuera el prescaler del ADC.

end Behavioral;
