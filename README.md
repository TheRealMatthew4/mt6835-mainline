# MT6835 / Motorola Moto G Power 2026 (`vegas` / `XT2617V`): project notes

**Current work is on Linux 7.4: [`mt6835-linux-7.4`](https://github.com/TheRealMatthew4/mt6835-linux-7.4).** This repository keeps the
project status, and the workspace and notes from the older Linux 6.19 work.

Mainline Linux `v6.19` bring-up workspace, out-of-tree hardware ports, helper scripts, and status documentation for the **Motorola Moto G Power 2026** (`vegas` / `XT2617V`, MediaTek Dimensity 6300 `MT6835`, Mali-G57 MC2 GPU, `1080×2388` 120 Hz DSI display).

> **Development has moved to Linux 7.4:** [`mt6835-linux-7.4`](https://github.com/TheRealMatthew4/mt6835-linux-7.4). Most of the phone now works there, and deep sleep works, kinda.
>
> Hardware video decoding now works for H.264 in Firefox, and the Camera app records video (both tried on one phone; recording only in a dark scene). Still to finish or prove on 7.4: Bluetooth call audio, the headset microphone, eSIM calls and data, Wi-Fi calling, emergency alerts, visual voicemail and the fingerprint reader (which comes last). With cellular on, sleep has been tested for up to 10 minutes and battery drain is not measured. The hardware tables below describe the older 6.19 tree unless they say 7.4.

## Calls, texts and mobile data

These work in both directions on Linux 7.4 with a physical SIM on Metro by T-Mobile (texts first on 2026-12-24, data and calls on 2026-12-25). It is still buggy. The modem has sometimes failed to start; the startup script now waits before starting it and restarts the phone once if it fails. All 52 logged starts on December 26–27, 2026 came up, but starting from fully off is untested. Tested on one phone and one carrier. **Do not rely on it for emergency calls.**

- Modem drivers and device tree: [`mt6835-linux-7.4/vegas/modem`](https://github.com/TheRealMatthew4/mt6835-linux-7.4/tree/vegas-7.4/vegas/modem)
- Phone and Messages apps and the cellular service: [`vegas-arch-linux/src/phone`](https://github.com/TheRealMatthew4/vegas-arch-linux/tree/main/src/phone)
- Setting it up with files from your own phone: [`vegas-arch-linux/modem-setup`](https://github.com/TheRealMatthew4/vegas-arch-linux/tree/main/modem-setup)

## Repositories

| Repository | Purpose |
|---|---|
| [`mt6835-mainline`](https://github.com/TheRealMatthew4/mt6835-mainline) | Mainline bring-up workspace, camera/modem/sensor ports, scripts, and status docs |
| [`mt6835-linux-7.4`](https://github.com/TheRealMatthew4/mt6835-linux-7.4) | **Current** Linux 7.4 kernel (`vegas-7.4` branch) |
| [`mt6835-linux-6.19`](https://github.com/TheRealMatthew4/mt6835-linux-6.19) | Linux `v6.19` kernel fork (`vegas-6.19` branch) with MT6835 SoC + `vegas` board support |
| [`mt6835-wifi-port`](https://github.com/TheRealMatthew4/mt6835-wifi-port) | Out-of-tree MediaTek Connsys Wi-Fi (`gen4m` + `wmt`), `vegas-wmtd`, and native BlueZ `vegas_btstp` |
| [`mt6835-battery-port`](https://github.com/TheRealMatthew4/mt6835-battery-port) | Out-of-tree MT6377 fuel gauge (`mt6377-battery`) and SPMI PMIC AUXADC (`mtk-spmi-pmic-adc`) |
| [`vegas-arch-linux`](https://github.com/TheRealMatthew4/vegas-arch-linux) | Non-destructive Arch Linux ARM dual-boot rootfs/initramfs tooling (microSD + RAM-bootable 5.15 GKI) |

---

## Hardware Status (Verified on `6.19.0-dirty #138`)

| Subsystem | Status | Notes |
|---|---|---|
| **SoC Core, Clocks, Pinctrl, EINT** | Working | 6× Cortex-A55 + 2× Cortex-A76, `clk-mt6835`, `pinctrl-mt6835` + 4-bank EINT, `cpufreq-hw`, LVTS thermal |
| **CPU Overclocking** | Working | Quick Settings **Turbo** (`2900 MHz`, `+12` steps) and **Ultra** (`2950 MHz`, `+16` steps) via MCUPM EEMSN IPI cmd 11 ([`mcupm-re/NOTES.md`](mcupm-re/NOTES.md), 10-min all-core stress tested); optional in-kernel `schedutil` boost above LUT still open for later |
| **PMIC (`MT6377` over SPMI)** | Working | 48 regulators, RTC, power/volume keys, off-mode charging bootmode (`/sys/kernel/vegas_bootmode`) |
| **Display, Touch & Backlight** | Working | `1080×2388 @ 120 Hz` `mt6835-ovl-kms` (`DSI-1`), `focaltech_ft8725` touch (cached FW re-upload), `aw99703-bl` |
| **GPU (`Mali-G57 MC2`)** | Working | Upstream `panfrost` with MT6835 two-supply DVFS (`390..1700+ MHz`) |
| **Wi-Fi** | Working | `wlan_drv_gen4m_6835` + `wmt_drv` + `vegas-wmtd` (`wlan0` on LAN, survives `s2idle`) |
| **Bluetooth** | Working | Native BlueZ HCI driver `vegas_btstp` (`mt6835-wifi-port`) |
| **Audio** | Working | `card 0: vegas` — MT8192 AFE + MT6377 codec + dual `aw88395` speakers + `aw88166` earpiece + dual mics (verified under low clocks and across `s2idle`) |
| **Battery & Fuel Gauge** | Working | `mt6377-battery` + `mtk-spmi-pmic-adc` + `bq25890` 5 V (~15 W) charger + `FG_INTR_CHR_FULL` 100% re-anchor |
| **Accelerometer / Gyro / Auto-Rotate** | Working | Upstream `st_lsm6dsx_spi` on `&spi2` (`st,lsm6dso`) exposing `lsm6dso_accel`/`lsm6dso_gyro` over IIO + [`sensors/auto-rotate/`](sensors/auto-rotate/) |
| **USB Gadget & microSD** | Working | `mtu3` USB-C NCM/ACM gadget (`10.55.0.1`), `mmc1` microSD rootfs |
| **USB drives (host mode)** | Works on 7.4; not on this 6.19 tree | USB drives mount when plugged in, and going back to a computer connection works. A drive survives sleep, and a keyboard works. Restarting with a drive in and mice and hubs are untested. Driver fix in [`mt6835-linux-7.4`](https://github.com/TheRealMatthew4/mt6835-linux-7.4) |
| **Cameras (3 sensors)** | Working with caveats | `OV50D` (12.6 MP main), `OV08D` (8 MP wide), `S5KKDS` (8 MP front) via Linux `disp_iommu` + `mtk-smi` + [`camera-port/`](camera-port/) userspace ISP + `hyp-mmu` SMC `0xbb00ffa7` sync (not upstream `mtk-cam`) |
| **Suspend (`s2idle`)** | Working with caveats | 3×10 s `s2idle` cycles verified on `#138` with physical screen resume, panel/bias/MIPI_TX0/DSI0/OVL/DSC power-off, `cam_main`/`cam_suba` `off-0`, GPU `suspended`, audio & touch clean. `DISP` and `MM_INFRA` genpds remain `MTK_SCPD_ALWAYS_ON` (powering off `DISP` breaks `OVL1_2L` L0 DMA) |
| **Cellular / Modem** | Works on 7.4 with bugs; not on this 6.19 tree | Calls, texts and data both ways on 7.4: see [Calls, texts and mobile data](#calls-texts-and-mobile-data). The CCCI modules in [`modem-port/`](modem-port/) are the earlier 6.19 work |
| **NFC** | Unproven | `nxp-nci_i2c` loads (`1-0028` / `5-0028`); end-to-end tag/card operation unproven |
| **Deep Sleep & Overnight Drain** | Works kinda on 7.4, not on this 6.19 tree | [`mt6835-linux-7.4`](https://github.com/TheRealMatthew4/mt6835-linux-7.4), based on Haipeng Lin's MT6835 port: `DISP`/`MM_INFRA`, 26 MHz, bus and DRAM off in `s2idle`, wake by RTC and power button, 18.9 mA asleep (5 minutes unplugged, measured before later drivers were added). Known problems are listed there and above. On 6.19 the attempt (build `#149`) stayed blocked and `#140` is the known-good build; write-up in [`HANDOFF.md`](HANDOFF.md) |
| **GPS** | Works on 7.4; not on this 6.19 tree | Found its position by a window on 2026-12-28 |
| **FM radio** | Works on 7.4; not on this 6.19 tree | Stereo; wired headphones are the antenna. [`vegas/fm`](https://github.com/TheRealMatthew4/mt6835-linux-7.4/tree/vegas-7.4/vegas/fm) |
| **Hardware Video Decode and Encode (`vcodec`)** | Works on 7.4; not on this 6.19 tree | H.264, HEVC and VP9 through ffmpeg, H.264 in Firefox: [`vegas/video`](https://github.com/TheRealMatthew4/mt6835-linux-7.4/tree/vegas-7.4/vegas/video). H.264 and HEVC encoding too, used for camera video recording (tried in a dark scene only) |
| **USB-C PD (`AW35615`)** | 9 V works on 7.4; 30 W experimental | `fusb302` driver on 7.4. 30 W uses the charge pump with PPS chargers ([`src/fast-charge`](https://github.com/TheRealMatthew4/vegas-arch-linux/tree/main/src/fast-charge)), tried with one charger. 5 V only on 6.19 |
| **Wired Headphones (`accdet`)** | Working | `mt6377-accdet` (ported from Haipeng Lin's xt2575-mainline); jack insert/remove fires the accdet IRQs and `SW_HEADPHONE_INSERT` toggles; tested by the owner with a real headset on `#140`. Headset buttons are not separately verified |
| **Internal UFS (`ufshci`)** | Disabled | Intentionally disabled in DTS so stock Android on UFS remains untouched |

---

## Build & Flash Pointers

### Build Mainline Kernel (`mt6835-linux-6.19`)
```bash
make -C linux O=$PWD/build-v619 ARCH=arm64 LLVM=1 -j"$(nproc)" Image Image.gz modules
```
See [`scripts/build-boot.sh`](scripts/build-boot.sh) for packaging `boot-mainline-v6.19-vegas.img` (Android Boot Header v4) and [`HANDOFF.md`](HANDOFF.md) for current bring-up notes.

### Safety Rules (Critical)
- **Never touch** `preloader`, `lk`, `logo`, `seccfg`, `frp`, `nvram`, `nvdata`, `persist`, `proinfo`, or `md1img`.
- Always keep verified backups of stock `boot_a.img`, `vendor_boot_a.img`, and `vbmeta_a.img` before flashing `boot_a`.
- `vegas` bootloader `lk` does not support `fastboot boot` for 6.19 without `boot_a` flash; see [`FIRST_BOOT_RUNBOOK.md`](FIRST_BOOT_RUNBOOK.md) for recovery steps.

## Credits

Several pieces here are adapted from [Haipeng Lin's (jimmielin) xt2575-mainline-linux](https://github.com/jimmielin/xt2575-mainline-linux) MT6835/MT6377 bring-up for the Moto Pad 2026: the wired headset jack (`mt6377-accdet`), the MT6377 RTC alarm, `mtk-pmic-keys` wake handling, `mtu3` suspend VBUS handling, the `mfgpll` divider table, the display IOMMU/SMI work in the blocked deep-sleep attempt, and the `audio/ucm2` profile. Per-patch links are in [`NOTICE.md`](NOTICE.md).

## License

Mixed: MIT for original scripts and docs, GPL-2.0 for kernel code, BSD-3-Clause for the UCM profile. See [`NOTICE.md`](NOTICE.md) and [`LICENSE`](LICENSE). Some vendor firmware files in the repo are not licensed for redistribution (see the notice).
