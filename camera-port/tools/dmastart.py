import mmap,os,struct,time
fd=os.open("/dev/mem",os.O_RDWR|os.O_SYNC)
m=mmap.mmap(fd,0x1000,offset=0x1a092000)
def rd(o): m.seek(o); return struct.unpack("<I",m.read(4))[0]
def wr(o,v): m.seek(o); m.write(struct.pack("<I",v))
def run(t,extra):
    wr(0x134,0); wr(0x20,1); time.sleep(.01); wr(0x20,4); wr(0x20,0); wr(0x18,0xffffffff)
    wr(0x38,0x01000000); wr(0x400,0x7007e); wr(0x420,0xc8000000); wr(0x424,0)
    wr(0x430,0xfef); wr(0x434,0x98f); wr(0x438,0x08070ff0)
    wr(0xa00,0x8c03); wr(0x10,0x40000015); wr(0x130,0x12001)
    for o,v in extra: wr(o,v)
    wr(0x134,1); time.sleep(.6)
    s=rd(0x16c); f=rd(0xa04)
    print("%s: TGstate=%d irq=%x FBC2=%08x [R=%d W=%d CNT=%d DROP=%d] 400=%x 2d0=%x 440=%x 444=%x"%(t,(s&0x3f00)>>8,rd(0x1c),f,f&255,(f>>8)&255,(f>>16)&511,f>>25,rd(0x400),rd(0x2d0),rd(0x440),rd(0x444)))
    return f
def moved(f): return f!=0
base=run("S0 base (8c03)",[])
if not moved(base):
    f=run("S1 400=0x7007e",[(0x400,0x7007e)])
    ex=[]
    for o,v in ((0x2d0,0xe0010),(0x440,0x00400030),(0x444,0x00200010)):
        if f: break
        ex.append((o,v)); f=run("S2 +%x=%x"%(o,v),list(ex))
    if not f:
        stock={}
        for l in open("/root/stock_camsv2.txt"):
            a,v=l.split(":"); stock[int(a,16)-0x1a092000]=int(v,16)
        d=[(o,stock[o],rd(o)) for o in sorted(stock) if o<0x1000 and rd(o)!=stock[o] and o not in (0x1c,0x16c,0x168,0x420,0x9c0,0x9c4,0x9c8,0x9cc,0x800,0x804)]
        print("S3 diffs vs stock (reg stock ours):"," ".join("%03x:%x/%x"%x for x in d))
