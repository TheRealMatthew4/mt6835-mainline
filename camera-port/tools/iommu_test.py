import mmap, os, struct, sys
# Bring up the MM IOMMU (1e802000) with a hand-built 1MB-section table in the reserved buffer.
# Maps IOVA 0xf3300000 + n MB -> 0xc8000000 + n MB (n < 48). Page table at 0xcb000000 (16 KB).
fd=os.open("/dev/mem",os.O_RDWR|os.O_SYNC)
io=mmap.mmap(fd,0x1000,offset=0x1e802000)
def rd(o): io.seek(o); return struct.unpack("<I",io.read(4))[0]
def wr(o,v): io.seek(o); io.write(struct.pack("<I",v))
PT=0xcb000000
mode=sys.argv[1] if len(sys.argv)>1 else "show"
if mode=="show":
    print("cur:", " ".join("%03x=%08x"%(o,rd(o)) for o in range(0,0x130,4) if rd(o))); sys.exit()
stock={}
for l in open(sys.argv[2]):
    a,v=l.split(":"); o=int(a,16)-0x1e802000; v=int(v,16)
    if v and o not in (0,0x24,0x28,0x114): stock[o]=v
pt=mmap.mmap(fd,0x4000,offset=PT)
pt.seek(0); pt.write(b"\0"*0x4000)
for n in range(48):
    pt.seek(((0xf33+n))*4); pt.write(struct.pack("<I",(0xc8000000+(n<<20))|0x2))
print("before:", " ".join("%03x=%08x"%(o,rd(o)) for o in sorted(stock)[:12]))
for o in sorted(stock): wr(o,stock[o])
wr(0,PT)
wr(0x20,0x2)   # invalidate all
print("after :", " ".join("%03x=%08x"%(o,rd(o)) for o in range(0,0x130,4) if rd(o)))
l13=mmap.mmap(fd,0x1000,offset=0x1a001000)
for o in range(0x380,0x3bc,4): l13.seek(o); l13.write(struct.pack("<I",1))
