import mmap, os, struct, time, sys
fbc=int(sys.argv[1],0); en=int(sys.argv[2],0); extra=[tuple(int(x,0) for x in a.split("=")) for a in sys.argv[3:]]
fd=os.open("/dev/mem",os.O_RDWR|os.O_SYNC)
m=mmap.mmap(fd,0x1000,offset=0x1a092000)
b=mmap.mmap(fd,0x3000000,offset=0xc8000000)
def wr(o,v): m.seek(o); m.write(struct.pack("<I",v))
def rd(o): m.seek(o); return struct.unpack("<I",m.read(4))[0]
b.seek(0); b.write(b"\xef\xbe\xad\xde"*(0x3000000//4))
wr(0x134,0); wr(0x020,1); time.sleep(.01); wr(0x020,4); wr(0x020,0); wr(0x018,0xffffffff)
wr(0x038,0x01000000); wr(0x400,0x0007007e); wr(0x420,0xc8000000)
wr(0x430,0xfef); wr(0x434,0x98f); wr(0x438,0x08070ff0)
wr(0xa00,fbc); wr(0x010,en); wr(0x130,0x12001)
for o,v in extra: wr(o,v)
wr(0x134,1); time.sleep(.3)
b.seek(0); d=b.read(0x3000000)
ch=sum(1 for i in range(0,len(d),4096) if d[i:i+4]!=b"\xef\xbe\xad\xde")
print("01c=%x a04=%x changed_pages=%d"%(rd(0x1c),rd(0xa04),ch))
