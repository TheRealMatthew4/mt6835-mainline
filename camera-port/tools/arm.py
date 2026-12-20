import mmap,os,struct,time,subprocess
fd=os.open("/dev/mem",os.O_RDWR|os.O_SYNC)
m=mmap.mmap(fd,0x1000,offset=0x1a092000)
def rd(o): m.seek(o); return struct.unpack("<I",m.read(4))[0]
def wr(o,v): m.seek(o); m.write(struct.pack("<I",v))
def st(t):
    s=rd(0x16c); f=rd(0xa04)
    print("%s: TGstate=%d irq=%x FBC1=%08x FBC2=%08x [R=%d W=%d CNT=%d DROP=%d] 130=%x 134=%x"%(t,(s&0x3f00)>>8,rd(0x1c),rd(0xa00),f,f&255,(f>>8)&255,(f>>16)&511,f>>25,rd(0x130),rd(0x134)))
print("S1 regs now: MODULE_EN(010)=%x 014=%x 018=%x 400=%x 418=%x 420=%x 424=%x IMGO_FBC(a00)=%x"%tuple(rd(o) for o in (0x10,0x14,0x18,0x400,0x418,0x420,0x424,0xa00)))
st("S1")
stock={}
for l in open("/root/stock_camsv2.txt"):
    a,v=l.split(":"); o=int(a,16)-0x1a092000; stock[o]=int(v,16)
skip={0x1c,0x20,0x16c,0x168,0xa04,0x134,0x420,0x424}
wr(0x134,0); wr(0x20,1); time.sleep(.01); wr(0x20,4); wr(0x20,0)
for o in sorted(stock):          # stock order: low to high, config first
    if o in skip or o>=0x1000: continue
    if o<0x400 or 0x400<=o<0x500 or o>=0x800: wr(o,stock[o])
wr(0x420,0xc8000000); wr(0x424,0)
for o in (0xa00,0x010): wr(o,stock[o])      # FBC then module/DMA enable
wr(0x134,1); time.sleep(.5); st("S2 stock-order arm")
wr(0x010,rd(0x10)|0x1); wr(0xa00,0x8c03); time.sleep(.5); st("S2b +FBC_NUM=3")
print("post-arm regs: "+" ".join("%03x=%x"%(o,rd(o)) for o in (0x0,0x3c,0x20,0x30,0x38,0x48,0x400,0x14,0x58,0x5c)))
print("stock        : 000=42e2b 03c=42e2b 020=0 030=8005 038=1000000 048=2 400=7007e 014=1 058=0 05c=0")
