#!/usr/bin/python3
# usage: camid.py [cam0|cam1|cam2|all]  -- power the sensor, read its chip id over i2c-dev, power off
import fcntl, os, sys, time
I2C_SLAVE_FORCE = 0x0706
P = "/sys/devices/platform/camera-power/"
CAMS = {
  0: dict(bus=6, name="rear main OV50D", addrs=[0x10, 0x22, 0x36, 0x23], ids=[(0x300a, 16, 3, 0x565044), (0x300a, 16, 3, 0x565045)]),
  1: dict(bus=9, name="front S5K3P9",   addrs=[0x10], ids=[(0x0000, 16, 2, 0x3109)]),
  2: dict(bus=8, name="rear wide OV08D", addrs=[0x10], ids=[("ov08d", 8, 2, 0x0847)]),
}
def rd(fd, reg, regbits, n):
    if regbits == 16:
        os.write(fd, bytes([reg >> 8, reg & 255]))
    else:
        os.write(fd, bytes([reg & 255]))
    return int.from_bytes(os.read(fd, n), "big")
def wr8(fd, reg, val):
    os.write(fd, bytes([reg, val]))
def probe(i):
    c = CAMS[i]
    open(P + "cam%d_power" % i, "w").write("1")
    time.sleep(0.05)
    try:
        for a in c["addrs"]:
            fd = os.open("/dev/i2c-%d" % c["bus"], os.O_RDWR)
            fcntl.ioctl(fd, I2C_SLAVE_FORCE, a)
            try:
                for reg, bits, n, want in c["ids"]:
                    if reg == "ov08d":
                        wr8(fd, 0xfd, 0)
                        v = rd(fd, 0x01, 8, 2)
                    else:
                        v = rd(fd, reg, bits, n)
                    print("cam%d %s addr 0x%02x: id 0x%x (want 0x%x)%s" % (i, c["name"], a, v, want, "  <== MATCH" if v == want else ""))
            except OSError as e:
                print("cam%d addr 0x%02x: %s" % (i, a, e))
            os.close(fd)
    finally:
        open(P + "cam%d_power" % i, "w").write("0")
which = sys.argv[1] if len(sys.argv) > 1 else "all"
for i in ([0, 1, 2] if which == "all" else [int(which[3:])]):
    probe(i)
