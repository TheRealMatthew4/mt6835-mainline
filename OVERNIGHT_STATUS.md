# MT6835 / Motorola Moto G Power 2026 (`vegas` / `XT2617V`) — Mainline Linux v6.19 Overnight Port Status

> **Historical Note (2026-12-10):** This file is the initial pre-first-boot offline build log. For current verified `6.19.0-dirty #138` hardware status (Wi-Fi, Bluetooth, GPU, Display, Audio, Camera, Battery, Auto-rotation, `s2idle`), see [README.md](README.md) and [HANDOFF.md](HANDOFF.md).

- **Target kernel:** Mainline Linux `v6.19` (`05f7e89ab9731565d8a62e3b5d1ec206485eeb0b`)
- **Workspace:** `$HOME/mt6835-mainline/`
- **Execution mode:** 100% OFFLINE (zero phone connections, zero flashing, zero changes outside `$HOME/mt6835-mainline/`)
- **Authoritative data sources used:**
  - Stock base DTB: `$HOME/mt6835-mainline/extracted/base_00_id0x0.dtb` (`.dts`)
  - Stock board overlays: `$HOME/mt6835-mainline/extracted/dtbo_00..02_id0x*_rev0x0.dtbo` (`.dts`)
  - Stock partition layouts (read-only inspection): `$HOME/Documents/vegas26_backup/{boot_a.img,vendor_boot_a.img,init_boot_a.img}`
  - Downstream MT6835 GPL references: `$HOME/mt6835-mainline/gpl-reference/` (`mt6835-devs/android_kernel_xiaomi_mt6835`, branch `lineage-24.0`)

---

## 1. What Was Completed Per Step

### Phase 1 — Core SoC Bring-Up (Power Domains, Board Visibility, 4-Bank EINT)
1. **Power Domains (`scpsys` @ `0x1c001000`):**
   - Ported 18 MT6835 SPM power domains (`0..17`) and bus-protection tables verbatim from `gpl-reference/mtk-scpsys-mt6835.c` into `linux/drivers/pmdomain/mediatek/mt6835-pm-domains.h`, `mtk-pm-domains.{c,h}`, and `linux/include/dt-bindings/power/mediatek,mt6835-power.h`.
   - Wired `spm`/`scpsys`, bus-protection syscons (`emi_bus`, `cam_sub0_bus`, `cam_sub1_bus`, `vlpcfg_bus`), and `power-domains` onto `ufshci`, `gpu`, `dispsys_config`, and `dsi0` in `dts/mediatek/mt6835.dtsi`.
2. **Board Visibility (`simple-framebuffer` + Pinmux States):**
   - Added `spi3..spi7` to `mt6835.dtsi` from `base_00_id0x0.dtb.dts`.
   - Added `/chosen/framebuffer@0` (`simple-framebuffer`, verified `1080×2388` from `dtbo_00..02`, disabled with `TODO` for runtime `lk` `reg`/`stride`/`format`) and verbatim stock pinmux states (`uart0`, `mmc1`, `i2c0/2/3/4/5/6/7/8/11`, `spi1`, `spi3`, `touch_pins_active`) to `dts/mediatek/mt6835-motorola-vegas.dts`.
   - Enabled built-in `DRM`, `DRM_SIMPLEDRM`, `DRM_FBDEV_EMULATION`, `FRAMEBUFFER_CONSOLE`, `I2C_MT65XX`, `SPI_MT65XX`.
3. **EINT (4-Bank GPIO IRQ):**
   - Synced all 193 `MTK_EINT_FUNCTION(...)` entries in `pinctrl-mtk-mt6835.h` against `gpl-reference/pinctrl-mtk-mt6835.h` (fixing GPIOs `115..192` to `NO_EINT_SUPPORT`) and generated the dense 213-entry `eint_pins_mt6835[]` table directly from `apirq@11e60000`'s `mediatek,pins` in `extracted/base_00_id0x0.dtb` (135 active EINTs across `eint-w`/`eint-e`/`eint-s`/`eint-c` + 78 `U8_MAX` skip slots).
   - Appended the 4 EINT register banks (`0x11e60000`, `0x11ee0000`, `0x11de0000`, `0x1c01e000`) and `GIC_SPI 239` onto `pio` in `mt6835.dtsi`, and enabled `mtk_pinconf_drive_set_raw`/`get_raw` matching downstream `FLAG_DRIVE_SET_RAW`.

---

### Phase 2 — Option A Steps (SPMI/MT6377, USB Gadget + Initramfs, Small TODOs, Packaging)

#### Step A1 — SPMI Controller + MT6377 PMIC (Regulators, RTC, Power/Home Keys)
- **SPMI PMIF (`linux/drivers/spmi/spmi-mtk-pmif.c`):**
  - Added `mt6835_pmif_arb` (`compatible = "mediatek,mt6835-spmi"`), verified 100% identical to `mt8195_regs` / `mt8195_spmi_regs` against `gpl-reference/spmi-mtk-pmif-core.c` (`mt6xxx_regs` / `mt6853_spmi_regs`, `soc_chan = 2` matching `ap_swinf_no = 2`).
  - Added `clk_optional = true` (`clk_bulk_get_optional()`) because stock `spmi@1c804000` omits DT clocks (pre-enabled by preloader/VLP).
  - Added clean SPMI RCS IRQ domain support (`mtk_spmi_rcs_irq_register()`) from `gpl-reference/spmi-mtk-pmif-core.c` so `pmic@4` receives real SPMI slave 4 interrupts via EINT 209 (`<&pio 209 IRQ_TYPE_LEVEL_HIGH>`).
- **MT6377 SPMI MFD Core (`linux/drivers/mfd/mt6377-spmi.c`, `include/linux/mfd/mt6377/{core,registers}.h`):**
  - Ported clean mainline `v6.19` SPMI MFD driver (`CONFIG_MFD_MT6377_SPMI=y`) from `gpl-reference/mtk-spmi-pmic.c`: initializes 8-bit `devm_regmap_init_spmi_ext()`, checks `PMIC_SWCID` (`0x0b`), creates the MT6377 top-level IRQ domain (`MT6377_TOP_INT_STATUS1` + `RCS_INT_DONE`), and spawns `mt6377-regulator`, `mtk-pmic-keys` (`mediatek,mt6377-keys`), and `mt6377-rtc` (`mediatek,mt6377-rtc`).
- **MT6377 Regulators (`linux/drivers/regulator/mt6377-regulator.c`, `include/linux/regulator/mt6377-regulator.h`):**
  - Ported all 48 MT6377 regulators (9 bucks + 39 LDOs, `CONFIG_REGULATOR_MT6377=y`) verbatim from `gpl-reference/mt6377-regulator.c`.
- **MT6377 Power/Home Keys (`linux/drivers/input/keyboard/mtk-pmic-keys.c`):**
  - Added `mt6377_regs` and `"mediatek,mt6377-keys"` (`MT6377_TOPSTATUS`, `MT6377_PSC_TOP_INT_CON0`, `MT6377_STRUP_CON12`, shifts from `gpl-reference/mtk-pmic-keys.c`) with `dev_get_regmap(pdev->dev.parent, NULL)` support (`CONFIG_KEYBOARD_MTK_PMIC=y`).
- **MT6377 RTC (`linux/drivers/rtc/rtc-mt6377.c`):**
  - Ported clean 8-bit SPMI regmap RTC driver (`CONFIG_RTC_DRV_MT6377=y`) for `"mediatek,mt6377-rtc"` using exact register offsets/masks from `gpl-reference/mt6685-rtc.h` (`base = 0x580`, `RTC_TC_SEC..YEA`, `RTC_AL_SEC..YEA`, `RTC_BBPU`, `RTC_WRTGR = 0x42`).
- **Device Tree (`mt6835.dtsi` + `mt6835-motorola-vegas.dts`):**
  - Wired `spmi@1c804000` (`rcs_irq` = `<&pio 209 IRQ_TYPE_LEVEL_HIGH>`, `interrupt-controller`) and `mt6377: pmic@4` (regulators with verified stock constraints from `dtbo_00`, `mt6377keys` `KEY_POWER`/`KEY_VOLUMEDOWN`, `mt6377_rtc`).
  - Wired `vmmc-supply = <&mt6377_vmch_eint_low_reg>`, `vqmmc-supply = <&mt6377_vmc_reg>`, and `status = "okay"` onto `&mmc1` (`CONFIG_MMC_MTK=y`).
  - Wired `vcc-supply = <&mt6377_vemc_reg>` onto `&ufshci` (power rail unblocked; `ufshci` kept `disabled` pending UFS clocks/MPHY node).

#### Step A2 — USB Gadget + Minimal ARM64 BusyBox Initramfs + `pstore`/`ramoops` Config
- **Kernel Config (`build-v619/.config`, all built-in `=y`):**
  - `CONFIG_USB_MTU3=y`, `CONFIG_USB_MTU3_DUAL_ROLE=y`, `CONFIG_PHY_MTK_TPHY=y`
  - `CONFIG_USB_GADGET=y`, `CONFIG_USB_LIBCOMPOSITE=y`, `CONFIG_USB_CONFIGFS=y`, `CONFIG_USB_CONFIGFS_ACM=y`, `CONFIG_USB_CONFIGFS_RNDIS=y`, `CONFIG_USB_CONFIGFS_ECM=y`, `CONFIG_CONFIGFS_FS=y`
  - `CONFIG_PSTORE=y`, `CONFIG_PSTORE_CONSOLE=y`, `CONFIG_PSTORE_PMSG=y`, `CONFIG_PSTORE_RAM=y`
  - `CONFIG_BLK_DEV_INITRD=y`, `CONFIG_RD_GZIP=y`, `CONFIG_DEVTMPFS=y`, `CONFIG_DEVTMPFS_MOUNT=y`
- **Minimal ARM64 BusyBox Initramfs (`$HOME/mt6835-mainline/initramfs/` -> `$HOME/mt6835-mainline/build/initramfs-vegas-busybox.cpio.gz`):**
  - Uses static-pie ARM64 BusyBox (`aarch64` ELF) + standard applet symlinks + `/init` and `/init.vegas` symlink (`rdinit=/init.vegas` guarantees our BusyBox init runs even if stock `init_boot_a` is left untouched!).
  - On boot, `/init`:
    1. Mounts `proc`, `sysfs`, `devtmpfs`, `devpts`, `configfs`, `pstore` and snapshots early `dmesg` (`/tmp/dmesg-early.log`) and `/sys/fs/pstore`.
    2. Waits up to 8s for `/sys/class/udc/*` (`11201000.usb` `mtu3`) and binds a ConfigFS composite gadget (`VID 0x1d6b / PID 0x0104`, `"MT6835 Mainline Debug"`):
       - **RNDIS (`usb0`)**: static IP `172.16.42.1/24`, `udhcpd` (`172.16.42.10–20`), `telnetd -l /bin/sh` on port `23`.
       - **ACM serial (`/dev/ttyGS0`)**: spawns a persistent interactive `/bin/sh` (shows up on Linux host as `/dev/ttyACM0`).
    3. Also spawns a shell on `/dev/ttyS0` (UART0) if available and refreshes `/tmp/dmesg-live.log` every 5s.

#### Step A3 — Small TODOs (EINT `debounce_time` + `pstore`/`ramoops` Stock DTB Audit)
- **EINT `debounce_time`:**
  - Verified from `gpl-reference/mtk-eint.c` line 628: `{ 156, 313, 625, 1250, 20000, 40000, 80000, 160000, 320000, 640000 }`, which matches mainline `v6.19`'s exported `debounce_time_mt6878[]` 1-for-1.
  - Updated `mt6835_eint_hw.db_time = debounce_time_mt6878;` in `linux/drivers/pinctrl/mediatek/pinctrl-mt6835.c`.
- **`pstore`/`ramoops` Stock DTB Audit:**
  - Audited `extracted/base_00_id0x0.dtb.dts` (lines 634–668) and `dtbo_00..02`: stock `reserved-memory` contains only dynamic CMA/CCCI pools (`ssmr-reserved-cma_memory`, `ssheap-reserved-cma_memory`, `ccci-dpmaif-cache-memory`, `ccci-dpmaif-nocache-memory`) and **no static `ramoops` physical address** (`lk` reserves `mrdump`/ATF/TEE carveouts dynamically at boot).
  - Documented as an explicit `TODO` in `mt6835-motorola-vegas.dts` (zero invented addresses); `CONFIG_PSTORE_RAM=y` + `CONFIG_PSTORE_CONSOLE=y` are already linked into `vmlinux` so `ramoops` can be activated immediately once a safe physical address is read from live `/proc/iomem`.

---

## 2. Build & `llvm-nm` Verification (Zero Errors, Zero Warnings)

All builds succeeded cleanly with:
```bash
make -C $HOME/mt6835-mainline/linux O=$HOME/mt6835-mainline/build-v619 \
     ARCH=arm64 LLVM=1 -j$(nproc) Image Image.gz mediatek/mt6835-motorola-vegas.dtb
```

| Step | Verified Symbols in `build-v619/vmlinux` (`llvm-nm`) |
|---|---|
| Clocks / Power Domains | `clk_mt6835_apmixed_probe`, `scpsys_probe`, `mt6835_scpsys_data`, `scpsys_domain_data_mt6835`, `scpsys_bus_prot_blocks_mt6835` |
| Board Visibility | `simpledrm_probe`, `mtk_i2c_probe`, `mtk_spi_probe` |
| Pinctrl + 4-Bank EINT + Debounce (A3) | `mt6835_pinctrl_driver`, `mt6835_data`, `mt6835_eint_hw`, `eint_pins_mt6835`, `mtk_build_eint`, `mtk_eint_do_init`, `mtk_eint_set_debounce`, `debounce_time_mt6878` |
| SPMI + MT6377 PMIC + MMC (A1) | `mtk_spmi_probe`, `mt6835_pmif_arb`, `mt6377_spmi_probe`, `mt6377_regulator_probe`, `mt6377_rtc_probe`, `mtk_pmic_keys_probe`, `mt6377_regs`, `msdc_drv_probe` |
| USB Gadget + Pstore/Ramoops (A2) | `mtu3_probe`, `mtk_tphy_probe`, `usb_composite_probe`, `rndis_alloc_inst`, `acm_alloc_instance`, `ecm_alloc_inst`, `pstore_register`, `ramoops_probe` |

---

## 3. Packaged Flashable Boot Images & Partition Fit Check

- **First-boot runbook:** `$HOME/mt6835-mainline/FIRST_BOOT_RUNBOOK.md`
- **Hang-on-panic enabled:** `CONFIG_PANIC_TIMEOUT=0` (`# CONFIG_PANIC_ON_OOPS is not set`) in `build-v619/.config`, plus `panic=0` in `mt6835-motorola-vegas.dts` (`chosen/bootargs`), `boot-mainline-v6.19-vegas.img` (`cmdline`), and `vendor_boot-mainline-v6.19-vegas.img` (`vendor_cmdline`).

### Android Boot Header v4 Layout Note (Verified Against Stock Backups)
Stock `vegas` uses **Android Boot Image Header Version 4**, which splits boot payloads across `boot_a` and `vendor_boot_a` (each `67,108,864` bytes = **64 MiB**):
- **`boot_a` (header v4, `ANDROID!`)** has **no DTB field** — it carries `Image.gz`, `panic=0` cmdline, and our BusyBox ramdisk.
- **`vendor_boot_a` (header v4, `VNDRBOOT`)** carries the load addresses (`base=0x40000000`, `kernel=0x40000000`, `ramdisk=0x66f00000`, `tags=0x47c80000`, `dtb=0x47c80000`, `pagesize=4096`), the kernel command line (`rdinit=/init.vegas panic=0 loglevel=7 ignore_loglevel`), the vendor ramdisk (`initramfs-vegas-busybox.cpio.gz`), and the **DTB wrapped in a 64-byte Android `dt_table_header` (`0xd7b7ab1e`, `count=1`, `id=0`, `rev=0`, `page_size=2048`)** matching stock `vendor_boot_a.img` byte-for-byte in structure.

Both packaged images were verified with `unpack_bootimg` and fit comfortably inside their `64 MiB` (`67,108,864` B) partitions:

| Artifact | Path | Exact Size | % of 64 MiB Partition | SHA-256 |
|---|---|---|---|---|
| **Flashable `boot_a` image (v4)** | `$HOME/mt6835-mainline/build/boot-mainline-v6.19-vegas.img` | `15,990,784` B (`15.25 MiB`) | `23.83%` (**FITS**) | `96170933d36864d93406f02bbe152f6f422469cb052541c3257b1d83640b6cc0` |
| **Flashable `vendor_boot_a` image (v4)** | `$HOME/mt6835-mainline/build/vendor_boot-mainline-v6.19-vegas.img` | `700,416` B (`0.67 MiB`) | `1.04%` (**FITS**) | `48c769dcf4c174c09309fa235a49e0201b31cf78df94b37368d25bb7d9bcaf2f` |
| BusyBox USB-gadget initramfs | `$HOME/mt6835-mainline/build/initramfs-vegas-busybox.cpio.gz` | `666,346` B (`0.64 MiB`) | — | `d985dc443ed2fad9056fcec89aed1c351bd7aed0d137362b0faeee0f48db2271` |
| Kernel `Image.gz` | `$HOME/mt6835-mainline/build/Image.gz-v6.19-mt6835` | `15,316,917` B (`14.61 MiB`) | — | `6b816f8b5eec1ea6a4b1357946d609758d2d0b0d8f7cdd455199413b81d1bc90` |
| Kernel `Image` (uncompressed) | `$HOME/mt6835-mainline/build/Image-v6.19-mt6835` | `41,245,184` B (`39.33 MiB`) | — | `eae9cfb00c29cf586f3fdd4aa9c62513627cfa5367b9db48305343a5d60cd5dc` |
| Mainline DTB (raw) | `$HOME/mt6835-mainline/build/mt6835-motorola-vegas.dtb` | `22,314` B (`22 KiB`) | — | `b3ed3cd3e0cf7e70d16dbe27c8d21871b894523dc29f9c37abcc6d588296b72c` |
| Mainline DTB (DT-table wrapped) | `$HOME/mt6835-mainline/build/mt6835-motorola-vegas.dtb.img` | `22,378` B (`64 + 22,314` B) | — | `4c85355d88cca8a6a15cd51052a24a281509368304c5667bbd4cbecf72be47cd` |
| Unstripped ELF `vmlinux` | `$HOME/mt6835-mainline/build-v619/vmlinux` | `439 MiB` | — | — |

### Verified Stock Restore Backups (`$HOME/Documents/vegas26_backup/`)

| Backup File | Exact Size | Status | SHA-256 |
|---|---|---|---|
| `boot_a.img` | `67,108,864` B (64 MiB) | Present & verified | `0e74858629c6c971edf260b784928bd055e3a1ca08457e49632046411e103aee` |
| `vendor_boot_a.img` | `67,108,864` B (64 MiB) | Present & verified | `fbab749b8f66a978569c54189bf20fecff1888791361707f33ef7af6d7b1194b` |
| `vbmeta_a.img` | `8,388,608` B (8 MiB) | Present & verified | `049e6deac5c1ee0c6f661ce80db848ca086fbfd1773da76d3f4a9e26d4e2f3b4` |
| `init_boot_a.img` | `8,388,608` B (8 MiB) | Present & verified | `44a1986a831949cc8ec1b5cc7c4cc3f2081dfa992d480caab8b370afbaadd447` |
| `dtbo_a.img` | — | **MISSING** | Do NOT touch `dtbo_a` |

---

## 4. Every Remaining `TODO` (Zero Invented Values)

1. **`simple-framebuffer` `reg` / `stride` / `format` (`mt6835-motorola-vegas.dts`):** Not hardcoded in stock DTBs (`lk` allocates dynamically via `/chosen` `atag,videolfb`). Capture live `/proc/iomem` and `/sys/firmware/devicetree/base/chosen` on first boot (or stock Android) to populate `framebuffer@0` and enable early screen output.
2. **`pstore`/`ramoops` physical region (`mt6835-motorola-vegas.dts`):** No static `ramoops` node exists in stock `reserved-memory`. Pick a verified safe non-overlapping DRAM range from live `/proc/iomem` before enabling a `reserved-memory` `ramoops` node or passing `ramoops.mem_address=0x... ramoops.mem_size=0x100000`.
3. **`&ufshci` clocks & UFS MPHY (`mt6835.dtsi` / `mt6835-motorola-vegas.dts`):** `vcc-supply` (`MT6377 VEMC`) and always-on `VUFS` are now wired, but `&ufshci` remains `disabled` until verified UFS clocks and the UFS MPHY node are added to `mt6835.dtsi`.
4. **Power domain `MT6835_POWER_DOMAIN_APU` (ID `18`) & subsys clocks (`mt6835-pm-domains.h` / `mt6835.dtsi`):** `APU` domain uses downstream `MTK_SCPD_APU_OPS` absent from mainline `mtk-pm-domains.c`; subsys clock providers (`imgsys1`, `ipesys`, `vdec`, `camsys*`, `mdpsys`) are not yet ported.
5. **Secondary SPMI chips (`mt6319@3`, `mt6685@9`) & `spi1` (`tee-only`):** Not yet wired; not needed for first boot or USB shell.
6. **Stock `dtbo_a` overlay interaction:** MediaTek `lk` may attempt to apply stock `dtbo_a` onto our mainline DTB in `vendor_boot_a`. If `lk` refuses to boot due to overlay mismatch (rather than skipping failed overlays), a minimal empty `dtbo_a` image may be needed during testing (keep stock `dtbo_a` backed up before touching it).

---

## 5. Exact Flash-and-Restore Procedure (Tomorrow's First Boot Test — Testbed Phone)

> See the complete gated checklist, stop conditions, and good-vs-bad `dmesg` guide in [FIRST_BOOT_RUNBOOK.md]($HOME/mt6835-mainline/FIRST_BOOT_RUNBOOK.md).
> **CRITICAL:** Motorola `vegas` `lk` does **NOT** implement `fastboot boot` (`"command is not implemented"`). Testing requires flashing **`boot_a`** and **`vendor_boot_a`** on the **unlocked testbed phone** (never touch `lk_a`, `preloader_a`, `logo_a`, `dtbo_a`, or `init_boot_a`).

### Pre-Flight Checklist (Before Flashing Anything)
1. Confirm you are connected **only** to the **unlocked testbed phone** (verify `fastboot devices` serial) and that the active slot is **`a`**:
   ```bash
   fastboot devices
   fastboot getvar current-slot
   fastboot getvar unlocked
   ```
2. Confirm stock restore backups exist and are readable on the host:
   ```bash
   ls -lh $HOME/Documents/vegas26_backup/boot_a.img \
          $HOME/Documents/vegas26_backup/vendor_boot_a.img \
          $HOME/Documents/vegas26_backup/vbmeta_a.img
   ```
3. Ensure `vbmeta` verification is disabled on the testbed phone (skip if already disabled from Magisk/unlocked setup; otherwise flash with `--disable-verity --disable-verification` using stock `vbmeta_a.img`):
   ```bash
   fastboot flash --disable-verity --disable-verification vbmeta_a $HOME/Documents/vegas26_backup/vbmeta_a.img
   ```

### Flash Mainline `v6.19` (`boot_a` + `vendor_boot_a`)
```bash
fastboot flash boot_a        $HOME/mt6835-mainline/build/boot-mainline-v6.19-vegas.img
fastboot flash vendor_boot_a $HOME/mt6835-mainline/build/vendor_boot-mainline-v6.19-vegas.img
fastboot reboot
```

### Connect to the Live USB Shell (No Display Required)
Wait ~10–15 seconds after `fastboot reboot` and watch `dmesg -w` on the Linux host for USB device `1d6b:0104` (`MT6835 Mainline Debug`):

- **Option 1 — USB ACM Serial Console (`/dev/ttyACM0`):**
  ```bash
  ls -l /dev/ttyACM*
  screen /dev/ttyACM0 115200
  # or: picocom -b 115200 /dev/ttyACM0
  ```
- **Option 2 — USB RNDIS Ethernet (`172.16.42.1`, Telnet):**
  ```bash
  # Find the new usb0 / enp*u* interface on host:
  ip link
  sudo ip addr add 172.16.42.2/24 dev <host_usb_iface>
  sudo ip link set <host_usb_iface> up
  telnet 172.16.42.1
  ```
- **First commands to capture once you get a shell:**
  ```sh
  uname -a
  dmesg > /tmp/dmesg.txt && cat /tmp/dmesg-early.log
  cat /proc/iomem
  ls -la /sys/bus/spmi/devices/ /sys/class/regulator/ /sys/class/rtc/ /dev/mmc*
  hexdump -C /sys/firmware/devicetree/base/chosen/atag,videolfb 2>/dev/null
  ```

### Recovery / Restore Stock Android (`boot_a` + `vendor_boot_a`)
If the kernel hangs, reboots, or does not enumerate USB:
1. Hold **Power + Volume Down** (or unplug/replug while holding **Volume Down**) to re-enter **fastbootd / bootloader fastboot** (`lk` is untouched, so bootloader fastboot remains 100% intact).
2. Restore the exact stock `boot_a` and `vendor_boot_a` backups:
   ```bash
   fastboot flash boot_a        $HOME/Documents/vegas26_backup/boot_a.img
   fastboot flash vendor_boot_a $HOME/Documents/vegas26_backup/vendor_boot_a.img
   fastboot reboot
   ```
3. Verify the phone boots cleanly back into stock Android.
