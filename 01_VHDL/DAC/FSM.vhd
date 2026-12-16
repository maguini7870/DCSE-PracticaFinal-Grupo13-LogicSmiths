----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 28.10.2026 15:48:49
-- Design Name: 
-- Module Name: FSM - Behavioral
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

entity FSM is
    Port ( START : in STD_LOGIC;
           DONE : out STD_LOGIC;
           clkDiv : in STD_LOGIC;
           LoadData : out STD_LOGIC;
           nSYNC : out STD_LOGIC;
           enShift : out STD_LOGIC;
           nRST : in STD_LOGIC);
end FSM;

architecture Behavioral of FSM is

type estados_FSM is(IDLE, SyncData, ShiftOut);
signal est_act, est_sig : estados_FSM; -- de tipo FSM
signal cnt : unsigned(3 downto 0); -- contador de bits (0..15)

begin -- Evaluamos si tenemos flanco activo, y en ese caso evaluamos el estado siguiente


-- Proceso secuencial : Registra estados y cuenta los bits
process (nRST, clkDiv)
begin
    if nRST = '0' then  -- Reset asincrono: estado inicial IDLE y el contador de bits lo forzamos a 0
        est_act <= IDLE;
        cnt <= (others => '0');
    elsif clkDiv'event and clkDiv = '1' then
        est_act <= est_sig;  -- avanza al estado siguiente
        if est_act = ShiftOut then
            cnt <= cnt + 1;
        else
            cnt <= (others => '0');
        end if;
    end if;
end process;     

-- Después del proceso secuencial, viene el proceso combinacional (que no depende del reloj)

-- Proceso Combinacional

process (START, cnt, est_act) --No ponemos la salida en la lista de sensibilidad
begin 
-- Condiciones por defecto
     est_sig <= est_act; 
     LoadData <= '0'; -- En este estado forzamos la salida a '0 y lo ponemos como condición
     nSYNC <= '1';
     enShift <= '0';
     DONE <= '0';
     
   case est_act is
     when IDLE =>
        LoadData <= '1'; -- precarga la palabra
        DONE <= '1';  -- terminado
            if START = '1' then
            est_sig <= ShiftOut;
            end if;   -- No hace poner un else porque ya tenemos mencionado que est_sig <= est_act;
     when ShiftOut =>
        enShift <= '1';
        nSYNC <= '0';
          if cnt = 15 then  -- envio de 16 bits
           est_sig <= SyncData;
          end if;  
     when SyncData =>
            nSYNC <= '1';        
           if START = '0' then est_sig <= IDLE; 
           end if;
         when others =>
        est_sig <= IDLE;
    end case; 
end process;       


end Behavioral;
