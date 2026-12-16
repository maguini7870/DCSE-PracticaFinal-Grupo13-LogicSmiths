library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Prescaler_TB is
end Prescaler_TB;

architecture Behavioral of Prescaler_TB is

component Prescaler
    generic ( DIV : integer := 4 );
    Port ( CLK100 : in  STD_LOGIC;
           nRST   : in  STD_LOGIC;
           clkDiv : out STD_LOGIC );
end component;

constant T_CLK : time := 10 ns;      -- T_clk = 100 MHz

signal CLK100 : std_logic := '0';
signal nRST   : std_logic := '0';
signal clkDiv : std_logic;

begin

UUT : Prescaler
    generic map ( DIV => 4 )
    port map ( CLK100 => CLK100,
               nRST => nRST,
               clkDiv => clkDiv);

CLK100 <= not CLK100 after T_CLK/2;

P_stim : process
begin
-- Reset inicial
nRST <= '0';
wait for 3*T_CLK;

-- Funcionamiento normal: clkDiv a 25 MHz
nRST <= '1';
wait for 19*T_CLK;

-- Reset en marcha con clkDiv en alto. clkDiv debe ir a '0' en el proceso
nRST <= '0';
wait for 3*T_CLK;

-- Se suelta el reset: vuelve a arrancar
nRST <= '1';
wait;
end process;

end Behavioral;