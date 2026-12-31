import sys,os,io,contextlib
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from decomp import *
import struct_
SEGS=[0,0xf42,0x1e79]
def load3(verbose=False):
    Ms=[]
    for ix in range(3):
        c=struct_.getcfg('reference/YT.EXE',ix);c['segs']=SEGS
        M=Module('reference/YT.EXE',ix,c)
        with contextlib.redirect_stdout(io.StringIO()) as f: M.autorun()
        if verbose: print(f.getvalue())
        Ms.append(M)
    return Ms
def linenums(M):
    """label address -> original line number, from the /E line table"""
    T=M.tab;tg=set();ips={x['ip'] for x in M.items}
    for x in M.items:
        if 'target' in x and x['kind']!='call': tg.add(x['target'])
        for t in x.get('targets',()): tg.add(t)
    num={};cur=0;seq=[];refs=set()
    for i,(a,b) in enumerate(T):
        nx=T[i+1] if i+1<len(T) else (0,0)
        if b!=cur and i:
            # forward reference entry: isolated number (or a run after ON..GOTO) and number returns to cur later
            j=i
            while j<len(T) and T[j][1]!=cur and T[j][0] in tg and j-i<20: j+=1
            if a in tg and j<len(T) and T[j][1]==cur: num[a]=b;refs.add(i);continue
            cur=b
            if b not in num.values(): num[a]=b
        seq.append((a,b))
    return num,seq,tg
def render(ix,out=None,cfgx=None):
    Ms=load3();M=Ms[ix]
    if cfgx: M.cfg.update(cfgx)
    ext={}
    for X in Ms:
        for p in X.procs: ext[(SEGS[X.ix],p)]=X.params.get(p) or {}
    # propagate types of parameters that are only forwarded to other SUBs
    for _ in range(4):
        for X in Ms:
            for x in X.items:
                if x['kind']!='call' or x['proc'] is None: continue
                v=x['args'][::-1];T=ext.get((x['seg'],x['off']),{})
                if len(v)*2!=len(T)*2 and any(isinstance(z,str) and z.endswith('()') for z in T.values()): continue
                for k,a in enumerate(v):
                    if a[0]=='param' and 6+2*k in T: ext[(SEGS[X.ix],x['proc'])].setdefault(a[1],T[6+2*k])
    M.cfg['ext']=ext
    for p in M.procs: M.params[p]=ext[(SEGS[ix],p)]
    num,seq,tg=linenums(M);M.num=num
    o=struct_.Out(M);k={}
    if o.cc:
        # labels are the event-check int3 bytes: the table entry sits on the int3 itself
        last=0
        for a,b in M.tab:
            if a in o.cc and b!=last and b not in k.values(): k[a]=b
            if a not in tg or a in k: last=b if not(a in tg and a in o.cc and 0) else last
    for a,b in num.items() if not o.cc else ():
        i=o.idx(a)
        if i is None: i=o.idx(a-1)
        if i is None: print('num?',hex(a),b);continue
        k[o.items[i]['ip']]=b
    M.num=num=k
    M.cfg['num']=num; M.cfg['labels']=set(num); ls=o.render()
    head=[x for ip,x in struct_.decls(M,o) if ip is None]
    ls=['     '+x for x in head]+ls
    ls=[y for x in ls for y in struct_.wrap(x)]
    tx='\n'.join(ls)
    for a,b in M.cfg.get('subst',()):
        assert tx.count(a)==1,(tx.count(a),a);tx=tx.replace(a,b)
    ls=tx.split('\n')
    open(out or 'work/YT.%d.BAS'%ix,'w').write('\n'.join(ls)+'\n')
    print('mod',ix,'err',M.err,'missing',o.missing,'warn',M.warn[:5]); return M,o,seq
if __name__=='__main__' and sys.argv[1:]:
    for a in sys.argv[1:]: render(int(a))
elif __name__=='__main__':
    Ms=load3(True)
    for M in Ms:
        print('mod',M.ix,'err',M.err,'w',' '.join('%04x'%x for x in M.w),'tab',len(M.tab))
        print(' arrays',{hex(k):v for k,v in M.arrays.items()}); print(' dyn',{hex(k):v for k,v in M.dyn.items()})
        print(' procs',{hex(k):(v['n'],v['arr'],M.params.get(k)) for k,v in M.procs.items()})
        print(' warn',M.warn[:4])
