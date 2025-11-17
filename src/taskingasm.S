! Tasking Code
! Author: Prakhar Gupta	

! timer interrupt handler:
! l0:psr (set PIL = 15)
! l1:pc,l2:npc
! goto StoreContext
! 
! yield trap handler:
! l0:psr (set PIL = 15)
! l1:pc,l2:npc
! goto StoreContext
! 
! Store Context
! %o0 = Call Scheduler
! Restore Context from %o0
! 
	
#define PSR_ICC_MASK    0x00F00000
#define PSR_EF_MASK     0x00001000
#define PSR_PIL_MASK    0x00000F00
#define PSR_S_MASK      0x00000080
#define PSR_PS_MASK     0x00000040
#define PSR_ET_MASK     0x00000020
#define PSR_CWP_MASK    0x0000001F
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

#define CTX_G1_OFFSET   (0)
#define CTX_G2_OFFSET   (CTX_G1_OFFSET + 4)
#define CTX_G3_OFFSET   (CTX_G2_OFFSET + 4)
#define CTX_G4_OFFSET   (CTX_G3_OFFSET + 4)
#define CTX_G5_OFFSET   (CTX_G4_OFFSET + 4)
#define CTX_Y_OFFSET    (CTX_G5_OFFSET + 4)
#define CTX_PSR_OFFSET  (CTX_Y_OFFSET + 4)
#define CTX_PC_OFFSET   (CTX_PSR_OFFSET + 4)
#define CTX_NPC_OFFSET  (CTX_PC_OFFSET + 4)
#define CTX_FSR_OFFSET  (CTX_NPC_OFFSET + 4)
#define CTX_F0_OFFSET   (CTX_FSR_OFFSET + 4)
#define CTX_F1_OFFSET   (CTX_F0_OFFSET + 4)
#define CTX_F2_OFFSET   (CTX_F1_OFFSET + 4)
#define CTX_F3_OFFSET   (CTX_F2_OFFSET + 4)
#define CTX_F4_OFFSET   (CTX_F3_OFFSET + 4)
#define CTX_F5_OFFSET   (CTX_F4_OFFSET + 4)
#define CTX_F6_OFFSET   (CTX_F5_OFFSET + 4)
#define CTX_F7_OFFSET   (CTX_F6_OFFSET + 4)
#define CTX_F8_OFFSET   (CTX_F7_OFFSET + 4)
#define CTX_F9_OFFSET   (CTX_F8_OFFSET + 4)
#define CTX_F10_OFFSET  (CTX_F9_OFFSET + 4)
#define CTX_F11_OFFSET  (CTX_F10_OFFSET + 4)
#define CTX_F12_OFFSET  (CTX_F11_OFFSET + 4)
#define CTX_F13_OFFSET  (CTX_F12_OFFSET + 4)
#define CTX_F14_OFFSET  (CTX_F13_OFFSET + 4)
#define CTX_F15_OFFSET  (CTX_F14_OFFSET + 4)
#define CTX_F16_OFFSET  (CTX_F15_OFFSET + 4)
#define CTX_F17_OFFSET  (CTX_F16_OFFSET + 4)
#define CTX_F18_OFFSET  (CTX_F17_OFFSET + 4)
#define CTX_F19_OFFSET  (CTX_F18_OFFSET + 4)
#define CTX_F20_OFFSET  (CTX_F19_OFFSET + 4)
#define CTX_F21_OFFSET  (CTX_F20_OFFSET + 4)
#define CTX_F22_OFFSET  (CTX_F21_OFFSET + 4)
#define CTX_F23_OFFSET  (CTX_F22_OFFSET + 4)
#define CTX_F24_OFFSET  (CTX_F23_OFFSET + 4)
#define CTX_F25_OFFSET  (CTX_F24_OFFSET + 4)
#define CTX_F26_OFFSET  (CTX_F25_OFFSET + 4)
#define CTX_F27_OFFSET  (CTX_F26_OFFSET + 4)
#define CTX_F28_OFFSET  (CTX_F27_OFFSET + 4)
#define CTX_F29_OFFSET  (CTX_F28_OFFSET + 4)
#define CTX_F30_OFFSET  (CTX_F29_OFFSET + 4)
#define CTX_F31_OFFSET  (CTX_F30_OFFSET + 4)
#define CTX_SIZE        (CTX_F31_OFFSET + 4)

#define TMR_IP_BIT      0x10
#define TMR_ENBL_BIT    0x01

        .section ".data", "aw"
        
        .global cur_task, rrte_task     ! extern
        
        .section ".text", "ax"
        .global taskscheduler           ! extern  
        .type   taskscheduler,@function

#define RST_PSR_ET_EN_INTRPT(reg)          \
	mov     %psr, reg              ;   \
	andn    reg, PSR_ET_MASK, reg  ;   \
	andn    reg, PSR_PIL_MASK, reg ;   \
	mov     reg, %psr              ;   \
	nop                            ;   \
	nop			       ;   \
	nop

#define DISABLE_INTERRUPT(reg)             \
	mov     %psr, reg              ;   \
	andn    reg, PSR_PIL_MASK, reg ;   \
	or      reg, PSR_PIL_MASK, reg ;   \
	mov     reg, %psr              ;   \
	nop                            ;   \
	nop			       ;   \
	nop
	
        .global tmr_intrpt_hndlr
        .type   tmr_intrpt_hndlr, @function
        ! interrupts enter in a new window
        !! l1:pc,l2:npc
tmr_intrpt_hndlr:
	DISABLE_INTERRUPT(%l0)
        set     0x80000318, %l3         ! timer-1
        ld      [%l3], %l4
        or      %l4, TMR_IP_BIT, %l4    ! clear pending bit
        andn    %l4, TMR_ENBL_BIT, %l4  ! disable timer
        st      %l4, [%l3]
        set     taskyield, %l3
        add     %l3, 4, %l4
        jmpl    %l3, %g0
        rett    %l4                     ! will not trap

	.global yield_trap_hndlr
	.type yield_trap_hndlr, @function
yield_trap_hndlr:
	DISABLE_INTERRUPT(%l0)
	add     %l1, 4, %l1
	add     %l2, 4, %l2
	set     taskyield, %l3
        add     %l3, 4, %l4
        jmpl    %l3, %g0
        rett    %l4                     ! should not trap

	! join here with interrupts disabled, trap enabled
        !! l0:psr,l1:pc,l2:npc
taskyield:
        save    %sp, -CTX_SIZE, %sp
	!! l0:psr,l1:pc,l2:npc
        or      %l0, PSR_ET_MASK, %l0   ! set ET = 1, when coming from trap
        st      %l0, [%sp + CTX_PSR_OFFSET]
        st      %l1, [%sp + CTX_PC_OFFSET]
        st      %l2, [%sp + CTX_NPC_OFFSET]
        st      %g1, [%sp + CTX_G1_OFFSET]  
        st      %g2, [%sp + CTX_G2_OFFSET]
        st      %g3, [%sp + CTX_G3_OFFSET]
        st      %g4, [%sp + CTX_G4_OFFSET]
        st      %g5, [%sp + CTX_G5_OFFSET]
        mov     %l0, %g4                ! to restore back psr later after flush
        !! g4:curtask_psr,sp
        set     cur_task, %g1           ! store the stack pointer into cur_task
        ld      [%g1], %g2              ! cur task has pointer to area storing sp
        st      %sp, [%g2]
        std     %f0, [%sp + CTX_F0_OFFSET]
        std     %f2, [%sp + CTX_F2_OFFSET]
        std     %f4, [%sp + CTX_F4_OFFSET]
        std     %f6, [%sp + CTX_F6_OFFSET]
        std     %f8, [%sp + CTX_F8_OFFSET]
        std     %f10, [%sp + CTX_F10_OFFSET]
        std     %f12, [%sp + CTX_F12_OFFSET]
        std     %f14, [%sp + CTX_F14_OFFSET]
        std     %f16, [%sp + CTX_F16_OFFSET]
        std     %f18, [%sp + CTX_F18_OFFSET]
        std     %f20, [%sp + CTX_F20_OFFSET]
        std     %f22, [%sp + CTX_F22_OFFSET]
        std     %f24, [%sp + CTX_F24_OFFSET]
        std     %f26, [%sp + CTX_F26_OFFSET]
        std     %f28, [%sp + CTX_F28_OFFSET]
        std     %f30, [%sp + CTX_F30_OFFSET]
        st      %fsr, [%sp + CTX_FSR_OFFSET]
        rd      %y,  %g1
        st      %g1, [%sp + CTX_Y_OFFSET]
        restore                         ! previous window not supposed to trap
        mov     %psr, %g1
        and     %g1, PSR_CWP_MASK, %g1  ! g2 = CWP
        rd      %wim, %g3               ! g3 = wim
        mov     %g0, %wim               ! We will save windows manually
        nop
        nop
        nop
        mov     1, %g2
        sll     %g2, %g1, %g2           ! g2 = WIM mask for CW invalid
        ! store o0 as well for the leaf window
        std     %o0, [%sp + I6_OFFSET + 8]
        std     %o2, [%sp + I6_OFFSET + 16]
        std     %o4, [%sp + I6_OFFSET + 24]
        std     %o6, [%sp + I6_OFFSET + 32]
.LPflush_window:
        /* %g3:WIM, %g2:WIM mask for current window
        /* Save the current window on the stack */
        std     %l0, [%sp + L0_OFFSET]
        std     %l2, [%sp + L2_OFFSET]
        std     %l4, [%sp + L4_OFFSET]
        std     %l6, [%sp + L6_OFFSET]

        std     %i0, [%sp + I0_OFFSET]
        std     %i2, [%sp + I2_OFFSET]
        std     %i4, [%sp + I4_OFFSET]
        std     %i6, [%sp + I6_OFFSET]
        
        sll     %g2, 1, %g1                     ! rotate the CW mask left 1
        srl     %g2, NUMBER_OF_REGISTER_WINDOWS - 1, %g2
        or      %g2, %g1, %g2                   ! g2 = CW mask if we do one
                                                ! restore
        and     %g2, 0xFF, %g2                  ! Take only the least
                                                ! significant byte

        restore                                 ! back one window

        /* If we have already arrived to the invalid window then stop.
           Otherwise, continue flushing windows. */

        cmp     %g3, %g2                        ! Any windows to flush?
        bne     .LPflush_window                 ! No, then continue
        nop

.LPall_flushed:
        mov     %g4, %psr               ! Restore %psr
        nop                             ! The three delay slots are not
        nop                             ! used, as writing even the icc
        nop                             ! field is not allowed here
	! call scheduler for next task
	call    taskscheduler
        nop
	!! o0:nxt_task
restore_ctx:
        set     cur_task, %l0
	st      %o0, [%l0]              ! point cur_task to nxt task
        ld      [%o0], %g1              ! load sp of cur task (switched task)
        wr      %g0, %wim               ! clear wim, changing psr should not trap
        nop
        nop
        nop
        ld      [%g1 + CTX_PSR_OFFSET], %g2
        wr      %g2, %psr
        nop
        nop
        nop
        mov     %g2, %l1                ! this might be a new window
        mov     %g1, %l2
        !! l2: sp to task to be loaded
        and     %l1, PSR_CWP_MASK, %l0  ! get CWP
        mov     1, %l1                    
        add     %l0, 2, %l0             !           
        sll     %l1, %l0, %l1
        srl     %l1, NUMBER_OF_REGISTER_WINDOWS, %l3 ! modulo operation
        or      %l1, %l3, %l1           ! wim previous invalid
        wr      %l1, %wim
        nop
        nop
        nop
        ld      [%l2 + CTX_Y_OFFSET],  %g1
        wr      %g1, %y 
        ldd     [%l2 + CTX_F0_OFFSET], %f0
        ldd     [%l2 + CTX_F2_OFFSET], %f2
        ldd     [%l2 + CTX_F4_OFFSET], %f4
        ldd     [%l2 + CTX_F6_OFFSET], %f6
        ldd     [%l2 + CTX_F8_OFFSET], %f8
        ldd     [%l2 + CTX_F10_OFFSET], %f10
        ldd     [%l2 + CTX_F12_OFFSET], %f12
        ldd     [%l2 + CTX_F14_OFFSET], %f14
        ldd     [%l2 + CTX_F16_OFFSET], %f16
        ldd     [%l2 + CTX_F18_OFFSET], %f18
        ldd     [%l2 + CTX_F20_OFFSET], %f20
        ldd     [%l2 + CTX_F22_OFFSET], %f22
        ldd     [%l2 + CTX_F24_OFFSET], %f24
        ldd     [%l2 + CTX_F26_OFFSET], %f26
        ldd     [%l2 + CTX_F28_OFFSET], %f28
        ldd     [%l2 + CTX_F30_OFFSET], %f30
        ld      [%l2 + CTX_FSR_OFFSET], %fsr
        ld      [%l2 + CTX_G1_OFFSET], %g1
        ld      [%l2 + CTX_G2_OFFSET], %g2
        ld      [%l2 + CTX_G3_OFFSET], %g3
        ld      [%l2 + CTX_G4_OFFSET], %g4 
        ld      [%l2 + CTX_G5_OFFSET], %g5
        ld      [%l2 + CTX_PC_OFFSET], %l1  
        ld      [%l2 + CTX_NPC_OFFSET], %l3
        ! store the previous window out registers
        add     %l2, CTX_SIZE, %l2
        ldd     [%l2 + I6_OFFSET + 8], %i0
        ldd     [%l2 + I6_OFFSET + 16], %i2
        ldd     [%l2 + I6_OFFSET + 24], %i4
        ldd     [%l2 + I6_OFFSET + 32], %i6
	restore                          ! should not trap
	ldd	[%sp + I0_OFFSET], %i0	 ! sp is valid, pseudo underflow
	ldd	[%sp + I2_OFFSET], %i2
	ldd	[%sp + I4_OFFSET], %i4
	ldd	[%sp + I6_OFFSET], %i6
	ldd	[%sp + L0_OFFSET], %l0
	ldd	[%sp + L2_OFFSET], %l2
	ldd	[%sp + L4_OFFSET], %l4
	ldd	[%sp + L6_OFFSET], %l6
	save
	RST_PSR_ET_EN_INTRPT(%l0)
        jmpl    %l1, %g0
	rett    %l3
        nop
