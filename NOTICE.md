# Licences and credits

This repository mixes original scripts and documents with kernel-derived code.

## Licences

- **Default: MIT** ([`LICENSE`](LICENSE)) for the original scripts, tools, documents and userspace helpers: `scripts/`, `sensors/`, `initramfs/`, `vegas-peek/`, `cpuoc/` userspace, and the `*.md` files, unless a file says otherwise.
- **GPL-2.0** ([`COPYING`](COPYING)) for kernel code and anything derived from it: `dts/`, `patches/`, the kernel modules in `camera-port/`, `modem-port/`, `display-port/`, and `mcupm-re/` code. Files carry `SPDX-License-Identifier` headers; a header always wins over this summary.
- **BSD-3-Clause** ([`LICENSES/BSD-3-Clause.txt`](LICENSES/BSD-3-Clause.txt)) for `audio/ucm2/`, adapted from Haipeng Lin's ucm2 files, which follow alsa-ucm-conf.
- Vendor-derived files keep the licence in their own headers.
- **Not included:** the MediaTek MCUPM firmware and Awinic's `aw88395_acf.bin` belong to their vendors and are not distributed in this repository or its history. See [`mcupm-re/FIRMWARE.md`](mcupm-re/FIRMWARE.md) and [`audio/AW88395_ACF.md`](audio/AW88395_ACF.md) for how to extract them from your own device. `mcupm-re/fw.dis` is the disassembly of that firmware, kept as analysis material; no licence is granted for it.
- **BusyBox** (`initramfs/rootfs/bin/busybox`) is GPL-2.0, unmodified Alpine build; source and build instructions are in [`initramfs/BUSYBOX.md`](initramfs/BUSYBOX.md).

## Credits

Haipeng Lin (GitHub: [jimmielin](https://github.com/jimmielin)) did the MT6835 / MT6377 mainline bring-up for the Moto Pad 2026 (XT2575-4) in [https://github.com/jimmielin/xt2575-mainline-linux](https://github.com/jimmielin/xt2575-mainline-linux) and its kernel tree [jimmielin/linux](https://github.com/jimmielin/linux). Parts of this project are adapted from his patches. They stay under the GPL-2.0 licence of the Linux kernel, and each commit carries a `Co-developed-by: Haipeng Lin` trailer.

- **Wired headset jack detection (accdet)**: `sound/soc/codecs/mt6377-accdet.{c,h}`, the codec and `mt6835-vegas` card hooks, and the DTS nodes. Adapted from Haipeng Lin's patches [0238](https://github.com/jimmielin/xt2575-mainline-linux/blob/main/patches/0238-ASoC-codecs-mt6377-add-headset-jack-detection.patch), [0239](https://github.com/jimmielin/xt2575-mainline-linux/blob/main/patches/0239-ASoC-mediatek-mt6835-report-the-headset-jack.patch) and [0240](https://github.com/jimmielin/xt2575-mainline-linux/blob/main/patches/0240-arm64-dts-mediatek-sycamore-enable-headset-jack-dete.patch).
- **RTC (`rtc-mt6377`)**: SCK_TOP_CKPDN clock handling and the alarm interrupt. Adapted from Haipeng Lin's [0121](https://github.com/jimmielin/xt2575-mainline-linux/blob/main/patches/0121-rtc-mt6397-allow-setting-the-time-on-MT6377.patch) and [0245](https://github.com/jimmielin/xt2575-mainline-linux/blob/main/patches/0245-rtc-mt6397-support-the-alarm-on-MT6377.patch).
- **PMIC keys (`mtk-pmic-keys`)**: do not report the press that wakes the system. Adapted from Haipeng Lin's [0214](https://github.com/jimmielin/xt2575-mainline-linux/blob/main/patches/0214-Input-mtk-pmic-keys-do-not-report-the-press-that-wak.patch).
- **USB (`mtu3`)**: VBUS handling across system suspend. Adapted from Haipeng Lin's [0049](https://github.com/jimmielin/xt2575-mainline-linux/blob/main/patches/0049-usb-mtu3-support-controllers-without-a-VBUS-input.patch).
- **GPU clock (`clk-mt6835`)**: `mfgpll` VCO post-divider table. Adapted from Haipeng Lin's [0156](https://github.com/jimmielin/xt2575-mainline-linux/blob/main/patches/0156-clk-mediatek-mt6835-pick-mfgpll-post-dividers-like-M.patch).
- **Display IOMMU / SMI / DISP power-cycle (blocked deep-sleep attempt)**: ideas and code adapted from Haipeng Lin's [0194](https://github.com/jimmielin/xt2575-mainline-linux/blob/main/patches/0194-memory-mtk-smi-add-MT6835-support.patch), [0195](https://github.com/jimmielin/xt2575-mainline-linux/blob/main/patches/0195-iommu-mediatek-add-MT6835-multimedia-IOMMU-support.patch), [0197](https://github.com/jimmielin/xt2575-mainline-linux/blob/main/patches/0197-arm64-dts-mediatek-mt6835-add-the-multimedia-IOMMU-a.patch), [0211](https://github.com/jimmielin/xt2575-mainline-linux/blob/main/patches/0211-arm64-dts-mediatek-mt6835-give-the-DISP-domain-its-S.patch), [0220](https://github.com/jimmielin/xt2575-mainline-linux/blob/main/patches/0220-pmdomain-mediatek-add-a-cap-to-power-cycle-a-domain-.patch) and [0221](https://github.com/jimmielin/xt2575-mainline-linux/blob/main/patches/0221-pmdomain-mediatek-mt6835-power-cycle-the-DISP-domain.patch).

If an attribution here is wrong or missing, please open an issue.
