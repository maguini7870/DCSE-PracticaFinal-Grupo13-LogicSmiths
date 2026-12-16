----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10.11.2026 18:49:20
-- Design Name: 
-- Module Name: Counter - Behavioral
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


-- Usamos el bloque Cuenta_decenas_seg del tema de Contadores en las diapos 19-26 (Contadores en cascada)
entity Counter is
    Generic ( addr_width : INTEGER := 14 ); -- 2^14 = 16384 = número de palabras de la RAM
    Port ( clk100 : in STD_LOGIC;
           nRST : in STD_LOGIC;
           enCnt : in STD_LOGIC; -- es el enable (viene del bloque de DetFlanco)
           addr_rd : out STD_LOGIC_VECTOR(addr_width-1 downto 0)); -- es la direccion de lectura de la RAM
end Counter;

architecture Behavioral of Counter is

 signal cont : unsigned(addr_width-1 downto 0);

begin

P_cnt_dcn_seg: Process (nRST, clk100)
begin
   if nRST = '0' then -- nRST asíncrono (nivel bajo)
      cont <= (others => '0');
   elsif clk100'event and clk100 = '1' then
      if enCnt = '1' then  -- el ENABLE
         cont <= cont + 1; -- solo cuenta si el enable esta a '1'
      end if;
   end if;
end process;

addr_rd <= std_logic_vector(cont);   -- la salida va a std_logic_vector para conectarla al addr_rd de la RAM

end Behavioral;
