----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04.12.2026 00:34:56
-- Design Name: 
-- Module Name: TOP_ADC - Behavioral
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

entity Top_ADC is
-- Para el Hito 3 añadimos:
generic ( K_MAV   : integer := 16; -- 2^16 muestras (164 ms a 400 kHz)
          P_FREC  : integer := 4; -- frecuencimetro con 2^4 = 16 periodos
          CNT_MAX : integer := 2**24 - 1 ); -- sin cruces en 2^24 muestras (42 s)
          
Port ( CLK100    : in  STD_LOGIC;  -- a 100 MHz
       nRST      : in  STD_LOGIC;  -- reset asíncrono
       axi_start : in  STD_LOGIC;  -- REG0: habilita la adquisición
       SDATA     : in  STD_LOGIC;  -- dato serie del AD7476A
       CS        : out STD_LOGIC;  -- chip select del AD7476A (activo a nivel bajo)
       SCLK      : out STD_LOGIC;   -- reloj del ADC a 16,67 MHz
       DATA_out  : out STD_LOGIC_VECTOR(11 downto 0); -- REG1: última muestra completa
       -- Añadimos del Hito 3:
       MAV       : out STD_LOGIC_VECTOR(11 downto 0); -- REG2: valor absoluto medio
       MUESTRAS  : out STD_LOGIC_VECTOR(23 downto 0); -- REG3: muestras en 2^P periodos (0 = sin señal)
       -- Añadimos aquellas entradas para el avanzado 2 (picos):
       MAXIMO    : out STD_LOGIC_VECTOR(11 downto 0);
       MINIMO    : out STD_LOGIC_VECTOR(11 downto 0));
end Top_ADC;

architecture Behavioral of Top_ADC is

component Temporizador_ADC is
generic ( N_MUESTREO : integer := 250 );
    Port ( CLK100    : in STD_LOGIC;
           nRST      : in STD_LOGIC;
           axi_start : in STD_LOGIC;
           START     : out STD_LOGIC);
end component;

component ADC_Controller is
generic ( DIV : integer := 6 );
Port ( CLK100 : in STD_LOGIC;
       nRST   : in STD_LOGIC;
       DATA   : out STD_LOGIC_VECTOR(11 downto 0);
       START  : in STD_LOGIC;
       SDATA  : in STD_LOGIC;
       DRDY   : out STD_LOGIC;
       CS     : out STD_LOGIC;
       SCLK   : out STD_LOGIC);
end component;

component reg_DATA_ADC is
    Port ( CLK100   : in STD_LOGIC;
           nRST     : in STD_LOGIC;
           DRDY     : in STD_LOGIC;
           DATA_in  : in STD_LOGIC_VECTOR(11 downto 0);
           DATA_out : out STD_LOGIC_VECTOR(11 downto 0));
end component;

component MAV_ADC is
generic ( K : integer := 16 );
Port ( CLK100  : in  STD_LOGIC;
       nRST    : in  STD_LOGIC;
       DRDY    : in  STD_LOGIC;
       DATA_in : in  STD_LOGIC_VECTOR(11 downto 0);
       MAV     : out STD_LOGIC_VECTOR(11 downto 0));
end component;

component Frecuencimetro_ADC is
generic ( UMBRAL  : integer := 2048;
          HIST    : integer := 64;
          P       : integer := 4;
          CNT_MAX : integer := 2**24 - 1 );
Port ( CLK100   : in  STD_LOGIC;
       nRST     : in  STD_LOGIC;
       DRDY     : in  STD_LOGIC;
       DATA_in  : in  STD_LOGIC_VECTOR(11 downto 0);
       MUESTRAS : out STD_LOGIC_VECTOR(23 downto 0));
end component;

component Deteccion_De_Picos_ADC_Av2 is
generic ( K : integer := 16 );
Port ( CLK100  : in  STD_LOGIC;
       nRST    : in  STD_LOGIC;
       DRDY    : in  STD_LOGIC;
       DATA_in : in  STD_LOGIC_VECTOR(11 downto 0);
       MAXIMO  : out STD_LOGIC_VECTOR(11 downto 0);
       MINIMO  : out STD_LOGIC_VECTOR(11 downto 0));
end component;

-- Declaración de señales internas:
signal START_s : std_logic; -- Del Temporizador_ADC para el orden de conversión
signal DRDY_s  : std_logic;  -- ADC_Controller. Reg_DATA nos ayuda a detectar que el dato está listo
signal DATA_s  : std_logic_vector(11 downto 0); -- ADC_Controller -> Reg_DATA: dato (con valores intermedios)


begin

U_Temporizador : Temporizador_ADC
generic map ( N_MUESTREO => 250 ) -- 100 MHz / 250 = 400 kHz
port map ( CLK100    => CLK100,
           nRST      => nRST,
           axi_start => axi_start,
           START     => START_s );

U_ADC : ADC_Controller
generic map ( DIV => 6 )   -- SCLK = 100 MHz / 6 = 16.67 MHz< 20 MHz
port map ( CLK100 => CLK100,
           nRST   => nRST,
           DATA   => DATA_s,
           START  => START_s,
           SDATA  => SDATA,
           DRDY   => DRDY_s,
           CS     => CS,
           SCLK   => SCLK );

U_RegDATA : reg_DATA_ADC
port map ( CLK100   => CLK100,
           nRST     => nRST,
           DRDY     => DRDY_s,
           DATA_in  => DATA_s,
           DATA_out => DATA_out );
           
U_MAV : MAV_ADC
generic map ( K => K_MAV )
port map ( CLK100  => CLK100,
           nRST    => nRST,
           DRDY    => DRDY_s,
           DATA_in => DATA_s,
           MAV     => MAV );

U_FREC : Frecuencimetro_ADC
generic map ( UMBRAL => 2048, HIST => 64, P => P_FREC, CNT_MAX => CNT_MAX )
port map ( CLK100   => CLK100,
           nRST     => nRST,
           DRDY     => DRDY_s,
           DATA_in  => DATA_s,
           MUESTRAS => MUESTRAS );
           
U_PICOS : Deteccion_De_Picos_ADC_Av2
generic map ( K => K_MAV )
port map ( CLK100  => CLK100,
           nRST    => nRST,
           DRDY    => DRDY_s,
           DATA_in => DATA_s,
           MAXIMO  => MAXIMO,
           MINIMO  => MINIMO );

end Behavioral;