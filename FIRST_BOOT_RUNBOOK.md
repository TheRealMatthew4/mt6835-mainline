# First Mainline Boot Test Runbook — Motorola Moto G Power 2026 (`vegas` / `XT2617V`, MT6835)

> **Target device:** Unlocked **testbed** `vegas` phone ONLY.
> **Why flashing is required:** Motorola `vegas` `lk` does **NOT** implement `fastboot boot` (`"command is not implemented"`). We flash ONLY `boot_a` and `vendor_boot_a` on slot `a` and leave `lk_a`, `preloader_a`, `logo_a`, `init_boot_a`, `dtbo_a`, and all `*_b` partitions untouched so bootloader fastboot stays 100% intact for instant restore.

---

## 1. Hard STOP Conditions (Abort Immediately If Any Fail)

**STOP — DO NOT FLASH** if ANY of the following occurs:

1. **Wrong device:** `fastboot devices` does not list the expected unlocked testbed phone serial (or lists more than one device).
2. **Locked bootloader:** `fastboot getvar unlocked` is not `yes`.
3. **Wrong active slot:** `fastboot getvar current-slot` is not `a` (these commands target `boot_a` and `vendor_boot_a` explicitly; never flash across slots without matching slot backups).
4. **Wrong partition name:** Only `boot_a` and `vendor_boot_a` may be flashed (plus optional `vbmeta_a` if verity is still enabled). **NEVER** flash `lk_a`, `preloader_a`, `logo_a`, `dtbo_a` (no `dtbo_a.img` backup exists in `$HOME/Documents/vegas26_backup/`), `super`, or `userdata`.
5. **Partition size mismatch:** `fastboot getvar partition-size:boot_a` or `fastboot getvar partition-size:vendor_boot_a` is not `0x4000000` (`67,108,864` bytes / 64 MiB), OR either mainline image exceeds `67,108,864` bytes.
6. **Hash mismatch:** `sha256sum -c` fails on **either** the stock restore backups OR the mainline images below. **Never flash mainline unless the stock restore backups pass SHA-256 verification first.**

---

## 2. Verified File Inventory & Pre-Flash Hash Check

### Stock Restore Backups (`$HOME/Documents/vegas26_backup/`)

| File | Partition | Exact Size | Verified SHA-256 |
|---|---|---|---|
| `boot_a.img` | `boot_a` | `67,108,864` B (64 MiB) | `0e74858629c6c971edf260b784928bd055e3a1ca08457e49632046411e103aee` |
| `vendor_boot_a.img` | `vendor_boot_a` | `67,108,864` B (64 MiB) | `fbab749b8f66a978569c54189bf20fecff1888791361707f33ef7af6d7b1194b` |
| `vbmeta_a.img` | `vbmeta_a` (optional) | `8,388,608` B (8 MiB) | `049e6deac5c1ee0c6f661ce80db848ca086fbfd1773da76d3f4a9e26d4e2f3b4` |
| `init_boot_a.img` | `init_boot_a` (do not flash) | `8,388,608` B (8 MiB) | `44a1986a831949cc8ec1b5cc7c4cc3f2081dfa992d480caab8b370afbaadd447` |
| `dtbo_a.img` | — | **MISSING** | **Not backed up — DO NOT touch `dtbo_a`** |

### Mainline `v6.19` Images (`$HOME/mt6835-mainline/build/`)

| File | Target Partition | Exact Size | % of 64 MiB | Verified SHA-256 |
|---|---|---|---|---|
| `boot-mainline-v6.19-vegas.img` | `boot_a` | `15,990,784` B (`15.25 MiB`) | `23.83%` | `96170933d36864d93406f02bbe152f6f422469cb052541c3257b1d83640b6cc0` |
| `vendor_boot-mainline-v6.19-vegas.img` | `vendor_boot_a` | `700,416` B (`0.67 MiB`) | `1.04%` | `48c769dcf4c174c09309fa235a49e0201b31cf78df94b37368d25bb7d9bcaf2f` |

### Gate 1 — Verify All Hashes Before Connecting Phone
Run this exact command; every single line MUST report `OK` (if ANY line says `FAILED`, **STOP**):
```bash
sha256sum -c << 'EOF'
0e74858629c6c971edf260b784928bd055e3a1ca08457e49632046411e103aee  $HOME/Documents/vegas26_backup/boot_a.img
fbab749b8f66a978569c54189bf20fecff1888791361707f33ef7af6d7b1194b  $HOME/Documents/vegas26_backup/vendor_boot_a.img
049e6deac5c1ee0c6f661ce80db848ca086fbfd1773da76d3f4a9e26d4e2f3b4  $HOME/Documents/vegas26_backup/vbmeta_a.img
96170933d36864d93406f02bbe152f6f422469cb052541c3257b1d83640b6cc0  $HOME/mt6835-mainline/build/boot-mainline-v6.19-vegas.img
48c769dcf4c174c09309fa235a49e0201b31cf78df94b37368d25bb7d9bcaf2f  $HOME/mt6835-mainline/build/vendor_boot-mainline-v6.19-vegas.img
EOF
```

---

## 3. Gate 2 — Verify Fastboot State & Partition Sizes

Boot the testbed phone into bootloader fastboot (`Power + Volume Down` or `adb reboot bootloader`), then run:
```bash
fastboot devices
fastboot getvar unlocked
fastboot getvar current-slot
fastboot getvar partition-size:boot_a
fastboot getvar partition-size:vendor_boot_a
```
Expected outputs (**STOP** if any value differs):
- Exactly **1** device (the testbed serial)
- `unlocked: yes`
- `current-slot: a`
- `partition-size:boot_a: 0x4000000` (64 MiB)
- `partition-size:vendor_boot_a: 0x4000000` (64 MiB)

If AVB verification is not already disabled on `vbmeta_a`, disable it once using the verified stock `vbmeta_a.img`:
```bash
fastboot flash --disable-verity --disable-verification vbmeta_a $HOME/Documents/vegas26_backup/vbmeta_a.img
```

---

## 4. Exact Flash Commands (Mainline `boot_a` + `vendor_boot_a` Pair)

Flash **both** images as a pair (Android boot v4 puts `Image.gz` + `panic=0` in `boot_a` and the 64-byte DT-table-wrapped `mt6835-motorola-vegas.dtb` + BusyBox `vendor_ramdisk` + `rdinit=/init.vegas panic=0` cmdline in `vendor_boot_a`):
```bash
fastboot flash boot_a        $HOME/mt6835-mainline/build/boot-mainline-v6.19-vegas.img
fastboot flash vendor_boot_a $HOME/mt6835-mainline/build/vendor_boot-mainline-v6.19-vegas.img
fastboot reboot
```

---

## 5. Connecting to the Live USB Console (No Display Needed)

In a separate terminal on the Linux host, watch USB enumeration immediately after `fastboot reboot`:
```bash
dmesg -w | grep -iE 'usb|cdc_acm|rndis|1d6b'
```

Within ~10–15 seconds, a successful boot enumerates USB device **`1d6b:0104`** (`Motorola` / `MT6835 Mainline Debug`):

### Option A — USB ACM Serial Shell (`/dev/ttyACM0`)
```bash
ls -l /dev/ttyACM*
screen /dev/ttyACM0 115200
# (Exit screen with Ctrl-A then k, y. Alternatively: picocom -b 115200 /dev/ttyACM0)
```

### Option B — USB RNDIS Ethernet (`172.16.42.1`, Telnet)
```bash
ip link                                           # identify new usb0 / enp*u* interface
sudo ip addr add 172.16.42.2/24 dev <usb_iface>
sudo ip link set <usb_iface> up
telnet 172.16.42.1
```

### Immediate Data Capture Once Inside the Shell
```sh
uname -a
cat /proc/cmdline
cat /tmp/dmesg-early.log
dmesg > /tmp/dmesg-full.txt && cat /tmp/dmesg-full.txt
cat /proc/iomem
ls -la /sys/bus/spmi/devices/ /sys/class/regulator/ /sys/class/rtc/ /dev/mmc*
hexdump -C /sys/firmware/devicetree/base/chosen/atag,videolfb 2>/dev/null
```
(Capturing `/proc/iomem` and `/sys/firmware/devicetree/base/chosen/atag,videolfb` gives us the live `simple-framebuffer` `reg`/`stride`/`format` AND a safe `ramoops` address!)

---

## 6. Interpreting First Boot: Good `dmesg` vs. Bad `dmesg`

### What a **GOOD** First Boot Looks Like
- Host `dmesg` shows `New USB device found, idVendor=1d6b, idProduct=0104`, `Product: MT6835 Mainline Debug`, `cdc_acm ... ttyACM0`, and `rndis_host ... usb0`.
- Inside the shell, `dmesg` shows:
  1. **Kernel & machine ID:** `Linux version 6.19.0 ...` and `Machine model: Motorola Moto G Power 2026 (vegas / XT2617V)` with `panic=0` and `rdinit=/init.vegas` in `Kernel command line`.
  2. **SMP & timers:** All 8 CPUs (`CPU0..CPU7`) brought online via PSCI, `GICv3`, ARM arch timer + `mt6765-timer` (`systimer`).
  3. **Core MT6835 SoC drivers probed cleanly:**
     - Clocks: `topckgen`, `apmixedsys`, `infracfg_ao`, `pericfg_ao`, `dispsys_config` registered without `Failed to register` errors.
     - Power domains: `scpsys` (`1c001000.syscon:power-controller`) probes without timeout/ack errors.
     - Pinctrl + EINT: `mt6835-pinctrl` (`10005000.pinctrl`) probes with 4 EINT banks (`eint-w`/`eint-e`/`eint-s`/`eint-c`) and no `Failed to add EINT` warning.
  4. **SPMI + MT6377 PMIC:**
     - `spmi-mtk` (`1c804000.spmi`) registers SPMI bus.
     - `mt6377-spmi`: `MT6377 SPMI PMIC probed (SWCID=0x77)` (or non-zero chip ID).
     - `mt6377-regulator` registers `mt6377_vemc`, `mt6377_vufs`, `mt6377_vmc`, `mt6377_vmch_eint_low`, etc.
     - `mt6377-rtc` registers `rtc0`; `mtk-pmic-keys` registers `mtk-pmic-keys`.
  5. **Storage & USB:**
     - `mtk-tphy` (`11e40000.t-phy`) and `mtu3` (`11201000.usb`) bind UDC cleanly.
     - `mtk-msdc` (`11240000.mmc`) probes `mmc0` (if microSD inserted, `mmcblk0` appears).
  6. **Initramfs handoff:**
     - `=== MT6835 vegas mainline initramfs started ===`
     - `=== USB gadget bound to UDC: 11201000.usb ===`

### What a **BAD** First Boot Looks Like (and What Each Failure Means)
- **Instant reboot loop back to bootloader / red/orange state (never reaches Linux):**
  - Cause: `lk` rejected `boot_a` / `vendor_boot_a` header, AVB verification was still active on `vbmeta_a`, or `lk` choked applying stock `dtbo_a` onto our mainline DTB.
  - Action: Re-enter fastboot and check if `vbmeta_a` needs `--disable-verity --disable-verification`. If still looping before Linux, restore stock `boot_a` + `vendor_boot_a` immediately.
- **Phone stays silent / dark screen with NO USB device `1d6b:0104` after 30 seconds (and does NOT reboot because `panic=0`):**
  - Cause: Kernel panicked early (before `mtu3` USB gadget came up), hung in early clock/power-domain/SPMI init, OR `mtu3`/`t-phy` failed to probe (`Deferred probe pending` on a missing clock/PHY).
  - Note: Because `CONFIG_PANIC_TIMEOUT=0` + `panic=0` is set, a panic halts in place instead of rebooting. Hold **Power + Volume Down** (~10–12s) to force-reboot straight back to fastboot and restore stock.
- **USB enumerates (`1d6b:0104`), shell works, but `dmesg` shows errors:**
  - `Failed to add EINT, but pinctrl still can work` → `pio` IRQ or EINT bank mapping issue (`mtk_build_eint` returned error).
  - `Failed to read MT6377 chip ID` or `spmi-mtk ... timeout` → SPMI PMIF channel/clock/reg issue (`ap_swinf_no` or `spmi` clock gated).
  - `Unable to handle kernel paging request` / `Internal error: Oops` → capture the full stack trace from `dmesg` (since `CONFIG_PANIC_ON_OOPS` is disabled, non-fatal driver oopses stay readable over the USB shell!).
  - `Deferred probe pending: 11240000.mmc` → `mmc1` waiting on MT6377 `vmmc`/`vqmmc` regulators or `pericfg_ao` clocks.

---

## 7. Exact Restore Commands (Return to Stock Android)

Re-enter bootloader fastboot (hold **Power + Volume Down** until the fastboot screen appears), confirm `fastboot devices`, then restore the verified stock backups:
```bash
fastboot flash boot_a        $HOME/Documents/vegas26_backup/boot_a.img
fastboot flash vendor_boot_a $HOME/Documents/vegas26_backup/vendor_boot_a.img
fastboot reboot
```

If you had also modified `vbmeta_a` and want stock `vbmeta_a` restored verbatim:
```bash
fastboot flash vbmeta_a      $HOME/Documents/vegas26_backup/vbmeta_a.img
```
Confirm the phone boots cleanly back into stock Android.
