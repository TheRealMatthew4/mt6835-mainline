import mmap,os,struct,subprocess,sys
fd=os.open("/dev/mem",os.O_RDWR|os.O_SYNC)
def reg(base,o,v=None):
    m=mmap.mmap(fd,0x1000,offset=base+(o&~0xfff)); o&=0xfff; m.seek(o)
    if v is None: return struct.unpack("<I",m.read(4))[0]
    m.write(struct.pack("<I",v))
SV=0x1a092000; SI=0x1a004000
def rd():
    s=reg(SV,0x16c)
    return "TG_INTER_ST=%08x state=%d FRMSIZE(0x168)=%08x irq01c=%x FBC a04=%x a08=%x a0c=%x muxERR(0x52c)=%08x"%(s,(s&0x3f00)>>8,reg(SV,0x168),reg(SV,0x1c),reg(SV,0xa04),reg(SV,0xa08),reg(SV,0xa0c),reg(SI,0x52c))
def go(*extra):
    print(subprocess.run(["python3","/root/camsv_test.py","0x8c00","0x40000015"]+list(extra),capture_output=True,text=True).stdout.strip().split("\n")[-1]); print(rd())
def done():
    s=reg(SV,0x16c); return ((s&0x3f00)>>8)==2 or reg(SV,0xa04) or reg(SV,0xa08) or reg(SV,0xa0c)
print("muxERR before:",hex(reg(SI,0x52c)),"0x410=%x 0x428=%x"%(reg(SI,0x410),reg(SI,0x428)))
print("STEP1 baseline"); go()
if not done():
    print("STEP2 0x000/0x03c=0x00042e2b"); go("0x000=0x00042e2b","0x03c=0x00042e2b")
    if not done():
        print("STEP3 cam-mux 0x410=0xe005, 0x428|=0x100"); reg(SI,0x410,0xe005); reg(SI,0x428,reg(SI,0x428)|0x100)
        go("0x000=0x00042e2b","0x03c=0x00042e2b")
print("muxERR after:",hex(reg(SI,0x52c)))
