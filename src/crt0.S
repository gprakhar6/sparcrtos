/****************************************************************************
 *                                                                          *
 *               GNU ADA RUN-TIME LIBRARY (GNARL) COMPONENTS                *
 *                                                                          *
 *                                  C R T 0                                 *
 *                                                                          *
 *                               Assembly File                              *
 *                                                                          *
 *      Copyright (C) 1999-2002 Universidad Politecnica de Madrid           *
 *             Copyright (C) 2003-2006 The European Space Agency            *
 *                      Copyright (C) 2003-2015 AdaCore                     *
 *                                                                          *
 * GNAT is free software;  you can  redistribute it  and/or modify it under *
 * terms of the  GNU General Public License as published  by the Free Soft- *
 * ware  Foundation;  either version 2,  or (at your option) any later ver- *
 * sion.  GNAT is distributed in the hope that it will be useful, but WITH- *
 * OUT ANY WARRANTY;  without even the  implied warranty of MERCHANTABILITY *
 * or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License *
 * for  more details.  You should have  received  a copy of the GNU General *
 * Public License  distributed with GNAT;  see file COPYING.  If not, write *
 * to  the Free Software Foundation,  59 Temple Place - Suite 330,  Boston, *
 * MA 02111-1307, USA.                                                      *
 *                                                                          *
 * As a  special  exception,  if you  link  this file  with other  files to *
 * produce an executable,  this file does not by itself cause the resulting *
 * executable to be covered by the GNU General Public License. This except- *
 * ion does not  however invalidate  any other reasons  why the  executable *
 * file might be covered by the  GNU Public License.                        *
 *                                                                          *
 ****************************************************************************/

/* This file is a LEON specific implementation */

/* This file contains the trap table and start up code for the multitasking
   executive implemented for LEON targets. */

#include "register_inits.h"
#include "register_macros.h"
#include "sparc.h"

/* Entry for traps which jump to a programmer-specified trap handler */

#define SET_TRAP(Symbol, tt)		\
	mov	%psr, %l0;		\
	sethi	%hi(Symbol), %l4;	\
	jmpl	%l4 + %lo(Symbol), %g0;	\
	mov	tt, %l3;

/* Entry for traps which do nothing */

#define DUMMY_TRAP		\
	jmpl	%l2, %g0;	\

	rett	%l2 + 4;	\
	nop;			\
	nop;

/* Entry for traps that should not occur. They cause program termination */

#define BAD_TRAP	\
	ta	0;	\
	nop;		\
	nop;		\
	nop;

#define BAD_TRAP1(Vector)	\
	mov	Vector, %l3;			\
	sethi	%hi(common_handler), %l4;	\
	jmpl	%l4 + %lo(common_handler), %g0;	\
	mov	%psr, %l0;


/* Entry for external interrupt traps. They call a common handler */

#define EXT_INT_TRAP(Vector)			\
	mov	Vector, %l3;			\
	sethi	%hi(common_handler), %l4;	\
	jmpl	%l4 + %lo(common_handler), %g0;	\
	mov	%psr, %l0;

/* Entry for synchronous traps. They call a common handler and we add 0x100
   to the Vector number (passed via l3) to signal that this is a synchronous
   trap and the trap handler should not reexecute the instruction that
   produced the trap (to avoid trapping again and again). */

#define SYNCH_TRAP(Vector)			\
	mov	Vector | (1 << 8), %l3;		\
	sethi	%hi(common_handler), %l4;	\
	jmpl	%l4 + %lo(common_handler), %g0;	\
	mov	%psr, %l0;

/* This is the trap table */

	.section .traps,"ax"
	.p2align 12
	.global start, trap_table, tmr_intrpt_hndlr

	.type start,#function
	.type trap_table,#object
start:
trap_table:

/* Hardware Traps */

  /* SET_TRAP(hardreset, 0x00)	! 00 reset trap */

  ! we must avoid the supervisor instruction
 /* Prashant K */
  mov %g0,%l0
  sethi %hi(hardreset),%l4
  jmp %l4+%lo(hardreset)
  mov 0,%l3               ! l3=vector 0

	.size start, . - start

  SYNCH_TRAP(0x01)				! 01 instr_access_exception
  SYNCH_TRAP(0x02)				! 02 illegal_instruction
  BAD_TRAP1(0x3)				! 03 privileged_instruction

  /* This is the handler for deferred FP context switch */

  SET_TRAP(fp_context_switch, 0x04) 		! 04 fp_disabled 

  sethi	%hi(overflow), %l4			! 05 window_overflow
  jmpl	%l4 + %lo(overflow), %g0
  save
  nop

  rd	%wim, %l5				! 06 window_underflow
  sethi	%hi(underflow), %l4
  jmpl	%l4 + %lo(underflow), %g0
  sll	%l5, 1, %l6

  SYNCH_TRAP(0x07)				! 07 memory_address_not_aligned
  SYNCH_TRAP(0x08)				! 08 fp_exception
  SYNCH_TRAP(0x09)				! 09 data_access_exception
  BAD_TRAP1(0x0A)					! 0A tag_overflow

  SYNCH_TRAP(0x0B)				! 0B undefined (ASR)
  BAD_TRAP1(0x0C)					! 0C undefined
  BAD_TRAP1(0x0D)					! 0D undefined
  BAD_TRAP1(0x0E)					! 0E undefined
  BAD_TRAP1(0x0F)					! 0F undefined
  BAD_TRAP1(0x10)					! 10 undefined

/* External interrupt entries. These trap handlers are already redirected to
   the common trap handler, that  will in turn call the user-defined interrupt
      handler (if any). */

  EXT_INT_TRAP(0x11)				! 11 interrupt level 1
  EXT_INT_TRAP(0x12)				! 12 interrupt level 2
  EXT_INT_TRAP(0x13)				! 13 interrupt level 3
  EXT_INT_TRAP(0x14)				! 14 interrupt level 4
  EXT_INT_TRAP(0x15)				! 16 interrupt level 5
	//EXT_INT_TRAP(0x16)				! 16 interrupt level 6
	ba tmr_intrpt_hndlr
	nop
	nop
	nop
  EXT_INT_TRAP(0x17)				! 17 interrupt level 7
  EXT_INT_TRAP(0x18)				! 18 interrupt level 8
  EXT_INT_TRAP(0x19)				! 19 interrupt level 9
  EXT_INT_TRAP(0x1a)				! 1A interrupt level 10
  EXT_INT_TRAP(0x1b)				! 1B interrupt level 11
  EXT_INT_TRAP(0x1c)				! 1C interrupt level 12
  EXT_INT_TRAP(0x1d)				! 1D interrupt level 13
  EXT_INT_TRAP(0x1e)				! 1E interrupt level 14
  EXT_INT_TRAP(0x1f)				! 1F interrupt level 15

  BAD_TRAP1(0x20)					! 20 undefined
  SYNCH_TRAP(0x21)				! 21 instruction access error
  BAD_TRAP1(0x22)					! 22 undefined
  BAD_TRAP1(0x23)					! 23 undefined
  BAD_TRAP1(0x24);					! 24 cp_disabled
	    BAD_TRAP1(0x25); BAD_TRAP1(0x26); BAD_TRAP1(0x27);	! 25 - 27 undefined
  BAD_TRAP1(0x28);					! 28 cp_exception
  SYNCH_TRAP(0x29)				! 29 data access error
  SYNCH_TRAP(0x2a)				! 2A divide by zero
  SYNCH_TRAP(0x2b)				! 2B data store error
  BAD_TRAP1(0x2C); BAD_TRAP1(0x2D); BAD_TRAP1(0x2E); BAD_TRAP1(0x2F);	! 2C - 2F

  BAD_TRAP1(0x30); BAD_TRAP1(0x31); BAD_TRAP1(0x32); BAD_TRAP1(0x33);       ! 30 - 33
  BAD_TRAP1(0x34); BAD_TRAP1(0x35); BAD_TRAP1(0x36); BAD_TRAP1(0x37);       ! 34 - 37
  BAD_TRAP1(0x38); BAD_TRAP1(0x39); BAD_TRAP1(0x3A); BAD_TRAP1(0x3B);       ! 38 - 3B
  BAD_TRAP1(0x3C); BAD_TRAP1(0x3D); BAD_TRAP1(0x3E); BAD_TRAP1(0x3F);       ! 3C - 3F

  BAD_TRAP1(0x40); BAD_TRAP1(0x41); BAD_TRAP1(0x42); BAD_TRAP1(0x43);       ! 40 - 43
  BAD_TRAP1(0x44); BAD_TRAP1(0x45); BAD_TRAP1(0x46); BAD_TRAP1(0x47);       ! 44 - 47
  BAD_TRAP1(0x48); BAD_TRAP1(0x49); BAD_TRAP1(0x4A); BAD_TRAP1(0x4B);       ! 48 - 4B
  BAD_TRAP1(0x4C); BAD_TRAP1(0x4D); BAD_TRAP1(0x4E); BAD_TRAP1(0x4F);       ! 4C - 4F

  BAD_TRAP1(0x50); BAD_TRAP1(0x51); BAD_TRAP1(0x52); BAD_TRAP1(0x53);       ! 50 - 53
  BAD_TRAP1(0x54); BAD_TRAP1(0x55); BAD_TRAP1(0x56); BAD_TRAP1(0x57);       ! 54 - 57
  BAD_TRAP1(0x58); BAD_TRAP1(0x59); BAD_TRAP1(0x5A); BAD_TRAP1(0x5B);       ! 58 - 5B
  BAD_TRAP1(0x5C); BAD_TRAP1(0x5D); BAD_TRAP1(0x5E); BAD_TRAP1(0x5F);       ! 5C - 5F

  BAD_TRAP1(0x60); BAD_TRAP1(0x61); BAD_TRAP1(0x62); BAD_TRAP1(0x63);       ! 60 - 63
  BAD_TRAP1(0x64); BAD_TRAP1(0x65); BAD_TRAP1(0x66); BAD_TRAP1(0x67);       ! 64 - 67
  BAD_TRAP1(0x68); BAD_TRAP1(0x69); BAD_TRAP1(0x6A); BAD_TRAP1(0x6B);       ! 68 - 6B
  BAD_TRAP1(0x6C); BAD_TRAP1(0x6D); BAD_TRAP1(0x6E); BAD_TRAP1(0x6F);       ! 6C - 6F

  BAD_TRAP1(0x70); BAD_TRAP1(0x71); BAD_TRAP1(0x71); BAD_TRAP1(0x73);       ! 70 - 73
  BAD_TRAP1(0x74); BAD_TRAP1(0x75); BAD_TRAP1(0x75); BAD_TRAP1(0x77);       ! 74 - 77
  BAD_TRAP1(0x78); BAD_TRAP1(0x79); BAD_TRAP1(0x79); BAD_TRAP1(0x7B);       ! 78 - 7B

  BAD_TRAP1(0x7C); BAD_TRAP1(0x7D); BAD_TRAP1(0x7D); BAD_TRAP1(0x7F);       ! 7C - 7F

/* Software traps */

  BAD_TRAP1(0x80);					! 80 system reset

#if defined (LEON2)
  /* For LEON2, the breakpoint interrupt can be redirected to the remote
     monitor located at the end of the RAM. */
  sethi	%hi(heap_end), %l4			! 81 breakpoint instruction
  or	%l4, %lo(heap_end), %l4
  jmp	%l4 + (0x81 * 16)
  nop
#else
  BAD_TRAP1(0x81)
#endif

  SYNCH_TRAP(0x82)				! 82 division by zero
  SET_TRAP(flush_windows, 0x83)			! 83 flush windows
  BAD_TRAP1(0x84); BAD_TRAP1(0x85); BAD_TRAP1(0x86); BAD_TRAP1(0x87)	! 84 - 87
  SET_TRAP(mask_interrupt_level, 0x88)		! 88 mask interrupt level
	b yield_trap_hndlr                      ! 89
	nop
	nop
	nop
  BAD_TRAP1(0x8A); BAD_TRAP1(0x8B);			! 8A - 8B
  BAD_TRAP1(0x8C); BAD_TRAP1(0x8D); BAD_TRAP1(0x8E); BAD_TRAP1(0x8F);	! 8C - 8F
  BAD_TRAP1(0x90); BAD_TRAP1(0x91); BAD_TRAP1(0x92); BAD_TRAP1(0x93);	! 90 - 93
  BAD_TRAP1(0x94); BAD_TRAP1(0x95); BAD_TRAP1(0x96); BAD_TRAP1(0x97);	! 94 - 97
  BAD_TRAP1(0x98); BAD_TRAP1(0x99); BAD_TRAP1(0x9A); BAD_TRAP1(0x9B);	! 98 - 9B
  BAD_TRAP1(0x9C); BAD_TRAP1(0x9D); BAD_TRAP1(0x9E); BAD_TRAP1(0x9F);	! 9C - 9F
  BAD_TRAP1(0xA0); BAD_TRAP1(0xA1); BAD_TRAP1(0xA2); BAD_TRAP1(0xA3);	! A0 - A3
  BAD_TRAP1(0xA4); BAD_TRAP1(0xA5); BAD_TRAP1(0xA6); BAD_TRAP1(0xA7);	! A4 - A7
  BAD_TRAP1(0xA8); BAD_TRAP1(0xA9); BAD_TRAP1(0xAA); BAD_TRAP1(0xAB);	! A8 - AB
  BAD_TRAP1(0xAC); BAD_TRAP1(0xAD); BAD_TRAP1(0xAE); BAD_TRAP1(0xAF);	! AC - AF
  BAD_TRAP1(0xB0); BAD_TRAP1(0xB1); BAD_TRAP1(0xB2); BAD_TRAP1(0xB3);	! B0 - B3
  BAD_TRAP1(0xB4); BAD_TRAP1(0xB5); BAD_TRAP1(0xB6); BAD_TRAP1(0xB7);	! B4 - B7
  BAD_TRAP1(0xB8); BAD_TRAP1(0xB9); BAD_TRAP1(0xBA); BAD_TRAP1(0xBB);	! B8 - BB
  BAD_TRAP1(0xBC); BAD_TRAP1(0xBD); BAD_TRAP1(0xBE); BAD_TRAP1(0xBF);	! BC - BF
  BAD_TRAP1(0xC0); BAD_TRAP1(0xC1); BAD_TRAP1(0xC2); BAD_TRAP1(0xC3);	! C0 - C3
  BAD_TRAP1(0xC4); BAD_TRAP1(0xC5); BAD_TRAP1(0xC6); BAD_TRAP1(0xC7);	! C4 - C7
  BAD_TRAP1(0xC8); BAD_TRAP1(0xC9); BAD_TRAP1(0xCA); BAD_TRAP1(0xCB);	! C8 - CB
  BAD_TRAP1(0xCC); BAD_TRAP1(0xCD); BAD_TRAP1(0xCE); BAD_TRAP1(0xCF);	! CC - CF
  BAD_TRAP1(0xD0); BAD_TRAP1(0xD1); BAD_TRAP1(0xD2); BAD_TRAP1(0xD3);	! D0 - D3
  BAD_TRAP1(0xD4); BAD_TRAP1(0xD5); BAD_TRAP1(0xD6); BAD_TRAP1(0xD7);	! D4 - D7
  BAD_TRAP1(0xD8); BAD_TRAP1(0xD9); BAD_TRAP1(0xDA); BAD_TRAP1(0xDB);	! D8 - DB
  BAD_TRAP1(0xDC); BAD_TRAP1(0xDD); BAD_TRAP1(0xDE); BAD_TRAP1(0xDF);	! DC - DF
  BAD_TRAP1(0xE0); BAD_TRAP1(0xE1); BAD_TRAP1(0xE2); BAD_TRAP1(0xE3);	! E0 - E3
  BAD_TRAP1(0xE4); BAD_TRAP1(0xE5); BAD_TRAP1(0xE6); BAD_TRAP1(0xE7);	! E4 - E7
  BAD_TRAP1(0xE8); BAD_TRAP1(0xE9); BAD_TRAP1(0xEA); BAD_TRAP1(0xEB);	! E8 - EB
  BAD_TRAP1(0xEC); BAD_TRAP1(0xED); BAD_TRAP1(0xEE); BAD_TRAP1(0xEF);	! EC - EF
  BAD_TRAP1(0xF0); BAD_TRAP1(0xF1); BAD_TRAP1(0xF2); BAD_TRAP1(0xF3);	! F0 - F3
  BAD_TRAP1(0xF4); BAD_TRAP1(0xF5); BAD_TRAP1(0xF6); BAD_TRAP1(0xF7);	! F4 - F7
  BAD_TRAP1(0xF8); BAD_TRAP1(0xF9); BAD_TRAP1(0xFA); BAD_TRAP1(0xFB);	! F8 - FB
  BAD_TRAP1(0xFC); BAD_TRAP1(0xFD); BAD_TRAP1(0xFE); BAD_TRAP1(0xFF);	! FC - FF

	.size trap_table, . - trap_table

	.text

/* Startup code */

hardreset:

        /* The first priviledged instruction must load TBR from %g1.
           Otherwise, the monitor will fail. */

	clr %g1
        sethi   %hi(trap_table), %g1    ! Initialize TBR
        wr      %g1, %g0, %tbr

	clr     %g1			! Wash general registers
        clr     %g2
        clr     %g3
        clr     %g4
        clr     %g5
        clr     %g6
        clr     %g7

/* Customization :->  Initialization of CCR, MCFG and Interrupt */
        flush
	set 	I_CCR, %l6
	sta	%l6, [%g0] 2			! set CCR

        set     _LEONREG_BA, %g1
        set     I_MCFG1, %g2           ! leon3 Load memory config register 1
        st      %g2, [%g1 + 0x00]
        set     I_MCFG2, %g2           ! leon3 Load memory config register 2
        st      %g2, [%g1 + 0x04]
        set     I_MCFG3, %g2           ! leon3 Load memory config register 3
        st      %g2, [%g1 + 0x08]
        /*Clock Gate Regiter For Unused Peripheral disable : Prashant K */
        set _ClkGtUnlckR, %g1           ! 0x80000600
        set _ClkGtVal, %g2              ! 0x0000007f
        st %g2, [%g1]
        set _ClkGtClkEnR, %g1           ! 0x80000604
        st %g0, [%g1]
        set _ClkGtUnlckR, %g1
        st %g0, [%g1]

          /* Data Polarity : Prashant K */
        set _GPIOReg, %g1               !0x80000904
        set I_GPIODOR, %g2              !0x046
        st %g2, [%g1]
        set _GPIOVal2, %g2             !0x1058
        st %g2, [%g1+0x04]

        /*Interrupt Mask Register : Prashant K */

        set _INTRSETTING, %g2           ! 0x0000FFFF

        set _GPIOIPRREG, %g1            ! 0x80000910
        st %g2, [%g1]

        set _GPIOIERREG, %g1            ! 0x80000914
        st %g2, [%g1]

        set _GPIO_INTMASKR, %g1         ! 0x8000090c

        set _INTMASKPATTRN, %g2         ! 0x00008000 
        st %g2, [%g1]

        set _INTMASKREG, %g1            ! 0x80000240
        st %g2, [%g1]

        set _INTLVLREG, %g1            ! 0x80000200
        st %g2, [%g1]
        
         /* Project Specific : Prashant K */
        set _LEBPort, %g1        ! 0x20000D30
        st %g0, [%g1]             ! LEB Port Clear      
        set _ThrPort, %g1        ! 0x20000D30
        st %g0, [%g1]             ! Thr Port Clear      
        set _WDTRSTPORT, %g1        ! 0x20000184 WDT(FDI LP High) 
        set _WDTRSTPAT, %g2         ! 0x80008000 
        st %g2, [%g1]



        /*UART Control Reg : Prashant K*/
        set _UARTCTRL, %g1
        st %g0, [%g1]



        /* Initialize all window registers */

        mov     %g0, %wim
        nop
        nop
        nop
        mov     NUMBER_OF_REGISTER_WINDOWS, %g1
        save

.Lclear_window:
        clr     %i0
        clr     %i1
        clr     %i2
        clr     %i3
        clr     %i4
        clr     %i5
        clr     %i6
        clr     %i7
        clr     %l0
        clr     %l1
        clr     %l2
        clr     %l3
        clr     %l4
        clr     %l5
        clr     %l6
        clr     %l7
        subcc   %g1, 1, %g1
        bnz     .Lclear_window
        save

/* Customization :-> This part has modified to feed PSR value  */
        set     _PSRVAL_ETDIS,%g1
	mov	%g1, %psr		! ET=0
        nop
        nop
        nop
	mov	%g0,%y
	nop
        nop
	
	/* Set wim so that CWP + 1 is invalid */

	mov	1, %g2
	and     %g1, PSR_CWP_MASK, %g1		! %g1 <- CWP
        add     %g1, 1, %g1                     ! Add 1 to CWP
        sll     %g2, %g1, %g2                   ! WIM that makes the window
                                                ! preceding CWP invalid.

        srl     %g2, NUMBER_OF_REGISTER_WINDOWS, %g1 ! do modulo
        wr      %g1, %g2, %wim
        nop
        nop
        nop
        set     _PSRVAL,%g1
	mov	%g1, %psr		! Enable traps and FP
        nop
        nop
        nop


	/* Check for presence of FPU */
	rd	%psr, %g1
	set	PSR_EF_MASK, %g2
	and	%g1, %g2, %g1
	cmp	%g1, 0
	!be	.Lskip_float  !This part of code commented as in UT699 FPU is there
        nop
        nop
        set     double_zero, %g1                ! Use delay slot
        set     _FSRVAL, %g2
        st      %g2,[%g1]
        ld      [%g1],%fsr
        nop
        nop
        nop 
        st      %g0,[%g1]
        nop
        nop 
        st      %g0,[%g1+4]

.Linit_float:
        /* Initialize floating point unit registers, if FPU is present */
        ldd     [%g1], %f0
        ldd     [%g1], %f2
        ldd     [%g1], %f4
        ldd     [%g1], %f6
        ldd     [%g1], %f8
        ldd     [%g1], %f10
        ldd     [%g1], %f12
        ldd     [%g1], %f14
        ldd     [%g1], %f16
        ldd     [%g1], %f18
        ldd     [%g1], %f20
        ldd     [%g1], %f22
        ldd     [%g1], %f24
        ldd     [%g1], %f26
        ldd     [%g1], %f28
        ldd     [%g1], %f30

.Lskip_float:


        /* Get CPU id and go to idle loop if current CPU is a slave.
         * Master CPU has id 0, others are slaves.
         */
/* Customization :-> This part has been commented as it is single core system
#if defined (LEON3)
        CURRENT_CPU(%g2)
        tst     %g2
        bnz     slave_cpu
         nop
#endif 
*/

UserDefinedCode2:

	/* Set the stack for the main program (environment task) */

	sethi	%hi(__stack_end), %l0
        or      %l0,%lo(__stack_end),%l0
        mov     %l0, %sp                ! set the stack pointer
        clr     %fp			! Mark the deepest stack frame by
					! setting the frame pointer to zero.

        clr     %l0

       /* DATA section Loading */
        sethi %hi(__data_load_start),%g2        ! Source
        or    %g2,%lo(__data_load_start),%g2	! start of data
        sethi %hi(__data_size),%g3
        or    %g3,%lo(__data_size),%g3		! Data Section Size
        sethi %hi(__data_start),%g4
        or    %g4,%lo(__data_start),%g4		! Destination area for Data in RAM
        mov   %g0,%g1			        ! Counter Initialization 

.Ldataload:
       ldub [%g2],%g5
       stub %g5,[%g4]
       add %g2,1,%g2
       add %g4,1,%g4
       add %g1,1,%g1
       cmp    %g1,%g3
       bleu,a .Ldataload
       nop
       nop
       nop

       /* RP  section Loading */
        sethi %hi(__rp_load_start),%g2        ! Source
        or    %g2,%lo(__rp_load_start),%g2      ! start of Rp Section
        sethi %hi(__rp_size),%g3
        or    %g3,%lo(__rp_size),%g3            ! RP Section Size
        sethi %hi(__rp_start),%g4
        or    %g4,%lo(__rp_start),%g4           ! Destination area for RP in RAM
        mov   %g0,%g1                           ! Counter Initialization 

.Lrpload:
       ldub [%g2],%g5
       stub %g5,[%g4]
       add %g2,1,%g2
       add %g4,1,%g4
       add %g1,1,%g1
       cmp    %g1,%g3
       bleu,a .Lrpload
       nop
       nop
       nop



        /* Clear the bss section */

        sethi %hi(__bss_start),%g2
        or    %g2,%lo(__bss_start),%g2	! start of bss
        sethi %hi(__bss_end),%g3
        or    %g3,%lo(__bss_end),%g3		! end of bss
        mov   %g0,%g1			! so std has two zeros

.Lzerobss:
        std    %g0,[%g2]
        add    %g2,8,%g2
        cmp    %g2,%g3
        bleu,a .Lzerobss
         nop
         nop
         nop


	/* Call the main routine */

/* Customization :-> This part has been commented, as there is no seperate _init call */
/*
#ifdef CALL__init
 	call	_init
	sub	%sp, 0x40, %sp		! See comment below
	call	main
	nop
#else */
	
 	call	main
	sub	%sp, 0x40, %sp		! We need to reserve at least 64 bytes
					! for the window overflow routine.
					! Otherwise, the overflow will overwrite
					! the space after the stack (typically
					! the heap).
					! We do not really need to keep this
					! register window (the application will
					! exit upon return from main). We could
					! also mark this current frame as the
					! invalid one, but this could cause
					! problems if there is a trap while
					! executing in this current frame.
					! The callee (main) will create its
					! own frame, moving the stack pointer
					! as much as needed.
/*#endif*/ /* !CALL__init */
	.size hardreset, . - hardreset

	.global	_exit, __exit
_exit:
__exit:
	mov	1, %g1
	ta 	0			! Halt if main would return ...
	 nop

	.size _exit, . - _exit
	.size __exit, . - __exit

#if defined (LEON3)
/* Slave CPU */

slave_cpu:
        /* Keep slave CPUs in busy loop while not initialized
         * At this point none of the slave CPUs have a stack.
         */
        set     __gnarl_tasks_activated, %l6
        ldub    [%l6], %l6
        tst     %l6
        bz      slave_cpu
         nop

        CURRENT_CPU(%l7)

        /* set the slave stack */
        set     slave_stack_table, %l6
        sll     %l7, 2, %l5     /* offset in the table */
        ld      [%l6 + %l5], %l5

        mov     %l5, %sp                ! set the stack pointer
        clr     %fp			! Mark the deepest stack frame by
					! setting the frame pointer to zero.

        CURRENT_CPU(%l7)
        add     %l7, 1, %l7
        call    __gnat_initialize_slave
         mov    %l7, %o0

	.size slave_cpu, . - slave_cpu
#endif

/* Window overflow trap routine */

	.type overflow,#function
overflow:
!	save	Instruction delayed in the entry. Decrement CWP


	std	%l0, [%sp + L0_OFFSET]	! Save local registers on the stack
        nop
	std	%l2, [%sp + L2_OFFSET]
        nop
	std	%l4, [%sp + L4_OFFSET]
        nop
	std	%l6, [%sp + L6_OFFSET]

	rd	%wim, %l0		! Rotate WIM one bit to the right
	sll	%l0, NUMBER_OF_REGISTER_WINDOWS - 1, %l1
	srl	%l0, 1, %l0		! Next three instructions following wr
	wr	%l0, %l1, %wim		! must not be restore, save nor rett

	std	%i0, [%sp + I0_OFFSET]	! Save the "in" registers on the stack
        nop
	std	%i2, [%sp + I2_OFFSET]
        nop
	std	%i4, [%sp + I4_OFFSET]
        nop
	std	%i6, [%sp + I6_OFFSET]

	restore				! Increment CWP
	jmpl	%l1, %g0		! Load npc with saved pc
	rett	%l2			! return from trap

	.size overflow, . - overflow

/* Window underflow trap routine */
	.type underflow,#function
underflow:
					! Rotate WIM one bit to the left
!	rd 	%wim, %l5		! Instruction in the entry
!	sll	%l5, 1, %l6		! Instruction delayed in the entry
	srl	%l5, NUMBER_OF_REGISTER_WINDOWS - 1, %l5
	wr	%l5, %l6, %wim
	nop
	nop
	nop

	restore				! CWP -> Window saved on the stack
	restore

	ldd	[%sp + I0_OFFSET], %i0	! Get back saved registers
	ldd	[%sp + I2_OFFSET], %i2
	ldd	[%sp + I4_OFFSET], %i4
	ldd	[%sp + I6_OFFSET], %i6
	ldd	[%sp + L0_OFFSET], %l0
	ldd	[%sp + L2_OFFSET], %l2
	ldd	[%sp + L4_OFFSET], %l4
	ldd	[%sp + L6_OFFSET], %l6

	save				! Come back to the trap window
	save				! where return address is located

	jmpl	%l1, %g0
	 rett	 %l2			! Return from trap

	.size underflow, . - underflow
	.type flush_windows,#function
flush_windows:
	/* On entry, %l1 and l2 have %pc and %npc respectively,
           so use l3 .. l6 for saving all the global registers we use. */

	mov	%g1, %l3		! Preserve globals we'll use
	mov	%psr, %g1		! Make a copy of the psr
	mov	%g2, %l4
	mov	%g3, %l5
	mov	%g4, %l6

        restore                         ! enter previous frame, the one
					! that called the trap. It cannot
					! trap.

        /* Flush all windows with valid contents (including the current one).
	   Do not flush windows that have not been used. */

	mov	%psr, %g2
        and     %g2, PSR_CWP_MASK, %g2		! g2 = CWP

	rd	%wim, %g3			! g3 = wim

	mov	%g0, %wim			! We will save windows manually

        mov     1, %g4
        sll     %g4, %g2, %g4			! g4 = WIM mask for CW invalid

.Lflush_window:
	/* Invariant: %g2 is free, %g3 = WIM, %g4 = WIM mask for current window

	/* Save the current window on the stack */

        std     %l0, [%sp + L0_OFFSET]
        nop
        std     %l2, [%sp + L2_OFFSET]
        nop
        std     %l4, [%sp + L4_OFFSET]
        nop
        std     %l6, [%sp + L6_OFFSET]
        nop

        std     %i0, [%sp + I0_OFFSET]
        nop
        std     %i2, [%sp + I2_OFFSET]
        nop
        std     %i4, [%sp + I4_OFFSET]
        nop
        std     %i6, [%sp + I6_OFFSET]
        nop
	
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
        bne     .Lflush_window			! No, then continue
         nop

.Lall_flushed:

        mov     %g1, %psr			! Restore %psr
	 nop					! The three delay slots are not
	 nop					! used, as writing even the icc
	 nop					! field is not allowed here

	/* Set the appropriate wim, which is the one that invalidates
	   the window preceding the trapped window. */

	and     %g1, PSR_CWP_MASK, %g1		! %g1 <- CWP
	add     %g1, 2, %g1                     ! Add 2 to CWP

	mov     1, %l7
	sll     %l7, %g1, %l7			! WIM invalidating the window
						! preceeding the trapped one

	mov	%l3, %g1			! Restore global registers
	mov	%l4, %g2
	mov	%l5, %g3
	mov	%l6, %g4	

	srl	%l7, NUMBER_OF_REGISTER_WINDOWS, %l6 ! do modulo
	wr	%l6, %l7, %wim
        nop
        nop
        nop

        CURRENT_CPU(%l7)
        set     __gnat_running_thread_table, %l6
        sll     %l7, 2, %l7     /* offset in the threads table */
        ld      [%l6 + %l7], %l7

	/* Check whether running_thread is defined (only in Ravenscar run
	   times) and already initialized. */

	cmp	%l7, 0
	be	.Lfl_return_from_trap
	 nop

	/* Get the stored value of the nesting level */

	ld	[%l7 + INT_NESTING_OFFSET], %l6

	/* Before leaving, restore the base state of the Cache Control
	   Register if we are at the outermost interrupt. */

	cmp	%l6, 0				! is outermost interrupt?
	
	bne	.Lfl_return_from_trap

	/* Get the stored value of the base Cache Control Register. This is
	   the value that is not affected by any interrupt handling. */

	 ld	[%l7 + BASE_CCR_OFFSET], %l6

.Lfl_set_base_ccr:
#if defined (LEON2)
	sethi	%hi(0x80000000), %l5
	st      %l6, [%l5 + 0x14]               ! set CCR
#elif defined (LEON3)
	sta	%l6, [%g0] 2			! set CCR
#endif

.Lfl_return_from_trap:
        jmp     %l2                       ! return to nPC
         rett    %l2 + 4

	.size flush_windows, . - flush_windows

/* Routine that masks external interrupts that are lower or equal to the
   value specified in %i0. */

mask_interrupt_level:
	sll	%i0, 8, %l4			! Put argument in PIL place
	andn	%l0, PSR_PIL_MASK, %l0		! Erase the PIL field of PSR
	wr	%l0, %l4, %psr			! Write PSR with passed PIL
	nop
	nop
	nop

        CURRENT_CPU(%l7)
        set     __gnat_running_thread_table, %l6
        sll     %l7, 2, %l7     /* offset in the threads table */
        ld      [%l6 + %l7], %l7

	/* Check whether running_thread is defined (only in Ravenscar run
	   times) and already initialized. */

	cmp	%l7, 0
	be	.Lmk_return_from_trap
	 nop

	/* Get the stored value of the nesting level */

	ld	[%l7 + INT_NESTING_OFFSET], %l6

	/* Before leaving, restore the base state of the Cache Control
	   Register if we are at the outermost interrupt. */

	cmp	%l6, 0				! is outermost interrupt?
	
	bne	.Lmk_return_from_trap

	/* Get the stored value of the base Cache Control Register. This is
	   the value that is not affected by any interrupt handling. */

	 ld	[%l7 + BASE_CCR_OFFSET], %l6

.Lmk_set_base_ccr:
#if defined (LEON2)
	sethi	%hi(0x80000000), %l5
	st      %l6, [%l5 + 0x14]               ! set CCR
#elif defined (LEON3)
	sta	%l6, [%g0] 2			! set CCR
#endif

.Lmk_return_from_trap:
	jmp	%l2
	rett	 %l2 + 4			! Return from trap

	.size mask_interrupt_level, . - mask_interrupt_level

	.data
	.align	8
double_zero:
	.double	0.0
	.size double_zero, . - double_zero

	/* There are symbols which are only used when tasking is used
	   (__gnat_running_thread_table, fp_context_switch and common_handler)
	   or for multiprocessor targets (slave_stack_table,
	   __gnarl_tasks_activated and __gnat_initialize_slave). These are
	   defined as weak symbols so that they will be replaced by the actual
	   variables when using the Ravenscar run times and the multiprocessor
	   support. */

	.weak	__gnat_running_thread_table
        .weak	fp_context_switch
/*        .weak	common_handler */

#if defined (LEON3)
	.weak	slave_stack_table
	.weak	__gnarl_tasks_activated
	.weak	__gnat_initialize_slave
#endif



/*
   This is the service routine shared by all user handlers (for synchronous
   and asynchronous traps). It prepares the machine for safe execution of
   handlers by means of saving the state of the interrupted task, setting up
   the register windows, and enabling traps among other things.
   We enter this handler from the four instructions loaded in the trap table
   by the install handler routines. Apart from jumping to the user handler,
   these four instructions move the value of the PSR to l0 and the trap
   type (plus bit number 8 set to 1 for synchronous traps) to l3. When
   acknowledging a trap, the SPARC processor automatically copies the
   interrupted PC and nPC into l1 and l2 respectively. Hence, when starting
   the common handler the following values are in the local registers:
	 l0 <- PSR (when the trap handler started)
	 l1 <- PC (trapped pc)
	 l2 <- nPC
	 l3 <- Trap Type (TT) + synchronous bit
  */
	 .text
        .align 4
        .global common_handler
        .type   common_handler,@function

common_handler:
  	rd      %asr17, %l7
  	srl     %l7, 28, %l7

.Lcheck_window_ov:
	mov	%g4, %l4	! save the global registers this block uses
	mov	%g5, %l5
/* When the SPARC executes a trap handler, it automatically decrements
	   the CWP (like a save). We must check whether this new window is an
	   invalid one and process a window overflow if this is the case.
	   There is only one invalid window, thus only one bit set in WIM. */

	rd	%wim, %g4	! get the invalid window
	srl	%g4, %l0, %g5	! shift the WIM to the right CWP times
				! (shift count and CWP use only the 5
				! least significant bits)
	cmp	%g5, 1		! are we in the invalid window?
	bne	.Lno_window_ov	! no, skip window overflow on this window

	/* Window saving. This way we ensure that the trap handler will have,
	   at least, one window to use. */

	srl	%g4, 1, %g5
	sll	%g4, NUMBER_OF_REGISTER_WINDOWS - 1, %g4
	or	%g4, %g5, %g4	! rotate WIM register one bit to the right
	save			! decrement CWP

	wr	%g4, %wim	! next three instructions following wr
				! must not be restore, save nor rett
	nop
	nop
	nop

	/* Save the state of window next to the one where the trap handler
	   is executing. */

	std	%l0, [%sp + L0_OFFSET]	! save local registers on the stack
        nop
	std	%l2, [%sp + L2_OFFSET]
        nop
	std	%l4, [%sp + L4_OFFSET]
        nop
	std	%l6, [%sp + L6_OFFSET]
        nop

	std	%i0, [%sp + I0_OFFSET]	! save in registers on the stack
        nop
	std	%i2, [%sp + I2_OFFSET]
        nop
	std	%i4, [%sp + I4_OFFSET]
        nop
	std	%i6, [%sp + I6_OFFSET]

	restore

.Lno_window_ov:
	/* We execute the following restore (and the subsequent save) so that
	   the debugger finds a standard prologue (call_trap_handler) at the
	   beginning of the corresponding local function, and hence it is able
	   to unwind through trap handlers. Otherwise, this function would
	   look like a frameless function, while it is not. Note that this
	   restore will move us to the interrupted frame, which cannot be
	   invalid, so that we do not need to worry about window underflow.
	   The global effect of the restore plus the following save is to
	   have a frame big enough for saving the state of the interrupted
	   task and for window overflow/underflow. */

	restore

	 .size common_handler, . -common_handler

        .type   call_trap_handler,@function


call_trap_handler:
	/* Ensure that we have enough space for saving the state of the
	   interrupted task (for later retrieve it when finishing interrupt
	   handling), and space for saving this register window to the stack
	   (in case of a context switch before finishing interrupt handling).
	*/

	/* Make space for window overflow trap and for saving the interrupted
	   context on the stack.  */

	save	%sp, -INTERRUPT_STACK_FRAME_SIZE, %sp


.Lsave_isf:
	/* Save the state of the interrupted task registers (PSR, PC, nPC, Y,
	   global, and input registers) in the Interrupt Stack Frame (ISF).
	   Note that the ISF includes a regular minimum stack frame which will
	   be used, if needed, by register window overflow and underflow
	   handlers. Note that global registers g4 and g5 are still saved in
	   l4 and l5 respectively. */

/* Commented for optimization purpose: Prashant K */
        flush 
	rd	%y, %g4
	st	%g4, [%sp + ISF_Y_OFFSET]	! save Y 
        nop
        nop

	std	%l0, [%sp + ISF_PSR_OFFSET]	! save PSR and PC 
        nop
	std	%l2, [%sp + ISF_NPC_OFFSET]	! save nPC and TT 
        nop

	! skip g0
	st	%g1, [%sp + ISF_G1_OFFSET]	! save g1 
        nop
        nop
	std	%g2, [%sp + ISF_G2_OFFSET]	! save g2 and g3 
        nop
	std	%l4, [%sp + ISF_G4_OFFSET]	! save g4 and g5 (from copy) 
        nop
	std	%g6, [%sp + ISF_G6_OFFSET]	! save g6 and g7 
        nop

	std	%i0, [%sp + ISF_I0_OFFSET]	! save i0 and i1 
        nop
	std	%i2, [%sp + ISF_I2_OFFSET]	! save i2 and i3 
        nop
	std	%i4, [%sp + ISF_I4_OFFSET]	! save i4 and i5 
        nop
	std	%i6, [%sp + ISF_I6_OFFSET]	! save i6 and i7 
        nop 

	mov	%sp, %g1			! make a copy of SP
	mov	%l3, %g3			! make a copy of Trap Type
						! it will be passed as param
						! for the trap handler

	andn	 %g3, SYNCHRONOUS_TRAP_BIT_MASK, %g3	! clear sync bit
	
.Lusrtrap_cnt:
	set	_RAM_START, %g2    !
	umul	%g3,8,%l4		! g3 contains trap type				: Pr K
        add	%g2,%l4,%g2		! Deriving the offset (TT *4 + BASE Address)	: Pr K
	ld	[%g2], %l5
	add     %l5,1,%l5
	st	%l5,[%g2]		!
        add     %g2,4,%g2
        nop
        st      %l1,[%g2]               ! Storing the address
        nop

/* FPU Trap handler */
	cmp     %g3,0x8
        bne     .LSkipfpu_hndlr
        nop
        nop
        set _TRAP_IDENTIFIR_LOC,%g1
        ld  [%g1],%g2
        cmp %g2,0x0
        bne .LSkipFPU_Context  
        nop
        /*Saving the Context for FP Trap */
        set _TRAP_IDENTIFIR_PAT,%g2
        st %g2,[%g1]
        nop
        set     _TRAP_FP_CONTXT, %g1
        st   %l0,[%g1]
        nop
        nop
        st   %fsr,[%g1+_TRAP_FSR_OFFSET]
        nop
        nop
        std  %f0,[%g1+_TRAP_F00_OFFSET]
        nop
        std  %f2,[%g1+_TRAP_F02_OFFSET]
        nop
        std  %f4,[%g1+_TRAP_F04_OFFSET]
        nop
        std  %f6,[%g1+_TRAP_F06_OFFSET]
        nop
        std  %f8,[%g1+_TRAP_F08_OFFSET]
        nop
        std  %f10,[%g1+_TRAP_F10_OFFSET]
        nop
        std  %f12,[%g1+_TRAP_F12_OFFSET]
        nop
        std  %f14,[%g1+_TRAP_F14_OFFSET]
        nop
        std  %f16,[%g1+_TRAP_F16_OFFSET]
        nop
        std  %f18,[%g1+_TRAP_F18_OFFSET]
        nop
        std  %f20,[%g1+_TRAP_F20_OFFSET]
        nop
        std  %f24,[%g1+_TRAP_F24_OFFSET]
        nop
        std  %f26,[%g1+_TRAP_F26_OFFSET]
        nop
        std  %f28,[%g1+_TRAP_F28_OFFSET]
        nop
        std  %f30,[%g1+_TRAP_F30_OFFSET]
        nop
        std  %i0,[%g1+_TRAP_I0_OFFSET]
        nop
        std  %i2,[%g1+_TRAP_I2_OFFSET]
        nop
        std  %i4,[%g1+_TRAP_I4_OFFSET]
        nop
        std  %i6,[%g1+_TRAP_I6_OFFSET]
	rd   %y, %g4
	st   %g4, [%g1 +_TRAP_Y_OFFSET]	
        nop
        nop
	st   %l3, [%g1 +_TRAP_TT_OFFSET]	!Trap typ
        nop
        nop
        nop
.LSkipFPU_Context:
        nop
        set     _SCRATCH_PAD, %g1              
        nop
.Lfpu_loop:
        st   %fsr, [%g1]
        ld   [%g1],%g2
        srl   %g2,13,%g2
        and   %g2,0x1,%g2
        cmp   %g2,0
        be    .Lfpu_skipFQ
        nop
        std   %fq, [%g1]
        nop
        ba .Lfpu_loop
        nop
.Lfpu_skipFQ:
        nop
        nop
        st      %g0,[%g1]
        nop
        nop
        st      %g0,[%g1+4]
        ldd     [%g1], %f0
        ldd     [%g1], %f2
        ldd     [%g1], %f4
        ldd     [%g1], %f6
        ldd     [%g1], %f8
        ldd     [%g1], %f10
        ldd     [%g1], %f12
        ldd     [%g1], %f14
        ldd     [%g1], %f16
        ldd     [%g1], %f18
        ldd     [%g1], %f20
        ldd     [%g1], %f22
        ldd     [%g1], %f24
        ldd     [%g1], %f26
        ldd     [%g1], %f28
        ldd     [%g1], %f30
        nop
        nop

.LSkipfpu_hndlr:
	/* Restore saved registers */
	sub	%fp, INTERRUPT_STACK_FRAME_SIZE, %sp
.Lcheck_trap_type:
	/* Retrieve TT of the trap that we are handling for checking whether
	   it is an external interrupt. */

	ld	[%sp + ISF_TT_OFFSET], %l3	    ! retrieve trap type
	andn	%l3, SYNCHRONOUS_TRAP_BIT_MASK, %l3 ! without the sync bit
	ld	[%sp + ISF_Y_OFFSET], %g2
	wr	%g2, %y				! restore Y register

	rd	%psr, %l0

	set	(PSR_EF_MASK | PSR_CWP_MASK), %g3
	and	%l0, %g3, %l4			! get current EF and CWP

	ldd	[%sp + ISF_PSR_OFFSET], %l0	! retrieve PSR and PC
	ldd	[%sp + ISF_NPC_OFFSET], %l2	! retrieve nPC and TT

	andn	%l0, %g3, %l0			! take everything but the EF
						! bit and the CWP from the
						! saved PSR
	or	%l4, %l0, %l0			! install PSR later ...
						! keep traps disabled

	!skip g0
	ld	[%sp + ISF_G1_OFFSET], %g1	! restore global registers
	ldd	[%sp + ISF_G2_OFFSET], %g2
	ldd	[%sp + ISF_G4_OFFSET], %g4
	ldd	[%sp + ISF_G6_OFFSET], %g6

	ldd	[%sp + ISF_I0_OFFSET], %i0	! restore input registers
	ldd	[%sp + ISF_I2_OFFSET], %i2
	ldd	[%sp + ISF_I4_OFFSET], %i4
	ldd	[%sp + ISF_I6_OFFSET], %i6

/* If (CWP + 1) is an invalid window, we need to reload it. */

	rd	%wim, %l5
	add	%l0, 1, %l6			! CWP + 1
	and	%l6, NUMBER_OF_REGISTER_WINDOWS - 1, %l6 ! do modulo on it
	srl	%l5, %l6, %l7			! l7 = WIM >> (CWP + 1)
	cmp	%l7, 1				! is the window invalid?
	bne	.Lvalid_window			! no, do not restore window

	/* Rotate wim one bit to the left since the window that is currently
	   invalid will be restored. Note that traps are disabled and we
	   cannot use the standard window underflow mechanism.*/

	sll	%l5, 1, %l7
	srl	%l5, NUMBER_OF_REGISTER_WINDOWS - 1, %l5
	wr	%l5, %l7, %wim
	nop
	nop
	nop

	/* Restore the window the same way as in a window underflow trap */

	restore					! now into the previous window

	ldd	[%sp + L0_OFFSET], %l0		! restore the local registers
	ldd	[%sp + L2_OFFSET], %l2
	ldd	[%sp + L4_OFFSET], %l4
	ldd	[%sp + L6_OFFSET], %l6

	ldd	[%sp + I0_OFFSET], %i0		! restore the output registers
	ldd	[%sp + I2_OFFSET], %i2
	ldd	[%sp + I4_OFFSET], %i4
	ldd	[%sp + I6_OFFSET], %i6

	save

.Lvalid_window:
	set     I_CCR, %l6
	sta	%l6, [%g0] 2			! set CCR

	andcc	%l3, SYNCHRONOUS_TRAP_BIT_MASK, %g0	! test if synch trap
	be	.Lreturn_to_interrupted			! if not, return to
							! interrupted pc
	wr	%l0, %psr				! disable traps. They
	 						! will be enabled
	 						! later by rett
.Lreturn_to_next:
	nop						! delay slots after
	nop						! wrpsr (before rett)
        or %l1, %l1, %l1
        or %l2, %l2, %l2
	jmp	%l2
	rett	%l2 + 4
	nop						! delay slots after


.Lreturn_to_interrupted:
	nop						! delay slots after
	nop						! wrpsr (before rett)
	cmp     %l3,0x1f
        be      .Lnmi_hndlr
        nop
        or %l1, %l1, %l1
        or %l2, %l2, %l2
	jmp	%l1
	rett	%l2
	nop
.global rnmiservice
.Lnmi_hndlr:    
        mov     %g0, %wim
        nop
        nop
        nop
        set     _PSRVAL,%g1
	mov	%g1, %psr		! Enable traps and FP
	nop
        nop
        nop
	
	/* Set wim so that CWP + 1 is invalid */

	mov	1, %g2
	and     %g1, PSR_CWP_MASK, %g1		! %g1 <- CWP
        add     %g1, 1, %g1                     ! Add 1 to CWP
        sll     %g2, %g1, %g2                   ! WIM that makes the window
                                                ! preceding CWP invalid.

        srl     %g2, NUMBER_OF_REGISTER_WINDOWS, %g1 ! do modulo
        wr      %g1, %g2, %wim
	nop
        nop
        nop

	sethi	%hi(__stack_end), %l4
        or      %l4,%lo(__stack_end),%l4
        sub     %l4,0x160,%l4		! Reducing the Stack ptr by 2*176 loc
        mov     %l4, %sp                ! set the stack pointer
	nop			
        call     rnmiservice
        nop                                             ! wrpsr (before rett)
        nop                                             ! wrpsr (before rett)
        nop                                             ! wrpsr (before rett)
        nop                                             ! wrpsr (before rett)
/*NMI15_handler: Handler for CPU Reset/LAPT */
/*
NMI15_handler: 
        set _WDTRSTPORT, %g1        ! 0x200001B0
        set _WDTRSTPAT, %g2         ! 0x00010001 
        st %g2, [%g1]
	nop			
	nop			
	nop			
	nop			
	nop			
        set _LEBPort, %g1        ! 0x20000D30
        st %g0, [%g1]		  ! LEB Port Clear	
        set _ThrPort, %g1        ! 0x20000D30
        st %g0, [%g1]		  ! Thr Port Clear	
        set _GPIOReg, %g1         ! 0x80000904
        set _GPIOVal1, %g2        ! 0x00001046 
        st %g2, [%g1]
	nop			
        mov    %g0,%l2
        jmpl	%l2, %g0	
	rett	%l2 + 4	
	nop			
	nop			
	*/

