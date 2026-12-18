# MCUPM EEMSN voltage offset (MT6835, vegas) - found 2026-12-18

Firmware: mcupm_a partition (dumped from rooted Android), "tinysys-mcupm-RV33_A",
RISC-V payload at +0x200 (125652 bytes, loads at 0). Custom branch-on-constant
instructions use opcode 0x67, f3!=0, Andes BEQC-style bit layout.

- EEMSN task registers IPI channel 7 (empty callback 0x818c, task loop 0x7ffa,
  msg buffer 0x1e3ac = {cmd, arg0, arg1, arg2}).
- cmd 11 (handler 0x8110): det[arg0]+0xdd = (s8)arg1, then recompute (0x7c18).
  Recompute: volt = table + zone(temp) + (s8)offset, 6.25 mV steps.
- Linux side (stock mcupm.ko mcupm_mbox_pin_send[7]): mailbox 7, offset 0, 4 words.
  Write msg to 0x0c55ff60, then BIT(7) to set reg 0x0c562004. Send status 0x0c562000,
  firmware ack sets BIT(7) in recv status 0x0c560078 (clear via 0x0c560074).
- det 0 = little rail (vbuck4 + vsram_proc2, shared with CCI), det 1 = big (vbuck1 + vsram_proc1).
- Verified: +2 -> +12.5 mV on each; big +16 -> 900 mV idle, 881 mV under 80 s all-core
  load (firmware load/temperature trim stays relative), stress PASS. Offset 0 restores stock.
- Stock Android never sends EEM commands (no module uses channel 7).
- DO NOT read MCUPM reserved DRAM 0x7fe70000: EMI-protected, kernel panic.
Tool: eemoff.c (send=1 cmd=11 a0=<det> a1=<steps>).

## Cross-check with public MediaTek kernels (agy research, 2026-12-18)
Matches: CH_S_EEMSN = 7; send pin mbox 7 offset 0, 4 words; ack pin mbox 7 slot 0x14
(+0x50), 1 word; regs set 0x0c562004 / clr 0x0c560074 / send 0x0c562000 / recv 0x0c560078;
cmd 11 = IPI_EEMSN_OFFSET_PROC_WRITE (arg0 det, arg1 offset; stock proc limits -30..30,
1 step = 6.25 mV). Our firmware dispatch (15 = log enable, 19 = SN enable) follows the 5.10
enum: 6 DEBUG, 12 SETCLAMP, 17 EN_PROC_WRITE (EEM on/off), 19 SNEN_PROC_WRITE.
Dets here are 3: 0 L, 1 B, 2 CCI. eemsn_log on 5.10 lives in ESRAM 0x00112800 (0x1800), not tested.
eemoff.c now waits for and clears the ack (write BIT(7) to clr) like mtk_mbox_polling().
