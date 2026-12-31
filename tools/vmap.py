"""variable address gaps ref module: vmap.py EXE idx"""
import sys,io,contextlib
from struct_ import *
M=Module(sys.argv[1],int(sys.argv[2]),getcfg(sys.argv[1],int(sys.argv[2])))
with contextlib.redirect_stdout(io.StringIO()): M.autorun(); o=Out(M); o.render()
E={}
for b,(nm,t,d) in M.arrays.items():
    n=SZ[t]
    for x in d:n*=x
    E[b]=(nm+str(d),n)
for b,(nm,t,d) in M.dyn.items(): E[b]=(nm+'dyn%d'%d,8+2*d)
for a,ts in M.types.items():
    for t in ts:
        if a not in E: E[a]=(M.name_(a,t),SZ[t])
        elif E[a][1]!=SZ[t]: print('clash %x'%a,E[a],t)
a=0x1856 if not M.w[8] else 0x1850
for b in sorted(E):
    if b!=a: print('gap %04x-%04x (%d) before %s'%(a,b,b-a,E[b][0]))
    a=b+E[b][1]
print('end %04x cn/ft %04x %04x'%(a,M.w[3],M.w[2]))
