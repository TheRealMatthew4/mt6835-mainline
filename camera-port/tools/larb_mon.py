import mmap,os,struct,time,subprocess
fd=os.open("/dev/mem",os.O_RDWR|os.O_SYNC)
l=mmap.mmap(fd,0x1000,offset=0x1a001000)
def rd(o): l.seek(o); return struct.unpack("<I",l.read(4))[0]
def wr(o,v): l.seek(o); l.write(struct.pack("<I",v))
R=range(0x410,0x434,4)
def snap(): return {o:rd(o) for o in R}
for o in range(0x380,0x3bc,4): wr(o,0)          # MMU off (physical)
wr(0x400,0); wr(0x404,1); wr(0x408,0xffffffff); wr(0x40c,0); wr(0x400,1)
b=snap()
print(subprocess.run(["python3","/root/camsv_test.py","0x8003","0x40000015"],capture_output=True,text=True).stdout.strip())
a=snap()
print("mon_en",hex(rd(0x400)))
for o in R: print("%03x before=%08x after=%08x"%(o,b[o],a[o]))
