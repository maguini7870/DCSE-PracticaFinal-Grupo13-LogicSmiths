----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 13.12.2026 12:59:53
-- Design Name: 
-- Module Name: Deteccion_De_Picos_ADC_Av2_TB - Behavioral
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

entity Deteccion_De_Picos_ADC_Av2_TB is
--  Port ( );
end Deteccion_De_Picos_ADC_Av2_TB;

architecture Behavioral of Deteccion_De_Picos_ADC_Av2_TB is

component Deteccion_De_Picos_ADC_Av2  is
generic ( K : integer := 16 );
Port ( CLK100  : in  STD_LOGIC;
       nRST    : in  STD_LOGIC;
       DRDY    : in  STD_LOGIC;
       DATA_in : in  STD_LOGIC_VECTOR(11 downto 0);
       MAXIMO  : out STD_LOGIC_VECTOR(11 downto 0);
       MINIMO  : out STD_LOGIC_VECTOR(11 downto 0));
end component;

-- Declaracion de señales
signal CLK100  : std_logic := '0';
signal nRST    : std_logic := '0';
signal DRDY    : std_logic := '0';
signal DATA_in : std_logic_vector(11 downto 0) := x"000";
signal MAXIMO  : std_logic_vector(11 downto 0);
signal MINIMO  : std_logic_vector(11 downto 0);

constant T_CLK : time := 10 ns; -- 100 MHz

begin

UUT : Deteccion_De_Picos_ADC_Av2 
generic map ( K => 2 )  -- ventana de 4 muestras para no esperar las 65536 de la placa
port map ( CLK100  => CLK100,
           nRST    => nRST,
           DRDY    => DRDY,
           DATA_in => DATA_in,
           MAXIMO  => MAXIMO,
           MINIMO  => MINIMO );

-- reloj de 100 MHz
P_CLK : process
begin
    CLK100 <= '0';
    wait for T_CLK/2;
    CLK100 <= '1';
    wait for T_CLK/2;
end process;

-- DRDY: pulso de 10 ns cada 50 ns (como si el ADC sacara una muestra cada 50 ns)
P_DRDY : process
begin
    DRDY <= '0';
    wait for 40 ns;
    DRDY <= '1';
    wait for 10 ns;
end process;

-- Declaración de estímulos
P_ESTIMULOS : process
begin
-- reset inicial
nRST <= '0';
wait for 100 ns;
nRST <= '1';

-- picos en medio de la ventana, max = 3000 (BB8) y min = 100 (064)
DATA_in <= x"064"; 
wait for 50 ns;
DATA_in <= x"BB8"; 
wait for 50 ns;
DATA_in <= x"1F4";
wait for 50 ns;
DATA_in <= x"7D0";  
wait for 50 ns; -- a 295 ns max = BB8 y min = 064

-- el max (FFF) llega en la ultima muestra de la ventana y el min es 1000 (3E8). Lo de la ventana anterior ya no cuenta
DATA_in <= x"3E8"; 
wait for 50 ns;
DATA_in <= x"5DC";   
wait for 50 ns;
DATA_in <= x"4B0";
wait for 50 ns;
DATA_in <= x"FFF";  
wait for 50 ns;  -- max = FFF y min = 3E8

-- ahora el min es la ultima muestra, max = 2048 (800) y min = 0
DATA_in <= x"800";   -- 2048
wait for 150 ns;
DATA_in <= x"000";   -- 0
wait for 50 ns;      -- max = 800 y min = 000

-- forzamos reset a mitad de ventana despues de dos muestras de 4000,
-- max y min se ponen a 0 (asincrono) y esas muestras no cuentan
DATA_in <= x"FA0";  
wait for 100 ns;
nRST <= '0';      
wait for 20 ns;
nRST <= '1';         
DATA_in <= x"4D2"; -- 1234 en las 4 muestras siguientes
wait for 180 ns; -- a 995 ns max = min = 4D2, el 4000 no aparece

-- un periodo de sierra de 0 a 4095 en 4 muestras, max = FFF y min = 000 (escala completa)
DATA_in <= x"000";
wait for 50 ns;
DATA_in <= x"555";   
wait for 50 ns;
DATA_in <= x"AAA";   
wait for 50 ns;
DATA_in <= x"FFF";  
wait for 50 ns; -- max = FFF y min = 000

wait for 100 ns;
wait;
end process;

end Behavioral;