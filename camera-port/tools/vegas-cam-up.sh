#!/bin/sh
set -e
L=/usr/local/lib/vegas-cam
CAM="${1:-rear}"

grep -q "^aw37004_regulator " /proc/modules || insmod $L/aw37004-regulator.ko
grep -q "^vegas_cam_power " /proc/modules   || insmod $L/vegas-cam-power.ko
grep -q "^vegas_seninf " /proc/modules      || insmod $L/vegas-seninf.ko
modprobe mtk-cmdq-mailbox 2>/dev/null || true
modprobe mtk-cmdq-helper 2>/dev/null || true
grep -q "^vegas_cmdq_test " /proc/modules   || insmod $L/vegas-cmdq-test.ko
modprobe videodev 2>/dev/null || true
grep -q "^v4l2loopback " /proc/modules      || insmod $L/v4l2loopback.ko video_nr=10 card_label="Phone camera" exclusive_caps=1

echo 1 > /sys/devices/platform/camera-power/camsys_on

if [ "$CAM" = "front" ] || [ "$CAM" = "1" ]; then
    echo 0 > /sys/devices/platform/camera-power/cam0_power
    echo 0 > /sys/devices/platform/camera-power/cam2_power
    echo 1 > /sys/devices/platform/camera-power/cam1_power
    sleep 0.1
    /usr/local/bin/s5kkds.py init
    /usr/local/bin/s5kkds.py stop
    echo "setup 0 4 0 0x2b 3280 2460 2 2 10 586000000" > /sys/kernel/debug/vegas-seninf/cmd || true
    /usr/local/bin/s5kkds.py start
    echo "front" > /run/vegas-cam-active
    exec /usr/local/bin/vegas-cam-stream /dev/video10 grbg
elif [ "$CAM" = "wide" ] || [ "$CAM" = "2" ]; then
    echo 0 > /sys/devices/platform/camera-power/cam0_power
    echo 0 > /sys/devices/platform/camera-power/cam1_power
    echo 1 > /sys/devices/platform/camera-power/cam2_power
    sleep 0.1
    /usr/local/bin/ov08d.py init
    /usr/local/bin/ov08d.py stop
    echo "setup 1 2 0 0x2b 3264 2448 2 2 10 288000000" > /sys/kernel/debug/vegas-seninf/cmd || true
    /usr/local/bin/ov08d.py start
    echo "wide" > /run/vegas-cam-active
    exec /usr/local/bin/vegas-cam-stream /dev/video10 rggb
else
    echo 0 > /sys/devices/platform/camera-power/cam1_power
    echo 0 > /sys/devices/platform/camera-power/cam2_power
    echo 1 > /sys/devices/platform/camera-power/cam0_power
    sleep 0.1
    /usr/local/bin/ov50d.py init
    /usr/local/bin/ov50d.py stop
    echo "setup 2 4 0 0x2b 4096 3072 2 2 10 760800000" > /sys/kernel/debug/vegas-seninf/cmd || true
    /usr/local/bin/ov50d.py start
    echo "rear" > /run/vegas-cam-active
    exec /usr/local/bin/vegas-cam-stream /dev/video10 ov50d
fi
