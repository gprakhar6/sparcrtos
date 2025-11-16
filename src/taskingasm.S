#define  PSR_ICC_MASK    0x00F00000
#define  PSR_EF_MASK     0x00001000
#define  PSR_PIL_MASK    0x00000F00
#define  PSR_S_MASK      0x00000080
#define  PSR_PS_MASK     0x00000040
#define  PSR_ET_MASK     0x00000020
#define  PSR_CWP_MASK    0x0000001F
#define L0_OFFSET       0x00
#define L1_OFFSET       0x04
#define L2_OFFSET       0x08
#define L3_OFFSET       0x0C
#define L4_OFFSET       0x10
#define L5_OFFSET       0x14
#define L6_OFFSET       0x18
#define L7_OFFSET       0x1C

#define I0_OFFSET       0x20
#define I1_OFFSET       0x24
#define I2_OFFSET       0x28
#define I3_OFFSET       0x2C
#define I4_OFFSET       0x30
#define I5_OFFSET       0x34
#define I6_OFFSET       0x38
#define I7_OFFSET       0x3C
	
#define NUMBER_OF_REGISTER_WINDOWS     8

	

	CTX_G1_OFFSET   = 0
	CTX_G2_OFFSET   = CTX_G1_OFFSET + 4
	CTX_G3_OFFSET   = CTX_G2_OFFSET + 4
	CTX_G4_OFFSET   = CTX_G3_OFFSET + 4
	CTX_G5_OFFSET   = CTX_G4_OFFSET + 4
	CTX_Y_OFFSET    = CTX_G5_OFFSET + 4
	CTX_PSR_OFFSET  = CTX_Y_OFFSET + 4
	CTX_PC_OFFSET   = CTX_PSR_OFFSET + 4
	CTX_NPC_OFFSET  = CTX_PC_OFFSET + 4
	CTX_FSR_OFFSET  = CTX_NPC_OFFSET + 4
	CTX_F0_OFFSET   = CTX_FSR_OFFSET + 4
	CTX_F1_OFFSET   = CTX_F0_OFFSET + 4
	CTX_F2_OFFSET   = CTX_F1_OFFSET + 4
	CTX_F3_OFFSET   = CTX_F2_OFFSET + 4
	CTX_F4_OFFSET   = CTX_F3_OFFSET + 4
	CTX_F5_OFFSET   = CTX_F4_OFFSET + 4
	CTX_F6_OFFSET   = CTX_F5_OFFSET + 4
	CTX_F7_OFFSET   = CTX_F6_OFFSET + 4
	CTX_F8_OFFSET   = CTX_F7_OFFSET + 4
	CTX_F9_OFFSET   = CTX_F8_OFFSET + 4
	CTX_F10_OFFSET  = CTX_F9_OFFSET + 4
	CTX_F11_OFFSET  = CTX_F10_OFFSET + 4
	CTX_F12_OFFSET  = CTX_F11_OFFSET + 4
	CTX_F13_OFFSET  = CTX_F12_OFFSET + 4
	CTX_F14_OFFSET  = CTX_F13_OFFSET + 4
	CTX_F15_OFFSET  = CTX_F14_OFFSET + 4
	CTX_F16_OFFSET  = CTX_F15_OFFSET + 4
	CTX_F17_OFFSET  = CTX_F16_OFFSET + 4
	CTX_F18_OFFSET  = CTX_F17_OFFSET + 4
	CTX_F19_OFFSET  = CTX_F18_OFFSET + 4
	CTX_F20_OFFSET  = CTX_F19_OFFSET + 4
	CTX_F21_OFFSET  = CTX_F20_OFFSET + 4
	CTX_F22_OFFSET  = CTX_F21_OFFSET + 4
	CTX_F23_OFFSET  = CTX_F22_OFFSET + 4
	CTX_F24_OFFSET  = CTX_F23_OFFSET + 4
	CTX_F25_OFFSET  = CTX_F24_OFFSET + 4
	CTX_F26_OFFSET  = CTX_F25_OFFSET + 4
	CTX_F27_OFFSET  = CTX_F26_OFFSET + 4
	CTX_F28_OFFSET  = CTX_F27_OFFSET + 4
	CTX_F29_OFFSET  = CTX_F28_OFFSET + 4
	CTX_F30_OFFSET  = CTX_F29_OFFSET + 4
	CTX_F31_OFFSET  = CTX_F30_OFFSET + 4
	CTX_SIZE        = CTX_F31_OFFSET + 4
	
	.section ".data", "aw"
	.global cur_task, rrte_task ! declared outside
	
	.section ".text", "ax"
	
	.global timer_interrupt_handler
	.type   timer_interrupt_handler,@function	
timer_interrupt_handler:
	!andn %l0, PSR_PIL_MASK, %l0 ! clear PIL flag
	!set 0x8000020C, %l3         ! clear ICR
	!mov -1, %l4
	!st %l4, [%l3]
	set 0x80000318, %l3 ! first timer
	ld [%l3], %l4
	or %l4, 0x10, %l4    ! clear pending bit
	andn %l4, 0x01, %l4  ! disable timer
	st %l4, [%l3]
	! make space for the ctx
	set rrte_task, %l3
	set store_curtask_ctx_int_path, %l4
	add %l4, 4, %l5
	jmpl %l4, %g0
	rett %l5            ! will not trap
	/* function that stores the context of the calling function
	YieldTo(FUN_TO_YIELD_TO) */
	.global YieldTo
	.type YieldTo,@function
	! inputs i0->pointer to top of sp of where to yield
YieldTo:
	save %sp, -CTX_SIZE, %sp
	mov  %psr, %l0
	mov  %i7, %l1
	add %l1, 4, %l1
	add  %l1, 4, %l2
	mov %i0, %l3
	b store_curtask_ctx_not_int_path
	nop
	! inputs: l0->psr, l1->pc, l2->npc, l3->nxt_task
	! outputs: maintains psr and makes wim invalid 1 win before
	!          so that it is restored back when returned
store_curtask_ctx_int_path:
	save %sp, -CTX_SIZE, %sp     ! mov to wndw with correct l0,l1,l2
store_curtask_ctx_not_int_path:	
	or %l0, PSR_ET_MASK, %l0     ! set ET = 1, when coming from trap
	st %l0, [%sp + CTX_PSR_OFFSET]
	st %l1, [%sp + CTX_PC_OFFSET]
	st %l2, [%sp + CTX_NPC_OFFSET]
	st %g1, [%sp + CTX_G1_OFFSET]  ! to use g1 as scratch pad
	st %g2, [%sp + CTX_G2_OFFSET]
	st %g3, [%sp + CTX_G3_OFFSET]
	st %g4, [%sp + CTX_G4_OFFSET]
	st %g5, [%sp + CTX_G5_OFFSET]
	mov %l0, %g5                    ! to restore back psr later after flush
	set cur_task, %g1               ! store the stack pointer into cur_task
	ld [%g1], %g2                   ! cur task has pointer to area storing sp
	st %sp, [%g2]
	st %l3, [%g1]                   ! change to cur_task to next task
	std %f0, [%sp + CTX_F0_OFFSET]
	std %f2, [%sp + CTX_F2_OFFSET]
	std %f4, [%sp + CTX_F4_OFFSET]
	std %f6, [%sp + CTX_F6_OFFSET]
	std %f8, [%sp + CTX_F8_OFFSET]
	std %f10, [%sp + CTX_F10_OFFSET]
	std %f12, [%sp + CTX_F12_OFFSET]
	std %f14, [%sp + CTX_F14_OFFSET]
	std %f16, [%sp + CTX_F16_OFFSET]
	std %f18, [%sp + CTX_F18_OFFSET]
	std %f20, [%sp + CTX_F20_OFFSET]
	std %f22, [%sp + CTX_F22_OFFSET]
	std %f24, [%sp + CTX_F24_OFFSET]
	std %f26, [%sp + CTX_F26_OFFSET]
	std %f28, [%sp + CTX_F28_OFFSET]
	std %f30, [%sp + CTX_F30_OFFSET]
	st %fsr, [%sp + CTX_FSR_OFFSET]
	rd %y,  %g1
	st %g1, [%sp + CTX_Y_OFFSET]
	restore                                 ! previous window not supposed to trap
	mov	%psr, %g2
        and     %g2, PSR_CWP_MASK, %g2		! g2 = CWP
	rd	%wim, %g3			! g3 = wim
	mov	%g0, %wim			! We will save windows manually
	nop
	nop
	nop
        mov     1, %g4
        sll     %g4, %g2, %g4			! g4 = WIM mask for CW invalid
	! store o0 as well for the leaf window
	std     %o0, [%sp + I6_OFFSET + 8]
        std     %o2, [%sp + I6_OFFSET + 16]
        std     %o4, [%sp + I6_OFFSET + 24]
        std     %o6, [%sp + I6_OFFSET + 32]
.LPflush_window:
	/* Invariant: %g2 is free, %g3 = WIM, %g4 = WIM mask for current window
	/* Save the current window on the stack */
        std     %l0, [%sp + L0_OFFSET]
        std     %l2, [%sp + L2_OFFSET]
        std     %l4, [%sp + L4_OFFSET]
        std     %l6, [%sp + L6_OFFSET]

        std     %i0, [%sp + I0_OFFSET]
        std     %i2, [%sp + I2_OFFSET]
        std     %i4, [%sp + I4_OFFSET]
        std     %i6, [%sp + I6_OFFSET]
	
        sll     %g4, 1, %g2			! rotate the CW mask left 1
        srl     %g4, NUMBER_OF_REGISTER_WINDOWS - 1, %g4
        or      %g4, %g2, %g4			! g4 = CW mask if we do one
						! restore
        and     %g4, 0xFF, %g4			! Take only the least
						! significant byte

	restore					! back one window

	/* If we have already arrived to the invalid window then stop.
	   Otherwise, continue flushing windows. */

        cmp     %g3, %g4			! Any windows to flush?
        bne     .LPflush_window			! No, then continue
        nop

.LPall_flushed:
        mov     %g5, %psr			! Restore %psr
	nop					! The three delay slots are not
	nop					! used, as writing even the icc
	nop					! field is not allowed here
	restore
	.global restore_ctx
	.type restore_ctx, @function
	! restore_ctx goes to new window and
	! restors the cur_task
restore_ctx:
	save
	set cur_task, %l0
	ld [%l0], %l1
	ld [%l1], %g1 ! load sp of cur task (switched task)
	wr %g0, %wim  ! clear wim, changing psr should not trap
	nop
	nop
	nop
	ld [%g1 + CTX_PSR_OFFSET], %g2
	wr %g2, %psr
	nop
	nop
	nop
	mov %g2, %l1                  ! this might be a new window
	mov %g1, %l2
	!! l2: sp to task to be loaded
	and %l1, PSR_CWP_MASK, %l0    ! get CWP
	mov 1, %l1                    
	add %l0, 1, %l0
	sll %l1, %l0, %l1
	srl %l1, NUMBER_OF_REGISTER_WINDOWS, %l3 ! modulo operation
	or %l1, %l3, %l1                   ! wim previous invalid
	wr %l1, %wim
	nop
	nop
	nop
	ld [%l2 + CTX_Y_OFFSET],  %g1
	wr %g1, %y	
	ldd [%l2 + CTX_F0_OFFSET], %f0
	ldd [%l2 + CTX_F2_OFFSET], %f2
	ldd [%l2 + CTX_F4_OFFSET], %f4
	ldd [%l2 + CTX_F6_OFFSET], %f6
	ldd [%l2 + CTX_F8_OFFSET], %f8
	ldd [%l2 + CTX_F10_OFFSET], %f10
	ldd [%l2 + CTX_F12_OFFSET], %f12
	ldd [%l2 + CTX_F14_OFFSET], %f14
	ldd [%l2 + CTX_F16_OFFSET], %f16
	ldd [%l2 + CTX_F18_OFFSET], %f18
	ldd [%l2 + CTX_F20_OFFSET], %f20
	ldd [%l2 + CTX_F22_OFFSET], %f22
	ldd [%l2 + CTX_F24_OFFSET], %f24
	ldd [%l2 + CTX_F26_OFFSET], %f26
	ldd [%l2 + CTX_F28_OFFSET], %f28
	ldd [%l2 + CTX_F30_OFFSET], %f30
	ld [%l2 + CTX_FSR_OFFSET], %fsr
	ld [%l2 + CTX_G1_OFFSET], %g1
	ld [%l2 + CTX_G2_OFFSET], %g2
	ld [%l2 + CTX_G3_OFFSET], %g3
	ld [%l2 + CTX_G4_OFFSET], %g4 
	ld [%l2 + CTX_G5_OFFSET], %g5
	ld [%l2 + CTX_PC_OFFSET], %g6   ! Reserved for OS
	ld [%l2 + CTX_NPC_OFFSET], %g7  ! reserved for OS
	! store the previous window out registers
	add %l2, CTX_SIZE, %l2
	ldd [%l2 + I6_OFFSET + 8], %i0
	ldd [%l2 + I6_OFFSET + 16], %i2
	ldd [%l2 + I6_OFFSET + 24], %i4
	ldd [%l2 + I6_OFFSET + 32], %i6
	restore
	jmpl %g6, %g0
	jmpl %g7, %g0
	nop
