----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 03.12.2026 12:11:00
-- Design Name: 
-- Module Name: Temporizador_ADC_TB - Behavioral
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

entity Temporizador_ADC_TB is
--  Port ( );
end Temporizador_ADC_TB;

architecture Behavioral of Temporizador_ADC_TB is
component Temporizador_ADC is
generic ( N_MUESTREO : integer := 250 );  -- N = f_CLK / fs = 100 MHz / 400 kHz = 250. Cogemos 400 KHz para fs porque aplicando Nyquist, se pueden adquirir señales de hasta 200 kHz, la conversión con CS es de 960 ns y El t_quiet del AD74.. impone que N sea mayor o igual a 103.
Port ( CLK100    : in STD_LOGIC; -- reloj a 100 MHz
       nRST      : in STD_LOGIC; -- rst
       axi_start : in STD_LOGIC; -- habilitación desde el ARM (REG0)
       START     : out STD_LOGIC); -- conversión para el ADC_Controller
end component;

constant T_CLK : time := 10 ns;      -- reloj de la PL: 100 MHz
signal CLK100    : std_logic := '0';
signal nRST      : std_logic := '0';
signal axi_start : std_logic := '0';
signal START     : std_logic;

begin

UUT : Temporizador_ADC
generic map ( N_MUESTREO => 10 )  -- en simulación un pulso cada 100 ns
port map ( CLK100 => CLK100,
           nRST => nRST,
           axi_start => axi_start,
           START => START );

CLK100 <= not CLK100 after T_CLK/2;

P_stim : process
begin
-- reseteo la cuenta a 0 y START a 0
 nRST <= '0';
 wait for 10*T_CLK;
 nRST <= '1';
 wait for 5*T_CLK;

-- sin habilitar con el axi_start a 0 para que la cuenta no avance
 wait for 20*T_CLK;

-- habilitado y tendriamos un pulso de START de 10 ns cada 10 ciclos que son (10*10 = 100 ns)
 axi_start <= '1';
 wait for 35*T_CLK;

-- se deshabilita a mitad de cuenta para que la cuenta vuelva a 0
 axi_start <= '0';
 wait for 10*T_CLK;

-- habilitado otra vez y se empieza a contar desde 0
 axi_start <= '1';
 wait for 25*T_CLK;

-- reset (asíncrono) a mitad de cuenta con cuenta a 0
 nRST <= '0';
 wait for 3*T_CLK;
 nRST <= '1';
 wait for 20*T_CLK;
 wait;
end process;
end Behavioral;
