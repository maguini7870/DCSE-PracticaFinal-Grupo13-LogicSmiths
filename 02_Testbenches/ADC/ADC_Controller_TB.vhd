----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 02.12.2026 16:27:27
-- Design Name: 
-- Module Name: ADC_Controller_TB - Behavioral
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

entity ADC_Controller_TB is
--  Port ( );
end ADC_Controller_TB;

architecture Behavioral of ADC_Controller_TB is

component ADC_Controller is
generic ( DIV : integer := 6 ); -- El ADC permite solo 20 MHZ, como el CLK100 va a 100MHZ, hacemos 100 MHZ / 6 = 16,67 MHz
Port ( 
    CLK100 : in STD_LOGIC;
    nRST : in STD_LOGIC;
    DATA : out STD_LOGIC_VECTOR(11 downto 0);
    START : in STD_LOGIC;
    SDATA  : in STD_LOGIC;
    DRDY   : out STD_LOGIC;
    CS     : out STD_LOGIC; 
    SCLK   : out STD_LOGIC);
end component;

constant T_CLK : time := 10 ns; -- periodo que usamos en el TB a modo de prueba para generar señal de reloj de simulacion y que viene definido en el guion.

 -- Declaracion de señales
signal CLK100 : std_logic := '0';
signal nRST   : std_logic := '0';
signal START  : std_logic := '0';
signal SDATA  : std_logic;
signal DATA   : std_logic_vector(11 downto 0);
signal DRDY   : std_logic;
signal CS     : std_logic;
signal SCLK   : std_logic;
signal MUESTRA : std_logic_vector(11 downto 0) := x"000";   -- lo usamos como entrada analógica ya convertida
signal reg_adc : std_logic_vector(15 downto 0) := (others => '0'); -- registro interno del chip con los 16 bits


begin

UUT : ADC_Controller
generic map ( DIV => 6 ) -- SCLK = 100 MHz / 6 = 16,67 MHz (menor que los 20 MHz permisibles, poor lo que es viable)
port map ( CLK100 => CLK100,
               nRST   => nRST,
               DATA   => DATA,
               START  => START,
               SDATA  => SDATA,
               DRDY   => DRDY,
               CS     => CS,
               SCLK   => SCLK );
               
CLK100 <= not CLK100 after T_CLK/2;

P_ADC : process (CS, SCLK)
begin
    if CS'event and CS = '0' then
        reg_adc <= "0000" & MUESTRA;
    elsif SCLK'event and SCLK = '0' and CS = '0' then
        reg_adc <= reg_adc(14 downto 0) & '0';
    end if;
end process;

-- El bit tarda 20 ns en aparecer (t3 y t4 del datasheet)
SDATA <= reg_adc(15) after 20 ns when CS = '0' else 'Z' after 20 ns;

P_stim : process
begin
-- Realizamos el rst asincrono activo a nivel bajo, y significa que CS = 1, SCLK = 1, DRDY = 0, DATA = 000
 nRST <= '0';
 wait for 10*T_CLK;
 nRST <= '1';
 wait for 5*T_CLK;

-- convertimos a "A5A" (2,14 V)
-- entrar en DATA (001, 002, 005, 00A hasta A5A). DRDY a 1.105 ns
 MUESTRA <= x"A5A";
 START <= '1';
 wait for 2*T_CLK;
 START <= '0';
 wait for 110*T_CLK;

-- 0xFFF. DRDY a 3.3 V a 2.225 ns
 MUESTRA <= x"FFF";
 START <= '1';
 wait for 2*T_CLK;
 START <= '0';
 wait for 110*T_CLK;

--  cero, 0x000 (0 V). DRDY a 3.345 ns
 MUESTRA <= x"000";
 START <= '1';
 wait for 2*T_CLK;
 START <= '0';
 wait for 110*T_CLK;

--  no involucramos el START y el ADC no convierte (CS se queda a 1)
 MUESTRA <= x"5A5";
 wait for 50*T_CLK;

-- forzamos reset en mitad de una conversión de 0x5A5
 START <= '1';
 wait for 2*T_CLK;
 START <= '0';
 wait for 40*T_CLK;
 nRST <= '0';
 wait for 5*T_CLK;
 nRST <= '1';
 wait for 5*T_CLK;

-- hjacemos una nueva conversión de 0x123 (media escala baja)
 MUESTRA <= x"123";
 START <= '1';
 wait for 2*T_CLK;
 START <= '0';
 wait;
 
end process;

end Behavioral;
