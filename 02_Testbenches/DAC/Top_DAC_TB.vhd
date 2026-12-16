----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11.11.2026 01:16:19
-- Design Name: 
-- Module Name: Top_DAC_TB - Behavioral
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

entity Top_DAC_TB is
--  Port ( );
end Top_DAC_TB;

architecture Behavioral of Top_DAC_TB is

component Top_DAC is
Port ( CLK100  : in  STD_LOGIC;
       nRST    : in  STD_LOGIC;
       wr_en   : in  STD_LOGIC; -- carga de la RAM sin AXI
       addr_wr : in  STD_LOGIC_VECTOR(13 downto 0);
       data_in : in  STD_LOGIC_VECTOR(11 downto 0);
       axi_start : in  STD_LOGIC;
       D1      : out STD_LOGIC;
       nSYNC   : out STD_LOGIC;
       CLK_OUT : out STD_LOGIC );
      

end component;

constant T_CLK : time := 10 ns; -- 100 MHz con periodo de 10 ns
 
signal CLK100  : std_logic := '0';
signal nRST    : std_logic := '0';
signal wr_en   : std_logic := '0';
signal addr_wr : std_logic_vector(13 downto 0) := (others => '0');
signal data_in : std_logic_vector(11 downto 0) := (others => '0');
signal D1      : std_logic;
signal nSYNC   : std_logic;
signal CLK_OUT : std_logic;
signal axi_start : std_logic := '0';




begin

UUT : Top_DAC
port map ( CLK100 => CLK100, 
           nRST => nRST, 
           wr_en => wr_en,
           addr_wr => addr_wr, 
           data_in => data_in,
           D1 => D1, 
           nSYNC => nSYNC, 
           CLK_OUT => CLK_OUT,
           axi_start => axi_start );

CLK100 <= not CLK100 after T_CLK/2;

P_stim : process
begin
-- cargar la senal en la RAM con 16 muestras
 nRST  <= '0';
 wr_en <= '0';
 axi_start <= '0';
 wait for 2*T_CLK;

 wr_en <= '1';  -- habilitamos escritura

 addr_wr <= std_logic_vector(to_unsigned(0, 14)); -- muestra 0 en direccion 0
 data_in <= x"000";
 wait for T_CLK;

 addr_wr <= std_logic_vector(to_unsigned(1, 14)); -- muestra 1 en direccion 1
 data_in <= x"111";
 wait for T_CLK;

 addr_wr <= std_logic_vector(to_unsigned(2, 14)); -- muestra 2 en direccion 2
 data_in <= x"222";
 wait for T_CLK;

 addr_wr <= std_logic_vector(to_unsigned(3, 14)); -- muestra 3 en direccion 3
 data_in <= x"333";
 wait for T_CLK;

 addr_wr <= std_logic_vector(to_unsigned(4, 14)); -- muestra 4 en direccion 4
 data_in <= x"444";
 wait for T_CLK;

 addr_wr <= std_logic_vector(to_unsigned(5, 14)); -- muestra 5 en direccion 5
 data_in <= x"555";
 wait for T_CLK;

 addr_wr <= std_logic_vector(to_unsigned(6, 14)); -- muestra 6 en direccion 6
 data_in <= x"666";
 wait for T_CLK;

 addr_wr <= std_logic_vector(to_unsigned(7, 14)); -- muestra 7 en direccion 7
 data_in <= x"777";
 wait for T_CLK;

 addr_wr <= std_logic_vector(to_unsigned(8, 14)); -- muestra 8 en direccion 8
 data_in <= x"888";
 wait for T_CLK;

 addr_wr <= std_logic_vector(to_unsigned(9, 14)); -- muestra 9 en direccion 9
 data_in <= x"999";
 wait for T_CLK;

 addr_wr <= std_logic_vector(to_unsigned(10, 14)); -- muestra 10 en direccion 10
 data_in <= x"AAA";
 wait for T_CLK;

 addr_wr <= std_logic_vector(to_unsigned(11, 14)); -- muestra 11 en direccion 11
 data_in <= x"BBB";
 wait for T_CLK;

 addr_wr <= std_logic_vector(to_unsigned(12, 14)); -- muestra 12 en direccion 12
 data_in <= x"CCC";
 wait for T_CLK;

 addr_wr <= std_logic_vector(to_unsigned(13, 14)); -- muestra 13 en direccion 13
 data_in <= x"DDD";
 wait for T_CLK;

 addr_wr <= std_logic_vector(to_unsigned(14, 14)); -- muestra 14 en direccion 14
 data_in <= x"EEE";
 wait for T_CLK;

 addr_wr <= std_logic_vector(to_unsigned(15, 14)); -- muestra 15 en direccion 15
 data_in <= x"FFF";
 wait for T_CLK;

 wr_en   <= '0';   -- fin
 addr_wr <= (others => '0');
 data_in <= (others => '0');
 wait for 2*T_CLK;

-- RST a '1' y reproduce la RAM cpn una muestra cada 720 ns
 nRST <= '1';
 wait for 3 us;

-- puerta OR: al acabar la trama en curso, la FSM espera en SyncData hasta que axi_start baja y despues sigue con la muestra siguiente
 axi_start <= '1';
 wait for 2 us;
 axi_start <= '0';
 wait for 1 us;

-- reset a a mitad y se comienza todo de nuevo
 nRST <= '0';
 wait for 200 ns;
 nRST <= '1';
 wait;
end process;

end behavioral;
