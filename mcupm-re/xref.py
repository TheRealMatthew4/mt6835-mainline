import re,sys
lines=open("fw.dis").read().splitlines()
ins=[]
for l in lines:
    m=re.match(r"\s*([0-9a-f]+):\s+(?:[0-9a-f]{4} ?)+\s+(\S+)\s*(.*)",l)
    if m: ins.append((int(m.group(1),16),m.group(2),m.group(3)))
def num(x): return int(x,16) if "0x" in x else int(x)
reg={}
refs={}
for a,op,arg in ins:
    p=[x.strip() for x in arg.split(",")]
    try:
        if op in("lui","c.lui") : reg[p[0]]=(num(p[1])<<12)&0xffffffff
        elif op=="auipc": reg[p[0]]=(a+(num(p[1])<<12))&0xffffffff
        elif op in("addi","c.addi") and len(p)==3 and p[1] in reg:
            v=(reg[p[1]]+num(p[2]))&0xffffffff; refs.setdefault(v,[]).append(a); reg[p[0]]=v
        elif op in ("lw","sw","lbu","lb","sb","lh","lhu","sh") :
            m=re.match(r"(-?\w+)\((\w+)\)",p[1])
            if m and m.group(2) in reg: refs.setdefault((reg[m.group(2)]+num(m.group(1)))&0xffffffff,[]).append(a)
        elif op in ("jal","c.j","j","jalr","c.jr","ret","c.jal"): reg={}
    except Exception: pass
import pickle; pickle.dump((ins,refs),open("xref.pkl","wb"))
for t in sys.argv[1:]:
    t=int(t,16); print(hex(t),[hex(x) for x in refs.get(t,[])])
