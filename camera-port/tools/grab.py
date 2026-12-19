import sys
sys.argv=["x"]
src=open("/root/dmastart.py").read().split("base=run(")[0]
exec(src)
import time
for t,ex in (("grab 3264x2448",[(0x138,0x0cc00000),(0x13c,0x09900000)]),
             ("grab 3264x2449",[(0x138,0x0cc00000),(0x13c,0x09910000)])):
    f=run(t,ex)
    print("   irq bit11(HW_PASS1_DON)=%d  138=%x 13c=%x"%((rd(0x1c)>>11)&1,rd(0x138),rd(0x13c)))
    if f: break
