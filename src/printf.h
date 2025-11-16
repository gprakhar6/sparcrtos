#ifndef __TFP_PRINTF__

#define __TFP_PRINTF__



#include <stdarg.h>



void tfp_printf(char *fmt, ...);
void uart_init();


#define printf tfp_printf 
#define fprintf(fp, ...) tfp_printf(__VA_ARGS__)


#endif

