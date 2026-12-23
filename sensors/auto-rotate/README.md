# Accelerometer & Auto-Rotation on Mainline 6.19 (`vegas`)

Auto-rotation on the Motorola Moto G Power 2026 (`vegas` / `XT2617V`) splits cleanly across the kernel device tree and userspace:

## Kernel Side (`mt6835-linux-6.19`)
- On stock Android, `spi2` (`GPIO64..67`, `11012000.spi`) is owned by the SCP sensor hub. Because mainline Linux does not run the SCP firmware, `arch/arm64/boot/dts/mediatek/mt6835-motorola-vegas.dts` muxes `GPIO64..67` to the AP SPI2 controller (`&spi2`) and declares an `imu@0` node with `compatible = "st,lsm6dso"` (`spi-max-frequency = <4000000>`).
- The upstream `st_lsm6dsx_spi` driver binds to `spi0.0` and exposes two IIO devices:
  - `lsm6dso_gyro` (`/sys/bus/iio/devices/iio:device0`)
  - `lsm6dso_accel` (`/sys/bus/iio/devices/iio:device1`)

## Userspace Side (this directory)
- `etc/modules-load.d/vegas-imu.conf` — autoloads `st_lsm6dsx_spi` at boot.
- `usr/local/sbin/vegas-rotatord` — polls `lsm6dso_accel` over IIO at `416 Hz` (or `/dev/hf_manager` on 5.15), scales raw readings to `mm/s^2`, and applies Wayland output rotation (`wlr-randr --output DSI-1 --transform ...`) when the screen is on and `/tmp/vegas-rotate-lock` is absent.
- `usr/local/bin/vegas-rotate-toggle` — Quick Settings toggle for `/tmp/vegas-rotate-lock` when `st_lsm6dsx_spi` (or `/dev/hf_manager`) is present.
- `etc/systemd/system/vegas-rotatord.service` + `vegas-rotatord.service.d/needs-sensor-hub.conf` — systemd service that starts `vegas-rotatord` whenever `/sys/bus/spi/drivers/st_lsm6dsx_spi` (or 5.15 `/dev/hf_manager`) exists.

## Install on Target Rootfs
```bash
sudo install -Dm644 etc/modules-load.d/vegas-imu.conf /etc/modules-load.d/vegas-imu.conf
sudo install -Dm644 etc/systemd/system/vegas-rotatord.service /etc/systemd/system/vegas-rotatord.service
sudo install -Dm644 etc/systemd/system/vegas-rotatord.service.d/needs-sensor-hub.conf /etc/systemd/system/vegas-rotatord.service.d/needs-sensor-hub.conf
sudo install -Dm755 usr/local/sbin/vegas-rotatord /usr/local/sbin/vegas-rotatord
sudo install -Dm755 usr/local/bin/vegas-rotate-toggle /usr/local/bin/vegas-rotate-toggle
sudo systemctl daemon-reload && sudo systemctl enable --now vegas-rotatord.service
```
