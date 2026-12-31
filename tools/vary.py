"""vary.py EXE OPTS OBJS|- PADIDX PREVIDX [lo hi] [n]: find structure toggles (code-neutral) that change pad delta to the reference value"""
import sys,os,io,contextlib,itertools,shutil,json
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from concurrent.futures import ProcessPoolExecutor
import multiprocessing as mp
import struct_,cmpx,pads,names
def run(a):
    exe,opts,objs,cfg,tag,js=a;nm=os.path.basename(exe)[:-4];out=os.path.join(os.environ['QBTMP'],'v%d.BAS'%os.getpid())
    try:
        with contextlib.redirect_stdout(io.StringIO()):
            struct_.main(exe,0,out,cfg)
            S=names.Solver(opts,exe,[(nm,out)],objs,js); e=S.build()
        s,h=cmpx.score(cmpx.seqs(exe,0),cmpx.seqs(e,0)); p=[x[2] for x in pads.pads(e,0)]
        shutil.rmtree(os.path.dirname(e),ignore_errors=True)
        return tag,s,p
    except Exception as x: return tag,-9999,str(x)[:200]
def main():
    exe,opts,objs=sys.argv[1:4];opts='' if opts=='-' else opts;objs=[] if objs=='-' else [objs]
    i,j=int(sys.argv[4]),int(sys.argv[5]);nm=os.path.basename(exe)[:-4];js='work/names/%s.json'%nm
    base=struct_.getcfg(exe,0);M=struct_.Module(exe,0,dict(base))
    with contextlib.redirect_stdout(io.StringIO()): M.autorun()
    lo,hi=(int(sys.argv[6],16),int(sys.argv[7],16)) if len(sys.argv)>7 else (0,0xffff)
    n=int(sys.argv[8]) if len(sys.argv)>8 else 2
    T=[('gotos',x['ip']) for x in M.items if x['kind']=='if' and x['cond'][0]!='nt']
    T+=[('nowhile',x['ip']) for x in M.items if x['kind']=='if']
    T+=[('noloop',x['target']) for x in M.items if x['kind']=='jif']
    T+=[('noelse',x['ip']) for x in M.items if x['kind']=='goto']
    T+=[('labels',x['ip']) for x in M.items]+[('xlab',x['ip']) for x in M.items]+[('alab',x) for x in {y.get('target') for y in M.items if y.get('target')}]
    T=[t for t in T if lo<=t[1]<=hi]
    P=[x[2] for x in pads.pads(exe,0)];want=(P[i]-P[j])%256
    def mk(t):
        c=dict(base)
        for k,ip in t: c[k]=set(c.get(k,()))^{ip}
        return c
    with ProcessPoolExecutor(14,mp_context=mp.get_context('fork')) as ex:
        r0=run((exe,opts,objs,base,(),js));print('want %02x have %02x'%(want,(r0[2][i]-r0[2][j])%256))
        ok=[]
        for tag,s,p in ex.map(run,[(exe,opts,objs,mk((t,)),(t,),js) for t in T]):
            if s==0:
                d=(p[i]-p[j])%256; ok.append(tag[0])
                if p!=r0[2] or d==want: print('%s %x'%tag[0],'delta %02x (%+d)'%(d,(d-want+128)%256-128),'other diffs',sum((a-b)%256!=(c-d_)%256 for a,b,c,d_ in zip(p[1:],p,P[1:],P)),'<<<' if d==want else '')
        if n>1:
            ok=[t for t in ok if t[0]!='labels'][:60]
            for tag,s,p in ex.map(run,[(exe,opts,objs,mk(t),t,js) for t in itertools.combinations(ok,2)]):
                if s==0 and (p[i]-p[j])%256==want: print('PAIR',[(a,hex(b)) for a,b in tag],'other diffs',sum((a-b)%256!=(c-d_)%256 for a,b,c,d_ in zip(p[1:],p,P[1:],P)))
main()
