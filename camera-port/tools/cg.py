import mmap,os,struct,time
fd=os.open("/dev/mem",os.O_RDWR|os.O_SYNC)
cs=mmap.mmap(fd,0x1000,offset=0x1a000000); m=mmap.mmap(fd,0x1000,offset=0x1a092000)
def r(mm,o): mm.seek(o); return struct.unpack("<I",mm.read(4))[0]
def w(mm,o,v): mm.seek(o); mm.write(struct.pack("<I",v))
cur=r(cs,0); print("camsys 000=%x  camsv2 020=%x 400=%x"%(cur,r(m,0x20),r(m,0x400)))
for name,val in (("clear 11,12",cur&~0x1800),("set 11 only",(cur&~0x1800)|0x800),("set 12 only",(cur&~0x1800)|0x1000),("set 11,12",cur|0x1800),("clear 11,12",cur&~0x1800)):
    w(cs,0,val); time.sleep(.05); print("%-12s 000=%x -> camsv2 020=%x 400=%x 010=%x"%(name,r(cs,0),r(m,0x20),r(m,0x400),r(m,0x10)))
for o in (4,8,0xc): print("camsys %x=%x"%(o,r(cs,o)))
