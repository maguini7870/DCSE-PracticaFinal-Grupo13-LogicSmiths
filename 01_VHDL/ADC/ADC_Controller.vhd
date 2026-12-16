----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 28.10.2026 18:07:10
-- Design Name: 
-- Module Name: ADC_Controller - Behavioral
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

entity ADC_Controller is
generic ( DIV : integer := 6 ); -- El ADC permite solo 20 MHZ, como el CLK100 va a 100MHZ, hacemos 100 MHZ / 6 = 16,67 MHz
Port ( 
    CLK100 : in STD_LOGIC;
    nRST : in STD_LOGIC;
    DATA : out STD_LOGIC_VECTOR(11 downto 0);
    START : in STD_LOGIC;
    SDATA  : in STD_LOGIC;
    DRDY   : out STD_LOGIC;
    CS     : out STD_LOGIC;  -- ChipSelect a nivel bajo
     SCLK   : out STD_LOGIC);
end ADC_Controller;

architecture Behavioral of ADC_Controller is

 -- Declaración de COMPONENTES:
 
component Prescaler_ADC is
generic ( DIV : integer := 6 ); 
    Port ( CLK100 : in STD_LOGIC;  
           nRST : in STD_LOGIC;    
           SCLK : out STD_LOGIC;   
           enSCLK : in STD_LOGIC;  
           tick   : out STD_LOGIC);
           
end component;

component ShiftRegister_ADC is
    Port ( DATA : out STD_LOGIC_VECTOR(11 downto 0); -- 12 bits
           SDATA : in STD_LOGIC;
           tick : in STD_LOGIC;
           CLK100 : in STD_LOGIC;
           en_SCLK  : in STD_LOGIC;
           nRST : in STD_LOGIC); -- se añade extra un reset asincrono activo a nivel bajo
end component;

component FSM_ADC is
    Port ( START : in STD_LOGIC;
           CLK100 : in STD_LOGIC;
           tick : in STD_LOGIC;
           DRDY    : out STD_LOGIC;
           CS : out STD_LOGIC;
           en_SCLK : out STD_LOGIC;
           nRST : in STD_LOGIC);
end component;


-- Declaración de SEÑALES:

signal tick_s    : std_logic;
signal en_SCLK_s : std_logic;

-- INSTANCIACION

begin

 U_PRESCALER : Prescaler_ADC
 generic map( DIV => DIV)
 port map (CLK100 => CLK100,
           nRST => nRST,
           enSCLK => en_SCLK_s,
           SCLK   => SCLK,
           tick   => tick_s);
           
 U_FSM : FSM_ADC
 port  map( START   => START,
            CLK100  => CLK100,
            tick    => tick_s,
            DRDY    => DRDY,
            CS      => CS,
            en_SCLK => en_SCLK_s,
            nRST    => nRST);     

 U_ShiftRegister : ShiftRegister_ADC
 port  map(DATA    => DATA,
           SDATA   => SDATA,
           tick    => tick_s,
           CLK100  => CLK100,
           en_SCLK => en_SCLK_s,
           nRST    => nRST);        
           
end Behavioral;
