import mmap,os,struct,time
fd=os.open("/dev/mem",os.O_RDWR|os.O_SYNC)
m=mmap.mmap(fd,0x1000,offset=0x1a092000)
def r(o): m.seek(o); return struct.unpack("<I",m.read(4))[0]
def w(o,v): m.seek(o); m.write(struct.pack("<I",v))
def show(t): 
    f=r(0xa04); print("%-22s 000=%x 03c=%x 020=%x 038=%x 048=%x 400=%x irq=%x FBC2=%x"%(t,r(0),r(0x3c),r(0x20),r(0x38),r(0x48),r(0x400),r(0x1c),f))
w(0x134,1); w(0x10,0x40000015); w(0x30,0x8005); w(0xa00,0x8c03); w(0x420,0xc8000000)
time.sleep(.3); show("running")
for v in (0x01000000,0x03000000,0x00000001,0x80000000,0x01000001):
    w(0x38,v); time.sleep(.2); show("38=%x"%v)
    if r(0x20)==0 or r(0xa04): break
