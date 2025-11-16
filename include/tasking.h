#ifndef __TASKING_H__
#define __TASKING_H__

#include <stdint.h>

typedef struct {
	uint32_t i[8];
	uint32_t l[8];
	uint32_t o[8];
} wndw_t;

typedef struct {
	uint32_t g[5];
	uint32_t y;
	uint32_t psr;
	uint32_t pc;
	uint32_t npc;
	uint32_t fsr;
	uint32_t f[32];
	wndw_t   wndw;
} task_ctx_t;

extern task_ctx_t** cur_task;
extern task_ctx_t* rrte_task;

extern void restore_ctx(); // can be used in future
extern void YieldTo(task_ctx_t** nxt_task);
task_ctx_t* init_task(void *fptr, void *stack, int stack_size);

#endif
