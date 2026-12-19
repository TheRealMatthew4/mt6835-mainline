import mmap,os,struct,subprocess,sys
fd=os.open("/dev/mem",os.O_RDWR|os.O_SYNC)
l=mmap.mmap(fd,0x1000,offset=0x1a001000)
for o in range(0x380,0x3bc,4): l.seek(o); l.write(struct.pack("<I",0))
src=open("/root/dmastart.py").read().split("base=run(")[0]
exec(src)
b=mmap.mmap(fd,0x3000000,offset=0xc8000000); b.seek(0); b.write(b"\xef\xbe\xad\xde"*(0x3000000//4))
f=run("bypass grab",[(0x138,0x0cc00000),(0x13c,0x09900000)])
print("   irq bit11=%d err bits(4,5,16,17)=%s"%((rd(0x1c)>>11)&1,[(rd(0x1c)>>i)&1 for i in (4,5,16,17)]))
b.seek(0); d=b.read(0x3000000)
ch=[i for i in range(0,len(d),4096) if d[i:i+4]!=b"\xef\xbe\xad\xde"]
print("   pages changed:",len(ch), hex(0xc8000000+ch[0]) if ch else "")
