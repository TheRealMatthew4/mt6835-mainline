#!/usr/bin/python3
# rd.py ADDR [COUNT_WORDS]  (hex addr) read 32-bit registers via /dev/mem
import mmap,os,struct,sys
a=int(sys.argv[1],16); n=int(sys.argv[2]) if len(sys.argv)>2 else 4
base=a&~0xfff; off=a-base
fd=os.open("/dev/mem",os.O_RDONLY|os.O_SYNC)
m=mmap.mmap(fd,0x1000*((off+n*4+0xfff)//0x1000),mmap.MAP_SHARED,mmap.PROT_READ,offset=base)
for i in range(n):
    print("%08x: %08x"%(a+4*i,struct.unpack_from("<I",m,off+4*i)[0]))
