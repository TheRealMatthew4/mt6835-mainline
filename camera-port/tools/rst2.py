import mmap,os,struct,time
fd=os.open("/dev/mem",os.O_RDWR|os.O_SYNC)
m=mmap.mmap(fd,0x1000,offset=0x1a092000)
def r(o): m.seek(o); return struct.unpack("<I",m.read(4))[0]
def w(o,v): m.seek(o); m.write(struct.pack("<I",v))
w(0x134,0); w(0x130,0)
for v in (0x0,0x2,0x6,0x4,0x8,0x10,0x1,0x5,0x3,0x7,0x0):
    w(0x20,v); time.sleep(.01); print("write 020=%x -> 020=%x 400=%x"%(v,r(0x20),r(0x400)))
    if r(0x20)==0: break
