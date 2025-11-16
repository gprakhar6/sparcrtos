#ifndef _REGISTER_MACROS_H_
#define _REGISTER_MACROS_H_

/* Table 25. Processor State Register */

#define I_PSR (\
  ((I_PSR_N << 23) & 0x00800000) | \
  ((I_PSR_Z << 22) & 0x00400000) | \
  ((I_PSR_V << 21) & 0x00200000) | \
  ((I_PSR_C << 20) & 0x00100000) | \
  ((I_PSR_PIL << 8) & 0x00000f00) | \
  ((I_PSR_S << 7) & 0x00000080) | \
  ((I_PSR_PS << 6) & 0x00000040) | \
  ((I_PSR_ET << 5) & 0x00000020) | \
  ((I_PSR_CWP << 0) & 0x0000001f))

/* Table 26. Window Invalid Mask */

#define I_WIM (\
  ((I_WIM_WINDOWS << 0) & 0x000000ff))

/* Table 27. Y Register */

#define I_Y (\
  ((I_Y_Y << 0) & 0xffffffff))

/* Table 28. Trap Base Address */

#define I_TBR (\
  ((I_TBR_TBA << 12) & 0xfffff000))

/* Table 29. Program Counters */

#define I_PC (\
  ((I_PC_PC << 0) & 0xffffffff))

/* Table 30. Program Counters */

#define I_NPC (\
  ((I_NPC_NPC << 0) & 0xffffffff))

/* Table 33. Register File Protection Control Register */

#define I_ASR16 (\
  ((I_ASR16_CNT << 9) & 0x00000e00) | \
  ((I_ASR16_TCB << 2) & 0x000001fc) | \
  ((I_ASR16_TE << 1) & 0x00000002) | \
  ((I_ASR16_DI << 0) & 0x00000001))

/* Table 35. FPU Status Register */

#define I_FSR (\
  ((I_FSR_RD << 30) & 0xc0000000) | \
  ((I_FSR_TEM << 23) & 0x0f800000))

/* Table 40. Memory Configuration Register 1 */

#define I_MCFG1 (\
  ((I_MCFG1_IOWDH << 27) & 0x18000000) | \
  ((I_MCFG1_BRDYN << 26) & 0x04000000) | \
  ((I_MCFG1_BEXCN << 25) & 0x02000000) | \
  ((I_MCFG1_IOWS << 20) & 0x00f00000) | \
  ((I_MCFG1_IOP << 19) & 0x00080000) | \
  ((I_MCFG1_PRBSZ << 14) & 0x0003c000) | \
  ((I_MCFG1_PRWEN << 11) & 0x00000800) | \
  ((I_MCFG1_PRWDH << 8) & 0x00000300) | \
  ((I_MCFG1_PRWWS << 4) & 0x000000f0) | \
  ((I_MCFG1_PRRWS << 0) & 0x0000000f))

/* Table 41. Memory Configuration Register 2 */

#define I_MCFG2 (\
  ((I_MCFG2_SDRREF << 31) & 0x80000000) | \
  ((I_MCFG2_TRP << 30) & 0x40000000) | \
  ((I_MCFG2_RTFC << 27) & 0x38000000) | \
  ((I_MCFG2_SDRCAS << 26) & 0x04000000) | \
  ((I_MCFG2_SDRBS << 23) & 0x03800000) | \
  ((I_MCFG2_SDRCLS << 21) & 0x00600000) | \
  ((I_MCFG2_SDMCMD << 19) & 0x00180000) | \
  ((I_MCFG2_SE << 14) & 0x00004000) | \
  ((I_MCFG2_SI << 13) & 0x00002000) | \
  ((I_MCFG2_RAMBS << 9) & 0x00001e00) | \
  ((I_MCFG2_BRDY << 7) & 0x00000080) | \
  ((I_MCFG2_RMW << 6) & 0x00000040) | \
  ((I_MCFG2_RAMWDH << 4) & 0x00000030) | \
  ((I_MCFG2_RAMWWS << 2) & 0x0000000c) | \
  ((I_MCFG2_RAMRWS << 0) & 0x00000003))

/* Table 42. Memory Configuration Register 3 */

#define I_MCFG3 (\
  ((I_MCFG3_ME << 27) & 0x08000000) | \
  ((I_MCFG3_SRCV << 12) & 0x07fff000) | \
  ((I_MCFG3_WB << 11) & 0x00000800) | \
  ((I_MCFG3_RB << 10) & 0x00000400) | \
  ((I_MCFG3_RE << 9) & 0x00000200) | \
  ((I_MCFG3_PE << 8) & 0x00000100) | \
  ((I_MCFG3_TCB << 0) & 0x000000ff))

/* Table 43. Write Protection Register 1 */

#define I_WPR1 (\
  ((I_WPR1_EN << 31) & 0x80000000) | \
  ((I_WPR1_BP << 30) & 0x40000000) | \
  ((I_WPR1_TAG << 15) & 0x3fff8000) | \
  ((I_WPR1_MASK << 0) & 0x00007fff))

/* Table 44. Write Protection Register 2 */

#define I_WPR2 (\
  ((I_WPR2_EN << 31) & 0x80000000) | \
  ((I_WPR2_BP << 30) & 0x40000000) | \
  ((I_WPR2_TAG << 15) & 0x3fff8000) | \
  ((I_WPR2_MASK << 0) & 0x00007fff))

/* Table 47. Fail Status Register */

#define I_FAILSR (\
  ((I_FAILSR_CE << 9) & 0x00000200) | \
  ((I_FAILSR_NE << 8) & 0x00000100))

/* Table 48. Cache Control Register */

#define I_CCR (\
  ((I_CCR_DS << 23) & 0x00800000) | \
  ((I_CCR_FD << 22) & 0x00400000) | \
  ((I_CCR_FI << 21) & 0x00200000) | \
  ((I_CCR_FT << 19) & 0x00180000) | \
  ((I_CCR_IB << 16) & 0x00010000) | \
  ((I_CCR_IP << 15) & 0x00008000) | \
  ((I_CCR_DP << 14) & 0x00004000) | \
  ((I_CCR_ITE << 12) & 0x00003000) | \
  ((I_CCR_IDE << 10) & 0x00000c00) | \
  ((I_CCR_DTE << 8) & 0x00000300) | \
  ((I_CCR_DDE << 6) & 0x000000c0) | \
  ((I_CCR_DF << 5) & 0x00000020) | \
  ((I_CCR_IF << 4) & 0x00000010) | \
  ((I_CCR_DCS << 2) & 0x0000000c) | \
  ((I_CCR_ICS << 0) & 0x00000003))

/* Table 49. Idle Register */

#define I_IDLE (\
  ((I_IDLE_IDLE << 0) & 0xffffffff))

/* Table 50. Timer 1 Count Register */

#define I_TIMC1 (\
  ((I_TIMC1_TIM1VAL << 0) & 0x00ffffff))

/* Table 51. Timer 1 Reload Register */

#define I_TIMR1 (\
  ((I_TIMR1_TIM1RLD << 0) & 0x00ffffff))

/* Table 52. Timer 1 Control Register */

#define I_TIMCTR1 (\
  ((I_TIMCTR1_LD1 << 2) & 0x00000004) | \
  ((I_TIMCTR1_RL1 << 1) & 0x00000002) | \
  ((I_TIMCTR1_EN1 << 0) & 0x00000001))

/* Table 53. Watchdog Register */

#define I_WDG (\
  ((I_WDG_WDC << 0) & 0x00ffffff))

/* Table 54. Timer Counter Register 2 */

#define I_TIMC2 (\
  ((I_TIMC2_TIM2VAL << 0) & 0x00ffffff))

/* Table 55. Timer 2 Reload Register */

#define I_TIMR2 (\
  ((I_TIMR2_TIM2RLD << 0) & 0x00ffffff))

/* Table 56. Timer 2 Control Register */

#define I_TIMCTR2 (\
  ((I_TIMCTR2_LD2 << 2) & 0x00000004) | \
  ((I_TIMCTR2_RL2 << 1) & 0x00000002) | \
  ((I_TIMCTR2_EN2 << 0) & 0x00000001))

/* Table 57. Prescalar Counter Register */

#define I_SCAC (\
  ((I_SCAC_VALUE << 0) & 0x000003ff))

/* Table 58. Prescaler Reload Register */

#define I_SCAR (\
  ((I_SCAR_VALUE << 0) & 0x000003ff))

/* Table 59. UART 1 Data Register 1 */

#define I_UAD1 (\
  ((I_UAD1_RTD1 << 0) & 0x000000ff))

/* Table 60. UART1 Status Register */

#define I_UAS1 (\
  ((I_UAS1_FE << 6) & 0x00000040) | \
  ((I_UAS1_PE << 5) & 0x00000020) | \
  ((I_UAS1_OV << 4) & 0x00000010) | \
  ((I_UAS1_BR << 3) & 0x00000008) | \
  ((I_UAS1_TH << 2) & 0x00000004) | \
  ((I_UAS1_TS << 1) & 0x00000002) | \
  ((I_UAS1_DR << 0) & 0x00000001))

/* Table 61. UART 1 Control Register */

#define I_UAC1 (\
  ((I_UAC1_EC << 8) & 0x00000100) | \
  ((I_UAC1_LB << 7) & 0x00000080) | \
  ((I_UAC1_FL << 6) & 0x00000040) | \
  ((I_UAC1_PE << 5) & 0x00000020) | \
  ((I_UAC1_PS << 4) & 0x00000010) | \
  ((I_UAC1_TI << 3) & 0x00000008) | \
  ((I_UAC1_RI << 2) & 0x00000004) | \
  ((I_UAC1_TE << 1) & 0x00000002) | \
  ((I_UAC1_RE << 0) & 0x00000001))

/* Table 62. UART1 Scalar Register */

#define I_UASCA1 (\
  ((I_UASCA1_VALUE << 0) & 0x00000fff))

/* Table 63. UART2 Data Register */

#define I_UAD2 (\
  ((I_UAD2_RTD2 << 0) & 0x000000ff))

/* Table 64. UART2 Status Register */

#define I_UAS2 (\
  ((I_UAS2_FE << 6) & 0x00000040) | \
  ((I_UAS2_PE << 5) & 0x00000020) | \
  ((I_UAS2_OV << 4) & 0x00000010) | \
  ((I_UAS2_BR << 3) & 0x00000008) | \
  ((I_UAS2_TH << 2) & 0x00000004) | \
  ((I_UAS2_TS << 1) & 0x00000002) | \
  ((I_UAS2_DR << 0) & 0x00000001))

/* Table 65. UART2 Control Register */

#define I_UAC2 (\
  ((I_UAC2_EC << 8) & 0x00000100) | \
  ((I_UAC2_LB << 7) & 0x00000080) | \
  ((I_UAC2_FL << 6) & 0x00000040) | \
  ((I_UAC2_PE << 5) & 0x00000020) | \
  ((I_UAC2_PS << 4) & 0x00000010) | \
  ((I_UAC2_TI << 3) & 0x00000008) | \
  ((I_UAC2_RI << 2) & 0x00000004) | \
  ((I_UAC2_TE << 1) & 0x00000002) | \
  ((I_UAC2_RE << 0) & 0x00000001))

/* Table 66. UART2 Scalar Register */

#define I_UASCA2 (\
  ((I_UASCA2_VALUE << 0) & 0x00000fff))

/* Table 67. Interrupt Mask and Priority Register */

#define I_ITMP (\
  ((I_ITMP_ILEVEL << 17) & 0xfffe0000) | \
  ((I_ITMP_IMASK << 1) & 0x0000fffe))

/* Table 69. Interrupt Force Register */

#define I_ITF (\
  ((I_ITF_IFORCE << 1) & 0x0000fffe))

/* Table 70. Interrupt Clear Register */

#define I_ITC (\
  ((I_ITC_ICLEAR << 1) & 0x0000fffe))

/* Table 71. GPIO   Data output Register */

#define I_GPIODOR (\
  ((I_IODAT_IOD15 << 15) & 0x00008000) | \
  ((I_IODAT_IOD14 << 14) & 0x00004000) | \
  ((I_IODAT_IOD13 << 13) & 0x00002000) | \
  ((I_IODAT_IOD12 << 12) & 0x00001000) | \
  ((I_IODAT_IOD11 << 11) & 0x00000800) | \
  ((I_IODAT_IOD10 << 10) & 0x00000400) | \
  ((I_IODAT_IOD09 << 9)  & 0x00000200) | \
  ((I_IODAT_IOD08 << 8)  & 0x00000100) | \
  ((I_IODAT_IOD07 << 7)  & 0x00000080) | \
  ((I_IODAT_IOD06 << 6)  & 0x00000040) | \
  ((I_IODAT_IOD05 << 5)  & 0x00000020) | \
  ((I_IODAT_IOD04 << 4)  & 0x00000010) | \
  ((I_IODAT_IOD03 << 3)  & 0x00000008) | \
  ((I_IODAT_IOD02 << 2)  & 0x00000004) | \
  ((I_IODAT_IOD01 << 1)  & 0x00000002) | \
  ((I_IODAT_IOD00 << 0)  & 0x00000001))

/* Table 72. I/O Port Direction Register */

#define I_IODIR (\
  ((I_IODIR_MEDDIR << 17) & 0x00020000) | \
  ((I_IODIR_LOWDIR << 16) & 0x00010000) | \
  ((I_IODIR_IODIR << 0) & 0x0000ffff))

/* Table 73. I/O Port Interrupt Register */

#define I_IOIT (\
  ((I_IOIT_EN3 << 31) & 0x80000000) | \
  ((I_IOIT_LE3 << 30) & 0x40000000) | \
  ((I_IOIT_PL3 << 29) & 0x20000000) | \
  ((I_IOIT_ISEL3 << 24) & 0x1f000000) | \
  ((I_IOIT_EN2 << 23) & 0x00800000) | \
  ((I_IOIT_LE2 << 22) & 0x00400000) | \
  ((I_IOIT_PL2 << 21) & 0x00200000) | \
  ((I_IOIT_ISEL2 << 16) & 0x001f0000) | \
  ((I_IOIT_EN1 << 15) & 0x00008000) | \
  ((I_IOIT_LE1 << 14) & 0x00004000) | \
  ((I_IOIT_PL1 << 13) & 0x00002000) | \
  ((I_IOIT_ISEL1 << 8) & 0x00001f00) | \
  ((I_IOIT_EN0 << 7) & 0x00000080) | \
  ((I_IOIT_LE0 << 6) & 0x00000040) | \
  ((I_IOIT_PL0 << 5) & 0x00000020) | \
  ((I_IOIT_ISEL0 << 0) & 0x0000001f))

/* Table 100. DSU Trace Buffer Control Register */

#define I_TBC (\
  ((I_TBC_TA << 25) & 0x02000000) | \
  ((I_TBC_TI << 24) & 0x01000000) | \
  ((I_TBC_AHB_INDEX << 12) & 0x001ff000) | \
  ((I_TBC_INST_INDEX << 0) & 0x000001ff))

/* Table 101. DSU Control Register */

#define I_DSUC (\
  ((I_DSUC_DCNT << 20) & 0x1ff00000) | \
  ((I_DSUC_RE << 19) & 0x00080000) | \
  ((I_DSUC_DR << 18) & 0x00040000) | \
  ((I_DSUC_LR << 17) & 0x00020000) | \
  ((I_DSUC_SS << 16) & 0x00010000) | \
  ((I_DSUC_PE << 15) & 0x00008000) | \
  ((I_DSUC_DE << 11) & 0x00000800) | \
  ((I_DSUC_BZ << 10) & 0x00000400) | \
  ((I_DSUC_BX << 9) & 0x00000200) | \
  ((I_DSUC_BD << 8) & 0x00000100) | \
  ((I_DSUC_BN << 7) & 0x00000080) | \
  ((I_DSUC_BS << 6) & 0x00000040) | \
  ((I_DSUC_BW << 5) & 0x00000020) | \
  ((I_DSUC_BE << 4) & 0x00000010) | \
  ((I_DSUC_FT << 3) & 0x00000008) | \
  ((I_DSUC_BT << 2) & 0x00000004) | \
  ((I_DSUC_DM << 1) & 0x00000002) | \
  ((I_DSUC_TE << 0) & 0x00000001))

/* Table 103. DSU Trap Register */

#define I_DTR (\
  ((I_DTR_EM << 12) & 0x00001000) | \
  ((I_DTR_TRAP_TYPE << 4) & 0x00000ff0))

/* Table 104. Break Address Register 1 */

#define I_BAD1 (\
  ((I_BAD1_BADD << 2) & 0xfffffffc) | \
  ((I_BAD1_EX << 0) & 0x00000001))

/* Table 105. Break Mask Register 1 */

#define I_BMA1 (\
  ((I_BMA1_BMA << 2) & 0xfffffffc) | \
  ((I_BMA1_LD << 1) & 0x00000002) | \
  ((I_BMA1_ST << 0) & 0x00000001))

/* Table 106. Break Address Register 2 */

#define I_BAD2 (\
  ((I_BAD2_BADD << 2) & 0xfffffffc) | \
  ((I_BAD2_EX << 0) & 0x00000001))

/* Table 107. Break Mask Register 2 */

#define I_BMA2 (\
  ((I_BMA2_BMA << 2) & 0xfffffffc) | \
  ((I_BMA2_LD << 1) & 0x00000002) | \
  ((I_BMA2_ST << 0) & 0x00000001))

/* Table 108. DSU UART Control Register */

#define I_DSUUC (\
  ((I_DSUUC_RE << 0) & 0x00000001))

/* Table 109. DSU UART Scalar Reload Register */

#define I_DSUUSR (\
  ((I_DSUUSR_VALUE << 0) & 0x00003fff))

/* Table 18. IU/FPU register file */

#define I_WFILE (\
  ((I_WFILE_R << 0) & 0xffffffff))

/* Table 18. IU/FPU register file */

#define I_GFILE (\
  ((I_GFILE_R << 0) & 0xffffffff))

/* Table 18. IU/FPU register file */

#define I_FFILE (\
  ((I_FFILE_R << 0) & 0xffffffff))

#endif /* not _REGISTER_MACROS_H_ */

