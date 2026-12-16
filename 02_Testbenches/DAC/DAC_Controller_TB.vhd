----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 06.11.2026 17:26:24
-- Design Name: 
-- Module Name: DAC_Controller_TB - Behavioral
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
USE ieee.numeric_std.all;


-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;


entity DAC_Controller_TB is
--  Port ( );
end DAC_Controller_TB;

architecture Behavioral of DAC_Controller_TB is

component DAC_Controller is
generic ( DIV : integer := 4 );
Port ( 
    CLK100 : in STD_LOGIC;
    nRST : in STD_LOGIC;
    DATA1 : in STD_LOGIC_VECTOR(11 downto 0);
    START : in STD_LOGIC;
    DONE : out STD_LOGIC;
    D1 : out STD_LOGIC;
    nSYNC : out STD_LOGIC;
    CLK_OUT : out STD_LOGIC);
end component;

signal CLK100 : std_logic := '0';
signal nRST : std_logic := '0';
signal START : std_logic := '0';
signal DATA1 : STD_LOGIC_VECTOR(11 downto 0):= x"A5A";
signal D1 : std_logic;
signal nSYNC : std_logic;
signal CLK_OUT : std_logic;
signal DONE : std_logic;

constant T_CLK : time := 10 ns;   -- periodo que usamos en el TB a modo de prueba para generar señal de reloj de simulacion.

begin

UUT : DAC_Controller
    generic map ( DIV => 4 )
    port map ( CLK100  => CLK100,
               nRST    => nRST,
               START   => START,
               DATA1   => DATA1,
               D1      => D1,
               CLK_OUT => CLK_OUT,
               nSYNC   => nSYNC,
               DONE    => DONE );
 
CLK100 <= not CLK100 after T_CLK/2;   -- Reloj de 100 MHz

-- Estimulos
P_estimulo : process
begin
-- CASO 0: 
nRST  <= '0'; -- reset inicial (nRST activo bajo)
START <= '0';     
wait for 100 ns;
nRST  <= '1';   -- liberamos el reset
wait for 60 ns;

-- CASO 1: START corto en el que enviamos una trama de 16 bits
START <= '1';
wait for 60 ns;
START <= '0';
wait for 200 ns;

-- CASO 2: DATA1 cambia en mitad de la trama y la trama en curso no se modifica porque el dato ya esta cargado
DATA1 <= x"FFF";
wait for 600 ns;  -- termina  (16*40 ns = 640 ns) y la FSM vuelve a IDLE

-- CASO 3: otra trama con un dato nuevo
START <= '1';
wait for 60 ns;
START <= '0';
wait for 800 ns;

-- CASO 4: START lo dejamos a '1' para ver que tras la trama la FSM espera en SyncData hasta que START baja
DATA1 <= x"000";  -- todo ceros
START <= '1';
wait for 1000 ns;
START <= '0';
wait for 200 ns;

-- CASO 5: reset se produce a la mitad de una trama. nSYNC a '1' y la FSM a IDLE en el acto
DATA1 <= x"5A5";
START <= '1';
wait for 60 ns;
START <= '0';
wait for 300 ns;
nRST  <= '0';
wait for 100 ns;
nRST  <= '1';
wait for 100 ns;

-- CASO 6: tras el reset el bloque vuelve a funcionar
DATA1 <= x"123";
START <= '1';
wait for 60 ns;
START <= '0';
wait;  -- final
end process;

end Behavioral;