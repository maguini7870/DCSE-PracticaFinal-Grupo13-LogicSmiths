----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 06.11.2026 18:39:15
-- Design Name: 
-- Module Name: mem_RAM_TB - Behavioral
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

entity mem_RAM_TB is
--  Port ( );
end mem_RAM_TB;

architecture Behavioral of mem_RAM_TB is
component mem_RAM is
  GENERIC( d_width : INTEGER := 12; addr_width : INTEGER := 14);
  Port ( clk      : in STD_LOGIC;
         wr_en    : in STD_LOGIC;
         addr_rd  : in STD_LOGIC_VECTOR(addr_width-1 DOWNTO 0);
         addr_wr  : in STD_LOGIC_VECTOR(addr_width-1 DOWNTO 0);
         data_in  : in STD_LOGIC_VECTOR(d_width-1 DOWNTO 0);
         data_out : out STD_LOGIC_VECTOR(d_width-1 DOWNTO 0));
end component;
 
signal clk      : STD_LOGIC := '0';
signal wr_en    : STD_LOGIC := '0';
signal addr_rd  : STD_LOGIC_VECTOR(13 downto 0) := (others => '0');
signal addr_wr  : STD_LOGIC_VECTOR(13 downto 0) := (others => '0');
signal data_in  : STD_LOGIC_VECTOR(11 downto 0) := (others => '0');
signal data_out : STD_LOGIC_VECTOR(11 downto 0);
 
constant T_CLK : time := 10 ns;   -- 100 MHz (reloj del sistema)
 
begin
 
UUT : mem_RAM
generic map ( d_width => 12, 
              addr_width => 14 )
port map ( clk => clk,
           wr_en => wr_en, 
           addr_rd => addr_rd, 
           addr_wr => addr_wr,
           data_in => data_in, 
           data_out => data_out );

clk <= not clk after T_CLK/2;   -- reloj que cuenta

-- Estimulos
P_estimulo : process
begin

-- Realizamos la lectura de una celda sin escribir

addr_rd <= std_logic_vector(to_unsigned(5, 14));
    
-- metemos 3 valores en las direcciones 0, 1, 2 y la ultima de 16383

wr_en   <= '1';
addr_wr <= std_logic_vector(to_unsigned(0, 14));
data_in <= x"A5A"; wait for T_CLK;
addr_wr <= std_logic_vector(to_unsigned(1, 14));     
data_in <= x"123"; wait for T_CLK;
addr_wr <= std_logic_vector(to_unsigned(2, 14));     
data_in <= x"FFF"; wait for T_CLK;
addr_wr <= std_logic_vector(to_unsigned(16383, 14)); 
data_in <= x"5A5"; wait for T_CLK;

wr_en   <= '0';

wait for T_CLK;

-- leemos esas direcciones. Hay que tener en cuenta que la salida sale 1 ciclo despues del cambio
addr_rd <= std_logic_vector(to_unsigned(0, 14));     
wait for 2*T_CLK;
addr_rd <= std_logic_vector(to_unsigned(1, 14));     
wait for 2*T_CLK;
addr_rd <= std_logic_vector(to_unsigned(2, 14));     
wait for 2*T_CLK;
addr_rd <= std_logic_vector(to_unsigned(16383, 14)); 
wait for 2*T_CLK;
 
-- con wr_en = 0 no se escribe aunque cambien addr_wr y data_in
addr_wr <= std_logic_vector(to_unsigned(1, 14));     
data_in <= x"000"; wait for 2*T_CLK;
addr_rd <= std_logic_vector(to_unsigned(1, 14));     
wait for 2*T_CLK;   -- debe seguir saliendo 123

-- sobreescribimos la direccion 2 (FFF a ABC)
    wr_en   <= '1';
    addr_wr <= std_logic_vector(to_unsigned(2, 14));     
    data_in <= x"ABC"; wait for T_CLK;
    wr_en   <= '0';
    addr_rd <= std_logic_vector(to_unsigned(2, 14));     
    wait for 2*T_CLK;   -- debe salir ABC

-- escribimos y leemos a la vez en direcciones distintas
    wr_en   <= '1';
    addr_wr <= std_logic_vector(to_unsigned(3, 14));     
    data_in <= x"777";
    addr_rd <= std_logic_vector(to_unsigned(0, 14));     
    wait for T_CLK; -- sale A5A
    wr_en   <= '0';
    addr_rd <= std_logic_vector(to_unsigned(3, 14));     
    wait for 2*T_CLK;  -- debe salir 777

-- escribimos y leemos la MISMA direccion en el mismo flanco.
    wr_en   <= '1';
    addr_wr <= std_logic_vector(to_unsigned(4, 14));     
    data_in <= x"321";
    addr_rd <= std_logic_vector(to_unsigned(4, 14));     
    wait for T_CLK;     -- sale UUU (valor antiguo)
    wr_en   <= '0';
    wait for 2*T_CLK;  -- en el flanco siguiente sale 321
 
    wait; -- fin de estimulos
end process;
 
end Behavioral;
