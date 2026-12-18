import sys, time, ctypes as C; sys.argv=["x","390"]
import importlib.util as u; sp=u.spec_from_file_location("s","/root/vegas-gpu-stress.py"); s=u.module_from_spec(sp); sp.loader.exec_module(s)
gl=s.gl
b=s.Bench(); s.ALU_DRAWS=1; s.MEM_DRAWS=1
for mhz in (1100,1500,1750):
  s.pin(mhz*10**6); time.sleep(0.3); b.run_alu(0.1); b.run_mem(0.1)
  t=time.time(); [b.run_alu(0.1) for _ in range(5)]; ta=(time.time()-t)/5
  t=time.time(); [b.run_mem(0.1) for _ in range(5)]; tm=(time.time()-t)/5
  print(mhz,"MHz  alu512 %.1f ms  mem1024 %.1f ms"%(ta*1e3,tm*1e3),flush=True)
s.restore()
