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
