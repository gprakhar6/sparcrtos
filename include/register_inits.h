#ifndef _REGISTER_INITS_H_
#define _REGISTER_INITS_H_

/* Register initial values (writable fields only) */

/* Table 25. Processor State Register */

#define I_PSR_N            0x0        /* result < 0 */
#define I_PSR_Z            0x0        /* result == 0 */
#define I_PSR_V            0x0        /* result overflow */
#define I_PSR_C            0x0        /* carry */
#define I_PSR_PIL          0x0        /* interrupt level */
#define I_PSR_S            0x1        /* supervisor mode */
#define I_PSR_PS           0x0        /* prior value of s */
#define I_PSR_ET           0x0        /* traps enabled */
#define I_PSR_CWP          0x7        /* current window pointer */

/* Table 26. Window Invalid Mask */

#define I_WIM_WINDOWS      0x02       /* invalid windows */

/* Table 27. Y Register */

#define I_Y_Y              0x0000000  /* the Y register */

/* Table 28. Trap Base Address */

#define I_TBR_TBA          0x00000    /* trap base address */

/* Table 29. Program Counters */

#define I_PC_PC            0x0000000  /* pc */

/* Table 30. Program Counters */

#define I_NPC_NPC          0x0000000  /* next pc */

/* Table 33. Register File Protection Control Register */

#define I_ASR16_CNT        0x0        /* error counter */
#define I_ASR16_TCB        0x00       /* test checkbits */
#define I_ASR16_TE         0x0        /* EDAC test enable */
#define I_ASR16_DI         0x0        /* disable EDAC function */

/* Table 35. FPU Status Register */

#define I_FSR_RD           0x0        /* rounding direction */
#define I_FSR_TEM          0x00       /* trap enable mask */

/* Table 40. Memory Configuration Register 1 */

#define I_MCFG1_IOWDH      0x1        /* I/O bus width */
#define I_MCFG1_BRDYN      0x1        /* Bus ready enable for I/O */
#define I_MCFG1_BEXCN      0x0        /* Bus error enable */
#define I_MCFG1_IOWS       0xf        /* I/O waitstates */
#define I_MCFG1_IOP        0x1        /* I/O protection */
#define I_MCFG1_PRBSZ      0xf        /* Prom bank size */
#define I_MCFG1_PRWEN      0x1        /* Prom write enable */
#define I_MCFG1_PRWDH      0x2       /* Prom width */
#define I_MCFG1_PRWWS      0xa        /* Prom write waitstates */
#define I_MCFG1_PRRWS      0x8        /* Prom read waitstates */

/* Table 41. Memory Configuration Register 2 */

#define I_MCFG2_SDRREF     0x0        /* SDRAM refresh */
#define I_MCFG2_TRP        0x0        /* SDRAM tRP timing */
#define I_MCFG2_RTFC       0x0        /* SDRAM tRFC timing */
#define I_MCFG2_SDRCAS     0x0        /* SDRAM CAS delay */
#define I_MCFG2_SDRBS      0x0        /* SDRAM bank size */
#define I_MCFG2_SDRCLS     0x0        /* SDRAM column size */
#define I_MCFG2_SDMCMD     0x0        /* SDRAM command */
#define I_MCFG2_SE         0x0        /* SDRAM enable */
#define I_MCFG2_SI         0x0        /* SRAM disable */
#define I_MCFG2_RAMBS      0x8        /* SRAM bank size */
#define I_MCFG2_BRDY       0x0        /* Bus ready enable */
#define I_MCFG2_RMW        0x1        /* Read-modify-write */
#define I_MCFG2_RAMWDH     0x2        /* SRAM bus width */
#define I_MCFG2_RAMWWS     0x1        /* SRAM write waitstates */
#define I_MCFG2_RAMRWS     0x1        /* SRAM read waitstates */

/* Table 42. Memory Configuration Register 3 */

#define I_MCFG3_ME         0x1        /* MEMORY EDAC */
#define I_MCFG3_SRCV       0x0000     /* SDRAM refresh counter reload */
#define I_MCFG3_WB         0x0        /* EDAC diagnostic write bypass */
#define I_MCFG3_RB         0x0        /* EDAC diagnostic read bypass */
#define I_MCFG3_RE         0x1        /* RAM EDAC enable */
#define I_MCFG3_PE         0x1        /* PROM EDAC enable */
#define I_MCFG3_TCB        0x00       /* Test checkbits */

/* Table 43. Write Protection Register 1 */

#define I_WPR1_EN          0x0        /* enable */
#define I_WPR1_BP          0x0        /* block protect */
#define I_WPR1_TAG         0x0000     /* address tag */
#define I_WPR1_MASK        0x0000     /* address mask */

/* Table 44. Write Protection Register 2 */

#define I_WPR2_EN          0x0        /* enable */
#define I_WPR2_BP          0x0        /* block protect */
#define I_WPR2_TAG         0x0000     /* address tag */
#define I_WPR2_MASK        0x0000     /* address mask */

/* Table 47. Fail Status Register */

#define I_FAILSR_CE        0x0        /* correctable EDAC error */
#define I_FAILSR_NE        0x0        /* new error */

/* Table 48. Cache Control Register */

#define I_CCR_DS           0x0        /* data cache snoop enable */
#define I_CCR_FD           0x0        /* flush data cache */
#define I_CCR_FI           0x0        /* flush insn cache */
#define I_CCR_FT           0x1        /* Fault Tolerant */
#define I_CCR_IB           0x1        /* insn burst fetch */
#define I_CCR_IP           0x0        /* insn cache flush pending */
#define I_CCR_DP           0x0        /* Data Cache flush pending */
#define I_CCR_ITE          0x0        /* insn cache tag error counter */
#define I_CCR_IDE          0x0        /* insn cache data error counter */
#define I_CCR_DTE          0x0        /* data cache tag error counter */
#define I_CCR_DDE          0x0        /* data cache error counter */
#define I_CCR_DF           0x0        /* data cache freeze on interrupt */
#define I_CCR_IF           0x0        /* insn cache freeze on interrupt */
#define I_CCR_DCS          0x3        /* data cache state */
#define I_CCR_ICS          0x3        /* insn cache state */

/* Table 49. Idle Register */

#define I_IDLE_IDLE        0x0000000  /*  */

/* Table 50. Timer 1 Count Register */

#define I_TIMC1_TIM1VAL    999999     /* timer 1 counter value */

/* Table 51. Timer 1 Reload Register */

#define I_TIMR1_TIM1RLD    999999     /* timer 1 reload value */

/* Table 52. Timer 1 Control Register */

#define I_TIMCTR1_LD1      0x1        /* load counter */
#define I_TIMCTR1_RL1      0x1        /* reload counter */
#define I_TIMCTR1_EN1      0x1        /* enable counter */

/* Table 53. Watchdog Register */

#define I_WDG_WDC          1999999    /* watchdog counter */

/* Table 54. Timer Counter Register 2 */

#define I_TIMC2_TIM2VAL    0x000000   /* timer 2 counter value */

/* Table 55. Timer 2 Reload Register */

#define I_TIMR2_TIM2RLD    0x000000   /* timer 2 reload value */

/* Table 56. Timer 2 Control Register */

#define I_TIMCTR2_LD2      0x0        /* load counter */
#define I_TIMCTR2_RL2      0x0        /* reload counter */
#define I_TIMCTR2_EN2      0x0        /* enable counter */

/* Table 57. Prescalar Counter Register */

#define I_SCAC_VALUE       0x000      /* prescalar counter value */

/* Table 58. Prescaler Reload Register */

#define I_SCAR_VALUE       99         /* prescalar reload value */

/* Table 59. UART 1 Data Register 1 */

#define I_UAD1_RTD1        0x00       /* rx or tx data */

/* Table 60. UART1 Status Register */

#define I_UAS1_FE          0x0        /* framing error */
#define I_UAS1_PE          0x0        /* parity error */
#define I_UAS1_OV          0x0        /* overrun */
#define I_UAS1_BR          0x0        /* break received */
#define I_UAS1_TH          0x1        /* tx hold register empty */
#define I_UAS1_TS          0x1        /* tx shift register empty */
#define I_UAS1_DR          0x0        /* data ready */

/* Table 61. UART 1 Control Register */

#define I_UAC1_EC          0x0        /* external clock */
#define I_UAC1_LB          0x0        /* loop back */
#define I_UAC1_FL          0x0        /* flow control */
#define I_UAC1_PE          0x0        /* parity enable */
#define I_UAC1_PS          0x0        /* parity select */
#define I_UAC1_TI          0x1        /* tx interrupt enable */
#define I_UAC1_RI          0x1        /* rx interrupt enable */
#define I_UAC1_TE          0x1        /* tx enable */
#define I_UAC1_RE          0x1        /* rx enable */

/* Table 62. UART1 Scalar Register */

#define I_UASCA1_VALUE     0x000      /* scaler value */

/* Table 63. UART2 Data Register */

#define I_UAD2_RTD2        0x00       /* rx or tx data */

/* Table 64. UART2 Status Register */

#define I_UAS2_FE          0x0        /* framing error */
#define I_UAS2_PE          0x0        /* parity error */
#define I_UAS2_OV          0x0        /* overrun */
#define I_UAS2_BR          0x0        /* break received */
#define I_UAS2_TH          0x1        /* tx hold register empty */
#define I_UAS2_TS          0x1        /* tx shift register empty */
#define I_UAS2_DR          0x0        /* data ready */

/* Table 65. UART2 Control Register */

#define I_UAC2_EC          0x0        /* external clock */
#define I_UAC2_LB          0x0        /* loop back */
#define I_UAC2_FL          0x0        /* flow control */
#define I_UAC2_PE          0x0        /* parity enable */
#define I_UAC2_PS          0x0        /* parity select */
#define I_UAC2_TI          0x1        /* tx interrupt enable */
#define I_UAC2_RI          0x1        /* rx interrupt enable */
#define I_UAC2_TE          0x1        /* tx enable */
#define I_UAC2_RE          0x1        /* rx enable */

/* Table 66. UART2 Scalar Register */

#define I_UASCA2_VALUE     0x000      /* scaler value */

/* Table 67. Interrupt Mask and Priority Register */

#define I_ITMP_ILEVEL      0x0000     /* interrupt level */
#define I_ITMP_IMASK       0x0080     /* interrupt mask */

/* Table 69. Interrupt Force Register */

#define I_ITF_IFORCE       0x0000     /* interrupt force */

/* Table 70. Interrupt Clear Register */

#define I_ITC_ICLEAR       0x0000     /* interrupt clear */

/* Table 71. I/O Port Data Register */

#define I_IODAT_IOD15     0x0     /* Out port data : D15*/
#define I_IODAT_IOD14     0x0     /* Out port data : D15*/
#define I_IODAT_IOD13     0x0     /* Out port data : D15*/
#define I_IODAT_IOD12     0x0     /* Out port data : D15*/
#define I_IODAT_IOD11     0x0     /* Out port data : D15*/
#define I_IODAT_IOD10     0x0     /* Out port data : D15*/
#define I_IODAT_IOD09     0x0     /* Out port data : D09*/
#define I_IODAT_IOD08     0x0     /* Out port data : D08*/
#define I_IODAT_IOD07     0x0     /* Out port data : D07*/
#define I_IODAT_IOD06     0x1     /* Out port data : D06 (EEPROM ResetN En(1)/Dis(0) , For Write/Read, EEPROM should be 1)*/
#define I_IODAT_IOD05     0x0     /* Out port data : D05 (Unused )*/
#define I_IODAT_IOD04     0x0     /* Out port data : D04 (RAM Bank#1 Write En(0) /Dis(1)*/
#define I_IODAT_IOD03     0x0     /* Out port data : D03 (RAM Bank#0 Write En(0) /Dis(1) */
#define I_IODAT_IOD02     0x1     /* Out port data : D02 (EDAC PROM En/Dis) */
#define I_IODAT_IOD01     0x1     /* Out port data : D01* (D01 & D00 are together 10 For PROM Data Width)*/
#define I_IODAT_IOD00     0x0     /* Out port data : D00 */

/* Table 72. I/O Port Direction Register */

#define I_IODIR_MEDDIR     0x0        /* direction of D[15:8] */
#define I_IODIR_LOWDIR     0x0        /* direction of D[7:0] */
#define I_IODIR_IODIR      0x0000     /* direction of 15-0 */

/* Table 73. I/O Port Interrupt Register */

#define I_IOIT_EN3         0x0        /* enable */
#define I_IOIT_LE3         0x0        /* level/edge */
#define I_IOIT_PL3         0x0        /* polarity */
#define I_IOIT_ISEL3       0x00       /* port select */
#define I_IOIT_EN2         0x0        /* enable */
#define I_IOIT_LE2         0x0        /* level/edge */
#define I_IOIT_PL2         0x0        /* polarity */
#define I_IOIT_ISEL2       0x00       /* port select */
#define I_IOIT_EN1         0x0        /* enable */
#define I_IOIT_LE1         0x0        /* level/edge */
#define I_IOIT_PL1         0x0        /* polarity */
#define I_IOIT_ISEL1       0x00       /* port select */
#define I_IOIT_EN0         0x0        /* enable */
#define I_IOIT_LE0         0x0        /* level/edge */
#define I_IOIT_PL0         0x0        /* polarity */
#define I_IOIT_ISEL0       0x00       /* port select */

/* Table 100. DSU Trace Buffer Control Register */

#define I_TBC_TA           0x0        /* trace AHB enable */
#define I_TBC_TI           0x0        /* trace instruction enable */
#define I_TBC_AHB_INDEX    0x000      /* AHB trace index counter */
#define I_TBC_INST_INDEX   0x000      /* inst trace index counter */

/* Table 101. DSU Control Register */

#define I_DSUC_DCNT        0x000      /* trace buffer delay counter */
#define I_DSUC_RE          0x0        /* reset error mode */
#define I_DSUC_DR          0x0        /* debug mode response */
#define I_DSUC_LR          0x0        /* link response */
#define I_DSUC_SS          0x0        /* single step */
#define I_DSUC_PE          0x0        /* processor error mode */
#define I_DSUC_DE          0x0        /* delay counter enable */
#define I_DSUC_BZ          0x0        /* break on error traps */
#define I_DSUC_BX          0x0        /* break on trap */
#define I_DSUC_BD          0x0        /* break on DSU breakpoint */
#define I_DSUC_BN          0x0        /* break now */
#define I_DSUC_BS          0x0        /* break on S/W breakpoint */
#define I_DSUC_BW          0x0        /* break on IU watchpoint */
#define I_DSUC_BE          0x0        /* break on error */
#define I_DSUC_FT          0x0        /* freeze timers */
#define I_DSUC_BT          0x0        /* break on trace */
#define I_DSUC_DM          0x0        /* delay counter mode */
#define I_DSUC_TE          0x0        /* trace enable */

/* Table 103. DSU Trap Register */

#define I_DTR_EM           0x0        /* error mode */
#define I_DTR_TRAP_TYPE    0x00       /* 8-bit SPARC trap type */

/* Table 104. Break Address Register 1 */

#define I_BAD1_BADD        0x0000000  /* break address */
#define I_BAD1_EX          0x0        /* break on executed insn */

/* Table 105. Break Mask Register 1 */

#define I_BMA1_BMA         0x0000000  /*  */
#define I_BMA1_LD          0x0        /* break on AHB load */
#define I_BMA1_ST          0x0        /* break on AHB write */

/* Table 106. Break Address Register 2 */

#define I_BAD2_BADD        0x0000000  /*  */
#define I_BAD2_EX          0x0        /*  */

/* Table 107. Break Mask Register 2 */

#define I_BMA2_BMA         0x0000000  /*  */
#define I_BMA2_LD          0x0        /* break on AHB load */
#define I_BMA2_ST          0x0        /* break on AHB write */

/* Table 108. DSU UART Control Register */

#define I_DSUUC_RE         0x0        /* receiver enable */

/* Table 109. DSU UART Scalar Reload Register */

#define I_DSUUSR_VALUE     ((((CLOCK_FREQUENCY * 10) / (DSU_RATE * 8)) - 5) / 10)     /* scalar reload value */

/* Table 18. IU/FPU register file */

#define I_WFILE_R          0x0000000  /* window regs */

/* Table 18. IU/FPU register file */

#define I_GFILE_R          0x0000000  /* global regs */

/* Table 18. IU/FPU register file */

#define I_FFILE_R          0x0000000  /* FPU regs */

/* Bit masks for EDAC bits diagnostic write/read access. */
#define FTMCTRL_MCFG3_WB (1<<11)
#define FTMCTRL_MCFG3_RB (1<<10)

#endif /* not _REGISTER_INITS_H_ */

