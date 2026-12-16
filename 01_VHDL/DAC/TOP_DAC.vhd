----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11.11.2026 00:59:53
-- Design Name: 
-- Module Name: Top_DAC - Behavioral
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

entity Top_DAC is
Port ( CLK100  : in  STD_LOGIC;
       nRST    : in  STD_LOGIC;
       wr_en   : in  STD_LOGIC;
       addr_wr : in  STD_LOGIC_VECTOR(13 downto 0);
       data_in : in  STD_LOGIC_VECTOR(11 downto 0);
       D1      : out STD_LOGIC;
       nSYNC   : out STD_LOGIC;
       CLK_OUT : out STD_LOGIC;
       axi_start : in  STD_LOGIC);
end Top_DAC;

architecture Behavioral of Top_DAC is

component AddrCtrl is
Generic ( addr_width : INTEGER := 14 );
Port ( clk100  : in  STD_LOGIC;
       nRST  : in  STD_LOGIC;
       DONE : in STD_LOGIC;
       addr_rd : out STD_LOGIC_VECTOR(addr_width-1 downto 0);
       START : out STD_LOGIC);
end component;


component DAC_Controller is
generic ( DIV : integer := 4 );
Port ( CLK100 : in STD_LOGIC;
       nRST : in STD_LOGIC;
       DATA1 : in STD_LOGIC_VECTOR(11 downto 0);
       START : in STD_LOGIC;
       DONE : out STD_LOGIC;
       D1 : out STD_LOGIC;
       nSYNC : out STD_LOGIC;
       CLK_OUT : out STD_LOGIC);
end component;

component mem_RAM is
generic( d_width : INTEGER := 12; --width of each data word (segun la práctica seran de 12 bits del DAC aunque en realidad se transmiten en 16 bits)
         addr_width : INTEGER := 14); --number of data words the memory can store (2^14 = 16384 palabras)

Port ( clk : in STD_LOGIC; --system clock
       wr_en : in STD_LOGIC;  --write enable
       addr_rd : in STD_LOGIC_VECTOR(addr_width-1 DOWNTO 0); -- RANGE 0 TO size-1; --address to read
       addr_wr : in STD_LOGIC_VECTOR(addr_width-1 DOWNTO 0); -- RANGE 0 TO size-1; --address to write
       data_in : in STD_LOGIC_VECTOR(d_width-1 DOWNTO 0); --input data to write
       data_out : out STD_LOGIC_VECTOR(d_width-1 DOWNTO 0) --output data read
       ); 
end component; 

-- Declaración de señales internas entre los bloques
signal addr_rd_s : std_logic_vector(13 downto 0);   -- direccion de lectura del AddrCtrl al RAM
signal data_out_s : std_logic_vector(11 downto 0);  -- muestra leida del RAM al DAC Controller
signal DONE_s : std_logic;   
signal START_addrctrl : std_logic;   -- START que genera el AddrCtrl
signal START_dac      : std_logic;   -- START final (tras la puerta OR)                      
                                                     
                                                     
begin

U_AddrCtrl : AddrCtrl
generic map ( addr_width => 14 )
port map ( clk100 => CLK100, 
           nRST => nRST, 
           DONE => DONE_s,
           addr_rd => addr_rd_s, 
           START => START_addrctrl);
           
START_dac <= START_addrctrl or axi_start; -- puerta OR
          
          
U_RAM : mem_RAM
generic map ( d_width => 12, 
              addr_width => 14 )
port map ( clk => CLK100, 
           wr_en => wr_en,
           addr_rd => addr_rd_s, 
           addr_wr => addr_wr,
           data_in => data_in, 
           data_out => data_out_s);

U_DAC : DAC_Controller
generic map ( DIV => 4 )
port map ( CLK100 => CLK100, 
           nRST => nRST,
           DATA1 => data_out_s, 
           START => START_dac,
           DONE => DONE_s, 
           D1 => D1, 
           nSYNC => nSYNC, 
           CLK_OUT => CLK_OUT);

end Behavioral;
