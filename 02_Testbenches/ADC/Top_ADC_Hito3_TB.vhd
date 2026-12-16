----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 08.12.2026 21:40:15
-- Design Name: 
-- Module Name: Top_ADC_Hito3_Av2_TB - Behavioral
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

entity Top_ADC_Hito3_Av2_TB is
--  Port ( );
end Top_ADC_Hito3_Av2_TB;

architecture Behavioral of Top_ADC_Hito3_Av2_TB is

component Top_ADC is
generic ( K_MAV   : integer := 16;
          P_FREC  : integer := 4;
          CNT_MAX : integer := 2**24 - 1 );
Port ( CLK100    : in  STD_LOGIC;
       nRST      : in  STD_LOGIC;
       axi_start : in  STD_LOGIC;
       SDATA     : in  STD_LOGIC;
       CS        : out STD_LOGIC;
       SCLK      : out STD_LOGIC;
       DATA_out  : out STD_LOGIC_VECTOR(11 downto 0);
       MAV       : out STD_LOGIC_VECTOR(11 downto 0);
       MUESTRAS  : out STD_LOGIC_VECTOR(23 downto 0);
       MAXIMO    : out STD_LOGIC_VECTOR(11 downto 0);
       MINIMO    : out STD_LOGIC_VECTOR(11 downto 0));
end component;

-- Declaracion de señales
signal CLK100    : std_logic := '0';
signal nRST      : std_logic := '0';
signal axi_start : std_logic := '0';
signal SDATA     : std_logic;
signal CS        : std_logic;
signal SCLK      : std_logic;
signal DATA_out  : std_logic_vector(11 downto 0);
signal MAV       : std_logic_vector(11 downto 0);
signal MUESTRAS  : std_logic_vector(23 downto 0);
signal MAXIMO    : std_logic_vector(11 downto 0);   -- avanzado 2
signal MINIMO    : std_logic_vector(11 downto 0);   -- avanzado 2

-- Modelo del AD7476A de clase donde MUESTRA es la tension de entrada ya convertida a codigo
signal MUESTRA : std_logic_vector(11 downto 0) := x"000";
signal reg_adc : std_logic_vector(15 downto 0) := x"0000";

constant T_CLK : time := 10 ns; -- 100 MHz

begin

UUT : Top_ADC
generic map (K_MAV => 2, P_FREC => 1, CNT_MAX => 12 ) -- en placa serían 16, 4 y 2^24-1
port map ( CLK100    => CLK100,
           nRST      => nRST,
           axi_start => axi_start,
           SDATA     => SDATA,
           CS        => CS,
           SCLK      => SCLK,
           DATA_out  => DATA_out,
           MAV       => MAV,
           MUESTRAS  => MUESTRAS ,
           MAXIMO    => MAXIMO,
           MINIMO    => MINIMO );
           

-- reloj de 100 MHz
P_CLK : process
begin
    CLK100 <= '0';
    wait for T_CLK/2;
    CLK100 <= '1';
    wait for T_CLK/2;
end process;

-- registro interno del ADC: con CS = 1 carga los 4 ceros y la muestra
-- con CS = 1 carga "0000" y MUESTRA; con CS = 0 desplaza en cada bajada de SCLK.
P_ADC : process (CS, SCLK, MUESTRA)
begin
    if CS = '1' then
        reg_adc <= "0000" & MUESTRA;
    elsif SCLK'event and SCLK = '0' then
        reg_adc <= reg_adc(14 downto 0) & '0';
    end if;
end process;
SDATA <= reg_adc(15) after 20 ns when CS = '0' else 'Z' after 20 ns;

-- Declaracion de estimulos
P_ESTIMULOS : process
begin
-- Rst y habilitacion con REG0 = 1
nRST <= '0';
wait for 100 ns;
nRST <= '1';
wait for 100 ns;
axi_start <= '1'; -- el temporizador da un START cada 2,5 us

-- cuadrada de 4 muestras por periodo (dos de 3000 y dos de 1000)
-- MAV = (3000 + 3000 + 1000 + 1000) / 4 = 2000
--   Frecuencimetro: cruces en las muestras 0, 4 y 8.  MUESTRAS = 2 x 4 = 8
-- picos: MAXIMO = 3000 y MINIMO = 1000
MUESTRA <= x"BB8"; -- 3000
wait for 6300 ns; 
MUESTRA <= x"3E8"; -- 1000, MAV = 2000 a 11.155 ns
wait for 5000 ns; 
MUESTRA <= x"BB8";
wait for 5000 ns; 
MUESTRA <= x"3E8";
wait for 5000 ns;  
MUESTRA <= x"BB8"; -- MUESTRAS = 8
wait for 5000 ns;

-- sin señal, dejamos una continua de 1000
-- el MAV pasa a 1000 y tras 12 muestras sin cruces MUESTRAS = 0
-- MAXIMO = MINIMO = 1000 porque no hay amplitud
MUESTRA <= x"3E8";
wait for 31500 ns;

-- deshabilitamos (REG0 = 0), CS se queda a 1 y los resultados se mantienen
-- aunque cambie la entrada
axi_start <= '0';
MUESTRA <= x"FFF";
wait for 4000 ns; 

-- reset asincrono, todas las salidas a 0
nRST <= '0';
wait for 1000 ns; 
wait;
end process;

end Behavioral;
