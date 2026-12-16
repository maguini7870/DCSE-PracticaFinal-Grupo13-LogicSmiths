----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11.11.2026 00:04:50
-- Design Name: 
-- Module Name: AddrCtrl_TB - Behavioral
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
use IEEE.NUMERIC_STD.ALL;


-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity AddrCtrl_TB is
--  Port ( );
end AddrCtrl_TB;

architecture Behavioral of AddrCtrl_TB is

component AddrCtrl
Generic ( addr_width : INTEGER := 14 );
Port ( clk100  : in  STD_LOGIC;
       nRST    : in  STD_LOGIC;
       DONE    : in  STD_LOGIC;
       addr_rd : out STD_LOGIC_VECTOR(addr_width-1 downto 0);
       START   : out STD_LOGIC );
end component;

constant addr_width : integer := 14;
constant T_CLK : time := 10 ns;   -- reloj del sistema: 100 MHz que es un periodo de 10 ns

signal clk100  : std_logic := '0';
signal nRST    : std_logic := '0';
signal DONE    : std_logic := '0';
signal addr_rd : std_logic_vector(addr_width-1 downto 0);
signal START   : std_logic;

begin

UUT : AddrCtrl
generic map ( addr_width => addr_width )
port map ( clk100 => clk100, 
           nRST => nRST, 
           DONE => DONE,
           addr_rd => addr_rd, 
           START => START );

-- Reloj de 100 MHz
clk100 <= not clk100 after T_CLK/2;

-- Estimulos
P_estimulos : process
 begin
-- reset inicial. con  DONE = 1 porque FSM esta en IDLE
nRST <= '0';
DONE <= '1';
wait for 3*T_CLK;

-- Al soltar el reset el DetFlanco ve DONE en '1' y START pasa a '1'
nRST <= '1';
wait for 3*T_CLK;
DONE <= '0';-- la FSM recoge START y empieza la trama, por lo que START vuelve a 0
wait for 10*T_CLK; -- trama dura 16+1 ciclos de clkDiv

-- DONE sube. La dirección aumenta +1. la FSM lo recoge en su siguiente flanco (40 ns despues) y baja DONE
DONE <= '1';
wait for 4*T_CLK;
DONE <= '0';
wait for 10*T_CLK;

-- START se mantiene a 1 y la direccion solo sube una vez
DONE <= '1';
wait for 15*T_CLK;
DONE <= '0';
wait for 10*T_CLK;

-- la direccion sube de una en una con 2 muestras seguidas
DONE <= '1';
wait for 4*T_CLK;
DONE <= '0';
wait for 10*T_CLK;
DONE <= '1';
wait for 4*T_CLK;
DONE <= '0';
wait for 10*T_CLK;

-- reset en mitad
DONE <= '1';
wait for 3*T_CLK;
nRST <= '0';
wait for 3*T_CLK;

-- al soltar el reset con DONE en '1'  vuelve a arrancar desde la direccion 0
nRST <= '1';
wait for 3*T_CLK;
DONE <= '0';
wait for 5*T_CLK;
wait; 
end process;

end Behavioral;
