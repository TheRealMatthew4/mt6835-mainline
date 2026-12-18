#!/bin/bash
# Build boot_a-only mainline v6.19 image for Motorola Moto G Power 2026 (vegas / MT6835)
# Leaves stock vendor_boot_a, dtbo_a, init_boot_a, vbmeta_a, lk_a 100% untouched.
set -euo pipefail
# Kernel release is pinned to 6.19.0-dirty (LOCALVERSION_AUTO off): out-of-tree modules and
# vegas-* services are keyed to that name, so git commits must not change it.

BASE=$HOME/mt6835-mainline
K="$BASE/linux"
O="$BASE/build-v619"

chmod +x "$BASE/initramfs/init.vegas"
cp "$BASE/dts/mediatek/mt6835.dtsi" "$K/arch/arm64/boot/dts/mediatek/mt6835.dtsi"
cp "$BASE/dts/mediatek/mt6835-motorola-vegas.dts" "$K/arch/arm64/boot/dts/mediatek/mt6835-motorola-vegas.dts"

"$K/scripts/config" --file "$O/.config" --keep-case \
  --set-str INITRAMFS_SOURCE "$BASE/initramfs/initramfs.list" \
  --set-str CMDLINE "rdinit=/init.vegas console=ttyGS0 console=tty0 clk_ignore_unused pd_ignore_unused panic=0 loglevel=7 ignore_loglevel fbcon=font:TER16x32 ramoops.mem_address=0x48090000 ramoops.mem_size=0xe0000 ramoops.pmsg_size=0x10000 ramoops.console_size=0x40000" \
  --disable CMDLINE_FROM_BOOTLOADER \
  --disable LOCALVERSION_AUTO \
  --enable CMDLINE_FORCE \
  --enable FONTS \
  --enable FONT_TER16x32 \
  --enable BLK_DEV_INITRD \
  --enable RD_GZIP

make -C "$K" O="$O" ARCH=arm64 LLVM=1 LOCALVERSION=-dirty olddefconfig

for opt in CMDLINE_FORCE FONT_TER16x32 PSTORE_RAM PSTORE_CONSOLE DRM_SIMPLEDRM USB_MTU3 FRAMEBUFFER_CONSOLE; do
  grep -q "^CONFIG_${opt}=y" "$O/.config" || { echo "ABORT: CONFIG_${opt}=y missing!"; exit 1; }
done

make -C "$K" O="$O" ARCH=arm64 LLVM=1 LOCALVERSION=-dirty -j"$(nproc)" mediatek/mt6835-motorola-vegas.dtb
cp "$O/arch/arm64/boot/dts/mediatek/mt6835-motorola-vegas.dtb" "$BASE/build/mt6835-motorola-vegas.dtb"

rm -f "$O/arch/arm64/kernel/vegas_builtin_dtb.o"
make -C "$K" O="$O" ARCH=arm64 LLVM=1 LOCALVERSION=-dirty -j"$(nproc)" Image Image.gz

cp "$O/arch/arm64/boot/Image" "$BASE/build/Image-v6.19-mt6835"
cp "$O/arch/arm64/boot/Image.gz" "$BASE/build/Image.gz-v6.19-mt6835"

mkbootimg --header_version 4 \
  --kernel "$BASE/build/Image.gz-v6.19-mt6835" \
  -o "$BASE/build/boot-mainline-v6.19-vegas.img"

sha256sum "$BASE/build/boot-mainline-v6.19-vegas.img" "$BASE/build/mt6835-motorola-vegas.dtb" \
  > "$BASE/build/boot-mainline-v6.19-vegas.img.sha256"

echo "BUILD_OK"
cat "$BASE/build/boot-mainline-v6.19-vegas.img.sha256"
