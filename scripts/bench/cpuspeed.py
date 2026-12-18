import time, os, sys
# single-thread integer loop timing on a given CPU (relative speed measure)
cpu = int(sys.argv[1]); os.sched_setaffinity(0, {cpu})
t = time.perf_counter(); x = 0
for i in range(3_000_000): x += i ^ (i >> 3)
print("cpu%d: %.0f ms" % (cpu, (time.perf_counter() - t) * 1000))
