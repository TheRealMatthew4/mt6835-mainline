import mmap,os,struct
fd=os.open("/dev/mem",os.O_RDWR|os.O_SYNC)
for name,base,off,n in (("seninf",0x1a004000,0,0xa00),("camsys",0x1a000000,0,0x400),("camsv",0x1a090000,0x2000,0x1000)):
    m=mmap.mmap(fd,0x10000,offset=base)
    out=open("/root/mine_%s.txt"%name,"w")
    for o in range(off,off+n,4):
        m.seek(o); out.write("%08x: %08x\n"%(base+o,struct.unpack("<I",m.read(4))[0]))
