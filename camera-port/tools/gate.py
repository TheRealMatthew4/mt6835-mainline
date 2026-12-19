import mmap,os,struct,time
fd=os.open("/dev/mem",os.O_RDWR|os.O_SYNC)
cs=mmap.mmap(fd,0x1000,offset=0x1a000000)
m=mmap.mmap(fd,0x1000,offset=0x1a092000)
def r(mm,o): mm.seek(o); return struct.unpack("<I",mm.read(4))[0]
def w(mm,o,v): mm.seek(o); mm.write(struct.pack("<I",v))
def run(t,extra):
    w(m,0x134,0); w(m,0x20,1); time.sleep(.01); w(m,0x20,4); w(m,0x20,0); w(m,0x18,0xffffffff)
    w(m,0x38,0x01000000); w(m,0x400,0x7007e); w(m,0x420,0xc8000000); w(m,0x424,0)
    w(m,0x430,0xfef); w(m,0x434,0x98f); w(m,0x438,0x08070ff0)
    w(m,0xa00,0x8c03); w(m,0x10,0x40000015); w(m,0x130,0x12001)
    for o,v in extra: w(m,o,v)
    w(m,0x134,1); time.sleep(.6)
    s=r(m,0x16c); f=r(m,0xa04)
    print("%s: 000=%x 03c=%x 048=%x 018=%x | TGstate=%d irq=%x FBC2=%08x [R=%d W=%d CNT=%d DROP=%d]"%(t,r(m,0),r(m,0x3c),r(m,0x48),r(m,0x18),(s&0x3f00)>>8,r(m,0x1c),f,f&255,(f>>8)&255,(f>>16)&511,f>>25))
    return f
print("camsys 0x000 before=%x"%r(cs,0)); w(cs,0,r(cs,0)|0x1800); print("camsys 0x000 after=%x (stock 37fa3a)"%r(cs,0))
w(m,0,0x42e2b); w(m,0x3c,0x42e2b); print("direct write readback: 000=%x 03c=%x"%(r(m,0),r(m,0x3c)))
ex=[(0,0x42e2b),(0x3c,0x42e2b)]
f=run("S1",ex)
if r(m,0)!=0x42e2b or r(m,0x3c)!=0x42e2b: print("0x000/0x03c writes DO NOT stick after gate")
if not f:
    ex.append((0x48,2)); f=run("S2 +048=2",ex)
if not f:
    ex.append((0x18,0x31871)); f=run("S3 +018=31871",ex)
