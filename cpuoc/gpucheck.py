#!/usr/bin/env python3
"""gpucheck.py <seconds>: keeps the GPU busy and compares every picture with one made at the start, at whatever clock the
phone's performance mode allows. Uses the shaders of vegas-gpu-stress.py."""
import importlib.util, sys, time
spec = importlib.util.spec_from_file_location("stress", "/root/vegas-gpu-stress.py")
g = importlib.util.module_from_spec(spec); spec.loader.exec_module(g)
b = g.Bench(); seeds = [0.17, 0.53, 0.91]
good = {s: (b.run_alu(s), b.run_mem(s)) for s in seeds}
if any((b.run_alu(s), b.run_mem(s)) != good[s] for s in seeds) or len({v for v in good.values()}) != 3:
    sys.exit("gpu: the test itself is not repeatable")
f0 = g.gpu_faults(); end = time.time() + float(sys.argv[1]); n = bad = 0; clocks = {}
while time.time() < end:
    s = seeds[n % 3]; n += 1
    if (b.run_alu(s), b.run_mem(s)) != good[s]:
        bad += 1; print("gpu: wrong picture", n, time.strftime("%H:%M:%S"), flush=True)
    if n % 5 == 0:
        c = int(g.rd(g.DEV + "/cur_freq")) // 10**6; clocks[c] = clocks.get(c, 0) + 1
faults = g.gpu_faults() - f0
print("gpu: pictures=%d wrong=%d faults=%d clocks seen=%s -> %s" % (2 * n, bad, faults, dict(sorted(clocks.items())), "PASS" if not bad and not faults else "FAIL"))
