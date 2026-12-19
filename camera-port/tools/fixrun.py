import mmap,os,struct,subprocess
fd=os.open("/dev/mem",os.O_RDWR|os.O_SYNC)
def reg(base,o,v=None):
    m=mmap.mmap(fd,0x1000,offset=base); m.seek(o)
    if v is None: return struct.unpack("<I",m.read(4))[0]
    m.write(struct.pack("<I",v))
print("subcomm0 100=%x 444=%x  subcomm2 100=%x 444=%x (stock a,1,a,1)"%(reg(0x1a00d000,0x100),reg(0x1a00d000,0x444),reg(0x1a00c000,0x100),reg(0x1a00c000,0x444)))
print("camsys350..36c before:",[hex(reg(0x1a000000,o)) for o in range(0x350,0x370,4)])
for o in range(0x350,0x370,4): reg(0x1a000000,o,1)
for b in (0x1a00d000,0x1a00c000): reg(b,0x100,0xa); reg(b,0x444,1)
for o in range(0x380,0x3bc,4): reg(0x1a001000,o,1)
print(subprocess.run(["python3","/root/camsv_test.py","0x8c00","0x40000015"],capture_output=True,text=True).stdout.strip())
print("camsv2 irq01c=%x fbc a00=%x a04=%x a08=%x a0c=%x"%tuple(reg(0x1a092000,o) for o in (0x1c,0xa00,0xa04,0xa08,0xa0c)))
