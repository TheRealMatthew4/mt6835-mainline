# BusyBox in this initramfs (GPL-2.0)

`rootfs/bin/busybox` is an unmodified, statically linked aarch64 BusyBox 1.38.0
(musl) taken from Alpine Linux's `busybox-static` package, version
`1.38.0-r9`.

- sha256: `46258f90a94f73b190d5fc0ffb6ff9199a458bda13e81a43a11fc829eacb02a2`
- Upstream source: <https://busybox.net/downloads/busybox-1.38.0.tar.bz2>
- Alpine build recipe and patches (APKBUILD, config):
  <https://gitlab.alpinelinux.org/alpine/aports/-/tree/670c4c332e98ff2e88db95867c088c82161d1cf5/main/busybox>
- BusyBox is licensed under GPL-2.0-only; the licence text is in
  [`../LICENSES/GPL-2.0.txt`](../LICENSES/GPL-2.0.txt).

To rebuild the same binary from source:

```sh
git clone https://gitlab.alpinelinux.org/alpine/aports.git
git -C aports checkout 670c4c332e98ff2e88db95867c088c82161d1cf5
cd aports/main/busybox && abuild -r        # on aarch64 Alpine; builds busybox-static
```

Or build upstream directly: `make defconfig`, enable `CONFIG_STATIC`, and run
`make CROSS_COMPILE=aarch64-linux-musl- -j$(nproc)`. The result will not be
bit-identical to the Alpine binary.
