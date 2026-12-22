# MT6835 (vegas) Mainline 6.19 Handoff

See [camera-port/HANDOFF.md](camera-port/HANDOFF.md) for the camera bring-up and IOMMU history.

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

