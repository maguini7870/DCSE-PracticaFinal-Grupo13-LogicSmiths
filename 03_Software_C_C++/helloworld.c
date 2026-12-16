/******************************************************************************
*
* Copyright (C) 2009 - 2014 Xilinx, Inc.  All rights reserved.
*
* Permission is hereby granted, free of charge, to any person obtaining a copy
* of this software and associated documentation files (the "Software"), to deal
* in the Software without restriction, including without limitation the rights
* to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
* copies of the Software, and to permit persons to whom the Software is
* furnished to do so, subject to the following conditions:
*
* The above copyright notice and this permission notice shall be included in
* all copies or substantial portions of the Software.
*
* Use of the Software is limited solely to applications:
* (a) running on a Xilinx device, or
* (b) that interact with a Xilinx device through a bus or interconnect.
*
* THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
* IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
* FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL
* XILINX  BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
* WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF
* OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
* SOFTWARE.
*
* Except as contained in this notice, the name of the Xilinx shall not be used
* in advertising or otherwise to promote the sale, use or other dealings in
* this Software without prior written authorization from Xilinx.
*
******************************************************************************/

/*
 * helloworld.c: simple test application
 *
 * This application configures UART 16550 to baud rate 9600.
 * PS7 UART (Zynq) is not initialized by this application, since
 * bootrom/bsp configures it to baud rate 115200
 *
 * ------------------------------------------------
 * | UART TYPE   BAUD RATE                        |
 * ------------------------------------------------
 *   uartns550   9600
 *   uartlite    Configurable only in HW design
 *   ps7_uart    115200 (configured by bootrom/bsp)
 */

/*
 * Practica final DCSE - aplicacion del PS
 * Carga la senal en la RAM del DAC, habilita el ADC y lee sus registros.
 * Avanzado 1: menu para cambiar forma (w), amplitud (+/-) y frecuencia (f).
 * Avanzado 2: el VHDL calcula max y min y los dejamos en los bits altos de REG1 y REG2.
 *   REG1 = max | muestra     REG2 = min | MAV     REG3 = muestras en 16 periodos
 */

#include "xparameters.h"
#include "xil_io.h"
#include "xil_printf.h"
#include "xuartps_hw.h"     /* para leer las teclas del terminal */
#include "xtime_l.h"        /* para medir lo que tarda en cargar la RAM */
#include "platform.h"
#include "sleep.h"
#include <math.h>           /* sinf, hay que meter la libreria m en el linker */

/* direcciones de los dos IPs (xparameters.h) */
#define DAC_BASE    XPAR_AXI4LITE_DAC_V2_0_S00_AXI_BASEADDR   /* 0x43C1_0000 */
#define ADC_BASE    XPAR_AXI4LITE_ADC_0_S00_AXI_BASEADDR      /* 0x43C0_0000 */

/* registros del DAC, igual que en la P2 */
#define WR_EN_REG   0x00
#define DATA_REG    0x04
#define ADDR_REG    0x08
#define START_REG   0x0C
#define N_SAMPLES   16384   /* tamaño de la RAM */

/* registros del ADC */
#define ADC_EN_REG    0x00
#define ADC_DATA_REG  0x04
#define ADC_MAV_REG   0x08
#define ADC_FREC_REG  0x0C

/* constantes */
#define VDD_MV      3300
#define FS_HZ       400000
#define N_PERIODOS  16
#define PI_F        3.14159265f

#define SIERRA      0
#define TRIANGULAR  1
#define CUADRADA    2
#define SENO        3

/* para la rafaga (opcion r) */
#define N_CAPTURAS  500
#define T_CAPTURA   50      /* us */
#define N_MINMAX    2000    /* lecturas para sacar min y max, cubre mas de un periodo a 84,77 Hz */

/* configuracion actual del generador */
u32 forma   = SIERRA;
u32 nivel   = 16;           /* de 1 a 16 */
u32 ind_f   = 0;            /* posicion en tabla_n */
u32 tabla_n[4] = {1, 2, 5, 10};
const char *nombre_forma[4] = {"sierra", "triangular", "cuadrada", "senoidal"};

u32 capturas[N_CAPTURAS];

/* carga la RAM del DAC con la forma, la amplitud y la frecuencia elegidas */
void cargar_senal(void)
{
    u32 i, p, a, bajo, alto, val, n;
    float s;
    XTime t0, t1;

    n    = tabla_n[ind_f];
    a    = nivel * 256;                 /* amplitud pico a pico */
    bajo = 2048 - a / 2;                /* centramos en 2048 para que el frecuencimetro siga viendo cruces */
    alto = bajo + a - 1;

    XTime_GetTime(&t0);
    for (i = 0; i < N_SAMPLES; i++) {
        p = (i * n) % N_SAMPLES;        /* posicion dentro del periodo */

        switch (forma) {
        case SIERRA:
            val = bajo + (p * a) / N_SAMPLES;
            break;
        case TRIANGULAR:
            if (p < N_SAMPLES / 2)
                val = bajo + (p * 2 * a) / N_SAMPLES;
            else
                val = bajo + ((N_SAMPLES - 1 - p) * 2 * a) / N_SAMPLES;
            break;
        case CUADRADA:
            if (p < N_SAMPLES / 2) val = alto;
            else                   val = bajo;
            break;
        default: /* seno */
            s   = sinf(2.0f * PI_F * (float)p / (float)N_SAMPLES);
            val = (u32)(2048.0f + s * (float)(a / 2 - 1));
            break;
        }
        if (val > 4095) val = 4095;     /* no pasar de 12 bits */

        Xil_Out32(DAC_BASE + DATA_REG, val);
        Xil_Out32(DAC_BASE + ADDR_REG, i & 0x3FFF);
        Xil_Out32(DAC_BASE + WR_EN_REG, 1);
        Xil_Out32(DAC_BASE + WR_EN_REG, 0);
    }
    XTime_GetTime(&t1);

    xil_printf("\r\n>> Senal: %s | nivel %d/16 (%d codigos, %d mV pp) | N = %d (%d.%02d Hz teorica)\r\n",
               nombre_forma[forma], nivel, a, (a * VDD_MV) / 4096, n,
               (n * 8477) / 100, (n * 8477) % 100);
    xil_printf("   Recarga de la RAM: %d us\r\n",
               (u32)((t1 - t0) / (COUNTS_PER_SECOND / 1000000)));
}

/* lee el ADC: min y max por software, MAV, frecuencia y los picos del avanzado 2 */
void medir(void)
{
    u32 i, dato, mav, muestras, f_cHz, minimo, maximo;
    u32 reg1, reg2, max_hw, min_hw;

    minimo = 4095;
    maximo = 0;
    for (i = 0; i < N_MINMAX; i++) {
        dato = Xil_In32(ADC_BASE + ADC_DATA_REG) & 0x0FFF;
        if (dato < minimo) minimo = dato;
        if (dato > maximo) maximo = dato;
        usleep(10);
    }
    reg1     = Xil_In32(ADC_BASE + ADC_DATA_REG);
    reg2     = Xil_In32(ADC_BASE + ADC_MAV_REG);
    max_hw   = (reg1 >> 16) & 0x0FFF;      /* maximo en los bits altos de REG1 */
    min_hw   = (reg2 >> 16) & 0x0FFF;      /* minimo en los bits altos de REG2 */
    mav      = reg2 & 0x0FFF;              /* MAV en los bits bajos */
    muestras = Xil_In32(ADC_BASE + ADC_FREC_REG) & 0x00FFFFFF;

    xil_printf("   ADC: min = %d  max = %d  Vpp = %d mV | MAV = %d (%d mV)",
               minimo, maximo, ((maximo - minimo) * VDD_MV) / 4096,
               mav, (mav * VDD_MV) / 4096);
    if (muestras == 0) {
        xil_printf(" | REG3 = 0 sin senal\r\n");
    } else {
        f_cHz = (FS_HZ * N_PERIODOS * 100) / muestras;
        xil_printf(" | REG3 = %d  f = %d.%02d Hz\r\n", muestras, f_cHz / 100, f_cHz % 100);
    }
    /* picos que calcula el VHDL, para compararlos con los de software */
    xil_printf("   HW (Av2): max = %d  min = %d  Vpp = %d mV  (REG1 = 0x%08x, REG2 = 0x%08x)\r\n",
               max_hw, min_hw, ((max_hw - min_hw) * VDD_MV) / 4096, reg1, reg2);
}

/* 500 lecturas seguidas para pasarlas a Excel, como en el hito 2 */
void rafaga(void)
{
    u32 i;
    for (i = 0; i < N_CAPTURAS; i++) {
        capturas[i] = Xil_In32(ADC_BASE + ADC_DATA_REG) & 0x0FFF;
        usleep(T_CAPTURA);
    }
    xil_printf("n;codigo;mV\r\n");
    for (i = 0; i < N_CAPTURAS; i++)
        xil_printf("%d;%d;%d\r\n", i, capturas[i], (capturas[i] * VDD_MV) / 4096);
}

void menu(void)
{
    xil_printf("\r\n===== Generador de funciones (Avanzado 1) + picos por HW (Avanzado 2) =====\r\n");
    xil_printf(" w : siguiente forma de onda (sierra/triangular/cuadrada/senoidal)\r\n");
    xil_printf(" + : subir amplitud    - : bajar amplitud   (16 niveles)\r\n");
    xil_printf(" f : siguiente frecuencia (N = 1, 2, 5, 10)\r\n");
    xil_printf(" m : medir (SW + picos HW)   r : rafaga de 500 muestras   h : este menu\r\n");
}

int main(void)
{
    u8 tecla;
    u32 cambio;

    init_platform();

    Xil_Out32(DAC_BASE + WR_EN_REG, 0);
    Xil_Out32(DAC_BASE + START_REG, 0);
    Xil_Out32(ADC_BASE + ADC_EN_REG, 0);

    /* empezamos con la sierra del hito 4 */
    cargar_senal();
    Xil_Out32(DAC_BASE + START_REG, 1);     /* pulso de start del DAC */
    Xil_Out32(DAC_BASE + START_REG, 0);
    Xil_Out32(ADC_BASE + ADC_EN_REG, 1);    /* habilitamos el ADC */

    usleep(400000);                         /* esperamos a que se actualicen el MAV y la frecuencia */
    medir();
    menu();

    while (1) {
        tecla  = XUartPs_RecvByte(STDIN_BASEADDRESS);   /* se queda esperando una tecla */
        cambio = 0;

        switch (tecla) {
        case 'w': forma = (forma + 1) % 4;               cambio = 1; break;
        case '+': if (nivel < 16) nivel++;               cambio = 1; break;
        case '-': if (nivel > 1)  nivel--;               cambio = 1; break;
        case 'f': ind_f = (ind_f + 1) % 4;               cambio = 1; break;
        case 'm': medir();                                           break;
        case 'r': rafaga();                                          break;
        case 'h': menu();                                            break;
        default:  break;
        }

        if (cambio == 1) {
            cargar_senal();                 /* no hace falta otro start, el DAC sigue funcionando */
            usleep(400000);                 /* 400 ms para que de tiempo a la ventana del MAV y a los 16 periodos */
            medir();
        }
    }

    cleanup_platform();
    return 0;
}
