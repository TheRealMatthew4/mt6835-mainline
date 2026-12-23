# MT6835 + Motorola Moto G Power 2026 (`vegas` / `XT2617V`) Mainline Linux Hardware Map

> **Note:** The original table below was captured offline on 2026-12-09 before mainline bring-up began, and has been updated to reflect live `6.19.0-dirty #138` status. See [README.md](README.md) and [HANDOFF.md](HANDOFF.md) for full details and receipts.

## Extracted Stock Files
- Base DTB (`183,466` bytes, `6,264` lines): `$HOME/mt6835-mainline/extracted/base_00_id0x0.dtb.dts`
- Board DTBOs (`3` hardware revisions):
  - `$HOME/mt6835-mainline/extracted/dtbo_00_id0x0_rev0x0.dtbo.dts`
  - `$HOME/mt6835-mainline/extracted/dtbo_01_id0x1_rev0x0.dtbo.dts`
  - `$HOME/mt6835-mainline/extracted/dtbo_02_id0x2_rev0x0.dtbo.dts`
- Starter Mainline DTS:
  - `$HOME/mt6835-mainline/dts/mediatek/mt6835.dtsi`
  - `$HOME/mt6835-mainline/dts/mediatek/mt6835-motorola-vegas.dts`

## Bootloader / `fastboot boot` Memory Layout (from `vendor_boot_a.img` v4)
- **Page size:** `4096`
- **Kernel load addr:** `0x40000000`
- **DTB load addr:** `0x47c80000`
- **Ramdisk load addr:** `0x66f00000`
- **Testing safety note:** Always test experimental kernels in RAM only with `fastboot boot` — never overwrite `boot_a`, `vendor_boot_a`, `lk_a`, or `logo_a`!

## Mainline Driver Readiness Matrix

| Subsystem | MT6835 / `vegas` Hardware | Base Address / Bus | Upstream Linux Status |
|---|---|---|---|
| **CPU + SMP** | 6× Cortex-A55 (`0x000..0x500`) + 2× Cortex-A76 (`0x600..0x700`), PSCI 1.0 | `smc` | ✅ Works out of box |
| **Interrupts** | ARM GICv3 (`#interrupt-cells = <4>`) | `0x0c000000` / `0x0c040000` | ✅ Works out of box |
| **Timers** | ARMv8 13 MHz arch timer + MTK `systimer` (`mt6765-timer`) | `0x1c011000` | ✅ Works out of box |
| **UART (`earlycon`)** | `mt6577-uart` (`uart0`, `uart1`) | `0x11001000`, `0x11002000` | ✅ Works out of box (`8250_mtk`) |
| **Watchdog + Reboot** | `mt6589-wdt` + `syscon-reboot-mode` | `0x1c007000` | ✅ Works out of box (`mtk_wdt`) |
| **USB Gadget (SSH!)** | `mediatek,mtu3` + `mtk-xhci` + `generic-tphy-v2` | `0x11201000`, `0x11e40000` | ✅ Upstream drivers exist (`clk_ignore_unused` for bring-up) |
| **UFS Storage** | `mediatek,mt8183-ufshci` | `0x112b0000` | ✅ Upstream driver exists (needs clocks/power domains) |
| **microSD** | `mt6835-mmc` (`mmc1`) | `0x11240000` | ✅ Upstream `mtk-sd` (needs clocks/pinctrl) |
| **I2C (12 buses)** | `mediatek,mt6983-i2c` | `0x11ed0000`..`0x11281000` | ✅ Upstream `i2c-mt65xx` |
| **SPI** | `mediatek,mt6983-spi` | `0x11010000`.. | ✅ Upstream `spi-mt65xx` |
| **Touchscreen** | FocalTech `FT8725` (`spi1.0`) | SPI | ✅ Working (`focaltech_ft8725`, cached FW re-upload on resume) |
| **Display (Full DRM)** | `dispsys_config`, `disp_ovl0`, `disp_rdma0`, `dsi0` | `0x14000000`..`0x14017000` | ✅ Working (`mt6835-ovl-kms` `1080×2388 @ 120 Hz`, stage-2 panel/DSI/PHY `s2idle` power-off; `DISP` genpd stays `ALWAYS_ON`) |
| **Clocks** | `topckgen`, `apmixedsys`, `infracfg_ao`, `pericfg_ao`, `mmsys`, `camsys` | `0x10000000`, `0x1000c000`, `0x10001000`, `0x11036000` | ✅ Working (`clk-mt6835*` ported in `mt6835-linux-6.19`) |
| **Pinctrl / GPIO** | `mt6835-pinctrl` (193 pins, 9 IO banks, 4-bank EINT) | `0x10005000` + 8× `iocfg_*` | ✅ Working (`pinctrl-mt6835` in `mt6835-linux-6.19`) |
| **PMIC (SPMI)** | `MT6377` (`@4`) | `spmi@1c804000` | ✅ Working (48 regulators, RTC, keys, `mt6377-battery` + `mtk-spmi-pmic-adc`) |
| **GPU** | ARM Mali-G57 MC2 (`Valhall JM`) | `0x13000000` | ✅ Working (`panfrost` + two-supply DVFS) |
| **Audio / Amp / Backlight** | MT8192 AFE + `MT6377` codec + dual `AW88395` (`0x34`,`0x35`) + `AW88166` + `AW99703` (`0x36`) | I2S3 / SPMI / I2C | ✅ Working (`card 0: vegas`, speakers + earpiece + dual mics; `aw99703-bl` backlight) |
| **Cameras (3 sensors)** | `OV50D` (12.6 MP), `OV08D` (8 MP), `S5KKDS` (8 MP) | I2C / SENINF / CAMSV2 | ⚠️ Working with caveats (`disp_iommu` + `mtk-smi` + `camera-port/` userspace ISP + `hyp-mmu` SMC sync) |
| **IMU / Auto-Rotate** | ST `LSM6DSO` (`spi2` `imu@0`) | `11012000.spi` | ✅ Working (`st_lsm6dsx_spi` IIO + `sensors/auto-rotate/`) |
| **Wi-Fi / BT** | MediaTek Connsys (`gen4m` + `wmt` + `vegas_btstp`) | Internal SoC | ✅ Working (`mt6835-wifi-port`: `wlan0` + native BlueZ) |
| **Modem / GPS / NFC** | `CCCI` (`md1img`), GPS, `nxp-nci_i2c` | Internal SoC / I2C | ⚠️ Modem CCCI loads (`md1:2`, standalone unproven); NFC loads (unproven); GPS unproven |

## Progress Update
1. **Compiled & validated DTB (zero `dtc` warnings):** `$HOME/mt6835-mainline/build/mt6835-motorola-vegas.dtb` (`11 KB`, fixed `clk13m` on `systimer@1c011000` and `t-phy@11e40000` `ranges`).
2. **GPL reference drivers staged:** `$HOME/mt6835-mainline/gpl-reference/` (`clk-mt6835.c`, `clk-mt6835-bus.c`, `clk-mt6835-peri.c`, `clk-mt6835-mmsys.c`, `pinctrl-mt6835.c`, `mt6835-clk.h`, `mt6835-pinfunc.h`).
3. **Exact `vegas` stock display & touch modules identified (`vendor_dlkm_a`):**
   - Panels (`1080×2388 @ 120 Hz`): `tm-ili77600a`, `tm-ili7807s`, `txd-ft8725`, `txd-nt36672c`
   - Touch drivers: `nova_0flash_mmi_v3.ko`, `ilitek_v3_mmi.ko`, `focaltech_0flash_mmi_v3.ko` (reset GPIO `147`, IRQ GPIO `4`; panel reset GPIO `86`; backlight HWEN GPIO `151`)
4. **Parallel Arch Linux ARM GKI `5.15.189` build ready:** `$HOME/vegas-arch-linux/` (rebuilt exact stock GKI commit `9c82b71884fd` with **0 KMI CRC mismatches across all 376 unique stock `vegas` modules** for RAM-only `fastboot boot` + microSD dual-boot).
