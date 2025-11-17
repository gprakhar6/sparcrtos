#ifndef __TASKING_H__
#define __TASKING_H__

#include <stdint.h>

void* set_task(void *fptr, void *stack, int stack_size);
void set_cur_task_rrte();

#define yield() asm volatile("ta 0x09")

#endif
