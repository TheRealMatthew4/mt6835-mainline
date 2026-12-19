import mmap,os,struct,time
fd=os.open("/dev/mem",os.O_RDWR|os.O_SYNC)
m=mmap.mmap(fd,0x1000,offset=0x1a092000)
def r(o): m.seek(o); return struct.unpack("<I",m.read(4))[0]
def w(o,v): m.seek(o); m.write(struct.pack("<I",v))
w(0x134,0); w(0x130,0); time.sleep(.05)
print("before: 020=%x 400=%x 010=%x"%(r(0x20),r(0x400),r(0x10)))
for en in (0x0,0x40000015):
    w(0x10,en); w(0x20,0); w(0x20,1)
    for i in range(1000):
        if r(0x20)&3==3: break
        time.sleep(.001)
    print("en=%x: after trig: 020=%x 400=%x (poll %d ms)"%(en,r(0x20),r(0x400),i))
    w(0x20,4); w(0x20,0); print("   after SW_RST: 020=%x 400=%x"%(r(0x20),r(0x400)))
