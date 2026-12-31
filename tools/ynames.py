"""string-pad solver for the three-module YT.EXE: ynames.py ix [src]"""
import sys,os,shutil,tempfile,json
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import names,fast,pads,qbc,ycmp
REF='reference/YT.EXE';MN=list(ycmp.OPT)
OD='work/objs'
def text(p): return open(p,encoding='utf-8').read()
def put(d,n,src): open(os.path.join(d,n+'.BAS'),'wb').write(src.replace('\r\n','\n').replace('\n','\r\n').encode('cp437'))
def objs(srcs):
    os.makedirs(OD,exist_ok=True)
    for n,s in zip(MN,srcs):
        d=tempfile.mkdtemp(prefix='yo',dir=os.environ['QBTMP']);put(d,n,s);o,_=qbc.compile(d,n,ycmp.OPT[n]);shutil.copy(o,os.path.join(OD,n+'.OBJ'));shutil.rmtree(d)
def one(ix,src):
    """compile module ix from src and link with the cached objects of the others"""
    d=tempfile.mkdtemp(prefix='yn',dir=os.environ['QBTMP'])
    for k,n in enumerate(MN):
        if k!=ix: shutil.copy(os.path.join(OD,n+'.OBJ'),os.path.join(d,n.lower()+'.obj'))
    put(d,MN[ix],src);o,_=qbc.compile(d,MN[ix],ycmp.OPT[MN[ix]]);t=qbc.link(d,MN,'YT')
    e=os.path.join(d,'yt.exe')
    if not os.path.exists(e): raise qbc.QBError(t)
    return e
class YS(names.Solver):
    def __init__(s,ix,path,js): s.ix=ix;names.Solver.__init__(s,'',REF,[(MN[ix],path)],[],js)
    def build(s): return one(s.ix,names.apply(s.src[MN[s.ix]],s.ren()))
def _solver(exe,opts,src,objs_,mod=None):
    d=tempfile.mkdtemp(prefix='fs',dir=os.environ['QBTMP']);p=os.path.join(d,'x.BAS');open(p,'w',encoding='utf-8').write(src)
    return YS(int(exe),p,os.path.join(d,'x.json')),d
fast.solver=_solver
def ev(ix,src,P=None): return fast.evaluate(str(ix),'',src,(),ix,P or pads.pads(REF,ix))
if __name__=='__main__':
    objs([text('work/YT.%d.BAS'%i) for i in range(3)])
    for ix in map(int,sys.argv[1]):
        P=pads.pads(REF,ix);b=ev(ix,text('work/YT.%d.BAS'%ix),P)
        print(ix,len(P),'unsat',[(i,hex(P[i][0]),P[i][1][:20],w) for i,w in b])
