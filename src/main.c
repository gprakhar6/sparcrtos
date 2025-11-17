#include <stdint.h>
#include <string.h>
#include "timer.h"
#include "printf.h"
#include "tasking.h"

uint32_t timer_val, timer_rel;

static uint8_t __attribute__((aligned(8))) sp_fun1[4096];
static uint8_t __attribute__((aligned(8))) sp_fun2[4096];


void *f2;
extern void* rrte_task;

uint32_t x1 = 0, x2 = 0;
double dx1 = 0.0, dx2 = 0.0;

int fun1_1(int x)
{
	if(x > 0)
		return fun1_1(x-1);
	else
		return 1;
}

void guidance()
{
	double val = 0.0;
	while(1) {
		x2 += fun1_1(32);
		val = sin(val) * sin(val) + cos(val) * cos(val);
		dx2 += val;
	        //yieldto(&rrte_task);
		//yield();
	}
}

int main()
{
	int fp;
	//uart_init();
	//printf("hello world %03d %f %lf\n", 1231321, 2.0, 2.01);
	//fprintf(fp, "%d fg\n", 2);

	//rrte_task = init_task(&fun1, sp_fun1, sizeof(sp_fun1));
        set_task(&guidance, sp_fun2, sizeof(sp_fun2));
	set_cur_task_rrte();
	while(1) {
		x1 = fun1_1(10);
		//x1 += 1;
		dx1 += 1.0;
		timer_init(100);
		yield();
	}
	
        //YieldTo(&f1);
	
	while(1)
	{
	    timer_rel = *(uint32_t *)(0x80000314);
	    timer_val = *(uint32_t *)(0x80000310);
	}
}

void rnmiservice()
{
	while(1);
}
