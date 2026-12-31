"""hunk.py EXE idx NEW [ctx] [only-ip...]: show normalized hunks with statements"""
import sys,io,contextlib
from struct_ import *
import cmpx
exe,ix,new=sys.argv[1],int(sys.argv[2]),sys.argv[3];ctx=int(sys.argv[4]) if len(sys.argv)>4 else 3
only=[int(x,16) for x in sys.argv[5:]]
N=Module(new,ix,{})
if 'YT.EXE' in exe:
    import ytp
    M=ytp.load3()[ix]
else:
    M=Module(exe,ix,getcfg(exe,ix))
    with contextlib.redirect_stdout(io.StringIO()): M.autorun()
sa,sb=cmpx.seqs(exe,ix),cmpx.seqs(new,ix)
s,h=cmpx.score(sa,sb);print('score',s,len(h))
La={x[0]:x for x in M.L};Lb={x[0]:x for x in N.L}
def d(m,x):
    p,l,t,o=x;c=''
    for q in re.findall(r'\b([0-9a-f]{4,5})h',t):
        v=int(q,16)
        if m.isconst(v):
            n,a=struct.unpack('<HH',m.const(v,4)); c=repr(m.const(a,min(n,20))) if a==v+4 else m.const(v,4).hex()
    return ('%04x %s %s %s'%(p,t,o.hex() if o else '',c))[:58]
for ip,o,a,b in h:
    if only and ip not in only: continue
    i1,i2,j1,j2=o[1:]
    lo,hi=sa[max(0,i1-ctx)][1],sa[min(len(sa)-1,i2+ctx)][1]
    print('=== ref %04x new %04x'%(ip,sb[min(j1,len(sb)-1)][1]))
    st=[x for x in M.items if x['ip']<=hi]
    k=max([q for q,x in enumerate(st) if x['ip']<=lo] or [0])
    for x in st[max(0,k-1):]: print('   #%04x %s'%(x['ip'],x['text'][:150]))
    n=max(i2-i1,j2-j1)
    for q in range(-ctx,n+ctx):
        def g(m,L,sq,k1,k2):
            k=k1+q if q<0 else (k1+q if k1+q<k2 else (k2+q-n if q>=n else None))
            return '' if k is None or not 0<=k<len(sq) else d(m,L[sq[k][1]])
        print('%s %-58s| %s'%(' ' if q<0 or q>=n else '*',g(M,La,sa,i1,i2),g(N,Lb,sb,j1,j2)))
