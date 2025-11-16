	! SPARCv8 Assembly Routine: yield
	! Usage: call yield ! with %o0 = pointer to context save area (void *)
	! Assumptions:
	! - Called in supervisor mode or with sufficient privileges.
	! - Number of register windows (NWINDOWS) = 8 (common implementation value).
	! - Context structure offsets (in bytes):
	! - Globals: 0 (g1-g7: 28 bytes, padded to 32)
	! - Windows: 32 (8 windows * 64 bytes each = 512 bytes)
	! - FP registers: 32 + 512 = 544 (32 f-regs * 4 bytes = 128 bytes)
	! - FSR: 544 + 128 = 672 (4 bytes)
	! - WIM: 676 (4 bytes)
	! - Original PSR: 680 (4 bytes)
	! - PC (return address): 684 (4 bytes)
	! - After saving, branches to 'scheduler' label (implement separately for restore and dispatch).
	! - FP state saved only if EF bit set in PSR.
	! - Traps disabled during save to prevent interference.

	.section .text
	.global yield
	
yield:
	! Disable traps (clear ET bit 5 in PSR)
	rd %psr, %l0 ! %l0 = original PSR
	mov %l0, %o5 ! save for later
	andn %l0, (1 << 5), %l0 ! clear ET
	wr %l0, 0x0, %psr ! write PSR
	nop; nop; nop ! delay for WRPSR

	! Save WIM
	rd %wim, %o4 ! %o4 = original WIM

	! Clear WIM to prevent traps during SAVE/RESTORE
	mov %g0, %wim
	nop; nop; nop

	! Save globals (g1-g7) at ctx + 0
	std %g1, [%o0 + 0] ! g1, g2
	std %g3, [%o0 + 8] ! g3, g4
	std %g5, [%o0 + 16] ! g5, g6
	st %g7, [%o0 + 24] ! g7

	! Get current CWP (bits 4:0 of PSR)
	rd %psr, %l3
	and %l3, 0x1f, %l3 ! %l3 = CWP

	! Base for windows save area
	add %o0, 32, %o1 ! %o1 = ctx->windows

	! Compute offset for current window: CWP * 64
	sll %l3, 6, %l4 ! %l4 = CWP << 6
	add %o1, %l4, %l5 ! %l5 = windows_base + offset

	! Save current window's locals and ins (i0-i7 are outs of previous, but save as i for consistency)
	std %l0, [%l5 + 0] ! l0, l1
	std %l2, [%l5 + 8] ! l2, l3
	std %l4, [%l5 + 16] ! l4, l5
	std %l6, [%l5 + 24] ! l6, l7
	std %i0, [%l5 + 32] ! i0, i1
	std %i2, [%l5 + 40] ! i2, i3
	std %i4, [%l5 + 48] ! i4, i5
	std %i6, [%l5 + 56] ! i6 (fp), i7 (ra)

	! Loop to save remaining 7 windows (NWINDOWS - 1)
	mov 7, %l6 ! counter
save_loop:
	save %g0, %g0, %g0 ! SAVE %g0, %g0, %g0: move to previous window

	! Get new CWP
	rd %psr, %l7
	and %l7, 0x1f, %l7 ! %l7 = new CWP

	! Compute offset: new_CWP * 64
	sll %l7, 6, %o2 ! %o2 = new_CWP << 6
	add %o1, %o2, %o3 ! %o3 = windows_base + offset

	! Save this window's locals and ins
	std %l0, [%o3 + 0]
	std %l2, [%o3 + 8]
	std %l4, [%o3 + 16]
	std %l6, [%o3 + 24]
	std %i0, [%o3 + 32]
	std %i2, [%o3 + 40]
	std %i4, [%o3 + 48]
	std %i6, [%o3 + 56]

	sub %l6, 1, %l6 ! decrement counter
	bne,a save_loop ! branch if not zero (annul delay slot if zero)
	nop ! delay slot

	! Now back to original window (after 7 RESTOREs below, but first save FP if enabled)
	! Check if FP enabled (EF bit 12 in original PSR)
	btst 12, %o5 ! test bit 12 in original PSR
	bne save_fp ! branch if set
	nop

no_fp:
	ba after_fp
	nop

save_fp:
	! Save FP registers (f0-f31) at ctx + 544 (16 double stores)
	add %o0, 544, %o1 ! %o1 = ctx->fp_regs base
	mov 0, %l0 ! offset = 0

fp_loop:
	std %f0, [%o1 + %l0] ! f0, f1
	add %l0, 8, %l0
	std %f2, [%o1 + %l0] ! f2, f3
	add %l0, 8, %l0
	std %f4, [%o1 + %l0] ! f4, f5
	add %l0, 8, %l0
	std %f6, [%o1 + %l0] ! f6, f7
	add %l0, 8, %l0
	std %f8, [%o1 + %l0] ! f8, f9
	add %l0, 8, %l0
	std %f10, [%o1 + %l0] ! f10, f11
	add %l0, 8, %l0
	std %f12, [%o1 + %l0] ! f12, f13
	add %l0, 8, %l0
	std %f14, [%o1 + %l0] ! f14, f15
	add %l0, 8, %l0
	std %f16, [%o1 + %l0] ! f16, f17
	add %l0, 8, %l0
	std %f18, [%o1 + %l0] ! f18, f19
	add %l0, 8, %l0
	std %f20, [%o1 + %l0] ! f20, f21
	add %l0, 8, %l0
	std %f22, [%o1 + %l0] ! f22, f23
	add %l0, 8, %l0
	std %f24, [%o1 + %l0] ! f24, f25
	add %l0, 8, %l0
	std %f26, [%o1 + %l0] ! f26, f27
	add %l0, 8, %l0
	std %f28, [%o1 + %l0] ! f28, f29
	add %l0, 8, %l0
	std %f30, [%o1 + %l0] ! f30, f31

	! Save FSR at ctx + 672
	st %fsr, [%o0 + 672]

after_fp:
	! Restore original WIM
	wr %o4, 0x0, %wim
	nop; nop; nop

	! Return to original window (we are at CWP = original +1 mod 8, do 7 RESTORE)
	mov 7, %l6
restore_loop:
	restore %g0, %g0, %g0 ! RESTORE %g0, %g0, %g0
	sub %l6, 1, %l6
	bne,a restore_loop
	nop

	! Now back at original CWP, save metadata
	st %o4, [%o0 + 676] ! save WIM
	st %o5, [%o0 + 680] ! save original PSR
	st %o7, [%o0 + 684] ! save PC (return address from call to yield)

	! Re-enable traps (set ET in PSR)
	rd %psr, %l0
	or %l0, (1 << 5), %l0 ! set ET
	wr %l0, 0x0, %psr
	nop; nop; nop

	! Jump to scheduler (restore another context and resume)
	! ba scheduler ! Replace with actual scheduler address/symbol
	nop ! delay slot

	! End of yield routine

	! Note: The 'scheduler' should implement the symmetric restore:
	! - Load globals from new_ctx
	! - Load WIM, clear it
	! - Disable traps
	! - Load windows in reverse order: start with target CWP, load l/i, then loop 7 RESTORE + load for each
	! - Load FP if EF set
	! - Load FSR if FP
	! - Load PSR (set EF if needed, but without ET)
	! - Load PC into %i7 or appropriate
	! - Restore WIM
	! - Enable traps
	! - JMPL %o7 (loaded PC), %g0 to resume
