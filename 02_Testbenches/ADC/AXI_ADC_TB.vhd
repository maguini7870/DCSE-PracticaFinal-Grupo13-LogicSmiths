----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11.12.2026 16:55:08
-- Design Name: 
-- Module Name: AXI_ADC_TB - Behavioral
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

entity AXI_ADC_TB is
--  Port ( );
end AXI_ADC_TB;

architecture Behavioral of AXI_ADC_TB is

component AXI4Lite_ADC_v1_0 is
generic ( K_MAV   : integer := 16;
          P_FREC  : integer := 4;
          CNT_MAX : integer := 16777215;
          C_S00_AXI_DATA_WIDTH : integer := 32;
          C_S00_AXI_ADDR_WIDTH : integer := 4 );
port ( CS    : out std_logic;
       SCLK  : out std_logic;
       SDATA : in  std_logic;
       s00_axi_aclk    : in  std_logic;
       s00_axi_aresetn : in  std_logic;
       s00_axi_awaddr  : in  std_logic_vector(C_S00_AXI_ADDR_WIDTH-1 downto 0);
       s00_axi_awprot  : in  std_logic_vector(2 downto 0);
       s00_axi_awvalid : in  std_logic;
       s00_axi_awready : out std_logic;
       s00_axi_wdata   : in  std_logic_vector(C_S00_AXI_DATA_WIDTH-1 downto 0);
       s00_axi_wstrb   : in  std_logic_vector((C_S00_AXI_DATA_WIDTH/8)-1 downto 0);
       s00_axi_wvalid  : in  std_logic;
       s00_axi_wready  : out std_logic;
       s00_axi_bresp   : out std_logic_vector(1 downto 0);
       s00_axi_bvalid  : out std_logic;
       s00_axi_bready  : in  std_logic;
       s00_axi_araddr  : in  std_logic_vector(C_S00_AXI_ADDR_WIDTH-1 downto 0);
       s00_axi_arprot  : in  std_logic_vector(2 downto 0);
       s00_axi_arvalid : in  std_logic;
       s00_axi_arready : out std_logic;
       s00_axi_rdata   : out std_logic_vector(C_S00_AXI_DATA_WIDTH-1 downto 0);
       s00_axi_rresp   : out std_logic_vector(1 downto 0);
       s00_axi_rvalid  : out std_logic;
       s00_axi_rready  : in  std_logic );
end component;

constant T_CLK : time := 10 ns; -- FCLK_CLK0 a 100 MHz

-- reloj y reset del bus AXI
signal s00_axi_aclk    : std_logic := '0';
signal s00_axi_aresetn : std_logic := '0';
-- canal de escritura, el TB hace de ARM
signal s00_axi_awaddr  : std_logic_vector(3 downto 0)  := (others => '0');
signal s00_axi_awprot  : std_logic_vector(2 downto 0)  := (others => '0');
signal s00_axi_awvalid : std_logic := '0';
signal s00_axi_awready : std_logic;
signal s00_axi_wdata   : std_logic_vector(31 downto 0) := (others => '0');
signal s00_axi_wstrb   : std_logic_vector(3 downto 0)  := "1111"; -- se escriben los 4 bytes
signal s00_axi_wvalid  : std_logic := '0';
signal s00_axi_wready  : std_logic;
signal s00_axi_bresp   : std_logic_vector(1 downto 0);
signal s00_axi_bvalid  : std_logic;
signal s00_axi_bready  : std_logic := '1'; -- siempre aceptamos la respuesta
-- canal de lectura
signal s00_axi_araddr  : std_logic_vector(3 downto 0)  := (others => '0');
signal s00_axi_arprot  : std_logic_vector(2 downto 0)  := (others => '0');
signal s00_axi_arvalid : std_logic := '0';
signal s00_axi_arready : std_logic;
signal s00_axi_rdata   : std_logic_vector(31 downto 0);
signal s00_axi_rresp   : std_logic_vector(1 downto 0);
signal s00_axi_rvalid  : std_logic;
signal s00_axi_rready  : std_logic := '1'; -- siempre aceptamos el dato leido

-- señales de la Pmod AD1
signal CS    : std_logic;
signal SCLK  : std_logic;
signal SDATA : std_logic;

-- modelo del ADC como en el TB del ADC_Controller
signal MUESTRA : std_logic_vector(11 downto 0) := x"000"; -- entrada analogica ya convertida
signal reg_adc : std_logic_vector(15 downto 0) := (others => '0'); -- registro interno del chip con los 16 bits

begin

UUT : AXI4Lite_ADC_v1_0
generic map ( K_MAV => 2, P_FREC => 1, CNT_MAX => 12 )  -- valores pequeños para simular
                                                        -- (en placa se quedan los de defecto)
port map ( CS => CS, SCLK => SCLK, SDATA => SDATA,
           s00_axi_aclk => s00_axi_aclk, s00_axi_aresetn => s00_axi_aresetn,
           s00_axi_awaddr => s00_axi_awaddr, s00_axi_awprot => s00_axi_awprot,
           s00_axi_awvalid => s00_axi_awvalid, s00_axi_awready => s00_axi_awready,
           s00_axi_wdata => s00_axi_wdata, s00_axi_wstrb => s00_axi_wstrb,
           s00_axi_wvalid => s00_axi_wvalid, s00_axi_wready => s00_axi_wready,
           s00_axi_bresp => s00_axi_bresp, s00_axi_bvalid => s00_axi_bvalid,
           s00_axi_bready => s00_axi_bready,
           s00_axi_araddr => s00_axi_araddr, s00_axi_arprot => s00_axi_arprot,
           s00_axi_arvalid => s00_axi_arvalid, s00_axi_arready => s00_axi_arready,
           s00_axi_rdata => s00_axi_rdata, s00_axi_rresp => s00_axi_rresp,
           s00_axi_rvalid => s00_axi_rvalid, s00_axi_rready => s00_axi_rready );

s00_axi_aclk <= not s00_axi_aclk after T_CLK/2;

P_ADC : process (CS, SCLK, MUESTRA)
begin
    if CS = '1' then  -- con CS = 1 carga la muestra
        reg_adc <= "0000" & MUESTRA;
    elsif SCLK'event and SCLK = '0' then -- con CS = 0 desplaza en cada bajada de SCLK
        reg_adc <= reg_adc(14 downto 0) & '0';
    end if;
end process;

-- el bit tarda 20 ns en salir (t3 y t4) y con CS = 1 queda en alta impedancia
SDATA <= reg_adc(15) after 20 ns when CS = '0' else 'Z' after 20 ns;

P_stim : process
begin
-- reset del AXI, registros a 0
 s00_axi_aresetn <= '0';
 wait for 10*T_CLK;
 s00_axi_aresetn <= '1';
 wait for 5*T_CLK;      

-- leemos REG1 sin habilitar el ADC, RDATA = 0
 MUESTRA <= x"BB8"; -- cuadrada de 4 muestras (3000, 3000, 1000, 1000)
 s00_axi_araddr <= x"4"; -- REG1
 s00_axi_arvalid <= '1';
 wait for 2*T_CLK;
 s00_axi_arvalid <= '0';
 wait for 5*T_CLK;                

-- escribimos REG0 = 1 y empieza a convertir (primer CS a 2.735 ns)
 s00_axi_awaddr <= x"0"; s00_axi_wdata <= x"00000001"; -- axi_start = 1
 s00_axi_awvalid <= '1'; s00_axi_wvalid <= '1';
 wait for 2*T_CLK;
 s00_axi_awvalid <= '0'; s00_axi_wvalid <= '0';
 wait for 3760 ns;                

-- leemos REG1 despues de la primera conversion, RDATA = BB8
 s00_axi_araddr <= x"4"; -- REG1
 s00_axi_arvalid <= '1';
 wait for 2*T_CLK;
 s00_axi_arvalid <= '0';
 wait for 2470 ns; 

-- seguimos con la cuadrada, cambia cada 2 muestras (5 us) con CS a 1
 MUESTRA <= x"3E8"; -- 1000
 wait for 5000 ns; 
 MUESTRA <= x"BB8"; -- 3000
 wait for 460 ns;                   

-- leemos REG2 tras la primera ventana, RDATA = 03E807D0
-- (arriba el minimo 3E8 del avanzado 2 y abajo el MAV 7D0)
 s00_axi_araddr <= x"8"; -- REG2
 s00_axi_arvalid <= '1';
 wait for 2*T_CLK;
 s00_axi_arvalid <= '0';
 wait for 4470 ns;                     
 MUESTRA <= x"3E8";
 wait for 5000 ns; 
 MUESTRA <= x"BB8";
 wait for 2460 ns; 

-- leemos REG3 despues de 2 periodos, RDATA = 8
 s00_axi_araddr <= x"C"; -- REG3
 s00_axi_arvalid <= '1';
 wait for 2*T_CLK;
 s00_axi_arvalid <= '0';
 wait for 2470 ns;

-- sin señal, continua de 1000
 MUESTRA <= x"3E8";
 wait for 15460 ns; 

-- leemos REG2 con la continua, RDATA = 03E803E8 (minimo y MAV a 1000)
 s00_axi_araddr <= x"8"; -- REG2
 s00_axi_arvalid <= '1';
 wait for 2*T_CLK;
 s00_axi_arvalid <= '0';
 wait for 14930 ns;    

-- leemos REG3 tras 12 muestras sin cruces, RDATA = 0 (sin señal)
 s00_axi_araddr <= x"C"; -- REG3
 s00_axi_arvalid <= '1';
 wait for 2*T_CLK;
 s00_axi_arvalid <= '0';
 wait for 5*T_CLK;                  

-- leemos REG0 para comprobar lo escrito, RDATA = 1
 s00_axi_araddr <= x"0"; -- REG0
 s00_axi_arvalid <= '1';
 wait for 2*T_CLK;
 s00_axi_arvalid <= '0';
 wait for 5*T_CLK;                 

-- escribimos REG0 = 0 y se para. Aunque la entrada pase a FFF
-- REG1 se queda en 03E803E8
 s00_axi_awaddr <= x"0"; s00_axi_wdata <= x"00000000"; -- axi_start = 0
 s00_axi_awvalid <= '1'; s00_axi_wvalid <= '1';
 wait for 2*T_CLK;
 s00_axi_awvalid <= '0'; s00_axi_wvalid <= '0';
 MUESTRA <= x"FFF";
 wait for 2000 ns;
 s00_axi_araddr <= x"4"; -- REG1
 s00_axi_arvalid <= '1';
 wait for 2*T_CLK;
 s00_axi_arvalid <= '0';
 wait for 5*T_CLK;  

-- reset del AXI y leemos REG2, RDATA = 0
 s00_axi_aresetn <= '0';
 wait for 5*T_CLK;
 s00_axi_aresetn <= '1';
 wait for 5*T_CLK; 
 s00_axi_araddr <= x"8"; -- REG2
 s00_axi_arvalid <= '1';
 wait for 2*T_CLK;
 s00_axi_arvalid <= '0';
 wait;
end process;

end Behavioral;