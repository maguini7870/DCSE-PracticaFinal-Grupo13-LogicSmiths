----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 28.10.2026 18:07:10
-- Design Name: 
-- Module Name: DAC_Controller - Behavioral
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

entity DAC_Controller is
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
end DAC_Controller;

architecture Behavioral of DAC_Controller is

 -- Declaración de COMPONENTES:
 
component Prescaler is
generic ( DIV : integer := 4 ); -- El DAC permite solo 30 MHZ, como el CLK100 va a 100MHZ, hacemos 100 MHZ / 4 = 25 MHz
    Port ( CLK100 : in STD_LOGIC;
           nRST : in STD_LOGIC;
           clkDiv : out STD_LOGIC);
end component;

component ShiftRegister is
    Port ( DATA1 : in STD_LOGIC_VECTOR(11 downto 0);
           nRST : in STD_LOGIC;
           D1 : out STD_LOGIC;
           LoadData : in STD_LOGIC;
           enShift : in STD_LOGIC;
           clkDiv : in STD_LOGIC);
end component;

component FSM is
    Port ( START : in STD_LOGIC;
           DONE : out STD_LOGIC;
           clkDiv : in STD_LOGIC;
           LoadData : out STD_LOGIC;
           nSYNC : out STD_LOGIC;
           enShift : out STD_LOGIC;
           nRST : in STD_LOGIC);
end component;


-- Declaración de SEÑALES:

signal clkDiv_s : std_logic;
signal LoadData_s : std_logic;
signal enShift_s : std_logic;

-- INSTANCIACION

begin

 U_PRESCALER : Prescaler
 generic map( DIV => DIV)
 port map (CLK100 => CLK100,
           nRST => nRST,
           clkDiv => clkDiv_s);
           
 U_FSM : FSM
 port  map(START => START, 
           DONE => DONE,
           clkDiv => clkDiv_s,
           LoadData  => LoadData_s,
           nSYNC  => nSYNC,
           enShift => enShift_s,
           nRST => nRST);       

 U_ShiftRegister : ShiftRegister
 port  map(DATA1 => DATA1,
           nRST => nRST,
           D1 => D1,
           LoadData => LoadData_s,
           enShift => enShift_s,
           clkDiv => clkDiv_s);
           
CLK_OUT <= clkDiv_s;  -- el reloj dividido sale como SCLK

           
end Behavioral;
