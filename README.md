# Práctica final DCSE · Grupo13_LogicSmiths

Carlos Maurini Vargas Oseredchuk y Tomás Gómez · Zybo Z7-10 · Vivado/Vitis 2019.2

Sistema de generación (Pmod DA2) y adquisición (Pmod AD1) de señales con procesamiento en la PL:
MAV, frecuencímetro y detección de picos (Avanzado 2), y control dinámico desde el PS (Avanzado 1).

## Contenido

| Carpeta | Contenido |
|---|---|
| 01_VHDL/ADC | IP AXI4Lite_ADC (rev. 7): controlador del AD7476A, temporizador (fs = 400 kHz), reg_DATA, MAV, frecuencímetro, detección de picos, TOP_ADC e interfaz AXI4-Lite |
| 01_VHDL/DAC | IP AXI4Lite_DAC_v2 de la Práctica 2 (RAM de 16.384 muestras y controlador del DAC121S101) |
| 01_VHDL/BlockDesign | design_1_wrapper.vhd y design_1_bd.tcl (reconstruye el block design: PS7, interconexión, IPs e ILA) |
| 02_Testbenches/ADC | TBs de Prescaler_ADC, ADC_Controller, Temporizador_ADC, reg_DATA_ADC, MAV_ADC, Frecuencimetro_ADC, Deteccion_De_Picos_ADC_Av2, Top_ADC (entidad Top_ADC_Hito3_Av2_TB) y del IP por AXI (AXI_ADC_TB) |
| 02_Testbenches/DAC | TBs de la Práctica 2: Prescaler, DAC_Controller, mem_RAM, AddrCtrl y Top_DAC |
| 03_Software_C_C++ | Aplicación de Vitis: helloworld.c (Hitos 2 y 4, Avanzados 1 y 2), platform.c/h, platform_config.h, lscript.ld |
| 04_Restricciones_xdc | Zybo-Z7-10-Master.xdc · JC: nSYNC V15, D1 W15, CLK_OUT T10 · JD: CS T14, SDATA T15, SCLK R14 |
| 05_Hardware_bit_xsa_ila | design_1_wrapper.bit, design_1_wrapper.xsa (mismo bitstream) y design_1_wrapper.ltx (sondas del ILA) |
| — | La memoria se entrega aparte en el Aula Virtual |

## Mapa de registros

- IP del ADC (0x43C0_0000): REG0 bit 0 = habilitación · REG1 = máximo[27:16] | muestra[11:0] · REG2 = mínimo[27:16] | MAV[11:0] · REG3 = muestras en 16 periodos (0 = sin señal), f = 400000·16/REG3
- IP del DAC (0x43C1_0000): carga de la tabla (DATA, ADDR, WR_EN) y arranque, como en la Práctica 2

## Reproducir

1. Vivado 2019.2: programar directamente con el .bit/.xsa de 05_Hardware_bit_xsa_ila, o regenerar el diseño añadiendo los IPs de 01_VHDL/ADC y 01_VHDL/DAC al IP Repository, recreando el block design con `source design_1_bd.tcl` y añadiendo el XDC de 04_Restricciones_xdc.
2. Vitis 2019.2: *New Platform Project* a partir de `05_Hardware_bit_xsa_ila/design_1_wrapper.xsa` (standalone, ps7_cortexa9_0) → *New Application Project* (Empty Application, C) → copiar a `src/` los ficheros de 03_Software_C_C++ → añadir la librería `m` en *C/C++ Build Settings › ARM v7 gcc linker › Libraries* (sinf) → *Build* y *Run As › Launch on Hardware*.
3. Montaje: DA2 en JC, AD1 en JD; cable VOUTA (DA2 J2-1) → A0 (AD1 J2-1) y GND común. Terminal serie a 115200 baudios.
4. Simulación: los TBs usan generics reducidos (K_MAV = 2, P_FREC = 1, CNT_MAX = 12) para que la simulación dure microsegundos.

Repositorio: https://github.com/maguini7870/DCSE-PracticaFinal-Grupo13-LogicSmiths
