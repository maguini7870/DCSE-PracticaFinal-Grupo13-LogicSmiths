----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10.11.2026 23:53:08
-- Design Name: 
-- Module Name: AddrCtrl - Behavioral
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

entity AddrCtrl is
Generic ( addr_width : INTEGER := 14 );
Port ( clk100  : in  STD_LOGIC;
       nRST  : in  STD_LOGIC;
       DONE : in STD_LOGIC;
       addr_rd : out STD_LOGIC_VECTOR(addr_width-1 downto 0);
       START : out STD_LOGIC);
end AddrCtrl;

architecture Behavioral of AddrCtrl is

component DetFlanco is
    Port ( clk100 : in STD_LOGIC;
           nRST : in STD_LOGIC;
           DONE : in STD_LOGIC; -- Es el que viene del DAC_Controller
           enCnt : out STD_LOGIC); -- Es el pulso de 1 ciclo al detectar el flanco
end component;

component Counter is
    Generic ( addr_width : INTEGER := 14 ); -- 2^14 = 16384 = número de palabras de la RAM
    Port ( clk100 : in STD_LOGIC;
           nRST : in STD_LOGIC;
           enCnt : in STD_LOGIC; -- es el enable (viene del bloque de DetFlanco)
           addr_rd : out STD_LOGIC_VECTOR(addr_width-1 downto 0)); -- es la direccion de lectura de la RAM
end component;

component Registro is
    Port ( clk100 : in STD_LOGIC;
           nRST : in STD_LOGIC;
           enCnt : in STD_LOGIC;
           DONE : in STD_LOGIC;     -- añadido extra. la FSM baja DONE cuando recoge START
           START : out STD_LOGIC);
end component;

signal enCnt_s : std_logic;

begin

U_DetFlanco : DetFlanco
    port map ( DONE => DONE,
               clk100 => clk100,
               nRST => nRST, 
               enCnt => enCnt_s );

U_Counter : Counter
        generic map ( addr_width => addr_width )
        port map ( clk100 => clk100, 
                   nRST => nRST, 
                   enCnt => enCnt_s, 
                   addr_rd => addr_rd );

U_Registro : Registro
        port map ( clk100 => clk100, 
                   nRST => nRST, 
                   enCnt => enCnt_s, 
                   DONE => DONE,
                   START => START );
end Behavioral;
