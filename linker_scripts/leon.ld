/****************************************************************************
 *                                                                          *
 *                         GNAT COMPILER COMPONENTS                         *
 *                                                                          *
 *                                 L E O N                                  *
 *                                                                          *
 *                            Linker Script File                            *
 *                                                                          *
 *      Copyright (C) 1999-2002 Universidad Politecnica de Madrid           *
 *             Copyright (C) 2003-2006 The European Space Agency            *
 *                   Copyright (C) 2003-2014 AdaCore                        *
 *                                                                          *
 * GNAT is free software;  you can  redistribute it  and/or modify it under *
 * terms of the  GNU General Public License as published  by the Free Soft- *
 * ware  Foundation;  either version 2,  or (at your option) any later ver- *
 * sion.  GNAT is distributed in the hope that it will be useful, but WITH- *
 * OUT ANY WARRANTY;  without even the  implied warranty of MERCHANTABILITY *
 * or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License *
 * for  more details.  You should have  received  a copy of the GNU General *
 * Public License  distributed with GNAT;  see file COPYING.  If not, write *
 * to  the  Free Software Foundation,  51  Franklin  Street,  Fifth  Floor, *
 * Boston, MA 02110-1301, USA.                                              *
 *                                                                          *
 * As a  special  exception,  if you  link  this file  with other  files to *
 * produce an executable,  this file does not by itself cause the resulting *
 * executable to be covered by the GNU General Public License. This except- *
 * ion does not  however invalidate  any other reasons  why the  executable *
 * file might be covered by the  GNU Public License.                        *
 *                                                                          *
 * GNARL was developed by the GNARL team at Florida State University.       *
 * Extensive contributions were provided by Ada Core Technologies, Inc.     *
 * The  executive  was developed  by the  Real-Time  Systems  Group  at the *
 * Technical University of Madrid.                                          *
 *                                                                          *
 ****************************************************************************/

/* This is a LEON3 specific version of this file */

/* This script replaces ld's default linker script, providing the
   appropriate LEON3 memory map and output format. */

/*
 * Uncomment this if you want the linker to output srecords.
OUTPUT_FORMAT(srec)
 *
 */
OUTPUT_ARCH(sparc)
ENTRY(start)

SEARCH_DIR(.)
__DYNAMIC  =  0;

/*
 * The memory map looks like this:
 * +--------------------------------+ <- low memory
 * | .traps                         |
 * +--------------------------------+
 * | .text                          |
 * |                                |
 * +--------------------------------+
 * | .data                          | initialized data goes here
 * |                                |
 * +--------------------------------+
 * | .bss                           |
 * |       __bss_start              | start of bss, cleared by crt0
 * |    uninitialized data          |
 * |       __bss_end                |
 * |                                |
 * |       __interrupt_stack_start  |
 * |    interrupt stack space       |
 * |       __interrupt_stack_end    |
 * |                                |
 * |       __stack_start            |
 * |    stack space                 |
 * |       __stack_end              | top of stack
 * |       _end                     | start of heap, used by sbrk()
 * +--------------------------------+
 * |    heap space                  |
 * +--------------------------------+ <- high memory
 */

/*
 * User modifiable values:
 *
 * _PROM_SIZE                 size of PROM
 *
 * _RAM_SIZE                  size of RAM
 *
 * _STACK_SIZE                size of the stack to be used by the main
 *                            procedure (environment task)
 *
 * _CLOCK_SPEED               system clock frequency in Hz
 *
 * These symbols are only used in assembler code, so they only need to
 * be listed once. They should always be referred to without SYM().
 */

_PROM_SIZE = 1200K;
_RAM_SIZE = 1456K;

_RAM_START = 0x40420000; /* 0x40420000 to 0x404202F0 reserved for trap*/
_RAM_END = _RAM_START + _RAM_SIZE;

_PROM_START = 0x00000000;
_PROM_END = _PROM_START + _PROM_SIZE;

_STACK_SIZE = (40 * 1024);
_RP_BSS_SIZE = 1 * 1024;
_RP_SIZE = 15 * 1024;
_CLOCK_SPEED = 48000000; /* in Hz */

_USR_CONS_M1 = 0x4011C000;
_USR_CONS_M2 = 0x4016C000;
/*
 *  Base address of the on-CPU peripherals
 */

LEON_REG = 0x80000000;

/*
 * Setup the memory map for the SIS simulator.
 * stack grows up towards low memory.
 */

MEMORY
{
  /* rom (rx)  : ORIGIN = 0x00000000, LENGTH = 128K */
  /* The highest 32K of memory are reserved for the remote monitor */
  /* Note: cannot use symbolic constants here. */
  ram1 (rwx)  : ORIGIN = 0x40000000, LENGTH = 1136K
  ram2 (rwx) : ORIGIN = 0x40400000, LENGTH = 1200K 
  ram1_rp_b(rwx)  : ORIGIN = 0x401C0000, LENGTH = 16K
  ram1_rp_m(rwx)  : ORIGIN = 0x401C4000, LENGTH = 32K
  ram1_usrcons_m1(rwx)  : ORIGIN = 0x4011C000, LENGTH = 320K
  ram1_usrcons_m2(rwx)  : ORIGIN = 0x4016C000, LENGTH = 320K
  ram1_rpbss_b(rwx)  : ORIGIN = 0x4043D000, LENGTH = 16K
  ram1_rpbss_m(rwx)  : ORIGIN = 0x40441000, LENGTH = 16K
}
/* 
 		* 101B_C000 to 101B_F7FC (Spare-14 K)
 * *****************************************************************************************
 * 1000_0000 to 101B_F7FC (Main App Code) (Including DEM + Code + RODATA + Remote Pgm + Spare)  Blk(0..110,111-14K)
 	* 1000_0000 to 1011_BFFC (Main App Code)   						Blk(0..70)
        * 1011_C000 to 1016_BFFC (DEM Tbl1 320 K)                                               Blk (71..90) 
 	* 1016_C000 to 101B_BFFC (DEM Tbl2 320 K))						Blk(91..110)
 	* 101B_C000 to 101B_F7FC (**EEPROM Main App Stastics 16K)				Blk(111)
 		* 101B_F800 to 101B_F9FC (Main Exe CS & Sz)
 		* 101B_FA00 to 101B_FBFC (Blk CS#1)
 		* 101B_FC00 to 101B_FDFC (Blk CS#2)
 		* 101B_FE00 to 101B_FFFC (Blk CS#3)
 * 101C_0000 to 101D_FFFC (Spare 128 K)								Blk(112..119)
 * 101E_0000 to 101F_FFFC (EEPROM Management 128 K)						Blk(120..127)
 * Equivelent space in SRAM1 4000_0000 to 401F_FFFC
 * Only execption are for the Remote program, these area are effective for SRAM1, EEPROM just reserved 
 * Main Application Footprint
 *  1000_0000 to 101B_F7FC  (0..111 , 4 Pages less)
 *  101B_F800 to 101B_FFFC  (0..111 4 Pages 0x800)
 * *****************************************************************************************
 *
 * 401C_4000 to 401C_8000 (
 * 4040_0000 to 4040_0480 Trap Accounting (Boot Prom)
 * 4040_0490 to 4040_049C  NMI Handler (Boot Prom)
 * _SCRATCH_PAD   =   0x40400500; //8 locations
 * 4040_0600 to 4040_0A40  Main Exe Ref CS, Comp CS
 * 4040_0B00 to 4041_EB00  (BootProm Var Space 120 K)
 *
 *
 *
 * 4042_0000 to 4042_0800 Trap Accounting
 * 4042_0900 to 4042_0900 For NMI Handler
 * 4042_0A00 to 4042_0B00 For Floating Pt Context Store
 * 4042_1000 to 4042_A900 For Mil-1553 Bulk Upload 16K ****This has been updated
 * 4042_B000 to 4043_AFFC (EEPROM purpose) 64K
 * 4043_B000 to 4043_CFFC (EEPROM purpose) 8K Only
 * 4043_D000 to 4043_FFFC (BootProm : 16K Rmt Pgm BSS)
 * 4041_0000 to 4041_3FFC (MainApp : 16K Rmt Pgm BSS)
 * 4044_5000 to 4045_FFFC (Reserved at Present)
 * 4046_0000 to 4058_C000 (MainExe-Var Space -1200K)
 * *****************************************************************************************
 */
/*
 * All the symbols that might be accessed from C code need to be
 * listed twice, once with an additional underscore. aout format needs
 * and extra underscore, whereas coff & elf doesn't. This is to work
 * with both.
 */

SECTIONS
{
  .text :  {
    __text = .;
    *(.traps)
    *(.text .text.* .gnu.linkonce.t*)
    PROVIDE (exit = _exit);
    *(.lit)
    *(.shdata)
  } > ram1

  .rodata :
  {
    . = ALIGN(4);
    *(.rodata .rodata.* .gnu.linkonce.r.*)
    *(.rodata1) 
    . = ALIGN(4);
  } > ram1 

  /* init, ctors and dtors sections.  Assume we really need them
     when they happen to be generated, so KEEP to prevent garbage
     collection of per-object pieces.  */

  .init  : { KEEP(*(.init)) } > ram1
  .ctors : { KEEP(SORT_BY_NAME(*)(.ctors)) } > ram1
  .dtors : { KEEP(SORT_BY_NAME(*)(.dtors)) } > ram1

  .eh_frame_hdr :
  {
     __eh_frame_hdr = .;
    *(.eh_frame_hdr)
  } > ram1
  .eh_frame  : { KEEP (*(.eh_frame)) } > ram1
  .gcc_except_table : { *(.gcc_except_table .gcc_except_table.*) } > ram1

/* Commented : Prashant K
 .shbss :	{
    *(.shbss)
  } > ram1
*/

  .talias :	 { }  > ram1
  
 rodata_end = .;
    __data = .;

/*.usrconst1 : AT (0x40150000) */
.usrconst1 : AT (_USR_CONS_M1) 
  {
    . = ALIGN(4);
    *(.usrconst1.*)
    . = ALIGN(4);
  } > ram1_usrcons_m1 

/*.usrconst2 : AT (0x40184000) */
.usrconst2 : AT (_USR_CONS_M2) 
  {
    . = ALIGN(4);
    *(.usrconst2.*)
    . = ALIGN(4);
  } > ram1_usrcons_m2
   
  .data : AT (rodata_end) {
    __data_start = .; 
    /* Make the clock frequency defined in this script available to the run
       time via this clock_frequency variable. */
    clock_frequency = .;
    LONG(_CLOCK_SPEED)
    *(.data .data.* .gnu.linkonce.d*)

    /* Ensure that the end of the data section is always word aligned.
       Initial values are stored in 4-bytes blocks so we must guarantee
       that these blocks do not fall out the section (otherwise they are
       truncated and the initial data for the last block are lost). */

    . = ALIGN(0x4);
  } > ram2
 __data_size = SIZEOF(.data);
 __data_load_start = LOADADDR(.data);

 __data_load_end = __data_load_start + __data_size;
 __data_end = __data_start + __data_size;

.rp :  AT (__data_load_end){
      . = ALIGN(4);

      __rp_start = .;
      *(.rp)
      __rp_end = .;
      . = _RP_SIZE  + __rp_start;
      __rp_end_e = .;

      . = ALIGN(4);
      *(.rp)
      . = _RP_BSS_SIZE + __rp_end_e;

      . = ALIGN(4);
  } > ram1_rp_m

  __rp_size = __rp_end - __rp_start;
  __rp_load_start = LOADADDR(.rp);


  .bss (NOLOAD): {
   . = ALIGN(0x8);
   __bss_start = .;

   *(.bss .bss.*)
   *(COMMON)

   __bss_end = .;

   /* Align the stacks to 64 bits */
   . = ALIGN(0x8);

   __interrupt_stack_start = .;
   *(.interrupt_stacks)
    . = ALIGN(0x8);
   __interrupt_stack_end = .;

   __stack_start = .;

   /* Reserve the space for the stack to be used by the environment task */

   . += _STACK_SIZE;

   /* Pointer to the top of the stack to be used by the main procedure (the
      environment task. */

   . = ALIGN(0x8);
   __stack_end = .;

   _end = .;
  } > ram2

 .rpbss (NOLOAD): {
   . = ALIGN(0x8);
   __rpbss_start = .;

   *(.rp.bss)

   __rpbss_end = .;

  } > ram1_rpbss_m


  /* Stabs debugging sections.  */
  .stab          0 : { *(.stab) }
  .stabstr       0 : { *(.stabstr) }
  .stab.excl     0 : { *(.stab.excl) }
  .stab.exclstr  0 : { *(.stab.exclstr) }
  .stab.index    0 : { *(.stab.index) }
  .stab.indexstr 0 : { *(.stab.indexstr) }
  .comment       0 : { *(.comment) }
  /* DWARF debug sections.
     Symbols in the DWARF debugging sections are relative to the beginning
     of the section so we begin them at 0.  */
  /* DWARF 1 */
  .debug          0 : { *(.debug) }
  .line           0 : { *(.line) }
  /* GNU DWARF 1 extensions */
  .debug_srcinfo  0 : { *(.debug_srcinfo) }
  .debug_sfnames  0 : { *(.debug_sfnames) }
  /* DWARF 1.1 and DWARF 2 */
  .debug_aranges  0 : { *(.debug_aranges) }
  .debug_pubnames 0 : { *(.debug_pubnames) }
  /* DWARF 2 */
  .debug_info     0 : { *(.debug_info .gnu.linkonce.wi.*) }
  .debug_abbrev   0 : { *(.debug_abbrev) }
  .debug_line     0 : { *(.debug_line) }
  .debug_frame    0 : { *(.debug_frame) }
  .debug_str      0 : { *(.debug_str) }
  .debug_loc      0 : { *(.debug_loc) }
  .debug_macinfo  0 : { *(.debug_macinfo) }
  /* SGI/MIPS DWARF 2 extensions */
  .debug_weaknames 0 : { *(.debug_weaknames) }
  .debug_funcnames 0 : { *(.debug_funcnames) }
  .debug_typenames 0 : { *(.debug_typenames) }
  .debug_varnames  0 : { *(.debug_varnames) }
  /* DWARF 3 */
  .debug_pubtypes 0 : { *(.debug_pubtypes) }
  .debug_ranges   0 : { *(.debug_ranges) }
  .gnu.attributes 0 : { KEEP (*(.gnu.attributes)) }
  /DISCARD/ : { *(.note.GNU-stack) *(.gnu_debuglink) *(.gnu.lto_*) }
}

/* Set the values that define the memory map */

rom_start = _PROM_START;
rom_size = _PROM_SIZE;

ram_start = _RAM_START;
ram_size = _RAM_SIZE;

_heap_start = _end;
_heap_end =  _heap_start + 8 * 1024 ; /*_RAM_END;*/
/* Prashant K */
_ClkGtUnlckR  =   0x80000600;
_ClkGtClkEnR  =   0x80000604;
_ClkGtVal     =   0x0000007f;
_GPIOReg  =   0x80000904;
_GPIOVal1 =   0x00001046;
_GPIOVal2 =   0x00003058;
_GPIO_INTMASKR  =   0x8000090c;
_INTLVLREG     =   0x80000200;
_INTMASKREG     =   0x80000240;
_INTMASKPATTRN   =   0x00008040; /*0x00008000 (INTR-15)*/
_INTRSETTING      =  0x0000FFFF;
_GPIOIPRREG     =   0x80000910;
_GPIOIERREG     =   0x80000914;
_FDIDISPORT   =   0x200001B0;
_FDICLRPAT   =   0x00010001;
_cacheval  = 0x000B000F;
_USRTRAP_AREA_OFFSET = 0x0800;
_USRTRAP_NMI_OFFSET = 0x0900;
_USRTRAP_REG_END =  _RAM_START + _USRTRAP_AREA_OFFSET;
_RAM1BEGIN = 0x40000000;
_RAM1END = 0x401FFFFC;
/* _RAM2BEGIN = 0x40428B00; */
_RAM2END = 0x405FFFFC;
_USRNMI_Hndlr    =  _RAM_START + _USRTRAP_NMI_OFFSET;
_AHBSTAT_STATUS	 =  0x80000F00;
_AHBSTAT_FAILING =  0x80000F04;
_LEONREG_BA = 0x80000000;
_UARTCTRL =  0x80000108;
_PSRVAL = 0xf39010e4;
_PSRVAL_ETDIS = 0xf39010c4;
/*_PSRVAL = 0xf39010e4;*/
/*_FSRVAL = 0x0f040000;*/
/*_FSRVAL = 0x01040000; *//*TEM-27-23 (B25-UFM (For underflow) B24-1 (DZM) */
/*_FSRVAL = 0x00040000; */ /*TEM-27-23 (B25-UFM (For underflow) B24-0 All TEM-0 */
_FSRVAL = 0x09040000; /*TEM-27-23 (B27-1 NVM,24-1 DZM (Invalid Operation), */
/*_FSRVAL = 0x08040000;*/ /*TEM-27-23 (B27-1 (Invalid Operation), */
_LEBPort = 0x20000D30;
_ThrPort = 0x20000D34;
_WDTRSTPORT   =   0x20000184;
_WDTRSTPAT   =   0x80008000;
_SCRATCH_PAD   =   0x40400500; /*8 locations*/
_TRAP_IDENTIFIR_LOC   =   0x404209FC; 
_TRAP_IDENTIFIR_PAT   =   0xAA5555AA; 
_TRAP_FP_CONTXT   =   0x40420A00; 
_TRAP_PSR_OFFSET   =   0x0; 
_TRAP_FSR_OFFSET   =   0x4; 
_TRAP_F00_OFFSET   =   0x8; 
_TRAP_F02_OFFSET   =   0x10; 
_TRAP_F04_OFFSET   =   0x18; 
_TRAP_F06_OFFSET   =   0x20; 
_TRAP_F08_OFFSET   =   0x28; 
_TRAP_F10_OFFSET   =   0x30; 
_TRAP_F12_OFFSET   =   0x38; 
_TRAP_F14_OFFSET   =   0x40; 
_TRAP_F16_OFFSET   =   0x48; 
_TRAP_F18_OFFSET   =   0x50; 
_TRAP_F20_OFFSET   =   0x58; 
_TRAP_F22_OFFSET   =   0x60; 
_TRAP_F24_OFFSET   =   0x68; 
_TRAP_F26_OFFSET   =   0x70; 
_TRAP_F28_OFFSET   =   0x78; 
_TRAP_F30_OFFSET   =   0x80; 
_TRAP_I0_OFFSET   =   0x88; 
_TRAP_I2_OFFSET   =   0x90; 
_TRAP_I4_OFFSET   =   0x98; 
_TRAP_I6_OFFSET   =   0xA0; 
_TRAP_Y_OFFSET   =   0xA8; 
_TRAP_PC_OFFSET   =   0xAC; 
_TRAP_TT_OFFSET   =   0xB0; 
/* RAM Architecture ......
 *BOOT PROM  : SRAM 
 * 0x4040_0000 ..0x4041_FFFC (128 K Bytes, eq to 32*4K PROM)
 * MAIN EXE  : SRAM
 * 0x4042_0000 ..0x405F_FFFC (1866K Bytes, eq to 464 *4K)
 *
 *
 *******For Lander Card *****************
 * 0x4000_0000 .. 0x401F_FFFC		Write Protected RAM
 * 0x4040_0000 .. 0x405F_FFFC		SRAM
 *
 *
 *******For General Card#1 ***************** 
 * 0x4000_0000 .. 0x401F_FFFC		Write Protected RAM
 * 0x4040_0000 .. 0x405F_FFFC		SRAM
 *
 *
 *
 *******For General Card#2 ***************** 
 * 0x4000_0000 .. 0x403F_FFFC		Write Protected RAM
 * 0x4040_0000 .. 0x407F_FFFC		SRAM
 *
 *
 */
