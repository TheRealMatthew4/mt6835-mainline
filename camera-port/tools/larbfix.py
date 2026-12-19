import mmap,os,struct,subprocess
fd=os.open("/dev/mem",os.O_RDWR|os.O_SYNC)
l=mmap.mmap(fd,0x1000,offset=0x1a001000)
def w(o,v): l.seek(o); l.write(struct.pack("<I",v))
w(0x24,0x370223); w(0x40,1)
for o in range(0x200,0x230,4): w(o,0x101)
for o,v in ((0x218,0x202),(0x21c,0x606),(0x220,0x606)): w(o,v)
print(subprocess.run(["python3","/root/dmastart.py"],capture_output=True,text=True).stdout.split("\n")[0][:200])
