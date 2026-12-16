----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 28.10.2026 15:48:49
-- Design Name: 
-- Module Name: FSM_ADC - Behavioral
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

entity FSM_ADC is
    Port ( START : in STD_LOGIC;
           CLK100 : in STD_LOGIC;
           tick : in STD_LOGIC;
           DRDY    : out STD_LOGIC;
           CS : out STD_LOGIC;
           en_SCLK : out STD_LOGIC;
           nRST : in STD_LOGIC);
end FSM_ADC;

architecture Behavioral of FSM_ADC is

type estados_FSM_ADC is(HOLD, FPORCH, SHIFTING, BPORCH);
signal est_act, est_sig : estados_FSM_ADC;
signal cnt : integer range 0 to 3; -- para los ciclos en FPORCH y BPORCH
signal cntData : unsigned(4 downto 0);  -- contador de 16 bits
constant N_FPORCH : integer := 3; -- 3 x 100 MHz = 30 ns
constant N_BPORCH : integer := 1; -- 1 x 100 MHz = 10 ns


begin -- Evaluamos si tenemos flanco activo, y en ese caso evaluamos el estado siguiente


-- Proceso secuencial : Registra estados y cuenta los bits
process (nRST, CLK100)
begin
    if nRST = '0' then  -- Reset asincrono: estado inicial HOLD y el contador de bits lo forzamos a 0
        est_act <= HOLD;
        cnt <= 0;
        cntData <= (others => '0');
    elsif CLK100'event and CLK100 = '1' then
        est_act <= est_sig;  -- avanza al estado siguiente
        if est_act = FPORCH or 
            est_act = BPORCH then 
                cnt <= cnt + 1; 
                else cnt <= 0; 
                end if;
         if est_act = SHIFTING then
             if tick = '1' then 
                cntData <= cntData + 1; 
                end if;
                else
                cntData <= (others => '0');
        end if;
    end if;
end process;     

-- Después del proceso secuencial, viene el proceso combinacional (que no depende del reloj)

-- Proceso Combinacional

process (START, cnt, est_act, cntData) --No ponemos la salida en la lista de sensibilidad
begin 
-- Condiciones por defecto
     est_sig <= est_act; 
        CS <= '0'; -- En este estado forzamos la salida a '0 y lo ponemos como condición
        DRDY <= '0';
        en_SCLK <= '0';
             
   case est_act is
     when HOLD =>
        CS <= '1'; -- estado de reposo
            if START = '1' then
            est_sig <= FPORCH;
            end if;   -- No hace poner un else porque ya tenemos mencionado que est_sig <= est_act;
     when FPORCH =>
       if cnt = N_FPORCH-1 then
         est_sig <= SHIFTING;
         end if; 
     when SHIFTING =>
            en_SCLK  <= '1';        
            if cntData = 16 then 
            est_sig <= BPORCH; 
            end if;
         when BPORCH  =>
            DRDY <= '1';
            if cnt = N_BPORCH-1 then 
            est_sig <= HOLD; 
            end if;    
            when others =>
            est_sig <= HOLD;
    end case;
end process;       


end Behavioral;