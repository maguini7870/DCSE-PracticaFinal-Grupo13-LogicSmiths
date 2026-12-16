----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 08.12.2026 20:58:12
-- Design Name: 
-- Module Name: MAV_ADC_TB - Behavioral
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

entity MAV_ADC_TB is
end MAV_ADC_TB;

architecture Behavioral of MAV_ADC_TB is

component MAV_ADC is
generic ( K : integer := 16 );
Port ( CLK100  : in  STD_LOGIC;
       nRST    : in  STD_LOGIC;
       DRDY    : in  STD_LOGIC;
       DATA_in : in  STD_LOGIC_VECTOR(11 downto 0);
       MAV     : out STD_LOGIC_VECTOR(11 downto 0));
end component;

-- Declaración de señales:
signal CLK100  : std_logic := '0';
signal nRST    : std_logic := '0';
signal DRDY    : std_logic := '0';
signal DATA_in : std_logic_vector(11 downto 0) := x"000";
signal MAV     : std_logic_vector(11 downto 0);

constant T_CLK : time := 10 ns; -- 100 MHz

begin

UUT : MAV_ADC
generic map ( K => 2 ) -- N = 2^2 = 4 muestras por ventana (en placa K = 16, como mencionamos en MAV_ADC)
port map ( CLK100  => CLK100,
           nRST    => nRST,
           DRDY    => DRDY,
           DATA_in => DATA_in,
           MAV     => MAV );

P_CLK : process
begin
    CLK100 <= '0';
    wait for T_CLK/2;
    CLK100 <= '1';
    wait for T_CLK/2;
end process;

-- DRDY: pulso de 10 ns cada 50 ns. El MAV lo ve en el flanco de subida.
P_DRDY : process
begin
    DRDY <= '0';
    wait for 40 ns;
    DRDY <= '1';
    wait for 10 ns;
end process;

-- Declaración de estimulos: cada muestra se cambia en un multiplo de 50 ns y se mantiene 50 ns
P_ESTIMULOS : process
begin
-- Rst inicial
nRST <= '0';
wait for 100 ns;
nRST <= '1';

-- ventana normal. (100 + 200 + 300 + 400) / 4 = 250 = 0x0FA
DATA_in <= x"064";   -- 100
wait for 50 ns;
DATA_in <= x"0C8";   -- 200
wait for 50 ns;
DATA_in <= x"12C";   -- 300
wait for 50 ns;
DATA_in <= x"190";   -- 400
wait for 50 ns;      -- en 295 ns: MAV = 0x0FA

-- fondo de escala. 4 x 4095 / 4 = 4095 = 0xFFF (el acumulador no desborda)
DATA_in <= x"FFF";
wait for 200 ns; -- en 495 ns: MAV = 0xFFF

-- truncamiento. (4095 + 4095 + 4095 + 4094) / 4 = 4094,75 -> 4094 = 0xFFE
-- (desplazar K bits descarta la parte fraccionaria: redondea hacia abajo, error < 1 LSB)
DATA_in <= x"FFF";
wait for 150 ns;
DATA_in <= x"FFE"; -- 4094
wait for 50 ns; -- en 695 ns: MAV = 0xFFE

-- reset a mitad de ventana. Entran dos muestras de 1000 y llega el reset:
-- MAV pasa de 0xFFE a 0 al instante (asincrono) y esas dos muestras se descartan.
DATA_in <= x"3E8"; -- 1000 (DRDY en 745 y 795 ns)
wait for 100 ns;
nRST <= '0';
wait for 20 ns;
nRST <= '1'; 
DATA_in <= x"7D0"; -- 2000 en las 4 muestras siguientes (845 a 995 ns)
wait for 180 ns; -- en 995 ns: MAV = 2000 = 0x7D0 (y no 1500: el reset borro el acumulado)

-- un periodo de una sierra 0 -> 4095 en 4 muestras.
-- (0 + 1365 + 2730 + 4095) / 4 = 2047,5 -> 2047 = 0x7FF (media escala, 1,65 V)
DATA_in <= x"000";
wait for 50 ns;
DATA_in <= x"555";   
wait for 50 ns;
DATA_in <= x"AAA";   
wait for 50 ns;
DATA_in <= x"FFF";  
wait for 50 ns; -- en 1195 ns: MAV = 0x7FF

-- Fin: sin cambios en la entrada, MAV mantiene el ultimo resultado hasta la siguiente ventana
wait for 100 ns;
wait;
end process;

end Behavioral;