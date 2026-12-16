----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 28.10.2026 15:52:31
-- Design Name: 
-- Module Name: Prescaler - Behavioral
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

entity Prescaler_ADC_TB is
end Prescaler_ADC_TB;

architecture Behavioral of Prescaler_ADC_TB is

component Prescaler_ADC
    generic ( DIV : integer := 6 );
    Port ( CLK100 : in  STD_LOGIC;
           nRST   : in  STD_LOGIC;
           SCLK  : out STD_LOGIC ;
           enSCLK : in STD_LOGIC;    -- SCLK estará solo activo en el estado SHIFTING 
           tick   : out STD_LOGIC);  -- para el fin de cuenta                         
end component;

constant T_CLK : time := 10 ns;      -- T_clk = 100 MHz

signal CLK100 : std_logic := '0';
signal nRST   : std_logic := '0';
signal enSCLK   : std_logic := '0';
signal SCLK : std_logic;
signal tick : std_logic;

begin

UUT : Prescaler_ADC
    generic map ( DIV => 6 )
    port map ( CLK100 => CLK100,
               nRST => nRST,
               SCLK  => SCLK,
               enSCLK => enSCLK,
               tick => tick);

CLK100 <= not CLK100 after T_CLK/2;

P_stim : process
begin
-- Reset inicial
nRST <= '0';
wait for 5*T_CLK;

-- sin rst pero SCLK sigue a '1'
nRST <= '1';
wait for 5*T_CLK;

-- Reset en marcha con clkDiv en alto por 3 periodos (18 ciclos) y SCLK a 16,67 MHz
enSCLK <= '1';
wait for 18*T_CLK;

-- SCLK vuelve a '1' y el contador a 0
enSCLK <= '0';
wait for 5*T_CLK;

-- se vuelve a habilitar y de paso arranca alineado
enSCLK <= '1';
wait for 8*T_CLK;

-- reset con SCLK activo provocando que SCLK pase a '1' inmediatamente
nRST <= '0';
wait for 3*T_CLK;

-- Se suelta el reset y vuelta a arrancar
nRST <= '1';
wait for 4*T_CLK;
enSCLK <= '0';
wait;
end process;

end Behavioral;