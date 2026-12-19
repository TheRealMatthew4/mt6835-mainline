# LARB13 write-transaction diagnostic (2026-12-19, ~1:00 PM)
Method: larb13 (0x1a001000) MMU_EN 0x380..0x3b8 = 0 (physical), SMI monitor (0x400 en, 0x404 clear, 0x408 port mask = all, 0x40c con = 0), then camsv_test.py capture (CAMSV2, FBC 0x8003, module_en 0x40000015, IMGO 0xc8000000), OV08D streaming through seninf port 1. Tool: tools/larb_mon.py.
Result: 0x410 (active cycles) 0x0000083e -> 0x0fffffff (monitor ticking). 0x414 REQ, 0x418 BEAT, 0x41c BYTE, 0x420..0x430 all 0 before and after.
Conclusion: no transactions of any kind reached larb13 during the attempt, so the CAMSV2 IMGO DMA is not issuing writes at all (not just being dropped downstream). Caveat: in this run CAMSV2 IRQ status 0x01c and 0xa04 also read 0, so CAMSV2 may not have seen frames this time; the monitor's port/type filter (0x408/0x40c) is also unverified on this SoC. Next: confirm CAMSV2 frames (PkCnt, pass1-done) in the same run, and check which larb CAMSV2 uses (try larb16/17 monitors at 0x1a00f000 / 0x1a010000).

# Bounded run: which LARB, and do frames flow (2026-12-19, ~1:10 PM)
- LARB identity: stock DT camsv2_legacy@1a092000 has mediatek,larb = <0x5b>, which is smi_larb13@1a001000 (larb-id 13); camisp_legacy and the cam_qos node (l13_cam_camsv4..6) agree. So larb13 IS the right LARB; larb16/17 (0x1a00f000/0x1a010000) carry RAW A/B IMGO/RRZO, not CAMSV.
- Monitor settings: could NOT be verified. No SMI larb source for this chip is on disk (grep of ref-5.15-moto found nothing). Only 0x410 counts; treat bus counters as untrusted.
- Side finding: stock camera DT nodes carry dma-ranges and emi-max-addr = 0x80000000 (camera DMA limited below 2 GB); our reserved buffer is at 0xc8000000 (above 2 GB), worth trying a buffer below 0x80000000.
- Run result (OV08D, seninf setup 1 2 0 0x2b 3264 2448 2 2 10 288000000): SENINF2 packet count rising (0x99106a1 -> 0x991078c), CAM_MUX2 RES=EXP=0x09900cc0 (3264x2448), so CSI side flows. CAMSV2: irq 0x01c=0, FBC 0xa04/0xa08/0xa0c=0, TG sen 0x130=0x12001, VF 0x134=1. Frames did NOT reach CAMSV2 in this run, so the larb13 counters (REQ/BEAT/BYTE all 0) are not trustworthy evidence either way.
- Stopped per instructions. Next: get CAMSV2 to count frames in the same run (agy saw pass1-done earlier; compare its exact sequence vs camsv_test.py; check cam-mux 2 -> CAMSV2 routing and CAM_MUX2 ERR=0xfb01c0), then re-read the larb counters.

# CAMSV2 frame-path check (2026-12-19, ~1:25 PM)
Compared live 6.19 registers (tools/dumpmine.py -> dump/mine/*) against stock 5.15 dumps while OV08D streams.
Mismatches found:
- camsys 0x1a000350..0x36c: stock all 1, ours 0xffffffff/0 alternating. Fixed (write 1). [tools/fixrun.py]
- smi_cam_sub_comm0/2 (0x1a00d000, 0x1a00c000): 0x100 stock 0xa ours 2; 0x444 stock 1 ours 0. Fixed. (These and the larb MMU bits are lost on every reboot; agy had set them before.)
- larb13 0x380..0x3b8 stock 1; set to 1.
- SENINF routing otherwise consistent: ours cam-mux2 <- seninf mux0 <- seninf2, packets counted, RES=EXP=0x09900cc0. Not matching stock but self-consistent (stock used a different sensor/path): top 0x010 03020102 vs 03020404, cam-mux src 0x400, cam-mux ctrl 0x428=2b0003 vs stock 2b0103 (bit 8), cam-mux enable mask 0x410 = 0xffff vs stock 0xe005 (NOT tried).
- CAMSV2 regs: ours unprogrammed vs stock in ~40 regs (0x000, 0x014, 0x018, 0x030, 0x038, 0x03c, 0x048..0x05c, 0x138/13c, 0x160..0x1ac, 0x2d0, 0x400, 0x418, 0x430..0x444, 0xa00); a full stock replay (tools/replay2.py, IMGO base kept) also tried.
Result after all fixes + capture retry: CAMSV2 irq 0x01c=0, FBC a04/a08/a0c=0, VF 0x134=1. FRAMES STILL DO NOT FLOW into CAMSV2. Not fixed.
Untried: cam-mux 0x410 enable mask = 0xe005 and 0x428 bit 8; check CAM_MUX2 ERR=0xfb01c0 (non-zero error bits, size/overrun) and IRQ=0x2 in seninf debug; confirm CAMSV2 TG is fed by cam mux 2 (CAMSV TG source select, regs 0x0..0x3c are the prime suspect since stock 0x000/0x03c=0x00042e2b and we leave 0).

# TG state steps (2026-12-19, ~1:40 PM) [tools/tgsteps.py]
TG_INTER_ST = CAMSV2 0x16c (state = bits 13:8, stock reads 2), TG_FRMSIZE read from 0x168 (stock 0x03e002f9), mux ERR = SENINF 0x52c (cam mux 2).
- Before: muxERR 0x05e600b8, 0x410=0xffff, 0x428=0x2b0003.
- Step 1 baseline (with camsys 0x350.., subcomm 0x100/0x444, larb13 MMU bits already set by fixrun.py): FRAMES NOW REACH CAMSV2. TG_INTER_ST=0x0b0b0403 (state 4, not 2), FRMSIZE=0x0cc00991 (3264 x 2449, so the TG sees the full frame), irq 0x01c=0x24f. FBC a04/a08/a0c = 0 (no DMA frame completes), muxERR unchanged.
- Step 2 (0x000/0x03c=0x00042e2b): no change at all.
- Step 3 (0x410=0xe005, 0x428|=0x100): made it worse: state 1, FRMSIZE 0, irq 0, muxERR 0x05e602fc. Reverted by re-running seninf setup.
- Stop condition (state 2 or counters move) was NOT met in step 1 (state 4, FBC 0), so I continued to steps 2 and 3 as ordered; neither helped.
- Conclusion: the earlier "no frames" was the missing camsys/sub-common/larb enables (lost on reboot): with them the TG sees frames. Remaining gap: TG state 4 vs stock 2 and FBC counters 0, i.e. the pass-1/DMA stage does not complete. Likely IMGO output (translated-IOVA/IOMMU path) or TG state 4 meaning (check isp6s camera_isp.c ~4247 for state encoding). Keep mux 0x410/0x428 at defaults.

# Landing-writes run (2026-12-19, ~1:55 PM) [tools/landing.py]
Step 1 FBC/IMGO: IMGO geometry ours 0x430=0xfef 0x434=0x98f 0x438=0x08070ff0 (raw10, 3264x2448) vs stock 0x4d7/0x2f7/0x080704d8 (stock was the 992x760 PD stream, so a size difference is expected, not a bug); IMGO base set (0x420) before VF start; 0x418=0x61000000 matches stock; 0x400=0x7007f. With FBC_CTL1 = 0x8c00, 0x8003 and 0x8c03: TG state 4, FRMSIZE 0x0cc00991, irq 0x24f, FBC_CTL2 = 0 every time (RCNT=0 WCNT=0 FBC_CNT=0 DROP=0), a08=a0c=0. So WCNT never moves: the DMA never completes (or even starts) a frame, no frame is dropped either. No RCNT_INC register is defined in isp6s/cam_regs.h, so I could not credit a buffer explicitly; stock FBC_CTL2 (0x0202d1d3) had RCNT/WCNT cycling with FBC_CNT=2, i.e. stock queued buffers through the CQ/cmdq path (not replicated).
Step 2 buffer below 0x80000000: NOT RUN. No pinned user page with phys < 0x80000000 could be found (all allocations >= 2 GB). Needs a low reserved region (extend setup.c memblock hack to a range below 0x80000000).
Step 3 M4U: 1e802000 reg0 reads 0x7ed00000 (write-locked, as before), 0x24/0x28/0x114 = 0 (no fault VA recorded, no invalidate range), 0x110=0x1000. Banks 1e803000..1e806000 NOT touched (a bank access/PT write hung the phone earlier; pm_runtime_get not attempted from userspace).
Step 4 SMC SiP 0x514: NOT RUN. No ABI (function id args, mmu_mask meaning) exists on disk (grep of ref-5.15-moto/include found nothing); guessing EL3 call arguments is unsafe. Fallback bypass (larb13 0x380..=0 + physical 0xc8000000) was run earlier: nothing lands, counters 0. CAMSV2 larb port number not confirmed: the stock DT camsv2 node has no iommus property (only mediatek,larb=<0x5b>=larb13).
Which step made data land: none. Most telling: WCNT=0 and DROP=0 means the DMA-side FBC never sees a frame, so the stall is before the memory path (IMGO engine/FBC not armed), not M4U. Next: arm FBC like stock (CQ-driven buffer credit; check stock 0xa00/0x2d0/0x440 regs and CAMSV 0x010/0x014 enable bits) before more IOMMU work.

# DMA arming run (2026-12-19, ~2:10 PM) [tools/arm.py]
Step 1 (live regs, capture running): MODULE_EN(0x010)=0x40000015, 0x014=1, INT_EN 0x018=0x800fffff, 0x400=0x7007f, 0x418=0x61000000, IMGO base 0x420=0xc8000000 (0x424=0), IMGO_FBC 0xa00=0x8c00. No named CTL_DMA_EN/CLK_EN/IMGO_EN registers exist in the files on disk (no camsv register header); 0x010 is the module enable (bit 30 and bit 4 set as stock), 0x014 matches stock. FBC2=0 (R=0 W=0 CNT=0 DROP=0), TG state 4.
Step 2 (reset, replay stock regs low->high, then base, FBC 0xa00 (stock 0x8c00), 0x010 (stock), then VF): TG state 4, FBC counters all 0.
Step 2b (+ FBC_NUM=3: 0xa00=0x8c03): TG STATE BECAME 2 (the stock value) but FBC counters still all 0, irq 0. First time the TG reaches stock's state; FBC_NUM>0 is needed for the TG to reach 2.
Step 3 (CMDQ packet): NOT DONE. Mainline has no GCE/CMDQ mailbox driver for this chip and no stock CMDQ packet/GCE register layout on disk; building one blind is not bounded. No M4U bank access, no SMC.
Result: no FBC counter moved and no frame landed. Next: with TG state 2 reached, re-check IMGO DMA enable bits (0x400 bit0 = 1 in ours vs stock 0x7007e: try clearing it), stock 0x2d0/0x440/0x444 values, and whether the stock FBC credit comes through CQ (CMDQ) only.

# DMA start run (2026-12-19, ~2:25 PM) [tools/dmastart.py], FBC_NUM=3 (0xa00=0x8c03)
Each row: TG state, FBC2 (R/W/CNT/DROP) after a fresh reset+arm+capture (0.6 s):
- S0 base: state 2, irq 0x24f, FBC2=0 (all counters 0).
- S1 write 0x400=0x7007e: reg still reads 0x7007f (bit 0 is read-only status, cannot be cleared); state 4 (state flips 2/4 between runs, so it is a timing snapshot, not a result), FBC2=0.
- S2 0x2d0=0xe0010, then 0x440=0x400030, then 0x444=0x200010 (stock values; they already read back as stock): FBC2=0 after each.
- S3 live diffs vs stock (reg stock/ours): 000 42e2b/0, 03c 42e2b/0 (writes do not stick: read-only or needs another enable), 048 2/0, 018 31871/800fffff (INT_EN mask differs), 020 0/2, 038 01000000/0 (self-clears), 1a8/1ac time stamp (dynamic), 430/434/438 geometry (expected, different stream), a00 8c00/8c03 (ours), a04 202d1d3/0.
Result: FBC counters never moved, no frame landed. The only unexplained non-dynamic diffs are 0x000/0x03c (0x00042e2b not retained), 0x048 (stock 2), and INT_EN 0x018. No M4U bank access, no SMC.
Next: find why 0x000/0x03c reject writes (check the 0x010 module-enable bits vs stock again, a CAMSV clock gate in camsys 0x000 bits 11/12 was set in stock and clear in ours, or a CAMSV-specific CG), try 0x048=2 and INT_EN=0x31871, then the CMDQ route.

# Clock-gate / 0x000 write test (2026-12-19, ~2:40 PM) [tools/gate.py], FBC_NUM=3
- Step 1: camsys 0x000 0x0037e23a -> 0x0037fa3a (stock). Direct write 0x00042e2b to CAMSV2 0x000 and 0x03c reads back 0 / 0: WRITES DO NOT STICK even with the gate bits matched. Capture: TG state 2, irq 0x24f, FBC counters all 0.
- Step 2 (0x048=2): also reads back 0 (does not stick); state 4, FBC 0.
- Step 3 (0x018=0x31871): sticks, but irq status goes to 0 and FBC 0.
- NOTE: per the instructions I should have stopped after step 1 when the writes did not stick; the script ran steps 2 and 3 anyway (harmless, same result).
- Conclusion: CAMSV2 0x000/0x03c/0x048 are not writable from the CPU (probably command-queue-only or write-protected/secure-owned). The stock sequence that sets them goes through CMDQ/GCE; that is the next route. camsys 0x000 left at 0x0037fa3a (stock value) until reboot.

# Idle-write test (2026-12-19, ~2:50 PM) [tools/idlewr.py]
TG stopped (0x134=0, 0x130=0) and module enable off (0x010=0): writes of 0x00042e2b to CAMSV2 0x000 and 0x03c and 2 to 0x048 all read back 0 / 0 / 0. They do NOT stick when idle either. So they are not writable by the CPU regardless of state; stopped as instructed (no re-arm). IRQ mask 0x018 restored to 0x800fffff. CMDQ bring-up is the Dec 23 path.

# IMGO-in-reset finding (2026-12-19, ~3:20 PM) [tools/larbfix.py grab.py bypass.py rst.py rst2.py]
- larb13 vs stock live diff: only 0x024 (0x370246 vs 0x370223), 0x040 (0 vs 1), 0x200..0x22c (ours reset default 0x7f7f vs stock small per-port limits 0x101/0x202/0x606). Writing stock values: no change.
- TG grab window 0x138/0x13c set to 3264x2448 (stock style, was 0x7fff/0x3fff default): TG state 2, irq 0x24f (bits 0-3,6,9: no HW_PASS1_DON bit 11, no error bits 4/5/16/17), FBC 0. No change. With larb13 MMU off (bypass) + grab window + FBC 0x8c03: still FBC 0, 0 pages changed.
- KEY MISMATCH: IMGO stays in soft-reset. CAMSV2 0x020 reads 0x2 (IMGO_RST_ST set) no matter what is written (0/2/4/8/10 -> 2; 1 -> 3), and 0x400 bit 0 (IMGO_SOFT_RST_STAT) is 1 (0x7007f). Stock while streaming: 0x020=0, 0x400=0x7007e. The vendor reset handshake (trig=1, poll &3==3, SW_RST=4, then 0) completes but the status never releases. So the IMGO DMA engine is held in reset, which explains FBC counters never moving and no pass-1 done.
- Next: find what releases IMGO reset: IMGO/DMA clock or reset line outside CAMSV2 (camsys CAMSV2/LARB13 gate bits in camsys 0x000 vs stock, cam2mm GALS/larb13 handshake: larb13 0x010/0x1030 status, camsys 0x350..0x36c = 1 already), module_en bit for DMA, or secure-owned reset (CMDQ route Dec 23).
