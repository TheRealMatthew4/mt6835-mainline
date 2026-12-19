import mmap,os,struct,subprocess,ctypes,time
fd=os.open("/dev/mem",os.O_RDWR|os.O_SYNC)
def reg(base,o,v=None):
    m=mmap.mmap(fd,0x1000,offset=base); m.seek(o)
    if v is None: return struct.unpack("<I",m.read(4))[0]
    m.write(struct.pack("<I",v))
SV=0x1a092000
def st():
    s=reg(SV,0x16c); return "TGstate=%d FRMSIZE=%08x irq=%x FBC1(a00)=%08x FBC2(a04)=%08x [RCNT=%d WCNT=%d FBC_CNT=%d DROP=%d] a08=%x a0c=%x 400=%x 418=%x"%((s&0x3f00)>>8,reg(SV,0x168),reg(SV,0x1c),reg(SV,0xa00),reg(SV,0xa04),reg(SV,0xa04)&255,(reg(SV,0xa04)>>8)&255,(reg(SV,0xa04)>>16)&511,reg(SV,0xa04)>>25,reg(SV,0xa08),reg(SV,0xa0c),reg(SV,0x400),reg(SV,0x418))
def run(fbc,*extra):
    subprocess.run(["python3","/root/camsv_test.py",fbc,"0x40000015"]+list(extra),capture_output=True,text=True); return st()
print("S1 IMGO geom 430/434/438/400/420:",[hex(reg(SV,o)) for o in (0x430,0x434,0x438,0x400,0x420)],"(stock PD stream 4d7/2f7/080704d8; ours raw10 3264 stride fef)")
for f in ("0x8c00","0x8003","0x8c03"): print("S1 FBC",f,run(f))
# step 2: low physical page (<2GB), larb13 bypass
buf=mmap.mmap(-1,32<<20,flags=mmap.MAP_PRIVATE|mmap.MAP_ANONYMOUS|mmap.MAP_POPULATE)
addr=ctypes.addressof(ctypes.c_char.from_buffer(buf)); libc=ctypes.CDLL("libc.so.6"); libc.mlock(ctypes.c_void_p(addr),32<<20)
pm=open("/proc/self/pagemap","rb"); phys=None
for i in range(0,(32<<20)//4096):
    pm.seek(((addr>>12)+i)*8); e=struct.unpack("<Q",pm.read(8))[0]
    if e>>63 and (e&((1<<55)-1))*4096<0x80000000: phys=(e&((1<<55)-1))*4096; off=i*4096; break
print("S2 low page phys:",hex(phys) if phys else None)
if phys:
    for o in range(0x380,0x3bc,4): reg(0x1a001000,o,0)
    buf[off:off+4096]=b"\xef\xbe\xad\xde"*1024
    print("S2 bypass,low phys",run("0x8003","0x420=%#x"%phys,"0x424=0"))
    print("S2 data landed:",buf[off:off+4096]!=b"\xef\xbe\xad\xde"*1024)
    for o in range(0x380,0x3bc,4): reg(0x1a001000,o,1)
print("S3 iommu(1e802000) 0x0=%x 0x24=%x 0x28=%x 0x114=%x 0x110=%x (fault regs; banks not touched: unsafe)"%tuple(reg(0x1e802000,o) for o in (0,0x24,0x28,0x114,0x110)))
