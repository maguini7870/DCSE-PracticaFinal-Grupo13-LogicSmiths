----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10.11.2026 23:46:49
-- Design Name: 
-- Module Name: Registro - Behavioral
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

entity Registro is
    Port ( clk100 : in STD_LOGIC;
           nRST : in STD_LOGIC;
           enCnt : in STD_LOGIC;
           DONE : in STD_LOGIC; -- añadido extra. La FSM baja DONE 
           START : out STD_LOGIC);
end Registro;
-- Biestable D
architecture Behavioral of Registro is
begin
process(nRST, clk100)
begin
    if nRST = '0' then  -- RST asincrono (activo a nivel bajo)
        START <= '0';
    elsif clk100'event and clk100 = '1' then
        if enCnt = '1' then   -- se pide una muestra nueva. Activamos START, 1 ciclo despues de enCnt
            START <= '1';
        elsif DONE = '0' then -- la FSM ya ha salido de IDLE: START a 0
            START <= '0';
        end if;  
    end if;
end process;

end Behavioral;
