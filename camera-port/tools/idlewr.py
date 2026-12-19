import mmap,os,struct,time
fd=os.open("/dev/mem",os.O_RDWR|os.O_SYNC)
m=mmap.mmap(fd,0x1000,offset=0x1a092000)
def r(o): m.seek(o); return struct.unpack("<I",m.read(4))[0]
def w(o,v): m.seek(o); m.write(struct.pack("<I",v))
w(0x134,0); time.sleep(.05); w(0x10,0); w(0x130,0); time.sleep(.05)
print("idle: 010=%x 134=%x"%(r(0x10),r(0x134)))
w(0x0,0x42e2b); w(0x3c,0x42e2b); w(0x48,2)
a=(r(0),r(0x3c),r(0x48)); print("after write (idle): 000=%x 03c=%x 048=%x"%a)
stick=a==(0x42e2b,0x42e2b,2); print("stick:",stick)
if stick:
    w(0x20,1); time.sleep(.01); w(0x20,4); w(0x20,0)
    w(0x420,0xc8000000); w(0x424,0); w(0x430,0xfef); w(0x434,0x98f); w(0x438,0x08070ff0)
    w(0xa00,0x8c03); w(0x10,0x40000015); w(0x130,0x12001); w(0x134,1); time.sleep(.6)
    s=r(0x16c); f=r(0xa04)
    print("armed: TGstate=%d irq=%x FBC2=%08x [R=%d W=%d CNT=%d DROP=%d]"%((s&0x3f00)>>8,r(0x1c),f,f&255,(f>>8)&255,(f>>16)&511,f>>25))
w(0x18,0x800fffff); print("018=%x"%r(0x18))
