# MT6835 (vegas) Mainline 6.19 Handoff

See [README.md](README.md) for the full project overview and [camera-port/HANDOFF.md](camera-port/HANDOFF.md) for the camera bring-up and IOMMU history.

## Current Status Snapshot (Verified on `6.19.0-dirty #138`)

- **Working**: SoC core (`6× A55 + 2× A76`, clocks, pinctrl + 4-bank EINT, SPMI + MT6377 PMIC, LVTS thermal, `cpufreq-hw`, CPU overclocking `2700`/`2900 MHz` (`2950` was unstable) via MCUPM EEMSN IPI cmd 11, microSD `mmc1`, USB-C gadget `mtu3`, off-mode charging `/sys/kernel/vegas_bootmode`), Display/Touch/Backlight (`1080×2388 @ 120 Hz` `mt6835-ovl-kms`, `focaltech_ft8725`, `aw99703-bl`), GPU (`panfrost` Mali-G57 MC2 with two-supply DVFS), Wi-Fi (`wlan_drv_gen4m_6835` + `vegas-wmtd`), Bluetooth (`vegas_btstp` native BlueZ), Audio (`card 0: vegas`, MT8192 AFE + MT6377 codec + dual `aw88395` speakers + `aw88166` earpiece + dual mics), Battery/Gauge (`mt6377-battery` + `mtk-spmi-pmic-adc` + `bq25890`), and Accelerometer/Gyro + Auto-rotation (`st_lsm6dsx_spi` on `&spi2` `st,lsm6dso` + `sensors/auto-rotate/`).
- **Working with caveats**:
  - **Cameras (`camera-port/`)**: All 3 sensors (`OV50D` 12.6 MP main, `OV08D` 8 MP wide, `S5KKDS` 8 MP front) capture via Linux `disp_iommu` + `mtk-smi` + `vegas-seninf` + `vegas-cam-stream` userspace ISP + `hyp-mmu` SMC `0xbb00ffa7` sync.
  - **Suspend (`s2idle`)**: 3×10 s cycles verified on `#138` with physical screen resume, panel/bias/MIPI_TX0/DSI0/OVL/DSC power-off, `cam_main`/`cam_suba`/`cam_subb` `off-0`, GPU `suspended`, audio & touch clean; `DISP`/`MM_INFRA` genpds remain `MTK_SCPD_ALWAYS_ON`.
  - **Cellular/Modem (`modem-port/`)**: Out-of-tree CCCI modules load on 6.19 and boot `md1` to stage 2 (`/sys/kernel/ccci/boot = md1:2`, `ccmni0..20` present via `vegas-modem-start619`), but `vegas-cell.service` is inactive by default and standalone voice/data without Android blobs is unproven.
- **Unproven / Not yet**: `DISP`/`MM_INFRA` genpd power-off with live OVL DMA, unplugged overnight battery drain (`vegas-battest`), NFC end-to-end (`nxp-nci_i2c` loads), GPS, hardware video decode (`vcodec`), USB-C PD 30 W (`AW35615`), wired headphones (`accdet`), and internal UFS (`ufshci`, intentionally disabled).

---

## 2026-12-22 — DISP / MM_INFRA power-off: BLOCKED on display IOMMU (`#149`)

**Status: not working. `#140` is the known-good fallback; `#149` is NOT safe to run.**
Commit on `vegas-6.19` in `mt6835-linux-6.19`: `mt6835: route display through disp_iommu/mtk-smi, DISP/MM_INFRA power-off attempt (BLOCKED, build #149)` (ideas credited to Haipeng Lin / jimmielin, xt2575-mainline 0194/0195/0197/0211/0220/0221). Deep sleep on 6.19 is intentionally parked here; work moves to a Haipeng Lin 7.4-rc1 base.
Fallback images: `build/boot-mainline-v6.19-build140-known-good.img`, `build/boot-mainline-v6.19-build138-known-good.img`. `#149` image kept as `build/boot-mainline-v6.19-build149.img`.

### What `#149` did (and verified on hardware)
- `mt6835_data_mm`: `HYPMMU_EN`, no `HAS_BCLK`/`WR_THROT_EN`/`PGTABLE_PA_35_EN`; `vegas,mt6835-ovl-kms` gets its own iommu group (`camera-power` stays on group 1, untouched) and an **identity** default domain with `larb1` MMU_EN=1.
- `mt6835-ovl-kms`: DISP genpd power-cycled from `init_work` after `probe()` returns (this works: `init_work: DISP hardware power-cycled`), LK's `OVL0` L1 layer disabled (this removed all `larb=0` faults), each scanout buffer mapped via SMC `0xbb00ffa4` / `0xbb00ffa5(start>>12,end>>12)` / `0xbb00ffa7(start,end)` before `OVL1_2L` scans it out.
- Boot receipts (`6.19.0-dirty #149`): DMA address == physical (`hyp-mmu mapped 1:1 0xf3300000..0xf3cd7000`, `OVL1_2L 0xf40 = 0xf3300000`), `SMI_COM 0x100=0xb 0x220=0x5044`, `IOMMU 0x000=0x7ed00000 0x120=0x6f`, `LARB1 0x380..0x388 = 1`.

### Exact blocker
`1e802000.iommu` still translation-faults on every `OVL1_2L` fetch, even though the buffer was "mapped 1:1":
```
mtk-iommu 1e802000.iommu: fault type=0x280 iova=0xf3300000 pa=0x0 master=0x5850404(larb=1 port=1) layer=0 read
```
988,730 IRQs on `1e802000.iommu` by ~90 s uptime; the phone becomes unresponsive over SSH under the fault storm (needed a forced fastboot to recover). `disp` and `mm_infra` genpd `idle_states` stay `Usage 0` (they never power off at runtime, so the s2idle part of the goal was never reached; a physical power-button wake test was therefore not run).

Calling `0xbb00ffa5`/`0xbb00ffa7` alone does not populate the hypervisor-owned table (`PT_BASE = 0x7ed00000`, write-locked). `camera-port/HANDOFF.md` (lines 38-46) shows why: the working camera path builds the translation with a **Linux-side `iommu_map(dom, 0xc8000000, 0xc8000000, size)` on a DMA/unmanaged domain, and only then** calls `0xbb00ffa7` to *sync* that Linux page table into the hypervisor's. An identity domain has no Linux page table, so there is nothing to sync. (The SMC return values were not logged in `#149`, so "ffa5/ffa7 returned an error" is not ruled out either.)

### Next step (not done; needs a design change from the identity-domain plan)
Give `14004000.display` an unmanaged/DMA IOMMU domain, `iommu_map(iova == phys)` each scanout buffer into it (like `camera-port/mod/vegas-cam-power.c`), then `0xbb00ffa7(start,end)`; log the SMC return values (`res.a0..a2`) to confirm. `MM_INFRA` resume must re-sync (TF-A restores PT_BASE via `0xc2000514,0x403`; the hyp table contents after an MM_INFRA cycle are unverified). Never read RAM at `0x7ed00000` (hangs the phone).

### Not verified in `#149`
Physical screen state (not inspected; IOMMU faults make a correct picture unlikely), `s2idle` with DISP/MM_INFRA off, power-button wake to lock screen.

---

## 2026-12-22 — Mainline 6.19 Audio Path Audit & Fixes

### Background
On Dec 21, the phone rebooted during low-clock HDOS with audio off, with the log tail flooded by `mtk_afe_pcm_pointer hw_ptr err`.

### Root Causes Found
1. **Shared `syscon` regmap `cache_only` vs `CLK_AFE` gate race (`mt8192-afe-pcm.c`)** — **Primary hardware trigger**:
   - `clk-mt6835-aud` (`AUDIO_TOP_CON0`, bit 2 = `PDN_AFE`) and `mt8192-afe-pcm` share the same parent `syscon` regmap (`11050000.audio-controller`).
   - `mt8192_afe_runtime_resume()` called `mt8192_afe_enable_clock()` **before** `regcache_cache_only(afe->regmap, false)`, and `mt8192_afe_runtime_suspend()` called `mt8192_afe_disable_clock()` **after** `regcache_cache_only(afe->regmap, true)`.
   - After `MT6835_POWER_DOMAIN_AUDIO` (`genpd`) powered off and back on (`AUDIO_TOP_CON0` reset to `0xb0fd403c`, `PDN_AFE=1`), `clk_prepare_enable(CLK_AFE)` tried to clear bit 2 of volatile `AUDIO_TOP_CON0` while the regmap was still `cache_only=true`, silently failing with `-EBUSY`.
   - CCF recorded `aud_afe` as `enable_count=1` while hardware remained `PDN_AFE=1` (`hw=N`), starving I2S3 BCLK (`aw88395: check pll lock fail, reg_val:0x0020`) and freezing `AFE_DL1_CUR` at `0` — causing PipeWire (which holds `pcm0p` `RUNNING` indefinitely due to `/etc/wireplumber/wireplumber.conf.d/90-vegas-no-suspend.conf`) to flood `mtk_afe_pcm_pointer hw_ptr err` every 42.67 ms.
2. **Missing system sleep PM on sound card & AFE (`mt6835-vegas.c`, `mt8192-afe-pcm.c`)**:
   - `vegas_sound_driver` lacked `.pm = &snd_soc_pm_ops` and set `.ignore_suspend = 1` on `I2S3`/`Primary Codec`; `mt8192_afe_pm_ops` lacked `SYSTEM_SLEEP_PM_OPS`.
3. **Dangling `memif->substream` on `const_irq=1` (`mtk-afe-fe-dai.c`)**:
   - `mtk_afe_fe_shutdown()` only cleared `memif->substream = NULL` inside `if (!memif->const_irq)`, leaving a dangling pointer on all MT6835/MT8192 memifs after close.
   - `mtk_afe_fe_trigger(SNDRV_PCM_TRIGGER_RESUME)` did not re-program `AFE_DLx_END` (which is volatile and not restored by `regcache_sync`).
4. **Un-ratelimited `dev_err` flood & missing guards (`mtk-afe-platform-driver.c`, `mt8192-afe-pcm.c`)**:
   - `mtk_afe_pcm_pointer()` and `mt8192_afe_irq_handler()` lacked `pm_runtime_status_suspended`/`afe->suspended` checks, bounds checks (`hw_ptr < hw_base`, `>= dma_bytes`), and ratelimiting.
5. **MT6835 `AFE_AGENT_ON` cache & remove cleanup (`mt8192-afe-pcm.c`)**:
   - `MT6835_AFE_AGENT_ON` (`0x1b00..0x1b08`) was not marked volatile and not cleared on runtime suspend.
   - `mt8192_afe_pcm_dev_remove()` double-disabled clocks and double-called `pm_runtime_disable()` (already managed by `devm_pm_runtime_enable()`).
6. **Clock unwind & `audio_h_sel` reparent (`mt8192-afe-clk.c`) + pinctrl log spam (`mt8192-afe-gpio.c`)**:
   - `mt8192_afe_enable_clock()` leaked clocks on partial error; `CLK_TOP_MUX_AUDIO_H` was not reparented to 26 MHz on disable.
   - `mt8192_afe_gpio_select()` spammed `dev_warn` on every start/stop for unprepared optional pinctrl states (`15/14/1/0`).

### Changes Deployed
- Built and installed into `/lib/modules/6.19.0-dirty/kernel/sound/soc/mediatek/` on the phone:
  - `common/snd-soc-mtk-common.ko`
  - `mt8192/snd-soc-mt8192-afe.ko`
  - `mt8192/mt6835-vegas.ko`
- Note: Do not `rmmod snd_soc_mt8192_afe` at runtime (upstream `mt8192-afe-pcm.c` attaches its `.volatile_reg` callback to the parent `syscon` regmap, which persists after module unload).

### Verification Receipts (Phone, 6.19.0-dirty #114)
- **Before fix (reproduced)**: `aud_afe` `enable_count=1 hw=N`, `AUDIO_TOP_CON0=0xb0fd403c` (bit 2 `PDN_AFE=1`), `hw_ptr=0`, `aw88395: check pll lock fail`, `mtk_afe_pcm_pointer hw_ptr err` every 42.67 ms.
- **After fix**:
  - Clean boot: `0` audio errors (`hw_ptr`, `irq status`, `gpio_select`, `pll lock`), idle `runtime_status=suspended usage=0`.
  - Normal clocks: 48 kHz + 44.1 kHz playback PASS, 48 kHz capture (`188K` WAV) PASS, returns to `status=suspended usage=0`.
  - Minimum clocks (`cpu0=650 MHz`, `cpu6` capped `700 MHz`, `gpu=390 MHz`) + CPU load + PipeWire `RUNNING` idle hold:
    - 48 kHz + 44.1 kHz playback & 48 kHz capture (`188K` WAV) PASS.
    - `AUDIO_TOP_CON0=0xb0fd4038` (bit 2 `PDN_AFE=0`), `aud_afe` `enable_count=1 hw=Y`, `hw_ptr=147508`, `appl_ptr=152576`, `delay=5068`.
  - System sleep PM (`pm_test=devices` / `freeze`) with PipeWire `RUNNING` under minimum clocks:
    - Post-resume: `state: RUNNING`, `hw_ptr=114068`, `appl_ptr=117760`, `delay=3692`, `aud_afe hw=Y`.
  - `dmesg` summary across full suite: `aw88395 start success count: 20`, **0 audio errors**.

---

## 2026-12-22 — Display, GPU (Panfrost), and Suspend/Resume Audit & Fixes (`#117`)

### Root Causes Found
1. **Panfrost GPU PLL & voltage never powered down in `s2idle` (`panfrost_drv.c`, `panfrost_device.c`)**:
   - `mediatek_mt6835_data` had `.pm_features = 0` (missing `BIT(GPU_PM_CLK_DIS)`), leaving `mfgpll` running 24/7.
   - Even with `GPU_PM_CLK_DIS`, `panfrost_device_suspend/resume()` used `clk_disable`/`clk_enable`, which is a **no-op** on MediaTek PLLs (`mtk_pll_ops` only implements `.prepare`/`.unprepare`), so software believed `mfgpll` was off while hardware kept it running.
   - `panfrost_device_resume()` also restored `pfdev->pfdevfreq.fast_rate` (`2000 MHz` overclock OPP on vegas) instead of `current_frequency`, and `panfrost_device_suspend()` left `VGPU` at whatever OPP was last active instead of dropping to min OPP (`390 MHz @ 675 mV`).
2. **Display / Touch / Backlight lacked system sleep PM (`mt6835-ovl-kms.c`, `focaltech_ft8725.c`, `aw99703_bl.c`)**:
   - `mt6835-ovl-kms.c` never called `platform_set_drvdata(pdev, drm)` (latent NULL deref in `remove`/`shutdown`/PM) and had no `SYSTEM_SLEEP_PM_OPS`, leaving the 120 Hz `OVL_INT_FME_CPL` (`GIC_SPI 306`) armed during `s2idle`.
   - `focaltech_ft8725.c` had no `SYSTEM_SLEEP_PM_OPS`, leaving the touch IRQ armed while `mtk_spi` suspended `spi1` clocks.
   - `aw99703_bl.c` had no `SYSTEM_SLEEP_PM_OPS` to ensure `AW99703_MODE_BL_EN` is off in suspend.
3. **6 unused multimedia power domains stuck `on` 24/7 (`mt6835-pm-domains.h`)**:
   - Under `pd_ignore_unused`, `isp_dip1`, `isp_ipe`, `vde0`, `ven0`, `cam_subb`, and `mm_proc_dormant` all powered ON at boot and held `img1_sel` (624 MHz), `ipe_sel` (546 MHz), `vdec_sel` (546 MHz), `venc_sel` (624 MHz), and `mmup_sel` (218 MHz) active 24/7 despite having no drivers.
4. **Audio `s2idle` runaway DMA fix (`mtk-afe-fe-dai.c`)**:
   - Caught during real `s2idle` testing: `AFE_DL1_END` is marked volatile so `regcache_sync()` does not restore it on resume, and PipeWire recovers from `s2idle` via `prepare()` + `SNDRV_PCM_TRIGGER_START` (not `RESUME`). Re-applying `mtk_memif_set_addr()` on both `START` and `RESUME` fixed DL1 walking past the 128 KB ring buffer into RAM.

### Changes Built & Flashed
- Built `#117` (`boot-mainline-v6.19-vegas.img`, flashed to `boot_a` only) + updated `snd-soc-mtk-common.ko` deployed to `/lib/modules/6.19.0-dirty/kernel/sound/soc/mediatek/common/`.
- Note: Do NOT change `clk_mt6835_reg_mfg_mux_notifier()` to call `clk_enable()` inside `PRE_RATE_CHANGE` (caused a boot deadlock during Panfrost probe on `#115`; kept `clk_prepare_enable(ref->clk)` at probe).

### Verification Receipts (`#117`)
- **Power domains (`pm_genpd_summary`)**: all 6 unused multimedia domains (`mm_proc_dormant`, `cam_subb`, `ven0`, `vde0`, `isp_ipe`, `isp_dip1`) are now **`off-0`**; `img1_sel`, `ipe_sel`, `vdec_sel`, `venc_sel`, `mmup_sel` all `enable_count=0`.
- **3 consecutive real `s2idle` cycles (`vegas-sleeptest-619 10 3`) with PipeWire `RUNNING`**:
  - Cycle 1, 2, 3: all `rc=0`, `success=1 fail=0`, `display reset ok, try 1`, `root fs ok: yes`.
  - `mt6835-ovl-kms`: `suspend` 7 µs, `resume` 6–7 µs, `0` errors.
  - `panfrost 13000000.gpu`: `suspend` 21 µs, `resume` 41–43 µs, `0` faults.
  - **0 errors** across all 3 cycles (`hw_ptr`, `dma_bytes`, `irq status`, `pll lock`, `panfrost`, `ovl-kms`, `ft8725`, `aw99703`, `Oops`, `BUG`).
- **Post-3×-`s2idle` audio & low-clock GPU DVFS (`cpu0=650 MHz`, `cpu6` capped `700 MHz`)**:
  - PipeWire 48 kHz playback: `state: RUNNING`, `hw_ptr=53888`, `appl_ptr=58368`, `delay=4480`, `aw88395 4-0034 & 4-0035: start success`, **0 errors**.
  - GPU DVFS: `390 -> 700 -> 1100 -> 390 MHz` (`675..900 mV`), **0 faults**.
- **Remaining overnight drain note**: Stage-1 display (`disp` + `mm_infra` + bootloader DSI0/LCD glass) and `cam_main`/`cam_suba` (`MTK_SCPD_ALWAYS_ON`) remain powered during `s2idle` until full DSI/panel power-off/re-init (stage-2 DRM) is implemented. Unplugged overnight drain can be measured via `/usr/local/sbin/vegas-battest`.

---

## 2026-12-22 — Stage-2 Display Power-Off & Dynamic Camera Power Domains (`#125`)

### Changes Implemented
1. **Dynamic `cam_main` / `cam_suba` and `disp` / `mm_infra` power domains (`mt6835-pm-domains.h`, `clk-mt6835-mmsys.c`, `mt6835.dtsi`, `mt6835-motorola-vegas.dts`)**:
   - Changed `MT6835_POWER_DOMAIN_CAM_MAIN` and `CAM_SUBA` from `MTK_SCPD_ALWAYS_ON` to `MTK_SCPD_KEEP_DEFAULT_OFF`, and moved `camera_power` DT `power-domains` to `<&scpsys MT6835_POWER_DOMAIN_CAM_SUBA>`.
   - Removed `MTK_SCPD_ALWAYS_ON` from `MT6835_POWER_DOMAIN_DISP` and `MM_INFRA`, and removed `CLK_IS_CRITICAL` from `CLK_MM_SMI_IOMMU`.
   - Ported `mediatek,mt6835-mdpsys_config` (`0x1f000000`) clocks into `clk-mt6835-mmsys.c` and added `CLK_MM_SMI_IOMMU` (`"disp-1"`) and `CLK_MDP_SMI0` (`"mdp_lp-0"`) to `power-domain@MT6835_POWER_DOMAIN_DISP` so `scpsys_bus_protect_enable(disp)` ACKs `MT6835_TOP_AXI_PROT_EN_MMSYS_STA_0_DISP` (`BIT(0)|BIT(1)|BIT(18)`) cleanly on power-off.
2. **Stage-2 display suspend/resume (`mt6835-ovl-kms.c`)**:
   - Snapshots all active bootloader display blocks (`mmsys`, `ovl1_2l`, `ovl0`, `rdma0`, `c3d0`, `color0`, `ccorr0`, `aal0`, `gamma0`, `postmask0`, `dither0`, `dsc0`, `dsi0`, `mutex0`, `mipi_tx0`, `smi_comm` `0x1e801000`, `larb0` `0x14021000`, `larb1` `0x14022000`) plus `mminfra_cfg` (`0x1e800000`) CG0/CG1 at probe, and links `display` -> `lcd_bias` (`i2c6 @ 0x3e`) via `device_link_add(..., DL_FLAG_STATELESS)`.
   - On suspend: stops `MUTEX0`/`OVL`/`RDMA0`/`DSI0`, sends FT8725 DCS `0x28` + `0x10`, pulls `reset_gpio` (GPIO 86) low and disables `OCP2138` bias (`biasn` GPIO 124 -> `biasp` GPIO 150), unprepares `mipi_tx0` PLL, disables display clocks, and calls `pm_runtime_force_suspend()` so `disp` and `mm_infra` power off.
   - On resume: `pm_runtime_force_resume()`, enables display clocks, powers on `OCP2138` bias + I2C (`0x00=0x0f, 0x01=0x0f, 0x03=0x33`) + reset pulse, prepares `mipi_tx0` PLL, restores `mminfra_cfg`/`mmsys` CGs (`CLR`/`SET`), restores `smi_comm`/`larb0`/`larb1` with `SMI_LARB_NONSEC_CON` (`0x380..0x3bc`) cleared to `0` (physical bypass), resets `DSI0` and sends the 15 FT8725 DCS init commands in LP CMD mode, restores pipeline configs, enables `DSC0 -> RDMA0 -> OVL0 -> OVL1_2L -> DSI0 -> MUTEX0`, and re-enables `OVL` vblank IRQ.
3. **Zero-flash touch firmware re-upload (`focaltech_ft8725.c`)**:
   - Caches the 61,748-byte firmware in `devm_kmemdup()` at first load and schedules `fw_work` 150 ms after resume so touch re-initializes cleanly after bias/reset power-cycling.

### Verification Receipts (`#125`)
- **Power domains (`pm_genpd_summary` & `idle_states`)**:
  - `cam_main`, `cam_suba`, `cam_subb`: `off-0` at idle.
  - `disp/idle_states`: `Usage=3`, `Rejected=0`; `mm_infra/idle_states`: `Usage=3`, `Rejected=0` (3×10s `s2idle` cycles).
- **3× `s2idle` (`vegas-sleeptest-619 10 3`)**:
  - Cycles 1, 2, 3: all `rc=0`, `slept_for=11s`, `success=1 fail=0`, `display reset ok, try 1 off=0 on=0`, `root fs ok: yes`.
  - `dmesg`: `focaltech-ft8725 spi1.0: FT8725 ready (boot=8725 chip=8701 fw=0x24 len=61748)` on every resume; **0** `flip_done`, `vblank`, `aw99703`, `panfrost`, or `afe` errors.
- **Subsystems post-3×`s2idle`**:
  - Display (`grim rc=0`), backlight (`aw99703` `400` / `2047`), GPU (`panfrost` `390000000`, full OPP table), PipeWire (`pw-cat` `rc=124` 1.5s stream, `0` audio errors).
  - Battery with USB connected: `capacity=100`, `status=Full`, `current_now=-1800` µA, `voltage_now=4322000` µV (`vegas-battest` timed out at 15s; unplugged overnight drain not yet measured).
  - Note: `vegas-cam-ctl shot 0 /tmp/test_cam0_124.jpg` exited without creating `/tmp/test_cam0_124.jpg`; `cam_main`/`cam_suba` remained `off-0`.

---

## 2026-12-22 — Stage-2 Display Panel/DSI/PHY Power-Off & Physical Screen Resume Verification (`#138`)

### Root Causes Fixed in `mt6835-ovl-kms.c` (`d98db0a67`)
1. **`RG_DSI_PLL_EN` bit & MIPI_TX0 PLL power-up ordering**:
   - `RG_DSI_PLL_EN` was `BIT(0)` (`RG_DSI_PLL_SDM_PCW_CHG`) instead of `BIT(4)`, and `mt6835_mipitx_prepare()` previously restored `MIPITX_PLL_CON1` before bandgap (`MIPITX_LANE_CON 0x3FFF0180 -> 0x3FFF0080`) and `MIPITX_PLL_PWR` (`SDM_PWR_ON=1 -> SDM_ISO_EN=0`), preventing a clean `0 -> 1` PLL enable edge.
2. **DSI0 LP command mode & ULPS/BTA**:
   - Added `DSI_CMDQ_SIZE_SEL (BIT(15))`, `DSI_BYPASS_SHADOW (BIT(1))`, `mt6835_dsi_exit_ulps()` (clearing `MIPITX` `SW_CTL_EN` and toggling `DSI_SLEEPOUT_START`), and `DSI_RACK (0x084)` polling until `DSI_INT_BUSY` clears after BTA `0x0a` readback.
   - Sent all 16 exact FT8725 init commands (`0x29` generic long write for multi-byte vendor commands) and verified `pwr=0x1e009c21` (`0x9c` = Booster ON + Sleep OUT + Normal + Display ON) via BTA on every resume.
3. **Zero-valued register restore**:
   - `mt6835_snapshot_blocks()` / `mt6835_restore_block()` now preserve zero-valued registers whose hardware reset defaults are non-zero (e.g. `OVL1_2L` `0x210`/`0x214`).

### Remaining Blocker: `DISP` Power-Domain Off (`#133`–`#137` Bisect)
- `MT6835_POWER_DOMAIN_DISP` and `MT6835_POWER_DOMAIN_MM_INFRA` currently remain `MTK_SCPD_ALWAYS_ON` in `mt6835-pm-domains.h`.
- **Bisect proof**:
  - With `DISP` + `MM_INFRA` always-on (`#135`, `#138`), full panel/bias/MIPI_TX0/DSI0/OVL/DSC/clock power-off and re-init across `s2idle` resumes the **physical screen crisply** (verified via USB webcam `/dev/video0`).
  - When `MT6835_POWER_DOMAIN_DISP` powers off (`#133`, `#136`, `#137`, even with `MM_INFRA` always-on and all 18 display blocks' non-zero and zero-valued registers restored), `OVL1_2L` BGCLR=RED still scans out to the panel, `disp_iommu` reports 0 faults, and `pwr=0x1e009c21`, **but** `OVL1_2L` L0 DMA produces black/zero pixels — indicating an EL3/secure-world LARB/DEVAPC state lost on `DISP` power-off until full `mtk-smi`/`mtk-iommu`/ATF LARB restore is wired.

### Verification Receipts (`#138`, `6.19.0-dirty`)
- **3× `s2idle` (`vegas-sleeptest-619 10 3`)**:
  - All 3 cycles resumed with `stage2 resume: sleepout=1 dcs_ok=16/16 pwr=0x1e009c21` and `focaltech-ft8725 spi1.0: FT8725 ready (boot=8725 chip=8701 fw=0x24 len=61748)`.
  - **0** `flip_done` or `vblank` timeouts.
- **Physical screen (USB webcam `/dev/video0`, `screen_138_3cycles.jpg`)**:
  - Crisp live lock screen (`8:45`, wallpaper, unlock text) visible on the physical panel after all 3 cycles (`aw99703-bl` `actual_brightness=1400`, `grim /tmp/way_138.png` = `669K`).
- **Power domains (`pm_genpd_summary`)**:
  - `cam_main`, `cam_suba`, `cam_subb`: `off-0`; `13000000.gpu` genpd: `suspended`; `disp`/`mm_infra`: `on` (`MTK_SCPD_ALWAYS_ON`).
- **Audio**: `card 0: vegas [vegas], device 0: Playback_1 (*) []` present, 0 AFE errors.
- **Unproven**: Unplugged idle battery drain (`vegas-battest` requires unplugging USB) and `DISP`/`MM_INFRA` power-off with live OVL DMA.



