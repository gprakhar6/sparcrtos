#include <stdint.h>
#include "printf.h"

static char* bf;
static char buf[12];
static unsigned int num;
static char uc;
static char zs;

#define UART_BASE     0x80000100

#define UART_DATA     (*(volatile uint32_t *)(UART_BASE + 0x00)) // Data register
#define UART_STATUS   (*(volatile uint32_t *)(UART_BASE + 0x04)) // Status register
#define UART_CTRL     (*(volatile uint32_t *)(UART_BASE + 0x08)) // Control register
#define UART_SCALER   (*(volatile uint32_t *)(UART_BASE + 0x0C)) // Baud rate scaler

// UART Status Register Bits
#define UART_STATUS_RX_READY  0x01  // Data available in RX buffer
#define UART_STATUS_TX_READY  0x02  // TX buffer is ready for new data
#define UART_STATUS_FIFO_FULL 0x20

// UART Control Register Bits
#define UART_CTRL_RX_ENABLE   0x01  // Enable RX
#define UART_CTRL_TX_ENABLE   0x02  // Enable TX
#define UART_CTRL_PARTY_ODD   0x10

static void out(char c) {
	*bf++ = c;
}

static void outDgt(char dgt) {
	out(dgt+(dgt<10 ? '0' : (uc ? 'A' : 'a')-10));
        zs=1;
}

static void divOut(unsigned int div) {
	unsigned char dgt=0;
        num &= 0xffffffff;
        while (num>=div) {
                num -= div;
                dgt++;
	}
        if (zs || dgt>0)
                outDgt(dgt);
}


void uart_init() 
{	
	// Disable UART while configuring
	UART_CTRL = 0;  

	// Set baud rate: (clk_freq / (baud * 8)) - 1
	// Assuming clk_freq = 50 MHz and baud = 115200:
	UART_SCALER = 0x138;

	// Enable TX and RX (Interrupts disabled for now)
	UART_CTRL = UART_CTRL_TX_ENABLE | UART_CTRL_RX_ENABLE | UART_CTRL_PARTY_ODD;
}

void putchar(char c) {
	uint32_t stat; 
	while (((stat = UART_STATUS) & UART_STATUS_FIFO_FULL));  // Wait until TX FIFO Is full
	UART_DATA = c;
}

char uart_getc() {
	while (!(UART_STATUS & UART_STATUS_RX_READY));  // Wait until data is available
	return UART_DATA;
}

void print_decimal(int num) {
	char buf[10];
	int i = 0;
	if (num < 0) {
		putchar('-');
		num = -num;
	}
	do {
		buf[i++] = '0' + (num % 10);
		num /= 10;
	} while (num);
	while (i--) {
		putchar(buf[i]);
	}
}
void print_hex(unsigned int num) {
	const char hex_chars[] = "0123456789ABCDEF";
	int i;
	putchar('0');
	putchar('x');
	for (i = 28; i >= 0; i -= 4) {
		putchar(hex_chars[(num >> i) & 0xF]);
	}
}
void print_float(double num) 
{
	int i;
	if (num < 0) {
		putchar('-');
		num = -num;
	}
    
	int int_part = (int)num;
	double frac_part = num - int_part;
    
	print_decimal(int_part);
	putchar('.');

	// Print 6 digits after decimal
	for (i = 0; i < 15; i++) {
		frac_part *= 10;
		int digit = (int)frac_part;
		putchar('0' + digit);
		frac_part -= digit;
	}
}

void tfp_printf(char *fmt, ...)
{
	va_list va;
	int i;
	char ch,chp1;
	char* p;
	double numd;
	va_start(va,fmt);
	
	while ((ch=*(fmt++))) {
		if (ch!='%') {
			putchar(ch);
		}
		else {
			char lz=0;
			char w=0;
			ch=*(fmt++);
			if (ch=='0') {
				ch=*(fmt++);
				lz=1;
			}
			if (ch>='0' && ch<='9') {
				w=0;
				while (ch>='0' && ch<='9') {
					w=(((w<<2)+w)<<1)+ch-'0';
					ch=*fmt++;
				}
			}
			if(ch == '.') {
				ch=*fmt++;
				while (ch>='0' && ch<='9') {
					ch=*fmt++;
				}				
			}
			bf=buf;
			p=bf;
			zs=0;
			switch (ch) {
			case 0: 
				goto abort;
			case 'u':
			case 'd' : 
				num=va_arg(va, unsigned int);
				if (ch=='d' && (int)num<0) {
					num = -(int)num;
					('-');
				}
				for(i = 10000000; i > 1; i = i/10) 
					divOut(i);
				outDgt(num);
				break;
			case 'f':
				numd = va_arg(va, double);
				print_float((double)numd);
				break;
			case 'l':
				ch=*fmt++;
				if(ch == 'f') {
					numd=va_arg(va, double);
					print_float(numd);
				}
				else {
					fmt--;
				}
				break;
			case 'x': 
			case 'X' : 
				uc= ch=='X';
				num=va_arg(va, unsigned int);
				for(i = 10000000; i > 1; i=i/10)
					divOut(i);
				outDgt(num);
				break;
			case 'c' : 
				out((char)(va_arg(va, int)));
				break;
			case 's' : 
				p=va_arg(va, char*);
				break;
			case '%' :
				out('%');
				break;
			default:
				break;
			}
			*bf=0;
			bf=p;
			while (*bf++ && w > 0)
				w--;
			while (w-- > 0) 
				putchar(lz ? '0' : ' ');
			while ((ch= *p++))
				putchar(ch);
		}
	}
abort:;
	va_end(va);
}
