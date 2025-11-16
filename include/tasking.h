#ifndef __TASKING_H__
#define __TASKING_H__

#include <stdint.h>

void* set_task(void *fptr, void *stack, int stack_size);
void set_cur_task_rrte();

extern void restore_ctx(); // can be used in future
extern void YieldTo(void** nxt_task);

#endif
