----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 03.12.2026 12:39:26
-- Design Name: 
-- Module Name: reg_DATA_ADC_TB - Behavioral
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

entity reg_DATA_ADC_TB is
--  Port ( );
end reg_DATA_ADC_TB;



architecture Behavioral of reg_DATA_ADC_TB is

component Reg_DATA_ADC is
    Port ( CLK100   : in STD_LOGIC;
           nRST     : in STD_LOGIC;
           DRDY     : in STD_LOGIC;
           DATA_in  : in STD_LOGIC_VECTOR(11 downto 0);
           DATA_out : out STD_LOGIC_VECTOR(11 downto 0));
end component;

constant T_CLK : time := 10 ns;      -- reloj de la PL: 100 MHz

signal CLK100   : std_logic := '0';
signal nRST     : std_logic := '0';
signal DRDY     : std_logic := '0';
signal DATA_in  : std_logic_vector(11 downto 0) := x"000";
signal DATA_out : std_logic_vector(11 downto 0);

begin

UUT : Reg_DATA_ADC
port map ( CLK100   => CLK100,
           nRST     => nRST,
           DRDY     => DRDY,
           DATA_in  => DATA_in,
           DATA_out => DATA_out );

CLK100 <= not CLK100 after T_CLK/2;

P_stim : process
begin
-- reset para que DATA_out sea 0
 nRST <= '0';
 wait for 10*T_CLK;
 nRST <= '1';
 wait for 5*T_CLK;

-- conversión en curso con DRDY = 0. DATA_in coge valores intermedios y DATA_out se mantiene
 DATA_in <= x"001";
 wait for 2*T_CLK;
 DATA_in <= x"002";
 wait for 2*T_CLK;
 DATA_in <= x"005";
 wait for 2*T_CLK;

-- fin de conversión: DATA_in = A5A y obtenemos un pulso de DRDY de un ciclo. DATA_out = DATA_in
 DATA_in <= x"A5A";
 DRDY <= '1';
 wait for T_CLK;
 DRDY <= '0';
 wait for 5*T_CLK;

--nueva conversión (DRDY = 0) con valores intermedios 4B4, 968  y DATA_out se mantiene
 DATA_in <= x"4B4";
 wait for 2*T_CLK;
 DATA_in <= x"968";
 wait for 2*T_CLK;

-- fin de conversión con FFF y DATA_out replica el valor
 DATA_in <= x"FFF";
 DRDY <= '1';
 wait for T_CLK;
 DRDY <= '0';
 wait for 5*T_CLK;

-- reset (asíncrono) para DATA_out sea 0 , aunque DATA_in sea aun = FFF
 nRST <= '0';
 wait for 3*T_CLK;
 nRST <= '1';
 wait for 5*T_CLK;

-- tras el reset, nueva muestra 123 y DATA_out lo replica
 DATA_in <= x"123";
 DRDY <= '1';
 wait for T_CLK;
 DRDY <= '0';
 wait;  
end process;

end Behavioral;
