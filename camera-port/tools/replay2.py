import mmap,os,struct,time,sys
fd=os.open("/dev/mem",os.O_RDWR|os.O_SYNC)
m=mmap.mmap(fd,0x1000,offset=0x1a092000)
def rd(o): m.seek(o); return struct.unpack("<I",m.read(4))[0]
def wr(o,v): m.seek(o); m.write(struct.pack("<I",v))
skip={0x420,0x424,0x800,0x804,0xa04,0x9c0,0x9c4,0x9c8,0x9cc,0x134}
wr(0x134,0); wr(0x20,1); time.sleep(.01); wr(0x20,4); wr(0x20,0)
for tok in open("/root/replay.txt").read().strip().split(","):
    a=int(tok[:8],16)-0x1a092000; v=int(tok[8:],16)
    if a in skip or a==0x20: continue
    wr(a,v)
wr(0x420,0xc8000000); wr(0x134,1); time.sleep(1)
print("irq01c=%x a00=%x a04=%x a08=%x a0c=%x 134=%x"%tuple(rd(o) for o in (0x1c,0xa00,0xa04,0xa08,0xa0c,0x134)))
