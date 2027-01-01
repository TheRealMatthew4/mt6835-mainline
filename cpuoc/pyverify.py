#!/usr/bin/env python3
"""Interpreter-heavy CPU check: repeat a deterministic mixed workload (hashing, json, regex,
sorting, big ints, dicts, closures) and compare every result with a reference computed first
on a stock-speed CPU. usage: pyverify.py <seconds> <ref_cpu> <test_cpu>"""
import hashlib, json, os, random, re, sys, time, zlib

def work(seed):
    rnd = random.Random(seed)
    data = [rnd.random() for _ in range(4000)]
    words = ["".join(rnd.choice("abcdefghij") for _ in range(rnd.randint(3, 9))) for _ in range(3000)]
    d = {}
    for w in words:
        d[w] = d.get(w, 0) + len(w)
    s = json.dumps({"d": d, "x": sorted(data)[:500]}, sort_keys=True)
    s = json.dumps(json.loads(s), sort_keys=True)
    m = len(re.findall(r"a[b-e]+j?", " ".join(words)))
    big = pow(3, 4000 + seed % 50, 10**200 + 7)
    fs = [lambda v, k=k: (v * k) ^ (v >> 3) for k in range(1, 60)]
    acc = 0
    for i in range(20000):
        acc = fs[i % 59](acc + i) & 0xFFFFFFFFFFFF
    z = zlib.compress(s.encode(), 6)
    return hashlib.sha256(s.encode() + z + str((m, big, acc)).encode()).hexdigest()

secs, ref_cpu, cpu = float(sys.argv[1]), int(sys.argv[2]), int(sys.argv[3])
os.sched_setaffinity(0, {ref_cpu})
golden = [work(k) for k in range(8)]
os.sched_setaffinity(0, {cpu})
end, n, bad = time.time() + secs, 0, 0
while time.time() < end:
    k = n % 8
    if work(k) != golden[k]:
        bad += 1
        print(f"{time.strftime('%T')} cpu{cpu} MISMATCH seed {k}", flush=True)
    n += 1
print(f"cpu{cpu} iters={n} errors={bad} -> {'FAIL' if bad else 'PASS'}", flush=True)
