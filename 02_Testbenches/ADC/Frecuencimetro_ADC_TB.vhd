----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 08.12.2026 21:19:38
-- Design Name: 
-- Module Name: Frecuencimetro_ADC_TB - Behavioral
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

entity Frecuencimetro_ADC_TB is
--  Port ( );
end Frecuencimetro_ADC_TB;

architecture Behavioral of Frecuencimetro_ADC_TB is

component Frecuencimetro_ADC is
generic ( UMBRAL  : integer := 2048;
          HIST    : integer := 64;
          P       : integer := 4;
          CNT_MAX : integer := 2**24 - 1 );
Port ( CLK100   : in  STD_LOGIC;
       nRST     : in  STD_LOGIC;
       DRDY     : in  STD_LOGIC;
       DATA_in  : in  STD_LOGIC_VECTOR(11 downto 0);
       MUESTRAS : out STD_LOGIC_VECTOR(23 downto 0));
end component;

-- Declaracion de señales:
signal CLK100   : std_logic := '0';
signal nRST     : std_logic := '0';
signal DRDY     : std_logic := '0';
signal DATA_in  : std_logic_vector(11 downto 0) := x"000";
signal MUESTRAS : std_logic_vector(23 downto 0);

constant T_CLK : time := 10 ns; -- 100 MHz

begin

UUT : Frecuencimetro_ADC
generic map ( UMBRAL => 2048, HIST => 64, P => 1, CNT_MAX => 30 )  -- en placa: P = 4, CNT_MAX = 2^24 - 1
port map ( CLK100   => CLK100,
           nRST     => nRST,
           DRDY     => DRDY,
           DATA_in  => DATA_in,
           MUESTRAS => MUESTRAS );

-- Reloj de 100 MHz con flancos de subida
P_CLK : process
begin
    CLK100 <= '0';
    wait for T_CLK/2;
    CLK100 <= '1';
    wait for T_CLK/2;
end process;

-- DRDY: pulso de 10 ns cada 50 ns
P_DRDY : process
begin
    DRDY <= '0';
    wait for 40 ns;
    DRDY <= '1';
    wait for 10 ns;
end process;

-- Declaracion de estimulos: cada muestra dura 50 ns (= 1 DRDY)
P_ESTIMULOS : process
begin
-- Reseteo inicial
nRST <= '0';
wait for 100 ns;
nRST <= '1';

-- Cuadrada de 5 muestras por periodo (2 altas de 3000 y 3 bajas de 1000).
-- Cruces de subida en 145 (inicio de la medida), 395 y 645 ns -> MUESTRAS = 2 x 5 = 10
DATA_in <= x"BB8"; -- 3000 (periodo 1)
wait for 100 ns;
DATA_in <= x"3E8"; -- 1000
wait for 150 ns;
DATA_in <= x"BB8"; -- 3000 (periodo 2)
wait for 100 ns;
DATA_in <= x"3E8"; -- 1000
wait for 150 ns;
DATA_in <= x"BB8"; -- 3000 (cruce que cierra la medida)
wait for 100 ns;
DATA_in <= x"3E8"; 
wait for 150 ns; -- 850 ns. En 645 ns: MUESTRAS = 10

-- Reset entre varios casos donde MUESTRAS vuelve a '0' al instante (asincrono)
nRST <= '0';
DATA_in <= x"000";  
wait for 50 ns;
nRST <= '1'; -- 900 ns

--  sierra de 6 muestras por periodo (0 -> 4095 y caida brusca), como la del DAC.
-- El cruce es la 4.a muestra (2460 > 2112) y la caida a 0 (< 1984) rearma el comparador.
-- Cruces en 1095, 1395 y 1695 ns -> MUESTRAS = 2 x 6 = 12
DATA_in <= x"000"; -- 0     (periodo 1)
wait for 50 ns;
DATA_in <= x"334";-- 820
wait for 50 ns;
DATA_in <= x"668"; -- 1640
wait for 50 ns;
DATA_in <= x"99C"; -- 2460  y ocurre el cruce
wait for 50 ns;
DATA_in <= x"CD0"; -- 3280
wait for 50 ns;
DATA_in <= x"FFF"; -- 4095
wait for 50 ns;
DATA_in <= x"000"; -- 0 (periodo 2)
wait for 50 ns;
DATA_in <= x"334";
wait for 50 ns;
DATA_in <= x"668";
wait for 50 ns;
DATA_in <= x"99C"; -- hay cruce
wait for 50 ns;
DATA_in <= x"CD0";
wait for 50 ns;
DATA_in <= x"FFF";
wait for 50 ns;
DATA_in <= x"000"; -- 0 (inicio del periodo 3)
wait for 50 ns;
DATA_in <= x"334";
wait for 50 ns;
DATA_in <= x"668";
wait for 50 ns;
DATA_in <= x"99C"; -- cruce que cierra la medida (1695 ns: MUESTRAS = 12)
wait for 50 ns;
DATA_in <= x"CD0";
wait for 50 ns;
DATA_in <= x"FFF";
wait for 50 ns; 

-- Reset entre casos
nRST <= '0';
DATA_in <= x"000";
wait for 50 ns;
nRST <= '1'; 

-- cuadrada de 5 muestras con ruido DENTRO de la banda de histeresis con un umbral simple de 2048
-- y en 2100 hay cruce falso. Con histeresis se ignoran y MUESTRAS = 2 x 5 = 10
DATA_in <= x"BB8"; -- 3000 -> cruce (inicio de la medida)
wait for 50 ns;
DATA_in <= x"7D0";
wait for 50 ns;
DATA_in <= x"3E8";
wait for 50 ns;
DATA_in <= x"834";
wait for 50 ns;
DATA_in <= x"3E8";
wait for 50 ns;
DATA_in <= x"BB8";
wait for 50 ns;
DATA_in <= x"7D0"; 
wait for 50 ns;
DATA_in <= x"3E8"; 
wait for 50 ns;
DATA_in <= x"834"; 
wait for 50 ns;
DATA_in <= x"3E8"; 
wait for 50 ns;
DATA_in <= x"BB8";  
wait for 50 ns;     
DATA_in <= x"3E8";
wait for 1700 ns;
wait;
end process;

end Behavioral;