"""Hill-climb GOTO/block and loop/label choices for one module. auto.py EXE OPTS"""
import sys,os,json,io,contextlib,itertools,shutil
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from concurrent.futures import ProcessPoolExecutor
import struct_,cmpx,copy
def ev(a):
    exe,opts,cfg,tag=a
    out=os.path.join(os.environ['QBTMP'],'a%d.BAS'%os.getpid())
    nm=os.path.basename(exe)[:-4]
    try:
        with contextlib.redirect_stdout(io.StringIO()):
            struct_.main(exe,0,out,cfg)
            e,o=cmpx.build(opts,[(nm,out)],'OUT')
        s,h=cmpx.score(cmpx.seqs(exe,0),cmpx.seqs(e,0))
        shutil.rmtree(os.path.dirname(e),ignore_errors=True)
    except Exception as x: return -99999,str(x)[:100],tag
    return s,h,tag
def main(exe,opts):
    base=struct_.getcfg(exe,0)
    nm=os.path.basename(exe)[:-4]
    J=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','work','auto',nm+'.0.json')
    M=struct_.Module(exe,0,dict(base))
    with contextlib.redirect_stdout(io.StringIO()): M.autorun()
    ifs=[x['ip'] for x in M.items if x['kind']=='if' and x['cond'][0]!='nt']
    loops=[M.items and x['target'] for x in M.items if x['kind']=='jif']
    st={'gotos':set(base.get('gotos',())),'noloop':set(base.get('noloop',())),'keep':set(base.get('keep',())),'labels':set(base.get('labels',())),'nowhile':set(base.get('nowhile',()))}
    sts=[x['ip'] for x in M.items]
    asg=[x['ip'] for x in M.items if x['text'].split('=')[0].endswith('%') or x.get('lhs',('',))[0]=='arr']
    def mk(t):
        c=dict(base)
        for k in st: c[k]=set(st[k])
        for k,ip in t: c[k]^={ip}
        return c
    with ProcessPoolExecutor(14,mp_context=__import__('multiprocessing').get_context('fork')) as ex:
        cur,h,_=ev((exe,opts,mk(()),()))
        print('start',cur, h if isinstance(h,str) else len(h))
        tried=set();skip=0
        while h and not isinstance(h,str):
            if skip>=len(h): break
            ip=h[skip][0]
            pi=[('gotos',x) for x in ifs if x<=ip+2][-7:]+[('noloop',x) for x in loops if x<=ip+2][-2:]+[('nowhile',x) for x in ifs if x<=ip+2][-4:]+[('keep',x) for x in asg if x<=ip+2][-3:]+[('labels',x) for x in sts if x<=ip+2][-6:]+[('labels',x) for x in sts if x>ip+2][:2]
            T=[(x,) for x in pi]+[y for y in itertools.combinations(pi[-13:],2)]
            best=None
            for s,hh,t in ex.map(ev,[(exe,opts,mk(t),t) for t in T]):
                if s>cur and (best is None or s>best[0]) : best=(s,hh,t)
            if best is None: print('stuck at %04x'%ip,h[skip][2:]);skip+=1;continue
            cur,h,t=best;skip=0
            for k,x in t: st[k]^={x}
            print('->',cur,len(h),[(k,hex(x)) for k,x in t],flush=True)
            json.dump({k:sorted(v) for k,v in st.items()},open(J,'w'))
    print('final',cur)
if __name__=='__main__': main(sys.argv[1],sys.argv[2] if len(sys.argv)>2 else '')
