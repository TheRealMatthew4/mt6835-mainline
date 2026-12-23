# MCUPM firmware (not included)

`NOTES.md`, `fw.dis` and `xref.py` analyse the MediaTek MCUPM firmware
("tinysys-mcupm-RV33_A", a RISC-V payload, 125652 bytes, loaded at address 0).
The firmware itself belongs to MediaTek / Motorola and is not distributed here.

To reproduce the analysis, dump it from your own phone's stock firmware:

1. Read the `mcupm_a` partition of your device (rooted Android:
   `dd if=/dev/block/by-name/mcupm_a of=mcupm_a.img`, or from your own stock
   firmware package).
2. The RISC-V payload starts at offset `0x200` of the image. Cut out 125652
   bytes: `dd if=mcupm_a.img of=fw.bin bs=1 skip=512 count=125652`.
3. Save it as `mcupm-re/fw.bin`. The `.gitignore` here keeps it out of commits.

`fw.dis` was produced from that payload and uses the same load address (0).
