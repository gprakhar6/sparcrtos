#include <stdint.h>
#include <string.h>
#include "tasking.h"

task_ctx_t** cur_task;
task_ctx_t* rrte_task;

task_ctx_t* init_task(void *fptr, void *stack, int stack_size)
{
	task_ctx_t* f;
	uint32_t stack_end; // leaf window
	if((stack_size < sizeof(task_ctx_t))
	   || (fptr == NULL)
	   || (stack == NULL)
	   || ((uintptr_t)stack & 0x7 != 0)) {
		f = NULL;
	}
	else {
		stack_end = (uintptr_t)stack + (uintptr_t)stack_size - 8;
		f = (task_ctx_t *)(stack_end - sizeof(task_ctx_t));
		memset(f, 0, sizeof(task_ctx_t));
		f->fsr = 0x09040000;
		f->psr = 0xf39010e6;
		f->pc  = (uint32_t)(uintptr_t)fptr;
		f->npc  = f->pc+4;
		f->wndw.o[6] = stack_end - sizeof(wndw_t);
	}

	return f;
}
